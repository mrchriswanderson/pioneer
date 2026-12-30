// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs51, cs52 -- CustomCodeDoc/change-sets/cs51-mined-rocks.md and cs52-real-rocks.md

#include "MinedPiece.h"

#include "CargoBody.h"
#include "Game.h"
#include "MathUtil.h"
#include "Pi.h"
#include "Space.h"
#include "lua/LuaEvent.h"
#include "lua/LuaTable.h"

static constexpr int SHAPES = 5;				  // the files data/models/misc/mined_rocks/mined_<kind>_1 to _5
static constexpr double SHOT_SECONDS = 1.5;		  // a cannon of 5 MW puts its power for so long into one shot: 7.5 MJ
static constexpr double SHARE_THROWN = 0.10;	  // of that energy goes into the flight of the rocks. The rest breaks and heats the ground
static constexpr double FASTEST = 60.0;			  // m/s
static constexpr double FASTEST_FRAGMENT = 12.0;  // m/s, away from the middle of a rock that breaks: slow enough to catch
static constexpr double SPIN = 0.02;			  // the surface of a rock turns with this part of its speed, so big ones tumble slowly
static constexpr double SPREAD = DEG2RAD(25.0);	  // from straight up

// Tons for each cubic meter. The sources are in CustomCodeDoc/2026-12-29-sensor-parts.md sec. 12.2
static double Density(const std::string &kind)
{
	if (kind == "metal_ore") return 5.0;
	if (kind == "metal_alloys") return 7.8;
	if (kind == "precious_metals") return 2.8; // nearly all of it is quartz
	if (kind == "carbon_ore") return 1.8;
	return 2.7; // plain rock
}

static std::string KindOf(const LuaRef &commodity)
{
	return ScopedTable(commodity).Get<std::string>("name", "");
}

bool MinedPiece::IsRock(const std::string &modelName)
{
	return modelName.compare(0, 6, "mined_") == 0;
}

double MinedPiece::Scale(const std::string &kind, double tons)
{
	return std::cbrt(tons / Density(kind));
}

double MinedPiece::Diameter(const std::string &kind, double tons)
{
	return Scale(kind, tons) * std::cbrt(6.0 / M_PI);
}

// Most rocks have 2 to 5 t, so that they look as heavy as they are and still fit a small hold (Chris). A few are small, and a few must be
// broken first: up to 12 t with 5 MW, up to 28 t with 17 MW
static int RollTons(double megawatts)
{
	const double roll = Pi::rng.Double();
	if (roll < 0.15) return 1;
	if (roll < 0.85) return Pi::rng.Int32(2, 5);
	return Pi::rng.Int32(6, std::clamp(int(8.0 + 1.2 * megawatts), 8, 200) - (megawatts < 6.0 ? 2 : 0));
}

std::vector<MinedPiece::Piece> MinedPiece::Shot(double damage)
{
	const double megawatts = damage / 1000.0;
	// 5 MW: 1 to 3 rocks. 17 MW: 3 to 6 rocks
	const int count = Pi::rng.Int32(1 + int(megawatts / 8.0), 2 + int(megawatts / 4.0));
	std::vector<Piece> pieces(count);
	const double turn = Pi::rng.Double(2.0 * M_PI);
	double sum = 0.0;
	for (int i = 0; i < count; i++) {
		pieces[i].tons = RollTons(megawatts);
		pieces[i].sideways = turn + 2.0 * M_PI * i / count;
		sum += pieces[i].energy = Pi::rng.Double(0.5, 1.5);
	}
	for (Piece &p : pieces)
		p.energy *= damage * SHOT_SECONDS * 1000.0 * SHARE_THROWN / sum;
	return pieces;
}

static CargoBody *Make(const LuaRef &commodity, int tons)
{
	const std::string kind = KindOf(commodity);
	std::string model = "mined_" + kind + "_" + std::to_string(Pi::rng.Int32(1, SHAPES));
	// a kind without rocks, such as one of a mod, comes in the box of before
	if (!Pi::FindModel(model, false)) model = "cargo";
	CargoBody *piece = new CargoBody(model.c_str(), commodity, 86400.0f, uint8_t(tons));
	piece->SetOrient(matrix3x3d::Rotate(Pi::rng.Double(2.0 * M_PI), MathUtil::RandomPointOnSphere(1.0)));
	return piece;
}

static void Fly(CargoBody *piece, FrameId frame, const vector3d &pos, const vector3d &vel, double thrown)
{
	piece->SetFrame(frame);
	piece->SetPosition(pos);
	piece->SetVelocity(vel);
	piece->SetAngVelocity(MathUtil::RandomPointOnSphere(SPIN * thrown / std::max(0.1, piece->GetPhysRadius()) * Pi::rng.Double(0.5, 1.5)));
	Pi::game->GetSpace()->AddBody(piece);
}

void MinedPiece::Launch(const LuaRef &commodity, const LuaRef &hidden, int hiddenTons, const Piece &piece, FrameId frame, const vector3d &pos)
{
	// Precious metals come in small rocks only, so that a shot does not become worth many times more
	CargoBody *rock = Make(commodity, KindOf(commodity) == "precious_metals" ? 1 : piece.tons);
	// the chances are in data/modules/Mining.lua. Never more than the rock itself has
	if (hiddenTons > 0 && !hidden.IsNil() && rock->IsRubbish()) rock->Hide(hidden, std::min(hiddenTons, int(rock->GetCargoQuantity())));
	const vector3d up = pos.Normalized();
	const vector3d side = up.Cross(std::abs(up.y) < 0.9 ? vector3d(0, 1, 0) : vector3d(1, 0, 0)).Normalized();
	const vector3d away = side * cos(piece.sideways) + up.Cross(side) * sin(piece.sideways);
	const double tilt = SPREAD * Pi::rng.Double(0.2, 1.0);
	const double speed = std::min(FASTEST, sqrt(2.0 * piece.energy / rock->GetMass()));
	Fly(rock, frame, pos + 3.0 * away, speed * (cos(tilt) * up + sin(tilt) * away), speed);
}

// FORK: cs60 -- CustomCodeDoc/change-sets/cs60-loose-ore.md
CargoBody *MinedPiece::Place(const LuaRef &commodity, int tons, FrameId frame, const vector3d &pos, const vector3d &vel)
{
	CargoBody *rock = Make(commodity, tons);
	Fly(rock, frame, pos, vel, 1.0);
	return rock;
}

void MinedPiece::Break(const CargoBody *rock, double damage)
{
	const int tons = rock->GetCargoQuantity();
	const int hidden = rock->GetHiddenTons(); // the last part, when there is one
	const int others = rock->TurnsToDust() ? 0 : std::min(tons - hidden, int(Pi::rng.Int32(2, 4)) - (hidden > 0 ? 1 : 0));
	std::vector<int> parts(others, 1);
	for (int left = tons - hidden - others; left > 0 && others > 0; left--)
		parts[Pi::rng.Int32(0, others - 1)]++;
	if (hidden > 0) parts.push_back(hidden);
	const int count = int(parts.size());
	if (count == 0) return;

	const double energy = damage * SHOT_SECONDS * 1000.0 * SHARE_THROWN / count;
	const vector3d axis = MathUtil::RandomPointOnSphere(1.0);
	const vector3d side = axis.Cross(std::abs(axis.y) < 0.9 ? vector3d(0, 1, 0) : vector3d(1, 0, 0)).Normalized();
	std::vector<vector3d> dirs(count), speeds(count);
	vector3d drift(0.0); // the parts together go on as the big rock did
	for (int i = 0; i < count; i++) {
		const double turn = 2.0 * M_PI * i / count;
		dirs[i] = side * cos(turn) + axis.Cross(side) * sin(turn);
		speeds[i] = dirs[i] * std::min(FASTEST_FRAGMENT, sqrt(2.0 * energy / (parts[i] * 1000.0)));
		drift += speeds[i] * (double(parts[i]) / tons);
	}
	for (int i = 0; i < count; i++) {
		const bool found = i >= others;
		CargoBody *part = Make(found ? rock->GetHidden() : rock->GetCargoType(), parts[i]);
		const vector3d vel = speeds[i] - drift;
		Fly(part, rock->GetFrame(), rock->GetPosition() + dirs[i] * (rock->GetPhysRadius() + part->GetPhysRadius()), rock->GetVelocity() + vel, vel.Length());
		if (found) LuaEvent::Queue("onFoundInRubbish", part);
	}
}
