---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.UISeparator: FOXStencil.UILayout

	---@class FOXStencil.UISeparator.Styles
	---@field label string?

	---Creates a new separator
	---@param styles FOXStencil.UISeparator.Styles
	---@return FOXStencil.UISeparator
	return function(styles)
		---@type FOXStencil.UILayout.Styles
		local gutter = {
			sizing = { min = vec(5, 1), max = vec(math.huge, 1) },
			color = lib.theme.colors.text,
			sprite = {
				texture = lib.theme.blank_texture,
				uv_size = vec(1, 1),
			},
		}

		local separator = lib.layout({
			sizing = { min = vec(0, 9), max = vec(math.huge, 9) },
			align = vec(0, 0.5),
			gap = 3,
			children = {
				gutter,
				styles.label and {
					label = {
						text = styles.label,
					},
				},
				styles.label and gutter,
			},
		})

		return setmetatable(separator, {
			__index = lib.layout,
			__type = "FOXStencil.UISeparator",
		}) --[[@as FOXStencil.UISeparator]]
	end
end
