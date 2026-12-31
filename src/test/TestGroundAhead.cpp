// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: B-359 -- CustomCodeDoc/change-sets/cs52-real-rocks.md sec. 5

#include "GroundAhead.h"
#include "doctest.h"

#include <cstdint>

using namespace GroundAhead;

static constexpr double RADIUS = 90e3; // metres, as large as Amalthea where this was seen

struct Flight {
	double lowest = 1e9, seconds = 0.0;
	bool there = false;
};

// Flies as AICmdCatch does, 1.8 km along the ground to a piece. "ground" gives the height of the ground at so many metres along the way
template <typename Ground>
static Flight Fly(const Ground &ground, double shipHeight, double pieceHeight, double ACCEL = 8.0)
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
	SUBCASE("it climbs over steep hills and walls, 1 to 2 km high, with weak and strong thrusters")
	{
		// as in a hidden game above Amalthea, where the ground rose by 900 m on 200 m
		for (double accel : { 4.0, 8.0, 24.0 })
			for (double steep : { 1.0, 2.0, 4.5, 10.0, 50.0 })
				for (double tall : { 1000.0, 2000.0 })
					for (double at = 100.0; at < 1200.0; at += 53.0) {
						CAPTURE(accel);
						CAPTURE(steep);
						CAPTURE(tall);
						CAPTURE(at);
						const Flight f = Fly([&](double x) { return std::clamp((x - at) * steep, 0.0, tall); }, 200.0, 200.0, accel);
						CHECK(f.lowest > 60.0);
						CHECK(f.there);
					}
	}
	SUBCASE("a ship as in the game, over 400 landscapes of cliffs")
	{
		// The thrusters of a starter ship, and a bow that turns to the rock. When each axis of the ship was cut by itself, 53 of these went into a wall
		const vector3d right(15, 15, 24), left(15, 15, 38);
		const double step = 1.0 / 60.0;
		int reached = 0;
		for (uint32_t n = 1; n <= 400; n++) {
			CAPTURE(n);
			uint32_t dice = n * 7919u;
			const auto roll = [&]() { dice = dice * 1664525u + 1013904223u; return (dice >> 8) / 16777216.0; };
			// plateaus of 250 m, up to 2.2 km high, with 50 m from one to the next
			const auto cell = [&](int i, int j) {
				uint32_t h = (n * 2654435761u) ^ (uint32_t(i) * 73856093u) ^ (uint32_t(j) * 19349663u);
				h = (h ^ (h >> 13)) * 1274126177u;
				const double r = ((h ^ (h >> 16)) % 1000) / 1000.0;
				return r < 0.5 ? r * 300.0 : r * 2200.0;
			};
			const auto ground = [&](const vector3d &p) {
				const double x = RADIUS * p.y / p.x / 250.0, y = RADIUS * p.z / p.x / 250.0;
				const int i = int(floor(x)), j = int(floor(y));
				const double a = std::clamp((x - i - 0.8) / 0.2, 0.0, 1.0), b = std::clamp((y - j - 0.8) / 0.2, 0.0, 1.0);
				return (cell(i, j) * (1.0 - a) + cell(i + 1, j) * a) * (1.0 - b) + (cell(i, j + 1) * (1.0 - a) + cell(i + 1, j + 1) * a) * b;
			};
			const auto height = [&](const vector3d &p) { return p.Length() - RADIUS - ground(p); };

			const double angle = roll() * 2.0 * M_PI, away = 1200.0 + 700.0 * roll();
			const vector3d there = vector3d(RADIUS, away * cos(angle), away * sin(angle)).Normalized();
			vector3d pos(RADIUS + ground(vector3d(RADIUS, 0, 0)) + 150.0 + 300.0 * roll(), 0, 0), vel(0.0), bow(0, 1, 0);
			const vector3d piece = there * std::max(RADIUS + ground(there * RADIUS) + 200.0, pos.Length());
			double lowest = 1e9, gap = 1e9;
			for (double t = 0.0; t < 60.0 && gap > 0.0; t += step) {
				const vector3d way = piece - pos, dir = way.Normalized();
				gap = std::max(0.0, way.Length() - 20.0);
				const vector3d want = dir * std::min(10.0 + 0.5 * gap, sqrt(100.0 + 12.0 * gap));
				const vector3d safe = KeepAbove(height, pos, vel, want, 6.0, way.Length());
				const double turn = acos(std::clamp(bow.Dot(dir), -1.0, 1.0));
				if (turn > 1e-6) bow = (bow + (dir - bow) * std::min(1.0, 0.63 * step / turn)).Normalized();
				const vector3d z = -bow, x = (std::abs(z.z) > 0.99 ? vector3d(0, 1, 0) : vector3d(0, 0, 1)).Cross(z).Normalized(), y = z.Cross(x);
				const auto axes = [&](const vector3d &v) { return vector3d(v.Dot(x), v.Dot(y), v.Dot(z)); };
				vector3d change = axes(want - vel);
				if (!safe.ExactlyEqual(want)) change = Change(axes(vel), axes(safe), axes(pos.Normalized()), right * step, left * step);
				for (int i = 0; i < 3; i++) change[i] = std::clamp(change[i], -left[i] * step, right[i] * step);
				vel += x * change.x + y * change.y + z * change.z;
				pos += vel * step;
				lowest = std::min(lowest, height(pos));
			}
			CHECK(lowest > 10.0);
			if (gap <= 0.0) reached++;
		}
		CHECK(reached > 300);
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
	SUBCASE("it comes down to a rock right below it, with a wall beside the rock")
	{
		// in a hidden game the ship stayed 60 to 100 m above such a rock, because it looked 50 m to the side
		for (double wall : { 25.0, 35.0, 45.0 })
			for (double aside : { -15.0, 0.0, 10.0 }) {
				CAPTURE(wall);
				CAPTURE(aside);
				const auto height = [&](const vector3d &p) { return p.Length() - RADIUS - (p.y > wall ? 800.0 : 0.0); };
				const vector3d piece(RADIUS + 131.0, 0, 0);
				vector3d pos(RADIUS + 230.0, aside, 0), vel(0.0, 1.0, 0.0);
				double gap = 1e9, t = 0.0, lowest = 1e9;
				for (; t < 60.0 && gap > 0.0; t += 1.0 / 60.0) {
					const vector3d way = piece - pos;
					gap = std::max(0.0, way.Length() - 20.0);
					const vector3d want = way.Normalized() * std::min(10.0 + 0.5 * gap, sqrt(100.0 + 7.5 * gap));
					vector3d change = KeepAbove(height, pos, vel, want, 6.0, way.Length()) - vel;
					if (change.Length() > 15.0 / 60.0) change = change.Normalized() * 15.0 / 60.0;
					vel += change;
					pos += vel / 60.0;
					lowest = std::min(lowest, height(pos));
				}
				CHECK(gap <= 0.0);
				CHECK(t < 30.0);
				CHECK(lowest > 60.0);
			}
	}
	SUBCASE("a ship inside the ground climbs out")
	{
		const auto height = [](const vector3d &p) { return p.Length() - RADIUS; };
		const vector3d v = KeepAbove(height, vector3d(RADIUS - 500.0, 0, 0), vector3d(0.0), vector3d(0, 30, 0), 3.0, 500.0);
		CHECK(v.x > 20.0);
	}
}
