---@class FOXStencil.UIScreen
---@field model FOXStencil.Model
---@field state FOXStencil.UIScreen.State
---@field children FOXStencil.UIElement[]
---@field vars table # A table intended for storing custom variables
local class = {}
---@alias FOXStencil.UIScreen.Constructor FOXStencil.UIScreen|fun(styles: FOXStencil.UIScreen.Styles): FOXStencil.UIScreen

---@class FOXStencil.UIScreen.Styles
---@field root ModelPart
---@field children FOXStencil.UIElement[]?

---@class FOXStencil.UIScreen.State
---@field pressed FOXStencil.UIComponent?
---@field hovered FOXStencil.UIComponent?
---@field visible boolean
---@field hover_pos Vector2?

local model = require("./renderer/model")

---@param styles FOXStencil.UIScreen.Styles
---@return FOXStencil.UIScreen
---@nodiscard
local function new(_, styles)
	local screen = setmetatable({
		state = { visible = true },
		vars = {},
		children = {},
	}, {
		__index = class,
		__type = "FOXStencil.UIScreen",
	}) --[[@as FOXStencil.UIScreen]]

	screen.model = model(screen)
	screen.model:attach(styles.root)
	if styles.children then
		for _, child in pairs(styles.children) do
			screen:addChild(child)
		end
	end

	return screen
end

---@param self FOXStencil.UIScreen
---@param layout FOXStencil.UIElement
function class:addChild(layout)
	layout:update()
	layout = layout:copy()
	layout.parent = self
	self.children[#self.children + 1] = layout
	layout.model:moveTo(self.model)
end

---@param state boolean?
function class:visible(state)
	state = state == nil and true or state --[[@as boolean]]
	self.model:visible(state)
	self.state.visible = state
end

---@param layout FOXStencil.UINode
---@return FOXStencil.UIComponent?
local function get_hovered(layout, pos)
	if not layout.state.visible then return end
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

	if layout.events then
		---@cast layout FOXStencil.UIComponent
		return layout
	end
end

---@param self FOXStencil.UIScreen
---@param state boolean
function class:press(state)
	if not self.state.visible then return end

	local pressed = self.state.pressed
	local hovered = self.state.hovered

	-- A button remains pressed until unpress
	if state then
		if pressed and pressed ~= hovered then
			-- Edge case if a press happens twice without an unpress
			pressed.state.pressed = false
			pressed.events.onPress(pressed.state.pressed, pressed)
		end
		pressed = nil
		if hovered then
			pressed = hovered
			pressed.state.pressed = true
			pressed.events.onPress(pressed.state.pressed, pressed)
		end
	elseif pressed then
		pressed.state.pressed = false
		pressed.events.onPress(pressed.state.pressed, pressed)

		if pressed == hovered then
			pressed.events.onClick(nil, pressed)
		end
		pressed = nil
	end

	self.state.pressed = pressed
end

---@param self FOXStencil.UIScreen
---@param pos Vector2?
function class:hover(pos)
	if not self.state.visible then return end

	local pressed = self.state.pressed
	local hovered = self.state.hovered

	if pressed then
		local delta = pos - self.state.hover_pos
		if pressed.state.pressed and delta:length() > 0 then
			pressed.events.onDrag(delta, pressed)
		end
	end
	self.state.hover_pos = pos

	local element = pos and get_hovered(self, pos)
	if element == hovered then return end

	if hovered then
		hovered.state.hovered = false
		hovered.events.onHover(hovered.state.hovered, hovered)
	end
	if element then
		element.state.hovered = true
		element.events.onHover(element.state.hovered, element)
	end

	self.state.hovered = element
end

return setmetatable(class, { __call = new }) --[[@as FOXStencil.UIScreen.Constructor]]
