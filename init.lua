---@class FOXStencil
local lib = {
	theme = require("./library/theme"),
	layout = { new = require("./library/layout/class") },
}

-- The order of these determines priority...
-- Widgets that should be visible to other widgets should be required first

lib.input = {}
lib.input.button = { new = require("./library/widgets/input/button")(lib) }

lib.container = {}
lib.container.window = { new = require("./library/widgets/container/window")(lib) }

return lib
