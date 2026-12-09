---@class FOXStencil.Styles: FOXStencil.Styles.*INTERNAL*
---@field sizing FOXStencil.Styles.Sizing?
---@field label FOXStencil.Styles.Label?
---@field sprite FOXStencil.Styles.Sprite?
---@field border FOXStencil.Styles.Border?
---@field children (FOXStencil.Layout|FOXStencil.Styles)[]?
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
---@field baked boolean?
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
---@field root ModelPart
---@field part ModelPart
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
	if layout.styles.baked then return end

	restore(layout)
	for i = 1, #layout.children do
		restore_all(layout.children[i])
	end
end

---@param layout FOXStencil.Layout
local function draw(layout)
	-- Recurse

	local len = #layout.children
	for i = 1, len do
		draw(layout.children[i])
	end

	-- Draw elements

	layout.root:pos(-layout.styles.pos:augmented())
	for i = 1, #layout.layers do
		layout.layers[i]:draw()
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

	draw(layout)
end

local label = require("../layers/label")
local sprite = require("../layers/sprite")
local border = require("../layers/border")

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
		children = {},
		root = self.root:copy("root"),
	}, {
		__index = class,
		__styles = setmetatable(styles, { __index = default_styles }),
		__deepstyles = {
			sizing = styles.sizing and setmetatable(styles.sizing, { __index = default_sizing }),
			label = styles.label and setmetatable(styles.label, { __index = default_label }),
			sprite = styles.sprite and setmetatable(styles.sprite, { __index = default_sprite }),
			border = styles.border and setmetatable(styles.border, { __index = default_border }),
		},
		__type = "FOXStencil.Layout",
	})

	return layout
end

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
		__styles = setmetatable(styles, { __index = default_styles }),
		__deepstyles = {
			sizing = styles.sizing and setmetatable(styles.sizing, { __index = default_sizing }),
			label = styles.label and setmetatable(styles.label, { __index = default_label }),
			sprite = styles.sprite and setmetatable(styles.sprite, { __index = default_sprite }),
			border = styles.border and setmetatable(styles.border, { __index = default_border }),
		},
		__type = "FOXStencil.Layout",
	})

	restore(layout)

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

	styles.baked = true

	return layout
end

return { new = new }
