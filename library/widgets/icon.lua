---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Icon.Styles
	---@field texture Texture
	---@field size Vector2?
	---@field uv_pos Vector2?
	---@field uv_size Vector2?
	---@field frame_count integer?
	---@field frame_time integer?

	---@param sprite SpriteTask
	---@param uv_pos Vector2
	---@param frame_count integer
	---@param frame_time integer
	local function tick_animation(sprite, uv_pos, frame_count, frame_time)
		local frame = math.floor((world.getTime() / frame_time) % frame_count)
		sprite:uvPixels(uv_pos + vec(8, 0) * frame)
	end

	---@param styles FOXStencil.Icon.Styles
	---@return FOXStencil.Layout
	return function(styles)
		local icon = lib.layout({ size = styles.size or vec(8, 8) })

		local sprite = icon.part:newSprite("sprite")
			:texture(styles.texture, styles.texture:getDimensions():unpack())
			:size(styles.size or vec(8, 8))
			:uvPixels(styles.uv_pos)
			:region(styles.uv_size)

		if styles.frame_count and styles.frame_count > 1 then
			function events.tick()
				tick_animation(sprite, styles.uv_pos, styles.frame_count, styles.frame_time or 1)
			end
		end

		return icon
	end
end
