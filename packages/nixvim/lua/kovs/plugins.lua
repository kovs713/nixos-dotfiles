require("auto-gnome-theme").setup({ theme = "brutal-monochrome" })

require("obs").setup({
	vault_home = "~/Documents/vault",
	vault_name = "vault",
	journal = {
		home = "~/Documents/vault/dailies",
		-- shortcut: date_provider only names today; other dates stay ISO, patch obs.nvim if all dates must use this format
		date_provider = function()
			return "daily note: " .. os.date("%d.%m.%Y")
		end,
		date_glob = "daily note: *",
	},
})

require("markdown-tools").setup({
	keymaps = {
		wrap_links = "<leader>mw",
		cycle_task = "<leader>mt",
		pdf = "<leader>mp",
		italic = "<leader>mi",
		bold = "<leader>mb",
		code = "<leader>mc",
		link = "<leader>ml",
	},
})

do
	local snacks = require("snacks")
	snacks.setup({
		scroll = { enabled = false },
		lazygit = {
			theme = {
				selectedLineBgColor = { bg = "SnacksLazygitSelected" },
				defaultFgColor = { fg = "Normal" },
				activeBorderColor = { fg = "MatchParen", bold = true },
				searchingActiveBorderColor = { fg = "MatchParen", bold = true },
			},
		},
		picker = {
			enabled = true,
			ui_select = true,
			hidden = true,
			ignored = true,
			matcher = { fuzzy = true, smartcase = true, ignorecase = true, frecency = true, cwd_bonus = true },
			layout = {
				preview = "main",
				layout = {
					backdrop = false,
					width = 40,
					min_width = 40,
					height = 0,
					position = "left",
					border = "none",
					box = "vertical",
					{
						win = "input",
						height = 1,
						border = "single",
						title = "{title} {live} {flags}",
						title_pos = "center",
					},
					{ win = "list", border = "none" },
					{ win = "preview", title = "{preview}", height = 0.4, border = "top" },
				},
			},
			exclude = { "/node_modules/*", "/dist/*", "/.git/*", "/.DS_Store/*", "/coverage/*" },
		},
		image = {
			enabled = true,
			formats = {
				"png",
				"jpg",
				"jpeg",
				"gif",
				"bmp",
				"webp",
				"tiff",
				"heic",
				"avif",
				"mp4",
				"mov",
				"avi",
				"mkv",
				"webm",
				"pdf",
			},
			force = false,
			doc = { enabled = true, inline = false, float = true, max_width = 50, max_height = 25, conceal = false },
			img_dirs = { "img", "images", "assets", "static", "public", "media", "attachments" },
			wo = {
				wrap = false,
				number = false,
				relativenumber = false,
				cursorcolumn = false,
				signcolumn = "no",
				foldcolumn = "0",
				list = false,
				spell = false,
				statuscolumn = "",
			},
			cache = vim.fn.stdpath("cache") .. "/snacks/image",
			debug = { request = false, convert = false, placement = false },
			env = {},
			convert = {
				notify = true,
				mermaid = function()
					local theme = vim.o.background == "light" and "neutral" or "dark"
					return { "-i", "{src}", "-o", "{file}", "-b", "transparent", "-t", theme, "-s", "{scale}" }
				end,
				magick = {
					default = { "{src}[0]", "-scale", "1920x1080>" },
					vector = { "-density", 192, "{src}[0]" },
					math = { "-density", 192, "{src}[0]", "-trim" },
					pdf = { "-density", 192, "{src}[0]", "-background", "white", "-alpha", "remove", "-trim" },
				},
			},
			math = { enabled = true },
		},
	})
	vim.keymap.set("n", "<leader>gl", function()
		Snacks.lazygit()
	end, { desc = "[G]it [L]azygit" })
	vim.keymap.set("n", "<leader>rN", function()
		Snacks.rename.rename_file()
	end, { desc = "[R]e[N]ame File" })
	vim.keymap.set("n", "<leader>fp", function()
		Snacks.picker.projects()
	end, { desc = "[F]ind [P]rojects" })
	vim.keymap.set("n", "<leader>ff", function()
		Snacks.picker.files()
	end, { desc = "[F]ind [F]iles" })
	vim.keymap.set("n", "<leader>fd", function()
		Snacks.picker.grep()
	end, { desc = "[F]ind by Grep [D]?" })
	vim.keymap.set("n", "<leader>fr", function()
		Snacks.picker.recent()
	end, { desc = "[F]ind [R]ecent" })
	vim.keymap.set("n", "<leader>fc", function()
		Snacks.picker.git_log()
	end, { desc = "[F]ind Git [C]ommits" })
	vim.keymap.set("n", "<leader>fb", function()
		Snacks.picker.git_branches()
	end, { desc = "[F]ind Git [B]ranches" })
	vim.keymap.set("n", "<leader>fs", function()
		Snacks.picker.git_status()
	end, { desc = "[F]ind Git [S]tatus" })
	vim.keymap.set("n", "<leader>ft", function()
		Snacks.picker.git_stash()
	end, { desc = "[F]ind Git S[T]ash" })
	vim.keymap.set("n", "<leader>fo", function()
		local cwd = vim.fn.getcwd()
		local dirs = {}
		local handle = io.popen(
			"find "
				.. cwd
				.. ' -type d ! -path "*/node_modules/*" ! -path "*/.git/*"'
				.. ' ! -path "*/dist/*" ! -path "*/build/*" ! -path "*/.next/*"'
				.. ' ! -path "*/vendor/*" ! -name "node_modules" ! -name ".git"'
				.. ' ! -name "dist" ! -name "build" ! -name ".next" ! -name "vendor" 2>/dev/null'
		)
		for line in handle:lines() do
			if line ~= cwd and line ~= "" then
				table.insert(dirs, { text = vim.fn.fnamemodify(line, ":."), file = line })
			end
		end
		handle:close()
		Snacks.picker({
			prompt = "Directories> ",
			items = dirs,
			format = function(item)
				return { { item.text, "SnacksPickerIcon" } }
			end,
			preview = false,
			keys = {
				{
					"<cr>",
					function(picker)
						local item = picker:selected()[1]
						if item and item.file then
							require("oil").open(item.file)
						end
					end,
					desc = "Open in oil",
					mode = "n",
				},
			},
		})
	end, { desc = "[F]ind Directories [O]il" })
end

-- treesitter textobjects wiring (after/plugin/treesitter.lua minus install{})
do
	local ts_select = require("nvim-treesitter-textobjects.select")
	local ts_moves = require("nvim-treesitter-textobjects.move")
	local function setup_selects()
		local buf_opts = { buffer = true }
		vim.keymap.set({ "o", "x" }, "aa", function()
			ts_select.select_textobject("@parameter.outer", "textobjects")
		end, buf_opts)
		vim.keymap.set({ "o", "x" }, "ia", function()
			ts_select.select_textobject("@parameter.inner", "textobjects")
		end, buf_opts)
		vim.keymap.set({ "o", "x" }, "af", function()
			ts_select.select_textobject("@function.outer", "textobjects")
		end, buf_opts)
		vim.keymap.set({ "o", "x" }, "if", function()
			ts_select.select_textobject("@function.inner", "textobjects")
		end, buf_opts)
		vim.keymap.set({ "o", "x" }, "ac", function()
			ts_select.select_textobject("@class.outer", "textobjects")
		end, buf_opts)
		vim.keymap.set({ "o", "x" }, "ic", function()
			ts_select.select_textobject("@class.inner", "textobjects")
		end, buf_opts)
	end
	local function setup_moves()
		local buf_opts = { buffer = true }
		vim.keymap.set({ "n", "o", "x" }, "]f", function()
			ts_moves.goto_previous_start("@function.outer", "textobjects")
		end, buf_opts)
		vim.keymap.set({ "n", "o", "x" }, "[f", function()
			ts_moves.goto_next_start("@function.outer", "textobjects")
		end, buf_opts)
	end
	-- `ac` is class in the code filetypes and code span here, so markdown gets
	-- its own FileType hook rather than joining the list above.
	local function setup_markdown_selects()
		local buf_opts = { buffer = true }
		for key, capture in pairs({
			ab = "@bold.outer",
			ai = "@italic.outer",
			ac = "@code.outer",
			al = "@item.outer",
			as = "@section.outer",
		}) do
			vim.keymap.set({ "o", "x" }, key, function()
				ts_select.select_textobject(capture, "textobjects")
			end, vim.tbl_extend("force", buf_opts, { desc = "Select " .. capture:sub(2) }))
		end
	end
	local ts_group = vim.api.nvim_create_augroup("kovs-treesitter", {})
	vim.api.nvim_create_autocmd("FileType", {
		pattern = { "lua", "python", "go", "javascript", "typescript", "typescriptreact", "vim", "proto" },
		callback = function()
			vim.treesitter.start()
			setup_selects()
			setup_moves()
			vim.opt_local.foldmethod = "expr"
			vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
			vim.opt_local.foldlevel = 99
		end,
		group = ts_group,
	})
	vim.api.nvim_create_autocmd("FileType", {
		pattern = "markdown",
		callback = setup_markdown_selects,
		group = ts_group,
	})
	vim.keymap.set("n", "[c", function()
		require("treesitter-context").go_to_context(vim.v.count1)
	end, { silent = true })
end

-- mini.statusline
do
	local statusline = require("mini.statusline")
	vim.api.nvim_create_autocmd("FileType", {
		pattern = "neo-tree",
		callback = function()
			vim.b.ministatusline_disable = true
		end,
	})
	local function get_relative_path()
		local filepath = vim.fn.expand("%:p")
		if filepath == "" or vim.fn.filereadable(filepath) == 0 then
			return "[No Name]"
		end
		local cwd = vim.fn.getcwd()
		if cwd:sub(-1) ~= "/" then
			cwd = cwd .. "/"
		end
		if filepath:sub(1, #cwd) == cwd then
			return filepath:sub(#cwd + 1)
		end
		return vim.fn.fnamemodify(filepath, ":~:.")
	end
	statusline.setup({
		content = {
			active = function()
				local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 100 })
				local path = get_relative_path()
				local git = MiniStatusline.section_git({ trunc_width = 40 })
				return MiniStatusline.combine_groups({
					{ hl = mode_hl, strings = { mode } },
					{ hl = "MiniStatuslineFilename", strings = { path } },
					{ hl = "MiniStatuslineDevinfo", strings = { git } },
				})
			end,
			inactive = function()
				return MiniStatusline.combine_groups({
					{ hl = "MiniStatuslineFilename", strings = { get_relative_path() } },
				})
			end,
		},
		use_icons = true,
	})
end
