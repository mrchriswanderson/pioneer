-- FORK: cs30 -- CustomCodeDoc/change-sets/cs30-age.md
-- The age of every character. Character.lua takes its functions from here.
--
-- A character has two clocks:
--   calendar time  runs from 'birthDate', a game time in seconds, for everybody alike
--   awake time     is calendar time without 'timeAsleep', the seconds spent in hibernation.
--                  Nothing sets timeAsleep yet, so both are equal until there is hibernation (B-131).
-- Neither needs a script that counts: both follow from the game's time.

local Format = require 'Format'
local Game = require 'Game'
local Rand = require 'Rand'

local YEAR_S = 365.25 * 86400
local PLAYER_AGE = 25

local M = {}

-- Characters without a birth date while no game runs: those of the new game window, and those from saved games before
-- cs30. The next start of a game dates them. The window keeps its characters for the next new game, which may begin in
-- another year, so they stay in this list. Weak keys: a character that nobody uses is forgotten.
local undated = setmetatable({}, { __mode = 'k' })

-- The same seed always gives the same age and birthday, and the random numbers of the other scripts stay as they were.
local function date(self, years)
	local rand = Rand.New(tostring(self.seed) .. '-age')
	-- 20 to 64 years, most often about 42
	local rolled = 16 + rand:Integer(1, 12) + rand:Integer(1, 12) + rand:Integer(1, 12) + rand:Integer(1, 12)
	-- Some days away from the birthday, because a year is not always 365.25 days
	self.birthDate = Game.time - ((years or rolled) + rand:Number(0.02, 0.98)) * YEAR_S
	self.timeAsleep = nil
end

-- Full years between two dates of the calendar
local function yearsBetween(from, to)
	local _, _, _, d1, m1, y1 = Game.GetPartsFromDateTime(from)
	local _, _, _, d2, m2, y2 = Game.GetPartsFromDateTime(to)
	return y2 - y1 - ((m2 < m1 or m2 == m1 and d2 < d1) and 1 or 0)
end

-- For a character that is new, or comes from a saved game
function M.begin(character, loaded)
	if character.birthDate then return end
	if Game.time and not loaded then date(character) else undated[character] = true end
end

-- When a game starts
function M.startGame(player)
	for character in pairs(undated) do date(character, character == player and PLAYER_AGE or nil) end
end

-- These become methods of Character. All but SetAge return nil for a character who has no birth date yet.
M.methods = {
	timeAsleep = 0,

	-- How long the character has been awake since birth, in seconds
	GetAwakeTime = function (self)
		return self.birthDate and Game.time and Game.time - self.birthDate - self.timeAsleep
	end,

	-- The age of the body in full years: time asleep does not count
	GetAge = function (self)
		return self.birthDate and Game.time and yearsBetween(self.birthDate + self.timeAsleep, Game.time)
	end,

	-- Full years since birth by the calendar
	GetCalendarAge = function (self)
		return self.birthDate and Game.time and yearsBetween(self.birthDate, Game.time)
	end,

	-- The day of birth, such as '27 Oct 3201'
	GetBirthday = function (self)
		return self.birthDate and (Format.Date(self.birthDate):gsub('^%d+:%d+:%d+ ', ''))
	end,

	-- Give the character an age now, in full years. Without 'years', the age of a new player
	SetAge = function (self, years)
		date(self, years or PLAYER_AGE)
	end,
}

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-29 - cs30: First version: the age of every character.
--------------------------------------------------------------------------------------/
