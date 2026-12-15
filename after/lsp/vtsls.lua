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

return {
  settings = {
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
