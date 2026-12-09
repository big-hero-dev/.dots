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
-- General
----------------------------------------------------------------------
vim.lsp.config("*", {
	capabilities = require("blink.cmp").get_lsp_capabilities(),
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

		-- ruff chỉ nên lo lint/format, để pyright lo hover
		if client.name == "ruff" then
			client.server_capabilities.hoverProvider = false
		end

		vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = bufnr, desc = "Go to definition" })
		vim.keymap.set({ "n", "x" }, "<leader>ta", vim.lsp.buf.code_action, { buffer = bufnr, desc = "Code Action" })

		if client:supports_method("textDocument/inlayHint") then
			vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
		end

		local float_group = vim.api.nvim_create_augroup("lsp_diag_float_" .. bufnr, { clear = true })
		vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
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

----------------------------------------------------------------------
-- Server configs
----------------------------------------------------------------------
vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			format = { enable = false },
			diagnostics = {
				globals = { "vim" },
				disable = { "missing-fields" },
			},
			runtime = { version = "LuaJIT" },
			workspace = {
				checkThirdParty = false,
				library = { vim.env.VIMRUNTIME, vim.fn.stdpath("config") },
			},
			hint = { enable = true },
			telemetry = { enable = false },
		},
	},
})

vim.lsp.config("intelephense", {
	settings = {
		intelephense = {
			storagePath = vim.fn.stdpath("cache") .. "/intelephense",
			files = { maxSize = 5000000 },
		},
	},
})

vim.lsp.config("ts_ls", {
	init_options = {
		preferences = {
			includeInlayParameterNameHints = "all",
			includeInlayFunctionParameterTypeHints = true,
			includeInlayVariableTypeHints = true,
			includeInlayPropertyDeclarationTypeHints = true,
			includeInlayFunctionLikeReturnTypeHints = true,
		},
	},
})

local function get_python_path(root_dir)
	-- 1. venv đang được activate
	if vim.env.VIRTUAL_ENV then
		return vim.env.VIRTUAL_ENV .. "/bin/python"
	end
	-- 2. .venv / venv nằm trong project
	if root_dir then
		for _, name in ipairs({ ".venv", "venv" }) do
			local path = root_dir .. "/" .. name .. "/bin/python"
			if vim.uv.fs_stat(path) then
				return path
			end
		end
	end
	-- 3. fallback
	local py = vim.fn.exepath("python3")
	return py ~= "" and py or "python"
end

vim.lsp.config("pyright", {
	before_init = function(_, config)
		config.settings = config.settings or {}
		config.settings.python = config.settings.python or {}
		config.settings.python.pythonPath = get_python_path(config.root_dir)
	end,
	settings = {
		pyright = {
			disableOrganizeImports = true,
		},
		python = {
			analysis = {
				autoSearchPaths = true,
				useLibraryCodeForTypes = true,
				diagnosticMode = "openFilesOnly",
				typeCheckingMode = "standard",
				diagnosticSeverityOverrides = {
					reportUnusedImport = "none",
					reportUnusedVariable = "none",
				},
			},
		},
	},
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
	update_in_insert = true,
	severity_sort = true,
})

-- Endhints
pcall(function()
	require("lsp-endhints").setup()
end)
