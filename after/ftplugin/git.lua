vim.wo[0][0].foldmethod = "expr"
vim.wo[0][0].foldexpr = require("mini.git").diff_foldexpr
vim.wo[0][0].foldlevel = 0
