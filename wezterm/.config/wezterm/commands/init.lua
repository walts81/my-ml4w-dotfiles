local toggle_transparency = require("commands.toggle-transparency")
local increase_transparency = require("commands.increase-transparency")
local decrease_transparency = require("commands.decrease-transparency")

local M = {
	toggle_transparency = toggle_transparency,
	increase_transparency = increase_transparency,
	decrease_transparency = decrease_transparency,
}

return M
