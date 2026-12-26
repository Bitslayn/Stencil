---@class FOXStencil.UIComponent: FOXStencil.UILayout
---@field events FOXStencil.UIComponent.Events
---@field state FOXStencil.UIComponent.State
---@field vars table # A table intended for storing custom variables
local class = {}
---@alias FOXStencil.UIComponent.Constructor FOXStencil.UIComponent|fun(root: ModelPart?): FOXStencil.UIComponent

---@class FOXStencil.UIComponent.Events
---@field onPress fun(state: boolean, elem: FOXStencil.UIComponent)
---@field onHover fun(state: boolean, elem: FOXStencil.UIComponent)
---@field onClick fun(key: nil, elem: FOXStencil.UIComponent)
---@field onDrag fun(delta: Vector2, elem: FOXStencil.UIComponent)

---@class FOXStencil.UIComponent.State
---@field pressed boolean?
---@field hovered boolean?
---@field visible boolean

local model = require("./renderer/model")

---@return FOXStencil.UIComponent
---@nodiscard
local function new()
	local element = setmetatable({
		state = { visible = true },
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
		state = { visible = self.state.visible },
		vars = setmetatable({}, { __index = self.vars }),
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
