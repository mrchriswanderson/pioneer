#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/show-in-system-map.sh
# Version: 1.0.0
# Changed: 2026-12-30 01:00:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs62 -- CustomCodeDoc/change-sets/cs62-show-in-system-map.md
#   Opens the menu of a planet, a moon, a station and the star in the system overview, in a hidden window, and chooses
#   "Show in System Map". The system map must show the body with its own icon in the middle, and the target must stay.
#   It answers for the player that the mouse is over the body, that the right button was used, and which entry was clicked.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 90 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/show-in-system-map.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
mkdir -p "$MODULES"
cat > "$MODULES/ShowInMapTest.lua" <<'LUA'
local Event, Game, Lang, Space = require 'Event', require 'Game', require 'Lang', require 'Space'
local ui = require 'pigui'
local Vector2 = _G.Vector2
local THING = require 'Engine'.GetEnumValue('ProjectableTypes', 'OBJECT')
local ENTRY = Lang.GetResource('ui-core').SHOW_IN_SYSTEM_MAP

local function say(...) print('MAPTEST ' .. string.format(...)) end

-- For one picture, the mouse is at this point and its right button was used. Then the entry of the menu is clicked once
local mouse, click
local real_pos, real_hovered, real_released, real_selectable = ui.getMousePos, ui.isWindowHovered, ui.isMouseReleased, ui.selectable
ui.getMousePos = function(...) return mouse or real_pos(...) end
ui.isWindowHovered = function(...) return mouse and true or real_hovered(...) end
ui.isMouseReleased = function(button, ...) if mouse then return button == 1 end return real_released(button, ...) end
ui.selectable = function(text, ...)
	local clicked = real_selectable(text, ...)
	if click and text == ENTRY then click = false ui.closeCurrentPopup() return true end
	return clicked
end

local target
local function group_of(name)
	for _, group in ipairs(Game.systemView:GetProjectedGrouped(Vector2(18, 18), 1e64)) do
		-- the ends of a body's orbit have icons with the same 'ref': they are not the body
		local object = group.mainObject
		if object.type == THING and object.ref and object.ref.name == name then return group end
	end
end
local function place(group) return Vector2(group.screenCoordinates.x, group.screenCoordinates.y) end

local names, name, step, since = { 'Europa', 'Earth', 'Gates Spaceport', 'Sol' }, 1, 'atlas', nil
local started = false
Event.Register('onGameStart', function() started = true end)
ui.registerModule('game', { id = 'show-in-map-test', draw = function()
	if not started or not names[name] then return end
	mouse = nil
	since = since or ui.getTime()
	if ui.getTime() - since < 1.5 then return end
	local n = names[name]
	if step == 'atlas' then
		if not target then
			for _, b in ipairs(Space.GetBodies()) do if b.label == 'Mars' then target = b end end
			Game.player:SetNavTarget(target)
		end
		Game.SetView('SystemView')
		Game.systemView:SetDisplayMode('Atlas')
		step = 'menu'
	elseif step == 'menu' then
		local group = group_of(n)
		if group then mouse = place(group) else say('FAIL %s is not in the overview', n) end
		click, step = true, 'map'
	elseif step == 'map' then
		local selected, group = Game.systemView:GetSelectedObject().ref, group_of(n)
		if click then say('FAIL %s: the menu has no entry for the system map', n) end
		if Game.systemView:GetDisplayMode() ~= 'Orrery' then say('FAIL %s: the system map is not open', n) end
		if not selected or selected.name ~= n then say('FAIL %s is not selected', n) end
		if not group then
			say('FAIL %s has no icon of its own on the map', n)
		else
			local off = (place(group) - Vector2(ui.screenWidth, ui.screenHeight) / 2):length()
			-- the map glides there in 60 pictures, which takes longer when the computer is busy
			if off > 5 and ui.getTime() - since < 8 then return end
			if off > 5 then say('FAIL %s is %.0f pixels from the middle', n, off) end
			say('%s: %.0f pixels from the middle after %.1f s, with %d things in its icon', n, off, ui.getTime() - since, group.objects and #group.objects or 1)
		end
		if Game.player:GetNavTarget() ~= target then say('FAIL the navigation target is another one') end
		name, step = name + 1, 'atlas'
		if not names[name] then say('ready') end
	end
	since = ui.getTime()
end })
LUA

cd "$ROOT"
"${PIONEER:-$ROOT/build/pioneer}" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 EnableAIBridge=0 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'MAPTEST ready' "$LOG"; do
  # An error opens a message and waits for a click.
  if grep -E "$ERRORS|MAPTEST FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[show-in-system-map] Error: the map does not show the body" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep MAPTEST "$LOG"
if grep -qE "$ERRORS|MAPTEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[show-in-system-map] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The menu of the system overview shows a planet, a moon, a station and the star in the system map, and leaves the target alone."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs62.
#-------------------------------------------------------------------------------------/
