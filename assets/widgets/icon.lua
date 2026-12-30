---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.UIIcon: FOXStencil.UILayout

	---@class FOXStencil.UIIcon.Styles
	---@field texture Texture
	---@field size Vector2?
	---@field uv_pos Vector2?
	---@field uv_size Vector2?
	---@field frame_count integer?
	---@field frame_time integer?
	---@field frame_animator FOXStencil.UIIcon.FrameAnimator?
	---@alias FOXStencil.UIIcon.FrameAnimator fun(texture: Texture, uv_pos: Vector2, uv_size: Vector2, frame_count: integer, frame_time: integer): uv_pixels: Vector2

	local tick = 0
	function events.world_tick()
		tick = tick + 1
	end

	---@type FOXStencil.UIIcon.FrameAnimator
	local function wrap_animator(texture, uv_pos, uv_size, frame_count, frame_time)
		local frame = math.floor((tick / frame_time) % frame_count)

		local w, h = uv_size:unpack()
		local x = w * frame
		local y = math.floor(x / texture:getDimensions().x) * h
		return vec(x, y) + uv_pos
	end

	---Builds and returns a render function that animates the sprite
	---@param sprite SpriteTask
	---@param styles FOXStencil.UIIcon.Styles
	---@return function
	---@nodiscard
	local function build_animator(sprite, styles)
		local texture = styles.texture
		local uv_pos = styles.uv_pos or vec(0, 0)
		local uv_size = styles.uv_size or vec(0, 0)
		local frame_count = styles.frame_count or 1
		local frame_time = styles.frame_time or 1
		local frame_animator = styles.frame_animator or wrap_animator

		local last_tick = 0
		return function()
			if last_tick == tick then return end
			last_tick = tick

			sprite:uvPixels(frame_animator(texture, uv_pos, uv_size, frame_count, frame_time))
		end
	end

	---Creates a new icon
	---@param styles FOXStencil.UIIcon.Styles
	---@return FOXStencil.UIIcon
	return function(styles)
		local icon = lib.layout({ size = styles.size or vec(8, 8) })

		icon.flags.is_icon = true

		-- TODO remove part reference

		local dim = styles.texture:getDimensions()
		local sprite = icon.model.part:newSprite("sprite")
			:texture(styles.texture, dim:unpack())
			:size(styles.size or vec(8, 8))
			:uvPixels(styles.uv_pos)
			:region(styles.uv_size or dim)

		if styles.frame_count and styles.frame_count > 1 then
			icon.model.part:newPart("stencil$animator").midRender = build_animator(sprite, styles)
		end

		return setmetatable(icon, {
			__index = lib.layout,
			__type = "FOXStencil.UIIcon",
		}) --[[@as FOXStencil.UIIcon]]
	end
end
