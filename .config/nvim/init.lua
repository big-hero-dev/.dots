if vim.loader then
	vim.loader.enable()
end

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("felix.core.options")
require("felix.core.keymaps")
require("felix.core.autocmds")
require("felix.core.utils")
