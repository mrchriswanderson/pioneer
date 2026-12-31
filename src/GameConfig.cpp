// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

#include "GameConfig.h"
#include "FileSystem.h"
#include "core/OS.h"
#include "utils.h" // FORK: cs85

GameConfig::GameConfig(const map_string &override_)
{
	// set defaults
	std::map<std::string, std::string> &map = m_map[""];
	map["Lang"] = OS::GetUserLangCode();
	map["AMD_MESA_HACKS"] = "0";
	map["DisableSound"] = "0";
	map["StartFullscreen"] = "0";
	map["ScrWidth"] = "1280";
	map["ScrHeight"] = "720";
	map["UIScaleFactor"] = "1";
	map["DetailCities"] = "1";
	map["DetailPlanets"] = "1";
	map["SfxVolume"] = "0.8";
	map["EnableJoystick"] = "1";
	map["InvertMouseY"] = "0";
	map["FOVVertical"] = "65";
	map["DisplayNavTunnel"] = "0";
	map["CompactRadar"] = "1";
	map["ConfirmQuit"] = "1";
	map["AudioBackend"] = "";
	map["MasterVolume"] = "0.8";
	map["MusicVolume"] = "0.8";
	map["MasterMuted"] = "0";
	map["SfxMuted"] = "0";
	map["MusicMuted"] = "0";
	map["BinauralRendering"] = "0";
	map["SectorViewXRotation"] = "-10.0";
	map["SectorViewZRotation"] = "0";
	map["SectorViewZoom"] = "2.0";
	map["MaxPhysicsCyclesPerRender"] = "4";
	map["AntiAliasingMode"] = "2";
	map["JoystickDeadzone"] = "0.2"; // 20% deadzone is common
	map["DefaultLowThrustPower"] = "0.25";
	map["VSync"] = "1";
	map["UseTextureCompression"] = "1";
	map["WorkerThreads"] = "0";
	map["SpeedLines"] = "0";
	map["EnableCockpit"] = "0";
	map["HudTrails"] = "0";
	map["EnableServerAgent"] = "0";
	map["AmountOfBackgroundStars"] = "0.25";
	map["StarFieldStarSizeFactor"] = "0.7";
	map["UseAnisotropicFiltering"] = "0";
	map["RendererName"] = "Opengl 3.x"; // default to our best renderer
	map["EnableGLDebug"] = "0";
	map["EnableGPUJobs"] = "1";
	map["GL3ForwardCompatible"] = "1";
	map["LogVerbose"] = "1";
	map["ProfileSlowFrames"] = "0";
	map["ProfilerZoneOutput"] = "0";
	map["CameraSmoothing"] = "0";
	map["AimingSensitivity"] = "1.0";
	map["SortGeoPatches"] = "1";
	map["EnableAutosave"] = "1"; // FORK: cs27 -- CustomCodeDoc/change-sets/cs27-autosave.md
	map["HeadtrackingPort"] = "0"; // FORK: cs17 -- off. Set 4242 for opentrack
	map["AiMayTakePictures"] = "1"; // FORK: cs81 -- the check boxes of data/libs/AiLimits.lua
	map["AiMayFlyAtStart"] = "0"; // FORK: cs85 -- CustomCodeDoc/change-sets/cs85-automatic-runs.md

	Read(FileSystem::userFiles, "config.ini");

	for (auto i = override_.begin(); i != override_.end(); ++i) {
		const std::string &key = (*i).first;
		const std::string &val = (*i).second;
		// FORK: cs85 -- what the AI may do is the player's choice in the settings. Whoever starts the game cannot make it
		if (key.compare(0, 5, "AiMay") == 0) {
			Output("%s is not an option for the start. It is a check box in the game's settings.\n", key.c_str());
			continue;
		}
		map[key] = val;
	}
}

// Change log (oldest first)
// 2026-12-31 - cs81: AiMayTakePictures, a check box in the settings, starts on.
// 2026-12-31 - cs85: AiMayFlyAtStart, off, and no option of the start may set what the AI may do.
