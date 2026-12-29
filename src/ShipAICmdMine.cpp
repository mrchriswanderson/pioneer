// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs32 -- CustomCodeDoc/change-sets/cs32-ai-mining.md
//
// One shot of the mining cannon into the ground of an asteroid. The ship flies there, stays above the ground with its bow down,
// fires once, and the command ends when the shot must have hit. It decides nothing: which piece to catch, and when to stop, is up to the caller.

#include "Frame.h"
#include "Game.h"
#include "JsonUtils.h"
#include "Pi.h"
#include "Planet.h"
#include "Ship.h"
#include "ShipAICmd.h"
#include "Space.h"
#include "ship/GunManager.h"
#include "ship/Propulsion.h"

static constexpr double HEIGHT = 1500.0;		   // metres above the ground: time enough to get in the way of a piece
static constexpr double NEAR_HEIGHT = 15000.0;	   // below this the ship goes back to HEIGHT by itself, without the long way of AICmdFlyTo
static constexpr double MAX_DRIFT = 20.0;		   // m/s along the ground at the moment of the shot
static constexpr double AIM_ERROR = DEG2RAD(1.0);

AICmdShootGround::AICmdShootGround(DynamicBody *dBody, Planet *target) :
	AICommand(dBody, CMD_SHOOTGROUND),
	m_target(target)
{
	m_prop = dBody->GetComponent<Propulsion>();
	assert(m_prop != nullptr);
}

AICmdShootGround::AICmdShootGround(const Json &jsonObj) :
	AICommand(jsonObj, CMD_SHOOTGROUND)
{
	try {
		m_targetIndex = jsonObj["index_for_target"];
		m_hitTime = jsonObj["hit_time"];
	} catch (Json::type_error &) {
		throw SavedGameCorruptException();
	}
}

AICmdShootGround::~AICmdShootGround()
{
	HoldFire();
}

void AICmdShootGround::SaveToJson(Json &jsonObj)
{
	Json aiCommandObj({});
	AICommand::SaveToJson(aiCommandObj);
	aiCommandObj["index_for_target"] = Pi::game->GetSpace()->GetIndexForBody(m_target);
	aiCommandObj["hit_time"] = m_hitTime;
	jsonObj["ai_command"] = aiCommandObj;
}

void AICmdShootGround::PostLoadFixup(Space *space)
{
	AICommand::PostLoadFixup(space);
	m_target = static_cast<Planet *>(space->GetBodyByIndex(m_targetIndex));
	m_prop = m_dBody->GetComponent<Propulsion>();
	assert(m_prop != nullptr);
	// a game saved in the moment of the shot would go on firing
	if (GunManager *guns = m_dBody->GetComponent<GunManager>()) guns->SetAllGroupsFiring(false);
}

void AICmdShootGround::OnDeleted(const Body *body)
{
	if (static_cast<const Body *>(m_target) == body) m_target = nullptr;
	if (m_oldAim == body) m_oldAim = nullptr;
	AICommand::OnDeleted(body);
}

// The first mining cannon, or nullptr
static const GunManager::WeaponState *FindMiningCannon(const GunManager *guns, size_t &index)
{
	const auto &weapons = guns->GetWeapons();
	for (index = 0; index < weapons.size(); index++)
		if (weapons[index].data.projectile.mining) return &weapons[index];
	return nullptr;
}

void AICmdShootGround::HoldFire()
{
	if (!m_firing) return;
	m_firing = false;
	GunManager *guns = m_dBody->GetComponent<GunManager>();
	guns->SetGroupFiring(m_group, false);
	guns->SetGroupTarget(m_group, m_oldAim);
	m_oldAim = nullptr;
}

bool AICmdShootGround::TimeStepUpdate()
{
	if (!m_target || !m_dBody->IsType(ObjectType::SHIP)) return true;
	Ship *ship = static_cast<Ship *>(m_dBody);
	if (ship->GetFlightState() == Ship::JUMPING) return false;

	// Everything is measured in the frame that turns with the ground
	const FrameId ground = Frame::GetFrame(m_target->GetFrame())->GetRotFrame();
	const vector3d pos = ship->GetPositionRelTo(ground);
	const vector3d up = pos.NormalizedSafe();
	const double terrain = m_target->GetTerrainHeight(up);
	// small asteroids have a small frame, and shots hit the ground only inside it
	const double height = std::min(HEIGHT, std::max(200.0, 0.5 * (Frame::GetFrame(ground)->GetRadius() - terrain)));
	const double altitude = pos.Length() - terrain;

	const bool flying = ship->GetFlightState() == Ship::FLYING;
	if (!m_child && (!flying || altitude > NEAR_HEIGHT))
		m_child.reset(new AICmdFlyTo(ship, ground, up * (terrain + height), 0.0, false));
	// the last kilometres are quicker without it
	if (m_child && flying && altitude < 3.0 * height && ship->GetVelocityRelTo(ground).Length() < 350.0) m_child.reset();
	if (!ProcessChild()) return false;
	if (!flying) return false;

	GunManager *guns = ship->GetComponent<GunManager>();
	size_t index;
	const GunManager::WeaponState *cannon = FindMiningCannon(guns, index);
	if (!cannon) return true;

	if (m_firing && guns->GetGunsFiredThisFrame()[index]) {
		HoldFire();
		const vector3d bow = -ship->GetOrientRelTo(ground).VectorZ();
		const double speed = cannon->data.projectile.speed - ship->GetVelocityRelTo(ground).Dot(up);
		m_hitTime = Pi::game->GetTime() + altitude / std::max(1.0, -bow.Dot(up) * speed) + 2.0 * Pi::game->GetTimeStep();
	}
	if (m_hitTime > 0.0 && Pi::game->GetTime() >= m_hitTime) return true;

	// Back to the right height without falling faster than the ship can brake
	const double off = height - altitude;
	const double brake = 0.5 * std::min(m_prop->GetAccelRev(), m_prop->GetAccelFwd());
	const double climb = (off < 0.0 ? -1.0 : 1.0) * std::min(std::abs(off) * 0.5, sqrt(2.0 * brake * std::abs(off)));

	const matrix3x3d toShipFrame = Frame::GetFrame(ground)->GetOrientRelTo(ship->GetFrame());
	const vector3d upHere = toShipFrame * up;
	const vector3d drift = toShipFrame * ship->GetVelocityRelTo(ground); // over the ground
	const vector3d error = climb * upHere - drift;
	const double angle = m_prop->AIFaceDirection(-upHere);
	m_prop->AIChangeVelBy(error * ship->GetOrient());

	const vector3d sideways = drift - drift.Dot(upHere) * upHere;
	const bool inPlace = altitude > 0.5 * height && altitude < 1.5 * height && ship->GetFrame() == ground && sideways.Length() < MAX_DRIFT;
	if (!m_firing && m_hitTime <= 0.0 && inPlace && angle < AIM_ERROR && cannon->nextFireTime <= Pi::game->GetTime() &&
		cannon->temperature < cannon->data.overheatThreshold) {
		// Straight ahead, not at the ship that the player has chosen as a target
		m_group = cannon->group;
		m_oldAim = guns->GetGroupTarget(m_group);
		guns->SetGroupTarget(m_group, nullptr);
		guns->SetGroupFireWithoutTargeting(m_group, true);
		guns->SetGroupFiring(m_group, true);
		m_firing = true;
	}
	return false;
}
