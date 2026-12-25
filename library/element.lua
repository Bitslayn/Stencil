---@class FOXStencil.UIComponent: FOXStencil.UILayout
---@field state table
local class = {}
---@alias FOXStencil.UIComponent.Constructor FOXStencil.UIComponent|fun(root: ModelPart?): FOXStencil.UIComponent

local model = require("./renderer/model")

---@return FOXStencil.UIComponent
---@nodiscard
local function new()
	local element = setmetatable({
		state = {},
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
		state = setmetatable({}, { __index = self.state }),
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
