---@class FOXStencil.Screen: FOXStencil.Screen.Class
---@field root ModelPart
---@field children FOXStencil.UINode[]
---@class FOXStencil.Screen.Class
local class = {}
---@alias FOXStencil.Screen.Builder FOXStencil.Screen.Class|fun(root: ModelPart): FOXStencil.Screen

---@param self FOXStencil.Screen
---@param layout FOXStencil.UINode|FOXStencil.UIComponent
function class:addChild(layout)
	layout:update()
	layout = layout:copy()
	self.children[#self.children + 1] = layout
	layout.root:moveTo(self.root)
end

---@param layout FOXStencil.UINode
---@return FOXStencil.UIComponent?
local function get_hovered(layout, pos)
	local _pos = pos

	if type(layout) == "FOXStencil.Layout" or type(layout) == "FOXStencil.Element" then
		if not (layout.styles.pos <= _pos and _pos <= layout.styles.pos + layout.styles.size) then return end
		_pos = pos - layout.styles.pos
	end

	for i = 1, #layout.children do
		local hovered = get_hovered(layout.children[i], _pos)
		if hovered then return hovered end
	end

	if type(layout) == "FOXStencil.Element" then
		return layout
	end
end

---@type FOXStencil.UIComponent?
local hovered
---@type FOXStencil.UIComponent?
local pressed

---@param self FOXStencil.Screen
---@param state boolean
function class:press(state)
	-- A button remains pressed until unpress
	if state then
		if pressed and pressed ~= hovered then
			-- Edge case if a press happens twice without an unpress
			pressed.state.press = false
			pressed.state.event_interact(pressed, pressed.state)
		end
		pressed = nil
		if hovered then
			pressed = hovered
			pressed.state.press = true
			pressed.state.event_interact(pressed, pressed.state)
		end
	elseif pressed then
		pressed.state.press = false
		pressed.state.event_interact(pressed, pressed.state)

		if pressed == hovered then
			pressed.state.event_click(pressed, pressed.state)
		end
		pressed = nil
	end
end

---@param self FOXStencil.Screen
---@param pos Vector2?
function class:hover(pos)
	---@diagnostic disable-next-line: param-type-mismatch
	local element = pos and get_hovered(self, pos)
	if element == hovered then return end

	if hovered then
		hovered.state.hover = false
		hovered.state.event_interact(hovered, hovered.state)
	end
	if element then
		element.state.hover = true
		element.state.event_interact(element, element.state)
	end

	hovered = element
end

---@return FOXStencil.Screen
---@nodiscard
local function new(root)
	return setmetatable({
		root = root,
		children = {},
	}, {
		__index = class,
		__type = "FOXStencil.Screen",
	}) --[[@as FOXStencil.Screen]]
end

return setmetatable(class, {
	__call = function(_, root)
		return new(root)
	end,
}) --[[@as FOXStencil.Screen.Builder]]
