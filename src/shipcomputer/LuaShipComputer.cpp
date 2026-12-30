// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs28 -- CustomCodeDoc/change-sets/cs28-ship-computer.md
// The game's scripts load a program into the player's ship computer here, and run it. Mods cannot: the interface is protected.

#include "shipcomputer/LuaShipComputer.h"

#include "FileSystem.h"
#include "Json.h"
#include "lua/Lua.h"
#include "lua/LuaObject.h"
#include "lua/LuaUtils.h"
#include "shipcomputer/ProgramRoom.h"

#include <memory>

static std::unique_ptr<ProgramRoom> s_room; // only the player's ship runs programs

// Readings are numbers, texts, true or false, and tables of these. Anything else is left out
static Json ToJson(lua_State *l, int index, int depth = 0)
{
	index = lua_absindex(l, index);
	switch (lua_type(l, index)) {
	case LUA_TNUMBER: return lua_tonumber(l, index);
	case LUA_TBOOLEAN: return bool(lua_toboolean(l, index));
	case LUA_TSTRING: return std::string(lua_tostring(l, index));
	case LUA_TTABLE: break;
	default: return nullptr;
	}
	Json out = nullptr;
	if (depth > 3) return out;
	const int size = int(lua_rawlen(l, index));
	if (size > 0) {
		out = Json::array();
		for (int i = 1; i <= size; i++) {
			lua_rawgeti(l, index, i);
			out.push_back(ToJson(l, -1, depth + 1));
			lua_pop(l, 1);
		}
		return out;
	}
	out = Json::object();
	for (lua_pushnil(l); lua_next(l, index); lua_pop(l, 1))
		if (lua_type(l, -2) == LUA_TSTRING) out[lua_tostring(l, -2)] = ToJson(l, -1, depth + 1);
	return out;
}

static int PushResult(lua_State *l, const ProgramRoom::Result &result)
{
	lua_newtable(l);
	if (!result.problem.empty()) {
		lua_pushstring(l, result.problem.c_str());
		lua_setfield(l, -2, "problem");
	}
	lua_pushinteger(l, result.line);
	lua_setfield(l, -2, "line");
	lua_pushinteger(l, result.steps);
	lua_setfield(l, -2, "steps");
	lua_pushinteger(l, lua_Integer(result.memory));
	lua_setfield(l, -2, "memory");
	lua_pushinteger(l, result.tracks);
	lua_setfield(l, -2, "tracks");
	lua_newtable(l);
	int count = 0;
	for (const ProgramRoom::Order &order : result.orders) {
		lua_newtable(l);
		lua_pushstring(l, order.name.c_str());
		lua_setfield(l, -2, "name");
		lua_pushstring(l, order.value.c_str());
		lua_setfield(l, -2, "value");
		lua_pushstring(l, order.why.c_str());
		lua_setfield(l, -2, "why");
		lua_rawseti(l, -2, ++count);
	}
	lua_setfield(l, -2, "orders");
	return 1;
}

// text = ShipComputer.Read(name) -- a program that comes with the game, from data/programs
static int l_read(lua_State *l)
{
	const std::string name = luaL_checkstring(l, 1);
	if (name.empty() || name.find_first_not_of("abcdefghijklmnopqrstuvwxyz0123456789-") != std::string::npos) return 0;
	RefCountedPtr<FileSystem::FileData> file = FileSystem::gameDataFiles.ReadFile("programs/" + name + ".lua");
	if (!file) return 0;
	lua_pushlstring(l, file->GetData(), file->GetSize());
	return 1;
}

// result = ShipComputer.Load(text, steps, memory) -- in a new room. 'steps' is the limit for one look
static int l_load(lua_State *l)
{
	size_t length;
	const char *text = luaL_checklstring(l, 1, &length);
	ProgramRoom::Limits limits;
	limits.steps = luaL_checkinteger(l, 2);
	limits.memory = size_t(luaL_checkinteger(l, 3));
	s_room.reset(new ProgramRoom(limits));
	const ProgramRoom::Result result = s_room->Load(std::string(text, length));
	if (!result.problem.empty()) s_room.reset();
	return PushResult(l, result);
}

// load, looks = ShipComputer.Check(text, steps, memory, { { ship = ..., tracks = ... }, ... }) -- cs43
// Tries a program in a room of its own, on these readings, one after the other. The program that flies does not notice.
// After a problem while loading there are no looks
static int l_check(lua_State *l)
{
	size_t length;
	const char *text = luaL_checklstring(l, 1, &length);
	ProgramRoom::Limits limits;
	limits.steps = luaL_checkinteger(l, 2);
	limits.memory = size_t(luaL_checkinteger(l, 3));
	luaL_checktype(l, 4, LUA_TTABLE);
	ProgramRoom room(limits);
	const ProgramRoom::Result result = room.Load(std::string(text, length));
	PushResult(l, result);
	lua_newtable(l);
	const int looks = lua_gettop(l), count = result.problem.empty() ? int(lua_rawlen(l, 4)) : 0;
	for (int i = 1; i <= count; i++) {
		lua_rawgeti(l, 4, i);
		lua_getfield(l, -1, "ship");
		lua_getfield(l, -2, "tracks");
		PushResult(l, room.Look(ToJson(l, -2), ToJson(l, -1)));
		lua_rawseti(l, looks, i);
		lua_settop(l, looks);
	}
	return 2;
}

// result = ShipComputer.Look(ship, tracks) -- one call of the program, or nil when none is loaded
static int l_look(lua_State *l)
{
	luaL_checktype(l, 1, LUA_TTABLE);
	luaL_checktype(l, 2, LUA_TTABLE);
	if (!s_room) return 0;
	return PushResult(l, s_room->Look(ToJson(l, 1), ToJson(l, 2)));
}

// ShipComputer.Unload()
static int l_unload(lua_State *)
{
	s_room.reset();
	return 0;
}

void LuaShipComputer::Register()
{
	lua_State *l = Lua::manager->GetLuaState();
	LUA_DEBUG_START(l);

	static const luaL_Reg l_methods[] = {
		{ "Read", l_read },
		{ "Load", l_load },
		{ "Check", l_check },
		{ "Look", l_look },
		{ "Unload", l_unload },
		{ 0, 0 }
	};

	lua_getfield(l, LUA_REGISTRYINDEX, "CoreImports");
	LuaObjectBase::CreateObject(l_methods, 0, 0, true); // protected interface
	lua_setfield(l, -2, "ShipComputer");
	lua_pop(l, 1);

	LUA_DEBUG_END(l, 0);
}
