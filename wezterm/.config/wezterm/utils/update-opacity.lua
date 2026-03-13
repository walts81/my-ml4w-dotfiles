local state = require("utils.state")
local M = {}

function M.update_opacity(window, delta)
	local s = state.load()
	local current = s.opacity or 1.0

	-- Calculate, clamp between 0 and 1, and round to avoid float math issues
	local updated = math.min(1.0, math.max(0.0, current + delta))
	updated = tonumber(string.format("%.2f", updated))

	-- Save it
	s.opacity = updated
	state.save(s)

	-- Apply it to the current window
	local overrides = window:get_config_overrides() or {}
	overrides.window_background_opacity = updated
	window:set_config_overrides(overrides)
	window:toast_notification("WezTerm", "Opacity set to " .. (updated * 100) .. "%", nil, 1500)
end

return M
