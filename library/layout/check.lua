local check = {}

local lang = {
	-- An error message that shows the expected type and the given type as substitutions
	expect_other = "%s expected, found %s",
	-- An error message that gets shown whenever the user attempts to add a child to a node that cannot have children, such as those which aren't containers
	node_insert_fail = "Failed to add child to a non-container",
}

---@param a any
---@param b string
function check.expect_other(a, b)
	if not a or type(a) == b then return end
	error(lang.expect_other:format(type(a), b), 2)
end

---@param a any
function check.node_insert_fail(a)
	if a then return end
	error(lang.node_insert_fail, 2)
end

return check
