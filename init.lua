--	OPTIONS
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.o.scrolloff = 10
vim.o.hlsearch = false
vim.o.background = "dark"
vim.opt.cursorline = true
vim.o.relativenumber = true
vim.o.number = true
vim.o.mouse = 'a'
vim.o.clipboard = 'unnamedplus'
vim.o.breakindent = true
vim.o.winborder = 'rounded'
vim.o.cindent = true 
vim.g.c_syntax_for_h = 1
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.signcolumn = 'yes'
vim.o.updatetime = 100
vim.o.timeoutlen = 300
vim.o.termguicolors = true
vim.opt.shell = "/bin/zsh"
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })
vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
vim.keymap.set('n', '<C-z>', '<Nop>', { noremap = true, silent = true })


-- DISABLING UNUSED BUILTINS (names must match the g:loaded_* guard in $VIMRUNTIME/plugin/*)
local disabled_builtins = {
	"gzip", "zipPlugin", "tarPlugin", "shada_plugin", "tutor_mode_plugin", "matchparen", "remote_plugins"
}
for _, plugin in pairs(disabled_builtins) do
	vim.g["loaded_" .. plugin] = 1
end

-- DISABLING UNUSED FILES 
vim.opt.swapfile = false
vim.opt.backup = false


--	INSTALLING THE LAZY PACKAGE MANAGER
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system {
		'git',
		'clone',
		'--filter=blob:none',
		'https://github.com/folke/lazy.nvim.git',
		'--branch=stable', -- latest stable release
		lazypath,
	}
end
vim.opt.rtp:prepend(lazypath)
require('lazy').setup({
	--	go to lua/plugins for the modules of all the installed plugins 
	spec = {
		import = 'plugins'
	},
	ui = {
		border = "single", 
		backdrop = 100, -- no dimming behind the lazy window
		size = {
			width = 0.8,
			height = 0.8,
		},
	},
}, {}
)

-- LSP DIAGNOSTICS (set before the colorscheme config so it can extend these)
vim.diagnostic.config({
	underline = true,
	signs=true,
	virtual_text = true,
	float = {
		border = 'rounded',
	},
})

--	LOADING PLUGIN CONFIGURATIONS
require("configs.toggleterm")
require("configs.termpanel")
require("configs.fzf-lua")
require("configs.neotree")
require("configs.noice")
require("configs.retrobox")

--	KEYMAPS: tabs and splits
vim.keymap.set({"n", "v", "i"}, "<C-n>", vim.cmd.tabnew)
vim.keymap.set({"n", "v", "i"}, "<A-l>", vim.cmd.tabn)
vim.keymap.set({"n", "v", "i"}, "<A-h>", vim.cmd.tabp)
vim.keymap.set({"n", "v", "i"}, "<A-s>", vim.cmd.vsplit)
vim.keymap.set('n', '<leader>th', '<Cmd>-tabmove<CR>')
vim.keymap.set('n', '<leader>tl', '<Cmd>+tabmove<CR>')


vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Open floating diagnostic message' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostics list' })
vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, { desc = 'LSP Code Actions' })

-- ENABLING LSP SERVERS ; TAKE A LOOK AT ~/.CONFIG/NVIM/LSP FOR MORE INFO 
vim.lsp.enable({'clangd', 'lua_ls', 'marksman', 'neocmakelsp', 'ruff',  'ty', 'taplo', 'yamlls', 'jsonls', 'tinymist'})
vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("RuffFormatOnSave", { clear = true }),
    pattern = "*.py",
    callback = function()
        vim.lsp.buf.format({ name = "ruff" })  -- format only, via ruff
    end,
})
vim.keymap.set("n", "<leader>rf", function()
    vim.lsp.buf.code_action({
        context = { only = { "source.fixAll.ruff" } },
        apply = true,
    })
end)

vim.keymap.set("n", "<leader>ri", function()
    vim.lsp.buf.code_action({
        context = { only = { "source.organizeImports.ruff" } },
        apply = true,
    })
end)
vim.lsp.handlers["$/progress"] = function() end

vim.lsp.log.set_level(vim.log.levels.ERROR)

--	HIGHLIGHT ON YANK
local highlight_group = vim.api.nvim_create_augroup('YankHighlight', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
	callback = function()
		vim.hl.on_yank()
	end,
	group = highlight_group,
	pattern = '*',
})

--	C/C++: no " * " leader inside /* */ block comments (// comments still continue on Enter)
vim.api.nvim_create_autocmd('FileType', {
	pattern = { 'c', 'cpp', 'h', 'hpp'},
	callback = function()
		vim.bo.comments = ':///,://'
	end,
})


if vim.g.neovide then
	-- slight hinting matches Fedora's fontconfig default (what kitty uses); Neovide's
	-- default full hinting snaps stems to 1px and makes coloured text look thin
	vim.o.guifont = "JetBrainsMono Nerd Font:h10:#h-slight"
	-- glyph edge blending; defaults are gamma 0.0 / contrast 0.5. 0.8 / 0.1 is the
	-- Alacritty-like preset from Neovide's docs, a starting point for matching kitty.
	-- Tune live with :let g:neovide_text_gamma = ... / :let g:neovide_text_contrast = ...
	vim.g.neovide_text_gamma = 0.8
	vim.g.neovide_text_contrast = 0.1
	vim.g.neovide_opacity = 1
	vim.g.neovide_normal_opacity = 1
	vim.g.neovide_padding_top = 8
	vim.g.neovide_padding_bottom = 8
	vim.g.neovide_padding_left = 10
	vim.g.neovide_padding_right = 10
	vim.g.neovide_cursor_animation_length =  0 
	vim.g.neovide_cursor_trail_size = 0.5
	vim.g.neovide_scroll_animation_length = 0.3
	vim.g.neovide_fullscreen = false
	vim.g.neovide_remember_window_size = true
	vim.g.neovide_window_decoration = false
	vim.g.neovide_floating_shadow = false -- floats share the editor bg; only the border should separate them
	-- vim.g.neovide_maximized = true
	-- vim.g.neovide_fullscreen = true
	vim.g.neovide_refresh_rate = 120
	vim.g.neovide_refresh_rate_idle = 5
end
