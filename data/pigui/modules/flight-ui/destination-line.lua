-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs57 -- CustomCodeDoc/change-sets/cs57-destination.md
-- The line below the circle of the flight screen: who flies where. The ship turns around to brake, so the frame at the
-- destination is often out of sight.

local ui = require 'pigui'
local gameView = require 'pigui.views.game'
local Destination = require 'pigui.modules.destination'

gameView.registerModule('destination-line', {
	showInHyperspace = false,
	draw = function()
		local body = Destination.flight()
		if not body then return end
		local text, color = Destination.describe(body)
		-- one line lower than the data of a planned maneuver
		local pos = ui.pointOnClock(gameView.center, ui.reticuleCircleRadius * 1.2, 6) + Vector2(0, ui.fonts.pionillium.medium.size * 2)
		Destination.drawText(pos, text, color)
	end
})
