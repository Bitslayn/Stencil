---@class FOXStencil
local lib = {
	theme = require("./library/theme"),
	layout = require("./library/layout/class"),
}

local widgets = listFiles("./library/widgets", true)
for i = 1, #widgets do
	require(widgets[i])(lib)
end

return lib
