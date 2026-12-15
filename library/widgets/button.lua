---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Button.Styles
	---@field label string?
	---@field icon Texture?
	---@field color Vector3|Vector4?
	---@field toggle boolean?
	---@field toggle_label string?
	---@field toggle_icon Texture?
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
		local button_icon = icon and lib.layout({
			size = vec(8, 8),
			sprite = {
				texture = icon,
				uv_size = icon:getDimensions(),
			},
		})

		return string.lower(styles.icon_side or "right") == "left"
			and { button_icon, button_label }
			or { button_label, button_icon }
	end

	---Creates a new button element. Buttons can be colored, and have a label and icon.
	---@param styles FOXStencil.Button.Styles
	---@return FOXStencil.Button.Element
	return function(styles)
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

		---@class FOXStencil.Button.Element: FOXStencil.Element
		local element = lib.element()
		element:setLayout(layouts[0])

		function element.events.interact(elem, state)
			local id = (state.press and 1 or 0) + (state.hover and 2 or 0) + (elem.funcs.toggled and 4 or 0)
			elem:setLayout(layouts[id])
		end

		function element:setOnPress(func)
			self.funcs.onPress = func
		end

		function element.events.click(elem)
			if styles.toggle then
				elem.funcs.toggled = not elem.funcs.toggled
				if elem.funcs.onToggle then
					elem.funcs.onToggle(elem.funcs.toggled, elem)
				end
			end

			local id = (elem.state.press and 1 or 0) + (elem.state.hover and 2 or 0) + (elem.funcs.toggled and 4 or 0)
			elem:setLayout(layouts[id])

			if elem.funcs.onPress then
				elem.funcs.onPress(elem)
			end
		end

		return element --[[@as FOXStencil.Button.Element]]
	end
end
