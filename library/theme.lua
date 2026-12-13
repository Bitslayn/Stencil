---@class FOXStencil.Theme
local theme = {}

local ui = [[
iVBORw0KGgoAAAANSUhEUgAAAAkAAAAJCAYAAADgkQYQAA
AAcUlEQVR4XmOUl5f/z0AIgBT9RwLY+CwwQzZu3MigoKDA
gI3PBBK8ePEiigJ0PthNjo6OcBP279+P4UIWbG6eOHEiXD
g/P58BrAibbn9/fwaQtSDVTA8ePGAAORrEAbFhRsAUgPiM
GzZsAIcTyFhcwQUAmJVDEzzGSxcAAAAASUVORK5CYII=]]

theme.texture = textures:read("stencil.ui", ui:gsub("%s", ""))

theme.blank_texture = textures:newTexture("stencil.blank", 1, 1):pixel(0, 0, vec(1, 1, 1, 1))

theme.colors = {
	accent = vectors.hexToRGB(avatar:getColor() or "figura_blue"),

	body = vectors.hexToRGB("#4C4C4C"),
	text = vectors.hexToRGB("#FFFFFF"),

	red = vectors.hexToRGB("red"),
	orange = vectors.hexToRGB("gold"),
	yellow = vectors.hexToRGB("yellow"),
	green = vectors.hexToRGB("green"),
	aqua = vectors.hexToRGB("aqua"),
	blue = vectors.hexToRGB("blue"),
	purple = vectors.hexToRGB("purple"),
}

theme.slices = {
	normal = { texture = theme.texture, uv_pos = vec(4, 0), uv_size = vec(5, 5), slice = vec(2, 2, 2, 2), extend = vec(0, 0, 0, 0) },
	raised = { texture = theme.texture, uv_pos = vec(0, 0), uv_size = vec(5, 7), slice = vec(2, 2, 4, 2), extend = vec(2, 0, 0, 0) },
	indent = { texture = theme.texture, uv_pos = vec(4, 4), uv_size = vec(5, 5), slice = vec(2, 2, 2, 2), extend = vec(0, 0, 0, 0) },
	simple = { texture = theme.texture, uv_pos = vec(2, 6), uv_size = vec(3, 3), slice = vec(1, 1, 1, 1), extend = vec(0, 0, 0, 0) },
	scroll = { texture = theme.texture, uv_pos = vec(0, 7), uv_size = vec(2, 2), slice = vec(0, 0, 0, 0), extend = vec(0, 0, 0, 0) },
}

return theme
