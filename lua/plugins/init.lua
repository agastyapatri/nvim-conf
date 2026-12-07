-- used by the nvim-treesitter-textobjects keys below
local function select_textobject(query)
	return function()
		require("nvim-treesitter-textobjects.select").select_textobject(query, "textobjects")
	end
end

return {
	{
		"mason-org/mason.nvim",
		opts = {},
	},
	{	
		'tpope/vim-fugitive',
		event = 'VeryLazy',
	},
	{	
		'tpope/vim-rhubarb',
		event = 'VeryLazy',

	},
	-- 	COLORSCHEMES 
	-- retrobox (built in) is the active one, set in lua/configs/retrobox.lua. These stay
	-- installed but only load when picked with :colorscheme
	{	
		"folke/tokyonight.nvim",
		lazy = true,
		opts = {},
	},
	{	
		"webhooked/kanso.nvim",
		lazy = true,
		opts = {},
	},
	{	
		"catppuccin/nvim",
		name="catppuccin",
		lazy = true,
	},
	{
		'windwp/nvim-autopairs',
		event = 'VeryLazy',
		config = function()
			local npairs = require("nvim-autopairs")
			local Rule = require("nvim-autopairs.rule")
			npairs.setup {}
			-- typing /* in C/C++ inserts the closing */ with the cursor in between
			npairs.add_rule(Rule("/*", "*/", { "c", "cpp", "h", "hpp"}))
		end
	},
	{
		-- loaded at startup; set up in lua/configs/toggleterm.lua
		'akinsho/toggleterm.nvim', 
		version = "*", 
	},


	{
		"nvim-neo-tree/neo-tree.nvim",
		branch = "v3.x",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"MunifTanjim/nui.nvim",
			"nvim-tree/nvim-web-devicons", -- optional, but recommended
		},
		lazy = false, -- neo-tree will lazily load itself
	},


	{
		'nvim-lualine/lualine.nvim',
		enabled = true, 
		lazy = false, 
		opts = {
			options = {
				icons_enabled = true,
				-- theme = 'tokyonight-night',
				theme = 'seoul256',
				component_separators = '/',
				section_separators = '',
			},
		},

	},
	{
		'lewis6991/gitsigns.nvim',
		event = 'VeryLazy',
		opts = {
			-- See `:help gitsigns.txt`
			signs = {
				add = { text = '+' },
				change = { text = '~' },
				delete = { text = '_' },
				topdelete = { text = '‾' },
				changedelete = { text = '~' },
			},
			on_attach = function(bufnr)
				vim.keymap.set('n', '<leader>hp', require('gitsigns').preview_hunk, { buffer = bufnr, desc = 'Preview git hunk' })

				-- don't override the built-in and fugitive keymaps
				local gs = package.loaded.gitsigns
				vim.keymap.set({'n', 'v'}, ']c', function()
					if vim.wo.diff then return ']c' end
					vim.schedule(function() gs.nav_hunk('next') end)
					return '<Ignore>'
				end, {expr=true, buffer = bufnr, desc = "Jump to next hunk"})
				vim.keymap.set({'n', 'v'}, '[c', function()
					if vim.wo.diff then return '[c' end
					vim.schedule(function() gs.nav_hunk('prev') end)
					return '<Ignore>'
				end, {expr=true, buffer = bufnr, desc = "Jump to previous hunk"})
			end,
		},
	},
	{
		"nvim-tree/nvim-web-devicons",
	},
	{
		"ibhagwan/fzf-lua",
		-- optional for icon support
		dependencies = { "nvim-tree/nvim-web-devicons" },
		-- or if using mini.icons/mini.nvim
		-- dependencies = { "nvim-mini/mini.icons" },
		---@module "fzf-lua"
		---@type fzf-lua.Config|{}
		---@diagnostic disable: missing-fields
		opts = {}
		---@diagnostic enable: missing-fields
	},
	{
		'nvim-treesitter/nvim-treesitter',
		branch = "main",
		build = ':TSUpdate',
		init = function()
			vim.api.nvim_create_autocmd('FileType', { 
				callback = function() 
					-- Enable treesitter highlighting and disable regex syntax;
					-- use treesitter indentation only where a parser actually exists
					if pcall(vim.treesitter.start) then
						vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
					end
				end, 
			}) 
			local ensureinstalled = {"lua", "c", "cpp", "python", "toml", "yaml", "markdown"}
			local alreadyinstalled = require("nvim-treesitter.config").get_installed()
			local parserstoinstall = vim.iter(ensureinstalled)
				:filter(function(parser)
					return not vim.tbl_contains(alreadyinstalled, parser)
				end)
				:totable()
			require('nvim-treesitter').install(parserstoinstall)
		end,
	},
	{
		-- loaded at startup; set up in lua/configs/noice.lua
		"folke/noice.nvim",
		dependencies = {
			"MunifTanjim/nui.nvim",
		}
	},
	{
		'saghen/blink.cmp',
		event = "InsertEnter",
		-- optional: provides snippets for the snippet source
		dependencies = { 'rafamadriz/friendly-snippets' },
		version = '1.*',
		---@module 'blink.cmp'
		---@type blink.cmp.Config
		opts = {
			keymap = { preset = 'enter' },

			appearance = {
				nerd_font_variant = 'mono'
			},
			completion = {
				documentation = { 
					auto_show = false,
					-- border = "rounded",
					-- winhighlight = "Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder,CursorLine:BlinkCmpDocCursorLine,Search:None",
				},
				menu = {
					border = "rounded",
					winhighlight ="Normal:BlinkCmpMenu,FloatBorder:BlinkCmpMenuBorder,CursorLine:BlinkCmpMenuSelection,Search:None,CurSearch:None",
				},
			},
			sources = {
				default = { 'lsp', 'path', 'snippets', 'buffer' },
			},
			fuzzy = { implementation = "prefer_rust_with_warning" }
		},
		opts_extend = { "sources.default" }
	},
	{
		'Bekaboo/dropbar.nvim',
		-- optional, but required for fuzzy finder support
		dependencies = {
			'nvim-telescope/telescope-fzf-native.nvim',
			build = 'make'
		},
		config = function()
			local dropbar_api = require('dropbar.api')
			vim.keymap.set('n', '<Leader>;', dropbar_api.pick, { desc = 'Pick symbols in winbar' })
			vim.keymap.set('n', '[;', dropbar_api.goto_context_start, { desc = 'Go to start of current context' })
			vim.keymap.set('n', '];', dropbar_api.select_next_context, { desc = 'Select next context' })
		end,
	},
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {},
		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({global = false})
				end, 
				desc = "Buffer Local Keymaps (which-key)",
			},
		}
	},
	{
		'goolord/alpha-nvim',
		dependencies = {
			'nvim-mini/mini.icons',
			'nvim-lua/plenary.nvim'
		},
		config = function ()
			require'alpha'.setup(require'alpha.themes.theta'.config)
		end
	},


	{
		"hat0uma/csvview.nvim",
		---@module "csvview"
		---@type CsvView.Options
		opts = {
			parser = { comments = { "#", "//" } },
			keymaps = {
				-- Text objects for selecting fields
				textobject_field_inner = { "if", mode = { "o", "x" } },
				textobject_field_outer = { "af", mode = { "o", "x" } },
				-- Excel-like navigation:
				-- Use <Tab> and <S-Tab> to move horizontally between fields.
				-- Use <Enter> and <S-Enter> to move vertically between rows and place the cursor at the end of the field.
				-- Note: In terminals, you may need to enable CSI-u mode to use <S-Tab> and <S-Enter>.
				jump_next_field_end = { "<Tab>", mode = { "n", "v" } },
				jump_prev_field_end = { "<S-Tab>", mode = { "n", "v" } },
				jump_next_row = { "<Enter>", mode = { "n", "v" } },
				jump_prev_row = { "<S-Enter>", mode = { "n", "v" } },
			},
		},
		cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle" },
	},

	{
		"folke/snacks.nvim", 
		lazy = false,
		priority = 1000, -- set up before other plugins so it owns vim.notify from the start
		---@type snacks.Config
		opts = {
			notifier = {
				timeout = 2000,
				width = {min = 40, max = 0.4},
				height= {min = 1, max = 0.6},
				margin = {top = 0, right = 1, bottom = 0},
				gap = 0, 
				soft = {"level", "added"},
				border = true,
				ft = "markdown",
			},
			-- Files over 1.5 MB, or with very long lines (e.g. minified JSON), get filetype "bigfile":
			-- no treesitter, LSP or completion, just regular syntax highlighting.
			bigfile = {
				-- Same as snacks' default setup, plus turning off breakindent for these buffers:
				-- it redoes the indent for every wrapped row, which made a 6 MB line take ~85 ms
				-- per `j` and ~440 ms per typed character. It stays on everywhere else.
				---@param ctx {buf: number, ft: string}
				setup = function(ctx)
					if vim.fn.exists(":NoMatchParen") ~= 0 then
						vim.cmd([[NoMatchParen]])
					end
					Snacks.util.wo(0, { foldmethod = "manual", statuscolumn = "", conceallevel = 0, breakindent = false })
					vim.b.completion = false
					vim.b.minianimate_disable = true
					vim.b.minihipatterns_disable = true
					vim.schedule(function()
						if vim.api.nvim_buf_is_valid(ctx.buf) then
							vim.bo[ctx.buf].syntax = ctx.ft
						end
					end)
				end,
			},
			--	indentation lines 
			indent = {
				priority = 1, 
				enabled  = true, 
				char     = "|", 
				only_scope = false, 
				only_current = false, 
				hl = "SnacksIndent",
				-- highlight the current scope instantly instead of drawing it line by line
				animate = { enabled = false },
			},
			-- smooth scrolling for <C-d>, <C-u>, zz, gg, the mouse wheel etc.
			scroll = {
				-- Neovide animates scrolling itself (neovide_scroll_animation_length in init.lua)
				enabled = not vim.g.neovide,
				animate = {
					duration = { step = 10, total = 100 },
					easing = "linear",
				},
				-- scrolls repeated within `delay` ms of each other (e.g. holding j) use this faster animation
				animate_repeat = {
					delay = 100,
					duration = { step = 5, total = 50 },
					easing = "linear",
				},
			},
			quickfile = {
				exclude = {"latex"},
			},
			-- shows image files (png, jpg, gif, webp, pdf, ...) when they are opened, including
			-- neo-tree's `P` preview (see configs/neotree.lua)
			image = {
				enabled = not vim.g.neovide, -- needs the kitty graphics protocol; Neovide has none
				-- don't render images referenced inside markdown and other documents
				doc = { enabled = false },
			},
		},
	},
	{
		-- treesitter text objects, e.g. `yif` yanks inside a function, `vac` selects a whole class.
		-- Only select mappings are defined, so built-in filetype mappings don't conflict with them
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main",
		-- loaded the first time one of these keys is used
		keys = {
			{ "af", select_textobject("@function.outer"), mode = { "x", "o" }, desc = "around function" },
			{ "if", select_textobject("@function.inner"), mode = { "x", "o" }, desc = "inside function" },
			{ "ac", select_textobject("@class.outer"), mode = { "x", "o" }, desc = "around class" },
			{ "ic", select_textobject("@class.inner"), mode = { "x", "o" }, desc = "inside class" },
			{ "aa", select_textobject("@parameter.outer"), mode = { "x", "o" }, desc = "around argument" },
			{ "ia", select_textobject("@parameter.inner"), mode = { "x", "o" }, desc = "inside argument" },
		},
		opts = {
			select = {
				-- when the cursor isn't inside one, jump forward to the next one
				lookahead = true,
				-- whole functions and classes are selected linewise, like `ap`
				selection_modes = {
					["@function.outer"] = "V",
					["@class.outer"] = "V",
				},
			},
		},
	},

}
