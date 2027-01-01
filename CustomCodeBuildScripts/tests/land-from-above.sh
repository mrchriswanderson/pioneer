#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/land-from-above.sh
# Version: 1.0.0
# Changed: 2026-12-31 03:25:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md, "A port on the ground (B-391)"
#   A ship gets the order to dock at a port on the ground while it is high above it: flying sideways fast, and standing still. It must
#   come down and dock with 100% hull, and not circle above the port. No air and strong gravity for its size (Histone), no air and hardly
#   any gravity (Thebe), thin air (Kaliurip), and about 1 g (Verona). And a station in orbit (Thymine).
#   Started by CustomCodeBuildScripts/test-mac.sh. LAND_GAME= tries another program.
#
#   Limit: 1500 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
GAME="${LAND_GAME:-$ROOT/build/pioneer}"
mkdir -p "$USER_FOLDER/data/modules"

# An error of the game opens a box and waits for a click. In this test the box is a line in the log, and the game ends.
cat > "$HOME/boxes.c" <<'C'
#include <stdio.h>
#include <unistd.h>
#include <stdint.h>
int SDL_ShowSimpleMessageBox(uint32_t flags, const char *title, const char *message, void *window);
static int to_log(uint32_t flags, const char *title, const char *message, void *window)
{
	printf("BOX %s: %s\n", title, message);
	fflush(stdout);
	_exit(9);
}
__attribute__((used, section("__DATA,__interpose"))) static struct { const void *new_one, *old_one; } boxes = { (const void *)to_log, (const void *)SDL_ShowSimpleMessageBox };
C
cc -dynamiclib -undefined dynamic_lookup -o "$HOME/boxes.dylib" "$HOME/boxes.c"

cat > "$USER_FOLDER/data/modules/LandTest.lua" <<'LUA'
local Event, Game, Space, Timer = require 'Event', require 'Game', require 'Space', require 'Timer'
local WHAT = require 'modules.LandTestWhat' -- the flights: the port, its planet, and metres above the ground and m/s sideways. Without them it starts in an orbit
local function say(...) print('LANDTEST ' .. string.format(...)) end
local function find(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end

Event.Register('onGameStart', function()
	local P, planet, port = Game.player, nil, nil
	local n, flight, stage, start, last, before, turned = 0, nil, 'next', 0, 0, 0, 0
	local function finish(...) say(...); say('done'); stage = 'end' end
	Event.Register('onPlayerShipLost', function() finish('FAIL the ship is lost') end)
	Event.Register('onAICompleted', function(ship, err) if ship == P and stage == 'lands' and err ~= 'NONE' then finish('FAIL the order ended: %s', err) end end)
	Timer:CallEvery(0.5, function()
		if stage == 'end' then return true end
		local state = P:GetFlightState()
		local dt = Game.time - before
		before = Game.time
		if stage == 'next' then
			if state == 'DOCKED' then P:Undock() end
			if state ~= 'FLYING' then return end
			n = n + 1
			flight = WHAT[n]
			if not flight then stage = 'end'; say('done') return true end
			port, planet = find(flight[1]), find(flight[2])
			if not (planet and port) then finish('FAIL %s is missing', flight[1]) return end
			P:CancelAI()
			P:SetFlightControlState('CONTROL_MANUAL')
			P:SetShipType('coronatrix')
			P:UpdateEquipStats()
			P:SetFuelPercent(100)
			P:SetHullPercent(100)
			Space.PutShipIntoOrbit(P, planet)
			stage = 'there'
			return
		end
		local to, up, height = port:GetPositionRelTo(P), P:GetPositionRelTo(planet):normalized(), P:GetAltitudeRelTo(planet)
		local side = to - up * to:dot(up)
		local function order(how, ...)
			P:SetHullPercent(100) -- the way here through the air does not count
			P:AIDockWith(port)
			stage, start, last, turned = 'lands', Game.time, 0, 0
			say('%s: ordered %.0f km above the ground, %.0f km away, ' .. how, port.label, height / 1000, to:length() / 1000, ...)
		end
		if stage == 'there' and not flight.height then order('in an orbit') return end
		if stage == 'there' then
			-- carry the ship along the horizon until the port is below it
			local far, off = side:length(), flight.height - height
			local near = flight.speed > 0 and 60e3 or 3e3
			local slow = far < 300e3
			Game.SetTimeAcceleration(slow and '10x' or '100x', true)
			P:SetVelocity(side:normalized() * math.min(slow and 3000 or 5000, math.max(flight.speed, far / 20)) + up * math.max(-3000, math.min(3000, off / (slow and 10 or 100))))
			if far > near or math.abs(off) > 5e3 then return end
			P:SetVelocity(side:normalized() * flight.speed)
			order('%d m/s sideways', flight.speed)
			return
		end
		Game.SetTimeAcceleration('1000x') -- the autopilot slows it down
		turned = turned + math.deg(P:GetMotion():length()) * dt
		if Game.time - last > 60 then
			last = Game.time
			say('  %.0f s: %.1f km high, %.1f km beside the port, %.0f m/s, turned %.0f degrees, %s, %s', Game.time - start, height / 1000, side:length() / 1000, P:GetVelocityRelTo(planet):length(), turned, state, Game.GetTimeAcceleration())
		end
		if P:GetHullPercent() < 99.9 then finish('FAIL the hull is at %.1f%%', P:GetHullPercent())
		elseif state == 'DOCKED' then
			say('%s: docked after %.0f s, turned %.0f degrees, hull 100%%', port.label, Game.time - start, turned)
			stage = 'next'
		elseif Game.time - start > (flight.height and 900 or 20000) then finish('FAIL not docked after %.0f minutes, %.0f km above the ground', (Game.time - start) / 60, height / 1000) end
	end)
end)
LUA

cd "$ROOT"
game=
trap '[ -z "$game" ] || kill -KILL "$game" 2>/dev/null || true' EXIT # it must not run on, however this test ends

# Function fail - Show the end of the game's log and the reason
fail() {
  tail -n 30 "$LOG"
  echo "[land-from-above] Error: $*" >&2
  exit 1
}

# Function play - Run the game until all flights to a port are done. Arguments: the place to start, and the flights in Lua
play() {
  local status=0
  echo "return $2" > "$USER_FOLDER/data/modules/LandTestWhat.lua"
  LOG="$HOME/land$1.txt"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" "-sa=$1" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  local shown=0 lines
  until grep -q 'LANDTEST done' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
    # the steps at once, so that they are in the log when the time limit ends this test
    lines=$(grep -c 'LANDTEST' "$LOG" || true)
    if [ "$lines" -gt "$shown" ]; then grep 'LANDTEST' "$LOG" | sed -n "$((shown + 1)),${lines}p" | sed 's/^.*LANDTEST/ /'; shown=$lines; fi
    sleep 0.5
  done
  grep 'LANDTEST' "$LOG" | tail -n "+$((shown + 1))" | sed 's/^.*LANDTEST/ /'
  kill -TERM "$game"
  wait "$game" || status=$?
  game=
  [ "$status" -eq 0 ] || fail "the game ended with exit status $status"
  if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error|LANDTEST FAIL' "$LOG"; then fail "something is wrong"; fi
}

play -1,-1,0,0,8 "{ { 'Histone', 'Anakim', height = 110e3, speed = 3000 }, { 'Thymine', 'Anakim' }, { 'Histone', 'Anakim' } }"
play 0,-2,-1,0,13 "{ { 'Kaliurip', 'Pontianak', height = 110e3, speed = 1500 }, { 'Verona', 'Terranova', height = 110e3, speed = 1500 } }"
play 0,0,0,0,16 "{ { 'Thebe Gas Refinery', 'Thebe', height = 110e3, speed = 300 } }"
echo "A ship high above a port on the ground comes down and docks, without damage."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs53 (B-391).
#-------------------------------------------------------------------------------------/
