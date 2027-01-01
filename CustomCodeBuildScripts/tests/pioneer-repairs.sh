#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/pioneer-repairs.sh
# Version: 1.0.0
# Changed: 2027-01-01 05:52:05 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs88 -- CustomCodeDoc/change-sets/cs88-pioneer-repairs.md
#   The five repairs from Pioneer (B-275), one game in a hidden window for each part:
#     spin    ships that roll when their order begins stop rolling, at 1x
#     door    a ship that the autopilot flies out through the entrance of a station is not hurt
#     guns    the guns are silent while the ship only turns, after a button or key was let go over a window
#     scoop   the fuel scoop fills the main tank to 100%, and then the hold
#     land    ships whose thrusters are as strong as gravity dock on Earth, and do not hang above the port
#   REPAIR_PARTS="door guns" runs only these. REPAIR_ROOT=<folder> takes the built game of another folder, to see a fault before its repair.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 2400 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
GAME_ROOT="${REPAIR_ROOT:-$ROOT}"
mkdir -p "$USER_FOLDER/data/modules"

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

# A hidden window gets no mouse and no keys. This library reads the game's own log and sends what the lines "REPAIRTEST input ..." say
cat > "$HOME/input.c" <<'C'
#include <SDL.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static void *input(void *path)
{
	char line[1024], what[16];
	FILE *log = fopen(path, "r");
	if (!log) return NULL;
	for (;;) {
		long at = ftell(log);
		int a, b, c;
		if (!fgets(line, sizeof line, log) || !strchr(line, '\n')) {
			clearerr(log);
			fseek(log, at, SEEK_SET);
			usleep(5000);
			continue;
		}
		char *found = strstr(line, "REPAIRTEST input ");
		if (!found || sscanf(found, "REPAIRTEST input %15s %d %d %d", what, &a, &b, &c) != 4) continue;
		Uint32 window = 1;
		while (window < 100 && !SDL_GetWindowFromID(window)) window++;
		SDL_Event event;
		memset(&event, 0, sizeof event);
		if (!strcmp(what, "move")) {
			event.type = SDL_MOUSEMOTION;
			event.motion.windowID = window;
			event.motion.x = a;
			event.motion.y = b;
		} else if (!strcmp(what, "button")) {
			event.type = a ? SDL_MOUSEBUTTONDOWN : SDL_MOUSEBUTTONUP;
			event.button.windowID = window;
			event.button.state = a ? SDL_PRESSED : SDL_RELEASED;
			event.button.button = b;
			event.button.clicks = 1;
		} else {
			event.type = a ? SDL_KEYDOWN : SDL_KEYUP;
			event.key.windowID = window;
			event.key.state = a ? SDL_PRESSED : SDL_RELEASED;
			event.key.keysym.sym = b;
			event.key.keysym.scancode = SDL_GetScancodeFromKey(b);
		}
		SDL_PushEvent(&event);
	}
}
__attribute__((constructor)) static void start(void)
{
	pthread_t thread;
	char *path = getenv("REPAIRTEST_LOG");
	if (path) pthread_create(&thread, NULL, input, path);
}
C
# shellcheck disable=SC2046
cc -dynamiclib -undefined dynamic_lookup $(pkg-config --cflags sdl2) -o "$HOME/input.dylib" "$HOME/input.c"

cat > "$USER_FOLDER/data/modules/RepairTest.lua" <<'LUA'
local Commodities, Equipment, Event, Game = require 'Commodities', require 'Equipment', require 'Event', require 'Game'
local Input, Space, Timer, ui = require 'Input', require 'Space', require 'Timer', require 'pigui'
local Vector2, Vector3 = _G.Vector2, _G.Vector3
local WHAT = require 'modules.RepairTestWhat'

local ended
local function say(...) print('REPAIRTEST ' .. string.format(...)) end
local function done() if not ended then ended = true; say('done') end end
local function fail(...) say('FAIL %s', string.format(...)) end
local function find(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end
local function bodies(kind)
	local all = {}
	for _, b in ipairs(Space.GetBodies(kind)) do all[#all + 1] = b end
	return all
end
-- The largest station in orbit, and another one to fly to
local function stations()
	local home, goal
	for _, s in ipairs(bodies('SpaceStation')) do
		if not s:IsGroundStation() and (not home or s:GetPhysicalRadius() > home:GetPhysicalRadius()) then home = s end
	end
	for _, s in ipairs(bodies('SpaceStation')) do
		if s ~= home and not s:IsGroundStation() and (not goal or home:DistanceTo(s) < home:DistanceTo(goal)) then goal = s end
	end
	return home, goal
end
-- Runs go() when the player's ship flies
local function inFlight(go)
	Timer:CallEvery(0.5, function()
		local state = Game.player:GetFlightState()
		if state == 'DOCKED' then Game.player:Undock() end
		if state ~= 'FLYING' then return end
		go()
		return true
	end)
end

local parts = {}

function parts.spin()
	local P, home = Game.player, stations()
	assert(P:SetDockedWith(home))
	local ships = {}
	local function add(name, order)
		local s = Space.SpawnShipNear('coronatrix', home, 40, 60)
		s:SetAngVelocity(Vector3(0, 0, 1.5)) -- a new ship points along the axes of the space around it, so this is a roll
		order(s)
		ships[#ships + 1] = { name = name, ship = s, start = Game.time }
	end
	for i = 1, 4 do add('attack ' .. i, function(s) s:AIKill(P) end) end
	for i = 1, 2 do add('dock ' .. i, function(s) s:AIDockWith(home) end) end
	Game.SetTimeAcceleration('1x')
	Timer:CallEvery(0.25, function()
		local waiting = false
		for _, x in ipairs(ships) do
			if not x.over then
				local roll, age = math.abs(x.ship:GetMotion().z), Game.time - x.start
				if roll > 0.1 then x.last = age end
				if age > 60 then
					x.over = true
					if x.last and x.last > 5 then fail('%s: the roll ended only after %.1f s', x.name, x.last)
					else say('%s: the roll ended after %.1f s', x.name, x.last or 0) end
				else waiting = true end
			end
		end
		if not waiting then done() return true end
	end)
end

function parts.door()
	local P, home, goal = Game.player, stations()
	P:SetShipType('coronatrix')
	local n, stage, since = 0, 'next', 0
	Event.Register('onShipCollided', function(s, other) if s == P then say('  hit: %s, %.0f m from the middle', other and other.label or 'nothing with a name', P:DistanceTo(home)) end end)
	Timer:CallEvery(0.05, function()
		if stage == 'next' then
			n = n + 1
			if n > 4 then done() return true end
			P:CancelAI(); P:SetHullPercent(100)
			for _, s in ipairs(bodies('Ship')) do if s ~= P and s:DistanceTo(home) < 8000 then s:Explode() end end
			if not P:SetDockedWith(home) then fail('no bay') done() return true end
			P:AIFlyTo(goal)
			Game.SetTimeAcceleration('1x')
			stage = 'bay'
		elseif stage == 'bay' and P:GetFlightState() == 'FLYING' and P:DistanceTo(home) > 400 then
			-- Back to the entrance, with the order still on. Not earlier: between the bays it can hit their real walls
			P:SetVelocity(P:GetVelocity():normalized() * -100)
			stage, since = 'back', Game.time
			say('way %d: turned around %.0f m from the middle, hull %.1f%%, %s', n, P:DistanceTo(home), P:GetHullPercent(), Game.GetTimeAcceleration())
		elseif stage == 'back' then
			local d, hull = P:DistanceTo(home), P:GetHullPercent()
			if hull < 99.9 then fail('way %d: the hull is at %.1f%%, %.0f m from the middle', n, hull, d)
			elseif d > 700 then say('way %d: out at the entrance with its hull at 100%%, %.0f m from the middle', n, d)
			elseif Game.time - since > 30 then fail('way %d: not out after 30 s, %.0f m from the middle', n, d)
			else return end
			stage = 'next'
		end
	end)
end

function parts.guns()
	local P, shots, focus, text = Game.player, 0, false, ''
	local LEFT, RIGHT, SPACE = 1, 3, 32
	ui.registerModule('game', { id = 'repair-test', draw = function()
		ui.setNextWindowPos(Vector2(20, 300), 'Always')
		ui.setNextWindowSize(Vector2(200, 100), 'Always')
		ui.window('repair-test', {}, function()
			ui.text('a window')
			if focus then ui.setKeyboardFocusHere(); text = ui.inputText('##repair-test', text, {}) end
		end)
	end })
	Event.Register('onShipFiring', function(s) if s == P then shots = shots + 1 end end)
	local function move(where) return function() if where == 'window' then say('input move 100 350 0') else say('input move %d %d 0', ui.screenWidth / 2, ui.screenHeight * 0.4) end end end
	local function button(down, b) return function() say('input button %d %d 0', down, b) end end
	local function key(down) return function() say('input key %d %d 0', down, SPACE) end end
	local function none() shots = 0 end
	local function quiet(what) return function() if shots > 0 then fail('%s: the guns fire', what) else say('%s: the guns are silent', what) end end end
	local function fires(what) return function() if shots == 0 then fail('%s: the guns do not fire, so this part shows nothing', what) else say('%s: the guns fire', what) end end end
	local steps = {
		move('space'), button(1, RIGHT), button(1, LEFT), fires('both buttons'), button(0, LEFT), button(0, RIGHT), none, quiet('after both buttons'),
		button(1, LEFT), move('window'), button(0, LEFT), move('space'), none, button(1, RIGHT), quiet('turning, after the left button was let go over a window'), button(0, RIGHT),
		button(1, LEFT), button(0, LEFT), none,
		key(1), fires('the key'), key(0), none, quiet('after the key'),
		key(1), function() focus = true end, key(0), function() focus = false end, none, quiet('after the key was let go in a text field'), key(1), key(0),
		key(1), function() Input.EnableBindings(false) end, key(0), function() Input.EnableBindings(true) end, none, quiet('after the key was let go in a menu'), key(1), key(0),
	}
	inFlight(function()
		local set = P:GetComponent('EquipSet')
		local old = {}
		for _, e in pairs(set:GetInstalledEquipment()) do if e.slot and e.slot.type:match('^weapon') then old[#old + 1] = e end end
		for _, e in ipairs(old) do set:Remove(e) end
		local gun = Equipment.Get('laser.pulsecannon_1mw'):Instance()
		if gun.SpecializeForShip then gun:SpecializeForShip(set.config) end
		if not set:Install(gun, set:GetFreeSlotForEquip(gun)) then fail('the gun does not fit') done() return end
		P:SetFlightControlState('CONTROL_MANUAL')
		Game.SetView('WorldView')
		Game.SetTimeAcceleration('1x')
		local n = 0
		Timer:CallEvery(0.6, function()
			n = n + 1
			if not steps[n] then done() return true end
			steps[n]()
		end)
	end)
end

function parts.scoop()
	local P, planet = Game.player, find('Saturn')
	local count, full = {}, nil
	Event.Register('onShipScoopFuel', function(s, phase) if s == P and type(phase) == 'string' then count[phase] = (count[phase] or 0) + 1 end end)
	inFlight(function()
		P:SetShipType('coronatrix')
		P:setprop('fuel_scoop_cap', 4)
		P:UpdateEquipStats()
		P:SetInvulnerable(true)
		P:SetFuelPercent(95)
		local hold = P:GetComponent('CargoManager')
		hold:AddCommodity(Commodities.metal_ore, hold:GetFreeSpace() - 2)
		say('%d t of room in the hold, the tank at %.1f%%', hold:GetFreeSpace(), P.fuel)
		Space.PutShipIntoOrbit(P, planet)
		P:SetFlightControlState('CONTROL_FIXHEADING_FORWARD')
		Game.SetTimeAcceleration('10x')
		local start, told = Game.time, 0
		Timer:CallEvery(0.1, function()
			local up = P:GetPositionRelTo(planet):normalized()
			local v = P:GetVelocity()
			local along = (v - up * v:dot(up)):normalized()
			local _, density = P:GetAtmosphericState(planet)
			density = density or 0
			local height = P:GetAltitudeRelTo(planet)
			-- down to where the scoop works, and then level
			local down = density < 0.02 and (density < 0.001 and math.max(500, math.min(50000, height / 50)) or 200) or -200
			P:SetVelocity(along * 3000 - up * down)
			if Game.time - told > 60 then told = Game.time; say('  %.0f s: %.0f km high, density %.4f, tank %.2f%%, %d t of hydrogen', Game.time - start, height / 1000, density, P.fuel, hold:CountCommodity(Commodities.hydrogen)) end
			if hold:GetFreeSpace() < 1 then full = full or Game.time end
			if full and Game.time - full > 20 then
				local tank = P.fuel
				if tank < 99.9 then fail('the hold is full, and the tank is at %.2f%%', tank) else say('the hold is full, and the tank is at %.2f%%', tank) end
				say('messages: tank %d, cargo %d, collected %d, stop %d', count.tank or 0, count.cargo or 0, count.collected or 0, count.stop or 0)
				for phase, n in pairs(count) do if n > 4 then fail('the message "%s" came %d times', phase, n) end end
				done()
				return true
			end
			if Game.time - start > 6000 then fail('nothing scooped'); done() return true end
		end)
	end)
end

function parts.land()
	-- The thrusters of these ships push them down with about 1 g at most. On Earth that is as much as gravity: the case of the fault
	local flights = { { 'London', 'Earth', 'xylophis' }, { 'London', 'Earth', 'bluenose' }, { 'Cydonia', 'Mars', 'bluenose' } }
	local P, n, stage, start, told, last, flight, port, planet = Game.player, 0, 'next', 0, 0, 0, nil, nil, nil
	inFlight(function()
		Timer:CallEvery(0.5, function()
			if stage == 'next' then
				if P:GetFlightState() == 'DOCKED' then P:Undock() end
				if P:GetFlightState() ~= 'FLYING' then return end
				n = n + 1
				flight = flights[n]
				if not flight then done() return true end
				port, planet = find(flight[1]), find(flight[2])
				P:CancelAI()
				P:SetFlightControlState('CONTROL_MANUAL')
				P:SetShipType(flight[3])
				P:UpdateEquipStats()
				P:SetFuelPercent(100)
				P:SetInvulnerable(true) -- the way here through the air does not count
				Space.PutShipIntoOrbit(P, planet)
				stage = 'there'
				return
			end
			local to, up, height = port:GetPositionRelTo(P), P:GetPositionRelTo(planet):normalized(), P:GetAltitudeRelTo(planet)
			local side = to - up * to:dot(up)
			if stage == 'there' then
				local far = to:dot(up) < -4e6 and 10e6 or side:length() -- on the other side of the planet, too
				local off = (far > 20e3 and 110e3 or 12e3) - height
				Game.SetTimeAcceleration(far < 300e3 and '10x' or '100x', true)
				-- A slow computer calls this only once in many seconds of the game, so the speeds follow from the time since the last call
				local dt = math.max(0.5, math.min(100, Game.time - last))
				last = Game.time
				local speed = math.min(far < 300e3 and 3000 or 20000, far / math.max(20, 2 * dt))
				P:SetVelocity(side:normalized() * speed + up * (math.max(-3000, math.min(3000, off / math.max(10, 2 * dt))) - speed * speed * dt / (2 * up:dot(P:GetPositionRelTo(planet)))))
				if Game.time - told > 120 then told = Game.time; say('  on the way: %.0f km to go, %.1f km high, %s, tank %.0f%%', far / 1000, height / 1000, P:GetFlightState(), P.fuel) end
				if far > 2e3 or math.abs(off) > 2e3 then return end
				P:SetVelocity(up * 0)
				P:SetInvulnerable(false)
				P:SetHullPercent(100)
				P:AIDockWith(port)
				stage, start, told = 'lands', Game.time, 0
				say('%s at %s: ordered %.1f km above the ground', flight[3], port.label, height / 1000)
				return
			end
			Game.SetTimeAcceleration('10x')
			if Game.time - told > 60 then told = Game.time; say('  %.0f s: %.2f km high, %s, %s', Game.time - start, height / 1000, P:GetFlightState(), Game.GetTimeAcceleration()) end
			if P:GetHullPercent() < 99.9 then fail('%s at %s: the hull is at %.1f%%', flight[3], port.label, P:GetHullPercent()); done() return true end
			if P:GetFlightState() == 'DOCKED' then
				-- Without the repair these ships hang some hundred meters up, sink slowly, and need about 300 s
				(Game.time - start > 200 and fail or say)('%s at %s: docked after %.0f s', flight[3], port.label, Game.time - start)
				stage = 'next'
			elseif Game.time - start > 900 then
				fail('%s at %s: not docked after 15 minutes, %.2f km above the ground', flight[3], port.label, height / 1000)
				P:CancelAI()
				stage = 'next'
			end
		end)
	end)
end

Event.Register('onPlayerShipLost', function() fail('the ship is lost') done() end)
Event.Register('onGameStart', function() parts[WHAT]() end)
LUA

cd "$GAME_ROOT"
game= LOG="$HOME/repair.txt" failed=
trap '[ -z "$game" ] || kill -KILL "$game" 2>/dev/null || true' EXIT # it must not run on, however this test ends

# Function play - Run the game for one part until it is done. A fault in one part does not stop the others
play() {
  local what=$1 status=0 shown=0 lines
  echo "== $what"
  echo "return '$what'" > "$USER_FOLDER/data/modules/RepairTestWhat.lua"
  LOG="$HOME/repair-$what.txt"
  : > "$LOG"
  REPAIRTEST_LOG="$LOG" DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib:$HOME/input.dylib" "$GAME_ROOT/build/pioneer" -sa=0,0,0,0,16 \
    HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 EnableAIBridge=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  until grep -q 'REPAIRTEST done' "$LOG"; do
    if ! kill -0 "$game" 2>/dev/null; then tail -n 30 "$LOG"; echo "the game stopped by itself"; failed="$failed $what"; game=; return; fi
    # the steps at once, so that they are there when the time limit ends this test
    lines=$(grep -c 'REPAIRTEST' "$LOG" || true)
    if [ "$lines" -gt "$shown" ]; then grep 'REPAIRTEST' "$LOG" | sed -n "$((shown + 1)),${lines}p" | sed 's/^.*REPAIRTEST/ /' | grep -v '^  input' || true; shown=$lines; fi
    sleep 0.5
  done
  grep 'REPAIRTEST' "$LOG" | tail -n "+$((shown + 1))" | sed 's/^.*REPAIRTEST/ /' | grep -v '^  input' || true
  kill -TERM "$game"
  wait "$game" || status=$?
  game=
  if [ "$status" -ne 0 ]; then echo "the game ended with exit status $status"; failed="$failed $what"; return; fi
  if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error|REPAIRTEST FAIL' "$LOG"; then failed="$failed $what"; fi
}

for what in ${REPAIR_PARTS:-spin door guns scoop land}; do play "$what"; done
if [ -n "$failed" ]; then echo "[pioneer-repairs] Error: something is wrong in:$failed" >&2; exit 1; fi
echo "The five faults of Pioneer do not happen: ${REPAIR_PARTS:-spin door guns scoop land}."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs88 (B-275).
#-------------------------------------------------------------------------------------/
