---@alias FOXStencil.UINode FOXStencil.UIScreen|FOXStencil.UIElement
---@alias FOXStencil.UIElement FOXStencil.UILayout|FOXStencil.UIComponent

---@class FOXStencil
local lib = {
	theme = require("./library/theme"),
	layout = require("./library/layout/class"),
	screen = require("./library/screen"),
	element = require("./library/element"),
	check = require("./library/layout/check"),
}

-- The order of these determines priority...
-- Widgets that should be visible to other widgets should be required first

lib.widgets = {}

lib.widgets.button = require("./library/widgets/button")(lib)

lib.widgets.icon = require("./library/widgets/icon")(lib)
lib.widgets.checkbox = require("./library/widgets/checkbox")(lib)
lib.widgets.separator = require("./library/widgets/separator")(lib)
lib.widgets.window = require("./library/widgets/window")(lib)

return lib
