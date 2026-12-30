-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs27 -- CustomCodeDoc/change-sets/cs27-autosave.md
--
-- Saves the game every five minutes during a flight, when automatic saves are on. The minutes are real ones, because at a high time
-- acceleration a game minute is over at once. The saves have names of their own, so they never push out the ones from docking.

local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Practice = require 'modules.AIBridge.Practice'
local Saves = require 'modules.LogBook.Saves'

local ui = require 'pigui'

local M = {}

M.every_s = 300                 -- real seconds between two saves

local savedAt                   -- also moves on while the ship is at a station or on the ground

local function inFlight()
	local state = Game.player.flightState
	return state ~= 'DOCKED' and state ~= 'LANDED'
end

-- A save in the middle of a fight is of little use, and the game cannot save during a jump to another star. Then it waits for the end of it
local function calm()
	return not Game.InHyperspace() and Game.player:GetAlertState() ~= 'ship-firing'
end

local function update()
	local now = Engine.nowTime
	if not savedAt or Practice.active or not inFlight() then savedAt = now return end
	if now - savedAt < M.every_s or Game.paused or not Engine.GetAutosaveEnabled() or not calm() then return end
	savedAt = now -- also when it fails, or it would try again in every frame
	local ok, why = pcall(Saves.save, Saves.TIMED)
	if not ok then print('The game could not be saved on the way: ' .. tostring(why)) end
end

Event.Register('onGameStart', function() savedAt = nil end)

ui.registerModule('game', { id = 'timed-save', showInHyperspace = true, draw = update })

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-29 - cs27: First version: saves every 5 minutes in flight.
--------------------------------------------------------------------------------------/
