---@class FOXStencil.UIScreen: FOXStencil.UIScreen.Class
---@field model FOXStencil.Model
---@field children FOXStencil.UIElement[]
---@class FOXStencil.UIScreen.Class
local class = {}
---@alias FOXStencil.UIScreen.Builder FOXStencil.UIScreen.Class|fun(root: ModelPart): FOXStencil.UIScreen

local model = require("./renderer/model")

---@param self FOXStencil.UIScreen
---@param layout FOXStencil.UIElement
function class:addChild(layout)
	layout:update()
	layout = layout:copy()
	layout.parent = self
	self.children[#self.children + 1] = layout
	layout.model:moveTo(self.model)
end

---@param layout FOXStencil.UINode
---@return FOXStencil.UIComponent?
local function get_hovered(layout, pos)
	local _pos = pos

	if layout.styles then
		---@cast layout FOXStencil.UILayout
		if not (layout.styles.pos <= _pos and _pos <= layout.styles.pos + layout.styles.size) then return end
		_pos = pos - layout.styles.pos
	end

	for i = 1, #layout.children do
		local hovered = get_hovered(layout.children[i], _pos)
		if hovered then return hovered end
	end

	if layout.state then
		---@cast layout FOXStencil.UIComponent
		return layout
	end
end

---@type FOXStencil.UIComponent?
local hovered
---@type FOXStencil.UIComponent?
local pressed

---@param self FOXStencil.UIScreen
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

---@param self FOXStencil.UIScreen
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

---@return FOXStencil.UIScreen
---@nodiscard
local function new(root)
	local screen = setmetatable({
		children = {},
	}, {
		__index = class,
		__type = "FOXStencil.UIScreen",
	}) --[[@as FOXStencil.UIScreen]]

	screen.model = model(screen)
	screen.model:attach(root)

	return screen
end

return setmetatable(class, {
	__call = function(_, root)
		return new(root)
	end,
}) --[[@as FOXStencil.UIScreen.Builder]]
