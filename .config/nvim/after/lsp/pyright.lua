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

---@type vim.lsp.Config
return {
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
}
