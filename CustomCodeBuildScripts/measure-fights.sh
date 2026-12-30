#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/measure-fights.sh
# Version: 1.4.0
# Changed: 2026-12-29 09:03:05 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Flies test fights in a hidden copy of the game and prints the results as tables: how often
#   the player's ship wins against each kind of pirate, with and without allies, in the
#   practice fights, and what pirates decide when they see it. Run it before and after a change
#   of turning, weapons, pilots or pirates. The change set is cs22.
#
#   measure-fights.sh [--rounds N] [--only TEXT] [--details]
#     --rounds N     how often each fight is flown (10)
#     --only TEXT    only fights with this text in their name, such as "scavenger", or "decisions"
#     --details      also one line for each fight
#     --radar S      as if every radar looked every S seconds. 0: the exact aim from before cs46
#     --programs     in place of that: when should a program of the ship computer run away (cs28)
#
#   It needs a built game (build-mac.sh). It changes nothing in the repository, and does not
#   touch your saved games.
#-------------------------------------------------------------------------------------/

set -euo pipefail

usage() { sed -n '/^# Notes:/,/^#---/p' "${BASH_SOURCE[0]}" | sed -e '1d;$d' -e 's/^# \{0,3\}//'; }

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ROUNDS=10
ONLY=nil
RADAR=nil
SCRIPT=MeasureFights
HIDE="PROGRESS\|END\|DETAIL"
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --rounds)  ROUNDS=${2:-}; shift ;;
    --only)    ONLY="[==[${2:-}]==]"; shift ;;
    --radar)   RADAR=${2:-}; shift ;;
    --details) HIDE="PROGRESS\|END" ;;
    --programs) SCRIPT=MeasurePrograms ;;
    *)         echo "[measure-fights] Error: unknown option '$1'. Nothing was run." >&2; exit 2 ;;
  esac
  shift
done
[[ "$ROUNDS" =~ ^[1-9][0-9]*$ ]] || { echo "[measure-fights] Error: --rounds needs a number. Nothing was run." >&2; exit 2; }
[[ "$RADAR" =~ ^(nil|[0-9]+([.][0-9]+)?)$ ]] || { echo "[measure-fights] Error: --radar needs a number of seconds. Nothing was run." >&2; exit 2; }
[ -x "$ROOT/build/pioneer" ] || { echo "[measure-fights] Error: there is no built game. Run build-mac.sh first." >&2; exit 2; }

WORK=$(mktemp -d "${TMPDIR:-/tmp}/pioneer-fights.XXXXXX")
game=
clean_up() { [ -z "$game" ] || { kill -KILL "$game" 2>/dev/null; wait "$game" 2>/dev/null; } || true; rm -rf "$WORK"; }
trap clean_up EXIT
trap 'exit 130' INT TERM

# -c: on a Mac disk the copy shares its content with the original, so it takes no space
cp -Rc "$ROOT/data" "$WORK/data" 2>/dev/null || cp -R "$ROOT/data" "$WORK/data"
mkdir -p "$WORK/data/modules/MeasureFights" "$WORK/home/Library/Application Support"
cp "$ROOT/CustomCodeBuildScripts/measure/$SCRIPT.lua" "$WORK/data/modules/MeasureFights/"
echo "return { rounds = $ROUNDS, only = $ONLY, radar = $RADAR }" > "$WORK/data/modules/MeasureFights/Plan.lua"

LOG="$WORK/log.txt"
cd "$WORK"
HOME="$WORK/home" SDL_MAC_BACKGROUND_APP=1 "$ROOT/build/pioneer" -sa=0,0,0,0,16 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

shown=0
while kill -0 "$game" 2>/dev/null && ! grep -q '\[MEASURE\] \(END\|ERROR\)' "$LOG"; do
  sleep 2
  now=$(grep -c '\[MEASURE\] PROGRESS' "$LOG" || true)
  if [ "$now" -gt "$shown" ]; then shown=$now; grep '\[MEASURE\] PROGRESS' "$LOG" | tail -n 1 | sed 's/.*PROGRESS /... /' >&2; fi
done
if ! grep -q '\[MEASURE\] END' "$LOG"; then
  tail -n 15 "$LOG" >&2
  echo "[measure-fights] Error: the measurement stopped before its end" >&2
  exit 1
fi
# The game goes on after an error, and its box is only a line in the log
if grep -q '^BOX' "$LOG"; then echo "[measure-fights] The game reported errors, which may have changed the results:" >&2; grep '^BOX' "$LOG" | sort | uniq -c | head -n 5 >&2; fi
grep '\[MEASURE\] ' "$LOG" | grep -v "\] \($HIDE\)" | sed 's/.*\[MEASURE\] //'

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-28 - 1.0.0: First version (cs22).
# 2026-12-29 - 1.1.0: Reports the errors of the game, which opens no box any more.
# 2026-12-29 - 1.2.0: --programs (cs28).
# 2026-12-29 - 1.3.0: --programs (cs28).
# 2026-12-29 - 1.4.0: --radar (cs46).
#-------------------------------------------------------------------------------------/
