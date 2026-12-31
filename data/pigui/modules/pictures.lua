-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs81 -- CustomCodeDoc/change-sets/cs81-ai-pictures.md
--
-- The player has taken a picture with F12 (src/Pi.cpp): say where the file is. It comes after the picture, so it is not in it.

local AIBridge = require 'AIBridge'
local Notification = require 'pigui.libs.notification'
local ui = require 'pigui'
local lui = require 'Lang'.GetResource('ui-core')

ui.registerModule('notification', { id = 'player-pictures', draw = function()
	local file, width, _, folder = AIBridge.NextPlayerPicture()
	if not file then return end
	if width == 0 or file == '' then
		Notification.add(Notification.Type.Error, lui.PICTURE_NOT_SAVED, folder)
	else
		Notification.add(Notification.Type.Info, lui.PICTURE_SAVED, file .. '\n' .. folder)
	end
end })

-- Change log (oldest first)
-- 2026-12-31 - First version, for cs81.
