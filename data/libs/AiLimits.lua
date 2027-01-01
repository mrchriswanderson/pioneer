-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs81 -- CustomCodeDoc/change-sets/cs81-ai-pictures.md
--
-- What the player allows the AI copilot, in the settings under "AI Copilot control". To add a check box: a line in M.boxes, its start in
-- src/GameConfig.cpp, its two texts in data/lang/ui-core/en.json, and M.check where the command is carried out.
-- They are in config.ini and not in the saved game, so nobody else's save can switch one on. Nothing that an AI can call may change them.

local Engine = require 'Engine'

local M = {}

-- 'key' is the name in config.ini, 'label' and 'desc' are names in ui-core
M.boxes = {
	{ id = 'pictures', key = 'AiMayTakePictures', label = 'AI_MAY_TAKE_PICTURES', desc = 'AI_MAY_TAKE_PICTURES_DESC' },
	{ id = 'fly_at_start', key = 'AiMayFlyAtStart', label = 'AI_MAY_FLY_AT_START', desc = 'AI_MAY_FLY_AT_START_DESC' }, -- cs85
}

local keys = {}
for _, box in ipairs(M.boxes) do keys[box.id] = box.key end

function M.allows(id) return Engine.SettingsGetInt(keys[id]) == 1 end

function M.set(id, on)
	Engine.SettingsSetInt(keys[id], on and 1 or 0)
	Engine.SaveSettings()
end

-- Stops a command of the AI when its box is off. The AI reads the text
function M.check(id)
	if not M.allows(id) then error("the captain has switched this off in the game's settings, under 'AI Copilot control'. Do not ask again. Nothing was done.", 0) end
end

-- cs85: a saved game was opened by an option of the start (data/pigui/modules/start-options.lua), and not by the player.
-- Then the AI may fly at once if the box for it is on. It counts for one game: after any other loading the player presses the button again
local automatic = false
function M.automaticStart(on) automatic = on end
function M.mayFlyNow()
	local was = automatic
	automatic = false
	return was and M.allows('fly_at_start')
end

return M

-- Change log (oldest first)
-- 2026-12-31 - First version, for cs81: pictures (Chris: a setting in the game for the AI to take screenshots).
-- 2026-12-31 - cs85: the box that lets the AI fly after an automatic start.
