// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs51 -- CustomCodeDoc/change-sets/cs51-mined-rocks.md

#ifndef _MINEDPIECE_H
#define _MINEDPIECE_H

#include "lua/LuaRef.h"

class CargoBody;

namespace MinedPiece {
	// A piece that a mining cannon has shot loose: a slowly turning rock that looks like what is in it
	CargoBody *Make(const LuaRef &commodity);
} // namespace MinedPiece

#endif /* _MINEDPIECE_H */
