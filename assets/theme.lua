---@class FOXStencil.Theme
local theme = {}

local ui = [[
iVBORw0KGgoAAAANSUhEUgAAAAkAAAAJCAYAAADgkQYQAA
AAcUlEQVR4XmOUl5f/z0AIgBT9RwLY+CwwQzZu3MigoKDA
gI3PBBK8ePEiigJ0PthNjo6OcBP279+P4UIWbG6eOHEiXD
g/P58BrAibbn9/fwaQtSDVTA8ePGAAORrEAbFhRsAUgPiM
GzZsAIcTyFhcwQUAmJVDEzzGSxcAAAAASUVORK5CYII=]]

local icons = [[
iVBORw0KGgoAAAANSUhEUgAAAEAAAAAoCAYAAABOzvzpAA
AACXBIWXMAADXUAAA11AFeZeUIAAACA0lEQVRoge1a2W6E
MAxMIv7/l+lDlcoK4/E4hLJamBcUX/GVGLYt5UHY930fae
0/NmH0rIyih+x02shrSAgpj1AcyfJnUWutNsBaa2X72nWF
xMHA1XyUGCsT8a2cYvtgY2WFoy6K9Blf0WXtv2If2RGVnp
VR9Lw1StKhjb4R6hF6JB6TBe8SbkjArjMzdmatXLzRBcpk
EN3SNtXhcSx5Z4gF4ul0uleliD/KeDzkZ1NHxEwnqHxlRJ
byG0h0edmXonFtn91OU7KF6EhOcc6jWyCZsc2VhCloyLHs
WuGdGTu9YlGSZnD7FPAqic494nsyM6/SL56IpW2gjsds+7
EW7nuOMirfPSfos5LNWhbgJ5/BbYWR6MVJ0e9Vsk/Pfim5
DuhrVKRlHRAF6AVwNy7pgFKOr7KfcgegDnvx4mJkPrhWve
NPYfZrDvHQmgVo6Z6ut1b00fPgQOSgx591yFtH+ogfJcjT
d2clmsOIzzZiMqN9NnbPQrJF26PkO4DZnqn4ahz2iBKQNk
hsszMaJQfRoiMgxcQqrPBn7Sv2ogBHOyxhZwv93VCzqOjf
wZ+B+3eB8f367uCywavym1dpNsIifuRI12e6igzTU/nL/0
NEQfRFFl1U6EJlsox+SwKi6v79WOEkyP48fvZeaN0QcsBu
luEjZ5G+DQTpKfZVSIl64hR4PH4AmUJx7QWywKgAAAAASU
VORK5CYII=]]

local ui_texture = textures:read("stencil.ui", ui:gsub("%s", ""))
local icons_texture = textures:read("stencil.icons", icons:gsub("%s", ""))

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
	normal = { texture = ui_texture, uv_pos = vec(4, 0), uv_size = vec(5, 5), slice = vec(2, 2, 2, 2), extend = vec(0, 0, 0, 0) },
	raised = { texture = ui_texture, uv_pos = vec(0, 0), uv_size = vec(5, 7), slice = vec(2, 2, 4, 2), extend = vec(2, 0, 0, 0) },
	indent = { texture = ui_texture, uv_pos = vec(4, 4), uv_size = vec(5, 5), slice = vec(2, 2, 2, 2), extend = vec(0, 0, 0, 0) },
	simple = { texture = ui_texture, uv_pos = vec(2, 6), uv_size = vec(3, 3), slice = vec(1, 1, 1, 1), extend = vec(0, 0, 0, 0) },
	scroll = { texture = ui_texture, uv_pos = vec(0, 7), uv_size = vec(2, 2), slice = vec(0, 1, 1, 0), extend = vec(0, 0, 0, 0) },
}

theme.icons = {
	up_arrow = { texture = icons_texture, uv_pos = vec(0, 0), uv_size = vec(8, 8) },
	down_arrow = { texture = icons_texture, uv_pos = vec(8, 0), uv_size = vec(8, 8) },
	left_arrow = { texture = icons_texture, uv_pos = vec(16, 0), uv_size = vec(8, 8) },
	right_arrow = { texture = icons_texture, uv_pos = vec(24, 0), uv_size = vec(8, 8) },
	zoom_in = { texture = icons_texture, uv_pos = vec(32, 0), uv_size = vec(8, 8) },
	zoom_out = { texture = icons_texture, uv_pos = vec(40, 0), uv_size = vec(8, 8) },
	close = { texture = icons_texture, uv_pos = vec(48, 0), uv_size = vec(8, 8) },
	home = { texture = icons_texture, uv_pos = vec(56, 0), uv_size = vec(8, 8) },

	rewind = { texture = icons_texture, uv_pos = vec(0, 8), uv_size = vec(8, 8) },
	fast_forward = { texture = icons_texture, uv_pos = vec(8, 8), uv_size = vec(8, 8) },
	previous = { texture = icons_texture, uv_pos = vec(16, 8), uv_size = vec(8, 8) },
	next = { texture = icons_texture, uv_pos = vec(24, 8), uv_size = vec(8, 8) },
	folder_closed = { texture = icons_texture, uv_pos = vec(32, 8), uv_size = vec(8, 8) },
	folder_opened = { texture = icons_texture, uv_pos = vec(40, 8), uv_size = vec(8, 8) },
	file = { texture = icons_texture, uv_pos = vec(48, 8), uv_size = vec(8, 8) },
	trash_can = { texture = icons_texture, uv_pos = vec(56, 8), uv_size = vec(8, 8) },

	stop = { texture = icons_texture, uv_pos = vec(0, 16), uv_size = vec(8, 8) },
	pause = { texture = icons_texture, uv_pos = vec(8, 16), uv_size = vec(8, 8) },
	eject = { texture = icons_texture, uv_pos = vec(16, 16), uv_size = vec(8, 8) },
	record = { texture = icons_texture, uv_pos = vec(24, 16), uv_size = vec(8, 8) },
	menu = { texture = icons_texture, uv_pos = vec(32, 16), uv_size = vec(8, 8) },
	burger = { texture = icons_texture, uv_pos = vec(40, 16), uv_size = vec(8, 8) },
	list = { texture = icons_texture, uv_pos = vec(48, 16), uv_size = vec(8, 8) },
	text = { texture = icons_texture, uv_pos = vec(56, 16), uv_size = vec(8, 8) },

	shift = { texture = icons_texture, uv_pos = vec(0, 24), uv_size = vec(8, 8) },
	caps_lock = { texture = icons_texture, uv_pos = vec(8, 24), uv_size = vec(8, 8) },
	enter = { texture = icons_texture, uv_pos = vec(16, 24), uv_size = vec(8, 8) },
	debug = { texture = icons_texture, uv_pos = vec(24, 24), uv_size = vec(8, 8) },
	search = { texture = icons_texture, uv_pos = vec(32, 24), uv_size = vec(8, 8) },
	expand = { texture = icons_texture, uv_pos = vec(40, 24), uv_size = vec(8, 8) },
	collapse = { texture = icons_texture, uv_pos = vec(48, 24), uv_size = vec(8, 8) },
	outline = { texture = icons_texture, uv_pos = vec(56, 24), uv_size = vec(8, 8) },

	volume_max = { texture = icons_texture, uv_pos = vec(0, 32), uv_size = vec(8, 8) },
	volume_mid = { texture = icons_texture, uv_pos = vec(8, 32), uv_size = vec(8, 8) },
	volume_min = { texture = icons_texture, uv_pos = vec(16, 32), uv_size = vec(8, 8) },
	volume_off = { texture = icons_texture, uv_pos = vec(24, 32), uv_size = vec(8, 8) },
	volume_raise = { texture = icons_texture, uv_pos = vec(32, 32), uv_size = vec(8, 8) },
	volume_lower = { texture = icons_texture, uv_pos = vec(40, 32), uv_size = vec(8, 8) },
	chart_linear = { texture = icons_texture, uv_pos = vec(48, 32), uv_size = vec(8, 8) },
	chart_random = { texture = icons_texture, uv_pos = vec(56, 32), uv_size = vec(8, 8) },
}

return theme
