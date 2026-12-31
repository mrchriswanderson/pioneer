#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/real-rocks.sh
# Version: 1.1.0
# Changed: 2026-12-30 06:40:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md
#   Fills a hold on Adrastea, a small moon of Jupiter, in a hidden window, with the scripts of the AI
#   copilot. It fails when a rock's size does not fit its tons, when a rock is faster than the cannon's
#   energy allows, when no shot gives several rocks, when the tons in the hold are not those that were
#   caught, or when the hull suffers.
#   ROCKS_CANNON=17 takes the big cannon and a bigger ship. ROCKS_TONS changes how much it mines.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 420 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/real-rocks.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |REALTEST FAIL'
mkdir -p "$MODULES"
cat > "$MODULES/RealRocksSetup.lua" <<LUA
return { cannon = ${ROCKS_CANNON:-5}, tons = ${ROCKS_TONS:-12}, clean = ${ROCKS_CLEAN:-true} }
LUA
cat > "$MODULES/RealRocksTest.lua" <<'LUA'
local Equipment, Event, Game, Space, Timer = require 'Equipment', require 'Event', require 'Game', require 'Space', require 'Timer'
local ui, Mining, SETUP = require 'pigui', require 'modules.AIBridge.Mining', require 'modules.RealRocksSetup'

local function say(...) print('REALTEST ' .. string.format(...)) end
local function place(name) for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == name then return b end end end
local function install(set, id, slot)
	local e = Equipment.Get(id):Instance()
	if e.SpecializeForShip then e:SpecializeForShip(set.config) end
	local handle = slot and set:GetSlotHandle(slot)
	if handle and handle.count then e:SetCount(handle.count) end
	if not set:Install(e, handle) then say('FAIL %s does not fit', id) end
end

local DENSITY = { metal_ore = 5.0, metal_alloys = 7.8, precious_metals = 2.8, carbon_ore = 1.8, rubbish = 2.7 }
local seen, count, tons, heaviest, most, began, p = {}, 0, 0, 0, 0, nil, nil

local function look()
	local new = 0
	for _, c in ipairs(Space.GetBodiesNear(Game.player, 10e3, 'CargoBody')) do
		if not seen[c] then
			seen[c], new = true, new + 1
			local kind, t, size = c:GetCargoType().name, c:GetTons(), c:GetDiameter()
			local v = c:GetVelocityRelTo(p.target):length()
			local energy = 500 * t * v * v
			if not c:IsRock() then say('FAIL a box') end
			if math.abs(math.pi / 6 * size ^ 3 * DENSITY[kind] - t) > 0.01 * t then say('FAIL %d t of %s are %.2f m', t, kind, size) end
			if energy > 0.12 * SETUP.cannon * 1.5e6 then say('FAIL %d t at %.1f m/s', t, v) end
			count, tons, heaviest = count + 1, tons + t, math.max(heaviest, t)
			say('rock: %d t %s, %.2f m, %.1f m/s', t, kind, size, v)
		end
	end
	most = math.max(most, new)
end

Event.Register('onGameStart', function()
	local P = Game.player
	P:SetShipType(SETUP.cannon == 5 and 'coronatrix' or 'venturestar')
	local set = P:GetComponent('EquipSet')
	for _, slot in pairs(set:GetAllSlotsOfType('thruster')) do install(set, Equipment.Get('thruster.default_s1') and 'thruster.default_s' .. slot.size, slot.id) end
	for _, slot in pairs(set:GetAllSlotsOfType('computer')) do
		if not P['autopilot_cap'] or P['autopilot_cap'] == 0 then install(set, 'misc.autopilot', slot.id); P:UpdateEquipStats() end
	end
	local gun = SETUP.cannon == 5 and 'laser.miningcannon_5mw' or 'laser.miningcannon_17mw'
	local fits
	for _, slot in pairs(set:GetAllSlotsOfType('weapon', true)) do
		if not fits and slot.hardpoint and slot.size >= Equipment.Get(gun).slot.size then fits = slot.id end
	end
	install(set, gun, fits)
	install(set, 'misc.cargo_scoop')
	P:UpdateEquipStats()
	P:SetFuelPercent(100)
	Timer:CallAt(Game.time + 1, function()
		local moon = place('Adrastea')
		local why = Mining.why(moon)
		if why then return say('FAIL %s', why) end
		Space.PutShipIntoOrbit(P, moon)
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		p = { target = moon, tons = SETUP.tons, clean = SETUP.clean }
		Mining.start(p)
	end)
end)
Event.Register('onAICompleted', function(ship, err) if p and ship:IsPlayer() then p.done = err or 'NONE' end end)
Event.Register('onShipScoopCargo', function(ship, success, goods, t) if p and ship:IsPlayer() then say('%s %d t of %s', success and 'caught' or 'refused', t, goods.name); Mining.scooped(p, success, goods, t) end end)
Event.Register('onPlayerCatchTooFast', function(piece, speed) say('too fast: %s at %.1f m/s', piece.label, speed) end)

local steps, step, last, cleaning = 0, nil, nil, 0
ui.registerModule('game', { id = 'real-rocks-test', draw = function()
	if not p then return end
	if p.mined.shots > 0 then began = began or Game.time; look() end
	if p.piece and p.piece:exists() and Game.time > (steps or 0) then
		steps = Game.time + 5
		say('%.0f s: %.0f m to %d t of %s, %.1f m/s, %s', Game.time - began, Game.player:DistanceTo(p.piece), p.piece:GetTons(), p.piece.label, p.piece:GetVelocityRelTo(Game.player):length(), tostring(Game.player:GetCurrentAICommand()))
	end
	if p.step ~= step then step = p.step; say('%.0f s: %s', Game.time - (began or Game.time), tostring(step)) end
	if p.step == 'cleaning' then cleaning = cleaning + Game.time - (last or Game.time) end
	last = Game.time
	local state, reason = Mining.update(p)
	if not state then return end
	local P, m = Game.player, p.mined
	local held, worth = 16, 0
	local free = P:GetComponent('CargoManager'):GetUsedSpace()
	for name, n in pairs(m.goods) do say('goods: %s %d t', name, n) end
	say('%s: %s. %d shots, %d t, %d missed, %d broken, %d left behind', state, reason, m.shots, m.tons, m.missed, m.broken, m.rubbish_left + m.other_goods_left)
	say('%d rocks of %.1f t, the heaviest %d t, up to %d at once. %.0f s since the first shot. Fuel %.1f%%, hull %.3f%%', count, tons / count, heaviest, most, Game.time - began, P.fuel, P:GetHullPercent())
	say('cleaned %d t in %.0f s, %d finds', m.cleaned_t, cleaning, m.found or 0)
	if not SETUP.clean and cleaning > 0 then say('FAIL it cleaned') end
	if state ~= 'reached' or m.tons ~= free then say('FAIL %d t in the hold', free) end
	if most < 2 then say('FAIL never more than one rock') end
	if P:GetHullPercent() < 99 then say('FAIL the hull') end
	p = nil
	Mining.hover()
	say('ready')
end })
LUA

cd "$ROOT"
"$ROOT/build/pioneer" -sa=0,0,0,0,16 HiddenWindow=1 ScrWidth=800 ScrHeight=600 DetailPlanets=0 DetailCities=0 DisableSound=1 EnableAIBridge=0 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'REALTEST ready' "$LOG"; do
  if grep -E "$ERRORS" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[real-rocks] Error: the mining did not work" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep REALTEST "$LOG"
if grep -qE "$ERRORS" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[real-rocks] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The rocks have the size and the speed that fit their weight, and the ship caught them."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs52.
# 2026-12-30 - 1.1.0: The time for the rubbish, and ROCKS_CLEAN=false (B-254).
#-------------------------------------------------------------------------------------/
