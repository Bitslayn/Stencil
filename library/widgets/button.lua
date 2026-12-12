---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Button.Styles
	---@field label string?
	---@field icon Texture?
	---@field color Vector3|Vector4?

	-- A single layout builder is used to build the layout for when a button is hovered, pressed down, or both!

	---@param styles FOXStencil.Button.Styles
	---@param children FOXStencil.Layout[]
	---@param hover boolean
	---@param press boolean
	local function build_layout(styles, children, hover, press)
		local color = styles.color or lib.theme.colors.body
		return lib.layout.new({
			size = vec(12, 9),
			color = math.lerp(color, vec(1, 1, 1), hover and 0.25 or 0) --[[@as Vector3]],
			sprite = press and lib.theme.slices.normal or lib.theme.slices.raised,
			padding = vec(3, 3, 3, 3),
			gap = 3,
			align = vec(0.5, 0.5),
			shift = press and vec(0, 0) or vec(0, -2),
			children = children,
		})
	end

	---Creates a new button element. Buttons can be colored, and have a label and icon.
	---@param styles FOXStencil.Button.Styles
	---@return FOXStencil.Button.Element
	return function(styles)
		-- A button's label and icon do not change! These can be built once and reused!

		local button_label = styles.label and lib.layout.new({ label = { text = styles.label } })
		local button_icon = styles.icon and lib.layout.new({
			size = vec(8, 8),
			sprite = {
				texture = styles.icon,
				uv_size = styles.icon:getDimensions(),
			},
		})

		local children = { button_label, button_icon }

		-- The button's appearances get pre-built!

		local button = build_layout(styles, children, false, false)
		local button_press = build_layout(styles, children, false, true)
		local button_hover = build_layout(styles, children, true, false)
		local button_hover_press = build_layout(styles, children, true, true)

		-- An element is created for the button that controls its appearance based on user input!

		---@class FOXStencil.Button.Element: FOXStencil.Element
		local element = lib.element.new()
		element:setLayout(button)

		local layouts = {
			[0] = button,
			[1] = button_press,
			[2] = button_hover,
			[3] = button_hover_press,
		}

		function element.events.interact(elem, state)
			local id = (state.press and 1 or 0) + (state.hover and 2 or 0)
			elem:setLayout(layouts[id])
		end

		function element:setOnPress(func)
			self.funcs.onPress = func
		end

		function element.events.click(elem)
			elem.funcs.onPress(elem)
		end

		return element --[[@as FOXStencil.Button.Element]] -- TODO Make metatables shared and accessible
	end
end
