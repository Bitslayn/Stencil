---@class FOXStencil.Layers.Sprite
---@field sprite ModelPart
---@field layout FOXStencil.UILayout.Styles
---@field cell SpriteTask[][]
local obj = {}
obj.__index = obj

---Updates the current sprite
function obj:draw()
	local styles = self.layout.styles
	local sprite = styles.sprite

	---@cast sprite FOXStencil.UILayout.Styles.Sprite

	local texture = sprite.texture or textures["stencil.blank"] --[[@as Texture]]
	local dim = texture:getDimensions()

	local t, r, b, l = sprite.slice:unpack()
	local atlas_w, atlas_h = sprite.uv_size:unpack()
	local e_x, e_y, e_z, e_w = sprite.extend:unpack()
	local model_w, model_h = (styles.size + vec(e_y, e_x) + vec(e_w, e_z) --[[@as Vector2]]):unpack()

	l = math.min(l, model_w / 2)
	r = math.min(r, model_w / 2)
	t = math.min(t, model_h / 2)
	b = math.min(b, model_h / 2)

	-- Row slices

	local e_atlas_x = { 0, l, atlas_w - r }
	local e_atlas_w = { l, atlas_w - l - r, r }
	local e_model_x = { 0, l, model_w - r }
	local e_model_w = { l, model_w - l - r, r }

	-- Column slices

	local e_atlas_y = { 0, t, atlas_h - b }
	local e_atlas_h = { t, atlas_h - t - b, b }
	local e_model_y = { 0, t, model_h - b }
	local e_model_h = { t, model_h - t - b, b }

	-- Update slices

	for y = 1, 3 do
		for x = 1, 3 do
			self.cell[y][x]
				:uv((sprite.uv_pos + vec(e_atlas_x[x], e_atlas_y[y])) / dim)
				:region(e_atlas_w[x] * 1000, e_atlas_h[y] * 1000)
				:pos(-e_model_x[x] + e_w, -e_model_y[y] + e_x)
				:scale(e_model_w[x], e_model_h[y])
				:visible(0 < e_atlas_w[x] and 0 < e_atlas_h[y])

				:texture(texture)
				:dimensions(dim * 1000)

				:color(styles.color)
		end
	end
end

---Creates an empty slice that can be stylized later
---@param model FOXStencil.Model
---@param layout FOXStencil.UILayout
---@return FOXStencil.Layers.Sprite
return function(model, layout)
	-- TODO remove part reference
	
	local self = setmetatable({
		sprite = model.part:newPart("sprite"),
		layout = layout,
		cell = {},
	}, obj)

	for y = 1, 3 do
		self.cell[y] = {}
		for x = 1, 3 do
			self.cell[y][x] = self.sprite:newSprite("slice-" .. x .. y)
				:texture(textures["stencil.blank"], 1, 1)
				:size(1, 1)
				:renderType("CUTOUT_EMISSIVE_SOLID")
		end
	end

	return self
end
