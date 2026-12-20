---@class FOXStencil.Layout: FOXStencil.Layout.Class
---@field styles FOXStencil.StylesComponent
---@field children FOXStencil.Layout[]
---@field root ModelPart
---@field part ModelPart
---@field layers table<string, false|FOXStencil.Layers.Any>
---@field baked boolean
---@class FOXStencil.Layout.Class
local class = {}
---@alias FOXStencil.Layout.Builder FOXStencil.Layout.Class|fun(styles: FOXStencil.Styles): FOXStencil.Layout

local algorithm = require("./algorithm")

local build_styles = require("./styles")

---Creates a new layout with the given styles
---@param styles FOXStencil.Styles
---@param parent ModelPart?
---@return FOXStencil.Layout
local function new(styles, parent)
	local root = parent and parent:newPart("root") or models:newPart("root"):remove()
	local part = root:newPart("part")

	local layout = setmetatable({
		styles = build_styles(styles),
		children = {},
		root = root,
		part = part,
		layers = {
			border = false,
			label = false,
			sprite = false,
		},
	}, {
		__index = class,
		__type = "FOXStencil.Layout",
	}) --[[@as FOXStencil.Layout]]

	if styles.children then
		for _, child in pairs(styles.children) do
			local i = #layout.children + 1
			if type(child) == "FOXStencil.Layout" or type(child) == "FOXStencil.Element" then
				layout.children[i] = child.styles.sizing == nil and child:copy() or child
				layout.children[i].root:moveTo(layout.part)
			else
				layout.children[i] = new(child --[[@as FOXStencil.Styles]], layout.part)
			end
		end
	end

	algorithm(layout)

	return layout
end

---@param self FOXStencil.Layout
---@return FOXStencil.Layout
---@nodiscard
function class:copy()
	local layout = setmetatable({
		styles = self.styles:copy(),
		root = self.root:copy("root"),
		baked = true,
	}, {
		__index = self,
		__type = "FOXStencil.Layout",
	}) --[[@as FOXStencil.Layout]]

	return layout
end

return setmetatable(class, {
	__call = function(_, styles)
		return new(styles)
	end,
}) --[[@as FOXStencil.Layout.Builder]]
