---@class FOXStencil.Layers.Label: FOXStencil.Layers
---@field styles FOXStencil.Styles
---@field text TextTask
local obj = {}
obj.__index = obj

---@param str string
---@param styles {color: string?, obfuscated: boolean?, bold: boolean?, strikethrough: boolean?, underlined: boolean?, italic: boolean?}
---@return string
---@nodiscard
local function apply_styles(str, styles)
	local ok, json = pcall(parseJson, str)
	styles.text = ""
	styles.extra = { ok and json or str }
	return toJson(styles)
end

function obj:draw()
	local styles = self.styles
	local label = styles.label

	local visible = label and label.text ~= ""
	self.text:visible(visible)

	if not visible then return end

	---@cast label FOXStencil.Styles.Label

	self.text:text(label.text)
		:scale(label.scale)
		:width(styles.size.x)
		:shadow(label.shadow)
		:outline(label.outline ~= nil)
		:outlineColor(label.outline)
end

---Creates a label that can be stylized later
---@param layout FOXStencil.Layout
---@return FOXStencil.Layers.Label
return function(layout)
	local self = setmetatable({
		styles = layout.styles,
		text = layout.model:newText("label"):pos(0, 0, -1),
	}, obj)

	return self
end
