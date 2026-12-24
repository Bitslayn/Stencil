---@alias FOXStencil.UINode FOXStencil.UIScreen|FOXStencil.UIElement
---@alias FOXStencil.UIElement FOXStencil.UILayout|FOXStencil.UIComponent

---@class FOXStencil
local lib = {
	theme = require("./assets/theme"),
	layout = require("./library/layout"),
	screen = require("./library/screen"),
	element = require("./library/element"),
}

-- The order of these determines priority...
-- Widgets that should be visible to other widgets should be required first

lib.widgets = {}

lib.widgets.button = require("./assets/widgets/button")(lib)

lib.widgets.icon = require("./assets/widgets/icon")(lib)
lib.widgets.checkbox = require("./assets/widgets/checkbox")(lib)
lib.widgets.separator = require("./assets/widgets/separator")(lib)
lib.widgets.window = require("./assets/widgets/window")(lib)

return lib
