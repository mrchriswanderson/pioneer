// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs46 -- CustomCodeDoc/change-sets/cs46-pirate-sensors.md

#include "doctest.h"
#include "ship/RadarTrack.h"

// The largest error in meters over 10 s, for a target that flies as 'pos' and 'vel' say
template <typename Pos, typename Vel>
static double WorstError(double every, Pos pos, Vel vel)
{
	RadarTrack track;
	double worst = 0.0;
	for (int i = 0; i <= 600; i++) {
		const double t = i / 60.0;
		track.Update(pos(t), vel(t), t, every);
		if (t > 3.5) worst = std::max(worst, (track.PosAt(t) - pos(t)).Length());
	}
	return worst;
}

TEST_CASE("Radar track")
{
	const auto straight = [](double t) { return vector3d(100.0 * t, 0, 0); };
	const auto straightVel = [](double) { return vector3d(100.0, 0, 0); };
	const auto weave = [](double t) { return vector3d(0, 40.0 * sin(t), 0); };
	const auto weaveVel = [](double t) { return vector3d(0, 40.0 * cos(t), 0); };

	SUBCASE("a target that flies straight is where the autopilot aims")
	{
		CHECK(WorstError(1.0, straight, straightVel) < 0.001);
	}

	SUBCASE("a target that speeds up evenly is too, after three looks")
	{
		CHECK(WorstError(1.0, [](double t) { return vector3d(0, 0, 5.0 * t * t); }, [](double t) { return vector3d(0, 0, 10.0 * t); }) < 0.001);
	}

	SUBCASE("a target that weaves is not, and a faster radar is better")
	{
		const double plain = WorstError(1.0, weave, weaveVel), fast = WorstError(0.5, weave, weaveVel), combat = WorstError(0.25, weave, weaveVel);
		CHECK(plain > 5.0);
		CHECK(fast < plain / 2.0);
		CHECK(combat < fast / 2.0);
	}

	SUBCASE("a short dodge is not expected to go on")
	{
		// one second of thrust to the side, then none
		RadarTrack track;
		const auto vel = [](double t) { return vector3d(t < 2.0 ? 0.0 : t < 3.0 ? 20.0 * (t - 2.0) : 20.0, 0, 0); };
		for (int t = 0; t <= 3; t++) track.Update(vector3d(0.0), vel(t), t, 1.0);
		CHECK(track.Accel().Length() == 0.0);
	}

	SUBCASE("a look in every step is the truth, as before")
	{
		CHECK(WorstError(0.0, weave, weaveVel) == 0.0);
	}

	SUBCASE("a track that was forgotten starts anew, without a wrong acceleration")
	{
		RadarTrack track;
		track.Update(vector3d(0.0), vector3d(0.0), 0.0, 1.0);
		track.Forget();
		track.Update(vector3d(5, 0, 0), vector3d(9, 0, 0), 0.1, 1.0);
		CHECK(track.PosAt(0.1).x == 5.0);
		CHECK(track.Accel().Length() == 0.0);
	}
}
