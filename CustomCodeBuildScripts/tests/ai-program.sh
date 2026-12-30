#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ai-program.sh
# Version: 1.0.0
# Changed: 2026-12-29 07:05:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Works with the ship computer as an AI does, over the local interface, while a practice fight
#   runs in a hidden window: a program with a mistake changes nothing, a good one takes over in
#   the middle of the fight, and the log tells what both of them did.
#   The words of a program and the AI's manual have tests in src/test/TestProgramRoom.cpp.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/game.txt"
USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULE="$USER_FOLDER/data/modules/FlyShipComputer"

# A game script of this test alone, in its own home folder. It does what the player does with the mouse.
mkdir -p "$MODULE"
cp "$ROOT/CustomCodeBuildScripts/measure/FlyShipComputer.lua" "$MODULE/"
echo "return { fights = { 'strong' }, computer = true, limit_s = 100 }" > "$MODULE/Plan.lua"

cd "$ROOT"
"$ROOT/build/pioneer" -game HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[ai-program] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: |\[FLY\] ERROR|the program stopped'

# Function until_log - Wait for a line of the game. The runner's time limit ends it
until_log() {
  until grep -Eq "$1" "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
    if grep -E "$ERRORS" "$LOG"; then fail "the game reported an error"; fi
    if grep -q '\[FLY\] END' "$LOG"; then fail "the fight ended before: $1"; fi
    sleep 0.2
  done
}

# Function ask - Send one request as the AI. Arguments: the method, and its arguments in JSON
ask() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port token
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info"); token=$(sed -n 's/.*"token": *"\([^"]*\)".*/\1/p' "$info")
  ANSWER=$(curl -s -m 20 -H 'Content-Type: application/json' -H "X-Pioneer-Token: $token" -H 'User-Agent:' \
    -d "{\"client\":\"test\",\"method\":\"$1\",\"params\":$2${GAME_ID:+,\"game\":\"$GAME_ID\"}}" "http://127.0.0.1:$port/rpc") || fail "$1: no answer"
  GAME_ID=$(sed -n 's/.*"game":"\([^"]*\)".*/\1/p' <<< "$ANSWER")
  ANSWER=$(sed 's/"events":\[[^]]*\]//' <<< "$ANSWER") # The news of the game tells about the fight too
  echo "$1 $2: ${ANSWER:0:1500}"
}

# Function has, has_not - The last answer has this text, or not
has() { grep -Eq "$1" <<< "$ANSWER" || fail "missing: $1"; }
has_not() { ! grep -Eq "$1" <<< "$ANSWER" || fail "too much: $1"; }

# It attacks once, with a reason of its own
GOOD="function look() for _, t in ipairs(tracks) do if t.hostile and not memory.done then memory.done = true order.attack(t.id, 'the test says so') end end end"

GAME_ID=
until_log '\[FLY\] BEGIN'
ask status '{"all":true}';                                   has '"ship_computer":\{[^}]*"flies_the_ship":true'; has '"program":"Careful fighter"'
ask computer '{"action":"show","with_text":true}';           has '"memory_bytes":4096'; has 'local function nearest'
ask computer '{"action":"check","text":"function look( order.hold() end"}';           has '"passed":false'; has 'line 1'
ask computer '{"action":"check","text":"function look() while true do end end"}';     has '"passed":false'; has 'too many steps'
ask computer '{"action":"check","text":"function look()\nlocal x = ship.shields + 1 end"}'; has '"passed":false'; has "of unknown strength.*'shields'.*line 2|'shields'.*line 2.*of unknown strength"
ask computer "{\"action\":\"check\",\"text\":\"$GOOD\"}";    has '"passed":true'; has 'attack ship:1: the test says so'; has '"reacts_within_s":1[.]'
ask computer '{"action":"load","name":"Bad","about":"Bad","text":"look = 5"}';        has '"loaded":false'; has 'the old program flies on'
ask computer "{\"action\":\"load\",\"text\":\"$GOOD\"}";     has "needs a 'name'"
ask fight '{"action":"escape"}';                             has 'the ship computer flies'

until_log '\[ShipComputer\] .* attack PIRATE 1 \(the nearest attacker\)'
ask computer "{\"action\":\"load\",\"name\":\"Test pilot\",\"about\":\"It attacks once.\",\"text\":\"$GOOD\"}"; has '"loaded":true'; has '"flies_in_s":0[.]'
until_log '\[ShipComputer\] .* new program \(Test pilot\)'
until_log '\[ShipComputer\] .* attack PIRATE 1 \(the test says so\)'
ask computer '{"action":"log"}';                             has 'the nearest attacker.*new program.*the test says so'; has '"programs":\["Careful fighter","Test pilot"\]'
ask computer '{"action":"show"}';                            has '"name":"Test pilot"'
ask computer '{"action":"careful_fighter"}';                 has '"loaded":true'

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E "$ERRORS" "$LOG"; then fail "the game reported an error"; fi

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version (cs43).
#-------------------------------------------------------------------------------------/
