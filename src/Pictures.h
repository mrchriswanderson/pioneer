//====================================================================================\
// Project: Pioneer
//    Repo: pioneer
//    File: src/Pictures.h
// Version: 1.0.0
// Changed: 2026-12-31 08:50:00 AM PST
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// Notes:
//   FORK: cs81 -- CustomCodeDoc/change-sets/cs81-ai-pictures.md
//   Pictures of the game, for the player (F12) and for the AI copilot. A picture is taken from what the game has just drawn,
//   before it goes to the window. So nothing outside the game can be in it, also when another window covers the game.
//
//   They are files in the folder "screenshots" of the user folder: a PNG in full size for the player, a smaller JPEG for the
//   AI. Of those for the AI the game keeps the newest 40. It never deletes one of the player's.
//------------------------------------------------------------------------------------/

#ifndef PICTURES_H
#define PICTURES_H

#include <SDL_stdinc.h>
#include <string>
#include <vector>

namespace Graphics {
	class Renderer;
	struct ScreendumpState;
} // namespace Graphics

namespace Pictures {

	constexpr const char *FOLDER = "screenshots";
	constexpr unsigned KEEP_FOR_AI = 40;

	struct Result {
		std::string file; // the name in FOLDER, or empty when it failed
		int width = 0;
		int height = 0;
	};

	// For the main thread only. Each asks for the picture that is on the screen now. False when one is still being made.
	bool TakeForPlayer();
	bool TakeForAI(int maxWidth);

	// Each finished picture comes out once
	bool NextForPlayer(Result &out);
	bool NextForAI(Result &out);

	// Once in each frame, when everything is drawn and before it goes to the window
	void Frame(Graphics::Renderer *renderer);

	// Waits for the file that is being written
	void Stop();

	// Turns the picture of the graphics card the right way up, and makes it smaller if it is wider than this. Three bytes a pixel
	std::vector<Uint8> Shrink(const Graphics::ScreendumpState &from, int maxWidth, int &width, int &height);

} // namespace Pictures

#endif

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-31 - 1.0.0: First version, for cs81 (Chris: the AI takes pictures, to find faults more easily).
//------------------------------------------------------------------------------------/
