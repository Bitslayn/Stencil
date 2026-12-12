---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Window.Styles
	---@field title string?
	---@field icon Texture?
	---@field children (FOXStencil.Layout|FOXStencil.Styles)[]?

	local minimize_button = lib.widgets.button.new({ label = "-", color = lib.theme.colors.blue })
	local maximize_button = lib.widgets.button.new({ label = "+", color = lib.theme.colors.blue })
	local close_button = lib.widgets.button.new({ label = "x", color = lib.theme.colors.red })
	local toolbar_buttons = lib.layout.new({ children = { minimize_button, maximize_button, close_button } })

	---@param styles FOXStencil.Window.Styles
	return function(styles)
		local toolbar_gutter_icon = lib.layout.new({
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

		local toolbar_title = lib.layout.new({ label = { text = styles.title or "Window" } })

		local toolbar = lib.layout.new({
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

		local container = lib.layout.new({
			sizing = { max = vec(math.huge, math.huge) },
			sprite = lib.theme.slices.indent,
			color = lib.theme.colors.body,
			padding = vec(3, 3, 3, 3),
			gap = 3,
			vertical = true,
			children = styles.children,
		})

		local window = lib.layout.new({
			vertical = true,
			children = {
				toolbar,
				container,
			},
		})

		return window -- TODO Replace with element class
	end
end
