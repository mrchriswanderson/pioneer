#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/radio-and-notices.sh
# Version: 1.0.1
# Changed: 2027-01-01 04:30:07 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs95 -- CustomCodeDoc/change-sets/cs95-radio-and-notices.md
#   Comms has only the radio, and the notices of the ship float beside it. In a hidden window: both kinds come, each is at its place, a
#   notice goes away after its time and an important one later, at most four show, and they stay in sight beside the open list. The
#   Log Book has both kinds by date, without the lines about a target, and the same after the game was saved and loaded.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 150 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

USER_FOLDER="$HOME/Library/Application Support/Pioneer"
LOG="$HOME/radio-and-notices.txt"
mkdir -p "$USER_FOLDER/data/modules"
cat > "$USER_FOLDER/data/modules/NoticeTest.lua" <<'LUA'
local Comms, Event, Game = require 'Comms', require 'Event', require 'Game'
local ui = require 'pigui'
local gameView = require 'pigui.views.game'
local InfoView = require 'pigui.views.info-view'
local FlightLog = require 'modules.FlightLog.FlightLog'
local MessageList = require 'pigui.modules.message-list'

local function say(...) print('NOTICETEST ' .. string.format(...)) end
local function expect(ok, ...) if not ok then say('FAIL ' .. string.format(...)) end end

local words = {} -- what is drawn in a frame
local textColored = ui.textColored
ui.textColored = function(color, text, ...) table.insert(words, text) return textColored(color, text, ...) end
local function count(text) local n = 0 for _, w in ipairs(words) do if w == text then n = n + 1 end end return n end

local BAY, SCOOP, GAVE_UP, TARGET = 'Proceed to bay 7', 'Fuel scoop deactivated', 'The starport refused', 'You target Mars, planet, 5 km'

-- The Log Book as text, one line for each message
local function logBook(types, earliest_first)
	local out, last = {}, nil
	for e in FlightLog:GetLogEntries(types, nil, earliest_first) do
		if last then expect(earliest_first and last <= e.sort_date or not earliest_first and last >= e.sort_date, 'the Log Book is not in the order of the dates') end
		last = e.sort_date
		if e.line then table.insert(out, e:GetType() .. ': ' .. (e.line.sender or '') .. ': ' .. e.line.text) end
	end
	return out
end
local function has(list, text) for _, w in ipairs(list) do if w == text then return true end end end

local phase, since
local function go(name) phase, since = name, ui.getTime() end
local loaded = false
Event.Register('onGameStart', function()
	for _, line in ipairs(Game.GetCommsLines()) do loaded = loaded or line.text == GAVE_UP end
	Game.SetView('WorldView')
	go('start')
end)

local both = { Comms = true, Notice = true, Station = true, System = true, Event = true }
local function checkLogBook()
	local all = logBook(both, true)
	expect(#logBook(both, false) == #all, 'the Log Book has another length from its end')
	expect(has(all, 'Comms: Port "A": ' .. BAY), 'the Log Book does not have the radio message')
	expect(has(all, 'Notice: : ' .. SCOOP) and has(all, 'Notice: Autopilot: ' .. GAVE_UP), 'the Log Book does not have the notices')
	expect(not has(all, 'Notice: : ' .. TARGET), 'the Log Book has a line about a target')
	expect(has(logBook({ Comms = true }, true), 'Comms: Port "A": ' .. BAY) and not has(logBook({ Comms = true }, true), 'Notice: : ' .. SCOOP), 'the kinds cannot be shown one by one')
	expect(#logBook({ Station = true }, true) == 0 and #logBook(nil, true) == 0, 'messages come when nobody asks for them')
end

local phases = {
	start = { 2, function()
		if loaded then checkLogBook() say('ready') phase = nil return end
		Comms.Message(BAY, 'Port "A"')
		Comms.Message(SCOOP)
		Comms.Message(SCOOP)
		Comms.Message(TARGET)
		Comms.ImportantMessage(GAVE_UP, 'Autopilot')
		go('shown')
	end },
	shown = { 2, function()
		expect(count('Port "A": ' .. BAY) == 1, 'the radio message is not in the list')
		expect(count(SCOOP .. ' x 2') == 1 and count(TARGET) == 1 and count('Autopilot: ' .. GAVE_UP) == 1, 'a notice does not float, or is there twice')
		for _, module in ipairs(gameView.leftSidebar.modules) do if module.title == 'Comms' then gameView.leftSidebar:MakeActive(module) end end
		go('beside')
	end },
	beside = { 2, function()
		expect(count('Port "A": ' .. BAY) == 1, 'the radio message is not in the open list')
		expect(count(SCOOP .. ' x 2') == 1 and count('Autopilot: ' .. GAVE_UP) == 1, 'a notice is hidden by the open list, or is in it')
		go('late')
	end },
	late = { 18, function()
		expect(count(SCOOP .. ' x 2') == 0, 'the notice does not go away')
		expect(count('Autopilot: ' .. GAVE_UP) == 1, 'the important notice goes away too soon')
		for i = 1, 5 do Comms.Message('Notice ' .. i) end
		go('many')
	end },
	many = { 1, function()
		local n = 0
		for i = 1, 5 do n = n + count('Notice ' .. i) end
		expect(n == 3 and count('Notice 5') == 1 and count('Autopilot: ' .. GAVE_UP) == 1, 'not the newest three and the important one')
		checkLogBook()
		local lines = {}
		for i = 1, 600 do
			table.insert(lines, { text = 'r' .. i, sender = 'A', time = i })
			table.insert(lines, { text = 'n' .. i, time = i })
			table.insert(lines, { text = 'You target ' .. i, time = i })
		end
		local kept = MessageList.keep(lines)
		expect(#kept == 750 and kept[#kept].text == 'You target 600' and kept[1].text == 'r101', '%d messages are kept, from %s on', #kept, kept[1].text)
		Game.SetView('InfoView')
		InfoView:SwitchTo('captainsLog')
		go('page')
	end },
	page = { 2, function()
		expect(count('From:') >= 1, 'the page of the Log Book does not show the radio')
		Game.SetView('WorldView')
		Game.SaveGame('notices')
		say('ready')
		phase = nil
	end },
}

ui.registerModule('game', { id = 'notice-test', draw = function()
	if phase and ui.getTime() - since > phases[phase][1] then phases[phase][2]() end
	words = {}
end })
LUA

cd "$ROOT"

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[radio-and-notices] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function play - Start the game, wait until the test in it is ready, and quit normally. Arguments: its options
play() {
  local status=0
  "${PIONEER:-$ROOT/build/pioneer}" "$@" HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 EnableAIBridge=0 VSync=1 > "$LOG" 2>&1 &
  game=$!
  until grep -q 'NOTICETEST ready' "$LOG"; do
    kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"
    if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code|BOX ' "$LOG"; then fail "the game reported an error"; fi
    sleep 0.2
  done
  if grep 'NOTICETEST FAIL' "$LOG"; then fail "a message is at the wrong place"; fi
  kill -TERM "$game"
  wait "$game" || status=$?
  [ "$status" -eq 0 ] || fail "the game ended with exit status $status"
  if grep -E '^(Error|Fatal)|[.]lua:[0-9]+: |Lua UI code' "$LOG"; then fail "the game reported an error"; fi
}

play -sa=0,0,0,0,18
play -g LoadSave=notices
echo "Comms has only the radio, the notices of the ship float and go away, and the Log Book has both, also after a load."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs95.
# 2027-01-01 - 1.0.1: A notice stays for 20 seconds, not 10.
#-------------------------------------------------------------------------------------/
