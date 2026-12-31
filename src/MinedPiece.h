// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs51, cs52 -- CustomCodeDoc/change-sets/cs51-mined-rocks.md and cs52-real-rocks.md
//
// The rocks that a mining cannon breaks out of the ground: how many, how heavy, how big and how fast.

#ifndef _MINEDPIECE_H
#define _MINEDPIECE_H

#include "FrameId.h"
#include "vector3.h"

#include <string>
#include <vector>

class CargoBody;
class LuaRef;

namespace MinedPiece {
	struct Piece {
		int tons;
		double energy;	 // joules, for its flight
		double sideways; // radians: to which side it flies, seen from above
	};

	// What one shot breaks loose. damage: that of the weapon. The mining cannon of 5 MW has 5000
	std::vector<Piece> Shot(double damage);
	// Makes a rock of this kind and lets it fly from pos, which is just above the ground
	// hidden: what a rubbish rock holds inside, or nil, and how many tons of it
	void Launch(const LuaRef &commodity, const LuaRef &hidden, int hiddenTons, const Piece &piece, FrameId frame, const vector3d &pos);
	// FORK: cs61. Puts a rock of so many tons there, with this speed
	CargoBody *Place(const LuaRef &commodity, int tons, FrameId frame, const vector3d &pos, const vector3d &vel);
	// Puts smaller rocks in the place of a big one, with the same tons in all, and with what was hidden in it. Of a rock that turns to dust
	// only that is left. The caller removes the big one
	void Break(const CargoBody *rock, double damage);

	bool IsRock(const std::string &modelName);
	// The diameter in meters of a ball with this weight and the density of this kind
	double Diameter(const std::string &kind, double tons);
	// The models have a volume of one cubic meter. This is how much larger the rock is, in each direction
	double Scale(const std::string &kind, double tons);
} // namespace MinedPiece

#endif /* _MINEDPIECE_H */
