#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/abandon-ship.sh
# Version: 1.0.0
# Changed: 2027-01-01 09:45:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs98 -- CustomCodeDoc/change-sets/cs98-abandon-and-black-box.md
#   Abandon ship by choice. Three hidden games: in flight the question names what is lost, "Stay on board" changes nothing, the AI can only
#   suggest, and "Abandon ship" leaves the whole ship behind with its cargo. The game saved just before has the ship again. On the ground
#   the empty ship stays where it stands. At a station there is no button.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 300 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
mkdir -p "$MODULES"
cat > "$MODULES/AbandonTest.lua" <<'LUA'
local Character, Commodities, Engine, Event = require 'Character', require 'Commodities', require 'Engine', require 'Event'
local Game, Mission, Space = require 'Game', require 'Mission', require 'Space'
local BlackBox = require 'modules.BlackBox.BlackBox'
local EscapePod = require 'modules.EscapePod.EscapePod'
local LogBook = require 'modules.LogBook.LogBook'
local InfoView = require 'pigui.views.info-view'
local Distress = require 'modules.AIBridge.Distress'
local ui = require 'pigui'
local WHAT = require 'modules.AbandonTestWhat'

local function say(...) print('PODCHOICE ' .. string.format(...)) end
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
ui.registerModule('notification', { id = 'PODCHOICE-words', draw = function() screen, words = table.concat(words, '|'), {} end })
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
ui.registerModule('game', { id = 'PODCHOICE-steps', showInHyperspace = true, draw = function() run() end })

local P, label, hull, lost
local BUTTON, LEAVE, STAY = 'Abandon ship##pod', 'Abandon ship', 'Stay on board'
local function named(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end
local function flying() return P.flightState == 'FLYING' end
local function open() return shows('ABANDON SHIP?') end
local function empty() return label and named(label .. ', abandoned') end
local function array(t) return t or {} end

-- The cargo mission goes with the ship, the one that has not picked up its cargo stays
local function addMissions()
	for _, cb in ipairs(Event.callbacks.onPlayerShipLost) do
		if debug.getinfo(cb.func).source:find('CargoRun.lua', 1, true) then
			for i = 1, 20 do
				local n, v = debug.getupvalue(cb.func, i)
				if n == 'missions' then
					for _, pickup in ipairs { false, true } do
						table.insert(v, Mission.New { type = 'CargoRun', client = Character.New(), title = pickup and 'Fetch it' or 'Bring it', pickup = pickup,
							location = Game.system.path, due = Game.time + 1e7, reward = 100 })
					end
				end
			end
		end
	end
end

local function checkLeft(state)
	local ship = empty()
	expect(ship, 'the empty ship is not there')
	expect(P.shipId == 'escape_pod', 'the player is in a %s', P.shipId)
	if not ship then return end
	expect(ship.shipId == lost, 'the empty ship is a %s, not a %s', ship.shipId, lost)
	expect(ship.flightState == state, 'the empty ship is %s, not %s', ship.flightState, state)
	expect(ship:GetComponent('CargoManager'):CountCommodity(Commodities.hydrogen) == 3, 'the empty ship has not got the cargo')
	expect(math.abs(ship:GetHullPercent() - hull) < 1, 'the empty ship has %d%% hull, not %d%%', ship:GetHullPercent(), hull)
	say('the empty ship is %s, %.0f m away, and has %d%% hull', ship.flightState, P:DistanceTo(ship), ship:GetHullPercent())
end

local function prepare()
	P:SetInvulnerable(true)
	P:SetHullPercent(80)
	P:GetComponent('CargoManager'):AddCommodity(Commodities.hydrogen, 3)
	label, hull, lost = P.label, P:GetHullPercent(), P.shipId
end
local function shipPage() Game.SetView('InfoView') InfoView:SwitchTo('shipInfo') end

local flight = {
	{ after = 1, go = function() P = Game.player expect(EscapePod.cannotLeave(), 'the ship can be left at a station') shipPage() end },
	{ go = function() expect(shows('Hyperdrive'), 'the page of the ship is not open') expect(not shows(BUTTON), 'the button shows at a station') P:Undock() end },
	{ ready = function() return flying() end, go = function()
		Space.PutShipIntoOrbit(P, named('Mars'))
		prepare()
		P:Enroll(Character.New())
		addMissions()
		shipPage()
	end },
	{ ready = function() return shows(BUTTON) end, name = 'the button', go = function() press = BUTTON end },
	{ ready = open, name = 'the question', go = function()
		say('the question: %s', screen:match('ABANDON SHIP.*'):sub(1, 900))
		for _, text in ipairs { label, 'hydrogen', '(3 t)', 'Bring it', 'end (1)', 'There is no way back', STAY } do expect(shows(text), 'the question does not say: %s', text) end
		expect(not shows('Fetch it'), 'the question names a mission that goes on')
		press = '[none]'
	end },
	{ go = function() expect(open(), 'the question is gone by itself') press = STAY end },
	{ go = function()
		expect(not open() and P.shipId == lost and not EscapePod.active(), 'staying on board did something')
		expect(Distress.distressCall({ action = 'suggest_pod', why = 'The engine is broken' }).asked, 'the AI cannot suggest it')
	end },
	{ ready = open, name = "the AI's question", go = function()
		expect(shows('The engine is broken'), "the AI's reason is not there")
		expect(not pcall(Distress.distressCall, { action = 'suggest_pod', why = 'Again' }), 'the AI can ask twice at once')
		expect(P.shipId == lost, 'the AI has left the ship by itself')
		press = STAY
	end },
	{ go = function()
		local ok, why = pcall(Distress.distressCall, { action = 'suggest_pod', why = 'Again' })
		expect(not ok and why:find('stay on board'), 'the AI can ask again at once')
		press = BUTTON
	end },
	{ ready = open, name = 'the question again', go = function() press = LEAVE end },
	{ ready = function() return P.shipId == 'escape_pod' end, name = 'the pod', go = function() end },
	{ after = 3, go = function()
		checkLeft('FLYING')
		expect(shows('You have left your ship'), 'the window of the pod does not say why')
		expect(BlackBox.read({}, array).lost_ships, 'the black box has no last minute')
		say('the last minute has %d rows', #BlackBox.lastMinute(array).rows)
		EscapePod.skip()
	end },
	{ ready = function() return P:GetDockedWith() end, limit = 90, name = 'the station', go = function()
		local left = {}
		for _, m in ipairs(Character.persistent.player.missions) do left[#left + 1] = m.title end
		expect(table.concat(left, ', ') == 'Fetch it', 'missions left: %s', table.concat(left, ', '))
		local book = LogBook.read({ show = 'events', limit = 5 }, array).entries
		local found
		for _, e in ipairs(book) do found = found or e.what:find('Abandoned the ship', 1, true) end
		expect(found, 'the Log Book does not have it')
		expect(P.shipId == 'lunarshuttle' and P.usedCargo == 0, 'the new ship is a %s with %d t', P.shipId, P.usedCargo)
		say('at %s with a %s', P:GetDockedWith().label, P.shipId)
		say('done')
	end },
}

local before = {
	{ after = 1, go = function()
		P = Game.player
		expect(P.shipId ~= 'escape_pod' and P.usedCargo == 3 and not EscapePod.active(), 'the saved game has not got the ship: %s, %d t', P.shipId, P.usedCargo)
		say('the saved game has the ship: %s, %d t of cargo', P.shipId, P.usedCargo)
		say('done')
	end },
}

-- Comes down slowly with the keel to the ground. Angles in the axes of the ship, from those of the space around it
local function land()
	local mars = P.frameBody
	local up, height = P:GetPositionRelTo(mars):normalized(), P:GetAltitudeRelTo(mars)
	if height < 20000 and P:GetWheelState() == 0 then P:ToggleWheelState() end
	P:SetVelocity(up * -math.max(6, math.min(20000, (height - 60) / 3)))
	local axes = { Engine.WorldSpaceToShipSpace(Vector3(1, 0, 0)), Engine.WorldSpaceToShipSpace(Vector3(0, 1, 0)), Engine.WorldSpaceToShipSpace(Vector3(0, 0, 1)) }
	local turn = Vector3(0, 1, 0):cross(Engine.WorldSpaceToShipSpace(up)) * 2
	P:SetAngVelocity(Vector3(turn:dot(axes[1]), turn:dot(axes[2]), turn:dot(axes[3])))
end
local told = 0
local landed = {
	{ after = 1, go = function() P = Game.player P:SetInvulnerable(true) P:Undock() end },
	{ ready = function() return flying() end, go = function() Space.PutShipIntoOrbit(P, named('Mars')) Game.SetView('WorldView') end },
	{ go = function() prepare() end },
	{ ready = function()
		if P.flightState == 'LANDED' then return true end
		land()
		if ui.getTime() - told > 5 then told = ui.getTime() say('%.0f m above the ground', P:GetAltitudeRelTo(P.frameBody)) end
	end, limit = 90, name = 'the landing', go = function() say('landed') shipPage() end },
	{ ready = function() return shows(BUTTON) end, name = 'the button', go = function() press = BUTTON end },
	{ ready = open, name = 'the question', go = function() press = LEAVE end },
	{ ready = function() return P.shipId == 'escape_pod' end, name = 'the pod', go = function() end },
	{ after = 3, go = function() checkLeft('LANDED') EscapePod.skip() end },
	{ ready = function() return P:GetDockedWith() end, limit = 90, name = 'the station', go = function() say('at %s', P:GetDockedWith().label) say('done') end },
}

Event.Register('onGameStart', function() start(WHAT == 'flight' and flight or WHAT == 'before' and before or landed) end)
Event.Register('onShipDestroyed', function(ship) if ship:IsPlayer() or ship == empty() then say('FAIL a ship exploded: %s', ship.label) end end)
local loaded
ui.registerModule('mainMenu', { id = 'abandon-test', draw = function()
	if WHAT ~= 'before' or loaded then return end
	loaded = true
	Game.LoadGame('_before_pod')
end })
LUA

# Function play - Play one game until it is done, and show what it says
# Arguments: the part, and the option that starts a game
play() {
  local part=$1 seconds=0 status=0; shift
  echo "return '$part'" > "$MODULES/AbandonTestWhat.lua"
  LOG="$HOME/$part.txt"
  echo "$part"
  build/pioneer "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  local game=$!
  until grep -q 'PODCHOICE done' "$LOG"; do
    kill -0 "$game" 2>/dev/null || { tail -n 30 "$LOG"; echo "[abandon-ship] Error: $part: the game stopped by itself" >&2; exit 1; }
    seconds=$((seconds + 1))
    [ "$seconds" -lt 600 ] || { kill -KILL "$game"; grep 'PODCHOICE' "$LOG" | tail -n 20 || true; echo "[abandon-ship] Error: $part: nothing came of it" >&2; exit 1; }
    sleep 0.2
  done
  kill -TERM "$game"
  wait "$game" || status=$?
  grep 'PODCHOICE' "$LOG" | sed 's/^.*PODCHOICE/ /'
  [ "$status" -eq 0 ] || { echo "[abandon-ship] Error: $part: the game ended with exit status $status" >&2; exit 1; }
  if grep -q 'PODCHOICE FAIL' "$LOG"; then exit 1; fi
  if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then echo "[abandon-ship] Error: $part: the game reported an error" >&2; exit 1; fi
}

cd "$ROOT"
play flight -sa=0,0,0,0,18
play before -game
play landed -sa=0,0,0,0,18

echo "The player can leave the ship in the escape pod, and the empty ship stays behind."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs98.
#-------------------------------------------------------------------------------------/
