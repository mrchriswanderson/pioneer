#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/data-panel.sh
# Version: 1.0.1
# Changed: 2027-01-01 09:15:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs96 -- CustomCodeDoc/change-sets/cs96-data-panel.md
#   One data panel for everything you click. In a hidden window, with a false mouse: a click on each kind of object, on the radar and
#   through the window, makes the right kind of target and shows the right lines, without a target scanner, with the simple one and with
#   the advanced one. The system map shows the same lines, opens its panel at a click, and lists several things on one spot. A panel
#   that was moved is at the same place after the game was started again, and a right click brings it back.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 200 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/data-panel.txt"
mkdir -p "$USER_FOLDER/data/modules"
cat > "$USER_FOLDER/data/modules/DataPanelTest.lua" <<'LUA'
local Commodities, Engine, Equipment = require 'Commodities', require 'Engine', require 'Equipment'
local Event, Game, Space = require 'Event', require 'Game', require 'Space'
local Masks = require 'modules.Masks.Masks'
local State = require 'modules.AIBridge.State'.S
local ui = require 'pigui'
local ObjectData = require 'pigui.modules.object-data'
local ObjectPanel = require 'pigui.modules.object-panel'

local function say(...) print('PANELTEST ' .. string.format(...)) end
local function expect(ok, ...) if not ok then say('FAIL ' .. string.format(...)) end end

-- What is drawn in a frame, by window, and a false mouse that works only inside one window or with no window in front
local window, words, rects = nil, {}, {}
local real = {}
for _, name in ipairs({ 'window', 'text', 'textColored', 'textWrapped', 'getMousePos', 'isMouseClicked', 'isMouseReleased', 'isMouseDown', 'isWindowHovered', 'isMouseHoveringRect',
	'isAnyItemActive', 'button', 'selectable', 'getProjectedBodiesGrouped', 'getTargetsNearby', 'isMouseDoubleClicked' }) do real[name] = ui[name] end
local mouse = { at = Vector2(-100, -100) } -- over = the window that it is over, click and release = button, down
local at = 1                                -- the step that comes next
local press, choose                        -- a button, or a line of a list, that is clicked in the next frame
ui.window = function(name, flags, draw)
	return real.window(name, flags, function(...)
		local before = window
		window = name
		rects[name] = { ui.getWindowPos(), ui.getWindowSize() }
		draw(...)
		window = before
	end)
end
local function put(text) local w = window or '' words[w] = (words[w] or '') .. '|' .. tostring(text) end
ui.text = function(text, ...) put(text) return real.text(text, ...) end
ui.textColored = function(color, text, ...) put(text) return real.textColored(color, text, ...) end
ui.textWrapped = function(text, ...) put(text) return real.textWrapped(text, ...) end
ui.button = function(name, ...)
	put('[' .. name .. ']')
	local clicked = real.button(name, ...)
	if press == name then press = nil return true end
	return clicked
end
ui.selectable = function(name, ...)
	put('<' .. name:gsub('##.*', '') .. '>')
	local clicked = real.selectable(name, ...)
	if choose and name:find(choose, 1, true) then choose = nil return true end
	return clicked
end
ui.getMousePos = function() return mouse.at end
ui.isWindowHovered = function() return mouse.over == window or mouse.over == nil and window ~= 'ObjectPanel' end
ui.isMouseClicked = function(b) return mouse.click == b end
ui.isMouseReleased = function(b) return mouse.release == b end
ui.isMouseDoubleClicked = function() return false end
ui.isMouseDown = function(b) return mouse.down == b end
ui.isAnyItemActive = function() return false end
ui.isMouseHoveringRect = function(from, to) return mouse.at.x > from.x and mouse.at.y > from.y and mouse.at.x < to.x and mouse.at.y < to.y end

-- One object alone on the flight screen and on the radar, so that the click is on it
local only
local function gone()
	if only and not only:exists() then say('FAIL the object of step %d is gone', at) only = nil end
	return only == nil
end
ui.getProjectedBodiesGrouped = function(...)
	local groups = real.getProjectedBodiesGrouped(...)
	if gone() then return groups end
	return { { mainBody = only, bodies = { only }, multiple = false, hasNavTarget = only == Game.player:GetNavTarget(), screenCoordinates = Vector2(500, 300) } }
end
ui.getTargetsNearby = function(...)
	if gone() then return real.getTargetsNearby(...) end
	return { { body = only, distance = 1, rel_position = Vector3(0, 0, 0), aep = Vector2(0, 0) } }
end

local P
local function named(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end
local function first(test, kind) for _, b in ipairs(Space.GetBodies(kind)) do if test(b) then return b end end end
local function level(n) P:setprop('target_scanner_level_cap', n) P:setprop('hypercloud_analyzer_cap', n) end

local things = {}
local function spawn()
	local radar = Equipment.Get('sensor.radar'):Instance()
	local equipped = P:GetComponent('EquipSet')
	if #equipped:GetInstalledOfType('sensor.radar') == 0 then expect(equipped:Install(radar, equipped:GetFreeSlotForEquip(radar)), 'the radar does not fit') end
	local ship = Space.SpawnShipNear('coronatrix', P, 20, 21)
	ship:SetLabel('SEEN-1')
	local set = ship:GetComponent('EquipSet')
	for _, id in ipairs({ 'laser.pulsecannon_1mw', 'shield.basic_s1', 'missile.guided_s1' }) do
		local item = Equipment.Get(id)
		if item then
			item = item:Instance()
			local slot = set:GetFreeSlotForEquip(item)
			if slot then set:Install(item, slot) end
		end
	end
	ship:UpdateEquipStats()
	things.ship = ship
	local bare = Space.SpawnShipNear('pumpkinseed', P, 22, 23)
	bare:SetLabel('BARE-1')
	things.bare = bare
	things.rock = Space.SpawnRock(Commodities.metal_ore, 3, P, 1200, 1900, 0)
	things.planet, things.moon = named('Mars'), named('Deimos')
	things.station = first(function(s) return not s:IsGroundStation() end, 'SpaceStation')
	local star = Game.system:GetNearbySystems(20)[1]
	local leaver = Space.SpawnShipNear('coronatrix', P, 30, 31)
	say('a ship leaves: %s', leaver:InitiateHyperjumpTo(star.path, 1, 5 * 86400, {}))
end

-- kind of object, scanner level, what the panel must say and must not say
local GENERAL = { 'Distance', 'Relative speed', '[Fly there]' }
local cases = {
	{ 'ship', 0, { 'SEEN-1', 'Your combat target. Nothing hostile seen.', 'Needs a target scanner', 'Size', '[Show in System Map]' }, { 'Hyperdrive', 'Hull', 'Guns' } },
	{ 'ship', 1, { 'Hyperdrive', 'Mass', 'Cargo', 'WEAPONS AND DEFENSE', 'As reported', 'Needs an advanced target scanner', 'Shields', 'Hull', '100%' }, { 'Needs a target scanner', 'Guns', 'Missiles' } },
	{ 'ship', 2, { 'Guns', 'Shield generators', 'Missiles', 'Shields', 'Hull' }, { 'Needs', 'unknown' } },
	{ 'bare', 2, { 'Guns|None', 'Shield generators|None', 'Missiles|None' }, { 'unknown' } },
	{ 'cloud', 0, { 'Hyperspace cloud, departure', 'Needs a hyperspace cloud analyzer' }, { 'Arrival Date' } },
	{ 'cloud', 1, { 'Ship Type', 'Mass', 'Destination', 'Arrival Date' }, { 'Needs' } },
	{ 'planet', 0, { 'Mars', 'Your navigation target.', '[More]', '[Show in System Map]' }, { 'Needs', 'Radius' } },
	{ 'moon', 0, { 'Deimos', '[More]' }, { 'Needs' } },
	{ 'station', 0, { 'Orbits', '[Show in System Map]' }, { 'Needs' } },
	{ 'rock', 0, { 'Rock', 'Made of', 'Mass|3 t' }, { 'Show in System Map' } },
	{ 'cargo', 0, { 'Cargo container', 'Holds|Hydrogen' }, { 'Show in System Map' } },
	{ 'missile', 0, { 'Missile', 'Your combat target.' }, { 'Show in System Map' } },
}
local COMBAT = { ship = true, bare = true, missile = true }

local function missing(text, list) for _, word in ipairs(list) do if not text:find(word, 1, true) then return word end end end
local function check(name, c, text)
	local lost = missing(text, c[3]) or missing(text, GENERAL)
	expect(not lost, '%s: "%s" is missing in %s', name, tostring(lost), text)
	for _, word in ipairs(c[4]) do expect(not text:find(word, 1, true), '%s: "%s" is in %s', name, word, text) end
	say('%s: %s', name, text)
	say('%s: the own ship: %.2f m/s2, %.1f t, hull %.0f%%', name, P:GetAcceleration('forward'), P.staticMass or -1, P.hullPercent)
end

local steps = {}
local function step(wait, act) table.insert(steps, { wait, act }) end

local function build()
	local radar = Vector2(ui.screenWidth / 2, ui.screenHeight - ui.reticuleCircleRadius * 0.66 - 6)
	for _, c in ipairs(cases) do
		for _, way in ipairs({ 'window', 'radar' }) do
			local name = string.format('%s, level %d, %s', c[1], c[2], way)
			step(1, function()
				P:SetNavTarget(nil) P:SetCombatTarget(nil)
				level(c[2])
				-- a missile does not live long, so each click gets its own
				if c[1] == 'missile' then things.missile = things.ship:SpawnMissile(Equipment.Get('missile.guided_s1').missile_stats, things.bare) end
				if c[1] == 'cargo' then things.cargo = Space.SpawnCargoNear(Commodities.hydrogen, P, 2000, 3000) end -- metres
				only = things[c[1]]
				mouse.at = way == 'radar' and radar + Vector2(7, 0) or Vector2(503, 302)
			end)
			-- the radar sees a new object only after the next step of the physics
			step(6, function() expect(not words.ObjectPanel, '%s: the panel is there without a target', name) mouse.click = 0 mouse.down = 0 end)
			step(1, function() mouse.click, mouse.down, mouse.release = nil, nil, 0 end)
			step(1, function() mouse.release = nil mouse.at = Vector2(-100, -100) end)
			step(3, function()
				local target = COMBAT[c[1]] and P:GetCombatTarget() or not COMBAT[c[1]] and P:GetNavTarget()
				expect(target == only, '%s: it is not the right kind of target', name)
				check(name, c, words.ObjectPanel or '')
				only = nil
			end)
		end
	end
	-- more about a planet, and back
	step(1, function() P:SetCombatTarget(nil) P:SetNavTarget(things.planet) end)
	step(2, function() press = 'More' end)
	step(3, function() expect((words.ObjectPanel or ''):find('Radius', 1, true), 'More does not show the radius') press = 'Less' end)
	step(3, function() expect(not (words.ObjectPanel or ''):find('Radius', 1, true), 'Less still shows the radius') end)
	-- how ships stand, a mask, and the target that was chosen last
	step(1, function() P:SetCombatTarget(things.ship) end)
	step(2, function()
		expect((words.ObjectPanel or ''):find('SEEN-1', 1, true), 'the panel does not show the newest target')
		State.attackers[things.ship], State.shown[things.ship] = true, { near = 0, hit = 0 } -- both, as the game does it, or its look at the fight once a second fails
		Masks.give(things.bare, 'lion')
	end)
	step(2, function()
		expect((words.ObjectPanel or ''):find('It shot at you.', 1, true), 'the panel does not say that it shot')
		State.attackers[things.ship], State.shown[things.ship] = nil, nil
		level(1)
		P:SetCombatTarget(things.bare)
	end)
	step(2, function() say('with a mask: %s', words.ObjectPanel or '') expect((words.ObjectPanel or ''):find('Wears a mask', 1, true), 'no note about the mask') P:SetCombatTarget(nil) end)
	step(2, function() expect((words.ObjectPanel or ''):find('Mars', 1, true), 'the other target does not come back') P:SetNavTarget(nil) end)
	step(2, function() expect(not words.ObjectPanel, 'the panel stays without a target') end)

	-- to the system map, with the button
	step(1, function() level(2) P:SetCombatTarget(things.ship) end)
	step(2, function() press = 'Show in System Map' end)
	step(60, function()
		expect(Game.CurrentView() == 'SystemView', 'the button does not open the map')
		expect(Game.systemView:GetSelectedObject().ref == things.ship, 'the map did not select the ship')
		local text = ''
		for name, t in pairs(words) do if name:find('SystemMapLeft') then text = text .. t end end
		local lost = missing(text, { 'SEEN-1', 'Distance', 'Relative speed', 'Hyperdrive', 'WEAPONS AND DEFENSE', 'Guns', 'Shield generators', 'Hull', '[Set as target]', '[Fly there]' })
		expect(not lost, 'the map: "%s" is missing in %s', tostring(lost), text)
		say('map, ship: %s', text)
		P:SetCombatTarget(nil)
		press = 'Set as target'
	end)
	step(2, function()
		expect(P:GetCombatTarget() == things.ship, 'the button of the map sets no target')
		ObjectPanel.showOnMap(things.planet)
	end)
	step(60, function()
		local text = ''
		for name, t in pairs(words) do if name:find('SystemMapLeft') then text = text .. t end end
		local lost = missing(text, { 'Mars', 'Distance', 'Radius', 'Surface gravity', 'Population' })
		expect(not lost, 'the map: "%s" is missing in %s', tostring(lost), text)
		say('map, planet: %s', text)
		-- several things on one spot: the whole system from far away
		Game.systemView:SetVisibility('RESET_VIEW')
	end)
	local spot
	step(90, function()
		for _, g in ipairs(Game.systemView:GetProjectedGrouped(Vector2(18, 18), 1e64)) do if g.objects and #g.objects > 3 then spot = g end end
		if not spot then say('FAIL nothing shares a spot on the map') return end
		mouse.at = Vector2(spot.screenCoordinates.x, spot.screenCoordinates.y)
		mouse.click = 0
	end)
	step(1, function() mouse.click = nil end)
	step(60, function()
		local text = ''
		for _, t in pairs(words) do if t:find(' km>') or t:find(' AU>') then text = text .. t end end
		say('the list: %s', text)
		expect(select(2, text:gsub('<', '')) >= 2, 'no list of the things on one spot')
		mouse.at = Vector2(-100, -100)
		Game.SetView('WorldView')
	end)

	-- move the panel to the upper left, past the edge of the screen
	step(5, function()
		local r = rects.ObjectPanel
		expect(r[1].x + r[2].x > ui.screenWidth * 0.9 and r[1].y + r[2].y > ui.screenHeight * 0.85, 'the panel does not start at the lower right')
		expect(r[1].y + r[2].y < ui.screenHeight * 0.95, 'the panel covers the height and the position over the planet')
		expect(r[1].y > 0 and r[2].y < ui.screenHeight, 'the panel is higher than the screen')
		mouse.over, mouse.at, mouse.click, mouse.down = 'ObjectPanel', r[1] + Vector2(5, 5), 0, 0
	end)
	step(1, function() mouse.click = nil mouse.at = Vector2(45, 65) end)
	step(3, function() mouse.at = Vector2(45, -500) end)
	step(3, function() expect(rects.ObjectPanel[1].y == 0, 'the panel leaves the screen: %s', tostring(rects.ObjectPanel[1].y)) mouse.at = Vector2(45, 65) end)
	step(3, function() mouse.down = nil end)
	step(3, function()
		local pos = rects.ObjectPanel[1]
		expect(math.abs(pos.x - 40) < 2 and math.abs(pos.y - 60) < 2, 'the panel is at %s, %s', pos.x, pos.y)
		expect(Engine.SettingsGetInt('ObjectPanelCorner') == 1, 'the place is not in the settings')
		say('ready')
	end)
end

-- The second start: the place is the same, and the right click brings the panel back
local function again()
	step(5, function() P:SetNavTarget(named('Mars')) end)
	step(5, function()
		local pos = rects.ObjectPanel[1]
		expect(math.abs(pos.x - 40) < 2 and math.abs(pos.y - 60) < 2, 'after the restart the panel is at %s, %s', pos.x, pos.y)
		mouse.over, mouse.at, mouse.release = 'ObjectPanel', pos + Vector2(5, 5), 1
	end)
	step(1, function() mouse.release = nil choose = 'Back to the lower right' end)
	step(5, function()
		local r = rects.ObjectPanel
		expect(r[1].x + r[2].x > ui.screenWidth * 0.9 and not ObjectPanel.isMoved(), 'the right click does not bring it back')
		say('ready')
	end)
end

local phase, frames, since = nil, 0, 0
Event.Register('onGameStart', function() P = Game.player phase = 'start' end)
ui.registerModule('game', { id = 'data-panel-test', draw = function()

	if phase == 'start' then
		if P.flightState == 'DOCKED' then P:Undock() phase = 'leave' end
	elseif phase == 'leave' and P.flightState == 'FLYING' then
		Space.PutShipIntoOrbit(P, named('Mars'))
		phase, frames = 'spawn', 0
	elseif phase == 'spawn' then
		frames = frames + 1
		if Engine.SettingsGetInt('ObjectPanelCorner') ~= 0 then
			if frames > 30 then again() phase, frames = 'run', 0 end
		elseif frames == 30 then spawn()
		elseif frames > 30 then
			things.cloud = first(function(b) return b:IsHyperspaceCloud() and not b:IsArrival() and b:GetShip() ~= nil end)
			if things.cloud then build() phase, frames = 'run', 0 end
		end
	elseif phase == 'run' and steps[at] then
		frames = frames + 1
		-- a hidden game may draw much faster than 60 pictures a second. A click is one picture long
		if frames >= steps[at][1] and (steps[at][1] == 1 or ui.getTime() - since >= steps[at][1] / 60) then frames, since = 0, ui.getTime() at = at + 1 steps[at - 1][2]() end
	end
	words = {}
end })
LUA

cd "$ROOT"

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  grep PANELTEST "$LOG" | tail -n 30 || true
  tail -n 30 "$LOG"
  echo "[data-panel] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function play - Start the game, wait until the test in it is ready, and quit normally
play() {
  local status=0
  "${PIONEER:-$ROOT/build/pioneer}" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=1 > "$LOG" 2>&1 &
  game=$!
  until grep -q 'PANELTEST ready' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
    if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code|BOX ' "$LOG"; then fail "the game reported an error"; fi
    sleep 0.2
  done
  if grep 'PANELTEST FAIL' "$LOG"; then fail "the panel is wrong"; fi
  kill -TERM "$game"
  wait "$game" || status=$?
  [ "$status" -eq 0 ] || fail "the game ended with exit status $status"
  if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code' "$LOG"; then fail "the game reported an error"; fi
}

play
play
echo "Every kind of object shows its lines on the flight screen and on the map, and a moved panel keeps its place."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs96.
# 2027-01-01 - 1.0.1: The attacker is known in both lists. The test failed now and then with an error in Fight.lua.
#-------------------------------------------------------------------------------------/
