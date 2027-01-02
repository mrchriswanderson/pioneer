// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#ifndef _SHIPAICMD_H
#define _SHIPAICMD_H

#include "GameSaveError.h"
#include "JsonFwd.h"

#include "DynamicBody.h"
#include "FrameId.h"
#include "ship/Propulsion.h"

class GunManager;
class Planet; // FORK: cs32
class Ship;
class Space;
class SpaceStation;

// FORK: cs53 -- a ship that has just come out of its bay flies straight on until it is out of the station, whatever its order is.
// Returns true while it does that
bool FlyOutOfStation(Ship *ship);

class AICommand {
public:
	// This enum is solely to make the serialization work
	enum CmdName { // <enum scope='AICommand::CmdName' name=ShipAICmdName public>
		CMD_NONE,
		CMD_DOCK,
		CMD_FLYTO,
		CMD_FLYAROUND,
		CMD_KILL,
		CMD_KAMIKAZE,
		CMD_HOLDPOSITION,
		CMD_FORMATION,
		CMD_SHOOTGROUND, // FORK: cs32
		CMD_CATCH, // FORK: cs52
		CMD_MOVE // FORK: cs79
	};

	AICommand(DynamicBody *dBody, CmdName name) :
		m_dBody(dBody),
		m_cmdName(name)
	{
		m_dBody->AIMessage(DynamicBody::AIERROR_NONE);
	}
	virtual ~AICommand() {}

	virtual bool TimeStepUpdate() = 0;
	bool ProcessChild(); // returns false if child is active
	virtual const Body *GetGoal() const { return nullptr; } // FORK: cs53, the body that the ship flies to
	virtual bool LeavesStationFirst() const { return true; } // FORK: cs53, see FlyOutOfStation
	virtual void GetStatusText(char *str)
	{
		if (m_child)
			m_child->GetStatusText(str);
		else
			strcpy(str, "AI state unknown");
	}

	// Serialisation functions
	static AICommand *LoadFromJson(const Json &jsonObj);
	AICommand(const Json &jsonObj, CmdName name);
	virtual void SaveToJson(Json &jsonObj);
	virtual void PostLoadFixup(Space *space);

	// Signal functions
	virtual void OnDeleted(const Body *body)
	{
		if (m_child) m_child->OnDeleted(body);
	}

	CmdName GetType() const { return m_cmdName; }
	// FORK: cs57 -- CustomCodeDoc/change-sets/cs57-destination.md
	// Where it flies to, for the screen. nullptr when it goes to no place, such as in a fight
	virtual Body *GetDestination() const { return nullptr; }
	// FORK: cs97 -- CustomCodeDoc/change-sets/cs97-calm-map.md
	// Seconds until it is there, or below 0 when nobody can say that well: on the way around a planet, at the docking, in a fight
	virtual double GetSecondsLeft() const { return -1.0; }

protected:
	DynamicBody *m_dBody;
	Propulsion *m_prop;

	std::unique_ptr<AICommand> m_child;
	bool m_is_flyto = false;
	CmdName m_cmdName;

	int m_dBodyIndex; // deserialisation
};

class AICmdDock : public AICommand {
public:
	virtual bool TimeStepUpdate();
	AICmdDock(DynamicBody *dBody, SpaceStation *target);
	Body *GetDestination() const override; // FORK: cs57
	double GetSecondsLeft() const override { return m_child && m_state == eDockGetDataStart ? m_child->GetSecondsLeft() : -1.0; } // FORK: cs97, until it is near the station

	virtual const Body *GetGoal() const; // FORK: cs53
	virtual void GetStatusText(char *str);
	virtual void SaveToJson(Json &jsonObj);
	AICmdDock(const Json &jsonObj);
	virtual void PostLoadFixup(Space *space);

	virtual void OnDeleted(const Body *body);

private:
	enum EDockingStates {
		eDockGetDataStart = 0, // 0: get data for docking start pos
		eDockFlyToStart = 1,   // 1: Fly to docking start pos
		eDockGetDataEnd = 2,   // 2: get data for docking end pos
		eDockFlyToEnd = 3,	   // 3: Fly to docking end pos
		eDockingComplete = 4,
		eInvalidDockingStage = 5
	};

	SpaceStation *m_target;
	vector3d m_dockpos; // offset in target's frame
	vector3d m_dockdir;
	vector3d m_dockupdir;
	EDockingStates m_state; // see TimeStepUpdate()
	int m_targetIndex;		// used during deserialisation

	void IncrementState()
	{
		switch (m_state) {
		case eDockGetDataStart: m_state = eDockFlyToStart; break;
		case eDockFlyToStart: m_state = eDockGetDataEnd; break;
		case eDockGetDataEnd: m_state = eDockFlyToEnd; break;
		case eDockFlyToEnd: m_state = eDockingComplete; break;
		case eDockingComplete: m_state = eInvalidDockingStage; break;
		case eInvalidDockingStage: break;
		}
	}
};

class AICmdFlyTo : public AICommand {
public:
	virtual bool TimeStepUpdate();
	AICmdFlyTo(DynamicBody *dBody, FrameId targframeId, const vector3d &posoff, double endvel, bool tangent);
	AICmdFlyTo(DynamicBody *dBody, Body *target);
	Body *GetDestination() const override; // FORK: cs57
	double GetSecondsLeft() const override { return m_child ? -1.0 : m_secondsLeft; } // FORK: cs97

	virtual const Body *GetGoal() const { return m_target; } // FORK: cs53
	void KeepReserve(double share) { m_brakeShare = 1.0 - share; } // FORK: cs53, this share of the braking is not planned with
	void WaitForTurns() { m_waitForTurns = true; } // FORK: cs53, at 1x the engines wait while the ship turns
	virtual void GetStatusText(char *str);
	virtual void SaveToJson(Json &jsonObj);
	AICmdFlyTo(const Json &jsonObj);
	virtual void PostLoadFixup(Space *space);

	virtual void OnDeleted(const Body *body);

private:
	Body *m_target;		   // target for vicinity. Either this or targframe is 0
	double m_dist;		   // vicinity distance
	FrameId m_targframeId; // target frame for waypoint
	vector3d m_posoff;	   // offset in target frame
	double m_endvel;	   // target speed in direction of motion at end of path, positive only
	bool m_tangent;		   // true if path is to a tangent of the target frame's body
	int m_state;

	int m_targetIndex; // used during deserialisation
	vector3d m_reldir; // target direction relative to ship at last frame change
	FrameId m_frameId; // last frame of ship
	bool m_suicideRecovery;
	bool m_waitForTurns = false; // FORK: cs53. Not saved, as below
	bool m_chasesAround = false; // FORK: cs53, flies around the planet after a goal in orbit, although the way is clear. Not saved: it is found again
	double m_secondsLeft = -1.0; // FORK: cs97. Not saved: each step sets it
	double m_brakeShare = 1.0; // FORK: cs53. Not saved: only the mining sets it, and it makes a new flight after loading
};

class AICmdFlyAround : public AICommand {
public:
	virtual bool TimeStepUpdate();
	AICmdFlyAround(DynamicBody *dBody, Body *obstructor, double relalt, int mode = 2);
	AICmdFlyAround(DynamicBody *dBody, Body *obstructor, double alt, double vel, int mode = 1);

	virtual const Body *GetGoal() const { return m_obstructor; } // FORK: cs53, the path to an orbit misses the body, but time must stay slow for it
	virtual void GetStatusText(char *str);
	virtual void SaveToJson(Json &jsonObj);
	AICmdFlyAround(const Json &jsonObj);
	virtual void PostLoadFixup(Space *space);
	virtual void OnDeleted(const Body *body)
	{
		AICommand::OnDeleted(body);
		// check against obstructor?
	}
	Body *GetDestination() const override { return m_obstructor; } // FORK: cs57
	double GetSecondsLeft() const override { return m_child && m_targmode > 0 ? m_child->GetSecondsLeft() : -1.0; } // FORK: cs97, until the orbit begins
	void SetTargPos(const vector3d &targpos)
	{
		m_targpos = targpos;
		m_targmode = 0;
	}

protected:
	void Setup(Body *obstructor, double alt, double vel, int mode);
	double MaxVel(double targdist, double targalt);

private:
	Body *m_obstructor;	   // body to fly around
	int m_obstructorIndex; // deserialisation
	double m_alt, m_vel;
	int m_targmode;		// 0 targpos termination, 1 infinite, 2+ orbital termination
	vector3d m_targpos; // target position in ship space
};

class AICmdKill : public AICommand {
public:
	virtual bool TimeStepUpdate();
	AICmdKill(DynamicBody *dBody, Ship *target);
	AICmdKill(const Json &jsonObj);

	~AICmdKill();

	// don't actually need to save all this crap
	virtual void SaveToJson(Json &jsonObj);
	void PostLoadFixup(Space *space);

	virtual void OnDeleted(const Body *body);

	const Ship* GetTarget() const { return m_target; }

private:
	struct GunStats {
		float range;
		float speed;
	};

	GunStats GetGunStats();

	// FORK: cs16 -- CustomCodeDoc/change-sets/cs16-ship-turning.md
	// Thrust in the ship's own frame that makes use of who turns faster. False: neither does by much, or this pilot knows no tactics
	bool UseTurning(const vector3d &targpos, const vector3d &targvel, vector3d &thrust) const;

	// FORK: cs25 -- CustomCodeDoc/change-sets/cs25-fight-dodging.md
	// What the pilot has decided. It is kept here, because the thrusters are cleared in every step at normal speed,
	// and scaled down to what the crew can stand. Not saved: after loading, the pilot decides anew.
	vector3d m_dodge = vector3d(0.0);
	double m_dodgeEnd = 0.0;
	double m_fightDist = 500.0;
	bool m_coast = false;

	GunManager *m_guns;
	Ship *m_target;
	double m_leadTime, m_evadeTime, m_closeTime;
	vector3d m_leadOffset, m_leadDrift, m_lastVel;
	int m_targetIndex; // used during deserialisation
};

class AICmdKamikaze : public AICommand {
public:
	virtual bool TimeStepUpdate();
	AICmdKamikaze(DynamicBody *dBody, Body *target);

	virtual void SaveToJson(Json &jsonObj);
	AICmdKamikaze(const Json &jsonObj);
	virtual void PostLoadFixup(Space *space);

	virtual void OnDeleted(const Body *body);

	const Body* GetTarget() const { return m_target; }
private:
	Body *m_target;
	int m_targetIndex; // used during deserialisation
};

class AICmdHoldPosition : public AICommand {
public:
	bool LeavesStationFirst() const override { return false; } // FORK: cs53, the order is to stay
	virtual bool TimeStepUpdate();
	AICmdHoldPosition(DynamicBody *dBody);
	AICmdHoldPosition(const Json &jsonObj);
};

class AICmdFormation : public AICommand {
public:
	virtual bool TimeStepUpdate();
	AICmdFormation(DynamicBody *dBody, DynamicBody *target, const vector3d &posoff);
	Body *GetDestination() const override { return m_target; } // FORK: cs57

	void GetStatusText(char *str);
	virtual void SaveToJson(Json &jsonObj);
	AICmdFormation(const Json &jsonObj);
	virtual void PostLoadFixup(Space *space);

	virtual void OnDeleted(const Body *body);

private:
	DynamicBody *m_target; // target frame for waypoint
	vector3d m_posoff;	   // offset in target frame

	int m_targetIndex; // used during deserialisation
};

// FORK: cs32 -- CustomCodeDoc/change-sets/cs32-ai-mining.md, in src/ShipAICmdMine.cpp
class AICmdShootGround : public AICommand {
public:
	virtual bool TimeStepUpdate();
	AICmdShootGround(DynamicBody *dBody, Planet *target);
	AICmdShootGround(const Json &jsonObj);
	~AICmdShootGround();

	virtual void SaveToJson(Json &jsonObj);
	virtual void PostLoadFixup(Space *space);
	virtual void OnDeleted(const Body *body);

private:
	void HoldFire();

	Planet *m_target = nullptr;
	double m_hitTime = 0.0; // when the shot reaches the ground, 0 before the shot
	bool m_firing = false;	// not saved: after loading, the ship aims again
	uint32_t m_group = 0;
	const Body *m_oldAim = nullptr;

	int m_targetIndex; // used during deserialisation
};

// FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md, in src/ShipAICmdMine.cpp
// Takes loose cargo gently with the scoop. With shoot: stays away from it and fires the mining cannon until it breaks
class AICmdCatch : public AICommand {
public:
	virtual bool TimeStepUpdate();
	AICmdCatch(DynamicBody *dBody, Body *target, bool shoot);
	AICmdCatch(const Json &jsonObj);
	~AICmdCatch();

	virtual void SaveToJson(Json &jsonObj);
	virtual void PostLoadFixup(Space *space);
	virtual void OnDeleted(const Body *body);

private:
	void HoldFire();

	Body *m_target = nullptr;
	bool m_shoot = false;
	bool m_firing = false; // not saved
	uint32_t m_group = 0;
	const Body *m_oldAim = nullptr;

	int m_targetIndex; // used during deserialisation
};

// FORK: cs79 -- CustomCodeDoc/change-sets/cs79-slow-moves.md, in src/ShipAICmdMove.cpp
namespace SlowMove {
	constexpr double MAX_SPEED = 20.0; // m/s

	// What the ship measures its slow moves from: the station around or beside it, or the ground
	struct Place {
		const Body *body = nullptr;
		bool turning = false;	// the ship turns along with the station
		bool hasPoints = false; // points are measured from a station. From the middle of a planet they would be of no use

		vector3d Origin() const;
		matrix3x3d Axes() const; // from the axes of the place to those of the ship's frame
		vector3d Spin() const;
		bool IsOrbital() const;
		vector3d PointOf(const Ship *ship) const;
		vector3d VelocityOf(const Ship *ship) const; // in the ship's frame
	};
	bool FindPlace(const Ship *ship, Place &place);
	bool CanHold(const Ship *ship, const Place &place);
	// Metres from the hull to the first thing in this direction (in the ship's frame), at most reach. what stays nullptr when nothing is there
	double FreeWay(const Ship *ship, const vector3d &dir, double reach, const Body *&what);
	// Points of the place, one after the other, to a point before an entrance of the station. The ship keeps its attitude on the way.
	// careless: there is no free way to this point, so the ship has to squeeze through a wall
	struct WayPoint {
		vector3d point;
		bool careless;
	};
	std::vector<WayPoint> FindWayOut(const Ship *ship, const Place &place);
} // namespace SlowMove

class AICmdMove : public AICommand {
public:
	enum Kind { STILL, GO, TURN };
	// GO: goal is a point of the place, and amount the speed. TURN: goal is an axis of the ship, and amount the angle
	AICmdMove(DynamicBody *dBody, Kind kind, const SlowMove::Place &place, const vector3d &goal, double amount, bool careless);
	AICmdMove(const Json &jsonObj);

	virtual bool TimeStepUpdate();
	virtual void SaveToJson(Json &jsonObj);
	virtual void PostLoadFixup(Space *space);
	virtual void OnDeleted(const Body *body);
	bool IsGoing() const { return m_kind == GO; }
	bool LeavesStationFirst() const override { return false; } // it moves beside and inside the station on purpose

private:
	bool HoldAttitude(const Ship *ship, double timeStep);
	void LookAroundTurn(const Ship *ship);

	Kind m_kind;
	vector3d m_goal;
	double m_amount; // a turn gets shorter when something is in the way
	double m_asked;
	bool m_careless;
	SlowMove::Place m_place;
	matrix3x3d m_attitude = matrix3x3d::Identity; // of the ship, in the axes of the place
	bool m_settled = false;						// the ship does not tumble any more
	double m_turned = 0.0;
	// Not saved: found again after loading
	double m_stalled = 0.0;
	double m_looked = 0.0;
	std::vector<vector3d> m_hull;
	bool m_clear = false; // the hull touched no wall of the station where the turn began
	int m_noWall = 0;	  // and these flags of the station's surface do not count as one
	std::string m_blockedBy;

	int m_placeIndex; // used during deserialisation
};

#endif /* _SHIPAICMD_H */
