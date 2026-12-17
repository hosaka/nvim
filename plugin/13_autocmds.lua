local augroup = Hosaka.augroup

-- resize splits if window got resized
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup("resize_splits"),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- close some filetypes with <q>
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = {
    "checkhealth",
    "dap-float",
    "git",
    "help",
    "lspinfo",
    "man",
    "mininotify-history",
    "notify",
    "nvim-pack",
    "qf",
    "query",
    "startuptime",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buf = event.buf, silent = true, desc = "Quit buffer" })
  end,
})

-- don't auto wrap comments and don't insert comment leader after 'o'
-- this needs a FileType autocmd to persist
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("no_auto_comment"),
  callback = function()
    vim.opt_local.formatoptions:remove("c")
    vim.opt_local.formatoptions:remove("o")
  end,
})

-- same height for every quickfix and location list window, whichever command or plugin opens it
-- note: `:copen` defaults to 10 lines, but quicker sizes the window to the number of items
local list_height = 10
vim.api.nvim_create_autocmd("BufWinEnter", {
  group = augroup("list_height"),
  callback = function(event)
    -- the list window is the current one while it is being opened
    if vim.bo[event.buf].buftype == "quickfix" and vim.api.nvim_get_current_buf() == event.buf then
      -- keep the bottom edge, take the space from the window above
      vim.api.nvim_win_resize(0, -1, list_height, { anchor = "bottom" })
    end
  end,
})

-- terminal statusline
vim.api.nvim_create_autocmd("TermOpen", {
  group = augroup("terminal_statusline"),
  pattern = { "term://*" },
  callback = function(event)
    local ministatus = require("mini.statusline")
    vim.b.ministatusline_config = {
      content = {
        active = function()
          local mode, mode_hl = ministatus.section_mode({ trunc_width = 120 })
          local term_title = tostring(vim.api.nvim_buf_get_var(event.buf, "term_title"))
          local term_number = tostring(vim.b[event.buf].toggle_number or "")
          local term_proc = vim.split(vim.split(term_title, ";")[1], ":")

          return ministatus.combine_groups({
            { hl = mode_hl, strings = { mode } },
            { hl = "MiniStatuslineDevinfo", strings = { term_number } },
            "%<", -- truncate point
            { hl = "MiniStatuslineFilename", strings = { term_proc[#term_proc] } },
            "%=", -- left alignment
          })
        end,
      },
    }
    -- local map = function(mode, key, cmd, opts)
    --   opts = opts or {}
    --   if opts.silent == nil then
    --     opts.silent = true
    --   end
    --   opts.buf = event.buf
    --   vim.keymap.set(mode, key, cmd, opts)
    -- end
    -- map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Normal mode" })
    -- map("t", "<C-w>", [[<C-\><C-n><C-w>]], { desc = "Normal mode window" })
    -- map("t", "<C-h>", [[<cmd>wincmd h<cr>]], { desc = "Go to left window" })
    -- map("t", "<C-j>", [[<cmd>wincmd j<cr>]], { desc = "Go to lower window" })
    -- map("t", "<C-k>", [[<cmd>wincmd k<cr>]], { desc = "Go to upper window" })
    -- map("t", "<C-l>", [[<cmd>wincmd l<cr>]], { desc = "Go to right window" })
  end,
})
