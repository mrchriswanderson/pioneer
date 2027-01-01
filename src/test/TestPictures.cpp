//====================================================================================\
// Project: Pioneer
//    Repo: pioneer
//    File: src/test/TestPictures.cpp
// Version: 1.0.0
// Changed: 2026-12-31 08:50:00 AM PST
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// Notes:
//   FORK: cs81 -- CustomCodeDoc/change-sets/cs81-ai-pictures.md
//   A picture of the game is turned the right way up and made smaller, without a graphics card.
//------------------------------------------------------------------------------------/

#include "Pictures.h"
#include "graphics/Graphics.h"

#include "doctest.h"

#include <cstring>

namespace {
	// As the graphics card gives it: the lowest row first. The upper half is white, and the lower half has one color
	Graphics::ScreendumpState HalfWhite(int width, int height)
	{
		Graphics::ScreendumpState out;
		out.width = width;
		out.height = height;
		out.bpp = 3;
		out.stride = width * 3;
		out.pixels.reset(new Uint8[out.stride * height]);
		for (int y = 0; y < height; y++)
			for (int x = 0; x < width; x++) {
				const Uint8 low[3] = { 10, 20, 30 }, high[3] = { 255, 255, 255 };
				memcpy(out.pixels.get() + y * out.stride + x * 3, y < height / 2 ? low : high, 3);
			}
		return out;
	}
} // namespace

TEST_CASE("Pictures: the right way up, and smaller")
{
	int width = 0, height = 0;
	const auto from = HalfWhite(300, 200);
	for (int most : { 0, 300, 1000, 150, 145, 97, 1 }) {
		CAPTURE(most);
		const auto out = Pictures::Shrink(from, most, width, height);
		CHECK(width == (most == 0 || most > 300 ? 300 : most));
		CHECK(height == (width == 300 ? 200 : (200 * width + 150) / 300));
		REQUIRE(out.size() == size_t(width * height * 3));
		if (height < 4) continue;
		CHECK(int(out[0]) == 255);
		CHECK(int(out[out.size() - 3]) == 10);
		CHECK(int(out[out.size() - 2]) == 20);
		CHECK(int(out[out.size() - 1]) == 30);
	}

	// one pixel in four is white, so the average is a quarter of it
	Graphics::ScreendumpState dots = HalfWhite(4, 4);
	memset(dots.pixels.get(), 0, 48);
	for (int y : { 0, 2 })
		for (int x : { 0, 2 })
			memset(dots.pixels.get() + y * 12 + x * 3, 255, 3);
	const auto out = Pictures::Shrink(dots, 2, width, height);
	REQUIRE(out.size() == 12);
	for (Uint8 value : out)
		CHECK(int(value) == 64);
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-31 - 1.0.0: First version, for cs81.
//------------------------------------------------------------------------------------/
