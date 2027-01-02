// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs25 -- CustomCodeDoc/change-sets/cs25-fight-dodging.md
// How fast a ship closes in on its target in a fight. Only numbers here, so that src/test can check them.

#ifndef _FIGHTDISTANCE_H
#define _FIGHTDISTANCE_H

#include <algorithm>
#include <cmath>

namespace FightDistance {

	// The part of its own braking that a ship always counts on. Without it, a target that brakes toward the ship harder than the ship itself
	// can brake made the sum negative, and the ship thrust away from a target that was still flying off (B-434)
	static constexpr double LEAST_BRAKING = 0.25;

	// The speed toward the target at which the ship can still stop at the wanted distance. Negative: away from it.
	// reverse: how hard the ship brakes. targetAway: how hard the target speeds up away from the ship, negative when it comes toward it
	inline double WantedSpeed(double distance, double wanted, double reverse, double targetAway)
	{
		const double braking = std::max(reverse + targetAway, LEAST_BRAKING * reverse);
		const double speed = std::sqrt(2.0 * braking * std::abs(distance - wanted));
		return distance > wanted ? speed : -speed;
	}
} // namespace FightDistance

#endif
