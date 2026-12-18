-- Neovim that runs tests/test_*.lua, started by the `test` task in mise.toml.
-- Each test starts this config in a child Neovim, see tests/helpers.lua. mini.test comes
-- from the plugins the config installed, so it is at the lockfile's revision.

-- mini.test reports a failing test and quits, other errors would leave a headless Neovim running
local function fail(msg)
  io.stderr:write(msg .. "\n")
  vim.cmd.cquit()
end

local ok, err = pcall(function()
  vim.opt.rtp:append(vim.fn.stdpath("data") .. "/site/pack/core/opt/mini.nvim")
  require("mini.test").setup()
end)
if not ok then
  fail("mini.test is not installed, did the first start of the config fail?\n" .. err)
end

vim.schedule(function()
  -- errors in a test are its failure, this catches the ones in collecting them: in a test file
  local ran, run_err = pcall(MiniTest.run)
  if not ran then
    fail(run_err)
  end
end)
