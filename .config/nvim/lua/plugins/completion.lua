require("blink.cmp").setup({
	keymap = {
		preset = "none",
		["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
		["<CR>"] = { "accept", "fallback" },
		["<C-e>"] = { "hide", "fallback" },
		-- Tab: chọn mục kế tiếp nếu menu đang mở, nếu đang trong snippet thì nhảy tới placeholder kế
		["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
		["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
	},
	-- Dùng binary Rust nếu có, tự động lùi về Lua nếu không tải được
	fuzzy = { implementation = "prefer_rust" },
	completion = {
		menu = { auto_show = true },
		list = { selection = { preselect = false, auto_insert = true } },
		documentation = { auto_show = true, auto_show_delay_ms = 300 },
	},
	signature = { enabled = true },
	sources = {
		default = { "lsp", "snippets", "buffer", "path" },
	},
	cmdline = {
		sources = { "buffer", "cmdline" },
	},
	snippets = { preset = "luasnip" },
})

----------------------------------------------------------------------
-- LuaSnip
----------------------------------------------------------------------
local ls = require("luasnip")
ls.setup({
	history = true,
	updateevents = "TextChanged,TextChangedI",
	enable_autosnippets = false,
})
require("luasnip.loaders.from_vscode").lazy_load()
require("luasnip.loaders.from_lua").lazy_load()

vim.api.nvim_create_autocmd("CursorHold", {
	group = vim.api.nvim_create_augroup("luasnip_cleanup", { clear = true }),
	callback = function()
		if ls.in_snippet() and not ls.jumpable(1) then
			pcall(ls.unlink_current)
		end
	end,
})
