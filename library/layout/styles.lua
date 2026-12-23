---@alias FOXStencil.UINode.Styles.Child FOXStencil.UINode.Styles|FOXStencil.UINode

---@class FOXStencil.UINode.Styles
---@field private [integer] FOXStencil.UINode.Styles.Child
---@field pos Vector2?
---@field size Vector2?
---@field sizing FOXStencil.UINode.Styles.Sizing?
---@field color Vector3|Vector4?
---@field align Vector2?
---@field margin Vector4?
---@field padding Vector4?
---@field gap number?
---@field justify number?
---@field shift Vector2?
---@field vertical boolean?
---@field label FOXStencil.UINode.Styles.Label?
---@field sprite FOXStencil.UINode.Styles.Sprite?
---@field border FOXStencil.UINode.Styles.Border?
---@field children FOXStencil.UINode.Styles.Child[]?
local default_styles = {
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

---@class FOXStencil.UINode.Styles.Sizing
---@field min Vector2?
---@field max Vector2?
local default_sizing = {
	min = vec(0, 0),
	max = vec(math.huge, math.huge),
}

---@class FOXStencil.UINode.Styles.Label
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

---@class FOXStencil.UINode.Styles.Sprite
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

---@class FOXStencil.UINode.Styles.Border
---@field weight Vector4?
---@field extend Vector4?
local default_border = {
	extend = vec(0, 0, 0, 0),
	weight = vec(0, 0, 0, 0),
}

---@class FOXStencil.UINode.StylesComponent: FOXStencil.UINode.Styles
local class = {}

setmetatable(default_styles, { __index = class })

---@generic t
---@param source t?
---@param default t
---@return t?
---@overload fun(source: t, default: t): t
local function create_shadow(source, default)
	if not source then return end

	-- self > shadow > source > default
	-- Modifications are applied to either shadow or source, allowing shadow the ability for restoring

	local meta = getmetatable(source)
	if not (meta and meta.__shadow) then
		setmetatable(source, { __index = default })
	end

	local shadow = {}
	setmetatable(shadow, { __index = source })

	return setmetatable({}, {
		__mutate = true,
		__source = source,
		__shadow = shadow,
		__index = shadow,
		__newindex = source,
	})
end

---@param styles FOXStencil.UINode.Styles
---@return FOXStencil.UINode.StylesComponent
---@nodiscard
local function new(styles)
	styles = create_shadow(styles or {}, default_styles) --[[@as FOXStencil.UINode.Styles]]
	styles.sizing = create_shadow(styles.sizing, default_sizing)
	styles.label = create_shadow(styles.label, default_label)
	styles.sprite = create_shadow(styles.sprite, default_sprite)
	styles.border = create_shadow(styles.border, default_border)
	return styles --[[@as FOXStencil.UINode.StylesComponent]]
end

---@return FOXStencil.UINode.StylesComponent
---@nodiscard
function class:copy()
	return new(self)
end

---@param self table
local function restore(self)
	if not self then return end
	local meta = getmetatable(self)
	meta.__shadow = setmetatable({}, { __index = meta.__source })
	meta.__index = meta.__shadow
	meta.__newindex = meta.__mutate and meta.__source or meta.__shadow
end

---Restores this component's styles
function class:restore()
	restore(self)
	restore(self.sizing)
	restore(self.label)
	restore(self.sprite)
	restore(self.border)
end

---@param self table
---@param state boolean
local function mutate(self, state)
	if not self then return end
	local meta = getmetatable(self)
	meta.__mutate = state
	meta.__newindex = state and meta.__source or meta.__shadow
end

---Sets whether modifications made to the styles table are restorable
---
---A state of `true` means modifications *cannot* be restored
---@param state boolean
function class:mutate(state)
	mutate(self, state)
	mutate(self.sizing, state)
	mutate(self.label, state)
	mutate(self.sprite, state)
	mutate(self.border, state)
end

return new
