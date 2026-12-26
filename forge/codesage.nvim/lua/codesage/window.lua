local M = {}
local api = vim.api
M.positions = { "float", "right", "bottom", "left", "top" }

function M.open(buf, opts, title)
	local pos = opts.position
	if pos ~= "float" then
		local direction = { top = "above", bottom = "below" }
		local split = { split = direction[pos] or pos, win = -1 }
		if pos == "left" or pos == "right" then
			split.width = math.max(1, math.floor(vim.o.columns * opts.split_size))
		else
			split.height = math.max(1, math.floor(vim.o.lines * opts.split_size))
		end
		local win = api.nvim_open_win(buf, true, split)
		vim.wo[win].winbar = title:gsub("%%", "%%%%")
		return win
	end

	local width = math.max(1, math.floor(vim.o.columns * opts.width))
	local height = math.max(1, math.floor(vim.o.lines * opts.height))
	return api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height - 2) / 2),
		col = math.floor((vim.o.columns - width - 2) / 2),
		style = "minimal",
		border = opts.border,
		title = title,
		title_pos = "center",
	})
end

return M
