-- Build-hook and command manager plugin; muse be called before every vim.pack.add()
vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("pack_hooks", { clear = true }),
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if kind ~= "install" and kind ~= "update" then
			return
		end

		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.schedule(function()
				vim.cmd("TSUpdate")
			end)
		elseif name == "peek.nvim" then
			local res = vim.system({ "deno", "task", "--quiet", "build:fast" }, { cwd = ev.data.path }):wait()
			if res.code ~= 0 then
				vim.notify("peek.nvim: build lỗi\n" .. res.stderr, vim.log.levels.ERROR)
			end
		end
	end,
})

vim.keymap.set("n", "<leader>U", function()
	vim.pack.update()
end, { desc = "Pack update" })

-- All plugins are declared with vim.pack.add on startup,
-- so any inactive plugin must have been removed from the config.
vim.keymap.set("n", "<leader>pc", function()
	local unused = vim.iter(vim.pack.get())
		:filter(function(p)
			return not p.active
		end)
		:map(function(p)
			return p.spec.name
		end)
		:totable()

	if #unused == 0 then
		vim.notify("No unused plugins")
	elseif vim.fn.confirm("Delete: " .. table.concat(unused, ", "), "&Yes\n&No", 2) == 1 then
		vim.pack.del(unused)
	end
end, { desc = "Pack clean" })
