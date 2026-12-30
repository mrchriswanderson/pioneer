#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/loose-ore.sh
# Version: 1.0.0
# Changed: 2026-12-30 01:00:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs61 -- CustomCodeDoc/change-sets/cs61-loose-ore.md
#   Mines at Adrastea in a hidden window, keeps only precious metals, and leaves. It fails when the ore that
#   floats there is not remembered with its tons, also in a saved game, when the next visit does not fill the
#   hold with that ore, without a shot, or when the visit after that catches anything but precious metals.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 600 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |ROCKTEST FAIL'
mkdir -p "$MODULES" "$USER_FOLDER/savefiles"
cat > "$MODULES/LooseOreTest.lua" <<'LUA'
local Commodities, Equipment, Event = require 'Commodities', require 'Equipment', require 'Event'
local Game, Rocks, Space, Timer, ui = require 'Game', require 'Rocks', require 'Space', require 'Timer', require 'pigui'
local Mining, Sites, WHAT = require 'modules.AIBridge.Mining', require 'modules.AIBridge.Sites', require 'modules.LooseOreTestWhat'

local function say(...) print('ROCKTEST ' .. string.format(...)) end
local function place(name) for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == name then return b end end end

local function install(set, id, slot)
	local e = Equipment.Get(id):Instance()
	if e.SpecializeForShip then e:SpecializeForShip(set.config) end
	local handle = slot and set:GetSlotHandle(slot)
	if handle and handle.count then e:SetCount(handle.count) end
	if not set:Install(e, handle) then say('FAIL %s does not fit', id) end
end

-- every fourth rock is precious metals, the others are ore. Set at the start of the game: modules/Mining.lua is loaded after this file
local n = 0
local function kinds() package.core['Player'].SpawnMiningContainer = function() n = n + 1; return Commodities[n % 4 == 0 and 'precious_metals' or 'metal_ore'] end end

local KEEP = { precious_metals = true }
local p, visit, moon, began, step

-- the tons and the number of the rocks that float at the moon
local function floating()
	local tons, count = 0, 0
	for _, c in ipairs(Space.GetBodies('CargoBody')) do
		if c:exists() and c:IsRock() and c.frameBody == moon then tons, count = tons + c:GetTons(), count + 1 end
	end
	return tons, count
end

local function mine(name, tons)
	visit, began, step = name, Game.time, nil
	Space.PutShipIntoOrbit(Game.player, moon)
	Game.player:SetFlightControlState('CONTROL_AUTOPILOT')
	p = { target = moon, tons = tons, keep = KEEP, clean = false }
	Mining.start(p)
	say('%s: turn %s, %d t wait there', name, p.turn, (Sites.floating(moon)))
end

-- Away from the moon, and what the game remembers then. before: the tons that floated or waited there
local function leave(before, next)
	Space.PutShipIntoOrbit(Game.player, place('Jupiter'))
	Timer:CallAt(Game.time + 25, function()
		local tons, count = floating()
		local kept = Sites.floating(moon)
		say('gone: %d t remembered of %d t, %d rocks are still there', kept, before, count)
		-- a rock that is fast enough leaves the moon
		if count > 0 or kept > before or kept < 0.8 * before then say('FAIL the ore is not remembered') end
		Sites.docked()
		next()
	end)
end

local function ended(state, reason)
	local m, hold = p.mined, Game.player:GetComponent('CargoManager')
	local ore, precious = m.goods[Commodities.metal_ore:GetName()] or 0, m.goods[Commodities.precious_metals:GetName()] or 0
	say('%s: %s, %s. %d shots, %d t of ore, %d t of precious metals, %d missed, %d broken', visit, state, reason, m.shots, ore, precious, m.missed, m.broken)
	p = nil
	if state ~= 'reached' then say('FAIL') end
	if ore > 0 then hold:RemoveCommodity(Commodities.metal_ore, ore) end
	if precious > 0 then hold:RemoveCommodity(Commodities.precious_metals, precious) end
	local before = floating() + Sites.floating(moon)
	if visit == 'first visit' then
		say('counted: %d rubbish, %d other goods left', m.rubbish_left, m.other_goods_left)
		if m.rubbish_left > 0 or m.other_goods_left < 5 then say('FAIL the ore counts as rubbish') end -- B-283
		if ore > 0 or before < 20 then say('FAIL %d t of ore are on board, %d t float', ore, before) end
		leave(before, function()
			Game.SaveGame('sites')
			say('done')
		end)
	elseif visit == 'second visit' then
		if m.shots > 0 or ore < 10 then say('FAIL this was the turn of the ore') end
		leave(before, function() mine('third visit', 1) end)
	else
		if ore > 0 or precious < 1 then say('FAIL this was the turn of the best goods') end
		say('done')
	end
end

Event.Register('onGameStart', function()
	local P = Game.player
	moon = place('Adrastea')
	kinds()
	-- both spellings, and a wrong one (B-284)
	local set = Mining.kinds('precious metals, metal_ore')
	if not set or not set.precious_metals or not set.metal_ore or Mining.kinds('gold') then say('FAIL the names of the goods') end
	if WHAT ~= 'shoot' then
		say('loaded: %d t wait there', (Sites.floating(moon)))
		Timer:CallAt(Game.time + 1, function() mine('second visit') end)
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
	Timer:CallAt(Game.time + 1, function() mine('first visit', 4) end)
end)
Event.Register('onAICompleted', function(ship, err) if p and ship:IsPlayer() then p.done = err or 'NONE' end end)
Event.Register('onShipScoopCargo', function(ship, success, goods, t) if p and ship:IsPlayer() then Mining.scooped(p, success, goods, t) end end)

ui.registerModule('game', { id = 'loose-ore-test', draw = function()
	if not Game.player or not moon then return end
	-- 10x on the way down and while the ship is away. Near the ground the mining program asks for 1x
	local high = Game.player:GetAltitudeRelTo(moon) > 8e3
	if high and Game.GetRequestedTimeAcceleration() ~= '10x' then Game.SetTimeAcceleration('10x') end
	if not high and Game.GetTimeAcceleration() == 'paused' then Game.SetTimeAcceleration('1x', true) end
	if not p then return end
	if visit == 'second visit' then
		local _, count = floating()
		if count > Sites.AT_ONCE + 6 then say('FAIL %d rocks at once', count) end -- 6: one that is too big breaks
	end
	local state, reason = Mining.update(p)
	if p.step ~= step then step = p.step; say('%s, %.0f m high, after %.0f s', tostring(step), Game.player:GetAltitudeRelTo(moon), Game.time - began) end
	if state then ended(state, reason) end
end })
local started
ui.registerModule('mainMenu', { id = 'loose-ore-test', draw = function()
	if started or WHAT == 'shoot' then return end
	started = true
	Game.LoadGame(WHAT)
end })
LUA

# Function play - Run the game with one task until it is done: "shoot", or the name of a saved game
play() {
  local what=$1 log="$HOME/$1.txt" game status=0 start=(-g)
  echo "return '$what'" > "$MODULES/LooseOreTestWhat.lua"
  if [ "$what" = shoot ]; then start=(-sa=0,0,0,0,16); fi
  "$ROOT/build/pioneer" "${start[@]}" HiddenWindow=1 EnableAIBridge=0 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$log" 2>&1 &
  game=$!
  until grep -q 'ROCKTEST done' "$log"; do
    if grep -E "$ERRORS" "$log" || ! kill -0 "$game" 2>/dev/null; then
      tail -n 30 "$log"
      echo "[loose-ore] Error: '$what' did not end" >&2
      kill -KILL "$game" 2>/dev/null || true
      exit 1
    fi
    sleep 0.2
  done
  kill -TERM "$game"
  wait "$game" || status=$?
  grep ROCKTEST "$log"
  if grep -E "$ERRORS" "$log" || [ "$status" -ne 0 ]; then
    echo "[loose-ore] Error: an error at the end of '$what', or exit status $status" >&2
    exit 1
  fi
}

cd "$ROOT"
play shoot
play sites
want=$(sed -n 's/.*ROCKTEST gone: \([0-9]*\) t.*/\1/p' "$HOME/shoot.txt")
grep -q "ROCKTEST loaded: $want t wait there" "$HOME/sites.txt" || { echo "[loose-ore] Error: the saved game forgot the ore" >&2; exit 1; }
echo "The ore waits at the moon, also in a saved game, and the visits take turns: a hold of ore, then the best goods."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs61 (B-280).
#-------------------------------------------------------------------------------------/
