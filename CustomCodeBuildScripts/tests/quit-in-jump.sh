#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/quit-in-jump.sh
# Version: 1.0.0
# Changed: 2026-12-28 07:24:14 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs21 -- CustomCodeDoc/change-sets/cs21-game-log.md
#   Starts the game in a hidden window, jumps to another star and quits in the middle of the
#   jump. No star system is loaded then, and a script that expects one stops with an error (B-110).
#   While the game loads, before any flight, it also asks whether the ship is in hyperspace (B-109).
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 90 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/game.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"

# A game script of this test alone, in its own home folder.
mkdir -p "$MODULES"
cat > "$MODULES/QuitInJump.lua" <<'LUA'
local Event, Game, Timer = require 'Event', require 'Game', require 'Timer'
print('QUITTEST without a flight: ' .. tostring(Game.InHyperspace()))
Event.Register('onGameStart', function()
	Timer:CallAt(Game.time + 2, function()
		local star = Game.system:GetNearbySystems(10, function() return true end)[1]
		print('QUITTEST jump: ' .. Game.player:InitiateHyperjumpTo(star.path, 1, 1e6, {}))
	end)
end)
Event.Register('onLeaveSystem', function() print('QUITTEST left the system') end)
Event.Register('onGameEnd', function() print('QUITTEST quit, in hyperspace: ' .. tostring(Game.InHyperspace()) .. ', system: ' .. tostring(Game.system)) end)
LUA

cd "$ROOT"
"$ROOT/build/pioneer" -sa=0,0,0,0,16 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[quit-in-jump] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# The runner's time limit ends this loop when the game never gets there.
until grep -q 'QUITTEST left the system' "$LOG"; do
  kill -0 "$game" 2>/dev/null || fail "the game stopped before the jump"
  sleep 0.1
done
sleep 0.5

# SDL turns this signal into a normal request to quit.
kill -TERM "$game"
# An error opens a message and waits for a click, so look for it while the game closes.
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
while kill -0 "$game" 2>/dev/null; do
  if grep -E "$ERRORS" "$LOG"; then fail "the game reported an error"; fi
  sleep 0.1
done
status=0
wait "$game" || status=$?
grep -q 'QUITTEST without a flight: false' "$LOG" || fail "Game.InHyperspace() did not answer false without a flight"
if grep -E "$ERRORS" "$LOG"; then fail "the game reported an error"; fi
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
grep -q 'QUITTEST quit, in hyperspace: true, system: nil' "$LOG" || fail "the game did not quit during the jump, so this tested nothing"
grep -q 'Pi shutting down' "$LOG" || fail "the game did not shut down normally"

echo "The game quit in the middle of a jump without an error."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-28 - 1.0.0: First version, for B-109 and B-110.
#-------------------------------------------------------------------------------------/
