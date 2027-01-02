#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/calm-map.sh
# Version: 1.0.0
# Changed: 2027-01-01 08:30:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs97 -- CustomCodeDoc/change-sets/cs97-calm-map.md
#   Looks at the system map in a hidden window. Which ships have a path: none until one is clicked, then that one only.
#   What is selected gives its group the icon. With the map's clock stopped while the autopilot flies at 100x,
#   the map says so, stays calm, and the button brings it back to now.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/calm-map.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
mkdir -p "$MODULES"
cat > "$MODULES/CalmMapTest.lua" <<'LUA'
local Engine, Event, Game, Space = require 'Engine', require 'Event', require 'Game', require 'Space'
local ui = require 'pigui'
local Vector2 = _G.Vector2
local function enum(name, key) return Engine.GetEnumValue(name, key) end
local OBJECT, APOAPSIS, PERIAPSIS = enum('ProjectableTypes', 'OBJECT'), enum('ProjectableTypes', 'APOAPSIS'), enum('ProjectableTypes', 'PERIAPSIS')
local SHIP, SYSTEMBODY, PLAYER = enum('ProjectableBases', 'SHIP'), enum('ProjectableBases', 'SYSTEMBODY'), enum('ProjectableBases', 'PLAYER')

local function say(...) print('CALMTEST ' .. string.format(...)) end
local function named(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end
local function groups() return Game.systemView:GetProjectedGrouped(Vector2(18, 18), 1e64) end
local function each(f)
	for _, g in ipairs(groups()) do for _, o in ipairs(g.objects or { g.mainObject }) do f(o, g) end end
end

-- How many ships have the marks of an orbit, and if this one has
local function paths(ship)
	local seen, n = {}, 0
	each(function(o) if o.base == SHIP and (o.type == APOAPSIS or o.type == PERIAPSIS) and not seen[o.ref] then seen[o.ref] = true n = n + 1 end end)
	return n, ship and seen[ship] or false
end

-- The notice on the map: when it was drawn last, its words, and a click on its button
local notice_at, notice, press = -10, '', false
local real_button, real_text = ui.button, ui.textColored
ui.textColored = function(color, text, ...)
	if text:find('^This map shows') then notice_at, notice = ui.getTime(), text end
	return real_text(color, text, ...)
end
ui.button = function(name, ...)
	local clicked = real_button(name, ...)
	if press and name == 'Back to now' then press = false return true end
	return clicked
end
-- One click on a time button of the map, as a player does it. It stops the map's clock
local click_time = false
local real_menu_button = ui.mainMenuButton
ui.mainMenuButton = function(icon, tooltip, ...)
	local clicked = real_menu_button(icon, tooltip, ...)
	if click_time and tooltip == '1,000x' then click_time = false return true end
	return clicked
end
local function noticed() return ui.getTime() - notice_at < 0.5 end

-- Where Mars is, seen from our ship, as a part of the height: the largest step between two pictures
local watching, was, worst, seen = false, nil, 0, 0
local function watch()
	local mars, me
	each(function(o, g)
		if o.type ~= OBJECT then return end
		if o.base == PLAYER then me = g.screenCoordinates elseif o.base == SYSTEMBODY and o.ref.name == 'Mars' then mars = g.screenCoordinates end
	end)
	if not mars or not me then was = nil return end
	local now = Vector2(mars.x - me.x, mars.y - me.y) / ui.screenHeight
	if was then worst, seen = math.max(worst, (now - was):length()), seen + 1 end
	was = now
end

local ships = {}
local P, view
local function expect(name, want_n, ship)
	local n, has = paths(ship)
	say('%s: %d ships with a path', name, n)
	if want_n == 'many' and n < 3 or want_n ~= 'many' and n ~= want_n or ship and not has then say('FAIL %s: wanted %s', name, tostring(want_n)) end
end
local function main_of(ref)
	local main
	each(function(o, g) if o.type == OBJECT and o.ref == ref then main = g.mainObject.ref end end)
	return main
end

local steps = {
	{ go = function() P, view = Game.player, Game.systemView P:SetInvulnerable(true) P:Undock() end },
	{ ready = function() return P.flightState == 'FLYING' end, go = function()
		Space.PutShipIntoOrbit(P, named('Mars'))
		for i = 1, 3 do ships[i] = Space.SpawnShipNear('sinonatrix', P, 2000 * i, 2000 * i + 500) Space.PutShipIntoOrbit(ships[i], named('Mars')) end -- one that falls straight down has no path
		Game.SetView('SystemView')
		view:SetDisplayMode('Orrery')
	end },
	{ go = function()
		say('the ships are on the map: %s', tostring(view:ShowsShips()))
		view:SetVisibility('SHIPS_SELECTED_ORBIT')
		view:ClearSelectedObject()
	end },
	{ go = function() expect('nothing is clicked', 0) view:SetSelectedObject(OBJECT, SHIP, ships[2]) end },
	{ go = function()
		local o = ships[2]:GetOrbit()
		say('its orbit: %s, lowest %s, highest %s, %s, near %s', tostring(o.eccentricity), tostring(o.perigee), tostring(o.apogee), ships[2].flightState, ships[2].frameBody and ships[2].frameBody.label or '?')
		expect('a ship is clicked', 1, ships[2])
		if main_of(ships[2]) ~= ships[2] then say('FAIL something else has the icon of the clicked ship') end
		view:SetSelectedObject(OBJECT, SYSTEMBODY, named('Mars'):GetSystemBody())
	end },
	{ go = function()
		expect('Mars is clicked', 0)
		view:SetSelectedObject(OBJECT, SHIP, ships[1])
		view:SetVisibility('SHIPS_ORBITS')
	end },
	{ go = function() expect('all paths', 'many', ships[1]) view:SetVisibility('SHIPS_ON') end },
	{ go = function()
		expect('no paths', 0)
		if noticed() or not view:IsRealTime() then say('FAIL the map says that its clock is not on now') end
		view:SetSelectedObject(OBJECT, PLAYER, P)
		view:ViewSelectedObject()
		view:ZoomToDistance(3e7)
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		-- from far out, so that time can run at 100x, and long enough to brake too: that was where the map jumped most
		Space.PutShipIntoOrbit(P, named('Deimos'))
		P:AIFlyTo(named('Mars'))
		click_time = true
		Game.SetTimeAcceleration('100x')
	end },
	{ go = function() watching, was, worst, seen = true, nil, 0, 0 end, wait = 14 },
	{ go = function()
		watching = false
		if click_time then say('FAIL the map has no time button') end
		say('"%s", %d pictures, the largest step of Mars is %.3f of the height, %.0f km away', notice, seen, worst, P:DistanceTo(named('Mars')) / 1000)
		if not noticed() or not notice:find('the past') then say('FAIL the map does not say that it shows the past') end
		if not view:DrawsPlayerNow() then say('FAIL the ship is not drawn where it is now') end
		if seen < 100 then say('FAIL Mars or the ship is not on the map') end
		if worst > 0.05 then say('FAIL the map jumps') end
		press = true
	end },
	{ go = function()
		if noticed() or not view:IsRealTime() then say('FAIL the button did not bring the map back to now') end
		say('ready')
	end },
}

local step, since, started = 1, nil, false
Event.Register('onGameStart', function() started = true end)
ui.registerModule('game', { id = 'calm-map-test', draw = function()
	local s = steps[step]
	if not started or not s then return end
	if watching then watch() end
	local now = ui.getTime()
	if s.ready and not s.ready() then return end
	since = since or now
	local before = steps[step - 1]
	if now - since < (before and before.wait or 2) then return end
	since, step = nil, step + 1
	s.go()
end })
LUA

cd "$ROOT"
"${PIONEER:-$ROOT/build/pioneer}" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 EnableAIBridge=0 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'CALMTEST ready' "$LOG"; do
  # An error opens a message and waits for a click.
  if grep -E "$ERRORS" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[calm-map] Error: an error in the game" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep CALMTEST "$LOG"
if grep -qE "$ERRORS|CALMTEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[calm-map] Error: a check failed, or exit status $status" >&2
  exit 1
fi
echo "The map shows the path of the clicked ship only, says when its clock is not on now, and stays calm while the engines run."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs97.
#-------------------------------------------------------------------------------------/
