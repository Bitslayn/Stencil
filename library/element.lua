--[[
Elements hold onto a single layout which can be hotswapped causing a rebuild if the size changes
The layout for container elements is NOT hotswappable
It is possible to set which layout children get parented to in container elements
Layouts are immutable STOP THINKING ABOUT IT
]]

-- TODO extended sprites need to escape their bounds + other qol tweaks

---@class FOXStencil.Element: FOXStencil.Layout
---@field layout FOXStencil.Layout?
---@field events table
---@field funcs table
---@field state table
local class = {}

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
	}, {
		__index = class,
		__styles = {},
		__deepstyles = {},
		__type = "FOXStencil.Element",
	})
end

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
	}, {
		__index = class,
		__styles = setmetatable(styles, { __index = self.styles }),
		__deepstyles = {},
		__type = "FOXStencil.Element",
	})

	return layout
end

return new
