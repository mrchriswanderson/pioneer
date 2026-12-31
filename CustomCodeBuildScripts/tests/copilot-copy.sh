#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/copilot-copy.sh
# Version: 1.0.0
# Changed: 2026-12-31 09:41:35 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs82 -- CustomCodeDoc/change-sets/cs82-copilot-copy.md
#   In a hidden game, the panel of the AI copilot draws what the player wrote in green, and the AI's words in another
#   color. The newest message is in sight, but nothing scrolls while text is selected. An order of 4,000 letters is sent with the button and reaches the AI whole. 'Copy all' copies every message.
#   The clipboard is a stand-in, so the one of the computer is never read or changed. The mouse, the keys and the lines
#   are tested without a game: src/test/TestSelectableText.cpp.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 90 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/copilot-copy.txt"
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

cat > "$USER_FOLDER/data/modules/CopyTest.lua" <<'LUA'
local Event = require 'Event'
local ui = require 'pigui'
local function say(...) print('COPYTEST ' .. string.format(...)) end
local ORDER = 'order ' .. string.rep('x', 4000) .. ' end'

local real = { button = ui.button, input = ui.inputText, text = ui.selectableText }
local press, typed, texts, tints, copied
local top, scroll, height, view, selecting -- of the messages
ui.setClipboardText = function(text) copied = text end
ui.button = function(name, ...)
	local clicked = real.button(name, ...)
	if press and name == press then press = nil return true end
	return clicked
end
ui.inputText = function(id, text, ...)
	local new, entered = real.input(id, text, ...)
	if id == '##aicopilot' and typed then
		new, typed = real.input('##copytest', typed, {}), nil -- through the real field, which must not cut it
		press = 'Send'
	end
	return new, entered
end
ui.selectableText = function(id, t, c)
	texts, tints = t, c
	local start = ui.getCursorScreenPos().y
	scroll, view = ui.getScrollY(), ui.getContentRegion().y
	local real_selecting = real.text(id, t, c)
	height = ui.getCursorScreenPos().y - start
	return selecting or real_selecting
end

local started, step, since = false, 0, 0
Event.Register('onGameStart', function() started = true end)
ui.registerModule('game', { id = 'copy-test', draw = function()
	if not started or not texts then return end
	since = since + 1
	if since < 20 then return end
	since = 0
	if step == 0 then typed = ORDER
	elseif step == 1 then
		if texts[#texts] ~= 'You: ' .. ORDER then say('FAIL the last message is %s', texts[#texts]:sub(1, 60)) end
		say('sent')
	elseif step == 2 then -- until the AI has answered
		if texts[#texts] ~= 'AI: aye' then return end
		local you, ai = tints[#tints - 1], tints[#tints]
		if not (you.g > you.r and you.g > you.b) then say('FAIL the player is not green: %s', tostring(you)) end
		if ai.g > ai.r + 10 then say('FAIL the AI is green: %s', tostring(ai)) end
		press = 'Copy all'
	elseif step == 3 then
		if copied ~= table.concat(texts, '\n') or not copied:find('AI: aye', 1, true) then say('FAIL not everything was copied') end
		-- 4,000 letters fill many lines, so the newest message is only seen when the panel has scrolled down to it
		if scroll < height - view - 12 or scroll == 0 then say('FAIL the newest message is not in sight: %d of %d', scroll, height) end
		selecting, top = true, scroll
		say('selecting')
	elseif step == 4 then -- until the AI has written again
		if texts[#texts] ~= 'AI: more' then return end
		if scroll ~= top then say('FAIL the panel scrolls while text is selected') end
		selecting = false
	elseif step == 5 then
		if scroll <= top then say('FAIL the panel does not go to the newest message after the selection') end
		say('ready')
	else return end
	step = step + 1
end })
LUA

cd "$ROOT"
DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "$ROOT/build/pioneer" -sa=0,0,0,0,16 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[copilot-copy] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function until_log - Wait for a line of the game. The runner's time limit ends it
until_log() { until grep -q "COPYTEST $1" "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; sleep 0.2; done; }

# Function ask - Send one request as the AI. Arguments: the method, and its arguments in JSON
ask() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port token
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info"); token=$(sed -n 's/.*"token": *"\([^"]*\)".*/\1/p' "$info")
  ANSWER=$(curl -s -m 20 -H 'Content-Type: application/json' -H "X-Pioneer-Token: $token" -H 'User-Agent:' \
    -d "{\"client\":\"test\",\"method\":\"$1\",\"params\":$2${GAME_ID:+,\"game\":\"$GAME_ID\"}}" "http://127.0.0.1:$port/rpc") || fail "$1: no answer"
  GAME_ID=$(sed -n 's/.*"game":"\([^"]*\)".*/\1/p' <<< "$ANSWER")
  echo "$1 $2: ${ANSWER:0:700}"
}

GAME_ID=
until_log sent
ask wait '{"max_s":5}'
grep -Eq '"text":"order x{200,} end"' <<< "$ANSWER" && [ "$(grep -o 'order x* end' <<< "$ANSWER" | head -n 1 | tr -cd x | wc -c)" -eq 4000 ] || fail "the AI did not get the whole order"
ask say '{"text":"aye"}'
until_log selecting
ask say '{"text":"more"}'
until_log ready
grep COPYTEST "$LOG"
! grep -q 'COPYTEST FAIL' "$LOG" || fail "the panel is wrong"

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "the game reported an error"; fi
echo "The player's words are green, a long order arrives whole, and all messages can be copied."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs82.
#-------------------------------------------------------------------------------------/
