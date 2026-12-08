---@class FOXStencil.Styles: FOXStencil.Styles.*INTERNAL*
---@field sizing FOXStencil.Styles.Sizing?
---@field label FOXStencil.Styles.Label?
---@field sprite FOXStencil.Styles.Sprite?
---@field border FOXStencil.Styles.Border?
---@field children FOXStencil.Styles[]?
---@class FOXStencil.Styles.*INTERNAL*
---@field pos Vector2?
---@field size Vector2?
---@field sizing FOXStencil.Styles.Sizing.*INTERNAL*?
---@field color Vector3|Vector4?
---@field align Vector2?
---@field margin Vector4?
---@field padding Vector4?
---@field gap number?
---@field justify number?
---@field vertical boolean?
---@field label FOXStencil.Styles.Label.*INTERNAL*?
---@field sprite FOXStencil.Styles.Sprite.*INTERNAL*?
---@field border FOXStencil.Styles.Border.*INTERNAL*?
---@field children FOXStencil.Styles.*INTERNAL*[]?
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


---@class FOXStencil.Styles.Sizing: FOXStencil.Styles.Sizing.*INTERNAL*
---@class FOXStencil.Styles.Sizing.*INTERNAL*
---@field min Vector2?
---@field max Vector2?
local default_sizing = {
	min = vec(0, 0),
	max = vec(0, 0),
}

---@class FOXStencil.Styles.Label: FOXStencil.Styles.Label.*INTERNAL*
---@class FOXStencil.Styles.Label.*INTERNAL*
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

---@class FOXStencil.Styles.Sprite: FOXStencil.Styles.Sprite.*INTERNAL*
---@class FOXStencil.Styles.Sprite.*INTERNAL*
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

---@class FOXStencil.Styles.Border: FOXStencil.Styles.Border.*INTERNAL*
---@class FOXStencil.Styles.Border.*INTERNAL*
---@field weight Vector4?
---@field extend Vector4?
local default_border = {
	extend = vec(0, 0, 0, 0),
	weight = vec(0, 0, 0, 0),
}

---@class FOXStencil.Layers
---@field draw function

---@class FOXStencil.Layout
---@field styles FOXStencil.Styles.*INTERNAL*
---@field children FOXStencil.Layout[]
---@field model ModelPart
---@field layers table<string, FOXStencil.Layers>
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
		__styles = setmetatable(styles, { __index = default_styles }),
		__deepstyles = {
			sizing = styles.sizing and setmetatable(styles.sizing, { __index = default_sizing }),
			label = styles.label and setmetatable(styles.label, { __index = default_label }),
			sprite = styles.sprite and setmetatable(styles.sprite, { __index = default_sprite }),
			border = styles.border and setmetatable(styles.border, { __index = default_border }),
		},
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

return { new = new }
