---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.UIViewerScreen: FOXStencil.UIScreen
	---@field vars FOXStencil.UIViewerScreen.Vars
	local class = setmetatable({}, { __index = lib.screen })

	---@class FOXStencil.UIViewerScreen.Styles: FOXStencil.UIScreen.Styles
	---@field bind Minecraft.keyCode

	---@class FOXStencil.UIViewerScreen.Vars
	---@field enabled boolean?
	---@field keyid Minecraft.keyID

	---@param state boolean?
	function class:setEnabled(state)
		self.vars.enabled = state == nil and true or state
		self:visible(state)
		renderer:setRenderCrosshair(not state)
		renderer:setRenderHUD(not state)
	end

	-- Interaction

	---@param screen FOXStencil.UIViewerScreen
	---@param button Minecraft.mouseID
	---@param state Event.Press.state
	local function mouse_press(screen, button, state)
		if state == 2 then return end
		screen:press(button == 0 and state == 1)
	end

	---@param screen FOXStencil.UIViewerScreen
	local function mouse_move(screen)
		local mouse_pos = client.getMousePos() / client.getGuiScale()
		screen:hover(mouse_pos)
	end

	-- Screen state

	---@param screen FOXStencil.UIViewerScreen
	---@param key Minecraft.keyID
	---@param state Event.Press.state
	---@return boolean?
	local function screen_key(screen, key, state)
		if key ~= screen.vars.keyid then return end

		if state ~= 0 then
			screen:setEnabled(not screen.vars.enabled)
		end

		if state == 1 then
			host:setUnlockCursor(true)
		elseif state == 0 and not screen.vars.enabled then
			host:setUnlockCursor(false)
		end

		if state ~= 0 then
			return true
		end
	end

	---@param screen FOXStencil.UIViewerScreen
	---@param key Minecraft.keyID
	---@return boolean?
	local function exit_key(screen, key)
		if not screen.vars.enabled then return end
		if key ~= 256 then return end

		--[[
			It's a feature, not a bug. If the bind is set to
			replace the action wheel, and escape is pressed
			while still holding the action wheel key, opens
			the action wheel.
		]]

		screen:setEnabled(false)
		host:setUnlockCursor(false)

		return true
	end

	---@param screen FOXStencil.UIViewerScreen
	local function auto_close(screen)
		if not screen.vars.enabled then return end
		if not host:getScreen() then return end

		screen:setEnabled(false)
		host:setUnlockCursor(false)
	end

	---@param styles FOXStencil.UIViewerScreen.Styles
	---@return FOXStencil.UIViewerScreen
	---@nodiscard
	return function(styles)
		local screen = setmetatable(lib.screen(styles), {
			__index = class,
			__type = "FOXStencil.UIViewerScreen",
		}) --[[@as FOXStencil.UIViewerScreen]]

		screen.model.part:newText(""):text("  ")
			:background(true)
			:backgroundColor(0, 0, 0, 0.5)
			:scale(1000)
		screen:visible(false)

		screen.vars.keyid = keybinds:of("Stencil - Toggle Visibility", styles.bind):getID()

		function events.key_press(...)
			return screen_key(screen, ...)
				or exit_key(screen, ...)
		end

		function events.mouse_press(...)
			mouse_press(screen, ...)
		end

		function events.render()
			auto_close(screen)
			mouse_move(screen)
		end

		return screen
	end
end
