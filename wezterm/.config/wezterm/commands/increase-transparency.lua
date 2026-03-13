local wezterm = require("wezterm")
local opacity_helper = require("utils.update-opacity")

return {
	brief = "Increase transparency",
	icon = "md_circle_opacity",
	action = wezterm.action_callback(function(window)
		opacity_helper.update_opacity(window, -0.05) -- Subtract to make more clear
	end),
}
