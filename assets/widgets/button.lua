---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.UIButton: FOXStencil.UIComponent
	local class = setmetatable({}, { __index = lib.element })

	---@class FOXStencil.UIButton.Styles
	---@field label string?
	---@field icon FOXStencil.UIIcon?
	---@field color Vector3|Vector4?
	---@field size Vector2?
	---@field toggle boolean?
	---@field toggle_label string?
	---@field toggle_icon FOXStencil.UIIcon?
	---@field toggle_color Vector3|Vector4?
	---@field icon_side "left"|"right"?
	---@field variant "normal"|"invisible"?

	function class:setOnClick(func)
		self.vars.onClick = func
	end

	-- The layout builders are used to build the layout for when a button is hovered, pressed down, or both!
	-- The variant offers some deeper customization on the appearance.

	---@type table<string, fun(styles, children, press, hover, toggle): FOXStencil.UILayout>
	local variants = setmetatable({}, {
		__index = function(_, k)
			error("Unknown variant '" .. k .. "'", 3)
		end,
	})

	---@param styles FOXStencil.UIButton.Styles
	---@param children FOXStencil.UILayout[]
	---@param press boolean
	---@param hover boolean
	---@param toggle boolean
	---@return FOXStencil.UILayout
	---@nodiscard
	function variants.normal(styles, children, press, hover, toggle)
		local color = toggle and (styles.toggle_color or lib.theme.colors.accent) or styles.color or lib.theme.colors.body

		return lib.layout({
			size = styles.size or vec(9, 9),
			color = math.lerp(color, 1, hover and 0.25 or 0) --[[@as Vector3]],
			sprite = press and lib.theme.slices.normal or lib.theme.slices.raised,
			padding = vec(3, 3, 3, 3),
			gap = 3,
			align = vec(0.5, 0.5),
			shift = press and vec(0, 0) or vec(0, -2),
			children = children,
		})
	end

	---@param styles FOXStencil.UIButton.Styles
	---@param children FOXStencil.UILayout[]
	---@param hover boolean
	---@param press boolean
	---@param toggle boolean
	---@return FOXStencil.UILayout
	---@nodiscard
	function variants.invisible(styles, children, press, hover, toggle)
		local color = toggle and (styles.toggle_color or lib.theme.colors.accent) or styles.color or lib.theme.colors.text

		return lib.layout({
			size = styles.size or vec(9, 9),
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

	---@param styles FOXStencil.UIButton.Styles
	---@param toggle boolean
	---@return FOXStencil.UILayout[]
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
	---@param styles FOXStencil.UIButton.Styles
	---@return FOXStencil.UIButton
	return function(styles)
		assert(styles.icon == nil or styles.icon.flags.is_icon)
		assert(styles.toggle_icon == nil or styles.toggle_icon.flags.is_icon)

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

		local element = lib.element()
		element:setLayout(layouts[0])

		function element.events.onHover(state, elem)
			local id = (elem.state.pressed and 1 or 0) + (elem.state.hovered and 2 or 0) + (elem.vars.toggled and 4 or 0)
			elem:setLayout(layouts[id])
		end

		function element.events.onPress(state, elem)
			local id = (elem.state.pressed and 1 or 0) + (elem.state.hovered and 2 or 0) + (elem.vars.toggled and 4 or 0)
			elem:setLayout(layouts[id])
		end

		function element.events.onClick(key, elem)
			if styles.toggle then
				elem.vars.toggled = not elem.vars.toggled
				if elem.vars.onToggle then
					elem.vars.onToggle(elem.vars.toggled, elem)
				end
			end

			local id = (elem.state.pressed and 1 or 0) + (elem.state.hovered and 2 or 0) + (elem.vars.toggled and 4 or 0)
			elem:setLayout(layouts[id])

			if elem.vars.onClick then
				elem.vars.onClick(elem)
			end
		end

		return setmetatable(element, {
			__index = class,
			__type = "FOXStencil.UIButton",
		}) --[[@as FOXStencil.UIButton]]
	end
end
