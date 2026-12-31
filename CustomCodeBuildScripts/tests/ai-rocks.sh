#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ai-rocks.sh
# Version: 1.2.0
# Changed: 2026-12-30 07:10:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md
#   Asks a hidden game as the AI copilot does: the rocks on the radar with tons, size and speed, one
#   that is caught, one that is broken, and requests that must be refused.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 300 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/ai-rocks.txt"
GAME="${RADAR_GAME:-$ROOT/build/pioneer}"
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

cat > "$USER_FOLDER/data/modules/RocksAITest.lua" <<'LUA'
local Commodities, Equipment, Event, Game = require 'Commodities', require 'Equipment', require 'Event', require 'Game'
local Rocks, Space, Timer = require 'Rocks', require 'Space', require 'Timer'
local function say(...) print('RADARTEST ' .. string.format(...)) end
local function place(name) for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == name then return b end end end
local function install(set, id, slot)
	local e = Equipment.Get(id):Instance()
	if e.SpecializeForShip then e:SpecializeForShip(set.config) end
	local handle = slot and set:GetSlotHandle(slot)
	if handle and handle.count then e:SetCount(handle.count) end
	if not set:Install(e, handle) then say('FAIL %s does not fit', id) end
end
-- The player presses the button, when there are rocks
local ui, pressed, ready = require 'pigui', false, false
local button = ui.button
ui.button = function(label, ...)
	local clicked = button(label, ...)
	if ready and not pressed and label == 'Let the AI fly' then pressed = true; say('ready'); return true end
	return clicked
end
local KINDS, n, shooting = { 'metal_ore', 'carbon_ore', 'precious_metals', 'metal_alloys', 'rubbish' }, 0, false
package.core['Player'].SpawnMiningContainer = function() n = n + 1; return Commodities[KINDS[(n - 1) % 5 + 1]] end

Event.Register('onGameStart', function()
	local P = Game.player
	P:SetShipType('coronatrix')
	local set = P:GetComponent('EquipSet')
	install(set, 'thruster.default_s1', 'thruster')
	install(set, 'misc.autopilot', 'computer_1')
	install(set, 'laser.miningcannon_5mw', 'laser_front_s2')
	install(set, 'misc.cargo_scoop')
	if #set:GetInstalledOfType('sensor.radar') == 0 then
		local radar = Equipment.Get('sensor.radar'):Instance()
		set:Install(radar, set:GetFreeSlotForEquip(radar))
	end
	P:UpdateEquipStats()
	P:SetFuelPercent(100)
	Timer:CallAt(Game.time + 1, function()
		Space.PutShipIntoOrbit(P, place('Adrastea'))
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		shooting = true
		P:AIShootGround(place('Adrastea'))
	end)
end)
Event.Register('onAICompleted', function(ship)
	if not shooting or not ship:IsPlayer() then return end
	local big = false
	for _, c in ipairs(Space.GetBodiesNear(ship, 2e4, 'CargoBody')) do big = big or c:GetTons() > 1 and c:GetTons() <= 16 and c.label == 'Metal ore' end
	if n < 5 or not big then ship:AIShootGround(place('Adrastea')); return end
	shooting = false
	for _, c in ipairs(Space.GetBodiesNear(ship, 2e4, 'CargoBody')) do say('%s', Rocks.onRadar(c)) end
	ready = true
end)
-- For the last part: no rock is there when the mining starts, but ore of another visit is remembered
local Mining, Sites = require 'modules.AIBridge.Mining', require 'modules.AIBridge.Sites'
local start = Mining.start
Mining.start = function(p)
	for _, c in ipairs(Space.GetBodies('CargoBody')) do if c:exists() and c:IsRock() then Space.TakeRock(c) end end
	Sites.add(p.target, 'metal_ore', 12)
	return start(p)
end
LUA

cd "$ROOT"
DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" -sa=0,0,0,0,16 HiddenWindow=1 ScrWidth=800 ScrHeight=600 DetailPlanets=0 DetailCities=0 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
trap 'kill -KILL "$game" 2>/dev/null || true' EXIT # also when a line of this script fails

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[ai-rocks] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function until_log - Wait for a line of the game. The runner's time limit ends it
until_log() { until grep -q "RADARTEST $1" "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; sleep 0.2; done; }

# Function ask - Send one request as the AI. Arguments: the method, and its arguments in JSON
ask() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port token
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info"); token=$(sed -n 's/.*"token": *"\([^"]*\)".*/\1/p' "$info")
  ANSWER=$(curl -s -m 20 -H 'Content-Type: application/json' -H "X-Pioneer-Token: $token" -H 'User-Agent:' \
    -d "{\"client\":\"test\",\"method\":\"$1\",\"params\":$2${GAME_ID:+,\"game\":\"$GAME_ID\"}}" "http://127.0.0.1:$port/rpc") || fail "$1: no answer"
  ANSWER=$(sed 's/"events":\[[^]]*\]//' <<< "$ANSWER") # The news of the game names ships too
  GAME_ID=$(sed -n 's/.*"game":"\([^"]*\)".*/\1/p' <<< "$ANSWER")
  echo "$1 $2: ${ANSWER:0:700}"
}

# Function has, has_not - The last answer has this text, or not
has() { grep -Eq "$1" <<< "$ANSWER" || fail "missing: $1"; }
has_not() { ! grep -Eq "$1" <<< "$ANSWER" || fail "too much: $1"; }

# Function until_done - Ask until the program has ended. Argument: how it must end
until_done() {
  for _ in $(seq 60); do
    ask status '{}' > "$HOME/last.txt"
    if grep -q '"busy":false' <<< "$ANSWER"; then break; fi
    sleep 1
  done
  has "\"state\":\"$1\""
  tail -n 1 "$HOME/last.txt"
}

GAME_ID=
until_log ready
sleep 1
grep RADARTEST "$LOG"
ask radar '{"kind":"cargo","limit":30}'
has '"tons":'; has '"size_m":'; has '"relative_speed_m_s":'; has '"goods":"metal_ore"'; has '"goods":"precious_metals"'
# The heaviest ore that fits the hold, with more than a ton
big=$(grep -o '{[^{}]*"goods":"metal_ore"[^{}]*}' <<< "$ANSWER" | while read -r rock; do
  echo "$(grep -o '"tons":[0-9]*' <<< "$rock" | cut -d: -f2) $(grep -o 'cargo:[0-9]*' <<< "$rock")"
done | sort -n | awk '$1 > 1 && $1 <= 16 { r = $2 } END { print r }')
[ -n "$big" ] || fail "no ore of more than a ton"
tons=$(grep -o '{[^{}]*"goods":"metal_ore"[^{}]*}' <<< "$ANSWER" | grep "\"$big\"" | grep -o '"tons":[0-9]*' | cut -d: -f2)
ask fly '{"action":"catch","target":"cargo:999"}';                                has 'no loose cargo'
ask fly '{"action":"mine","target":"body:1","keep":"gold"}';                      has '"ok":false'
ask fly "{\"action\":\"break\",\"target\":\"$big\"}";                            has '"started"'
until_done reached
# The parts that the AI is told have the tons of the rock together
parts=$(grep -o 'broken into [0-9]*: [0-9t, ]*' <<< "$ANSWER" | head -n 1 | sed 's/.*: //' | grep -o '[0-9]*' | awk '{ s += $1 } END { print s + 0 }')
[ "$parts" = "$tons" ] || fail "a rock of $tons t broke into parts of $parts t"
ask radar '{"kind":"cargo","name":"ore","limit":30}'
small=$(grep -o 'cargo:[0-9]*' <<< "$ANSWER" | head -n 1)
ask fly "{\"action\":\"catch\",\"target\":\"$small\"}";                          has '"started"'
until_done reached
ask fly "{\"action\":\"catch\",\"target\":\"$small\"}";                          has 'no loose cargo'
# A stop of the mining brakes, and the status shows the speed also without a program
ask radar '{"kind":"cargo","limit":30}'
other=$(grep -o 'cargo:[0-9]*' <<< "$ANSWER" | tail -n 1)
ask fly "{\"action\":\"catch\",\"target\":\"$other\"}";                          has '"started"'
sleep 3
ask fly '{"action":"stop"}';                                                      has 'the ship brakes'
sleep 12
ask status '{}';                                                                  has '"speed_m_s":[01](\.[0-9])?[,}]'
# The mining collects the ore of another visit first. The ship waits for the rocks without the autopilot, and the program goes on (cs61)
ask nearby '{}'
moon=$(grep -o '{[^{}]*"name":"Adrastea"[^{}]*}' <<< "$ANSWER" | grep -o 'body:[0-9]*' | head -n 1)
[ -n "$moon" ] || fail "no Adrastea near the ship"
ask fly "{\"action\":\"mine\",\"target\":\"$moon\",\"keep\":\"precious metals\",\"tons\":3,\"clean\":false}"; has '"started"'
until_done reached
has '"shots":0'; has '"metal ore":[0-9]|"Metal ore":[0-9]'

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "the game reported an error"; fi
echo "The AI sees the rocks, and breaks and catches the ones it chooses."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs52.
# 2026-12-30 - 1.1.0: The parts of a broken rock have its tons, and a stop brakes (B-250).
# 2026-12-30 - 1.2.0: The mining collects the ore of another visit first (cs61).
#-------------------------------------------------------------------------------------/
