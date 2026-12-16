local H = {}

H.on_create = function()
  vim.opt_local.foldcolumn = "0"
  vim.opt_local.signcolumn = "no"
end

require("toggleterm").setup({
  float_opts = { border = "rounded" },
  on_create = H.on_create,
  winbar = {
    enabled = true,
  },
})

local Terminal = require("toggleterm.terminal").Terminal

H.lazygit = Terminal:new({
  -- toggleterm-lazygit.yml overrides some lazygit keybindings
  cmd = "lazygit --git-dir=$(git rev-parse --git-dir) --work-tree=$(realpath .)"
    .. " --override-config-file="
    .. vim.fn.stdpath("config")
    .. "/config/toggleterm-lazygit.yml",
  direction = "float",
  hidden = true,
  on_create = function(term)
    H.on_create()
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = term.bufnr, silent = true })
  end,
  on_open = function()
    -- after lazygit-nvim closes the float, reopening it restores the cursor in
    -- lazygit's last column, and the global 'sidescrolloff' scrolls the view
    -- sideways before toggleterm zeroes it for the window
    vim.fn.winrestview({ leftcol = 0 })
    vim.cmd([[startinsert!]])
  end,
})
Hosaka.toggle_lazygit = function()
  H.lazygit:toggle()
end

H.python = Terminal:new({ cmd = "python3", hidden = true })
Hosaka.toggle_python = function()
  H.python:toggle()
end

H.node = Terminal:new({ cmd = "node", hidden = true })
Hosaka.toggle_node = function()
  H.node:toggle()
end
