#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/gone-cloud.sh
# Version: 1.0.1
# Changed: 2026-12-30 10:05:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs54 -- CustomCodeDoc/change-sets/cs54-gone-cloud.md
#   Selects hyperspace clouds on the system map, in a hidden window, and waits until they are
#   empty or gone. The game must go on, and nothing may stay selected.
#     1. The cloud of a ship that arrives, until the ship comes out.
#     2. The cloud of a ship that left. A day later the info panel must still show the ship.
#        Then its menu is opened, and stays open until the cloud is gone after two days.
#   It answers for the player that the mouse is over the cloud and that the right button was used.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/gone-cloud.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
mkdir -p "$MODULES"
cat > "$MODULES/GoneCloudTest.lua" <<'LUA'
local Engine, Event, Game, Lang, Space = require 'Engine', require 'Event', require 'Game', require 'Lang', require 'Space'
local ui = require 'pigui'
local Vector2 = _G.Vector2

local SHIP_TYPE = Lang.GetResource('ui-core').SHIP_TYPE
local DAY = 86400
local OBJECT, NONE = Engine.GetEnumValue('ProjectableTypes', 'OBJECT'), Engine.GetEnumValue('ProjectableTypes', 'NONE')
local BODY = Engine.GetEnumValue('ProjectableBases', 'BODY')

local function say(...) print('CLOUDTEST ' .. string.format(...)) end

-- When the info panel last named the type of a ship, and when the menu of the map was last drawn
local panel_at, menu_at = -10, -10
local real_text, real_popup = ui.text, ui.popup
ui.text = function(text, ...)
	if text == SHIP_TYPE then panel_at = ui.getTime() end
	return real_text(text, ...)
end
ui.popup = function(name, draw, ...)
	if name ~= 'system-view-ui-popup' then return real_popup(name, draw, ...) end
	return real_popup(name, function() menu_at = ui.getTime() draw() end, ...)
end
local function recent(at) return ui.getTime() - at < 0.5 end

-- For one picture, the mouse is at this point and its right button was used
local mouse
local real_pos, real_hovered, real_released = ui.getMousePos, ui.isWindowHovered, ui.isMouseReleased
ui.getMousePos = function(...) return mouse or real_pos(...) end
ui.isWindowHovered = function(...) return mouse and true or real_hovered(...) end
ui.isMouseReleased = function(button, ...) if mouse then return button == 1 end return real_released(button, ...) end

local function other_star()
	return Game.system:GetNearbySystems(20, function(s) return not s.path:IsSameSystem(Game.system.path) end)[1].path
end

local ship, cloud, left_at
local function find_cloud()
	for _, b in ipairs(Space.GetBodies()) do
		if b:IsHyperspaceCloud() and b:GetShip() == ship then return b end
	end
end
local function select_cloud()
	cloud = find_cloud()
	Game.systemView:SetSelectedObject(OBJECT, BODY, cloud)
	Game.systemView:ViewSelectedObject()
end
local function selected() return Game.systemView:GetSelectedObject().type ~= NONE end

local function open_menu()
	for _, group in ipairs(Game.systemView:GetProjectedGrouped(Vector2(18, 18), 1e64)) do
		if group.mainObject.ref == cloud then
			mouse = Vector2(group.screenCoordinates.x, group.screenCoordinates.y)
			return
		end
	end
	say('FAIL the cloud is not on the map, or behind something else')
end

-- Each step waits until it is ready, and then two seconds more, before it goes on
local steps = {
	{ name = 'the map is open', go = function()
		Game.player:setprop('hypercloud_analyzer_cap', 1)
		Game.SetView('SystemView')
		Game.systemView:SetDisplayMode('Orrery')
		Game.systemView:SetVisibility('CLOUDS_ON') -- a new player's map hides them
		ship = Space.SpawnShip('sinonatrix', 1, 2, { other_star(), Game.system.path, Game.time + 60 })
	end },
	{ name = 'a cloud is there, its ship will arrive', ready = find_cloud, go = select_cloud },
	{ name = 'the arriving ship is in the panel', go = function()
		if not selected() or not recent(panel_at) then say('FAIL the panel does not show the arriving ship') end
		Game.SetTimeAcceleration('10x')
	end },
	{ name = 'the ship has come out, and the empty cloud is still there', ready = function() return cloud:exists() and not cloud:GetShip() end, go = function()
		if selected() then say('FAIL the empty cloud is still selected') end
		if recent(panel_at) then say('FAIL the panel still shows a ship') end
		Game.SetTimeAcceleration('1x')
		ship = Space.SpawnShip('sinonatrix', 14, 15) -- far out, so that the Sun does not cover the cloud on the map
	end },
	{ name = 'another ship leaves', go = function()
		local status = ship:InitiateHyperjumpTo(other_star(), 1, 5 * DAY, {})
		if status ~= 'OK' then say('FAIL it cannot leave: %s', status) end
	end },
	{ name = 'its cloud is there', ready = find_cloud, go = function()
		select_cloud()
		left_at = Game.time
		Game.SetTimeAcceleration('10000x')
	end },
	{ name = 'a day later', ready = function() return Game.time > left_at + DAY end, go = function()
		if not selected() or not recent(panel_at) then say('FAIL the panel no longer shows the ship that left') end
		Game.SetTimeAcceleration('1x')
	end },
	{ name = 'the menu', go = open_menu },
	{ name = 'the menu is open', go = function()
		if not recent(menu_at) then say('FAIL the menu is not open') end
		Game.SetTimeAcceleration('10000x')
	end },
	{ name = 'the cloud is gone', ready = function() return not cloud:exists() end, go = function()
		if selected() then say('FAIL the cloud is gone and still selected') end
		if recent(menu_at) then say('FAIL the menu of a cloud that is gone is still open') end
	end },
}

local step, ready_at = 1, nil
local started = false
Event.Register('onGameStart', function() started = true end)
ui.registerModule('game', { id = 'gone-cloud-test', draw = function()
	local s = steps[step]
	if not started or not s then return end
	mouse = nil
	if not ready_at and (not s.ready or s.ready()) then ready_at = ui.getTime() end
	if not ready_at or ui.getTime() - ready_at < 2 then return end
	say('%s, day %.2f', s.name, Game.time / DAY % 1000)
	s.go()
	step, ready_at = step + 1, nil
	if not steps[step] then say('ready') end
end })
LUA

cd "$ROOT"
"${PIONEER:-$ROOT/build/pioneer}" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 EnableAIBridge=0 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'CLOUDTEST ready' "$LOG"; do
  # An error opens a message and waits for a click.
  if grep -E "$ERRORS|CLOUDTEST FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[gone-cloud] Error: a cloud that is empty or gone caused trouble" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep CLOUDTEST "$LOG"
if grep -qE "$ERRORS|CLOUDTEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[gone-cloud] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The map goes on when a selected cloud is empty or gone, and shows a ship that left for two days."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs54.
# 2026-12-30 - 1.0.1: The map shows the clouds, and the second one is far from the Sun.
#-------------------------------------------------------------------------------------/
