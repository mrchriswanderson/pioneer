// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs05 -- CustomCodeDoc/change-sets/cs05-test-suite.md

#include "core/Log.h"
#include "doctest.h"

// Only this way round: a box that opens would wait for a click
TEST_CASE("Message boxes of a game without a window go to the log")
{
	Log::HideBoxes();
	CHECK_FALSE(Log::ShowBox(0, "Test", "This is a test and not an error"));
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-29 - cs05: First version: a hidden test game opens no message box.
//------------------------------------------------------------------------------------/
