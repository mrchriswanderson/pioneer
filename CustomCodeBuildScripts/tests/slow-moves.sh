#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/slow-moves.sh
# Version: 1.1.0
# Changed: 2027-01-01 07:12:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs79 -- CustomCodeDoc/change-sets/cs79-slow-moves.md
#   A heavy ship flies out of the largest kind of station in orbit without the autopilot, in a hidden window: it holds still, pushes against a
#   wall and must stop before it, turns beside it, in several bays, turns to the exit, and goes out from point to point. Then the same orders over the game's
#   local web server, as the AI copilot sends them, and wrong ones, which must change nothing. Then above the ground, at a port.
#   A game that is saved in the middle of a move must load. The hull must stay at 100% all the time.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 600 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/moves.txt"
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

cat > "$USER_FOLDER/data/modules/MovesTest.lua" <<'LUA'
local Event, Game, Space = require 'Event', require 'Game', require 'Space'
local ui = require 'pigui'
local WHAT = require 'modules.MovesTestWhat'
-- The game's objects do not work inside a coroutine. So the test hands each call out, and it is done between two steps of the test
local function on(f) return coroutine.yield(f) end
local function outside(get)
	return setmetatable({}, { __index = function(me, name)
		local v = on(function() return get()[name] end)
		if type(v) ~= 'function' then return v end
		return function(self, ...)
			local args = table.pack(...)
			return on(function() if self == me then return v(get(), table.unpack(args, 1, args.n)) end return v(self, table.unpack(args, 1, args.n)) end)
		end
	end })
end
local function resume(test)
	local result = table.pack(coroutine.resume(test))
	while result[1] and type(result[2]) == 'function' do result = table.pack(coroutine.resume(test, result[2]())) end
	return result[1], result[2]
end
local realGame, realMoves = Game, require 'SlowMoves'
local Moves = outside(function() return realMoves end)
Game = outside(function() return realGame end)
local P = outside(function() return realGame.player end)

local function say(...) print('MOVESTEST ' .. string.format(...)) end
local function check(ok, ...) say('%s', (ok and 'PASS ' or 'FAIL ') .. string.format(...)) end
local function wait(s) local t = Game.time + s; while Game.time < t do coroutine.yield() end end
local function apart(a, b) return ((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2) ^ 0.5 end

-- Runs one move to its end. Returns the state, the reason, the seconds and the highest speed
local function run(o)
	local ok, why = Moves.start(o)
	if not ok then return 'refused', why, 0, 0 end
	local from, top = Game.time, 0
	while true do
		coroutine.yield()
		local state, reason = Moves.update()
		local _, _, _, speed = P:GetMovePlace()
		top = math.max(top, speed or 0)
		if state ~= 'going' then return state, reason, Game.time - from, top end
	end
end

local function leave(station)
	P:CancelAI()
	if not P:SetDockedWith(station) then say('FAIL no free bay') return false end
	wait(1)
	P:Undock()
	while P:GetFlightState() ~= 'FLYING' do coroutine.yield() end
	return true
end

-- The player's button 'Let the AI fly'
local function letTheAIFly()
	for _, cb in ipairs(Event.callbacks.onGameStart) do
		if debug.getinfo(cb.func).source:find('AIBridge', 1, true) then
			for i = 1, 60 do
				local n, v = debug.getupvalue(cb.func, i)
				if not n then break end
				if n == 'S' then v.allowed = true; return true end
			end
		end
	end
end

local function inTheStation()
	local home, port, name, radius, portName = on(function()
		local home, port
		for _, s in ipairs(Space.GetBodies('SpaceStation')) do
			if s:IsGroundStation() then port = port or s
			elseif not home or s:GetPhysicalRadius() > home:GetPhysicalRadius() then home = s end
		end
		return home, port, home and home.label, home and home:GetPhysicalRadius(), port and port.label
	end)
	if not home or not port then say('FAIL a station is missing') return end
	P:SetShipType('coronatrix')
	P:setprop('mass_cap', P.mass_cap + 60) -- a full hold: the weakest nozzles have the most to do
	P:UpdateEquipStats()
	if not leave(home) then return end
	say('in %s, radius %.0f m, %d t', name, radius, P.staticMass)

	-- Each bay has other walls, and in some of them a turn touched one (B-413)
	local free, stopped = 0, 0
	for bay = 1, 3 do
		run { action = 'still' }
		local way, metres
		for name, w in pairs(Moves.look().open_ways) do
			if w.metres > 6 and w.metres < 1000 and (not metres or w.metres < metres) then way, metres = name, w.metres end
		end
		if not way then say('FAIL no wall to try in bay %d', bay) return end
		run { action = 'push', way = way, metres = 1500, speed = 20 }
		for _, turn in ipairs { 'left', 'up', 'right', 'down' } do
			local state, why = run { action = 'turn', way = turn, degrees = 90 }
			if state == 'done' then free = free + 1 else stopped = stopped + 1 end
			check(state == 'done' or why:find('nose or the tail'), 'bay %d, %s beside the wall: %s, %s', bay, turn, state, why)
		end
		-- another ship takes this bay, so the next takeoff is from another one
		on(function() require('Space').SpawnShipDocked('coronatrix', home) end)
		if not leave(home) then return end
	end
	say('  %d turns to the end, %d ended before a wall', free, stopped)

	local hull = P:GetHullPercent()
	local state, why, s, top = run { action = 'still' }
	check(state == 'done', 'it stops beside a station that turns: %s, %s, %.0f s', state, why, s)
	local a = Moves.look()
	check(a.point and a.exit and a.ship_size_m.length > 5 and a.measured_from == name, 'it knows its size and place')
	say('  %.0f x %.0f x %.0f m, exit in %d m, %d degrees from the nose, free %s m', a.ship_size_m.width, a.ship_size_m.height, a.ship_size_m.length, a.exit.distance_m, a.exit.degrees_from_the_nose, tostring(a.exit.straight_way_free_m))
	wait(15)
	local b = Moves.look()
	check(apart(a.point, b.point) < 1 and apart(a.nose, b.nose) < 0.05, 'it stays there for 15 s: %.2f m, nose %.3f', apart(a.point, b.point), apart(a.nose, b.nose))

	-- against the nearest wall that is far enough away to get fast
	local way, free
	for name, w in pairs(b.open_ways) do
		say('  %s: %g m, %s', name, w.metres, w.then_comes or '-')
		if w.metres > 6 and w.metres < 1000 and (not free or w.metres < free) then way, free = name, w.metres end
	end
	if way then
		state, why, s, top = run { action = 'push', way = way, metres = 1500, speed = 20 }
		local left = Moves.look().open_ways[way].metres
		check(state == 'stopped' and why:find('in the way') and left > 1 and left < 4, 'it stops by itself before the wall: %s, %s. %g m left, %.1f m/s at most', state, why, left, top)
		for _, turn in ipairs { 'left', 'up' } do
			state, why, s = run { action = 'turn', way = turn, degrees = 90 }
			check(state == 'done' or state == 'stopped' and why:find('nose or the tail'), 'it turns %s beside the wall: %s, %s, %.0f s', turn, state, why, s)
		end
		local back = ({ left = 'right', right = 'left', up = 'down', down = 'up', forward = 'back', back = 'forward' })[way]
		run { action = 'push', way = back, metres = 5 }
	else
		say('FAIL no wall to try')
	end
	check(P:GetHullPercent() > hull - 0.05, 'the hull is at %.2f%% after the walls', P:GetHullPercent())

	-- out: back to the point after the bay, which has a free way, then through the exit
	local from = Moves.look()
	state, why = run { action = 'go', points = { a.point }, speed = 10 }
	check(state == 'done', 'back to the first point: %s, %s, %.1f m away', state, why, apart(Moves.look().point, a.point))
	-- the ship finds the way out by itself. The first point of it, then the turn to the exit, and out
	local c = Moves.look()
	check(type(c.way_out) == 'table' and c.way_out.through_walls == 0, 'it finds a way out around the walls')
	if type(c.way_out) ~= 'table' then return end
	local way = {}
	for i = 1, #c.way_out.points - 1 do way[i] = c.way_out.points[i] end
	if #way > 0 then
		state, why = run { action = 'go', points = way, speed = 10 }
		check(state == 'done', 'to where the straight way is free, %d points: %s, %s', #way, state, why)
	end
	state, why, s = run { action = 'turn', way = 'exit' }
	c = Moves.look()
	check(state == 'done' and c.exit.degrees_from_the_nose <= 2, 'it turns to the exit: %s, %s, %d degrees off, %.0f s', state, why, c.exit.degrees_from_the_nose, s)
	local e = c.exit.point
	local half = { x = (c.point.x + e.x) / 2, y = (c.point.y + e.y) / 2, z = (c.point.z + e.z) / 2, speed = 3 }
	if c.exit.distance_m > 200 then local f = 40 / c.exit.distance_m; half = { x = c.point.x + (e.x - c.point.x) * f, y = c.point.y + (e.y - c.point.y) * f, z = c.point.z + (e.z - c.point.z) * f, speed = 3 } end
	state, why, s, top = run { action = 'go', points = { half, e }, speed = 20 }
	check(Moves.look().exit.note, 'it knows that it is outside')
	check(state == 'done', 'out through two points: %s, %s, %.0f s, %.1f m/s at most', state, why, s, top)
	check(top <= 20.5, 'never faster than 20 m/s')
	check(P:GetHullPercent() > hull - 0.05, 'outside, the hull is at %.2f%%', P:GetHullPercent())

	-- as the AI
	if not on(letTheAIFly) then say('FAIL the state of the AI is not found') end
	say('ready for the AI')
	local before = Moves.look().point
	while not Moves.running() do coroutine.yield() end
	while Moves.running() do coroutine.yield() end
	say('  the AI moved the ship %.0f m', apart(before, Moves.look().point))
	while not Moves.running() do coroutine.yield() end
	Game.SaveGame('moving')
	say('saved')
	while Moves.running() do coroutine.yield() end

	-- above the ground
	if not leave(port) then return end
	hull = P:GetHullPercent()
	state, why = run { action = 'push', way = 'up', metres = 60, speed = 10 }
	check(state == 'done', 'up from the pad of %s, right after takeoff: %s, %s', portName, state, why)
	state, why = run { action = 'still' }
	check(state == 'done', 'it holds still there: %s, %s', state, why)
	local g = Moves.look()
	say('  down %g m, %s', g.open_ways.down.metres, g.open_ways.down.then_comes or '-')
	state, why, s, top = run { action = 'push', way = 'down', metres = 1000, speed = 20 }
	g = Moves.look()
	check(state == 'stopped' and g.open_ways.down.metres > 1, 'down, it stops above the ground: %s, %s, %g m left', state, why, g.open_ways.down.metres)
	check(P:GetHullPercent() > hull - 0.05, 'the hull is at %.2f%% at the end', P:GetHullPercent())
end

local function loaded()
	-- the move that was saved goes on, and ends
	local t = Game.time
	while P:GetCurrentAICommand() and Game.time < t + 60 do coroutine.yield() end
	check(not P:GetCurrentAICommand(), 'the saved move ends after loading, %.0f s', Game.time - t)
	local state, why = run { action = 'still' }
	check(state == 'done', 'the ship can move after loading: %s, %s', state, why)
end

local test
Event.Register('onGameStart', function()
	test = coroutine.create(function() if WHAT == 'load' then loaded() else inTheStation() end; say('done') end)
end)
ui.registerModule('game', { id = 'moves-test', draw = function()
	if not test or coroutine.status(test) == 'dead' then return end
	if realGame.paused then realGame.SetTimeAcceleration('1x') end
	local ok, problem = resume(test)
	if not ok then say('FAIL %s', tostring(problem)); say('done') end
end })
local started
ui.registerModule('mainMenu', { id = 'moves-test', draw = function()
	if started or WHAT ~= 'load' then return end
	started = true
	realGame.LoadGame('moving')
end })
Event.Register('onPlayerShipLost', function() say('FAIL the ship is lost'); say('done') end)
LUA

game=
trap '[ -z "$game" ] || kill -KILL "$game" 2>/dev/null || true' EXIT # it must not run on, however this test ends

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  grep 'MOVESTEST' "$LOG" | sed 's/^.*MOVESTEST/ /'
  grep -v 'Created shader\|model\|Collision\|Fractal\|MOVESTEST' "$LOG" | tail -n 25
  echo "[slow-moves] Error: $*" >&2
  exit 1
}

# Function play - Start the game with one task. Arguments: the task, and the game's options
play() {
  local what=$1; shift
  echo "return '$what'" > "$USER_FOLDER/data/modules/MovesTestWhat.lua"
  LOG="$HOME/moves-$what.txt"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "${MOVES_GAME:-$ROOT/build/pioneer}" "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
}

# Function until_log - Wait for a line of the test. The runner's time limit ends it
until_log() { until grep -q "MOVESTEST $1" "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; ! grep -q 'MOVESTEST done' "$LOG" || [ "$1" = "done" ] || fail "it ended before '$1'"; sleep 0.2; done; }

# Function finish - Wait for the end, and look for errors
finish() {
  local status=0
  until_log done
  kill -TERM "$game"
  wait "$game" || status=$?
  game=
  [ "$status" -eq 0 ] || fail "the game ended with exit status $status"
  if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error|MOVESTEST FAIL' "$LOG"; then fail "something is wrong"; fi
  grep 'MOVESTEST' "$LOG" | sed 's/^.*MOVESTEST/ /'
}

# Function ask - Send one request as the AI. Arguments: the method, and its arguments in JSON
ask() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info")
  sed -n 's/.*"token": *"\([^"]*\)".*/X-Pioneer-Token: \1/p' "$info" > "$HOME/token"
  curl -s -m 70 -H 'Content-Type: application/json' -H "@$HOME/token" -H 'User-Agent:' \
    -d "{\"client\":\"test\",\"method\":\"$1\",\"params\":$2,\"timeout\":60${GAME_ID:+,\"game\":\"$GAME_ID\"}${SEEN:+,\"seen\":$SEEN}}" "http://127.0.0.1:$port/rpc" > "$HOME/answer"
}

# Function check - The last answer must be true for a line of Python. Arguments: what it is, the line
check() {
  python3 -I -c '
import json, sys
a = json.load(open(sys.argv[1])); r = a.get("result") or {}; text = json.dumps(a)
if not eval(sys.argv[3]): print(text[:2500]); sys.exit("FAIL  " + sys.argv[2])
print("PASS  " + sys.argv[2])' "$HOME/answer" "$1" "$2" || fail "$1"
}

cd "$ROOT"
GAME_ID= SEEN=
play fly -sa=0,0,0,0,16
until_log 'ready for the AI'
ask move '{"action":"look"}'
GAME_ID=$(sed -n 's/.*"game":"\([^"]*\)".*/\1/p' "$HOME/answer")
SEEN=$(python3 -I -c 'import json,sys; print(max([e["id"] for e in json.load(open(sys.argv[1]))["events"]] + [0]))' "$HOME/answer")
check "the AI looks" 'a["ok"] and len(r["open_ways"]) == 6 and r["ship_size_m"]["length"] > 5 and r["exit"]["point"]'
for wrong in '{"action":"push","way":"sideways","metres":5}' '{"action":"push","way":"up"}' '{"action":"push","way":"up","metres":5,"speed":50}' '{"action":"go","points":[]}' '{"action":"go","points":[{"x":0,"y":0}]}' '{"action":"turn","way":"left"}' '{"action":"dance"}' '{}'; do
  ask move "$wrong"
  check "refused: $wrong" 'not a["ok"] and "Nothing was done" in text'
done
ask move '{"action":"push","way":"back","metres":20,"speed":5}'
check "the AI pushes" 'a["ok"] and "started" in r'
ask wait '{"max_s":40}'
check "the AI hears that it has ended" 'a["ok"] and "holds still" in text'
sleep 1
ask move '{"action":"push","way":"back","metres":60,"speed":2}'
check "the AI pushes again, for the saved game" 'a["ok"]'
until_log saved
ask fly '{"action":"stop"}'
check "the AI stops it" 'a["ok"]'
finish
play load -g
finish
echo "The ship moves slowly without the autopilot, stops before a wall, and leaves a station undamaged."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs79.
# 2027-01-01 - 1.1.0: Turns beside a wall in three bays, not only in the one that the ship gets (B-413).
#-------------------------------------------------------------------------------------/
