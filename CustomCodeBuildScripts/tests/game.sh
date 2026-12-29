#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/game.sh
# Version: 1.1.0
# Changed: 2026-12-28 07:19:03 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Starts the game in a hidden window at Cydonia on Mars, lets it run for ten seconds and
#   quits it. It fails when the game stops by itself, does not quit, reports an error, or has
#   an OpenGL or shader error that we do not know. It also fails when the log of the game
#   before was not kept (cs21). It does not look at the picture.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 90 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/game.txt"
RUN_SECONDS=10

# cs21: this stands for the log of the game before.
USER_FOLDER="$HOME/Library/Application Support/Pioneer"
mkdir -p "$USER_FOLDER"
echo 'the game before' > "$USER_FOLDER/output.txt"

cd "$ROOT"
# VSync=0: with it on, the game waits for the screen's refresh, which does not come while the display sleeps.
"$ROOT/build/pioneer" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 40 "$LOG"
  echo "[game] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# The runner's time limit ends this loop when the game never gets there.
until grep -q 'Loading new game immediately' "$LOG"; do
  kill -0 "$game" 2>/dev/null || fail "the game stopped while it was loading"
  sleep 0.5
done
for ((second = 0; second < RUN_SECONDS; second++)); do
  sleep 1
  kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
done

# SDL turns this signal into a normal request to quit.
kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
grep -q 'Pi shutting down' "$LOG" || fail "the game did not shut down normally"

# KNOWN: cs02 sec. 3 names one GL_INVALID_ENUM in TextureGL, with no visible effect. Any other
# error of the driver, or a second one, is new.
gl_errors=$(grep -c '^Warning: OpenGL error' "$LOG" || true)
known=$(grep -A 1 '^Warning: OpenGL error' "$LOG" | grep -c 'TextureGL' || true)
[ "$gl_errors" -le 1 ] && [ "$gl_errors" -eq "$known" ] || fail "the game reported $gl_errors OpenGL errors, of which $known known"
if grep -E '^Error|[Ee]rror compiling|[Ee]rror linking' "$LOG"; then fail "the game reported an error"; fi

[ "$(cat "$USER_FOLDER/output-previous.txt" 2>/dev/null)" = 'the game before' ] || fail "the log of the game before was not kept"
grep -q 'Pi shutting down' "$USER_FOLDER/output.txt" || fail "the game wrote no log of its own"

echo "The game ran for $RUN_SECONDS seconds at Cydonia and quit normally."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-25 - 1.0.0: First version (Chris: "we should have a test suite to run").
# 2026-12-26 - 1.0.1: Runs while the display sleeps too: VSync=0.
# 2026-12-28 - 1.1.0: The log of the game before is kept (cs21).
#-------------------------------------------------------------------------------------/
