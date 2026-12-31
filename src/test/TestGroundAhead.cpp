// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: B-359 -- CustomCodeDoc/change-sets/cs52-real-rocks.md sec. 5

#include "GroundAhead.h"
#include "doctest.h"

using namespace GroundAhead;

static constexpr double RADIUS = 90e3; // metres, as large as Amalthea where this was seen
static constexpr double ACCEL = 8.0;   // m/s2, in each direction. The catch brakes with a quarter of it

struct Flight {
	double lowest = 1e9, seconds = 0.0;
	bool there = false;
};

// Flies as AICmdCatch does, 1.8 km along the ground to a piece. "ground" gives the height of the ground at so many metres along the way
template <typename Ground>
static Flight Fly(const Ground &ground, double shipHeight, double pieceHeight)
{
	const auto height = [&](const vector3d &p) { return p.Length() - RADIUS - ground(RADIUS * atan2(p.y, p.x)); };
	const double end = 1800.0 / RADIUS;
	const vector3d piece = vector3d(cos(end), sin(end), 0.0) * (RADIUS + ground(1800.0) + pieceHeight);
	vector3d pos(RADIUS + ground(0.0) + shipHeight, 0.0, 0.0), vel(0.0);

	Flight f;
	const double step = 1.0 / 60.0;
	for (; f.seconds < 180.0 && !f.there; f.seconds += step) {
		const vector3d way = piece - pos;
		const double gap = std::max(0.0, way.Length() - 20.0);
		const vector3d want = way.Normalized() * std::min(10.0 + 0.5 * gap, sqrt(100.0 + 0.5 * ACCEL * gap));
		vector3d change = KeepAbove(height, pos, vel, want, 0.4 * ACCEL, way.Length()) - vel;
		if (change.Length() > ACCEL * step) change = change.Normalized() * ACCEL * step;
		vel += change;
		pos += vel * step;
		f.lowest = std::min(f.lowest, height(pos));
		f.there = gap <= 0.0;
	}
	return f;
}

TEST_CASE("Ground ahead: a ship that goes after a rock")
{
	SUBCASE("over flat ground it flies there without a detour")
	{
		const Flight f = Fly([](double) { return 0.0; }, 200.0, 200.0);
		CHECK(f.there);
		CHECK(f.lowest > 150.0);
		CHECK(f.seconds < 45.0);
	}
	SUBCASE("it climbs over a ridge in the way, also a thin one, and wherever that is")
	{
		for (double wide : { 15.0, 20.0, 30.0, 60.0, 100.0, 300.0 })
			for (double tall : { 150.0, 400.0, 1000.0 })
				for (double at = 200.0; at < 1400.0; at += 37.0) {
					CAPTURE(wide);
					CAPTURE(tall);
					CAPTURE(at);
					const Flight f = Fly([&](double x) { return x > at && x < at + wide ? tall : 0.0; }, 200.0, 200.0);
					CHECK(f.lowest > 60.0);
					CHECK(f.there);
				}
	}
	SUBCASE("it climbs up a wall to a rock on top")
	{
		const Flight f = Fly([](double x) { return x > 900.0 ? 1500.0 : 0.0; }, 200.0, 200.0);
		CHECK(f.there);
		CHECK(f.lowest > 60.0);
	}
	SUBCASE("a wall behind the rock does not keep it away")
	{
		const Flight f = Fly([](double x) { return x > 1850.0 ? 2000.0 : 0.0; }, 200.0, 200.0);
		CHECK(f.there);
		CHECK(f.seconds < 60.0);
	}
	SUBCASE("a ship inside the ground climbs out")
	{
		const auto height = [](const vector3d &p) { return p.Length() - RADIUS; };
		const vector3d v = KeepAbove(height, vector3d(RADIUS - 500.0, 0, 0), vector3d(0.0), vector3d(0, 30, 0), 3.0, 500.0);
		CHECK(v.x > 20.0);
	}
}
