-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs91 -- CustomCodeDoc/change-sets/cs91-people-here.md
-- The list "People here" in the lobby of a station (01-lobby.lua), and the window to talk to them.

local ChatForm = require 'pigui.libs.chat-form'
local Game = require 'Game'
local Lang = require 'Lang'
local ModalWindow = require 'pigui.libs.modal-win'
local StationView = require 'pigui.views.station-view'
local ui = require 'pigui'

local l = Lang.GetResource('module-people')
local pionillium, orbiteer, colors = ui.fonts.pionillium, ui.fonts.orbiteer, ui.theme.colors
local sizes = ui.rescaleUI({ window = Vector2(700, 0), button = Vector2(0, 24) }, Vector2(1600, 900))

local M = {}

local people = {}
local form

local window = ModalWindow.New('peopleHereWindow', function() if form then form:render() end end, function(_, draw)
	ui.setNextWindowPosCenter('Always')
	ui.setNextWindowSize(sizes.window, 'Always')
	ui.withStyleColors({ PopupBg = colors.modalBackground }, draw)
end)

function M.refresh()
	local station = Game.player:GetDockedWith()
	-- not at the top of the file: the scripts of the game are loaded after those of the screens, and their order matters
	people = station and require 'modules.People.Here'.list(station) or {}
end

-- Opens the window to talk to one of the list, and returns it
local function talk(who)
	form = ChatForm.New(function(f, option) return who.talk(f, nil, option) end, nil, -- an advert has its number in the middle
		function() window:close(); M.refresh() end, function() end, 0, StationView,
		{ buttonSize = Vector2(sizes.button.x, sizes.button.y) })
	form.goodbye = l.GOODBYE
	window:open()
	return form
end
M.talk = talk

function M.draw()
	if #people == 0 then return end
	ui.newLine()
	ui.withFont(orbiteer.body, function() ui.text(l.PEOPLE_HERE) end)
	ui.withFont(pionillium.body, function()
		for i, who in ipairs(people) do
			ui.withID('person' .. i, function()
				if ui.button(l.TALK, Vector2(0, 0)) and not Game.paused then talk(who) end
			end)
			ui.sameLine()
			ui.text(who.char.name .. ', ' .. who.char.title)
			ui.sameLine()
			ui.withStyleColors({ Text = colors.fontDim }, function() ui.text(who.note) end)
		end
	end)
end

return M
