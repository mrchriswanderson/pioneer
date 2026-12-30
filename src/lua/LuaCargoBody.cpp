// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#include "CargoBody.h"
#include "LuaObject.h"
#include "LuaUtils.h"

/*
 * Class: CargoBody
 *
 * Class representing an item of cargo floating in space. Inherits from
 * <ModelBody>.
 */

// FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md
/*
 * Method: GetTons
 *
 * > tons = cargobody:GetTons()
 */
static int l_cargobody_get_tons(lua_State *l)
{
	lua_pushnumber(l, LuaObject<CargoBody>::CheckFromLua(1)->GetTons());
	return 1;
}

/*
 * Method: GetCargoType
 *
 * > commodity = cargobody:GetCargoType()
 */
static int l_cargobody_get_cargo_type(lua_State *l)
{
	LuaObject<CargoBody>::CheckFromLua(1)->GetCargoType().PushCopyToStack();
	return 1;
}

/*
 * Method: IsRock
 *
 * True for a mined rock, false for a box
 *
 * > rock = cargobody:IsRock()
 */
static int l_cargobody_is_rock(lua_State *l)
{
	lua_pushboolean(l, LuaObject<CargoBody>::CheckFromLua(1)->IsRock());
	return 1;
}

/*
 * Method: GetDiameter
 *
 * > meters = cargobody:GetDiameter()
 */
static int l_cargobody_get_diameter(lua_State *l)
{
	lua_pushnumber(l, LuaObject<CargoBody>::CheckFromLua(1)->GetDiameter());
	return 1;
}

/*
 * Method: TurnsToDust
 *
 * True for a rock that one good shot destroys. A heavier one breaks into smaller rocks first
 *
 * > dust = cargobody:TurnsToDust()
 */
static int l_cargobody_turns_to_dust(lua_State *l)
{
	lua_pushboolean(l, LuaObject<CargoBody>::CheckFromLua(1)->TurnsToDust());
	return 1;
}

template <>
const char *LuaObject<CargoBody>::s_type = "CargoBody";

template <>
void LuaObject<CargoBody>::RegisterClass()
{
	const char *l_parent = "ModelBody";

	static const luaL_Reg l_methods[] = { // FORK: cs52
		{ "GetTons", l_cargobody_get_tons },
		{ "GetCargoType", l_cargobody_get_cargo_type },
		{ "IsRock", l_cargobody_is_rock },
		{ "GetDiameter", l_cargobody_get_diameter },
		{ "TurnsToDust", l_cargobody_turns_to_dust },
		{ 0, 0 }
	};

	LuaObjectBase::CreateClass(s_type, l_parent, l_methods, 0, 0);
	LuaObjectBase::RegisterPromotion(l_parent, s_type, LuaObject<CargoBody>::DynamicCastPromotionTest);
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-30 - cs52: Scripts can ask for the tons, the kind and the size of loose cargo.
// 2026-12-30 - cs52: Scripts can ask whether a rock is only dust after one shot.
//------------------------------------------------------------------------------------/
