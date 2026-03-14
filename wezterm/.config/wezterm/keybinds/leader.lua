local M = {}

function M.configure_leader(config)
	config.leader = { key = "Space", mods = "CTRL", timeout_milliseconds = 2000 }
end

return M
