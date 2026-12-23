# Installation

## Normal

- Download the repository by clicking the green **Code** button and downloading zip
- Extract and move the Stencil folder you extracted into your avatar
- Require the `init.lua` like normal
```lua
local stencil = require("Stencil/init")
```

## Host-Only (Advanced)

> [!CAUTION]
> Accessing FileAPI and subsequent variables outside the host environment will result in an error! Use a `host:isHost()` check!

- Download the repository by clicking the green **Code** button and downloading zip
- Extract and move the Stencil folder you extracted into your `figura/data` folder
- Use loadstring to load and call `.host_init.lua`
```lua
if not host:isHost() then return end

---@module ".data/Stencil/init"
local stencil = load(file:readString("Stencil/.host_init.lua"))()
```

If you want annotations:
- Symlink your `figura/data` folder as `.data` so that it's visible to your workspace
- Attach the `@module` annotation to your stencil variable (As shown above)

# Rewrite

`ReStencil` is a temporary class prefix to avoid conflicts, and will be renamed back into `FOXStencil` at the very end

## Checklist

- [ ] Finalize element classes
- [ ] Write all element builders

- [ ] Write interaction logic
- - [ ] Add clicking and dragging

- [ ] Write wiki and docs
- [ ] Release