require("flash").setup()

local map = Hosaka.keymap.map
local mapl = Hosaka.keymap.mapl

-- default keymaps from the flash.nvim README
map("s", function()
  require("flash").jump()
end, { mode = { "n", "x", "o" }, desc = "Flash" })
map("S", function()
  require("flash").treesitter()
end, { mode = { "n", "x", "o" }, desc = "Flash treesitter" })
map("r", function()
  require("flash").remote()
end, { mode = "o", desc = "Remote flash" })
map("R", function()
  require("flash").treesitter_search()
end, { mode = { "o", "x" }, desc = "Treesitter search" })
map("<C-s>", function()
  require("flash").toggle()
end, { mode = "c", desc = "Toggle flash search" })

-- label every diagnostic, show the popup of the picked one without moving the cursor
mapl("cj", function()
  require("flash").jump({
    search = { max_length = 0 }, -- labels only, no typing a search
    matcher = function(win)
      return vim.tbl_map(function(diag)
        -- label right after where the diagnostic starts
        return { pos = { diag.lnum + 1, diag.col }, end_pos = { diag.lnum + 1, diag.col } }
      end, vim.diagnostic.get(vim.api.nvim_win_get_buf(win)))
    end,
    action = function(match, state)
      vim.api.nvim_win_call(match.win, function()
        vim.api.nvim_win_set_cursor(match.win, match.pos)
        vim.diagnostic.open_float()
      end)
      state:restore()
    end,
  })
end, { desc = "Diagnostic flash" })
