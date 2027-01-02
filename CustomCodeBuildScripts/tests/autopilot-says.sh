#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/autopilot-says.sh
# Version: 1.0.0
# Changed: 2026-12-31 01:54:58 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs87 -- CustomCodeDoc/change-sets/cs87-autopilot-says.md
#   The autopilot, and then the AI copilot through its real API, land at a port, dock at a station in orbit and fly to a moon, in a
#   hidden window. Each says once what it does, in its own color, and it asks before the station answers. The AI hears the question
#   and the answer, but no line about a target, and not that it has arrived itself.
#   FLIGHTS=1,4 flies only these.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 900 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/autopilot-says.txt"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code|BOX '
mkdir -p "$USER_FOLDER/data/modules"
cat > "$USER_FOLDER/data/modules/SaysTest.lua" <<'LUA'
local Equipment, Event, Game, Space = require 'Equipment', require 'Event', require 'Game', require 'Space'
local ui = require 'pigui'
local Destination = require 'pigui.modules.destination'
local Radio = require 'modules.AIBridge.Radio'
local TimeInfo = require 'pigui.modules.time-info'

local function say(...) print('SAYSTEST ' .. string.format(...)) end
local function named(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end
local function station(ground)
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do
		if s:IsGroundStation() == ground and s.path:GetSystemBody().parent.name == 'Mars' then return s end
	end
end
local function port() return station(true) end
local function orbital() return station(false) end

-- The two pilots do not fly to the same moon: a place that is reached again within ten minutes is not told
local flights = {
	{ who = 'autopilot', to = port, word = 'land' },
	{ who = 'autopilot', to = orbital, word = 'dock' },
	{ who = 'autopilot', to = function() return named('Deimos') end },
	{ who = 'ai', to = port, word = 'land' },
	{ who = 'ai', to = orbital, word = 'dock' },
	{ who = 'ai', to = function() return named('Phobos') end },
}
local only = '@FLIGHTS@'
if only ~= '' then
	local some = {}
	for n in only:gmatch('%d') do table.insert(some, flights[tonumber(n)]) end
	flights = some
end

local P
local n, phase, since, first, body, told = 1, 'start', 0, 0, nil, 0
local heard = {} -- what the AI is told, in this flight

-- The player's button 'Let the AI fly'
local function letTheAIFly()
	for _, cb in ipairs(Event.callbacks.onGameStart) do
		if debug.getinfo(cb.func).source:find('AIBridge', 1, true) then
			for i = 1, 60 do
				local name, v = debug.getupvalue(cb.func, i)
				if not name then break end
				if name == 'S' then v.allowed = true return end
			end
		end
	end
	say('FAIL the AI may not fly')
end

-- Where this line stands in the list, and how many times
local function find(list, text, sender)
	local at, times = nil, 0
	for i, line in ipairs(list) do
		if line.text == text and (line.sender or '') == sender then at, times = at or i, times + 1 end
	end
	return at, times
end

local function hears(text)
	for i, line in ipairs(heard) do if line:sub(-#text) == text then return i end end
end

local function check(f)
	local who, label = TimeInfo.who[f.who], body.label
	local name = who.name .. ' to ' .. label
	local function fail(...) say('FAIL %s: %s', name, string.format(...)) end
	local lines, all = {}, Game.GetCommsLines()
	for i = first + 1, #all do
		table.insert(lines, all[i])
		say('  %s: "%s"', all[i].sender or '', all[i].text)
	end
	for _, text in ipairs(heard) do say('  the AI hears: "%s"', text) end

	-- one line, once, in the color of the pilot. Returns its place
	local function told_once(text, sender)
		local at, times = find(lines, text, sender)
		if times ~= 1 then fail('"%s" comes %d times', text, times) end
		if at and tostring(Destination.logColor(lines[at])) ~= tostring(who.color) then fail('"%s" has the wrong color', text) end
		return at
	end

	local reached = who.name .. ' has reached ' .. label
	if f.word then
		local question, begins = label .. ', asking for clearance to ' .. f.word .. '.', who.name .. ' begins to ' .. f.word .. ' at ' .. label
		local sender = P.label .. (f.who == 'ai' and ' AI copilot' or ' autopilot')
		local at, later = told_once(question, sender), told_once(begins, '')
		local answer = at and lines[at + 1]
		if not answer or answer.sender ~= label then fail('the answer of the station does not follow the question') end
		if at and later and later < at then fail('it lands before it has asked') end
		if find(lines, reached, '') then fail('"%s" after docking is one line too many', reached) end
		local q, a = hears(sender .. ': ' .. question), answer and hears(label .. ': ' .. answer.text)
		if not q or not a or a < q then fail('the AI does not hear the question and then the answer') end
		if not hears(begins) then fail('the AI does not hear that the landing begins') end
	else
		told_once(reached, '')
		if f.who == 'ai' and hears(reached) then fail('the AI is told that it has arrived itself') end
		if f.who ~= 'ai' and not hears(reached) then fail('the AI does not hear that the autopilot has arrived') end
	end
	for _, text in ipairs(heard) do
		if text:find(' targets? ') or text:find(' has targeted ') then fail('the AI hears about a target: "%s"', text) end
	end
	say('checked: %s', name)
end

Event.Register('onGameStart', function()
	P = Game.player
	local hear = Radio.hear
	Radio.hear = function(message) table.insert(heard, message.text) return hear(message) end
	if (P['autopilot_cap'] or 0) == 0 then
		local set, autopilot = P:GetComponent('EquipSet'), Equipment.Get('misc.autopilot'):Instance()
		local slot = set:GetFreeSlotForEquip(autopilot)
		if not slot or not set:Install(autopilot, slot) then say('FAIL the autopilot does not fit') end
		P:UpdateEquipStats()
	end
	say('started')
end)
Event.Register('onPlayerShipLost', function() say('FAIL the ship is lost') say('ready') flights = {} end)

ui.registerModule('game', { id = 'autopilot-says-test', draw = function()
	local f, now = flights[n], ui.getTime()
	if not P or not f then return end
	if phase == 'start' then
		if P.flightState == 'DOCKED' and now - since > 2 then P:Undock() since = now end
		if P.flightState ~= 'FLYING' then return end
		P:CancelAI()
		P:SetFlightControlState('CONTROL_MANUAL')
		P:SetNavTarget(nil)
		P:SetFuelPercent(100)
		Space.PutShipIntoOrbit(P, named('Mars'))
		body = f.to()
		if not body then say('FAIL flight %d: there is no such place', n) say('ready') flights = {} return end
		phase, since = 'order', now
	elseif phase == 'order' and now - since > 1 then
		first, heard = #Game.GetCommsLines(), {}
		if f.who == 'ai' then
			letTheAIFly() -- not at the start of the game: the AI bridge may start after this test, and takes it back
			say('order %s body:%d', f.word and 'dock' or 'fly_to', body.path.bodyIndex)
		else
			P:SetFlightControlState('CONTROL_AUTOPILOT')
			if f.word then P:AIDockWith(body) else P:AIFlyTo(body) end
			P:SetNavTarget(body)
		end
		phase, since = 'leave', now
	elseif phase == 'leave' then
		if P:GetAIDestination() == body then phase = 'fly'
		elseif now - since > 20 then say('FAIL flight %d: nobody flies to %s', n, body.label) say('ready') flights = {} end
	elseif phase == 'fly' then
		if now - told > 5 then
			told = now
			say('%s to %s: %.0f km, %s, %s, fuel %.0f%%', f.who, body.label, P:DistanceTo(body) / 1000, Game.GetTimeAcceleration(), P.flightState, P.fuel)
			-- each important message sets the speed of time to 1x. The autopilot slows time down for the approach by itself (cs53)
			if P.flightState == 'FLYING' then Game.SetTimeAcceleration('10000x') end
		end
		if f.word and P.flightState == 'DOCKED' or not f.word and not P:GetAIDestination() then
			Game.SetTimeAcceleration('1x')
			phase, since = 'there', now
		elseif f.word and P.flightState == 'FLYING' and not P:GetAIDestination() then
			say('FAIL flight %d: the ship gave up %.1f km from %s', n, P:DistanceTo(body) / 1000, body.label)
			phase, since = 'there', now
		end
	elseif phase == 'there' and now - since > 3 then
		check(f)
		n, phase, since = n + 1, 'start', now
		if not flights[n] then say('ready') end
	end
end })
LUA
sed -i '' "s/@FLIGHTS@/${FLIGHTS:-}/" "$USER_FOLDER/data/modules/SaysTest.lua"

cd "$ROOT"
"${PIONEER:-$ROOT/build/pioneer}" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show what the game said and the reason, and stop the game
fail() {
  grep -E "SAYSTEST|$ERRORS" "$LOG" | tail -n 80 || true
  echo "[autopilot-says] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function call - Ask the game as the AI does. Arguments: the request in JSON
call() {
  curl -s -m 20 -H 'Content-Type: application/json' -H "@$HOME/token" -H 'User-Agent:' -d "$1" "http://127.0.0.1:$PORT/rpc"
}

# Function order - Fly as the AI does. Arguments: the action, and the handle of the place
order() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" id
  PORT=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info")
  sed -n 's/.*"token": *"\([^"]*\)".*/X-Pioneer-Token: \1/p' "$info" > "$HOME/token"
  id=$(call '{"client":"test","method":"status","params":{}}' | sed -n 's/.*"game":"\([^"]*\)".*/\1/p')
  call "{\"client\":\"test\",\"method\":\"fly\",\"params\":{\"action\":\"$1\",\"target\":\"$2\"},\"game\":\"$id\"}" > "$HOME/answer" || fail "$1 $2: no answer"
  grep -q '"started"' "$HOME/answer" || fail "$1 $2: $(cut -c1-600 "$HOME/answer")"
}

GIVEN=0
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'SAYSTEST ready' "$LOG"; do
  kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
  if grep -Eq "$ERRORS" "$LOG"; then fail "the game reported an error"; fi
  if [ "$(grep -c 'SAYSTEST order' "$LOG" || true)" -gt "$GIVEN" ]; then
    GIVEN=$((GIVEN + 1))
    # shellcheck disable=SC2046 # two words: the action and the place
    order $(sed -n 's/.*SAYSTEST order //p' "$LOG" | sed -n "${GIVEN}p")
  fi
  sleep 0.2
done
if grep -q 'SAYSTEST FAIL' "$LOG"; then fail "a line is wrong"; fi
grep 'SAYSTEST' "$LOG" | sed 's/^.*SAYSTEST/ /'
kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E "$ERRORS" "$LOG"; then fail "the game reported an error"; fi
echo "The autopilot and the AI copilot ask a station before it answers, and say once what they do. The AI hears it."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs87.
#-------------------------------------------------------------------------------------/
