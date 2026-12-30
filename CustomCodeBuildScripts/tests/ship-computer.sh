#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ship-computer.sh
# Version: 1.0.1
# Changed: 2026-12-29 07:50:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Opens combat practice in a hidden window, switches the ship computer on and starts the fight
#   with one strong pirate. The program has to attack by itself, and not later than its parts
#   allow. It does not wait for the end of the fight, which is partly chance.
#   The room of the programs has tests of its own: src/test/TestProgramRoom.cpp.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 180 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

MOST_SECONDS=2.0 # radar 1.0, port 0.3, CPU 0.4, port 0.2, and a frame or two
LOG="$HOME/game.txt"
MODULE="$HOME/Library/Application Support/Pioneer/data/modules/FlyShipComputer"

# A game script of this test alone, in its own home folder. It does what the player does with the mouse.
mkdir -p "$MODULE"
cp "$ROOT/CustomCodeBuildScripts/measure/FlyShipComputer.lua" "$MODULE/"
echo "return { fights = { 'strong' }, computer = true, limit_s = 140 }" > "$MODULE/Plan.lua"

cd "$ROOT"
"$ROOT/build/pioneer" -game HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[ship-computer] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# An error opens a message and waits for a click, so look for it while the game runs. The runner's time limit ends this loop.
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: |\[FLY\] ERROR|the program stopped'
until grep -q '\[ShipComputer\] .* attack ' "$LOG"; do
  kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
  if grep -E "$ERRORS" "$LOG"; then fail "the game reported an error"; fi
  if grep -q '\[FLY\] END' "$LOG"; then fail "the fight ended, and the program never attacked"; fi
  sleep 0.5
done
decision=$(grep -m 1 '\[ShipComputer\] .* attack ' "$LOG")
late=$(sed -n 's/.*, \([0-9.]*\) s after the first hit.*/\1/p' <<< "$decision")
[ -n "$late" ] || fail "the log does not say how long after the first hit the program attacked: $decision"
awk -v late="$late" -v most="$MOST_SECONDS" 'BEGIN { exit !(late > 0.4 && late <= most) }' ||
  fail "the attack came $late s after the first hit. The parts allow 0.4 to $MOST_SECONDS s"

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E "$ERRORS" "$LOG"; then fail "the game reported an error"; fi

echo "The program attacked $late s after the first hit."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version (cs28).
# 2026-12-29 - 1.0.1: The strong pirate, because the weak one can take over a minute to hit us.
#-------------------------------------------------------------------------------------/
