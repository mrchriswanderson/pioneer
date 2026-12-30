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
	// The AI cannot overrule the slowdown for the goal itself when it is nearer than this: at 10000x the ship would fly through the station
	static constexpr double LAST_SECONDS = SECONDS_FOR[1];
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

	// The fewest seconds in which a ship can come to a stand after this distance: it speeds up, turns and brakes. When it is so fast
	// that it can only brake, this is an even braking. 'closing' is its speed towards there, below zero when it moves away.
	// A ship that hardly moves counts too: at 10000x it gains some 2 km/s in one step of the physics.
	inline double SecondsToStop(double distance, double closing, double accel)
	{
		if (closing > 0.0 && 2.0 * accel * distance <= closing * closing) return 2.0 * distance / closing;
		if (accel <= 0.0) return closing > 0.0 ? 2.0 * distance / closing : INFINITY;
		return (2.0 * sqrt(accel * distance + 0.5 * closing * closing) - closing) / accel;
	}

	// FORK: cs60 -- CustomCodeDoc/change-sets/cs60-arrival-time.md
	// How long the autopilot really needs, for the screen. It aims at 0.9 times the highest speed at which it could still stop
	// (calc_ivel in Propulsion.cpp), so it brakes with 0.9 * 0.9 of what the ship can do.
	static constexpr double BRAKING_PART = 0.81;
	static constexpr double HARDLY_ANY_FUEL = 0.1;
	// 'thrust' and 'braking' are in m/s2, 'closing' is the speed towards the goal, 'endSpeed' the speed it arrives with, 'topSpeed'
	// where it stops speeding up to save fuel. 'turnTime' is lost once, when it turns around to brake
	inline double SecondsToArrive(double distance, double closing, double thrust, double braking, double endSpeed, double topSpeed, double turnTime)
	{
		const double brake = BRAKING_PART * braking;
		if (thrust <= 0.0 || brake <= 0.0) return NAN;
		const double peak = sqrt(std::max(0.0, (2.0 * distance + closing * closing / thrust + endSpeed * endSpeed / brake) / (1.0 / thrust + 1.0 / brake)));
		if (closing > 0.0 && closing >= peak) return 2.0 * distance / (closing + endSpeed); // it brakes already
		if (topSpeed < HARDLY_ANY_FUEL * peak && closing < HARDLY_ANY_FUEL * peak) return NAN; // it only drifts, and no number would be right
		if (topSpeed >= peak || topSpeed <= std::max(closing, endSpeed)) {
			if (topSpeed >= peak) return (peak - closing) / thrust + (peak - endSpeed) / brake + turnTime;
			topSpeed = std::max(closing, endSpeed); // no fuel to speed up: it coasts
			if (topSpeed <= 0.0) return NAN;
		}
		const double speedingUp = (topSpeed * topSpeed - closing * closing) / (2.0 * thrust), slowingDown = (topSpeed * topSpeed - endSpeed * endSpeed) / (2.0 * brake);
		return (topSpeed - closing) / thrust + (topSpeed - endSpeed) / brake + (distance - speedingUp - slowingDown) / topSpeed + turnTime;
	}

	// Is the body on the way in this direction? The way is wide, because the ship can still turn
	inline bool OnTheWay(const vector3d &toBody, const vector3d &way, double radius)
	{
		const vector3d dir = way.NormalizedSafe();
		const double along = toBody.Dot(dir);
		return along > 0.0 && (toBody - dir * along).Length() <= radius + PATH_WIDTH * along;
	}

	// Seconds until the ship can be at a body that is on its way: where it flies now, or between it and the goal of the autopilot.
	// Infinite for all others. Everything is seen from the ship, and shipVel from the body.
	inline double SecondsToReach(const vector3d &toBody, const vector3d &shipVel, double radius, double accel, const vector3d &toGoal)
	{
		const double distance = std::max(toBody.Length() - radius, 0.0), speed = shipVel.Length();
		if (speed >= 1.0 && OnTheWay(toBody, shipVel, radius)) return SecondsToStop(distance, speed, accel);
		if (toBody.LengthSqr() < toGoal.LengthSqr() && OnTheWay(toBody, toGoal, radius)) return SecondsToStop(distance, shipVel.Dot(toBody.NormalizedSafe()), accel);
		return INFINITY;
	}

	// The same for the goal itself. It always counts, also when the ship flies sideways or away from it
	inline double SecondsToGoal(const vector3d &toBody, const vector3d &shipVel, double radius, double accel)
	{
		const double distance = std::max(toBody.Length() - radius, 0.0), closing = shipVel.Dot(toBody.NormalizedSafe());
		return SecondsToStop(distance, distance > NEAR_GOAL && closing <= 0.0 ? closing : shipVel.Length(), accel);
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
