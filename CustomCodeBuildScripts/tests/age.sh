#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/age.sh
# Version: 1.0.0
# Changed: 2026-12-29 08:03:48 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs30 -- CustomCodeDoc/change-sets/cs30-age.md
#   Checks that everybody has an age, in a hidden window:
#     new     a game from the new game window: the player is 25. A crew member is hired from the
#             advert, which shows the age. The screens are drawn, the AI reads the ages, and birthdays
#             and time asleep count right. It saves the game twice: as it is, and without any
#             birth date, as games were before cs30
#     same    the saved game has the same birth dates
#     old     the save without birth dates gives everybody a plausible one. It is saved again
#     again   that save has the birth dates that "old" gave
#     jump    two days pass in hyperspace, and everybody is that much older
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   AGE_SAVE=<file> loads that saved game in place of the rest, and saves and loads it again: for
#   saves from older releases. It is copied first, and never changed.
#
#   Limit: 150 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
SAVES="$USER_FOLDER/savefiles"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error|AGETEST WRONG'
GAME="${AGE_GAME:-$ROOT/build/pioneer}"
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

cat > "$MODULES/AgeTest.lua" <<'LUA'
local Character = require 'Character'
local Event = require 'Event'
local Game = require 'Game'
local Lang = require 'Lang'
local SpaceStation = require 'SpaceStation'
local InfoView = require 'pigui.views.info-view'
local NewGameWindow = require 'pigui.modules.new-game-window.class'
local ui = require 'pigui'
local WHAT = require 'modules.AgeTestWhat'

local l, lcrew = Lang.GetResource('ui-core'), Lang.GetResource('module-crewcontracts')
local function say(...) print('AGETEST ' .. string.format(...)) end
local function check(ok, what) say('%s %s', ok and 'ok' or 'WRONG', what) end

-- Press a button of the game: the next time that it is drawn, it counts as clicked
local press
local button = ui.button
ui.button = function(label, ...)
	local clicked = button(label, ...)
	if press and label:find(press, 1, true) == 1 then press = nil; return true end
	return clicked
end

-- A local value of the game's scripts, found from a function that uses it
local function hidden(fn, name, seen)
	seen = seen or {}
	if seen[fn] then return end
	seen[fn] = true
	for i = 1, 250 do
		local n, v = debug.getupvalue(fn, i)
		if not n then return end
		if n == name then return v end
		local found = type(v) == 'function' and hidden(v, name, seen)
		if found then return found end
	end
end

local function callback(event, file)
	for _, cb in ipairs(Event.callbacks[event]) do if debug.getinfo(cb.func).source:find(file, 1, true) then return cb.func end end
end

-- Everybody that the game knows, once each: a client of a mission or a candidate is in the tables of a script
local function everybody()
	local out, seen = {}, {}
	local function look(t)
		if type(t) ~= 'table' or seen[t] then return end
		seen[t] = true
		if getmetatable(t) == Character.meta then out[#out + 1] = t end
		for _, v in pairs(t) do look(v) end
	end
	look(Character.persistent)
	for c in Game.player:EachCrewMember() do look(c) end
	look(hidden(callback('onCreateBB', 'CrewContracts.lua'), 'nonPersistentCharactersForCrew'))
	table.sort(out, function(a, b) return a.name .. a.seed < b.name .. b.seed end)
	return out
end

local function list()
	local player = Character.persistent.player
	local all, plausible, sum = everybody(), true, 0
	for _, c in ipairs(all) do
		say('person %s | %s | %.3f | %s', c.name, c.seed, c.birthDate, c:GetAge())
		plausible = plausible and (c == player and c:GetAge() == 25 or c ~= player and c:GetAge() >= 20 and c:GetAge() <= 64) and c:GetCalendarAge() == c:GetAge()
		sum = sum + c:GetAge()
	end
	check(plausible, 'every age is plausible')
	local first
	for c in Game.player:EachCrewMember() do first = first or c end
	check(first == player, 'the player in the crew is the same person')
	say('people %d, crew %d, mean age %.0f, player %s, %d, born %s', #all, Game.player:CrewNumber(), sum / #all, player.name, player:GetAge(), ui.Format.Date(player.birthDate))
end

local function hire()
	local station, text, options = Game.player:GetDockedWith(), nil, 0
	Game.player:SetShipType('deneb')
	local form = setmetatable({ SetMessage = function(_, m) text = m end, AddOption = function() options = options + 1 end }, { __index = function() return function() end end })
	for ref, ad in pairs(SpaceStation.adverts[station]) do
		if ad.title == lcrew.CREW_FOR_HIRE_TITLE then
			ad.onChat(form, ref, 0)
			ad.onChat(form, ref, 1)
			say('advert: %s', text:gsub('\n', ' / '))
			local candidate = hidden(ad.onChat, 'candidate')
			check(text:find('Age: ' .. candidate:GetAge() .. '\n', 1, true), 'the advert shows the age')
			candidate.playerRelationship = 100
			ad.onChat(form, ref, 1)
		end
	end
	check(Game.player:CrewNumber() == 2, 'hired')
end

local function birthdays()
	local YEAR_S = 365.25 * 86400
	local c = Character.New()
	c.birthDate = Game.time - 40 * YEAR_S + 3 * 86400
	check(c:GetAge() == 39, 'three days before the birthday')
	c.birthDate = c.birthDate - 6 * 86400
	check(c:GetAge() == 40, 'three days after it')
	c.timeAsleep = 10 * YEAR_S
	check(c:GetAge() == 30 and c:GetCalendarAge() == 40, 'ten years asleep: 30 and 40')
	check(math.abs(c:GetAwakeTime() - 30 * YEAR_S) < 4 * 86400, 'awake time')
	check(c:Clone():GetAge() == 30 and c:Clone().birthDate == c.birthDate, 'a clone is as old')
	check(Character.New({ seed = 5 }):GetAge() == Character.New({ seed = 5 }):GetAge(), 'the seed decides')
	local youngest, oldest = 99, 0
	for _ = 1, 2000 do local a = Character.New():GetAge(); youngest, oldest = math.min(a, youngest), math.max(a, oldest) end
	say('of 2000 people the youngest is %d and the oldest %d', youngest, oldest)
	check(youngest >= 20 and oldest <= 64, 'the range')
end

local function saveBoth()
	list()
	Game.SaveGame('age-new')
	local people = everybody()
	local kept = {}
	for i, c in ipairs(people) do kept[i], c.birthDate = c.birthDate, nil end
	Game.SaveGame('age-old')
	for i, c in ipairs(people) do c.birthDate = kept[i] end
end

-- Two days pass in hyperspace. The game does 10000 seconds in one, so this takes about 17
local before
local function jump()
	local P = Game.player
	local star = Game.system:GetNearbySystems(20)[1]
	before = { time = Game.time, awake = Character.persistent.player:GetAwakeTime(), born = Character.persistent.player.birthDate }
	-- The birthday comes during the trip
	before.other = Character.New({ birthDate = Game.time - 30 * 365.25 * 86400 - 5 * 86400 })
	while before.other:GetAge() == 30 do before.other.birthDate = before.other.birthDate + 86400 end -- the birthday is tomorrow
	check(before.other:GetAge() == 29, 'before the trip: 29')
	say('jump: %s', P:InitiateHyperjumpTo(star.path, 1, 2 * 86400, {}))
end
Event.Register('onEnterSystem', function(ship)
	if not before or not ship:IsPlayer() then return end
	local me = Character.persistent.player
	local passed = Game.time - before.time
	say('the trip took %.1f days', passed / 86400)
	check(passed > 1.9 * 86400, 'time has passed')
	check(math.abs(me:GetAwakeTime() - before.awake - passed) < 1 and me.birthDate == before.born, 'the awake time grew by as much, and the birth date stayed')
	check(before.other:GetAge() == 30, 'a birthday on the way: 30')
	list()
	say('done')
end)

local steps = {
	new = {
		[5] = hire, [6] = birthdays, [7] = saveBoth,
		[10] = function() Game.SetView('InfoView'); InfoView:SwitchTo('personalInfo') end,
		[40] = function() say('screen personal') end,
		[80] = function() InfoView:SwitchTo('crew') end,
		[110] = function() say('screen crew') end,
		[150] = function() press = l.MORE_INFO end,
		[180] = function() check(not press, 'the button for one crew member'); say('screen member') end,
		[220] = function() say('done') end,
	},
	load = { [5] = list, [6] = function() Game.SaveGame('age-again'); say('done') end },
	jump = { [5] = jump },
}

local frame, menu = 0, 0
ui.registerModule('game', { id = 'age-test', draw = function()
	frame = frame + 1
	local step = (steps[WHAT] or steps.load)[frame]
	if step then step() end
end })
local early
ui.registerModule('mainMenu', { id = 'age-test', draw = function()
	menu = menu + 1
	if menu == 1 and WHAT == 'new' then
		early = Character.New()
		check(early:GetAge() == nil, 'no age without a game')
		NewGameWindow.mode = 'NEW_GAME'
		NewGameWindow:open()
	elseif menu == 10 then
		if WHAT == 'new' then press = l.START_GAME else Game.LoadGame(WHAT) end
	end
end })
LUA

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[age] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function ask_ai - Ask the game who is on board, as the AI copilot does (cs03)
ask_ai() {
  local info
  info="$USER_FOLDER/ai-bridge/bridge.json"
  sed -n 's/.*"token": *"\([^"]*\)".*/X-Pioneer-Token: \1/p' "$info" > "$HOME/token"
  curl -s -m 10 -H "@$HOME/token" -H 'Content-Type: application/json' -d '{"method":"status","params":{"all":true},"timeout":5,"client":"age-test"}' \
    "http://127.0.0.1:$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info")/rpc" > "$HOME/ai.json" || fail "the AI bridge does not answer"
  grep -o '"on_board":[^]]*]' "$HOME/ai.json" || fail "the AI does not see who is on board: $(cut -c1-300 "$HOME/ai.json")"
  [ "$(grep -o '"on_board":[^]]*]' "$HOME/ai.json" | grep -o '"age":[0-9]' | wc -l)" -eq 2 ] || fail "the AI does not see two ages"
}

# Function play - Start the game at the main menu, play one part until it is done, and quit
# Arguments: the name of the part, what the test script does ("new", "jump" or a saved game to load), and how the game starts
play() {
  echo "return '$2'" > "$MODULES/AgeTestWhat.lua"
  LOG="$HOME/$1.txt"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" "${3:--game}" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  local tries=0
  until grep -q 'AGETEST done' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "$1: the game stopped by itself"
    if grep -E "$ERRORS" "$LOG"; then fail "$1: the game reported an error"; fi
    tries=$((tries + 1))
    [ "$tries" -lt 300 ] || fail "$1: nothing came of it in a minute"
    sleep 0.2
  done
  if [ "$1" = new ]; then ask_ai; fi
  kill -TERM "$game"
  status=0
  wait "$game" || status=$?
  echo "$1"
  grep 'AGETEST' "$LOG" | grep -v 'AGETEST person' | sed 's/^.*AGETEST/ /'
  [ "$status" -eq 0 ] || fail "$1: the game ended with exit status $status"
  if grep -E "$ERRORS" "$LOG"; then fail "$1: the game reported an error"; fi
  sed -n 's/^.*AGETEST person //p' "$LOG" > "$HOME/$1.people"
  [ -s "$HOME/$1.people" ] || fail "$1: there are no people, so this tested nothing"
}

# Function same - Two parts must have the same people with the same birth dates
same() { diff "$HOME/$1.people" "$HOME/$2.people" || fail "$1 and $2 differ"; }

cd "$ROOT"
if [ -n "${AGE_SAVE:-}" ]; then
  cp "$AGE_SAVE" "$SAVES/age-given"
  play given age-given
  play again age-again
  same given again
  echo "Everybody in $(basename "$AGE_SAVE") has an age, and keeps it."
  exit 0
fi

play new new
play same age-new
same new same
play old age-old
play again age-again
same old again
play jump jump -sa=0,0,0,0,16

echo "Everybody has an age, also from old saved games, and keeps it."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs30.
#-------------------------------------------------------------------------------------/
