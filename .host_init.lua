---A very primitive data script loader based on PackageD,
---excluding compatibility features like loadScript and TextureAPI
---
---https://github.com/Bitslayn/Figura-Libraries/blob/main/Utilities/PackageD.lua
---@diagnostic disable

local function get_path(path)
	local chunks = {}

	path:gsub("\\", "/")
		:gsub("%.([^./])", "/%1")
		:gsub("//", "/")
		:gsub("[^/]+", function(c)
			chunks[#chunks + 1] = c
		end)

	local is_absolute = path:sub(1, 1) ~= "."
	if chunks[1] == "." then
		table.remove(chunks, 1)
	end

	return { chunks = chunks, is_absolute = is_absolute }
end

local function resolve_path(base, other)
	if not other then return "" end

	local _other = get_path(other)
	if _other.is_absolute then
		return table.concat(_other.chunks, "/")
	end

	local _base = get_path(base or "")
	_base.chunks[#_base.chunks] = nil

	for i = 1, #_other.chunks do
		if _other.chunks[i] == ".." then
			_base.chunks[#_base.chunks] = nil
		else
			_base.chunks[#_base.chunks + 1] = _other.chunks[i]
		end
	end

	return table.concat(_base.chunks, "/")
end

local function get_working_dir()
	return select(2, pcall(function() error("", 5) end)):match("#([^:]+)")
end

local _FOX = setmetatable({}, { __index = _G })
local loaded, loading = {}, {}

function _FOX.require(modname)
	local path = resolve_path(get_working_dir(), modname)

	if loaded[path] then return table.unpack(loaded[path]) end

	if loading[path] then
		error("Detected circular dependency in script " .. path, 2)
	end

	loading[path] = true
	local ok, res = pcall(file.readString, file, path .. ".lua")
	if not ok then
		if res:find("java.io.FileNotFoundException") then
			error('Tried to require nonexistent script "' .. path .. '"!', 2)
		else
			error(res, 2)
		end
	end

	local script, err = load(res, "#" .. path, _FOX)
	if not script then
		error(err, 2)
	end

	local result = { script(path:match("(.-)/?([^/]+)$")) }
	loading[path] = nil

	loaded[path] = result
	return table.unpack(result)
end

return _FOX.require("FOXStencil/init")