// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs32 -- CustomCodeDoc/change-sets/cs32-ai-mining.md
//
// One shot of the mining cannon into the ground of an asteroid. The ship flies there, stays above the ground with its bow down,
// fires once, and the command ends when the shot must have hit. It decides nothing: which piece to catch, and when to stop, is up to the caller.

#include "CargoBody.h"
#include "Frame.h"
#include "Game.h"
#include "GroundAhead.h"
#include "JsonUtils.h"
#include "Pi.h"
#include "Planet.h"
#include "Ship.h"
#include "ShipAICmd.h"
#include "Space.h"
#include "ship/GunManager.h"
#include "ship/Propulsion.h"

static constexpr double HEIGHT = 600.0;		   // metres above the ground. FORK: cs52: the rocks are slower now, so the ship is nearer
static constexpr double HANDOVER = 4500.0;	   // metres: from here the last way is quicker without AICmdFlyTo
static constexpr double NEAR_HEIGHT = 15000.0;	   // below this the ship goes back to HEIGHT by itself, without the long way of AICmdFlyTo
static constexpr double RESERVE = 0.2;			   // FORK: cs53: the way down to the ground is planned with this share of the braking kept back
static constexpr double FAST_HEIGHT = 3000.0;	   // FORK: cs53: the fast way down ends here, clear of the hills beside the path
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
	// FORK: cs53 -- CustomCodeDoc/change-sets/cs53-autopilot-arrival.md. The way that the ship needs to stop with the reverse thrusters, which point
	// at the ground here. AICmdFlyTo brakes with the main engines, and during the turn between the two the ship hardly brakes
	const double speed = ship->GetVelocityRelTo(ground).Length();
	const double stopping = speed * speed / (2.0 * (1.0 - RESERVE) * std::min(m_prop->GetAccelRev(), m_prop->GetAccelFwd()));
	const double turning = speed * m_prop->GetTurnTime(M_PI);
	const double left = altitude - height;
	if (!m_child && (!flying || altitude > NEAR_HEIGHT || (left > 0.0 && stopping > left))) {
		// The last way down is slow, and follows the ground below the ship. On a small moon this height stays inside its frame, and below the handover
		const double fast = std::max(height, std::min(FAST_HEIGHT, 0.4 * (Frame::GetFrame(ground)->GetRadius() - terrain)));
		AICmdFlyTo *way = new AICmdFlyTo(ship, ground, up * (terrain + fast), 0.0, false);
		way->KeepReserve(RESERVE);
		m_child.reset(way);
	}
	// the last kilometres are quicker without it
	if (m_child && flying && altitude < std::min(HANDOVER, std::max(3.0 * height, 0.5 * (Frame::GetFrame(ground)->GetRadius() - terrain))) && turning + stopping < left) m_child.reset();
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
	// FORK: cs52. All axes turn at once, and the engines work meanwhile. One axis after the other never ends when the ground is behind the ship
	// and exactly to its side: the first axis has nothing to do then, and the others wait for it
	m_prop->EndAISequentialThrusters();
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

// ---------------------------------------------------------------------------------------------------------------------
// FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md. One piece: catch it, or break it with the cannon

static constexpr double TOUCH_SPEED = 0.5 * CargoBody::CATCH_SPEED; // m/s towards the piece when the ship touches it
static constexpr double SHOOT_FROM = 150.0;							// metres between the ship and a rock that it breaks
static constexpr double LOWEST = GroundAhead::LOWEST;				// metres above the ground: no piece is worth more than the ship
static constexpr double RISE_SECONDS = 60.0;						// FORK: B-359: a fresh rock that is not above LOWEST by then stays where it is
static double HeightAboveGround(const Planet *planet, const vector3d &pos)
{
	return pos.Length() - planet->GetTerrainHeight(pos.NormalizedSafe());
}

AICmdCatch::AICmdCatch(DynamicBody *dBody, Body *target, bool shoot) :
	AICommand(dBody, CMD_CATCH),
	m_target(target),
	m_shoot(shoot)
{
	m_prop = dBody->GetComponent<Propulsion>();
	assert(m_prop != nullptr);
}

AICmdCatch::AICmdCatch(const Json &jsonObj) :
	AICommand(jsonObj, CMD_CATCH)
{
	try {
		m_targetIndex = jsonObj["index_for_target"];
		m_shoot = jsonObj["shoot"];
	} catch (Json::type_error &) {
		throw SavedGameCorruptException();
	}
}

AICmdCatch::~AICmdCatch()
{
	HoldFire();
}

void AICmdCatch::SaveToJson(Json &jsonObj)
{
	Json aiCommandObj({});
	AICommand::SaveToJson(aiCommandObj);
	aiCommandObj["index_for_target"] = Pi::game->GetSpace()->GetIndexForBody(m_target);
	aiCommandObj["shoot"] = m_shoot;
	jsonObj["ai_command"] = aiCommandObj;
}

void AICmdCatch::PostLoadFixup(Space *space)
{
	AICommand::PostLoadFixup(space);
	m_target = space->GetBodyByIndex(m_targetIndex);
	m_prop = m_dBody->GetComponent<Propulsion>();
	assert(m_prop != nullptr);
	if (GunManager *guns = m_shoot ? m_dBody->GetComponent<GunManager>() : nullptr) guns->SetAllGroupsFiring(false);
}

void AICmdCatch::OnDeleted(const Body *body)
{
	if (m_oldAim == body) m_oldAim = nullptr;
	if (m_target == body) {
		HoldFire();
		m_target = nullptr;
	}
	AICommand::OnDeleted(body);
}

void AICmdCatch::HoldFire()
{
	if (!m_firing) return;
	m_firing = false;
	GunManager *guns = m_dBody->GetComponent<GunManager>();
	guns->SetGroupFiring(m_group, false);
	guns->SetGroupTarget(m_group, m_oldAim);
	m_oldAim = nullptr;
}

// Is nothing but the target, and rubbish, in the way of the shot or behind it? A shot that misses flies on
static bool LineIsFree(const Ship *ship, const Body *target, double range)
{
	const vector3d dir = target->GetPositionRelTo(ship).NormalizedSafe();
	for (const Body *b : Pi::game->GetSpace()->GetBodies()) {
		if (b == ship || b == target || b->IsDead()) continue;
		const bool cargo = b->IsType(ObjectType::CARGOBODY);
		if (!cargo && !b->IsType(ObjectType::SHIP) && !b->IsType(ObjectType::SPACESTATION)) continue;
		if (cargo && static_cast<const CargoBody *>(b)->IsRubbish()) continue;
		const vector3d pos = b->GetPositionRelTo(ship);
		const double along = pos.Dot(dir);
		if (along < 0.0 || along > range + b->GetPhysRadius()) continue;
		// room for the size of the body, the guns' error, and its own movement until the shot is there
		if ((pos - along * dir).Length() < b->GetPhysRadius() + 5.0 + 0.02 * along) return false;
	}
	return true;
}

bool AICmdCatch::TimeStepUpdate()
{
	if (!m_target || m_target->IsDead() || !m_dBody->IsType(ObjectType::SHIP)) return true;
	Ship *ship = static_cast<Ship *>(m_dBody);
	if (ship->GetFlightState() == Ship::JUMPING) return false;
	if (ship->GetFlightState() != Ship::FLYING) return true;

	const vector3d toTarget = m_target->GetPositionRelTo(ship);
	const vector3d dir = toTarget.NormalizedSafe();
	const double dist = toTarget.Length();
	const double brake = 0.25 * std::min(m_prop->GetAccelRev(), m_prop->GetAccelFwd());

	// Fast from far away and slow at the end, always measured from the piece
	double closing;
	if (m_shoot) {
		const double off = dist - SHOOT_FROM;
		closing = (off < 0.0 ? -1.0 : 1.0) * std::min(std::abs(off) * 0.5, sqrt(2.0 * brake * std::abs(off)));
	} else {
		const double gap = std::max(0.0, dist - ship->GetPhysRadius() - m_target->GetPhysRadius());
		closing = std::min(TOUCH_SPEED + 0.5 * gap, sqrt(TOUCH_SPEED * TOUCH_SPEED + 2.0 * brake * gap));
	}
	vector3d want = m_target->GetVelocityRelTo(ship->GetFrame()) + closing * dir;

	// Near the ground the ship keeps its distance from it, and it leaves a piece that is too low
	vector3d change = (want - ship->GetVelocity()) * ship->GetOrient(); // in the axes of the ship
	const Frame *frame = Frame::GetFrame(ship->GetFrame());
	if (Body *b = frame->GetBody(); b && b->IsType(ObjectType::PLANET)) {
		const FrameId ground = Frame::GetFrame(b->GetFrame())->GetRotFrame();
		const Planet *planet = static_cast<Planet *>(b);
		// a fresh rock rises from the ground: the ship waits above it. One that is low and falls, or hardly rises, is lost
		const vector3d piece = m_target->GetPositionRelTo(ground);
		const double low = HeightAboveGround(planet, piece), rising = m_target->GetVelocityRelTo(ground).Dot(piece.NormalizedSafe());
		if (low < LOWEST && (rising <= 0.0 || low + rising * RISE_SECONDS < LOWEST)) return true;

		const matrix3x3d toShipFrame = Frame::GetFrame(ground)->GetOrientRelTo(ship->GetFrame());
		const vector3d velocity = ship->GetVelocityRelTo(ground);
		const vector3d moves = ship->GetVelocity() - toShipFrame * velocity; // the ground itself, seen from the frame of the ship
		// upwards and sideways the ship has only its small thrusters
		const auto height = [planet](const vector3d &pos) { return HeightAboveGround(planet, pos); };
		const vector3d wish = (want - moves) * toShipFrame;
		const vector3d safe = GroundAhead::KeepAbove(height, ship->GetPositionRelTo(ground), velocity, wish, 0.4 * m_prop->GetAccelMin(), dist);
		if (!safe.ExactlyEqual(wish)) {
			const auto axes = [&](const vector3d &v) { return (toShipFrame * v) * ship->GetOrient(); };
			const double step = Pi::game->GetTimeStep() / ship->GetMass();
			change = GroundAhead::Change(axes(velocity), axes(safe), axes(ship->GetPositionRelTo(ground).NormalizedSafe()),
				m_prop->GetThrust(vector3d(1.0)) * step, m_prop->GetThrust(vector3d(-1.0)) * step);
		}
	}

	// The engines work while the ship turns, as in a fight. Otherwise a big ship turns so long that the rock is gone
	m_prop->EndAISequentialThrusters();
	m_prop->ClearLinThrusterState();
	m_prop->ClearAngThrusterState();
	m_prop->AIFaceDirection(dir);
	m_prop->AIChangeVelBy(change);

	if (m_shoot) {
		GunManager *guns = ship->GetComponent<GunManager>();
		size_t index;
		const GunManager::WeaponState *cannon = FindMiningCannon(guns, index);
		if (!cannon) return true;
		const bool ready = dist < 2.0 * SHOOT_FROM && dist > 0.5 * SHOOT_FROM && std::abs(closing) < 20.0 &&
			LineIsFree(ship, m_target, cannon->data.projectile.speed * cannon->data.projectile.lifespan);
		if (ready && !m_firing) {
			m_group = cannon->group;
			m_oldAim = guns->GetGroupTarget(m_group);
			guns->SetGroupTarget(m_group, m_target); // the guns aim ahead of it, and fire only when it is in front of them
			guns->SetGroupFireWithoutTargeting(m_group, false);
			guns->SetGroupFiring(m_group, true);
			m_firing = true;
		} else if (!ready)
			HoldFire();
	}
	return false;
}
