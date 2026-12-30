#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/price-book-game.sh
# Version: 1.0.0
# Changed: 2026-12-29 10:19:20 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs49 -- CustomCodeDoc/change-sets/cs49-price-book.md
#   In a hidden window: the AI's orders 'prices' and 'price_book' at a real station, and the book again after the game was
#   saved and loaded. The web API is a stand-in; the station, its market and the saved game are real.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |invalid object|BOOKTEST FAIL'
mkdir -p "$MODULES"
cat > "$MODULES/PriceBookTest.lua" <<'LUA'
local AIBridge, Event, Game, Timer = require 'AIBridge', require 'Event', require 'Game', require 'Timer'
local ui = require 'pigui'
local WHAT = require 'modules.PriceBookTestWhat'

local function say(...) print('BOOKTEST ' .. string.format(...)) end

-- Stands in for the web API: the orders of an AI, and its answers as text
local queue, answers = {}, {}
AIBridge.Port = function() return 1 end
AIBridge.IsWaiting = function() return true end
AIBridge.Next = function() local q = table.remove(queue, 1); if q then return q.id, q.req, false end end
AIBridge.Reply = function(id, text) answers[id] = text end
local function order(id, show, name) queue[#queue + 1] = { id = id, req = { client = 'test', method = 'station', params = { show = show, name = name } } } end

Event.Register('onGameStart', function()
	Timer:CallAt(Game.time + 1, function()
		queue[1] = { id = 0, req = { client = 'test', method = 'status', params = {} } }
	end)
	Timer:CallAt(Game.time + 2, function()
		local game = answers[0] and answers[0]:match('"game":"([^"]+)"')
		if not game then return say('FAIL no answer: %s', tostring(answers[0])) end
		if WHAT == 'write' then order(1, 'prices', 'water') end
		order(2, 'price_book', 'water')
		for _, q in ipairs(queue) do q.req.game = game end
	end)
	Timer:CallAt(Game.time + 3, function()
		local dock = Game.player:GetDockedWith()
		local a = answers[2] or 'nothing'
		local sell, station = a:match('"sell":([%d.]+)'), a:match('"station":"([^"]+)"')
		say('%s: %s pays %s for water', WHAT, tostring(station), tostring(sell))
		if not a:find('"stations_in_the_book":1[,}]') or not sell or station ~= dock.label or not a:find('"handle":"body:' .. dock.path.bodyIndex .. '"', 1, true) then say('FAIL %s', a) end
		if WHAT == 'write' then
			if answers[1]:match('"sell":([%d.]+)') ~= sell then say('FAIL the market says something else: %s', answers[1]) end
			Game.SaveGame('book')
		end
		say('ready')
	end)
end)

-- A loaded game waits for the player, paused
ui.registerModule('game', { id = 'price-book-test', draw = function()
	if Game.player and Game.GetTimeAcceleration() ~= '1x' then Game.SetTimeAcceleration('1x', true) end
end })
local started
ui.registerModule('mainMenu', { id = 'price-book-test', draw = function()
	if started or WHAT ~= 'read' then return end
	started = true
	Game.LoadGame('book')
end })
LUA

# Function play - Play one part until it is done, and quit
# Arguments: the part, and the option that starts a game
play() {
  local part=$1 start=$2 log status=0
  log="$HOME/$part.txt"
  echo "return '$part'" > "$MODULES/PriceBookTestWhat.lua"
  "$ROOT/build/pioneer" "$start" EnableAIBridge=0 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$log" 2>&1 &
  game=$!
  # The runner's time limit ends this loop when the game never gets there.
  until grep -q 'BOOKTEST ready' "$log"; do
    if grep -E "$ERRORS" "$log" || ! kill -0 "$game" 2>/dev/null; then
      tail -n 30 "$log"
      echo "[price-book-game] Error: $part failed" >&2
      kill -KILL "$game" 2>/dev/null || true
      exit 1
    fi
    sleep 0.2
  done
  kill -TERM "$game"
  wait "$game" || status=$?
  grep BOOKTEST "$log"
  if grep -qE "$ERRORS" "$log" || [ "$status" -ne 0 ]; then
    echo "[price-book-game] Error: $part: an error at the end, or exit status $status" >&2
    exit 1
  fi
}

cd "$ROOT"
play write -sa=0,0,0,0,18
play read -game
echo "The price book is written, saved and loaded."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs49.
#-------------------------------------------------------------------------------------/
