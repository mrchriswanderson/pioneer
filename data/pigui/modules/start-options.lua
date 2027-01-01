-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs84 -- CustomCodeDoc/change-sets/cs84-start-options.md
--
-- Goes past the main menu when the game is started with an option: 'pioneer -g LoadSave=<name>' loads that saved game, and
-- 'pioneer -g ContinueGame=1' does what the button "Continue" does. When it does not work, the menu stays and says why.
-- 'RunAfterLoad=1' beside one of them: the game runs at once. Without it, it waits for the player, as every loaded game does.
-- There is no option for "Let the AI fly", on purpose: a program that starts the game could give that permission to itself.
-- The player can allow it once for all in the settings (cs85, data/libs/AiLimits.lua).

local AiLimits = require 'AiLimits'
local Engine = require 'Engine'
local Game = require 'Game'
local Notification = require 'pigui.libs.notification'
local Saves = require 'modules.LogBook.Saves'
local ui = require 'pigui'
local lc, lui = require 'Lang'.GetResource('core'), require 'Lang'.GetResource('ui-core')

local done, run = false, false

ui.registerModule('mainMenu', { id = 'start-options', draw = function()
	if done then return end
	done = true

	local name, continue = Engine.SettingsGetString('LoadSave'), Engine.SettingsGetString('ContinueGame') == '1'
	-- Options from the command line are kept with the settings. Without this, saving the settings would make them permanent
	if name ~= '' then Engine.SettingsSetString('LoadSave', '') end
	if continue then Engine.SettingsSetString('ContinueGame', '') end
	run = Engine.SettingsGetString('RunAfterLoad') == '1'
	if run then Engine.SettingsSetString('RunAfterLoad', '') end

	if name == '' and not continue then return end
	if name == '' then name = Saves.newest() end

	-- Only a name from the list of saved games: one such as '..' would close the game
	local known, ok, err = false, false, lui.NO_SAVED_GAME_TO_CONTINUE
	local listed, files = pcall(Game.ListSaves)
	for _, file in ipairs(listed and files or {}) do known = known or file.name == name end
	if known then
		AiLimits.automaticStart(true)
		ok, err = pcall(Game.LoadGame, name)
	elseif name then
		err = lc.GAME_LOAD_CANNOT_OPEN:gsub('%%filename', function() return name end)
	end
	if ok then return end
	run = false
	AiLimits.automaticStart(false)
	print('Start option: ' .. lui.COULD_NOT_LOAD_GAME .. (name or '') .. ' ' .. tostring(err))
	Notification.add(Notification.Type.Error, lui.COULD_NOT_LOAD_GAME .. (name or ''), tostring(err), nil, true)
end })

ui.registerModule('game', { id = 'start-options', draw = function()
	if not run or not Game.player then return end
	run = false
	if Game.GetTimeAcceleration() == 'paused' then Game.SetTimeAcceleration('1x', true) end
end })

-- Change log (oldest first)
-- 2026-12-31 - First version, for cs84 (Chris: options to open and load a game file, or continue a game).
-- 2026-12-31 - cs85: RunAfterLoad, and the AI may fly at once if the player has allowed that in the settings.
