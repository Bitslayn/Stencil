---@class FOXStencil.Styles
---@field pos Vector2?
---@field size Vector2?
---@field color Vector3|Vector4?
---@field sizing FOXStencil.Styles.Sizing?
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

---@class FOXStencil.Styles.Sizing
---@field min Vector2?
---@field max Vector2?

---@class FOXStencil.Styles.Label
---@field text string?
---@field scale number?
---@field shadow boolean?
---@field outline Vector3?
---@field wrap boolean?

---@class FOXStencil.Styles.Sprite
---@field texture Texture?
---@field uv_pos Vector2?
---@field uv_size Vector2?
---@field grid boolean?
---@field extend Vector4?
---@field slice Vector4?

---@class FOXStencil.Styles.Border
---@field weight Vector4?
---@field extend Vector4?

---@class FOXStencil.Layers
---@field draw function

---@class FOXStencil.Layout
---@field styles FOXStencil.Styles
---@field children FOXStencil.Layout[]
---@field model ModelPart
---@field layers table<string, FOXStencil.Layers>
local class = {}

---@type FOXStencil.Styles
local default = {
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

---Restores this layout's initial styles. Calling this outside the layout algorithm might have unintended consequences!
function class:restore()
	local styles = getmetatable(self).__styles
	self.styles = setmetatable({}, { __index = styles })
end

function class:draw()
	self.model:pos(-self.styles.pos:augmented())
	self.layers.label:draw()
	self.layers.sprite:draw()
	self.layers.border:draw()
end

local label = require("../layers/label")
local sprite = require("../layers/slice")
local border = require("../layers/border")

---Creates a new layout with the given styles
---@param styles FOXStencil.Styles
---@param parent ModelPart?
---@return FOXStencil.Layout
local function new(styles, parent)
	local self = setmetatable({
		styles = setmetatable({}, { __index = styles }),
		children = {},
		model = parent and parent:newPart("layout") or models:newPart("layout"):remove(),
	}, {
		__index = class,
		__styles = setmetatable(styles, { __index = default }),
	})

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

---@class FOXStencil.LayoutAlgorithm
local lib = {}

function class:layout()
	lib.restore(self)

	lib.size(self, 1)
	lib.grow(self, 1)
	lib.size(self, 2)
	lib.grow(self, 2)
	lib.position(self)

	lib.draw(self)
end

---@param styles FOXStencil.Styles
---@return integer, integer
local function rotate(styles)
	local dir = styles.vertical and 2 or 1
	local a = dir
	local b = dir % 2 + 1

	return a, b
end

---@param styles FOXStencil.Styles
---@return [{[1]: number, [2]: number}, {[1]: number, [2]: number}]
local function pad(styles)
	return {
		{ styles.padding[4], styles.padding[2] }, -- x: left, right
		{ styles.padding[1], styles.padding[3] }, -- y: top, bottom
	}
end

---Recursively restores all child layouts
---@param layout FOXStencil.Layout
function lib.restore(layout)
	layout:restore()
	for i = 1, #layout.children do
		lib.restore(layout.children[i])
	end
end

---Recursively calculates size of all children
---@param layout FOXStencil.Layout
---@param axis integer
function lib.size(layout, axis)
	local styles = layout.styles
	local a, b = rotate(styles)
	local p = pad(styles)

	-- Fit children

	local size = 0
	for i = 1, #layout.children do
		local child = layout.children[i].styles
		lib.size(layout.children[i], axis)

		if a == axis then
			size = size + child.size[a]
			if styles.sizing then
				styles.sizing.min[a] = styles.sizing.min[a] + child.sizing.min[a]
			end
		end
		if b == axis then
			styles.size[b] = math.max(styles.size[b], child.size[b])
			if styles.sizing then
				styles.sizing.min[b] = math.max(styles.sizing.min[b], child.sizing.min[b])
			end
		end
	end
	styles.size[a] = math.max(styles.size[a], size)

	-- Gap & Padding

	if a == axis then
		styles.size[axis] = styles.size[axis] + styles.gap * (#layout.children - 1)
	end

	styles.size[axis] = styles.size[axis] + p[axis][1] + p[axis][2]

	-- Fit label

	if styles.label then
		local wrd_size = client.getTextDimensions(styles.label.text or "", styles.size.x) * (styles.label.scale or 1)
		styles.size[axis] = math.max(styles.size[axis], wrd_size[axis])
	end
end

---Recursively grows child elements
---@param layout FOXStencil.Layout
---@param axis integer
function lib.grow(layout, axis)
	local styles = layout.styles
	local a, b = rotate(styles)
	local p = pad(styles)

	-- Find flexible

	---@type FOXStencil.Styles[]
	local flexible = {}

	for i = 1, #layout.children do
		local child = layout.children[i].styles
		if a == axis and child.sizing then
			table.insert(flexible, child)
		end
		if b == axis and child.sizing then
			child.size[axis] = styles.size[axis] - p[axis][1] - p[axis][2]
		end
	end

	-- Calculate remaining size

	local rem = styles.size[a] - p[a][1] - p[a][2]
	for i = 1, #layout.children do
		rem = rem - layout.children[i].styles.size[a]
	end
	rem = rem - styles.gap * (#layout.children - 1)

	-- Grow and shrink along layout

	while rem - rem % .25 ~= 0 and flexible[1] do
		local sign = math.sign(rem)
		local size_l = flexible[1].size[a]
		local size_r = math.huge
		local add = rem

		-- Find largest children

		for i = 1, #flexible do
			local child = flexible[i]
			local size = child.size[a]
			if size ~= size_l then
				if sign * size < sign * size_l then
					size_r = size_l
					size_l = size
				else
					size_r = math.min(size_r, size)
					add = size_r - size_l
				end
			end
		end

		-- Distributes remaining size

		add = math.min(add, rem / #flexible)

		-- Grows or shrinks largest children evenly, and pops off children that cannot be sized further

		for i, child in ipairs(flexible) do
			local size = child.size[a]
			local prev = size
			if size == size_l then
				size = size + add
				if size <= child.sizing.min[a] or size >= child.sizing.max[a] then
					size = math.clamp(size, child.sizing.min[a], child.sizing.max[a])
					table.remove(flexible, i)
				end
				rem = rem - (size - prev)
				child.size[a] = size
			end
		end
	end

	-- Recurse children

	for i = 1, #layout.children do
		lib.grow(layout.children[i], axis)
	end
end

---Recursively calculates position of all children
---@param layout FOXStencil.Layout
function lib.position(layout)
	local styles = layout.styles
	local a, b = rotate(styles)
	local p = pad(styles)

	-- Distribute

	local offset = p[a][1]
	for i = 1, #layout.children do
		local child = layout.children[i].styles
		lib.position(layout.children[i])

		local pos = { offset, p[b][1] }
		child.pos = child.pos + vec(pos[a], pos[b])

		offset = offset + child.size[a] + styles.gap
	end

	-- Align & Justify

	local rem = math.max(styles.size[a] - offset + styles.gap - p[a][2], 0)
	local inner = rem * styles.justify
	local outer = rem * -(styles.justify - 1)
	local gap = #layout.children > 1 and inner / (#layout.children - 1) or 0

	local y = math.max(styles.size[b] - p[b][1] - p[b][2], 0)

	for i = 1, #layout.children do
		local child = layout.children[i].styles
		child.pos[a] = child.pos[a] + gap * (i - 1) + (outer * styles.align[a])
		child.pos[b] = child.pos[b] + ((y - child.size[b]) * styles.align[b])
	end
end

---Creates ModelParts for this element and all of its children recursively
---@param layout FOXStencil.Layout
function lib.draw(layout)
	-- Recurse

	local len = #layout.children
	for i = 1, len do
		lib.draw(layout.children[i])
	end

	-- Draw elements

	layout:draw()
end

return lib
