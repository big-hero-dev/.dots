local function gh(repo)
	return "https://github.com/" .. repo
end

vim.pack.add({
	gh("sainnhe/gruvbox-material"),
	gh("nvim-mini/mini.nvim"),
	gh("rachartier/tiny-cmdline.nvim"),
	gh("b0o/incline.nvim"),
})

--------------------------------------------------------------------------
-- Cần ngay cho màn hình đầu tiên
--------------------------------------------------------------------------
local function setup_core()
	pcall(function()
		require("vim._core.ui2").enable({})
	end)

	-- Colorscheme
	vim.o.background = "dark"
	vim.g.gruvbox_material_enable_italic = 1
	vim.g.gruvbox_material_better_performance = 1
	vim.g.gruvbox_material_background = "soft"
	vim.g.gruvbox_material_cursor = "auto"
	vim.g.gruvbox_material_show_eob = 1
	vim.cmd.colorscheme("gruvbox-material")
	vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
	vim.api.nvim_set_hl(0, "FloatBorder", { bg = "none" })

	-- LSP cache for statusline
	local lsp_cache = {}

	local function update_lsp_cache(bufnr, exclude_id)
		local names = {}
		for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
			if client.id ~= exclude_id then
				names[#names + 1] = client.name
			end
		end
		lsp_cache[bufnr] = #names > 0 and ("󰭆 " .. table.concat(names, " ")) or ""
	end

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("statusline_lsp", { clear = true }),
		callback = function(args)
			update_lsp_cache(args.buf)
		end,
	})

	-- Khi LspDetach chạy, client vẫn còn trong danh sách => loại nó ra thủ công
	vim.api.nvim_create_autocmd("LspDetach", {
		group = vim.api.nvim_create_augroup("statusline_lsp_detach", { clear = true }),
		callback = function(args)
			update_lsp_cache(args.buf, args.data.client_id)
			vim.cmd.redrawstatus()
		end,
	})

	vim.api.nvim_create_autocmd("BufDelete", {
		group = vim.api.nvim_create_augroup("statusline_lsp_clean", { clear = true }),
		callback = function(args)
			lsp_cache[args.buf] = nil
		end,
	})

	-- Mini modules needed immediately so statusline / tabline / icons render correctly
	require("mini.align").setup({})
	require("mini.icons").setup({})
	require("mini.icons").mock_nvim_web_devicons()
	require("mini.git").setup({})
	require("mini.diff").setup({})
	require("mini.statusline").setup({
		content = {
			active = function()
				local MiniStatusline = require("mini.statusline")
				local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
				local git = MiniStatusline.section_git({ trunc_width = 40 })
				local diff = MiniStatusline.section_diff({ trunc_width = 75 })
				local diagnostics = MiniStatusline.section_diagnostics({ trunc_width = 75 })
				local filename = MiniStatusline.section_filename({ trunc_width = 140 })
				local fileinfo = MiniStatusline.section_fileinfo({ trunc_width = 120 })
				local location = MiniStatusline.section_location({ trunc_width = 75 })
				local lsp_info = lsp_cache[vim.api.nvim_get_current_buf()] or ""

				return MiniStatusline.combine_groups({
					{ hl = mode_hl, strings = { mode } },
					{ hl = "MiniStatuslineDevinfo", strings = { git, diff, diagnostics } },
					"%<",
					{ hl = "MiniStatuslineFilename", strings = { filename } },
					"%=",
					{ hl = "MiniStatuslineFileinfo", strings = { lsp_info } },
					{ hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
					{ hl = mode_hl, strings = { location } },
				})
			end,
		},
		set_vim_settings = true,
	})
	require("mini.tabline").setup({})

	-- vim.notify needs to be ready early (mason/lsp may notify right at startup)
	require("mini.notify").setup({
		window = { config = { border = vim.g.border } },
		lsp_progress = { enable = false },
	})
	vim.notify = require("mini.notify").make_notify()
end

local function setup_deferred()
	local config = {
		ai = {},
		bufremove = {},
		pairs = {},
		surround = {},
		move = {
			mappings = {
				left = "<M-h>",
				right = "<M-i>",
				down = "<M-n>",
				up = "<M-e>",
				line_left = "<M-h>",
				line_right = "<M-i>",
				line_down = "<M-n>",
				line_up = "<M-e>",
			},
		},
		splitjoin = {},
		trailspace = {},
		cursorword = {},
		indentscope = {
			symbol = "│",
			options = { try_as_border = true },
		},
		hipatterns = {
			highlighters = {
				fixme = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
				hack = { pattern = "%f[%w]()HACK()%f[%W]", group = "MiniHipatternsHack" },
				todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
				note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNote" },
				hex_color = require("mini.hipatterns").gen_highlighter.hex_color(),
			},
		},
	}

	local order = {
		"bufremove",
		"ai",
		"pairs",
		"surround",
		"move",
		"splitjoin",
		"trailspace",
		"cursorword",
		"indentscope",
		"hipatterns",
	}
	for _, name in ipairs(order) do
		require("mini." .. name).setup(config[name] or {})
	end

	-- Mini.clue (which-key like)
	local clue = require("mini.clue")
	clue.setup({
		triggers = {
			{ mode = "n", keys = "<Leader>" },
			{ mode = "x", keys = "<Leader>" },
			{ mode = "n", keys = "g" },
			{ mode = "x", keys = "g" },
			{ mode = "n", keys = "z" },
			{ mode = "x", keys = "z" },
			{ mode = "n", keys = "[" },
			{ mode = "n", keys = "]" },
			{ mode = "n", keys = "<C-w>" },
			{ mode = "o", keys = "a" },
			{ mode = "o", keys = "i" },
			{ mode = "x", keys = "a" },
			{ mode = "x", keys = "i" },
			{ mode = "n", keys = "'" },
			{ mode = "n", keys = "`" },
			{ mode = "n", keys = '"' },
			{ mode = "x", keys = '"' },
			{ mode = "i", keys = "<C-r>" },
			{ mode = "c", keys = "<C-r>" },
		},
		clues = {
			clue.gen_clues.builtin_completion(),
			clue.gen_clues.g(),
			clue.gen_clues.marks(),
			clue.gen_clues.registers(),
			clue.gen_clues.windows(),
			clue.gen_clues.z(),
			{ mode = "n", keys = "<Leader>b", desc = "+Buffer" },
			{ mode = "n", keys = "<Leader>h", desc = "+Harpoon" },
			{ mode = "n", keys = "<Leader>l", desc = "+Layout/Lines" },
			{ mode = "n", keys = "<Leader>n", desc = "+Haunts" },
			{ mode = "n", keys = "<Leader>p", desc = "+Pick/Pack" },
			{ mode = "n", keys = "<Leader>t", desc = "+Trouble/LSP" },
			{ mode = "n", keys = "<Leader>x", desc = "+Diagnostics" },
			{ mode = "n", keys = "<Leader>y", desc = "+Yank" },
		},
	})

	-- Mini.pick
	require("mini.pick").setup({})
	vim.ui.select = require("mini.pick").ui_select
	vim.keymap.set("n", "<Leader><Leader>", "<cmd>Pick files<cr>", { desc = "Pick files" })
	vim.keymap.set("n", "<Leader>pg", "<cmd>Pick grep_live<cr>", { desc = "Grep" })
	vim.keymap.set("n", "<Leader>pb", "<cmd>Pick buffers<cr>", { desc = "Buffers" })
	vim.keymap.set("n", "<Leader>ph", "<cmd>Pick help<cr>", { desc = "Help" })

	-- Mini.extra
	require("mini.extra").setup({})
	vim.keymap.set("n", "<Leader>po", "<cmd>Pick oldfiles<cr>", { desc = "Recent files" })
	vim.keymap.set("n", "<Leader>pO", function()
		require("mini.extra").pickers.oldfiles({ current_dir = true })
	end, { desc = "Rencent files (cwd)" })

	-- Keymaps for other mini modules
	vim.keymap.set("n", "<Leader>c", function()
		require("mini.bufremove").delete()
	end, { desc = "Remove buffer" })

	vim.keymap.set("n", "<Leader>ll", function()
		require("mini.trailspace").trim()
	end, { desc = "Trim trailing space" })

	vim.keymap.set("n", "<Leader>gd", function()
		local MiniDiff = require("mini.diff")
		MiniDiff.toggle_overlay()
	end, { desc = "Toggle MiniDiff overlay" })

	require("incline").setup()

	-- mini.files (tự setup, không cần lazy)
	require("mini.files").setup({ mappings = { go_in = "i", go_in_plus = "I" } })
	vim.keymap.set("n", "<leader>e", function()
		local name = vim.api.nvim_buf_get_name(0)
		require("mini.files").open(vim.uv.fs_stat(name) and name or vim.uv.cwd())
	end, { desc = "Explorer" })

	require("mini.map").setup({})
	vim.keymap.set("n", "<leader>m", function()
		require("mini.map").toggle()
	end, { desc = "Toggle map" })
	vim.keymap.set("n", "<leader>M", function()
		require("mini.map").toggle_focus()
	end, { desc = "Toggle map focus" })
end

setup_core()
vim.schedule(setup_deferred)

vim.api.nvim_create_autocmd("UIEnter", {
	once = true,
	callback = function()
		require("tiny-cmdline").setup({
			on_reposition = require("tiny-cmdline").adapters.blink,
			native_types = {},
			border = vim.g.border,
			position = { y = "20%" },
		})
	end,
})
