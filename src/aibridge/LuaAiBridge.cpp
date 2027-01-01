// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs03 -- CustomCodeDoc/change-sets/cs03-ai-bridge.md
// The game's scripts take the AI's requests here and answer them. Mods cannot: the interface is protected.

#include "aibridge/LuaAiBridge.h"

#include "FileSystem.h"
#include "Json.h"
#include "Pictures.h"
#include "SaveGameManager.h"
#include "aibridge/AiBridge.h"
#include "lua/Lua.h"
#include "lua/LuaJson.h"
#include "lua/LuaObject.h"
#include "lua/LuaUtils.h"

// AIBridge.Port() -- the port, or nil when the bridge is off
static int l_port(lua_State *l)
{
	if (!AiBridge::Port()) return 0;
	lua_pushinteger(l, AiBridge::Port());
	return 1;
}

// id, request, story = AIBridge.Next() -- the next request as a table, or nil when there is none
// FORK: cs07 -- 'story' is true when the AI that writes missions sent it
static int l_next(lua_State *l)
{
	AiBridge::Call call;
	if (!AiBridge::Next(call)) return 0;
	lua_pushinteger(l, call.id);
	LuaJson::PushToLua(l, Json::parse(call.body)); // the server has checked it
	lua_pushboolean(l, call.story);
	return 3;
}

// waiting = AIBridge.Reply(id, json) -- false when nobody waits for the answer any more
static int l_reply(lua_State *l)
{
	size_t length;
	const unsigned id = unsigned(luaL_checkinteger(l, 1));
	const char *json = luaL_checklstring(l, 2, &length);
	lua_pushboolean(l, AiBridge::Reply(id, std::string(json, length)));
	return 1;
}

// waiting = AIBridge.IsWaiting(id)
static int l_is_waiting(lua_State *l)
{
	lua_pushboolean(l, AiBridge::IsWaiting(unsigned(luaL_checkinteger(l, 1))));
	return 1;
}

// AIBridge.AllowSaves(allowed) -- a practice game must not replace the player's saves
static int l_allow_saves(lua_State *l)
{
	SaveGameManager::AllowSaves(lua_toboolean(l, 1));
	return 0;
}

// FORK: cs81 -- CustomCodeDoc/change-sets/cs81-ai-pictures.md
// taken = AIBridge.TakePicture(max_width) -- the picture that is on the screen now, for the AI. False while one is being made
static int l_take_picture(lua_State *l)
{
	lua_pushboolean(l, Pictures::TakeForAI(int(luaL_checkinteger(l, 1))));
	return 1;
}

static int PushPicture(lua_State *l, const Pictures::Result &picture)
{
	lua_pushstring(l, picture.file.c_str());
	lua_pushinteger(l, picture.width);
	lua_pushinteger(l, picture.height);
	return 3;
}

// file, width, height = AIBridge.NextPicture() -- nil until it is finished. The file is '' when it failed
static int l_next_picture(lua_State *l)
{
	Pictures::Result picture;
	return Pictures::NextForAI(picture) ? PushPicture(l, picture) : 0;
}

// file, width, height, folder = AIBridge.NextPlayerPicture() -- the same for one that the player took with F12
static int l_next_player_picture(lua_State *l)
{
	Pictures::Result picture;
	if (!Pictures::NextForPlayer(picture)) return 0;
	PushPicture(l, picture);
	lua_pushstring(l, FileSystem::JoinPath(FileSystem::userFiles.GetRoot(), Pictures::FOLDER).c_str());
	return 4;
}

void LuaAiBridge::Register()
{
	lua_State *l = Lua::manager->GetLuaState();
	LUA_DEBUG_START(l);

	static const luaL_Reg l_methods[] = {
		{ "Port", l_port },
		{ "Next", l_next },
		{ "Reply", l_reply },
		{ "IsWaiting", l_is_waiting },
		{ "AllowSaves", l_allow_saves },
		{ "TakePicture", l_take_picture }, // cs81
		{ "NextPicture", l_next_picture },
		{ "NextPlayerPicture", l_next_player_picture },
		{ 0, 0 }
	};

	lua_getfield(l, LUA_REGISTRYINDEX, "CoreImports");
	LuaObjectBase::CreateObject(l_methods, 0, 0, true); // protected interface
	lua_setfield(l, -2, "AIBridge");
	lua_pop(l, 1);

	LUA_DEBUG_END(l, 0);
}

// Change log (oldest first)
// 2026-12-31 - cs81: TakePicture, NextPicture and NextPlayerPicture.
