// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs16 -- CustomCodeDoc/change-sets/cs16-ship-turning.md

#include "ShipTurning.h"

#include "Aabb.h"

#include <algorithm>
#include <cmath>

// Up to 6 turns a minute, most people stand a rotation without training. Above it, most get sick and disoriented
// quickly (NASA, OCHMO-TB-024).
static constexpr double MAX_RATE = 6.0 * 2.0 * M_PI / 60.0;
// NASA-STD-3001 Vol. 2 Rev. A, V2 6066: 115 degrees/s^2
static constexpr double MAX_ACCEL = 2.0;
// The same standard, figure 6: 1 g sideways, for as long as needed. It counts at the seat, not in the middle of the ship.
static constexpr double MAX_SEAT_ACCEL = 9.81;
// Where the crew sits, on the way from the middle to the bow
static constexpr double SEAT = 0.8;
// The part of "angular_thrust" in the ship files that is used. It is the one number here that was chosen by feel: with it,
// a small loaded ship turns around in 6 to 8 seconds (Chris). It is as much as some 5% of the ship's upward thrust, at bow and stern.
static constexpr double TURNING_THRUST = 0.35;

ShipTurning ShipTurning::FromSize(const Aabb &box)
{
	const vector3d size = box.max - box.min;
	const vector3d sqr(size.x * size.x, size.y * size.y, size.z * size.z);

	ShipTurning t;
	// a box that is equally heavy everywhere
	t.inertia = vector3d(sqr.y + sqr.z, sqr.x + sqr.z, sqr.x + sqr.y) * (1.0 / 12.0);
	// the thrusters that roll the ship sit at its sides, so they have a shorter lever than those at bow and stern
	t.torqueShare = vector3d(1.0, 1.0, std::min(size.x / size.z, 1.0)) * TURNING_THRUST;

	const double seat = std::max(-box.min.z * SEAT, 1.0);
	// Speeding up pushes the seat sideways and turning pulls it outwards. Each gets a share, so that both together stay below the limit.
	const double each = MAX_SEAT_ACCEL * M_SQRT1_2;
	t.maxRate = std::min(MAX_RATE, sqrt(each / seat));
	t.maxAccel = std::min(MAX_ACCEL, each / seat);
	return t;
}

double GetTurnTime(double angle, double accel, double maxRate)
{
	if (angle <= 0.0) return 0.0;
	if (accel <= 0.0) return INFINITY;
	const double topRate = sqrt(angle * accel); // when it speeds up half of the way
	if (topRate <= maxRate) return 2.0 * angle / topRate;
	return angle / maxRate + maxRate / accel;
}
