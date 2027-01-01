-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs86 -- CustomCodeDoc/change-sets/cs86-shift-views.md
-- Shift with the right or left arrow key goes to the next or the previous view, in the order of the buttons at the top of
-- the screen (fx-window.lua). The button for the ship stands for three views.

local Event = require 'Event'
local Game = require 'Game'
local Input = require 'Input'
local ui = require 'pigui'

local function ship(camera)
	return function()
		Game.SetView('WorldView')
		Game.SetWorldCamType(camera)
	end
end
local function map(mode)
	return function()
		Game.systemView:SetDisplayMode(mode)
		Game.SetView('SystemView')
	end
end
local function view(name) return function() Game.SetView(name) end end

local order = {
	{ 'internal', ship('internal') }, { 'external', ship('external') }, { 'sidereal', ship('sidereal') },
	{ 'InfoView', view('InfoView') }, { 'StationView', view('StationView') },
	{ 'SectorView', view('SectorView') }, { 'Orrery', map('Orrery') }, { 'Atlas', map('Atlas') },
}

local function current()
	local name = Game.CurrentView()
	if name == 'WorldView' then name = Game.GetWorldCamType() end
	if name == 'SystemView' then name = Game.systemView:GetDisplayMode() end
	if name == 'flyby' then name = 'sidereal' end -- it has no place of its own in the row
	for i, step in ipairs(order) do
		if step[1] == name then return i end
	end
end

local function go(way)
	local i = current()
	if not i then return end -- such as after the ship is lost
	repeat
		i = (i - 1 + way) % #order + 1
	until order[i][1] ~= 'StationView' or Game.player:IsDocked()
	order[i][2]()
	ui.playBoinkNoise()
end

local function key(id, code)
	return Input.RegisterActionBinding(id, 'General.Miscellaneous',
		{ activator = { key = code }, modifier1 = { key = Input.keys.lshift } },
		{ activator = { key = code }, modifier1 = { key = Input.keys.rshift } })
end

-- The keys only leave a note, because the views change while the screen is drawn, as with the buttons
local pending
local next_view, previous_view = key('BindNextView', Input.keys.right), key('BindPreviousView', Input.keys.left)
next_view:OnPressed(function() pending = 1 end)
previous_view:OnPressed(function() pending = -1 end)

local frame = Input.CreateInputFrame('ViewKeys', false)
frame:AddAction(next_view)
frame:AddAction(previous_view)
Event.Register('onGameStart', function()
	pending = nil
	frame:AddToStack()
end)
Event.Register('onGameEnd', function() frame:RemoveFromStack() end)

ui.registerModule('game', { id = 'view-keys', draw = function()
	local way = pending
	pending = nil
	if way and not ui.optionsWindow.isOpen then go(way) end
end })

return {}
