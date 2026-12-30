-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs74 -- CustomCodeDoc/change-sets/cs74-repair-parts.md
--
-- What a hit or a crash does to the parts of the player's ship. It follows the hull, so that every kind of damage counts, also heat.

local Comms = require 'Comms'
local CrewWork = require 'modules.CrewWork.CrewWork'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Lang = require 'Lang'
local PartHealth = require 'PartHealth'
local Rules = require 'modules.CrewWork.Rules'
local Serializer = require 'Serializer'
local Timer = require 'Timer'

local l = Lang.GetResource('module-spareparts')

local ship, seen, lost, loaded = nil, nil, 0, nil -- the hull at the last look, and what it has lost since the last damaged part, in percent

local function damageOne()
	local list = {}
	for _, part in pairs(Game.player:GetComponent('EquipSet'):GetInstalledEquipment()) do
		if PartHealth.canBreak(part) and PartHealth.of(part) > Rules.DAMAGE.floor then list[#list + 1] = part end
	end
	if #list == 0 then return end
	local part = list[math.min(#list, 1 + math.floor(Engine.rand:Number() * #list))]
	local loss = Rules.DAMAGE.least + (Rules.DAMAGE.most - Rules.DAMAGE.least) * Engine.rand:Number()
	PartHealth.set(part, math.max(Rules.DAMAGE.floor, PartHealth.of(part) - loss))
	local text = l.PART_DAMAGED:interp({ name = part:GetName(), percent = math.floor(PartHealth.of(part) * 100 + 0.5) })
	Comms.Message(text)
	CrewWork.news(text)
end

local function look()
	local P = Game.player
	if not P then return end
	local hull = P:GetHullPercent()
	if ship ~= P.shipId then ship, seen, lost = P.shipId, hull, 0 end -- another ship
	if hull < seen then lost = lost + seen - hull end
	seen = hull
	while lost >= Rules.DAMAGE.hull do
		lost = lost - Rules.DAMAGE.hull
		damageOne()
	end
end

local function mine(body) if body == Game.player then look() end end
Event.Register('onShipHit', mine)
Event.Register('onShipCollided', mine)

Event.Register('onGameStart', function()
	ship, seen, lost = Game.player.shipId, Game.player:GetHullPercent(), loaded or 0
	loaded = nil
	Timer:CallEvery(30, look)
end)
Event.Register('onGameEnd', function() ship, seen, lost, loaded = nil, nil, 0, nil end)

Serializer:Register('PartDamage', function() return { lost = lost } end, function(data) loaded = data.lost end)
