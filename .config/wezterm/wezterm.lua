local wezterm = require("wezterm")

config = wezterm.config_builder()
local home = wezterm.home_dir
config = {
	automatically_reload_config = true,
	window_close_confirmation = "NeverPrompt",
	window_decorations = "RESIZE", -- disable the title bar but enable the reizable border
	default_cursor_style = "BlinkingBar",
	color_scheme = "Catppuccin Mocha",
	text_background_opacity = 0.80,
	font = wezterm.font("Hack Nerd Font Mono", { weight = "Bold" }),
	font_size = 30,
	background = {
		{
			source = { Color = "#000000" },
			width = "100%",
			height = "100%",
		},
		{
			-- Courtesy NASA/JPL-Caltech/ASU (PIA26771)
			-- https://science.nasa.gov/photojournal/nasas-psyche-mission-images-the-crescent-of-mars/
			source = { File = home .. "/.config/wezterm/backgrounds/nasa-psyche-mars.png" },
			width = "Contain",
			height = "Contain",
			horizontal_align = "Center",
			vertical_align = "Bottom",
			repeat_x = "NoRepeat",
			repeat_y = "NoRepeat",
		},
	},
	initial_rows = 50,
	initial_cols = 100,
	enable_tab_bar = true,
	hide_tab_bar_if_only_one_tab = false,
}
return config
