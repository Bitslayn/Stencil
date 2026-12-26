---@class FOXStencil.Model
---@field layers table<string, FOXStencil.Layers.Any>?
---@field layout FOXStencil.UILayout
---@field part ModelPart
---@field root ModelPart
---@field shadow FOXStencil.Model
local class = {}
---@alias FOXStencil.Model.Constructor FOXStencil.Model|fun(bar: any): FOXStencil.Model

textures:newTexture("stencil.blank", 1, 1):pixel(0, 0, vec(1, 1, 1, 1))

---@return FOXStencil.Model
---@nodiscard
local function new(_, layout)
	local root = models:newPart("root"):remove()
	local part = root:newPart("part")

	assert(type(layout) ~= "table")

	return setmetatable({
		layout = layout,
		layers = {},
		root = root,
		part = part,
	}, {
		__index = class,
		__type = "FOXStencil.Model",
	})
end

---@param layout FOXStencil.UILayout
function class:copy(layout)
	local root = models:newPart("root"):remove()
	local part = self.root:copy("part"):moveTo(root)

	assert(type(layout) ~= "table")

	return setmetatable({
		layout = layout,
		root = root,
		part = part,
		shadow = self.shadow or self,
	}, {
		__index = class,
		__type = "FOXStencil.Model",
	})
end

---Makes this model a child of the given model
---@param parent FOXStencil.Model
function class:moveTo(parent)
	self.root:moveTo(parent.part)
end

---Attaches this model to a ModelPart
---@param part ModelPart
function class:attach(part)
	self.root:moveTo(part)
end

---Sets this model to another model, mirroring its appearance
---@param source FOXStencil.Model
function class:set(source)
	self.part:remove()
	self.part = source.root:copy("part"):moveTo(self.root)
end

---@param state boolean?
function class:visible(state)
	self.part:visible(state)
end

---Removes this model from its parent
function class:remove()
	self.root:remove()
end

---@alias FOXStencil.Layers.Any FOXStencil.Layers.Border|FOXStencil.Layers.Label|FOXStencil.Layers.Sprite
local layer_builders = {
	border = require("./layers/border"),
	label = require("./layers/label"),
	sprite = require("./layers/sprite"),
}

function class:draw()
	self.root:pos(-self.layout.styles.pos:augmented())

	if not self.layout.dirty then return end

	self = self.shadow or self
	for key in pairs(layer_builders) do
		if self.layout.styles[key] then
			if not self.layers[key] then
				self.layers[key] = layer_builders[key](self, self.layout)
			end
			self.layers[key]:draw()
		end
	end
end

return setmetatable(class, { __call = new }) --[[@as FOXStencil.Model.Constructor]]
