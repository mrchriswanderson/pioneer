#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/black-box.sh
# Version: 1.0.0
# Changed: 2027-01-01 09:45:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs98 -- CustomCodeDoc/change-sets/cs98-abandon-and-black-box.md
#   The black box. Two hidden games: the ship bumps into another one, is shot at, hit by a missile and crashes on Mars. Each has its entry with
#   the speed, the side, the damage and who was flying. The Log Book shows them in the order of the dates, the AI reads them, and after
#   the loss of the ship and after loading the game they are still there. Docking makes no entry.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 300 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
mkdir -p "$MODULES"
cat > "$MODULES/BlackBoxTest.lua" <<'LUA'
local Event, Game, Space = require 'Event', require 'Game', require 'Space'
local ShipData, Timer = require 'ShipData', require 'Timer'
local FlightLog = require 'modules.FlightLog.FlightLog'
local BlackBox = require 'modules.BlackBox.BlackBox'
local EscapePod = require 'modules.EscapePod.EscapePod'
local Practice = require 'modules.AIBridge.Practice'
local Missile = require 'Equipment'
local InfoView = require 'pigui.views.info-view'
local ui = require 'pigui'
local WHAT = require 'modules.BlackBoxTestWhat'

local function say(...) print('BOXTEST ' .. string.format(...)) end
local function expect(ok, ...) if not ok then say('FAIL ' .. string.format(...)) end end

-- What is drawn, and a button that is clicked in the next frame
local words, press = {}, nil
local real = { button = ui.button, text = ui.text, textWrapped = ui.textWrapped }
ui.button = function(name, ...)
	local clicked = real.button(name, ...)
	words[#words + 1] = '[' .. name .. ']'
	if press == name then press = nil return true end
	return clicked
end
ui.text = function(text, ...) words[#words + 1] = tostring(text) return real.text(text, ...) end
ui.textWrapped = function(text, ...) words[#words + 1] = tostring(text) return real.textWrapped(text, ...) end
local screen = ''
ui.registerModule('notification', { id = 'BOXTEST-words', draw = function() screen, words = table.concat(words, '|'), {} end })
local function shows(text) return screen:find(text, 1, true) ~= nil end

-- Steps: when 'ready', or after half a second, 'go'. A step that waits too long is a failure
local steps, at, since
local function run()
	local step = steps and steps[at]
	if not step then return end
	local waited = ui.getTime() - since
	if step.ready and not step.ready() then
		if waited > (step.limit or 20) then say('FAIL step %d never came: %s. On the screen: %s', at, step.name or '', screen:sub(1, 1500)) say('done') steps = nil end
		return
	end
	if not step.ready and waited < (step.after or 0.5) then return end
	at, since = at + 1, ui.getTime()
	step.go()
end
local function start(list) steps, at, since = list, 1, ui.getTime() end
ui.registerModule('game', { id = 'BOXTEST-steps', showInHyperspace = true, draw = function() run() end })

local P, other, side, count
local told = 0
local function named(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end
local function array(t) return t or {} end
local function read() return BlackBox.read({ limit = 40 }, array).entries end
local function newest(text) for _, e in ipairs(read()) do if e.what:find(text, 1, true) then return e end end end
local function show(e) say('%s: %s, %s, %s, shields %s, hull %s, %s, %s', e.date, e.what, tostring(e.speed), tostring(e.side), e.shields_lost, e.hull_lost, e.flown_by, e.place) end

-- Straight at the other ship, 10 m/s faster than it
local function ram()
	local way = other:GetPositionRelTo(P)
	P:SetVelocity(other:GetVelocity() + way:normalized() * (way:length() > 100 and 40 or 10))
	if ui.getTime() - told > 5 then told = ui.getTime() say('%.0f m to go', way:length()) end
	local seen = ShipData.where(other).position
	side = math.abs(seen[1]) > math.abs(seen[2]) and math.abs(seen[1]) > math.abs(seen[3]) and (seen[1] > 0 and 'right' or 'left')
		or math.abs(seen[2]) > math.abs(seen[3]) and (seen[2] > 0 and 'above' or 'below') or (seen[3] > 0 and 'behind' or 'in front')
end

local steps_of_play = {
	{ after = 1, go = function() P = Game.player expect(#read() == 0, 'there are %d entries before anything happened', #read()) P:Undock() end },
	{ ready = function() return P.flightState == 'FLYING' end, go = function()
		expect(#read() == 0, 'leaving the station made an entry')
		Space.PutShipIntoOrbit(P, named('Mars'))
		Game.SetView('WorldView')
	end },
	{ after = 1, go = function() -- the ship is at its new place now
		other = Space.SpawnShipNear('coronatrix', P, 0.3, 0.4)
		other:SetLabel('BUMPED-1')
		other:SetInvulnerable(true)
	end },
	{ ready = function() if newest('BUMPED-1') then return true end ram() end, limit = 60, name = 'the bump', go = function()
		local e = newest('BUMPED-1')
		show(e)
		local speed = tonumber(e.speed:match('[%d.]+'))
		expect(speed > 2 and speed < 20, 'the blow was at %s', e.speed)
		expect(e.flown_by == 'you', 'flown by %s', e.flown_by)
		say('the other ship was mostly: %s', side)
		P:SetVelocity(other:GetVelocity() - other:GetPositionRelTo(P):normalized() * 50)
		P:SetHullPercent(100)
		other = Space.SpawnShipNear('coronatrix', P, 1, 1)
		other:SetLabel('SHOOTER-1')
		Practice.install(other, Practice.PLAYER)
		other:AIKill(P)
		P:AIEnterLowOrbit(named('Mars'))
	end },
	{ ready = function() return newest('Shots of SHOOTER-1') end, limit = 90, name = 'the shots', go = function() end },
	{ after = 2, go = function()
		local e = newest('Shots of SHOOTER-1')
		show(e)
		expect(e.flown_by == 'the autopilot', 'flown by %s', e.flown_by)
		expect(e.hull_lost ~= '0%' or e.shields_lost ~= '0%', 'the shots did no damage')
		expect(e.side, 'nobody knows where the shots hit')
		other:CancelAI()
		other:SetInvulnerable(true)
		P:CancelAI()
		P:SetHullPercent(100)
		P:SetAngVelocity(Vector3(0, 0, 0))
		other = Space.SpawnShipNear('coronatrix', P, 2, 2) -- a new one, because the first has flown away
		other:SetLabel('LAUNCHER-1')
	end },
	{ after = 1, go = function()
		-- a small one, or it is the end of the ship
		local missile = other:SpawnMissile({ shipType = 'missile_guided', guided = true, warheadSize = 5, fuzeRadius = 30, effectiveRadius = 800, chargeEffectiveness = 1, ecmResist = 1 }, P)
		Timer:CallEvery(2, function() if not missile:exists() then return true end missile:Arm() end)
	end },
	{ ready = function() return newest('Missile of LAUNCHER-1') or EscapePod.active() end, limit = 40, name = 'the missile', go = function()
		local e = newest('Missile of LAUNCHER-1')
		if e then show(e) end
		count = #read()
		InfoView:SwitchTo('captainsLog')
		Game.SetView('InfoView')
	end },
	{ go = function()
		expect(shows('Black box'), 'the page does not show it')
		expect(shows('The ship touched BUMPED-1') or shows('The ship scraped along BUMPED-1'), 'the page does not show the bump')
		local last, n
		n = 0
		for e in FlightLog:GetLogEntries({ BlackBox = true, Comms = true, Notice = true, Station = true, System = true }, nil, true) do
			expect(not last or last <= e.sort_date, 'the Log Book is not in the order of the dates')
			last = e.sort_date
			if e:GetType() == 'BlackBox' then n = n + 1 end
		end
		expect(n == count, 'the Log Book has %d of %d entries', n, count)
		Game.SetView('WorldView')
		if not EscapePod.active() then P:SetVelocity(P:GetPositionRelTo(P.frameBody):normalized() * -60000) end
	end },
	{ ready = function() return EscapePod.active() and P.shipId == 'escape_pod' end, limit = 120, name = 'the loss', go = function() end },
	{ after = 2, go = function()
		local r = BlackBox.read({}, array)
		show(r.entries[1])
		expect(r.lost_ships and #r.lost_ships == 1, 'the lost ship is not there')
		expect(r.entries[1].hull_lost ~= '0%', 'the last blow took no hull')
		say('the last minute of %s: %s', r.lost_ships[1].ship, tostring(r.lost_ships[1].last_minute))
		expect(#BlackBox.lastMinute(array).rows > 2, 'the last minute has no rows')
		count = #read()
		EscapePod.skip()
	end },
	{ ready = function() return P:GetDockedWith() end, limit = 90, name = 'the station', go = function()
		expect(#read() == count, 'the pod or the docking made an entry: %d, before %d', #read(), count)
		Game.SaveGame('box')
		say('saved with %d entries', #read())
		say('done')
	end },
}
local after_load = {
	{ after = 1, go = function()
		say('loaded with %d entries', #read())
		expect(#read() >= 3 and newest('BUMPED-1') and newest('SHOOTER-1') and newest('LAUNCHER-1'), 'entries are gone')
		expect(#BlackBox.lastMinute(array).rows > 2, 'the last minute is gone')
		say('done')
	end },
}
Event.Register('onGameStart', function() start(WHAT == 'play' and steps_of_play or after_load) end)
local loaded
ui.registerModule('mainMenu', { id = 'box-test', draw = function()
	if WHAT ~= 'load' or loaded then return end
	loaded = true
	Game.LoadGame('box')
end })
LUA

# Function play - Play one game until it is done, and show what it says
# Arguments: the part, and the option that starts a game
play() {
  local part=$1 seconds=0 status=0; shift
  echo "return '$part'" > "$MODULES/BlackBoxTestWhat.lua"
  LOG="$HOME/$part.txt"
  echo "$part"
  build/pioneer "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  local game=$!
  until grep -q 'BOXTEST done' "$LOG"; do
    kill -0 "$game" 2>/dev/null || { tail -n 30 "$LOG"; echo "[black-box] Error: $part: the game stopped by itself" >&2; exit 1; }
    seconds=$((seconds + 1))
    [ "$seconds" -lt 900 ] || { kill -KILL "$game"; grep 'BOXTEST' "$LOG" | tail -n 20 || true; echo "[black-box] Error: $part: nothing came of it" >&2; exit 1; }
    sleep 0.2
  done
  kill -TERM "$game"
  wait "$game" || status=$?
  grep 'BOXTEST' "$LOG" | sed 's/^.*BOXTEST/ /'
  [ "$status" -eq 0 ] || { echo "[black-box] Error: $part: the game ended with exit status $status" >&2; exit 1; }
  if grep -q 'BOXTEST FAIL' "$LOG"; then exit 1; fi
  if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then echo "[black-box] Error: $part: the game reported an error" >&2; exit 1; fi
}

cd "$ROOT"
play play -sa=0,0,0,0,18
play load -game

echo "The black box records what touches and hits the ship, and keeps it after a loss."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs98.
#-------------------------------------------------------------------------------------/
