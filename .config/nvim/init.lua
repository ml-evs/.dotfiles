vim.loader.enable()

require("packages")

require("lsp")
require("configs/lualine")
require("configs/signs")
--require("configs/thorn")
--require("configs/cyberdream")
require("configs/cmp")
require("configs/neotest")
require("configs/format")
require("configs/treesitter")

vim.cmd('source ~/.config/nvim/vimrc')
