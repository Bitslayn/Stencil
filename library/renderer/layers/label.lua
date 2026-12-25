---@class FOXStencil.Layers.Label
---@field text TextTask
---@field layout FOXStencil.UILayout
local obj = {}
obj.__index = obj

function obj:draw()
	local styles = self.layout.styles
	local label = styles.label

	local visible = label and client.getTextDimensions(label.text):length() > 0
	self.text:visible(visible)

	if not visible then return end

	---@cast label FOXStencil.UILayout.Styles.Label

	self.text:text(label.text)
		:scale(label.scale)
		:width(styles.size.x)
		:shadow(label.shadow)
		:outline(label.outline ~= nil)
		:outlineColor(label.outline)
end

---Creates a label that can be stylized later
---@param model FOXStencil.Model
---@param layout FOXStencil.UILayout
---@return FOXStencil.Layers.Label
return function(model, layout)
	-- TODO remove part reference

	local self = setmetatable({
		text = model.part:newText("label"):pos(0, 0, -1),
		layout = layout,
	}, obj)

	return self
end
