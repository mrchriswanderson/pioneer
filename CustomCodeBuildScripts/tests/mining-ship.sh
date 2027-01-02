#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/mining-ship.sh
# Version: 1.0.0
# Changed: 2027-01-01 01:35:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs77 -- CustomCodeDoc/change-sets/cs77-mining-ship.md
#   The mining ship Heterodon in a hidden window: its name, price, hold and seats, the 17 MW mining
#   cannon, which fits only on its mount, and 10 tons of ore from Adrastea, a small moon of Jupiter.
#   It fails when the hull is damaged, or when the ship does not stop above the ground.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 300 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/mining-ship.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
mkdir -p "$MODULES"
cat > "$MODULES/MiningShipTest.lua" <<'LUA'
local Equipment, Event, Game, Space, Timer = require 'Equipment', require 'Event', require 'Game', require 'Space', require 'Timer'
local ui = require 'pigui'
local Lang, ShipDef, Mining = require 'Lang', require 'ShipDef', require 'modules.AIBridge.Mining'

local function say(...) print('HETERODON ' .. string.format(...)) end
local function place(name) for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == name then return b end end end

local function install(set, id, slot)
	local e = Equipment.Get(id):Instance()
	if e.SpecializeForShip then e:SpecializeForShip(set.config) end
	local handle = slot and set:GetSlotHandle(slot)
	if handle and handle.count then e:SetCount(handle.count) end
	if not set:Install(e, handle) then say('FAIL %s does not fit', id) end
end

local p
Event.Register('onGameStart', function()
	local P = Game.player
	local def = ShipDef.heterodon
	if def.basePrice <= 0 or def.cargo ~= 60 or def.maxCrew ~= 2 then say('FAIL price %s, hold %s, seats %s', def.basePrice, def.cargo, def.maxCrew) end
	if Lang.GetResource('ships')[def.i18n_key] ~= 'Heterodon' then say('FAIL it has no name') end
	P:SetShipType('heterodon')
	local set = P:GetComponent('EquipSet')
	if set:CanInstallInSlot(set:GetSlotHandle('weapon_s1'), Equipment.Get('laser.miningcannon_17mw')) then say('FAIL the large cannon fits into the small gun slot') end
	install(set, 'thruster.default_s2', 'thruster')
	install(set, 'misc.autopilot', 'computer')
	install(set, 'laser.miningcannon_17mw', 'weapon_mining')
	install(set, 'misc.cargo_scoop')
	P:UpdateEquipStats()
	P:SetFuelPercent(100)
	Timer:CallAt(Game.time + 1, function()
		local why = Mining.why(place('Adrastea'))
		if why then return say('FAIL %s', why) end
		Space.PutShipIntoOrbit(P, place('Adrastea'))
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		p = { target = place('Adrastea'), tons = 10 }
		Mining.start(p)
	end)
end)
Event.Register('onAICompleted', function(ship, err) if p and ship:IsPlayer() then p.done = err or 'NONE' end end)
Event.Register('onShipScoopCargo', function(ship, success, goods, tons) if p and ship:IsPlayer() then Mining.scooped(p, success, goods, tons) end end)

ui.registerModule('game', { id = 'mining-ship-test', draw = function()
	if not p then return end
	local state, reason = Mining.update(p)
	if not state then return end
	local P, m = Game.player, p.mined
	say('%s: %s. %d shots, %d t, %d missed, %d rubbish left, %d t cleaned', state, reason, m.shots, m.tons, m.missed, m.rubbish_left, m.cleaned_t)
	if state ~= 'reached' or m.tons < 10 or P:GetComponent('CargoManager'):GetFreeSpace() > 50 then say('FAIL nothing is mined') end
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
until grep -q 'HETERODON ready' "$LOG"; do
  # An error opens a message and waits for a click.
  if grep -E "$ERRORS|HETERODON FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[mining-ship] Error: nothing was mined" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep HETERODON "$LOG"
if grep -qE "$ERRORS|HETERODON FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[mining-ship] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The Heterodon mined 10 tons of ore, and stopped above the ground."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs77, after mining.sh.
#-------------------------------------------------------------------------------------/
