---@class FOXStencil.Screen: FOXStencil.Screen.Class
---@field root ModelPart
---@field children FOXStencil.UINode[]
---@class FOXStencil.Screen.Class
local class = {}
---@alias FOXStencil.Screen.Builder FOXStencil.Screen.Class|fun(root: ModelPart): FOXStencil.Screen

---@param self FOXStencil.Screen
---@param layout FOXStencil.Layout|FOXStencil.Element
function class:addChild(layout)
	layout:update()
	layout = layout:copy()
	self.children[#self.children + 1] = layout
	layout.root:moveTo(self.root)
end

---@param layout FOXStencil.UINode
---@return FOXStencil.Element?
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

---@type FOXStencil.Element?
local last_hovered
---@type FOXStencil.Element?
local last_pressed

---@param self FOXStencil.Screen
---@param state boolean
function class:press(state)
	-- A button remains pressed until unpress
	if state then
		if last_pressed and last_pressed ~= last_hovered then
			-- Edge case if a press happens twice without an unpress
			last_pressed.state.press = false
			last_pressed.state.event_interact(last_pressed, last_pressed.state)
		end
		last_pressed = nil
		if last_hovered then
			last_pressed = last_hovered
			last_pressed.state.press = true
			last_pressed.state.event_interact(last_pressed, last_pressed.state)
		end
	elseif last_pressed then
		last_pressed.state.press = false
		last_pressed.state.event_interact(last_pressed, last_pressed.state)

		if last_pressed == last_hovered then
			last_pressed.state.event_click(last_pressed, last_pressed.state)
		end
		last_pressed = nil
	end
end

---@param self FOXStencil.Screen
---@param pos Vector2?
function class:hover(pos)
	---@diagnostic disable-next-line: param-type-mismatch
	local hovered = pos and get_hovered(self, pos)
	if hovered == last_hovered then return end

	if last_hovered then
		last_hovered.state.hover = false
		last_hovered.state.event_interact(last_hovered, last_hovered.state)
	end
	if hovered then
		hovered.state.hover = true
		hovered.state.event_interact(hovered, hovered.state)
	end

	last_hovered = hovered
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
