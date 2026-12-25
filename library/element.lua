---@class FOXStencil.UIComponent: FOXStencil.UILayout
---@field events FOXStencil.UIComponent.Events
---@field state FOXStencil.UIComponent.State
---@field vars table # A table intended for storing custom variables
local class = {}
---@alias FOXStencil.UIComponent.Constructor FOXStencil.UIComponent|fun(root: ModelPart?): FOXStencil.UIComponent

---@class FOXStencil.UIComponent.Events
---@field press fun(state: boolean, button: integer, elem: FOXStencil.UIComponent)
---@field hover fun(state: boolean, elem: FOXStencil.UIComponent)
---@field drag fun(delta: Vector2, elem: FOXStencil.UIComponent)

---@class FOXStencil.UIComponent.State
---@field press boolean?
---@field hover boolean?
---@field press_pos Vector2?
---@field hover_pos Vector2?

local model = require("./renderer/model")

---@return FOXStencil.UIComponent
---@nodiscard
local function new()
	local element = setmetatable({
		state = {},
		events = setmetatable({}, {
			__index = function()
				return function() end
			end,
		}),
		vars = {},
	}, {
		__index = class,
		__type = "FOXStencil.UIComponent",
	}) --[[@as FOXStencil.UIComponent]]

	element.model = model(element)

	return element
end

---@param self FOXStencil.UIComponent
---@param layout FOXStencil.UILayout
function class:setLayout(layout)
	local element = self
	layout:update()
	layout = layout
	element.styles = element.styles or layout.styles
	element.children = layout.children

	element.model:set(layout.model)
end

---@param self FOXStencil.UIComponent
---@return FOXStencil.UIComponent
---@nodiscard
function class:copy()
	local element = setmetatable({
		styles = self.styles:copy(),
		events = setmetatable({}, { __index = self.events }),
		state = setmetatable({}, { __index = self.state }), -- TODO remove __index
		vars = {},
	}, {
		__index = self,
		__type = type(self),
	}) --[[@as FOXStencil.UIComponent]]

	element.model = self.model:copy(element)

	return element
end

return setmetatable(class, {
	__index = require("./layout"),
	__call = new,
}) --[[@as FOXStencil.UIComponent.Constructor]]
