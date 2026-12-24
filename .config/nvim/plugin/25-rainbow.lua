-- Màu ngoặc bằng blink.pairs (parser riêng, không phụ thuộc query treesitter)
vim.pack.add({
	"https://github.com/saghen/blink.lib",
	{ src = "https://github.com/saghen/blink.pairs", version = vim.version.range("*") },
})

local pairs_ = require("blink.pairs")
-- Tải binary dựng sẵn (bỏ qua nếu đã đúng phiên bản)
local ok, err = pairs_.download():pwait(60000)
if not ok then
	vim.notify("blink.pairs: không tải được binary\n" .. tostring(err), vim.log.levels.ERROR)
	return
end

pairs_.setup({
	mappings = { enabled = false }, -- tự đóng ngoặc vẫn do mini.pairs lo
	highlights = { enabled = true },
})
