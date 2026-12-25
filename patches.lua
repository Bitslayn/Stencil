local function fix_emojis(text)
	return string.gsub(text, "%b::", function(w)
		local last = nameplate.CHAT:getText()
		local is_emoji = pcall(nameplate.CHAT.setText, nameplate.CHAT, string.rep(w, 64))
		nameplate.CHAT:setText(last)
		return is_emoji and "  " or w
	end)
end

local getTextDimensions = figuraMetatables.ClientAPI.__index.getTextDimensions
local getTextWidth = figuraMetatables.ClientAPI.__index.getTextWidth

function figuraMetatables.ClientAPI.__index.getTextDimensions(...)
	local pad = ... ~= client and 1 or 2
	local text = fix_emojis(select(pad, ...))
	return getTextDimensions(text, table.unpack({ ... }, pad + 1))
end

function figuraMetatables.ClientAPI.__index.getTextWidth(...)
	local pad = ... ~= client and 1 or 2
	local text = fix_emojis(select(pad, ...))
	return getTextWidth(text, table.unpack({ ... }, pad + 1))
end
