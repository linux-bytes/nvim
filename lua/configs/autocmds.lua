-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here

vim.o.autoindent = true
vim.o.smartindent = true

local function plantuml_2_pdf()
	local filename = vim.fn.expand('%:p')
	local basename = vim.fn.expand('%:p:r')

	-- 生成 SVG
	vim.cmd('!plantuml -tsvg ' .. vim.fn.shellescape(filename))

	-- 转换为 PDF
	vim.cmd('!rsvg-convert -f pdf -o ' .. vim.fn.shellescape(basename .. '.pdf') .. ' ' .. vim.fn.shellescape(basename .. '.svg'))

	-- 删除临时 SVG 文件
	vim.cmd('!rm ' .. vim.fn.shellescape(basename .. '.svg'))
end

-- wrap and check for spell in text filetypes
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "c", "h", "cpp" },
	callback = function()
		vim.opt_local.tabstop	  = 8
		vim.opt_local.softtabstop = 8
		vim.opt_local.shiftwidth  = 8
		vim.opt_local.textwidth   = 80
		vim.opt_local.expandtab	  = false
		vim.opt_local.autoindent  = true
		vim.opt_local.wrap	  = false
		vim.opt_local.spell	  = true

		vim.opt_local.formatoptions="mMcroql"
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "python",
	callback = function()
		vim.bo.expandtab = true
		vim.bo.tabstop = 4
		vim.bo.shiftwidth = 4
		vim.bo.softtabstop = 4
	end
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "make" },
	callback = function()
		vim.opt_local.iskeyword:append({'-'})
	end,
})

vim.api.nvim_create_autocmd('FileType', {
	pattern = 'plantuml',
	callback = function()
		-- F5 映射到 :make
		vim.keymap.set('n', '<F5>', ':make<CR>', {
			buffer = true,
			silent = true,
			noremap = true,
			desc = 'Execute PlantUML compilation'
		})

		-- F6 映射到 PDF 生成函数
		vim.keymap.set('n', '<F6>', function() plantuml_2_pdf() end, {
			buffer = true,
			silent = true,
			noremap = true,
			desc = 'Generate PlantUML PDF'
		})
	end
})

local function send_osc1337(data)
       local text = "\027]1337;SetUserVar=nvim=" .. vim.base64.encode(vim.json.encode(data)) .. "\007"
       if vim.env.TMUX then
               text = "\027Ptmux;\027" .. text .. "\027\\"
       end
       io.stdout:write(text)
       io.stdout:flush()
end

vim.api.nvim_create_autocmd('InsertEnter', {
       pattern = '*',
       callback = function()
               send_osc1337({ event = "InsertEnter" })
       end
})

-- 只要进入普通模式或命令行模式，就切回英文
-- （覆盖 <Esc>、<C-[>、<C-c>、: / ?、visual 退出等所有路径）
vim.api.nvim_create_autocmd('ModeChanged', {
       pattern = { '*:n', '*:c' },
       callback = function()
               send_osc1337({
                       event = "ModeChanged",
                       from = vim.v.event.old_mode,
                       to = vim.v.event.new_mode,
                       action = "SwitchIMToEN",
               })
       end
})

-- 回到 Neovim 且处于普通模式时，确保输入法切回英文
vim.api.nvim_create_autocmd('FocusGained', {
       callback = function()
               if vim.fn.mode():sub(1, 1) == 'n' then
                       send_osc1337({
                               event = "FocusGained",
                               action = "SwitchIMToEN",
                       })
               end
       end,
})
