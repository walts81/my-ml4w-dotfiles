local merge = require("utils.merge-tables")
local leader = require("keybinds.leader")
local panes = require("keybinds.panes")
local opacity = require("keybinds.opacity")

local keys = merge.merge_arrays({}, panes, opacity)

return {
	configure_leader = leader.configure_leader,
	keys = keys,
}
