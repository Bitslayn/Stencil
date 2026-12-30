---@class FOXStencil.UILayout
---@field styles FOXStencil.UILayout.StylesComponent
---@field parent FOXStencil.UINode?
---@field children FOXStencil.UIElement[]
---@field model FOXStencil.Model
---@field state FOXStencil.UILayout.State
---@field flags FOXStencil.Flags
---@field dirty boolean?
local class = {}
---@alias FOXStencil.UILayout.Constructor FOXStencil.UILayout|fun(styles: FOXStencil.UILayout.Styles): FOXStencil.UILayout

---@class FOXStencil.UILayout.State
---@field visible boolean

---@class FOXStencil.Flags
---@field is_icon boolean? # Icon elements can be applied to components which take icons

local algorithm = require("./algorithm")

local build_styles = require("./styles")

local model = require("./renderer/model")

---Creates a new layout with the given styles
---@param styles FOXStencil.UILayout.Styles
---@param parent FOXStencil.UILayout?
---@return FOXStencil.UILayout
---@nodiscard
local function new(styles, parent)
	local layout = setmetatable({
		styles = build_styles(styles),
		parent = parent,
		children = {},
		state = { visible = true },
		flags = {},
		dirty = true,
	}, {
		__index = class,
		__type = "FOXStencil.UILayout",
	}) --[[@as FOXStencil.UILayout]]

	layout.model = model(layout)

	-- Automatically add children

	for i = 1, #styles do
		layout:addChild(styles[i])
	end
	if styles.children then
		for _, child in pairs(styles.children) do
			layout:addChild(child)
		end
	end

	return layout
end

---Runs the layout algorithm
---@param self FOXStencil.UILayout
function class:update()
	algorithm(self)
end

---@param self FOXStencil.UILayout
---@param child FOXStencil.UILayout|FOXStencil.UILayout.Styles
function class:addChild(child)
	-- check.is_container(self.part)

	if type(child) == "table" then
		---@cast child FOXStencil.UILayout.Styles
		child = new(child, self)
	elseif child.styles and child.styles.sizing == nil then
		---@cast child FOXStencil.UILayout
		child = child:copy()
	end

	---@cast child FOXStencil.UILayout
	child.model:moveTo(self.model)
	self.children[#self.children + 1] = child
end

---@param state boolean?
function class:visible(state)
	state = state == nil and true or state --[[@as boolean]]
	self.model:visible(state)
	self.state.visible = state
end

---@param self FOXStencil.UILayout
---@return FOXStencil.UILayout
---@nodiscard
function class:copy()
	local layout = setmetatable({
		styles = self.styles:copy(),
		state = { visible = self.state.visible },
	}, {
		__index = self,
		__type = type(self),
	}) --[[@as FOXStencil.UIComponent]]

	layout.model = self.model:copy(layout)

	return layout
end

---Removes this node from its parent
---@param self FOXStencil.UILayout
function class:remove()
	self.model:remove()
	self.parent = nil
end

return setmetatable(class, {
	__call = function(_, styles)
		return new(styles)
	end,
}) --[[@as FOXStencil.UILayout.Constructor]]
