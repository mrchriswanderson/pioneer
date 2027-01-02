// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#include "Player.h"

#include "Frame.h"
#include "Game.h"
#include "GameConfig.h"
#include "GameLog.h"
#include "HyperspaceCloud.h"
#include "Lang.h"
#include "Pi.h"
#include "SectorView.h"
#include "Sfx.h"
#include "Space.h" // FORK: cs29
#include "SpaceStation.h"
#include "StringF.h"
#include "SystemView.h" // for the transfer planner
#include "WorldView.h"
#include "collider/CollisionContact.h" // FORK: cs98
#include "lua/LuaEvent.h"
#include "lua/LuaObject.h"
#include "lua/LuaVector.h" // FORK: cs98
#include "pigui/LuaPiGui.h"
#include "scenegraph/CollisionGeometry.h" // FORK: cs98
#include "ship/PlayerShipController.h"
#include "ship/ShipController.h"
#include "sound/Sound.h"

//Some player specific sounds
static Sound::Event s_soundUndercarriage;
static Sound::Event s_soundHyperdrive;

Player::Player(const ShipType::Id &shipId) :
	Ship(shipId)
{
	SetController(new PlayerShipController());
	InitCockpit();
	m_atmosAccel = vector3d(0.0f, 0.0f, 0.0f);

	static_cast<PlayerShipController *>(m_controller)->onChangeTarget.connect([=](Body *target) {
		LuaEvent::Queue(PiGui::GetEventQueue(), "onPlayerTargetChanged", target);
	});
}

Player::Player(const Json &jsonObj, Space *space) :
	Ship(jsonObj, space)
{
	InitCockpit();

	static_cast<PlayerShipController *>(m_controller)->onChangeTarget.connect([=](Body *target) {
		LuaEvent::Queue(PiGui::GetEventQueue(), "onPlayerTargetChanged", target);
	});
}

void Player::SetShipType(const ShipType::Id &shipId)
{
	Ship::SetShipType(shipId);
	InitCockpit();
}

// FORK: cs29 -- CustomCodeDoc/change-sets/cs29-escape-pod.md. The ship explodes, and the player flies on in the pod. It is the same
// body with another ship type, because all of the game holds on to the one player. Not during the physics: only from a script.
// FORK: cs98 -- CustomCodeDoc/change-sets/cs98-abandon-and-black-box.md. With leaveShip nothing explodes: the empty ship stays behind, and is returned.
Ship *Player::LaunchEscapePod(const ShipType::Id &podId, bool leaveShip)
{
	Ship *left = leaveShip && GetFlightState() != HYPERSPACE ? MakeEmptyTwin() : nullptr;
	const double topOfShip = GetAabb().max.y;
	if (!left) {
		SfxManager::AddExplosion(this);
		Sound::BodyMakeNoise(this, "Explosion_1", 1.0f);
	}

	AIClearInstructions();
	m_controller->SetFlightControlState(CONTROL_MANUAL);
	ClearThrusterState();
	SetNavTarget(0);
	SetCombatTarget(0);
	SetFollowTarget(0);

	// For all others the ship is gone: pilots and missiles lose their target, and a docking bay is free again
	for (Body *b : Pi::game->GetSpace()->GetBodies()) {
		if (b != this) b->NotifyRemoved(this);
	}

	// When it was lost in the moment of a jump, the pod arrives in its place
	if (GetFlightState() != HYPERSPACE) {
		Ship::AbortHyperjump();
		SetFlightState(FLYING);
	}
	SetShipType(podId);
	UpdateEquipStats();
	SetInvulnerable(true); // SetShipType resets it
	if (left) { // FORK: cs98 -- the pod starts above the ship, not inside it
		SetPosition(GetPosition() + GetOrient().VectorY() * (topOfShip + GetPhysRadius() + 5.0));
		Pi::game->GetSpace()->AddBody(left);
	}
	if (GetFlightState() == FLYING)
		SetVelocity(GetVelocity() + GetOrient().VectorY() * 15.0);

	// From outside. The usual distance is 200 m, too far away for the small pod: first as near as it gets, then seven times that
	ShipViewController *view = Pi::game->GetWorldView()->shipView.get();
	view->SetCamType(ShipViewController::CAM_EXTERNAL);
	MoveableCameraController *camera = static_cast<MoveableCameraController *>(view->GetCameraController());
	camera->ZoomEvent(-1.0f);
	camera->ZoomEvent(1.2f);
	return left;
}

// FORK: cs98 -- CustomCodeDoc/change-sets/cs98-abandon-and-black-box.md
// Tells the scripts what a blow did: who or what it was, how fast, where on the ship, and what the shields and the hull lost in percent.
// 'where' is in the coordinates of our frame. Our own position means that nobody knows where.
void Player::TellBlow(Body *by, const char *kind, double speed, const vector3d &where, float hullBefore, float shieldsBefore)
{
	const float hull = 100.0f * std::max(0.0f, hullBefore - GetStats().hull_mass_left) / std::max(1.0f, float(GetShipType()->hullMass));
	const float shields = GetStats().shield_mass > 0.0f ? 100.0f * std::max(0.0f, shieldsBefore - GetStats().shield_mass_left) / GetStats().shield_mass : 0.0f;
	const vector3d side = GetOrient().Transpose() * (where - GetPosition());
	// Nobody is the ship itself: an event loses an empty value in the middle, and the others move up
	LuaEvent::Queue("onPlayerBlow", this, by ? by : static_cast<Body *>(this), kind, speed, side, double(shields), double(hull));
}

bool Player::OnCollision(Body *o, Uint32 flags, double relVel)
{
	const float hull = GetStats().hull_mass_left, shields = GetStats().shield_mass_left;
	m_inContact = true;
	const bool bounced = Ship::OnCollision(o, flags, relVel);
	m_inContact = false;

	// Not a blow: a caught piece of cargo, standing on the ground, a landing pad. A missile tells of itself when it explodes
	if (!bounced || o->IsType(ObjectType::MISSILE) || (IsInvulnerable() && hull <= GetStats().hull_mass_left)) return bounced;
	if (o->IsType(ObjectType::SPACESTATION) && (flags & (SceneGraph::CollisionGeometry::DOCKING | SceneGraph::CollisionGeometry::ENTRANCE))) return bounced;

	const bool ground = o->IsType(ObjectType::TERRAINBODY);
	// The ground is where the planet is: its contact has no place on the ship
	TellBlow(o, ground ? "ground" : "bump", relVel, ground ? GetPosition() - GetPosition().Normalized() : m_contactPos, hull, shields);
	return bounced;
}

void Player::SaveToJson(Json &jsonObj, Space *space)
{
	Ship::SaveToJson(jsonObj, space);
}

void Player::InitCockpit()
{
	delete m_cockpit.release();
	if (!Pi::config->Int("EnableCockpit"))
		return;

	// XXX select a cockpit model. this is all quite skanky because we want a
	// fallback if the name is not found, which means having to actually try to
	// load the model. but ModelBody (on which ShipCockpit is currently based)
	// requires a model name, not a model object. it won't hurt much because it
	// all stays in the model cache anyway, its just awkward. the fix is to fix
	// ShipCockpit so its not a ModelBody and thus does its model work
	// directly, but we're not there yet
	std::string cockpitModelName;
	if (!GetShipType()->cockpitName.empty()) {
		if (Pi::FindModel(GetShipType()->cockpitName, false))
			cockpitModelName = GetShipType()->cockpitName;
	}
	if (cockpitModelName.empty()) {
		if (Pi::FindModel("default_cockpit", false))
			cockpitModelName = "default_cockpit";
	}
	if (!cockpitModelName.empty())
		m_cockpit.reset(new ShipCockpit(cockpitModelName, this));

	OnCockpitActivated();
}

bool Player::DoDamage(float kgDamage)
{
	const float hullBefore = GetStats().hull_mass_left, shieldsBefore = GetStats().shield_mass_left; // FORK: cs98
	bool r = Ship::DoDamage(kgDamage);
	if (!IsInvulnerable() || hullBefore > GetStats().hull_mass_left) // FORK: cs98 -- the last blow makes the player invulnerable
		TellBlow(nullptr, GetHullTemperature() > 1.0 ? "heat" : "pressure", 0.0, GetPosition(), hullBefore, shieldsBefore);

	// Don't fire audio on EVERY iteration (aka every 16ms, or 60fps), only when exceeds a value randomly
	const float dam = kgDamage * 0.01f;
	if (Pi::rng.Double() < dam && m_lastDamageSound > k_damageSoundInterval) {
		if (!IsDead() && (GetPercentHull() < 25.0f)) {
			Sound::BodyMakeNoise(this, "warning", .5f);
		}
		if (dam < (0.01 * float(GetShipType()->hullMass)))
			Sound::BodyMakeNoise(this, "Hull_hit_Small", 1.0f);
		else
			Sound::BodyMakeNoise(this, "Hull_Hit_Medium", 1.0f);

		m_lastDamageSound = 0.f;
	}
	return r;
}

//XXX perhaps remove this, the sound is very annoying
bool Player::OnDamage(Body *attacker, float kgDamage, const CollisionContact &contactData)
{
	const float hullBefore = GetStats().hull_mass_left, shieldsBefore = GetStats().shield_mass_left; // FORK: cs98
	bool r = Ship::OnDamage(attacker, kgDamage, contactData);
	if (!m_inContact && (!IsInvulnerable() || hullBefore > GetStats().hull_mass_left)) // FORK: cs98. Only a shot has a body that it hit
		TellBlow(attacker, contactData.userData1 ? "shot" : "missile", 0.0, contactData.pos, hullBefore, shieldsBefore);
	if (!IsDead() && (GetPercentHull() < 25.0f)) {
		Sound::BodyMakeNoise(this, "warning", .5f);
	}
	return r;
}

void Player::OnDocked(SpaceStation *s, int port)
{
	Ship::OnDocked(s, port);

	LuaEvent::Queue("onPlayerDocked", this, s, port);
}

void Player::OnUndocked(SpaceStation *s, int port)
{
	Ship::OnUndocked(s, port);

	LuaEvent::Queue("onPlayerUndocked", this, s, port);
}

//XXX all ships should make this sound
bool Player::SetWheelState(bool down)
{
	bool did = Ship::SetWheelState(down);
	if (did) {
		s_soundUndercarriage.Play(down ? "UC_out" : "UC_in", 1.0f, 1.0f, 0);
		GetPlayerController()->SetCruiseDirection(down ? PlayerShipController::CRUISE_UP : PlayerShipController::CRUISE_FWD);
	}
	return did;
}

//XXX all ships should make this sound
Missile *Player::SpawnMissile(const MissileDef &def, Body *target)
{
	Missile *m = Ship::SpawnMissile(def, target);
	if (m)
		Sound::PlaySfx("Missile_launch", 1.0f, 1.0f, 0);
	return m;
}

//XXX do in lua, or use the alert concept for all ships
void Player::SetAlertState(Ship::AlertState as)
{
	Ship::AlertState prev = GetAlertState();

	switch (as) {
	case ALERT_NONE:
		if (prev != ALERT_NONE)
			Pi::game->log->Add(Lang::ALERT_CANCELLED);
		break;

	case ALERT_SHIP_NEARBY:
		if (prev == ALERT_NONE)
			Pi::game->log->Add(Lang::SHIP_DETECTED_NEARBY);
		else
			Pi::game->log->Add(Lang::DOWNGRADING_ALERT_STATUS);
		Sound::PlaySfx("OK");
		break;

	case ALERT_SHIP_FIRING:
		Pi::game->log->Add(Lang::LASER_FIRE_DETECTED);
		Sound::PlaySfx("warning", 0.2f, 0.2f, 0);
		break;

	case ALERT_MISSILE_DETECTED:
		Pi::game->log->Add(Lang::MISSILE_DETECTED);
		Sound::PlaySfx("warning", 0.2f, 0.2f, 0);
		break;
	}

	Ship::SetAlertState(as);
}

void Player::NotifyRemoved(const Body *const removedBody)
{
	if (GetNavTarget() == removedBody)
		SetNavTarget(0);

	if (GetCombatTarget() == removedBody) {
		SetCombatTarget(0);

		if (!GetNavTarget() && removedBody->IsType(ObjectType::SHIP))
			SetNavTarget(static_cast<const Ship *>(removedBody)->GetHyperspaceCloud());
	}

	if (GetFollowTarget() == removedBody) {
		SetFollowTarget(0);
		// turn on manual mode, otherwise the ship will start to drop speed to 0
		// relative to the frame
		if (m_controller->GetFlightControlState() == CONTROL_FIXSPEED) {
			m_controller->SetFlightControlState(CONTROL_MANUAL);
		}
	}

	Ship::NotifyRemoved(removedBody);
}

void Player::OnBeforeEnterHyperspace()
{
	Ship::OnBeforeEnterHyperspace();

	LuaEvent::Queue("onLeaveSystem", this);
}

//XXX ui stuff
void Player::OnEnterHyperspace()
{
	s_soundHyperdrive.Play(m_hyperspace.sounds.jump_sound.c_str());
	SetNavTarget(0);
	SetCombatTarget(0);
	SetFollowTarget(0);

	m_controller->SetFlightControlState(CONTROL_MANUAL); //could set CONTROL_HYPERDRIVE
	ClearThrusterState();
	Pi::game->WantHyperspace();
}

void Player::OnEnterSystem()
{
	m_controller->SetFlightControlState(CONTROL_MANUAL);
}

//temporary targeting stuff
PlayerShipController *Player::GetPlayerController() const
{
	return static_cast<PlayerShipController *>(GetController());
}

Body *Player::GetCombatTarget() const
{
	return static_cast<PlayerShipController *>(m_controller)->GetCombatTarget();
}

Body *Player::GetNavTarget() const
{
	return static_cast<PlayerShipController *>(m_controller)->GetNavTarget();
}

// FORK: cs79 -- CustomCodeDoc/change-sets/cs79-slow-moves.md. In a slow move, and when it holds still after one
bool Player::MovesAlongWith(const Body *station) const
{
	if (Ship::MovesAlongWith(station)) return true;
	const auto *con = static_cast<const PlayerShipController *>(m_controller);
	return !AIIsActive() && station->IsType(ObjectType::SPACESTATION) && con->GetFlightControlState() == CONTROL_FIXSPEED &&
		con->GetFollowTarget() == station && con->GetFollowMode() == PlayerShipController::FOLLOW_ORI;
}

Body *Player::GetFollowTarget() const
{
	return static_cast<PlayerShipController *>(m_controller)->GetFollowTarget();
}

void Player::SetCombatTarget(Body *const target, bool setFollowTo)
{
	static_cast<PlayerShipController *>(m_controller)->SetCombatTarget(target, setFollowTo);
}

void Player::SetNavTarget(Body *const target)
{
	static_cast<PlayerShipController *>(m_controller)->SetNavTarget(target);
}

void Player::SetFollowTarget(Body *const target)
{
	static_cast<PlayerShipController *>(m_controller)->SetFollowTarget(target);
}

void Player::ChangeCruiseSpeed(double delta)
{
	static_cast<PlayerShipController *>(m_controller)->ChangeCruiseSpeed(delta);
}

//temporary targeting stuff ends

Ship::HyperjumpStatus Player::InitiateHyperjumpTo(const SystemPath &dest, int warmup_time, double duration, const HyperdriveSoundsTable &sounds, LuaRef checks)
{
	HyperjumpStatus status = Ship::InitiateHyperjumpTo(dest, warmup_time, duration, sounds, checks);

	if (status == HYPERJUMP_OK)
		s_soundHyperdrive.Play(m_hyperspace.sounds.warmup_sound.c_str());

	return status;
}

void Player::AbortHyperjump()
{
	s_soundHyperdrive.Play(m_hyperspace.sounds.abort_sound.c_str());
	Ship::AbortHyperjump();
}

void Player::OnCockpitActivated()
{
	if (m_cockpit)
		m_cockpit->OnActivated(this);
}

void Player::StaticUpdate(const float timeStep)
{
	Ship::StaticUpdate(timeStep);

	// now insert the latest value
	vector3d current_atmosAccel = GetAtmosForce() * (1.0 / GetMass());
	m_atmosJerk = (current_atmosAccel - m_atmosAccel) * Pi::game->GetInvTimeAccelRate();
	bool playCreak = false;

	// play creaking sfx if the acceleration along the Y axis (up/down directions) is higher than 1g
	// and the rate of change of acceleration is more than 2.5 m s-3
	if ((abs(m_atmosAccel.Dot(Player::m_interpOrient.VectorY()))) > 10 && abs(m_atmosJerk.Dot(Player::m_interpOrient.VectorY())) > 2.5) {
		playCreak = true;
	}

	if (playCreak) {
		if (!m_creakSound.IsPlaying()) {
			float creakVol = fmax(0.f, fmin(float((m_atmosJerk.Length() - 50) * 0.05f), 0.3f));
			m_creakSound.Play("metal_creaking", creakVol, creakVol, Sound::OP_REPEAT);
			m_creakSound.VolumeAnimate(creakVol, creakVol, 0.3f, 0.3f);
		}
	} else if (m_creakSound.IsPlaying()) {
		m_creakSound.FadeOut(1.5f);
	}
	m_atmosAccel = current_atmosAccel;

	// XXX even when not on screen. hacky, but really cockpit shouldn't be here
	// anyway so this will do for now
	if (m_cockpit)
		m_cockpit->Update(this, timeStep);
}

int Player::GetManeuverTime() const
{
	if (Pi::planner->GetOffsetVel().ExactlyEqual(vector3d::Zero)) {
		return 0;
	}
	return Pi::planner->GetStartTime();
}

vector3d Player::GetManeuverVelocity() const
{
	Frame *frame = Frame::GetFrame(GetFrame());
	if (frame->IsRotFrame())
		frame = Frame::GetFrame(frame->GetNonRotFrame());
	const SystemBody *systemBody = frame->GetSystemBody();

	if (Pi::planner->GetOffsetVel().ExactlyEqual(vector3d::Zero)) {
		return vector3d::Zero;
	} else if (systemBody) {
		Orbit playerOrbit = ComputeOrbit();
		if (!is_zero_exact(playerOrbit.GetSemiMajorAxis())) {
			double mass = systemBody->GetMass();
			// XXX The best solution would be to store the mass(es) on Orbit
			const vector3d velocity = (Pi::planner->GetVel() - playerOrbit.OrbitalVelocityAtTime(mass, playerOrbit.OrbitalTimeAtPos(Pi::planner->GetPosition(), mass)));
			return velocity;
		}
	}
	return vector3d::Zero;
}

void Player::DoFixspeedTakeoff(SpaceStation *from)
{
	auto con = GetPlayerController();
	con->SetCruiseDirection(PlayerShipController::CRUISE_UP);
	SetFlightState(Ship::FLYING);
	GetPlayerController()->SetFlightControlState(CONTROL_FIXSPEED);
	double curSpeed = con->GetCruiseSpeed();
	double wantSpeed = 2; // m/s
	con->ChangeCruiseSpeed(wantSpeed - curSpeed);

	// special preparations for launch in a rotating orbital
	if (from && !from->IsGroundStation()) {
		SetFollowTarget(from);
		con->SetFollowMode(PlayerShipController::FOLLOW_ORI);
		auto pPos = GetPosition();
		SetAngVelocity(from->GetAngVelocity());

		// some actions to avoid collision with the pad at start with a margin
		SetPosition(GetPosition() + GetOrient().VectorY() * 0.01);
		auto tangent = from->GetAngVelocity().Cross(pPos);
		auto radial = GetOrient().VectorY() * 0.05;
		SetVelocity(tangent + radial);
	}
}
