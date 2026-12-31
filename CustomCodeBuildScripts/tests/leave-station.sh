#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/leave-station.sh
# Version: 1.0.0
# Changed: 2026-12-31 05:45:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md, "Out of a station"
#   The autopilot takes the player's ship out of the largest kind of station in orbit, whose bays lead out through its middle, three times.
#   The hull must stay at 100% (B-349), in a hidden window.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 400 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/leave.txt"
GAME="${LEAVE_GAME:-$ROOT/build/pioneer}"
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

cat > "$USER_FOLDER/data/modules/LeaveTest.lua" <<'LUA'
local Event, Game, Space, Timer = require 'Event', require 'Game', require 'Space', require 'Timer'
local function say(...) print('LEAVETEST ' .. string.format(...)) end

Event.Register('onGameStart', function()
	local P, home, goal, round, asked = Game.player, nil, nil, 0, 0
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do
		if not s:IsGroundStation() then
			if not home or s:GetPhysicalRadius() > home:GetPhysicalRadius() then home, goal = s, home or s else goal = s end
		end
	end
	if not home or goal == home then say('FAIL two stations in orbit are needed'); say('done') return end
	P:SetShipType('coronatrix')
	local function start()
		round, asked = round + 1, Game.time
		P:CancelAI()
		P:SetHullPercent(100)
		if not P:SetDockedWith(home) then say('FAIL no bay'); return false end
		P:AIDockWith(goal)
		Game.SetTimeAcceleration('10x')
		return true
	end
	say('out of %s, radius %.0f m', home.label, home:GetPhysicalRadius())
	local begun
	Timer:CallEvery(0.5, function()
		if not begun then begun = true; if not start() then say('done') return true end return end
		local d, hull = P:DistanceTo(home), P:GetHullPercent()
		if hull < 100 then say('FAIL round %d: the hull is at %.0f%%, %.0f m from the middle, %.0f s after the order', round, hull, d, Game.time - asked); say('done') return true end
		if Game.time - asked > 200 then say('FAIL round %d: still %.0f m from the middle, %s', round, d, P:GetFlightState()); say('done') return true end
		if P:GetFlightState() == 'FLYING' and d > 8000 then
			say('round %d: out after %.0f s, hull 100%%', round, Game.time - asked)
			if round == 3 or not start() then say('done') return true end
		end
	end)
end)
Event.Register('onPlayerShipLost', function() say('FAIL the ship is lost'); say('done') end)
LUA

cd "$ROOT"
DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" -sa=0,0,0,0,16 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 EnableAIBridge=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[leave-station] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# The runner's time limit ends it
until grep -q 'LEAVETEST done' "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; sleep 0.2; done
grep 'LEAVETEST' "$LOG" | sed 's/^.*LEAVETEST/ /'
! grep -q 'LEAVETEST FAIL' "$LOG" || fail "the ship did not leave the station undamaged"
[ "$(grep -c 'LEAVETEST round .*hull 100%' "$LOG")" -eq 3 ] || fail "not all three rounds were flown"

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "the game reported an error"; fi
echo "The autopilot leaves a station through its middle, undamaged."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs53 (B-349).
#-------------------------------------------------------------------------------------/
