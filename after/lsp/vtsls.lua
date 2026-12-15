-- Vue support (also see `vue_ls.lua`).
-- The `@vue/typescript-plugin` location is the `@vue/language-server` package found from
-- its executable (e.g. `npm install -g @vue/language-server @vue/typescript-plugin`)
---@return string?
local function vue_language_server_path()
  local exe = vim.fn.exepath("vue-language-server")
  local realpath = exe ~= "" and vim.uv.fs_realpath(exe) or nil
  return realpath and vim.fs.root(realpath, "package.json") or nil
end

local vue_path = vue_language_server_path()

-- same for TypeScript and JavaScript, shown when toggled on (see `config/nvim-lspconfig.lua`)
local inlay_hints = {
  enumMemberValues = { enabled = true },
  functionLikeReturnTypes = { enabled = true },
  parameterNames = { enabled = "all", suppressWhenArgumentMatchesName = false },
  parameterTypes = { enabled = true },
  propertyDeclarationTypes = { enabled = true },
  variableTypes = { enabled = true, suppressWhenTypeMatchesName = false },
}

---@param kind string
local function source_action(kind)
  return function()
    vim.lsp.buf.code_action({
      apply = true,
      ---@diagnostic disable-next-line: assign-type-mismatch
      context = { only = { kind }, diagnostics = {} },
    })
  end
end

return {
  on_attach = function(_, buffer)
    vim.keymap.set(
      "n",
      "<Leader>co",
      source_action("source.organizeImports"),
      { buf = buffer, desc = "Organize imports" }
    )
    vim.keymap.set(
      "n",
      "<Leader>cu",
      source_action("source.removeUnusedImports"),
      { buf = buffer, desc = "Remove unused imports" }
    )
  end,
  settings = {
    typescript = { inlayHints = inlay_hints },
    javascript = { inlayHints = inlay_hints },
    vtsls = {
      tsserver = {
        globalPlugins = vue_path and {
          {
            name = "@vue/typescript-plugin",
            location = vue_path,
            languages = { "vue" },
            configNamespace = "typescript",
          },
        } or nil,
      },
    },
  },
  filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" },
}
