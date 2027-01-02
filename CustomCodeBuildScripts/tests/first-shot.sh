#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/first-shot.sh
# Version: 1.0.0
# Changed: 2027-01-01 02:50:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs15 -- CustomCodeDoc/change-sets/cs15-standing.md, issue 474 (B-422)
#   What a band thinks after the player has destroyed one of its ships, in a hidden window and with real shots:
#     attacker   it had begun to attack. Only the kill counts, and not "You fired first"
#     peaceful   it is hit first and destroyed later. Both count, each once
#     one shot   it is peaceful, and the very first hit destroys it. Both count, each once
#   FIRST_ROOT names another copy of the game to test. Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 240 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

GAME_ROOT="${FIRST_ROOT:-$ROOT}"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
mkdir -p "$MODULES"

# An error of the game opens a box and waits for a click. In this test the box is a line in the log.
cat > "$HOME/boxes.c" <<'C'
#include <stdio.h>
#include <stdint.h>
int SDL_ShowSimpleMessageBox(uint32_t flags, const char *title, const char *message, void *window);
static int to_log(uint32_t flags, const char *title, const char *message, void *window)
{
	printf("BOX %s: %s\n", title, message);
	fflush(stdout);
	return 0;
}
__attribute__((used, section("__DATA,__interpose"))) static struct { const void *new_one, *old_one; } boxes = { (const void *)to_log, (const void *)SDL_ShowSimpleMessageBox };
C
cc -dynamiclib -undefined dynamic_lookup -o "$HOME/boxes.dylib" "$HOME/boxes.c"

cat > "$MODULES/FirstShotTest.lua" <<'LUA'
local Event = require 'Event'
local Game = require 'Game'
local Space = require 'Space'
local Timer = require 'Timer'
local Practice = require 'modules.AIBridge.Practice'
local Standing = require 'modules.Standing.Standing'

local function say(...) print('FIRSTTEST ' .. string.format(...)) end

-- Each case has a band of its own, and none is the rival of another one here
local CASES = {
	{ name = 'attacker', band = 'druello', wants = 'destroyed' },
	{ name = 'peaceful', band = 'runners', wants = 'destroyed shot' },
	{ name = 'one shot', band = 'kestrels', wants = 'destroyed shot' },
}
local NEARLY_LOST = 0.5 -- percent of the hull: the next hit destroys it

-- The reasons of this band, in the order of the alphabet. Only the script's own functions know them
local function deeds(band)
	local S
	for i = 1, 20 do
		local name, value = debug.getupvalue(Standing.paid, i)
		if name == 'S' then S = value end
	end
	local out = {}
	for _, w in ipairs(S.groups[band] and S.groups[band].why or {}) do out[#out + 1] = w.deed end
	table.sort(out)
	return table.concat(out, ' ')
end

Event.Register('onGameStart', function()
	local P, n, stage, ship, since, hits = Game.player, 0, 'start', nil, 0, 0
	Event.Register('onShipHit', function(s, by) if s == ship and by == P then hits = hits + 1 end end)
	Event.Register('onShipDestroyed', function(s, by)
		if s ~= ship or stage ~= 'fight' then return end
		if by ~= P then say('FAIL %s: somebody else destroyed it', CASES[n].name) end
		stage, since = 'over', Game.time
	end)
	Timer:CallEvery(0.1, function()
		local case = CASES[n]
		if stage == 'start' then
			for _, b in ipairs(Space.GetBodies('Planet')) do if b.label == 'Jupiter' then Space.PutShipIntoOrbit(P, b) end end
			Practice.install(P, Practice.PLAYER)
			P:SetInvulnerable(true)
			stage, since = 'next', Game.time
		elseif stage == 'next' and Game.time - since > 2 then
			n = n + 1
			case = CASES[n]
			if not case then say('done') return true end
			hits = 0
			ship = Space.SpawnShipNear('pumpkinseed', P, 1, 1.5)
			ship:setprop('band', case.band)
			if case.name == 'attacker' then ship:AIKill(P) end
			if case.name ~= 'peaceful' then ship:SetHullPercent(NEARLY_LOST) end
			stage, since = 'wait', Game.time
		elseif stage == 'wait' and Game.time - since > 3 then
			P:SetFlightControlState('CONTROL_AUTOPILOT')
			P:AIKill(ship)
			stage, since = 'fight', Game.time
		elseif stage == 'fight' then
			if case.name == 'peaceful' and hits > 0 then ship:SetHullPercent(NEARLY_LOST) end
			if Game.time - since > 60 then say('FAIL %s: not destroyed after 60 s, %d hits', case.name, hits); ship:Explode(); stage, since = 'next', Game.time end
		elseif stage == 'over' and Game.time - since > 3 then
			local got = deeds(case.band)
			say('%s %s: %d hits, the band remembers "%s"%s', got == case.wants and 'ok' or 'FAIL', case.name, hits, got, got == case.wants and '' or ', and it should be "' .. case.wants .. '"')
			stage, since = 'next', Game.time
		end
	end)
end)
LUA

LOG="$HOME/first-shot.txt"
cd "$GAME_ROOT"
DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME_ROOT/build/pioneer" -sa=0,0,0,0,16 EnableAIBridge=0 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
trap 'kill -KILL "$game" 2>/dev/null || true' EXIT
start=$SECONDS
until grep -q 'FIRSTTEST done' "$LOG"; do
  kill -0 "$game" 2>/dev/null || { tail -n 20 "$LOG"; echo "[first-shot] Error: the game stopped by itself" >&2; exit 1; }
  [ $((SECONDS - start)) -lt 220 ] || { tail -n 20 "$LOG"; echo "[first-shot] Error: nothing came of it in 220 seconds" >&2; exit 1; }
  sleep 0.2
done
grep 'FIRSTTEST' "$LOG" | sed 's/^.*FIRSTTEST/ /'
if grep -q 'FIRSTTEST FAIL\|^BOX\|[.]lua:[0-9]*: ' "$LOG"; then
  grep '^BOX\|[.]lua:[0-9]*: ' "$LOG" | head -5 || true
  echo "[first-shot] Error: see above" >&2
  exit 1
fi
[ "$(grep -c 'FIRSTTEST ok' "$LOG")" -eq 3 ] || { echo "[first-shot] Error: not all three cases were played" >&2; exit 1; }
