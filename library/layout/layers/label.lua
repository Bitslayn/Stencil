---@class FOXStencil.Layers.Label
---@field node FOXStencil.UINode
---@field text TextTask
local obj = {}
obj.__index = obj

function obj:draw()
	local styles = self.node.styles
	local label = styles.label

	local visible = label and client.getTextDimensions(label.text):length() > 0
	self.text:visible(visible)

	if not visible then return end

	---@cast label FOXStencil.UINode.Styles.Label

	self.text:text(label.text)
		:scale(label.scale)
		:width(styles.size.x)
		:shadow(label.shadow)
		:outline(label.outline ~= nil)
		:outlineColor(label.outline)
end

---Creates a label that can be stylized later
---@param node FOXStencil.UINode
---@return FOXStencil.Layers.Label
return function(node)
	local self = setmetatable({
		node = node,
		text = node.part:newText("label"):pos(0, 0, -1),
	}, obj)

	return self
end
