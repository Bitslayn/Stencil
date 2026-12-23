---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.UIExample: FOXStencil.UIComponent
	local class = setmetatable({}, { __index = lib.layout })

	---@class FOXStencil.UIExample.Styles

	---@param styles FOXStencil.UIExample.Styles
	---@return FOXStencil.UIExample
	return function(styles)
		local example = lib.layout({})

		local element = lib.element()
		element:setLayout(example)

		function element.state.event_interact(elem, state) end

		function element.state.event_click(elem) end

		return setmetatable(element, {
			__index = class,
			__type = "FOXStencil.UIExample",
		}) --[[@as FOXStencil.UIExample]]
	end
end
