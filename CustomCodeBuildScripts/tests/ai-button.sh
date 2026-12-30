#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ai-button.sh
# Version: 1.0.0
# Changed: 2026-12-30 09:50:30 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs55 -- CustomCodeDoc/change-sets/cs55-ai-button.md
#   The button with the brain hides and shows the window of the AI copilot, in a hidden window:
#   on the station screen, the ship's information, the system map, its atlas, the galaxy map and
#   the flight screen. A folded window comes back folded. The button has a mark when the AI has
#   written or asked something and the window is hidden or folded. The choice is in config.ini.
#   It does not use the mouse, and does not look at the picture.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 90 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/ai-button.txt"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: |BOX '
mkdir -p "$USER_FOLDER/data/modules"
cat > "$USER_FOLDER/data/modules/AiButtonTest.lua" <<'LUA'
local Event, Game, PlayerState = require 'Event', require 'Game', require 'PlayerState'
local ui = require 'pigui'
local AiButton = require 'pigui.modules.ai-button'

local function say(...) print('BUTTONTEST ' .. string.format(...)) end

-- The game draws the button, and here it answers that somebody clicked on it
local press, buttons, tooltip = false, 0, nil
local real_button = ui.button
ui.button = function(label, size, variant, tip, ...)
	local clicked = real_button(label, size, variant, tip, ...)
	if label ~= '##ai-button' then return clicked end
	buttons, tooltip = buttons + 1, tip
	if press then press = false return true end
	return clicked
end

-- Was the copilot's window drawn, and its inside, which a folded window does not have?
local window, inside, fold = false, false, nil
local real_window = ui.window
ui.window = function(name, params, fun)
	if name ~= 'AI copilot' then return real_window(name, params, fun) end
	window = true
	if fold ~= nil then ui.setNextWindowCollapsed(fold) fold = nil end
	return real_window(name, params, function() inside = true fun() end)
end

local function map(mode) return function() Game.SetView('SystemView') Game.systemView:SetDisplayMode(mode) end end
local function view(name) return function() Game.SetView(name) end end
local function click() press = true end

-- What to do, and then: is the window there, and its inside? kind: the mark on the button
local steps = {}
local function step(name, act, want) want.name, want.act = name, act; steps[#steps + 1] = want end
for _, screen in ipairs { { 'station', view 'StationView' }, { 'ship information', view 'InfoView' }, { 'system map', map 'Orrery' }, { 'atlas', map 'Atlas' }, { 'galaxy map', view 'SectorView' }, { 'flight', view 'WorldView' } } do
	step(screen[1], screen[2], { window = true, inside = true })
	step(screen[1] .. ', click', click, { window = false })
	step(screen[1] .. ', second click', click, { window = true, inside = true })
end
step('folded', function() fold = true end, { window = true, inside = false })
step('folded, click', click, { window = false })
step('folded, second click', click, { window = true, inside = false })
step('the AI writes', nil, { window = true, inside = false, kind = 'message', ask = true })
step('unfolded', function() fold = false end, { window = true, inside = true })
step('hidden after reading', click, { window = false })
step('the AI asks', nil, { window = false, kind = 'question', ask = true })
step('hidden on another screen', view 'SectorView', { window = false, kind = 'question' })

local at, since, started = 1, nil, false
Event.Register('onGameStart', function()
	PlayerState.AddMoney(1000) -- a game that starts by command has no money, and the AI asks only about what the player can pay
	started = true
end)
ui.registerModule('game', { id = 'ai-button-test', draw = function()
	local s = steps[at]
	if not started or not s then return end
	local now = ui.getTime()
	if not since then
		since = now
		if s.act then s.act() end
		if s.ask then say('ask %s', s.kind) end
	end
	local kind = AiButton.news()
	if s.ask and kind ~= s.kind then -- the script outside sends it. Its time limit ends this
		window, inside, buttons = false, false, 0
		since = now
		return
	end
	if now - since < 0.4 then -- the maps need some frames before they draw their buttons
		window, inside, buttons = false, false, 0
	elseif now - since > 0.8 then
		if buttons == 0 then say('FAIL %s: no button', s.name) end
		if window ~= s.window then say('FAIL %s: the window is %s', s.name, window and 'there' or 'not there') end
		if inside ~= (s.inside or false) then say('FAIL %s: the inside of the window is %s', s.name, inside and 'there' or 'not there') end
		if kind ~= s.kind then say('FAIL %s: the mark is %s', s.name, tostring(kind)) end
		if (tooltip or ''):find('^' .. (s.window and 'Hide' or 'Show')) == nil then say('FAIL %s: the tooltip is %s', s.name, tostring(tooltip)) end
		say('checked: %s', s.name)
		at, since = at + 1, nil
		window, inside, buttons = false, false, 0
		if not steps[at] then say('ready') end
	end
end })
LUA

cd "$ROOT"
"$ROOT/build/pioneer" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[ai-button] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function until_log - Wait for a line of the test. The runner's time limit ends it
until_log() {
  until grep -q "BUTTONTEST $1" "$LOG"; do
    if grep -E "$ERRORS|BUTTONTEST FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then fail "the button does not work"; fi
    sleep 0.2
  done
}

# Function ask - Send one request as the AI. Arguments: the method, and its arguments in JSON
ask() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port answer
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info")
  sed -n 's/.*"token": *"\([^"]*\)".*/X-Pioneer-Token: \1/p' "$info" > "$HOME/token"
  answer=$(curl -s -m 20 -H 'Content-Type: application/json' -H "@$HOME/token" -H 'User-Agent:' \
    -d "{\"client\":\"test\",\"method\":\"$1\",\"params\":$2${GAME_ID:+,\"game\":\"$GAME_ID\"}}" "http://127.0.0.1:$port/rpc") || fail "$1: no answer"
  GAME_ID=$(sed -n 's/.*"game":"\([^"]*\)".*/\1/p' <<< "$answer")
  echo "$1: ${answer:0:300}"
  grep -q '"ok":true' <<< "$answer" || fail "$1: refused"
}

GAME_ID=
until_log 'ask message'
ask status '{}'
ask say '{"text":"Hello"}'
until_log 'ask question'
ask deal '{"action":"buy","name":"hydrogen","amount":1}' # The player has not set a limit, so the AI has to ask
until_log ready
grep -q '^AICopilotPanelHidden=1$' "$USER_FOLDER/config.ini" || fail "config.ini does not keep the choice"
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep BUTTONTEST "$LOG"
if grep -qE "$ERRORS|BUTTONTEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[ai-button] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The button hides and shows the copilot's window on six screens, folded or not, and has a mark when the AI waits."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs55.
#-------------------------------------------------------------------------------------/
