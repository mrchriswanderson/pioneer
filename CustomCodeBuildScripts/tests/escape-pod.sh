#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/escape-pod.sh
# Version: 1.1.0
# Changed: 2026-12-31 12:25:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs29 -- CustomCodeDoc/change-sets/cs29-escape-pod.md
#   Loses the player's ship in several ways, in a hidden window, and checks what comes after:
#     fight     a pirate shoots the ship down near Mars, with cargo, crew and missions on board
#     load      the game that was saved in the pod goes on to the station
#     old       a saved game without anything of the pod gets one too
#     empty     a system without a station: the rescue ship jumps to another one
#     crash     the ship falls on Mars at great speed
#     copilot   the game is paused in the pod, and the AI copilot goes on: only when it may fly, and then to the station at once
#     practice  combat practice has no pod: the player's ship is destroyed as always
#   "escape-pod.sh fight" plays only that part ("load" and "old" need the saves of "fight").
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 300 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
LOG="$HOME/game.txt"
GAME="${POD_GAME:-$ROOT/build/pioneer}"
mkdir -p "$MODULES"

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

cat > "$MODULES/EscapePodTest.lua" <<'LUA'
local Character = require 'Character'
local Commodities = require 'Commodities'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Mission = require 'Mission'
local PlayerState = require 'PlayerState'
local Space = require 'Space'
local Timer = require 'Timer'
local Practice = require 'modules.AIBridge.Practice'
local EscapePod = require 'modules.EscapePod.EscapePod'
local LogBook = require 'modules.LogBook.LogBook'
local ui = require 'pigui'
local WHAT = require 'modules.EscapePodTestWhat'

local function say(...) print('PODTEST ' .. string.format(...)) end

-- The missions of a script, which only its functions know
local function missionsOf(name)
	for _, cb in ipairs(Event.callbacks.onPlayerShipLost) do
		if debug.getinfo(cb.func).source:find(name, 1, true) then
			for i = 1, 20 do
				local n, v = debug.getupvalue(cb.func, i)
				if n == 'missions' then return v end
				if n == 'S' then return v.missions end
			end
		end
	end
	error('no missions of ' .. name)
end

local function count(t) local n = 0; for _ in pairs(t) do n = n + 1 end return n end

local function addMissions()
	local function add(script, m)
		m.type, m.client, m.title = m.type_name or script, Character.New(), script .. (m.pickup and ' pickup' or '')
		m.location, m.due, m.reward = Game.system.path, Game.time + 1e7, 100
		table.insert(missionsOf(script .. '.lua'), Mission.New(m))
	end
	add('CargoRun', { pickup = false })
	add('CargoRun', { pickup = true })
	add('Taxi', { group = {} })
	add('Scoop', { debris = { {} } })
	add('SearchRescue', { type_name = 'searchrescue', cargo_pass = { Character.New() }, cargo_comm = {} })
end

local function pirate(P)
	P:SetHullPercent(0)
	local e = Space.SpawnShipNear('coronatrix', P, 1, 1)
	e:SetLabel('PIRATE')
	Practice.install(e, Practice.PLAYER)
	e:AIKill(P)
	return e
end

local enemy, saved, last, lost, told

local function report(P)
	say('%s: ship %s, hull %d, docked %s, cargo %d, crew %d, money %d, state %s, pod %s, drive fuel %s, autopilot %s, radar %s',
		WHAT, P.shipId, P:GetHullPercent(), P:GetDockedWith() and P:GetDockedWith().label or 'no', P.usedCargo or 0, P:CrewNumber(),
		PlayerState.GetMoney(), P:GetFlightState(), tostring(EscapePod.active()),
		P:GetInstalledHyperdrive() and P:GetInstalledHyperdrive().storedFuel or 'none', P.autopilot_cap or 0, P.radar_cap or 0)
	say('invulnerable at the station: %s', tostring(P:GetInvulnerable()))
	local left = {}
	for _, m in ipairs(Character.persistent.player.missions) do left[#left + 1] = m.title end
	say('missions left: %s', table.concat(left, ', '))
	for _, e in ipairs(LogBook.read({ show = 'events', limit = 8 }, function() return {} end).entries) do say('log book: %s', e.what) end
	if enemy and enemy:exists() then say('the pirate does: %s', tostring(enemy:GetCurrentAICommand())) end
	say('done')
end

local function watch()
	local P = Game.player
	if not P or Game.InHyperspace() then return end
	local now = P.shipId .. ' ' .. P:GetFlightState()
	if now ~= last then last = now; say('%.0f s: %s', Game.time - (lost or Game.time), now) end
	if P.shipId ~= 'escape_pod' then return end
	-- The pod bounces off at this speed. The test holds it near the ground, where no ship can come close
	if WHAT == 'crash' then
		local up = P:GetAltitudeRelTo(P.frameBody)
		P:SetVelocity(P:GetPositionRelTo(P.frameBody):normalized() * (up > 28000 and -20000 or -20))
		if Game.time - (told or 0) > 9 then told = Game.time; say('the pod is %.0f m up', up) end
	end
	local rescuer = EscapePod.rescuer()
	if rescuer and rescuer:exists() and Game.time - (told or 0) > 9 then told = Game.time; say('%.0f s: the rescue ship is %.0f m away', Game.time - (lost or Game.time), P:DistanceTo(rescuer)) end
	if not saved and WHAT == 'fight' then
		saved = true
		Game.SaveGame('in-the-pod')
		say('saved in the pod')
	end
end

Event.Register('onGameStart', function()
	local P = Game.player
	say('start %s, pod %s, property %s', WHAT, tostring(EscapePod.active()), tostring(P.escape_pod))
	Timer:CallEvery(1, watch)
	Timer:CallAt(Game.time + 2, function()
		if WHAT == 'fight' then
			PlayerState.SetMoney(5000)
			P:SetShipType('deneb')
			P:Enroll(Character.New())
			P:GetComponent('CargoManager'):AddCommodity(Commodities.hydrogen, 3)
			P:setprop('escape_pod', 0)
			Game.SaveGame('old')
			P:setprop('escape_pod', 1)
			addMissions()
			say('before: crew %d, cargo %d, missions %d', P:CrewNumber(), P.usedCargo, count(Character.persistent.player.missions))
			enemy = pirate(P)
		elseif WHAT == 'old' or WHAT == 'practice' or WHAT == 'copilot' then enemy = pirate(P)
		elseif WHAT == 'crash' then P:SetVelocity(P:GetPositionRelTo(P.frameBody):normalized() * -300000)
		elseif WHAT == 'empty' then
			local star = Game.system:GetNearbySystems(20, function(s) return #s:GetStationPaths() == 0 end)[1]
			say('to a system without a station: %s', star.name)
			say('jump: %s', P:InitiateHyperjumpTo(star.path, 1, 1000, {}))
		end
	end)
end)

Event.Register('onEnterSystem', function(P)
	if not P:IsPlayer() then return end
	say('in %s with %d stations', Game.system.name, #Game.system:GetStationPaths())
	if WHAT == 'empty' and P.shipId ~= 'escape_pod' then Timer:CallAt(Game.time + 2, function() enemy = pirate(P) end) end
end)
Event.Register('onPlayerShipLost', function(P, by)
	lost = Game.time
	say('the ship is lost, by %s', by and by:GetLabel() or '?')
	Timer:CallAt(Game.time + 3, function()
		Game.SetTimeAcceleration(WHAT == 'copilot' and 'paused' or '10x', true)
		if WHAT == 'copilot' then say('paused in the pod') end
	end)
end)
Event.Register('onShipDestroyed', function(ship) if ship:IsPlayer() then say('the player is dead'); say('done') end end)
Event.Register('onPlayerDocked', function(P)
	if not lost and WHAT ~= 'load' then return end
	Timer:CallAt(Game.time + 2, function() report(P) end)
end)

-- A loaded game waits for the player, paused
ui.registerModule('game', { id = 'pod-test-go', draw = function()
	if Game.paused and WHAT ~= 'copilot' then Game.SetTimeAcceleration(WHAT == 'load' and '10x' or '1x', true) end
end })

-- The player's button 'Let the AI fly', pressed by a note for the Log Book
if WHAT == 'copilot' then
	local write = LogBook.write
	LogBook.write = function(text)
		if text ~= 'allow' then return write(text) end
		for _, cb in ipairs(Event.callbacks.onGameStart) do
			for i = 1, 60 do
				local n, v = debug.getupvalue(cb.func, i)
				if n == 'S' and type(v) == 'table' and v.allowed ~= nil then v.allowed = true return { step = 'allow' } end
			end
		end
		error('no button found')
	end
end

-- The main menu, for the parts that do not start with a new game
local started
ui.registerModule('mainMenu', { id = 'pod-test', draw = function()
	if started then return end
	started = true
	if WHAT == 'load' then Game.LoadGame('in-the-pod')
	elseif WHAT == 'old' then Game.LoadGame('old')
	elseif WHAT == 'practice' then
		for i = 1, 10 do if debug.getupvalue(Practice.carried, i) == 'wanted' then debug.setupvalue(Practice.carried, i, {}) end end
	end
end })
LUA

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[escape-pod] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function ask - Send one request as the AI, and expect this in the answer. Arguments: the method, its arguments in JSON, the text
ask() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port token
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info"); token=$(sed -n 's/.*"token": *"\([^"]*\)".*/\1/p' "$info")
  ANSWER=$(curl -s -m 60 -H 'Content-Type: application/json' -H "X-Pioneer-Token: $token" -H 'User-Agent:' \
    -d "{\"client\":\"test\",\"method\":\"$1\",\"params\":$2${GAME_ID:+,\"game\":\"$GAME_ID\",\"seen\":$SEEN}}" "http://127.0.0.1:$port/rpc") || fail "$1: no answer"
  GAME_ID=$(sed -n 's/.*"game":"\([^"]*\)".*/\1/p' <<< "$ANSWER")
  grep -Eq "$3" <<< "$ANSWER" || fail "$1 $2: not '$3' in ${ANSWER:0:1500}"
  echo "  $1 $2: $(grep -Eo "$3" <<< "$ANSWER" | head -n 1)"
}

# Function copilot_goes_on - The AI copilot in the pod, while the game is paused
copilot_goes_on() {
  local tries=0
  GAME_ID='' SEEN=0
  until grep -q 'PODTEST paused in the pod' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "copilot: the game stopped by itself"
    tries=$((tries + 1)); [ "$tries" -lt 300 ] || fail "copilot: the ship was not lost in 60 seconds"
    sleep 0.2
  done
  sleep 1
  ask status '{}' '"escape_pod":\{[^}]*the player has the controls[^}]*\}'
  ask status '{}' '"time_acceleration":"paused"'
  ask distress '{"action":"to_station"}' "the player has the controls. Ask them to press 'Go to the station now'"
  ask log '{"note":"allow"}' '"step":"allow"'
  ask status '{}' "\"escape_pod\":\{[^}]*'to_station' ends the pause[^}]*\}"
  ask distress '{"action":"call"}' 'you are in the escape pod'
  ask distress '{"action":"to_station"}' '"pause_ended":true'
  # the AI has all that came until now, so the wait ends with what comes next
  SEEN=$(python3 -I -c 'import json, sys; a = json.load(sys.stdin); print(max([0] + [m["id"] for k in ("events", "player_messages") for m in a[k]]))' <<< "$ANSWER")
  ask wait '{"max_s":30}' '"ended_because":"you are at a station with a new ship"'
  if grep -q '"escape_pod"' <<< "$ANSWER"; then fail "copilot: still in the pod at the station"; fi
  ask distress '{"action":"to_station"}' 'nobody is in the escape pod'
}

# Function play - Play one part until it is done, and quit
# Arguments: the part, and the option that starts a game, if any
play() {
  local part=$1; shift
  local seconds=0
  echo "return '$part'" > "$MODULES/EscapePodTestWhat.lua"
  LOG="$HOME/$part.txt"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  if [ "$part" = copilot ]; then copilot_goes_on; fi
  until grep -q 'PODTEST done' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "$part: the game stopped by itself"
    seconds=$((seconds + 1))
    [ "$seconds" -lt 450 ] || fail "$part: nothing came of it in 90 seconds"
    sleep 0.2
  done
  kill -TERM "$game"
  status=0
  wait "$game" || status=$?
  grep 'PODTEST' "$LOG" | sed 's/^.*PODTEST/ /'
  [ "$status" -eq 0 ] || fail "$part: the game ended with exit status $status"
  if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "$part: the game reported an error"; fi
}

# Function expect - The part's log must have this line
expect() { grep -Eq "PODTEST $1" "$LOG" || fail "missing: $1"; }

# Function saved_at_station - What is true after every rescue
saved_at_station() {
  expect "$1: ship lunarshuttle, hull 100, docked [^,]+, cargo 0, crew 1, .*state DOCKED, pod false, drive fuel [1-9].*autopilot 1, radar 1"
  expect 'invulnerable at the station: false'
  expect 'log book: Picked up by '
  if grep -q 'the player is dead' "$LOG"; then fail "$1: the player died"; fi
}

cd "$ROOT"
PARTS=("$@")
[ ${#PARTS[@]} -gt 0 ] || PARTS=(fight load old empty crash copilot practice)
for part in "${PARTS[@]}"; do
  echo "$part"
  case "$part" in
    fight)
      play fight -sa=0,0,0,0,16
      expect 'before: crew 2, cargo 3, missions 5'
      saved_at_station fight
      expect 'fight: .*money 49[0-9][0-9]' # the station takes its usual landing fee
      expect 'missions left: CargoRun pickup$'
      expect 'log book: Lost the ship: .* by PIRATE' ;;
    load)
      play load -game
      expect 'start load, pod true'
      saved_at_station load ;;
    old)
      play old -game
      expect 'start old, pod false, property 1'
      saved_at_station old ;;
    empty)
      play empty -sa=0,0,0,0,16
      expect 'in .* with 0 stations'
      saved_at_station empty ;;
    crash)
      play crash -sa=0,0,0,0,16
      expect 'log book: Picked up by a rescue crew'
      saved_at_station crash ;;
    copilot)
      play copilot -sa=0,0,0,0,16
      saved_at_station copilot ;;
    practice)
      play practice -game
      expect 'start practice, pod false, property 0'
      expect 'the player is dead' ;;
    *) echo "[escape-pod] Error: there is no part '$part'" >&2; exit 2 ;;
  esac
done

echo "A lost ship ends in the escape pod and at a station, and a lost practice fight ends as before."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs29.
# 2026-12-31 - 1.1.0: The part 'copilot': the AI copilot goes on after a lost ship (B-377).
#-------------------------------------------------------------------------------------/
