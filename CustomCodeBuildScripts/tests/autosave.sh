#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/autosave.sh
# Version: 1.0.0
# Changed: 2026-12-29 06:31:02 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs27 -- CustomCodeDoc/change-sets/cs27-autosave.md
#   Starts the game twice in a hidden window, tells its scripts that the ship has docked, takes
#   off and quits. The saves on the way come every second here, and not every five minutes.
#   With settings from before cs27, which say nothing about autosave, it must save at the
#   docking, on the way and at the end, but not on time while it is docked. The save at the end
#   must hold the memory of the AI captain (cs19). With autosave
#   switched off, it must save nothing, and the setting must stay off.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 90 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/autosave.txt"
USER_FOLDER="$HOME/Library/Application Support/Pioneer"
SAVES="$USER_FOLDER/savefiles"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
MODULES="$USER_FOLDER/data/modules"
mkdir -p "$MODULES"
cat > "$MODULES/AutosaveTest.lua" <<'LUA'
local Event, Game, Timer = require 'Event', require 'Game', require 'Timer'
Event.Register('onGameStart', function()
	require('modules.AutoSave.TimedSave').every_s = 1
	Timer:CallAt(Game.time + 1, function()
		require('modules.AIBridge.Memory').write({ note = 'AUTOSAVETEST the memory of the AI captain' })
		Event.Queue('onPlayerDocked', Game.player, Game.player:GetDockedWith())
	end)
	Timer:CallAt(Game.time + 3, function()
		for _, f in ipairs(Game.ListSaves()) do print('AUTOSAVETEST docked: ' .. f.name) end
		print('AUTOSAVETEST takes off: ' .. tostring(Game.player:Undock()))
	end)
	Timer:CallAt(Game.time + 13, function() print('AUTOSAVETEST ready, ' .. Game.player.flightState .. ', Continue takes ' .. tostring(require('modules.LogBook.Saves').newest())) end)
end)
LUA

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[autosave] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function fly - Start the game, wait until the test script is done, and quit it normally
fly() {
  "$ROOT/build/pioneer" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  # The runner's time limit ends this loop when the game never gets there.
  until grep -q 'AUTOSAVETEST ready' "$LOG"; do
    # An error opens a message and waits for a click.
    if grep -E "$ERRORS" "$LOG"; then fail "the game reported an error"; fi
    kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
    sleep 0.2
  done
  # SDL turns this signal into a normal request to quit.
  kill -TERM "$game"
  status=0
  wait "$game" || status=$?
  [ "$status" -eq 0 ] || fail "the game ended with exit status $status"
  if grep -E "$ERRORS" "$LOG"; then fail "the game reported an error"; fi
}

cd "$ROOT"

# Nobody has chosen.
echo 'ScrWidth=1280' > "$USER_FOLDER/config.ini"
fly
[ -s "$SAVES/_autosave1" ] || fail "nobody chose a setting, but the game did not save at the docking"
[ -s "$SAVES/_exit" ] || fail "nobody chose a setting, but the game did not save at the end"
gunzip -c < "$SAVES/_exit" > "$HOME/exit-save"
grep -aq 'AUTOSAVETEST the memory of the AI captain' "$HOME/exit-save" || fail "the save at the end has no memory of the AI captain"
if grep 'AUTOSAVETEST docked: _timed' "$LOG"; then fail "the game saved on time while it was docked"; fi
grep -q 'AUTOSAVETEST ready, FLYING' "$LOG" || fail "the ship did not take off, so this tested nothing"
grep -q 'Continue takes _timed' "$LOG" || fail "Continue would not load the newest save, one on the way"
for i in 1 2 3 4 5 6; do [ -s "$SAVES/_timed$i" ] || fail "the game did not save on the way: _timed$i is missing"; done
[ ! -e "$SAVES/_autosave2" ] || fail "a save on the way took the place of one from docking"
grep -q '^EnableAutosave=1' "$USER_FOLDER/config.ini" || fail "the setting is not in config.ini"

# The player has switched it off.
rm "$SAVES"/_*
sed -i '' 's/^EnableAutosave=1/EnableAutosave=0/' "$USER_FOLDER/config.ini"
fly
[ -z "$(ls -A "$SAVES")" ] || fail "autosave was off, but the game saved: $(ls -A "$SAVES")"
grep -q '^EnableAutosave=0' "$USER_FOLDER/config.ini" || fail "the game switched autosave on again"

echo "The game saves by itself when nobody chose, and not when autosave is off."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs27.
#-------------------------------------------------------------------------------------/
