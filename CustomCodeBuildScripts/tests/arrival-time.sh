#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/arrival-time.sh
# Version: 1.0.0
# Changed: 2027-01-01 08:30:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs97 -- CustomCodeDoc/change-sets/cs97-calm-map.md
#   The autopilot flies to a moon, to a station, to another planet and into an orbit, in a hidden window. The time until
#   arrival that the screen and the AI get is compared with the time that it really took.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 240 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/arrival-time.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
mkdir -p "$MODULES"
cat > "$MODULES/ArrivalTimeTest.lua" <<'LUA'
local Event, Game, Space = require 'Event', require 'Game', require 'Space'
local ui = require 'pigui'
local ShipData = require 'ShipData'
local Destination = require 'pigui.modules.destination'
local ObjectData = require 'pigui.modules.object-data'

local function say(...) print('TIMETEST ' .. string.format(...)) end
local function named(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end
local function station()
	for _, b in ipairs(Space.GetBodies('SpaceStation')) do
		if not b:IsGroundStation() and b.path:GetSystemBody().parent.name == 'Mars' then return b end
	end
end
local ALLOWED = 0.15 -- of the time that is really left
local P

local flights = {
	{ name = 'to a moon', speed = '100x', go = function() P:AIFlyTo(named('Deimos')) end, to = function() return named('Deimos') end },
	{ name = 'into an orbit', speed = '100x', go = function() P:AIEnterLowOrbit(named('Mars')) end, to = function() return named('Mars') end },
	{ name = 'to a station', speed = '100x', from = 'Deimos', go = function() P:AIDockWith(station()) end, to = station,
		there = function() return P:DistanceTo(station()) < 16500 end },
	{ name = 'to another planet', speed = '10000x', go = function() P:AIFlyTo(named('Earth')) end, to = function() return named('Earth') end },
}

local function check(f)
	local s = f.samples
	local total = Game.time - f.start
	if #s < 20 then return say('FAIL %s: the time was known only %d times', f.name, #s) end
	-- an orbit begins when the way there ends, and then there is no number
	local arrived = f.orbit and s[#s].time + s[#s].left or Game.time
	local words, bad = {}, 0
	for _, part in ipairs({ 0, 0.1, 0.25, 0.5, 0.75, 0.9 }) do
		local at, sample = f.start + part * (arrived - f.start)
		for _, x in ipairs(s) do if x.time >= at then sample = x break end end
		if sample then
			local real = arrived - sample.time
			local off = (sample.left - real) / math.max(real, 60)
			if math.abs(off) > ALLOWED then bad = bad + 1 end
			table.insert(words, string.format('%d%%: %s, really %s (%+.0f%%)', part * 100, Destination.duration(sample.left), Destination.duration(real), off * 100))
		end
	end
	say('%s, %s in all, known for %.0f%% of it: %s', f.name, Destination.duration(total), f.known / f.all * 100, table.concat(words, '; '))
	if bad > 0 then say('FAIL %s: %d times more than %d%% off', f.name, bad, ALLOWED * 100) end
	if f.known / f.all < 0.7 then say('FAIL %s: too often without a number', f.name) end
	if not f.text or not f.text:find(', there in %d+ ') then say('FAIL %s: the line says "%s"', f.name, tostring(f.text)) end
	say('the line: %s', tostring(f.text))
end

local index, phase, last = 0, 'next', 0
local started = false
Event.Register('onGameStart', function() started = true end)
ui.registerModule('game', { id = 'arrival-time-test', draw = function()
	if not started then return end
	P = Game.player
	local f = flights[index]
	if phase == 'next' then
		index = index + 1
		f = flights[index]
		if not f then phase = 'end' say('ready') return end
		if P.flightState == 'DOCKED' then P:SetInvulnerable(true) P:Undock() end
		phase = 'start'
	elseif phase == 'start' and P.flightState == 'FLYING' then
		P:SetFuelPercent(100)
		Space.PutShipIntoOrbit(P, named(f.from or 'Mars'))
		if f.name == 'into an orbit' then Space.PutShipIntoOrbit(P, named('Deimos')) end
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		f.go()
		f.samples, f.start, f.known, f.all, f.orbit, last = {}, Game.time, 0, 0, f.name == 'into an orbit', Game.time
		Game.SetTimeAcceleration(f.speed)
		phase = 'fly'
	elseif phase == 'fly' and Game.time > last then
		local left, body = ShipData.timeLeft()
		local step = Game.time - last
		last = Game.time
		f.all = f.all + step
		if left then
			f.known = f.known + step
			table.insert(f.samples, { time = Game.time, left = left })
			if #f.samples == 20 then -- the data panel must not show another time than the line
				local text = '?'
				for _, line in ipairs(ObjectData.of(body).lines) do if line[1] == 'Time to reach it' then text = line[2] end end
				if text ~= 'about ' .. Destination.duration(left) then say('FAIL %s: the panel says "%s", the line %s', f.name, text, Destination.duration(left)) end
			end
			if body ~= f.to() then say('FAIL %s: the time is for %s', f.name, body.label) end
			f.text = f.text or Destination.describe(body)
			local told = ShipData.now().autopilot.time_left
			if math.abs(told - left) > 1 then say('FAIL %s: the AI reads %s s, not %.0f', f.name, tostring(told), left) end
		end
		if f.there and f.there() or not P:GetCurrentAICommand() then
			Game.SetTimeAcceleration('1x')
			check(f)
			P:SetFlightControlState('CONTROL_MANUAL')
			phase = 'next'
		end
	end
end })
LUA

cd "$ROOT"
"${PIONEER:-$ROOT/build/pioneer}" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 EnableAIBridge=0 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'TIMETEST ready' "$LOG"; do
  # An error opens a message and waits for a click.
  if grep -E "$ERRORS" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[arrival-time] Error: an error in the game" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep TIMETEST "$LOG"
if grep -qE "$ERRORS|TIMETEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[arrival-time] Error: a check failed, or exit status $status" >&2
  exit 1
fi
echo "The time until arrival is right for a moon, an orbit, a station and another planet, and the AI reads the same."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs97.
#-------------------------------------------------------------------------------------/
