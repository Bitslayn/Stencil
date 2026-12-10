---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Button.Styles
	---@field label string?
	---@field icon Texture?
	---@field color Vector3|Vector4?

	---Creates a new button element. Buttons can be colored, and have a label and icon.
	---@param styles FOXStencil.Button.Styles
	return function(styles)
		local button_label = styles.label and lib.layout.new({
			label = {
				text = styles.label,
			},
		})

		local button_icon = styles.icon and lib.layout.new({
			size = vec(8, 8),
			sprite = {
				texture = styles.icon,
				uv_size = styles.icon:getDimensions(),
			},
		})

		local color = styles.color or lib.theme.colors.body

		local button = lib.layout.new({
			size = vec(12, 9),
			color = color,
			sprite = lib.theme.slices.raised,
			padding = vec(3, 3, 3, 3),
			gap = 3,
			children = {
				button_label,
				button_icon,
			},
		})

		return button -- TODO Replace with element class
	end
end
