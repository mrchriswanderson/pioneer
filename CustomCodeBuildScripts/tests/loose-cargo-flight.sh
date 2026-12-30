#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/loose-cargo-flight.sh
# Version: 1.0.0
# Changed: 2026-12-29 10:20:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs48 -- CustomCodeDoc/change-sets/cs48-traders-drop-cargo.md
#   In a hidden window, a trader near Adrastea, a small moon of Jupiter, is hit until it drops cargo, and the player's ship
#   picks the container up with the scripts and flight commands of the AI copilot. It fails when the trader says nothing, when the
#   cargo does not come on board, or when the hull is damaged. The hits are events, not shots.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/cargo.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
mkdir -p "$MODULES"
cat > "$MODULES/CargoFlightTest.lua" <<'LUA'
local Commodities, Equipment, Event, Game, Space, Timer = require 'Commodities', require 'Equipment', require 'Event', require 'Game', require 'Space', require 'Timer'
local ui = require 'pigui'
local Collect, Core = require 'modules.AIBridge.Collect', require 'modules.TradeShips.Core'

local function say(...) print('CARGOTEST ' .. string.format(...)) end
local function place(name) for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == name then return b end end end

local function install(set, id, slot)
	local e = Equipment.Get(id):Instance()
	if e.SpecializeForShip then e:SpecializeForShip(set.config) end
	local handle = slot and set:GetSlotHandle(slot)
	if handle and handle.count then e:SetCount(handle.count) end
	if not set:Install(e, handle) then say('FAIL %s does not fit', id) end
end

local p, trader, said
require 'Comms'.ImportantMessage = function(text, from) if trader and trader:exists() and from == trader.label then said = text end end

Event.Register('onGameStart', function()
	local P = Game.player
	P:SetShipType('coronatrix')
	local set = P:GetComponent('EquipSet')
	install(set, 'thruster.default_s1', 'thruster')
	install(set, 'misc.autopilot', 'computer_1')
	install(set, 'misc.cargo_scoop')
	P:UpdateEquipStats()
	P:SetFuelPercent(100)
	Timer:CallAt(Game.time + 1, function()
		Space.PutShipIntoOrbit(P, place('Adrastea'))
		trader = Space.SpawnShipNear('malabar', P, 3, 4)
		trader:GetComponent('CargoManager'):AddCommodity(Commodities.computers, 60)
		-- no_jump: it stays here. The chance is so high that it drops something as soon as the dice pick the goods
		Core.ships[trader] = { status = 'inbound', ship_name = 'malabar', chance = 5, no_jump = true }
	end)
	local function hit()
		if #Space.GetBodies('CargoBody') > 0 or not trader:exists() then return true end
		Core.ships[trader].last_flee = nil
		Event.Queue('onShipHit', trader, P)
	end
	Timer:CallAt(Game.time + 2, function() Timer:CallEvery(0.3, hit) end)
	Timer:CallEvery(1, function()
		local c = Space.GetBodies('CargoBody')[1]
		if not c then return end
		say('%s floats %.1f km away, %d t left in the trader. It said: %s', c.label, P:DistanceTo(c) / 1000, trader:GetComponent('CargoManager'):CountCommodity(Commodities.computers), tostring(said))
		if not said then say('FAIL the trader says nothing') end
		local why = Collect.why()
		if why then say('FAIL %s', why); return true end
		p = {}
		Collect.start(p)
		return true
	end)
end)
Event.Register('onShipScoopCargo', function(ship, success, goods) if p and ship:IsPlayer() then Collect.scooped(p, success, goods) end end)

ui.registerModule('game', { id = 'cargo-flight-test', draw = function()
	if not p then return end
	local state, reason = Collect.update(p)
	if not state then return end
	local P, m = Game.player, p.picked
	say('%s: %s. %d t, %d missed, %d too big, hull %.4f%%', state, reason, m.tons, m.missed, m.too_big, P:GetHullPercent())
	if state ~= 'reached' or m.tons < 1 or P:GetComponent('CargoManager'):CountCommodity(Commodities.computers) ~= m.tons then say('FAIL nothing is on board') end
	if P:GetHullPercent() < 99.99 then say('FAIL the ship is damaged') end
	p = nil
	say('ready')
end })
LUA

cd "$ROOT"
"$ROOT/build/pioneer" -sa=0,0,0,0,16 EnableAIBridge=0 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'CARGOTEST ready' "$LOG"; do
  # An error opens a message and waits for a click.
  if grep -E "$ERRORS|CARGOTEST FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[loose-cargo-flight] Error: no cargo was picked up" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep CARGOTEST "$LOG"
if grep -qE "$ERRORS|CARGOTEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[loose-cargo-flight] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The trader dropped cargo, and the ship picked it up."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs48.
#-------------------------------------------------------------------------------------/
