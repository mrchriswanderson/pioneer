// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md

#include "AutopilotArrival.h"
#include "doctest.h"

using namespace AutopilotArrival;

TEST_CASE("Autopilot arrival: braking")
{
	const vector3d outward(1, 0, 0), jupiter(-2.6, 0, 0);

	SUBCASE("on the way to a moon that falls like the ship, gravity does not help")
	{
		CHECK(BrakingAccel(18.75, outward, jupiter, jupiter) == doctest::Approx(18.75));
	}
	SUBCASE("on the way up from a planet to a place that stands still, it helps, and on the way down it hurts")
	{
		CHECK(BrakingAccel(18.75, outward, jupiter, vector3d(0.0)) == doctest::Approx(21.35));
		CHECK(BrakingAccel(18.75, -outward, jupiter, vector3d(0.0)) == doctest::Approx(16.15));
	}
}

TEST_CASE("Autopilot arrival: time")
{
	const vector3d thebe(1000e3, 0, 0);

	SUBCASE("the seconds until the ship is there")
	{
		CHECK(SecondsToReach(thebe, vector3d(4000, 0, 0), 50e3) == doctest::Approx(475.0));
		CHECK(SecondsToReach(thebe, vector3d(4000, 0, 0), 2000e3) == 0.0);
		CHECK(std::isinf(SecondsToReach(thebe, vector3d(-4000, 0, 0), 50e3))); // away from it
		CHECK(std::isinf(SecondsToReach(thebe, vector3d(0, 4000, 0), 50e3)));  // past it
		CHECK(std::isinf(SecondsToReach(thebe, vector3d(0.0), 50e3)));
	}
	SUBCASE("on course to hit it, or only near it")
	{
		CHECK(OnCourseToHit(thebe, vector3d(4000, 0, 0), 50e3));
		CHECK_FALSE(OnCourseToHit(thebe, vector3d(4000, 400, 0), 50e3));
		CHECK_FALSE(OnCourseToHit(thebe, vector3d(-4000, 0, 0), 50e3));
	}
	SUBCASE("the level goes down in time, and up only with a margin")
	{
		CHECK(FastestLevel(INFINITY, 0) == 4);
		CHECK(FastestLevel(1100, 2) == 2);
		CHECK(FastestLevel(1100, 1) == 1);
		CHECK(FastestLevel(1300, 1) == 2);
		CHECK(FastestLevel(1000, 2) == 1);
		CHECK(FastestLevel(475, 2) == 1); // the crash of B-232: 1,000 km before the moon, 10x and not 100x
		CHECK(FastestLevel(100, 4) == 0);
	}
}
