// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#ifndef _PLAYER_H
#define _PLAYER_H

#include "Ship.h"
#include "ShipCockpit.h"

class PlayerShipController;

namespace Graphics {
	class Renderer;
}

class Player : public Ship {
public:
	OBJDEF(Player, Ship, PLAYER);
	Player() = delete;
	Player(const Json &jsonObj, Space *space);
	Player(const ShipType::Id &shipId);

	void OnDocked(SpaceStation *, int) override;
	void OnUndocked(SpaceStation *, int) override;

	virtual bool DoDamage(float kgDamage) override final; // overloaded to add "crush" audio
	virtual bool OnDamage(Body *attacker, float kgDamage, const CollisionContact &contactData) override;
	virtual bool SetWheelState(bool down) override; // returns success of state change, NOT state itself
	virtual Missile *SpawnMissile(const MissileDef &, Body *) override;
	virtual void SetAlertState(Ship::AlertState as) override;
	virtual void NotifyRemoved(const Body *const removedBody) override;
	virtual bool ManualDocking() const override { return !AIIsActive() || AIIsSlowMove(); } // FORK: cs79 -- CustomCodeDoc/change-sets/cs79-slow-moves.md. Or the entrance of a station is a wall

	virtual bool MovesAlongWith(const Body *station) const override; // FORK: cs79

	void DoFixspeedTakeoff(SpaceStation *from = nullptr);

	virtual void SetShipType(const ShipType::Id &shipId) override;
	Ship *LaunchEscapePod(const ShipType::Id &podId, bool leaveShip); // FORK: cs29 -- CustomCodeDoc/change-sets/cs29-escape-pod.md, cs98 leaveShip

	// FORK: cs98 -- CustomCodeDoc/change-sets/cs98-abandon-and-black-box.md. For the black box: what each blow does
	virtual bool OnCollision(Body *o, Uint32 flags, double relVel) override;
	void NoteContact(const vector3d &pos) { m_contactPos = pos; } // where the contact is that OnCollision hears of next

	PlayerShipController *GetPlayerController() const;
	//XXX temporary things to avoid causing too many changes right now
	Body *GetCombatTarget() const;
	Body *GetNavTarget() const;
	Body *GetFollowTarget() const;
	void SetCombatTarget(Body *const target, bool setFollowTo = false);
	void SetNavTarget(Body *const target);
	void SetFollowTarget(Body *const target);
	void ChangeCruiseSpeed(double delta);

	virtual Ship::HyperjumpStatus InitiateHyperjumpTo(const SystemPath &dest, int warmup_time, double duration, const HyperdriveSoundsTable &sounds, LuaRef checks) override;
	virtual void AbortHyperjump() override;

	// XXX cockpit is here for now because it has a physics component
	void InitCockpit();
	ShipCockpit *GetCockpit() const { return m_cockpit.get(); }
	void OnCockpitActivated();

	virtual void StaticUpdate(const float timeStep) override;
	virtual vector3d GetManeuverVelocity() const;
	virtual int GetManeuverTime() const;

protected:
	virtual void SaveToJson(Json &jsonObj, Space *space) override;

	virtual void OnEnterSystem() override;
	virtual void OnBeforeEnterHyperspace() override;
	virtual void OnEnterHyperspace() override;

private:
	// FORK: cs98
	void TellBlow(Body *by, const char *kind, double speed, const vector3d &where, float hullBefore, float shieldsBefore);
	vector3d m_contactPos = vector3d(0.0);
	bool m_inContact = false;

	std::unique_ptr<ShipCockpit> m_cockpit;
	Sound::Event m_creakSound;
	vector3d m_atmosAccel;
	vector3d m_atmosJerk;
};

#endif /* _PLAYER_H */
