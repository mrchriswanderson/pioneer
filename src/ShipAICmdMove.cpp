// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs79 -- CustomCodeDoc/change-sets/cs79-slow-moves.md
//
// Slow moves without the autopilot, to get a ship free and out of a station: stand still, go to a point, turn. All is measured from the
// station or the ground beside the ship, also when the station turns. Each move ends by itself, and stops before something in the way.
// The speed limit is here, so that no caller can go around it. What to do next is up to data/libs/SlowMoves.lua.

#include "Frame.h"
#include "Game.h"
#include "JsonUtils.h"
#include "Pi.h"
#include "Planet.h"
#include "Quaternion.h"
#include "Ship.h"
#include "ShipAICmd.h"
#include "Space.h"
#include "SpaceStation.h"
#include "collider/CollisionContact.h"
#include "collider/CollisionSpace.h"
#include "collider/Geom.h"
#include "collider/GeomTree.h"
#include "scenegraph/CollisionGeometry.h"
#include "ship/Propulsion.h"

#include <vector>

static constexpr double MAX_ACCEL = 2.0;			 // m/s/s
static constexpr double CARELESS_SPEED = 2.0;		 // m/s, when the ship does not look at what is in the way
static constexpr double GAP = 2.0;					 // metres that stay free before something in the way
static constexpr double THERE = 0.3;				 // metres: near enough to the point
static constexpr double STALLED_SECONDS = 8.0;		 // without coming nearer
static constexpr double PUSH_SECONDS = 1.0;		 // and after so many it pushes harder
static constexpr double TURN_RATE = DEG2RAD(10.0);	 // each second
static constexpr double TURN_LAG = DEG2RAD(5.0);	 // the ship may be so far behind the turn
static constexpr double TURN_AHEAD = DEG2RAD(25.0);	 // so far ahead the ship looks for what nose and tail could hit
static constexpr double TURN_PART = DEG2RAD(5.0);	 // in parts of this size
static constexpr double ANGLE_ERROR = DEG2RAD(0.5);	 // near enough
static constexpr double TUMBLING = DEG2RAD(2.0);	 // each second. Faster than this the ship stops its turning first
static constexpr double GROUND_STATION = 5000.0;	 // metres: a port that is nearer gives the points on the ground
static constexpr int GRID = 7;						 // so many rays in each of two directions look ahead from the hull

bool SlowMove::FindPlace(const Ship *ship, Place &place)
{
	const Frame *frame = Frame::GetFrame(ship->GetFrame());
	const Body *body = frame ? frame->GetBody() : nullptr;
	if (!body) return false;
	place = Place();

	if (body->IsType(ObjectType::SPACESTATION)) {
		// Inside and beside the station the ship turns along with it. Farther out that would be fast, and of no use
		const vector3d pos = ship->GetPosition() - body->GetPosition();
		const vector3d spin = body->GetAngVelocity();
		const double pull = spin.Cross(spin.Cross(pos)).Length();
		const double weakest = ship->GetComponent<Propulsion>()->GetAccelMin();
		place.body = body;
		place.hasPoints = true;
		place.turning = pos.Length() < 1.5 * body->GetPhysRadius() && pull < 0.3 * weakest;
		return true;
	}
	if (!frame->IsRotFrame()) return false;
	place.body = body;
	double nearest = GROUND_STATION;
	for (const Body *b : Pi::game->GetSpace()->GetBodies()) {
		if (!b->IsType(ObjectType::SPACESTATION) || b->GetFrame() != ship->GetFrame()) continue;
		const double dist = b->GetPositionRelTo(ship).Length();
		if (dist >= nearest) continue;
		nearest = dist;
		place.body = b;
		place.hasPoints = true;
	}
	return true;
}

vector3d SlowMove::Place::Origin() const { return body->GetPosition(); }

matrix3x3d SlowMove::Place::Axes() const { return hasPoints && (turning || !IsOrbital()) ? body->GetOrient() : matrix3x3d::Identity; }

vector3d SlowMove::Place::Spin() const { return turning ? body->GetAngVelocity() : vector3d(0.0); }

bool SlowMove::Place::IsOrbital() const
{
	return body->IsType(ObjectType::SPACESTATION) && !static_cast<const SpaceStation *>(body)->IsGroundStation();
}

vector3d SlowMove::Place::PointOf(const Ship *ship) const { return (ship->GetPosition() - Origin()) * Axes(); }

vector3d SlowMove::Place::VelocityOf(const Ship *ship) const { return ship->GetVelocity() - Spin().Cross(ship->GetPosition() - Origin()); }

// Are the thrusters strong enough to stay in place, in the attitude that the ship has now?
bool SlowMove::CanHold(const Ship *ship, const Place &place)
{
	const vector3d pos = ship->GetPosition() - place.Origin();
	const vector3d inward = place.Spin().Cross(place.Spin().Cross(pos)) * ship->GetMass();
	const vector3d need = (inward - ship->GetExternalForce()) * ship->GetOrient();
	const vector3d most = ship->GetComponent<Propulsion>()->GetThrust(need);
	for (int axis = 0; axis < 3; axis++)
		if (std::abs(need[axis]) > 0.8 * std::abs(most[axis])) return false;
	return true;
}

// The way from here to the ground along this direction, for a ship that reaches so far below its middle
static double WayToGround(const Ship *ship, const Planet *planet, const vector3d &dir, double reach, double below)
{
	static constexpr int STEPS = 16;
	double before = DBL_MAX;
	for (int i = 0; i <= STEPS; i++) {
		const double way = reach * i / STEPS;
		const vector3d p = ship->GetPosition() + dir * way;
		const double room = p.Length() - planet->GetTerrainHeight(p.NormalizedSafe()) - below;
		if (i > 0 && room <= 0.0 && room < before) return reach * (i - 1) / STEPS + (before > 0.0 ? reach / STEPS * before / (before - room) : 0.0);
		before = room;
	}
	return reach;
}

// Points on the hull, seen from ahead along a direction, all in the ship's own axes
// thick: the metres of ship behind each point, up to half a metre
static std::vector<vector3d> HullPoints(const Ship *ship, const vector3d &d, std::vector<double> *thick = nullptr)
{
	const vector3d side = d.Cross(std::abs(d.y) < 0.9 ? vector3d(0.0, 1.0, 0.0) : vector3d(1.0, 0.0, 0.0)).Normalized();
	const vector3d other = side.Cross(d);
	const Aabb &box = ship->GetAabb();
	double front = -DBL_MAX, back = DBL_MAX, sideMin = DBL_MAX, sideMax = -DBL_MAX, otherMin = DBL_MAX, otherMax = -DBL_MAX;
	for (int i = 0; i < 8; i++) {
		const vector3d corner(i & 1 ? box.max.x : box.min.x, i & 2 ? box.max.y : box.min.y, i & 4 ? box.max.z : box.min.z);
		front = std::max(front, corner.Dot(d));
		back = std::min(back, corner.Dot(d));
		sideMin = std::min(sideMin, corner.Dot(side));
		sideMax = std::max(sideMax, corner.Dot(side));
		otherMin = std::min(otherMin, corner.Dot(other));
		otherMax = std::max(otherMax, corner.Dot(other));
	}
	std::vector<vector3d> points;
	points.reserve(GRID * GRID);
	for (int i = 0; i < GRID; i++) {
		for (int k = 0; k < GRID; k++) {
			// The outer rays are just inside the edge, or they would miss it
			const vector3d across = side * (sideMin + (sideMax - sideMin) * (0.02 + 0.96 * i / (GRID - 1))) + other * (otherMin + (otherMax - otherMin) * (0.02 + 0.96 * k / (GRID - 1)));
			isect_t own;
			own.triIdx = -1;
			own.dist = float(front - back + 2.0);
			ship->GetGeom()->GetGeomTree()->TraceRay(vector3f(across + d * (front + 1.0)), vector3f(-d), &own);
			if (own.triIdx == -1) continue;
			points.push_back(across + d * (front + 1.0 - own.dist));
			if (!thick) continue;
			own.triIdx = -1;
			own.dist = 0.5f;
			ship->GetGeom()->GetGeomTree()->TraceRay(vector3f(points.back() - d * 0.02), vector3f(-d), &own);
			thick->push_back(own.triIdx == -1 ? 0.5 : 0.8 * own.dist);
		}
	}
	return points;
}

// The first thing on a straight line that is not the ship, the ground or the open entrance of a station. Returns the metres to it, or the length
static double Trace(const Ship *ship, CollisionSpace *space, vector3d start, const vector3d &dir, double length, const Body *&what)
{
	double way = 0.0;
	for (int tries = 0; tries < 8 && way < length; tries++) {
		CollisionContact hit;
		space->TraceRay(start, dir, length - way, &hit, ship->GetGeom());
		const Body *body = static_cast<const Body *>(hit.userData1);
		if (!body) break;
		way += hit.distance;
		const bool door = (hit.geomFlag & SceneGraph::CollisionGeometry::ENTRANCE) && body->IsType(ObjectType::SPACESTATION);
		if (!door && !body->IsType(ObjectType::PLANET)) {
			what = body;
			return way;
		}
		way += 0.05; // the entrance of a station is only a surface for the docking
		start += dir * (hit.distance + 0.05);
	}
	return length;
}

double SlowMove::FreeWay(const Ship *ship, const vector3d &dir, double reach, const Body *&what)
{
	what = nullptr;
	const Frame *frame = Frame::GetFrame(ship->GetFrame());
	CollisionSpace *space = frame->GetCollisionSpace();
	if (!space || !ship->GetGeom()) return reach;
	const matrix3x3d orient = ship->GetOrient();
	const vector3d d = (dir * orient).Normalized();

	double free = reach;
	std::vector<double> thick;
	const std::vector<vector3d> points = HullPoints(ship, d, &thick);
	for (size_t i = 0; i < points.size(); i++) {
		// From a little inside the hull, or the ship does not see a wall that it touches. But not from behind a thin wing: there may be the pad
		const Body *found = nullptr;
		const double way = Trace(ship, space, ship->GetPosition() + orient * (points[i] - d * thick[i]), dir, free + thick[i], found) - thick[i];
		if (!found || way >= free) continue;
		free = std::max(0.0, way);
		what = found;
	}

	if (frame->IsRotFrame() && frame->GetBody()->IsType(ObjectType::PLANET)) {
		const vector3d down = -(ship->GetPosition().NormalizedSafe() * orient);
		const Aabb &box = ship->GetAabb();
		double below = 0.0;
		for (int i = 0; i < 8; i++)
			below = std::max(below, vector3d(i & 1 ? box.max.x : box.min.x, i & 2 ? box.max.y : box.min.y, i & 4 ? box.max.z : box.min.z).Dot(down));
		const double ground = WayToGround(ship, static_cast<const Planet *>(frame->GetBody()), dir, free, below);
		if (ground < free) {
			free = ground;
			what = frame->GetBody();
		}
	}
	return free;
}

// ---------------------------------------------------------------------------------------------------------------------

AICmdMove::AICmdMove(DynamicBody *dBody, Kind kind, const SlowMove::Place &place, const vector3d &goal, double amount, bool careless) :
	AICommand(dBody, CMD_MOVE),
	m_kind(kind),
	m_goal(kind == TURN ? goal.NormalizedSafe() : goal),
	m_amount(kind == GO ? Clamp(amount, 0.1, careless ? CARELESS_SPEED : SlowMove::MAX_SPEED) : Clamp(amount, 0.0, M_PI)),
	m_asked(m_amount),
	m_careless(careless),
	m_place(place)
{
	m_prop = dBody->GetComponent<Propulsion>();
	assert(m_prop != nullptr);
	dBody->Properties().Set("move_blocked_by", "");
}

AICmdMove::AICmdMove(const Json &jsonObj) :
	AICommand(jsonObj, CMD_MOVE)
{
	try {
		m_kind = Kind(jsonObj["kind"].get<int>());
		m_goal = jsonObj["goal"];
		m_amount = jsonObj["amount"];
		m_asked = jsonObj["asked"];
		m_careless = jsonObj["careless"];
		m_placeIndex = jsonObj["index_for_place"];
		m_place.turning = jsonObj["place_turns"];
		m_place.hasPoints = jsonObj["place_has_points"];
		m_attitude = jsonObj["attitude"];
		m_settled = jsonObj["settled"];
		m_turned = jsonObj["turned"];
	} catch (Json::type_error &) {
		throw SavedGameCorruptException();
	}
}

void AICmdMove::SaveToJson(Json &jsonObj)
{
	Json aiCommandObj({});
	AICommand::SaveToJson(aiCommandObj);
	aiCommandObj["kind"] = int(m_kind);
	aiCommandObj["goal"] = m_goal;
	aiCommandObj["amount"] = m_amount;
	aiCommandObj["asked"] = m_asked;
	aiCommandObj["careless"] = m_careless;
	aiCommandObj["index_for_place"] = Pi::game->GetSpace()->GetIndexForBody(m_place.body);
	aiCommandObj["place_turns"] = m_place.turning;
	aiCommandObj["place_has_points"] = m_place.hasPoints;
	aiCommandObj["attitude"] = m_attitude;
	aiCommandObj["settled"] = m_settled;
	aiCommandObj["turned"] = m_turned;
	jsonObj["ai_command"] = aiCommandObj;
}

void AICmdMove::PostLoadFixup(Space *space)
{
	AICommand::PostLoadFixup(space);
	m_place.body = space->GetBodyByIndex(m_placeIndex);
	m_prop = m_dBody->GetComponent<Propulsion>();
	assert(m_prop != nullptr);
}

void AICmdMove::OnDeleted(const Body *body)
{
	if (m_place.body == body) m_place.body = nullptr;
	AICommand::OnDeleted(body);
}

// Nose and tail swing out in a turn. Looks at the next part of it, and shortens the turn when something is there. An asteroid's ground is not seen
void AICmdMove::LookAroundTurn(const Ship *ship)
{
	CollisionSpace *space = Frame::GetFrame(ship->GetFrame())->GetCollisionSpace();
	if (m_careless || !space || !ship->GetGeom()) {
		m_looked = m_amount;
		return;
	}
	if (m_hull.empty()) {
		for (int side = 0; side < 6; side++) {
			vector3d d(0.0);
			d[side / 2] = side % 2 ? 1.0 : -1.0;
			for (const vector3d &point : HullPoints(ship, d)) m_hull.push_back(point);
		}
	}
	while (m_looked < m_amount && m_looked < m_turned + TURN_AHEAD) {
		const double next = std::min(m_amount, m_looked + TURN_PART);
		const matrix3x3d axes = m_place.Axes() * m_attitude;
		const matrix3x3d from = axes * matrix3x3d::Rotate(m_looked, m_goal), to = axes * matrix3x3d::Rotate(next, m_goal);
		for (const vector3d &point : m_hull) {
			const vector3d start = ship->GetPosition() + from * point, way = ship->GetPosition() + to * point - start;
			const double length = way.Length();
			const Body *what = nullptr;
			if (length < 0.01) continue;
			Trace(ship, space, start, way / length, length, what);
			if (!what) continue;
			m_amount = std::max(m_turned, m_looked - TURN_PART); // keep some distance
			m_looked = std::max(m_looked, m_amount);
			m_blockedBy = what->GetLabel();
			return;
		}
		m_looked = next;
	}
}

// Turns the ship to m_attitude, and along with the place. Returns true when it is there and calm
bool AICmdMove::HoldAttitude(const Ship *ship, double timeStep)
{
	const matrix3x3d axes = m_place.Axes();
	const vector3d turning = ship->GetAngVelocity() - m_place.Spin();
	if (!m_settled) {
		m_attitude = axes.Transpose() * ship->GetOrient();
		m_settled = turning.Length() < TUMBLING;
	}
	const vector3d turns = m_prop->GetTurnAccel();
	const double accel = 0.4 * std::min({ turns.x, turns.y, turns.z });

	vector3d along(0.0);
	matrix3x3d want = axes * m_attitude;
	if (m_kind == TURN) {
		want = want * matrix3x3d::Rotate(m_turned, m_goal);
		along = want * m_goal;
	}
	double angle;
	vector3d axis;
	Quaterniond off = Quaterniond::FromMatrix3x3(want * ship->GetOrient().Transpose());
	off.GetAxisAngle(angle, axis);
	if (angle > M_PI) angle -= 2.0 * M_PI;
	const double size = std::abs(angle);
	const double closing = std::copysign(std::min({ sqrt(2.0 * accel * size), size / 0.5, 1.5 * TURN_RATE }), angle);

	double rate = 0.0;
	if (m_kind == TURN && m_settled && size < TURN_LAG) {
		LookAroundTurn(ship);
		// Never faster than the ship can still stop within the part that it has looked at
		const double left = std::max(0.0, std::min(m_amount, m_looked) - m_turned);
		rate = std::min({ TURN_RATE, sqrt(accel * left) + 0.001, left / timeStep });
		m_turned = std::min(m_amount, m_turned + rate * timeStep);
	}
	m_prop->AIMatchAngVelObjSpace((m_place.Spin() + axis * closing + along * rate) * ship->GetOrient());
	return m_settled && size < ANGLE_ERROR && turning.Length() < ANGLE_ERROR && (m_kind != TURN || m_turned >= m_amount);
}

bool AICmdMove::TimeStepUpdate()
{
	if (!m_place.body || !m_dBody->IsType(ObjectType::SHIP)) return true;
	Ship *ship = static_cast<Ship *>(m_dBody);
	if (ship->GetFlightState() != Ship::FLYING) return true;
	if (m_place.body->GetFrame() != ship->GetFrame()) return true; // too far away now
	const double timeStep = Pi::game->GetTimeStep();

	m_prop->EndAISequentialThrusters();
	const bool calm = HoldAttitude(ship, timeStep);

	const vector3d speed = m_place.VelocityOf(ship);
	vector3d want(0.0);
	bool ended = calm && speed.Length() < 0.1;
	if (m_kind == GO) {
		const vector3d way = m_place.Origin() + m_place.Axes() * m_goal - ship->GetPosition();
		const vector3d dir = way.NormalizedSafe();
		// What the weakest side can do with the weight of now, less gravity and the pull of the turning station. More than half of it stays in reserve
		const vector3d pull = ship->GetExternalForce() / ship->GetMass() - m_place.Spin().Cross(m_place.Spin().Cross(ship->GetPosition() - m_place.Origin()));
		const double accel = Clamp(0.4 * (m_prop->GetAccelMin() - pull.Length()), 0.05, MAX_ACCEL);
		const double along = speed.Dot(dir);
		double left = way.Length();
		ship->Properties().Set("move_left", left);
		const Body *what = nullptr;
		if (!m_careless && left > THERE) {
			// Twice the way that the ship needs to stop, and some more
			const double reach = std::min(left, along * along / accel + 50.0) + GAP;
			const double free = SlowMove::FreeWay(ship, dir, reach, what);
			if (what && free - GAP < left)
				left = std::max(0.0, free - GAP);
			else
				what = nullptr;
		}
		if (left > THERE) {
			// Gently faster, and never so fast that the ship cannot stop before the point or the wall: v * v = 2 * a * s
			const double best = std::min({ m_amount, 0.9 * sqrt(2.0 * accel * left), 0.05 + 0.5 * left });
			// When something holds the ship, it pushes with all that the thrusters have, still only up to 2 m/s
			const double push = m_stalled > PUSH_SECONDS ? CARELESS_SPEED : std::max(0.0, along) + accel * timeStep;
			want = dir * std::min(best, push);
			ended = false;
			m_stalled = along < 0.05 ? m_stalled + timeStep : 0.0;
			if (m_stalled > STALLED_SECONDS) return true;
		} else {
			ended = speed.Length() < 0.2;
			if (what) m_blockedBy = what->GetLabel();
		}
	}
	// The place under the ship moves on during this step
	const vector3d next = ship->GetPosition() + ship->GetVelocity() * timeStep - m_place.Origin();
	m_prop->AIMatchVel(want + m_place.Spin().Cross(next));
	if (m_kind == TURN) ship->Properties().Set("move_left", RAD2DEG(std::max(0.0, m_asked - m_turned)));
	if (ended) ship->Properties().Set("move_blocked_by", m_blockedBy);
	return ended;
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-31 - 1.0.0: First version, for cs79.
//------------------------------------------------------------------------------------/
