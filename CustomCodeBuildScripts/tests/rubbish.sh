#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/rubbish.sh
# Version: 1.0.0
# Changed: 2026-12-30 11:05:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md
#   Mines at Adrastea in a hidden window, in ground that is mostly rubbish with something inside, and lets
#   the mining program clean up. It fails when tons appear or are lost, when a good rock is hit while the
#   ship shoots at rubbish, when rubbish is left, or when the chances in data/modules/Mining.lua are not
#   those that Chris chose. Then it loads a game saved on the way: what was inside a rock must still be there.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 420 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |ROCKTEST FAIL'
mkdir -p "$MODULES" "$USER_FOLDER/savefiles"
cat > "$MODULES/RubbishTest.lua" <<'LUA'
local Commodities, Equipment, Event = require 'Commodities', require 'Equipment', require 'Event'
local Game, Rocks, Space, Timer, ui = require 'Game', require 'Rocks', require 'Space', require 'Timer', require 'pigui'
local Mining, WHAT = require 'modules.AIBridge.Mining', require 'modules.RubbishTestWhat'

local function say(...) print('ROCKTEST ' .. string.format(...)) end
local function place(name) for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == name then return b end end end

local function install(set, id, slot)
	local e = Equipment.Get(id):Instance()
	if e.SpecializeForShip then e:SpecializeForShip(set.config) end
	local handle = slot and set:GetSlotHandle(slot)
	if handle and handle.count then e:SetCount(handle.count) end
	if not set:Install(e, handle) then say('FAIL %s does not fit', id) end
end

-- Two of three rocks are rubbish, and all of that holds something: small ones precious metals of the same weight, big ones 1 t of alloys
local n, spawn = 0, package.core['Player'].SpawnMiningContainer
if WHAT == 'shoot' then
	-- first the real chances, as often as an hour of mining does not show them
	local small, big, body = { 0, 0 }, { 0, 0 }, { metallicity = 0.1 }
	for i = 1, 200000 do
		local t = i % 2 == 0 and 3 or 8
		local goods, inside, tons = spawn(nil, body, t)
		if goods == Commodities.rubbish then
			local c = t == 3 and small or big
			c[1] = c[1] + 1
			if inside then
				c[2] = c[2] + 1
				if t == 3 and (inside ~= Commodities.precious_metals or tons ~= 3) or t == 8 and (tons < 1 or tons > 2 or inside == Commodities.rubbish) then say('FAIL %d t hold %s t', t, tostring(tons)) end
			end
		elseif inside then say('FAIL something inside %s', goods.name) end
	end
	local a, b = small[2] / small[1], big[2] / big[1]
	say('something inside: %.2f%% of small rubbish, %.1f%% of big rubbish', 100 * a, 100 * b)
	if a < 0.008 or a > 0.012 or b < 0.09 or b > 0.11 then say('FAIL the chances') end
	package.core['Player'].SpawnMiningContainer = function(_, _, tons)
		n = n + 1
		if n % 3 == 1 then return Commodities.metal_ore end
		if tons >= 5 then return Commodities.rubbish, Commodities.metal_alloys, 1 end
		return Commodities.rubbish, Commodities.precious_metals, tons
	end
end

local p, known, found, saved, seen, dusted, broken = nil, {}, 0, false, false, 0, 0
local function rocks()
	local out = {}
	for _, c in ipairs(Space.GetBodies('CargoBody')) do out[c] = { tons = c:GetTons(), kind = c:GetCargoType().name, dust = c:TurnsToDust() } end
	return out
end
Event.Register('onFoundInRubbish', function(piece)
	found = found + 1
	say('found %d t of %s', piece:GetTons(), piece.label)
	if p then Mining.found(p, piece) end
	if WHAT ~= 'shoot' then say('done') end
end)

Event.Register('onGameStart', function()
	local P = Game.player
	if WHAT ~= 'shoot' then
		-- the rubbish of the saved game still holds it. It is shot from where the ship is
		Timer:CallAt(Game.time + 0.5, function()
			local best
			for _, c in ipairs(Space.GetBodies('CargoBody')) do
				if Rocks.isRubbish(c) and (not best or P:DistanceTo(c) < P:DistanceTo(best)) then best = c end
			end
			if not best then return say('FAIL no rubbish in the saved game') end
			P:SetFlightControlState('CONTROL_AUTOPILOT')
			P:AIBreak(best)
		end)
		return
	end
	P:SetShipType('coronatrix')
	local set = P:GetComponent('EquipSet')
	install(set, 'thruster.default_s1', 'thruster')
	install(set, 'misc.autopilot', 'computer_1')
	install(set, 'laser.miningcannon_5mw', 'laser_front_s2')
	install(set, 'misc.cargo_scoop')
	P:UpdateEquipStats()
	P:SetFuelPercent(100)
	Timer:CallAt(Game.time + 1, function()
		Space.PutShipIntoOrbit(P, place('Adrastea'))
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		p = { target = place('Adrastea'), tons = 25 }
		Mining.start(p)
	end)
end)
Event.Register('onAICompleted', function(ship, err) if p and ship:IsPlayer() then p.done = err or 'NONE' end end)
Event.Register('onShipScoopCargo', function(ship, success, goods, t) if p and ship:IsPlayer() then Mining.scooped(p, success, goods, t) end end)

local parts = {}
ui.registerModule('game', { id = 'rubbish-test', draw = function()
	if not Game.player then return end
	if WHAT ~= 'shoot' and Game.GetTimeAcceleration() ~= '1x' then Game.SetTimeAcceleration('1x', true) end
	if not p then return end
	local now, aim, step = rocks(), p.piece, p.step
	-- what became of the rock that the ship was shooting at
	if step == 'cleaning' and aim and known[aim] and not now[aim] then
		local was, new = known[aim], 0
		for c, r in pairs(now) do if not known[c] then new, parts[c] = new + r.tons, r.kind == 'rubbish' or nil end end
		local want = not was.dust and was.tons or parts[aim] and 0 or was.tons >= 5 and 1 or was.tons
		if was.kind ~= 'rubbish' then say('FAIL it shot at %s', was.kind) end
		if new ~= want then say('FAIL %d t of rubbish became %d t, not %d t', was.tons, new, want) end
		if was.dust then dusted = dusted + 1 else broken = broken + 1 end
	end
	if step == 'cleaning' then
		for c, r in pairs(known) do if not now[c] and c ~= aim and r.kind ~= 'rubbish' then say('FAIL it hit %d t of %s', r.tons, r.kind) end end
	end
	known = now
	if not saved and p.mined.shots > 0 and step == 'cleaning' then saved = true; Game.SaveGame('rubbish'); say('saved') end
	local state, reason = Mining.update(p)
	if not state then return end
	local m, left = p.mined, 0
	for c in pairs(now) do if Rocks.isRubbish(c) and Game.player:DistanceTo(c) < 2e3 and not p.left[c] then left = left + 1 end end
	say('%s: %s. %d shots, %d t mined, %d t cleaned, %d dusted, %d broken, %d found, %d given up', state, reason, m.shots, m.tons, m.cleaned_t, dusted, broken, found, m.rubbish_left)
	if state ~= 'reached' or left > 0 or m.cleaned_t == 0 and found == 0 or found == 0 then say('FAIL %d t of rubbish are left', left) end
	if m.rubbish_left > dusted then say('FAIL most of the rubbish was given up') end
	if Game.player:GetHullPercent() < 99 then say('FAIL the hull') end
	p = nil
	Mining.hover()
	say('done')
end })
local started
ui.registerModule('mainMenu', { id = 'rubbish-test', draw = function()
	if started or WHAT == 'shoot' then return end
	started = true
	Game.LoadGame(WHAT)
end })
LUA

# Function play - Run the game with one task until it is done: "shoot", or the name of a saved game
play() {
  local what=$1 log="$HOME/$1.txt" game status=0 start=(-g)
  echo "return '$what'" > "$MODULES/RubbishTestWhat.lua"
  if [ "$what" = shoot ]; then start=(-sa=0,0,0,0,16); fi
  "$ROOT/build/pioneer" "${start[@]}" HiddenWindow=1 EnableAIBridge=0 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$log" 2>&1 &
  game=$!
  until grep -q 'ROCKTEST done' "$log"; do
    if grep -E "$ERRORS" "$log" || ! kill -0 "$game" 2>/dev/null; then
      tail -n 30 "$log"
      echo "[rubbish] Error: '$what' did not end" >&2
      kill -KILL "$game" 2>/dev/null || true
      exit 1
    fi
    sleep 0.2
  done
  kill -TERM "$game"
  wait "$game" || status=$?
  grep ROCKTEST "$log"
  if grep -E "$ERRORS" "$log" || [ "$status" -ne 0 ]; then
    echo "[rubbish] Error: an error at the end of '$what', or exit status $status" >&2
    exit 1
  fi
}

cd "$ROOT"
play shoot
grep -q 'ROCKTEST saved' "$HOME/shoot.txt" || { echo "[rubbish] Error: no game was saved" >&2; exit 1; }
play rubbish
echo "Small rubbish turns into dust, big rubbish breaks, what was inside comes out, also after loading, and the place is clean."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs52 (B-254).
#-------------------------------------------------------------------------------------/
