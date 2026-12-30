#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/find-my-ship.sh
# Version: 1.1.0
# Changed: 2026-12-29 05:37:19 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs38 -- CustomCodeDoc/change-sets/cs38-find-my-ship.md
#   Looks for the player's ship on the system map, in a hidden window: docked at Cydonia, in the
#   flat atlas, while the map shows another star, in orbit around Mars, on the galaxy map, and
#   with the button on the bar at the top of the screen, docked and in flight. It fails
#   when the ship, or in the atlas its planet, is not in the middle of the screen after two seconds.
#   It does not use the mouse or a key, and does not look at the picture.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 90 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/find-my-ship.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
mkdir -p "$MODULES"
cat > "$MODULES/FindMyShipTest.lua" <<'LUA'
local Engine, Event, Game, Space = require 'Engine', require 'Event', require 'Game', require 'Space'
local ui = require 'pigui'
local FindMyShip = require 'pigui.modules.find-my-ship'
local Vector2 = _G.Vector2

local function say(...) print('FINDTEST ' .. string.format(...)) end
local function base(name) return Engine.GetEnumValue('ProjectableBases', name) end
local function mars() for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == 'Mars' then return b end end end

-- How far from the middle of the screen the ship is, or its body in the atlas, as a part of the height
local function off_center(atlas)
	for _, group in ipairs(Game.systemView:GetProjectedGrouped(Vector2(18, 18), 1e64)) do
		local here = atlas and FindMyShip.isAtlasBody(group.mainObject.ref) or not atlas and group.hasPlayer
		if here then
			local at = group.screenCoordinates
			return (Vector2(at.x, at.y) - Vector2(ui.screenWidth, ui.screenHeight) / 2):length() / ui.screenHeight
		end
	end
end

-- The galaxy map must select the current system again
local function check_galaxy(name)
	local view = Game.sectorView
	if not view:GetSelectedSystemPath():IsSameSystem(view:GetCurrentSystemPath()) then return say('FAIL %s: another star is selected', name) end
	say('%s: the current system is selected', name)
end

local function check(name, atlas)
	local off, view = off_center(atlas), Game.systemView
	local selected = view:GetSelectedObject()
	if not view:GetSystem().path:IsSameSystem(Game.system.path) then say('FAIL %s: the map shows %s', name, view:GetSystem().name) end
	if not off then return say('FAIL %s: the ship is not on the map', name) end
	if off > 0.05 then say('FAIL %s: %.2f of the height from the middle', name, off) end
	if selected.base ~= base(atlas and 'SYSTEMBODY' or 'PLAYER') then say('FAIL %s: something else is selected', name) end
	say('%s: found, %.3f of the height from the middle, zoom %g', name, off, view:GetZoom())
end

local function other_star()
	local here = Game.system
	local star = here:GetNearbySystems(20, function(s) return not s.path:IsSameSystem(here.path) end)[1]
	Game.sectorView:SwitchToPath(star.path)
	Game.systemView:SetSystemSelectionMode('SELECTED_SYSTEM')
	say('the map goes to %s', star.name)
end

-- Only a flying ship can be put into orbit
local function take_off()
	if not Game.player:Undock() then say('FAIL the ship cannot take off') end
end
local function flying() return Game.player.flightState == 'FLYING' end

-- The button on the bar at the top of the screen: the bar draws it, and here it answers that somebody clicked on it
local press_bar = false
local real_button = ui.mainMenuButton
ui.mainMenuButton = function(icon, tooltip, ...)
	local clicked = real_button(icon, tooltip, ...)
	if press_bar and tooltip:find('##flight_bar', 1, true) then
		press_bar = false
		return true
	end
	return clicked
end

-- When the rings around the ship were last drawn
local marking, ring_at = false, nil
local real_mark, real_circle = FindMyShip.mark, ui.addCircle
FindMyShip.mark = function(...)
	marking = true
	real_mark(...)
	marking = false
end
ui.addCircle = function(...)
	if marking then ring_at = ui.getTime() end
	return real_circle(...)
end

local function check_bar(name)
	if press_bar then say('FAIL %s: the bar has no button', name) end
	if Game.CurrentView() ~= 'SystemView' or Game.systemView:GetDisplayMode() ~= 'Orrery' then say('FAIL %s: the system map is not open', name) end
	if not ring_at or ui.getTime() - ring_at > 0.5 then say('FAIL %s: no rings around the ship', name) end
end

-- Each step starts and waits, when it has to, then prepares, then finds the ship, then checks
local steps = {
	{ name = 'docked', prepare = function() Game.SetView('SystemView') Game.systemView:SetDisplayMode('Orrery') end },
	{ name = 'bar, docked', bar = true, prepare = function() Game.SetView('StationView') end },
	{ name = 'docked, atlas', atlas = true, prepare = function() Game.systemView:SetDisplayMode('Atlas') end },
	{ name = 'atlas of another star', atlas = true, prepare = other_star },
	{ name = 'map of another star', prepare = function() Game.systemView:SetDisplayMode('Orrery') other_star() end },
	{ name = 'in orbit', start = take_off, ready = flying, prepare = function() Game.systemView:ResetViewpoint() Space.PutShipIntoOrbit(Game.player, mars()) end },
	{ name = 'bar, in flight, after the atlas of another star', bar = true, prepare = function() Game.systemView:SetDisplayMode('Atlas') other_star() Game.SetView('WorldView') end },
	{ name = 'galaxy map', galaxy = true, prepare = function() other_star() Game.SetView('SectorView') end },
	{ name = 'in orbit, atlas', atlas = true, prepare = function() Game.SetView('SystemView') Game.systemView:SetDisplayMode('Atlas') end },
}

local step, phase, since = 1, 'start', nil
local started = false
Event.Register('onGameStart', function() started = true end)
ui.registerModule('game', { id = 'find-my-ship-test', draw = function()
	local s = steps[step]
	if not started or not s then return end
	local now = ui.getTime()
	since = since or now
	if phase == 'start' then
		if s.start then s.start() end
		phase = 'prepare'
	elseif phase == 'prepare' and (not s.ready or s.ready()) then
		s.prepare()
		phase, since = 'find', now
	elseif phase == 'find' and now - since > 1 then
		if s.bar then press_bar, ring_at = true, nil else FindMyShip.find() end
		phase, since = 'check', now
	elseif phase == 'check' and now - since > 2 then
		if s.bar then check_bar(s.name) end
		if s.galaxy then check_galaxy(s.name) else check(s.name, s.atlas) end
		step, phase, since = step + 1, 'start', now
		if not steps[step] then say('ready') end
	end
end })
LUA

cd "$ROOT"
"$ROOT/build/pioneer" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'FINDTEST ready' "$LOG"; do
  # An error opens a message and waits for a click.
  if grep -E "$ERRORS|FINDTEST FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[find-my-ship] Error: the ship was not found" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep FINDTEST "$LOG"
if grep -qE "$ERRORS|FINDTEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[find-my-ship] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The map finds the ship: docked, in orbit, in the atlas, from another star and with the button on the bar."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs38.
# 2026-12-29 - 1.0.1: The ship takes off before it is put into orbit.
# 2026-12-29 - 1.1.0: The button on the bar at the top of the screen (cs42).
#-------------------------------------------------------------------------------------/
