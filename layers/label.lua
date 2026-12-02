---@class FOXStencil.RenderLayers.Label
---@field text TextTask
---@field elem FOXStencil.Element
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
	local props = self.elem:getProps()
	local state = self.elem.state

	local visible = props.label ~= ""
	self.text:visible(visible)

	if not visible then return end

	self.text:text(props.label)
		:scale(props.label_size)
		:width(state.size.x)
		:shadow(props.label_shadow)
		:outline(props.label_outline)
		:outlineColor(props.label_outline_color)
end

---Creates a label that can be stylized later
---@param elem FOXStencil.Element
---@return FOXStencil.RenderLayers.Label
return function(elem)
	local self = setmetatable({
		text = elem.part:newText("label"):pos(0, 0, -1),
		elem = elem,
	}, obj)

	return self
end
