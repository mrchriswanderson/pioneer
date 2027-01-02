#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/verify-fork.sh
# Version: 1.61.0
# Changed: 2027-01-01 09:55:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Is this fork still in order? Run it before every hand-off and during every upstream merge.
#   Read-only and offline: it changes nothing and fetches nothing.
#   It checks the remotes, the branch, that we carry the recorded upstream commit, that the
#   license files are upstream's, that every upstream file we changed is in a change set, the
#   guards, that our own files are ASCII, that the header of every Markdown file can be read as
#   YAML (needs ruby, which a Mac has), and that no script of the game is close to Lua's limit of
#   200 local names.
#
#   Usage:
#     CustomCodeBuildScripts/verify-fork.sh            # check everything
#     CustomCodeBuildScripts/verify-fork.sh --brief    # show only WARN and FAIL
#     CustomCodeBuildScripts/verify-fork.sh --help
#     CustomCodeBuildScripts/verify-fork.sh --version
#
#   Exit status: 0 no FAIL, 1 at least one FAIL, 2 wrong usage (nothing was run).
#   Full documentation: CustomCodeDoc/upstream-merge-and-review.md
#-------------------------------------------------------------------------------------/

# Not -e: a check goes on after a failure and reports all of them.
set -uo pipefail

# Function usage - Print the header's Notes
usage() { awk 'NR > 2 && /^#-+\/$/ { exit } found { sub(/^# ?/, ""); print } /^# Notes:/ { found = 1 }' "${BASH_SOURCE[0]}"; }

# Function version - Print the script's name and the header's version
version() { printf '%s %s\n' "$(basename "${BASH_SOURCE[0]}")" "$(sed -n 's/^# Version: //p' "${BASH_SOURCE[0]}" | head -n 1)"; }

BRIEF=false
case "${1:-}" in
  "")           ;;
  -h|--help)    usage; exit 0 ;;
  -V|--version) version; exit 0 ;;
  --brief)      BRIEF=true ;;
  *)            echo "[verify-fork] Error: unknown option '$1'. Nothing was run." >&2; usage >&2; exit 2 ;;
esac

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT" || exit 2
# shellcheck source=CustomCodeBuildScripts/fork-settings.sh
. "$ROOT/CustomCodeBuildScripts/fork-settings.sh" || { echo "[verify-fork] Error: fork-settings.sh cannot be read. Nothing was run." >&2; exit 2; }
FAILS=0
WARNS=0

# Function report - Print one result line (PASS, WARN, FAIL or INFO) and count it
report() {
  local status=$1 message=$2
  case "$status" in
    FAIL) FAILS=$((FAILS + 1)) ;;
    WARN) WARNS=$((WARNS + 1)) ;;
    *)    if [ "$BRIEF" = true ]; then return 0; fi ;;
  esac
  printf '%-4s  %s\n' "$status" "$message"
}

# Function g - Guard: a pattern must appear on an exact number of lines, so a merge cannot drop a change silently
g() {
  local label=$1 want=$2 pattern=$3 got; shift 3
  got=$(cat "$@" 2>/dev/null | grep -c -e "$pattern")
  if [ "$got" = "$want" ]; then report PASS "$label"; else report FAIL "$label: found $got, expected $want"; fi
}

# Function check_remotes - Check that origin is ours and that upstream cannot be pushed to
check_remotes() {
  local origin fetch push
  origin=$(git remote get-url origin 2>/dev/null)
  case "$origin" in
    *github.com[:/]"$FORK_REPO"|*github.com[:/]"$FORK_REPO".git) report PASS "origin is $FORK_REPO on GitHub" ;;
    *)                   report FAIL "origin is '$origin', not $FORK_REPO on GitHub" ;;
  esac
  if ! fetch=$(git remote get-url oss 2>/dev/null); then
    report WARN "there is no 'oss' remote yet; add it: CustomCodeDoc/upstream-merge-and-review.md sec. 2"
    return
  fi
  push=$(git remote get-url --push oss)
  if [ "$fetch" = "$UPSTREAM_URL" ]; then report PASS "oss is $UPSTREAM_REPO"; else report FAIL "oss is '$fetch', not $UPSTREAM_URL"; fi
  if [ "$push" = DISABLE ]; then report PASS "oss cannot be pushed to"; else report FAIL "oss can be pushed to; run: git remote set-url --push oss DISABLE"; fi
}

# Function check_branch - Check that we are on one of our own branches
check_branch() {
  local branch
  branch=$(git branch --show-current)
  case "$branch" in
    master|upstream-merge/*|cs/*|fix/*) report PASS "branch is $branch" ;;
    *) report FAIL "branch is '${branch:-none}', which is not one of ours; the operator switches to master" ;;
  esac
}

# Function check_licenses - Check that each license file is upstream's, byte for byte
check_licenses() {
  local file
  for file in $LICENSE_FILES; do
    if [ -f "$file" ] && git show "$UPSTREAM_NOW:$file" | cmp -s - "$file"; then
      report PASS "$file is upstream's"
    else
      report FAIL "$file is missing or differs from upstream's"
    fi
  done
}

# Function check_changes - Check that every upstream file we changed is named in a change set and marked
check_changes() {
  local file count=0
  while IFS= read -r file; do
    count=$((count + 1))
    if ! grep -rqF -e "$file" CustomCodeDoc/change-sets/; then
      report FAIL "$file differs from upstream's and no change set names it"
    elif [ -f "$file" ] && ! grep -qE 'FORK: cs[0-9][0-9]' "$file"; then
      report WARN "$file has no 'FORK: csNN' marker (fine only when the file cannot hold a comment)"
    else
      report PASS "$file is in a change set"
    fi
  done < <(git -c core.quotePath=false diff --name-only --no-renames "$UPSTREAM_NOW" -- . ':(exclude)CustomCode*' ':(exclude)wiki' ':(exclude)business-brain' ':(exclude)data/models/misc/mined_rocks' ':(exclude)data/models/ships/heterodon')
  report INFO "upstream files we changed: $count"
}

# Function check_guards - Check each change set's marked spots
check_guards() {
  # One line per marked spot. The marker first, then the code itself.
  g "cs01 marker in StringF.h" 1 'FORK: cs01' src/StringF.h
  g "cs01 to_string for long and unsigned long" 2 'to_string(\(unsigned \)\{0,1\}long value' src/StringF.h
  g "cs01 marker in LuaPushPull.h" 1 'FORK: cs01' src/lua/LuaPushPull.h
  g "cs01 pi_lua_generic_push for size_t" 1 'pi_lua_generic_push(lua_State \*l, size_t value)' src/lua/LuaPushPull.h
  g "cs02 the Mac's video driver" 1 'windows,cocoa,wayland,x11' src/main.cpp
  g "cs02 buffers go through BindVertexBufferToVAO" 2 '^[[:space:]]*BindVertexBufferToVAO(' src/graphics/opengl/VertexBufferGL.cpp src/graphics/opengl/CommandBufferGL.cpp
  g "cs02 markers in VertexBufferGL.cpp" 4 'FORK: cs02' src/graphics/opengl/VertexBufferGL.cpp
  g "cs02 shaders write the depth without clip control" 1 'SetFragmentDepth(true)' src/graphics/opengl/RendererGL.cpp
  g "cs02 no stop for the missing extension" 0 'does not support vertex attribute bindings' src/graphics/opengl/RendererGL.cpp
  g "cs02 the depth is added to the shaders" 3 'FORK: cs02' src/graphics/opengl/Program.cpp
  g "cs02 PI_FRAGMENT_Z" 2 'define PI_FRAGMENT_Z' data/shaders/opengl/attributes.glsl
  g "cs02 ground shadow uses it" 1 'shadowZ = PI_FRAGMENT_Z' data/shaders/opengl/ground_shadow.frag
  g "cs04 waiting threads use WakeAllSignal" 2 'm_finishedTasksSignal.Wait(seen)' src/core/TaskGraph.cpp
  g "cs04 a finished task wakes all of them" 1 'm_finishedTasksSignal.NotifyAll()' src/core/TaskGraph.cpp
  g "cs04 markers in TaskGraph.cpp" 3 'FORK: cs04' src/core/TaskGraph.cpp
  g "cs04 markers in TaskGraph.h" 2 'FORK: cs04' src/core/TaskGraph.h
  g "cs04 a finished set is read with acquire" 1 'm_dependants.load(std::memory_order_acquire) == 0' src/core/TaskGraph.h
  g "cs05 a hidden game opens no box" 1 '"HiddenWindow=1") Log::HideBoxes();' src/main.cpp
  g "cs05 no other place opens a box" 1 'SDL_ShowSimpleMessageBox(' src/core/Log.cpp
  g "cs05 the hidden window" 1 'config->Int("HiddenWindow", 0) != 0' src/Pi.cpp
  g "cs03 markers in Pi.cpp" 3 'FORK: cs03' src/Pi.cpp
  g "cs03 the bridge starts and stops with the game" 2 'AiBridge::St[ao][rp]t*(' src/Pi.cpp
  g "cs03 one place that blocks every save" 1 'if (!s_savesAllowed) throw' src/SaveGameManager.cpp
  g "cs07 the copilot's script hands the storyteller's calls over" 1 'if story then StoryBridge.take(id, req) else take(id, req) end' data/modules/AIBridge/Connection.lua
  g "cs07 two tokens are told apart" 1 'TokenMatches(token, s_storyToken)' src/aibridge/AiBridge.cpp
  g "cs08 a pilot's aim and dodging come from the ship" 2 '= GetPilotError(m_dBody, "pilot_' src/ShipAICmd.cpp
  g "cs08 every maker of ships gives it a pilot" 1 'M.assign(ship, template and template.role' data/modules/CombatPilots/CombatPilots.lua
  g "cs09 a beam without its ship does not crash" 1 'm_parent ? static_cast<ModelBody \*>(m_parent)->GetGeom() : nullptr' src/Beam.cpp
  g "cs11 a waiting pirate may be a toll taker" 1 'and not TollTakers.meets(p) then' data/modules/Pirates.lua
  g "cs12 a waiting pirate may be of a type" 1 'and not PirateTypes.meets(p) and not' data/modules/Pirates.lua
  g "cs12 a pirate of a type decides by itself when it is hit" 1 'and not PirateTypes.has(ship) then' data/modules/Pirates.lua
  g "cs12 markers in Pirates.lua" 3 'FORK: cs12' data/modules/Pirates.lua
  g "cs11 markers in Pirates.lua" 2 'FORK: cs11' data/modules/Pirates.lua
  g "cs14 the panel on the screen reads the report" 1 "function read.report(ship) return Scan.look(ship) end" data/pigui/modules/object-data.lua
  g "cs14 every maker of ships may give a pirate a mask" 1 "template.role == 'pirate' and Engine.rand" data/modules/Masks/Masks.lua
  g "cs15 enemies attack on sight" 1 "or s.status == 'ORBIT' and Standing.hunts(p)" data/modules/Pirates.lua
  g "cs15 markers in Pirates.lua" 2 'FORK: cs15' data/modules/Pirates.lua
  g "cs15 the last shot is no first shot" 0 'S.hostile\[ship\], S.shot\[ship\], S.runs\[ship\] = nil' data/modules/Standing/Standing.lua
  g "cs15 a pirate gets its band from the template" 1 '== ShipTemplates.GenericPirate and M.band()' data/modules/Standing/Standing.lua
  g "cs18 a deal lets the player pass" 1 '^Standing.passes = M.with' data/modules/Alliances/Alliances.lua
  g "cs18 markers in StoryMissions.lua" 2 'FORK: cs18' data/modules/StoryMissions/StoryMissions.lua
  g "cs18 the police leave the player alone after a fight" 1 'not onOurSide and enemy:GetCurrentAICommand' data/modules/PolicePatrol/PolicePatrol.lua
  g "cs16 every ship gets its shape and the limits of its crew" 1 'm_propulsion->SetTurning(turning);' src/Ship.cpp
  g "cs16 a turn uses the shape of the body" 1 'GetAngularResponse(m_torque)' src/DynamicBody.cpp
  g "cs16 the limits bind the flight computer" 1 'rate > m_turning.maxRate' src/ship/Propulsion.cpp
  g "cs16 the hand controls know them too" 1 'GetTurnAccel(axis) \* thrustPower' src/ship/PlayerShipController.cpp
  g "cs16 the autopilot turns in time for braking" 1 'sdiff < maxdecel \* turnTime' src/ShipAICmd.cpp
  g "cs16 a nimble ship uses its turning in a fight" 1 'UseTurning(targpos, targvel, evadethrust);' src/ShipAICmd.cpp
  g "cs16 a collision uses the shape" 6 'GetAngularResponse' src/Space.cpp
  g "cs16 scripts can ask for the turn time" 1 '"GetTurnTime", l_ship_get_turn_time' src/lua/LuaShip.cpp
  g "cs17 no head tracking without a setting" 1 'if (port > 0) m_headtrackingManager->Connect' src/ship/ShipViewController.cpp
  g "cs17 off by default, and in the config file" 1 'map\["HeadtrackingPort"\] = "0"' src/GameConfig.cpp
  g "cs17 marker in ShipViewController.cpp" 1 'FORK: cs17' src/ship/ShipViewController.cpp
  g "cs29 the pod comes before the player's death, twice" 2 'if (SavedByEscapePod(' src/Ship.cpp
  g "cs29 scripts can launch the pod" 1 '"LaunchEscapePod", l_player_launch_escape_pod' src/lua/LuaPlayer.cpp
  g "cs29 the pod has a name" 1 '"ESCAPE_POD": {' data/lang/ships/en.json
  g "cs29 the pod's file gives no warning on the start screen" 1 '"type": "thruster"' data/ships/escape_pod.json
  g "cs29 no pods for sale or parked at stations" 1 "def.id ~= 'escape_pod'" data/modules/BulkShips.lua
  for mission in CargoRun Taxi FindPerson Scoop SearchRescue; do
    g "cs29 $mission ends when the ship is lost" 1 'Event.Register("onPlayerShipLost"' "data/modules/$mission/$mission.lua"
  done
  g "cs30 markers in Character.lua" 7 'FORK: cs30' data/libs/Character.lua
  g "cs30 everybody gets an age, also from a saved game" 3 'CharacterAge.begin(' data/libs/Character.lua
  g "cs30 the start of a game gives the missing ages" 1 'CharacterAge.startGame(' data/libs/Character.lua
  g "cs30 the advert shows the age" 1 'candidate:GetAge()' data/modules/CrewContracts/CrewContracts.lua
  g "cs30 the player's screen shows the age" 1 'player:GetAge()' data/pigui/modules/info-view/02-personal-info.lua
  g "cs30 the crew list and one member show the age" 2 ':GetAge())' data/pigui/modules/info-view/05-crew.lua
  g "cs37 the radar reaches as far as Sensors.lua says" 1 'MAX_RADAR_SIZE = 1000000000$' data/pigui/modules/radar.lua
  g "cs37 the labels in space reach as far as Sensors.lua says" 1 'IN_SPACE_INDICATOR_SHIP_MAX_DISTANCE = 1000000 ' data/pigui/views/game.lua
  g "cs36 adverts for lost cargo tell their price and what is illegal" 3 'FORK: cs36' data/modules/Scoop/Scoop.lua
  g "cs32 a saved game knows the shot into the ground" 1 'case CMD_SHOOTGROUND: return new AICmdShootGround' src/ShipAICmd.cpp
  g "cs32 the command has its name" 1 '"CMD_SHOOTGROUND"' src/enum_table.cpp
  g "cs32 the ship takes the order" 1 'void Ship::AIShootGround' src/Ship-AI.cpp
  g "cs32 the order is declared" 1 'void AIShootGround' src/Ship.h
  g "cs32 the command is declared" 1 'class AICmdShootGround' src/ShipAICmd.h
  g "cs32 scripts can shoot at the ground and catch a piece" 2 '"AIShootGround", l_ship_ai_shoot\|"AICatch", l_ship_ai_catch' src/lua/LuaShip.cpp
  g "cs27 autosave is on by default" 1 'map\["EnableAutosave"\] = "1"; // FORK: cs27' src/GameConfig.cpp
  g "cs27 Continue also finds a save on the way" 1 "Game.CanLoadGame('_timed1')" data/pigui/views/mainmenu.lua
  g "cs21 the previous log is kept" 1 'Log::KeepPreviousLog("output.txt", "output-previous.txt")' src/Pi.cpp
  g "cs21 only the player's changes of frame are logged" 2 'if (IsType(ObjectType::PLAYER)) // FORK: cs21' src/Body.cpp
  g "cs21 no crash without a flight" 1 'LuaPush(l, Pi::game && (Pi::game->IsHyperspace()' src/lua/LuaGame.cpp
  g "cs21 no system is released during a jump" 1 'if Game.system then Economy.ReleaseCachedSystem(Game.system) end' data/libs/SpaceStation.lua
  g "cs19 a key that is gone does not spoil a saved game" 1 'if (lua_isnil(l, -2)) // FORK: cs19' src/lua/LuaSerializer.cpp
  g "cs19 markers in FlightLogEntries.lua" 6 'FORK: cs19' data/modules/FlightLog/FlightLogEntries.lua
  g "cs19 a note keeps its author" 1 'entry = self.entry, author = self.author }' data/modules/FlightLog/FlightLogEntries.lua
  g "cs19 the page shows missions and events" 6 'FORK: cs19' data/pigui/modules/info-view/06-flightlog.lua
  g "cs19 the new game window skips them" 1 "entryType == 'LogBook.Entry'" data/pigui/modules/new-game-window/flight-log.lua
  g "cs19 Continue takes the newest saved game" 1 'Game.LoadGame(Saves.newest())' data/pigui/views/mainmenu.lua
  g "cs22 scripts can charge shields" 1 '"SetShieldsPercent", l_ship_set_shields_percent' src/lua/LuaShip.cpp
  g "cs23 a ship turns by its nozzles" 1 'turning.UseNozzles(' src/Ship.cpp
  g "cs23 turning uses fuel" 1 'double Propulsion::GetTurnFuelUse' src/ship/Propulsion.cpp
  g "cs23 a missile gets its shape" 1 'void Missile::InitPhysics' src/Missile.cpp
  g "cs23 markers in ShipAICmd.cpp" 1 'FORK: cs23' src/ShipAICmd.cpp
  g "cs25 a pilot keeps its choice" 1 'evadethrust = m_dodge;' src/ShipAICmd.cpp
  g "cs25 a pilot stops its drift" 1 'Clamp(drift.x \* STOP_DRIFT' src/ShipAICmd.cpp
  g "cs25 a pilot follows a target that brakes" 1 'FightDistance::WantedSpeed(dist, m_fightDist' src/ShipAICmd.cpp
  g "cs25 a pilot thrusts while it turns" 1 '^	m_prop->EndAISequentialThrusters();$' src/ShipAICmd.cpp
  g "cs24 heat and pressure tell the scripts too" 1 'LuaEvent::Queue("onShipDestroyed", this, planet' src/Ship.cpp
  g "cs38 scripts can ask for the ship" 1 '"FindPlayerShip", l_systemview_find_player_ship' src/lua/LuaSystemView.cpp
  g "cs38 the ship is shown after a change of system" 1 'm_findPlayerShip = false;$' src/SystemView.cpp
  g "cs38 markers in SystemView.cpp" 7 'FORK: cs38' src/SystemView.cpp
  g "cs38 markers in SystemView.h" 4 'FORK: cs38' src/SystemView.h
  g "cs38 the system map has the button and the rings" 4 'FORK: cs38' data/pigui/modules/system-view-ui.lua
  g "cs38 the galaxy map has the button" 1 "^			FindMyShip.button()" data/pigui/views/map-sector-view.lua
  g "cs53 the autopilot knows that a moon falls too" 1 'BrakingAccel(m_brakeShare \* share \* maxdecel, reldir, shipfall, targfall)' src/ShipAICmd.cpp
  g "cs53 the fall of a station around its planet does not help to brake for long" 1 'AutopilotArrival::LastingFall(brakeTime' src/ShipAICmd.cpp
  g "cs53 an exit opens again when its ship is gone, and after loading" 2 '^\tFreePorts();' src/SpaceStation.cpp
  g "cs53 a ship that appears in a used bay stands on its pad" 1 'm_shipDocking[[]bay[]][.]ship != ship' src/SpaceStation.cpp
  g "cs53 a ship from far away brakes before it flies around the planet" 1 'AutopilotArrival::CHASES_WITHIN \* targetAlt' src/ShipAICmd.cpp
  g "cs53 the autopilot brakes while it turns" 3 'EndAISequentialThrusters(); // FORK: cs53' src/ShipAICmd.cpp
  g "cs53 an orbit has a goal" 1 'return m_obstructor; } // FORK: cs53' src/ShipAICmd.h
  g "cs53 the autopilot aims gently" 2 'AIFaceDirection(.*, 0.0, aimTime);' src/ShipAICmd.cpp
  g "cs53 the ship flies around the moon it leaves" 1 'if (AutopilotArrival::ThrustsInto(pos' src/ShipAICmd.cpp
  g "cs53 the ship flies around a planet after a station" 1 'm_chasesAround = AutopilotArrival::ThrustsInto(pos' src/ShipAICmd.cpp
  g "cs53 a ship comes down to a port on the ground" 1 '&& !goalOnBody &&' src/ShipAICmd.cpp
  g "cs53 a ship flies straight out of a station" 1 'LeavesStationFirst() && FlyOutOfStation(this)' src/Ship-AI.cpp
  g "cs53 the way out ends when the ship is not on it" 1 'AutopilotArrival::OnTheWayOut(along, speed)' src/ShipAICmd.cpp
  g "cs53 an orbit looks out for the station beside the ship" 1 'if (besideStation ||' src/ShipAICmd.cpp
  g "cs53 a ship knows that it just left its bay" 1 'm_leftBayAt = Pi::game->GetTime(); // FORK: cs53' src/Ship.cpp
  g "cs53 time does not jump up and down" 1 'm_hold.Holds(GetTime(), m_timeAccel)' src/Game.cpp
  g "cs53 the autopilot keeps clear of the whole station" 1 'ParkingDistance() + 1000.0, body->GetPhysRadius());' src/ShipAICmd.cpp
  g "cs53 markers in ShipAICmd.cpp" 21 'FORK: cs53' src/ShipAICmd.cpp
  g "cs53 the autopilot slows time down" 1 'SlowDownForAutopilot(newTimeAccel);' src/Game.cpp
  g "cs53 scripts can ask why, and overrule it" 2 '}, // FORK: cs53' src/lua/LuaGame.cpp
  g "cs47 the police forget a target that is gone" 2 "dropGoneTarget() -- FORK: cs47" data/modules/PolicePatrol/PolicePatrol.lua
  g "cs54 the map forgets a cloud that is gone" 1 'if (IsBodyGone(\*m_map->GetSelectedObject(), true))' src/SystemView.cpp
  g "cs62 the overview shows a body in the system map" 1 'ui.selectable(luc.SHOW_IN_SYSTEM_MAP' data/pigui/modules/system-view-ui.lua
  g "cs62 scripts can zoom the system map" 1 '"ZoomToDistance", l_systemview_zoom_to_distance' src/lua/LuaSystemView.cpp
  g "cs54 the menu looks first" 1 'FORK: cs54' data/pigui/modules/system-view-ui.lua
  g "cs72 the target has the color of its pilot on the flight screen" 1 "Destination.markGroups(" data/pigui/views/game.lua
  g "cs87 the autopilot says that it asks, and that it begins to dock" 2 'LuaEvent::Queue("onAutopilotStep", ship,' src/ShipAICmd.cpp
  g "cs87 the autopilot says that it has arrived" 1 'LuaEvent::Queue("onAutopilotStep", this, "reached"' src/Ship-AI.cpp
  g "cs94 each message shows its time" 1 "MessageList.time(item)" data/pigui/modules/comms.lua
  g "cs94 the date and the place stand above the messages" 1 "MessageList.heading(v, heading)" data/pigui/modules/comms.lua
  g "cs94 a button of the sidebar can have a mark" 1 "v.drawBadge, buttonPos" data/pigui/libs/sidebar.lua
  g "cs98 each blow is measured and told" 4 'TellBlow(' src/Player.cpp
  g "cs98 the player knows where a contact is" 1 'NoteContact(c->pos)' src/Space.cpp
  g "cs98 the pod can leave the ship whole" 1 'MakeEmptyTwin() : nullptr' src/Player.cpp
  g "cs98 the button is on the page of the ship" 1 'EscapePod.button()' data/pigui/modules/info-view/01-ship-info.lua
  g "cs98 the Log Book can show the black box" 1 'includedSet.BlackBox' data/pigui/modules/info-view/06-flightlog.lua
  g "cs98 each mission says if it ends with the ship" 5 'ShipLoss.rule(' data/modules/CargoRun/CargoRun.lua data/modules/Taxi/Taxi.lua data/modules/FindPerson/FindPerson.lua data/modules/Scoop/Scoop.lua data/modules/SearchRescue/SearchRescue.lua
  g "cs97 a ship whose engines run is drawn where it is now" 1 '!= m_game->GetTime() && IsDrawnNow(s)' src/SystemView.cpp
  g "cs97 only the clicked ship has its path" 1 'SELECTED_ORBIT && isSelected' src/SystemView.cpp
  g "cs97 what is selected gives its group the icon" 1 'm_projected.idx. == m_selectedObject' src/SystemView.cpp
  g "cs97 the map says that its clock is not on now" 1 "'Back to now'" data/pigui/modules/system-view-ui.lua
  g "cs97 the autopilot knows when it arrives" 1 'AutopilotArrival::SecondsToArrive' src/ShipAICmd.cpp
  g "cs97 the screen and the AI have the same time" 3 'timeLeft()' data/libs/ShipData.lua data/pigui/modules/destination.lua
  g "cs96 only one place looks at the other ship's hull for the screen" 0 "GetHullPercent\|GetShieldsPercent" data/pigui/modules/object-data.lua
  g "cs96 the system map shows the same lines" 1 "ObjectPanel.draw(data" data/pigui/modules/system-view-ui.lua
  g "cs96 a click on the map opens the panel, and lists what shares the spot" 3 "leftSidebar:MakeActive(infoView) end\|list_at = ui.getTime()" data/pigui/modules/system-view-ui.lua
  g "cs96 a missile is a combat target on the radar" 1 "target.body:IsMissile() then -- FORK: cs96" data/pigui/modules/radar.lua
  g "cs96 a missile is a combat target in the list" 1 "setTarget(b) -- FORK: cs96" data/pigui/views/game.lua
  g "cs95 Comms leaves out the notices of the ship" 1 "MessageList.isNotice(v)" data/pigui/modules/comms.lua
  g "cs95 the game saves the newest of each kind of message" 1 "Game.CommsLinesToSave()" data/libs/Game.lua
  g "cs95 the Log Book can show the radio and the notices" 2 "ui.checkbox(logbook.COMMS\|ui.checkbox(logbook.NOTICES" data/pigui/modules/info-view/06-flightlog.lua
  g "cs95 a station is the sender of its messages" 2 "station.label) -- FORK: cs95" data/modules/StationTrafficControl/StationTrafficControl.lua
  g "cs95 a station is the sender of its fees" 4 "station.label) -- FORK: cs95" data/modules/StationRefuelling/StationRefuelling.lua
  g "cs95 the police are the sender of a fine" 1 "policeName) -- FORK: cs95" data/modules/PolicePatrol/PolicePatrol.lua
  g "cs95 the patrol of Rondel is the sender" 1 "patrol.1..label) -- FORK: cs95" data/modules/Rondel/Rondel.lua
  g "cs95 a station is the sender of its greeting" 1 "station.label) -- FORK: cs95" data/modules/NewsEventCommodity/NewsEventCommodity.lua
  g "cs95 the client is the sender at the end of a rescue" 5 "client.name) -- FORK: cs95" data/modules/SearchRescue/SearchRescue.lua
  g "cs72 the comms log says what was targeted" 1 "Destination.logColor(item)" data/pigui/modules/comms.lua
  g "cs63 the line says how fast the ship gets closer" 2 'distanceAndSpeed(body)[,)]' data/pigui/modules/destination.lua
  g "cs57 the autopilot tells where it goes" 1 '"GetAIDestination", l_ship_get_ai_destination' src/lua/LuaShip.cpp
  g "cs57 each command has its destination" 4 'GetDestination() const override' src/ShipAICmd.h
  g "cs57 the flight screen draws it" 4 'FORK: cs57' data/pigui/modules/flight-ui/indicators.lua
  g "cs57 both maps draw it" 5 'FORK: cs57' data/pigui/modules/system-view-ui.lua
  g "cs57 the copilot says that it flies" 5 '-- cs57' data/modules/AIBridge/AIBridge.lua data/modules/AIBridge/State.lua data/modules/AIBridge/Program.lua
  g "cs58 a beam in a saved game is loaded as a beam" 1 '!jsonObj\["projectile"\].count("life_span")' src/Body.cpp
  g "cs58 a beam saves how it moves" 2 '"base_vel"' src/Beam.cpp
  g "cs79 the command of the slow moves is loaded from a saved game" 1 'case CMD_MOVE:' src/ShipAICmd.cpp
  g "cs79 its number has a name" 1 '"CMD_MOVE"' src/enum_table.cpp
  g "cs79 the entrance of a station is open for a slow move" 1 'AIIsSlowMove()' src/Player.h
  g "cs79 the ship can start one" 1 'AIMove(int kind' src/Ship.h
  g "cs79 and does" 1 'void Ship::AIMove(' src/Ship-AI.cpp
  g "cs79 the wall of a station that turns moves too" 1 'MovesAlongWith(wall)' src/Space.cpp
  g "cs79 the ship of the player says when it moves along" 1 'bool Player::MovesAlongWith' src/Player.cpp
  g "cs79 scripts can start one, and measure" 7 '}, // FORK: cs79' src/lua/LuaShip.cpp
  g "cs79 a turn looks with the whole hull" 3 'TouchedSurfaces(' src/ShipAICmdMove.cpp
  g "cs79 and the pad does not hide a wall" 1 'size_t max_contacts = 8' src/collider/Geom.h
  g "cs82 scripts can draw text that can be selected" 1 '"SelectableText", l_pigui_selectable_text' src/lua/LuaPiGui.cpp
  g "cs82 a long order fits into an input line" 1 'char buffer\[8192\]; // FORK: cs82' src/lua/LuaPiGui.cpp
  g "cs82 the scripts know the two functions" 2 'FORK: cs82' data/pigui/libs/forwarded.lua
  g "cs82 the copilot's messages can be selected" 1 "ChatText.draw(S.chat)" data/modules/AIBridge/Window.lua
  g "cs81 a picture is taken before the frame goes to the window" 1 'Pictures::Frame(Pi::renderer)' src/Pi.cpp
  g "cs81 F12 takes a picture" 1 'key->sym == SDLK_F12 && !CTRL' src/Pi.cpp
  g "cs81 the renderer gives the frame" 1 'RendererOGL::ReadFrame' src/graphics/opengl/RendererGL.cpp
  g "cs81 the AI may take pictures from the start" 1 'map."AiMayTakePictures". = "1"' src/GameConfig.cpp
  g "cs81 scripts can ask if the map shows ships" 1 '"ShowsShips"' src/lua/LuaSystemView.cpp
  g "cs81 the check boxes for the AI are in the settings" 1 'ipairs(AiLimits.boxes)' data/pigui/modules/settings-window.lua
  g "cs81 the game itself refuses a picture" 1 "AiLimits.check('pictures')" data/modules/AIBridge/Pictures.lua
  g "cs88 a spin is stopped while the ship turns" 2 '0.0 : -cav.[xy] / frameAccel' src/ship/Propulsion.cpp
  g "cs88 gravity counts in the direction of the thrust" 1 'std::copysign(thrust\[axis\], reqdiffvel\[axis\]) + extForce\[axis\]' src/ship/Propulsion.cpp
  g "cs88 the entrance of a station is no wall for a ship that leaves" 1 's->ManualDocking() || !mayDock' src/SpaceStation.cpp
  g "cs88 the game hears when a button or key is let go over a window" 2 'FORK: cs88' src/core/GuiApplication.cpp
  g "cs88 held keys are let go when a menu opens" 1 'void Manager::EnableBindings' src/Input.cpp
  g "cs88 the fuel scoop fills the main tank" 1 'SetFuel(toTank >= space' src/Ship.cpp
  g "cs88 and then the hold" 1 'function Ship:OnScoopFuel' data/libs/Ship.lua
  g "cs86 F2 goes back to the last map" 1 'if onmap then current_map_view = current_view end' data/pigui/modules/fx-window.lua
  g "cs85 no option of the start decides what the AI may do" 1 'key.compare(0, 5, "AiMay") == 0' src/GameConfig.cpp
  g "cs85 the AI may not fly by itself from the start" 1 'map."AiMayFlyAtStart". = "0"' src/GameConfig.cpp
  g "cs84 an option of the start is not kept in the settings" 1 "Engine.SettingsSetString('LoadSave', '')" data/pigui/modules/start-options.lua
  g "cs84 the main menu still calls the modules" 1 "callModules('mainMenu')" data/pigui/views/mainmenu.lua
  g "cs80 the arrow keys turn the outside view" 2 'Axis({}, { SDLK_\(DOWN\|LEFT\) }' src/ship/ShipViewController.cpp
  g "cs80 the arrow keys turn both maps" 2 'AXIS_BINDING("BindMapView.*Second"' src/SectorMap.cpp
  g "cs80 the system map signs up for its keys" 2 'm_map->SetKeysActive(' src/SystemView.cpp
  g "cs80 the system map listens to them" 2 'yawSecond, -1.f, 1.f)\|pitchSecond, -1.f, 1.f)' src/SystemView.cpp
  g "cs80 Shift or Ctrl zooms" 3 'IsZoomModifierHeld()' src/ship/ShipViewController.cpp src/SectorMap.cpp src/SystemView.cpp
  g "cs74 scripts can read how the ship turns and pushes" 1 '"GetMotion", l_ship_get_motion' src/lua/LuaShip.cpp
  g "cs74 the autopilot still flies to 15 km first, as ShipData.lua says" 1 'VICINITY_MIN = 15000.0;' src/ShipAICmd.cpp
  g "cs56 the speed stands beside the date" 1 'ui.textShadowed(speed)' data/pigui/modules/time-window.lua
  g "cs56 the button of the current speed" 1 'runningButton(name, who.color), button_size' data/pigui/modules/time-window.lua
  g "cs56 the distances that time-info.lua repeats" 5 'dist < 1000.0\|dist < std::min(rad + 0.0001 \* AU, rad \* 1.1)\|dist < std::min(rad + 0.001 \* AU, rad \* 2.5)\|dist < std::min(rad + 0.01 \* AU, rad \* 5.0)\|dist < std::min(rad + 0.1 \* AU, rad \* 500.0)' src/Game.cpp
  g "cs56 the copilot says that it set the speed" 3 "TimeInfo.set('ai')" data/modules/AIBridge/Program.lua data/modules/AIBridge/Connection.lua
  g "cs56 the pulse can be switched off" 1 'Engine.SettingsSetInt("SteadyTimeButton"' data/pigui/modules/settings-window.lua
  g "cs42 the bar at the top has the button" 1 "if FindMyShip.barButton()" data/pigui/modules/fx-window.lua
  g "cs42 the bar has room for it" 1 "IsDocked() and 7 or 6" data/pigui/modules/fx-window.lua
  g "cs51 a pulse of the cannon gives rocks" 1 'MinedPiece::Shot(' src/Projectile.cpp
  g "cs51 a beam gives rocks" 1 'MinedPiece::Shot(' src/Beam.cpp
  g "cs51 rubbish is dim on the radar" 1 'rubbish = colors.radarRubbish' data/pigui/modules/radar.lua
  g "cs52 a fast piece is not caught" 1 'pull.Length() <= CargoBody::CATCH_SPEED' src/Ship.cpp
  g "cs52 loose cargo has its real weight" 1 'void CargoBody::ApplyTons' src/CargoBody.cpp
  g "cs52 the catch is gentle" 1 'new AICmdCatch(' src/Ship-AI.cpp
  g "cs52 small rubbish turns into dust" 1 'bool CargoBody::TurnsToDust' src/CargoBody.cpp
  g "cs52 the ship looks before it shoots at a rock" 1 'static bool LineIsFree' src/ShipAICmdMine.cpp
  g "B-359 the mining ship looks at the ground ahead" 1 'GroundAhead::KeepAbove(height' src/ShipAICmdMine.cpp
  g "cs52 rubbish can hold something" 1 'local function inside' data/modules/Mining.lua
  g "cs52 rocks on the radar have a size" 1 'local function getSizeFor' data/pigui/modules/radar.lua
  g "cs52 rocks in space have a label with tons" 1 'Rocks.label(named)' data/pigui/views/game.lua
  g "cs61 scripts can place and take rocks" 2 'l_space_\(spawn\|take\)_rock }' src/lua/LuaSpace.cpp
  g "cs59 only the rocks that matter show their names" 1 'Rocks.names(bodies_grouped, combatTarget)' data/pigui/views/game.lua
  g "cs55 the flight screen has the button" 1 "if AiButton.button() then ui.sameLine() end" data/pigui/modules/autopilot-window.lua
  g "cs55 the system map has the button" 1 "^		AiButton.button()" data/pigui/modules/system-view-ui.lua
  g "cs55 the galaxy map has the button" 1 "^			AiButton.button()" data/pigui/views/map-sector-view.lua
  g "cs76 the main menu has the button" 1 "mainTextButton(ShipView.label" data/pigui/views/mainmenu.lua
  g "cs76 the spinner runs engines and animations for Lua" 6 '"hasTag"\|"isTagInFront"\|"setThrusterColors"\|"setThrust"\|"hasAnimation"\|"setAnimation"' src/pigui/LuaModelSpinner.cpp
  g "cs76 the clear color is 0 to 1" 1 'clearColor.r / 255.f' src/graphics/opengl/RenderStateCache.cpp
  g "cs76 the spinner shows the thrust" 1 'm_model->SetThrust(m_linearThrust, m_angularThrust);' src/pigui/ModelSpinner.cpp
  g "cs77 the mining ship has its names" 3 '"HETERODON' data/lang/ships/en.json
  g "cs77 the mining ship is for sale" 1 '"price": [1-9]' data/ships/heterodon.json
  g "cs38 the key has a name" 1 '"BIND_MAP_FIND_MY_SHIP"' data/lang/input-core/en.json
  g "cs39 the front page says that this is a changed version" 1 'This is an independent, changed version of' README.md
  g "cs41 star colors are our own" 1 'm_starColor = StarColor::FromTemperature(m_averageTemp);' src/galaxy/SystemBody.cpp
  g "cs93 the state of the flight is one table for all files" 1 '^local S = {}' data/modules/AIBridge/State.lua
  g "cs03 its folder is compiled" 1 '^	src/aibridge$' CMakeLists.txt
}

# Function check_ascii - Check that our own files are ASCII
check_ascii() {
  local files
  files=$(LC_ALL=C grep -rlI --exclude-dir=node_modules $'[^\t -~]' CustomCode*/)
  if [ -z "$files" ]; then report PASS "our files are ASCII"; else report FAIL "not ASCII: $(printf '%s' "$files" | tr '\n' ' ')"; fi
}

# Function check_headers - Check that the header of each Markdown file is YAML, or GitHub shows an error above the page
check_headers() {
  local bad
  if ! command -v ruby >/dev/null 2>&1; then report WARN "ruby is not installed; the headers of the Markdown files were not checked"; return 0; fi
  bad=$(git ls-files -z --cached --others --exclude-standard -- '*.md' | ruby -ryaml -rdate -e '
    STDIN.read.split("\0").each do |f|
      next unless File.file?(f)
      text = File.read(f, encoding: "UTF-8")
      next unless text.start_with?("---\n")
      begin
        header = text[4..-1][/\A(.*?)^---\s*$/m, 1] or raise "the header has no end"
        YAML.safe_load(header, permitted_classes: [Date, Time]).is_a?(Hash) or raise "the header has no names and values"
      rescue StandardError, Psych::SyntaxError => e
        puts "#{f}: #{e.message}"
      end
    end' 2>&1) || bad="${bad:-ruby failed}"
  if [ -z "$bad" ]; then report PASS "the headers of the Markdown files are YAML"; else report FAIL "a header is not YAML (put a text with a colon in quotes): $bad"; fi
}

# Function check_lua_names - Warn when the top of a script is close to Lua's limit of 200 local names; with more it does not load
# It counts the lines that begin with "local". The test lua-names counts exactly
check_lua_names() {
  local full
  full=$(git ls-files -z --cached --others --exclude-standard -- 'data/*.lua' | xargs -0 awk '
    /^local / { names = $0; sub(/=.*/, "", names); sub(/--.*/, "", names); count[FILENAME] += /^local function/ ? 1 : gsub(/,/, "", names) + 1 }
    END { for (f in count) if (count[f] >= 180) printf "%s has %d, ", f, count[f] }')
  if [ -z "$full" ]; then report PASS "no script is close to the limit of 200 local names"; else report WARN "close to the limit of 200 local names, split it: ${full%, }"; fi
}

check_remotes
check_branch
if ! git cat-file -e "$UPSTREAM_NOW^{commit}" 2>/dev/null; then
  report FAIL "upstream commit $UPSTREAM_NOW is not in this clone; the license and change checks did not run"
elif ! git merge-base --is-ancestor "$UPSTREAM_START" HEAD; then
  report FAIL "this branch does not contain our starting commit $UPSTREAM_START; the license and change checks did not run"
elif ! git merge-base --is-ancestor "$UPSTREAM_NOW" HEAD && ! git merge-base --is-ancestor "$UPSTREAM_NOW" MERGE_HEAD 2>/dev/null; then
  report FAIL "this branch does not contain UPSTREAM_NOW $UPSTREAM_NOW; the license and change checks did not run"
else
  report PASS "carries $UPSTREAM_REPO at $(git log -1 --format='%h (%cs)' "$UPSTREAM_NOW")"
  check_licenses
  check_changes
fi
check_guards
check_ascii
check_headers
check_lua_names

echo "Total: $FAILS FAIL, $WARNS WARN"
[ "$FAILS" -eq 0 ]

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-24 - 1.0.0: First version, after the script of another of our forks.
# 2026-12-25 - 1.0.1: For Pioneer: origin is on GitHub, our branch is master, guards for cs01 and cs02.
# 2026-12-25 - 1.0.2: wiki/ is a folder of ours, so it needs no change set.
# 2026-12-25 - 1.1.0: Guards for cs04 and cs05.
# 2026-12-26 - 1.2.0: Guards for cs03.
# 2026-12-26 - 1.2.1: business-brain/ is a folder of ours, so it needs no change set.
# 2026-12-26 - 1.2.2: A guard for the save block of cs03.
# 2026-12-26 - 1.3.0: Guards for cs07.
# 2026-12-26 - 1.4.0: Guards for cs08 and cs09.
# 2026-12-26 - 1.5.0: Guards for cs11.
# 2026-12-28 - 1.6.0: Guards for cs12.
# 2026-12-28 - 1.7.0: Guards for cs14.
# 2026-12-28 - 1.8.0: Guards for cs15.
# 2026-12-28 - 1.9.0: Guards for cs17, from master, and cs18.
# 2026-12-28 - 1.10.0: Guards for cs16.
# 2026-12-28 - 1.11.0: Guards for cs19.
# 2026-12-28 - 1.12.0: Guard for cs24.
# 2026-12-28 - 1.13.0: Guards for cs23.
# 2026-12-28 - 1.14.0: Guards for cs21.
# 2026-12-28 - 1.15.0: Guard for cs22.
# 2026-12-28 - 1.16.0: Guards for cs25.
# 2026-12-29 - 1.17.0: Guards for cs27.
# 2026-12-29 - 1.18.0: Guards for cs32.
# 2026-12-29 - 1.19.0: Guard for cs36.
# 2026-12-29 - 1.20.0: Guard for cs39.
# 2026-12-29 - 1.21.0: Guards for cs38.
# 2026-12-29 - 1.22.0: Guards for cs37.
# 2026-12-29 - 1.23.0: Guards for cs29 and cs30.
# 2026-12-29 - 1.24.0: Guard for cs41.
# 2026-12-29 - 1.25.0: Guards for cs42.
# 2026-12-29 - 1.26.0: Guard for cs47.
# 2026-12-29 - 1.27.0: Guards for the message boxes of cs05.
# 2026-12-30 - 1.28.0: Guards for cs51. Its folder of generated models is not checked file by file.
# 2026-12-30 - 1.29.0: Guard for the escape pod's thruster place.
# 2026-12-30 - 1.31.0: Guards for cs52.
# 2026-12-30 - 1.32.0: Guards for cs54.
# 2026-12-30 - 1.34.0: Guards for cs56.
# 2026-12-30 - 1.35.0: Guards for cs57.
# 2026-12-30 - 1.39.0: Guard for cs63.
# 2026-12-30 - 1.40.0: Guards for cs72.
# 2026-12-30 - 1.36.0: Guards for cs58.
# 2026-12-30 - 1.37.0: Guards for cs74.
# 2026-12-30 - 1.38.0: Guards for cs62.
# 2026-12-30 - 1.37.0: Guards for cs53.
# 2026-12-31 - 1.41.0: Guards for cs80.
# 2026-12-31 - 1.42.0: Guards for cs81.
# 2026-12-31 - 1.43.0: Guards for cs82.
# 2026-12-31 - 1.44.0: Guards for cs79.
# 2026-12-31 - 1.45.0: Guards for cs84.
# 2026-12-31 - 1.46.0: Guards for cs85.
# 2026-12-31 - 1.47.0: Guard for cs86.
# 2026-12-31 - 1.48.0: The headers of the Markdown files must be YAML.
# 2027-01-01 - 1.49.0: Guards for cs88.
# 2027-01-01 - 1.50.0: Guards for cs55.
# 2027-01-01 - 1.51.0: Guards for cs76.
# 2027-01-01 - 1.52.0: Guards for cs77. Its folder of generated files is not checked file by file.
# 2027-01-01 - 1.53.0: Guards for cs93, and a warning when a script is close to 200 local names.
# 2027-01-01 - 1.54.0: Guard for B-422.
# 2027-01-01 - 1.54.1: The guard against time that jumps up and down follows B-428.
# 2027-01-01 - 1.55.0: Guards for cs87.
# 2027-01-01 - 1.56.0: Guards for cs94.
# 2027-01-01 - 1.57.0: Guards for cs95.
# 2027-01-01 - 1.58.0: Guards for cs96, and those of cs14 and cs54 follow the lines to object-data.lua.
# 2027-01-01 - 1.59.0: Guards for cs97.
# 2027-01-01 - 1.60.0: Guard for B-434.
# 2027-01-01 - 1.61.0: Guards for cs98.
#-------------------------------------------------------------------------------------/
