-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md
--
-- What the ship knows about loose cargo. Rocks.kindOf is the ONLY place that decides whether the kind of a rock is known. The radar, the
-- labels, the autopilot of the mining and the AI all ask it. Now everybody sees every kind. When a scanner is needed for that one day
-- (B-225), it changes there: nil means unknown, and all who ask can live with it.

local Commodities = require 'Commodities'
local Format = require 'Format'
local Game = require 'Game'
local Lang = require 'Lang'

local l = Lang.GetResource('module-mining')

local Rocks = {}

---@return CommodityType? goods nil when the ship cannot tell what it is
function Rocks.kindOf(body) return Commodities[body:GetCargoType().name] end

function Rocks.isRubbish(body) return Rocks.kindOf(body) == Commodities.rubbish end

-- Has it more tons than there is room in the player's hold?
function Rocks.tooHeavy(body) return body:GetTons() > Game.player:GetComponent('CargoManager'):GetFreeSpace() end

-- For people: "Metal ore, 1.2 m, 5 t". A box keeps its name
function Rocks.label(body)
	if not body:exists() or not body:IsCargoContainer() or not body:IsRock() then return body:GetLabel() end
	local label = l.ROCK_NAME:interp { item = Rocks.kindOf(body) and body:GetLabel() or l.UNKNOWN_ROCK, size = string.format('%.1f', body:GetDiameter()),
		tons = string.format('%d', body:GetTons()) }
	return Rocks.tooHeavy(body) and l.TOO_BIG:interp { rock = label } or label
end

-- FORK: cs59 -- CustomCodeDoc/change-sets/cs59-rock-names.md
Rocks.NAMED_NEAREST = 5     -- so many of the nearest rocks show their names on the flight screen
Rocks.NAMED_VALUABLE = 5    -- and so many of the nearest valuable ones
Rocks.VALUABLE_PRICE = 1000 -- dollars a ton, the usual price. Of what can be mined, only precious metals cost more

function Rocks.isValuable(body)
	local kind = Rocks.kindOf(body)
	return kind ~= nil and kind.price >= Rocks.VALUABLE_PRICE
end

local function isRock(body) return body:exists() and body:IsCargoContainer() and body:IsRock() end

-- Which names the flight screen shows. groups: from ui.getProjectedBodiesGrouped. Returns a table with the body that gives the name, by
-- group. A group without an entry is only a dot. Everything that is not a rock, and both targets, always have a name
function Rocks.names(groups, combatTarget)
	local names, rocks, valuable = {}, {}, {}
	for _, group in ipairs(groups) do
		local main = group.mainBody
		if group.hasNavTarget or group.target_color or main == combatTarget or not isRock(main) then -- target_color: cs72, where the ship flies to
			names[group] = main
		else
			local entry = { group = group, body = main, distance = Game.player:DistanceTo(main) }
			for _, b in ipairs(group.bodies) do -- a valuable rock gives its name to the dot that it shares
				if isRock(b) and Rocks.isValuable(b) then entry.body, entry.valuable = b, true; break end
			end
			table.insert(entry.valuable and valuable or rocks, entry)
		end
	end
	local function nearest(list, most)
		table.sort(list, function(a, b) return a.distance < b.distance end)
		for i = 1, math.min(most, #list) do names[list[i].group] = list[i].body end
	end
	nearest(valuable, Rocks.NAMED_VALUABLE)
	nearest(rocks, Rocks.NAMED_NEAREST)
	return names
end

-- For the radar's tooltip: with the distance, and other bodies as always
function Rocks.onRadar(body)
	if not body:exists() or not body:IsCargoContainer() or not body:IsRock() then return body:GetLabel() end
	return l.ROCK_ON_RADAR:interp { rock = Rocks.label(body), distance = Format.Distance(Game.player:DistanceTo(body)) }
end

return Rocks
