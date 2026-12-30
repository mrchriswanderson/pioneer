// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#ifndef AIBRIDGE_H
#define AIBRIDGE_H

#include <string>

// FORK: cs03 -- CustomCodeDoc/change-sets/cs03-ai-bridge.md
//
// A small web server inside the game, for an AI copilot. It listens on 127.0.0.1 only and wants a token that is new at
// every start of the game. Its threads never touch the game: they put each request in a queue, and the main thread
// takes it from there (LuaAiBridge.cpp, data/modules/AIBridge).
//
//   GET  /health   {"ok":true,"name":"pioneer-ai-bridge","api":1,"version":"..."}, without a token
//   POST /rpc      {"method":"...","params":{...},"timeout":seconds}, with the header X-Pioneer-Token
//
// The port and the token are in <user folder>/ai-bridge/bridge.json, which only the user can read.
// FORK: cs07 -- CustomCodeDoc/change-sets/cs07-story-missions.md
// missions.json beside it has a second token, for the AI that writes missions. The game keeps the two apart.
namespace AiBridge {

	constexpr int API_VERSION = 1;
	constexpr int DEFAULT_PORT = 5780; // the first of ten that are tried

	struct Call {
		unsigned id = 0;
		std::string body; // the request, checked to be a JSON object with a "method"
		bool story = false; // it came with the token for missions
	};

	// Starts the server. Returns false, with a line in the log, when no port is free. The folder is created if needed.
	bool Start(const std::string &folder, int firstPort = DEFAULT_PORT);
	void Stop();
	int Port(); // 0 when it is not running

	// For the main thread only
	bool Next(Call &out);                               // the next request, if there is one
	bool Reply(unsigned id, const std::string &json);   // false when nobody waits for it any more
	bool IsWaiting(unsigned id);                        // is somebody still waiting for this answer?

} // namespace AiBridge

#endif

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-26 - cs03: First version: an AI copilot can fly the player's ship.
// 2026-12-26 - cs07: A second token, for the AI that writes missions.
//------------------------------------------------------------------------------------/
