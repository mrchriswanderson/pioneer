// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: B-359 -- CustomCodeDoc/change-sets/cs52-real-rocks.md sec. 5
// Keeps a ship that goes after rocks above the ground. Only numbers here, so that src/test can fly it against walls and ridges.

#ifndef _GROUNDAHEAD_H
#define _GROUNDAHEAD_H

#include "vector3.h"

#include <algorithm>
#include <cmath>

namespace GroundAhead {

	static constexpr double LOWEST = 120.0;		// metres above the ground
	static constexpr double ENOUGH = 80.0;		// metres above a hill: from here on the ship flies on. It comes to LOWEST slower and slower, and would wait for ever
	static constexpr double STAND_OFF = 30.0;	// metres in front of a hill that is too high
	static constexpr double LOOK_SECONDS = 3.0; // the ship looks so much farther ahead than the way it needs to stop
	static constexpr double LOOK_LEAST = 50.0;	// metres
	static constexpr double LOOK_STEP = 15.0;	// metres between two looks. Amalthea has walls and ridges that are thinner than 60 m
	static constexpr int LOOK_MOST = 150;		// looks

	// The velocity that the ship may have, when it wants to have "want". All in the frame that turns with the ground. "height" gives the height of
	// a place above the ground. The ship keeps LOWEST metres above the ground below it and ahead of it: it climbs when it is lower, sinks only as
	// fast as it can brake, and flies towards a hill only as fast as it can stop in front of it, until it has climbed enough. The collision with
	// the ground does not protect the ship: a ship that flies level into a slope goes in without harm, and stays inside (issue 354).
	// "reach" is the way to the piece: a hill behind it must not keep the ship away from it.
	template <typename Height>
	vector3d KeepAbove(const Height &height, const vector3d &pos, const vector3d &velocity, vector3d want, double brake, double reach)
	{
		const vector3d up = pos.NormalizedSafe();
		double lift = LOWEST - height(pos); // metres that the ship has to climb. Negative: so much room is below it

		// once where it wants to go, and once where it still drifts
		const vector3d wanted = want - want.Dot(up) * up, drift = velocity - velocity.Dot(up) * up;
		double fastest = -1.0; // m/s towards what it wants. Negative: no hill is there
		for (const bool drifting : { false, true }) {
			const vector3d way = drifting ? drift : wanted;
			const double speed = way.Length();
			if (speed < 0.1) continue;
			const vector3d dir = way / speed;
			const double stop = speed * LOOK_SECONDS + speed * speed / (2.0 * brake);
			// Only the way along the ground counts: a wall beside a rock that is right below the ship must not keep the ship up
			const double look = drifting ? stop : std::min(std::max(LOOK_LEAST, stop), reach * speed / want.Length());
			const int steps = std::clamp(int(look / LOOK_STEP) + 1, 1, LOOK_MOST);
			const double step = look / steps;
			for (int i = 1; i <= steps; i++) {
				const double rise = LOWEST - height(pos + i * step * dir);
				lift = std::max(lift, rise);
				if (rise <= LOWEST - ENOUGH || drifting) continue;
				const double most = sqrt(2.0 * brake * std::max(0.0, i * step - STAND_OFF));
				if (fastest < 0.0 || most < fastest) fastest = most;
			}
		}
		if (fastest >= 0.0 && wanted.Length() > fastest) want -= wanted * (1.0 - fastest / wanted.Length());

		const double climb = lift > 0.0 ? std::min(0.5 * lift, sqrt(2.0 * brake * lift)) : -sqrt(-2.0 * brake * lift);
		if (want.Dot(up) < climb) want += (climb - want.Dot(up)) * up;
		return want;
	}

	// The part of a change of velocity that the thrusters can do now, in the right direction. AIChangeVelBy cuts each axis of the ship by itself: when
	// a tilted ship wants to climb hard, that pushes it sideways too, and into the wall that it climbs. All in the axes of the ship.
	// "first" is done before "second" gets what is left. "right" and "left" are the most that the thrusters can do towards + and - of each axis.
	inline vector3d Possible(const vector3d &first, const vector3d &second, const vector3d &right, const vector3d &left)
	{
		vector3d sum(0.0);
		for (const vector3d &part : { first, second }) {
			double share = 1.0;
			for (int i = 0; i < 3; i++) {
				if (std::abs(part[i]) < 1e-9) continue;
				const double room = part[i] > 0.0 ? right[i] - sum[i] : left[i] + sum[i];
				share = std::min(share, std::max(0.0, room / std::abs(part[i])));
			}
			sum += share * part;
		}
		return sum;
	}

	// The same for a change that is split at the ground: a ship that is too fast sideways brakes first, otherwise it climbs first
	inline vector3d Change(const vector3d &velocity, const vector3d &want, const vector3d &up, const vector3d &right, const vector3d &left)
	{
		const vector3d change = want - velocity;
		const vector3d climb = change.Dot(up) * up, side = change - climb;
		return side.Dot(velocity) < 0.0 ? Possible(side, climb, right, left) : Possible(climb, side, right, left);
	}

} // namespace GroundAhead

#endif
