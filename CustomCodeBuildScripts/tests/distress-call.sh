#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/distress-call.sh
# Version: 1.0.0
# Changed: 2026-12-29 12:30:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs33 -- CustomCodeDoc/change-sets/cs33-distress-call.md
#   Lets the player's ship run dry, in a hidden window, and checks the help:
#     station   near Mars: the station answers, the ship comes, the tank is half full, the price is paid
#     load      the game that was saved while help was on its way goes on
#     poor      a player with $10 pays $10
#     pump      hydrogen in the hold: no call
#     pirate    a pirate hears the call and asks for cargo
#     empty     a system without a station: a trader comes and fills the hyperdrive too
#     lost      the ship is shot down while help is on its way: the call ends, and the pod cannot call
#     practice  combat practice has no distress call
#   Near a planet the game limits fast time, so the test moves the answers and the arrival forward.
#   Its games run without the web API for the copilot: that has only 10 ports for all open games, and other tests need them.
#   Without a part, it plays four chains of parts at the same time, each in a home folder of its own.
#   "distress-call.sh station" plays only that part ("load" needs the save of "station").
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 300 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

if [ $# -eq 0 ]; then
  pids=()
  chains=("station load" "poor lost" "pirate empty" "pump practice")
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

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
LOG="$HOME/game.txt"
GAME="${CALL_GAME:-$ROOT/build/pioneer}"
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

cat > "$MODULES/DistressCallTest.lua" <<'LUA'
local Commodities = require 'Commodities'
local Event = require 'Event'
local Game = require 'Game'
local PlayerState = require 'PlayerState'
local Space = require 'Space'
local Timer = require 'Timer'
local DistressCall = require 'modules.DistressCall.DistressCall'
local LogBook = require 'modules.LogBook.LogBook'
local Practice = require 'modules.AIBridge.Practice'
local TollTakers = require 'modules.TollTakers.TollTakers'
local ui = require 'pigui'
local WHAT = require 'modules.DistressCallTestWhat'

local function say(...) print('CALLTEST ' .. string.format(...)) end

-- The state of the script, which only its functions know
local function state()
	for i = 1, 20 do
		local n, v = debug.getupvalue(DistressCall.helper, i)
		if n == 'S' then return v end
	end
	error('the script has no S')
end

-- Answers and the arrival come after some seconds, not after hours
local function hurry()
	local s = state()
	if not s then return end
	for _, o in ipairs(s.offers) do o.at = math.min(o.at, Game.time + 3) end
	if s.due then s.due = math.min(s.due, Game.time + 8) end
end

local ended, accepted, saved, seen, before, asked
local rate = '1x'

local function report()
	if ended then return end
	ended = true
	local P, drive = Game.player, Game.player:GetInstalledHyperdrive()
	say('%s: fuel %.0f, paid %.0f, money %.0f, drive %s, call open %s', WHAT, P.fuel, before - PlayerState.GetMoney(), PlayerState.GetMoney(),
		drive and (drive.storedFuel >= drive:GetMaxFuel() - 0.01 and 'full' or 'not full') or 'none', tostring(state() ~= nil))
	for _, e in ipairs(LogBook.read({ show = 'events', limit = 5 }, function() return {} end).entries) do say('log book: %s', e.what) end
	say('done')
end

-- The copilot's script sets its own listener when it loads, so this one comes at the start of a game
local function listen()
	local news = DistressCall.news
	DistressCall.news = function(text, wake)
		news(text, wake)
		say('news: %s', text)
		if text:find('The main tank is at', 1, true) then rate = '1x'; Timer:CallAt(Game.time + 2, report) end
	end
end

local function watch()
	if ended or not Game.player or Game.InHyperspace() then return end
	local P, d = Game.player, DistressCall.status()
	if not asked and WHAT ~= 'load' and d and d.can_call then
		asked = true
		before = PlayerState.GetMoney()
		say('can call: %s, danger %s', d.because, d.danger_that_pirates_hear_it)
		DistressCall.call()
		hurry()
		if WHAT == 'pirate' then state().pirateAt = Game.time + 5 else state().pirateAt = nil end
	elseif WHAT == 'pirate' and TollTakers.demand() then
		local t = TollTakers.demand()
		say('the pirate wants %d t of %s', t.tons, t.id)
		say('done'); ended = true
	elseif d and d.answers and d.answers[1] and not accepted and WHAT ~= 'pirate' then
		accepted = true
		say('answer from a %s', d.answers[1].kind)
		say('question: %s', DistressCall.describe(1))
		local offer = DistressCall.offer(1)
		DistressCall.accept(1)
		say('the time is as promised: %s', tostring(math.abs(state().due - Game.time - offer.seconds) < 1))
		hurry()
		say('money after yes: %.0f', PlayerState.GetMoney())
	elseif accepted and not saved and WHAT == 'lost' then
		saved = true
		rate = '1x'
		say('before the loss: call open %s, chosen %s', tostring(state() ~= nil), tostring(state().chosen ~= nil))
		P:SetHullPercent(0)
		local e = Space.SpawnShipNear('coronatrix', P, 1, 1)
		Practice.install(e, Practice.PLAYER)
		e:AIKill(P)
	elseif accepted and not saved and WHAT == 'station' then
		saved = true
		Game.SaveGame('help-comes')
		say('saved')
	end
	local ship = DistressCall.helper()
	if ship and ship:exists() and not seen then seen = true; say('the helper is %.0f m away', P:DistanceTo(ship)) end
	if ship then rate = '10x' end
end

Event.Register('onGameStart', function()
	local P = Game.player
	before = PlayerState.GetMoney()
	listen()
	Timer:CallEvery(1, watch)
	if WHAT == 'load' then return say('start load, %s', state() and state().chosen and 'help is on its way' or 'no call') end
	Timer:CallAt(Game.time + 2, function()
		if WHAT == 'practice' then
			P:SetFuelPercent(2)
			Timer:CallAt(Game.time + 3, function() say('practice: %s', DistressCall.status() and 'can call' or 'no call'); say('done'); ended = true end)
			return
		end
		PlayerState.SetMoney(WHAT == 'poor' and 10 or 5000)
		if WHAT == 'empty' then
			local star = Game.system:GetNearbySystems(20, function(s) return #s:GetStationPaths() == 0 end)[1]
			P:SetShipType('coronatrix') -- the ship at the start has no hyperdrive
			Practice.install(P, Practice.PLAYER)
			P:GetInstalledHyperdrive():SetFuel(P, 0)
			say('jump to %s: %s', star.name, P:InitiateHyperjumpTo(star.path, 1, 1000, {}))
			return
		end
		if WHAT == 'pump' then P:GetComponent('CargoManager'):AddCommodity(Commodities.hydrogen, 2) end
		if WHAT == 'pirate' then P:GetComponent('CargoManager'):AddCommodity(Commodities.computers, 4) end
		P:SetFuelPercent(2)
		if WHAT == 'pump' then
			Timer:CallAt(Game.time + 3, function()
				local ok, why = pcall(DistressCall.call)
				say('pump: called %s, %s', tostring(ok), why)
				say('done'); ended = true
			end)
		end
	end)
end)

Event.Register('onEnterSystem', function(P)
	if not P:IsPlayer() or WHAT ~= 'empty' then return end
	say('in %s with %d stations', Game.system.name, #Game.system:GetStationPaths())
end)
Event.Register('onPlayerShipLost', function(P)
	Timer:CallAt(Game.time + 3, function()
		local ok = pcall(DistressCall.call)
		say('in the pod: ship %s, call open %s, can call %s, called %s', P.shipId, tostring(state() ~= nil), tostring(DistressCall.status() ~= nil), tostring(ok))
	end)
end)
Event.Register('onPlayerDocked', function(P)
	if WHAT ~= 'lost' or not saved then return end
	Timer:CallAt(Game.time + 3, function()
		say('at the station: ship %s, call open %s, money %.0f', P.shipId, tostring(state() ~= nil), PlayerState.GetMoney())
		say('done'); ended = true
	end)
end)
Event.Register('onShipDestroyed', function(ship) if ship:IsPlayer() then say('the player is dead'); say('done') end end)

-- A loaded game waits for the player, paused. The last kilometers of the helper go at 10x
ui.registerModule('game', { id = 'call-test-go', draw = function()
	if Game.player and not ended and not Game.InHyperspace() and Game.GetTimeAcceleration() ~= rate then Game.SetTimeAcceleration(rate, true) end
end })

-- The main menu, for the parts that do not start with a new game
local started
ui.registerModule('mainMenu', { id = 'call-test', draw = function()
	if started then return end
	started = true
	if WHAT == 'load' then Game.LoadGame('help-comes')
	elseif WHAT == 'practice' then
		for i = 1, 10 do if debug.getupvalue(Practice.carried, i) == 'wanted' then debug.setupvalue(Practice.carried, i, {}) end end
	end
end })
LUA

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[distress-call] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function play - Play one part until it is done, and quit
# Arguments: the part, and the option that starts a game, if any
play() {
  local part=$1; shift
  local seconds=0
  echo "return '$part'" > "$MODULES/DistressCallTestWhat.lua"
  LOG="$HOME/$part.txt"
  DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" "$@" EnableAIBridge=0 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  until grep -q 'CALLTEST done' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "$part: the game stopped by itself"
    seconds=$((seconds + 1))
    [ "$seconds" -lt 350 ] || fail "$part: nothing came of it in 70 seconds"
    sleep 0.2
  done
  kill -TERM "$game"
  status=0
  wait "$game" || status=$?
  grep 'CALLTEST' "$LOG" | sed 's/^.*CALLTEST/ /'
  [ "$status" -eq 0 ] || fail "$part: the game ended with exit status $status"
  if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "$part: the game reported an error"; fi
}

# Function expect - The part's log must have this line
expect() { grep -Eq "CALLTEST $1" "$LOG" || fail "missing: $1"; }

# Function helped - What is true after every help
helped() {
  expect "$1: fuel 50, paid $2, .*call open false"
  expect 'the time is as promised: true'
  expect 'the helper is [0-9]+ m away'
  expect "money after yes: $3\$"
  expect 'log book: .* brought [0-9.]+ t of fuel'
}

cd "$ROOT"
for part in "$@"; do
  echo "$part"
  case "$part" in
    station)
      play station -sa=0,0,0,0,16
      expect 'answer from a (station|trader)'
      expect 'saved'
      helped station '[1-9][0-9]+' 5000 ;;
    load)
      play load -game
      expect 'start load, help is on its way'
      expect 'load: fuel 50, paid [1-9]' ;;
    poor)
      play poor -sa=0,0,0,0,16
      helped poor 10 10 ;;
    pump)
      play pump -sa=0,0,0,0,16
      expect 'pump: called false, there are 2 t of hydrogen' ;;
    pirate)
      play pirate -sa=0,0,0,0,16
      expect 'news: a pirate has heard the distress call'
      expect 'the pirate wants 2 t of computers' ;;
    empty)
      play empty -sa=0,0,0,0,16
      expect 'in .* with 0 stations'
      expect 'can call: no star with a station'
      expect 'answer from a trader'
      expect 'empty: fuel [0-9]+, paid [1-9].*drive full, call open false' ;;
    lost)
      play lost -sa=0,0,0,0,16
      expect 'before the loss: call open true, chosen true'
      expect 'in the pod: ship escape_pod, call open false, can call false, called false'
      expect 'at the station: ship lunarshuttle, call open false, money 49[0-9][0-9]' ;;
    practice)
      play practice -game
      expect 'practice: no call' ;;
    *) echo "[distress-call] Error: there is no part '$part'" >&2; exit 2 ;;
  esac
done

echo "A ship without fuel gets help, and pays for it."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs33.
#-------------------------------------------------------------------------------------/
