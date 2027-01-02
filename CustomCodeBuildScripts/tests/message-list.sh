#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/message-list.sh
# Version: 1.1.0
# Changed: 2027-01-01 04:30:07 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs94 -- CustomCodeDoc/change-sets/cs94-message-list.md
#   The list of messages shows the date, the place and the time, and the button how many are not read. In a hidden window: messages
#   come, the short list shows their time, the number is right, and is still right after the game was saved and loaded. Then the list
#   is opened: the date and the place stand above the messages, a message without a place has only the date, and the number goes away.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/message-list.txt"
mkdir -p "$USER_FOLDER/data/modules"
cat > "$USER_FOLDER/data/modules/ListTest.lua" <<'LUA'
local Comms, Event, Format, Game = require 'Comms', require 'Event', require 'Format', require 'Game'
local ui = require 'pigui'
local gameView = require 'pigui.views.game'
local MessageList = require 'pigui.modules.message-list'

local function say(...) print('LISTTEST ' .. string.format(...)) end
local function expect(ok, ...) if not ok then say('FAIL ' .. string.format(...)) end end

-- What is drawn in a frame
local words, styled = {}, {}
local textColored, addStyledText = ui.textColored, ui.addStyledText
ui.textColored = function(color, text, ...) table.insert(words, text) return textColored(color, text, ...) end
ui.addStyledText = function(pos, h, v, text, ...) table.insert(styled, text) return addStyledText(pos, h, v, text, ...) end
local function at(list, text) for i, w in ipairs(list) do if w == text then return i end end end

local loaded, phase, since = false, nil, 0
local function go(name) phase, since = name, ui.getTime() end
local function line(text) for _, l in ipairs(Game.GetCommsLines()) do if l.text == text then return l end end end

local BAY, ROB, NOTE, ASK = 'Proceed to bay 7', 'Your cargo or your life', 'Fuel scoop deactivated', 'Port, asking for clearance to land.'

Event.Register('onGameStart', function()
	loaded = line(ROB) ~= nil
	Game.SetView('WorldView')
	go('wait')
end)

local phases = {
	wait = function()
		if loaded then
			expect(MessageList.unread() == 3, 'after a load %d are not read, and not 3', MessageList.unread())
			go('closed')
			return
		end
		MessageList.readAll()
		Comms.Message(BAY, 'Port "A"')
		Comms.Message(BAY, 'Port "A"')
		Comms.Message(NOTE)
		Comms.Message(ASK, Game.player.label .. ' autopilot')
		Comms.ImportantMessage(ROB, 'XY-1234')
		expect(MessageList.unread() == 3, '%d are not read, and not 3', MessageList.unread())
		go('closed')
	end,
	closed = function()
		local clock = MessageList.clock(line(ROB).time)
		for _, text in ipairs { 'XY-1234: ' .. ROB, 'Port "A": ' .. BAY .. ' x 2' } do
			local i = at(words, text)
			expect(i and words[i - 1] == clock, 'the short list does not show "%s %s"', clock, text)
		end
		expect(at(styled, '3'), 'the button does not show the 3')
		if loaded then
			for _, module in ipairs(gameView.leftSidebar.modules) do if module.title == 'Comms' then gameView.leftSidebar:MakeActive(module) end end
			go('open')
		else
			for _, l in ipairs(Game.GetCommsLines()) do if l.text == BAY then l.place = nil end end -- as in a game from before r3.2
			Game.SaveGame('list')
			say('ready')
			phase = nil
		end
	end,
	open = function()
		local robbed = line(ROB)
		local day = Format.DateOnly(robbed.time)
		expect(robbed.place and robbed.place:find('^Sol, '), 'the message has no place')
		local first, plain = at(words, day .. ', ' .. tostring(robbed.place)), at(words, day)
		local i, j = at(words, 'XY-1234: ' .. ROB), at(words, 'Port "A": ' .. BAY .. ' x 2')
		expect(first and i and first < i, 'the date and the place do not stand above the newest message')
		expect(plain and j and i < plain and plain < j, 'a message without a place does not stand below its date')
		expect(MessageList.unread() == 0, 'the open list leaves %d unread', MessageList.unread())
		expect(not at(styled, '3'), 'the button still shows the 3')
		say('ready')
		phase = nil
	end
}

-- This runs after the flight screen of the same frame, so the words are those of one frame
ui.registerModule('game', { id = 'message-list-test', draw = function()
	if phase and ui.getTime() - since > 2 then phases[phase]() end
	words, styled = {}, {}
end })
LUA

cd "$ROOT"

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[message-list] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function play - Start the game, wait until the test in it is ready, and quit normally. Arguments: its options
play() {
  local status=0
  "${PIONEER:-$ROOT/build/pioneer}" "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 EnableAIBridge=0 VSync=1 > "$LOG" 2>&1 &
  game=$!
  until grep -q 'LISTTEST ready' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
    if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code|BOX ' "$LOG"; then fail "the game reported an error"; fi
    sleep 0.2
  done
  if grep 'LISTTEST FAIL' "$LOG"; then fail "the list is wrong"; fi
  kill -TERM "$game"
  wait "$game" || status=$?
  [ "$status" -eq 0 ] || fail "the game ended with exit status $status"
  if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code' "$LOG"; then fail "the game reported an error"; fi
}

play -sa=0,0,0,0,18
play -g LoadSave=list
echo "The list shows date, place and time, and the button how many messages are not read, also after a load."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs94.
# 2027-01-01 - 1.1.0: A notice of the ship is not in the list any more (cs95).
#-------------------------------------------------------------------------------------/
