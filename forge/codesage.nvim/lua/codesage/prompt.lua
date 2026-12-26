local M = {}
local api = vim.api

function M.selection(config)
	local anchor, cursor = vim.fn.getpos("v"), vim.fn.getpos(".")
	local region = { type = vim.fn.mode(), exclusive = vim.o.selection == "exclusive" }
	local lines = vim.fn.getregion(anchor, cursor, region)
	local ranges = vim.fn.getregionpos(anchor, cursor, region)
	vim.cmd.normal({ args = { vim.keycode("<Esc>") }, bang = true })

	local path = api.nvim_buf_get_name(0)
	local first, last = ranges[1][1][2], ranges[#ranges][2][2]
	local location = (path ~= "" and path or "[No Name]") .. ":" .. first
	if last ~= first then
		location = location .. "-" .. last
	end
	local code = "```" .. vim.bo.filetype .. "\n" .. table.concat(lines, "\n") .. "\n```"
	local info = { location = location, code = code, both = location .. "\n" .. code }
	local prompt = config.prompt
	local middle = prompt.middle:gsub("{codeinfo}", function() return info[config.codeinfo] end)
	local parts = { prompt.before, middle, prompt.after }
	return table.concat(vim.tbl_filter(function(s) return s ~= "" end, parts), "\n")
end

return M
