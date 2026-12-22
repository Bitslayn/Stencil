---@class FOXStencil.Lang
---@field node_insert_fail string # An error message that gets shown whenever the user attempts to add a child to a node that cannot have children, such as those which aren't containers

local ok, res = pcall(require, "./" .. client.getActiveLang())
return setmetatable(ok and res or {}, {
	__index = function(_, k)
		return k
	end,
}) --[[@as FOXStencil.Lang]]
