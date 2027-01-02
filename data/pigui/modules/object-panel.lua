-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs96 -- CustomCodeDoc/change-sets/cs96-data-panel.md
-- The panel for the object that was clicked. Here are its drawing, and its window on the flight screen: at the lower right until the player
-- moves it. system-view-ui.lua draws the same lines in the panel of the system map. What they say comes from object-data.lua.
-- It takes the place of flight-ui/target-scanner.lua, which knew only ships and hyperspace clouds.

local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Lang = require 'Lang'
local AiButton = require 'pigui.modules.ai-button'
local ObjectData = require 'pigui.modules.object-data'
local gameView = require 'pigui.views.game'
local ui = require 'pigui'

local lc = Lang.GetResource('core')
local lui = Lang.GetResource('ui-core')
local colors = ui.theme.colors
local icons = ui.theme.icons
local fonts = ui.fonts.pionillium

-- In the settings of the game, not in the saved game. 0 when it was never used
local PLACE, PLACE_X, PLACE_Y = 'ObjectPanelCorner', 'ObjectPanelX', 'ObjectPanelY' -- corner 1 to 4, and how far from it in pixels
local FACTS = 'ObjectPanelFacts'                                                   -- 1 when the facts are open on the flight screen

local ObjectPanel = {
	-- system-view-ui.lua sets this: show a body in the system map
	showOnMap = function(body) end
}

-- ---------------------------------------------------------------------------------------------------------------------
-- Drawing

-- Where the values start: as far right as the widest one allows
local function valueColumn(width, ...)
	local widest = ui.calcTextSize('100%').x
	for _, lines in ipairs({ ... }) do
		for _, line in ipairs(lines) do
			if line[2] then widest = math.max(widest, ui.calcTextSize(line[2]).x) end
		end
	end
	return math.max(width - widest, width * 0.35)
end

local function drawLine(line, left, width, column)
	local gap = ui.getItemSpacing().x
	if line.note then
		ui.pushTextWrapPos(left + width)
		ui.textColored(colors.fontDim, line.note)
		ui.popTextWrapPos()
		return
	end
	local name = line.heading or line[1]
	if line.heading then
		ui.spacing()
		ui.textColored(colors.fontDim, line.heading:upper())
	else
		ui.text(name)
	end
	if line.gauge then
		local percent = math.clamp(line.gauge, 0, 100)
		ui.sameLine(left + column)
		local at, height = ui.getCursorScreenPos(), ui.getTextLineHeight()
		ui.text(string.format('%d%%', math.floor(percent + 0.5)))
		local from = Vector2(at.x - column + ui.calcTextSize(name).x + gap, at.y + height * 0.15)
		local to = Vector2(at.x - gap, at.y + height * 0.85)
		if to.x > from.x then
			ui.addRectFilled(from, to, colors.gaugeBackground, 0, ui.RoundCornersNone)
			ui.addRectFilled(from, Vector2(from.x + (to.x - from.x) * percent / 100, to.y), line.color, 0, ui.RoundCornersNone)
		end
		return
	end
	local value = line.heading and line.value or line[2]
	if not value then return end
	local size = ui.calcTextSize(value).x
	local at = line.heading and width - size or math.min(column, width - size)
	if ui.calcTextSize(name).x + gap <= at then ui.sameLine(left + at) else ui.setCursorPos(Vector2(left + math.max(width - size, 0), ui.getCursorPos().y)) end
	if line.heading then ui.textColored(colors.fontDim, value) else ui.text(value) end
end

-- The lines of ObjectData.of at the cursor, 'width' pixels wide. facts: draw those that can be folded away too
function ObjectPanel.draw(data, width, facts)
	local left = ui.getCursorPos().x
	if data.stand then
		ui.pushTextWrapPos(left + width)
		ui.textColored(data.stand_color, data.stand)
		ui.popTextWrapPos()
	end
	local shown = facts and data.facts or {}
	local column = valueColumn(width, data.lines, shown)
	for _, line in ipairs(data.lines) do drawLine(line, left, width, column) end
	for _, line in ipairs(shown) do drawLine(line, left, width, column) end
end

-- As the round menu of the right mouse button does it. The combat target stays the combat target
function ObjectPanel.flyTo(body)
	local player = Game.player
	if (player['autopilot_cap'] or 0) < 1 then
		Game.AddCommsLogLine(lc.NO_AUTOPILOT_INSTALLED)
		return
	end
	player:SetFlightControlState('CONTROL_AUTOPILOT')
	player:AIFlyTo(body)
	if body ~= player:GetCombatTarget() then player:SetNavTarget(body) end
	ui.playSfx('OK')
end

function ObjectPanel.flyButton(body)
	if body == Game.player then return end
	local able = (Game.player['autopilot_cap'] or 0) >= 1
	if ui.button('Fly there', nil, not able and ui.theme.buttonColors.disabled or nil, not able and lc.NO_AUTOPILOT_INSTALLED or nil) then ObjectPanel.flyTo(body) end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Which object the flight screen shows: the target that was chosen last, by the player or by the AI

local last = {}    -- the targets of the frame before
local newest       -- 'nav' or 'combat'
local closed       -- the player closed the panel for this body

local function shownBody()
	local player = Game.player
	local now = { nav = player:GetNavTarget(), combat = player:GetCombatTarget() }
	for _, kind in ipairs({ 'nav', 'combat' }) do
		if now[kind] ~= last[kind] then
			if now[kind] then newest, closed = kind, nil end
			last[kind] = now[kind]
		end
	end
	local body = now[newest] or now.nav or now.combat
	if body and body:exists() and body ~= closed then return body end
end

local function forget() last, newest, closed = {}, nil, nil end
Event.Register('onGameStart', forget)
Event.Register('onGameEnd', forget)

-- ---------------------------------------------------------------------------------------------------------------------
-- The window on the flight screen

local place -- { right =, bottom =, x =, y = }: the nearest corner, and how far from it. Nil: the lower right
local size = Vector2(0, 0)
local LEAST_HEIGHT = 0.15 -- of the screen. With less room, the panel goes under the window of the AI copilot
local grab  -- while the player moves it: from its upper left corner to the mouse

local function loadPlace()
	local corner = Engine.SettingsGetInt(PLACE)
	if corner < 1 or corner > 4 then return nil end
	return { right = corner % 2 == 0, bottom = corner > 2, x = Engine.SettingsGetInt(PLACE_X), y = Engine.SettingsGetInt(PLACE_Y) }
end
place = loadPlace()

local function savePlace()
	Engine.SettingsSetInt(PLACE, place and 1 + (place.right and 1 or 0) + (place.bottom and 2 or 0) or 0)
	Engine.SettingsSetInt(PLACE_X, place and math.floor(place.x + 0.5) or 0)
	Engine.SettingsSetInt(PLACE_Y, place and math.floor(place.y + 0.5) or 0)
	Engine.SaveSettings()
end

-- From the upper left corner of the panel to the nearest corner of the screen. It cannot leave the screen
function ObjectPanel.nearestCorner(pos, panel, screen)
	local x = math.clamp(pos.x, 0, math.max(screen.x - panel.x, 0))
	local y = math.clamp(pos.y, 0, math.max(screen.y - panel.y, 0))
	local right, bottom = x + panel.x / 2 > screen.x / 2, y + panel.y / 2 > screen.y / 2
	return { right = right, bottom = bottom, x = right and screen.x - panel.x - x or x, y = bottom and screen.y - panel.y - y or y }
end

local function move()
	if not grab then return end
	place = ObjectPanel.nearestCorner(ui.getMousePos() - grab, size, Vector2(ui.screenWidth, ui.screenHeight))
	if not ui.isMouseDown(0) then
		grab = nil
		savePlace()
	end
end

function ObjectPanel.isMoved() return place ~= nil end

function ObjectPanel.moveBack()
	place = nil
	savePlace()
end

local function factsOpen() return Engine.SettingsGetInt(FACTS) == 1 end

local function drawContent(body, width)
	local data = ObjectData.of(body)
	local left, button = ui.getCursorPos().x, Vector2(ui.getTextLineHeight() * 1.2)

	-- the name, and a button to close
	local top = ui.getCursorScreenPos()
	ui.addRectFilled(top, top + Vector2(width, fonts.heading.size * 1.2), colors.TableHeaderBg, 0, ui.RoundCornersNone)
	ui.withFont(fonts.heading, function() ui.text(data.name) end)
	ui.sameLine(left + width - button.x)
	if ui.iconButton('##close-object-panel', icons.cross, 'Close, until you choose a target again', ui.theme.buttonColors.transparent, button) then closed = body end
	if data.kind then
		ui.pushTextWrapPos(left + width)
		ui.text(data.kind)
		ui.popTextWrapPos()
	end

	local open = factsOpen()
	-- over the lines: they stay in sight when a long list scrolls
	ObjectPanel.flyButton(body)
	if body:GetSystemBody() or body:IsShip() or body:IsHyperspaceCloud() then
		ui.sameLine()
		if ui.button(lui.SHOW_IN_SYSTEM_MAP) then ObjectPanel.showOnMap(body) end
	end
	if data.facts then
		ui.sameLine()
		if ui.button(open and 'Less' or 'More') then
			Engine.SettingsSetInt(FACTS, open and 0 or 1)
			Engine.SaveSettings()
		end
	end
	ui.spacing()
	ObjectPanel.draw(data, width, open)
end

-- The height and the position over a planet stand at the lower right (planetary-info.lua): three lines. The panel starts over them
local function readoutHeight()
	return ui.withFont(fonts.body, function() return ui.getTextLineHeightWithSpacing() * 3 - ui.getItemSpacing().y + ui.getWindowPadding().y * 2 end)
end

-- How high the panel may be at the lower right: up to the window of the AI copilot, when that is over it. A longer list scrolls
local function roomOver(bottom, width, margin)
	local other = AiButton.window
	local room = bottom - margin
	if other and other.pos.x + other.size.x > ui.screenWidth - margin - width then
		local under = bottom - (other.pos.y + other.size.y) - ui.getItemSpacing().y
		if under >= ui.screenHeight * LEAST_HEIGHT then room = math.min(room, under) end
	end
	return room
end

local window_flags = ui.WindowFlags { 'NoTitleBar', 'NoResize', 'NoMove', 'NoSavedSettings', 'NoFocusOnAppearing', 'NoBringToFrontOnFocus' }

local function drawWindow()
	local body = shownBody()
	if not body then grab = nil return end
	local sidebar, margin = gameView.rightSidebar, ui.getWindowPadding().x * 1.5
	if sidebar.displaySize.x == 0 then return end -- the first frame
	move()

	local width = math.max(ui.timeWindowSize and ui.timeWindowSize.x or 0, ui.screenWidth / 5.5)
	local at = place or { right = true, bottom = true, x = margin, y = readoutHeight() }
	-- the window may have another size now
	local x = math.clamp(at.x, 0, math.max(ui.screenWidth - width, 0))
	local y = math.clamp(at.y, 0, math.max(ui.screenHeight - size.y, 0))
	-- an open panel of the sidebar has the place
	if sidebar.displayAlpha > 0 and at.right and x < sidebar.displaySize.x then return end

	ui.setNextWindowPos(Vector2(at.right and ui.screenWidth - x or x, at.bottom and ui.screenHeight - y or y), 'Always', Vector2(at.right and 1 or 0, at.bottom and 1 or 0))
	ui.setNextWindowSizeConstraints(Vector2(width, 0), Vector2(width, place and ui.screenHeight - margin * 2 or roomOver(ui.screenHeight - at.y, width, margin)))
	ui.setNextWindowSize(Vector2(width, 0), 'Always')
	ui.window('ObjectPanel', window_flags, function()
		size = ui.getWindowSize()
		ui.withFont(fonts.details, function()
			drawContent(body, ui.getContentRegion().x)
			if ui.isWindowHovered() then
				if ui.isMouseClicked(0) and not ui.isAnyItemActive() then grab = ui.getMousePos() - ui.getWindowPos() end
				if ui.isMouseReleased(1) then ui.openPopup('object-panel-menu') end
			end
			ui.popup('object-panel-menu', function()
				if ui.selectable('Back to the lower right', false, {}) then ObjectPanel.moveBack() end
			end)
		end)
	end)
end

gameView.registerModule('object-panel', { showInHyperspace = false, draw = drawWindow })

return ObjectPanel

-- Change log (oldest first)
-- 2027-01-01 - cs96: First version, for B-389, B-237 and B-399.
