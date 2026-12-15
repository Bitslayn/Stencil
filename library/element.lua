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

---@class FOXStencil.Element: FOXStencil.Element.Class, FOXStencil.Layout
---@field layout FOXStencil.Layout?
---@field events table
---@field funcs table
---@field state table
---@class FOXStencil.Element.Class
local class = {}
---@alias FOXStencil.Element.Builder FOXStencil.Element.Class|fun(root: ModelPart): FOXStencil.Element

---@return FOXStencil.Element
---@nodiscard
local function new()
	local root = models:newPart("root"):remove()
	local part = root:newPart("part")
	return setmetatable({
		root = root,
		part = part,
		layers = {},
		events = {},
		state = {},
		funcs = {},
		baked = true,
		temp = {
			__styles = {},
			__deepstyles = {},
		},
	}, {
		__index = class,
		__type = "FOXStencil.Element",
	}) --[[@as FOXStencil.Element]]
end

---@param self FOXStencil.Element
---@param layout FOXStencil.Layout
function class:setLayout(layout)
	layout = layout:copy()
	self.layout = layout
	self.styles = self.styles or layout.styles
	self.children = layout.children

	self.part:remove()
	self.part = layout.root:copy("part"):moveTo(self.root)

	getmetatable(self).__styles = layout.styles
end

---@param self FOXStencil.Element
---@return FOXStencil.Layout
---@nodiscard
function class:copy()
	local root = models:newPart("root"):remove()
	local part = self.root:copy("part"):moveTo(root)

	local styles = {}
	for key, value in pairs(self.styles) do
		styles[key] = value
	end

	local layout = setmetatable({
		styles = styles,
		layers = {},
		children = self.children,
		root = root,
		part = part,
		events = self.events,
		state = {},
		funcs = self.funcs,
		baked = true,
		temp = {
			__styles = setmetatable(styles, { __index = self.styles }),
			__deepstyles = {},
		},
	}, {
		__index = class,
		__type = "FOXStencil.Element",
	}) --[[@as FOXStencil.Element]]

	return layout
end

return setmetatable(class, {
	__call = function(_)
		return new()
	end
}) --[[@as FOXStencil.Element.Builder]]
