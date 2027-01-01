#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/deeds-saved.sh
# Version: 1.0.0
# Changed: 2027-01-01 12:35:40 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs89 -- CustomCodeDoc/change-sets/cs89-deeds.md
#   The record of deeds in the game, in a hidden window: story missions from the board are accepted
#   and end early and late, the Log Book says how the client felt, and the game is saved after each.
#   The newer saved game has both deeds. The older one has only the first, with the same id.
#   The rules are tested by "deeds", without the game.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 200 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error|DEEDTEST WRONG'
GAME="${DEEDS_GAME:-$ROOT/build/pioneer}"
mkdir -p "$MODULES" "$USER_FOLDER/savefiles"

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

cat > "$MODULES/DeedsTest.lua" <<'LUA'
local Deeds = require 'modules.Deeds.Deeds'
local Event = require 'Event'
local FlightLog = require 'modules.FlightLog.FlightLog'
local Character = require 'Character'
local Game = require 'Game'
local Lang = require 'Lang'
local Mission = require 'Mission'
local SpaceStation = require 'SpaceStation'
local ui = require 'pigui'
local WHAT = require 'modules.DeedsTestWhat'

local l = Lang.GetResource('module-storymissions')
local function say(...) print('DEEDTEST ' .. string.format(...)) end
local function check(ok, what) say('%s %s', ok and 'ok' or 'WRONG', what) end
local function missions() return Character.persistent.player.missions end

-- Says yes to a story mission on the board, as a player does
local function accept()
	local form = setmetatable({}, { __index = function() return function() end end })
	local station = Game.player:GetDockedWith()
	for ref, ad in pairs(SpaceStation.adverts[station]) do
		if (ad.icon == 'delivery' or ad.icon == 'delivery_urgent') and debug.getinfo(ad.onChat).source:find('StoryMissions.lua', 1, true) then
			local before = #missions()
			ad.onChat(form, ref, 3)
			if #missions() > before then return missions()[#missions()] end
		end
	end
end

-- The ship is at every stop at once: the script of the missions only hears where it docked
local function finish(m)
	for _ = 1, #m.stops do
		for _, cb in ipairs(Event.callbacks.onPlayerDocked) do
			if debug.getinfo(cb.func).source:find('StoryMissions.lua', 1, true) then cb.func(Game.player, { path = m.location }) end
		end
	end
end

local function newest() return Deeds.find(nil, 1)[1] end

local first
local steps = {
	new = {
		[5] = function()
			check(#Deeds.find() == 0, 'a new game has no deeds')
			first = accept()
			check(first, 'a story mission is accepted')
		end,
		[6] = function()
			if not first then return end
			finish(first)
			local d = newest()
			check(d and d.result == 'done' and d.happy == 5 and d.story and d.place and d.place:IsSameSystem(Game.system.path), 'finished early: the client is delighted')
			say('%s, %s: %s', d.client.name, d.client.job, Deeds.words(d))
			local entry
			for e in FlightLog:GetLogEntries({ Mission = true }, 1) do entry = e.text end
			check(entry:find(Deeds.words(d), 1, true), 'the Log Book says so: ' .. entry)
			say('deed %s', d.id)
			Game.SaveGame('deeds-one')
		end,
		[7] = function()
			-- a second deed, which the older saved game does not have. The board of one station does not always have two stories
			local m = Mission.New { type = 'Errand', client = Character.New(), title = 'Late', due = Game.time - 3 * 86400 }
			m.outcome = 'late'
			m:Remove()
			check(newest().result == 'late' and newest().happy == 2, 'three days late: ' .. Deeds.words(newest()))
		end,
		[8] = function() Game.SaveGame('deeds-two'); say('deeds %d', #Deeds.find()); say('done') end,
	},
	load = { [5] = function()
		say('deeds %d', #Deeds.find())
		say('deed %s', Deeds.find()[#Deeds.find()].id)
		check(Deeds.find()[#Deeds.find()].place:GetStarSystem().name ~= '', 'the place is a place again')
		say('done')
	end },
}

local frame, menu = 0, 0
ui.registerModule('game', { id = 'deeds-test', draw = function()
	local dock = Game.player:GetDockedWith()
	if not dock or not SpaceStation.adverts[dock] or not next(SpaceStation.adverts[dock]) then return end -- a busy Mac draws before the board is filled
	frame = frame + 1
	local step = (steps[WHAT] or steps.load)[frame]
	if step then step() end
end })
ui.registerModule('mainMenu', { id = 'deeds-test', draw = function()
	menu = menu + 1
	if menu == 10 and WHAT ~= 'new' then Game.LoadGame(WHAT) end
end })
LUA

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[deeds-saved] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function play - Start the game, play one part until it is done, and quit
# Arguments: the name of the part, what the test script does ("new" or a saved game to load), and how the game starts
play() {
  echo "return '$2'" > "$MODULES/DeedsTestWhat.lua"
  LOG="$HOME/$1.txt"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" "${3:--game}" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 EnableAIBridge=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  local tries=0
  until grep -q 'DEEDTEST done' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "$1: the game stopped by itself"
    if grep -E "$ERRORS" "$LOG"; then fail "$1: the game reported an error"; fi
    tries=$((tries + 1))
    [ "$tries" -lt 300 ] || fail "$1: nothing came of it in a minute"
    sleep 0.2
  done
  kill -TERM "$game"
  status=0
  wait "$game" || status=$?
  echo "$1"
  sed -n 's/^.*DEEDTEST/ /p' "$LOG"
  [ "$status" -eq 0 ] || fail "$1: the game ended with exit status $status"
  if grep -E "$ERRORS" "$LOG"; then fail "$1: the game reported an error"; fi
}

# Function value - Print what a part said after a word
value() { sed -n "s/^.*DEEDTEST $2 //p" "$HOME/$1.txt" | head -n 1; }

cd "$ROOT"
play new new -sa=0,0,0,0,18
play two deeds-two
play one deeds-one
[ "$(value new deeds)" = "$(value two deeds)" ] || fail "the newer saved game lost a deed"
[ "$(value one deeds)" = 1 ] || fail "the older saved game does not have one deed"
[ "$(value new deed)" = "$(value one deed)" ] || fail "the deed has another id after loading"
echo "The game remembers what the player did, and an older saved game brings back the older deeds."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs89.
#-------------------------------------------------------------------------------------/
