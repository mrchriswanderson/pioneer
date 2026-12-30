#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ore-orders-game.sh
# Version: 1.0.0
# Changed: 2026-12-29 10:23:17 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs50 -- CustomCodeDoc/change-sets/cs50-ore-orders.md
#   In a hidden window: an order for ore at a real station, read and accepted, saved, loaded, and completed in parts.
#   The web API and the advert's window are stand-ins; the station, the hold, the money and the saved game are real.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |invalid object|ORETEST FAIL'
mkdir -p "$MODULES"
cat > "$MODULES/OreOrdersTest.lua" <<'LUA'
local AIBridge, Commodities, Event, Game, SpaceStation, Timer = require 'AIBridge', require 'Commodities', require 'Event', require 'Game', require 'SpaceStation', require 'Timer'
local PlayerState = require 'PlayerState'
local Orders = require 'modules.OreOrders.OreOrders'
local ui = require 'pigui'
local WHAT = require 'modules.OreOrdersTestWhat'

local function say(...) print('ORETEST ' .. string.format(...)) end

-- Stands in for the web API: the orders of an AI, and its answers as text
local queue, answers, game = {}, {}, nil
AIBridge.Port = function() return 1 end
AIBridge.IsWaiting = function() return true end
AIBridge.Next = function() local q = table.remove(queue, 1); if q then return q.id, q.req, false end end
AIBridge.Reply = function(id, text) answers[id] = text end
local function order(id, method, params) queue[#queue + 1] = { id = id, req = { client = 'test', method = method, params = params, game = game } } end
local function hold() return Game.player:GetComponent('CargoManager') end
local ORES = { Commodities.metal_ore, Commodities.carbon_ore }
local function fill(tons) for _, ore in ipairs(ORES) do hold():AddCommodity(ore, tons) end end

-- Stands in for the window of the advert
local said
local form = setmetatable({ SetMessage = function(_, text) said = text end }, { __index = function() return function() end end })

local function answered(id, ...)
	for _, want in ipairs { ... } do
		if not (answers[id] or ''):find(want, 1, true) then say('FAIL no %s in answer %d: %s', want, id, tostring(answers[id])) end
	end
end

local function write()
	local dock = Game.player:GetDockedWith()
	for _, ore in ipairs(ORES) do dock:SetCommodityStock(ore, 0) end
	-- the dice may have put one there already
	local ref, why = Orders.offer(dock)
	for r, ad in pairs(SpaceStation.adverts[dock]) do if ad.icon == 'haul' and ad.title:find '^ORE WANTED' then ref = r end end
	if not ref then return say('FAIL no order: %s', tostring(why)) end
	local ad = SpaceStation.adverts[dock][ref]
	say('write: %s, %s', ad.title, ad.description)
	order(1, 'station', { show = 'board', ad = 'ad:' .. ref })
	Timer:CallAt(Game.time + 1, function()
		answered(1, 'We need', 'for each ton')
		if not answers[1]:find 'nearest asteroid' or not answers[1]:find 'in parts' then say('FAIL the answers are missing: %s', answers[1]) end
		fill(3)
		local before = PlayerState.GetMoney()
		ad.onChat(form, ref, 3)
		dock:RemoveAdvert(ref)
		say('write: "%s", paid %.2f', said, PlayerState.GetMoney() - before)
		if PlayerState.GetMoney() - before < 3 * 21 then say('FAIL nothing was paid') end
		order(2, 'station', { show = 'missions' })
	end)
	Timer:CallAt(Game.time + 2, function()
		answered(2, 'Ore order', 'Still to deliver')
		Game.SaveGame('orders')
		say('ready')
	end)
end

local function read()
	order(3, 'station', { show = 'missions' })
	Timer:CallAt(Game.time + 1, function()
		answered(3, 'Ore order', 'Still to deliver')
		local mission = require 'Character'.persistent.player.missions[1]
		local before, n, left = PlayerState.GetMoney(), 0, mission.left + 1
		-- a small load every half second, until the order is complete
		Timer:CallEvery(0.5, function()
			if mission.left >= left then say('FAIL nothing was taken'); return true end
			if mission.left < 1 then
				say('read: %d deliveries, paid %.2f', n, PlayerState.GetMoney() - before)
				if #require 'Character'.persistent.player.missions ~= 0 then say('FAIL the mission is still there') end
				say('ready')
				return true
			end
			n, left = n + 1, mission.left
			hold():AddCommodity(Commodities[mission.goods], math.min(5, left))
			Event.Queue('onPlayerDocked', Game.player, Game.player:GetDockedWith())
		end)
	end)
end

Event.Register('onGameStart', function()
	Timer:CallAt(Game.time + 1, function()
		queue[1] = { id = 0, req = { client = 'test', method = 'status', params = {} } }
	end)
	Timer:CallAt(Game.time + 2, function()
		game = answers[0] and answers[0]:match('"game":"([^"]+)"')
		if not game then return say('FAIL no answer: %s', tostring(answers[0])) end
		if WHAT == 'write' then write() else read() end
	end)
end)

-- A loaded game waits for the player, paused
ui.registerModule('game', { id = 'ore-orders-test', draw = function()
	if Game.player and Game.GetTimeAcceleration() ~= '1x' then Game.SetTimeAcceleration('1x', true) end
end })
local started
ui.registerModule('mainMenu', { id = 'ore-orders-test', draw = function()
	if started or WHAT ~= 'read' then return end
	started = true
	Game.LoadGame('orders')
end })
LUA

# Function play - Play one part until it is done, and quit
# Arguments: the part, and the option that starts a game
play() {
  local part=$1 start=$2 log status=0
  log="$HOME/$part.txt"
  echo "return '$part'" > "$MODULES/OreOrdersTestWhat.lua"
  "$ROOT/build/pioneer" "$start" EnableAIBridge=0 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$log" 2>&1 &
  game=$!
  # The runner's time limit ends this loop when the game never gets there.
  until grep -q 'ORETEST ready' "$log"; do
    if grep -E "$ERRORS" "$log" || ! kill -0 "$game" 2>/dev/null; then
      tail -n 30 "$log"
      echo "[ore-orders-game] Error: $part failed" >&2
      kill -KILL "$game" 2>/dev/null || true
      exit 1
    fi
    sleep 0.2
  done
  kill -TERM "$game"
  wait "$game" || status=$?
  grep ORETEST "$log"
  if grep -qE "$ERRORS" "$log" || [ "$status" -ne 0 ]; then
    echo "[ore-orders-game] Error: $part: an error at the end, or exit status $status" >&2
    exit 1
  fi
}

cd "$ROOT"
play write -sa=0,0,0,0,18
play read -game
echo "An order was accepted, saved, loaded and completed."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs50.
#-------------------------------------------------------------------------------------/
