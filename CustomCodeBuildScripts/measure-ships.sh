#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/measure-ships.sh
# Version: 1.3.0
# Changed: 2026-12-30 06:59:54 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   B-337 -- CustomCodeDoc/2026-12-30-ship-ratings.md
#   Test flights for ship designs, in one hidden copy of the game. The autopilot flies one ship
#   of each kind at the same time, full of fuel and cargo: a short trip to a station in orbit,
#   docking there, a landing at a port on the ground, a take-off from it, and leaving the
#   station. It writes one line of JSON for each flight: time, fuel, damage, and the degrees turned (with cs74). Run it for a new ship, and
#   before and after a change of thrusters, fuel or the autopilot. It also tells where a ship was when its hull was hit.
#
#   measure-ships.sh [--ships A,B] [--test A,B] [--empty] [--gap N] [--trace N] [--km N] [--rounds N] [--limit N]
#     --ships A,B    only these ships, such as coronatrix,ac33. All ships if left out
#     --test A,B     only these: trip (with its docking), land, takeoff, leave
#     --empty        without cargo. The tank stays full
#     --gap N        for trip and leave: N seconds between two ships, so that they don't ram each other at the station
#     --trace N      notes every N seconds where each ship is
#     --km N         where the trip begins, from 50 to 1000 km from the station (100)
#     --rounds N     how often each test is flown (1). The direction is new each time
#     --limit N      real seconds, after which the game is stopped (1200)
#
#   The lines go to the standard output, and what happens meanwhile to the error output.
#   It needs a built game (build-mac.sh). It changes nothing in the repository, and does not
#   touch your saved games. Only one test game may run on a computer at a time.
#-------------------------------------------------------------------------------------/

set -euo pipefail

usage() { sed -n '/^# Notes:/,/^#---/p' "${BASH_SOURCE[0]}" | sed -e '1d;$d' -e 's/^# \{0,3\}//'; }
wrong() { echo "[measure-ships] Error: $*. Nothing was run." >&2; exit 2; }

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SHIPS=
TESTS="'trip', 'land', 'takeoff', 'leave'"
KM=100
EMPTY=false
GAP=0
TRACE=nil
ROUNDS=1
LIMIT=1200
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --ships)   SHIPS=${2:-}; [[ "$SHIPS" =~ ^[a-z0-9_]+(,[a-z0-9_]+)*$ ]] || wrong "--ships needs names, such as coronatrix,ac33"; shift ;;
    --test)    [[ "${2:-}" =~ ^(trip|land|takeoff|leave)(,(trip|land|takeoff|leave))*$ ]] || wrong "--test needs trip, land, takeoff or leave, or some of them, such as land,leave"
               TESTS="'${2//,/', '}'"; shift ;;
    --empty)   EMPTY=true ;;
    --gap)     GAP=${2:-}; [[ "$GAP" =~ ^[0-9]{1,3}$ ]] || wrong "--gap needs a number of seconds"; shift ;;
    --trace)   TRACE=${2:-}; [[ "$TRACE" =~ ^[1-9][0-9]{0,3}$ ]] || wrong "--trace needs a number of seconds"; shift ;;
    --km)      KM=${2:-}; [[ "$KM" =~ ^[1-9][0-9]{1,3}$ ]] && [ "$KM" -ge 50 ] && [ "$KM" -le 1000 ] || wrong "--km needs a number from 50 to 1000"; shift ;;
    --rounds)  ROUNDS=${2:-}; [[ "$ROUNDS" =~ ^[1-9][0-9]?$ ]] || wrong "--rounds needs a number from 1 to 99"; shift ;;
    --limit)   LIMIT=${2:-}; [[ "$LIMIT" =~ ^[1-9][0-9]{1,4}$ ]] || wrong "--limit needs a number of seconds"; shift ;;
    *)         wrong "unknown option '$1'" ;;
  esac
  shift
done
if [ -z "$SHIPS" ]; then
  # all files that are ships, not missiles or stations
  SHIPS=$(cd "$ROOT/data/ships" && for f in *.json; do grep -Eqi '"tag"[^,]*"(missile|static)"' "$f" || echo "${f%.json}"; done | paste -sd, -)
fi
for ship in ${SHIPS//,/ }; do [ -f "$ROOT/data/ships/$ship.json" ] || wrong "there is no ship '$ship' in data/ships"; done
[ -x "$ROOT/build/pioneer" ] || wrong "there is no built game. Run build-mac.sh first"
# The program itself, not a shell that holds this text
if ps -axo command= | grep -E '^([^ ]*/)?pioneer .*HiddenWindow=1' >/dev/null; then wrong "another test game is running"; fi

WORK=$(mktemp -d "${TMPDIR:-/tmp}/pioneer-ships.XXXXXX")
game=
clean_up() { [ -z "$game" ] || { kill -KILL "$game" 2>/dev/null; wait "$game" 2>/dev/null; } || true; rm -rf "$WORK"; }
trap clean_up EXIT
trap 'exit 130' INT TERM

# -c: on a Mac disk the copy shares its content with the original, so it takes no space
cp -Rc "$ROOT/data" "$WORK/data" 2>/dev/null || cp -R "$ROOT/data" "$WORK/data"
mkdir -p "$WORK/data/modules/MeasureShips" "$WORK/home/Library/Application Support/Pioneer"
cp "$ROOT/CustomCodeBuildScripts/measure/MeasureShips.lua" "$WORK/data/modules/MeasureShips/"
echo "return { ships = { '${SHIPS//,/', '}' }, tests = { $TESTS }, km = $KM, rounds = $ROUNDS, empty = $EMPTY, gap = $GAP, trace = $TRACE }" > "$WORK/data/modules/MeasureShips/Plan.lua"

LOG="$WORK/log.txt"
cd "$WORK"
HOME="$WORK/home" SDL_MAC_BACKGROUND_APP=1 "$ROOT/build/pioneer" -sa=0,0,0,0,16 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 EnableAIBridge=0 VSync=0 > "$LOG" 2>&1 &
game=$!

shown=0
stopped=
while kill -0 "$game" 2>/dev/null && ! grep -q '\[SHIPS\] \(END\|ERROR\)' "$LOG"; do
  sleep 1
  [ "$SECONDS" -lt "$LIMIT" ] || { stopped="after $LIMIT seconds"; break; }
  now=$(grep -c '\[SHIPS\] PROGRESS' "$LOG" || true)
  if [ "$now" -gt "$shown" ]; then shown=$now; grep '\[SHIPS\] PROGRESS' "$LOG" | tail -n 1 | sed 's/.*PROGRESS /... /' >&2; fi
done
sed -n 's/.*\[SHIPS\] PLACE /[measure-ships] /p' "$LOG" >&2
sed -n 's/.*\[SHIPS\] HIT /hull lost: /p; s/.*\[SHIPS\] TRACE /landing: /p' "$LOG" >&2
sed -n 's/.*\[SHIPS\] RESULT //p' "$LOG"
if grep -q '^BOX' "$LOG"; then echo "[measure-ships] The game reported errors, which may have changed the results:" >&2; grep '^BOX' "$LOG" | sort | uniq -c | head -n 5 >&2; fi
if ! grep -q '\[SHIPS\] END' "$LOG"; then
  tail -n 15 "$LOG" >&2
  echo "[measure-ships] Error: stopped before its end ${stopped}. The lines above are what was flown until then" >&2
  exit 1
fi

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version (Chris: a test suite for ship designs).
# 2026-12-31 - 1.3.0: Ships can come one after the other (--gap), because 28 at once rammed each other. Notes of a flight (--trace),
#              an empty hold (--empty), several tests in one call, the closest ship at each hit, and a new try at a locked gate.
#-------------------------------------------------------------------------------------/
