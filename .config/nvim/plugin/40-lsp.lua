-- Config riêng của từng server nằm ở after/lsp/<tên>.lua
vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/chrisgrieser/nvim-lsp-endhints",
	"https://github.com/folke/trouble.nvim",
})

require("mason").setup()

local servers = {
	"lua_ls",
	"ts_ls",
	"html",
	"cssls",
	"jsonls",
	"dockerls",
	"intelephense",
	"pyright",
	"ruff",
}

require("mason-lspconfig").setup({
	ensure_installed = servers,
	automatic_enable = false,
})

----------------------------------------------------------------------
-- LspAttach: chạy 1 lần cho mỗi (client, buffer), thay cho on_attach lặp ở từng server
----------------------------------------------------------------------
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp_attach", { clear = true }),
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		local bufnr = args.buf
		if not client then
			return
		end

		vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = bufnr, desc = "Go to definition" })
		vim.keymap.set({ "n", "x" }, "<leader>ta", vim.lsp.buf.code_action, { buffer = bufnr, desc = "Code Action" })

		if client:supports_method("textDocument/inlayHint") then
			vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
		end

		local float_group = vim.api.nvim_create_augroup("lsp_diag_float_" .. bufnr, { clear = true })
		vim.api.nvim_create_autocmd("CursorHold", {
			group = float_group,
			buffer = bufnr,
			callback = function()
				vim.diagnostic.open_float({
					focusable = false,
					close_events = { "CursorMoved", "CursorMovedI", "BufLeave", "InsertEnter" },
					source = "if_many",
					prefix = " ",
					scope = "cursor",
				})
			end,
		})

		-- Document highlight
		if client:supports_method("textDocument/documentHighlight") then
			local hl_group = vim.api.nvim_create_augroup("lsp_doc_highlight_" .. bufnr, { clear = true })
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				group = hl_group,
				buffer = bufnr,
				callback = vim.lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd("CursorMoved", {
				group = hl_group,
				buffer = bufnr,
				callback = vim.lsp.buf.clear_references,
			})
		end
	end,
})

vim.lsp.enable(servers)

----------------------------------------------------------------------
-- Diagnostics
----------------------------------------------------------------------
vim.diagnostic.config({
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = " ",
			[vim.diagnostic.severity.WARN] = " ",
			[vim.diagnostic.severity.HINT] = "󰌵 ",
			[vim.diagnostic.severity.INFO] = " ",
		},
	},
	virtual_text = true,
	underline = true,
	update_in_insert = false,
	severity_sort = true,
})

-- Endhints
require("lsp-endhints").setup()

----------------------------------------------------------------------
-- Trouble
----------------------------------------------------------------------
require("trouble").setup({
	auto_close = true,
	focus = true,
})

local map = vim.keymap.set

map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics" })
map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Buffer Diagnostics" })
map("n", "<leader>td", "<cmd>Trouble lsp_definitions toggle<cr>", { desc = "Definitions" })
map("n", "<leader>tr", "<cmd>Trouble lsp_references toggle<cr>", { desc = "References" })
map("n", "<leader>ti", "<cmd>Trouble lsp_implementations toggle<cr>", { desc = "Implementations" })
map("n", "<leader>tt", "<cmd>Trouble lsp_type_definitions toggle<cr>", { desc = "Type definitions" })
map("n", "<leader>ts", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols" })
map("n", "<leader>tL", "<cmd>Trouble loclist toggle<cr>", { desc = "Location list" })
map("n", "<leader>tQ", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix list" })

map("n", "[q", function()
	if require("trouble").is_open() then
		require("trouble").prev({ skip_groups = true, jump = true })
	else
		pcall(vim.cmd.cprev)
	end
end, { desc = "Prev trouble/qf" })

map("n", "]q", function()
	if require("trouble").is_open() then
		require("trouble").next({ skip_groups = true, jump = true })
	else
		pcall(vim.cmd.cnext)
	end
end, { desc = "Next trouble/qf" })
