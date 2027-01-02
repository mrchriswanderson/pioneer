// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs25 -- CustomCodeDoc/change-sets/cs25-fight-dodging.md

#include "FightDistance.h"
#include "doctest.h"

using namespace FightDistance;

TEST_CASE("Fight: how fast to close in")
{
	SUBCASE("a target that flies straight on")
	{
		CHECK(WantedSpeed(1000.0, 500.0, 25.0, 0.0) == doctest::Approx(158.114));
		CHECK(WantedSpeed(300.0, 500.0, 25.0, 0.0) == doctest::Approx(-100.0));
		CHECK(WantedSpeed(500.0, 500.0, 25.0, 0.0) == doctest::Approx(0.0));
	}
	SUBCASE("a target that speeds up away from us may be followed faster, and one that comes toward us slower")
	{
		CHECK(WantedSpeed(1000.0, 500.0, 25.0, 10.0) > WantedSpeed(1000.0, 500.0, 25.0, 0.0));
		CHECK(WantedSpeed(1000.0, 500.0, 25.0, -10.0) < WantedSpeed(1000.0, 500.0, 25.0, 0.0));
	}
	SUBCASE("a Pumpkinseed that has flown past and brakes harder than a Sinonatrix can: the ship still follows it (B-434)")
	{
		CHECK(WantedSpeed(3000.0, 500.0, 29.0, -57.0) > 100.0);
		CHECK(WantedSpeed(5700.0, 500.0, 29.0, -57.0) > WantedSpeed(3000.0, 500.0, 29.0, -57.0));
		// and too near is still too near
		CHECK(WantedSpeed(200.0, 500.0, 29.0, -57.0) < 0.0);
	}
}
