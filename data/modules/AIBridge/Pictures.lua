-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs81 -- CustomCodeDoc/change-sets/cs81-ai-pictures.md
--
-- The AI looks at the screen: when it may, and what it is told with the picture. The picture itself is made in src/Pictures.cpp, from
-- what the game draws, and is a file. The copilot reads that file and gives it to the AI.

local AIBridge = require 'AIBridge'
local AiLimits = require 'AiLimits'
local Engine = require 'Engine'
local Format = require 'Format'
local Game = require 'Game'
local ui = require 'pigui'

local M = {}

local APART_S = 10 -- one picture is cheap for the AI, many are not
local WIDTH = { normal = 1456, full = 1920 }
local SCREENS = { WorldView = 'flight', SystemView = 'system map', SectorView = 'galaxy map', InfoView = 'ship information', StationView = 'station' }

local open  -- the picture that the AI waits for: { id, width, asked }
local last  -- when the one before was taken
local shown -- what was on the screen in the frame before

local function screen()
	local view = Game.CurrentView()
	return tostring(view) .. (view == 'SystemView' and Game.systemView:ShowsShips() and ' with ships' or '')
end

-- Why there can be no picture of what is on the screen now, or nil
local function why()
	if ui.optionsWindow.isOpen or ui.saveLoadWindow.isOpen then return 'the settings or the saved games are open on the screen, and those are not for you' end
	if Game.CurrentView() == 'SystemView' and Game.systemView:ShowsShips() then
		return 'the system map shows every ship, also those that our sensors do not know. Ask the captain to switch the ships off on that map, or use pioneer_radar'
	end
end

-- The AI asks for a picture. Stops with the reason when it cannot have one
function M.ask(id, a)
	AiLimits.check('pictures')
	for k in pairs(a) do if k ~= 'size' then error("unknown argument '" .. tostring(k) .. "'. Nothing was done.", 0) end end
	local width = WIDTH[a.size or 'normal']
	if not width then error("'size' must be normal or full. Nothing was done.", 0) end
	if open then error('a picture is being taken already. Nothing was done.', 0) end
	local left = last and APART_S - (Engine.nowTime - last) or 0
	if left > 0 then error(string.format('one picture in %d seconds. Try again in %d s. Nothing was done.', APART_S, math.ceil(left)), 0) end
	local reason = why()
	if reason then error(reason .. '. Nothing was done.', 0) end
	open = { id = id, width = width, asked = Engine.nowTime }
end

-- In every frame. 'answer' takes the id and the result, or nil and the reason why not
function M.update(answer)
	local now = screen()
	local same = now == shown
	shown = now
	if not open then return end
	if not open.taken then
		-- Only when the screen was the same in the frame before: the map of this frame may have been drawn before the player left it
		if not same then return end
		local reason = why()
		if not reason and not AIBridge.TakePicture(open.width) then reason = 'the picture before is not finished' end
		if reason then
			local id = open.id
			open = nil
			return answer(id, nil, reason .. '. Nothing was done.')
		end
		open.taken, last = true, Engine.nowTime
		open.result = { screen = SCREENS[Game.CurrentView()] or Game.CurrentView(), date = Format.Date(Game.time), time = Game.GetTimeAcceleration() }
		return
	end
	local file, width, height = AIBridge.NextPicture()
	if not file then return end
	local id, result = open.id, open.result
	open = nil
	if file == '' or width == 0 then return answer(id, nil, 'the picture could not be saved. Is the disk full? Nothing was done.') end
	result.file, result.width, result.height = file, width, height
	answer(id, result)
end

-- The flight has ended. Returns the id of the call that still waits
function M.stop()
	local id = open and open.id
	open, shown = nil, nil
	return id
end

return M

-- Change log (oldest first)
-- 2026-12-31 - First version, for cs81 (Chris: the AI takes pictures, to find faults more easily).
