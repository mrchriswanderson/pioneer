#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/pirate-sensors.sh
# Version: 1.0.0
# Changed: 2026-12-29 07:58:18 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs46 -- CustomCodeDoc/change-sets/cs46-pirate-sensors.md
#   Pirates have the same limits as we do, in a hidden window: a real pirate finds the player,
#   loses the player behind a real planet, searches, finds the player again, and gives up. A
#   chase is saved and loaded.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 180 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
SAVES="$USER_FOLDER/savefiles"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error|CHASETEST FAIL'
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

cat > "$MODULES/ChaseTest.lua" <<'LUA'
local Event, Game, Space, Timer = require 'Event', require 'Game', require 'Space', require 'Timer'
local ShipBuilder, ShipTemplates = require 'modules.MissionUtils.ShipBuilder', require 'modules.MissionUtils.ShipTemplates'
local Chase, Tracks = require 'modules.Sensors.Chase', require 'modules.Sensors.Tracks'
local TollTakers = require 'modules.TollTakers.TollTakers'
local ui = require 'pigui'
local WHAT = require 'modules.ChaseTestWhat'

local function say(...) print('CHASETEST ' .. string.format(...)) end
local function check(what, got, want)
	if got ~= want then return say('FAIL %s: %s, not %s', what, tostring(got), tostring(want)) end
	say('ok %s', what)
end
local function planet()
	local best, d
	for _, b in ipairs(Space.GetBodies('Planet')) do
		local x = Game.player:DistanceTo(b)
		if not d or x < d then best, d = b, x end
	end
	return best
end
local function pirate(km) return ShipBuilder.MakeShipNear(Game.player, ShipTemplates.GenericPirate, 20, km, km) end

local near, far, behind
local gaveUp = {}
Chase.onGiveUp[#Chase.onGiveUp + 1] = function(ship) gaveUp[ship] = true end
local steps = {
	{ 0, function()
		-- a low orbit, so that the planet is large
		local at = planet()
		say('the planet is %s, %d km away', at.label, math.floor(Game.player:DistanceTo(at) / 1000))
		near, far = pirate(50), pirate(5000)
		for _ = 1, 50 do -- by chance it can be behind the planet
			local b = Tracks.between(far, Game.player)
			if not b then break end
			say('the far one is behind %s, so another one', b.label)
			far:Explode()
			far = pirate(5000)
		end
		-- the other side: the ship in an orbit that is hidden from here
		for _ = 1, 200 do
			local s = ShipBuilder.MakeShipOrbit(at, ShipTemplates.GenericPirate, 20, at:GetSystemBody().radius * 1.2, at:GetSystemBody().radius * 1.5)
			if Tracks.between(s, Game.player) == at then behind = s; break end
			s:Explode()
		end
		check('a ship behind the planet exists', behind ~= nil, true)
	end },
	{ 1, function()
		check('near, by radar', Chase.how(near), 'radar')
		check('far, by the transponder', Chase.how(far), 'transponder')
		check('behind the planet, nothing', Chase.how(behind), nil)
		Tracks.setTransponder(false)
		check('far, transponder off', Chase.how(far), nil)
		check('near, transponder off', Chase.how(near), 'radar')
		TollTakers.hunt(near); TollTakers.hunt(far); TollTakers.hunt(behind)
		check('the near one attacks', near:GetCurrentAICommand(), 'CMD_KILL')
		check('the far one searches', Chase.isSearching(far), true)
		check('the one behind the planet searches', Chase.isSearching(behind), true)
		Game.player:setprop('silent', 0)
	end },
	{ 2, function()
		check('transponder on: the far one attacks', far:GetCurrentAICommand(), 'CMD_KILL')
		check('and the hidden one still searches', Chase.isSearching(behind), true)
		Game.player:setprop('silent', 1)
		Game.SaveGame('chase')
		Game.SetTimeAcceleration('10x')
	end },
	{ 14, function()
		check('transponder off again: the far one is lost', Chase.isSearching(far), true)
		check('the near one is not', Chase.isSearching(near), false)
	end },
	{ 190, function()
		Game.SetTimeAcceleration('1x')
		check('the far one gave up', gaveUp[far], true)
	end },
}
local afterLoad = function()
	local attack, search = 0, 0
	for _, s in ipairs(Space.GetBodies('Ship')) do
		if Chase.isSearching(s) then search = search + 1 end
		if s:GetCurrentAICommand() == 'CMD_KILL' then attack = attack + 1 end
	end
	check('loaded: two attack', attack, 2)
	check('loaded: one searches', search, 1)
	check('loaded: the transponder is still off', Tracks.transponderOn(), false)
end

if WHAT ~= 'play' then
	ui.registerModule('game', { id = 'chase-test-go', draw = function() if Game.paused then Game.SetTimeAcceleration('1x', true) end end })
	local once = false
	ui.registerModule('mainMenu', { id = 'chase-test', draw = function() if not once then once = true; Game.LoadGame('chase') end end })
end
Event.Register('onGameStart', function()
	if WHAT ~= 'play' then return Timer:CallAt(Game.time + 1, function() afterLoad(); say('ready') end) end
	Game.player:SetInvulnerable(true)
	local function go(i)
		if not steps[i] then return say('ready') end
		Timer:CallAt(Game.time + steps[i][1] + 1, function() steps[i][2](); go(i + 1) end)
	end
	go(1)
end)
LUA

# Function play - One start of the game. Arguments: play or load, and the arguments of the game
play() {
  local what=$1 log="$HOME/chase-$1.txt" game status=0; shift
  echo "return '$what'" > "$MODULES/ChaseTestWhat.lua"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$ROOT/build/pioneer" "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$log" 2>&1 &
  game=$!
  # The runner's time limit ends this loop when the game never gets there
  until grep -q 'CHASETEST ready' "$log"; do
    if grep -qE "$ERRORS" "$log" || ! kill -0 "$game" 2>/dev/null; then break; fi
    sleep 0.2
  done
  kill -TERM "$game" 2>/dev/null || true
  wait "$game" || status=$?
  grep CHASETEST "$log" || true
  if grep -E "$ERRORS" "$log" || ! grep -q 'CHASETEST ready' "$log" || [ "$status" -ne 0 ]; then
    tail -n 25 "$log"
    echo "[pirate-sensors] Error: $what, exit status $status" >&2
    exit 1
  fi
}

cd "$ROOT"
play play -sa=0,0,0,0,16
play load -game
echo "A pirate finds, loses and forgets the player by its own sensors, and a saved chase goes on."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version (cs46).
#-------------------------------------------------------------------------------------/
