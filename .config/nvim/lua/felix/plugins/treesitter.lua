-- lua/plugins/treesitter.lua
-- Dành cho nvim-treesitter nhánh `main`: nhánh này KHÔNG còn các option
-- ensure_installed / auto_install / highlight.enable trong setup(), và không tự
-- bật highlight. Phải tự cài parser và tự gọi vim.treesitter.start().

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
		vim.wo[0][0].foldmethod = "expr"
		vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
	end,
})

-- Rainbow delimiters
pcall(function()
	require("rainbow-delimiters.setup").setup()
end)

-- Context
pcall(function()
	require("treesitter-context").setup({
		enable = true,
		max_lines = 3,
	})
end)

-- Autotag
pcall(function()
	require("nvim-ts-autotag").setup({
		enable = true,
		disable = { "php" },
	})
end)
