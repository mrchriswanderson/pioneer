// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs28 -- CustomCodeDoc/change-sets/cs28-ship-computer.md
//
// What keeps a program in: there is no pcall that could catch the stop, no setmetatable and so no function that Lua runs when it
// clears up, no string library, no coroutines, and no load, io, os or debug. Only text is read, never compiled Lua.
//
// An error in Lua jumps out of the functions below without running destructors. So no function that a program can reach keeps a
// C++ object with one in a local variable.

#include "shipcomputer/ProgramRoom.h"

#include "Json.h"
#include "lua/LuaJson.h"
#include "lua/LuaUtils.h"

#include <algorithm>
#include <chrono>
#include <cstdlib>
#include <cstring>
#include <ctime>

namespace {
	constexpr size_t MOST_TEXT = 16 * 1024;		// of a program, as it is written
	constexpr size_t MOST_AT_ONCE = 128 * 1024; // real memory during a look, with everything that is thrown away afterwards
	constexpr size_t MOST_STRING = 1024;		// joining or comparing two long texts is one step, however long they are
	constexpr int MOST_DEPTH = 50;				// functions that call each other
	constexpr size_t MOST_ORDERS = 4;
	constexpr size_t MOST_NOTE = 100;
	constexpr double MOST_SECONDS = 0.02; // the last net, if all other limits miss something

	// The time this thread has worked. A computer that is busy with something else does not count against the program
	double WorkTime()
	{
#ifdef CLOCK_THREAD_CPUTIME_ID
		timespec t;
		if (clock_gettime(CLOCK_THREAD_CPUTIME_ID, &t) == 0) return double(t.tv_sec) + double(t.tv_nsec) * 1e-9;
#endif
		return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
	}
} // namespace

struct ProgramRoom::Key {
	int kind; // in this order: numbers, texts, false and true
	double number;
	const char *text; // it belongs to the table, which stays on the stack while this is in use
	size_t length;

	bool operator<(const Key &other) const
	{
		if (kind != other.kind) return kind < other.kind;
		if (kind != 1) return number < other.number;
		const int c = std::memcmp(text, other.text, std::min(length, other.length));
		return c != 0 ? c < 0 : length < other.length;
	}
};

ProgramRoom &ProgramRoom::Of(lua_State *l)
{
	void *room;
	lua_getallocf(l, &room);
	return *static_cast<ProgramRoom *>(room);
}

void *ProgramRoom::Allocate(void *ud, void *block, size_t oldSize, size_t newSize)
{
	ProgramRoom &room = *static_cast<ProgramRoom *>(ud);
	const size_t had = block ? oldSize : 0;
	if (newSize == 0) {
		std::free(block);
		room.m_used -= had;
		return nullptr;
	}
	if (room.m_watching && newSize > had) {
		// For a new object Lua gives its type in place of the old size
		if (!block && oldSize == LUA_TSTRING && newSize > MOST_STRING) {
			room.m_problem = "a text is longer than 1000 characters";
			return nullptr;
		}
		if (room.m_used + newSize - had > MOST_AT_ONCE) return nullptr;
	}
	void *now = std::realloc(block, newSize);
	if (now) room.m_used += newSize - had;
	return now;
}

// Ends the program with this problem. Nothing in the room can catch it
int ProgramRoom::Stop(lua_State *l, const char *problem)
{
	m_problem = problem;
	lua_pushnil(l);
	return lua_error(l);
}

void ProgramRoom::Charge(lua_State *l, int steps)
{
	m_steps += steps;
	if (m_steps > m_limits.steps) {
		m_steps = m_limits.steps;
		Stop(l, "too many steps");
	}
}

// Lua calls this before each instruction and at each call of a function
void ProgramRoom::Watch(lua_State *l, lua_Debug *info)
{
	ProgramRoom &room = Of(l);
	if (info->event != LUA_HOOKCOUNT) {
		lua_Debug other;
		if (lua_getstack(l, MOST_DEPTH, &other)) room.Stop(l, "functions call each other too deep");
		return;
	}
	lua_getinfo(l, "l", info);
	if (info->currentline > 0) room.m_line = info->currentline;
	room.Charge(l, 1);
	if (room.m_steps % 64 == 0 && WorkTime() - room.m_started > MOST_SECONDS) room.Stop(l, "a look takes too long for the game");
}

// ---------------------------------------------------------------------------------------------------------------------
// The words of a program

struct ProgramRoom::Words {
	static const char *Text(lua_State *l, int index, const char *problem)
	{
		if (lua_type(l, index) != LUA_TSTRING) Of(l).Stop(l, problem);
		return lua_tostring(l, index);
	}

	static void Give(lua_State *l, const char *name, const char *value, int why)
	{
		ProgramRoom &room = Of(l);
		if (room.m_orders.size() >= MOST_ORDERS) room.Stop(l, "more than 4 orders in one look");
		const char *note = lua_isnoneornil(l, why) ? "" : Text(l, why, "the reason of an order must be a text");
		room.m_orders.push_back({ name, std::string(value).substr(0, MOST_NOTE), std::string(note).substr(0, MOST_NOTE) });
	}

	static int Attack(lua_State *l)
	{
		Give(l, "attack", Text(l, 1, "order.attack needs the id of a track"), 2);
		return 0;
	}
	static int Tell(lua_State *l)
	{
		Give(l, "tell", Text(l, 1, "order.tell needs a text"), 2);
		return 0;
	}
	static int Escape(lua_State *l) { return Give(l, "escape", "", 1), 0; }
	static int Hold(lua_State *l) { return Give(l, "hold", "", 1), 0; }
	static int Ecm(lua_State *l) { return Give(l, "ecm", "", 1), 0; }

	// Lua's own answer for a table is its place in memory, which is different at each start
	static int ToString(lua_State *l)
	{
		switch (lua_type(l, 1)) {
		case LUA_TNUMBER:
		case LUA_TSTRING:
			lua_settop(l, 1);
			lua_tostring(l, 1);
			break;
		case LUA_TBOOLEAN: lua_pushstring(l, lua_toboolean(l, 1) ? "true" : "false"); break;
		case LUA_TNONE: return Of(l).Stop(l, "tostring needs a value");
		default: lua_pushstring(l, luaL_typename(l, 1));
		}
		return 1;
	}

	static void NeedTable(lua_State *l, const char *problem)
	{
		if (!lua_istable(l, 1)) Of(l).Stop(l, problem);
	}

	static int Insert(lua_State *l)
	{
		NeedTable(l, "table.insert needs a table first");
		const int size = int(lua_rawlen(l, 1)), given = lua_gettop(l);
		if (given != 2 && given != 3) return Of(l).Stop(l, "table.insert needs a table, perhaps a place, and a value");
		int place = size + 1;
		if (given == 3) {
			if (!lua_isnumber(l, 2) || lua_tonumber(l, 2) < 1 || lua_tonumber(l, 2) > size + 1) return Of(l).Stop(l, "table.insert: there is no such place");
			place = int(lua_tointeger(l, 2));
		}
		Of(l).Charge(l, size + 1 - place); // each value that has to move is a step
		for (int i = size; i >= place; i--) {
			lua_rawgeti(l, 1, i);
			lua_rawseti(l, 1, i + 1);
		}
		lua_pushvalue(l, given);
		lua_rawseti(l, 1, place);
		return 0;
	}

	static int Remove(lua_State *l)
	{
		NeedTable(l, "table.remove needs a table first");
		const int size = int(lua_rawlen(l, 1));
		if (size == 0) return 0;
		int place = size;
		if (!lua_isnoneornil(l, 2)) {
			if (!lua_isnumber(l, 2) || lua_tonumber(l, 2) < 1 || lua_tonumber(l, 2) > size) return Of(l).Stop(l, "table.remove: there is no such place");
			place = int(lua_tointeger(l, 2));
		}
		Of(l).Charge(l, size - place);
		lua_rawgeti(l, 1, place);
		for (int i = place; i < size; i++) {
			lua_rawgeti(l, 1, i + 1);
			lua_rawseti(l, 1, i);
		}
		lua_pushnil(l);
		lua_rawseti(l, 1, size);
		return 1;
	}

	// The next key in order whose value is still there
	static int NextPair(lua_State *l)
	{
		const int count = int(lua_rawlen(l, lua_upvalueindex(2)));
		for (int at = int(lua_tointeger(l, lua_upvalueindex(3))) + 1; at <= count; at++) {
			lua_settop(l, 0);
			lua_rawgeti(l, lua_upvalueindex(2), at);
			lua_pushvalue(l, 1);
			lua_rawget(l, lua_upvalueindex(1));
			if (lua_isnil(l, 2)) {
				Of(l).Charge(l, 1);
				continue;
			}
			lua_pushinteger(l, at);
			lua_replace(l, lua_upvalueindex(3));
			return 2;
		}
		return 0;
	}

	// Lua's own order is different at each start of the game, and then a program would fight differently. So the keys are sorted:
	// numbers, texts, false, true. Each key costs a step
	static int Pairs(lua_State *l)
	{
		NeedTable(l, "pairs needs a table");
		ProgramRoom &room = Of(l);
		lua_settop(l, 1);
		room.m_keys.clear();
		for (lua_pushnil(l); lua_next(l, 1); lua_pop(l, 1)) {
			room.Charge(l, 1);
			Key key{ 0, 0.0, nullptr, 0 };
			switch (lua_type(l, 2)) {
			case LUA_TNUMBER: key.number = lua_tonumber(l, 2); break;
			case LUA_TSTRING:
				key.kind = 1;
				key.text = lua_tolstring(l, 2, &key.length);
				break;
			case LUA_TBOOLEAN:
				key.kind = 2;
				key.number = lua_toboolean(l, 2);
				break;
			default: return room.Stop(l, "pairs: only numbers, texts, true and false can be keys");
			}
			room.m_keys.push_back(key);
		}
		std::sort(room.m_keys.begin(), room.m_keys.end());
		lua_pushvalue(l, 1);
		lua_createtable(l, int(room.m_keys.size()), 0);
		for (size_t i = 0; i < room.m_keys.size(); i++) {
			const Key &key = room.m_keys[i];
			if (key.kind == 0) lua_pushnumber(l, key.number);
			else if (key.kind == 1) lua_pushlstring(l, key.text, key.length);
			else lua_pushboolean(l, key.number != 0.0);
			lua_rawseti(l, 3, int(i) + 1);
		}
		lua_pushinteger(l, 0);
		lua_pushcclosure(l, NextPair, 3);
		return 1;
	}
};

// ---------------------------------------------------------------------------------------------------------------------

ProgramRoom::ProgramRoom(const Limits &limits) :
	m_limits(limits)
{
	m_lua = lua_newstate(Allocate, this);
	if (!m_lua) abort();
	Furnish();
	lua_gc(m_lua, LUA_GCCOLLECT, 0);
	m_empty = m_used;
}

ProgramRoom::~ProgramRoom() { lua_close(m_lua); }

void ProgramRoom::Furnish()
{
	lua_State *l = m_lua;
	lua_newtable(l); // 1: all that a program can see

	// Lua's own functions: these, and no other one
	luaL_requiref(l, "_G", luaopen_base, 0); // 2
	for (const char *name : { "ipairs", "tonumber", "type" }) {
		lua_getfield(l, 2, name);
		lua_setfield(l, 1, name);
	}
	luaL_requiref(l, "math", luaopen_math, 0); // 3
	lua_newtable(l);						   // 4
	for (const char *name : { "abs", "atan2", "ceil", "cos", "floor", "huge", "max", "min", "pi", "sin", "sqrt" }) {
		lua_getfield(l, 3, name);
		lua_setfield(l, 4, name);
	}
	lua_setfield(l, 1, "math");
	lua_settop(l, 1);

	static const luaL_Reg common[] = { { "pairs", Words::Pairs }, { "tostring", Words::ToString }, { 0, 0 } };
	luaL_setfuncs(l, common, 0);

	static const luaL_Reg table[] = { { "insert", Words::Insert }, { "remove", Words::Remove }, { 0, 0 } };
	luaL_newlib(l, table);
	lua_setfield(l, 1, "table");

	static const luaL_Reg orders[] = { { "attack", Words::Attack }, { "ecm", Words::Ecm }, { "escape", Words::Escape }, { "hold", Words::Hold }, { "tell", Words::Tell }, { 0, 0 } };
	luaL_newlib(l, orders);
	lua_setfield(l, 1, "order");

	lua_newtable(l);
	lua_setfield(l, 1, "memory");
	lua_newtable(l);
	lua_pushinteger(l, 3);
	lua_setfield(l, -2, "tracks");
	lua_setfield(l, 1, "port");

	// This becomes the world of every text that is loaded, and Lua's own one is gone
	lua_rawseti(l, LUA_REGISTRYINDEX, LUA_RIDX_GLOBALS);
	lua_pushnil(l);
	lua_setfield(l, LUA_REGISTRYINDEX, "_LOADED");
}

// Runs one part of the program under all limits, and says how it ended
ProgramRoom::Result ProgramRoom::Run(int part(ProgramRoom &))
{
	Result result;
	m_steps = m_line = 0;
	m_problem = nullptr;
	m_orders.clear();
	m_started = WorkTime();

	lua_sethook(m_lua, Watch, LUA_MASKCOUNT | LUA_MASKCALL, 1);
	m_watching = true;
	const int status = part(*this);
	m_watching = false;
	lua_sethook(m_lua, nullptr, 0, 0);

	result.steps = m_steps;
	if (status != LUA_OK) {
		result.line = m_line;
		if (m_problem) result.problem = m_problem;
		else if (status == LUA_ERRMEM) result.problem = "one look uses too much memory";
		else {
			// Lua begins with "program:12: "
			const std::string text = lua_isstring(m_lua, -1) ? lua_tostring(m_lua, -1) : "it stopped without a reason";
			const size_t at = text.compare(0, 8, "program:") == 0 ? text.find(": ") : std::string::npos;
			result.problem = at == std::string::npos ? text : text.substr(at + 2);
			if (at != std::string::npos) result.line = std::atoi(text.c_str() + 8);
		}
	} else
		result.orders.swap(m_orders);
	lua_settop(m_lua, 0);
	Measure(result);
	return result;
}

// What the program needs after clearing up, and what it wants to read next
void ProgramRoom::Measure(Result &result)
{
	lua_State *l = m_lua;
	lua_rawgeti(l, LUA_REGISTRYINDEX, LUA_RIDX_GLOBALS);
	for (const char *name : { "ship", "tracks" }) {
		lua_pushnil(l);
		lua_setfield(l, 1, name);
	}
	result.tracks = 3;
	lua_getfield(l, 1, "port");
	if (lua_istable(l, 2)) {
		lua_getfield(l, 2, "tracks");
		if (lua_type(l, 3) == LUA_TNUMBER) result.tracks = int(std::max(0.0, std::min(lua_tonumber(l, 3), double(MOST_TRACKS))));
	}
	lua_settop(l, 0);
	lua_gc(l, LUA_GCCOLLECT, 0);
	result.memory = m_used > m_empty ? m_used - m_empty : 0;
	if (result.problem.empty() && result.memory > m_limits.memory) {
		result.problem = "the program and what it keeps need more memory than the computer has";
		result.orders.clear();
	}
}

ProgramRoom::Result ProgramRoom::Load(const std::string &text)
{
	if (text.size() > MOST_TEXT) {
		Result result;
		result.problem = "the text is longer than 16 KB";
		return result;
	}
	m_text = &text;
	Result result = Run([](ProgramRoom &room) {
		const int status = luaL_loadbufferx(room.m_lua, room.m_text->data(), room.m_text->size(), "=program", "t");
		return status == LUA_OK ? lua_pcall(room.m_lua, 0, 0, 0) : status;
	});
	m_text = nullptr;
	result.orders.clear(); // there are no readings yet
	if (result.problem.empty()) {
		lua_rawgeti(m_lua, LUA_REGISTRYINDEX, LUA_RIDX_GLOBALS);
		lua_getfield(m_lua, 1, "look");
		if (!lua_isfunction(m_lua, 2)) result.problem = "there is no function look()";
		lua_settop(m_lua, 0);
	}
	return result;
}

ProgramRoom::Result ProgramRoom::Look(const Json &ship, const Json &tracks)
{
	lua_State *l = m_lua;
	lua_rawgeti(l, LUA_REGISTRYINDEX, LUA_RIDX_GLOBALS);
	LuaJson::PushToLua(l, ship);
	lua_setfield(l, 1, "ship");
	LuaJson::PushToLua(l, tracks);
	lua_setfield(l, 1, "tracks");
	lua_settop(l, 0);
	return Run([](ProgramRoom &room) {
		lua_rawgeti(room.m_lua, LUA_REGISTRYINDEX, LUA_RIDX_GLOBALS);
		lua_pushliteral(room.m_lua, "look");
		lua_rawget(room.m_lua, 1);
		return lua_pcall(room.m_lua, 0, 0, 0);
	});
}
