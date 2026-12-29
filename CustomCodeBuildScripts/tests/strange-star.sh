#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/strange-star.sh
# Version: 1.0.0
# Changed: 2026-12-29 09:04:24 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs31 -- CustomCodeDoc/change-sets/cs31-strange-star.md
#   Plays the research scene of the strange star in a hidden window, once for each of the three
#   answers: notice, study, explain, both tests, and give the data away. It checks that
#   - each test supports or rules out the explanations that it should,
#   - what the AI is told never holds the answer,
#   - an AI must offer at least two explanations, and none that has failed,
#   - wrong data that was given away costs trust later.
#   The ship stays near Mars: the test says that it is near the star, and docked. Real flights
#   with a jump are in the change set.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

LOG="$HOME/strange-star.txt"
MODULES="$HOME/Library/Application Support/Pioneer/data/modules"
ERRORS='^(Error|Fatal)|[.]lua:[0-9]+: '
mkdir -p "$MODULES"
cat > "$MODULES/StrangeStarTest.lua" <<'LUA'
local Event, Game, Timer = require 'Event', require 'Game', require 'Timer'
local PlayerState = require 'PlayerState'
local Standing = require 'modules.Standing.Standing'
local R = require 'modules.StrangeStar.StrangeStar'

local function say(...) print('STARTEST ' .. string.format(...)) end
local function check(ok, what) if not ok then say('FAIL %s', what) end end
local function refused(f, ...) return not pcall(f, ...) end

local FITS = { dust = { light = { dust = true, moon = true }, close = { dust = true } }, moon = { light = { dust = true, moon = true }, close = { moon = true } },
	built = { light = { built = true }, close = { built = true } } }

local function report() return R.report(function(t) return t or {} end, function() return 'star' end, function() return 'body' end) end

-- The answer must not be in what the AI gets, under any name
local function leaks(t)
	for k, v in pairs(t) do
		if k == 'truth' or k == 'looks' or k == 'ratio' or k == 'seed' or type(v) == 'table' and leaks(v) then return true end
	end
	return false
end

-- The next dimming begins now, so that the test does not wait days for it
local function dimNow(S) S.epoch = Game.time - R.distance() * 31557600 end

-- One game for each answer. The player starts with an explanation that is wrong, if there is one to rule out
local function play(truth, first, done)
	local S, step = R.state(), 'study'
	S.truth, S.ratio = truth, truth == 'built' and 1 or 0.5
	S.studied, S.choice, S.offers, S.finding, S.watching = nil, nil, nil, nil, nil
	S.results, S.curve = {}, {}
	S.study, S.light, S.close = { hours = 0 }, { hours = 0, visible = 0, infrared = 0 }, { hours = 0 }
	check(refused(R.explain, { dust = 'a', moon = 'b' }), 'an explanation before the study')
	check(refused(R.watch, 'light'), 'a test before the study')
	R.watch('study')
	dimNow(S)
	local money, trust
	Timer:CallEvery(200, function()
		check(not leaks(report()), 'the AI can see the answer')
		if step == 'study' and S.studied then
			check(#S.curve >= 7, 'the curve has only ' .. #S.curve .. ' points')
			check(refused(R.watch, 'light'), 'a test without an explanation')
			check(refused(R.explain, { dust = 'only one' }), 'the AI offers only one explanation')
			R.explain({ dust = 'a', moon = 'b', built = 'c' })
			R.choose(first)
			check(R.strength() == 'guess', 'a guess is ' .. tostring(R.strength()))
			R.watch('light'); dimNow(S); step = 'light'
		elseif step == 'light' and S.results.light then
			for _, cause in ipairs(R.CAUSES) do check(R.fits(cause) == (FITS[truth].light[cause] or false), 'two kinds of light, ' .. truth .. ', ' .. cause) end
			check(R.strength() == (FITS[truth].light[first] and 'supported' or 'wrong'), 'strength after the light: ' .. tostring(R.strength()))
			if R.strength() == 'wrong' then
				check(refused(R.explain, { [first] = 'again', [truth] = 'x' }), 'the AI offers what has failed')
				R.explain({ [truth] = 'x', [truth == 'dust' and 'moon' or 'dust'] = truth ~= 'built' and 'y' or nil })
				R.choose(truth)
			end
			if first == 'dust' and truth == 'moon' then -- the data is given away too early, and is wrong
				money, trust = PlayerState.GetMoney(), Standing.value(S.worlds[1].faction)
				check(R.strength() == 'supported', 'wrong data that nobody can know is wrong')
				R.give(1)
				check(S.finding and PlayerState.GetMoney() == money + 300, 'the pay for supported data')
				check(Standing.value(S.worlds[1].faction) > trust, 'the trust for data')
				trust = Standing.value(S.worlds[1].faction)
				S.finding.at = Game.time - 60 * 86400 + 300
				step = 'news'
			else R.watch('close'); step = 'close' end
		elseif step == 'close' and S.results.close then
			for _, cause in ipairs(R.CAUSES) do check(R.fits(cause) == (cause == truth), 'the close look, ' .. truth .. ', ' .. cause) end
			check(R.choice == nil and S.choice == truth and R.strength() == 'proven', 'the proof: ' .. tostring(R.strength()))
			money = PlayerState.GetMoney()
			R.give(2)
			check(PlayerState.GetMoney() == money + 1800, 'the pay for proven data')
			check(S.finding.to and S.finding.strength == 'proven' and S.finding.how == 'shut', 'the finding is kept with its facts')
			step = 'end'
		elseif step == 'news' and S.finding.checked then
			check(Standing.value(S.worlds[1].faction) < trust, 'wrong data costs trust')
			step = 'end'
		end
		if step == 'end' then say('played %s, first %s', truth, first); done(); return true end
	end)
end

Event.Register('onGameStart', function()
	-- Away from Mars, because time runs fast only far from a planet
	local P = Game.player
	P:SetVelocity(P:GetPositionRelTo(P.frameBody):normalized() * 2e7)
	Timer:CallAt(Game.time + 3, function() P:SetVelocity(Vector3(0, 0, 0)) end)
	R.tooFar = function() end
	R.STUDY_H, R.LIGHT_H, R.CLOSE_H = 2, 0.5, 0.3 -- shorter than in the game, to save time
	local worlds = R.worlds
	R.worlds = function() local l = worlds(); for _, w in ipairs(l) do w.docked = true end; return l end
	Timer:CallEvery(5, function()
		if not R.state() then return end
		local S = R.state()
		say('noticed %s, %.1f light years away. %s and %s want the data', S.star.name, R.distance(), S.worlds[1].name, S.worlds[2].name)
		play('built', 'dust', function() play('dust', 'built', function() play('moon', 'moon', function() play('moon', 'dust', function() say('ready') end) end) end) end)
		return true
	end)
	Timer:CallEvery(5, function() Game.SetTimeAcceleration('10000x') end)
end)
LUA

cd "$ROOT"
"$ROOT/build/pioneer" -sa=0,0,0,0,16 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 > "$LOG" 2>&1 &
game=$!
# The runner's time limit ends this loop when the game never gets there.
until grep -q 'STARTEST ready' "$LOG"; do
  # An error opens a message and waits for a click.
  if grep -E "$ERRORS|STARTEST FAIL" "$LOG" || ! kill -0 "$game" 2>/dev/null; then
    tail -n 30 "$LOG"
    echo "[strange-star] Error: the scene did not play to its end" >&2
    kill -KILL "$game" 2>/dev/null || true
    exit 1
  fi
  sleep 0.2
done
kill -TERM "$game"
status=0
wait "$game" || status=$?
grep STARTEST "$LOG"
if grep -qE "$ERRORS|STARTEST FAIL" "$LOG" || [ "$status" -ne 0 ]; then
  echo "[strange-star] Error: an error at the end, or exit status $status" >&2
  exit 1
fi
echo "The scene plays to its end with each of the three answers."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs31.
#-------------------------------------------------------------------------------------/
