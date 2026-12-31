#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/rock-names.sh
# Version: 1.0.1
# Changed: 2026-12-30 05:10:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs59 -- CustomCodeDoc/change-sets/cs59-rock-names.md
#   Mines on Adrastea, a small moon of Jupiter, in a hidden window, and keeps nothing, so that a cloud of
#   rocks grows. It fails when more than 5 nearest and 5 valuable rocks show their names, when a target has
#   none, or when a moon loses its name.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 300 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/rock-names.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |REALTEST FAIL'
mkdir -p "$MODULES"
cat > "$MODULES/RockNamesTest.lua" <<'LUA'
local Commodities, Equipment, Event, Game, Space, Timer = require 'Commodities', require 'Equipment', require 'Event', require 'Game', require 'Space', require 'Timer'
local ui, Mining, Rocks = require 'pigui', require 'modules.AIBridge.Mining', require 'Rocks'

local function say(...) print('REALTEST ' .. string.format(...)) end
local function place(name) for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == name then return b end end end
local function install(set, id, slot)
	local e = Equipment.Get(id):Instance()
	if e.SpecializeForShip then e:SpecializeForShip(set.config) end
	local handle = slot and set:GetSlotHandle(slot)
	if handle and handle.count then e:SetCount(handle.count) end
	if not set:Install(e, handle) then say('FAIL %s does not fit', id) end
end


-- every eighth rock is precious metals, the others are ore and rubbish
local n, p = 0, nil
package.core['Player'].SpawnMiningContainer = function()
	n = n + 1
	return Commodities[n % 8 == 0 and 'precious_metals' or n % 3 == 0 and 'rubbish' or 'metal_ore']
end

Event.Register('onGameStart', function()
	local P = Game.player
	P:SetShipType('coronatrix')
	local set = P:GetComponent('EquipSet')
	for _, slot in pairs(set:GetAllSlotsOfType('thruster')) do install(set, Equipment.Get('thruster.default_s1') and 'thruster.default_s' .. slot.size, slot.id) end
	for _, slot in pairs(set:GetAllSlotsOfType('computer')) do
		if not P['autopilot_cap'] or P['autopilot_cap'] == 0 then install(set, 'misc.autopilot', slot.id); P:UpdateEquipStats() end
	end
	local gun = 'laser.miningcannon_5mw'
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
		p = { target = moon, tons = 12, keep = { metal_alloys = true }, clean = false } -- there are none, so all stays
		Mining.start(p)
	end)
end)
Event.Register('onAICompleted', function(ship, err) if p and ship:IsPlayer() then p.done = err or 'NONE' end end)
Event.Register('onShipScoopCargo', function(ship, success, goods, t) if p and ship:IsPlayer() then say('%s %d t of %s', success and 'caught' or 'refused', t, goods.name); Mining.scooped(p, success, goods, t) end end)
Event.Register('onPlayerCatchTooFast', function(piece, speed) say('too fast: %s at %.1f m/s', piece.label, speed) end)


-- what the flight screen really writes, and what it was given
local written, groups, names, text = {}, {}, Rocks.names, ui.addStyledText
Rocks.names = function(g, ...) groups, written = g, {}; return names(g, ...) end
ui.addStyledText = function(pos, a, b, label, color, ...)
	if color ~= ui.theme.colors.black then written[#written + 1] = tostring(label) end -- not the edge around the name of a target (cs72)
	return text(pos, a, b, label, color, ...)
end

local function isRock(b) return b:exists() and b:IsCargoContainer() and b:IsRock() end
local function check(what)
	local dots, rocks, precious, others = 0, 0, 0, 0
	for _, g in ipairs(groups) do if isRock(g.mainBody) then dots = dots + 1 else others = others + 1 end end
	for _, label in ipairs(written) do
		if label:find('%d m, %d+ t') then
			rocks = rocks + 1
			if label:find('^Precious') then precious = precious + 1 end
		end
	end
	say('%s: %d dots of rocks, %d names, %d of them precious metals, %d other things', what, dots, rocks, precious, others)
	return dots, rocks, precious
end

local phase, far
ui.registerModule('game', { id = 'rock-names-test', draw = function()
	if not p then return end
	if not phase then
		Mining.update(p)
		local dots = 0
		for _, g in ipairs(groups) do if isRock(g.mainBody) then dots = dots + 1 end end
		if dots >= 25 then phase = Game.time + 1; Mining.hover() end
	elseif phase ~= 'target' and Game.time > phase then
		local _, rocks, precious = check('no target')
		if rocks > 10 or rocks < 5 then say('FAIL %d names', rocks) end
		if precious < 1 or precious > 5 then say('FAIL %d names of precious metals', precious) end
		local moon
		for _, label in ipairs(written) do if label:find('^Jupiter') or label:find('^Adrastea') or label:find('^Metis') then moon = label end end
		say('a moon or planet has a name: %s', tostring(moon))
		for _, g in ipairs(groups) do
			if not isRock(g.mainBody) and not g.multiple and g.mainBody.label then
				local found
				for _, label in ipairs(written) do if label == g.mainBody.label then found = true end end
				if not found then say('FAIL %s has no name', g.mainBody.label) end
			end
		end
		-- the farthest ordinary rock has no name until it is the target
		for _, g in ipairs(groups) do
			local b = g.mainBody
			if isRock(b) and not g.multiple and not Rocks.isValuable(b) and (not far or Game.player:DistanceTo(b) > Game.player:DistanceTo(far)) then far = b end
		end
		local shown = names(groups, nil)
		for g, b in pairs(shown) do if b == far then say('FAIL the farthest rock has a name') end end
		Game.player:SetNavTarget(far)
		phase, p.wait = 'target', Game.time + 1
	elseif phase == 'target' and Game.time > p.wait then
		local _, rocks = check('the farthest as the target')
		local shown, found = names(groups, nil), false
		for _, b in pairs(shown) do if b == far then found = true end end
		if far:exists() and not found then say('FAIL the target has no name') end
		if rocks > 11 then say('FAIL %d names', rocks) end
		p = nil
		say('ready')
	end
end })
LUA

cd "$ROOT"
"$ROOT/build/pioneer" -sa=0,0,0,0,16 HiddenWindow=1 ScrWidth=800 ScrHeight=600 DetailPlanets=0 DetailCities=0 DisableSound=1 EnableAIBridge=0 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'REALTEST ready' "$LOG"; do
  if grep -E "$ERRORS" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[rock-names] Error: the names are wrong" >&2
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
  echo "[rock-names] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "Only the nearest rocks, the valuable ones and the target show their names."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs59 (B-281).
# 2026-12-30 - 1.0.1: The black edge around the name of a target (cs72) does not count as a name.
#-------------------------------------------------------------------------------------/
