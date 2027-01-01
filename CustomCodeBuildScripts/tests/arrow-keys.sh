#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/arrow-keys.sh
# Version: 1.1.2
# Changed: 2027-01-01 02:55:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs80 -- CustomCodeDoc/change-sets/cs80-arrow-keys.md
#   Presses the arrow keys and the number pad in a hidden window: in the outside view, on the system map, on the flat system
#   overview and on the sector map. The arrow keys must turn or move the picture the way the held middle mouse button does.
#   On both maps, that is the opposite of the number pad. With Shift or Ctrl, up and down must zoom and not turn.
#   + and - of the number pad must zoom the system map. In the cockpit view, and while the player types in a text field,
#   the arrow keys must do nothing.
#   A small library in the game presses the keys, through SDL, because a hidden window gets none from the keyboard.
#   At the end, Shift with right or left must go through the views in the order of the buttons (cs86), docked and in flight.
#   ONLY_VIEWS=1 does only that.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 300 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/arrow-keys.txt"
USER_DIR="$HOME/Library/Application Support/Pioneer"
MODULES="$USER_DIR/data/modules"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
mkdir -p "$MODULES"

# Reads the game's own log, and presses or lets go of the key in each new line "ARROWTEST key <1 or 0> <code>"
cat > "$HOME/keys.c" <<'C'
#include <SDL.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static void *keys(void *path)
{
	char line[1024];
	FILE *log = fopen(path, "r");
	if (!log) return NULL;
	for (;;) {
		long at = ftell(log);
		int down, code;
		if (!fgets(line, sizeof line, log) || !strchr(line, '\n')) {
			clearerr(log);
			fseek(log, at, SEEK_SET);
			usleep(5000);
			continue;
		}
		char *found = strstr(line, "ARROWTEST key ");
		if (!found || sscanf(found, "ARROWTEST key %d %d", &down, &code) != 2) continue;
		SDL_Event event;
		memset(&event, 0, sizeof event);
		event.type = down ? SDL_KEYDOWN : SDL_KEYUP;
		event.key.state = down ? SDL_PRESSED : SDL_RELEASED;
		event.key.keysym.sym = code;
		event.key.keysym.scancode = SDL_GetScancodeFromKey(code);
		SDL_PushEvent(&event);
	}
}
__attribute__((constructor)) static void start(void)
{
	pthread_t thread;
	char *path = getenv("ARROWTEST_LOG");
	if (path) pthread_create(&thread, NULL, keys, path);
}
C
# shellcheck disable=SC2046
cc -dynamiclib -undefined dynamic_lookup $(pkg-config --cflags sdl2) -o "$HOME/keys.dylib" "$HOME/keys.c"

cat > "$MODULES/ArrowKeysTest.lua" <<'LUA'
local Engine, Event, Game = require 'Engine', require 'Event', require 'Game'
local ui = require 'pigui'
local Vector2, Vector3 = _G.Vector2, _G.Vector3
local THING = Engine.GetEnumValue('ProjectableTypes', 'OBJECT')

local function say(...) print('ARROWTEST ' .. string.format(...)) end

local LEFT, RIGHT, UP, DOWN = 1073741904, 1073741903, 1073741906, 1073741905
local PAD_DOWN, PAD_PLUS, PAD_MINUS = 1073741914, 1073741911, 1073741910
-- a key, and its key of the number pad when that is pressed too
local KEYS = { { 'left', LEFT, 1073741916 }, { 'right', RIGHT, 1073741918 }, { 'up', UP, 1073741920 }, { 'down', DOWN, PAD_DOWN } }
local ALONE = { { 'left', LEFT }, { 'right', RIGHT }, { 'up', UP }, { 'down', DOWN } }
local LSHIFT, RSHIFT, LCTRL = 1073742049, 1073742053, 1073742048
local ZOOM = { { 'in-shift', UP, hold = LSHIFT }, { 'out-shift', DOWN, hold = LSHIFT }, { 'in-ctrl', UP, hold = LCTRL }, { 'out-ctrl', DOWN, hold = LCTRL },
	{ 'in-right-shift', UP, hold = RSHIFT } }

local function shipForward()
	local p = Engine.ShipSpaceToScreenSpace(Vector3(0, 0, -1))
	return p.x, p.y
end
local function planet()
	for _, group in ipairs(Game.systemView:GetProjectedGrouped(Vector2(1, 1), 1e64)) do
		local object = group.mainObject
		if object.type == THING and object.ref and object.ref.name == 'Neptune' then
			return group.screenCoordinates.x, group.screenCoordinates.y
		end
	end
	say('FAIL Neptune is not on the map')
	return 0, 0
end

local function inMap(mode)
	return function()
		Game.SetView('SystemView')
		Game.systemView:SetDisplayMode(mode)
		Game.systemView:ResetViewpoint()
	end
end
local function howFar() return math.log(Game.systemView:GetZoom()) * 100, 0 end
-- where the planet is from the middle: the direction in degrees stays when the map only zooms
local function howFarAndWhere()
	local px, py = planet()
	return howFar(), math.deg(math.atan2(py - ui.screenHeight / 2, px - ui.screenWidth / 2))
end

local typing = false
local function outside() Game.SetView('WorldView') Game.SetWorldCamType('external') end
local function sector() Game.SetView('SectorView') Game.sectorView:GetMap():ResetView() end
-- Scripts cannot read how the sector map is turned, nor how far away the outside camera is: 'saves' reads it in saved games
local views = {
	{ name = 'outside', keys = KEYS, open = outside, look = shipForward },
	{ name = 'outside-zoom', keys = ZOOM, saves = true, open = outside },
	{ name = 'cockpit', keys = ALONE, open = function() Game.SetView('WorldView') Game.SetWorldCamType('internal') end, look = shipForward },
	{ name = 'typing', keys = ALONE, open = function() outside() typing = true end, look = shipForward },
	{ name = 'system-map', keys = KEYS, open = function() typing = false inMap('Orrery')() end, look = planet },
	{ name = 'system-zoom', keys = ZOOM, open = inMap('Orrery'), look = howFarAndWhere },
	{ name = 'pad-zoom', keys = { { 'in', PAD_PLUS }, { 'out', PAD_MINUS } }, open = inMap('Orrery'), look = howFar },
	{ name = 'overview', keys = ALONE, open = inMap('Atlas'), look = planet },
	{ name = 'overview-zoom', keys = ZOOM, open = inMap('Atlas'), look = howFar },
	{ name = 'sector-map', keys = KEYS, saves = true, open = sector },
	{ name = 'sector-zoom', keys = ZOOM, saves = true, open = sector },
}

-- cs86: Shift with right or left goes through the views
local FORTH = { 'external', 'sidereal', 'InfoView', 'StationView', 'SectorView', 'Orrery', 'Atlas', 'internal' }
local BACK = { 'Atlas', 'Orrery', 'SectorView', 'StationView', 'InfoView', 'sidereal', 'external', 'internal' }
local walks = {
	{ name = 'docked', code = RIGHT, hold = LSHIFT, FORTH },
	{ name = 'docked', code = LEFT, hold = RSHIFT, BACK },
	{ name = 'docked-typing', code = RIGHT, hold = LSHIFT, { 'internal' }, typing = true },
	{ name = 'in-flight', code = RIGHT, hold = RSHIFT, { 'external', 'sidereal', 'InfoView', 'SectorView' }, flying = true },
	{ name = 'in-flight', code = LEFT, hold = LSHIFT, { 'InfoView', 'sidereal' }, flying = true },
}
local walk, stop, walk_step, walk_since = ONLY_VIEWS, 1, 'start', nil
local function where()
	local name = Game.CurrentView()
	return name == 'WorldView' and Game.GetWorldCamType() or name == 'SystemView' and Game.systemView:GetDisplayMode() or name
end
local function walkOn()
	local w = walks[walk]
	if not w then return end
	walk_since = walk_since or ui.getTime()
	local waited = ui.getTime() - walk_since
	if walk_step == 'start' then
		typing = w.typing or false
		if walk == 1 then Game.SetView('WorldView') Game.SetWorldCamType('internal') end
		if w.flying and Game.player:IsDocked() and not Game.player:Undock() then return end
		walk_step = 'press'
	elseif walk_step == 'press' and waited > 0.5 then
		if w.flying and Game.player:IsDocked() then return end
		say('key 1 %d', w.hold)
		say('key 1 %d', w.code)
		walk_step = 'release'
	elseif walk_step == 'release' and waited > 0.2 then
		say('key 0 %d', w.code)
		say('key 0 %d', w.hold)
		walk_step = 'look'
	elseif walk_step == 'look' and waited > 0.3 then
		local name, want = where(), w[1][stop]
		say('%s view %s: %s, should be %s', name == want and 'good' or 'FAIL', w.name, name, want)
		stop, walk_step = stop + 1, 'press'
		if not w[1][stop] then walk, stop, walk_step = walk + 1, 1, 'start' end
		if not walks[walk] then typing = false say('ready') end
	else
		return
	end
	walk_since = ui.getTime()
end

local tilt
local v, k, pad, step, since, x, y = 1, 1, 1, 'open', nil, 0, 0
local text, started = '', false
Event.Register('onGameStart', function() started = true end)
ui.registerModule('game', { id = 'arrow-keys-test', draw = function()
	if typing then
		ui.window('arrow-keys-test', {}, function()
			ui.setKeyboardFocusHere()
			text = ui.inputText('##arrow-keys-test', text, {})
		end)
	end
	if not started then return end
	if walk then walkOn() return end
	local view = views[v]
	since = since or ui.getTime()
	local waited = ui.getTime() - since
	local keys = view.keys
	local key = keys[k]
	local code = key[pad + 1]
	local which = view.name .. '=' .. key[1] .. '=' .. (pad == 1 and 'arrow' or 'pad')
	if step == 'open' then
		view.open()
		-- some views start at a limit, so they first go a little away from it
		tilt = nil
		if view.keys == KEYS and (key[1] == 'up' or key[1] == 'down') then tilt = PAD_DOWN end
		if view.name == 'overview-zoom' and key[2] == DOWN then tilt = PAD_PLUS end
		step = tilt and 'tilt' or 'press'
	elseif step == 'tilt' and waited > 0.8 then
		say('key 1 %d', tilt)
		step = 'tilted'
	-- the sector map turns so fast that half a second leads to its other limit, and then it does not move any more
	elseif step == 'tilted' and waited > (view.name == 'sector-map' and 0.2 or 0.5) then
		say('key 0 %d', tilt)
		step = 'press'
	elseif step == 'press' and waited > 0.8 then
		if view.saves then Game.SaveGame('before=' .. which) else x, y = view.look() end
		if key.hold then say('key 1 %d', key.hold) end
		say('key 1 %d', code)
		step = 'release'
	elseif step == 'release' and waited > 0.3 then
		say('key 0 %d', code)
		if key.hold then say('key 0 %d', key.hold) end
		step = 'look'
	elseif step == 'look' and waited > 0.8 then
		if view.saves then
			Game.SaveGame('after=' .. which)
		else
			local x2, y2 = view.look()
			say('moved %s=%.1f=%.1f', which, x2 - x, y2 - y)
		end
		step, pad = 'open', pad + 1
		if not key[pad + 1] then pad, k = 1, k + 1 end
		if k > #keys then k, v = 1, v + 1 end
		if not views[v] then walk = 1 end
	else
		return
	end
	since = ui.getTime()
end })
LUA

sed -i '' "s/= ONLY_VIEWS,/= ${ONLY_VIEWS:-nil},/" "$MODULES/ArrowKeysTest.lua"

cd "$ROOT"
: > "$LOG"
ARROWTEST_LOG="$LOG" DYLD_INSERT_LIBRARIES="$HOME/keys.dylib" "${PIONEER:-$ROOT/build/pioneer}" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 EnableAIBridge=0 HeadtrackingPort=0 EnableJoystick=0 VSync=0 >> "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'ARROWTEST ready' "$LOG"; do
  # An error opens a message and waits for a click.
  if grep -E "$ERRORS|ARROWTEST FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[arrow-keys] Error: the game did not get to the end" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || { echo "[arrow-keys] Error: the game ended with exit status $status" >&2; exit 1; }

grep -o 'ARROWTEST good view .*' "$LOG"
[ "$(grep -c 'ARROWTEST good view' "$LOG")" -eq 23 ] || { echo "[arrow-keys] Error: not every view was tried" >&2; exit 1; }
if [ -n "${ONLY_VIEWS:-}" ]; then echo "Shift with right or left goes through the views."; exit 0; fi
grep -o 'ARROWTEST moved .*' "$LOG" > "$HOME/moved.txt"
for save in "$USER_DIR/savefiles/"before=* "$USER_DIR/savefiles/"after=*; do
  name=$(basename "$save")
  "$ROOT/build/savegamedump" "$name" "$name.json" > "$HOME/dump.txt" 2>&1 || { cat "$HOME/dump.txt"; exit 1; }
done
cat > "$HOME/compare.py" <<'PY'
import json, math, sys
from pathlib import Path

def find(node, key):
    if isinstance(node, dict):
        if key in node: return node[key]
        node = list(node.values())
    if isinstance(node, list):
        for child in node:
            found = find(child, key)
            if found is not None: return found

bad = 0
def check(good, *text):
    global bad
    bad += not good
    print('PASS' if good else 'FAIL', *text)

moved, zoomed = {}, {}
for line in open(sys.argv[1]):
    view, key, pair, x, y = line.split(' ', 2)[2].strip().split('=')
    (zoomed if view.endswith('-zoom') else moved)[view, key, pair] = float(x), float(y)
for file in Path(sys.argv[2]).glob('before=*.json'):
    _, view, key, pair = file.stem.split('=')
    part = 'external' if view.startswith('outside') else 'sector_map'
    old, new = (find(json.loads(f.read_text()), part) for f in (file, file.with_name(file.name.replace('before', 'after', 1))))
    if view == 'sector-map': moved[view, key, pair] = new['rot_z'] - old['rot_z'], new['rot_x'] - old['rot_x']
    elif view == 'sector-zoom': zoomed[view, key, pair] = math.log(new['zoom'] / old['zoom']) * 100, abs(new['rot_z'] - old['rot_z']) + abs(new['rot_x'] - old['rot_x'])
    else: zoomed[view, key, pair] = math.log(new['dist'] / old['dist']) * 100, math.degrees(abs(new['rot_y'] - old['rot_y']) + abs(new['rot_x'] - old['rot_x']))

for (view, key, pair), arrow in moved.items():
    if pair != 'arrow': continue
    size = math.hypot(*arrow)
    if view in ('cockpit', 'typing'):
        check(size < 0.5, view, key, arrow, 'should stay')
    elif view == 'overview':
        way = {'left': (-1, 0), 'right': (1, 0), 'up': (0, -1), 'down': (0, 1)}[key]
        check(size > 1 and arrow[0] * way[0] + arrow[1] * way[1] > 0.9 * size, view, key, arrow, 'should go the way of the arrow')
    else:
        pad = moved[view, key, 'pad']
        other = math.hypot(*pad)
        same = (arrow[0] * pad[0] + arrow[1] * pad[1]) / (size * other or 1)
        if view != 'outside': same = -same # the arrow keys go with the mouse, and the number pad of the original does not
        # The sector map turns by a step of half a degree per picture, not per second, so there only the direction counts.
        # On a busy Mac that can be two pictures. At the map's limit it is less than a hundredth
        check(min(size, other) > (0.2 if view == 'sector-map' else 1) and same > 0.9 and (view == 'sector-map' or 0.5 < size / other < 2),
              view, key, arrow, 'should be like' if view == 'outside' else 'should be the opposite of', pad)
for view in 'outside', 'system-map', 'sector-map':
    for a, b in ('left', 'right'), ('up', 'down'):
        p, q = moved[view, a, 'arrow'], moved[view, b, 'arrow']
        check(p[0] * q[0] + p[1] * q[1] < 0, view, a, 'and', b, 'go opposite ways')
for (view, key, pair), (far, turn) in zoomed.items():
    turn = abs((turn + 180) % 360 - 180)
    check((far < -1 if key.startswith('in') else far > 1) and turn < 1, view, key, f'changes the distance by {far:.0f} % (log) and turns by {turn:.2f} degrees')
check(len(moved) == 36 and len(zoomed) == 22, len(moved), 'turns and', len(zoomed), 'zooms were measured')
sys.exit(bad > 0)
PY
python3 -I "$HOME/compare.py" "$HOME/moved.txt" "$USER_DIR/savefiles" || { echo "[arrow-keys] Error: see the FAIL lines" >&2; exit 1; }
if grep -E "$ERRORS|ARROWTEST FAIL" "$LOG"; then exit 1; fi
echo "The arrow keys turn and move the views as the mouse does, zoom with Shift or Ctrl, and do nothing in the cockpit or while typing."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs80.
# 2026-12-31 - 1.1.0: Also the views (cs86), and ONLY_VIEWS.
# 2027-01-01 - 1.1.1: The sector map no longer starts at its limit, where it cannot turn.
# 2027-01-01 - 1.1.2: On the sector map, two pictures of a busy Mac are enough.
#-------------------------------------------------------------------------------------/
