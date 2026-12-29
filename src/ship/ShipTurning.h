// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs16 -- CustomCodeDoc/change-sets/cs16-ship-turning.md

#ifndef SHIPTURNING_H
#define SHIPTURNING_H

#include "vector3.h"

struct Aabb;

// How a ship with a crew turns: from its real size and weight, and within what the crew can stand.
// The axes are those of the ship: x is pitch, y is yaw, z is roll. The bow is at -z.
struct ShipTurning {
	vector3d inertia;	  // m^2. Times the mass, this is how hard the ship is to turn
	vector3d torqueShare; // how much of the ship's turning thrust works on each axis
	double maxRate;		  // rad/s
	double maxAccel;	  // rad/s^2

	static ShipTurning FromSize(const Aabb &box);
};

// Seconds to turn by an angle in radians, from rest to rest: speed up, turn at the highest rate, slow down
double GetTurnTime(double angle, double accel, double maxRate);

#endif /* SHIPTURNING_H */
