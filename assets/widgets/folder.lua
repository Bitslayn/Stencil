---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.UIFolder: FOXStencil.UILayout

	---@class FOXStencil.UIFolder.Styles
	---@field label string?

	local right_arrow = lib.icon(lib.theme.icons.folder_closed)
	local down_arrow = lib.icon(lib.theme.icons.folder_opened)

	---@param styles FOXStencil.UIFolder.Styles
	---@return FOXStencil.UIFolder
	return function(styles)
		local folder = lib.layout({
			align = vec(0, 0.5),
			gap = 3,
			children = {
				lib.button({
					icon = right_arrow,
					toggle_icon = down_arrow,
					icon_side = "left",
					label = styles.label,
					toggle_color = lib.theme.colors.text,
					toggle = true,
					variant = "invisible",
				}),
			},
		})

		return setmetatable(folder, {
			__index = lib.layout,
			__type = "FOXStencil.UIFolder",
		}) --[[@as FOXStencil.UIFolder]]
	end
end
