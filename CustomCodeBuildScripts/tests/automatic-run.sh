#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/automatic-run.sh
# Version: 1.0.0
# Changed: 2026-12-31 10:35:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs85 -- CustomCodeDoc/change-sets/cs85-automatic-runs.md
#   Starts the game in a hidden window with a saved game, and asks it over its local web server whether the AI may fly.
#   The AI may only when the box is on in config.ini. An option of the start with the name of the box must do nothing.
#   A game that is loaded by hand after that needs the button again. The game runs at once only with RunAfterLoad.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 150 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
CONFIG="$USER_FOLDER/config.ini"
LOG="$HOME/automatic-run.txt"
mkdir -p "$USER_FOLDER/data/modules"
cat > "$USER_FOLDER/data/modules/RunTest.lua" <<'LUA'
local Engine, Event, Game, Timer = require 'Engine', require 'Event', require 'Game', require 'Timer'
local ui = require 'pigui'
local making = Engine.SettingsGetString('RunTest') == 'make'
local starts, frames, loaded = 0, 0, false

local function say(...) print('RUNTEST ' .. string.format(...)) end

Event.Register('onGameStart', function()
	starts, frames = starts + 1, 0
	if making then Timer:CallAt(Game.time + 1, function() Game.SaveGame('my trip') say('ready 1') end) end
end)
ui.registerModule('game', { id = 'run-test', draw = function()
	if making then return end
	frames = frames + 1
	if frames == 60 then say('time %s', Game.GetTimeAcceleration()) say('ready %d', starts) end
	-- about 5 seconds later, when the shell script has asked about the first game
	if starts == 1 and frames == 400 and Engine.SettingsGetString('RunTestAgain') == '1' then Game.EndGame() end
end })
ui.registerModule('mainMenu', { id = 'run-test', draw = function()
	if starts == 1 and not loaded and not making then
		loaded = true
		Game.LoadGame('my trip')
	end
end })
LUA

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[automatic-run] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function open_game - Start the game. Arguments: its options
open_game() {
  echo "Options: $*"
  "${PIONEER:-$ROOT/build/pioneer}" "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=1 > "$LOG" 2>&1 &
  game=$!
}

# Function until_ready - Wait for the test script. Argument: for which game since the start
until_ready() {
  # The runner's time limit ends this loop when the game never gets there
  until grep -q "RUNTEST ready $1" "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
    if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code' "$LOG"; then fail "the game reported an error"; fi
    sleep 0.1
  done
}

# Function may_fly - Compare whether the AI may fly with what is expected
may_fly() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port token answer
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info"); token=$(sed -n 's/.*"token": *"\([^"]*\)".*/\1/p' "$info")
  answer=$(curl -s -m 20 -H 'Content-Type: application/json' -H "X-Pioneer-Token: $token" -H 'User-Agent:' \
    -d '{"client":"test","method":"hello","params":{}}' "http://127.0.0.1:$port/rpc") || fail "no answer"
  grep -q "\"ai_may_fly\":$1" <<< "$answer" || fail "ai_may_fly is not $1: ${answer:0:400}"
  echo "  the AI may fly: $1"
}

# Function close_game - Quit the game normally
close_game() {
  local status=0
  kill -TERM "$game"
  wait "$game" || status=$?
  [ "$status" -eq 0 ] || fail "the game ended with exit status $status"
  if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code' "$LOG"; then fail "the game reported an error"; fi
}

cd "$ROOT"
open_game -sa=0,0,0,0,18 RunTest=make
until_ready 1
close_game

# The box is off, and somebody tries to switch it on with an option
rm -f "$CONFIG"
open_game -g 'LoadSave=my trip' RunAfterLoad=1 AiMayFlyAtStart=1
until_ready 1
may_fly false
grep -q 'RUNTEST time 1x' "$LOG" || fail "the game does not run"
grep -q 'AiMayFlyAtStart is not an option' "$LOG" || fail "the game does not say that this is no option"
close_game

# The box is on. The game waits, as after every loading, and the next game is loaded by hand
echo 'AiMayFlyAtStart=1' > "$CONFIG"
open_game -g 'LoadSave=my trip' RunTestAgain=1
until_ready 1
may_fly true
grep -q 'RUNTEST time paused' "$LOG" || fail "the game does not wait for the player"
until_ready 2
may_fly false
close_game
echo "The AI flies at once only when the player allowed it in the settings, and only after an automatic start."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs85.
#-------------------------------------------------------------------------------------/
