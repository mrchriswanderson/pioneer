// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs16 -- CustomCodeDoc/change-sets/cs16-ship-turning.md

#include "ShipTurning.h"

#include "Aabb.h"
#include "scenegraph/MatrixTransform.h"
#include "scenegraph/Model.h"
#include "scenegraph/Thruster.h"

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

// FORK: cs23 -- CustomCodeDoc/change-sets/cs23-thruster-placement.md
std::vector<Nozzle> GetNozzles(const SceneGraph::Model *model, double forwardThrust)
{
	std::vector<Nozzle> nozzles;
	std::vector<std::pair<SceneGraph::MatrixTransform *, SceneGraph::Thruster *>> mounts;
	if (model) model->GatherThrusterMounts(mounts);

	double mainArea = 0.0;
	for (const auto &mount : mounts) {
		const matrix4x4f m = mount.first->CalcGlobalTransform();
		const double size = vector3f(m[0], m[1], m[2]).Length();
		// the flame points away from the push
		const Nozzle n{ vector3d(m.GetTranslate()), -vector3d(mount.second->GetDirection()).NormalizedSafe(), size * size };
		if (n.push.z < -0.7) mainArea += n.force;
		nozzles.push_back(n);
	}
	if (mainArea <= 0.0) return {};
	for (Nozzle &n : nozzles)
		n.force *= forwardThrust / mainArea;
	return nozzles;
}

// The most torque around one axis, one way, without pushing the ship away: the nozzles that push to one side
// and those that push to the other must push equally hard. The nozzles with the longest lever go first.
static void AddBalancedPairs(const std::vector<Nozzle> &nozzles, int axis, double sign, double &torque, double &sideForce, double &mainForce)
{
	struct Part {
		double lever, force;
	};
	for (int side = 0; side < 3; side++) {
		std::vector<Part> parts[2];
		for (const Nozzle &n : nozzles) {
			if (std::abs(n.push[side]) < 0.7) continue; // each nozzle counts for the direction it mainly pushes in
			const double lever = n.pos.Cross(n.push)[axis] * sign;
			if (lever > 0.01) parts[n.push[side] > 0.0].push_back({ lever, n.force });
		}
		double most[2] = { 0.0, 0.0 };
		for (int i = 0; i < 2; i++) {
			std::sort(parts[i].begin(), parts[i].end(), [](const Part &a, const Part &b) { return a.lever > b.lever; });
			for (const Part &p : parts[i])
				most[i] += p.force;
		}
		const double each = std::min(most[0], most[1]);
		for (const auto &list : parts) {
			double left = each;
			for (const Part &p : list) {
				const double used = std::min(left, p.force);
				torque += used * p.lever;
				left -= used;
			}
		}
		(side == 2 ? mainForce : sideForce) += 2.0 * each;
	}
}

void ShipTurning::UseNozzles(const std::vector<Nozzle> &nozzles)
{
	for (int axis = 0; axis < 3; axis++) {
		double torque[2] = { 0.0, 0.0 }, small[2] = { 0.0, 0.0 }, big[2] = { 0.0, 0.0 };
		AddBalancedPairs(nozzles, axis, 1.0, torque[0], small[0], big[0]);
		AddBalancedPairs(nozzles, axis, -1.0, torque[1], small[1], big[1]);
		// the weaker way counts, because each turn has to be stopped again
		const int weak = torque[1] < torque[0];
		if (torque[weak] <= 0.0) { // a ship that cannot turn is of no use to anyone
			nozzleTorque = sideForce = mainForce = vector3d(0.0);
			return;
		}
		nozzleTorque[axis] = torque[weak];
		sideForce[axis] = small[weak];
		mainForce[axis] = big[weak];
	}
}

double GetTurnTime(double angle, double accel, double maxRate)
{
	if (angle <= 0.0) return 0.0;
	if (accel <= 0.0) return INFINITY;
	const double topRate = sqrt(angle * accel); // when it speeds up half of the way
	if (topRate <= maxRate) return 2.0 * angle / topRate;
	return angle / maxRate + maxRate / accel;
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-28 - cs16: First version: how fast a ship turns, from its size and its crew.
// 2026-12-28 - cs23: Ships turn by the place and size of their thrusters.
//------------------------------------------------------------------------------------/
