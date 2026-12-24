---@type vim.lsp.Config
return {
	settings = {
		intelephense = {
			storagePath = vim.fn.stdpath("cache") .. "/intelephense",
			files = { maxSize = 5000000 },
		},
	},
}
