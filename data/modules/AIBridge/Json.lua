-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- The JSON writer of the AI copilot: the answers that go out through the web server. The game's scripts have no writer of their own.

local ARRAY = {}
local function array(t) return setmetatable(t or {}, ARRAY) end

local escapes = { ['"'] = '\\"', ['\\'] = '\\\\', ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }
local function quote(s)
	return '"' .. s:gsub('[%c"\\]', function(c) return escapes[c] or string.format('\\u%04x', c:byte()) end) .. '"'
end

local function encode(v)
	local t = type(v)
	if t == 'string' then return quote(v) end
	if t == 'boolean' then return tostring(v) end
	if t == 'number' then
		if v ~= v or v == math.huge or v == -math.huge then return 'null' end
		if v == math.floor(v) and math.abs(v) < 1e15 then return string.format('%.0f', v) end
		return string.format('%.6g', v)
	end
	if t ~= 'table' then return 'null' end
	local out = {}
	if getmetatable(v) == ARRAY then
		for i = 1, #v do out[i] = encode(v[i]) end
		return '[' .. table.concat(out, ',') .. ']'
	end
	for k, x in pairs(v) do out[#out + 1] = quote(tostring(k)) .. ':' .. encode(x) end
	return '{' .. table.concat(out, ',') .. '}'
end

return {
	array = array, encode = encode,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
