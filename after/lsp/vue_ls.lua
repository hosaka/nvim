-- `vue-language-server` loads TypeScript from its own dependencies and crash
-- the server on start. Use the TypeScript bundled with vtsls instead, which is
-- also the one that runs `@vue/typescript-plugin`.
---@return string?
local function vtsls_tsdk()
  local exe = vim.fn.exepath("vtsls")
  local realpath = exe ~= "" and vim.uv.fs_realpath(exe) or nil
  local root = realpath and vim.fs.root(realpath, "package.json")
  local tsdk = root and vim.fs.joinpath(root, "node_modules", "typescript", "lib")
  return tsdk and vim.uv.fs_stat(vim.fs.joinpath(tsdk, "typescript.js")) and tsdk or nil
end

local tsdk = vtsls_tsdk()

return {
  -- falls back to the nvim-lspconfig `cmd` when vtsls is not found
  cmd = tsdk and { "vue-language-server", "--stdio", "--tsdk=" .. tsdk } or nil,
}
