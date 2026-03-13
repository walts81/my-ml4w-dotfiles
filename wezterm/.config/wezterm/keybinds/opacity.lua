local cmds = require("commands")

return {
	{
		key = "t",
		mods = "CTRL|SHIFT",
		action = cmds.toggle_transparency.action,
	},
	{
		key = "[",
		mods = "CTRL",
		action = cmds.increase_transparency.action,
	},
	{
		key = "]",
		mods = "CTRL",
		action = cmds.decrease_transparency.action,
	},
}
