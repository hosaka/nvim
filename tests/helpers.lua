-- Helpers for tests/test_*.lua
local Helpers = {}

-- warnings an empty home gives, as Lua patterns
local expected_warnings = {
  "^%[WakaTime%] API Key not found", -- no ~/.wakatime.cfg
}

-- sourced with `-c` in the child, so after `init.lua` and `plugin/*`: sets `g:test_started` after
-- the config's own `later()` functions, and the ones they queue in turn. Without `Config`,
-- `init.lua` broke before defining it and there is nothing to wait for
local set_started = "lua local done = function() vim.g.test_started = true end; "
  .. "if _G.Config and Config.later then Config.later(function() Config.later(done) end) "
  .. "else vim.schedule(done) end"

-- runs in the child: errors and warnings so far
local function problems(expected)
  local found = {}

  -- errors outside of `Config.now()` and `Config.later()`: in `init.lua`, `plugin/*` or autocommands.
  -- `v:errmsg` won't do, `:silent!` sets it too (vim-matchup does on startup)
  local messages = vim.api.nvim_exec2("messages", { output = true }).output
  for _, line in ipairs(vim.split(messages, "\n")) do
    if line:find("^Error") or line:find("^E%d+:") then
      table.insert(found, "Errors in :messages\n" .. messages)
      break
    end
  end

  -- `Config.now()` and `Config.later()` report errors as warnings, which mini.notify keeps
  if _G.MiniNotify == nil then
    table.insert(found, "mini.notify is not set up")
    return found
  end
  for _, notif in vim.spairs(MiniNotify.get_all()) do
    local is_expected = vim.iter(expected):any(function(pattern)
      return notif.msg:find(pattern) ~= nil
    end)
    if (notif.level == "ERROR" or notif.level == "WARN") and not is_expected then
      table.insert(found, ("%s: %s"):format(notif.level, notif.msg))
    end
  end
  return found
end

--- A mini.test child Neovim that starts this config: mini.test's own starts with `--clean`, which
--- skips it, so the child is started with tests/nvim
function Helpers.new_child()
  local child = MiniTest.new_child_neovim()

  --- (Re)start the child with this config and `args`, and wait until its `later()` functions have run
  ---@param args? string[]
  function child.start_config(args)
    args = vim.list_extend(vim.deepcopy(args or {}), { "-c", set_started })
    child.restart(args, { nvim_executable = vim.fn.getcwd() .. "/tests/nvim" })
    local started = vim.wait(30000, function()
      return child.lua_get("vim.g.test_started == true")
    end, 10)
    if not started then
      error("The config did not finish starting within 30 seconds")
    end
  end

  --- Errors and warnings since the child started, but the ones an empty home gives
  ---@return string[]
  function child.problems()
    return child.lua_func(problems, expected_warnings)
  end

  return child
end

Helpers.expect = {}

Helpers.expect.no_problems = MiniTest.new_expectation("no errors or warnings", function(child)
  return #child.problems() == 0
end, function(child)
  return table.concat(child.problems(), "\n\n")
end)

return Helpers
