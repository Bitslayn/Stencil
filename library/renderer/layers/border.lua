---@class FOXStencil.Layers.Border
---@field border ModelPart
---@field layout FOXStencil.UILayout
---@field line SpriteTask[]
local obj = {}
obj.__index = obj

---Updates the current outline
function obj:draw()
	local styles = self.layout.styles
	local border = styles.border

	local visible = border and border.weight:length() > 0
	self.border:visible(visible)

	if not visible then return end

	---@cast border FOXStencil.UILayout.Styles.Border

	local w_t, w_r, w_b, w_l = border.weight:unpack()
	local e_t, e_r, e_b, e_l = border.extend:unpack()

	local w, h = styles.size:unpack()

	---Top, right, bottom, left
	---@type Matrix4[]
	local mats = {
		matrices.translate4(w_l + e_l, w_t + e_t, -1) * matrices.scale4(w + w_l + w_r + e_l + e_r, w_t, 1),
		matrices.translate4(-w - e_r, e_t, -1) * matrices.scale4(w_r, h + e_t + e_b, 1),
		matrices.translate4(w_l + e_l, -h - e_b, -1) * matrices.scale4(w + w_l + w_r + e_l + e_r, w_b, 1),
		matrices.translate4(w_l + e_l, e_t, -1) * matrices.scale4(w_l, h + e_t + e_b, 1),
	}

	for i = 1, 4 do
		self.line[i]
			:matrix(mats[i])
			:color(styles.color)
	end
end

---Creates an empty outline that can be stylized later
---@param model FOXStencil.Model
---@param layout FOXStencil.UILayout
---@return FOXStencil.Layers.Border
return function(model, layout)
	-- TODO remove part reference

	local self = setmetatable({
		border = model.part:newPart("border"),
		layout = layout,
		line = {},
	}, obj)

	for i = 1, 4 do
		self.line[i] = self.border:newSprite("outline-" .. i)
			:texture(textures["stencil.blank"], 1, 1)
			:renderType("CUTOUT_EMISSIVE_SOLID")
	end

	return self
end
