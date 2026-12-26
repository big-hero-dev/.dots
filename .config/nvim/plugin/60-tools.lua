local function gh(repo)
	return "https://github.com/" .. repo
end

-- These plugins are lightweight on startup; modules are lazy-loaded on keypress
vim.pack.add({
	gh("nvim-lua/plenary.nvim"),
	{ src = gh("ThePrimeagen/harpoon"), version = "harpoon2" },
	gh("akinsho/toggleterm.nvim"),
	gh("folke/zen-mode.nvim"),
	gh("lambdalisue/suda.vim"),
	gh("toppair/peek.nvim"),
	gh("dstein64/vim-startuptime"),
})

local map = vim.keymap.set

-- Harpoon
local harpoon
local function hp()
	if not harpoon then
		harpoon = require("harpoon")
		harpoon:setup({ settings = { save_on_toggle = true, sync_on_ui_close = true } })
	end
	return harpoon
end

map("n", "<leader>ha", function()
	hp():list():add()
end, { desc = "Harpoon add" })
map("n", "<leader>hh", function()
	hp().ui:toggle_quick_menu(hp():list())
end, { desc = "Harpoon menu" })
map("n", "<leader>hn", function()
	hp():list():next()
end, { desc = "Harpoon next" })
map("n", "<leader>hp", function()
	hp():list():prev()
end, { desc = "Harpoon prev" })

-- Terminal
local term_ready = false
map("n", "<leader>T", function()
	if not term_ready then
		require("toggleterm").setup({ shade_terminals = false })
		term_ready = true
	end
	vim.cmd("ToggleTerm")
end, { desc = "Toggle Terminal" })

map("n", "<leader>z", "<cmd>ZenMode<cr>", { desc = "Zen Mode" })

-- Undotree (builtin Neovim)
map("n", "<leader>u", function()
	vim.cmd.packadd("nvim.undotree")
	require("undotree").open({ command = "60vnew" })
end, { desc = "Undotree" })

-- Haunts (note per line)
vim.schedule(function()
	require("felix.haunts")
end)

-- Peek: preview markdown in the default browser
vim.uri_from_bufnr = vim.uri.from_buf
vim.uri_to_fname = vim.uri.to_fname
vim.api.nvim_create_user_command("PeekToggle", function()
	local peek = require("peek")
	if not peek.is_open() then
		peek.setup({ app = "browser" })
		peek.open()
	else
		peek.close()
	end
end, {})
