-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs64 -- CustomCodeDoc/change-sets/cs64-keep-parts.md
--
-- The list in the ship market where the player ticks the parts to keep. libs/ShipTrade.lua has the rules

local Format = require 'Format'
local Game = require 'Game'
local Lang = require 'Lang'
local ShipTrade = require 'ShipTrade'
local ui = require 'pigui'

local lsp = Lang.GetResource('module-spareparts')
local le = Lang.GetResource('equipment-core')

local KeepParts = {}

local kept, shown = {}, nil -- the ticked parts, and the plan for the ship on the screen

function KeepParts.reset() kept, shown = {}, nil end

local function names(fitted)
	local words, out = { autopilot = le.MISC_AUTOPILOT or 'Autopilot', radar = le.SENSOR_RADAR or 'Radar', hyperclass = le.SLOT_HYPERDRIVE or 'Hyperdrive' }, {}
	for _, cap in ipairs(ShipTrade.lacks(fitted)) do out[#out + 1] = words[cap] end
	return table.concat(out, ', ')
end

-- The plan for an offer. 'data' is the entry of the ship market: data.equip is a list of { id of the slot, part }
function KeepParts.plan(offer, data)
	if shown and shown.offer == offer then return shown.plan end
	local P, station, factory, keep = Game.player, Game.player:GetDockedWith(), {}, {}
	for _, pair in ipairs(data.equip) do factory[#factory + 1] = { place = pair[1], part = pair[2] } end
	local parts = ShipTrade.parts(P)
	for _, part in ipairs(parts) do if kept[part] then keep[#keep + 1] = part end end
	local plan = ShipTrade.plan(P, station, offer.def, factory, keep)
	-- Each part that is not ticked: what would become of it
	local rows = {}
	for n, part in ipairs(parts) do
		local with = plan
		if not kept[part] then
			local more = { part }
			for _, k in ipairs(keep) do more[#more + 1] = k end
			with = ShipTrade.plan(P, station, offer.def, factory, more)
		end
		for _, item in ipairs(with.items) do if item.part == part then rows[n] = item end end
	end
	shown = { offer = offer, plan = plan, rows = rows, factory = factory, lacks = names(plan.fitted), count = #keep }
	return plan
end

-- Another ship has other places: a part that was ticked and has none there now is not kept
function KeepParts.select(offer, data)
	shown = nil
	for _, item in ipairs(KeepParts.plan(offer, data).items) do if not item.to then kept[item.part] = nil end end
	shown = nil
end

local function label(item)
	local about = { name = item.part:GetName(), cost = item.cost and Format.Money(item.cost, false), why = item.why and lsp[item.why]:interp(item.about or {}) }
	if item.to == 'ship' then return lsp.KEEP_IN_SHIP:interp(about) end
	if item.to == 'hold' then return lsp.KEEP_IN_HOLD:interp(about) end
	return lsp.KEEP_NOT:interp(about)
end

-- Draws the list. Returns true while it is open
function KeepParts.draw()
	if not shown then return false end
	local now = shown
	local open = ui.collapsingHeader(lsp.KEEP_PARTS:interp({ number = now.count }) .. '###keepParts', {})
	if open then
		if ui.button(lsp.KEEP_ALL) then
			kept, shown = {}, nil
			for _, part in ipairs(ShipTrade.allThatFit(Game.player, Game.player:GetDockedWith(), now.offer.def, now.factory)) do kept[part] = true end
		end
		for n, item in ipairs(now.rows) do
			if item.to then
				local changed, on = ui.checkbox(label(item) .. '##keep' .. n, kept[item.part] or false)
				if changed then kept[item.part], shown = on or nil, nil end
			else
				ui.textColored(ui.theme.colors.fontDim, label(item))
			end
		end
	end
	if now.lacks ~= '' then ui.textColored(ui.theme.colors.compareWorse, lsp.KEEP_LACKS:interp({ parts = now.lacks })) end
	return open
end

return KeepParts
