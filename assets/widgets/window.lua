---@param lib FOXStencil
return function(lib)
	---@class FOXStencil.UIWindow: FOXStencil.UIComponent
	local class = setmetatable({}, { __index = lib.element })

	---@class FOXStencil.UIWindow.Styles
	---@field title string?
	---@field icon FOXStencil.UIIcon?
	---@field children FOXStencil.UILayout[]|FOXStencil.UILayout.Styles[]?

	local minimize_button = lib.button({ label = "⏷", toggle_label = "⏶", toggle_color = lib.theme.colors.text, variant = "invisible", toggle = true })
	local close_button = lib.button({ label = "x", variant = "invisible" })
	local toolbar_buttons = lib.layout({ children = { minimize_button, close_button } })
	toolbar_buttons:update()

	---Creates a new window
	---@param styles FOXStencil.UIWindow.Styles
	---@return FOXStencil.UIWindow
	return function(styles)
		-- lib.check.expect_type(styles.icon, "FOXStencil.UIIcon")

		local toolbar_gutter_icon = lib.layout({
			sizing = { min = vec(11, 8), max = toolbar_buttons.styles.size },
			align = vec(0, 0.5),
			padding = vec(0, 0, 0, 3),
			children = { styles.icon },
		})

		local toolbar_title = lib.layout({ label = { text = styles.title or "Window" } })

		local toolbar = lib.layout({
			sizing = { max = vec(math.huge, math.huge) },
			sprite = lib.theme.slices.normal,
			color = lib.theme.colors.body,
			align = vec(0.5, 0.5),
			gap = 3,
			justify = 1,
			children = {
				toolbar_gutter_icon,
				toolbar_title,
				toolbar_buttons,
			},
		})

		local container = lib.layout({
			sizing = { max = vec(math.huge, math.huge) },
			sprite = lib.theme.slices.indent,
			color = lib.theme.colors.body,
			padding = vec(3, 3, 3, 3),
			gap = 3,
			vertical = true,
			children = styles.children,
		})

		local window = lib.layout({
			vertical = true,
			children = {
				toolbar,
				container,
			},
		})

		local element = lib.element()
		element:setLayout(window)

		function element.events.onDrag(delta, elem)
			elem.styles.pos = elem.styles.pos + delta
			elem:update()
			host:actionbar(tostring(delta))
		end

		return setmetatable(element, {
			__index = class,
			__type = "FOXStencil.UIWindow",
		}) --[[@as FOXStencil.UIWindow]]
	end
end
