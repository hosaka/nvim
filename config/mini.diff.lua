require("mini.diff").setup({
  view = {
    style = "sign",
  },
})

-- Shows the reference text (Git index by default) of the current buffer in a split, in diff mode.
-- While open, `q` closes the diff, `[c` `]c` go to changes instead of comments (mini.bracketed).
Hosaka.diff_split = function()
  local data = MiniDiff.get_buf_data(0)
  if not (data and data.ref_text) then
    return vim.notify("No mini.diff reference for this buffer")
  end
  local buf, filetype = vim.api.nvim_get_current_buf(), vim.bo.filetype
  vim.cmd("diffthis | leftabove vnew")
  local ref = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(ref, 0, -1, false, vim.split((data.ref_text:gsub("\n$", "")), "\n"))
  vim.bo.buftype, vim.bo.bufhidden, vim.bo.modifiable, vim.bo.filetype = "nofile", "wipe", false, filetype
  vim.cmd("diffthis")

  local keys = {
    q = {
      function()
        vim.api.nvim_buf_delete(ref, { force = true })
      end,
      "Close diff",
    },
    ["[c"] = {
      function()
        vim.cmd("normal! " .. vim.v.count1 .. "[c")
      end,
      "Previous change",
    },
    ["]c"] = {
      function()
        vim.cmd("normal! " .. vim.v.count1 .. "]c")
      end,
      "Next change",
    },
  }
  for lhs, key in pairs(keys) do
    for _, b in ipairs({ buf, ref }) do
      vim.keymap.set("n", lhs, key[1], { buf = b, desc = key[2] })
    end
  end
  vim.api.nvim_create_autocmd("BufWipeout", {
    buf = ref,
    once = true,
    callback = function()
      vim.cmd("diffoff!")
      for lhs in pairs(keys) do
        pcall(vim.keymap.del, "n", lhs, { buf = buf })
      end
    end,
  })
end
