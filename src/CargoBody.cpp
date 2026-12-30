// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#include "CargoBody.h"

#include "Game.h"
#include "GameSaveError.h"
#include "JsonUtils.h"
#include "MinedPiece.h" // FORK: cs52
#include "Pi.h"
#include "Sfx.h"
#include "Ship.h"
#include "Space.h"
#include "lua/LuaEvent.h"
#include "lua/LuaTable.h"

CargoBody::CargoBody(const LuaRef &cargo, float selfdestructTimer, uint8_t quantity) :
	m_cargo(cargo),
	m_quantity(quantity)
{
	SetModel("cargo");
	Init();
	ApplyTons(); // FORK: cs52
	m_selfdestructTimer = selfdestructTimer; // number of seconds to live
}

CargoBody::CargoBody(const char *modelName, const LuaRef &cargo, float selfdestructTimer, uint8_t quantity) :
	m_cargo(cargo),
	m_quantity(quantity)
{
	SetModel(modelName);
	Init();
	ApplyTons(); // FORK: cs52
	m_selfdestructTimer = selfdestructTimer; // number of seconds to live
}

CargoBody::CargoBody(const Json &jsonObj, Space *space) :
	DynamicBody(jsonObj, space)
{
	GetModel()->SetLabel(GetLabel());

	try {
		Json cargoBodyObj = jsonObj["cargo_body"];

		m_cargo.LoadFromJson(cargoBodyObj);
		Init();
		m_hitpoints = cargoBodyObj["hit_points"];
		m_selfdestructTimer = cargoBodyObj["self_destruct_timer"];
		m_quantity = cargoBodyObj.value("quantity", 1); // SAVEBUMP
		m_hiddenTons = cargoBodyObj.value("hidden_tons", 0); // FORK: cs52
		if (m_hiddenTons > 0) m_hidden.LoadFromJson(cargoBodyObj["hidden"]);
		ApplyTons(); // FORK: cs52. In games saved before this, each piece had a mass of 1 kg
	} catch (Json::type_error &) {
		throw SavedGameCorruptException();
	}
}

void CargoBody::SaveToJson(Json &jsonObj, Space *space)
{
	DynamicBody::SaveToJson(jsonObj, space);

	Json cargoBodyObj = Json::object(); // Create JSON object to contain cargo body data.

	m_cargo.SaveToJson(cargoBodyObj);
	cargoBodyObj["hit_points"] = m_hitpoints;
	cargoBodyObj["self_destruct_timer"] = m_selfdestructTimer;
	cargoBodyObj["quantity"] = m_quantity;
	if (m_hiddenTons > 0) { // FORK: cs52
		Json hidden = Json::object();
		m_hidden.SaveToJson(hidden);
		cargoBodyObj["hidden"] = hidden;
		cargoBodyObj["hidden_tons"] = m_hiddenTons;
	}

	jsonObj["cargo_body"] = cargoBodyObj; // Add cargo body object to supplied object.
}

void CargoBody::Init()
{
	m_hitpoints = 1.0f;
	std::string cargoname = ScopedTable(m_cargo).CallMethod<std::string>("GetProperName"); // instead of switching to lua twice for the same value
	SetLabel(cargoname);
	SetMassDistributionFromModel();

	std::vector<Color> colors;
	//metallic blue-orangeish color scheme
	colors.push_back(Color(255, 198, 64));
	colors.push_back(Color(0, 222, 255));
	colors.push_back(Color(255, 255, 255));

	SceneGraph::ModelSkin skin;
	skin.SetColors(colors);
	skin.SetDecal("pioneer");
	skin.Apply(GetModel());
	GetModel()->SetColors(colors);
}

// FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md
bool CargoBody::IsRock() const
{
	return MinedPiece::IsRock(GetModel()->GetName());
}

bool CargoBody::IsRubbish() const
{
	return IsRock() && ScopedTable(m_cargo).Get<std::string>("name", "") == "rubbish";
}

bool CargoBody::TurnsToDust() const
{
	return IsRock() && (m_quantity <= 1 || (m_quantity <= DUST_TONS && IsRubbish()));
}

double CargoBody::GetTons() const
{
	return m_quantity * ScopedTable(m_cargo).Get<double>("mass", 1.0);
}

double CargoBody::GetDiameter() const
{
	return IsRock() ? MinedPiece::Diameter(ScopedTable(m_cargo).Get<std::string>("name", ""), GetTons()) : 2.0 * GetPhysRadius();
}

// The mass that belongs to the tons, and for a rock also its size and how hard it is to turn
void CargoBody::ApplyTons()
{
	if (IsRock()) {
		SetScale(MinedPiece::Scale(ScopedTable(m_cargo).Get<std::string>("name", ""), GetTons()));
		SetMassDistributionFromModel();
		const double radius = 0.5 * GetDiameter();
		SetInertiaPerMass(vector3d(0.4 * radius * radius)); // a solid ball
	}
	SetMass(1000.0 * std::max(0.001, GetTons()));
}

void CargoBody::TimeStepUpdate(const float timeStep)
{
	// FORK: cs52. Here, because during the collisions no body can be added
	if (m_breakDamage > 0.0f && !IsDead()) {
		MinedPiece::Break(this, m_breakDamage);
		LuaEvent::Queue("onCargoDestroyed", this);
		Pi::game->GetSpace()->KillBody(this);
		SfxManager::AddDust(this, 0.5 * GetDiameter());
		return;
	}

	// Suggestion: since cargo doesn't need thrust or AI, it could be
	// converted into an idle object on orbital rails, set up to only take
	// memory & save file space (not CPU power) when far from the player.
	// Until then, we kill it after some time, to not clutter up the current
	// star system.

	if (!is_zero_exact(m_selfdestructTimer)) {
		m_selfdestructTimer -= timeStep;
		if (m_selfdestructTimer <= 0) {
			LuaEvent::Queue("onCargoDestroyed", this);
			Pi::game->GetSpace()->KillBody(this);
			SfxManager::Add(this, TYPE_EXPLOSION);
		}
	}
	DynamicBody::TimeStepUpdate(timeStep);
}

bool CargoBody::OnDamage(Body *attacker, float kgDamage, const CollisionContact &contactData)
{
	m_hitpoints -= kgDamage * 0.001f;
	// FORK: cs52. A rock of several tons breaks into smaller ones, but small rubbish is only dust
	if (m_hitpoints < 0 && IsRock() && (!TurnsToDust() || m_hiddenTons > 0)) {
		m_breakDamage = std::max(1.0f, kgDamage);
		return true;
	}
	if (m_hitpoints < 0) {
		if (attacker && attacker->IsType(ObjectType::BODY))
			LuaEvent::Queue("onCargoDestroyed", this, dynamic_cast<Body *>(attacker));
		else
			LuaEvent::Queue("onCargoDestroyed", this);
		Pi::game->GetSpace()->KillBody(this);
		if (IsRock()) // FORK: cs52
			SfxManager::AddDust(this, 0.5 * GetDiameter());
		else
			SfxManager::Add(this, TYPE_EXPLOSION);
	}
	return true;
}

bool CargoBody::OnCollision(Body *b, Uint32 flags, double relVel)
{
	// ignore collision if its about to be scooped
	if (b->IsType(ObjectType::SHIP)) {
		int cargoscoop_cap = b->Properties().Get("cargo_scoop_cap");
		// FORK: cs52. Only a gentle touch is a catch, and only the ship knows whether there is room, so the ship tells the scripts
		if (cargoscoop_cap > 0 && (GetVelocity() - static_cast<Ship *>(b)->GetVelocity()).Length() <= CATCH_SPEED)
			return true;
	}
	// FORK: cs52. Stone takes a bump. Without this a heavy rock would break as soon as it falls to the ground
	if (IsRock() && relVel < 100.0) return true;

	return DynamicBody::OnCollision(b, flags, relVel);
}

void CargoBody::Render(Graphics::Renderer *r, const Camera *camera, const vector3d &viewCoords, const matrix4x4d &viewTransform)
{
	RenderModel(r, camera, viewCoords, viewTransform);
}

void CargoBody::SetLabel(const std::string &label)
{
	assert(GetModel());
	GetModel()->SetLabel(label);
	Body::SetLabel(label);
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-30 - cs52: Loose cargo has its real weight, and big rocks break.
// 2026-12-30 - cs52: Small rubbish turns into dust, and a rock can hold something of value.
//------------------------------------------------------------------------------------/
