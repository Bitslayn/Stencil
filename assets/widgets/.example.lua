---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.UIExample: FOXStencil.UILayout

	---@class FOXStencil.UIExample.Styles

	---@param styles FOXStencil.UIExample.Styles
	---@return FOXStencil.UIExample
	return function(styles)
		local example = lib.layout({})

		return setmetatable(example, {
			__index = lib.layout,
			__type = "FOXStencil.UIExample",
		}) --[[@as FOXStencil.UIExample]]
	end
end
