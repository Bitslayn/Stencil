---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Window.Styles
	---@field title string?
	---@field icon Texture?
	---@field children (FOXStencil.Layout|FOXStencil.Styles)[]?

	local minimize_button = lib.widgets.button({ label = "⏷", toggle_label = "⏶", toggle_color = lib.theme.colors.text, variant = "invisible", toggle = true })
	local close_button = lib.widgets.button({ label = "x", variant = "invisible" })
	local toolbar_buttons = lib.layout({ children = { minimize_button, close_button } })

	---@param styles FOXStencil.Window.Styles
	---@return FOXStencil.Window.Element
	return function(styles)
		local toolbar_gutter_icon = lib.layout({
			sizing = { min = vec(11, 8), max = toolbar_buttons.styles.size },
			align = vec(0, 0.5),
			padding = vec(0, 0, 0, 3),
			children = {
				{
					size = vec(8, 8),
					sprite = styles.icon and {
						texture = styles.icon,
						uv_size = styles.icon:getDimensions(),
					},
				},
			},
		})

		local toolbar_title = lib.layout({ label = { text = styles.title or "Window" } })

		local toolbar = lib.layout({
			sizing = { max = vec(math.huge, math.huge) },
			sprite = lib.theme.slices.normal,
			color = lib.theme.colors.body,
			align = vec(0.5, 0.5),
			gap = 3,
			justify = 1,
			children = {
				toolbar_gutter_icon,
				toolbar_title,
				toolbar_buttons,
			},
		})

		local container = lib.layout({
			sizing = { max = vec(math.huge, math.huge) },
			sprite = lib.theme.slices.indent,
			color = lib.theme.colors.body,
			padding = vec(3, 3, 3, 3),
			gap = 3,
			vertical = true,
			children = styles.children,
		})

		local window = lib.layout({
			vertical = true,
			children = {
				toolbar,
				container,
			},
		})

		---@class FOXStencil.Window.Element: FOXStencil.Element
		local element = lib.element()
		element:setLayout(window)

		function element.state.event_interact(elem, state) end

		function element.state.event_click(elem) end

		return element
	end
end
