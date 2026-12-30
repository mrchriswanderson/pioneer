#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/sensor-parts.sh
# Version: 1.0.0
# Changed: 2026-12-29 08:20:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs44 -- CustomCodeDoc/change-sets/cs44-sensor-parts.md
#   Puts pirates and a trader around the player, in a hidden window, and compares what the radar
#   screen, the map, the AI and the ship computer know, with each radar and with the amplifier. Then
#   it loads a saved game with an amplifier, and one with a radar from before cs44, without a socket.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   SENSOR_SAVE=<file> loads that saved game too, and puts an amplifier into its radar.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
SAVES="$USER_FOLDER/savefiles"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error|SENSORTEST FAIL'
mkdir -p "$MODULES" "$SAVES"

# An error of the game opens a box and waits for a click. In this test the box is a line in the log, and the game ends.
cat > "$HOME/boxes.c" <<'C'
#include <stdio.h>
#include <unistd.h>
#include <stdint.h>
int SDL_ShowSimpleMessageBox(uint32_t flags, const char *title, const char *message, void *window);
static int to_log(uint32_t flags, const char *title, const char *message, void *window)
{
	printf("BOX %s: %s\n", title, message);
	fflush(stdout);
	_exit(9);
}
__attribute__((used, section("__DATA,__interpose"))) static struct { const void *new_one, *old_one; } boxes = { (const void *)to_log, (const void *)SDL_ShowSimpleMessageBox };
C
cc -dynamiclib -undefined dynamic_lookup -o "$HOME/boxes.dylib" "$HOME/boxes.c"

cat > "$MODULES/SensorTest.lua" <<'LUA'
local Equipment, Event, Game, Space, Timer = require 'Equipment', require 'Event', require 'Game', require 'Space', require 'Timer'
local ShipBuilder, ShipTemplates = require 'modules.MissionUtils.ShipBuilder', require 'modules.MissionUtils.ShipTemplates'
local Sensors, Tracks, ShipComputer = require 'modules.AIBridge.Sensors', require 'modules.Sensors.Tracks', require 'modules.ShipComputer.ShipComputer'
local ui = require 'pigui'
local WHAT = require 'modules.SensorTestWhat'

local function say(...) print('SENSORTEST ' .. string.format(...)) end
local function check(what, got, want)
	if got ~= want then return say('FAIL %s: %s, not %s', what, tostring(got), tostring(want)) end
	say('ok %s', what)
end

local function equip() return Game.player:GetComponent('EquipSet') end
local function radar() return equip():GetInstalledOfType('sensor.radar')[1] end
local function amplifier() return equip():GetInstalledOfType('sensor_module.amplifier')[1] end
local function put(id)
	local part = Equipment.Get(id):Instance()
	local slot = equip():GetFreeSlotForEquip(part)
	if not slot or not equip():Install(part, slot) then say('FAIL %s does not fit', id) end
	return slot
end
local function swap(id)
	if amplifier() then equip():Remove(amplifier()) end
	if radar() then equip():Remove(radar()) end
	if id then put(id) end
end

local ships = {}
-- Who sees which of the ships
local function seen(by)
	local out = {}
	for name, ship in pairs(ships) do if by(ship) then out[#out + 1] = name end end
	table.sort(out)
	return table.concat(out, ' ')
end
local function onScreen(ship) for _, t in pairs(ui.getTargetsNearby(1e9)) do if t.body == ship then return true end end end
local function byAI(ship) for _, t in ipairs((Sensors.seen())) do if t.body == ship then return true end end end
local function byComputer(ship)
	for _, t in ipairs(ShipComputer.ship.tracks(10)) do if math.abs(t.distance - Game.player:DistanceTo(ship)) < 1000 then return true end end
end
local function onMap(ship)
	for _, group in ipairs(Game.systemView:GetProjectedGrouped(_G.Vector2(1, 1), 1e64)) do
		for _, o in ipairs(group.objects or { group.mainObject }) do if o.ref == ship then return true end end
	end
end
local function all(what, want, near)
	Tracks.update()
	check(what .. ', radar screen', seen(onScreen), want)
	check(what .. ', AI', seen(byAI), want)
	check(what .. ', ship computer', seen(byComputer), near)
end

local steps = {
	{ 0, function()
		if not radar() then put('sensor.radar') end
		local function pirate(km) return ShipBuilder.MakeShipNear(Game.player, ShipTemplates.GenericPirate, 20, km, km) end
		ships.A50, ships.B120, ships.C200 = pirate(50), pirate(120), pirate(200)
		ships.T200 = Space.SpawnShipNear('coronatrix', Game.player, 200, 200)
		check('a far pirate is hidden at once', Tracks.isKnown(ships.C200), false)
	end },
	{ 0, function()
		all('radar', 'A50 T200', 'A50')
		check('range', Tracks.radar().range, 1e5)
		check('its name says that it keeps silent', Tracks.label(ships.A50, 'X'), 'X (no transponder)')
		check('the trader does not', Tracks.label(ships.T200, 'X'), 'X')
	end },
	{ 0, function()
		put('sensor.amplifier')
		check('range with the amplifier', math.floor(Tracks.radar().range + 0.5), 140000)
		check('a second one does not fit', equip():GetFreeSlotForEquip(Equipment.Get('sensor.amplifier'):Instance()), nil)
		all('amplifier', 'A50 B120 T200', 'A50 B120')
		Game.player:SetCombatTarget(ships.B120)
		equip():Remove(amplifier())
		all('just lost', 'A50 B120 T200', 'A50')
		Game.SetTimeAcceleration('10x')
	end },
	{ 12, function()
		Game.SetTimeAcceleration('1x')
		all('lost for 12 s', 'A50 T200', 'A50')
		check('and no longer the target', Game.player:GetCombatTarget(), nil)
		swap(nil)
		check('reach without a radar', Tracks.reach(), 1e4)
		Game.SetTimeAcceleration('10x')
	end },
	{ 12, function()
		Game.SetTimeAcceleration('1x')
		check('no radar, AI', seen(byAI), 'T200')
		check('no radar, ship computer', seen(byComputer), '')
		for id, every in pairs { ['sensor.radar_fast'] = 0.5, ['sensor.radar_combat'] = 0.25, ['sensor.radar'] = 1.0 } do
			swap(id)
			check(id .. ' looks every', Tracks.radar().every, every)
			check(id .. ', the ship computer knows it', ShipComputer.ship.radar_s(), every)
		end
		all('radar again', 'A50 T200', 'A50')
		Game.SetView('SystemView')
		Game.systemView:SetSystemSelectionMode('CURRENT_SYSTEM')
		Game.systemView:SetDisplayMode('Orrery')
		Game.systemView:SetVisibility('SHIPS_ON')
	end },
	{ 2, function()
		check('map', seen(onMap), 'A50 T200')
		Game.SetView('WorldView')
		rawset(radar(), 'provides_slots', nil) -- as a radar from before cs44
		Game.SaveGame('sensor-old')
		put('sensor.amplifier')
		Game.SaveGame('sensor-new')
	end },
}
local loaded = {
	new = function()
		check('loaded: the amplifier is in', amplifier() ~= nil, true)
		check('loaded: range', math.floor(Tracks.radar().range + 0.5), 140000)
		equip():Remove(amplifier())
		put('sensor.amplifier')
	end,
	old = function()
		check('an old radar has a socket', put('sensor.amplifier') ~= nil, true)
		check('an old radar: range', math.floor(Tracks.radar().range + 0.5), 140000)
		equip():Remove(amplifier())
		swap('sensor.radar_combat')
		put('sensor.amplifier')
		local hidden = 0
		for _, s in ipairs(Space.GetBodies('Ship')) do if not Tracks.isKnown(s) then hidden = hidden + 1 end end
		say('%d of the ships are hidden', hidden)
	end,
}

if WHAT ~= 'play' then
	-- A loaded game waits for the player, paused
	ui.registerModule('game', { id = 'sensor-test-go', draw = function() if Game.paused then Game.SetTimeAcceleration('1x', true) end end })
	local once = false
	ui.registerModule('mainMenu', { id = 'sensor-test', draw = function() if not once then once = true; Game.LoadGame('sensor-' .. WHAT) end end })
end
Event.Register('onGameStart', function()
	if WHAT ~= 'play' then return Timer:CallAt(Game.time + 1, function() loaded[WHAT](); say('ready') end) end
	local function go(i)
		if not steps[i] then return say('ready') end
		Timer:CallAt(Game.time + steps[i][1] + 1, function() steps[i][2](); go(i + 1) end)
	end
	go(1)
end)
LUA

# Function play - One start of the game. Arguments: play, new or old, and the arguments of the game
play() {
  local what=$1 log="$HOME/sensor-$1.txt" game status=0; shift
  echo "return '$what'" > "$MODULES/SensorTestWhat.lua"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$ROOT/build/pioneer" "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$log" 2>&1 &
  game=$!
  # The runner's time limit ends this loop when the game never gets there
  until grep -q 'SENSORTEST ready' "$log"; do
    if grep -qE "$ERRORS" "$log" || ! kill -0 "$game" 2>/dev/null; then break; fi
    sleep 0.2
  done
  kill -TERM "$game" 2>/dev/null || true
  wait "$game" || status=$?
  grep SENSORTEST "$log" || true
  if grep -E "$ERRORS" "$log" || ! grep -q 'SENSORTEST ready' "$log" || [ "$status" -ne 0 ]; then
    tail -n 25 "$log"
    echo "[sensor-parts] Error: $what, exit status $status" >&2
    exit 1
  fi
}

cd "$ROOT"
play play -sa=0,0,0,0,16
play new -game
play old -game
if [ -n "${SENSOR_SAVE:-}" ]; then
  cp "$SENSOR_SAVE" "$SAVES/sensor-old"
  play old -game
fi
echo "The radar screen, the map, the AI and the ship computer know the same ships, and saved games keep their radar."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version (cs44).
#-------------------------------------------------------------------------------------/
