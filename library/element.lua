--[[
Elements hold onto a single layout which can be hotswapped causing a rebuild if the size changes
The layout for container elements is NOT hotswappable
It is possible to set which layout children get parented to in container elements
Layouts are immutable STOP THINKING ABOUT IT
]]

-- TODO extended sprites need to escape their bounds + other qol tweaks

---@class FOXStencil.Element
local class = {}

---@return FOXStencil.Element
---@nodiscard
local function new(root)
	return setmetatable({
	}, {
		__index = class,
		__type = "FOXStencil.Element",
	})
end

return new
