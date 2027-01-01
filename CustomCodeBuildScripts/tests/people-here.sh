#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/people-here.sh
# Version: 1.0.0
# Changed: 2027-01-01 12:35:40 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs92 -- CustomCodeDoc/change-sets/cs92-driver.md
#   The list "People here" in the lobby and the work of a driver (cs91, cs92) in the game, in a hidden window: the work office,
#   a passenger, the search for a person, the list of missions and the page with the personal information are opened, and the
#   game is saved and loaded. The rules are tested by "people", without the game.
#   The pictures of the last run are in build/test-logs/people-here/, to look at.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 200 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error|PEOPLETEST WRONG'
GAME="${PEOPLE_GAME:-$ROOT/build/pioneer}"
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

cat > "$MODULES/PeopleTest.lua" <<'LUA'
local Character = require 'Character'
local Deeds = require 'modules.Deeds.Deeds'
local Engine = require 'Engine'
local Equipment = require 'Equipment'
local Event = require 'Event'
local Game = require 'Game'
local Here = require 'modules.People.Here'
local InfoView = require 'pigui.views.info-view'
local Mission = require 'Mission'
local People = require 'modules.People.People'
local PeopleHere = require 'pigui.libs.people-here'
local Roles = require 'modules.Roles.Roles'
local StationView = require 'pigui.views.station-view'
local ui = require 'pigui'
local WHAT = require 'modules.PeopleTestWhat'

local function say(...) print('PEOPLETEST ' .. string.format(...)) end
local function check(ok, what) say('%s %s', ok and 'ok' or 'WRONG', what) end
local function missions() return Character.persistent.player.missions end
local function who(pattern) for _, w in ipairs(Here.list(Game.player:GetDockedWith())) do if w.note:find(pattern) then return w end end end
local hold = 2 -- seconds until the next step. The game makes one picture in 10 seconds
local function picture(name) say('picture of %s', name); hold = 11 end
local function healthy(view) for _, tab in ipairs(view.tabs) do check(not tab.err, tab.id .. ' has no error ' .. tostring(tab.err and tab.err.msg or tab.err or '')) end end

-- The ship is at the place of the mission at once: only the scripts of the rides hear it
local function arrive(m)
	for _, cb in ipairs(Event.callbacks.onPlayerDocked) do
		if debug.getinfo(cb.func).source:find('Rides.lua', 1, true) then cb.func(Game.player, { path = m.location }) end
	end
end

local form
local steps = {
	new = {
		function()
			Game.player:SetShipType('coronatrix')
			local set, cabin = Game.player:GetComponent('EquipSet'), Equipment.Get('misc.cabin_s1'):Instance()
			local slot = set:GetFreeSlotForEquip(cabin)
			check(slot and set:Install(cabin, slot), 'a cabin')
			-- a mission for the doctor has ended five days ago, and a passenger was delighted
			local amara = Character.New { firstname = 'Amara', surname = 'Osei', culture = '', female = true, title = 'Doctor' }
			local m = Mission.New { type = 'Errand', client = amara, title = 'Medicine for ward four', story = 'core/fever-medicine', due = Game.time + 9 * 86400 }
			m.outcome = 'done'
			m:Remove()
			m.deed.at = m.deed.at - 5 * 86400
			People.remember(amara, Game.player:GetDockedWith().path, m.deed)
			Game.SetView('StationView')
			StationView:SwitchTo('lobby')
		end,
		function() PeopleHere.refresh() end,
		function() picture('the lobby off duty') end,
		function() form = PeopleHere.talk(who('looks for drivers')) end,
		function() picture('the work office') end,
		function() form.chatFunc(form, 1); check(Roles.onDuty('driver'), 'on duty') end,
		function() form:Close(); check(who('wants to go to'), 'a passenger waits') end,
		function() picture('the lobby on duty') end,
		function() form = PeopleHere.talk(who('wants to go to')) end,
		function() picture('a passenger') end,
		function() form.chatFunc(form, 1); form:Close(); check(#missions() == 1, 'the passenger is on board') end,
		function() form = PeopleHere.talk(who('wants to ask you')); form.chatFunc(form, 1) end,
		function() picture('the doctor'); check(#missions() == 2, 'a search has begun') end,
		function() form:Close(); Game.SetView('InfoView'); InfoView:SwitchTo('missions') end,
		function() picture('the missions, one without a deadline') end,
		function()
			arrive(missions()[1])
			local d = Deeds.find({ role = 'driver' }, 1)[1]
			check(d and d.result == 'done' and d.points >= 10, 'the ride gave points: ' .. (d and Deeds.words(d) .. ', ' .. tostring(d.points) or 'none'))
			InfoView:SwitchTo('personalInfo')
		end,
		function() picture('the personal page') end,
		function()
			healthy(StationView); healthy(InfoView)
			say('points %d', Roles.points('driver'))
			Game.SaveGame('people-one')
			say('done')
		end,
	},
	load = {
		function() Game.SetView('StationView'); StationView:SwitchTo('lobby') end,
		function()
			say('points %d', Roles.points('driver'))
			check(Roles.onDuty('driver'), 'still on duty')
			check(#missions() == 1 and missions()[1].title == 'The pilot who turned back', 'the search goes on')
			check(People.known('Amara Osei'), 'the doctor is known')
			check(who('^wants to go to') or who('on duty'), 'the list is there')
			healthy(StationView)
			say('done')
		end,
	},
}

local at, last, menu = 0, nil, 0
ui.registerModule('game', { id = 'people-test', draw = function()
	last = last or Engine.nowTime
	if Engine.nowTime - last < hold then return end
	hold = 2
	last, at = Engine.nowTime, at + 1
	local step = (steps[WHAT] or steps.load)[at]
	if step then step() end
end })
ui.registerModule('mainMenu', { id = 'people-test', draw = function()
	menu = menu + 1
	if menu == 10 and WHAT ~= 'new' then Game.LoadGame(WHAT) end
end })
LUA

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[people-here] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function picture - Take a picture as the AI copilot does: a script from the folder of the player may not, and F12 is not heard
# while somebody talks
picture() {
  local info="$USER_FOLDER/ai-bridge/bridge.json"
  sed -n 's/.*"token": *"\([^"]*\)".*/X-Pioneer-Token: \1/p' "$info" > "$HOME/token"
  curl -s -m 20 -H "@$HOME/token" -H 'Content-Type: application/json' -d '{"client":"test","method":"screenshot","params":{}}' \
    "http://127.0.0.1:$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info")/rpc" | grep -q '"ok":true' || fail "no picture"
}

# Function play - Start the game, play one part until it is done, and quit
# Arguments: the name of the part, what the test script does ("new" or a saved game to load), and how the game starts
play() {
  echo "return '$2'" > "$MODULES/PeopleTestWhat.lua"
  LOG="$HOME/$1.txt"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" "${3:--game}" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  local tries=0 pictures=0 asked
  until grep -q 'PEOPLETEST done' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "$1: the game stopped by itself"
    if grep -E "$ERRORS" "$LOG"; then fail "$1: the game reported an error"; fi
    asked=$(grep -c 'PEOPLETEST picture' "$LOG" || true)
    if [ "$asked" -gt "$pictures" ]; then pictures=$asked; picture; fi
    tries=$((tries + 1))
    [ "$tries" -lt 700 ] || fail "$1: nothing came of it in 140 seconds"
    sleep 0.2
  done
  kill -TERM "$game"
  status=0
  wait "$game" || status=$?
  echo "$1"
  sed -n 's/^.*PEOPLETEST/ /p' "$LOG"
  [ "$status" -eq 0 ] || fail "$1: the game ended with exit status $status"
  if grep -E "$ERRORS" "$LOG"; then fail "$1: the game reported an error"; fi
}

# Function value - Print what a part said after a word
value() { sed -n "s/^.*PEOPLETEST $2 //p" "$HOME/$1.txt" | head -n 1; }

cd "$ROOT"
play new new -sa=0,0,0,0,18
rm -rf "$ROOT/build/test-logs/people-here"
mkdir -p "$ROOT/build/test-logs/people-here"
find "$USER_FOLDER/screenshots" -name 'ai-*.jpg' -exec cp {} "$ROOT/build/test-logs/people-here/" \;
pictures=$(find "$ROOT/build/test-logs/people-here" -name '*.jpg' | wc -l | tr -d ' ')
[ "$pictures" = 7 ] || fail "there are $pictures pictures, not 7"
play one people-one
[ "$(value new points)" = "$(value one points)" ] || fail "the points of the driver were lost"
echo "The lobby shows who is there, a ride gives points, and all of it is saved."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs91 and cs92.
#-------------------------------------------------------------------------------------/
