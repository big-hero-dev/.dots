-- Rainbow brackets via blink.pairs (own parser, independent of treesitter queries)
vim.pack.add({
	"https://github.com/saghen/blink.lib",
	{ src = "https://github.com/saghen/blink.pairs", version = vim.version.range("*") },
})

local pairs_ = require("blink.pairs")
-- Fetch prebuilt binary (skin if already to date)
local ok, err = pairs_.download():pwait(60000)
if not ok then
	vim.notify("blink.pairs: không tải được binary\n" .. tostring(err), vim.log.levels.ERROR)
	return
end

pairs_.setup({
	mappings = { enabled = false },
	highlights = { enabled = true },
})
