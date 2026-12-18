local function hi(group, opts)
	opts = opts or {}
	local guifg = opts.guifg or "NONE"
	local guibg = opts.guibg or "NONE"
	local guisp = opts.guisp or "NONE"
	local gui = opts.gui or "NONE"
	local ctermfg = opts.ctermfg or "NONE"
	local ctermbg = opts.ctermbg or "NONE"
	local cterm = opts.cterm or "NONE"

	vim.cmd(
		string.format(
			"hi! %s guifg=%s guibg=%s guisp=%s gui=%s ctermfg=%s ctermbg=%s cterm=%s",
			group,
			guifg,
			guibg,
			guisp,
			gui,
			ctermfg,
			ctermbg,
			cterm
		)
	)
end

local function link(from, to)
	vim.cmd(string.format("hi! link %s %s", from, to))
end

vim.cmd("set termguicolors")
vim.cmd('let g:colors_name = "brutal-monochrome"')
vim.cmd("set background=dark")

-- PALETTE
local p = {
	bg = "#1a1a1a",
	fg = "#c0c0c0", -- единственный цвет кода
	elevated = "#262626",
	subtle = "#333333",
	muted = "#585858",
	noise = "#222222",

	add = "#416241",
	remove = "#722529",
	change = "#1d2b3a",
	change_text = "#2d4560",

	visual = "#444444",
	cursor = "#c0c0c0",
	error = "#af5f5f",
	search = "#0087af",
}

-- BASE GROUPS
hi("Normal", { guifg = p.fg, guibg = p.bg })
hi("CursorLine", { guibg = p.subtle })
hi("CursorLineNr", { guifg = p.fg, guibg = p.subtle })
hi("ColorColumn", { guibg = p.subtle })
hi("LineNr", { guifg = p.muted })
hi("FoldColumn", { guifg = p.muted })
hi("Folded", { guifg = p.muted, guibg = p.bg })
hi("EndOfBuffer", { guifg = p.muted })
hi("Conceal", { guifg = p.muted })
hi("NonText", { guifg = p.noise })
hi("SpecialKey", { guifg = p.noise, gui = "bold" })

-- Никаких bold/italic/underline для типов, функций, переменных.
hi("Comment", { guifg = p.fg })
hi("Keyword", { guifg = p.fg })
hi("Statement", { guifg = p.fg })
hi("Function", { guifg = p.fg })
hi("Identifier", { guifg = p.fg })
hi("Type", { guifg = p.fg })
hi("Typedef", { guifg = p.fg })
hi("StorageClass", { guifg = p.fg })
hi("Structure", { guifg = p.fg })
hi("Constant", { guifg = p.fg })
hi("String", { guifg = p.fg })
hi("Number", { guifg = p.fg })
hi("Boolean", { guifg = p.fg })
hi("Float", { guifg = p.fg })
hi("Character", { guifg = p.fg })
hi("PreProc", { guifg = p.fg })
hi("Include", { guifg = p.fg })
hi("Define", { guifg = p.fg })
hi("Macro", { guifg = p.fg })
hi("PreCondit", { guifg = p.fg })
hi("Special", { guifg = p.fg })
hi("SpecialChar", { guifg = p.fg })
hi("Tag", { guifg = p.fg })
hi("Delimiter", { guifg = p.fg })
hi("SpecialComment", { guifg = p.fg })
hi("Underlined", { guifg = p.fg })
hi("Ignore", { guifg = p.fg })
hi("Operator", { guifg = p.fg })

-- Oil
hi("OilDir", { guifg = p.fg })

-- TREESITTER LINKS (всё ведёт в базовые группы, которые выше равны p.fg)
link("@function", "Function")
link("@function.call", "Function")
link("@function.builtin", "Function")
link("@function.method", "Function")
link("@function.method.call", "Function")
link("@type", "Type")
link("@type.builtin", "Type")
link("@type.definition", "Type")
link("@type.annotation", "Type")
link("@type.annotation.builtin", "Type")
link("@type.annotation.definition", "Type")

for _, lang in ipairs({ "javascript", "javascriptreact", "jsx", "typescript", "typescriptreact", "tsx" }) do
	hi("@type." .. lang, { guifg = p.fg })
	hi("@type.builtin." .. lang, { guifg = p.fg })
	hi("@type.definition." .. lang, { guifg = p.fg })
	hi("@type.annotation." .. lang, { guifg = p.fg })
	hi("@type.annotation.builtin." .. lang, { guifg = p.fg })
	hi("@type.annotation.definition." .. lang, { guifg = p.fg })
	hi("@tag.attribute." .. lang, { guifg = p.fg })
end

link("@keyword", "Keyword")
link("@keyword.return", "Keyword")
link("@keyword.function", "Keyword")
link("@keyword.operator", "Keyword")
link("@keyword.import", "Keyword")
link("@keyword.type", "Keyword")
link("@keyword.modifier", "Keyword")
link("@keyword.repeat", "Keyword")
link("@keyword.conditional", "Keyword")
link("@keyword.exception", "Keyword")
link("@comment", "Comment")
link("@comment.documentation", "Comment")
link("@variable", "Identifier")
link("@variable.parameter", "Identifier")
link("@variable.member", "Identifier")
link("@constant", "Constant")
link("@constant.builtin", "Constant")
link("@string", "String")
link("@string.documentation", "String")
link("@string.regexp", "String")
link("@string.escape", "String")
link("@string.special", "String")
link("@string.special.symbol", "String")
link("@string.special.url", "String")
link("@string.special.path", "String")
link("@character", "Character")
link("@character.special", "Character")
link("@number", "Number")
link("@number.float", "Number")
link("@boolean", "Boolean")
link("@operator", "Operator")
link("@punctuation.delimiter", "Delimiter")
link("@punctuation.bracket", "Delimiter")
link("@tag", "Tag")
link("@tag.attribute", "Type")

-- SEARCH AND VISUAL
hi("Search", { guifg = p.search, guibg = p.bg, gui = "reverse" })
hi("IncSearch", { guifg = p.visual, guibg = p.bg, gui = "reverse" })
hi("CurSearch", { guifg = p.visual, guibg = p.bg, gui = "reverse" })
hi("Visual", { guifg = p.fg, guibg = p.visual })
hi("VisualNOS", { guibg = p.subtle })

-- DIFF
hi("DiffAdd", { guibg = p.add })
hi("DiffDelete", { guibg = p.remove })
hi("DiffChange", { guibg = p.change })
hi("DiffText", { guibg = p.change_text })
link("@diff.plus", "DiffAdd")
link("@diff.minus", "DiffDelete")
link("@diff.delta", "DiffChange")
link("diffAdded", "DiffAdd")
link("diffRemoved", "DiffDelete")

-- ORG
hi("OrgHeadlineLevel1", { guifg = p.fg, guibg = p.change_text })
hi("OrgHeadlineLevel2", { guifg = p.fg, guibg = p.add })
hi("OrgHeadlineLevel3", { guifg = p.fg, guibg = p.change })
hi("OrgHeadlineLevel4", { guifg = p.fg, guibg = p.remove })
hi("OrgHeadlineLevel5", { guifg = p.fg, guibg = p.elevated })
hi("OrgHeadlineLevel6", { guifg = p.fg, guibg = p.subtle })
hi("OrgHeadlineLevel7", { guifg = p.fg, guibg = p.change_text })
hi("OrgHeadlineLevel8", { guifg = p.fg, guibg = p.elevated })
vim.cmd("highlight clear OrgTodo")
vim.cmd("highlight clear OrgDone")
hi("OrgTodo", { guifg = p.search, guibg = "NONE" })
hi("OrgDone", { guifg = p.muted, guibg = "NONE" })

-- UI ELEMENTS (MiniStatusline)
hi("MiniStatuslineFilename", { guifg = p.fg, guibg = p.elevated })
hi("MiniStatuslineDevinfo", { guifg = p.fg, guibg = p.elevated })
hi("MiniStatuslineMode", { guifg = p.bg, guibg = p.fg })
hi("MiniStatuslineModeNormal", { guifg = p.bg, guibg = p.search })
hi("MiniStatuslineModeInsert", { guifg = p.bg, guibg = p.muted })
hi("MiniStatuslineModeVisual", { guifg = p.bg, guibg = p.visual })
hi("MiniStatuslineModeReplace", { guifg = p.bg, guibg = p.subtle })
hi("MiniStatuslineModeCommand", { guifg = p.bg, guibg = p.muted })
hi("MiniStatuslineModeOther", { guifg = p.bg, guibg = p.muted })
hi("WinSeparator", { guifg = p.muted, guibg = p.bg })

-- FLOATS & POPUP MENU
hi("NormalFloat", { guifg = p.fg, guibg = p.elevated })
hi("Pmenu", { guifg = p.fg, guibg = p.elevated })
hi("PmenuSel", { guifg = p.bg, guibg = p.fg })
hi("PmenuExtra", { guifg = p.fg, guibg = p.elevated })
hi("PmenuExtraSel", { guifg = p.bg, guibg = p.fg })
hi("PmenuKind", { guifg = p.fg, guibg = p.elevated })
hi("PmenuKindSel", { guifg = p.bg, guibg = p.fg })
hi("PmenuSbar", { guibg = p.subtle })
hi("PmenuThumb", { guibg = p.muted })

-- MISC UI
hi("WildMenu", { guifg = p.search, guibg = p.bg })
hi("Directory", { guifg = p.fg })
hi("Title", { guifg = p.fg })
hi("Question", { guifg = p.fg })
hi("MoreMsg", { guifg = p.fg })
hi("ModeMsg", { guifg = p.fg })

-- MATCH AND SPELL
hi("MatchParen", { guifg = p.fg, guibg = p.visual })
hi("SpellBad", { guisp = p.error, gui = "undercurl" })
hi("SpellCap", { guisp = p.error, gui = "undercurl" })
hi("SpellLocal", { guisp = p.error, gui = "undercurl" })
hi("SpellRare", { guisp = p.error, gui = "undercurl" })

-- ERROR AND TODO
hi("Error", { guifg = p.error, guibg = p.bg, gui = "reverse" })
hi("ErrorMsg", { guibg = p.error })
hi("WarningMsg", { guifg = p.fg })
hi("Todo", { guifg = p.search, gui = "reverse" })

-- DIAGNOSTICS
hi("DiagnosticError", { guifg = p.error })
hi("DiagnosticUnderlineError", { guisp = p.error, gui = "undercurl" })
hi("DiagnosticVirtualTextError", { guifg = p.error })
hi("DiagnosticFloatingError", { guifg = p.error })
link("DiagnosticSignError", "DiagnosticError")

hi("DiagnosticWarn", { guisp = p.muted })
hi("DiagnosticInfo", { guisp = p.muted })
hi("DiagnosticHint", { guisp = p.muted })
hi("DiagnosticOk", { guisp = p.muted })

hi("DiagnosticVirtualTextWarn", { guifg = p.muted })
hi("DiagnosticVirtualTextInfo", { guifg = p.muted })
hi("DiagnosticVirtualTextHint", { guifg = p.muted })
hi("DiagnosticVirtualTextOk", { guifg = p.muted })

hi("DiagnosticUnderlineWarn", { guisp = p.muted, gui = "undercurl" })
hi("DiagnosticUnderlineInfo", { guisp = p.muted, gui = "undercurl" })
hi("DiagnosticUnderlineHint", { guisp = p.muted, gui = "undercurl" })
hi("DiagnosticUnderlineOk", { guisp = p.muted, gui = "undercurl" })

link("DiagnosticSignWarn", "DiagnosticWarn")
link("DiagnosticSignInfo", "DiagnosticInfo")
link("DiagnosticSignHint", "DiagnosticHint")
link("DiagnosticSignOk", "DiagnosticOk")

-- CURSOR & SIGNS
hi("Cursor", { guibg = p.cursor })
hi("SignColumn", { guifg = p.fg })
hi("LineNr", { guifg = p.muted })

-- QUICKFIX
hi("QuickFixLine", { guifg = p.search, gui = "reverse" })
hi("qfFileName", { guifg = p.fg })

-- FUGITIVE
link("fugitiveStagedHeading", "Include")
link("fugitiveUnstagedHeading", "Macro")
link("fugitiveUntrackedHeading", "PreCondit")
link("fugitiveStagedModifier", "Typedef")
link("fugitiveUnstagedModifier", "Structure")
link("fugitiveUntrackedModifier", "StorageClass")
link("fugitiveHeader", "Label")
link("fugitiveHelpHeader", "fugitiveHeader")
link("fugitiveHelpTag", "Tag")
link("fugitiveHash", "Identifier")
link("fugitiveSymbolicRef", "Function")
link("fugitiveCount", "Number")
link("fugitiveInstruction", "Type")
link("fugitiveStop", "Function")

-- MISC LINKS
link("Added", "Normal")
link("Changed", "Normal")
link("Removed", "Normal")
link("Boolean", "Constant")
link("Character", "Constant")
link("Float", "Constant")
link("Number", "Constant")
link("String", "Constant")
link("Conditional", "Statement")
link("Repeat", "Statement")
link("Label", "Statement")
link("Operator", "Statement")
link("Exception", "Statement")
link("Debug", "Special")
link("define", "PreProc")
link("include", "PreProc")

-- SNACKS PICKER
hi("SnacksPickerFile", { guifg = p.fg })
hi("SnacksPickerDir", { guifg = p.muted })
hi("SnacksPickerDirectory", { guifg = p.fg })
hi("SnacksLazygitSelected", { guibg = p.muted, guifg = p.bg })
hi("SnacksLazygitCursor", { guibg = p.visual, guifg = p.bg })
