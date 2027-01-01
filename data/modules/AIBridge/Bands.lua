-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- Deals with the bands of pirates (cs18): the AI's orders. The bands and their deals are in modules/Alliances.

local Practice = require 'modules.AIBridge.Practice'
local Alliances = require 'modules.Alliances.Alliances'
local Standing = require 'modules.Standing.Standing'
local Json = require 'modules.AIBridge.Json'
local Permission = require 'modules.AIBridge.Permission'

local array = Json.array
local ask = Permission.ask

-- Deals with a band (cs18). The player says yes before one is made or broken
local function proposeDeal(band, kind, byPlayer)
	local text = string.format('Deal with %s, %s: %s', Standing.name(band), Alliances.title(kind), Alliances.terms(kind))
	return ask(text, function() Alliances.make(band, kind) end, byPlayer)
end

local function alliance(a)
	if Practice.active then error('there are no deals in combat practice', 0) end
	if a.action == 'look' then
		local running, offered = Alliances.list()
		for _, list in ipairs { running, offered } do for _, d in ipairs(list) do d.band, d.title = nil, nil end end
		return { deals = array(running), they_would_agree_to = array(offered) }
	end
	local band = Alliances.find(a.group)
	if not band then error('there is no band here. Nothing was done.', 0) end
	if a.action == 'break' then
		if not Alliances.with(band) then error('there is no deal with them. Nothing was done.', 0) end
		return ask('Break all deals with ' .. Standing.name(band) .. ': standing -40, and other bands hear of it', function() Alliances.broken(band) end)
	end
	if a.action ~= 'make' or not Alliances.kinds[a.deal or ''] then error("'action' is look, make or break, and 'deal' is passage, help or enemy. Nothing was done.", 0) end
	local why = Alliances.why(band, a.deal)
	if why then error(why .. '. Nothing was done.', 0) end
	return proposeDeal(band, a.deal)
end

return {
	proposeDeal = proposeDeal, alliance = alliance,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
