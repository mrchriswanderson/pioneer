#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ai-radar.sh
# Version: 1.0.0
# Changed: 2026-12-29 12:44:24 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs37 -- CustomCodeDoc/change-sets/cs37-ai-sees-radar.md
#   Puts ships 50, 5000 and 900000 km away from the player, in a hidden window, and asks for them as
#   the AI copilot does, over the game's local web server. Then it takes the radar out and asks again.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/ai-radar.txt"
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

cat > "$USER_FOLDER/data/modules/RadarTest.lua" <<'LUA'
local Equipment, Event, Game, Space, Timer = require 'Equipment', require 'Event', require 'Game', require 'Space', require 'Timer'
local ui = require 'pigui'
local function say(...) print('RADARTEST ' .. string.format(...)) end

Event.Register('onGameStart', function()
	local P = Game.player
	local set = P:GetComponent('EquipSet')
	if #set:GetInstalledOfType('sensor.radar') == 0 then
		local radar = Equipment.Get('sensor.radar'):Instance()
		local slot = set:GetFreeSlotForEquip(radar)
		if not slot or not set:Install(radar, slot) then say('FAIL the radar does not fit') end
		P:UpdateEquipStats()
	end
	Timer:CallAt(Game.time + 1, function()
		for name, away in pairs { ['T-NEAR'] = 50, ['T-MID'] = 5000, ['T-FAR'] = 900000 } do
			Space.SpawnShipNear('coronatrix', P, away, away):SetLabel(name)
		end
		P:SetCombatTarget(Space.GetBodiesNear(P, 1e5, 'Ship')[1])
		Timer:CallAt(Game.time + 1, function()
			local drawn = 0
			for _, t in pairs(ui.getTargetsNearby(1e9)) do if t.distance < 1e9 and t.body:IsShip() then drawn = drawn + 1 end end
			say('the screen shows %d ships', drawn)
			say('ready')
		end)
		Timer:CallAt(Game.time + 25, function()
			for _, radar in ipairs(set:GetInstalledOfType('sensor.radar')) do set:Remove(radar) end
			P:UpdateEquipStats()
			say('no radar')
		end)
	end)
end)
LUA

cd "$ROOT"
DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" -sa=0,0,0,0,16 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[ai-radar] Error: $*" >&2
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

GAME_ID=
until_log ready
grep RADARTEST "$LOG"
! grep -q 'RADARTEST FAIL' "$LOG" || fail "the radar does not fit"
drawn=$(sed -n 's/.*RADARTEST the screen shows \([0-9]*\) ships.*/\1/p' "$LOG")
ask status '{"all":true}';                 has '"ships_near":\[\{'; has '"on_the_screen":\{'
ask radar '{"kind":"ship"}';               has "\"found\":$drawn[,}]"
ask radar '{"distance_km":5000,"limit":1}'; has 'T-MID'; has '"bearing_deg"'; has_not 'hull_percent'
mid=$(grep -o 'ship:[0-9]*' <<< "$ANSWER" | head -n 1)
ask radar '{"name":"t-far"}';              has 'T-FAR'; has '"found":1[,}]'
ask radar "{\"target\":\"$mid\"}";         has 'T-MID'
ask scan "{\"target\":\"$mid\"}";          has 'too far away to scan'
ask radar '{"name":"t-near"}';             has 'T-NEAR'
until_log 'no radar'
ask radar '{"name":"t-"}';                 has 'T-NEAR'; has_not 'T-MID|T-FAR'; has 'no radar on board'

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "the game reported an error"; fi
echo "The AI sees the ships that the radar screen shows."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs37.
#-------------------------------------------------------------------------------------/
