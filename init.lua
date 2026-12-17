--- Global config table, shared between `init.lua`, `plugin/*` and `config/*`
---@class Config
---@field pack_lock? table<string, vim.pack.LockData> lockfile plugins before the first `vim.pack` call
---@field miniclues { mode: string, keys: string, desc: string }[] mini.clue groups, see `plugin/12_keymaps.lua`
_G.Config = {}

-- lockfile snapshot before the first `vim.pack` call
-- used to mark the plugins that are no longer in the lockfile,
-- see `delete_plugins` in `config/mini.pick.lua`
local ok, lock = pcall(function()
  return vim.json.decode(table.concat(vim.fn.readfile(vim.go.packlockfile), "\n"))
end)
Config.pack_lock = ok and lock.plugins or nil

-- install 'mini.nvim'
vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })

-- loading helpers
local misc = require("mini.misc")
-- stylua: ignore start
--- Run `f` immediately, errors become warnings
---@param f fun()
Config.now = function(f) misc.safely("now", f) end

--- Queue `f` to run after the current code, in the order added
---@param f fun()
Config.later = function(f) misc.safely("later", f) end

--- `now` when started with file arguments, `later` otherwise
Config.now_if_args = vim.fn.argc(-1) > 0 and Config.now or Config.later

--- Run `f` once, on the first of `ev`
---@param ev string
---@param f fun()
Config.on_event = function(ev, f) misc.safely("event:" .. ev, f) end

--- Run `f` once, on the first `FileType` of `ft`
---@param ft string
---@param f fun()
Config.on_filetype = function(ft, f) misc.safely("filetype:" .. ft, f) end
-- stylua: ignore end
