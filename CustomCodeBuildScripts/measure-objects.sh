#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/measure-objects.sh
# Version: 1.0.0
# Changed: 2026-12-30 03:45:11 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Measures how many objects the game can handle on this computer. A hidden copy of the game adds
#   objects in steps, and the script prints the time for one step of the physics and one picture, the
#   memory, and the time and size of a saved game. One game for each kind, about a minute each.
#
#   Usage:
#     CustomCodeBuildScripts/measure-objects.sh                     # every kind, one after another
#     CustomCodeBuildScripts/measure-objects.sh --kind cargo-near   # one kind
#     CustomCodeBuildScripts/measure-objects.sh --kind records --counts 0,1000
#     CustomCodeBuildScripts/measure-objects.sh --warm 5 --kind pilots-near --counts 400
#                                              # the same number for 5 minutes: does it get slower?
#     CustomCodeBuildScripts/measure-objects.sh --help
#     CustomCodeBuildScripts/measure-objects.sh --version
#
#   Kinds: cargo-close (0.2 to 2 km from the ship), cargo-near (5 to 50 km), cargo-far (2 to 20 million
#   km), ships-near, ships-far (at rest), pilots-near, pilots-far (the autopilot flies), records (only data).
#
#   It needs a built game: build/pioneer, or the program that MEASURE_GAME names. Close other programs
#   first, and plug a laptop in. It changes nothing in the repository, and does not touch your saved games.
#
#   Exit status: 0 measured, 1 the game failed, 2 wrong usage (nothing was run).
#   Full documentation: CustomCodeDoc/object-count.md
#-------------------------------------------------------------------------------------/

set -euo pipefail

# Function usage - Print the header's Notes
usage() { awk 'NR > 2 && /^#-+\/$/ { exit } found { sub(/^# ?/, ""); print } /^# Notes:/ { found = 1 }' "${BASH_SOURCE[0]}"; }

# Function version - Print the script's name and the header's version
version() { printf '%s %s\n' "$(basename "${BASH_SOURCE[0]}")" "$(sed -n 's/^# Version: //p' "${BASH_SOURCE[0]}" | head -n 1)"; }

# Function wrong - Refuse a wrong command line
wrong() { echo "[measure-objects] Error: $*. Nothing was run." >&2; usage >&2; exit 2; }

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
GAME=${MEASURE_GAME:-$ROOT/build/pioneer}
ALL_KINDS="cargo-close cargo-near cargo-far ships-near ships-far pilots-near pilots-far records"
KINDS=$ALL_KINDS
COUNTS=
WARM=0
LIMIT_S=300 # a game that takes longer is stopped
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help)    usage; exit 0 ;;
    -V|--version) version; exit 0 ;;
    --kind)       KINDS=${2:-}; [ $# -lt 2 ] || shift
                  case " $ALL_KINDS " in *" $KINDS "*) [ -n "$KINDS" ] || wrong "--kind needs a kind" ;; *) wrong "unknown kind '$KINDS'" ;; esac ;;
    --counts)     COUNTS=${2:-}; [ $# -lt 2 ] || shift
                  [[ "$COUNTS" =~ ^[0-9]+(,[0-9]+)*$ ]] || wrong "--counts needs numbers with commas" ;;
    --warm)       WARM=${2:-}; [ $# -lt 2 ] || shift
                  [[ "$WARM" =~ ^[1-9][0-9]?$ ]] || wrong "--warm needs minutes" ;;
    *)            wrong "unknown option '$1'" ;;
  esac
  shift
done
if [ "$WARM" -gt 0 ]; then
  [ "$KINDS" != "$ALL_KINDS" ] && [ -n "$COUNTS" ] || wrong "--warm needs --kind and --counts"
  LIMIT_S=$((WARM * 60 + 90))
fi
[ -x "$GAME" ] || { echo "[measure-objects] Error: there is no built game. Run build-mac.sh first." >&2; exit 2; }

WORK=$(mktemp -d "${TMPDIR:-/tmp}/pioneer-objects.XXXXXX")
game=
# Function stop_game - End the game that this script started
stop_game() { [ -z "$game" ] || { kill -KILL "$game" 2>/dev/null; wait "$game" 2>/dev/null; } || true; game=; }
# Function clean_up - Leave nothing behind
clean_up() { stop_game; rm -rf "$WORK"; }
trap clean_up EXIT
trap 'exit 130' INT TERM

# Function machine - Describe the computer, without names or folders
machine() {
  if [ "$(uname -s)" = Darwin ]; then
    echo "Processor: $(sysctl -n machdep.cpu.brand_string), $(sysctl -n hw.ncpu) cores, $(($(sysctl -n hw.memsize) / 1073741824)) GB memory"
    echo "System: macOS $(sw_vers -productVersion), $(pmset -g batt | sed -n "s/.*from '\(.*\)'.*/\1/p")"
  else
    echo "Processor: $(sed -n 's/^model name[^:]*: //p' /proc/cpuinfo | head -n 1), $(nproc) cores, $(awk '/MemTotal/ { printf "%.0f", $2 / 1048576 }' /proc/meminfo) GB memory"
    echo "System: $(uname -sr)"
  fi
  echo "Game: $(git -C "$ROOT" describe --tags --always --dirty 2>/dev/null || echo unknown), measured on $(date +%F) with measure-objects.sh $(version | sed 's/.* //')"
  local others
  others=$(ps -axo comm= | grep -c '/pioneer$' || true)
  [ "$others" -eq 0 ] || echo "WARNING: $others other copies of the game are open. The numbers may be too low."
}

# Function counts - The numbers of objects to try for a kind
counts() {
  if [ -n "$COUNTS" ]; then echo "$COUNTS"; return; fi
  case "$1" in
    cargo-*) echo 0,500,1000,2000,4000,8000,16000 ;;
    records) echo 0,1000,10000,50000,100000 ;;
    *)       echo 0,100,200,400,800,1600,3200 ;;
  esac
}

# Function measure - Run one game for one kind and print its table
measure() {
  local kind=$1 run="$WORK/$1" log began held=0 n
  log="$run/log.txt"
  # -c: on a Mac disk the copy shares its content with the original, so it takes no space
  mkdir -p "$run/home/Library/Application Support"
  cp -Rc "$ROOT/data" "$run/data" 2>/dev/null || cp -R "$ROOT/data" "$run/data"
  mkdir -p "$run/data/modules/MeasureObjects"
  cp "$ROOT/CustomCodeBuildScripts/measure/MeasureObjects.lua" "$run/data/modules/MeasureObjects/"
  echo "return { kind = '$kind', counts = { $(counts "$kind") }, warm_minutes = $WARM }" > "$run/data/modules/MeasureObjects/Plan.lua"
  : > "$run/memory.txt"
  cd "$run"
  HOME="$run/home" SDL_MAC_BACKGROUND_APP=1 "$GAME" -sa=0,0,0,0,16 HiddenWindow=1 ScrWidth=1920 ScrHeight=1080 DisableSound=1 \
    HeadtrackingPort=0 EnableJoystick=0 VSync=0 EnableAIBridge=0 > "$log" 2>&1 &
  game=$!
  began=$SECONDS
  while kill -0 "$game" 2>/dev/null && ! grep -q '\[OBJECTS\] \(END\|ERROR\)' "$log"; do
    if [ $((SECONDS - began)) -gt "$LIMIT_S" ]; then echo "[measure-objects] $kind: stopped after $LIMIT_S seconds" >&2; break; fi
    sleep 0.1
    n=$(sed -n 's/.*\[OBJECTS\] HOLD //p' "$log" | tail -n 1)
    if [ -n "$n" ] && [ "$n" != "$held" ]; then
      held=$n
      echo "$n $(ps -o rss= -p "$game" | tr -d ' ')" >> "$run/memory.txt"
      echo "... $kind: $n" >&2
    elif [ -n "$n" ] && [ ! -s "$run/memory.txt" ]; then
      echo "$n $(ps -o rss= -p "$game" | tr -d ' ')" >> "$run/memory.txt"
    fi
  done
  stop_game
  cd "$ROOT"
  if ! grep -q '\[OBJECTS\] END' "$log"; then
    tail -n 15 "$log" >&2
    echo "[measure-objects] Error: $kind did not come to its end" >&2
    FAILED=1
  fi
  # The game goes on after an error, and its box is only a line in the log
  if grep -q '^BOX' "$log"; then echo "[measure-objects] $kind: the game reported errors, which may have changed the results:" >&2; grep '^BOX' "$log" | sort | uniq -c | head -n 5 >&2; fi
  grep '\[OBJECTS\] NOTE' "$log" | sed 's/.*\[OBJECTS\] //' || true
  table "$kind" "$log" "$run/memory.txt" "$(find "$run/home" -type d -name savefiles | head -n 1)"
}

# Function table - Print the rows of a log as a table. Arguments: the kind, the log, the memory, the folder of the saved games
table() {
  local kind=$1 log=$2 memory=$3 saves=$4 n bodies step most fast picture fps clock save processor mb size
  if [ "$WARM" -gt 0 ]; then
    printf '\n**%s, %s objects, for %s minutes**\n\n| Seconds | One step, ms | Fixed sum, ms |\n| --- | --- | --- |\n' "$kind" "$COUNTS" "$WARM"
    sed -n 's/.*\[OBJECTS\] WARM \([^ ]*\) \([^ ]*\) \([^ ]*\)/| \1 | \2 | \3 |/p' "$log"
    return
  fi
  printf '\n**%s**\n\n| Objects | All bodies | One step at 1x, ms (longest) | One step at 10,000x, ms | One picture, ms | Pictures a second | Game clock | Memory, MB | Saving, s | Saved game, MB | Fixed sum, ms |\n' "$kind"
  echo "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |"
  sed -n 's/.*\[OBJECTS\] ROW [^ ]* //p' "$log" | while read -r n bodies step most fast picture fps clock save processor; do
    mb=$(awk -v n="$n" '$1 == n { printf "%.0f", $2 / 1024 }' "$memory")
    size=$(wc -c < "$saves/measure-$n" | awk '{ printf "%.2f", $1 / 1048576 }')
    echo "| $n | $bodies | $step ($most) | $fast | $picture | $fps | $clock | $mb | $save | $size | $processor |"
  done
  echo
  sed -n 's/.*\[OBJECTS\] LIMIT [^;]*; /Objects for each number of pictures a second: /p' "$log"
}

FAILED=0
machine
for kind in $KINDS; do measure "$kind"; done
[ "$FAILED" -eq 0 ]

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version (Chris: how many objects can the engine keep track of).
#-------------------------------------------------------------------------------------/
