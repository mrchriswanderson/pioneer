-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs38 -- CustomCodeDoc/change-sets/cs38-find-my-ship.md
-- The button and the key that center both maps on the player's ship, and the rings that show it on the system map for a
-- moment. system-view-ui.lua and map-sector-view.lua draw them.

local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Input = require 'Input'
local bindManager = require 'bind-manager'
local ui = require 'pigui'

local colors = ui.theme.colors
local icons = ui.theme.icons

local SYSTEMBODY = Engine.GetEnumValue('ProjectableBases', 'SYSTEMBODY')

local MARK_S = 4 -- how long the rings show, in seconds of the player, also when the game is paused
local RING_S = 1 -- one ring closes in on the ship
local RING_FROM, RING_TO = ui.rescaleUI(90), ui.rescaleUI(20)

local FindMyShip = {
	-- system-view-ui.lua sets this
	onFound = function() end
}

local marked_at

function FindMyShip.find()
	if Game.CurrentView() == 'SectorView' then
		-- SwitchToPath moves the map only while the map follows the selection
		local here = Game.sectorView:GetCurrentSystemPath()
		Game.sectorView:SwitchToPath(here)
		Game.sectorView:GetMap():GotoSystemPath(here)
		return
	end

	if not Game.systemView:FindPlayerShip() then return end -- during a jump the ship is nowhere
	marked_at = ui.getTime()
	FindMyShip.onFound()
end

local action = Input.RegisterActionBinding('BindMapFindMyShip', 'MapControls.GeneralViewControls', { activator = { key = Input.keys.h } })
local input_frame = Input.CreateInputFrame('MapFindMyShip', false)
input_frame:AddAction(action)
action:OnPressed(FindMyShip.find)

-- The key works on the maps only
local maps = { SystemView = true, SectorView = true }
Event.Register('onViewChanged', function(newView, previousView)
	marked_at = nil
	if maps[newView] then
		input_frame:AddToStack()
	elseif maps[previousView] then
		input_frame:RemoveFromStack()
	end
end)

function FindMyShip.button()
	local tooltip = bindManager.registerAction('BindMapFindMyShip').tooltip
	local variant = Game.CurrentView() == 'SystemView' and Game.InHyperspace() and ui.theme.buttonColors.disabled or nil
	if ui.mainMenuButton(icons.navtarget, tooltip, variant) then FindMyShip.find() end
end

-- Is this the body that stands for the ship in the atlas? A port on the ground is drawn on its planet.
function FindMyShip.isAtlasBody(systemBody)
	local selected = Game.systemView:GetSelectedObject()
	if not selected.ref or selected.base ~= SYSTEMBODY then return false end
	return selected.ref == systemBody or selected.ref.type == 'STARPORT_SURFACE' and selected.ref.parent == systemBody
end

-- Draw the rings around a point of the screen, if the ship was just found.
-- radius: how large the body at that point is, in pixels
function FindMyShip.mark(center, radius)
	local age = marked_at and ui.getTime() - marked_at
	if not age or age > MARK_S then return end

	local part = age % RING_S / RING_S
	local color = colors.systemMapPlayer
	ui.addCircle(center, radius + RING_FROM + (RING_TO - RING_FROM) * part, color:opacity(part), 48, 3)
	ui.addCircle(center, radius + RING_TO, color, 48, 2)
end

return FindMyShip
