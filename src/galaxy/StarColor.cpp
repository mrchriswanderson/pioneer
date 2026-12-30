// Copyright (c) 2026 the developers of this fork. See AUTHORS.txt for the authors of Pioneer
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs41 -- CustomCodeDoc/change-sets/cs41-star-colors.md

#include "StarColor.h"

#include <algorithm>
#include <array>
#include <cmath>

namespace {

	// The visible light, in nanometers
	constexpr double FIRST_NM = 380.0;
	constexpr double STEP_NM = 5.0;
	constexpr size_t NUM_STEPS = 81; // up to 780 nm

	// The second radiation constant hc/k, in nanometers times kelvin (CODATA 2018)
	constexpr double C2_NM_K = 1.438776877e7;

	// Below this a body gives almost no visible light, and the screen has no deeper red to show
	constexpr double COOLEST_K = 1000.0;

	double WavelengthNm(size_t step) { return FIRST_NM + STEP_NM * step; }

	// A bell curve with one width on each side of its peak
	double Lobe(double nm, double peak, double narrowBelow, double narrowAbove)
	{
		const double t = (nm - peak) * (nm < peak ? narrowBelow : narrowAbove);
		return std::exp(-0.5 * t * t);
	}

	// How strongly the eye sees one wavelength. The curves are the fit to the CIE 1931 2 degree observer in
	// Wyman, Sloan and Shirley, "Simple Analytic Approximations to the CIE XYZ Color Matching Functions",
	// Journal of Computer Graphics Techniques 2(2), 2013, https://jcgt.org/published/0002/02/01/
	vector3d EyeResponse(double nm)
	{
		return vector3d(
			0.362 * Lobe(nm, 442.0, 0.0624, 0.0374) + 1.056 * Lobe(nm, 599.8, 0.0264, 0.0323) - 0.065 * Lobe(nm, 501.1, 0.0490, 0.0382),
			0.821 * Lobe(nm, 568.8, 0.0213, 0.0247) + 0.286 * Lobe(nm, 530.9, 0.0613, 0.0322),
			1.217 * Lobe(nm, 437.0, 0.0845, 0.0278) + 0.681 * Lobe(nm, 459.0, 0.0385, 0.0725));
	}

	// Planck's law, without the constant in front: only the ratio between the wavelengths matters here
	double BlackBodyLight(double nm, double kelvin)
	{
		return std::pow(nm / 560.0, -5.0) / std::expm1(C2_NM_K / (nm * kelvin));
	}

	// The curve of sRGB (IEC 61966-2-1), from 0..1 to 0..255
	Uint8 ToScreen(double linear)
	{
		const double v = std::clamp(linear, 0.0, 1.0);
		const double s = v <= 0.0031308 ? 12.92 * v : 1.055 * std::pow(v, 1.0 / 2.4) - 0.055;
		return Uint8(std::lround(s * 255.0));
	}

} // namespace

vector3d StarColor::BlackBodyXYZ(double kelvin)
{
	static const std::array<vector3d, NUM_STEPS> eye = [] {
		std::array<vector3d, NUM_STEPS> response;
		for (size_t i = 0; i < NUM_STEPS; i++)
			response[i] = EyeResponse(WavelengthNm(i));
		return response;
	}();

	const double t = std::max(kelvin, COOLEST_K);
	vector3d sum(0.0, 0.0, 0.0);
	for (size_t i = 0; i < NUM_STEPS; i++)
		sum += eye[i] * BlackBodyLight(WavelengthNm(i), t);
	return sum;
}

Color StarColor::FromTemperature(double kelvin)
{
	const vector3d c = BlackBodyXYZ(kelvin);

	// XYZ to linear sRGB (IEC 61966-2-1). A color outside of what the screen can show loses its negative part.
	const double r = std::max(0.0, 3.2406 * c.x - 1.5372 * c.y - 0.4986 * c.z);
	const double g = std::max(0.0, -0.9689 * c.x + 1.8758 * c.y + 0.0415 * c.z);
	const double b = std::max(0.0, 0.0557 * c.x - 0.2040 * c.y + 1.0570 * c.z);

	const double most = std::max({ r, g, b });
	return Color(ToScreen(r / most), ToScreen(g / most), ToScreen(b / most), 255);
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-29 - cs41: First version: star colors of our own, from published physics.
//------------------------------------------------------------------------------------/
