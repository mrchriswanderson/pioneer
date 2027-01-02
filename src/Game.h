// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#ifndef _GAME_H
#define _GAME_H

#include "AutopilotArrival.h" // FORK: cs53
#include "JsonFwd.h"
#include "galaxy/Galaxy.h"
#include "galaxy/SystemPath.h"
#include "gameconsts.h"
#include <string>

class GameLog;
class HyperspaceCloud;
class Player;
class Space;

namespace Graphics {
	class Renderer;
}

struct CannotSaveCurrentGameState {};
struct CannotSaveInHyperspace : public CannotSaveCurrentGameState {};
struct CannotSaveDeadPlayer : public CannotSaveCurrentGameState {};
struct InvalidGameStartLocation {
	std::string error;
	InvalidGameStartLocation(const std::string &error_) :
		error(error_) {}
};

class View;
class SectorView;
class SystemView;
class WorldView;
class DeathView;
class ObjectViewerView;

class Game {
public:
	// start docked in station referenced by path or nearby to body if it is no station
	Game(const SystemPath &path, const double startDateTime, const char *shipType = "kanara");

	// load game
	Game(const Json &jsonObj);

	~Game();

	// save game
	void ToJson(Json &jsonObj);

	// various game states
	bool IsNormalSpace() const { return m_state == State::NORMAL; }
	bool IsHyperspace() const { return m_state == State::HYPERSPACE; }

	RefCountedPtr<Galaxy> GetGalaxy() const { return m_galaxy; }
	Space *GetSpace() const { return m_space.get(); }
	double GetTime() const { return m_time; }
	Player *GetPlayer() const { return m_player.get(); }

	// physics step
	void TimeStep(float step);

	// update time acceleration once per render frame
	// returns true if timeaccel was changed
	bool UpdateTimeAccel();

	// request switch to hyperspace
	void WantHyperspace();

	// hyperspace parameters. only meaningful when IsHyperspace() is true
	float GetHyperspaceProgress() const { return m_hyperspaceProgress; }
	double GetHyperspaceDuration() const { return m_hyperspaceDuration; }
	double GetHyperspaceEndTime() const { return m_hyperspaceEndTime; }
	double GetHyperspaceArrivalProbability() const;
	const SystemPath &GetHyperspaceDest() const { return m_hyperspaceDest; }
	const SystemPath &GetHyperspaceSource() const { return m_hyperspaceSource; }
	void RemoveHyperspaceCloud(HyperspaceCloud *);

	enum TimeAccel {
		TIMEACCEL_PAUSED,
		TIMEACCEL_1X,
		TIMEACCEL_10X,
		TIMEACCEL_100X,
		TIMEACCEL_1000X,
		TIMEACCEL_10000X,
		TIMEACCEL_HYPERSPACE
	};

	void SetTimeAccel(TimeAccel t);
	void RequestTimeAccel(TimeAccel t, bool force = false);

	/// Requests an increase in time acceleration
	/// @param force if set to false the system can reject the request under certain conditions
	void RequestTimeAccelInc(bool force = false);
	/// Requests a decrease in time acceleration
	/// @param force if set to false the system can reject the request under certain conditions
	void RequestTimeAccelDec(bool force = false);

	TimeAccel GetTimeAccel() const { return m_timeAccel; }
	TimeAccel GetRequestedTimeAccel() const { return m_requestedTimeAccel; }
	// FORK: cs53 -- what the autopilot slows time down for. Empty when time runs as asked
	struct SlowedFor {
		std::string name;
		double distance = 0.0; // metres to its surface
		double seconds = 0.0;  // of game time until the ship is there
		bool hits = false;	   // the ship is on course to hit it, when it does not brake or turn
		bool last = false;	   // it is the goal of the autopilot and near. Then it cannot be ignored
		bool goal = false;	   // the autopilot flies to it
	};
	const SlowedFor &GetSlowedFor() const { return m_slowedFor; }
	// Time does not slow down for this one any more, until the ship has passed it or the autopilot ends. Does nothing when it is the 'last' one
	SlowedFor IgnoreSlowdown();
	bool IsPaused() const { return m_timeAccel == TIMEACCEL_PAUSED; }

	float GetTimeAccelRate() const { return s_timeAccelRates[m_timeAccel]; }
	float GetInvTimeAccelRate() const { return s_timeInvAccelRates[m_timeAccel]; }

	float GetTimeStep() const { return s_timeAccelRates[m_timeAccel] * (1.0f / PHYSICS_HZ); }

	SectorView *GetSectorView() const { return m_gameViews->m_sectorView; }
	SystemView *GetSystemView() const { return m_gameViews->m_systemView; }
	WorldView *GetWorldView() const { return m_gameViews->m_worldView; }
	DeathView *GetDeathView() const { return m_gameViews->m_deathView; }
	View *GetSpaceStationView() const { return m_gameViews->m_spaceStationView; }
	View *GetInfoView() const { return m_gameViews->m_infoView; }

	/* Only use #if WITH_OBJECTVIEWER */
	ObjectViewerView *GetObjectViewerView() const;

	GameLog *log;

private:
	class Views {
	public:
		Views();
		void Init(Game *game);
		void LoadFromJson(const Json &jsonObj, Game *game);
		~Views();

		void SetRenderer(Graphics::Renderer *r);

		SectorView *m_sectorView = nullptr;
		SystemView *m_systemView = nullptr;
		WorldView *m_worldView = nullptr;
		DeathView *m_deathView = nullptr;
		View *m_spaceStationView = nullptr;
		View *m_infoView = nullptr;

		/* Only use #if WITH_OBJECTVIEWER */
		ObjectViewerView *m_objectViewerView = nullptr;
	};

	void CreateViews();
	void LoadViewsFromJson(const Json &jsonObj);
	void DestroyViews();

	static void EmitPauseState(bool paused);

	void SlowDownFor(TimeAccel &accel, TimeAccel most, const SlowedFor &why); // FORK: cs53
	void SlowDownForAutopilot(TimeAccel &accel); // FORK: cs53

	void SwitchToHyperspace();
	void SwitchToNormalSpace();

	std::unique_ptr<Player> m_player;

	RefCountedPtr<Galaxy> m_galaxy;
	std::unique_ptr<Views> m_gameViews;
	std::unique_ptr<Space> m_space;
	double m_time;

	int64_t m_sessionStartTimestamp;
	double m_playedDuration;

	enum class State {
		NORMAL,
		HYPERSPACE,
	};
	State m_state;

	bool m_wantHyperspace;

	std::list<HyperspaceCloud *> m_hyperspaceClouds;
	SystemPath m_hyperspaceSource;
	SystemPath m_hyperspaceDest;
	double m_hyperspaceProgress;
	double m_hyperspaceDuration;
	double m_hyperspaceEndTime;

	TimeAccel m_timeAccel;
	TimeAccel m_requestedTimeAccel;
	bool m_forceTimeAccel;
	std::string m_ignoredBody; // FORK: cs53, not saved either
	SlowedFor m_slowedFor; // FORK: cs53, not saved: it is found again in the next frame
	SlowedFor m_heldFor; // FORK: cs53, why time went down last
	AutopilotArrival::Hold m_hold; // FORK: cs53, for a moment after a step down the autopilot's flight stays slow
	static const float s_timeAccelRates[];
	static const float s_timeInvAccelRates[];
};

#endif
