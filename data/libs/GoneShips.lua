-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs47 -- CustomCodeDoc/change-sets/cs47-gone-ships.md
--
-- A script that keeps ships in its lists must take them off when they are gone. The event onShipDestroyed is not enough: a ship that jumps
-- away or is removed by a script sends none, and a hit can arrive after it. A ship that is gone cannot be saved: the game shows a warning.

local M = {}

-- Is this a ship that still exists? Nothing at all is not one: that is what a gone ship becomes in a saved game
function M.there(ship) return ship ~= nil and ship:exists() end

-- Takes the ships that are gone off lists that have ships as keys
function M.drop(...)
	for _, list in ipairs { ... } do
		for ship in pairs(list) do if not ship:exists() then list[ship] = nil end end
	end
end

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-29 - cs47: First version: ships that are gone are taken off the lists of the scripts.
--------------------------------------------------------------------------------------/
