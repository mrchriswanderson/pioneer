#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/mined-rocks.sh
# Version: 1.1.0
# Changed: 2026-12-30 05:50:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs51 -- CustomCodeDoc/change-sets/cs51-mined-rocks.md
#   Shoots pieces out of the ground of Adrastea, a small moon of Jupiter, in a hidden window, and saves
#   while they fly. It fails when one of the five kinds is not a rock, when a kind without rocks or
#   cargo from the hold is not a box, when a model is missing, or when the saved game does not load with
#   all pieces.
#   MINED_SAVE names a saved game to load instead: it loads, plays three seconds and saves again.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 240 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_FOLDER/data/modules"
ERRORS='^(Error|Fatal|BOX)|[.]lua:[0-9]+: |ROCKTEST FAIL|Could not find model: mined_[^h]'
mkdir -p "$MODULES" "$USER_FOLDER/savefiles"
cat > "$MODULES/RocksTest.lua" <<'LUA'
local Commodities, Equipment, Event = require 'Commodities', require 'Equipment', require 'Event'
local Game, Space, Timer, ui = require 'Game', require 'Space', require 'Timer', require 'pigui'
local WHAT = require 'modules.RocksTestWhat'

local function say(...) print('ROCKTEST ' .. string.format(...)) end
local function place(name) for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == name then return b end end end
local function pieces() return #Space.GetBodies('CargoBody') end
local function tons() local t = 0; for _, c in ipairs(Space.GetBodies('CargoBody')) do t = t + c:GetTons() end; return t end

local function install(set, id, slot)
	local e = Equipment.Get(id):Instance()
	if e.SpecializeForShip then e:SpecializeForShip(set.config) end
	local handle = slot and set:GetSlotHandle(slot)
	if handle and handle.count then e:SetCount(handle.count) end
	if not set:Install(e, handle) then say('FAIL %s does not fit', id) end
end

-- One of each kind, and then one that has no rocks. A shot has several, so rubbish can follow
local KINDS = { 'metal_ore', 'carbon_ore', 'precious_metals', 'metal_alloys', 'rubbish', 'hydrogen' }
local shots, shooting = 0, false
if WHAT == 'shoot' then -- after data/modules/Mining.lua, which is loaded before this file because of its name
	package.core['Player'].SpawnMiningContainer = function()
		shots = shots + 1
		say('shot %d: %s', shots, KINDS[shots] or 'rubbish')
		return Commodities[KINDS[shots] or 'rubbish']
	end
end

Event.Register('onGameStart', function()
	local P = Game.player
	if WHAT ~= 'shoot' then
		say('loaded with %d pieces', pieces())
		say('tons: %d', tons())
		Timer:CallAt(Game.time + 3, function()
			say('three seconds later: %d pieces', pieces())
			Game.SaveGame('again')
			say('done')
		end)
		return
	end
	P:SetShipType('coronatrix')
	local set = P:GetComponent('EquipSet')
	install(set, 'thruster.default_s1', 'thruster')
	install(set, 'misc.autopilot', 'computer_1')
	install(set, 'laser.miningcannon_5mw', 'laser_front_s2')
	P:UpdateEquipStats()
	P:SetFuelPercent(100)
	Timer:CallAt(Game.time + 1, function()
		Space.PutShipIntoOrbit(P, place('Adrastea'))
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		shooting = true
		P:AIShootGround(place('Adrastea'))
	end)
end)
Event.Register('onAICompleted', function(ship, err)
	if not shooting or not ship:IsPlayer() then return end
	if err ~= 'NONE' then say('FAIL the autopilot gave up: %s', err) end
	if shots < #KINDS then ship:AIShootGround(place('Adrastea')); return end
	shooting = false
	ship:GetComponent('CargoManager'):AddCommodity(Commodities.metal_ore, 1)
	ship:Jettison(Commodities.metal_ore, 1, 3600) -- ore from the hold of a ship comes in a box
	Timer:CallAt(Game.time + 1, function()
		say('%d rocks, %d pieces', shots, pieces())
		say('tons: %d', tons())
		Game.SaveGame('rocks')
		say('done')
	end)
end)

-- A loaded game waits for the player, paused
ui.registerModule('game', { id = 'mined-rocks-test', draw = function()
	if not Game.player then return end
	-- quickly to the ground, and slowly there, so that no shot flies through it
	local moon = shooting and place('Adrastea')
	local want = moon and Game.player:DistanceTo(moon) - moon:GetPhysicalRadius() > 12e3 and '10x' or '1x'
	if Game.GetTimeAcceleration() ~= want then Game.SetTimeAcceleration(want, true) end
end })
local started
ui.registerModule('mainMenu', { id = 'mined-rocks-test', draw = function()
	if started or WHAT == 'shoot' then return end
	started = true
	Game.LoadGame(WHAT)
end })
LUA

# Function play - Run the game with one task until it is done: "shoot", or the name of a saved game
play() {
  local what=$1 log="$HOME/$1.txt" game status=0 start=(-g)
  echo "return '$what'" > "$MODULES/RocksTestWhat.lua"
  if [ "$what" = shoot ]; then start=(-sa=0,0,0,0,16); fi
  "$ROOT/build/pioneer" "${start[@]}" HiddenWindow=1 EnableAIBridge=0 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$log" 2>&1 &
  game=$!
  until grep -q 'ROCKTEST done' "$log"; do
    if grep -E "$ERRORS" "$log" || ! kill -0 "$game" 2>/dev/null; then
      tail -n 30 "$log"
      echo "[mined-rocks] Error: '$what' did not end" >&2
      kill -KILL "$game" 2>/dev/null || true
      exit 1
    fi
    sleep 0.2
  done
  kill -TERM "$game"
  wait "$game" || status=$?
  grep ROCKTEST "$log"
  if grep -E "$ERRORS" "$log" || [ "$status" -ne 0 ]; then
    echo "[mined-rocks] Error: an error at the end of '$what', or exit status $status" >&2
    exit 1
  fi
}

# Function models - Print the model of each loose piece in a saved game, sorted, without the number of the shape
models() {
  python3 -I - "$USER_FOLDER/savefiles/$1" <<'PY'
import re, sys, zlib
data = open(sys.argv[1], 'rb').read()
if data[:2] == b'\x1f\x8b': data = zlib.decompress(data, 31)
names = re.findall(rb'mined_[a-z_]+(?=_[1-5])', data)+re.findall(rb'model_namee(cargo)', data) # e: a text of five letters follows
print(' '.join(sorted(n.decode() for n in names)))
PY
}

cd "$ROOT"
if [ -n "${MINED_SAVE:-}" ]; then
  cp "$MINED_SAVE" "$USER_FOLDER/savefiles/given"
  play given
  echo "Before: $(models given)"
  echo "After:  $(models again)"
  exit 0
fi

play shoot
kinds="cargo mined_carbon_ore mined_metal_alloys mined_metal_ore mined_precious_metals mined_rubbish"
want=$(models rocks)
[ "$(tr ' ' '\n' <<< "$want" | uniq | xargs)" = "$kinds" ] && [ "$(grep -o cargo <<< "$want" | wc -l)" -eq 2 ] || { echo "[mined-rocks] Error: saved are $(models rocks)" >&2; exit 1; }
play rocks
grep -q "three seconds later: $(wc -w <<< "$want" | xargs) pieces" "$HOME/rocks.txt" || { echo "[mined-rocks] Error: pieces are gone after loading" >&2; exit 1; }
[ "$(grep -h 'ROCKTEST tons' "$HOME/shoot.txt" "$HOME/rocks.txt" | uniq | wc -l)" -eq 1 ] || { echo "[mined-rocks] Error: the weight changed" >&2; exit 1; }
[ "$(models again)" = "$want" ] || { echo "[mined-rocks] Error: after loading they are $(models again)" >&2; exit 1; }
echo "Mined pieces are rocks, everything else is a box, and both are the same after loading."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs51.
# 2026-12-30 - 1.1.0: Several rocks for each shot, and their weight after loading (cs52).
#-------------------------------------------------------------------------------------/
