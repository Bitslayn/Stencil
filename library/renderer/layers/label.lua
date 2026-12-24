---@class FOXStencil.Layers.Label
---@field layout FOXStencil.UILayout
---@field text TextTask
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
---@param layout FOXStencil.UILayout
---@return FOXStencil.Layers.Label
return function(layout)
	local self = setmetatable({
		layout = layout,
		text = layout.part:newText("label"):pos(0, 0, -1),
	}, obj)

	return self
end
