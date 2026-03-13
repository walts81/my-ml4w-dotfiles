local state = require("utils.state")
local wezterm = require("wezterm")

local action = wezterm.action_callback(function(window)
	local s = state.load()
	local current = s.opacity or 1.0
	local target

	if current < 1.0 then
		-- It's currently transparent; save this value and go to solid (1.0)
		s.previous_opacity = current
		target = 1.0
	else
		-- It's currently solid; jump back to the previous value or default to 0.6
		target = s.previous_opacity or 0.6
	end

	-- Update state and save
	s.opacity = target
	state.save(s)

	-- Apply to window
	local overrides = window:get_config_overrides() or {}
	overrides.window_background_opacity = target
	window:set_config_overrides(overrides)
	window:toast_notification("WezTerm", "Opacity set to " .. (target * 100) .. "%", nil, 2000)
end)

return {
	brief = "Toggle terminal transparency",
	icon = "md_circle_opacity",
	action = action,
}
