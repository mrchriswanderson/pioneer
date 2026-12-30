#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/beam-saves.sh
# Version: 1.0.0
# Changed: 2026-12-30 11:22:41 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs58 -- CustomCodeDoc/change-sets/cs58-beam-saves.md
#   A game that is saved while a beam laser fires can be opened again. In a hidden window:
#     save      saves in the moment when a beam is in space, together with a shot, a missile, an explosion, a loose piece
#               and two hyperspace clouds, one with a ship that arrives and one with a ship that left
#     load      that game loads with all of them, the target of the player is the same piece, and the beam goes out
#     old       takes out of that saved game what cs58 added, so that it is like one of r3.1, and loads it
#   "beam-saves.sh load" plays only that part. "load" and "old" need the save of "save".
#   BEAM_GAME names another program to test. Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 180 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

[ $# -gt 0 ] || set -- save load old

USER_DIR="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_DIR/data/modules"
GAME="${BEAM_GAME:-$ROOT/build/pioneer}"
mkdir -p "$MODULES"

cat > "$MODULES/BeamSavesTest.lua" <<'LUA'
local Commodities = require 'Commodities'
local Event = require 'Event'
local Game = require 'Game'
local Space = require 'Space'
local Timer = require 'Timer'
local ui = require 'pigui'
local Equipment = require 'Equipment'
local Practice = require 'modules.AIBridge.Practice'
local WHAT = require 'modules.BeamSavesTestWhat'

local function say(...) print('BEAMTEST ' .. string.format(...)) end

local function count(when)
	local clouds, with_ship = 0, 0
	for _, b in ipairs(Space.GetBodies()) do
		if b:IsHyperspaceCloud() then
			clouds = clouds + 1
			if b:GetShip() then with_ship = with_ship + 1 end
		end
	end
	local target = Game.player:GetNavTarget()
	say('%s: bodies %d, ships %d, shots and beams %d, missiles %d, pieces %d, clouds %d with %d ships, target %s', when, #Space.GetBodies(),
		#Space.GetBodies('Ship'), #Space.GetBodies('Projectile'), #Space.GetBodies('Missile'), #Space.GetBodies('CargoBody'), clouds, with_ship,
		target and target:GetLabel() or 'none')
end

local beamer, shooter, doomed

local function armed(laser)
	local ship = Space.SpawnShipNear('coronatrix', Game.player, 5, 6)
	Practice.install(ship, { laser })
	ship:AIFlyTo(Game.player) -- the game switches off the guns of a ship without orders
	return ship
end
local function fire(ship, on) ship:GetComponent('GunManager'):SetGroupFiring(0, on) end

local function setUp()
	local star = Game.system:GetNearbySystems(20, function(s) return not s.path:IsSameSystem(Game.system.path) end)[1].path
	beamer, shooter = armed('laser.beamlaser_1mw'), armed('laser.pulsecannon_1mw')
	doomed = Space.SpawnShipNear('coronatrix', Game.player, 5, 6)
	Space.SpawnShip('sinonatrix', 1, 2, { star, Game.system.path, Game.time + 3600 })
	local leaver = Space.SpawnShip('sinonatrix', 14, 15)
	say('a ship leaves: %s', leaver:InitiateHyperjumpTo(star, 1, 86400, {}))
end

-- A beam lives for 0.1 seconds, so this looks in every step of the game
local function saveWithBeam()
	local before, give_up = #Space.GetBodies('Projectile'), Game.time + 5
	fire(beamer, true)
	Timer:CallEvery(0.001, function()
		local now = #Space.GetBodies('Projectile')
		if now <= before then
			before = now
			if Game.time > give_up then say('FAIL no beam in 5 seconds') return true end
			return false
		end
		-- This piece comes after the beam in the saved game. The target is found by its place in that list
		Game.player:SetNavTarget(Space.SpawnCargoNear(Commodities.hydrogen, Game.player, 1, 2, 0))
		count('saved')
		Game.SaveGame('beam')
		say('done')
		return true
	end)
end

Event.Register('onGameStart', function()
	if WHAT ~= 'save' then
		count('loaded')
		-- The laser would go on, and a new beam would hide that the loaded one stays
		for _, ship in ipairs(Space.GetBodies('Ship')) do fire(ship, false) end
		Timer:CallAt(Game.time + 1, function()
			count('a second later')
			say('done')
		end)
		return
	end
	Timer:CallAt(Game.time + 1, setUp)
	Timer:CallAt(Game.time + 6, function()
		shooter:SpawnMissile(Equipment.Get('missile.guided_s1').missile_stats, Game.player)
		fire(shooter, true)
		doomed:Explode()
	end)
	Timer:CallAt(Game.time + 6.3, function() fire(shooter, false) saveWithBeam() end)
end)

-- A loaded game waits for the player, paused
ui.registerModule('game', { id = 'beam-saves-test', draw = function()
	if Game.player and Game.GetTimeAcceleration() ~= '1x' then Game.SetTimeAcceleration('1x', true) end
end })
local started
ui.registerModule('mainMenu', { id = 'beam-saves-test', draw = function()
	if started or WHAT == 'save' then return end
	started = true
	Game.LoadGame(WHAT == 'old' and 'beam-old' or 'beam')
end })
LUA

# What is in the saved game. With a second name, also writes it as r3.1 did: a beam without "base_vel" and "active".
cat > "$HOME/look.py" <<'PY'
import json, sys
with open(sys.argv[1]) as f:
    game = json.load(f)
beams = shots = blasts = 0
for body in game["space"]["bodies"]:
    p = body.get("projectile")
    if p is None:
        continue
    if "life_span" in p:
        shots += 1
    else:
        beams += 1
        p.pop("base_vel", None)
        p.pop("active", None)
def frames(f):
    yield f
    for child in f.get("child_frames") or []:
        yield from frames(child)
for f in frames(game["space"]["frame"]):
    blasts += sum(1 for s in f.get("sfx_array") or [] if s["sfx"]["type"] == 1)
print(f"BEAMTEST in the file: beams {beams}, shots {shots}, explosions {blasts}")
if len(sys.argv) > 2:
    with open(sys.argv[2], "w") as f:
        json.dump(game, f)
PY

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[beam-saves] Error: $*" >&2
  [ -z "${game:-}" ] || kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function play - Play one part until it is done, and quit
# Arguments: the part, and the option that starts a game
play() {
  local part=$1 steps=0 status=0
  shift
  echo "return '$part'" > "$MODULES/BeamSavesTestWhat.lua"
  LOG="$HOME/$part.txt"
  "$GAME" "$@" EnableAIBridge=0 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
  game=$!
  until grep -q 'BEAMTEST done' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "$part: the game stopped by itself"
    if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |BEAMTEST FAIL' "$LOG"; then fail "$part: the game reported an error"; fi
    steps=$((steps + 1))
    [ "$steps" -lt 200 ] || fail "$part: nothing came of it in 40 seconds"
    sleep 0.2
  done
  kill -TERM "$game"
  wait "$game" || status=$?
  grep 'BEAMTEST' "$LOG" | sed 's/^.*BEAMTEST/ /'
  [ "$status" -eq 0 ] || fail "$part: the game ended with exit status $status"
  if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |BEAMTEST FAIL' "$LOG"; then fail "$part: the game reported an error"; fi
}

# Function dump - Write the saved game as readable JSON
dump() {
  LOG="$HOME/dump.txt"
  "$ROOT/build/savegamedump" beam beam.json > "$LOG" 2>&1 || fail "the saved game cannot be read"
}

# Function same - The loaded game has the same objects as the saved one, and a second later no beam or shot too many
same() {
  local was now
  was=$(sed -n 's/^.*BEAMTEST saved: //p' "$HOME/save.txt")
  now=$(sed -n 's/^.*BEAMTEST loaded: //p' "$LOG")
  [ -n "$was" ] && [ "$was" = "$now" ] || fail "$1: saved '$was' but loaded '$now'"
}

# Function beams_out - After a second, only the shots are left. A shot lives longer, and may hit something
beams_out() {
  local shots left
  shots=$(sed -n 's/^BEAMTEST in the file: .*shots \([0-9]*\),.*/\1/p' "$HOME/look.txt")
  left=$(sed -n 's/^.*BEAMTEST a second later: .*shots and beams \([0-9]*\),.*/\1/p' "$LOG")
  [ "$left" -le "$shots" ] || fail "$1: a beam is still there after a second"
}

cd "$ROOT"
for part in "$@"; do
  echo "$part"
  case "$part" in
    save)
      play save -sa=0,0,0,0,16
      dump
      python3 -I "$HOME/look.py" "$USER_DIR/savefiles/beam.json" > "$HOME/look.txt"
      sed 's/^BEAMTEST/ /' "$HOME/look.txt"
      grep -qE 'beams [1-9].*shots [1-9].*explosions [1-9]' "$HOME/look.txt" || fail "$part: a beam, a shot or an explosion is missing in the saved game"
      grep -qE 'BEAMTEST saved: .*missiles 1, pieces 1, clouds [0-9]+ with ([2-9]|[0-9]{2,}) ships, target Hydrogen' "$HOME/save.txt" || fail "$part: a missile, a piece or a cloud is missing" ;;
    load)
      play load -game
      same "$part"
      beams_out "$part" ;;
    old)
      dump
      python3 -I "$HOME/look.py" "$USER_DIR/savefiles/beam.json" "$USER_DIR/savefiles/beam-old" > /dev/null
      play old -game
      same "$part"
      beams_out "$part" ;;
    *) echo "[beam-saves] Error: there is no part '$part'" >&2; exit 2 ;;
  esac
done

echo "A game that is saved while a beam laser fires opens again, and so does one from before cs58."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs58.
#-------------------------------------------------------------------------------------/
