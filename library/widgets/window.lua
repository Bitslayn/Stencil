---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Window.Styles
	---@field title string?
	---@field children (FOXStencil.Layout|FOXStencil.Styles)[]?

	local minimize_button = lib.widgets.button.new({ label = "-", color = lib.theme.colors.blue })
	local maximize_button = lib.widgets.button.new({ label = "[]", color = lib.theme.colors.blue })
	local close_button = lib.widgets.button.new({ label = "x", color = lib.theme.colors.red })

	---@param styles FOXStencil.Window.Styles
	return function(styles)
		local title = lib.layout.new({
			label = {
				text = styles.title or "Window",
			},
		})

		local toolbar = lib.layout.new({
			sprite = lib.theme.slices.normal,
			color = lib.theme.colors.body,
			align = vec(0, 0.5),
			padding = vec(0, 0, 0, 3),
			children = {
				title,
				minimize_button,
				maximize_button,
				close_button,
			},
		})

		local container = lib.layout.new({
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
