---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.Icon.Styles
	---@field texture Texture
	---@field size Vector2?
	---@field uv_pos Vector2?
	---@field uv_size Vector2?
	---@field frame_count integer?
	---@field frame_time integer?

	local tick = 0
	function events.world_tick()
		tick = tick + 1
	end

	---Builds and returns a render function that animates the sprite
	---@param sprite SpriteTask
	---@param styles FOXStencil.Icon.Styles
	---@return function
	---@nodiscard
	local function build_animator(sprite, styles)
		local uv_pos = styles.uv_pos
		local frame_count = styles.frame_count
		local frame_time = styles.frame_time or 1
		
		local last_tick = 0

		return function()
			if last_tick == tick then return end
			last_tick = tick

			local frame = math.floor((tick / frame_time) % frame_count)
			sprite:uvPixels(uv_pos + vec(8, 0) * frame)
		end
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
			icon.part:newPart("stencil$animator").midRender = build_animator(sprite, styles)
		end

		return icon
	end
end
