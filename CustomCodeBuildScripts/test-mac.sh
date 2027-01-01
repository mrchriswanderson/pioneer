#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/test-mac.sh
# Version: 1.1.0
# Changed: 2027-01-01 05:41:29 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Builds the game on a Mac and runs all our tests, one after the other, so that somebody can
#   play meanwhile. A test that does not finish in its time limit is stopped and fails. Nothing
#   that a test has started runs on after it.
#
#   Each file in CustomCodeBuildScripts/tests/ is one test. To add one, put a script there:
#   sec. 2 of the document below. A C++ test is a file in src/test/; nothing else is needed.
#
#   No test shows a window, plays a sound or touches the player's own settings and saved
#   games: each one gets an empty home folder. It does not stop a game that is already open.
#
#   Usage:
#     CustomCodeBuildScripts/test-mac.sh              # build, then run every test
#     CustomCodeBuildScripts/test-mac.sh unit game    # build, then run only these
#     CustomCodeBuildScripts/test-mac.sh --no-build   # run with what is in build/ now
#     CustomCodeBuildScripts/test-mac.sh --jobs 4     # up to four at the same time. Only on a Mac that nobody is using
#     CustomCodeBuildScripts/test-mac.sh --brief      # show only FAIL
#     CustomCodeBuildScripts/test-mac.sh --list       # show the tests and their time limits
#     CustomCodeBuildScripts/test-mac.sh --help
#     CustomCodeBuildScripts/test-mac.sh --version
#
#   The output of each test goes to build/test-logs/<test>.log.
#
#   Exit status: 0 no FAIL, 1 at least one FAIL or no build, 2 wrong usage (nothing was run).
#   Full documentation: CustomCodeDoc/testing.md
#-------------------------------------------------------------------------------------/

# Not -e: a test that fails must not stop the others.
set -uo pipefail

# Function usage - Print the header's Notes
usage() { awk 'NR > 2 && /^#-+\/$/ { exit } found { sub(/^# ?/, ""); print } /^# Notes:/ { found = 1 }' "${BASH_SOURCE[0]}"; }

# Function version - Print the script's name and the header's version
version() { printf '%s %s\n' "$(basename "${BASH_SOURCE[0]}")" "$(sed -n 's/^# Version: //p' "${BASH_SOURCE[0]}" | head -n 1)"; }

# Function wrong_usage - Print an error and the help, and stop before anything has run
wrong_usage() { echo "[test-mac] Error: $*. Nothing was run." >&2; usage >&2; exit 2; }

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TESTS="$ROOT/CustomCodeBuildScripts/tests"
LOGS="$ROOT/build/test-logs"

# Function limit_of - Print a test's time limit in seconds, from its "Limit:" line
limit_of() { sed -n 's/^# *Limit: \([0-9][0-9]*\) seconds.*/\1/p' "$TESTS/$1.sh" | head -n 1; }

BUILD=true
BRIEF=false
JOBS=1
LIST=false
NAMES=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help)    usage; exit 0 ;;
    -V|--version) version; exit 0 ;;
    --no-build)   BUILD=false ;;
    --brief)      BRIEF=true ;;
    --jobs)       case "${2:-}" in ''|0*|*[!0-9]*) wrong_usage "--jobs needs a number from 1" ;; esac
                  JOBS=$2; shift ;;
    --list)       LIST=true ;;
    -*)           wrong_usage "unknown option '$1'" ;;
    *)            [ -f "$TESTS/$1.sh" ] || wrong_usage "there is no test '$1'"
                  NAMES+=("$1") ;;
  esac
  shift
done
if [ ${#NAMES[@]} -eq 0 ]; then
  for file in "$TESTS"/*.sh; do NAMES+=("$(basename "$file" .sh)"); done
fi
for name in "${NAMES[@]}"; do
  [ -n "$(limit_of "$name")" ] || wrong_usage "tests/$name.sh has no line '#   Limit: <number> seconds'"
done
if [ "$LIST" = true ]; then
  for name in "${NAMES[@]}"; do printf '%-10s %s seconds\n' "$name" "$(limit_of "$name")"; done
  exit 0
fi
[ "$(uname -s)" = Darwin ] || wrong_usage "this script is for a Mac"

# Function build - Build the libraries and the game, and stop when that fails
build() {
  local log="$LOGS/build.log"
  [ "$BRIEF" = true ] || echo "INFO  building; the first time takes a few minutes"
  if ! "$ROOT/CustomCodeBuildScripts/build-mac.sh" > "$log" 2>&1; then
    tail -n 30 "$log"
    echo "FAIL  build: see $log. No test was run."
    exit 1
  fi
}

# Function run_test - Run one test with its time limit, and write "<status> <seconds>" to its result file
run_test() {
  local name=$1 limit home pid status start=$SECONDS
  limit=$(limit_of "$name")
  home="$WORK/$name"
  # The game does not make this folder itself when it is missing. It shows an error window instead.
  mkdir -p "$home/Library/Application Support"

  # -m gives the test a process group of its own, so that everything it started can be stopped.
  set -m
  ROOT="$ROOT" HOME="$home" SDL_MAC_BACKGROUND_APP=1 "$TESTS/$name.sh" > "$LOGS/$name.log" 2>&1 < /dev/null &
  pid=$!
  set +m
  echo "$pid" > "$WORK/$name.pid"

  while kill -0 "$pid" 2>/dev/null; do
    if [ $((SECONDS - start)) -ge "$limit" ]; then
      kill -KILL -- "-$pid" 2>/dev/null
      wait "$pid" 2>/dev/null
      echo "timeout $limit" > "$WORK/$name.result"; : > "$WORK/$name.done"
      return
    fi
    sleep 0.2
  done
  wait "$pid"
  status=$?
  # A test that fails in the middle does not stop its game itself
  kill -KILL -- "-$pid" 2>/dev/null
  echo "$status $((SECONDS - start))" > "$WORK/$name.result"; : > "$WORK/$name.done"
}

# Function clean_up - Stop the tests that still run, and delete their home folders
clean_up() {
  local file
  for file in "$WORK"/*.pid; do
    [ -f "$file" ] && [ ! -f "${file%.pid}.result" ] && kill -KILL -- "-$(cat "$file")" 2>/dev/null
  done
  rm -rf "$WORK"
}

# Function finish_tests - Show the result of each test that has ended, and take it out of RUNNING
finish_tests() {
  local name status seconds still=()
  for name in "${RUNNING[@]}"; do
    if [ ! -f "$WORK/$name.done" ]; then still+=("$name"); continue; fi
    read -r status seconds < "$WORK/$name.result" || status=unknown
    case "$status" in
      0)       [ "$BRIEF" = true ] || echo "PASS  $name (${seconds}s)"; continue ;;
      timeout) echo "FAIL  $name: stopped after its limit of ${seconds}s" ;;
      *)       echo "FAIL  $name: exit status $status" ;;
    esac
    FAILS=$((FAILS + 1))
    tail -n 15 "$LOGS/$name.log" | sed 's/^/      /'
    echo "      See $LOGS/$name.log"
  done
  RUNNING=(${still[@]+"${still[@]}"})
}

FAILS=0
mkdir -p "$LOGS"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/pioneer-tests.XXXXXX") || exit 1
trap clean_up EXIT
trap 'exit 130' INT TERM

if [ "$BUILD" = true ]; then build; fi
RUNNING=()
for name in "${NAMES[@]}"; do
  while [ "${#RUNNING[@]}" -ge "$JOBS" ]; do sleep 0.2; finish_tests; done
  # Always in the background, so that Ctrl-C ends the wait and stops the test
  run_test "$name" 2>/dev/null &
  RUNNING+=("$name")
done
while [ "${#RUNNING[@]}" -gt 0 ]; do sleep 0.2; finish_tests; done

echo "Total: $FAILS FAIL, $((${#NAMES[@]} - FAILS)) PASS"
[ "$FAILS" -eq 0 ]

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-25 - 1.0.0: First version (Chris: "we should have a test suite to run").
# 2027-01-01 - 1.1.0: One test after the other, more only with --jobs: some 30 games at once slowed down the game that Chris played, and tests
#                     failed from the load. Stops what a failed test leaves running. Shows each result at once (B-363).
#-------------------------------------------------------------------------------------/
