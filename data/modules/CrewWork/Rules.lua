-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs67 -- CustomCodeDoc/2026-12-30-spare-parts.md, sec. 3
--
-- What people on board can do where, and how long it takes. All in one place, because it will change (B-332).

return {
	HOURS = 2, HOURS_PER_TON = 4, -- for one person with just enough skill
	-- The heaviest part that people can move, in tons, and if they can work on the hull. The rest needs a yard
	FLIGHT = { tons = 1, hull = false },
	GROUND = { tons = 2, hull = true },
	-- Decided (Chris, 2026-12-30): a good engineer can fit a hyperdrive up to this class anywhere, whatever it weighs
	DRIVE = { class = 2, level = 4 },
	-- To mend the hull with metal alloys, anywhere
	HULL = { level = 1 },
	-- Damaged parts (cs74): for each so many percent of hull that are lost, one part loses from 'least' to 'most' of its condition, down to 'floor'
	DAMAGE = { hull = 5, least = 0.1, most = 0.3, floor = 0.1 },
	-- To repair a part with metal alloys: how good it gets, and if a part on the hull can be repaired in flight. A yard makes it as new
	MEND = { best = 0.75, hull_in_flight = false },
}
