if vim.loader then
	vim.loader.enable()
end

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("felix.options")
require("felix.keymaps")
require("felix.autocmds")

-- Plugin: xem plugin/*.lua (Neovim tự nạp theo thứ tự tên file)
