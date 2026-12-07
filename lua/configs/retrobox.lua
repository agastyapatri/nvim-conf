local retrobox_black = "#1d2021"  -- black
local retrobox_red = "#cc241d"  -- red
local retrobox_green = "#98971a"  -- green
local retrobox_yellow = "#d79921"  -- yellow
local retrobox_blue = "#458588"  -- blue
local retrobox_magenta = "#b16286"  -- magenta
local retrobox_cyan = "#689d6a"  -- cyan
local retrobox_white = "#a89984"  -- white
local retrobox_bright_black = "#928374"  -- bright black
local retrobox_bright_red = "#fb4934"  -- bright red
local retrobox_bright_green = "#b8bb26"  -- bright green
local retrobox_bright_yellow = "#fabd2f"  -- bright yellow
local retrobox_bright_blue = "#83a598"  -- bright blue
local retrobox_bright_magenta = "#d3869b"  -- bright magenta
local retrobox_bright_cyan = "#8ec07c"  -- bright cyan
local retrobox_bright_white = "#ebdbb2"  -- bright white
local main_UI_accent = retrobox_red

-- terminal_color_0 .. terminal_color_15, in order
local terminal_colors = {
	retrobox_black, retrobox_red, retrobox_green, retrobox_yellow,
	retrobox_blue, retrobox_magenta, retrobox_cyan, retrobox_white,
	retrobox_bright_black, retrobox_bright_red, retrobox_bright_green, retrobox_bright_yellow,
	retrobox_bright_blue, retrobox_bright_magenta, retrobox_bright_cyan, retrobox_bright_white,
}

-- Applied on every `:colorscheme retrobox`, so the overrides survive switching themes and back.
-- The colorscheme sets its own terminal colours and highlights, so these must run after it.
local function apply_overrides()
	for i, color in ipairs(terminal_colors) do
		vim.g["terminal_color_" .. (i - 1)] = color
	end

	local set_hl = vim.api.nvim_set_hl

	-- italic comments
	set_hl(0, "Comment", { fg = retrobox_bright_black, italic = true })

	-- Cursor
	set_hl(0, "Cursor", { bg = "#00D203" })

	-- retrobox leaves this at Neovim's default guifg=Red (#ff0000), which is off-palette and
	-- renders thin and muddy on a dark background; virtual text, signs and floats
	-- for errors link here. The underline doesn't link, so its guisp is set separately.
	set_hl(0, "DiagnosticError", { fg = retrobox_bright_red })
	set_hl(0, "DiagnosticUnderlineError", { underline = true, sp = retrobox_bright_red })

	-- Noice
	set_hl(0, "NoiceCmdlinePopupBorder", { bg = retrobox_black, fg = main_UI_accent })

	-- fzf-lua
	set_hl(0, "FzfCustomStyle", { bg = retrobox_black, fg = main_UI_accent })

	-- blink.cmp (it only sets defaults, so these don't get overridden when it loads)
	set_hl(0, "BlinkCmpMenu", { bg = retrobox_black })
	set_hl(0, "BlinkCmpMenuBorder", { bg = retrobox_black, fg = retrobox_white })
	set_hl(0, "BlinkCmpScrollBarGutter", { bg = retrobox_black })
	set_hl(0, "BlinkCmpScrollBarThumb", {
		bg = "#504945",
		-- bg = main_UI_accent
	})

	set_hl(0, "LazyBorder", { fg = main_UI_accent })
	-- floats (LSP hover/signature help via noice, etc.) share the editor background,
	-- so only the border separates them from the buffer
	set_hl(0, "NormalFloat", { fg = retrobox_bright_white, bg = retrobox_black })
	set_hl(0, "FloatBorder", { fg = main_UI_accent, bg = retrobox_black })
	-- bright red rather than main_UI_accent: titles are thin text, and the dark red
	-- loses too much weight to antialiasing (borders are solid lines, so they keep it)
	set_hl(0, "FloatTitle", { fg = retrobox_bright_red, bg = retrobox_black })
	set_hl(0, "LazyNormal", { bg = retrobox_black })
	set_hl(0, "Normal", { fg = retrobox_bright_white, bg = retrobox_black })
	set_hl(0, "TermBg", { bg = retrobox_black })
	set_hl(0, "WinSeparator", { fg = main_UI_accent, bg = main_UI_accent })
	set_hl(0, "RetroboxDiagnosticPopupBg", { fg = retrobox_bright_red, bg = retrobox_black })
	set_hl(0, "RetroboxDiagnosticPopupBorder", { fg = retrobox_white, bg = retrobox_black })
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("RetroboxOverrides", { clear = true }),
	pattern = "retrobox",
	callback = apply_overrides,
})

vim.cmd.colorscheme("retrobox")

-- green block in Insert mode, and in Terminal mode (typing in a terminal buffer) to match
vim.opt.guicursor = { "i:block-Cursor", "t:block-Cursor" }

require("fzf-lua").setup({
	winopts = {
		border = "rounded",
	},
	hls = {
		border = "FzfCustomStyle",
		preview_border = "FzfCustomStyle",
		title = "FzfCustomStyle",
		preview_title = "FzfCustomStyle",
	},
}, true) -- `true` merges with configs/fzf-lua.lua instead of resetting it

-- vim.diagnostic's float options have no `winhighlight`, so apply it to the
-- window that open_float creates (also covers floats opened by diagnostic.jump)
local diagnostic_open_float = vim.diagnostic.open_float
vim.diagnostic.open_float = function(...)
	local bufnr, winid = diagnostic_open_float(...)
	if winid and vim.api.nvim_win_is_valid(winid) then
		vim.wo[winid].winhighlight = "NormalFloat:RetroboxDiagnosticPopupBg,FloatBorder:RetroboxDiagnosticPopupBorder"
	end
	return bufnr, winid
end
