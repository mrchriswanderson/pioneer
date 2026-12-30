#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/arrival-time.sh
# Version: 1.0.0
# Changed: 2026-12-30 12:00:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs60 -- CustomCodeDoc/change-sets/cs60-arrival-time.md
#   Is the arrival time on the screen true? The autopilot flies to a moon, to a station, into an orbit and to a port on the
#   ground, in a hidden window and with fast time. Each time that was shown on the way is compared with the real arrival.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 420 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/arrival-time.txt"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: |BOX '
mkdir -p "$USER_FOLDER/data/modules"
cat > "$USER_FOLDER/data/modules/ArrivalTimeTest.lua" <<'LUA'
local Event, Game, Space = require 'Event', require 'Game', require 'Space'
local ui = require 'pigui'
local Destination = require 'pigui.modules.destination'

local function say(...) print('ETATEST ' .. string.format(...)) end
local function named(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end
local function first(test) for _, b in ipairs(Space.GetBodies('SpaceStation')) do if test(b) then return b end end end

-- A time on the screen may be wrong by this part of it, or by this many seconds
local PART, SECONDS = 0.1, 60
local P
local flights = {
	{ name = 'to a moon', call = 'AIFlyTo', target = function() return named('Deimos') end },
	{ name = 'to a station', call = 'AIDockWith', from = 'Deimos', target = function() return first(function(s) return not s:IsGroundStation() and s.path:GetSystemBody().parent.name == 'Mars' end) end },
	{ name = 'into an orbit', call = 'AIEnterLowOrbit', target = function() return named('Phobos') end },
	{ name = 'to a port', call = 'AIFlyTo', target = function() return first(function(s) return s:IsGroundStation() and s.path:GetSystemBody().parent.name == 'Mars' end) end },
}

-- FLIGHTS=2,3 flies only these
local only = '@FLIGHTS@'
if only ~= '' then
	local some = {}
	for n in only:gmatch('%d') do table.insert(some, flights[tonumber(n)]) end
	flights = some
end

local flight, phase, body, began, samples, since, told = 1, 'start', nil, 0, {}, nil, 0

local function finish(f)
	local arrived, worst, wrong = Game.time, 0, 0
	for _, s in ipairs(samples) do
		local left = arrived - s.time
		local off = s.seconds - left
		if left > SECONDS then worst = math.max(worst, math.abs(off) / left) end
		if math.abs(off) > math.max(SECONDS, PART * left) then
			wrong = wrong + 1
			if wrong <= 3 then say('%s: showed %.0f s, but it took %.0f s', f.name, s.seconds, left) end
		end
	end
	say('flight %s: %.0f s, %d times shown, at first %.0f s, worst %.1f%%', f.name, arrived - began, #samples, samples[1] and samples[1].seconds or -1, worst * 100)
	for i = 1, 10 do
		local s = samples[math.ceil(i * #samples / 10)]
		if s then say('  left %.0f s, showed %.0f s', arrived - s.time, s.seconds) end
	end
	if #samples < 10 then say('FAIL %s: hardly a time was shown', f.name) end
	if wrong > 0 then say('FAIL %s: %d of %d times were wrong', f.name, wrong, #samples) end
end

Event.Register('onGameStart', function() P = Game.player end)
Event.Register('onPlayerShipLost', function() say('FAIL the ship is lost') say('ready') end)
ui.registerModule('game', { id = 'arrival-time-test', draw = function()
	local f = flights[flight]
	if not P or not f then return end
	if phase == 'start' then
		if P.flightState == 'DOCKED' and not since then P:Undock() since = true end
		if P.flightState ~= 'FLYING' then return end
		P:SetFlightControlState('CONTROL_MANUAL')
		Space.PutShipIntoOrbit(P, named(f.from or 'Mars'))
		phase = 'go'
	elseif phase == 'go' then
		body, samples, began = f.target(), {}, Game.time
		if not body then say('FAIL %s: there is no such place', f.name) say('ready') flights = {} return end
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		P[f.call](P, body)
		Game.SetTimeAcceleration('10000x') -- cs53 slows it down in good time
		phase = 'fly'
	elseif phase == 'fly' then
		local seconds = P:GetSecondsToArrival()
		if ui.getTime() - told > 5 then
			told = ui.getTime()
			say('%s: %.0f s flown, %s, %.0f km, fuel %.0f%%, shows %s', f.name, Game.time - began, Game.GetTimeAcceleration(), P:DistanceTo(body) / 1000, P.fuel, tostring(seconds))
		end
		if seconds then
			if not Destination.describe(body):find('there in ') then say('FAIL %s: the line has no time', f.name) end
			local last = samples[#samples]
			if not last or Game.time - last.time > 5 then table.insert(samples, { time = Game.time, seconds = seconds }) end
		end
		-- there: the autopilot has nothing more to do, or it docks, or it is in the orbit
		local there = not P:GetAIDestination()
		if f.call == 'AIDockWith' then there = P:DistanceTo(body) < 16e3
		elseif f.call == 'AIEnterLowOrbit' then there = not seconds and #samples > 0 and samples[#samples].seconds < 60 end
		if there then
			finish(f)
			P:CancelAI()
			flight, phase = flight + 1, 'start'
			if not flights[flight] then say('ready') end
		end
	end
end })
LUA
sed -i '' "s/@FLIGHTS@/${FLIGHTS:-}/" "$USER_FOLDER/data/modules/ArrivalTimeTest.lua"

cd "$ROOT"
"$ROOT/build/pioneer" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show what the game said and the reason, and stop the game
fail() {
  grep -E 'ETATEST|^Error|[.]lua:[0-9]+: ' "$LOG" | tail -n 60
  echo "[arrival-time] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

until grep -q 'ETATEST ready' "$LOG"; do
  kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
  if grep -Eq "$ERRORS" "$LOG"; then fail "the game reported an error"; fi
  sleep 0.2
done
grep 'ETATEST' "$LOG" | sed 's/^.*ETATEST/ /'
if grep -q 'ETATEST FAIL' "$LOG"; then fail "a time was wrong"; fi
kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E "$ERRORS" "$LOG"; then fail "the game reported an error"; fi
echo "The arrival time on the screen agrees with the real arrival."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs60.
#-------------------------------------------------------------------------------------/
