#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/time-speed.sh
# Version: 1.0.0
# Changed: 2026-12-30 10:48:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs56 -- CustomCodeDoc/change-sets/cs56-time-speed.md
#   Looks at what the time buttons draw, in a hidden window: at every speed while docked, paused, on the system map, and
#   in flight close to the station, where time runs slower than what was asked for. The speed must stand beside the date,
#   one button must be light and pulse unless time is at 1x or paused, and one has a frame when more was asked for.
#   The color and the line above must say who set the speed: the player, the AI copilot through its real API, the game,
#   and the autopilot. The autopilot's reason comes from cs53, so here a stand-in gives it.
#   It does not use the mouse or a key, and does not look at the picture.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 90 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/time-speed.txt"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: |BOX '
mkdir -p "$USER_FOLDER/data/modules"
cat > "$USER_FOLDER/data/modules/TimeSpeedTest.lua" <<'LUA'
local Engine, Event, Game, Lang = require 'Engine', require 'Event', require 'Game', require 'Lang'
local Space = require 'Space'
local ui = require 'pigui'
local TimeInfo = require 'pigui.modules.time-info'
local lc, lui = Lang.GetResource('core'), Lang.GetResource('ui-core')

local function say(...) print('SPEEDTEST ' .. string.format(...)) end
local function label(name) return name == 'paused' and lc.PAUSED or name end
local function tooltip(name) return string.interp(lui.HUD_REQUEST_TIME_ACCEL, { time = label(name) }) end

-- What the time window drew last: its texts, the button in the color of the current speed, and the one with a frame
local inside, drawn = false, nil
local darkest, lightest, color = 255, 0, nil -- how light it was since the step began, and its lightest color
local function luma(c) return 0.3 * c.r + 0.59 * c.g + 0.11 * c.b end
local real = { window = ui.window, text = ui.textShadowed, button = ui.iconButton, rect = ui.addRect }
ui.window = function(name, params, fun)
	if name ~= 'Time' then return real.window(name, params, fun) end
	return real.window(name, params, function()
		inside, drawn = true, { texts = {}, running = {}, framed = {} }
		fun()
		inside = false
	end)
end
ui.textShadowed = function(text, ...)
	if inside then table.insert(drawn.texts, text) end
	return real.text(text, ...)
end
ui.iconButton = function(id, icon, tip, variant, ...)
	if inside then
		drawn.last = id
		if tip == nil then -- only the button of the current speed gets its tooltip later
			table.insert(drawn.running, id)
			local l = luma(variant.normal)
			if l > lightest then color = variant.normal end
			darkest, lightest = math.min(darkest, l), math.max(lightest, l)
		end
	end
	return real.button(id, icon, tip, variant, ...)
end
ui.addRect = function(...)
	if inside then table.insert(drawn.framed, drawn.last) end
	return real.rect(...)
end

-- The player lets the AI fly
local allow = false
local real_button = ui.button
ui.button = function(name, ...)
	local clicked = real_button(name, ...)
	if allow and name == 'Let the AI fly' then allow = false return true end
	return clicked
end

local function mars() for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == 'Mars' then return b end end end

local function ask(speed) return function() Game.SetTimeAcceleration(speed) end end
local steps = {}
for _, speed in ipairs { '1x', '10x', '100x', '1000x', '10000x', 'paused' } do
	table.insert(steps, { name = 'docked, ' .. speed, act = ask(speed), speed = speed })
end
table.insert(steps, { name = 'system map, 100x', act = function() Game.SetView('SystemView') Game.SetTimeAcceleration('100x') end, speed = '100x' })
table.insert(steps, { name = 'the AI sets 1000x', act = function() Game.SetView('WorldView') Game.SetTimeAcceleration('1x') allow = true say('ask') end,
	speed = '1000x', wait = function() return Game.GetTimeAcceleration() == '1000x' end, who = 'ai', line = '^AI copilot set 1000x$' })
table.insert(steps, { name = 'the player takes over', act = ask('100x'), speed = '100x' })
table.insert(steps, { name = 'in flight, 1x', act = function()
	Game.SetView('WorldView')
	Game.SetTimeAcceleration('1x')
	if not Game.player:Undock() then say('FAIL the ship cannot take off') end
end, flying = true, speed = '1x' })
for _, asked in ipairs { '1000x', '10000x' } do
	table.insert(steps, { name = 'in flight, asked for ' .. asked, act = ask(asked), flying = true, asked = asked, who = 'game', line = '^Game: 1x at most this close to ' })
end
table.insert(steps, { name = 'near Mars', act = function() Space.PutShipIntoOrbit(Game.player, mars()) end, asked = '10000x', who = 'game', line = '^Game: 10+x at most this close to Mars$' })
table.insert(steps, { name = 'the autopilot slows down', act = function() Game.GetSlowedFor = function() return 'Phobos', 4e6, 240 end end,
	asked = '10000x', who = 'autopilot', line = '^Autopilot: 10+x, Phobos is 4 minutes away$' })

local function check(s)
	local now, asked = Game.GetTimeAcceleration(), Game.GetRequestedTimeAcceleration()
	if s.speed and now ~= s.speed then say('FAIL %s: time runs at %s', s.name, now) end
	if s.asked and (asked ~= s.asked or now == asked) then say('FAIL %s: time runs at %s, asked for %s', s.name, now, asked) end
	if not drawn then return say('FAIL %s: no time window', s.name) end
	local slower = now ~= asked
	local line = not drawn.texts[1]:find(' %- %d%d:%d%d:%d%d$') and table.remove(drawn.texts, 1) or nil -- above the date
	if s.line and not (line or ''):find(s.line) or line and not s.line then say('FAIL %s: the line is %s', s.name, tostring(line)) end
	local want_color = TimeInfo.who[s.who or 'player'].color
	local part = luma(color) / luma(want_color) -- a slow game may miss the lightest moment of the pulse
	if math.abs(color.r - want_color.r * part) + math.abs(color.g - want_color.g * part) + math.abs(color.b - want_color.b * part) > 20 then say('FAIL %s: the color is %s', s.name, tostring(color)) end
	if drawn.texts[2] ~= label(now) then say('FAIL %s: the text is %s', s.name, tostring(drawn.texts[2])) end
	local want = slower and string.interp(lui.HUD_TIME_ACCEL_ASKED, { time = label(asked) }) or nil
	if drawn.texts[3] ~= want then say('FAIL %s: the second text is %s', s.name, tostring(drawn.texts[3])) end
	if #drawn.running ~= 1 or drawn.running[1] ~= tooltip(now) then say('FAIL %s: %d buttons have the color, the first is %s', s.name, #drawn.running, tostring(drawn.running[1])) end
	if #drawn.framed ~= (slower and 1 or 0) or slower and drawn.framed[1] ~= tooltip(asked) then say('FAIL %s: %d buttons have a frame', s.name, #drawn.framed) end
	-- The others have 75. Even its darkest color must be far from that
	if darkest < 110 then say('FAIL %s: the button is too dark, %d', s.name, math.floor(darkest)) end
	local pulses = lightest - darkest > 20
	if pulses ~= (now ~= '1x' and now ~= 'paused' and not s.steady) then say('FAIL %s: the button goes from %d to %d', s.name, math.floor(darkest), math.floor(lightest)) end
	say('checked: %s: %s [%s], light %d to %d', s.name, table.concat(drawn.texts, ' | '), line or '', math.floor(darkest), math.floor(lightest))
end

local function steady(on) return function() Engine.SettingsSetInt('SteadyTimeButton', on) end end
table.insert(steps, { name = 'no pulse', act = steady(1), asked = '10000x', who = 'autopilot', line = 'Phobos', steady = true })
table.insert(steps, { name = 'pulse again', act = steady(0), asked = '10000x', who = 'autopilot', line = 'Phobos' })

local at, since, started = 1, nil, false
Event.Register('onGameStart', function() started = true end)
ui.registerModule('game', { id = 'time-speed-test', draw = function()
	local s = steps[at]
	if not started or not s then return end
	local now = ui.getTime()
	if not since then
		since = now
		s.act()
	end
	if s.flying and Game.player.flightState ~= 'FLYING' then since = now return end -- it leaves the station
	if s.wait and not s.wait() then since = now return end
	if now - since < 0.3 then darkest, lightest = 255, 0 end -- the color of the step before
	if now - since < 2.4 then return end
	check(s)
	at, since, drawn = at + 1, nil, nil
	if not steps[at] then say('ready') end
end })
LUA

cd "$ROOT"
"$ROOT/build/pioneer" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function ask_1000x - Set the speed as the AI does
ask_1000x() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port
  sleep 1 # the player's click on 'Let the AI fly' takes a frame
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info")
  sed -n 's/.*"token": *"\([^"]*\)".*/X-Pioneer-Token: \1/p' "$info" > "$HOME/token"
  curl -s -m 20 -H 'Content-Type: application/json' -H "@$HOME/token" -H 'User-Agent:' \
    -d '{"client":"test","method":"status","params":{}}' "http://127.0.0.1:$port/rpc" > "$HOME/answer"
  curl -s -m 20 -H 'Content-Type: application/json' -H "@$HOME/token" -H 'User-Agent:' \
    -d "{\"client\":\"test\",\"method\":\"time\",\"params\":{\"acceleration\":\"1000x\"},\"game\":\"$(sed -n 's/.*"game":"\([^"]*\)".*/\1/p' "$HOME/answer")\"}" "http://127.0.0.1:$port/rpc" | cut -c1-200
  echo
}

ASKED=false
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'SPEEDTEST ready' "$LOG"; do
  if grep -E "$ERRORS|SPEEDTEST FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[time-speed] Error: the time window is wrong" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  if [ "$ASKED" = false ] && grep -q 'SPEEDTEST ask' "$LOG"; then ASKED=true; ask_1000x; fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep SPEEDTEST "$LOG"
if grep -qE "$ERRORS|SPEEDTEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[time-speed] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The speed stands beside the date and its button is light and pulses, and its color and the line say who set it."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs56.
#-------------------------------------------------------------------------------------/
