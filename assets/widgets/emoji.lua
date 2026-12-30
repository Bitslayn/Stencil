---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.UIEmojiIcon: FOXStencil.UIIcon, FOXStencil.UILayout

	---@class FOXStencil.UIEmojiIcon.Styles
	---@field alias string
	---@field scale number?

	---Creates a new icon
	---@param styles FOXStencil.UIEmojiIcon.Styles
	---@return FOXStencil.UIEmojiIcon
	return function(styles)
		local alias = ":" .. styles.alias:match(":?([^:]*):?") .. ":"
		assert(client.getTextWidth(alias) == 8) -- TODO

		local emoji = lib.layout({
			label = {
				text = alias,
				scale = styles.scale or 1,
			},
		})

		emoji.flags.is_icon = true

		return setmetatable(emoji, {
			__index = lib.layout,
			__type = "FOXStencil.UIEmojiIcon",
		}) --[[@as FOXStencil.UIEmojiIcon]]
	end
end
