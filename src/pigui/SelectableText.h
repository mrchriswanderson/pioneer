//====================================================================================\
// Project: Pioneer
//    Repo: pioneer
//    File: src/pigui/SelectableText.h
// Version: 1.0.0
// Changed: 2026-12-31 08:46:45 AM PST
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// Notes:
//   FORK: cs82 -- CustomCodeDoc/change-sets/cs82-copilot-copy.md
//   Text with a color for each part, that the mouse can select, also across the parts, and Cmd+C or Ctrl+C copies.
//------------------------------------------------------------------------------------/

#pragma once

#include "imgui/imgui.h"

#include <string>
#include <vector>

namespace PiGui::Draw {

	struct ColoredText {
		std::string text;
		ImU32 color;
	};

	// Draws the parts below each other, each from a new line, over the full width that is left.
	// Returns true while the player selects, or has something selected. The keys then go to the text and not to the game.
	bool SelectableText(const char *label, const std::vector<ColoredText> &parts);

} // namespace PiGui::Draw

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-31 - 1.0.0: First version, for cs82.
//------------------------------------------------------------------------------------/
