---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.UICheckbox: FOXStencil.UIComponent
	local class = setmetatable({}, { __index = lib.element })

	---@class FOXStencil.UICheckbox.Styles
	---@field label string?
	---@field color Vector3|Vector4?

	---@param styles FOXStencil.UICheckbox.Styles
	---@param hover boolean
	---@param toggled boolean
	---@return FOXStencil.UIElement
	local function normal(styles, hover, toggled)
		local color = styles.color or lib.theme.colors.body
		return lib.layout({
			gap = 3,
			align = vec(0, 0.5),
			children = {
				{
					size = vec(9, 9),
					sprite = lib.theme.slices.normal,
					color = math.lerp(color, 1, hover and 0.25 or 0) --[[@as Vector3]],
					align = vec(0.5, 0.5),
					children = {
						toggled and {
							label = {
								text = "✔",
							},
						} or nil,
					},
				},
				styles.label and {
					label = {
						text = styles.label,
					},
				},
			},
		})
	end

	---@param styles FOXStencil.UICheckbox.Styles
	---@return FOXStencil.UICheckbox
	return function(styles)
		local checkbox = normal(styles, false, false)
		local checkbox_check = normal(styles, false, true)
		local checkbox_hover = normal(styles, true, false)
		local checkbox_hover_check = normal(styles, true, true)

		local element = lib.element()
		element:setLayout(checkbox)

		local layouts = {
			[0] = checkbox,
			[1] = checkbox_check,
			[2] = checkbox_hover,
			[3] = checkbox_hover_check,
		}

		function element.state.event_interact(elem, state)
			local id = (elem.state.event_toggled and 1 or 0) + (state.hover and 2 or 0)
			elem:setLayout(layouts[id])
		end

		function element.state.event_click(elem, state)
			state.event_toggled = not state.event_toggled
			local id = (state.event_toggled and 1 or 0) + (state.hover and 2 or 0)
			elem:setLayout(layouts[id])
		end

		return setmetatable(element, {
			__index = class,
			__type = "FOXStencil.UICheckbox",
		}) --[[@as FOXStencil.UICheckbox]]
	end
end
