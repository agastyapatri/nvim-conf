require("toggleterm").setup{
	size = 120,
	direction = "vertical",
	float_opts = {
		border = 'single',
	},
	shade_terminals = false, 
	highlights = {
		Normal = {link = "TermBg"},
		NormalFloat = {link = "TermBg"},
		FloatBorder = {link = "TermBg"},
	}
}
