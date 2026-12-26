---@class FOXStencil.UIScreen
---@field model FOXStencil.Model
---@field state FOXStencil.UIScreen.State
---@field children FOXStencil.UIElement[]
local class = {}
---@alias FOXStencil.UIScreen.Constructor FOXStencil.UIScreen|fun(root: ModelPart): FOXStencil.UIScreen

---@class FOXStencil.UIScreen.State
---@field pressed FOXStencil.UIComponent?
---@field hovered FOXStencil.UIComponent?
---@field visible boolean
---@field hover_pos Vector2?

local model = require("./renderer/model")

---@param root ModelPart
---@return FOXStencil.UIScreen
---@nodiscard
local function new(_, root)
	local screen = setmetatable({
		state = { visible = true },
		children = {},
	}, {
		__index = class,
		__type = "FOXStencil.UIScreen",
	}) --[[@as FOXStencil.UIScreen]]

	screen.model = model(screen)
	screen.model:attach(root)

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

---Sets this screen up for GUI interactions
---
---Adds a keybind which, when pressed, shows the screen and enables the mouse pointer
---@param bind Minecraft.keyCode
---@return self
function class:asGUI(bind)
	-- Initialize

	self.model.part:newText(""):text("  ")
		:background(true)
		:backgroundColor(0, 0, 0, 0.5)
		:scale(1000)
	self:visible(false)

	-- Interaction

	---@type Event.MousePress.func
	local function mouse_press(button, state)
		if state == 2 then return end
		self:press(button == 0 and state == 1)
	end

	local function mouse_move()
		local mouse_pos = client.getMousePos() / client.getGuiScale()
		self:hover(mouse_pos)
	end

	-- Screen state

	local enabled = false
	local function enable_screen(state)
		enabled = state
		self:visible(enabled)
		renderer:setRenderCrosshair(not enabled)
		renderer:setRenderHUD(not enabled)
	end

	local ui_key = keybinds:of("Stencil - Toggle Visibility", bind)
	local code = ui_key:getID()

	---@type Event.KeyPress.func
	local function screen_key(key, state)
		if key ~= code then return end

		if state ~= 0 then
			enable_screen(not enabled)
		end

		if state == 1 then
			host:setUnlockCursor(true)
		elseif state == 0 and not enabled then
			host:setUnlockCursor(false)
		end

		if state == 0 then return end
		return true
	end

	---@type Event.KeyPress.func
	local function exit_key(key, state)
		if not enabled then return end
		if key ~= 256 then return end

		--[[
			It's a feature, not a bug. If the bind is set to
			replace the action wheel, and escape is pressed
			while still holding the action wheel key, opens
			the action wheel.
		]]

		enable_screen(false)
		host:setUnlockCursor(false)

		return true
	end

	local function auto_close()
		if not enabled then return end
		if not host:getScreen() then return end

		enable_screen(false)
		host:setUnlockCursor(false)
	end

	-- Events

	function events.key_press(...)
		return screen_key(...)
			or exit_key(...)
	end

	function events.mouse_press(...)
		mouse_press(...)
	end

	function events.render()
		auto_close()
		mouse_move()
	end

	return self
end

---Binds this screen to a skull.
---
---DEV NOTE: Try to get this funcion to work for both skull_render and static position skulls
---@param block BlockState
function class:asSkull(block)

end

---Binds this screen to a ModelPart attached to the player or world
---@param part ModelPart
function class:asPart(part)

end

return setmetatable(class, { __call = new }) --[[@as FOXStencil.UIScreen.Constructor]]
