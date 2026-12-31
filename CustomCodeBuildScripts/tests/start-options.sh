#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/start-options.sh
# Version: 1.0.0
# Changed: 2026-12-31 10:15:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs84 -- CustomCodeDoc/change-sets/cs84-start-options.md
#   Starts the game in a hidden window with the options LoadSave and ContinueGame. The right saved game must open, and
#   only once: not again after the game has ended, and not at the next start. With a name that does not exist, a name that
#   is not one, a broken or an empty file, or no saved game at all, the main menu must stay and say why.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 180 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

FIRST="$HOME"
FOLDER="Library/Application Support/Pioneer"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code'
mkdir -p "$FIRST/$FOLDER/data/modules"
cat > "$FIRST/$FOLDER/data/modules/StartTest.lua" <<'LUA'
local Engine, Event, Game, Timer = require 'Engine', require 'Event', require 'Game', require 'Timer'
local Notification, ui = require 'pigui.libs.notification', require 'pigui'
local making = Engine.SettingsGetString('StartTest') == 'make'

local function say(...) print('STARTTEST ' .. string.format(...)) end

Event.Register('onGameStart', function()
	say('a game starts')
	if making then Timer:CallAt(Game.time + 1, function() Game.SaveGame('my trip') say('ready') end) end
end)

-- In a game that was loaded: write the settings, as the settings page does, and go back to the main menu
local frames, ended = 0, false
ui.registerModule('game', { id = 'start-test', draw = function()
	if making or ended then return end
	ended = true
	Engine.SaveSettings()
	Game.EndGame()
end })
ui.registerModule('mainMenu', { id = 'start-test', draw = function()
	frames = frames + 1
	if frames ~= 60 then return end
	for _, n in ipairs(Notification.queue) do say('message: %s | %s', n.title, tostring(n.body)) end
	say('ready')
end })
LUA

# Function fail - Say the reason, and stop all games that are open
fail() {
  echo "[start-options] Error: $*" >&2
  # shellcheck disable=SC2046 # one word for each game
  kill -KILL $(jobs -p) 2>/dev/null || true
  exit 1
}

# Function run - Start a game, wait until the test script is done, and quit it. Arguments: the home folder, and the game's options
run() {
  local home=$1 log="$1/game.txt" game status=0
  shift
  HOME="$home" "${PIONEER:-$ROOT/build/pioneer}" "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$log" 2>&1 &
  game=$!
  # The runner's time limit ends this loop when the game never gets there
  until grep -q 'STARTTEST ready' "$log"; do
    if ! kill -0 "$game" 2>/dev/null || grep -Eq "$ERRORS" "$log"; then
      tail -n 30 "$log"
      kill -KILL "$game" 2>/dev/null || true
      echo "[start-options] Error: $*: the game stopped, or reported an error" >&2
      return 1
    fi
    sleep 0.2
  done
  kill -TERM "$game"
  wait "$game" || status=$?
  [ "$status" -eq 0 ] || { echo "[start-options] Error: $*: the game ended with exit status $status" >&2; return 1; }
  if grep -E "$ERRORS" "$log"; then echo "[start-options] Error: $*: the game reported an error" >&2; return 1; fi
}

cd "$ROOT"

# Two saved games: "my trip", and "_exit", which the game saves at the end. The button Continue takes the second
run "$FIRST" -sa=0,0,0,0,18 StartTest=make || fail "no saved games"
SAVES="$FIRST/$FOLDER/savefiles"
[ -s "$SAVES/my trip" ] && [ -s "$SAVES/_exit" ] || fail "a saved game is missing"
echo 'this is not a saved game' > "$SAVES/broken"
: > "$SAVES/empty"
rm -f "$FIRST/$FOLDER/config.ini"

# Each case has a home folder of its own, so they run at the same time
CASES='load continue missing outside broken empty none'
games=()
for case in $CASES; do
  mkdir -p "$FIRST/$case/$FOLDER"
  cp -R "$FIRST/$FOLDER/data" "$SAVES" "$FIRST/$case/$FOLDER/"
  option="LoadSave=$case"
  case $case in
    load)     option='LoadSave=my trip' ;;
    continue) option='ContinueGame=1' ;;
    outside)  option='LoadSave=..' ;;
    none)     option='ContinueGame=1'; rm "$FIRST/$case/$FOLDER/savefiles/"* ;;
  esac
  run "$FIRST/$case" -g "$option" &
  games+=($!)
done
for game in "${games[@]}"; do wait "$game" || fail "a case failed, see above"; done

# Function expect - Compare the lines of one case with what they should be. Arguments: the case, the file that must be loaded, how many games start, and the message
expect() {
  local log="$FIRST/$1/game.txt" loads starts
  echo "$1:"; grep -E "STARTTEST|^SaveGameManager::LoadGame|^Start option" "$log" | sed 's/^/  /'
  loads=$(sed -n "s/^SaveGameManager::LoadGame('\(.*\)')$/\1/p" "$log")
  starts=$(grep -c 'STARTTEST a game starts' "$log" || true)
  [ "$loads" = "$2" ] || fail "$1: loaded '$loads' and not '$2'"
  [ "$starts" -eq "$3" ] || fail "$1: $starts games started and not $3"
  if [ -n "$4" ]; then
    grep 'STARTTEST message: ' "$log" | grep -q "$4" || fail "$1: the menu does not say '$4'"
  elif grep 'STARTTEST message: ' "$log"; then
    fail "$1: a message, but nothing was wrong"
  fi
}
expect load 'my trip' 1 ''
expect continue _exit 1 ''
expect missing '' 0 'could not be found'
expect outside '' 0 'could not be found'
expect broken broken 0 'contains errors'
expect empty empty 0 'contains errors'
expect none '' 0 'no saved game to continue'
for case in load continue; do
  config="$FIRST/$case/$FOLDER/config.ini"
  grep -q '^EnableAutosave=' "$config" || fail "$case: the settings were not written, so this tested nothing"
  if grep -E '^(LoadSave|ContinueGame)=.' "$config"; then fail "$case: the option stays in the settings, so the next start would load again"; fi
done
echo "Both options open the right saved game, once. When there is none, the main menu stays and says why."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs84.
#-------------------------------------------------------------------------------------/
