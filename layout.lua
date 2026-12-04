---@class FOXStencil.Layouts
---@field default FOXStencil.Layout
---@field [string] FOXStencil.Layout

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
---@field children FOXStencil.Styles[]?

---@class FOXStencil.Styles.Sizing
---@field min Vector2?
---@field max Vector2?

---@class FOXStencil.Styles.Label
---@field text string?
---@field scale number?
---@field shadow boolean?
---@field wrap boolean?

---@class FOXStencil.Styles.Sprite
---@field texture Texture?
---@field uv_pos Vector2?
---@field uv_size Vector2?
---@field grid boolean?
---@field extend Vector4?
---@field slice Vector4?

---@class FOXStencil.Layout
---@field styles FOXStencil.Styles
---@field model ModelPart
local class = {}
class.__index = class

---@type FOXStencil.Styles
local default = {}

---Restores this layout's initial styles
function class:restore()
	local temp = {}
	setmetatable(self.styles, {
		__index = setmetatable(temp, {
			__index = default,
		}),
		__newindex = function(_, k, v)
			temp[k] = v
		end,
	})
end

---Creates a new layout with the given styles
---@param styles FOXStencil.Styles
---@return FOXStencil.Layout
local function new(styles)
	local self = setmetatable({
		styles = styles,
		model = models:newPart("layout"):remove(),
	}, class)
	self:restore()
	return self
end

---@class FOXStencil.LayoutAlgorithm
local lib = {}

---@param layout FOXStencil.Layout
---@return integer, integer
local function rotate(layout)
	local dir = layout.vertical and 2 or 1
	local a = dir
	local b = dir % 2 + 1

	return a, b
end

---@param layout FOXStencil.Layout
---@return [{[1]: number, [2]: number}, {[1]: number, [2]: number}]
local function pad(layout)
	return {
		{ layout.padding[4], layout.padding[2] }, -- x: left, right
		{ layout.padding[1], layout.padding[3] }, -- y: top, bottom
	}
end

---Recursively calculates size of all children
---@param layout FOXStencil.Layout
---@param axis integer
function lib.size(layout, axis)
	local a, b = rotate(layout)
	local p = pad(layout)

	-- Fit children

	local size = 0
	for i = 1, #layout.children do
		local child = layout.children[i]
		lib.size(child, axis)

		if a == axis then
			size = size + child.size[a]
			layout.sizing.min[a] = layout.sizing.min[a] + child.sizing.min[a]
		end
		if b == axis then
			layout.size[b] = math.max(layout.size[b], child.size[b])
			layout.sizing.min[b] = math.max(layout.sizing.min[b], child.sizing.min[b])
		end
	end
	layout.size[a] = math.max(layout.size[a], size)

	-- Gap & Padding

	if a == axis then
		layout.size[axis] = layout.size[axis] + layout.gap * (#layout.children - 1)
	end

	layout.size[axis] = layout.size[axis] + p[axis][1] + p[axis][2]

	-- Fit label

	if layout.label.text ~= "" and axis == 2 then
		local wrd_size = client.getTextDimensions(layout.label.text, layout.size.x) * layout.label.scale
		layout.size.y = math.max(layout.sizing.min.y, wrd_size.y)
	end
end

---Recursively grows child elements
---@param layout FOXStencil.Layout
---@param axis integer
function lib.grow(layout, axis)
	local a, b = rotate(layout)
	local p = pad(layout)

	-- Find flexible

	---@type FOXStencil.Layout[]
	local flexible = {}

	for i = 1, #layout.children do
		local child = layout.children[i]
		if a == axis and child.sizing then
			table.insert(flexible, child)
		end
		if b == axis and child.sizing then
			child.size[axis] = layout.size[axis] - p[axis][1] - p[axis][2]
		end
	end

	-- Calculate remaining size

	local rem = layout.size[a] - p[a][1] - p[a][2]
	for i = 1, #layout.children do
		rem = rem - layout.children[i].size[a]
	end
	rem = rem - layout.gap * (#layout.children - 1)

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
		local child = layout.children[i]
		lib.grow(child, axis)
	end
end

---Recursively calculates position of all children
---@param layout FOXStencil.Layout
function lib.position(layout)
	local a, b = rotate(layout)
	local p = pad(layout)

	-- Distribute

	local offset = p[a][1]
	for i = 1, #layout.children do
		local child = layout.children[i]
		lib.position(child)

		child.pos[a] = child.pos[a] + offset
		child.pos[b] = child.pos[b] + p[b][1]

		offset = offset + child.size[a] + layout.gap
	end

	-- Align & Justify

	local rem = math.max(layout.size[a] - offset + layout.gap - p[a][2], 0)
	local inner = rem * layout.justify
	local outer = rem * -(layout.justify - 1)
	local gap = #layout.children > 1 and inner / (#layout.children - 1) or 0

	local y = math.max(layout.size[b] - p[b][1] - p[b][2], 0)

	for i = 1, #layout.children do
		local child = layout.children[i]
		child.pos[a] = child.pos[a] + gap * (i - 1) + (outer * layout.align[a])
		child.pos[b] = child.pos[b] + ((y - child.size[b]) * layout.align[b])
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

	layout.layer = lace
	-- layout:draw()
end

return lib
