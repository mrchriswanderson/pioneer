// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs51 -- CustomCodeDoc/change-sets/cs51-mined-rocks.md

#include "MinedPiece.h"

#include "CargoBody.h"
#include "MathUtil.h"
#include "Pi.h"
#include "lua/LuaTable.h"

static constexpr int SHAPES = 5;		// the files data/models/misc/mined_rocks/mined_<kind>_1 to _5
static constexpr double MAX_SPIN = 0.8; // radians per second

CargoBody *MinedPiece::Make(const LuaRef &commodity)
{
	const std::string kind = ScopedTable(commodity).Get<std::string>("name", "");
	std::string model = "mined_" + kind + "_" + std::to_string(Pi::rng.Int32(1, SHAPES));
	// a kind without rocks, such as one of a mod, comes in the box of before
	if (!Pi::FindModel(model, false)) model = "cargo";

	CargoBody *piece = new CargoBody(model.c_str(), commodity);
	piece->SetOrient(matrix3x3d::Rotate(Pi::rng.Double(2.0 * M_PI), MathUtil::RandomPointOnSphere(1.0)));
	piece->SetAngVelocity(MathUtil::RandomPointOnSphere(MAX_SPIN * Pi::rng.Double()));
	return piece;
}
