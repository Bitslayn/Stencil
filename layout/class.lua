---@class FOXStencil.Styles
---@field pos Vector2?
---@field size Vector2?
---@field sizing FOXStencil.Styles.Sizing?
---@field color Vector3|Vector4?
---@field align Vector2?
---@field margin Vector4?
---@field padding Vector4?
---@field gap number? DEPRECATION NOTICE
---@field justify number? DEPRECATION NOTICE
---@field vertical boolean?
---@field label FOXStencil.Styles.Label?
---@field sprite FOXStencil.Styles.Sprite?
---@field border FOXStencil.Styles.Border?
---@field children FOXStencil.Styles[]?
local default_styles = {
	pos = vec(0, 0),
	size = vec(0, 0),
	color = vec(1, 1, 1, 1),
	align = vec(0, 0),
	margin = vec(0, 0, 0, 0),
	padding = vec(0, 0, 0, 0),
	gap = 0,
	justify = 0,
	vertical = false,
}

---@class FOXStencil.Styles.Sizing
---@field min Vector2?
---@field max Vector2?
local default_sizing = {
	min = vec(0, 0),
	max = vec(0, 0),
}

---@class FOXStencil.Styles.Label
---@field text string?
---@field scale number?
---@field shadow boolean?
---@field outline Vector3?
---@field wrap boolean?
local default_label = {
	text = "",
	scale = 1,
	shadow = false,
	outline = nil,
	wrap = true,
}

---@class FOXStencil.Styles.Sprite
---@field texture Texture?
---@field uv_pos Vector2?
---@field uv_size Vector2?
---@field grid boolean?
---@field extend Vector4?
---@field slice Vector4?
local default_sprite = {
	texture = nil,
	uv_pos = vec(0, 0),
	uv_size = vec(0, 0),
	grid = false,
	extend = vec(0, 0, 0, 0),
	slice = vec(0, 0, 0, 0),
}

---@class FOXStencil.Styles.Border
---@field weight Vector4?
---@field extend Vector4?
local default_border = {
	extend = vec(0, 0, 0, 0),
	weight = vec(0, 0, 0, 0),
}

---@class FOXStencil.Layers
---@field draw function

---@class FOXStencil.Layout
---@field styles FOXStencil.Styles
---@field children FOXStencil.Layout[]
---@field model ModelPart
---@field layers table<string, FOXStencil.Layers>
local class = {}

local function restore(layout)
	local meta = getmetatable(layout)
	layout.styles = setmetatable({}, { __index = setmetatable(meta.styles, { __index = default_styles }) })

	layout.styles.sizing = layout.styles.sizing and setmetatable({}, { __index = setmetatable(meta.sizing, { __index = default_sizing }) }) or nil
	layout.styles.label = layout.styles.label and setmetatable({}, { __index = setmetatable(meta.label, { __index = default_label }) }) or nil
	layout.styles.sprite = layout.styles.sprite and setmetatable({}, { __index = setmetatable(meta.sprite, { __index = default_sprite }) }) or nil
	layout.styles.border = layout.styles.border and setmetatable({}, { __index = setmetatable(meta.border, { __index = default_border }) }) or nil
end

local function restore_all(layout)
	restore(layout)
	for i = 1, #layout.children do
		restore_all(layout.children[i])
	end
end

local algorithm = require("./algorithm")

function class:layout()
	restore_all(self)

	algorithm.size(self, 1)
	algorithm.grow(self, 1)
	algorithm.size(self, 2)
	algorithm.grow(self, 2)
	algorithm.position(self)

	algorithm.draw(self)
end

function class:draw()
	self.model:pos(-self.styles.pos:augmented())
	self.layers.label:draw()
	self.layers.sprite:draw()
	self.layers.border:draw()
end

local label = require("../layers/label")
local sprite = require("../layers/sprite")
local border = require("../layers/border")

---Creates a new layout with the given styles
---@param styles FOXStencil.Styles
---@param parent ModelPart?
---@return FOXStencil.Layout
local function new(styles, parent)
	local self = setmetatable({
		children = {},
		model = parent and parent:newPart("layout") or models:newPart("layout"):remove(),
	}, {
		__index = class,
		styles = styles,
		sizing = styles.sizing,
		label = styles.label,
		sprite = styles.sprite,
		border = styles.border,
	})

	restore(self)

	self.layers = {
		label = label(self),
		sprite = sprite(self),
		border = border(self),
	}

	if styles.children then
		for i = 1, #styles.children do
			self.children[i] = new(styles.children[i], self.model)
		end
	end

	return self
end

return new
