#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/destination.sh
# Version: 1.0.1
# Changed: 2027-01-01 08:30:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs57 -- CustomCodeDoc/change-sets/cs57-destination.md
#   Looks at what the flight screen, the system map and the atlas draw at the destination, in a hidden window: with a
#   target of the player and nobody flying, with the autopilot to a moon, a port, a station and an orbit, after the player
#   picks another target in the middle of a flight, with the AI copilot through its real API, and with no target.
#   It does not use the mouse or a key, does not wait for an arrival, and does not look at the picture.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/destination.txt"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: |BOX '
mkdir -p "$USER_FOLDER/data/modules"
cat > "$USER_FOLDER/data/modules/DestinationTest.lua" <<'LUA'
local Equipment, Event, Game, Space = require 'Equipment', require 'Event', require 'Game', require 'Space'
local ui = require 'pigui'
local TimeInfo = require 'pigui.modules.time-info'
local icons = ui.theme.icons

local function say(...) print('DESTTEST ' .. string.format(...)) end
local function named(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end
local function first(test) for _, b in ipairs(Space.GetBodies('SpaceStation')) do if test(b) then return b end end end

-- What was drawn since the step began: the lines about a target, and the colors of the frames
local lines, frames, full = {}, {}, {}
local names, target_drawn, above = {}, false, nil -- cs72: the names beside the icons of the flight screen, and one that is drawn above the target
local drawn, twice = {}, {} -- in this picture; and what one picture had two times
local real = { text = ui.addStyledText, icon = ui.addIcon, button = ui.button }
ui.addStyledText = function(pos, h, v, text, color, ...)
	if color == ui.theme.colors.black then return real.text(pos, h, v, text, color, ...) end -- the edge around a target
	if h == ui.anchor.left and v == ui.anchor.center and (...) == ui.fonts.pionillium.small then -- cs72: a name beside an icon
		local name = text:gsub(' %(%d+%)$', '')
		names[name] = color
		if color ~= ui.theme.colors.frame then target_drawn = true elseif target_drawn then above = text end
	end
	if tostring(text):find(' to .+, ') or tostring(text):find('target: ') then
		local short = text:gsub(', .*$', '')
		lines[short] = color
		full[short] = text
		local key = text .. tostring(color)
		if drawn[key] then twice[text] = true end
		drawn[key] = true
	end
	return real.text(pos, h, v, text, color, ...)
end
ui.addIcon = function(pos, icon, color, ...)
	if icon == icons.square or icon == icons.square_dashed then frames[tostring(color)] = true end
	return real.icon(pos, icon, color, ...)
end
-- The target is often behind the ship. Then it gets an icon at a fixed place, as the first of all
local real_groups = ui.getProjectedBodiesGrouped
ui.getProjectedBodiesGrouped = function(...)
	local groups = real_groups(...)
	local to, nav = Game.player:GetAIDestination(), Game.player:GetNavTarget()
	for _, body in ipairs({ to or nav, to and nav ~= to and nav or nil }) do
		local seen = false
		for _, group in ipairs(groups) do for _, b in ipairs(group.bodies) do seen = seen or b == body end end
		if not seen then
			table.insert(groups, 1, { mainBody = body, bodies = { body }, multiple = false, hasNavTarget = body == nav,
				screenCoordinates = Vector2(400, body == to and 200 or 240) })
		end
	end
	return groups
end
local allow = false -- the player lets the AI fly
ui.button = function(name, ...)
	local clicked = real.button(name, ...)
	if allow and name == 'Let the AI fly' then allow = false return true end
	return clicked
end

local P
local function fly(call, target, nav)
	return function()
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		P[call](P, target())
		P:SetNavTarget(nav and nav() or target())
	end
end
local function moon() return named('Deimos') end
local function other() return named('Phobos') end
local function port() return first(function(s) return s:IsGroundStation() and s.path:GetSystemBody().parent.name == 'Mars' end) end
local function station() return first(function(s) return not s:IsGroundStation() end) end
local function manual() P:SetFlightControlState('CONTROL_MANUAL') end
-- 5 km/s towards a body, or away from it
local function push(body, sign)
	P:SetVelocity(P:GetVelocity() + body:GetVelocityRelTo(P) + body:GetPositionRelTo(P):normalized() * 5000 * sign)
end

-- cs63: the speed in a line must be how fast the distance really changed while this view was looked at
local before
local function check_speed(name, body)
	local text
	for short, line in pairs(full) do if short:sub(-#body.label) == body.label then text = line end end
	if not text then return end
	local real = (before[body] - P:DistanceTo(body)) / (Game.time - before.time)
	local away, number, unit = text:gsub(', there in .*$', ''):match(', (%D-)([%d.]+) (k?m/s)$') -- cs97: the time until arrival comes last
	local shown = number and tonumber(number) * (unit == 'km/s' and 1000 or 1) * (away == 'moving away at ' and -1 or 1)
	if not shown or away ~= '' and away ~= 'moving away at ' or math.abs(shown - real) > math.max(20, math.abs(real) * 0.1) then
		say('FAIL %s: "%s", but the distance shrinks by %.0f m/s', name, text, real)
	end
	say('speed: %s: "%s", measured %.0f m/s', name, text, real)
end

-- 'to' is where the ship flies, 'nav' the navigation target when it is another one
local cases = {
	{ name = 'no target', act = function() manual() P:SetNavTarget(nil) end },
	{ name = 'my target, nobody flies', act = function() P:SetNavTarget(moon()) end, nav = moon },
	{ name = 'I fly towards it', act = function() push(moon(), 1) end, nav = moon },
	{ name = 'I fly away from it', act = function() push(moon(), -1) end, nav = moon },
	{ name = 'autopilot to a moon', act = fly('AIFlyTo', moon), to = moon, who = 'autopilot' },
	{ name = 'I pick another target in flight', act = function() P:SetNavTarget(other()) end, to = moon, who = 'autopilot', nav = other },
	{ name = 'autopilot into an orbit', act = fly('AIEnterLowOrbit', moon), to = moon, who = 'autopilot' },
	{ name = 'autopilot to a port', act = fly('AIFlyTo', port), to = port, who = 'autopilot' },
	{ name = 'autopilot docks', act = fly('AIDockWith', station), to = station, who = 'autopilot' },
	{ name = 'the AI copilot flies', act = function() manual() P:SetNavTarget(nil) allow = true say('ask') end,
		ready = function() return P:GetNavTarget() == other() end, to = other, who = 'ai' },
	{ name = 'I stop it', act = manual, nav = other, nav_who = 'ai' },
}
local views = {
	{ 'flight screen', function() Game.SetView('WorldView') end },
	{ 'system map', function() Game.SetView('SystemView') Game.systemView:SetDisplayMode('Orrery') end },
	{ 'atlas', function() Game.SetView('SystemView') Game.systemView:SetDisplayMode('Atlas') end },
}

local function check(c, view)
	local name = c.name .. ', ' .. view
	local want = {}
	if c.to then want[TimeInfo.who[c.who].name .. ' to ' .. c.to().label] = TimeInfo.who[c.who].color end
	if c.nav and view ~= 'flight screen' then
		want[(c.nav_who == 'ai' and "AI copilot's target: " or 'Your target: ') .. c.nav().label] = TimeInfo.who[c.nav_who or 'player'].color
	end
	if c.to and P:GetAIDestination() ~= c.to() then say('FAIL %s: the autopilot goes to %s', name, tostring(P:GetAIDestination())) end
	local seen = {}
	for text, color in pairs(lines) do
		table.insert(seen, text)
		if tostring(want[text]) ~= tostring(color) then say('FAIL %s: "%s" in %s, wanted %s', name, text, tostring(color), tostring(want[text])) end
	end
	for text, color in pairs(want) do
		if not lines[text] then say('FAIL %s: "%s" is missing', name, text) end
		-- on the flight screen a frame may be out of sight, behind the ship
		if view ~= 'flight screen' and not frames[tostring(color)] then say('FAIL %s: no frame for "%s"', name, text) end
	end
	if view == 'flight screen' then -- cs72
		for _, t in ipairs({ { c.to, c.who }, { c.nav, c.nav_who or 'player' } }) do
			local label, color = t[1] and t[1]().label, t[1] and TimeInfo.who[t[2]].color
			if label and tostring(names[label]) ~= tostring(color) then say('FAIL %s: the name %s in %s, wanted %s', name, label, tostring(names[label]), tostring(color)) end
		end
		if above then say('FAIL %s: "%s" is drawn above the target', name, above) end
		say('names: %s', name)
	end
	for text in pairs(twice) do say('FAIL %s: "%s" is drawn more than once', name, text) end
	table.sort(seen)
	say('checked: %s [%s]', name, table.concat(seen, ' | '))
end

-- cs72: one line in the comms log for each new target, and none when a flight ends or goes to the target of the same pilot
local function check_log()
	local want = { 'You target ' .. moon().label, 'Autopilot targets ' .. moon().label, 'You target ' .. other().label,
		'Autopilot targets ' .. port().label, 'Autopilot targets ' .. station().label, 'AI copilot targets ' .. other().label }
	local got = {}
	for _, line in ipairs(Game.GetCommsLines()) do
		if line.text:find(' targets? ') then table.insert(got, line.text) end
	end
	for i = 1, math.max(#want, #got) do
		if not want[i] or not got[i] or got[i]:sub(1, #want[i] + 2) ~= want[i] .. ', ' then say('FAIL line %d of the comms log: "%s", wanted "%s"', i, tostring(got[i]), tostring(want[i])) end
		say('comms log: "%s"', tostring(got[i]))
	end
end

local case, view, phase, since, started = 1, 1, 'start', nil, false
Event.Register('onGameStart', function()
	P = Game.player
	started = true
	if (P['autopilot_cap'] or 0) > 0 then return end
	local set, autopilot = P:GetComponent('EquipSet'), Equipment.Get('misc.autopilot'):Instance() -- the AI needs one
	local slot = set:GetFreeSlotForEquip(autopilot)
	if not slot or not set:Install(autopilot, slot) then say('FAIL the autopilot does not fit') end
	P:UpdateEquipStats()
end)
ui.registerModule('game', { id = 'destination-test', draw = function()
	drawn, target_drawn = {}, false
	local c = cases[case]
	if not started or not c then return end
	local now = ui.getTime()
	if phase == 'start' then
		if P.flightState == 'DOCKED' and not since then P:Undock() since = now end
		if P.flightState ~= 'FLYING' then return end
		Space.PutShipIntoOrbit(P, named('Mars'))
		phase = 'act'
	elseif phase == 'act' then
		c.act()
		phase = 'view'
	elseif phase == 'view' and (not c.ready or c.ready()) then
		views[view][2]()
		phase, since = 'settle', now
	elseif phase == 'settle' and now - since > 0.7 then
		lines, frames, twice, full, names, above = {}, {}, {}, {}, {}, nil
		before = { time = Game.time }
		for _, body in ipairs({ moon(), other(), port(), station() }) do before[body] = P:DistanceTo(body) end
		phase, since = 'look', now
	elseif phase == 'look' and now - since > 0.7 then
		check(c, views[view][1])
		for _, get in ipairs({ c.to or false, c.nav or false }) do if get then check_speed(c.name .. ', ' .. views[view][1], get()) end end
		view, phase = view + 1, 'view'
		if not views[view] then case, view, phase = case + 1, 1, 'act' end
		if not cases[case] then check_log() say('ready') end
	end
end })
LUA

cd "$ROOT"
"$ROOT/build/pioneer" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function call - Ask the game as the AI does
call() {
  curl -s -m 20 -H 'Content-Type: application/json' -H "@$HOME/token" -H 'User-Agent:' -d "$1" "http://127.0.0.1:$PORT/rpc"
}

# Function ask_to_fly - Fly to Phobos as the AI does
ask_to_fly() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" id handle
  sleep 1 # the player's click on 'Let the AI fly' takes a frame
  PORT=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info")
  sed -n 's/.*"token": *"\([^"]*\)".*/X-Pioneer-Token: \1/p' "$info" > "$HOME/token"
  id=$(call '{"client":"test","method":"status","params":{}}' | sed -n 's/.*"game":"\([^"]*\)".*/\1/p')
  handle=$(call "{\"client\":\"test\",\"method\":\"nearby\",\"params\":{\"name\":\"Phobos\"},\"game\":\"$id\"}" |
    grep -o '{[^{}]*}' | grep '"name":"Phobos"' | sed -n 's/.*"handle":"\([^"]*\)".*/\1/p') # not Phobos Base, which can be nearer
  call "{\"client\":\"test\",\"method\":\"fly\",\"params\":{\"action\":\"fly_to\",\"target\":\"$handle\"},\"game\":\"$id\"}" > "$HOME/answer"
  cut -c1-300 "$HOME/answer"
  echo
  if grep -q '"error":"' "$HOME/answer"; then echo "DESTTEST FAIL the AI cannot fly" >> "$LOG"; fi
}

ASKED=false
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'DESTTEST ready' "$LOG"; do
  if grep -E "$ERRORS|DESTTEST FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    grep DESTTEST "$LOG" || tail -n 30 "$LOG"
    echo "[destination] Error: the marker is wrong" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  if [ "$ASKED" = false ] && grep -q 'DESTTEST ask' "$LOG"; then ASKED=true; ask_to_fly; fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep DESTTEST "$LOG"
if grep -qE "$ERRORS|DESTTEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[destination] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The marker shows where the ship goes and who flies, on the flight screen and both maps, and the target in the color of who chose it."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs57.
# 2027-01-01 - 1.0.1: The time until arrival comes after the speed (cs97).
#-------------------------------------------------------------------------------------/
