local H = {}

require("toggleterm").setup({
  float_opts = { border = "rounded" },
  on_create = function()
    vim.opt_local.foldcolumn = "0"
    vim.opt_local.signcolumn = "no"
  end,
  winbar = {
    enabled = true,
  },
})

local Terminal = require("toggleterm.terminal").Terminal

H.lazygit = Terminal:new({
  cmd = "lazygit --git-dir=$(git rev-parse --git-dir) --work-tree=$(realpath .)",
  direction = "float",
  hidden = true,
  on_open = function(term)
    -- after lazygit-nvim closes the float, reopening it restores the cursor in
    -- lazygit's last column, and the global 'sidescrolloff' scrolls the view
    -- sideways before toggleterm zeroes it for the window
    vim.fn.winrestview({ leftcol = 0 })
    vim.cmd([[startinsert!]])
    vim.api.nvim_buf_set_keymap(term.bufnr, "n", "q", "<cmd>close<cr>", { noremap = true, silent = true })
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
