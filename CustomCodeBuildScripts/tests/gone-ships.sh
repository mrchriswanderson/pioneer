#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/gone-ships.sh
# Version: 1.0.0
# Changed: 2026-12-29 08:28:09 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs47 -- CustomCodeDoc/change-sets/cs47-gone-ships.md
#   Ships that our scripts keep in their lists disappear, in a hidden window, without the event onShipDestroyed:
#     gone      saves at once and again three seconds later. No warning about an invalid object, and no list keeps a gone ship
#     load      the game that was saved at once loads and goes on, and the ship that is still there is still hostile
#     damaged   writes a saved game with gone ships in it, as the scripts did before cs47, warnings included
#     repair    that saved game loads and goes on
#   The scripts: Standing, Alliances, TollTakers, PirateTypes, DistressCall and EscapePod.
#   Its games run without the web API for the copilot: that has only 10 ports for all open games, and other tests need them.
#   Without a part, it plays two chains of parts at the same time, each in a home folder of its own.
#   "gone-ships.sh gone" plays only that part ("load" needs the save of "gone", "repair" that of "damaged").
#   GONE_GAME names another program to test, and GONE_DATA the folder that holds its data/. Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 180 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

if [ $# -eq 0 ]; then
  pids=()
  chains=("gone load" "damaged repair")
  for i in "${!chains[@]}"; do
    mkdir -p "$HOME/chain$i/Library/Application Support"
    # shellcheck disable=SC2086
    HOME="$HOME/chain$i" "${BASH_SOURCE[0]}" ${chains[$i]} > "$HOME/chain$i.txt" 2>&1 &
    pids+=($!)
  done
  failed=0
  for i in "${!pids[@]}"; do wait "${pids[$i]}" || failed=1; cat "$HOME/chain$i.txt"; done
  exit "$failed"
fi

MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
GAME="${GONE_GAME:-$ROOT/build/pioneer}"
mkdir -p "$MODULES"

# An error of the game opens a box and waits for a click. In this test the box is a line in the log.
cat > "$HOME/boxes.c" <<'C'
#include <stdio.h>
#include <stdint.h>
int SDL_ShowSimpleMessageBox(uint32_t flags, const char *title, const char *message, void *window);
static int to_log(uint32_t flags, const char *title, const char *message, void *window)
{
	printf("BOX %s: %s\n", title, message);
	fflush(stdout);
	return 0;
}
__attribute__((used, section("__DATA,__interpose"))) static struct { const void *new_one, *old_one; } boxes = { (const void *)to_log, (const void *)SDL_ShowSimpleMessageBox };
C
cc -dynamiclib -undefined dynamic_lookup -o "$HOME/boxes.dylib" "$HOME/boxes.c"

cat > "$MODULES/GoneShipsTest.lua" <<'LUA'
local Event = require 'Event'
local Game = require 'Game'
local Serializer = require 'Serializer'
local Space = require 'Space'
local Timer = require 'Timer'
local ui = require 'pigui'
local Alliances = require 'modules.Alliances.Alliances'
local DistressCall = require 'modules.DistressCall.DistressCall'
local EscapePod = require 'modules.EscapePod.EscapePod'
local PirateTypes = require 'modules.PirateTypes.PirateTypes'
local Practice = require 'modules.AIBridge.Practice'
local Standing = require 'modules.Standing.Standing'
local TollTakers = require 'modules.TollTakers.TollTakers'
local WHAT = require 'modules.GoneShipsTestWhat'

local function say(...) print('GONETEST ' .. string.format(...)) end

-- The state of each script, which only its functions know
local OWNERS = { Standing = Standing.paid, Alliances = Alliances.helps, TollTakers = TollTakers.hasPaid, PirateTypes = PirateTypes.outcome,
	DistressCall = DistressCall.helper, EscapePod = EscapePod.rescuer }
local NAMES = { 'Standing', 'Alliances', 'TollTakers', 'PirateTypes', 'DistressCall', 'EscapePod' }

local function state(name, new)
	for i = 1, 20 do
		local n, v = debug.getupvalue(OWNERS[name], i)
		if n == 'S' then
			if new then debug.setupvalue(OWNERS[name], i, new) end
			return new or v
		end
	end
	error(name .. ' has no S')
end

-- How many ships in this table are gone
local function gone(t, seen)
	seen = seen or {}
	if seen[t] then return 0 end
	seen[t] = true
	local n = 0
	for k, v in pairs(t) do
		for _, x in ipairs { k, v } do
			if type(x) == 'userdata' and x.exists and not x:exists() then n = n + 1
			elseif type(x) == 'table' then n = n + gone(x, seen) end
		end
	end
	return n
end

local function count(t) local n = 0; for _ in pairs(t) do n = n + 1 end; return n end

local function report(when)
	for _, name in ipairs(NAMES) do say('%s: %s keeps %d gone ships', when, name, gone(state(name) or {})) end
end

local first, keep -- ships that disappear, and one that stays

local function setUp()
	local P = Game.player
	local function ship()
		local s = Space.SpawnShipNear('coronatrix', P, 50, 60)
		first[#first + 1] = s
		return s
	end
	first = {}
	local attacker, target, raider = ship(), ship(), ship()
	keep = Space.SpawnShipNear('coronatrix', P, 50, 60)
	Practice.install(keep, Practice.PLAYER)

	-- As the game does it: a hit makes a ship hostile
	Event.Queue('onShipHit', P, attacker)
	Event.Queue('onShipHit', P, keep)
	TollTakers.hunt(attacker)
	PirateTypes.send('raider', { raider, keep })
	TollTakers.send(target)
	-- And what takes longer to come about
	state('Standing').shot[attacker] = true
	state('Standing').runs[attacker] = Game.time
	state('TollTakers').paid[attacker] = true
	state('PirateTypes').over[attacker] = 'paid'
	state('Alliances').helpers[keep] = { band = 'toll', target = attacker }
	state('Alliances').call = { friend = target, foe = attacker, band = 'toll', due = Game.time + 900 }
	state('DistressCall', { since = Game.time, offers = {}, due = Game.time, near = Game.time, ship = target,
		chosen = { who = 'trader', name = 'Test', price = 0, seconds = 60, at = Game.time } })
	state('EscapePod', { stage = 'coming', since = Game.time, rescuer = target, rescuerName = 'Test', missions = {}, left = 0, type = 'coronatrix', name = 'Test' })
end

-- Runs while the ships still exist, so that a hit can come after the end of a ship, as in a real fight
Event.Register('onGoneShipsTest', function()
	say('before: hostile %d, foes %d', count(state('Standing').hostile), count(state('Alliances').foes))
	Event.Queue('onShipDestroyed', first[1], first[2])
	Event.Queue('onShipHit', Game.player, first[1])
	Event.Queue('onGoneShipsTestEnd')
end)
Event.Register('onGoneShipsTestEnd', function() for _, s in ipairs(first) do s:Explode() end end)

local function save(name)
	say('saving %s', name)
	Game.SaveGame(name)
end

Event.Register('onGameStart', function()
	if WHAT == 'load' or WHAT == 'repair' then
		say('loaded')
		Timer:CallAt(Game.time + 4, function()
			report('after loading')
			say('after loading: hostile %d', count(state('Standing').hostile))
			say('done')
		end)
		return
	end
	Timer:CallAt(Game.time + 2, function()
		setUp()
		if WHAT == 'damaged' then -- as before cs47: everything is saved as it is
			for _, name in ipairs(NAMES) do local S = state(name); Serializer:Register(name, function() return S end, function() end) end
		end
	end)
	Timer:CallAt(Game.time + 2.5, function() Event.Queue('onGoneShipsTest') end)
	Timer:CallAt(Game.time + 2.7, function()
		for _, s in ipairs(first) do if s:exists() then say('a ship is still there') end end
		save('gone')
		if WHAT == 'damaged' then say('done') end
	end)
	if WHAT == 'gone' then
		Timer:CallAt(Game.time + 6, function()
			report('while playing')
			save('later')
			say('done')
		end)
	end
end)

-- A loaded game waits for the player, paused
ui.registerModule('game', { id = 'gone-ships-test', draw = function()
	if Game.player and Game.GetTimeAcceleration() ~= '1x' then Game.SetTimeAcceleration('1x', true) end
end })
local started
ui.registerModule('mainMenu', { id = 'gone-ships-test', draw = function()
	if started or WHAT ~= 'load' and WHAT ~= 'repair' then return end
	started = true
	Game.LoadGame('gone')
end })
LUA

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[gone-ships] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function play - Play one part until it is done, and quit
# Arguments: the part, and the option that starts a game
play() {
  local part=$1; shift
  local steps=0
  echo "return '$part'" > "$MODULES/GoneShipsTestWhat.lua"
  LOG="$HOME/$part.txt"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" "$@" EnableAIBridge=0 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  until grep -q 'GONETEST done' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "$part: the game stopped by itself"
    steps=$((steps + 1))
    [ "$steps" -lt 400 ] || fail "$part: nothing came of it in 80 seconds"
    sleep 0.2
  done
  kill -TERM "$game"
  status=0
  wait "$game" || status=$?
  grep 'GONETEST' "$LOG" | sed 's/^.*GONETEST/ /'
  [ "$status" -eq 0 ] || fail "$part: the game ended with exit status $status"
  if grep -E '[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "$part: the game reported an error"; fi
  expect 'done'
}

# Function no_warning - The game must not have shown a warning or an error
no_warning() { if grep -E '^(Error|Fatal|BOX)|invalid object' "$LOG"; then fail "$1: the game showed a warning"; fi; }

# Function expect - The part's log must have this line
expect() { grep -Eq "GONETEST $1" "$LOG" || fail "missing: $1"; }

# Function nothing_gone - No script keeps a gone ship
nothing_gone() {
  local name
  for name in Standing Alliances TollTakers PirateTypes DistressCall EscapePod; do expect "$1: $name keeps 0 gone ships"; done
}

cd "${GONE_DATA:-$ROOT}"
for part in "$@"; do
  echo "$part"
  case "$part" in
    gone)
      play gone -sa=0,0,0,0,16
      expect 'before: hostile 2, foes 1' # the ship that stays helps the player, so it is no foe
      if grep -q 'a ship is still there' "$LOG"; then fail "$part: the ships did not disappear"; fi
      no_warning "$part"
      nothing_gone 'while playing' ;;
    load)
      play load -game
      no_warning "$part"
      expect 'after loading: hostile 1'
      nothing_gone 'after loading' ;;
    damaged)
      play damaged -sa=0,0,0,0,16
      grep -q "'.Standing.hostile.<userdata>' tried to serialize an invalid object" "$LOG" || fail "$part: the saved game is not damaged" ;;
    repair)
      play repair -game
      no_warning "$part"
      nothing_gone 'after loading' ;;
    *) echo "[gone-ships] Error: there is no part '$part'" >&2; exit 2 ;;
  esac
done

echo "Ships that are gone are not saved."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs47.
#-------------------------------------------------------------------------------------/
