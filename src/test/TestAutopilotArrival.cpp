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
		// Thebe goes around Jupiter in 16 hours, a station near Earth in an hour and a half
		CHECK(LastingFall(1800.0, 2.6, 222e6) > 0.98);
		CHECK(LastingFall(60.0, 8.0, 7.0e6) > 0.99);
		CHECK(LastingFall(10000.0, 8.0, 7.0e6) < 0.04);
	}
}

TEST_CASE("Autopilot arrival: leaving a moon")
{
	// 232 km from the middle of Amalthea, which the ship should not come nearer to than 167 km
	const vector3d pos(232e3, 0, 0), still(0.0);
	const double gm = 1.4e8;

	SUBCASE("thrust along the ground or away from it is fine, thrust down is not")
	{
		CHECK_FALSE(ThrustsInto(pos, still, vector3d(0, 20, 0), gm, 167e3));
		CHECK_FALSE(ThrustsInto(pos, still, vector3d(20, 0, 0), gm, 167e3));
		CHECK(ThrustsInto(pos, still, vector3d(-20, 0, 0), gm, 167e3));
		CHECK(ThrustsInto(pos, still, vector3d(-16.6, 11.2, 0), gm, 167e3)); // as in B-341
	}
	SUBCASE("a ship that is fast enough sideways passes the moon")
	{
		CHECK_FALSE(ThrustsInto(pos, vector3d(0, 3000, 0), vector3d(-16.6, 11.2, 0), gm, 167e3));
	}
	SUBCASE("without thrust it says nothing")
	{
		CHECK_FALSE(ThrustsInto(pos, still, still, gm, 167e3));
	}
	SUBCASE("in an orbit of Earth, a long thrust down leads into it, and a short one does not")
	{
		const vector3d orbit(6.62e6, 0, 0), along(0, 7500, 0), down(-18, 10, 0);
		CHECK(ThrustsInto(orbit, along, down, 3.986e14, 6.53e6, 300.0)); // as in B-300
		CHECK_FALSE(ThrustsInto(orbit, along, down, 3.986e14, 6.53e6, 30.0));
	}
}

TEST_CASE("Autopilot arrival: the way out of a station")
{
	CHECK(OnTheWayOut(0.0, 0.0));      // just out of its bay
	CHECK(OnTheWayOut(-1.0, -0.5));    // drifting a little
	CHECK(OnTheWayOut(900.0, 200.0));  // on the other side of the middle
	CHECK_FALSE(OnTheWayOut(-1561.0, 0.0)); // out at the back of its bay, by a slow move (B-376)
	CHECK_FALSE(OnTheWayOut(100.0, -20.0)); // on its way back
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
		const vector3d station(200e3, 0, 0);
		CHECK(SecondsToGoal(station, vector3d(0.5, 0, 0), 0.0, 12.0) == doctest::Approx(258.2).epsilon(0.001));
		CHECK(FastestLevel(SecondsToGoal(station, vector3d(0.0), 0.0, 12.0), 4) == 2);
		CHECK(FastestLevel(SecondsToGoal(station * 0.2, vector3d(0.0), 0.0, 12.0), 4) == 1);
		CHECK(SecondsToGoal(goalFar, vector3d(-3000, 0, 0), 0.0, 12.0) > SecondsToGoal(goalFar, vector3d(0.0), 0.0, 12.0));
		CHECK(SecondsToGoal(thebe, vector3d(6000, 0, 0), 0.0, 12.0) == doctest::Approx(333.3).epsilon(0.001)); // it can only brake
		// a slow ship close to the station goes on at 10x, a fast one at 1x
		CHECK(FastestLevel(SecondsToGoal(vector3d(2e3, 0, 0), vector3d(20, 0, 0), 0.0, 12.0), 0) == 1);
		CHECK(FastestLevel(SecondsToGoal(vector3d(2e3, 0, 0), vector3d(200, 0, 0), 0.0, 12.0), 1) == 0);
		// another station between the ship and its goal, and one behind the goal
		CHECK(SecondsToReach(station, vector3d(0.0), 2e3, 12.0, goalFar) == doctest::Approx(256.9).epsilon(0.001));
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
		CHECK(FastestLevel(130, 2) == 2);
		CHECK(FastestLevel(140, 1) == 1);
		CHECK(FastestLevel(151, 1) == 2);
		CHECK(FastestLevel(119, 2) == 1);
		CHECK(FastestLevel(610, 3) == 3);
		CHECK(FastestLevel(590, 3) == 2);
		CHECK(FastestLevel(3610, 4) == 4);
		CHECK(FastestLevel(3590, 4) == 3);
		CHECK(FastestLevel(31, 1) == 1);
		CHECK(FastestLevel(29, 4) == 0);
		CHECK(FastestLevel(36, 0) == 0);
		CHECK(FastestLevel(38, 0) == 1);
	}
	SUBCASE("after a step down time stays slow for 3 real seconds, but only at the speed it went down to")
	{
		Hold hold;
		CHECK_FALSE(hold.Holds(1000.0, 1));
		hold.Begin(1000.0, 4, 1000.0);
		CHECK(hold.Holds(1000.0, 4));
		CHECK(hold.Holds(3999.0, 4));
		CHECK_FALSE(hold.Holds(4001.0, 4));
		// something else set time to 1x: the next speed that is asked for counts at once
		CHECK_FALSE(hold.Holds(1010.0, 1));
		hold.Begin(1020.0, 2, 10.0);
		CHECK(hold.Holds(1049.0, 2));
		CHECK_FALSE(hold.Holds(1049.0, 4));
	}
	SUBCASE("the time until the autopilot arrives is that of a flight in small steps") // FORK: cs97
	{
		// flies as AICmdFlyTo does: at 0.9 of the speed from which it could stop, and it stops pushing before it turns around
		const auto flight = [](double distance, double speed, double endSpeed, double accel, double brake, double turn, double top) {
			const double step = 0.05;
			bool turned = false;
			for (double time = 0.0;; time += step) {
				const double allowed = 0.9 * sqrt(endSpeed * endSpeed + 2.0 * brake * distance);
				turned = turned || allowed - speed < brake * turn;
				if (speed > allowed) speed = allowed;
				else if (!turned) speed = std::min(speed + accel * step, std::max(speed, top));
				distance -= speed * step;
				if (distance <= 1.0 + speed * step) return time;
			}
		};
		const double cases[][7] = {
			{ 200e6, 0.0, 0.0, 20.0, 15.0, 8.0, 1e9 }, { 200e6, 30e3, 0.0, 20.0, 15.0, 8.0, 1e9 }, { 200e6, -5e3, 0.0, 20.0, 15.0, 8.0, 1e9 },
			{ 5e6, 10e3, 0.0, 20.0, 15.0, 8.0, 1e9 }, { 5e9, 0.0, 0.0, 20.0, 15.0, 30.0, 100e3 }, { 5e9, 120e3, 0.0, 20.0, 15.0, 30.0, 100e3 },
			{ 80e6, 2e3, 3e3, 20.0, 20.0, 8.0, 1e9 }, { 50e3, 0.0, 0.0, 20.0, 8.0, 0.0, 1e9 },
		};
		for (const auto &c : cases) {
			const double real = flight(c[0], c[1], c[2], c[3], c[4], c[5], c[6]);
			CHECK(SecondsToArrive(c[0], c[1], c[2], c[3], c[4], c[5], c[6]) == doctest::Approx(real).epsilon(0.03));
		}
		CHECK(SecondsToArrive(0.0, 10.0, 0.0, 20.0, 15.0, 8.0, 1e9) == 0.0);
		CHECK(std::isinf(SecondsToArrive(1e6, 10.0, 0.0, 20.0, 0.0, 8.0, 1e9)));
	}
	SUBCASE("when the AI may still overrule the goal, one step of the physics at 10000x does not reach it")
	{
		CHECK(LAST_SECONDS >= SECONDS_FOR[1]);
		CHECK(LAST_SECONDS - 10000.0 / 60.0 > SECONDS_FOR[0]);
	}
}
