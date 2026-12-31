#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/leave-station.sh
# Version: 1.1.0
# Changed: 2026-12-31 05:45:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md, "Out of a station"
#   The autopilot takes the player's ship out of the largest kind of station in orbit, whose bays lead out through its middle, once
#   with each kind of order that can start there. The hull must stay at 100% (B-349, B-368), in a hidden window.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 600 seconds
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
local Event, Game, Space, Timer, Commodities = require 'Event', require 'Game', require 'Space', require 'Timer', require 'Commodities'
local function say(...) print('LEAVETEST ' .. string.format(...)) end

local function bodies(kind)
	local all = {}
	for _, b in ipairs(Space.GetBodies(kind)) do all[#all + 1] = b end
	return all
end

Event.Register('onGameStart', function()
	local P, home, planet, goal, rock = Game.player, nil, nil, nil, nil
	-- the largest kind of station, so near its planet that a high orbit is above it: there the order for an orbit steers by itself (B-368)
	for _, s in ipairs(bodies('SpaceStation')) do
		local up = not s:IsGroundStation() and s:GetSystemBody().parent
		for _, b in ipairs(up and bodies('Planet') or {}) do
			if b.label == up.name and s:DistanceTo(b) < 1.1 * 3.5 * up.radius and s:DistanceTo(b) > 1.1 * 1.6 * up.radius
				and (not home or s:GetPhysicalRadius() > home:GetPhysicalRadius()) then home, planet = s, b end
		end
	end
	if not home then say('FAIL no fitting station'); say('done') return end
	for _, s in ipairs(bodies('SpaceStation')) do
		if s ~= home and not s:IsGroundStation() and (not goal or home:DistanceTo(s) < home:DistanceTo(goal)) then goal = s end
	end
	for _, b in ipairs(bodies('Planet')) do
		if b ~= planet and (not rock or home:DistanceTo(b) < home:DistanceTo(rock)) then rock = b end
	end
	P:SetShipType('coronatrix')
	local other = Space.SpawnShipNear('kanara', home, 14, 16)

	-- name, order, how far it must get, and the speed of time. With 'late' the order comes in place of another one, when the ship is out of its bay and still in the station.
	-- A goal beside the station can be behind it, and the autopilot does not fly around a station that is not its goal. So those orders end sooner
	local orders = {
		{ 'dock', function() P:AIDockWith(goal) end },
		{ 'fly to a station', function() P:AIFlyTo(goal) end },
		{ 'fly to the planet', function() P:AIFlyTo(planet) end },
		{ 'low orbit', function() P:AIEnterLowOrbit(planet) end },
		{ 'medium orbit', function() P:AIEnterMediumOrbit(planet) end },
		{ 'high orbit', function() P:AIEnterHighOrbit(planet) end },
		{ 'high orbit at 1x', function() P:AIEnterHighOrbit(planet) end, accel = '1x' },
		{ 'high orbit of another one', function() P:AIEnterHighOrbit(rock) end },
		{ 'formation', function() P:AIFlyTo(other) end, near = true },
		{ 'fight', function() P:AIKill(other) end, near = true },
		{ 'high orbit, late', function() P:AIEnterHighOrbit(planet) end, late = true },
		{ 'mine, late', function() P:AIShootGround(rock) end, late = true },
		{ 'catch, late', function() P:AICatch(Space.SpawnCargoNear(Commodities.hydrogen, home, 9, 10)) end, near = true, late = true },
	}
	local n, o, asked, ordered = 0, nil, 0, false
	local function start()
		n = n + 1; o = orders[n]
		if not o then return false end
		-- ships that leave before it keep the gate busy for up to 4 minutes, longer each time
		for _, s in ipairs(bodies('Ship')) do if s ~= P and s ~= other and s:DistanceTo(home) < 8000 then s:Explode() end end
		P:CancelAI(); P:SetHullPercent(100)
		if not P:SetDockedWith(home) then say('FAIL no bay'); return false end
		asked, ordered = Game.time, not o.late
		if o.late then P:AIDockWith(goal) else o[2]() end
		Game.SetTimeAcceleration(o.accel or '10x')
		return true
	end
	say('out of %s, radius %.0f m, %.0f km from %s, %d orders', home.label, home:GetPhysicalRadius(), home:DistanceTo(planet) / 1000, planet.label, #orders)
	local begun
	Timer:CallEvery(0.5, function()
		if not begun then begun = true; if not start() then say('done') return true end return end
		local d, hull, state = P:DistanceTo(home), P:GetHullPercent(), P:GetFlightState()
		if not ordered and state == 'FLYING' then ordered = true; o[2]() end
		local bad = hull < 100 and string.format('the hull is at %.0f%%', hull) or Game.time - asked > 240 and 'it is still there, ' .. state
		if bad then say('FAIL %s: %s, %.0f m from the middle, %.0f s after the order', o[1], bad, d, Game.time - asked) end
		if bad or state == 'FLYING' and d > (o.near and home:GetPhysicalRadius() + 200 or 25000) then
			if not bad then say('order %s: out after %.0f s, hull 100%%', o[1], Game.time - asked) end
			if not start() then say('done') return true end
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
[ "$(grep -c 'LEAVETEST order .*hull 100%' "$LOG")" -eq 13 ] || fail "not all orders were flown"

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "the game reported an error"; fi
echo "The autopilot leaves a station through its middle undamaged, with every kind of order."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs53 (B-349).
# 2026-12-31 - 1.1.0: Every kind of order, from a station that a high orbit is above (B-368).
#-------------------------------------------------------------------------------------/
