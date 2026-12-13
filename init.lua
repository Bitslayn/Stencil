---@class FOXStencil
local lib = {
	theme = require("./library/theme"),
	layout = { new = require("./library/layout/class") },
	screen = { new = require("./library/screen") },
	element = { new = require("./library/element") },
}

-- The order of these determines priority...
-- Widgets that should be visible to other widgets should be required first

lib.widgets = {}
lib.widgets.button = { new = require("./library/widgets/button")(lib) }
lib.widgets.checkbox = { new = require("./library/widgets/checkbox")(lib) }
lib.widgets.separator = { new = require("./library/widgets/separator")(lib) }
lib.widgets.window = { new = require("./library/widgets/window")(lib) }

return lib
