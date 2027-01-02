#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/police-after-fight.sh
# Version: 1.0.0
# Changed: 2027-01-01 08:10:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs18 -- CustomCodeDoc/change-sets/cs18-alliances.md, issue 495 (B-436)
#   Whom a police patrol attacks, in a hidden window:
#     two pirates    the police chase them, and both are destroyed. Then the player has the order to attack a ship that is
#                    1,000 km away. The police leave the player alone for 40 seconds
#     a peaceful one the player shoots at it. The police attack the player
#   POLICE_ROOT names another copy of the game to test. Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 900 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

GAME_ROOT="${POLICE_ROOT:-$ROOT}"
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

cat > "$MODULES/PoliceTest.lua" <<'LUA'
local Event = require 'Event'
local Game = require 'Game'
local Space = require 'Space'
local Timer = require 'Timer'
local Practice = require 'modules.AIBridge.Practice'

local function say(...) print('POLICETEST ' .. string.format(...)) end

-- The patrol's own functions and variables. Only the script itself knows them
local arrive, vars
local function find()
	local _, queue = debug.getupvalue(Event.Register, 1)
	for i = 1, 5 do
		local _, v = debug.getupvalue(Event.Register, i)
		if type(v) == 'table' and rawget(v, 'callbacks') then queue = v end
	end
	queue = rawget(Event, 'callbacks') and Event or queue
	for name, list in pairs(queue.callbacks) do
		for _, cb in ipairs(list) do
			if tostring(cb.module):match 'PolicePatrol' then
				if name == 'onEnterSystem' then arrive = cb.func end
				if name == 'onLeaveSystem' then vars = cb.func end
			end
		end
	end
end
local function var(name)
	for i = 1, 20 do
		local n, v = debug.getupvalue(vars, i)
		if n == name then return v end
	end
end

Event.Register('onGameStart', function()
	local P, stage, since, calls, pirates, other = Game.player, 'start', 0, 0, {}
	-- who shot first, and whom did the player hit
	local first, hitPolice = nil, 0
	Event.Register('onShipFiring', function(s) if not first and stage ~= 'start' then first = s == P and 'the player' or 'a pirate'; say('first shot: %s. The police had %s', first, var('target') and 'a target' or 'no target') end end)
	Event.Register('onShipHit', function(s, by) if by == P and s.shipId == Game.system.faction.policeShip then hitPolice = hitPolice + 1 end end)
	local function enemy(far)
		local s = Space.SpawnShipNear('pumpkinseed', P, far, far)
		return s
	end
	Timer:CallEvery(0.5, function()
		local now = Game.time
		if stage == 'start' then
			for _, b in ipairs(Space.GetBodies('Planet')) do if b.label == 'Jupiter' then Space.PutShipIntoOrbit(P, b) end end
			P:SetShipType('sinonatrix'); P:UpdateEquipStats()
			Practice.install(P, Practice.PLAYER)
			P:SetInvulnerable(true)
			find()
			if not arrive or not vars then say('FAIL the script of the patrol was not found') say('done') return true end
			stage, since = 'patrol', now - 20
		elseif stage == 'patrol' then
			if #var('patrol') > 0 then
				if now - since > 30 then
					say('%d ships of the police, %s', #var('patrol'), var('patrol')[1].shipId)
					for i = 1, 2 do pirates[i] = enemy(3); pirates[i]:SetInvulnerable(true); pirates[i]:AIKill(P) end
					stage, since = 'shots', now
				end
			elseif now - since > 20 then -- the patrol comes by chance
				calls = calls + 1
				if calls > 40 then say('FAIL no patrol came') say('done') return true end
				arrive(P); since = now
			end
		elseif stage == 'shots' then
			-- the police find the pirates by their order to fight. Until then the player doesn't shoot, because who shoots first breaks the law
			local target = var('target')
			if target == P then say('FAIL two pirates: the police attack the player, who did nothing') say('done') return true end
			if target and (target == pirates[1] or target == pirates[2]) then
				-- now the player has the order to attack too. That enemy is so far away that nobody can shoot yet
				other = enemy(1000); other:SetInvulnerable(true)
				P:SetFlightControlState('CONTROL_AUTOPILOT')
				P:AIKill(other)
				for _, p in ipairs(pirates) do p:SetInvulnerable(false); p:Explode() end
				say('the police chased a pirate. Both pirates are destroyed, and the player has the order to attack a ship 1,000 km away')
				stage, since = 'fight', now
			elseif now - since > 60 then say('FAIL the police did not chase a pirate') say('done') return true end
		elseif stage == 'fight' then
			if var('target') == P then
				say('FAIL after two pirates: the police attack the player after %.0f s. The player has hit them %d times. First shot: %s', now - since, hitPolice, first or 'nobody')
				say('done') return true
			elseif now - since > 40 then
				if P:GetCurrentAICommand() ~= 'CMD_KILL' then say('FAIL the player does not fight any more, so this says nothing') else
					say('ok after two pirates: the police left the player alone for 40 s, with the order to attack') end
				P:CancelAI(); other:SetInvulnerable(false); other:Explode()
				stage, since = 'quiet', now
			end
		elseif stage == 'quiet' and now - since > 20 and not var('target') and not var('piracy') then
			other = enemy(2); other:SetInvulnerable(true)
			P:AIKill(other)
			stage, since = 'crime', now
		elseif stage == 'crime' then
			if var('target') == P then say('ok against a peaceful ship: the police attack the player after %.0f s', now - since) say('done') return true end
			if now - since > 60 then say('FAIL against a peaceful ship: the police do nothing') say('done') return true end
		elseif stage == 'quiet' and now - since > 120 then say('FAIL the police do not calm down') say('done') return true end
	end)
end)
LUA

LOG="$HOME/police-after-fight.txt"
cd "$GAME_ROOT"
DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME_ROOT/build/pioneer" -sa=0,0,0,0,16 EnableAIBridge=0 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
trap 'kill -KILL "$game" 2>/dev/null || true' EXIT
start=$SECONDS
until grep -q 'POLICETEST done' "$LOG"; do
  kill -0 "$game" 2>/dev/null || { tail -n 20 "$LOG"; echo "[police-after-fight] Error: the game stopped by itself" >&2; exit 1; }
  [ $((SECONDS - start)) -lt 880 ] || { tail -n 20 "$LOG"; echo "[police-after-fight] Error: nothing came of it in 880 seconds" >&2; exit 1; }
  sleep 0.2
done
grep 'POLICETEST' "$LOG" | sed 's/^.*POLICETEST/ /'
if grep -q 'POLICETEST FAIL\|^BOX\|[.]lua:[0-9]*: ' "$LOG"; then
  grep '^BOX\|[.]lua:[0-9]*: ' "$LOG" | head -5 || true
  echo "[police-after-fight] Error: see above" >&2
  exit 1
fi
[ "$(grep -c 'POLICETEST ok' "$LOG")" -eq 2 ] || { echo "[police-after-fight] Error: not both cases were played" >&2; exit 1; }
