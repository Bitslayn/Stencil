---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Separator.Styles
	---@field label string?

	---@param styles FOXStencil.Separator.Styles
	---@return FOXStencil.Layout
	return function(styles)
		---@type FOXStencil.Styles
		local gutter = {
			size = vec(5, 1), -- TODO Fix
			sizing = { min = vec(5, 1), max = vec(math.huge, 1) },
			color = lib.theme.colors.text,
			sprite = {
				texture = lib.theme.blank_texture,
				uv_size = vec(1, 1),
			},
		}

		local separator = lib.layout.new({
			sizing = { max = vec(math.huge, 1) },
			align = vec(0, 0.5),
			gap = 3,
			children = {
				gutter,
				{
					label = {
						text = styles.label,
					},
				},
				gutter,
			},
		})

		return separator
	end
end
