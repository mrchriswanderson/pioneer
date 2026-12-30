-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs06 -- CustomCodeDoc/change-sets/cs06-version-on-screen.md
--
-- The version of the running game, always on the screen: the release and the commit. A "+" means that the build has
-- changes that are in no commit. CustomCodeBuildScripts/package-mac-app.sh writes the file into the app.

local Engine = require 'Engine'
local Json = require 'Json'
local ui = require 'pigui'

local ok, info = pcall(Json.LoadJson, 'fork-version.json')
local text = ok and type(info) == 'table' and info.version or 'not packed, ' .. Engine.version

local flags = { 'NoTitleBar', 'NoResize', 'NoMove', 'NoInputs', 'NoFocusOnAppearing', 'NoBringToFrontOnFocus', 'NoSavedSettings',
	'AlwaysAutoResize' }

local function draw()
	ui.withFont(ui.fonts.pionillium.details, function()
		-- left of the button in the top right corner
		local x = ui.screenWidth - ui.calcTextSize(text).x - ui.screenHeight * 0.09
		ui.setNextWindowPos(Vector2(x, 0), 'Always')
		ui.withStyleColors({ WindowBg = ui.theme.colors.transparent }, function()
			ui.window('fork-version', flags, function() ui.textColored(ui.theme.colors.fontDim, text) end)
		end)
	end)
end

ui.registerModule('mainMenu', { id = 'fork-version', draw = draw })
ui.registerModule('game', { id = 'fork-version', draw = draw })

return { text = text }

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-26 - cs06: First version: the version is always on the screen.
--------------------------------------------------------------------------------------/
