-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs55 -- CustomCodeDoc/change-sets/cs55-ai-button.md
-- The button with the brain, which hides and shows the window of the AI copilot. autopilot-window.lua draws it on the flight
-- screen, system-view-ui.lua and map-sector-view.lua on the maps, and this file on all other screens, such as the station's.
-- The window itself is in data/modules/AIBridge/AIBridge.lua.

local Engine = require 'Engine'
local Game = require 'Game'
local ui = require 'pigui'

local pigui = Engine.pigui
local colors = ui.theme.colors
local styles = ui.theme.styles

local HIDDEN_SETTING = 'AICopilotPanelHidden' -- in config.ini, because it is a setting of the player and not part of a saved game
local PICTURE_PX = 64

-- A picture of its own, so that upstream's icons.svg stays as it is
local picture = pigui:LoadTextureFromSVG(pigui.DataDirPath({ 'icons', 'ai-brain.svg' }), PICTURE_PX, PICTURE_PX)

local mark_colors = { danger = colors.alertRed, question = colors.alertYellow, message = colors.hyperspaceInfo }

local AiButton = {
	contentShown = false, -- AIBridge.lua sets it: was the inside of the window drawn the last time?
	-- AIBridge.lua sets these two.
	-- Is there a copilot window in this game?
	available = function() return false end,
	-- What waits in the window and cannot be seen: its kind ('danger', 'question' or 'message') and a text, or nil
	news = function() end
}

local hidden = Engine.SettingsGetInt(HIDDEN_SETTING) == 1 -- 0 when the player never used the button

function AiButton.isPanelHidden() return hidden end

function AiButton.toggle()
	hidden = not hidden
	Engine.SettingsSetInt(HIDDEN_SETTING, hidden and 1 or 0)
	Engine.SaveSettings()
end

-- Draws the button at the cursor. Returns true when it did, so that the caller can go on in the same line.
function AiButton.button()
	if not AiButton.available() then return false end

	local kind, text = AiButton.news()
	local tooltip = hidden and 'Show the AI copilot' or 'Hide the AI copilot'
	if kind then tooltip = tooltip .. '\n' .. text end

	local pos, size, padding = ui.getCursorScreenPos(), styles.MainButtonSize, styles.IconButtonPadding
	-- Dark while the window is hidden, as the speed limiter beside it when it is off
	local clicked = ui.button('##ai-button', size, hidden and ui.theme.buttonColors.deselected or nil, tooltip)
	pigui.AddImage(picture, pos + padding, pos + size - padding, Vector2(0, 0), Vector2(1, 1), colors.white)

	if kind then
		local radius = size.x / 7
		local center = pos + Vector2(size.x - radius, radius)
		ui.addCircleFilled(center, radius, colors.black, 16)
		ui.addCircleFilled(center, radius * 0.75, mark_colors[kind], 16)
	end

	if clicked then AiButton.toggle() end
	return true
end

-- These screens draw the button in a row of their own
local has_row = { WorldView = true, SystemView = true, SectorView = true }
local window_flags = ui.WindowFlags { 'NoTitleBar', 'NoResize', 'NoMove', 'NoScrollbar', 'NoBackground', 'NoFocusOnAppearing', 'NoBringToFrontOnFocus', 'NoSavedSettings' }

-- On the other screens it is at the same place as on the flight screen: see displayAutoPilotWindow in autopilot-window.lua
ui.registerModule('game', { id = 'ai-button', draw = function()
	local view = Game.CurrentView()
	if not view or has_row[view] or ui.optionsWindow.isOpen or not AiButton.available() then return end

	local size = styles.MainButtonSize + ui.getWindowPadding() * 2
	ui.setNextWindowPos(Vector2(ui.screenWidth / 2 + ui.reticuleCircleRadius, ui.screenHeight - size.y), 'Always')
	ui.setNextWindowSize(size, 'Always')
	ui.window('AiButton', window_flags, AiButton.button)
end })

return AiButton

-- Change log (oldest first)
-- 2026-12-30 - cs55: first version.
-- 2027-01-01 - cs55: contentShown.
