local defaults = {}

---@class FOXStencil.Styles
---@field pos Vector2?
---@field size Vector2?
---@field sizing FOXStencil.Styles.Sizing?
---@field color Vector3|Vector4?
---@field align Vector2?
---@field margin Vector4?
---@field padding Vector4?
---@field gap number?
---@field justify number?
---@field vertical boolean?
---@field label FOXStencil.Styles.Label?
---@field sprite FOXStencil.Styles.Sprite?
---@field border FOXStencil.Styles.Border?
---@field children (FOXStencil.Styles|FOXStencil.Layout|FOXStencil.Element)[]?
defaults.styles = {
	pos = vec(0, 0),
	size = vec(0, 0),
	color = vec(1, 1, 1, 1),
	align = vec(0, 0),
	margin = vec(0, 0, 0, 0),
	padding = vec(0, 0, 0, 0),
	gap = 0,
	justify = 0,
	shift = vec(0, 0),
	vertical = false,
}

---@class FOXStencil.Styles.Sizing
---@field min Vector2?
---@field max Vector2?
defaults.sizing = {
	min = vec(0, 0),
	max = vec(math.huge, math.huge),
}

---@class FOXStencil.Styles.Label
---@field text string?
---@field scale number?
---@field shadow boolean?
---@field outline Vector3?
---@field wrap boolean?
defaults.label = {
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
defaults.sprite = {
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
defaults.border = {
	extend = vec(0, 0, 0, 0),
	weight = vec(0, 0, 0, 0),
}

return defaults
