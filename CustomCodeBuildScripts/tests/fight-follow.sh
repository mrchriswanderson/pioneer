#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/fight-follow.sh
# Version: 1.0.0
# Changed: 2027-01-01 06:40:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs25 -- CustomCodeDoc/change-sets/cs25-fight-dodging.md, issue 492 (B-434)
#   How the autopilot holds its distance in a fight, in a hidden window, with a Sinonatrix against a Pumpkinseed:
#     flown past  the target flies off and brakes harder than the ship can. The ship follows it, and never thrusts backward
#     too fast    the two come together too fast. The ship brakes
#   FOLLOW_ROOT names another copy of the game to test. Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 240 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

GAME_ROOT="${FOLLOW_ROOT:-$ROOT}"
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

cat > "$MODULES/FightFollowTest.lua" <<'LUA'
local Event = require 'Event'
local Game = require 'Game'
local Space = require 'Space'
local Timer = require 'Timer'
local Practice = require 'modules.AIBridge.Practice'

local function say(...) print('FOLLOWTEST ' .. string.format(...)) end

-- away: m/s at which the target flies off at the start, negative when it comes nearer. Twice each, because a pilot has some luck in what it does
local CASES = {
	{ name = 'flown past', away = 490 }, { name = 'flown past', away = 490 },
	{ name = 'too fast', away = -600 }, { name = 'too fast', away = -600 },
}
local START = 3000 -- m between the two
local LONG = 20 -- seconds

Event.Register('onGameStart', function()
	local P, n, stage, ship, since, before, back, looked, last = Game.player, 0, 'start', nil, 0, 0, 0, 0, 0
	local function fail() say('FAIL the ship is lost') say('done') stage = 'end' end
	Event.Register('onPlayerShipLost', fail)
	Timer:CallEvery(0.05, function()
		local now = Game.time
		if stage == 'end' then return true end
		if stage == 'start' then
			for _, b in ipairs(Space.GetBodies('Planet')) do if b.label == 'Jupiter' then Space.PutShipIntoOrbit(P, b) end end
			P:SetShipType('sinonatrix'); P:UpdateEquipStats()
			Practice.install(P, Practice.PLAYER)
			P:SetInvulnerable(true)
			stage, since = 'next', now
		elseif stage == 'next' and now - since > 2 then
			n = n + 1
			local case = CASES[n]
			if not case then say('done') stage = 'end' return true end
			P:CancelAI(); P:SetFuelPercent(100); P:SetHullPercent(100)
			ship = Space.SpawnShipNear('pumpkinseed', P, START / 1000, START / 1000)
			ship:SetInvulnerable(true)
			stage, since = 'turn', now
			P:SetFlightControlState('CONTROL_AUTOPILOT')
			P:AIKill(ship)
		elseif stage == 'turn' then
			-- both keep their places until the nose is on the target
			ship:SetVelocity(P:GetVelocity())
			if now - since > 8 then
				local dir = ship:GetPositionRelTo(P):normalized()
				ship:SetVelocity(P:GetVelocity() + dir * CASES[n].away)
				ship:AIFlyTo(P) -- as a toll taker does: it brakes and comes back
				stage, since, last, back, looked = 'watch', now, now, 0, 0
				before = P:DistanceTo(ship)
			end
		elseif stage == 'watch' then
			local case, d = CASES[n], P:DistanceTo(ship)
			local step = now - last
			last = now
			if case.away > 0 then
				if d > 1500 and d > before then
					looked = looked + step
					if P:GetThrusterState().z > 0.5 then back = back + step end
				end
			else
				looked = looked + step
				if d < before and P:GetThrusterState().z > 0.5 then back = back + step end
			end
			before = d
			if now - since > LONG or (case.away < 0 and now - since > 5) then
				local good = looked > 1 and (case.away > 0 and back < 0.5 or case.away < 0 and back > 0.5)
				say('%s %s: in %.1f s %s, the ship thrust backward for %.1f s. At the end %.1f km apart', good and 'ok' or 'FAIL', case.name, looked,
					case.away > 0 and 'in which the target flew off' or 'with a target that comes too fast', back, d / 1000)
				ship:Explode()
				stage, since = 'next', now
			end
		end
	end)
end)
LUA

LOG="$HOME/fight-follow.txt"
cd "$GAME_ROOT"
DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME_ROOT/build/pioneer" -sa=0,0,0,0,16 EnableAIBridge=0 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
trap 'kill -KILL "$game" 2>/dev/null || true' EXIT
start=$SECONDS
until grep -q 'FOLLOWTEST done' "$LOG"; do
  kill -0 "$game" 2>/dev/null || { tail -n 20 "$LOG"; echo "[fight-follow] Error: the game stopped by itself" >&2; exit 1; }
  [ $((SECONDS - start)) -lt 220 ] || { tail -n 20 "$LOG"; echo "[fight-follow] Error: nothing came of it in 220 seconds" >&2; exit 1; }
  sleep 0.2
done
grep 'FOLLOWTEST' "$LOG" | sed 's/^.*FOLLOWTEST/ /'
if grep -q 'FOLLOWTEST FAIL\|^BOX\|[.]lua:[0-9]*: ' "$LOG"; then
  grep '^BOX\|[.]lua:[0-9]*: ' "$LOG" | head -5 || true
  echo "[fight-follow] Error: see above" >&2
  exit 1
fi
[ "$(grep -c 'FOLLOWTEST ok' "$LOG")" -eq 4 ] || { echo "[fight-follow] Error: not all four cases were played" >&2; exit 1; }
