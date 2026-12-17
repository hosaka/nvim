--- Collection of commonly used personal functions
---@class Hosaka
---@field keymap hosaka.keymap
---@field toggle hosaka.toggle
---@field lsp hosaka.lsp
---@field diff_split fun() diff the current buffer against its mini.diff reference, see `config/mini.diff.lua`
---@field toggle_lazygit fun() toggle the lazygit float, see `config/toggleterm.lua`
---@field toggle_python fun() toggle the Python REPL, see `config/toggleterm.lua`
---@field toggle_node fun() toggle the Node REPL, see `config/toggleterm.lua`
local Hosaka = {}
local H = {}

setmetatable(Hosaka, {
  __index = function(t, k)
    t[k] = require("hosaka." .. k)
    return t[k]
  end,
})

--- Hosaka setup
---@param config? hosaka.Config
function Hosaka.setup(config)
  -- export module
  _G.Hosaka = Hosaka

  config = H.setup_config(config)

  H.apply_config(config)
end

---@class hosaka.Config
Hosaka.config = {}

H.default_config = Hosaka.config

---@param config? hosaka.Config
---@return hosaka.Config
function H.setup_config(config)
  config = vim.tbl_deep_extend("force", vim.deepcopy(H.default_config), config or {})
  return config
end

---@param config hosaka.Config
function H.apply_config(config)
  Hosaka.config = config
end

--- Default personal augroup
---@param name string
---@return integer
function Hosaka.augroup(name)
  return vim.api.nvim_create_augroup("hosaka_" .. name, { clear = true })
end

--- Make a new scratch buffer and switch to it
function Hosaka.new_scratch_buffer()
  local buffer = vim.api.nvim_create_buf(true, true)
  vim.api.nvim_win_set_buf(0, buffer)
  return buffer
end

--- Delete every listed buffer except the current one, unlike `%bdelete|edit#`
--- this leaves no empty [No Name] buffer behind, keeps the window layout and
--- skips unlisted buffers (like the hidden lazygit terminal)
function Hosaka.delete_other_buffers()
  local current = vim.api.nvim_get_current_buf()
  for _, buffer in ipairs(vim.api.nvim_list_bufs()) do
    if buffer ~= current and vim.bo[buffer].buflisted then
      MiniBufremove.delete(buffer)
    end
  end
end

function Hosaka.copy_relative_filepath()
  local path = vim.fn.expand("%")
  vim.fn.setreg("+", path)
  vim.notify(path)
end

function Hosaka.copy_absolute_filepath()
  local path = vim.fn.expand("%:p")
  vim.fn.setreg("+", path)
  vim.notify(path)
end

return Hosaka
