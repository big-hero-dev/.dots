-- nvim-treesitter nhánh `main`: tự cài parser và tự gọi vim.treesitter.start().
vim.pack.add({
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/nvim-treesitter/nvim-treesitter-context",
	"https://github.com/windwp/nvim-ts-autotag",
})

local ts = require("nvim-treesitter")

ts.setup({
	install_dir = vim.fn.stdpath("data") .. "/site",
})

local ensure_installed = {
	"lua",
	"vim",
	"vimdoc",
	"bash",
	"html",
	"css",
	"javascript",
	"typescript",
	"tsx",
	"json",
	"php",
	"markdown",
	"markdown_inline",
}

-- Cài các parser còn thiếu (chạy bất đồng bộ, cần `tree-sitter` CLI + trình biên dịch C)
vim.schedule(function()
	if vim.fn.executable("tree-sitter") ~= 1 then
		vim.notify(
			"nvim-treesitter: chưa có `tree-sitter` CLI nên không tự cài parser được (pacman -S tree-sitter-cli)",
			vim.log.levels.WARN
		)
		return
	end
	local installed = ts.get_installed()
	local missing = vim.tbl_filter(function(lang)
		return not vim.list_contains(installed, lang)
	end, ensure_installed)
	if #missing > 0 then
		ts.install(missing)
	end
end)

-- Bật highlight + fold bằng treesitter cho mọi filetype có parser
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
	callback = function(args)
		if vim.b[args.buf].large_file then
			return
		end
		local lang = vim.treesitter.language.get_lang(args.match)
		if not lang or not pcall(vim.treesitter.start, args.buf, lang) then
			return
		end
		if args.buf == vim.api.nvim_get_current_buf() then
			vim.wo[0][0].foldmethod = "expr"
			vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
		end
	end,
})

require("treesitter-context").setup({
	max_lines = 3,
})

require("nvim-ts-autotag").setup({
	per_filetype = {
		php = { enable_close = false, enable_rename = false },
	},
})
