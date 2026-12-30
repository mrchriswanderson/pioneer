// FORK: cs21 -- CustomCodeDoc/change-sets/cs21-game-log.md
// Keeps the log of the game before this one.

#pragma once

#include <string>

namespace Log {
	// Renames a log in the user's folder, before a new one is opened, and replaces the one kept before.
	// A copy of the game that is still open goes on writing into the renamed file.
	// Returns false when there was no log or it could not be renamed. The game can go on in both cases.
	bool KeepPreviousLog(const std::string &filename, const std::string &previous);
} // namespace Log

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-28 - cs21: First version: the log of the game before is kept.
//------------------------------------------------------------------------------------/
