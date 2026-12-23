---@class FOXStencil.UIElement: FOXStencil.UINode
---@class FOXStencil.UINode: FOXStencil.UINode.Class
---@field styles FOXStencil.UINode.StylesComponent
---@field parent FOXStencil.UINode?
---@field children FOXStencil.UINode[]
---@field root ModelPart A pivot that can be transformed and duplicated. Unique to each node
---@field part ModelPart? A part that contains all layers of the source node
---@field layers table<string, FOXStencil.Layers.Any>?
---@field dirty boolean?
---@class FOXStencil.UINode.Class
local class = {}
---@alias FOXStencil.UINode.Builder FOXStencil.UINode.Class|fun(styles: FOXStencil.UINode.Styles): FOXStencil.UIElement

local algorithm = require("./algorithm")

local build_styles = require("./styles")

local check = require("./check")

---@alias FOXStencil.Layers.Any FOXStencil.Layers.Border|FOXStencil.Layers.Label|FOXStencil.Layers.Sprite
local layer_builders = {
	border = require("./layers/border"),
	label = require("./layers/label"),
	sprite = require("./layers/sprite"),
}

---Creates a new layout with the given styles
---@param styles FOXStencil.UINode.Styles
---@param parent FOXStencil.UINode?
---@return FOXStencil.UIElement
local function new(styles, parent)
	local root = models:newPart("root"):remove()
	local part = root:newPart("part")

	local layout = setmetatable({
		styles = build_styles(styles),
		parent = parent,
		children = {},
		root = root,
		part = part,
		layers = {},
		dirty = true,
	}, {
		__index = class,
		__type = "FOXStencil.UINode",
	}) --[[@as FOXStencil.UIElement]]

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

---Redraws this layout's appearance
---@param self FOXStencil.UINode
function class:draw()
	self.root:pos(-self.styles.pos:augmented())

	-- Initialize layers that haven't been initialized yet, then redraw the layer

	if not self.layers then return end
	for key in pairs(layer_builders) do
		if self.styles[key] then
			if not self.layers[key] then
				self.layers[key] = layer_builders[key](self)
			end
			self.layers[key]:draw()
		end
	end
end

---Runs the layout algorithm
---@param self FOXStencil.UINode
function class:update()
	algorithm(self)
end

---@param self FOXStencil.UINode
---@param child FOXStencil.UINode.Styles.Child
function class:addChild(child)
	check.is_container(self.part)

	-- TODO remove type casting after types have been migrated
	if type(child) == "table" then
		---@cast child FOXStencil.UINode.Styles
		child = new(child, self)
	elseif --[[@cast child FOXStencil.UINode]] child.styles and child.styles.sizing == nil then
		child = child:copy()
	end

	child.root:moveTo(self.part)
	---@cast child FOXStencil.UIComponent
	self.children[#self.children + 1] = child
end

---@param self FOXStencil.UINode
---@return FOXStencil.UINode
---@nodiscard
function class:copy()
	local layout = setmetatable({
		styles = self.styles:copy(),
		root = self.root:copy("root"),
	}, {
		__index = self,
		__type = type(self),
	}) --[[@as FOXStencil.UIComponent]]

	return layout
end

---Removes this node from its parent
---@param self FOXStencil.UINode
function class:remove()
	self.root:remove()
	self.parent = nil
end

return setmetatable(class, {
	__call = function(_, styles)
		return new(styles)
	end,
}) --[[@as FOXStencil.UINode.Builder]]
