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

	// The autopilot flies around a planet after a station only when it is nearer to the planet than this many times the station's distance from it.
	// A heavy ship that comes from far away began to fly around when it still had the whole way to brake, and then its fuel was not enough (B-400)
	static constexpr double CHASES_WITHIN = 3.0;
	// The part of the braking that is kept in reserve for a station that goes around its planet while the ship brakes: it comes towards the ship
	// and flies away from it in turns, with several km/s
	static constexpr double ORBIT_RESERVE = 0.25;

	// FORK: cs97 -- calc_ivel in src/ship/Propulsion.cpp flies at 0.9 of the speed from which the ship could just stop, so it brakes with this part
	static constexpr double BRAKE_PART = 0.81;

	// Seconds of game time that must be left for 10x, 100x, 1000x and 10000x. At 10000x one step of the physics is 167 seconds, so some 22 steps are left at its limit, and 36 and 72 at the next two.
	// THESE ARE THE NUMBERS TO CHANGE when the autopilot should slow time down earlier or later. Chris chose them on 2026-12-31.
	// Time goes at 1x for the last 30 seconds, so that the AI and the player can look and act.
	static constexpr double SECONDS_AT_1X = 30.0;
	static constexpr double SECONDS_FOR[4] = { SECONDS_AT_1X, 120.0, 600.0, 3600.0 };
	// The AI cannot overrule the slowdown for the goal itself when it is nearer than this: at 10000x one step of the physics is 167 seconds, and
	// the ship would fly through the station. So it is longer than the limit for 100x, and does not follow it
	static constexpr double LAST_SECONDS = 300.0;
	// Time speeds up again only when there is this much more, or it would jump up and down at a limit
	static constexpr double MARGIN_UP = 1.25;
	// After a step down, time stays slow for this many real seconds. Each step down takes back the last step of thrust (Ship::TimeAccelAdjust),
	// so when time jumped up and down in every frame, a ship at full thrust hardly moved and sank towards a moon (B-341)
	static constexpr double HOLD_SECONDS = 3.0;
	// Something is in the way when the ship passes it within its radius and this part of the distance, because the ship can still turn
	static constexpr double PATH_WIDTH = 0.25;
	// This near its goal, in metres, the direction does not matter: the ship may be flying around a moon to the far side
	static constexpr double NEAR_GOAL = 10000e3;

	// The direction the autopilot flies in trembles by some 0.0005 at 1x. When the ship follows that in every step, its turning thrusters burn
	// ten times as much as its engines (B-251). So it comes on target in about this many seconds. At 100x and more a step is longer than this, and nothing changes
	static constexpr double AIM_SECONDS = 0.5;

	// A ship that comes out of its bay is still inside the station, and some bays lead out through its middle. For so many seconds,
	// or until it is out, it flies straight on, because on every other way there may be a wall
	static constexpr double SECONDS_TO_LEAVE = 120.0;

	// Is a ship still on its way out? Metres and m/s along the way that its bay points, from where the bay released it.
	// A little back is allowed, because the bay releases it with a small speed of its own
	inline bool OnTheWayOut(double along, double speed) { return along > -20.0 && speed > -5.0; }

	// How hard the ship brakes on its way to the target. Both fall: the ship by the gravity where it is, and a moon or an
	// orbital station by the gravity where that is. Only the difference helps or hurts.
	inline double BrakingAccel(double thrustAccel, const vector3d &dirToTarget, const vector3d &shipFall, const vector3d &targetFall)
	{
		return thrustAccel - (shipFall - targetFall).Dot(dirToTarget);
	}

	// Which part of the target's fall counts for a braking that takes so many seconds? All of it when the target hardly moves around its planet in that time.
	// A station near a planet goes around several times while a ship comes from another planet: its fall points to all sides and adds up to nothing.
	// The ship counted on it, braked too late and flew past at 80 km/s (B-400). 'radius' is how far the target is from the middle of the planet
	inline double LastingFall(double seconds, double fall, double radius)
	{
		return radius > 0.0 ? 1.0 / (1.0 + 0.25 * seconds * seconds * fall / radius) : 1.0;
	}

	// Does a ship that leaves a moon or planet come nearer than 'radius' to its middle, when it thrusts in this direction from now on,
	// for at most so many seconds? 'gm' is its gravity times distance squared
	inline bool ThrustsInto(vector3d pos, vector3d vel, const vector3d &thrust, double gm, double radius, double seconds = INFINITY)
	{
		const double accel = thrust.Length();
		if (accel <= 0.0) return false;
		const double step = sqrt(2.0 * pos.Length() / accel) / 25.0;
		for (int i = 0; i < 75 && i * step < seconds; i++) {
			if (vel.Dot(pos) >= 0.0 && thrust.Dot(pos) >= 0.0) return false; // from here on it only gets farther away
			vel += (thrust - pos * (gm / (pos.LengthSqr() * pos.Length()))) * step;
			pos += vel * step;
			if (pos.LengthSqr() < radius * radius) return true;
		}
		return false;
	}

	// The fewest seconds in which a ship can come to a stand after this distance: it speeds up, turns and brakes. When it is so fast
	// that it can only brake, this is an even braking. 'closing' is its speed towards there, below zero when it moves away.
	// A ship that hardly moves counts too: at 10000x it gains some 2 km/s in one step of the physics.
	inline double SecondsToStop(double distance, double closing, double accel)
	{
		if (closing > 0.0 && 2.0 * accel * distance <= closing * closing) return 2.0 * distance / closing;
		if (accel <= 0.0) return closing > 0.0 ? 2.0 * distance / closing : INFINITY;
		const double soonest = (2.0 * sqrt(accel * distance + 0.5 * closing * closing) - closing) / accel;
		// At 10x a step adds only some 2 m/s, so a slow ship beside a station does not need 1x, and the docking does not take so long
		const double atThisSpeed = closing > 0.0 ? 2.0 * distance / closing : INFINITY;
		return std::max(soonest, std::min(atThisSpeed, SECONDS_FOR[0] * MARGIN_UP));
	}

	// FORK: cs97 -- CustomCodeDoc/change-sets/cs97-calm-map.md
	// Seconds until the autopilot arrives, from what it does: it speeds up, stops pushing 'turn' seconds before it has to brake, and brakes until
	// 'endSpeed' is left. 'closing' is its speed towards the goal, below zero when it moves away. 'topSpeed' is where it stops speeding up to save fuel
	inline double SecondsToArrive(double distance, double closing, double endSpeed, double accel, double brake, double turn, double topSpeed)
	{
		if (distance <= 0.0) return 0.0;
		if (accel <= 0.0 || brake <= 0.0) return INFINITY;
		const double braking = BRAKE_PART * brake, end2 = BRAKE_PART * endSpeed * endSpeed;
		const double coast = turn * brake / braking; // until the speed from which it must brake has come down to the speed it has
		// the fastest speed p on the way: (p*p - closing*closing) / (2 accel) + coast * p + (p*p - end2) / (2 braking) = distance
		const double a = 0.5 / accel + 0.5 / braking, c = -distance - 0.5 * closing * closing / accel - 0.5 * end2 / braking;
		const double fastest = (sqrt(coast * coast - 4.0 * a * c) - coast) / (2.0 * a);
		if (fastest <= closing) { // it speeds up no more: it flies on, and then brakes
			const double toBrake = std::max(closing * closing - end2, 0.0) / (2.0 * braking);
			if (toBrake >= distance) return 2.0 * distance / (closing + std::min(sqrt(end2), closing));
			return (distance - toBrake) / closing + std::max(closing - sqrt(end2), 0.0) / braking;
		}
		const double top = std::max(std::min(fastest, topSpeed), std::max(closing, 1e-3));
		const double speedsUp = (top * top - closing * closing) / (2.0 * accel), slowsDown = std::max(top * top - end2, 0.0) / (2.0 * braking);
		return (top - closing) / accel + std::max(distance - speedsUp - slowsDown, 0.0) / top + std::max(top - sqrt(end2), 0.0) / braking;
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

	// After a step down, time stays slow for a moment (HOLD_SECONDS). That counts only at the speed it went down to. When time went to 1x
	// for another reason, the game time that was left lasted up to 50 minutes there, whatever speed was asked for (B-428)
	struct Hold {
		double until = 0.0; // game time
		int level = -1;

		void Begin(double now, int downTo, double rate)
		{
			until = now + HOLD_SECONDS * rate;
			level = downTo;
		}
		bool Holds(double now, int current) const { return current == level && now < until; }
	};
} // namespace AutopilotArrival

#endif
