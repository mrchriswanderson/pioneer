#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/flight-recorder.sh
# Version: 1.0.0
# Changed: 2026-12-30 03:20:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs74 -- CustomCodeDoc/change-sets/cs74-flight-recorder.md
#   Asks a hidden game how the ship moves, as the AI copilot does, over the game's local web server: docked, on a
#   flight of the autopilot, and while the test turns the ship on and on at 3000 m/s. Then a call that waits must be
#   woken by the warning, and another call must be answered while it waits. At the end the hull is damaged, and the
#   last minute must be in the game's log. It does not wait for an arrival.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 150 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/flight-recorder.txt"
mkdir -p "$USER_FOLDER/data/modules"

cat > "$USER_FOLDER/data/modules/RecorderTest.lua" <<'LUA'
local Equipment, Event, Game, Space = require 'Equipment', require 'Event', require 'Game', require 'Space'
local ui = require 'pigui'
local ShipData = require 'ShipData'
local function say(...) print('RECTEST ' .. string.format(...)) end
local function named(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end

local P, station, since
local phase = 'wait'
Event.Register('onGameStart', function()
	P = Game.player
	if (P['autopilot_cap'] or 0) == 0 then
		local set, autopilot = P:GetComponent('EquipSet'), Equipment.Get('misc.autopilot'):Instance()
		local slot = set:GetFreeSlotForEquip(autopilot)
		if not slot or not set:Install(autopilot, slot) then say('FAIL the autopilot does not fit') end
		P:UpdateEquipStats()
	end
	phase = 'docked'
	say('docked')
end)

-- The turning by hand must agree with what the ship tells. It is set in every frame, because the autopilot stops it
ui.registerModule('game', { id = 'recorder-test', draw = function()
	local now = ui.getTime()
	if phase == 'docked' then
		since = since or now
		if now - since < 6 then return end
		P:Undock()
		phase = 'leaving'
	elseif phase == 'leaving' and P.flightState == 'FLYING' then
		Space.PutShipIntoOrbit(P, named('Mars'))
		for _, s in ipairs(Space.GetBodies('SpaceStation')) do
			if not s:IsGroundStation() and P:DistanceTo(s) > 1e6 and (not station or P:DistanceTo(s) < P:DistanceTo(station)) then station = s end
		end
		if not station then say('FAIL no station') end
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		P:AIDockWith(station)
		P:SetNavTarget(station)
		phase, since = 'trip', now
		say('trip')
	elseif phase == 'trip' and now - since > 14 then
		phase, since = 'spin', now
		local way = station:GetPositionRelTo(P):normalized()
		P:SetVelocity(P:GetVelocityRelTo(P.frameBody) + station:GetVelocityRelTo(P) + way * 3000) -- 3000 m/s towards the station, which moves too. With 1800 the push of 16 m/s2 changed the speed by more than the 10% that the warning allows, depending on the way out of the station
		say('spin')
	elseif phase == 'spin' then
		P:SetAngVelocity(Vector3(0, 0.7, 0))
		if now - since > 22 then phase = 'end' P:SetHullPercent(60) say('damaged') end
	end
end })
LUA

cd "$ROOT"
"${RECORDER_GAME:-$ROOT/build/pioneer}" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
trap 'kill -KILL "$game" 2>/dev/null || true' EXIT # it must not run on, however this test ends

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  grep -v 'Created shader\|model\|Collision\|Fractal' "$LOG" | tail -n 90 # with the rows of the flight recorder
  echo "[flight-recorder] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function until_log - Wait for a line of the game. The runner's time limit ends it
until_log() { until grep -q "RECTEST $1" "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; sleep 0.2; done; }

# Function ask - Send one request as the AI. Arguments: the method, and its arguments in JSON
ask() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info")
  sed -n 's/.*"token": *"\([^"]*\)".*/X-Pioneer-Token: \1/p' "$info" > "$HOME/token"
  curl -s -m 70 -H 'Content-Type: application/json' -H "@$HOME/token" -H 'User-Agent:' \
    -d "{\"client\":\"test\",\"method\":\"$1\",\"params\":$2,\"timeout\":60${GAME_ID:+,\"game\":\"$GAME_ID\"}${SEEN:+,\"seen\":$SEEN}}" "http://127.0.0.1:$port/rpc"
}

# Function check - The answer in this file must be true for a line of Python. Arguments: the file, what it is, the line
check() {
  python3 -I -c '
import json, sys
a = json.load(open(sys.argv[1])); r = a.get("result") or {}
n = r.get("now") or {}; ship = n.get("ship") or {}; target = n.get("target") or {}; auto = n.get("autopilot") or {}
rows = [dict(zip(r["columns"], x)) for x in r.get("last") or []]
if not eval(sys.argv[3]): print(json.dumps(a)[:3000]); sys.exit("FAIL  " + sys.argv[2])
print("PASS  " + sys.argv[2])' "$1" "$2" "$3" || fail "$2"
}

GAME_ID= SEEN=
A="$HOME/answer" W="$HOME/waited"
until_log docked; sleep 3
ask telemetry '{}' > "$A"; GAME_ID=$(sed -n 's/.*"game":"\([^"]*\)".*/\1/p' "$A")
check "$A" "docked: no motion, but fuel and hull" 'a["ok"] and n["flight"] == "docked" and ship["fuel"] > 0 and "turning" not in ship and rows'
ask telemetry '{"last_s":0}' > "$A"
check "$A" "last_s 0 gives only now" 'a["ok"] and "last" not in r and "summary" not in r'

until_log trip; sleep 12
ask telemetry '{"last_s":10}' > "$A"
check "$A" "on a trip: goal, distance, direction and engines" 'auto["on"] and auto["to"] == target["name"] and target["distance"] > 1e5 and 0 <= target["nose_to_target"] <= 180 and ship["engines"]["main"] >= 0'
check "$A" "the direction is as long as the distance" 'abs(sum(v * v for v in target["direction"].values()) ** 0.5 / target["distance"] - 1) < 0.001'
check "$A" "about two rows a second, oldest first, every row complete" '15 <= len(rows) <= 21 and rows[0]["ago"] > rows[-1]["ago"] and all(len(x) == len(r["columns"]) for x in r["last"])'
check "$A" "the closing speed fits the distances" 'abs((rows[0]["distance"] - rows[-1]["distance"]) - sum((x["closing"] + y["closing"]) / 2 * (y["game_s"] - x["game_s"]) for x, y in zip(rows, rows[1:]))) < 0.02 * abs(rows[0]["distance"] - rows[-1]["distance"]) + 200'
SEEN=$(python3 -I -c 'import json,sys; print(max([e["id"] for e in json.load(open(sys.argv[1]))["events"]] + [0]))' "$A")
ask status '{}' > "$A"
check "$A" "pioneer_status has the short form" '"summary" in r["motion"] and "turning" in r["motion"]'

until_log spin
ask wait '{"max_s":40}' > "$W" & waiting=$!
sleep 5
start=$SECONDS
ask telemetry '{"last_s":3}' > "$A"
[ $((SECONDS - start)) -le 2 ] || fail "the call had to wait"
kill -0 "$waiting" 2>/dev/null || fail "the waiting call had ended before the other one"
check "$A" "answered while another call waits, and the ship turns at 40 degrees a second" '39 < ship["turning"] < 41.5'
wait "$waiting" || fail "the waiting call got no answer"
check "$W" "the warning wakes the waiting call" '"keeps turning" in r.get("ended_because", "")'
check "$W" "the warning says what is wrong" 'any("has turned" in e["text"] for e in a["events"])'

until_log damaged; sleep 2
rows=$(grep -c '^\[ShipData\] [0-9]' "$LOG" || true)
[ "$rows" -ge 60 ] || fail "only $rows lines of the flight recorder in the log"
grep -m 1 '\[ShipData\] Flight recorder' "$LOG" || fail "the log does not say why it was kept"
echo "PASS  the last minute is in the game's log, $rows lines"

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E '^(Error|Fatal)|BOX |[.]lua:[0-9]+: |Lua UI code|RECTEST FAIL' "$LOG"; then fail "the game reported an error"; fi
echo "The AI can ask how the ship moves at any time, and hears when it keeps turning."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs74.
#-------------------------------------------------------------------------------------/
