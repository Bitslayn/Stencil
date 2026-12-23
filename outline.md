# Types

```
UINode > UIElement > UIComponent
				\			\
				UIIcon		UIButton
```

UI prefix denotes type of UIElement

- FOXStencil.UINode: The smallest element that makes up a layout
- FOXStencil.UIElement: Any unspecified chain of nodes
- FOXStencil.UIComponent: Signifies any element that has been built AND has special properties

# Overview

The goal is to allow baking and reusing elements.

```lua
local close_button = stencil.widgets.button("close_button", {
	label = "Close",
	color = stencil.theme.colors.caution,
})

function close_button.click(self)
	self.parent:remove()
end
```

Under the surface, elements are constructed from layouts.

```lua
stencil.layout({
	slice = theme.slices.button,
	color = styles.color or theme.colors.primary,

	vertical = false,

	children = {
		{
			label = {
				text = styles.label or "Button"
			},
		},
	},
})
```

Some elements might require complex functionality, like windows for example. A toolbar with a close button might want to index its parent. You may also need to index through a window to access its children.

```lua
local example_window = stencil.widgets.window("example_window", {
	title = "Window",
})

local month_dropdown = stencil.widgets.dropdown("month_dropdown", {
	content = { "Jan", "Feb", "Mar" },
})

example_window:addChild(month_dropdown)
```