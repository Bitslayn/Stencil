---@class FOXStencil.Layout
---@field styles FOXStencil.Styles.*INTERNAL*
---@field children FOXStencil.Layout[]
---@field root ModelPart
---@field part ModelPart
---@field layers table<string, FOXStencil.Layers>
---@field baked boolean
local class = {}

---@param layout FOXStencil.Layout
local function restore(layout)
	layout.styles = setmetatable({}, { __index = getmetatable(layout).__styles })
	for key, value in pairs(getmetatable(layout).__deepstyles) do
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

---@class FOXStencil.Layers
---@field draw function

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
	}, {
		__index = class,
		__styles = setmetatable(styles, { __index = defaults.styles }),
		__deepstyles = {
			sizing = styles.sizing and setmetatable(styles.sizing, { __index = defaults.sizing }),
			label = styles.label and setmetatable(styles.label, { __index = defaults.label }),
			sprite = styles.sprite and setmetatable(styles.sprite, { __index = defaults.sprite }),
			border = styles.border and setmetatable(styles.border, { __index = defaults.border }),
		},
		__type = "FOXStencil.Layout",
	})

	layout.layers = {
		label(layout),
		sprite(layout),
		border(layout),
	}

	if styles.children then
		for i = 1, #styles.children do
			local child = styles.children[i]
			if type(child) == "FOXStencil.Layout" then
				layout.children[i] = child:copy()
				layout.children[i].root:moveTo(layout.part)
			else
				layout.children[i] = new(child --[[@as FOXStencil.Styles]], layout.part)
			end
		end
	end

	render(layout)

	layout.baked = true

	return layout
end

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
	}, {
		__index = class,
		__styles = setmetatable(styles, { __index = defaults.styles }),
		__deepstyles = {
			sizing = styles.sizing and setmetatable(styles.sizing, { __index = defaults.sizing }),
			label = styles.label and setmetatable(styles.label, { __index = defaults.label }),
			sprite = styles.sprite and setmetatable(styles.sprite, { __index = defaults.sprite }),
			border = styles.border and setmetatable(styles.border, { __index = defaults.border }),
		},
		__type = "FOXStencil.Layout",
	})

	return layout
end

return new
