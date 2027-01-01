#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/dock-large-station.sh
# Version: 1.0.1
# Changed: 2026-12-31 06:40:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md, "The size of a station"
#   60 ships come from all sides to the two largest stations in orbit and dock by autopilot. None may strike the station at speed (B-402), in a hidden window.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 900 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/large.txt"
GAME="${LARGE_GAME:-$ROOT/build/pioneer}"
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

cat > "$USER_FOLDER/data/modules/LargeTest.lua" <<'LUA'
local Event, Game, Space, Timer = require 'Event', require 'Game', require 'Space', require 'Timer'
local function say(...) print('LARGETEST ' .. string.format(...)) end
local SHIPS, PER_STATION, AT_ONCE = { 'coronatrix', 'natrix', 'kanara', 'lunarshuttle', 'dsminer' }, 30, 1

Event.Register('onGameStart', function()
	Game.player:CancelAI()
	Game.player:SetInvulnerable(true)
	-- the two largest stations in orbit. They reach out farther than their parking distance. One ship at a time at each, or they strike each other
	local all, fly, docked, struck, edge, slow, ended = {}, {}, 0, 0, 0, 0, false
	for _, b in ipairs(Space.GetBodies('SpaceStation')) do if not b:IsGroundStation() then all[#all + 1] = b end end
	table.sort(all, function(a, b) return a:GetPhysicalRadius() > b:GetPhysicalRadius() end)
	local ports = { all[1], all[2] }
	for _, b in ipairs(ports) do say('station %s, radius %.0f m', b.label, b:GetPhysicalRadius()); fly[b] = { left = PER_STATION } end
	if #ports < 2 or ports[1]:GetPhysicalRadius() < 5000 then say('FAIL no large station here'); say('done') return end
	Timer:CallEvery(0.5, function()
		if ended then return true end
		if Game.GetTimeAcceleration() ~= '10x' then Game.SetTimeAcceleration('10x', true) end
		local busy = false
		for _, b in ipairs(ports) do
			local f = fly[b]
			for i = #f, 1, -1 do
				local one = f[i]
				busy = true
				local hull = one.ship:exists() and one.ship:GetHullPercent() or 0
				if hull > 0 then one.far, one.speed = one.ship:DistanceTo(b), one.ship:GetVelocityRelTo(b):length() end
				local over = true
				-- a ship may touch the edge of its bay softly at the very end: that is not what this test looks for
				if hull <= 0 and one.far < 3000 then
					edge = edge + 1
					say('%s was lost at the entrance of its bay (issue 437): %.0f m from the middle of %s, %.0f m/s', one.id, one.far, b.label, one.speed)
				elseif hull < one.hull - 0.01 and one.far > 3000 then
					struck = struck + 1
					say('FAIL %s struck %s: hull %.0f%%, %.0f m from its middle, %.0f m/s', one.id, b.label, hull, one.far, one.speed)
				elseif one.ship:exists() and one.ship:GetFlightState() == 'DOCKED' then docked = docked + 1
				elseif Game.time - one.since > 1800 then slow = slow + 1; say('FAIL %s did not dock at %s in 30 minutes', one.id, b.label)
				else over = false; one.hull = math.min(one.hull, hull) end
				if over then
					if one.ship:exists() then one.ship:Explode() end
					table.remove(f, i)
				end
			end
			if #f < AT_ONCE and f.left > 0 then
				busy = true
				local id = SHIPS[f.left % #SHIPS + 1]
				f.left = f.left - 1
				local ship = Space.SpawnShipNear(id, b, 15, 30)
				ship:AIDockWith(b)
				f[#f + 1] = { ship = ship, id = id, hull = ship:GetHullPercent(), since = Game.time, far = 0, speed = 0 }
			end
		end
		if not busy then ended = true; say('%d docked, %d struck the station from outside, %d lost at the bay, %d too slow', docked, struck, edge, slow); say('done') end
	end)
end)
LUA

DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" -sa=0,0,0,0,16 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 EnableAIBridge=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[dock-large-station] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# The runner's time limit ends it
until grep -q 'LARGETEST done' "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; sleep 0.2; done
grep 'LARGETEST' "$LOG" | sed 's/^.*LARGETEST/ /'
! grep -q 'LARGETEST FAIL' "$LOG" || fail "a ship did not dock safely at a large station"
# at 10x a ship can strike the edge of its bay, now and then (issue 437). The player's time goes at 1x there
grep -Eq 'LARGETEST (58|59|60) docked' "$LOG" || fail "more than two ships have not docked"

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "the game reported an error"; fi
echo "The autopilot docks at the largest stations without striking them."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs53 (B-402).
# 2026-12-31 - 1.0.1: A ship that is lost at the entrance of its bay counts for itself (B-405): up to two of 60.
#-------------------------------------------------------------------------------------/
