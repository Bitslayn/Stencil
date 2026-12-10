---@class FOXStencil.Screen
---@field root ModelPart
local class = {}

---@return FOXStencil.Screen
---@nodiscard
local function new(root)
	return setmetatable({
		root = root,
	}, {
		__index = class,
		__type = "FOXStencil.Screen",
	})
end

-- ---@param layout FOXStencil.Screen|FOXStencil.Element
-- ---@return FOXStencil.Element?
-- local function get_hovered(layout, pos)
-- 	local _pos = pos

-- 	if type(layout) == "FOXStencil.Layout" then
-- 		if not (layout.styles.pos <= _pos and _pos <= layout.styles.pos + layout.styles.size) then return end
-- 		_pos = pos - layout.styles.pos

-- 		if #layout.children == 0 then
-- 			return layout
-- 		end
-- 	end

-- 	for i = 1, #layout.children do
-- 		local hovered = get_hovered(layout.children[i], _pos)
-- 		if hovered then return hovered end
-- 	end
-- end

-- ---@type FOXStencil.Element?
-- local last_hovered
-- function class:hover(pos)
-- 	if last_hovered then
-- 		last_hovered.root:visible(true)
-- 	end
-- 	local hovered = get_hovered(self, pos)
-- 	if hovered then
-- 		hovered.root:visible(false)
-- 	end
-- 	last_hovered = hovered
-- end

return new
