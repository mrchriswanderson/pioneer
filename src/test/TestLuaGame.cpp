// FORK: cs21 -- CustomCodeDoc/change-sets/cs21-game-log.md
// A game script may ask whether the ship is in hyperspace while no flight is open, as in the main menu. That crashed the game (B-109).

#include "Pi.h"
#include "doctest/doctest.h"
#include "lua/Lua.h"
#include "lua/LuaGame.h"
#include "lua/LuaManager.h"

#include <string>

TEST_CASE("Game.InHyperspace without a flight")
{
	REQUIRE(Pi::game == nullptr);
	Lua::Init(nullptr);
	LuaGame::Register();

	lua_State *l = Lua::manager->GetLuaState();
	const int top = lua_gettop(l);
	REQUIRE(luaL_loadstring(l, "local Game = ... ; return Game.InHyperspace()") == LUA_OK);
	lua_getfield(l, LUA_REGISTRYINDEX, "CoreImports");
	lua_getfield(l, -1, "Game");
	lua_remove(l, -2);
	const int failed = lua_pcall(l, 1, 1, 0);
	INFO(std::string(failed ? lua_tostring(l, -1) : ""));
	REQUIRE(failed == LUA_OK);
	CHECK(lua_isboolean(l, -1));
	CHECK_FALSE(lua_toboolean(l, -1));

	lua_settop(l, top);
	Lua::Uninit();
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-28 - cs21: First version: no crash when a script asks about hyperspace without a flight.
//------------------------------------------------------------------------------------/
