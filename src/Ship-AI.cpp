// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#include "EnumStrings.h"
#include "Frame.h"
#include "Ship.h"
#include "ShipAICmd.h"
#include "ship/Propulsion.h"
#include "Space.h"
#include "SpaceStation.h"
#include "lua/LuaEvent.h"
#include "ship/GunManager.h"

#include "profiler/Profiler.h"

// returns true if command is complete
bool Ship::AITimeStep(float timeStep)
{
	PROFILE_SCOPED()
	// allow the launch thruster thing to happen
	if (m_launchLockTimeout > 0.0 && !AIIsSlowMove()) return false; // FORK: cs79 -- a slow move needs the thrusters at once, or the ship sinks into the pad

	m_decelerating = false;
	if (!m_curAICmd) {
		if (this->IsType(ObjectType::PLAYER)) return true;

		// just in case the AI left it on
		ClearThrusterState();
		m_gunManager->SetAllGroupsFiring(false);
		return true;
	}

	m_propulsion->BeginAISequentialThrusters();
	// FORK: cs53 -- the one place for all orders (B-368)
	const bool aiComplete = !(m_curAICmd->LeavesStationFirst() && FlyOutOfStation(this)) && m_curAICmd->TimeStepUpdate();
	m_propulsion->EndAISequentialThrusters();
	if (aiComplete) {
		Body *reached = IsType(ObjectType::PLAYER) ? m_curAICmd->GetDestination() : nullptr; // FORK: cs87
		AIClearInstructions();
		//		ClearThrusterState();		// otherwise it does one timestep at 10k and gravity is fatal
		const AIError error = AIMessage();
		if (reached && error == AIERROR_NONE) LuaEvent::Queue("onAutopilotStep", this, "reached", reached); // FORK: cs87 -- CustomCodeDoc/change-sets/cs87-autopilot-says.md
		LuaEvent::Queue("onAICompleted", this, EnumStrings::GetString("ShipAIError", error));
		return true;
	} else
		return false;
}

void Ship::AIClearInstructions()
{
	if (!m_curAICmd) return;

	delete m_curAICmd; // rely on destructor to kill children
	m_curAICmd = 0;
	m_decelerating = false; // don't adjust unless AI is running
}

void Ship::AIGetStatusText(char *str)
{
	if (!m_curAICmd)
		strcpy(str, "AI inactive");
	else
		m_curAICmd->GetStatusText(str);
}

void Ship::AIKamikaze(Body *target)
{
	AIClearInstructions();
	m_curAICmd = new AICmdKamikaze(this, target);
}

void Ship::AIKill(Ship *target)
{
	AIClearInstructions();
	SetFuelReserve((GetFuel() < 0.5) ? GetFuel() / 2 : 0.25);

	m_curAICmd = new AICmdKill(this, target);
}


// FORK: cs32 -- CustomCodeDoc/change-sets/cs32-ai-mining.md
void Ship::AIShootGround(Planet *target)
{
	AIClearInstructions();
	m_curAICmd = new AICmdShootGround(this, target);
}

// FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md
void Ship::AICatch(Body *target, bool shoot)
{
	AIClearInstructions();
	m_curAICmd = new AICmdCatch(this, target, shoot);
}

// FORK: cs79 -- CustomCodeDoc/change-sets/cs79-slow-moves.md
void Ship::AIMove(int kind, const SlowMove::Place &place, const vector3d &goal, double amount, bool careless)
{
	AIClearInstructions();
	SetFuelReserve(0.0); // a stuck ship may use its last fuel
	m_curAICmd = new AICmdMove(this, AICmdMove::Kind(kind), place, goal, amount, careless);
	// Until its first step, or scripts read what is left of the move before
	const double left = kind == AICmdMove::GO ? (goal - place.PointOf(this)).Length() : kind == AICmdMove::TURN ? RAD2DEG(amount) : 0.0;
	Properties().Set("move_left", left);
	Properties().Set("move_blocked_by", std::string());
}

bool Ship::AIIsSlowMove() const { return m_curAICmd && m_curAICmd->GetType() == AICommand::CMD_MOVE; }

bool Ship::MovesAlongWith(const Body *station) const { return AIIsSlowMove() && station->IsType(ObjectType::SPACESTATION); }

bool Ship::AIIsPushing() const { return AIIsSlowMove() && static_cast<const AICmdMove *>(m_curAICmd)->IsGoing(); }

bool Ship::IsAIAttacking(const Ship *target) const
{
	return m_curAICmd &&
		((m_curAICmd->GetType() == AICommand::CMD_KILL && (static_cast<AICmdKill *>(m_curAICmd)->GetTarget() == target)) ||
			(m_curAICmd->GetType() == AICommand::CMD_KAMIKAZE && (static_cast<AICmdKamikaze *>(m_curAICmd)->GetTarget() == target)));
}

/*
void Ship::AIJourney(SystemBodyPath &dest)
{
	AIClearInstructions();
//	m_curAICmd = new AICmdJourney(this, dest);
}
*/

void Ship::AIFlyTo(Body *target)
{
	AIClearInstructions();
	SetFuelReserve((GetFuel() < 0.5) ? GetFuel() / 2 : 0.25);

	if (target->IsType(ObjectType::SHIP)) {
		Ship *targetShip = static_cast<Ship *>(target);
		if (targetShip->IsOnSurface())
			m_curAICmd = new AICmdFlyTo(this, target);
		else {
			vector3d posoff(-1000.0, 0.0, 1000.0);
			m_curAICmd = new AICmdFormation(this, targetShip, posoff);
		}
	} else
		m_curAICmd = new AICmdFlyTo(this, target);
}

void Ship::AIDock(SpaceStation *target)
{
	AIClearInstructions();
	SetFuelReserve((GetFuel() < 0.5) ? GetFuel() / 2 : 0.25);

	m_curAICmd = new AICmdDock(this, target);
}

void Ship::AIOrbit(Body *target, double alt)
{
	AIClearInstructions();
	SetFuelReserve((GetFuel() < 0.5) ? GetFuel() / 2 : 0.25);

	m_curAICmd = new AICmdFlyAround(this, target, alt);
}

void Ship::AIHoldPosition()
{
	AIClearInstructions();
	m_curAICmd = new AICmdHoldPosition(this);
}
