local M = {}

-- Root detection markers
local root_patterns = { ".git", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" }

local function get_cwd()
	return vim.uv.cwd() or vim.fn.getcwd()
end

local function normalize(path)
	if path:sub(1, 1) == "~" then
		path = vim.fn.expand(path)
	end

	path = vim.uv.fs_realpath(path) or path

	-- Bọc ngoặc để chỉ trả về 1 giá trị (gsub trả về cả số lần thay)
	return (path:gsub("/$", ""))
end

local function get_root()
	local root = vim.fs.root(0, root_patterns)
	return normalize(root or get_cwd())
end

--- Copy dòng [start_line, end_line] thành markdown codeblock kèm filename/line.
--- Gọi từ keymap Visual (xem <leader>yc trong keymaps.lua).
function M.copy_as_codeblock(start_line, end_line)
	local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

	local filepath = vim.api.nvim_buf_get_name(0)
	if filepath == "" then
		vim.notify("Buffer has no file name", vim.log.levels.WARN)
		return
	end

	local root = get_root()
	-- File nằm ngoài root dự án thì dùng đường dẫn dạng ~/...
	local relative = vim.startswith(filepath, root .. "/") and filepath:sub(#root + 2)
		or vim.fn.fnamemodify(filepath, ":~")
	local ft_to_lang = {
		typescriptreact = "tsx",
		javascriptreact = "jsx",
		typescript = "ts",
		javascript = "js",
	}
	local lang = ft_to_lang[vim.bo.filetype] or vim.bo.filetype

	local result = { "```" .. lang .. ' filename="' .. relative .. '" line=' .. start_line }
	vim.list_extend(result, lines)
	table.insert(result, "```")

	vim.fn.setreg("+", table.concat(result, "\n"))
	vim.notify("Copied " .. #lines .. " line(s) as codeblock", vim.log.levels.INFO)
end

local function file_exists(filepath)
	local stat = vim.uv.fs_stat(filepath)
	return stat ~= nil and stat.type == "file"
end

function M.open_package_json()
	local root = get_root()
	local package_json = root .. "/package.json"

	if not file_exists(package_json) then
		vim.notify("package.json not found in project root: " .. root, vim.log.levels.WARN)
		return
	end

	local width = math.floor(vim.o.columns * 0.8)
	local height = math.floor(vim.o.lines * 0.8)

	local buf = vim.fn.bufadd(package_json)
	vim.fn.bufload(buf)

	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		col = math.floor((vim.o.columns - width) / 2),
		row = math.floor((vim.o.lines - height) / 2),
		style = "minimal",
		border = "rounded",
		title = " package.json ",
		title_pos = "center",
	})

	vim.wo[win].winblend = 0
	vim.wo[win].cursorline = true

	local close = function()
		if vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_close(win, true)
		end
	end
	vim.keymap.set("n", "q", close, { buffer = buf, silent = true })
	vim.keymap.set("n", "<Esc>", close, { buffer = buf, silent = true })
end

function M.delete_hidden_buffers()
	local visible_bufs = {}
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		visible_bufs[vim.api.nvim_win_get_buf(win)] = true
	end

	local deleted = 0
	local skipped = 0
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.bo[buf].buflisted and not visible_bufs[buf] then
			if vim.bo[buf].modified then
				skipped = skipped + 1
			else
				vim.api.nvim_buf_delete(buf, {})
				deleted = deleted + 1
			end
		end
	end

	local msg = "Deleted " .. deleted .. " hidden buffer" .. (deleted == 1 and "" or "s")
	if skipped > 0 then
		msg = msg .. " (" .. skipped .. " skipped, unsaved changes)"
	end

	vim.notify(msg, vim.log.levels.INFO)
end

function M.yank_relative_path_with_line()
	local path = vim.fn.expand("%:.") .. "#L" .. vim.fn.line(".")
	vim.fn.setreg("+", path)
	vim.notify("Yanked: " .. path, vim.log.levels.INFO)
end

function M.yank_absolute_path_with_line()
	local path = vim.fn.expand("%:p") .. "#L" .. vim.fn.line(".")
	vim.fn.setreg("+", path)
	vim.notify("Yanked: " .. path, vim.log.levels.INFO)
end

return M
