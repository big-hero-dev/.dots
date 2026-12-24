vim.pack.add({ "https://github.com/stevearc/conform.nvim" })

require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		javascript = { "prettier" },
		typescript = { "prettier" },
		javascriptreact = { "prettier" },
		typescriptreact = { "prettier" },
		html = { "prettier" },
		css = { "prettier" },
		php = { "php-cs-fixer" },
	},
	formatters = {
		["php-cs-fixer"] = {
			command = vim.fn.stdpath("data") .. "/mason/bin/php-cs-fixer",
			env = { PHP_CS_FIXER_IGNORE_ENV = "1" },
			args = { "fix", "--rules=@PSR12", "--no-interaction", "--using-cache=no", "$FILENAME" },
			stdin = false,
			exit_codes = { 0, 1 },
		},
	},
	-- Thay cho autocmd BufWritePre tự viết: conform xử lý sẵn, kèm điều kiện bỏ qua
	format_on_save = function(bufnr)
		if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat or vim.b[bufnr].large_file then
			return nil
		end
		return { timeout_ms = 3000, lsp_format = "fallback" }
	end,
})

-- :FormatToggle  (toàn cục)  /  :FormatToggle!  (chỉ buffer hiện tại)
vim.api.nvim_create_user_command("FormatToggle", function(args)
	local scope = args.bang and vim.b or vim.g
	scope.disable_autoformat = not scope.disable_autoformat
	vim.notify(
		(args.bang and "Buffer" or "Global") .. " autoformat: " .. (scope.disable_autoformat and "OFF" or "ON")
	)
end, { bang = true, desc = "Toggle format on save" })

vim.keymap.set("n", "<leader>f", function()
	require("conform").format({ async = true, lsp_format = "fallback", timeout_ms = 3000 })
end, { desc = "Format code" })
