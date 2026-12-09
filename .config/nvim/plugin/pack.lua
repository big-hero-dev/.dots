local pack = vim.pack

local function gh(x)
	return "https://github.com/" .. x
end

vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("pack_hooks", { clear = true }),
	callback = function(ev)
		local name = ev.data.spec.name
		local kind = ev.data.kind

		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.schedule(function()
				vim.cmd("TSUpdate")
			end)
		end
	end,
})

----------------------------------------------------------------------
-- Helper: lazy load on event
----------------------------------------------------------------------
local lazy_group = vim.api.nvim_create_augroup("lazy_load", { clear = true })

local function on_event(events, plugins, setup)
	vim.api.nvim_create_autocmd(events, {
		group = lazy_group,
		once = true,
		callback = function()
			if plugins and #plugins > 0 then
				pack.add(plugins)
			end
			if setup then
				setup()
			end
		end,
	})
end

----------------------------------------------------------------------
-- Helper: lazy load on keymap (load once, keep keymap forever)
----------------------------------------------------------------------
local function on_keys(keys, plugins, setup)
	local loaded = false

	local function load()
		if loaded then
			return
		end

		loaded = true

		if plugins and #plugins > 0 then
			pack.add(plugins)
		end

		if setup then
			setup()
		end
	end

	for _, key in ipairs(keys) do
		local mode = key.mode or "n"
		local lhs = key[1]
		local rhs = key[2]
		local opts = key[3] or {}

		vim.keymap.set(mode, lhs, function()
			load()
			rhs()
		end, opts)
	end
end

----------------------------------------------------------------------
-- Helper: lazy load on user command (stub -> load plugin -> run command)
----------------------------------------------------------------------
local function on_cmd(cmds, plugins, setup)
	for _, cmd in ipairs(cmds) do
		vim.api.nvim_create_user_command(cmd, function(args)
			for _, c in ipairs(cmds) do
				pcall(vim.api.nvim_del_user_command, c)
			end
			pack.add(plugins)
			if setup then
				setup()
			end
			vim.cmd({ cmd = cmd, args = args.fargs, bang = args.bang })
		end, { nargs = "*", bang = true })
	end
end

----------------------------------------------------------------------
-- 1. EAGER
----------------------------------------------------------------------
pack.add({
	{ src = gh("sainnhe/gruvbox-material") },
	{ src = gh("nvim-mini/mini.nvim") },
})

local ui = require("felix.plugins.ui")
ui.setup_core()

-- mini.* modules that don't need to exist before the first screen: run on the next tick
vim.schedule(function()
	ui.setup_deferred()
end)

----------------------------------------------------------------------
-- 2. UIEnter
----------------------------------------------------------------------
on_event({ "UIEnter" }, {
	gh("rachartier/tiny-cmdline.nvim"),
}, function()
	require("felix.plugins.ui").cmdline()
end)

----------------------------------------------------------------------
-- 3. BufReadPre: treesitter & co
----------------------------------------------------------------------
on_event({ "BufReadPre", "BufNewFile" }, {
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
	"https://gitlab.com/HiPhish/rainbow-delimiters.nvim",
	gh("windwp/nvim-ts-autotag"),
	gh("nvim-treesitter/nvim-treesitter-context"),
	gh("b0o/incline.nvim"),
}, function()
	require("felix.plugins.treesitter")
	pcall(function()
		require("incline").setup()
	end)
end)

----------------------------------------------------------------------
-- 4. LSP + Formatting + Diagnostics + blink.cmp
----------------------------------------------------------------------
on_event({ "BufReadPre", "BufNewFile" }, {
	-- Dùng tag 1.* => blink tự tải binary Rust dựng sẵn, không cần cargo
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
	gh("rafamadriz/friendly-snippets"),
	{ src = gh("L3MON4D3/LuaSnip"), version = vim.version.range("2.x") },

	-- LSP stack (williamboman/* đã chuyển sang mason-org/*)
	gh("neovim/nvim-lspconfig"),
	gh("mason-org/mason.nvim"),
	gh("mason-org/mason-lspconfig.nvim"),
	gh("stevearc/conform.nvim"),
	gh("chrisgrieser/nvim-lsp-endhints"),
	gh("folke/trouble.nvim"),
}, function()
	require("felix.plugins.completion")
	require("felix.plugins.lsp")
	require("felix.plugins.conform")
	require("felix.plugins.trouble")
end)

----------------------------------------------------------------------
-- 5. Navigation – Harpoon (lazy by keymap)
----------------------------------------------------------------------
on_keys({
	{
		"<leader>ha",
		function()
			require("harpoon"):list():add()
		end,
		{ desc = "Harpoon add" },
	},
	{
		"<leader>hh",
		function()
			require("harpoon").ui:toggle_quick_menu(require("harpoon"):list())
		end,
		{ desc = "Harpoon menu" },
	},
	{
		"<leader>hn",
		function()
			require("harpoon"):list():next()
		end,
		{ desc = "Harpoon next" },
	},
	{
		"<leader>hp",
		function()
			require("harpoon"):list():prev()
		end,
		{ desc = "Harpoon prev" },
	},
}, {
	gh("nvim-lua/plenary.nvim"),
	{ src = gh("ThePrimeagen/harpoon"), version = "harpoon2" },
}, function()
	require("felix.plugins.harpoon_setup")
end)

----------------------------------------------------------------------
-- 6. Plugins only used when a key is pressed
----------------------------------------------------------------------

-- mini.files
on_keys({
	{
		"<leader>e",
		function()
			local name = vim.api.nvim_buf_get_name(0)
			local path = vim.uv.fs_stat(name) and name or vim.uv.cwd()
			require("mini.files").open(path)
		end,
		{ desc = "Explorer" },
	},
}, {}, function()
	require("mini.files").setup({
		mappings = { go_in = "i", go_in_plus = "I" },
	})
end)

-- ToggleTerm
on_keys({
	{
		"<leader>T",
		function()
			vim.cmd("ToggleTerm")
		end,
		{ desc = "Toggle Terminal" },
	},
}, {
	gh("akinsho/toggleterm.nvim"),
}, function()
	require("toggleterm").setup({
		shade_terminals = false,
	})
end)

-- Zen Mode
on_keys({
	{
		"<leader>z",
		function()
			vim.cmd("ZenMode")
		end,
		{ desc = "Zen Mode" },
	},
}, {
	gh("folke/zen-mode.nvim"),
})

-- Undotree
on_keys({
	{
		"<leader>u",
		function()
			require("undotree").open({ command = "60vnew" })
		end,
		{ desc = "Undotree" },
	},
}, {}, function()
	vim.cmd("packadd nvim.undotree")
end)

-- mini.map
on_keys({
	{
		"<leader>m",
		function()
			require("mini.map").toggle()
		end,
		{ desc = "Toggle map" },
	},
	{
		"<leader>M",
		function()
			require("mini.map").toggle_focus()
		end,
		{ desc = "Toggle map focus" },
	},
}, {}, function()
	require("mini.map").setup({})
end)

-- Pack update / clean
vim.keymap.set("n", "<leader>U", function()
	vim.pack.update()
end, { desc = "Pack update" })

vim.keymap.set("n", "<leader>pc", function()
	local unused = {}
	for _, p in ipairs(vim.pack.get()) do
		if not p.active then
			table.insert(unused, p.spec.name)
		end
	end
	if #unused > 0 then
		vim.pack.del(unused)
	else
		vim.notify("No unused plugins")
	end
end, { desc = "Pack clean" })

----------------------------------------------------------------------
-- 7. Misc
----------------------------------------------------------------------
-- suda cần autocmd (suda://) nên giữ eager, rất nhẹ
pack.add({
	gh("lambdalisue/suda.vim"),
})

-- Chỉ dùng khi gõ lệnh => lazy theo command
on_cmd({ "StartupTime" }, { gh("dstein64/vim-startuptime") })
on_cmd({ "LivePreview" }, { gh("brianhuster/live-preview.nvim") })

----------------------------------------------------------------------
-- 8. Custom haunts (lazy)
----------------------------------------------------------------------
on_event({ "BufReadPost" }, {}, function()
	require("felix.plugins.haunts")
end)
