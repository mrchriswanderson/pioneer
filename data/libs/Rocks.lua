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

-- For the radar's tooltip: with the distance, and other bodies as always
function Rocks.onRadar(body)
	if not body:exists() or not body:IsCargoContainer() or not body:IsRock() then return body:GetLabel() end
	return l.ROCK_ON_RADAR:interp { rock = Rocks.label(body), distance = Format.Distance(Game.player:DistanceTo(body)) }
end

return Rocks
