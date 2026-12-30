// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs16 -- CustomCodeDoc/change-sets/cs16-ship-turning.md

#include "Aabb.h"
#include "doctest.h"
#include "ship/ShipTurning.h"

static Aabb Box(double w, double h, double l)
{
	Aabb box;
	box.min = vector3d(-w / 2, -h / 2, -l / 2);
	box.max = vector3d(w / 2, h / 2, l / 2);
	return box;
}

TEST_CASE("Ship turning")
{
	const ShipTurning small = ShipTurning::FromSize(Box(8, 4, 18));
	const ShipTurning large = ShipTurning::FromSize(Box(34, 24, 68));

	SUBCASE("a long ship is harder to pitch and yaw than to roll")
	{
		CHECK(small.inertia.x == doctest::Approx((4 * 4 + 18 * 18) / 12.0));
		CHECK(small.inertia.y > small.inertia.z);
		CHECK(large.inertia.x > 10 * small.inertia.x);
	}

	SUBCASE("the crew never feels more than 1 g at the seat, and never turns faster than 6 rpm")
	{
		for (const double bow : { 9.0, 34.0 }) {
			const ShipTurning &t = bow < 10 ? small : large;
			const double seat = bow * 0.8;
			const double sideways = t.maxAccel * seat, outwards = t.maxRate * t.maxRate * seat;
			CHECK(sqrt(sideways * sideways + outwards * outwards) <= 9.82);
			CHECK(t.maxRate <= 0.629);
			CHECK(t.maxAccel <= 2.0);
		}
		CHECK(large.maxRate < small.maxRate);
	}

	SUBCASE("the time for a turn")
	{
		CHECK(GetTurnTime(0.0, 1.0, 1.0) == 0.0);
		// never reaches the highest rate: half the way faster, half the way slower
		CHECK(GetTurnTime(1.0, 1.0, 10.0) == doctest::Approx(2.0));
		// 1 s to speed up, 1 s at 1 rad/s, 1 s to slow down
		CHECK(GetTurnTime(2.0, 1.0, 1.0) == doctest::Approx(3.0));
		CHECK(std::isinf(GetTurnTime(1.0, 0.0, 1.0)));
	}
}

// FORK: cs23 -- CustomCodeDoc/change-sets/cs23-thruster-placement.md
TEST_CASE("Ship turning: from the place of the thrusters")
{
	// four nozzles that push up or down, at bow and stern, and two at each side for yaw
	const auto Ship = [](double lever) {
		std::vector<Nozzle> n;
		for (double z : { -lever, lever })
			for (double x : { -1.0, 1.0 })
				for (double y : { -1.0, 1.0 }) {
					n.push_back({ vector3d(x, y, z), vector3d(0, -y, 0), 1000.0 });
					n.push_back({ vector3d(x, y, z), vector3d(-x, 0, 0), 1000.0 });
				}
		return n;
	};
	ShipTurning near = ShipTurning::FromSize(Box(8, 4, 18)), far = near, none = near, noseOnly = near;
	near.UseNozzles(Ship(4.0));
	far.UseNozzles(Ship(8.0));
	CHECK(near.nozzleTorque.x > 0.0);
	CHECK(far.nozzleTorque.x == doctest::Approx(2.0 * near.nozzleTorque.x)); // twice as far out, twice the turn
	CHECK(far.nozzleTorque.y == doctest::Approx(2.0 * near.nozzleTorque.y));
	CHECK(far.sideForce.x == doctest::Approx(near.sideForce.x)); // for the same fuel

	none.UseNozzles({});
	CHECK(none.nozzleTorque.x == 0.0);
	// one nozzle alone would push the ship away, so it gives no turn
	noseOnly.UseNozzles({ { vector3d(0, 0, -8), vector3d(0, 1, 0), 1000.0 } });
	CHECK(noseOnly.nozzleTorque.x == 0.0);
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-28 - cs16: First version: how fast ships turn.
// 2026-12-28 - cs23: Ships turn by the place and size of their thrusters.
//------------------------------------------------------------------------------------/
