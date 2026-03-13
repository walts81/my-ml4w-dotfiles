-- Pull in the wezterm API
local wezterm = require("wezterm")
local cmds = require("commands")
local keybinds = require("keybinds")
local state = require("utils.state")

-- This will hold the configuration.
local config = wezterm.config_builder()

-- This is where you actually apply your config choices.
local use_bold = true
local font_options = use_bold and { weight = 450 } or {}
config.font = wezterm.font("FiraCode Nerd Font", font_options)
config.font_size = 14

config.color_scheme = "Synth Midnight Terminal Dark (base16)"
--config.color_scheme = "catppuccin-mocha"

config.colors = {
	cursor_bg = "#7aa2f7",
	cursor_border = "#7aa2f7",
}

config.window_decorations = "NONE" -- "RESIZE"
config.enable_tab_bar = false

keybinds.configure_leader(config)
config.keys = keybinds.keys
for k, v in pairs(keybinds.keys) do
	print(k, v)
end

wezterm.on("augment-command-palette", function()
	return cmds
end)

local saved_state = state.load()
config.window_background_opacity = saved_state.opacity or 1.0

return config
