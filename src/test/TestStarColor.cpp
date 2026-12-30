// Copyright (c) 2026 the developers of this fork. See AUTHORS.txt for the authors of Pioneer
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs41 -- CustomCodeDoc/change-sets/cs41-star-colors.md

#include "doctest.h"
#include "galaxy/StarColor.h"

static void CheckChromaticity(double kelvin, double x, double y)
{
	const vector3d c = StarColor::BlackBodyXYZ(kelvin);
	const double sum = c.x + c.y + c.z;
	CAPTURE(kelvin);
	CHECK(std::abs(c.x / sum - x) < 0.005);
	CHECK(std::abs(c.y / sum - y) < 0.005);
}

TEST_CASE("Star color")
{
	SUBCASE("black bodies have the published CIE 1931 chromaticity")
	{
		CheckChromaticity(2856, 0.4476, 0.4074); // CIE standard illuminant A
		CheckChromaticity(6500, 0.3135, 0.3237);
		CheckChromaticity(10000, 0.2807, 0.2884);
	}

	SUBCASE("cool stars are red, stars like the sun almost white, hot stars blue")
	{
		const Color cool = StarColor::FromTemperature(2500);
		CHECK(cool.r == 255);
		CHECK(cool.r > cool.g);
		CHECK(cool.g > cool.b);

		const Color sun = StarColor::FromTemperature(5772);
		CHECK(sun.r == 255);
		CHECK(sun.g > 230);
		CHECK(sun.b > 215);

		const Color hot = StarColor::FromTemperature(30000);
		CHECK(hot.b == 255);
		CHECK(hot.b > hot.g);
		CHECK(hot.g > hot.r);
	}

	SUBCASE("the hotter, the bluer, without a jump")
	{
		Color last = StarColor::FromTemperature(1000);
		for (int t = 1050; t <= 200000; t += 50) {
			const Color c = StarColor::FromTemperature(t);
			CAPTURE(t);
			REQUIRE(c.r <= last.r);
			REQUIRE(c.b >= last.b);
			REQUIRE(std::abs(int(c.r) - int(last.r)) + std::abs(int(c.g) - int(last.g)) + std::abs(int(c.b) - int(last.b)) <= 30);
			last = c;
		}
	}

	SUBCASE("planets and empty data give a color too")
	{
		for (int t : { -5, 0, 1, 15, 288, 999 })
			CHECK(StarColor::FromTemperature(t) == StarColor::FromTemperature(1000));
		CHECK(StarColor::FromTemperature(0).a == 255);
	}
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-29 - cs41: First version: star colors of our own, from published physics.
//------------------------------------------------------------------------------------/
