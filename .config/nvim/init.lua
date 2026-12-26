if vim.loader then
	vim.loader.enable()
end

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("felix.options")
require("felix.keymaps")
require("felix.autocmds")

-- Plugin: view plugin/*.lua (Neovim auto-load files in filename order)
