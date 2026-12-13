---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Checkbox.Styles
	---@field label string?

	---@param styles FOXStencil.Checkbox.Styles
	---@return FOXStencil.Checkbox.Element
	return function(styles)
		local checkbox = lib.layout.new({
			gap = 3,
			align = vec(0, 0.5),
			children = {
				{
					size = vec(9, 9),
					sprite = lib.theme.slices.normal,
					color = lib.theme.colors.body,
					align = vec(0.5, 0.5),
					children = {
						{
							label = {
								text = "x",
							},
						},
					},
				},
				{
					label = {
						text = styles.label,
					},
				},
			},
		})

		---@class FOXStencil.Checkbox.Element: FOXStencil.Element
		local element = lib.element.new()
		element:setLayout(checkbox)

		function element.events.interact(elem, state) end

		function element.events.click(elem) end

		return element
	end
end
