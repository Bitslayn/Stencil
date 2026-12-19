---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Example: FOXStencil.Element

	---@class FOXStencil.Example.Styles

	---@param styles FOXStencil.Example.Styles
	---@return FOXStencil.Example
	return function(styles)
		local example = lib.layout({})

		local element = lib.element() --[[@as FOXStencil.Example]]
		element:setLayout(example)

		function element.state.event_interact(elem, state) end

		function element.state.event_click(elem) end

		return element
	end
end
