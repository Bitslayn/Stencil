local check = {}

local lang = {
	-- An error message that shows the expected type and the given type as substitutions
	expect_other = "%s expected, found %s",
	-- An error message that gets shown whenever the user attempts to add a child to a node that cannot have children, such as those which aren't containers
	is_container = "Failed to add child to a non-container",
}

---Given any object and the expected type, throws if there's a type mismatch
---@param a any
---@param b string
function check.expect_type(a, b)
	if not a or type(a) == b then return end
	error(lang.expect_other:format(type(a), b), 2)
end

---Given any object, throws if `nil`
---@param a any
function check.is_container(a)
	if a then return end
	error(lang.is_container, 2)
end

return check
