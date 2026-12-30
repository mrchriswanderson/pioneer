// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs16 -- CustomCodeDoc/change-sets/cs16-ship-turning.md

#ifndef SHIPTURNING_H
#define SHIPTURNING_H

#include "vector3.h"

#include <vector>

struct Aabb;

namespace SceneGraph {
	class Model;
}

// FORK: cs23 -- CustomCodeDoc/change-sets/cs23-thruster-placement.md
// One thruster of a ship: where it sits, which way it pushes the ship, and how hard, in newtons
struct Nozzle {
	vector3d pos;
	vector3d push; // length 1
	double force;
};

// All thrusters that the model marks. The models give no force, but they give each nozzle a size: a nozzle pushes
// as hard for its area as the main engines do, and those have the known forward thrust together.
std::vector<Nozzle> GetNozzles(const SceneGraph::Model *model, double forwardThrust);

// How a ship with a crew turns: from its real size and weight, and within what the crew can stand.
// The axes are those of the ship: x is pitch, y is yaw, z is roll. The bow is at -z.
struct ShipTurning {
	vector3d inertia;	  // m^2. Times the mass, this is how hard the ship is to turn
	vector3d torqueShare; // how much of the ship's turning thrust works on each axis
	double maxRate;		  // rad/s
	double maxAccel;	  // rad/s^2
	// FORK: cs23 -- from the nozzles. All zero when the model marks none, then torqueShare is used
	vector3d nozzleTorque{ 0.0 }; // N m, the most that works both ways around each axis
	vector3d sideForce{ 0.0 };	  // N, what the small side thrusters push together for that torque. It costs fuel
	vector3d mainForce{ 0.0 };	  // N, what the engines at stern and bow push for it

	static ShipTurning FromSize(const Aabb &box);
	void UseNozzles(const std::vector<Nozzle> &nozzles); // FORK: cs23
};

// m/s. The side thrusters are simple hydrogen rockets, and far less efficient than the main engines. The best hydrogen
// rockets that heat their gas with a reactor reach 8 to 9 km/s today.
constexpr double SIDE_EXHAUST_VELOCITY = 10000.0;

// Seconds to turn by an angle in radians, from rest to rest: speed up, turn at the highest rate, slow down
double GetTurnTime(double angle, double accel, double maxRate);

#endif /* SHIPTURNING_H */

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-28 - cs16: First version: how fast a ship turns, from its size and its crew.
// 2026-12-28 - cs23: Ships turn by the place and size of their thrusters.
//------------------------------------------------------------------------------------/
