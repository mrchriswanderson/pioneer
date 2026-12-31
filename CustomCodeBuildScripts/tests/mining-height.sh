#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/mining-height.sh
# Version: 1.0.0
# Changed: 2026-12-31 08:45:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: B-359 -- CustomCodeDoc/change-sets/cs52-real-rocks.md
#   Sends a mining ship after rocks near the ground of Amalthea, a very uneven moon of Jupiter, in a
#   hidden window. The rocks float where the ground rises, so the way there leads towards a slope. It fails
#   when the ship comes too near to the ground, or goes after a rock that lies too low, or
#   misses more than one of 8 rocks that stay high enough. It writes down the thrusters four times a second.
#   PIONEER names another game to run, for example an older one.
#   MINING_SAVE names a saved game to load instead: the ship mines there with cleaning on, and the test
#   says how high it was.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 700 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |ROCKTEST FAIL'
WHAT=${MINING_SAVE:+saved}
mkdir -p "$MODULES" "$USER_FOLDER/savefiles"
if [ -n "$WHAT" ]; then cp "$MINING_SAVE" "$USER_FOLDER/savefiles/saved"; fi
echo "return '${WHAT:-new}'" > "$MODULES/HeightTestWhat.lua"
cat > "$MODULES/HeightTest.lua" <<'LUA'
local Commodities, Equipment, Event = require 'Commodities', require 'Equipment', require 'Event'
local Engine = require 'Engine'
local Game, Space, Timer, ui = require 'Game', require 'Space', require 'Timer', require 'pigui'
local Mining, ShipData, WHAT = require 'modules.AIBridge.Mining', require 'ShipData', require 'modules.HeightTestWhat'

local SAFE = 40   -- metres: the ship wants 120, and needs some way to stop
local FLIGHTS = 8

local function say(...) print('ROCKTEST ' .. string.format(...)) end
local function place(name) for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == name then return b end end end

local function install(set, id, slot)
	local e = Equipment.Get(id):Instance()
	if e.SpecializeForShip then e:SpecializeForShip(set.config) end
	local handle = slot and set:GetSlotHandle(slot)
	if handle and handle.count then e:SetCount(handle.count) end
	if not set:Install(e, handle) then say('FAIL %s does not fit', id) end
end

local moon, p, aim, began, done, lowest, first, next_say
local flight, reached, sunk = 0, 0, 0
local LOWEST = 120 -- metres: the ship gives up a rock that is lower. The same number as in src/GroundAhead.h
local MOST_SUNK = 6 -- so many rocks may come too low on the way, for each of them another one is flown
local ready -- the first shot is done
local low, low_done -- a rock that lies too low: once, at the first place that has one

local function height(b) return b:GetAltitudeRelTo(moon) end

-- What the thrusters do, to prove the cause when a ship gets too low. Shares are -1 to 1 of each axis (right, up, back), the push is in m/s2:
-- up from the ground, and sideways along it. A climb that also pushes sideways flew the ship into a wall (B-359)
local function push()
	local P = Game.player
	local t = P:GetThrusterState()
	local function accel(share, plus, minus) return share * P:GetThrusterAcceleration(Engine.GetEnumValue('ShipTypeThruster', share > 0 and plus or minus)) end
	local a = Vector3(accel(t.x, 'RIGHT', 'LEFT'), accel(t.y, 'UP', 'DOWN'), accel(t.z, 'REVERSE', 'FORWARD'))
	local _, pitch, roll = P:GetHeadingPitchRoll('planet')
	local up = Vector3(math.cos(pitch) * math.sin(roll), math.cos(pitch) * math.cos(roll), -math.sin(pitch)) -- in the axes of the ship
	return string.format('thrusters %.2f %.2f %.2f, push %.1f up %.1f sideways, pitch %.0f roll %.0f', t.x, t.y, t.z, a:dot(up), (a - up * a:dot(up)):length(), math.deg(pitch), math.deg(roll))
end

-- How high the ship is above the highest ground near it: up to 50 m to each side, and every 15 m on its way to the rock, up to 300 m
local function around()
	local pos = Game.player:GetPositionRelTo(moon)
	local up = pos:normalized()
	local function flat(v) return v - up * v:dot(up) end
	local x = flat(math.abs(up.x) < 0.9 and Vector3(1, 0, 0) or Vector3(0, 1, 0)):normalized()
	local y = up:cross(x)
	local beside, way = math.huge, moon:GetHeightAt(pos)
	for i = 0, 7 do
		for _, far in ipairs { 25, 50 } do
			beside = math.min(beside, moon:GetHeightAt(pos + (x * math.cos(i * math.pi / 4) + y * math.sin(i * math.pi / 4)) * far))
		end
	end
	local to = aim:exists() and flat(aim:GetPositionRelTo(moon) - pos) or Vector3(0, 0, 0)
	local long = to:length()
	for far = 15, math.min(long, 300), 15 do way = math.min(way, moon:GetHeightAt(pos + to * (far / long))) end
	return string.format('above the ground beside %.0f m, on the way %.0f m, rock %.0f m along the ground', beside, way, long)
end

-- A rock up to 1.9 km away, where the ground is much higher than below the ship. wanted: how high it is above the ground there
local function uphill(least, most)
	local best
	for _ = 1, 1000 do
		local c = Space.SpawnRock(Commodities.rubbish, 1, Game.player, 1200, 1900, 0)
		local h = height(c)
		if h >= least and h <= most and (not best or h < height(best)) then
			if best then Space.TakeRock(best) end
			best = c
		else
			Space.TakeRock(c)
		end
	end
	return best
end

-- The rocks get the ship's own speed, so it stops first
local stopping
local function stop()
	aim, stopping = nil, Game.time
	Mining.hover()
end

local function go()
	done, lowest, first, began = nil, nil, height(Game.player), Game.time
	aim = not low_done and uphill(1, 60) or nil
	low = aim ~= nil
	if low then
		say('a rock that is too low: %.0f m above the ground', height(aim))
		Game.player:SetFlightControlState('CONTROL_AUTOPILOT')
		Game.player:AIBreak(aim)
		return
	end
	flight = flight + 1
	aim = uphill(200, 1e5)
	if not aim then
		say('flight %d: no such place here', flight)
		say('FAIL')
		return
	end
	say('flight %d: %s a rock %.0f m away, %.0f m above the ground, the ship is at %.0f m', flight, flight % 2 == 0 and 'catch' or 'break', aim:DistanceTo(Game.player), height(aim), first)
	Game.player:SetFlightControlState('CONTROL_AUTOPILOT')
	if flight % 2 == 0 then Game.player:AICatch(aim) else Game.player:AIBreak(aim) end
end

Event.Register('onGameStart', function()
	local P = Game.player
	moon = place('Amalthea')
	if WHAT ~= 'new' then
		say('loaded: %.0f m high, %.2f km from the center, %s, hull %.1f%%, fuel %.0f%%', height(P), P:DistanceTo(moon) / 1e3, P:GetFlightState(), P:GetHullPercent(), P.fuel)
		began = Game.time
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
		Space.PutShipIntoOrbit(P, moon)
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		P:AIShootGround(moon) -- the way down, and one shot
		began = Game.time
	end)
end)
Event.Register('onAICompleted', function(ship, err)
	if not ship:IsPlayer() then return end
	done = err or 'NONE'
	if p then p.done = done end
end)
Event.Register('onShipScoopCargo', function(ship, success, goods, t) if p and ship:IsPlayer() then Mining.scooped(p, success, goods, t) end end)

Event.Register('onShipCollided', function(ship, other) if ship:IsPlayer() then say('hit %s, %.0f m high, hull %.1f%%', other and other.label or 'something', height(ship), ship:GetHullPercent()) end end)

local function report(what)
	say('%s: %.0f m high, %.2f km from the center, %.0f m/s, hull %.1f%%', what, height(Game.player), Game.player:DistanceTo(moon) / 1e3, Game.player:GetVelocityRelTo(moon):length(), Game.player:GetHullPercent())
end

-- A saved game: 5 seconds as it is, and then mining with cleaning
local function saved()
	local P = Game.player
	if not p then
		if Game.time < began + 5 then return end
		report('after 5 s')
		p = { target = moon, tons = 8, floating = false }
		Mining.start(p)
		began, lowest = Game.time, 1e9
	end
	if P.frameBody == moon then lowest = math.min(lowest, height(P)) end
	local text = ShipData.update()
	if text then say('warning: %s', text) end
	if Game.time > (next_say or 0) then next_say = Game.time + 5; report(tostring(p.step)) end
	local state, reason = Mining.update(p)
	if state or Game.time > began + 600 then
		say('%s, %s. The lowest was %.0f m', tostring(state), tostring(reason), lowest)
		p, began = nil, 1e12
		say('done')
	end
end

ui.registerModule('game', { id = 'height-test', draw = function()
	local P = Game.player
	if not P or not moon or not began then return end
	local h = height(P)
	local rate = h > 8e3 and '10x' or '1x'
	if Game.GetTimeAcceleration() ~= rate then Game.SetTimeAcceleration(rate, rate == '1x') end
	if WHAT ~= 'new' then return saved() end
	if not ready then
		if done then say('the shot: %s, %.0f m high', done, h); ready = true; stop() end
		return
	end
	if stopping then
		if P:GetVelocityRelTo(moon):length() > 2 and Game.time < stopping + 60 then return end
		stopping = nil
		go()
		return
	end
	if not aim then return end
	lowest = math.min(lowest or h, h)
	if Game.time > (next_say or 0) then
		next_say = Game.time + 0.25
		local v, up = P:GetVelocityRelTo(moon), P:GetPositionRelTo(moon):normalized()
		print(string.format('HEIGHT %.2f s: %.0f m high, %.0f m/s sideways, %.0f m/s up, %s, rock %.0f m away, %.0f m high, %s', Game.time - began, h, (v - up * v:dot(up)):length(), v:dot(up), push(), aim:exists() and aim:DistanceTo(P) or 0, aim:exists() and height(aim) or 0, around()))
	end
	local there = aim:exists()
	if there and not done and Game.time < began + 60 then return end
	say('%s %d: %s after %.0f s, the lowest was %.0f m, hull %.1f%%%s', low and 'too low, before flight' or 'flight', low and flight + 1 or flight, there and (done and 'left' or 'too late') or 'reached', Game.time - began, lowest, P:GetHullPercent(),
		there and string.format(', the rock is %.0f m away and %.0f m above the ground, the ship is at %.0f m', aim:DistanceTo(P), height(aim), h) or '')
	if lowest < SAFE then say('FAIL the ship was %.0f m above the ground', lowest) end
	if low then
		if not there or Game.time > began + 5 then say('FAIL it went after a rock that is too low') end
		low, low_done = false, true
		if there then Space.TakeRock(aim) end
		stop()
		return
	end
	-- The rocks drift over cliffs. Giving one up is right only when it is too low at that moment, and then it does not count as one of the flights
	if there and done and height(aim) < LOWEST + 1 then
		sunk, flight = sunk + 1, flight - 1
		say('this rock came too low, %.0f m: another one instead', height(aim))
		if sunk > MOST_SUNK then say('FAIL %d rocks came too low', sunk) end
	elseif not there then
		reached = reached + 1
	end
	if there then Space.TakeRock(aim) end
	if flight >= FLIGHTS or sunk > MOST_SUNK then
		if not low_done then say('no place here has a rock that is too low') end
		if reached < FLIGHTS - 1 then say('FAIL only %d of %d rocks were reached', reached, FLIGHTS) end
		say('%d of %d rocks were reached, %d more came too low', reached, FLIGHTS, sunk)
		aim = nil
		say('done')
		return
	end
	stop()
end })
local started
ui.registerModule('mainMenu', { id = 'height-test', draw = function()
	if started or WHAT == 'new' then return end
	started = true
	Game.LoadGame(WHAT)
end })
LUA

cd "$ROOT"
log="$HOME/height.txt" status=0
start=(-sa=0,0,0,0,16)
if [ -n "$WHAT" ]; then start=(-g); fi
"${PIONEER:-$ROOT/build/pioneer}" "${start[@]}" HiddenWindow=1 EnableAIBridge=0 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$log" 2>&1 &
game=$!
until grep -q 'ROCKTEST done' "$log"; do
  if grep -E "$ERRORS" "$log" || ! kill -0 "$game" 2>/dev/null; then
    grep ROCKTEST "$log" || tail -n 30 "$log"
    echo "[mining-height] Error: the flights did not end well" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
wait "$game" || status=$?
grep ROCKTEST "$log"
if grep -E "$ERRORS" "$log" || [ "$status" -ne 0 ]; then
  echo "[mining-height] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
if [ -z "$WHAT" ]; then echo "The ship keeps its height above rising ground, and leaves a rock that lies too low."; fi

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for B-359.
#-------------------------------------------------------------------------------------/
