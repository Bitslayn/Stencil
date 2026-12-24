--[[
Elements can be static or flexible

Static:
- don't allow their layout to update when the surrounding layout changes
- can be copied then rendered in multiple places
- can change shape for things like folders

Flexible:
- like containers
- exist in one place and cannot be copied
- allows additional properties like changing which layout children get added to

All other layouts behave like normal. They cannot be copied as that just complicates things. This also means that layouts are mutable.
]]

---@class FOXStencil.UIComponent: FOXStencil.UIComponent.Class, FOXStencil.UILayout
---@field state table
---@class FOXStencil.UIComponent.Class
local class = {}
---@alias FOXStencil.UIComponent.Builder FOXStencil.UIComponent.Class|fun(root: ModelPart?): FOXStencil.UIComponent

---@return FOXStencil.UIComponent
---@nodiscard
local function new()
	local root = models:newPart("root"):remove()
	local part = root:newPart("part")
	return setmetatable({
		root = root,
		part = part,
		state = {},
	}, {
		__index = class,
		__type = "FOXStencil.UIComponent",
	}) --[[@as FOXStencil.UIComponent]]
end

---@param self FOXStencil.UIComponent
---@param layout FOXStencil.UILayout
function class:setLayout(layout)
	local element = self
	layout:update()
	layout = layout
	element.styles = element.styles or layout.styles
	element.children = layout.children

	element.part:remove()
	element.part = layout.root:copy("part"):moveTo(element.root)
end

---@param self FOXStencil.UIComponent
---@return FOXStencil.UIComponent
---@nodiscard
function class:copy()
	local root = models:newPart("root"):remove()
	local part = self.root:copy("part"):moveTo(root)
	local element = setmetatable({
		styles = self.styles:copy(),
		children = self.children,
		root = root,
		part = part,
		state = setmetatable({}, { __index = self.state }),
	}, {
		__index = class,
		__type = type(self),
	}) --[[@as FOXStencil.UIComponent]]

	return element
end

return setmetatable(class, {
	__index = require("./layout/class"),
	__call = function(_)
		return new()
	end,
}) --[[@as FOXStencil.UIComponent.Builder]]
