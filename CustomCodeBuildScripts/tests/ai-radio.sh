#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ai-radio.sh
# Version: 1.1.0
# Changed: 2027-01-01 04:30:07 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs03 -- CustomCodeDoc/change-sets/cs03-ai-bridge.md
#   The AI copilot gets the radio messages that the player sees (B-381). Starts the game in a hidden window, and asks its local
#   web server as an AI would: each message comes once, with time and sender, an important one ends the wait, lines about the
#   target are left out, and the status shows the older ones. Then the list, and the same list after the game was saved and loaded.
#   At the end a station without a free bay refuses the ship: the wait ends at once, with the reason and what the ship does now.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 240 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/ai-radio.txt"
mkdir -p "$USER_FOLDER/data/modules"

# The AI has no command that makes others talk, so notes for the Log Book do it
cat > "$USER_FOLDER/data/modules/RadioTest.lua" <<'LUA'
local Comms, Event, Game, Space = require 'Comms', require 'Event', require 'Game', require 'Space'
local LogBook, ui = require 'modules.LogBook.LogBook', require 'pigui'
local later, full

-- The player's button 'Let the AI fly'
local function letTheAIFly()
	for _, cb in ipairs(Event.callbacks.onGameStart) do
		if debug.getinfo(cb.func).source:find('AIBridge', 1, true) then
			for i = 1, 60 do
				local n, v = debug.getupvalue(cb.func, i)
				if not n then break end
				if n == 'S' then v.allowed = true; return end
			end
		end
	end
	print('RADIOTEST FAIL the AI may not fly')
end

-- The ship of a new game has no autopilot
local function installAutopilot()
	local set, autopilot = Game.player:GetComponent('EquipSet'), require 'Equipment'.Get('misc.autopilot'):Instance()
	local slot = set:GetFreeSlotForEquip(autopilot)
	if not slot or not set:Install(autopilot, slot) then print('RADIOTEST FAIL the autopilot does not fit') end
end

local steps = {
	talk = function()
		Comms.Message('Proceed to bay 7', 'Port "A"')
		Comms.Message('Proceed to bay 7', 'Port "A"')
		Comms.Message('Fuel scoop deactivated')
		Comms.Message('You target Mars, planet, 5 km')
	end,
	later = function() later = 60 end,
	-- the oldest entry of the list, the same words twice, as an older version of the game has saved it
	save = function()
		for _, line in ipairs(Game.GetCommsLines()) do if line.text == 'Proceed to bay 7' then line.place = nil end end
		Game.SaveGame('radio')
	end,
	-- the ship leaves, and other ships take every bay
	leave = function() full = Game.player:GetDockedWith(); letTheAIFly(); installAutopilot(); print('RADIOTEST leaves ' .. tostring(full and Game.player:Undock())) end,
	look = function() end,
}
local write = LogBook.write
LogBook.write = function(text)
	if not steps[text] then return write(text) end
	steps[text]()
	return { step = text, flight = Game.player:GetFlightState(), station = full and 'body:' .. full.path.bodyIndex or nil }
end
ui.registerModule('game', { id = 'radio-test', draw = function()
	if full and Game.player and Game.player:GetFlightState() == 'FLYING' then
		for _ = 1, 50 do if not Space.SpawnShipDocked('coronatrix', full) then break end end
	end
	if not later then return end
	later = later - 1
	if later == 0 then later = nil Comms.ImportantMessage('Your clearance has expired', 'Port "A"') end
end })
Event.Register('onGameStart', function() print('RADIOTEST ready') end)
LUA

cd "$ROOT"

# Function open_game - Start the game, and wait for the flight. Arguments: its options
open_game() {
  GAME_ID='' SEEN=0
  "${PIONEER:-$ROOT/build/pioneer}" "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=1 > "$LOG" 2>&1 &
  game=$!
  until grep -q 'RADIOTEST ready' "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; sleep 0.2; done
  sleep 2
}

# Function close_game - Quit the game normally
close_game() {
  local status=0
  kill -TERM "$game"
  wait "$game" || status=$?
  [ "$status" -eq 0 ] || fail "the game ended with exit status $status"
  if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code' "$LOG"; then fail "the game reported an error"; fi
}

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

# Function list - Read the list. Arguments: the arguments in JSON. LIST gets the lines
list() {
  ask log "$1"
  LIST=$(python3 -I -c 'import json, sys; r = json.load(sys.stdin)["result"]; print("\n".join(r.get("radio", r.get("notices")) + ["older: %d" % r["older"]]))' <<< "$ANSWER")
  echo "$LIST"
}

# the date, the time, and the place of our ship
WHEN='^[^][]*[0-9]{2}:[0-9]{2}[^][]*' WHERE='\[Sol, (docked at|landed on|near) [^]]+\] '

open_game -sa=0,0,0,0,18
ask status '{}'
grep -Eq '"landing_gear":"(up|down)"' <<< "$ANSWER" || fail "the status does not show the landing gear"
ask log '{"note":"talk"}'
grep -Eq "${WHEN}${WHERE}"'Port "A": Proceed to bay 7[|][0-9]{2}:[0-9]{2} [(]ship notice[)] Fuel scoop deactivated$' <<< "$RADIO" || fail "not the message and the notice, once each, without the target"
ask wait '{"max_s":1}'
[ -z "$RADIO" ] || fail "a message came twice"
grep -q '"ended_because":"time is up"' <<< "$ANSWER" || fail "the wait ended without a reason"
if grep -q 'radio_heard' <<< "$ANSWER"; then fail "a wait repeats the old messages"; fi
ask status '{}'
[ -z "$RADIO" ] || fail "a message came twice"
grep -Eq '"radio_heard":\[.*Proceed to bay 7.*[(]ship notice[)] Fuel scoop deactivated"\]' <<< "$ANSWER" || fail "the status does not show the older messages"
ask log '{"note":"later"}'
ask wait '{"max_s":30}'
grep -q '"ended_because":"an important radio message"' <<< "$ANSWER" || fail "an important message does not end the wait"
grep -Eq '^[0-9]{2}:[0-9]{2} [(]important[)] Port "A": Your clearance has expired$' <<< "$RADIO" || fail "not the important message"

list '{"show":"radio","limit":2}'
sed -n 1p <<< "$LIST" | grep -Eq "${WHEN}${WHERE}"'[(]important[)] Port "A": Your clearance has expired$' || fail "not the newest message first"
sed -n 2p <<< "$LIST" | grep -Eq "${WHEN}${WHERE}"'Port "A": Proceed to bay 7 x 2$' || fail "the repeated message is not one line"
list '{"show":"radio","limit":1,"skip":1}'
sed -n 1p <<< "$LIST" | grep -q 'Proceed to bay 7 x 2$' || fail "skip does not lead to older messages"
list '{"show":"notices"}'
grep -Eq "${WHEN}${WHERE}"'[(]ship notice[)] Fuel scoop deactivated$' <<< "$LIST" || fail "the notice is not in its list"
if grep -q 'Port "A"\|You target' <<< "$LIST"; then fail "the list of the notices has more than the notices"; fi
list '{"show":"radio_all"}'
grep -q 'You target Mars' <<< "$LIST" || fail "radio_all leaves out the target"
BEFORE=$LIST
ask log '{"note":"save"}'
grep -q '"step":"save"' <<< "$ANSWER" || fail "not saved"
close_game

open_game -g LoadSave=radio
ask status '{}'
[ -z "$RADIO" ] || fail "old messages come as new ones after a load"
grep -Eq '"radio_heard":\[.*Your clearance has expired"\]' <<< "$ANSWER" || fail "the status after a load does not show the older messages"
list '{"show":"radio_all"}'
[ "$(sed '$d' <<< "$LIST" | sed '$d')" = "$(sed '$d' <<< "$BEFORE" | sed '$d')" ] || fail "the messages are not the same after a load"
[ "$(sed '$d' <<< "$LIST" | grep -vc '\[')" -eq 1 ] || fail "a line without a place is not shown as it is"

ask log '{"note":"leave"}'
STATION=$(sed -n 's/.*"station":"\([^"]*\)".*/\1/p' <<< "$ANSWER")
[ -n "$STATION" ] || fail "the ship was not docked, so this test cannot run"
tries=0
until grep -q '"flight":"FLYING"' <<< "$ANSWER"; do
  tries=$((tries + 1)); [ "$tries" -lt 60 ] || fail "the ship did not leave its bay"
  sleep 1; ask log '{"note":"look"}'
done
sleep 1
ask fly "{\"action\":\"dock\",\"target\":\"$STATION\"}"
grep -q '"started"' <<< "$ANSWER" || fail "the order to dock was not taken: $ANSWER"
tries=0
until grep -q 'refused permission to dock' <<< "$ANSWER"; do
  tries=$((tries + 1)); [ "$tries" -lt 6 ] || fail "the AI does not hear that the station refused: $ANSWER"
  ask wait '{"max_s":30}'
done
echo "$ANSWER"
grep -q '"ended_because":"your program ended"' <<< "$ANSWER" || fail "the refusal does not end the wait"
grep -Eq 'refused permission to dock[.] The ship (holds its place now|coasts now, at [0-9.]+ m/s), [0-9.]+ km from ' <<< "$ANSWER" || fail "the AI does not hear what the ship does now"
if grep -q 'RADIOTEST FAIL' "$LOG"; then fail "the test could not let the AI fly"; fi
close_game
echo "The AI gets each radio message once, an important one at once, and a list with date, time and place, also after a load. A refused docking ends its wait at once."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for B-381.
# 2027-01-01 - 1.1.0: The notices of the ship are marked, and have a list of their own (cs95).
#-------------------------------------------------------------------------------------/
