if pcall(require, "vim._core.ui2") then
	require("vim._core.ui2").enable({})
end

local has_display = vim.env.DISPLAY ~= nil or vim.env.WAYLAND_DISPLAY ~= nil
local is_tty = vim.env.TERM == "linux"
local is_tmux = vim.env.TMUX ~= nil
if not has_display and (is_tty or is_tmux) then
	vim.o.termguicolors = false
	vim.g.icons_enabled = false
	vim.g.have_nerd_font = false
else
	vim.o.termguicolors = true
	vim.g.icons_enabled = true
	vim.g.have_nerd_font = true
end

vim.cmd([[
  set keymap=russian-jcukenwin
  set iminsert=0
  set imsearch=0
]])
vim.opt.langmap = "ёй,цw,уe,кr,еt,нy,гu,шi,щo,зp,х[,ъ],"
	.. "фa,ыs,вd,аf,пg,рh,оj,лk,дl,ж\\;,э',"
	.. "яz,чx,сc,мv,иb,тn,ьm,ё`,"
	.. "ЙQ,ЦW,УE,КR,ЕT,НY,ГU,ШI,ЩO,ЗP,Х{,Ъ},"
	.. 'ФA,ЫS,ВD,АF,ПG,РH,ОJ,ЛK,ДL,Ж\\:,Э",'
	.. "ЯZ,ЧX,СC,МV,ИB,ТN,ЬM,Ё~"
vim.cmd("let g:netrw_liststyle = 3")

vim.opt.guicursor = "n-c:block-Cursor,v:block-CursorVisual,i:block-CursorInsert,r:block-CursorReplace"
-- Variants are derived from the active theme's Cursor color, not hardcoded.
-- Themes (e.g. gruber-darker) overwrite 'guicursor' themselves, so re-set it too.
local function mix(a, b, t)
	local f = function(x, y)
		return math.floor(x + (y - x) * t + 0.5)
	end
	local ar, ag, ab = bit.band(bit.rshift(a, 16), 255), bit.band(bit.rshift(a, 8), 255), bit.band(a, 255)
	local br, bg, bb = bit.band(bit.rshift(b, 16), 255), bit.band(bit.rshift(b, 8), 255), bit.band(b, 255)
	return bit.bor(bit.lshift(f(ar, br), 16), bit.lshift(f(ag, bg), 8), f(ab, bb))
end
local function cursor_hl()
	vim.opt.guicursor = "n-c:block-Cursor,v:block-CursorVisual,i:block-CursorInsert,r:block-CursorReplace"
	local base = vim.api.nvim_get_hl(0, { name = "Cursor" }).bg
	local normal = vim.api.nvim_get_hl(0, { name = "Normal" })
	base = base or normal.fg
	local bg = normal.bg or base
	if not base then
		return
	end
	local err = vim.api.nvim_get_hl(0, { name = "ErrorMsg" }).bg or bg
	vim.api.nvim_set_hl(0, "CursorInsert", { bg = mix(base, bg, 0.45) })
	vim.api.nvim_set_hl(0, "CursorReplace", { bg = mix(base, err, 0.5) })
	vim.api.nvim_set_hl(0, "CursorVisual", { bg = mix(base, normal.fg or base, 0.4) })
end
cursor_hl()
vim.api.nvim_create_autocmd("ColorScheme", { callback = cursor_hl })
