-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs95 -- CustomCodeDoc/change-sets/cs95-radio-and-notices.md
-- What the ship itself reports floats at the left of the flight screen, below the short list of the radio, and fades.
-- The Log Book keeps it.

local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local ui = require 'pigui'
local gameView = require 'pigui.views.game'
local Destination = require 'pigui.modules.destination'
local MessageList = require 'pigui.modules.message-list'

local colors = ui.theme.colors
local MOST = 4         -- notices at once
local SHOWN_S = 20     -- seconds of the player, at any speed of time. Chris chose both times on 2027-01-01
local IMPORTANT_S = 60
local FADE_S = 1.5     -- at the end of that time

local Notices = { shown = {} } -- the newest first: text, times, priority, color, ends

local function important(notice) return type(notice.priority) == 'number' and notice.priority > 0 end

-- now: in seconds of the player
function Notices.add(line, now)
	local shown = Notices.shown
	local text = ((line.sender or '') ~= '' and line.sender .. ': ' or '') .. line.text
	local times = 1
	for i, notice in ipairs(shown) do
		if notice.text == text then times = notice.times + 1 table.remove(shown, i) break end
	end
	local notice = { text = text, times = times, priority = line.priority, color = Destination.logColor(line) }
	notice.ends = now + (important(notice) and IMPORTANT_S or SHOWN_S)
	table.insert(shown, 1, notice)
	if #shown <= MOST then return end
	-- the oldest one goes that is not important, and never the new one
	for i = #shown, 2, -1 do if not important(shown[i]) then table.remove(shown, i) return end end
	table.remove(shown)
end

function Notices.dropOld(now)
	for i = #Notices.shown, 1, -1 do if Notices.shown[i].ends <= now then table.remove(Notices.shown, i) end end
end

MessageList.onNotice = function(line) Notices.add(line, Engine.nowTime) end
Event.Register('onGameStart', function() Notices.shown = {} end)
Event.Register('onGameEnd', function() Notices.shown = {} end)

local function colorOf(notice)
	if notice.color then return notice.color end
	return notice.priority == 2 and colors.alertRed or important(notice) and colors.alertYellow or colors.reticuleCircle
end

local window_flags = ui.WindowFlags { 'NoTitleBar', 'NoResize', 'NoFocusOnAppearing', 'NoBringToFrontOnFocus', 'NoSavedSettings', 'NoScrollbar', 'NoInputs', 'NoBackground' }

gameView.registerModule('ship-notices', {
	showInHyperspace = true,
	draw = function()
		local now, sidebar = Engine.nowTime, gameView.leftSidebar
		Notices.dropOld(now)
		if #Notices.shown == 0 or sidebar.displaySize.x == 0 then return end

		-- The short list has the top eighth of the screen (comms.lua). Beside a panel that is open, so that a warning is never hidden
		local height = ui.screenHeight / 8
		local pos = sidebar.displayPos + Vector2(sidebar.displayAlpha > 0 and sidebar.displaySize.x + ui.getWindowPadding().x or 0, height)
		ui.setNextWindowPos(pos, 'Always')
		ui.setNextWindowSize(Vector2(ui.screenWidth / 4.5, height * 1.5), 'Always')
		ui.window('ShipNotices', window_flags, function()
			ui.withFont(ui.fonts.pionillium.details, function()
				ui.pushTextWrapPos(0.0)
				for _, notice in ipairs(Notices.shown) do
					local color = colorOf(notice):opacity(math.min(1, (notice.ends - now) / FADE_S))
					ui.textColored(color, notice.text .. (notice.times > 1 and ' x ' .. notice.times or ''))
				end
				ui.popTextWrapPos()
			end)
		end)
	end
})

return Notices

-- Change log (oldest first)
-- 2027-01-01 - cs95: First version, for B-387.
-- 2027-01-01 - cs95: The notices stay twice as long.
