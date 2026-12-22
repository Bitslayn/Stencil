---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Window.Element: FOXStencil.Element

	---@class FOXStencil.Window.Styles
	---@field title string?
	---@field icon FOXStencil.UIComponent.Icon?
	---@field children (FOXStencil.Layout|FOXStencil.Styles)[]?

	local minimize_button = lib.widgets.button({ label = "⏷", toggle_label = "⏶", toggle_color = lib.theme.colors.text, variant = "invisible", toggle = true })
	local close_button = lib.widgets.button({ label = "x", variant = "invisible" })
	local toolbar_buttons = lib.layout({ children = { minimize_button, close_button } })
	toolbar_buttons:update()

	---Creates a new window
	---@param styles FOXStencil.Window.Styles
	---@return FOXStencil.Window.Element
	return function(styles)
		if styles.icon and type(styles.icon) ~= "FOXStencil.UIComponent.Icon" then
			error(string.format(lib.lang.error_expected_other, "FOXStencil.UIComponent.Icon", type(styles.icon)), 2)
		end

		local toolbar_gutter_icon = lib.layout({
			sizing = { min = vec(11, 8), max = toolbar_buttons.styles.size },
			align = vec(0, 0.5),
			padding = vec(0, 0, 0, 3),
			children = { styles.icon },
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

		local element = lib.element() --[[@as FOXStencil.Window.Element]]
		element:setLayout(window)

		function element.state.event_interact(elem, state) end

		function element.state.event_click(elem) end

		return element
	end
end
