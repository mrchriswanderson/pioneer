// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#ifndef PROGRAMROOM_H
#define PROGRAMROOM_H

// FORK: cs28 -- CustomCodeDoc/change-sets/cs28-ship-computer.md
// A closed room for one program of the ship computer: a Lua of its own, without files, network, or anything of the game. The
// program gets copies of readings and hands back orders. Its steps are counted, and one that takes too many is stopped.

#include "JsonFwd.h"

#include <cstddef>
#include <string>
#include <vector>

struct lua_State;
struct lua_Debug;

class ProgramRoom {
public:
	struct Limits {
		int steps = 2000;	  // for one look. One step is one instruction of Lua
		size_t memory = 4096; // bytes, for the loaded program and what it keeps
	};

	struct Order {
		std::string name;
		std::string value; // the ship to attack, or the text to tell
		std::string why;   // a note for people. The game does not read it
	};

	struct Result {
		std::string problem; // empty when all went well
		int line = 0;		 // where the problem is, 0 when that is not known
		int steps = 0;
		size_t memory = 0;
		int tracks = 0; // how many ships the program wants to read next
		std::vector<Order> orders;
	};

	static constexpr int MOST_TRACKS = 10;

	explicit ProgramRoom(const Limits &limits);
	~ProgramRoom();
	ProgramRoom(const ProgramRoom &) = delete;
	ProgramRoom &operator=(const ProgramRoom &) = delete;

	// Reads the text, and runs it once. With a problem, the room is of no use any more
	Result Load(const std::string &text);

	// One call of look(). After a problem there are no orders, and the next look starts normally
	Result Look(const Json &ship, const Json &tracks);

private:
	struct Words; // the functions that a program can call

	static void *Allocate(void *room, void *block, size_t oldSize, size_t newSize);
	static void Watch(lua_State *l, lua_Debug *info);
	static ProgramRoom &Of(lua_State *l);

	void Furnish();
	int Stop(lua_State *l, const char *problem);
	void Charge(lua_State *l, int steps);
	Result Run(int part(ProgramRoom &));
	void Measure(Result &result);

	Limits m_limits;
	lua_State *m_lua = nullptr;
	const std::string *m_text = nullptr;

	bool m_watching = false; // the limits hold only while the program runs, not while the game fills the room
	size_t m_used = 0;
	size_t m_empty = 0; // what the room needs without a program
	int m_steps = 0;
	int m_line = 0;
	double m_started = 0;
	const char *m_problem = nullptr;
	std::vector<Order> m_orders;

	struct Key;
	std::vector<Key> m_keys; // for pairs. Not a local variable, because an error in Lua jumps over destructors
};

#endif
