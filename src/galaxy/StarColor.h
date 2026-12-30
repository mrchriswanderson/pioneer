// Copyright (c) 2026 the developers of this fork. See AUTHORS.txt for the authors of Pioneer
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs41 -- CustomCodeDoc/change-sets/cs41-star-colors.md

#ifndef _STARCOLOR_H
#define _STARCOLOR_H

#include "Color.h"
#include "vector3.h"

// The color of a star, from its temperature: a star glows almost like a black body.
namespace StarColor {

	// The light of a black body as the eye sees it: CIE 1931 X, Y and Z, in no particular unit.
	vector3d BlackBodyXYZ(double kelvin);

	// The same as a color for the screen (sRGB), as bright as the screen can show it.
	Color FromTemperature(double kelvin);

} // namespace StarColor

#endif /* _STARCOLOR_H */

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-29 - cs41: First version: star colors of our own, from published physics.
//------------------------------------------------------------------------------------/
