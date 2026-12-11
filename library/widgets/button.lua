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
			align = vec(0.5, 0.5),
			children = {
				button_label,
				button_icon,
			},
		})

		local button_press = lib.layout.new({
			size = vec(12, 9),
			color = color,
			sprite = lib.theme.slices.normal,
			padding = vec(3, 3, 3, 3),
			gap = 3,
			align = vec(0.5, 0.5),
			children = {
				{
					pos = vec(0, 2),
					label = {
						text = styles.label,
					},
				},
				styles.icon and {
					pos = vec(0, 2),
					size = vec(8, 8),
					sprite = {
						texture = styles.icon,
						uv_size = styles.icon:getDimensions(),
					},
				},
			},
		})

		local button_hover = lib.layout.new({
			size = vec(12, 9),
			color = math.lerp(color, vec(1, 1, 1), 0.25) --[[@as Vector3]],
			sprite = lib.theme.slices.raised,
			padding = vec(3, 3, 3, 3),
			gap = 3,
			align = vec(0.5, 0.5),
			children = {
				button_label,
				button_icon,
			},
		})

		local button_hover_press = lib.layout.new({
			size = vec(12, 9),
			color = math.lerp(color, vec(1, 1, 1), 0.25) --[[@as Vector3]],
			sprite = lib.theme.slices.normal,
			padding = vec(3, 3, 3, 3),
			gap = 3,
			align = vec(0.5, 0.5),
			children = {
				{
					pos = vec(0, 2),
					label = {
						text = styles.label,
					},
				},
				styles.icon and {
					pos = vec(0, 2),
					size = vec(8, 8),
					sprite = {
						texture = styles.icon,
						uv_size = styles.icon:getDimensions(),
					},
				},
			},
		})

		local element = lib.element.new()
		element:setLayout(button)

		function element.events.interact(self, state)
			if state.hover then
				if state.press then
					self:setLayout(button_hover_press)
				else
					self:setLayout(button_hover)
				end
			else
				if state.press then
					self:setLayout(button_press)
				else
					self:setLayout(button)
				end
			end
		end

		return element
	end
end
