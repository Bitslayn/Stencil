---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Example.Styles

	---@param styles FOXStencil.Example.Styles
	---@return FOXStencil.Example.Element
	return function(styles)
		local example = lib.layout({})

		---@class FOXStencil.Example.Element: FOXStencil.Element
		local element = lib.element()
		element:setLayout(example)

		function element.state.event_interact(elem, state) end

		function element.state.event_click(elem) end

		return element
	end
end
