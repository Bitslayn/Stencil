---@class FOXStencil.Layout: FOXStencil.Layout.Class
---@field styles FOXStencil.Styles
---@field children FOXStencil.Layout[]
---@field root ModelPart
---@field part ModelPart
---@field layers FOXStencil.Layers.Any[]
---@field baked boolean
---@field temp table
---@class FOXStencil.Layout.Class
local class = {}
---@alias FOXStencil.Layout.Builder FOXStencil.Layout.Class|fun(styles: FOXStencil.Styles): FOXStencil.Layout

---@param layout FOXStencil.Layout
local function restore(layout)
	layout.styles = setmetatable({}, { __index = layout.temp.__styles })
	for key, value in pairs(layout.temp.__deepstyles) do
		layout.styles[key] = setmetatable({}, { __index = value })
	end
end

---@param layout FOXStencil.Layout
local function restore_all(layout)
	restore(layout)
	if layout.baked then return end
	for i = 1, #layout.children do
		restore_all(layout.children[i])
	end
end

---@param layout FOXStencil.Layout
local function draw(layout)
	layout.root:pos(-layout.styles.pos:augmented())
	for i = 1, #layout.layers do
		layout.layers[i]:draw()
	end
end

---@param layout FOXStencil.Layout
local function draw_all(layout)
	draw(layout)
	if layout.baked then return end
	for i = 1, #layout.children do
		draw_all(layout.children[i])
	end
end

local algorithm = require("./algorithm")

---@param layout FOXStencil.Layout
local function render(layout)
	restore_all(layout)

	algorithm.size(layout, 1)
	algorithm.grow(layout, 1)
	algorithm.size(layout, 2)
	algorithm.grow(layout, 2)
	algorithm.position(layout)

	draw_all(layout)
end

---@alias FOXStencil.Layers.Any FOXStencil.Layers.Border|FOXStencil.Layers.Label|FOXStencil.Layers.Sprite

local label = require("./layers/label")
local sprite = require("./layers/sprite")
local border = require("./layers/border")

local defaults = require("./defaults")

---Creates a new layout with the given styles
---@param styles FOXStencil.Styles
---@param parent ModelPart?
---@return FOXStencil.Layout
local function new(styles, parent)
	local root = parent and parent:newPart("root") or models:newPart("root"):remove()
	local part = root:newPart("part")

	local layout = setmetatable({
		children = {},
		root = root,
		part = part,
		temp = {
			__styles = setmetatable(styles, { __index = defaults.styles }),
			__deepstyles = {
				sizing = styles.sizing and setmetatable(styles.sizing, { __index = defaults.sizing }),
				label = styles.label and setmetatable(styles.label, { __index = defaults.label }),
				sprite = styles.sprite and setmetatable(styles.sprite, { __index = defaults.sprite }),
				border = styles.border and setmetatable(styles.border, { __index = defaults.border }),
			},
		},
	}, {
		__index = class,
		__type = "FOXStencil.Layout",
	}) --[[@as FOXStencil.Layout]]

	layout.layers = {
		label(layout),
		sprite(layout),
		border(layout),
	}

	if styles.children then
		for i = 1, #styles.children do
			local child = styles.children[i]
			if child == nil then
				error("children table contains holes", 2)
			end
			if type(child) == "FOXStencil.Layout" or type(child) == "FOXStencil.Element" then
				layout.children[i] = child.styles.sizing == nil and child:copy() or child
				layout.children[i].root:moveTo(layout.part)
			else
				layout.children[i] = new(child --[[@as FOXStencil.Styles]], layout.part)
			end
		end
	end

	render(layout)

	return layout
end

---@param self FOXStencil.Layout
---@return FOXStencil.Layout
---@nodiscard
function class:copy()
	local styles = {}
	for key, value in pairs(self.styles) do
		styles[key] = value
	end

	local layout = setmetatable({
		styles = styles,
		layers = {},
		children = self.children,
		root = self.root:copy("root"),
		baked = true,
		temp = {
			__styles = setmetatable(styles, { __index = defaults.styles }),
			__deepstyles = {},
		},
	}, {
		__index = class,
		__type = "FOXStencil.Layout",
	}) --[[@as FOXStencil.Layout]]

	return layout
end

return setmetatable(class, {
	__call = function(_, styles)
		return new(styles)
	end
}) --[[@as FOXStencil.Layout.Builder]]
