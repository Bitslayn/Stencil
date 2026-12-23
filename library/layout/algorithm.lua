---@param node FOXStencil.UINode
local function restore(node)
	node.styles:mutate(false)

	if not node.dirty then return end
	node.styles:restore()

	for i = 1, #node.children do
		restore(node.children[i])
	end
end

---@param node FOXStencil.UINode
local function draw(node)
	node.root:pos(-node.styles.pos:augmented())
	node.styles:mutate(true)

	if not node.dirty then return end
	node:draw()

	node.dirty = false

	for i = 1, #node.children do
		draw(node.children[i])
	end
end

---@param styles FOXStencil.UINode.Styles
---@return integer, integer
local function rotate(styles)
	local dir = styles.vertical and 2 or 1
	local a = dir
	local b = dir % 2 + 1

	return a, b
end

---@param styles FOXStencil.UINode.Styles
---@return [([number, number]), [number, number]]
local function pad(styles)
	return {
		{ styles.padding[4], styles.padding[2] }, -- x: left, right
		{ styles.padding[1], styles.padding[3] }, -- y: top, bottom
	}
end

---Recursively calculates size of all children
---@param node FOXStencil.UINode
---@param axis integer
local function layout_size(node, axis)
	if not node.dirty then return end
	local styles = node.styles
	local a, b = rotate(styles)
	local p = pad(styles)

	-- Initialize
	styles.size = styles.size:copy()
	if styles.sizing then
		styles.sizing.min = styles.sizing.min:copy()
		styles.size[1] = math.clamp(styles.size[1], styles.sizing.min[1], styles.sizing.max[1])
		styles.size[2] = math.clamp(styles.size[2], styles.sizing.min[2], styles.sizing.max[2])
	end

	-- Fit children

	local size = 0
	for i = 1, #node.children do
		local child = node.children[i].styles
		layout_size(node.children[i], axis)

		if axis == a then
			size = size + child.size[a]
			if styles.sizing and child.sizing then
				styles.sizing.min[a] = styles.sizing.min[a] + child.sizing.min[a]
			end
		else
			styles.size[b] = math.max(styles.size[b], child.size[b])
			if styles.sizing and child.sizing then
				styles.sizing.min[b] = math.max(styles.sizing.min[b], child.sizing.min[b])
			end
		end
	end
	styles.size[a] = math.max(styles.size[a], size)

	-- Gap & Padding

	if a == axis then
		styles.size[axis] = styles.size[axis] + styles.gap * (#node.children - 1)
	end

	styles.size[axis] = styles.size[axis] + p[axis][1] + p[axis][2]

	-- Fit label

	if styles.label then
		local wrd_size = client.getTextDimensions(styles.label.text, styles.size.x) * styles.label.scale
		styles.size[axis] = math.max(styles.size[axis], wrd_size[axis])
	end
end

---Recursively grows child elements
---@param node FOXStencil.UINode
---@param axis integer
local function layout_grow(node, axis)
	if not node.dirty then return end
	local styles = node.styles
	local a, b = rotate(styles)
	local p = pad(styles)

	-- Find flexible

	---@type FOXStencil.UINode.Styles[]
	local flexible = {}

	for i = 1, #node.children do
		local child = node.children[i].styles
		if child.sizing then
			if axis == a then
				table.insert(flexible, child)
			else
				local size = styles.size[b] - p[b][1] - p[b][2]
				child.size[b] = math.clamp(size, child.sizing.min[b], child.sizing.max[b])
			end
		end
	end

	-- Calculate remaining size

	local rem = styles.size[a] - p[a][1] - p[a][2]
	for i = 1, #node.children do
		rem = rem - node.children[i].styles.size[a]
	end
	rem = rem - styles.gap * (#node.children - 1)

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

	for i = 1, #node.children do
		layout_grow(node.children[i], axis)
	end
end

---Recursively calculates position of all children
---@param node FOXStencil.UINode
local function layout_position(node)
	if not node.dirty then return end
	local styles = node.styles
	local a, b = rotate(styles)
	local p = pad(styles)

	-- Distribute

	local offset = p[a][1]
	for i = 1, #node.children do
		local child = node.children[i].styles
		layout_position(node.children[i])

		-- Initialize
		child.pos = child.pos:copy()

		child.pos[a] = child.pos[a] + offset
		child.pos[b] = child.pos[b] + p[b][1]
		offset = offset + child.size[a] + styles.gap
	end

	-- Align & Justify

	local rem = math.max(styles.size[a] - offset + styles.gap - p[a][2], 0)
	local inner = rem * styles.justify
	local outer = rem * -(styles.justify - 1)
	local gap = #node.children > 1 and inner / (#node.children - 1) or 0

	local y = math.max(styles.size[b] - p[b][1] - p[b][2], 0)

	for i = 1, #node.children do
		local child = node.children[i].styles
		child.pos[a] = child.pos[a] + gap * (i - 1) + (outer * styles.align[a])
		child.pos[b] = child.pos[b] + ((y - child.size[b]) * styles.align[b])
		child.pos = child.pos + styles.shift
	end
end

---@param node FOXStencil.UINode
local function render(node)
	restore(node)

	layout_size(node, 1)
	layout_grow(node, 1)
	layout_size(node, 2)
	layout_grow(node, 2)
	layout_position(node)

	draw(node)
end

return render
