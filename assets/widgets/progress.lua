---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.UIProgress: FOXStencil.UILayout
	local class = setmetatable({}, { __index = lib.layout })

	---@class FOXStencil.UIProgress.Styles

	---@param styles FOXStencil.UIProgress.Styles
	---@return FOXStencil.UIProgress
	return function(styles)
		local progress = lib.layout({
			padding = vec(1, 1, 1, 1),
			sizing = { max = vec(math.huge, 10) },
			sprite = lib.theme.slices.normal,
			color = lib.theme.colors.body,
			children = {
				{
					{
						size = vec(50, 5),
						sprite = lib.theme.slices.scroll,
						color = lib.theme.colors.accent,
					},
				},
			},
		})

		return setmetatable(progress, {
			__index = class,
			__type = "FOXStencil.UIProgress",
		}) --[[@as FOXStencil.UIProgress]]
	end
end
