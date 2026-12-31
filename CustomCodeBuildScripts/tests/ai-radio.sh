#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ai-radio.sh
# Version: 1.0.0
# Changed: 2026-12-31 12:55:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs03 -- CustomCodeDoc/change-sets/cs03-ai-bridge.md
#   The AI copilot gets the radio messages that the player sees (B-381). Starts the game in a hidden window, and asks its local
#   web server as an AI would: each message comes once, with time and sender, an important one ends the wait, lines about the
#   target are left out, and the status shows the older ones.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 60 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/ai-radio.txt"
mkdir -p "$USER_FOLDER/data/modules"

# The AI has no command that makes others talk, so notes for the Log Book do it
cat > "$USER_FOLDER/data/modules/RadioTest.lua" <<'LUA'
local Comms, Event, Game = require 'Comms', require 'Event', require 'Game'
local LogBook, ui = require 'modules.LogBook.LogBook', require 'pigui'
local later
local steps = {
	talk = function()
		Comms.Message('Proceed to bay 7', 'Port "A"')
		Comms.Message('Proceed to bay 7', 'Port "A"')
		Comms.Message('Welcome to our space')
		Comms.Message('You target Mars, planet, 5 km')
	end,
	later = function() later = 60 end,
}
local write = LogBook.write
LogBook.write = function(text)
	if not steps[text] then return write(text) end
	steps[text]()
	return { step = text }
end
ui.registerModule('game', { id = 'radio-test', draw = function()
	if not later then return end
	later = later - 1
	if later == 0 then later = nil Comms.ImportantMessage('Your clearance has expired', 'Port "A"') end
end })
Event.Register('onGameStart', function() print('RADIOTEST ready') end)
LUA

cd "$ROOT"
"${PIONEER:-$ROOT/build/pioneer}" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=1 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[ai-radio] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function ask - Send one request as the AI. Arguments: the method, and its arguments in JSON. RADIO gets the texts of the messages
ask() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port token
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info"); token=$(sed -n 's/.*"token": *"\([^"]*\)".*/\1/p' "$info")
  ANSWER=$(curl -s -m 40 -H 'Content-Type: application/json' -H "X-Pioneer-Token: $token" -H 'User-Agent:' \
    -d "{\"client\":\"test\",\"method\":\"$1\",\"params\":$2${GAME_ID:+,\"game\":\"$GAME_ID\",\"seen\":$SEEN}}" "http://127.0.0.1:$port/rpc") || fail "$1: no answer"
  python3 -I -c 'import json, sys; json.load(sys.stdin)' <<< "$ANSWER" || fail "$1: the answer is no JSON"
  GAME_ID=$(python3 -I -c 'import json, sys; print(json.load(sys.stdin)["game"])' <<< "$ANSWER")
  RADIO=$(python3 -I -c 'import json, sys; print("|".join(m["text"] for m in json.load(sys.stdin)["radio_messages"]))' <<< "$ANSWER")
  # the AI has now all that came with this answer
  SEEN=$(python3 -I -c 'import json, sys; a = json.load(sys.stdin); print(max([int(sys.argv[1])] + [m["id"] for k in ("radio_messages", "events", "player_messages") for m in a[k]]))' "$SEEN" <<< "$ANSWER")
  echo "$1 $2: $RADIO"
}

GAME_ID='' SEEN=0
until grep -q 'RADIOTEST ready' "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; sleep 0.2; done
sleep 2
ask status '{}'
ask log '{"note":"talk"}'
grep -Eq '^[0-9]{2}:[0-9]{2} Port "A": Proceed to bay 7[|][0-9]{2}:[0-9]{2} Welcome to our space$' <<< "$RADIO" || fail "not the two messages, once each, without the target"
ask wait '{"max_s":1}'
[ -z "$RADIO" ] || fail "a message came twice"
grep -q '"ended_because":"time is up"' <<< "$ANSWER" || fail "the wait ended without a reason"
if grep -q 'radio_heard' <<< "$ANSWER"; then fail "a wait repeats the old messages"; fi
ask status '{}'
[ -z "$RADIO" ] || fail "a message came twice"
grep -Eq '"radio_heard":\[.*Proceed to bay 7.*Welcome to our space"\]' <<< "$ANSWER" || fail "the status does not show the older messages"
ask log '{"note":"later"}'
ask wait '{"max_s":30}'
grep -q '"ended_because":"an important radio message"' <<< "$ANSWER" || fail "an important message does not end the wait"
grep -Eq '^[0-9]{2}:[0-9]{2} [(]important[)] Port "A": Your clearance has expired$' <<< "$RADIO" || fail "not the important message"

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code' "$LOG"; then fail "the game reported an error"; fi
echo "The AI gets each radio message once, and an important one at once."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for B-381.
#-------------------------------------------------------------------------------------/
