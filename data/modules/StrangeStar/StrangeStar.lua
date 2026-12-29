-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs31 -- CustomCodeDoc/change-sets/cs31-strange-star.md
--
-- One strange star, the first research scene: a star near the start dims, and nobody knows why. This file has the facts and the rules.
-- The window is in Window.lua, and AIBridge.lua lets an AI take part.
-- The answer is rolled for each game. It is in S.truth, and neither the window nor an answer to the AI may ever show it.

local Engine = require 'Engine'
local Event = require 'Event'
local Format = require 'Format'
local Game = require 'Game'
local LogBook = require 'modules.LogBook.LogBook'
local PlayerState = require 'PlayerState'
local Practice = require 'modules.AIBridge.Practice'
local Serializer = require 'Serializer'
local Space = require 'Space'
local Standing = require 'modules.Standing.Standing'
local Timer = require 'Timer'

local M = {}

local AU, HOUR, DAY, YEAR = 149598000000, 3600, 86400, 31557600

-- First guesses, to be tuned in play
local FROM_LY, TO_LY = 3, 14       -- how far the star is from the start
local SEES_LY = 25                 -- the instrument sees the star from so far
local BLOCK_S = 1.5 * DAY          -- one dimming in each block of this length, at a time that nobody can predict
local NOTICE = 0.05                -- the ship notices a star that has lost this part of its light
M.STUDY_H, M.LIGHT_H = 6, 2        -- hours of dimming that a study and the test in two kinds of light need
M.CLOSE_H, M.CLOSE_AU = 1, 1.5     -- the close look: how long, and from how near
local POINT_S = 900                -- one point of the curve
local SAME = 0.85                  -- infrared dims at least this much of visible light: that counts as "the same"
local MISLEADS = 0.35              -- in so many games the curve looks like that of another cause
local PAY = { open = { supported = 300, proven = 600 }, shut = { supported = 900, proven = 1800 } }
local CHECK_S = 60 * DAY           -- after this time other ships have looked, too

M.CAUSES = { 'dust', 'moon', 'built' }

-- What should be true if the cause is the right one
local PREDICTS = { dust = { light = 'less', close = 'nothing' }, moon = { light = 'less', close = 'pieces' }, built = { light = 'same', close = 'things' } }

M.NAMES = { dust = 'a cloud of dust', moon = 'a moon that breaks apart', built = 'something that was built' }
M.TEXTS = {
	dust = 'Fine dust drifts in front of the star. Then infrared light dims less than visible light, and nothing solid is there.',
	moon = 'A moon breaks apart, and its dust hides the star. Then infrared light dims less, and pieces are there.',
	built = 'Something large and solid was built there. Then all kinds of light dim the same, and it is colder than a planet would be.',
}
M.FOUND = {
	less = 'infrared light dims less than visible light. So it is fine dust, wherever that comes from',
	same = 'both kinds of light dim the same. So something solid is in the way',
	nothing = 'a wide warm glow, and no echo of anything solid',
	pieces = 'many echoes of broken rock, as warm as a planet would be, with dust around them',
	things = 'echoes of flat, even shapes in a regular row, much colder than a planet would be',
}
M.TESTS = { light = 'Watch in two kinds of light', close = 'Go there and look' }

-- S: star { path, name }, truth, looks, ratio, seed, epoch, noticed, watching, study / light / close { hours }, curve, choice, results, offers, finding
local S, loaded
local last                         -- when the instrument last looked

-- AIBridge.lua sets these
M.news = function(text, wake) end
M.aiListens = function() return false end

local function say(text, wake, keep)
	M.news(text, wake)
	if keep then LogBook.event(text) end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The light of the star. It can be worked out for any moment, so nothing of it has to be saved.

-- A number from 0 to 1 that is always the same for the same block and purpose
local function dice(k, n)
	local x = math.sin(k * 127.1 + n * 311.7 + S.seed) * 43758.5453
	return x - math.floor(x)
end

-- The shape of a dimming, from 0 to 1, for a time from 0 to 1
local SHAPES = {
	dust = function(x) return x < 0.25 and math.sin(x / 0.25 * math.pi / 2) or math.cos((x - 0.25) / 0.75 * math.pi / 2) ^ 1.5 end,
	moon = function(x) return math.sin(math.pi * x) ^ 0.5 * (0.6 + 0.4 * math.sin(x * 23) * math.sin(x * 9)) end,
	built = function(x) return math.min(1, x / 0.06, (1 - x) / 0.06) end,
}

-- The part of its visible light that the star has lost, at a moment there
local function dimming(at)
	local t = at - S.epoch
	local k = math.floor(t / BLOCK_S)
	local long = (8 + 8 * dice(k, 1)) * HOUR
	local start = k == 0 and 0 or dice(k, 2) * (BLOCK_S - long)
	local x = (t - k * BLOCK_S - start) / long
	if x <= 0 or x >= 1 then return 0 end
	return (0.12 + 0.12 * dice(k, 3)) * math.max(0, SHAPES[S.looks](x))
end

function M.distance() return Game.system and Game.system.path:DistanceTo(S.star.path) or nil end

-- Light is real here: from five light years away we see what happened five years ago
local function seen(now) return dimming(now - M.distance() * YEAR) end

function M.isThere() return Game.system and Game.system.path:IsSameSystem(S.star.path) or false end

local function starBody()
	for _, b in ipairs(Space.GetBodies()) do if b.superType == 'STAR' then return b end end
end
M.starBody = starBody

-- Why the instrument cannot see the star now, or nil. It is a stand-in until the sensors of r4 are built: every ship has it
function M.blind()
	if not Game.system then return 'not in hyperspace' end
	if Game.player:GetFlightState() ~= 'FLYING' then return 'only in flight, with a free view of the sky' end
	if M.distance() > SEES_LY then return string.format('the star is more than %d light years away', SEES_LY) end
end

function M.tooFar()
	if not M.isThere() then return 'the ship has to be in the system ' .. S.star.name end
	local star = starBody()
	local au = star and Game.player:DistanceTo(star) / AU
	if not au then return 'the star is not in view' end
	if au > M.CLOSE_AU then return string.format('the ship is %.1f AU from the star, and has to be within %.1f AU', au, M.CLOSE_AU) end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The roll

local function worldOf(s, how)
	local f = s.faction and s.faction.name
	return { path = s.path, name = s.name, faction = f ~= 'Independent' and f or nil, how = how }
end

local function roll()
	local here = Game.system
	local stars = {}
	for _, s in ipairs(here:GetNearbySystems(TO_LY, function(s) return s.population == 0 and s.numberOfStars == 1 end)) do
		local ly = here:DistanceTo(s)
		if ly >= FROM_LY then stars[#stars + 1] = { path = s.path, name = s.name, ly = ly } end
	end
	table.sort(stars, function(a, b) return a.ly < b.ly end)
	if #stars == 0 then return end
	local star = stars[Engine.rand:Integer(1, math.min(#stars, 4))]

	-- Two worlds want the data: the nearest one, and the nearest one of another power
	local worlds = here:GetNearbySystems(30, function(s) return #s:GetStationPaths() > 0 end)
	table.sort(worlds, function(a, b) return here:DistanceTo(a) < here:DistanceTo(b) end)
	local open = #here:GetStationPaths() > 0 and here or worlds[1]
	local shut
	for _, w in ipairs(worlds) do
		if not w.path:IsSameSystem(open.path) then
			shut = shut or w
			if w.faction and w.faction.name ~= 'Independent' and w.faction.name ~= (open.faction and open.faction.name) then shut = w; break end
		end
	end
	if not open or not shut then return end

	local truth = M.CAUSES[Engine.rand:Integer(1, 3)]
	local looks = truth
	if Engine.rand:Number() < MISLEADS then
		repeat looks = M.CAUSES[Engine.rand:Integer(1, 3)] until looks ~= truth
	end
	return {
		star = { path = star.path, name = star.name }, truth = truth, looks = looks, seed = Engine.rand:Number(0, 1000),
		ratio = truth == 'built' and 1 or Engine.rand:Number(0.4, 0.65),
		-- the first dimming can be seen from the start, so that nobody has to wait for it
		epoch = Game.time - star.ly * YEAR - HOUR,
		worlds = { worldOf(open, 'open'), worldOf(shut, 'shut') },
		study = { hours = 0 }, light = { hours = 0, visible = 0, infrared = 0 }, close = { hours = 0 },
		curve = {}, results = {},
	}
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Watching

local function noise() return 1 + (Engine.rand:Number() - 0.5) * 0.2 end

local function point(visible, infrared)
	local c = S.curve
	c[#c + 1] = { visible = visible, infrared = infrared }
	if #c > 80 then table.remove(c, 1) end
end

local function fits(cause)
	for test, result in pairs(S.results) do if PREDICTS[cause][test] ~= result then return false end end
	return true
end

-- How strong the chosen explanation is: 'guess', 'supported', 'proven', 'wrong', or nil without one
function M.strength()
	if not S.choice then return nil end
	if not fits(S.choice) then return 'wrong' end
	return S.results.close and 'proven' or S.results.light and 'supported' or 'guess'
end

local function finish(test, result)
	S.results[test], S.watching = result, nil
	local strength = M.strength()
	say(string.format('%s, the test is done: %s. Our explanation, %s, %s', S.star.name, M.FOUND[result], M.NAMES[S.choice],
		strength == 'wrong' and 'does not fit. That is a result, too' or strength == 'proven' and 'is proven' or 'is supported, but another one may fit as well'),
		'a test of the strange star is done', true)
	if strength == 'wrong' then S.offers = nil end
end

local function look(seconds, depth)
	local hours, w = seconds / HOUR, S.watching
	if w == 'study' and depth > 0.01 then
		S.study.hours = S.study.hours + hours
		S.study.next = (S.study.next or 0) - seconds
		if S.study.next <= 0 then S.study.next = S.study.next + POINT_S; point(depth * noise()) end
		if S.study.hours >= M.STUDY_H then
			S.watching, S.studied = nil, true
			say(string.format('The study of %s is done: the light is measured for %d hours of dimming. Now it needs an explanation', S.star.name, M.STUDY_H),
				"the study of the strange star is done. Use pioneer_research 'look', then offer the player two or three explanations with 'explain'", true)
		end
	elseif w == 'light' and depth > 0.01 then
		local t = S.light
		local visible, infrared = depth * noise(), depth * S.ratio * noise()
		t.hours, t.visible, t.infrared = t.hours + hours, t.visible + visible * hours, t.infrared + infrared * hours
		t.next = (t.next or 0) - seconds
		if t.next <= 0 then t.next = t.next + POINT_S; point(visible, infrared) end
		if t.hours >= M.LIGHT_H then finish('light', t.infrared / t.visible >= SAME and 'same' or 'less') end
	elseif w == 'close' and not M.tooFar() then
		S.close.hours = S.close.hours + hours
		if S.close.hours >= M.CLOSE_H then finish('close', PREDICTS[S.truth].close) end
	end
end

-- Later, other ships look too. Then everybody knows whether the data was right
local function verdict()
	local f = S.finding
	f.checked = true
	local right = f.cause == S.truth
	say(string.format('Other ships have been to %s. It is %s. %s', S.star.name, M.NAMES[S.truth], right and 'We were right' or 'We were wrong, and our name suffers'),
		'news about the strange star', true)
	if not right and f.faction then Standing.change(f.faction, 'data_wrong') end
end

local function update()
	if Practice.active or not Game.player or not Game.system then last = nil; return end
	if not S then
		S = roll() or { none = true }
	end
	if S.none then return end
	local now, before = Game.time, last or Game.time
	last = now
	if S.finding then
		if not S.finding.checked and now >= S.finding.at + CHECK_S then verdict() end
		return
	end
	if M.blind() then return end
	if not S.noticed then
		local lost = seen(now)
		if lost < NOTICE then return end
		S.noticed = now
		say(string.format('The star %s is %.0f%% darker than the star chart says, and %.1f light years away. Nobody has reported it', S.star.name, lost * 100, M.distance()),
			"a reading does not fit: a star dims. Tell the player, and use pioneer_research 'look'", true)
		return
	end
	-- Fast time makes large steps, so look at the time in between, too
	local left = math.min(now - before, 2 * DAY)
	while left > 0 and S.watching do
		local step = math.min(left, 300)
		look(step, seen(now - left))
		left = left - step
	end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What the player and the AI can do. Each function ends with an error that says why not.

local function no(text) error(text .. '. Nothing was done.', 0) end

local function open()
	if not S or S.none or not S.noticed then no('no strange star has been noticed yet. The ship sees the sky only in flight') end
	if S.finding then no('the data has been given away, and this research is over') end
end

-- what: study, light, close
function M.watch(what)
	open()
	if what == 'study' then
		if S.studied then no('the study is done. Now the player chooses an explanation') end
	elseif what == 'light' or what == 'close' then
		if not S.choice then no('the player has to choose an explanation first: a test needs something to test') end
		if S.results[what] then no('this test is done') end
		if not fits(S.choice) then no('the chosen explanation has failed. The player has to choose another one first') end
	else no("it can watch for 'study', 'light' or 'close'") end
	S.watching = what
end

function M.stop() open(); S.watching = nil end

-- The AI's explanations: cause -> its own words
function M.explain(words)
	open()
	if not S.studied then no('the study is not done yet, so there is nothing to explain') end
	if S.choice and M.strength() ~= 'wrong' then no('the player has chosen an explanation already. Test it') end
	local offers, n = {}, 0
	for _, cause in ipairs(M.CAUSES) do
		local text = words[cause] and words[cause]:gsub('%c+', ' '):match('^%s*(.-)%s*$')
		if text and text ~= '' then
			if not fits(cause) then no(M.NAMES[cause] .. ' has failed a test already') end
			if #text > 400 then no('an explanation has at most 400 characters') end
			offers[cause], n = text, n + 1
		end
	end
	local left = 0
	for _, cause in ipairs(M.CAUSES) do if fits(cause) then left = left + 1 end end
	if n < math.min(2, left) then no('offer at least two explanations, so that the player has a choice') end
	S.offers = offers
end

-- Only the window calls this and M.give: both are the player's choice
function M.choose(cause)
	open()
	if not S.studied or not fits(cause) then return end
	S.choice, S.watching = cause, nil
	say(string.format('Our explanation for %s: %s', S.star.name, M.NAMES[cause]), 'the player has chosen an explanation for the strange star, and it needs a test', true)
end

function M.chooseAgain() S.choice, S.watching = nil, nil end

-- The worlds that want the data, with what they pay now
function M.worlds()
	local out, strength = {}, M.strength()
	for i, w in ipairs(S.worlds) do
		out[i] = { index = i, path = w.path, name = w.name, faction = w.faction, how = w.how, pays = PAY[w.how][strength],
			docked = Game.system and Game.system.path:IsSameSystem(w.path) and Game.player:GetDockedWith() ~= nil or false }
	end
	return out
end

function M.give(index)
	open()
	local w, strength = M.worlds()[index], M.strength()
	if not w.docked or not w.pays then return end
	local other = S.worlds[3 - index]
	S.watching = nil
	-- Kept with all its facts, so that the technology tree of r8 can use it
	S.finding = { star = S.star, cause = S.choice, strength = strength, at = Game.time, to = w.path, to_name = w.name, faction = w.faction, how = w.how }
	PlayerState.AddMoney(w.pays)
	if w.faction then Standing.change(w.faction, 'data') end
	if w.how == 'shut' and other.faction and other.faction ~= w.faction then Standing.change(other.faction, 'data_elsewhere') end
	say(string.format('%s has our data about %s (%s, %s) and pays %s. %s', w.name, S.star.name, M.NAMES[S.choice], strength, Format.Money(w.pays, false),
		w.how == 'open' and 'It tells everybody, with our name on it' or 'It keeps the data for itself'), 'the player has given the data away', true)
end

function M.state() return S and not S.none and S.noticed and S or nil end
M.fits = fits

-- What the light does at this moment, or nil when the instrument cannot see it
function M.now() return not M.blind() and seen(Game.time) or nil end

-- ---------------------------------------------------------------------------------------------------------------------
-- For the AI: the same readings as the player's, and never the answer

function M.report(array, starHandle, bodyHandle)
	if not M.state() then return { stage = 'nothing noticed', note = 'the ship has seen nothing strange yet. It sees the sky only in flight' } end
	local function percent(x) return math.floor(x * 1000 + 0.5) / 10 end
	local visible, infrared = array(), array()
	for _, p in ipairs(S.curve) do
		if p.infrared then infrared[#infrared + 1] = array { percent(p.visible), percent(p.infrared) } else visible[#visible + 1] = percent(p.visible) end
	end
	local strength = M.strength()
	local star = M.isThere() and starBody()
	local light = M.now()
	local out = {
		star = { name = S.star.name, handle = starHandle(S.star.path), distance_light_years = M.distance() and math.floor(M.distance() * 10 + 0.5) / 10, body = star and bodyHandle(star) or nil,
			distance_au = star and math.floor(Game.player:DistanceTo(star) / AU * 100 + 0.5) / 100 or nil },
		stage = S.finding and 'over: the data is given away' or not S.studied and 'study' or not S.choice and 'explain' or strength == 'wrong' and 'explain: the last one failed' or strength == 'guess' and 'test' or 'decide, or test more',
		watching = S.watching or 'nothing', cannot_watch = M.blind(), dims_now_percent = light and percent(light) or nil,
		hours = { study = string.format('%.1f of %d', S.study.hours, M.STUDY_H), light = string.format('%.1f of %d', S.light.hours, M.LIGHT_H), close = string.format('%.1f of %d', S.close.hours, M.CLOSE_H) },
		light_lost_percent_every_15_min = visible, visible_and_infrared_lost_percent = #infrared > 0 and infrared or nil,
		causes = {}, chosen = S.choice, strength = strength, results = {},
		note = 'nobody knows the answer, and the game does not tell it to you either. The shape of the curve is a hint and can mislead. The player chooses the explanation and who gets the data, in the window Research',
	}
	for _, c in ipairs(M.CAUSES) do out.causes[c] = { means = M.TEXTS[c], failed = not fits(c) or nil } end
	for test, r in pairs(S.results) do out.results[test] = M.FOUND[r] end
	if strength == 'supported' or strength == 'proven' then
		out.who_wants_the_data = array()
		for i, w in ipairs(M.worlds()) do
			out.who_wants_the_data[i] = { world = w.name, handle = starHandle(w.path), power = w.faction, pays = w.pays, will = w.how == 'open' and 'tell everybody, with our name on it' or 'keep it for itself', here = w.docked or nil }
		end
	end
	return out
end

Event.Register('onGameStart', function()
	S, loaded, last = loaded, nil, nil
	Timer:CallEvery(20, function() update() end)
end)
Event.Register('onGameEnd', function() S, last = nil, nil end)

-- A save from before this script gives an empty table. Such a game gets its star at the next look
Serializer:Register('StrangeStar', function() return S or {} end, function(data) loaded = next(data) and data or nil end)

require 'modules.StrangeStar.Window'.start(M)

return M
