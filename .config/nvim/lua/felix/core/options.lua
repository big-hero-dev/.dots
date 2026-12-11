---@diagnostic disable: param-type-mismatch
local g = vim.g

-- Disable unused providers (reduce startup time)
g.loaded_perl_provider = 0
g.loaded_ruby_provider = 0
g.loaded_node_provider = 0
g.loaded_python3_provider = 0

if vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-copy") == 1 then
	g.clipboard = {
		name = "wl-clipboard",
		copy = {
			["+"] = { "wl-copy", "--type", "text/plain" },
			["*"] = { "wl-copy", "--primary", "--type", "text/plain" },
		},
		paste = {
			["+"] = { "wl-paste", "--no-newline" },
			["*"] = { "wl-paste", "--no-newline", "--primary" },
		},
		cache_enabled = 1,
	}
end

vim.schedule(function()
	vim.opt.clipboard = "unnamedplus"
end)

-- Global
g.editorconfig = false
g.border = "rounded"
vim.o.winborder = g.border
g.toggle_colemark = true

-- UI
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.cmdheight = 0
vim.opt.laststatus = 3
vim.opt.showtabline = 2
vim.opt.showmode = false
vim.opt.showcmdloc = "statusline"
vim.opt.pumheight = 10
vim.opt.winblend = 0
vim.opt.title = true
vim.opt.list = true
vim.opt.listchars = { eol = "", tab = " ", trail = "·" }
vim.opt.fillchars = {
	fold = " ",
	eob = " ",
	diff = "∙",
	msgsep = "‾",
}
vim.opt.foldcolumn = "1"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true
vim.opt.foldtext = ""
vim.opt.conceallevel = 2

-- Behavior
vim.opt.mouse = "a"
vim.opt.wrap = false
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.scrolljump = 5
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.splitkeep = "cursor"
vim.opt.timeoutlen = 400
vim.opt.updatetime = 250
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.shortmess:append("c")
vim.opt.backspace = "indent,eol,start"
vim.opt.isfname:append("@-@")
vim.opt.iskeyword:append("-")
vim.opt.matchpairs = "(:),{:},[:],<:>"

-- Indent
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = false
vim.opt.autoindent = true
vim.opt.smartindent = true

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = false
vim.opt.incsearch = true

-- Files
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undofile = true
vim.opt.undodir = vim.fn.stdpath("data") .. "/undodir"
vim.fn.mkdir(vim.opt.undodir:get()[1], "p")
vim.opt.viewoptions = { "cursor", "folds" }

-- Cursor
vim.opt.guicursor = {
	"n-v-c:block",
	"i-ci-ve:ver25",
	"r-cr:hor20",
}

-- Wildmenu
vim.opt.wildmenu = true
vim.opt.wildmode = { "longest:full", "full" }
vim.opt.wildignorecase = true
vim.opt.visualbell = false
vim.opt.ruler = false
