pcall(require, "./patches")

---@alias FOXStencil.UINode FOXStencil.UIScreen|FOXStencil.UIElement
---@alias FOXStencil.UIElement FOXStencil.UILayout|FOXStencil.UIComponent

---@class FOXStencil
local lib = {
	theme = require("./assets/theme"),
	layout = require("./library/layout"),
	screen = require("./library/screen"),
	element = require("./library/element"),
}

lib.gui = require("./assets/screens/gui")(lib)

-- The order of these determines priority...
-- Widgets that should be visible to other widgets should be required first

lib.icon = require("./assets/widgets/icon")(lib)
lib.button = require("./assets/widgets/button")(lib)
lib.folder = require("./assets/widgets/folder")(lib)

lib.emoji = require("./assets/widgets/emoji")(lib)
lib.checkbox = require("./assets/widgets/checkbox")(lib)
lib.progress = require("./assets/widgets/progress")(lib)
lib.separator = require("./assets/widgets/separator")(lib)
lib.window = require("./assets/widgets/window")(lib)

return lib
