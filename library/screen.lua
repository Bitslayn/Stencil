---@class FOXStencil.Screen
---@field root ModelPart
---@field children FOXStencil.Layout[]
local class = {}

---@return FOXStencil.Screen
---@nodiscard
local function new(root)
	return setmetatable({
		root = root,
		children = {},
	}, {
		__index = class,
		__type = "FOXStencil.Screen",
	})
end

---@param layout FOXStencil.Layout
function class:addChild(layout)
	self.children[#self.children + 1] = layout
	layout.root:moveTo(self.root)
end

---@param layout FOXStencil.Screen|FOXStencil.Layout
---@return FOXStencil.Layout?
local function get_hovered(layout, pos)
	local _pos = pos

	if type(layout) == "FOXStencil.Layout" then
		if not (layout.styles.pos <= _pos and _pos <= layout.styles.pos + layout.styles.size) then return end
		_pos = pos - layout.styles.pos
	end

	for i = 1, #layout.children do
		local hovered = get_hovered(layout.children[i], _pos)
		if hovered then return hovered end
	end

	if type(layout) == "FOXStencil.Layout" then
		return layout
	end
end

---@param pos Vector2
function class:hover(pos)
	local hovered = get_hovered(self, pos)
	host:actionbar(tostring(hovered))
end

return new
