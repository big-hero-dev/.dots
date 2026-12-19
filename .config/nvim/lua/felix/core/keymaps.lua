local map = vim.keymap.set
local opts = { noremap = true, silent = true }

----------------------------------------------------------------------
-- Colemak layout
----------------------------------------------------------------------
local function clear_mappings()
	local modes = { "n", "v", "x" }
	local keys = { "n", "e", "i", "u", "U", "l" }
	for _, mode in ipairs(modes) do
		for _, key in ipairs(keys) do
			pcall(vim.keymap.del, mode, key, {})
		end
	end
end

local function active_layout()
	clear_mappings()
	if vim.g.toggle_colemark then
		local normal_mode_keys = {
			n = "j",
			e = "k",
			i = "l",
			u = "i",
			U = "I",
			l = "u",
		}
		for lhs, rhs in pairs(normal_mode_keys) do
			map({ "n", "v" }, lhs, rhs, opts)
		end
		map("x", "l", "u", opts)
	end
end

local function toggle_layout()
	vim.g.toggle_colemark = not vim.g.toggle_colemark
	active_layout()
end

map("n", "<leader>lc", toggle_layout, { desc = "Toggle Colemak layout" })

----------------------------------------------------------------------
-- General
----------------------------------------------------------------------
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit file" })

map("n", "+", "<C-a>", { desc = "Increment number" })
map("n", "-", "<C-x>", { desc = "Decrement number" })
map("n", "ss", ":split<Return>", { desc = "Horizontal split" })
map("n", "sv", ":vsplit<Return>", { desc = "Vertical split" })
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down centered" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up centered" })
map("n", "<C-a>", "gg<S-v>G", { desc = "Select all" })
map("n", "dw", 'vb"_d', { desc = "Delete a word backwards" })

----------------------------------------------------------------------
-- Search / Replace
----------------------------------------------------------------------
map("n", "<ESC>", "<cmd>noh<CR>", opts)
map("n", "m", "nzzzv", opts)
map("n", "M", "Nzzzv", opts)
map("n", "<leader>R", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word" })

----------------------------------------------------------------------
-- Command line
----------------------------------------------------------------------
map("c", "<C-e>", "<C-p>")

----------------------------------------------------------------------
-- Buffers
----------------------------------------------------------------------
map("n", "<Tab>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<CR>", { desc = "Prev buffer" })

----------------------------------------------------------------------
-- Misc
----------------------------------------------------------------------
map("n", "gx", function()
	vim.ui.open(vim.fn.expand("<cfile>"))
end, { desc = "Open link under cursor" })

map({ "n", "v" }, "s", "<Nop>")

map("t", "<C-x>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

map("n", "<leader>j", function()
	require("felix.core.utils").open_package_json()
end, { desc = "Open package.json in floating window" })

map("n", "<leader>bd", function()
	require("felix.core.utils").delete_hidden_buffers()
end, { desc = "Delete hidden buffers" })

map("n", "<leader>yf", function()
	require("felix.core.utils").yank_relative_path_with_line()
end, { desc = "Yank relative path with line number" })

map("n", "<leader>yp", function()
	require("felix.core.utils").yank_absolute_path_with_line()
end, { desc = "Yank absolute path with line number" })
map("x", "<leader>yc", function()
	-- Phải đọc vùng chọn khi còn đang ở Visual mode ('< và '> chưa được cập nhật)
	local first, last = vim.fn.line("v"), vim.fn.line(".")
	if first > last then
		first, last = last, first
	end
	vim.cmd("normal! \27")
	require("felix.core.utils").copy_as_codeblock(first, last)
end, { desc = "Copy selection as markdown codeblock" })

----------------------------------------------------------------------
-- Tmux-aware window navigation
----------------------------------------------------------------------
local function move(direction, tmux_flag)
	if vim.fn.mode() == "t" then
		vim.cmd("stopinsert")
	end

	local current = vim.api.nvim_get_current_win()
	vim.cmd("wincmd " .. direction)
	if vim.api.nvim_get_current_win() == current and vim.env.TMUX then
		vim.system({ "tmux", "select-pane", "-" .. tmux_flag })
	end
end

map({ "n", "t" }, "<C-Left>", function()
	move("h", "L")
end, opts)
map({ "n", "t" }, "<C-Down>", function()
	move("j", "D")
end, opts)
map({ "n", "t" }, "<C-Up>", function()
	move("k", "U")
end, opts)
map({ "n", "t" }, "<C-Right>", function()
	move("l", "R")
end, opts)

----------------------------------------------------------------------
-- Format
----------------------------------------------------------------------
map("n", "<Leader>f", function()
	local ok, conform = pcall(require, "conform")
	if ok then
		conform.format({
			async = true,
			lsp_format = "fallback",
			timeout_ms = 3000,
		})
	else
		vim.lsp.buf.format({ async = true })
	end
end, { desc = "Format code" })

-- Activate Colemak layout on startup
active_layout()
