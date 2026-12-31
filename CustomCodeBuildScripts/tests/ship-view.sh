#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ship-view.sh
# Version: 1.0.0
# Changed: 2026-12-30 03:52:55 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs76 -- CustomCodeDoc/change-sets/cs76-ship-view.md
#   Opens "Ships and parts" from the main menu, in a hidden window, and draws every ship with every one of its slots
#   selected, all engines and the landing gear. It fails on any error, when a slot has no name, when a weapon slot has
#   no place on the hull, when the starter ship's front gun has no pulse cannon on its list, when the gear does not
#   move, when no place of a slot changes sides while the ship turns, or when the tour stands still.
#   It clicks only the button in the main menu, with a stand-in for the mouse, and does not look at the picture.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 90 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/ship-view.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: |BOX '
mkdir -p "$MODULES"
cat > "$MODULES/ShipViewTest.lua" <<'LUA'
local ui = require 'pigui'
local ShipView = require 'pigui.modules.ship-view'

local function say(...) print('VIEWTEST ' .. string.format(...)) end

-- The button in the main menu answers once that somebody clicked on it
local press = true
local real_button = ui.button
ui.button = function(name, ...)
	local clicked = real_button(name, ...)
	if press and name == ShipView.label then press = false return true end
	return clicked
end

-- The names of the ships' slots that were drawn
local drawn = {}
local real_selectable = ui.selectable
ui.selectable = function(name, ...)
	drawn[name:match('##(.+)$') or name] = true
	return real_selectable(name, ...)
end

local slot, ship, count, marked = 0, 1, 0, 0
local sides, frames, since = {}, 0, nil

local function check_ship(s)
	local id = s.ships[s.current].id
	if #s.slots == 0 then say('FAIL %s has no slots', id) end
	if not s.spinner:hasAnimation('gear_down') then say('FAIL %s has no landing gear to move', id) end
	for _, entry in ipairs(s.slots) do
		count = count + 1
		if entry.marked then marked = marked + 1 end
		if type(entry.name) ~= 'string' or entry.name == '' then say('FAIL %s: slot %s has no name', id, entry.slot.id) end
		if entry.slot.type:match('^weapon') and not entry.marked then say('FAIL %s: %s has no place on the hull', id, entry.slot.id) end
		if not drawn[entry.slot.id] then say('FAIL %s: %s was not drawn', id, entry.slot.id) end
		if id == 'coronatrix' and entry.slot.id == 'laser_front_s2' then
			local found = false
			for _, card in ipairs(entry.parts) do found = found or card.equip:GetPrototype().id == 'laser.pulsecannon_1mw' end
			if not found then say('FAIL the pulse cannon is not on the list of the starter ship') end
		end
	end
	drawn = {}
end

local phase = 'open'
ui.registerModule('mainMenu', { id = 'ship-view-test', draw = function()
	local s = ShipView.state()
	if not s.spinner then return end
	local now = ui.getTime()
	since = since or now
	if phase == 'open' then
		say('open, with %d ships', #s.ships)
		ShipView.set { engines = 11, gearDown = true }
		ShipView.show(1)
		phase = 'ships'
	elseif phase == 'ships' then
		-- one slot in each frame
		slot = slot + 1
		if slot <= #s.slots then return ShipView.select(slot) end
		if slot == #s.slots + 1 then return end
		check_ship(s)
		slot, ship = 0, ship + 1
		if ship <= #s.ships then return ShipView.show(ship) end
		say('%d slots, %d with a place on the hull', count, marked)
		-- the last ship may have no slot with a place, so the turn is looked at on the starter ship
		for i, type in ipairs(s.ships) do
			if type.id == 'coronatrix' then ShipView.show(i) end
		end
		phase, since = 'turn', now
	elseif phase == 'turn' then
		-- the ship turns once in about six seconds
		for _, entry in ipairs(s.slots) do
			if entry.marked then sides[tostring(s.spinner:isTagInFront(entry.slot.tag))] = true end
		end
		if now - since < 7 then return end
		if s.gear ~= 1 then say('FAIL the landing gear is at %s', s.gear) end
		if not (sides['true'] and sides['false']) then say('FAIL no slot changed sides') end
		ShipView.set { gearDown = false, tour = true }
		ShipView.select(#s.slots)
		phase, since, ship = 'tour', now, s.current
	elseif phase == 'tour' and now - since > 4 then
		if s.current == ship then say('FAIL the tour does not go to the next ship') end
		if s.gear ~= 0 then say('FAIL the landing gear is not up: %s', s.gear) end
		ShipView.close()
		phase, since = 'closed', now
	elseif phase == 'closed' and now - since > 1 then
		phase = 'end'
		say('ready')
	end
end })
LUA

cd "$ROOT"
"$ROOT/build/pioneer" -game HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 EnableAIBridge=0 VSync=0 > "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'VIEWTEST ready' "$LOG"; do
  if grep -E "$ERRORS|VIEWTEST FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[ship-view] Error: the view does not work" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep VIEWTEST "$LOG"
if grep -qE "$ERRORS|VIEWTEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[ship-view] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The view shows every ship with every slot, the engines, the landing gear and the tour."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs76.
#-------------------------------------------------------------------------------------/
