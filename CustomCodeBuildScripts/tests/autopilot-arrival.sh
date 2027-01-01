#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/autopilot-arrival.sh
# Version: 1.0.2
# Changed: 2026-12-31 07:45:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md
#   The flight that lost Chris's ship (B-232), in a hidden window: from Amalthea to Thebe Gas Refinery at 100x, when Thebe is
#   straight outward from Jupiter. The ship must not arrive too fast. Time must slow down by itself, and go back to 100x when the way
#   is clear. The AI must hear both, and it may overrule the slowdown for one body.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 800 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/arrival.txt"
GAME="${ARRIVAL_GAME:-$ROOT/build/pioneer}"
mkdir -p "$USER_FOLDER/data/modules"

# An error of the game opens a box and waits for a click. In this test the box is a line in the log, and the game ends.
cat > "$HOME/boxes.c" <<'C'
#include <stdio.h>
#include <unistd.h>
#include <stdint.h>
int SDL_ShowSimpleMessageBox(uint32_t flags, const char *title, const char *message, void *window);
static int to_log(uint32_t flags, const char *title, const char *message, void *window)
{
	printf("BOX %s: %s\n", title, message);
	fflush(stdout);
	_exit(9);
}
__attribute__((used, section("__DATA,__interpose"))) static struct { const void *new_one, *old_one; } boxes = { (const void *)to_log, (const void *)SDL_ShowSimpleMessageBox };
C
cc -dynamiclib -undefined dynamic_lookup -o "$HOME/boxes.dylib" "$HOME/boxes.c"

cat > "$USER_FOLDER/data/modules/ArrivalTest.lua" <<'LUA'
local Event, Game, Space, Timer = require 'Event', require 'Game', require 'Space', require 'Timer'
local function say(...) print('ARRIVALTEST ' .. string.format(...)) end
local function find(name) for _, b in ipairs(Space.GetBodies()) do if b.label == name then return b end end end
local flying, last, back, away
local ended = false

-- The player's button 'Let the AI fly'
local function letTheAIFly()
	for _, cb in ipairs(Event.callbacks.onGameStart) do
		if debug.getinfo(cb.func).source:find('AIBridge', 1, true) then
			for i = 1, 60 do
				local n, v = debug.getupvalue(cb.func, i)
				if not n then break end
				if n == 'S' then v.allowed = true; return true end
			end
		end
	end
end

Event.Register('onGameStart', function()
	local P, amalthea, thebe, station = Game.player, find('Amalthea'), find('Thebe'), find('Thebe Gas Refinery')
	if not (amalthea and thebe and station) then say('FAIL a body is missing'); say('done') return end
	P:SetInvulnerable(true)
	Game.SetTimeAcceleration('10000x', true)
	Timer:CallEvery(1, function()
		if ended then return true end
		if not flying then
			-- wait until the moons are close, then start beside Amalthea
			local d = amalthea:DistanceTo(thebe)
			if d < 1.5e8 and Game.GetTimeAcceleration() == '10000x' then Game.SetTimeAcceleration('1000x', true) end
			if d > 4.1e7 then return end
			flying = true
			P:SetInvulnerable(false)
			-- as heavy as Chris's ship was. A light ship also arrives with the old braking
			P:SetShipType('coronatrix')
			P:setprop('mass_cap', P.mass_cap + 60)
			P:UpdateEquipStats()
			say('mass %d t', P.staticMass)
			Space.PutShipIntoOrbit(P, amalthea)
			P:AIDockWith(station)
			if not letTheAIFly() then say('FAIL the state of the AI is not found') end
			Game.SetTimeAcceleration('100x')
			say('go: %.0f km from Thebe', P:DistanceTo(thebe) / 1000)
			return
		end
		local d, v = P:DistanceTo(thebe), P:GetVelocityRelTo(thebe)
		local now = Game.GetTimeAcceleration()
		if now ~= last then last = now; say('%s at %.0f km, %.0f m/s, %s', now, d / 1000, v:length(), tostring((Game.GetSlowedFor()))) end
		if now == '100x' and not away and P:DistanceTo(amalthea) > 3e6 then away = true; say('under way') end
		if now == '10x' and not back and d < 2e7 and d > 3e4 then
			-- fly away from it for a moment: the way is long again, so the old speed comes back
			back = P:GetVelocity()
			P:SetVelocity(back + thebe:GetVelocityRelTo(P) * 1.6)
			say('away again')
		elseif type(back) == 'userdata' and now == '100x' then
			P:SetVelocity(back)
			back = true
			say('fast again')
		end
		if back == true and now == '10x' then back = 'done'; say('slow again') end
		if back == 'done' and d < 4e4 and now ~= '10x' and now ~= '1x' then ended = true; say('FAIL %s at %.0f km, %.0f m/s', now, d / 1000, v:length()) end
		if d < 2e5 and away ~= 'near' and away ~= 'port' then away = 'near'; say('arrives at %.0f m/s', v:length()) end
		if away == 'near' and now == '1x' then away = 'port'; say('slow at the end, %.0f km', d / 1000); Game.SetTimeAcceleration('1000x') end
		-- the port is on the ground. A ship that does not brake while it turns flies past it, or into the ground
		if away == 'port' then
			local s = P:DistanceTo(station)
			local closing = P:GetVelocityRelTo(station):dot(station:GetPositionRelTo(P):normalized())
			if s < 14e3 and closing < -60 then ended = true; say('FAIL it flies past the port at %.0f m/s, %.1f km from it', -closing, s / 1000); say('done') end
			if P:GetHullPercent() < 100 then ended = true; say('FAIL the hull is at %.0f%%, %.1f km from the port', P:GetHullPercent(), s / 1000); say('done') end
			if P:GetFlightState() == 'DOCKED' then ended = true; say('docked, hull 100%%'); say('done') end
		end
	end)
end)
Event.Register('onPlayerShipLost', function(_, by) say('FAIL the ship is lost, by %s', by and by.label or '?'); say('done') end)
LUA

cd "$ROOT"
DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME" -sa=0,0,0,0,16 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[autopilot-arrival] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function until_log - Wait for a line of the game. The runner's time limit ends it
until_log() {
  until grep -Eq "ARRIVALTEST $1" "$LOG"; do
    ! grep -Eq 'ARRIVALTEST (FAIL|done)' "$LOG" || fail "no '$1'"
    kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
    sleep 0.2
  done
}

# Function ask - Send one request as the AI. Arguments: the method, and its arguments in JSON. All answers go to ai.txt
ask() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port token
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info"); token=$(sed -n 's/.*"token": *"\([^"]*\)".*/\1/p' "$info")
  ANSWER=$(curl -s -m 20 -H 'Content-Type: application/json' -H "X-Pioneer-Token: $token" -H 'User-Agent:' \
    -d "{\"client\":\"test\",\"method\":\"$1\",\"params\":$2${GAME_ID:+,\"game\":\"$GAME_ID\"},\"seen\":$SEEN}" "http://127.0.0.1:$port/rpc") || fail "$1: no answer"
  GAME_ID=$(sed -n 's/.*"game":"\([^"]*\)".*/\1/p' <<< "$ANSWER")
  # as the server does: news that the AI has had does not come again, and does not end the next wait
  local id; for id in $(grep -Eo '"id":[0-9]+' <<< "$ANSWER" | cut -d: -f2); do [ "$id" -le "$SEEN" ] || SEEN=$id; done
  echo "$ANSWER" >> "$HOME/ai.txt" # all of it: the news can stand at the end
  echo "$1 $2: ${ANSWER:0:900}"
}

# Function has - One of the AI's answers has this text
has() { grep -Eq "$1" "$HOME/ai.txt" || fail "the AI did not hear: $1"; }

GAME_ID=
SEEN=0
until_log 'under way'
# more than the time left allows, so that the autopilot slows time down for Thebe
ask time '{"acceleration":"10000x"}'
sleep 0.3
ask time '{"acceleration":"1000x","ignore_slowdown":"the test asks for it"}'
ask time '{"acceleration":"100x"}'
has '"ignored":"Thebe'
until_log 'away again'
ask status '{}';       has 'slowed time from 100x to 10x'
until_log 'fast again'
sleep 1
ask status '{}';       has 'no longer in the way. Time goes at 100x again'
until_log 'slow again'
# near the goal the AI cannot overrule it. When time is slow for the moon beside it, it can, but the goal keeps time slow
ask time '{"acceleration":"100x","ignore_slowdown":"the test asks again"}'
grep -Eq 'less than 5 minutes away|"ignored":"Thebe"' <<< "$ANSWER" || fail "the AI could overrule the slowdown for the goal"
ask status '{}';       has 'so time stays slow until it is there'
# an AI that waits must wake when time goes down to 1x near the goal. Other news can end a wait too, so wait again
for i in 1 2 3 4 5 6; do
  ask wait '{"max_s":15}'
  ! grep -q '"ended_because":"the autopilot slowed time to 1x"' <<< "$ANSWER" || break
done
has '"ended_because":"the autopilot slowed time to 1x"'
until_log done
grep 'ARRIVALTEST' "$LOG" | sed 's/^.*ARRIVALTEST/ /'
! grep -q 'ARRIVALTEST FAIL' "$LOG" || fail "the flight failed"
grep -q "ARRIVALTEST docked" "$LOG" || fail "the ship did not dock"
speed=$(sed -n 's/.*ARRIVALTEST arrives at \([0-9]*\) m.*/\1/p' "$LOG")
[ "${speed:-99999}" -lt 2000 ] || fail "too fast at 200 km: ${speed:-?} m/s. Before cs53 it was some 4,000"
grep -q 'AIBridge\] slowdown for Thebe.*the test asks for it' "$LOG" || fail "the AI's reason is not in the log"

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "the game reported an error"; fi
echo "The autopilot brakes in time for a moon and slows time down, the AI hears it, and may overrule it."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs53.
# 2026-12-31 - 1.0.1: 10x begins 4 minutes before the goal, no longer 5, so the check for it is nearer to Thebe. 1000x is allowed on the way now, so the AI asks for 10000x. Flying slowly is not enough any more for 100x so near the goal, so the ship flies away from it for a moment.
# 2026-12-31 - 1.0.2: 10x begins 2 minutes before the goal, so the checks for it are nearer to Thebe.
#-------------------------------------------------------------------------------------/
