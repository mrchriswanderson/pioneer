#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/mining.sh
# Version: 1.2.0
# Changed: 2026-12-30 12:20:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs32 -- CustomCodeDoc/change-sets/cs32-ai-mining.md
#   Mines one ton on Adrastea, a small moon of Jupiter, in a hidden window, with the ship of a
#   new game at Mars and a mining cannon. It uses the same scripts and flight commands as the
#   AI copilot. It fails when a planet or an asteroid with a station is not refused, when no
#   piece is caught, when rubbish is, when the hull is damaged, or when the ship does not stop above the ground.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 180 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/mining.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
mkdir -p "$MODULES"
cat > "$MODULES/MiningTest.lua" <<'LUA'
local Equipment, Event, Game, Space, Timer = require 'Equipment', require 'Event', require 'Game', require 'Space', require 'Timer'
local ui = require 'pigui'
local Commodities, Mining = require 'Commodities', require 'modules.AIBridge.Mining'

local function say(...) print('MINETEST ' .. string.format(...)) end
local function place(name) for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == name then return b end end end

local function install(set, id, slot)
	local e = Equipment.Get(id):Instance()
	if e.SpecializeForShip then e:SpecializeForShip(set.config) end
	local handle = slot and set:GetSlotHandle(slot)
	if handle and handle.count then e:SetCount(handle.count) end
	if not set:Install(e, handle) then say('FAIL %s does not fit', id) end
end

-- The first piece is rubbish, which the ship must leave behind, and the next one is ore
local pieces = 0
package.core['Player'].SpawnMiningContainer = function()
	pieces = pieces + 1
	return pieces == 1 and Commodities.rubbish or Commodities.metal_ore
end

local p
Event.Register('onGameStart', function()
	local P = Game.player
	P:SetShipType('coronatrix')
	local set = P:GetComponent('EquipSet')
	install(set, 'thruster.default_s1', 'thruster')
	install(set, 'misc.autopilot', 'computer_1')
	if not Mining.why(place('Adrastea')) then say('FAIL a ship without a cannon may mine') end
	install(set, 'laser.miningcannon_5mw', 'laser_front_s2')
	install(set, 'misc.cargo_scoop')
	P:UpdateEquipStats()
	P:SetFuelPercent(100)
	Timer:CallAt(Game.time + 1, function()
		for _, name in ipairs { 'Earth', 'Phobos' } do if not Mining.why(place(name)) then say('FAIL %s is not refused', name) end end
		local why = Mining.why(place('Adrastea'))
		if why then return say('FAIL %s', why) end
		Space.PutShipIntoOrbit(P, place('Adrastea'))
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		p = { target = place('Adrastea'), tons = 1 }
		Mining.start(p)
	end)
end)
Event.Register('onAICompleted', function(ship, err) if p and ship:IsPlayer() then p.done = err or 'NONE' end end)
Event.Register('onShipScoopCargo', function(ship, success, goods, tons) if p and ship:IsPlayer() then Mining.scooped(p, success, goods, tons) end end)

ui.registerModule('game', { id = 'mining-test', draw = function()
	if not p then return end
	local state, reason = Mining.update(p)
	if not state then return end
	local P, m = Game.player, p.mined
	say('%s: %s. %d shots, %d t, %d missed, %d rubbish left, %d t cleaned', state, reason, m.shots, m.tons, m.missed, m.rubbish_left, m.cleaned_t)
	if m.rubbish_left + m.cleaned_t < 1 or m.goods[Commodities.rubbish:GetName()] then say('FAIL rubbish is caught') end
	if state ~= 'reached' or m.tons < 1 or P:GetComponent('CargoManager'):GetFreeSpace() ~= 16 - m.tons then say('FAIL nothing is mined') end
	p = nil
	Mining.hover()
	Timer:CallAt(Game.time + 12, function()
		local speed, high = P:GetVelocityRelTo(P.frameBody):length(), P:GetAltitudeRelTo(P.frameBody)
		say('hull %.4f%%, %d m above the ground, %.1f m/s', P:GetHullPercent(), high, speed)
		-- a catch can take a few grams off the hull of a ship without shields
		if P:GetHullPercent() < 99.99 or high < 100 or speed > 5 then say('FAIL the ship is not well') end
		say('ready')
	end)
end })
LUA

cd "$ROOT"
"$ROOT/build/pioneer" -sa=0,0,0,0,16 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'MINETEST ready' "$LOG"; do
  # An error opens a message and waits for a click.
  if grep -E "$ERRORS|MINETEST FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[mining] Error: nothing was mined" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep MINETEST "$LOG"
if grep -qE "$ERRORS|MINETEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[mining] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The ship mined a ton of ore, and stopped above the ground."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs32.
# 2026-12-30 - 1.1.0: Rocks have different weights (cs52).
# 2026-12-30 - 1.2.0: Rubbish turns into dust, and is not left lying (B-254).
#-------------------------------------------------------------------------------------/
