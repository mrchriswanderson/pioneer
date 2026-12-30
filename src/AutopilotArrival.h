// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md
// How hard the autopilot can brake, and how fast time may run while it arrives. Only numbers here, so that src/test can check them.

#ifndef _AUTOPILOTARRIVAL_H
#define _AUTOPILOTARRIVAL_H

#include "vector3.h"

#include <algorithm>
#include <cmath>

namespace AutopilotArrival {

	// Seconds of game time that must be left for 10x, 100x, 1000x and 10000x. About 3 real seconds, or 200 physics steps, are left at each limit.
	// THESE ARE THE NUMBERS TO CHANGE when the autopilot should slow time down earlier or later.
	static constexpr double SECONDS_FOR[4] = { 30.0, 300.0, 3600.0, 36000.0 };
	// Time speeds up again only when there is this much more, or it would jump up and down at a limit
	static constexpr double MARGIN_UP = 1.25;
	// Something is in the way when the ship passes it within its radius and this part of the distance, because the ship can still turn
	static constexpr double PATH_WIDTH = 0.25;
	// This near its goal, in metres, the direction does not matter: the ship may be flying around a moon to the far side
	static constexpr double NEAR_GOAL = 10000e3;

	// How hard the ship brakes on its way to the target. Both fall: the ship by the gravity where it is, and a moon or an
	// orbital station by the gravity where that is. Only the difference helps or hurts.
	inline double BrakingAccel(double thrustAccel, const vector3d &dirToTarget, const vector3d &shipFall, const vector3d &targetFall)
	{
		return thrustAccel - (shipFall - targetFall).Dot(dirToTarget);
	}

	// Seconds until a ship that brakes evenly would stand at the body's surface. A ship that does not brake hits it in half of that.
	// Infinite when the ship does not come near.
	// toBody and shipVel: the body's place seen from the ship, and the ship's velocity seen from the body.
	inline double SecondsToReach(const vector3d &toBody, const vector3d &shipVel, double radius)
	{
		const double speed = shipVel.Length();
		if (speed < 1.0) return INFINITY;
		const vector3d dir = shipVel / speed;
		const double along = toBody.Dot(dir);
		if (along <= 0.0) return INFINITY; // it moves away
		if ((toBody - dir * along).Length() > radius + PATH_WIDTH * along) return INFINITY;
		return 2.0 * std::max(toBody.Length() - radius, 0.0) / speed;
	}

	// The same for the goal of the autopilot. It always counts, also when the ship flies sideways a little, unless it is far and the ship moves away
	inline double SecondsToGoal(const vector3d &toBody, const vector3d &shipVel, double radius)
	{
		const double speed = shipVel.Length(), distance = std::max(toBody.Length() - radius, 0.0);
		if (speed < 1.0 || (distance > NEAR_GOAL && toBody.Dot(shipVel) <= 0.0)) return INFINITY;
		return 2.0 * distance / speed;
	}

	// Does the ship hit it when it neither brakes nor turns?
	inline bool OnCourseToHit(const vector3d &toBody, const vector3d &shipVel, double radius)
	{
		const vector3d dir = shipVel.NormalizedSafe();
		const double along = toBody.Dot(dir);
		return along > 0.0 && (toBody - dir * along).Length() < radius;
	}

	// The fastest level: 0 is 1x, 1 is 10x, up to 4 for 10000x. 'current' is the level now
	inline int FastestLevel(double seconds, int current)
	{
		int level = 0;
		for (int i = 0; i < 4; i++)
			if (seconds >= SECONDS_FOR[i] * (i + 1 > current ? MARGIN_UP : 1.0)) level = i + 1;
		return level;
	}
} // namespace AutopilotArrival

#endif
