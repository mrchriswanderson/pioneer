#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/closed-exit.sh
# Version: 1.1.0
# Changed: 2027-01-01 03:15:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md, "A closed exit"
#   A station closes an exit while a ship takes off there. When that ship is destroyed on its way out, the exit must open again (B-409).
#   Also after loading: a saved game whose exits are all closed for good lets the ships out, and a ship that still takes off keeps its exit.
#   And a ship that appears in a bay that another one has left stands on its pad (B-410).
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
GAME="${EXIT_GAME:-$ROOT/build/pioneer}"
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

cat > "$USER_FOLDER/data/modules/ExitTest.lua" <<'LUA'
local Event, Game, Space, Timer, ui = require 'Event', require 'Game', require 'Space', require 'Timer', require 'pigui'
local WHAT = require 'modules.ExitTestWhat'
local function say(...) print('EXITTEST ' .. string.format(...)) end

local home
local function near()
	local all = {}
	for _, s in ipairs(Space.GetBodies('Ship')) do if s ~= Game.player and s:DistanceTo(home) < 8000 then all[#all + 1] = s end end
	return all
end
-- The two ships of this test are of a kind each, and all other ships there are gone. GetShipType gives the name that the player sees
local function ship(kind)
	for _, s in ipairs(near()) do if s:GetShipType():lower() == kind then return s end end
end

-- Wait until something is true. After 'limit' seconds of the game it is a fault
local function after(what, limit, test, go)
	local start = Game.time
	Timer:CallEvery(0.1, function()
		if test() then say('%s, after %.1f s', what, Game.time - start); go() return true end
		if Game.time - start > limit then say('FAIL not within %d s: %s', limit, what); say('done') return true end
	end)
end
local function leaves(s, name, go)
	after(name .. ' takes off', 10, function() return s:GetFlightState() == 'UNDOCKING' or s:Undock() end, function()
		after(name .. ' is out', 300, function() return s:GetFlightState() == 'FLYING' end, go or function() say('done') end)
	end)
end
-- The second ship must wait while the first one takes off
local function waits(first, second)
	local ok = first:GetFlightState() == 'UNDOCKING' and not second:Undock() and second:GetFlightState() == 'DOCKED'
	say('%sthe second ship waits while the first one takes off', ok and '' or 'FAIL ')
end

local function play()
	for _, s in ipairs(near()) do s:Explode() end
	Timer:CallAt(Game.time + 1, function()
		local first, second = Space.SpawnShipDocked('varada', home), Space.SpawnShipDocked('coronatrix', home)
		if not first or not second then say('FAIL no bay'); say('done') return end
		local place = first:DistanceTo(home)
		Game.SaveGame('exit-quiet')
		if not first:Undock() then say('FAIL the first ship does not start'); say('done') return end
		Timer:CallAt(Game.time + 2, function()
			waits(first, second)
			Game.SaveGame('exit-busy')
			first:Explode()
			leaves(second, 'after the loss of the first ship, the second one', function()
				-- each of them appears in the bay that the one before has left (B-410)
				local n = 0
				local function again()
					n = n + 1
					local s = Space.SpawnShipDocked('varada', home)
					if not s then say('FAIL no bay'); say('done') return end
					local off = math.abs(s:DistanceTo(home) - place)
					say('%sship %d in a used bay stands %.1f m nearer or farther than the first one', off < 2 and '' or 'FAIL ', n, off)
					leaves(s, 'it', n < 3 and function() s:Explode(); again() end or nil)
				end
				again()
			end)
		end)
	end)
end
local function loaded()
	local first, second = ship('varada'), ship('coronatrix')
	if not first or not second then say('FAIL a ship is missing'); say('done') return end
	if WHAT == 'closed' then leaves(second, 'with exits that were closed for good, the ship') return end
	waits(first, second)
	after('the first ship is out', 300, function() return first:GetFlightState() == 'FLYING' end, function() leaves(second, 'then the second one') end)
end

Event.Register('onGameStart', function()
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do
		local more = home and s:GetPhysicalRadius() - home:GetPhysicalRadius()
		-- several are equally large: always the same one, also after loading
		if not s:IsGroundStation() and (not home or more > 1 or more > -1 and s.label < home.label) then home = s end
	end
	if WHAT == 'play' then play() else loaded() end
	Game.SetTimeAcceleration('10x')
end)
local started
ui.registerModule('mainMenu', { id = 'exit-test', draw = function()
	if started or WHAT == 'play' then return end
	started = true
	Game.LoadGame('exit-' .. WHAT)
end })
LUA

# All exits closed, as the saved games have them in which a ship was lost in its takeoff
cat > "$HOME/close.py" <<'PY'
import json, sys
with open(sys.argv[1]) as f:
    game = json.load(f)
closed = 0
for body in game["space"]["bodies"]:
    for port in body.get("space_station", {}).get("ports", []):
        port["in_use"] = True
        closed += 1
print(f"  {closed} exits are closed in the saved game")
with open(sys.argv[2], "w") as f:
    json.dump(game, f)
sys.exit(closed == 0)
PY

cd "$ROOT"
game= LOG="$HOME/exit.txt"
trap '[ -z "$game" ] || kill -KILL "$game" 2>/dev/null || true' EXIT # it must not run on, however this test ends

# Function fail - Show the end of the game's log and the reason
fail() {
  tail -n 30 "$LOG"
  echo "[closed-exit] Error: $*" >&2
  exit 1
}

# Function play - Run the game with one task until it is done. Arguments: the task, and the game's options
play() {
  local what=$1 status=0; shift
  echo "return '$what'" > "$USER_FOLDER/data/modules/ExitTestWhat.lua"
  LOG="$HOME/exit-$what.txt"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  until grep -q 'EXITTEST done' "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; sleep 0.2; done
  kill -TERM "$game"
  wait "$game" || status=$?
  game=
  grep 'EXITTEST' "$LOG" | sed 's/^.*EXITTEST/ /'
  [ "$status" -eq 0 ] || fail "the game ended with exit status $status"
  if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error|EXITTEST FAIL' "$LOG"; then fail "something is wrong"; fi
}

for what in ${EXIT_PARTS:-play busy closed}; do
  if [ "$what" = closed ]; then
    "$ROOT/build/savegamedump" exit-quiet exit-quiet.json > "$LOG" 2>&1 || fail "the saved game cannot be read"
    python3 -I "$HOME/close.py" "$USER_FOLDER/savefiles/exit-quiet.json" "$USER_FOLDER/savefiles/exit-closed" || fail "the saved game has no exits"
  fi
  case $what in play) play play -sa=0,0,0,0,16 ;; *) play "$what" -g ;; esac
done
echo "An exit of a station opens again when the ship that took off there is lost, and a ship in a used bay stands on its pad."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs53 (B-409).
# 2027-01-01 - 1.1.0: The place of a ship in a used bay (B-410).
#-------------------------------------------------------------------------------------/
