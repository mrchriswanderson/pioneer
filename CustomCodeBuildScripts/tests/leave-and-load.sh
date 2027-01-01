#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/leave-and-load.sh
# Version: 1.0.0
# Changed: 2026-12-31 11:39:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md, "Out of a station"
#   A game is saved while a ship leaves the largest kind of station in orbit, and loaded again. The ship must still know its way out:
#   saved in the bay, saved inside the station, and saved behind the bay, where straight on leads back through the station (B-376).
#   The hull must stay at 100%, in a hidden window.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 400 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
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

cat > "$USER_FOLDER/data/modules/LoadTest.lua" <<'LUA'
local Event, Game, Space, Timer, ui = require 'Event', require 'Game', require 'Space', require 'Timer', require 'pigui'
local WHAT = require 'modules.LoadTestWhat'
local function say(...) print('LOADTEST ' .. string.format(...)) end

local function bodies(kind)
	local all = {}
	for _, b in ipairs(Space.GetBodies(kind)) do all[#all + 1] = b end
	return all
end

-- The largest kind of station, so near its planet that a high orbit is above it
local function find()
	local home, planet
	for _, s in ipairs(bodies('SpaceStation')) do
		local up = not s:IsGroundStation() and s:GetSystemBody().parent
		for _, b in ipairs(up and bodies('Planet') or {}) do
			if b.label == up.name and s:DistanceTo(b) < 1.1 * 3.5 * up.radius and s:DistanceTo(b) > 1.1 * 1.6 * up.radius
				and (not home or s:GetPhysicalRadius() > home:GetPhysicalRadius()) then home, planet = s, b end
		end
	end
	return home, planet
end

local function save()
	local P, home, planet = Game.player, find()
	if not home then say('FAIL no fitting station'); say('done') return end
	P:SetShipType('coronatrix')
	local names = { 'in the bay', 'inside', 'behind' }
	local n, stage, released = 0, 'next', nil
	local function store(d)
		local ok, why = pcall(Game.SaveGame, 'leave-' .. n)
		say('%s%s: saved at %.0f m, %s, %.0f s after the bay', ok and '' or 'FAIL ' .. tostring(why) .. ' ', names[n], d, P:GetFlightState(), released and Game.time - released or 0)
		if P:GetHullPercent() < 100 then say('FAIL saved with a hull of %.0f%%', P:GetHullPercent()) end
		stage = n == 1 and 'leaving' or 'next'
	end
	Timer:CallEvery(0.1, function()
		local d, state = P:DistanceTo(home), P:GetFlightState()
		if stage == 'next' then
			n = n + 1
			if not names[n] then say('done') return true end
			P:CancelAI(); P:SetHullPercent(100)
			for _, s in ipairs(bodies('Ship')) do if s ~= P and s:DistanceTo(home) < 8000 then s:Explode() end end
			if not P:SetDockedWith(home) then say('FAIL no bay'); say('done') return true end
			P:AIEnterHighOrbit(planet)
			Game.SetTimeAcceleration('10x')
			stage, released = 'bay', nil
		elseif stage == 'bay' then
			if n == 1 and state == 'UNDOCKING' then store(d) return end
			if state == 'FLYING' then stage, released = 'inside', Game.time; Game.SetTimeAcceleration('1x') end
		elseif stage == 'leaving' then
			-- a new bay in the middle of an undocking would hurt the ship
			if d > 9000 then stage = 'next' end
		elseif stage == 'inside' and n == 2 then
			if Game.time - released > 2 then store(d) end
		elseif stage == 'inside' and Game.time - released > 3 and P:GetVelocityRelTo(home):length() > 20 then
			P:CancelAI(); P:SetVelocity(P:GetVelocity() * -1)
			stage = 'flying back'
			Game.SetTimeAcceleration('10x')
		elseif stage == 'flying back' and d > 2000 then
			P:SetVelocity(P:GetVelocity() * 0)
			store(d)
		end
	end)
end

local function loaded()
	local P, home, planet = Game.player, find()
	local start, behind = Game.time, WHAT == '3'
	say('loaded %s at %.0f m, %s, hull %.0f%%, %s', WHAT, P:DistanceTo(home), P:GetFlightState(), P:GetHullPercent(), P:GetCurrentAICommand() or 'no order')
	if behind then P:AIDockWith(home)
	elseif not P:GetCurrentAICommand() then say('FAIL the order is gone') end
	Game.SetTimeAcceleration('10x')
	Timer:CallEvery(0.1, function()
		local d, hull, state = P:DistanceTo(home), P:GetHullPercent(), P:GetFlightState()
		if hull < 100 then say('FAIL the hull is at %.0f%%, %.0f m from the middle', hull, d); say('done') return true end
		if Game.time - start > 900 then say('FAIL it takes too long, %s at %.0f m', state, d); say('done') return true end
		if behind and state == 'DOCKED' or not behind and state == 'FLYING' and d > 9000 then
			say('hull 100%%, %s at %.0f m, %.0f s after loading', state, d, Game.time - start); say('done') return true
		end
	end)
end

Event.Register('onGameStart', function() if WHAT == 'save' then save() else loaded() end end)
Event.Register('onPlayerShipLost', function() say('FAIL the ship is lost'); say('done') end)
local started
ui.registerModule('mainMenu', { id = 'load-test', draw = function()
	if started or WHAT == 'save' then return end
	started = true
	Game.LoadGame('leave-' .. WHAT)
end })
LUA

cd "$ROOT"
game=
trap '[ -z "$game" ] || kill -KILL "$game" 2>/dev/null || true' EXIT # it must not run on, however this test ends

# Function fail - Show the end of the game's log and the reason
fail() {
  tail -n 30 "$LOG"
  echo "[leave-and-load] Error: $*" >&2
  exit 1
}

# Function play - Run the game with one task until it is done. Arguments: the task, and the game's options
play() {
  local what=$1 status=0; shift
  echo "return '$what'" > "$USER_FOLDER/data/modules/LoadTestWhat.lua"
  LOG="$HOME/load-$what.txt"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  until grep -q 'LOADTEST done' "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; sleep 0.2; done
  kill -TERM "$game"
  wait "$game" || status=$?
  game=
  grep 'LOADTEST' "$LOG" | sed 's/^.*LOADTEST/ /'
  [ "$status" -eq 0 ] || fail "the game ended with exit status $status"
  if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error|LOADTEST FAIL' "$LOG"; then fail "something is wrong"; fi
}

play save -sa=0,0,0,0,16
for n in 1 2 3; do play "$n" -g; done
echo "A ship that leaves a station still knows its way out after the game is saved and loaded."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs53 (B-376).
#-------------------------------------------------------------------------------------/
