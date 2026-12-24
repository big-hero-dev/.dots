---@type vim.lsp.Config
return {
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
}
