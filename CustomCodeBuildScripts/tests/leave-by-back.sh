#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/leave-by-back.sh
# Version: 1.0.1
# Changed: 2027-01-01 02:05:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md, "Out of a station"
#   A ship leaves the largest kind of station in orbit at the back of its bay, with a slow move, and gets an order at once (B-376).
#   The way that its bay points leads back through the station then. The hull must stay at 100% with every order, in a hidden window.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 900 seconds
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

cat > "$USER_FOLDER/data/modules/BackTest.lua" <<'LUA'
local Event, Game, Space, Timer, SlowMoves = require 'Event', require 'Game', require 'Space', require 'Timer', require 'SlowMoves'
local function say(...) print('BACKTEST ' .. string.format(...)) end

local function bodies(kind)
	local all = {}
	for _, b in ipairs(Space.GetBodies(kind)) do all[#all + 1] = b end
	return all
end

Event.Register('onGameStart', function()
	local P, home, planet, goal = Game.player, nil, nil, nil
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
	P:SetShipType('coronatrix')

	-- The first ship takes the slow exit of the AI copilot, at 1x, as in the flight that was lost. The others get there faster: they turn their speed around
	local orders = {
		{ 'slow exit, then dock', function() P:AIDockWith(home) end, slow = true, docks = true },
		{ 'dock at the same station', function() P:AIDockWith(home) end, docks = true },
		{ 'dock at another one', function() P:AIDockWith(goal) end },
		{ 'high orbit', function() P:AIEnterHighOrbit(planet) end },
		{ 'low orbit', function() P:AIEnterLowOrbit(planet) end },
		{ 'fly to another station', function() P:AIFlyTo(goal) end },
		{ 'a second slow move', function() assert(SlowMoves.start({ action = 'push', way = 'up', metres = 20 })) end, moves = true },
	}
	local n, o, asked, released, stage, farthest = 0, nil, 0, nil, nil, 0
	local function start()
		n = n + 1; o = orders[n]
		if not o then return false end
		SlowMoves.stop(); P:CancelAI(); P:SetHullPercent(100)
		for _, s in ipairs(bodies('Ship')) do if s ~= P and s:DistanceTo(home) < 8000 then s:Explode() end end
		if not P:SetDockedWith(home) then say('FAIL no bay'); return false end
		asked, released, stage, farthest = Game.time, nil, 'bay', 0
		P:AIDockWith(goal)
		Game.SetTimeAcceleration('10x')
		return true
	end
	say('out of %s at the back of its bay, radius %.0f m', home.label, home:GetPhysicalRadius())
	local begun, told = nil, Game.time
	Timer:CallEvery(0.1, function()
		if not begun then begun = true; if not start() then say('done') return true end return end
		local d, hull, state = P:DistanceTo(home), P:GetHullPercent(), P:GetFlightState()
		local good
		if Game.time > told + 60 then told = Game.time; say('  %s: %s, %s, %.0f m, hull %.0f%%, %s, %.0f s', o[1], stage, state, d, hull, Game.GetTimeAcceleration(), Game.time - asked) end
		if stage == 'bay' and state == 'FLYING' then
			released, stage = Game.time, 'back'
			if o.slow then
				P:CancelAI(); P:SetVelocity(P:GetVelocity() * 0)
				local ok, why = SlowMoves.start({ action = 'go', way = 'exit', speed = 20 })
				if not ok then say('FAIL no slow exit: %s', tostring(why)); say('done') return true end
			end
		elseif stage == 'back' and o.slow then
			local at, why = SlowMoves.update()
			if at == 'stopped' then say('FAIL the slow exit stopped: %s', tostring(why)); say('done') return true end
			if at ~= 'going' then stage = 'out' end
		elseif stage == 'back' and Game.time - released > 3 and P:GetVelocityRelTo(home):length() > 20 then
			-- by hand, or the ship may still hold itself still after the slow move and brake. Then it never came out, and the test hung (B-380)
			P:SetFlightControlState('CONTROL_MANUAL'); P:CancelAI(); P:SetVelocity(P:GetVelocity() * -1)
			stage = 'flying back'
		elseif stage == 'flying back' and d > 2000 then
			P:SetVelocity(P:GetVelocity() * 0)
			stage = 'out'
		end
		if stage == 'out' then
			stage = 'ordered'
			say('%s: ordered at %.0f m, %.0f s after the bay', o[1], d, Game.time - released)
			if Game.time - released > 115 then say('FAIL too late to show anything') end
			o[2]()
			if not o.moves then Game.SetTimeAcceleration('10x') end
		elseif stage == 'ordered' then
			if o.moves then
				local at, why = SlowMoves.update()
				if at == 'stopped' then say('FAIL %s stopped: %s', o[1], tostring(why)) end
				good = at == 'done'
			else
				good = state == 'DOCKED' or d > 9000 and not o.docks
				farthest = math.max(farthest, d)
			end
		end
		local bad = hull < 100 and string.format('the hull is at %.0f%%', hull) or Game.time - asked > 1500 and 'it takes too long, ' .. state
		if bad then say('FAIL %s: %s, %.0f m from the middle, %s', o[1], bad, d, stage) end
		if bad or good then
			if not bad then say('order %s: hull 100%%, %s, up to %.0f m from the middle, %.0f s', o[1], state, farthest, Game.time - asked) end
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
  echo "[leave-by-back] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# The runner's time limit ends it
# Function show - Show the test's new lines at once, so that they are there when the time limit ends the test
shown=0
show() {
  local lines
  lines=$(grep 'BACKTEST' "$LOG" | tail -n +$((shown + 1)) | sed 's/^.*BACKTEST/ /' || true)
  [ -z "$lines" ] || { echo "$lines"; shown=$((shown + $(wc -l <<< "$lines"))); }
}
until grep -q 'BACKTEST done' "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; show; sleep 1; done
show
! grep -q 'BACKTEST FAIL' "$LOG" || fail "an order hurt the ship"
[ "$(grep -c 'BACKTEST order .*hull 100%' "$LOG")" -eq 7 ] || fail "not all orders were flown"

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "the game reported an error"; fi
echo "The autopilot flies a ship undamaged that has left a station at the back of its bay."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs53 (B-376).
# 2027-01-01 - 1.0.1: The ship no longer holds itself still when the test turns its speed around (B-380).
#-------------------------------------------------------------------------------------/
