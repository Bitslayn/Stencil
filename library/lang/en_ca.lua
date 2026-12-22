---@type FOXStencil.Lang
---@diagnostic disable-next-line: missing-fields
local lang = {}

return setmetatable(lang, { __index = require("./en_us") })
