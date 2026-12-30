#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/autopilot-arrival.sh
# Version: 1.0.0
# Changed: 2026-12-30 08:30:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md
#   The flight that lost Chris's ship (B-232), in a hidden window: from Amalthea to Thebe Gas Refinery at 100x, when Thebe is
#   straight outward from Jupiter. The ship must not arrive too fast, time must slow down by itself, and the ship must dock.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 240 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/arrival.txt"
GAME="${ARRIVAL_GAME:-$ROOT/build/pioneer}"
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

cat > "$USER_FOLDER/data/modules/ArrivalTest.lua" <<'LUA'
local Event, Game, Space, Timer = require 'Event', require 'Game', require 'Space', require 'Timer'
local function say(...) print('ARRIVALTEST ' .. string.format(...)) end
local function find(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end
local flying, entered, slowest, started, last

Event.Register('onGameStart', function()
	local P, amalthea, thebe, station = Game.player, find('Amalthea'), find('Thebe'), find('Thebe Gas Refinery')
	if not (amalthea and thebe and station) then say('FAIL a body is missing'); say('done') return end
	P:SetInvulnerable(true)
	Game.SetTimeAcceleration('10000x', true)
	Timer:CallEvery(1, function()
		if entered == 'done' then return end
		if not flying then
			-- wait until the moons are close, then start beside Amalthea
			local d = amalthea:DistanceTo(thebe)
			if d < 1.5e8 and Game.GetTimeAcceleration() == '10000x' then Game.SetTimeAcceleration('1000x', true) end
			if d > 4.1e7 then return end
			flying, started = true, Game.time
			P:SetInvulnerable(false)
			Space.PutShipIntoOrbit(P, amalthea)
			P:AIDockWith(station)
			Game.SetTimeAcceleration('100x')
			say('go: %.0f km from Thebe', P:DistanceTo(thebe) / 1000)
			return
		end
		local d, v = P:DistanceTo(thebe), P:GetVelocityRelTo(thebe):length()
		local now = Game.GetTimeAcceleration()
		if now ~= last then last = now; say('%s at %.0f km, %.0f m/s, %s', now, d / 1000, v, tostring((Game.GetSlowedFor()))) end
		if not entered and d < 2e5 then entered = true; say('arrives at %.0f m/s', v) end
		if P:GetFlightState() == 'DOCKED' then entered = 'done'; say('docked after %.0f s', Game.time - started); say('done') end
	end)
end)
Event.Register('onPlayerShipLost', function(_, by) say('FAIL the ship is lost, by %s', by and by.label or '?'); say('done') end)
LUA

cd "$ROOT"
DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" -sa=0,0,0,0,16 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[autopilot-arrival] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

until grep -q 'ARRIVALTEST done' "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; sleep 0.2; done
grep 'ARRIVALTEST' "$LOG" | sed 's/^.*ARRIVALTEST/ /'
! grep -q 'ARRIVALTEST FAIL' "$LOG" || fail "the flight failed"
speed=$(sed -n 's/.*ARRIVALTEST arrives at \([0-9]*\) m.*/\1/p' "$LOG")
[ "${speed:-99999}" -lt 2000 ] || fail "too fast at 200 km: ${speed:-?} m/s. Before cs53 it was some 4,000"
grep -Eq 'ARRIVALTEST 10x at .*, Thebe' "$LOG" || fail "time did not slow down for Thebe"

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "the game reported an error"; fi
echo "The autopilot brakes in time for a moon, and slows time down by itself."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs53.
#-------------------------------------------------------------------------------------/
