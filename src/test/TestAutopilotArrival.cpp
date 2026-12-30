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
	const vector3d thebe(1000e3, 0, 0), none(0.0), goalFar(50000e3, 0, 0);

	SUBCASE("the seconds until the ship is there")
	{
		CHECK(SecondsToReach(thebe, vector3d(4000, 0, 0), 50e3, 0.0, none) == doctest::Approx(475.0));
		CHECK(SecondsToReach(thebe, vector3d(4000, 0, 0), 2000e3, 0.0, none) == 0.0);
		CHECK(std::isinf(SecondsToReach(thebe, vector3d(-4000, 0, 0), 50e3, 0.0, none))); // away from it
		CHECK(std::isinf(SecondsToReach(thebe, vector3d(0, 4000, 0), 50e3, 0.0, none)));  // past it
		CHECK(std::isinf(SecondsToReach(thebe, vector3d(0.0), 50e3, 0.0, none)));
	}
	SUBCASE("the goal counts also when the ship flies sideways, or around it")
	{
		const vector3d goal(5000e3, 0, 0);
		CHECK(std::isinf(SecondsToReach(goal, vector3d(15000, 5000, 0), 50e3, 0.0, none)));
		CHECK(SecondsToGoal(goal, vector3d(15000, 5000, 0), 50e3, 0.0) == doctest::Approx(626.1).epsilon(0.001));
		CHECK(std::isinf(SecondsToGoal(goal * 3.0, vector3d(-15000, 0, 0), 50e3, 0.0)));
		CHECK(SecondsToGoal(vector3d(100e3, 0, 0), vector3d(-1000, 0, 0), 0.0, 0.0) == doctest::Approx(200.0));
		CHECK(std::isinf(SecondsToGoal(goal, vector3d(0.0), 50e3, 0.0)));
	}
	SUBCASE("a ship that hardly moves can be there soon, so time must not run at 10000x beside a station")
	{
		const vector3d station(60e3, 0, 0);
		CHECK(SecondsToGoal(station, vector3d(0.5, 0, 0), 0.0, 12.0) == doctest::Approx(141.4).epsilon(0.001));
		CHECK(FastestLevel(SecondsToGoal(station, vector3d(0.0), 0.0, 12.0), 4) == 1);
		CHECK(SecondsToGoal(goalFar, vector3d(-3000, 0, 0), 0.0, 12.0) > SecondsToGoal(goalFar, vector3d(0.0), 0.0, 12.0));
		CHECK(SecondsToGoal(thebe, vector3d(6000, 0, 0), 0.0, 12.0) == doctest::Approx(333.3).epsilon(0.001)); // it can only brake
		// another station between the ship and its goal, and one behind the goal
		CHECK(SecondsToReach(station, vector3d(0.0), 2e3, 12.0, goalFar) == doctest::Approx(139.0).epsilon(0.001));
		CHECK(std::isinf(SecondsToReach(goalFar, vector3d(0.0), 2e3, 12.0, station)));
		CHECK(std::isinf(SecondsToReach(-station, vector3d(0.0), 2e3, 12.0, goalFar)));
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
		CHECK(FastestLevel(350, 2) == 2);
		CHECK(FastestLevel(350, 1) == 1);
		CHECK(FastestLevel(400, 1) == 2);
		CHECK(FastestLevel(290, 2) == 1);
		CHECK(FastestLevel(3700, 3) == 3);
		CHECK(FastestLevel(3500, 3) == 2);
		CHECK(FastestLevel(36100, 4) == 4);
		CHECK(FastestLevel(35900, 4) == 3);
		CHECK(FastestLevel(31, 1) == 1);
		CHECK(FastestLevel(29, 4) == 0);
	}
}

// FORK: cs60 -- CustomCodeDoc/change-sets/cs60-arrival-time.md
TEST_CASE("Autopilot arrival: the time on the screen")
{
	const double none = INFINITY; // enough fuel
	// Fly it in small steps, as the autopilot does: speed up to 0.9 times the highest speed at which it can still stop
	auto fly = [](double distance, double speed, double thrust, double braking, double top) {
		double seconds = 0.0;
		while (distance > 1.0 && seconds < 1e7) {
			const double want = std::min(0.9 * sqrt(2.0 * braking * distance), std::max(top, speed));
			speed += std::min(std::max(want - speed, -thrust * 0.01), thrust * 0.01);
			distance -= speed * 0.01;
			seconds += 0.01;
		}
		return seconds;
	};
	SUBCASE("it is the time of the flight, from a stand, while it flies away, on the way, and while it brakes")
	{
		CHECK(SecondsToArrive(1e6, 0, 20, 20, 0, none, 0) == doctest::Approx(fly(1e6, 0, 20, 20, none)).epsilon(0.01));
		CHECK(SecondsToArrive(1e6, -2000, 20, 20, 0, none, 0) == doctest::Approx(fly(1e6, -2000, 20, 20, none)).epsilon(0.01));
		CHECK(SecondsToArrive(1e6, 2000, 20, 16, 0, none, 0) == doctest::Approx(fly(1e6, 2000, 20, 16, none)).epsilon(0.01));
		const double braking = 0.9 * sqrt(2.0 * 20 * 1e6);
		CHECK(SecondsToArrive(1e6, braking, 20, 20, 0, none, 9) == doctest::Approx(fly(1e6, braking, 20, 20, none)).epsilon(0.01));
	}
	SUBCASE("a ship that saves fuel coasts")
	{
		CHECK(SecondsToArrive(1e7, 0, 20, 20, 0, 5000, 0) == doctest::Approx(fly(1e7, 0, 20, 20, 5000)).epsilon(0.01));
		CHECK(SecondsToArrive(1e7, 5000, 20, 20, 0, 3000, 0) == doctest::Approx(fly(1e7, 5000, 20, 20, 5000)).epsilon(0.01));
		CHECK(std::isnan(SecondsToArrive(1e7, 0, 20, 20, 0, 0, 0)));
		CHECK(std::isnan(SecondsToArrive(4e6, 5, 20, 20, 0, 20, 0))); // hardly any fuel: it drifts
	}
	SUBCASE("it always takes longer than the shortest possible time, and a turn takes time")
	{
		CHECK(SecondsToArrive(1e6, 500, 20, 20, 0, none, 0) > SecondsToStop(1e6, 500, 20));
		CHECK(SecondsToArrive(1e6, 500, 20, 20, 0, none, 12) == doctest::Approx(SecondsToArrive(1e6, 500, 20, 20, 0, none, 0) + 12.0));
		CHECK(std::isnan(SecondsToArrive(1e6, 500, 20, 0, 0, none, 0)));
	}
}
