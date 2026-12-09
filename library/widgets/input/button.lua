---@param lib FOXStencil
return function(lib)
	---@class FOXStencil
	lib = lib
	lib.input = lib.input or {}
	lib.input.button = {}

	---@class FOXStencil.Button.Styles
	---@field label string?
	---@field icon Texture?
	---@field color Vector3|Vector4?

	---@param styles FOXStencil.Button.Styles
	function lib.input.button.new(styles)
		local button_label = lib.layout.new({
			label = {
				text = styles.label or "Button",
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
