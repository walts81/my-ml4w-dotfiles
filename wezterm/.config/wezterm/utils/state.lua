-- utils/state.lua
local wezterm = require("wezterm")
local M = {}

local state_path = wezterm.config_dir .. "/.state.json"

function M.save(data)
	local file = io.open(state_path, "w")
	if file then
		file:write(wezterm.json_encode(data))
		file:close()
	end
end

function M.load()
	local file = io.open(state_path, "r")
	if file then
		local content = file:read("*all")
		file:close()
		if content and content ~= "" then
			local ok, decoded = pcall(wezterm.json_parse, content)
			if ok and type(decoded) == "table" then
				return decoded
			end
		end
	end
	return {} -- Return empty table if no state exists
end

return M
