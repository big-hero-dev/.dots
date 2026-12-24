vim.pack.add({
	-- tag 1.*: bản ổn định, tự tải binary Rust (v2 đang phát triển, nhiều breaking change)
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
	"https://github.com/rafamadriz/friendly-snippets",
})

require("blink.cmp").setup({
	keymap = {
		preset = "none",
		["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
		["<CR>"] = { "accept", "fallback" },
		["<C-e>"] = { "hide", "fallback" },
		["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
		["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
	},
	fuzzy = { implementation = "prefer_rust" },
	completion = {
		menu = { auto_show = true },
		list = { selection = { preselect = false, auto_insert = true } },
		documentation = { auto_show = true, auto_show_delay_ms = 300 },
	},
	signature = { enabled = true },
	sources = { default = { "lsp", "snippets", "buffer", "path" } },
	cmdline = { sources = { "buffer", "cmdline" } },
})
