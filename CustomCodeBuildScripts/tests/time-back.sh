#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/time-back.sh
# Version: 1.0.0
# Changed: 2027-01-01 04:45:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md, issue 480 (B-428)
#   On autopilot at 10000x, until the autopilot slows time down to 1000x by itself. Right after that time is set to 1x, as the
#   player, the AI or a script does, and then 1000x is asked for again. It must run at 1000x in less than 2 real seconds,
#   and not only after 3000 seconds of game time at 1x.
#   BACK_ROOT names another copy of the game to test. Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 400 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

GAME_ROOT="${BACK_ROOT:-$ROOT}"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
mkdir -p "$MODULES"

# An error of the game opens a box and waits for a click. In this test the box is a line in the log.
cat > "$HOME/boxes.c" <<'C'
#include <stdio.h>
#include <stdint.h>
int SDL_ShowSimpleMessageBox(uint32_t flags, const char *title, const char *message, void *window);
static int to_log(uint32_t flags, const char *title, const char *message, void *window)
{
	printf("BOX %s: %s\n", title, message);
	fflush(stdout);
	return 0;
}
__attribute__((used, section("__DATA,__interpose"))) static struct { const void *new_one, *old_one; } boxes = { (const void *)to_log, (const void *)SDL_ShowSimpleMessageBox };
C
cc -dynamiclib -undefined dynamic_lookup -o "$HOME/boxes.dylib" "$HOME/boxes.c"

cat > "$MODULES/TimeBackTest.lua" <<'LUA'
local Engine, Event, Game = require 'Engine', require 'Event', require 'Game'
local Space, Timer = require 'Space', require 'Timer'

local function say(...) print('BACKTEST ' .. string.format(...)) end

Event.Register('onGameStart', function()
	local P, stage, since, before, slowedAt = Game.player, 'start', 0, nil, 0
	local goal, from
	P:SetInvulnerable(true)
	for _, b in ipairs(Space.GetBodies('Planet')) do
		if b.label == 'Jupiter' then goal = b elseif b.label == 'Earth' then from = b end
	end
	if not goal or not from then say('FAIL no Jupiter or no Earth') say('done') return end
	Timer:CallEvery(0.01, function()
		P:SetFuelPercent(100)
		local now = Game.GetTimeAcceleration()
		if stage == 'start' then
			Space.PutShipIntoOrbit(P, from)
			P:AIFlyTo(goal)
			stage = 'flies'
		elseif stage == 'flies' then
			if Game.GetRequestedTimeAcceleration() ~= '10000x' then Game.SetTimeAcceleration('10000x') end
			if before == '10000x' and now == '1000x' then
				slowedAt = Game.time
				say('slowed from 10000x to 1000x for %s', tostring((Game.GetSlowedFor())))
				Game.SetTimeAcceleration('1x')
				stage, since = 'slow', Engine.ticks
			end
		elseif stage == 'slow' and now == '1x' and Engine.ticks - since > 500 then
			Game.SetTimeAcceleration('1000x')
			stage, since = 'back', Engine.ticks
		elseif stage == 'back' then
			if now == '1000x' then
				say('ok time runs at 1000x again, %d ms after it was asked for, %.0f s of game time after the slowdown', Engine.ticks - since, Game.time - slowedAt)
				say('done') return true
			elseif Engine.ticks - since > 2000 then
				say('FAIL 1000x is asked for, and time runs at %s after 2 seconds, because of %s', now, tostring((Game.GetSlowedFor())))
				say('done') return true
			end
		end
		before = now
	end)
end)
LUA

LOG="$HOME/time-back.txt"
cd "$GAME_ROOT"
DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$GAME_ROOT/build/pioneer" -sa=0,0,0,0,16 EnableAIBridge=0 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
trap 'kill -KILL "$game" 2>/dev/null || true' EXIT
start=$SECONDS
until grep -q 'BACKTEST done' "$LOG"; do
  kill -0 "$game" 2>/dev/null || { tail -n 20 "$LOG"; echo "[time-back] Error: the game stopped by itself" >&2; exit 1; }
  [ $((SECONDS - start)) -lt 380 ] || { tail -n 20 "$LOG"; echo "[time-back] Error: nothing came of it in 380 seconds" >&2; exit 1; }
  sleep 0.2
done
grep 'BACKTEST' "$LOG" | sed 's/^.*BACKTEST/ /'
if grep -q 'BACKTEST FAIL\|^BOX\|[.]lua:[0-9]*: ' "$LOG"; then
  grep '^BOX\|[.]lua:[0-9]*: ' "$LOG" | head -5 || true
  echo "[time-back] Error: see above" >&2
  exit 1
fi
[ "$(grep -c 'BACKTEST ok' "$LOG")" -eq 1 ] || { echo "[time-back] Error: the check was not reached" >&2; exit 1; }
