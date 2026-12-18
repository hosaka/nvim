-- Starting this config
local helpers = dofile("tests/helpers.lua")
local child = helpers.new_child()
local eq = MiniTest.expect.equality

local T = MiniTest.new_set({ hooks = { post_once = child.stop } })

T["starts without arguments"] = function()
  child.start_config()
  helpers.expect.no_problems(child)
end

-- `Config.now_if_args()` runs right away, and `Config.on_filetype()` once the file is open
T["opens a Lua file"] = function()
  child.start_config({ "init.lua" })
  eq(child.bo.filetype, "lua")
  eq(child.lua_get("vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] ~= nil"), true)
  helpers.expect.no_problems(child)
end

return T
