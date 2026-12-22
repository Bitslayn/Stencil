---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Button: FOXStencil.Element

	---@class FOXStencil.Button.Styles
	---@field label string?
	---@field icon FOXStencil.UIComponent.Icon?
	---@field color Vector3|Vector4?
	---@field toggle boolean?
	---@field toggle_label string?
	---@field toggle_icon FOXStencil.UIComponent.Icon?
	---@field toggle_color Vector3|Vector4?
	---@field icon_side "left"|"right"?
	---@field variant "normal"|"invisible"?

	-- The layout builders are used to build the layout for when a button is hovered, pressed down, or both!
	-- The variant offers some deeper customization on the appearance.

	---@type table<string, fun(styles, children, press, hover, toggle): FOXStencil.Layout>
	local variants = setmetatable({}, {
		__index = function(_, k)
			error("Unknown variant '" .. k .. "'", 3)
		end,
	})

	---@param styles FOXStencil.Button.Styles
	---@param children FOXStencil.Layout[]
	---@param press boolean
	---@param hover boolean
	---@param toggle boolean
	---@return FOXStencil.Layout
	---@nodiscard
	function variants.normal(styles, children, press, hover, toggle)
		local color = toggle and (styles.toggle_color or lib.theme.colors.accent) or styles.color or lib.theme.colors.body

		return lib.layout({
			size = vec(9, 9),
			color = math.lerp(color, 1, hover and 0.25 or 0) --[[@as Vector3]],
			sprite = press and lib.theme.slices.normal or lib.theme.slices.raised,
			padding = vec(3, 3, 3, 3),
			gap = 3,
			align = vec(0.5, 0.5),
			shift = press and vec(0, 0) or vec(0, -2),
			children = children,
		})
	end

	---@param styles FOXStencil.Button.Styles
	---@param children FOXStencil.Layout[]
	---@param hover boolean
	---@param press boolean
	---@param toggle boolean
	---@return FOXStencil.Layout
	---@nodiscard
	function variants.invisible(styles, children, press, hover, toggle)
		local color = toggle and (styles.toggle_color or lib.theme.colors.accent) or styles.color or lib.theme.colors.text

		return lib.layout({
			size = vec(9, 9),
			color = color,
			border = hover and {
				weight = vec(1, 1, 1, 1),
				extend = vec(-1, -1, -1, -1),
			} or nil,
			padding = vec(3, 3, 3, 3),
			gap = 3,
			align = vec(0.5, 0.5),
			shift = press and vec(0, 1) or vec(0, 0),
			children = children,
		})
	end

	---@param styles FOXStencil.Button.Styles
	---@param toggle boolean
	---@return FOXStencil.Layout[]
	---@nodiscard
	local function build_children(styles, toggle)
		local label = toggle and styles.toggle_label or styles.label
		local icon = toggle and styles.toggle_icon or styles.icon

		local button_label = label and lib.layout({ label = { text = label } })

		return string.lower(styles.icon_side or "right") == "left"
			and { icon, button_label }
			or { button_label, icon }
	end

	---Creates a new button. Buttons can be colored, have a label and icon.
	---@param styles FOXStencil.Button.Styles
	---@return FOXStencil.Button
	return function(styles)
		if styles.icon and type(styles.icon) ~= "FOXStencil.UIComponent.Icon" then
			error(string.format(lib.lang.error_expected_other, "FOXStencil.UIComponent.Icon", type(styles.icon)), 2)
		end
		if styles.toggle_icon and type(styles.toggle_icon) ~= "FOXStencil.UIComponent.Icon" then
			error(string.format(lib.lang.error_expected_other, "FOXStencil.UIComponent.Icon", type(styles.toggle_icon)), 2)
		end

		-- A button's label and icon do not change! These can be built once and reused!

		local normal_children = build_children(styles, false)
		local toggle_children = build_children(styles, true)

		-- The button's appearances get pre-built!

		local variant = variants[string.lower(styles.variant or "normal")] --[[@as function]]
		local layouts = {
			[0] = variant(styles, normal_children, false, false, false), -- normal
			[1] = variant(styles, normal_children, true, false, false), -- press
			[2] = variant(styles, normal_children, false, true, false), -- hover
			[3] = variant(styles, normal_children, true, true, false), -- press + hover
			[4] = variant(styles, toggle_children, false, false, true), -- toggle
			[5] = variant(styles, toggle_children, true, false, true), -- toggle + press
			[6] = variant(styles, toggle_children, false, true, true), -- toggle + hover
			[7] = variant(styles, toggle_children, true, true, true), -- toggle + press + hover
		}

		-- An element is created for the button that controls its appearance based on user input!

		local element = lib.element() --[[@as FOXStencil.Button]]
		element:setLayout(layouts[0])

		function element.state.event_interact(elem, state)
			local id = (state.press and 1 or 0) + (state.hover and 2 or 0) + (state.toggled and 4 or 0)
			elem:setLayout(layouts[id])
		end

		function element:setOnPress(func)
			self.state.event_onPress = func
		end

		function element.state.event_click(elem, state)
			if styles.toggle then
				state.toggled = not state.toggled
				if state.event_onToggle then
					state.event_onToggle(state.toggled, elem)
				end
			end

			local id = (state.press and 1 or 0) + (state.hover and 2 or 0) + (state.toggled and 4 or 0)
			elem:setLayout(layouts[id])

			if state.event_onPress then
				state.event_onPress(elem)
			end
		end

		return element
	end
end
