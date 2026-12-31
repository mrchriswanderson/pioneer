#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/parts-in-game.sh
# Version: 1.1.0
# Changed: 2026-12-30 03:15:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs64 to cs67, cs75 -- CustomCodeDoc/2026-12-30-spare-parts.md
#   Ship parts in the real game, in a hidden window, docked at Cydonia:
#     trade   saves the game, puts a laser into the hold and swaps it into the ship on the equipment
#             page, keeps parts in the ship market, buys a Mola Mola, and saves again
#             The captain starts to fit a radar from the hold
#     load    opens that save: the same parts, in the ship and in the hold, and the same mass. The
#             captain goes on, and some hours later the radar is in its place
#     flight  a good engineer fits a hyperdrive in orbit, the hull is hit, and parts are damaged
#     before  opens the first save, which has no list of spare parts, as saves from before cs65
#   The rules have their own test without a game: ship-parts.sh.
#
#   With PICTURES=<folder> it puts pictures of the pages there. The game's own key for a
#   screenshot takes them: a small library in the game presses it when the file "shoot" is there.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 240 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
PICTURES="${PICTURES:-}"
LOG="$HOME/game.txt"
mkdir -p "$MODULES"

# An error of the game opens a box and waits for a click. In this test the box is a line in the log, and the game ends.
# The same library presses Ctrl and the key for a screenshot.
cat > "$HOME/keys.c" <<'C'
#include <SDL.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
static int to_log(Uint32 flags, const char *title, const char *message, SDL_Window *window)
{
	printf("BOX %s: %s\n", title, message);
	fflush(stdout);
	_exit(9);
}
static int step = 0;
static int poll(SDL_Event *event)
{
	static const struct { Uint32 type; SDL_Keycode key; SDL_Scancode code; } keys[] = {
		{ SDL_KEYDOWN, SDLK_LCTRL, SDL_SCANCODE_LCTRL }, { SDL_KEYDOWN, SDLK_KP_MULTIPLY, SDL_SCANCODE_KP_MULTIPLY },
		{ SDL_KEYUP, SDLK_KP_MULTIPLY, SDL_SCANCODE_KP_MULTIPLY }, { SDL_KEYUP, SDLK_LCTRL, SDL_SCANCODE_LCTRL } };
	int got = SDL_PollEvent(event);
	const char *file = getenv("SHOOT_FILE");
	if (got || !event || !file) return got;
	if (step == 0 && unlink(file) != 0) return 0;
	SDL_zerop(event);
	event->type = keys[step].type;
	event->key.state = keys[step].type == SDL_KEYDOWN ? SDL_PRESSED : SDL_RELEASED;
	event->key.keysym.sym = keys[step].key;
	event->key.keysym.scancode = keys[step].code;
	step = (step + 1) % 4;
	return 1;
}
__attribute__((used, section("__DATA,__interpose"))) static struct { const void *new_one, *old_one; } both[] = {
	{ (const void *)to_log, (const void *)SDL_ShowSimpleMessageBox }, { (const void *)poll, (const void *)SDL_PollEvent } };
C
# shellcheck disable=SC2046
cc -dynamiclib -undefined dynamic_lookup $(pkg-config --cflags sdl2) -o "$HOME/keys.dylib" "$HOME/keys.c"

cat > "$MODULES/PartsInGameTest.lua" <<'LUA'
local CrewWork = require 'modules.CrewWork.CrewWork'
local Equipment = require 'Equipment'
local Event = require 'Event'
local Game = require 'Game'
local Lang = require 'Lang'
local ModelSkin = require 'SceneGraph.ModelSkin'
local PartFit = require 'modules.CrewWork.PartFit'
local PartHealth = require 'PartHealth'
local PlayerState = require 'PlayerState'
local ShipDef = require 'ShipDef'
local Timer = require 'Timer'
local StationView = require 'pigui.views.station-view'
local ui = require 'pigui'
local WHAT = require 'modules.PartsInGameTestWhat'

local lsp, l = Lang.GetResource 'module-spareparts', Lang.GetResource 'ui-core'
local LASER = 'laser.pulsecannon_2mw'

local function say(...) print('PARTSTEST ' .. string.format(...)) end
local function check(what, ok) say('%s: %s', ok and 'ok' or 'FAIL', what) end
local function set() return Game.player:GetComponent 'EquipSet' end
local function hold() return Game.player:GetComponent 'CargoManager' end
local function find(parts, id) for _, p in pairs(parts) do if p:GetPrototype() == Equipment.Get(id) then return p end end end
local function near(a, b) return math.abs(a - b) < 0.01 end
local function installed(id) return find(set():GetInstalledEquipment(), id) end
local function spare(id) return find(hold():GetParts(), id) end

-- Everything that a save must keep, as one line
local function state()
	local parts, spares = {}, {}
	for key, p in pairs(set().installed) do parts[#parts + 1] = (type(key) == 'string' and key or 'loose') .. '=' .. p:GetName() .. '/' .. string.format('%.2f/%.2f', p.mass, p.price) end
	for _, p in ipairs(hold():GetParts()) do spares[#spares + 1] = p:GetName() .. '/' .. string.format('%.2f/%.2f', p.mass, p.price) end
	table.sort(parts); table.sort(spares)
	return string.format('%s; %s; hold: %s; used %d; mass %.3f; volume %.3f', Game.player.shipId, table.concat(parts, ', '), table.concat(spares, ', '), Game.player.usedCargo, Game.player.mass_cap, Game.player.equipVolume)
end

-- What only the functions of a page know
local function inside(fn, name)
	for i = 1, 60 do
		local n, v = debug.getupvalue(fn, i)
		if n == name then return v end
		if not n then return nil end
	end
end
local function tab(id) for _, t in ipairs(StationView.tabs) do if t.id == id then return t end end end

-- The next click of the test: the button with this text says once that it was pressed
local press
local button = ui.button
ui.button = function(label, ...)
	local clicked = button(label, ...)
	if press and label == press then press = nil; return true end
	return clicked
end
-- The list in the ship market is open from the start
local header = ui.collapsingHeader
ui.collapsingHeader = function(label, flags) return header(label, label:find('###keepParts', 1, true) and { 'DefaultOpen' } or flags) end

local cannon, radar
local steps
if WHAT == 'trade' then
	steps = {
		function()
			Game.SaveGame('before')
			cannon = Equipment.Get(LASER):Instance()
			check('a laser goes into the hold', hold():AddPart(cannon))
			local autopilot = Equipment.Get 'misc.autopilot':Instance() -- the ship of this start is empty
			for _, slot in pairs(set().slotCache) do
				if not set():GetItemInSlot(slot) and require 'EquipSet'.CompatibleWithSlot(autopilot, slot) then set():Install(autopilot, slot) break end
			end
			check('the first ship has an autopilot', installed 'misc.autopilot' == autopilot)
			PlayerState.AddMoney(1000000)
			Game.SetView('StationView')
			StationView:SwitchTo('equipmentMarketView')
		end,
		'spares',
		function()
			local page = inside(tab 'equipmentMarketView'.draw, 'equipmentWidget')
			for _, slot in ipairs(set():GetAllSlotsOfType('weapon', true)) do
				if require 'EquipSet'.CompatibleWithSlot(cannon, slot) then page:message('onSelectSlot', { equip = set():GetItemInSlot(slot), slot = slot }) break end
			end
		end,
		'place',
		function()
			local market = inside(tab 'equipmentMarketView'.draw, 'equipmentWidget').market
			local first = market.equipmentList and market.equipmentList[1]
			check('the laser from the hold is the first in the list', first and first.equip == cannon and first.available)
			if first then market:message('onFitSpare', first) end
		end,
		'fitted',
		function()
			check('it is in the ship', installed(LASER) == cannon)
			check('it can fire: the ship has a weapon mount for it', #set():GetInstalledOfType('weapon') == 1)
			local station = Game.player:GetDockedWith()
			station:AddShipOnSale { def = ShipDef.molamola, skin = ModelSkin.New():SetRandomColors(require 'Engine'.rand), label = 'TEST-1' }
			StationView:SwitchTo('shipMarketView')
		end,
		function()
			local list = inside(inside(tab 'shipMarketView'.draw, 'tradeMenu') or tab 'shipMarketView'.draw, 'shipMarket') or inside(tab 'shipMarketView'.draw, 'shipMarket')
			for _, offer in pairs(Game.player:GetDockedWith():GetShipsOnSale()) do if offer.label == 'TEST-1' then list.funcs.onClickItem(list, offer) end end
		end,
		'market',
		function() press = lsp.KEEP_ALL end,
		'kept',
		function() press = l.BUY_SHIP end,
		function() press = 'OK' end, -- the shop says thanks, and that box takes all keys
		'bought',
		function()
			check('it is the new ship', Game.player.shipId == 'molamola')
			check('the autopilot came along', installed 'misc.autopilot' ~= nil)
			check('and works', (Game.player.autopilot_cap or 0) > 0)
			hold():AddPart(Equipment.Get 'sensor.radar':Instance())
			hold():AddPart(cannon)
			hold():AddCommodity(require 'Commodities'.metal_alloys, 3)
			PartHealth.set(installed 'misc.autopilot', 0.5)
			PartHealth.set(cannon, 0.4)
			StationView:SwitchTo('shipRepairs')
		end,
		'yard',
		function()
			local plan, why = PartFit.plan(spare 'sensor.radar')
			check('the captain starts to fit the radar: ' .. tostring(why), plan and CrewWork.start(plan))
			say('state %s', state())
			Game.SaveGame('parts')
			Game.SetView('InfoView')
			require 'pigui.views.info-view':SwitchTo('econTrade')
		end,
		'cargo',
		function() require 'pigui.views.info-view':SwitchTo('crew') end,
		'crew',
	}
elseif WHAT == 'load' then
	steps = {
		function()
			say('state %s', state())
			check('the spares are there', spare(LASER) and spare 'sensor.radar')
			check('the work goes on', #CrewWork.jobs() == 1 and not CrewWork.waits(CrewWork.jobs()[1]))
			radar = spare 'sensor.radar'
			check('the damage is as before', near(PartHealth.of(installed 'misc.autopilot'), 0.5) and near(PartHealth.of(spare(LASER)), 0.4))
			Game.SetTimeAcceleration('1000x')
			return 12 * 3600
		end,
		function()
			Game.SetTimeAcceleration('1x')
			check('the radar is in its place, and works', installed 'sensor.radar' == radar and not spare 'sensor.radar' and #CrewWork.jobs() == 0 and (Game.player.radar_cap or 0) > 0)
			local pilot, cash = installed 'misc.autopilot', PlayerState.GetMoney()
			check('the yard repairs the autopilot', PartHealth.yardRepair(Game.player:GetDockedWith(), pilot) and PartHealth.of(pilot) == 1 and near(PlayerState.GetMoney(), cash - pilot.price / 2))
			check('the ship starts', Game.player:Undock())
		end,
		function() check('and flies', Game.player.flightState ~= 'DOCKED') end,
	}
elseif WHAT == 'flight' then
	local drive
	steps = {
		function()
			check('the ship is in space', Game.player:GetFlightState() == 'FLYING')
			hold():AddPart(Equipment.Get 'hyperspace.hyperdrive_1':Instance())
			drive = spare 'hyperspace.hyperdrive_1'
			local plan, why = PartFit.plan(drive)
			check('a new captain cannot fit a hyperdrive: ' .. tostring(why), not plan)
			for c in Game.player:EachCrewMember() do c.engineering = 35 end
			plan, why = PartFit.plan(drive)
			check('a good engineer can: ' .. tostring(why), plan and CrewWork.start(plan))
			CrewWork.jobs()[1].done = 0.97 -- near a star the time runs slowly
			Game.SetTimeAcceleration('1000x')
			return 1200
		end,
		function()
			Game.SetTimeAcceleration('1x')
			check('the hyperdrive is in its place', set():GetInstalledOfType('hyperdrive')[1] == drive and #hold():GetParts() == 0)
			for _, id in ipairs { 'misc.autopilot', 'sensor.radar' } do
				local part = Equipment.Get(id):Instance()
				for _, slot in pairs(set().slotCache) do if not set():GetItemInSlot(slot) and require 'EquipSet'.CompatibleWithSlot(part, slot) then set():Install(part, slot) break end end
			end
			Game.player:SetHullPercent(70)
			return 40
		end,
		function()
			local hurt = PartHealth.damaged(Game.player)
			check('the hits have damaged parts, and no hyperdrive', #hurt > 0 and PartHealth.of(drive) == 1)
			hold():AddCommodity(require 'Commodities'.metal_alloys, 3)
			Game.SetView('InfoView')
			require 'pigui.views.info-view':SwitchTo('crew')
		end,
		'flight',
	}
else
	steps = {
		function()
			check('an older save has no spares', #hold():GetParts() == 0)
			check('and takes one', hold():AddPart(Equipment.Get(LASER):Instance()) and Game.player.usedCargo == hold():GetUsedSpace() and #hold():GetParts() == 1)
		end,
	}
end

local started, due
Event.Register('onGameStart', function()
	if started then return end
	started = true
	say('ship %s', Game.player.shipId)
	local at = 0
	local function nextStep()
		at = at + 1
		local step = steps[at]
		if not step then return say('done') end
		local wait = 6
		if type(step) == 'string' then say('picture %s', step) else
			local ok, result = pcall(step)
			if not ok then say('FAIL: step %d: %s', at, tostring(result)) end
			wait = ok and result or 1.5 -- a step can ask for more game time
		end
		Timer:CallAt(Game.time + wait, function() due = nextStep end)
	end
	Timer:CallAt(Game.time + 2, function() due = nextStep end)
end)
-- A page can only be opened while the game draws
ui.registerModule('game', { id = 'parts-test-steps', draw = function()
	if started and Game.paused then Game.SetTimeAcceleration('1x') end -- a loaded game waits
	local step = due
	due = nil
	if step then step() end
end })

-- The main menu, for the parts that open a save
local loading
ui.registerModule('mainMenu', { id = 'parts-test', draw = function()
	if WHAT == 'trade' or loading then return end
	loading = true
	if WHAT == 'flight' then Game.StartGame(require 'SystemPath'.New(0, 0, 0, 0, 1), 0, 'coronatrix') else Game.LoadGame(WHAT == 'load' and 'parts' or 'before') end
end })
LUA

# The script can be stopped from outside. Then its game ends too
trap '[ -z "${game:-}" ] || kill -TERM "$game" 2>/dev/null || true' EXIT
trap 'exit 143' TERM INT

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[parts-in-game] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function picture - Press the key for a screenshot, and give the picture its name
picture() {
  local new i
  [ -n "$PICTURES" ] || return 0
  touch "$HOME/shoot"
  for i in $(seq 1 80); do
    new=$(ls "$USER_FOLDER/screenshots/"*.png 2>/dev/null | head -n 1) || true
    if [ -n "$new" ]; then sleep 0.5; mv "$new" "$PICTURES/$1.png"; return 0; fi
    sleep 0.1
  done
  echo "[parts-in-game] Warning: no picture of '$1'" >&2
}

# Function play - Play one part until it is done, and quit
# Arguments: the part, and the option that starts a game
play() {
  local part=$1 steps=0 seen=0 status=0 name
  shift
  echo "return '$part'" > "$MODULES/PartsInGameTestWhat.lua"
  LOG="$HOME/$part.txt"
  DYLD_INSERT_LIBRARIES="$HOME/keys.dylib" SHOOT_FILE="$HOME/shoot" "$ROOT/build/pioneer" "$@" EnableAIBridge=0 HiddenWindow=1 ScrWidth=1600 ScrHeight=900 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=1 > "$LOG" 2>&1 &
  game=$!
  until grep -q 'PARTSTEST done' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "$part: the game stopped by itself"
    if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |PARTSTEST FAIL' "$LOG"; then fail "$part: the game reported an error"; fi
    name=$(sed -n 's/^.*PARTSTEST picture //p' "$LOG" | tail -n +$((seen + 1)) | head -n 1)
    if [ -n "$name" ]; then seen=$((seen + 1)); picture "$name"; fi
    steps=$((steps + 1))
    [ "$steps" -lt 600 ] || fail "$part: it did not end"
    sleep 0.2
  done
  kill -TERM "$game"
  wait "$game" || status=$?
  grep 'PARTSTEST ok' "$LOG" | sed 's/^.*PARTSTEST/ /'
  [ "$status" -eq 0 ] || fail "$part: the game ended with exit status $status"
  if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |PARTSTEST FAIL' "$LOG"; then fail "$part: the game reported an error"; fi
}

cd "$ROOT"
[ -z "$PICTURES" ] || mkdir -p "$PICTURES"
# FLIGHT_ONLY=1 leaves out the parts that take most of the time
if [ -n "${FLIGHT_ONLY:-}" ]; then play flight -game; echo "Work in flight and damage go well."; exit 0; fi
play trade -sa=0,0,0,0,18
play load -game
[ "$(sed -n 's/^.*PARTSTEST state //p' "$HOME/trade.txt")" = "$(sed -n 's/^.*PARTSTEST state //p' "$HOME/load.txt")" ] || {
  grep 'PARTSTEST state' "$HOME/trade.txt" "$HOME/load.txt"; fail "the save has other parts than the ship had"; }
play flight -game
play before -game

echo "Parts go into the hold, into the ship and along to a new one, and a save keeps them."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs64 to cs67.
# 2026-12-30 - 1.1.0: Damaged parts and work in flight, for cs75.
#-------------------------------------------------------------------------------------/
