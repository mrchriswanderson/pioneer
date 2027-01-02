#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/lua-names.sh
# Version: 1.19.0
# Changed: 2027-01-01 05:49:33 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Finds names in our game scripts that nothing defines: a typing error, or a function that is
#   used above the line that makes it. The game notices such a name only when it runs that line,
#   and then it closes. It reads the scripts with the game's own Lua, and does not run them.
#   It also checks that the alert states our scripts compare with are ones that the game answers.
#   And it counts the local names that are in use at once. Lua allows 200 in a function or at the
#   top of a file, and does not load a file with more.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 60 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

# What Lua and the game define for every script
KNOWN="assert error getmetatable ipairs logWarning math next pairs pcall print rawequal rawget rawset require select setmetatable string table tonumber tostring type utf8 debug Vector2 Vector3 Color"

cd "$ROOT"
LUA=contrib/lua/src
cc -w -DLUA_USE_POSIX -I"$LUA" -o "$HOME/lua-names" CustomCodeBuildScripts/tests/lua-names.c \
  $(find "$LUA" -name 'l*.c' ! -name lua.c ! -name luac.c) -lm

"$HOME/lua-names" data/modules/EscapePod/*.lua data/libs/CharacterAge.lua data/libs/GoneShips.lua data/libs/ShipData.lua data/libs/SlowMoves.lua data/libs/AiLimits.lua data/pigui/modules/pictures.lua data/pigui/modules/start-options.lua data/modules/AIBridge/*.lua data/modules/Alliances/*.lua data/modules/CombatPilots/*.lua data/modules/DistressCall/*.lua data/modules/LogBook/*.lua data/modules/Masks/*.lua data/modules/PirateTypes/*.lua data/modules/Standing/*.lua data/modules/StoryMissions/*.lua data/modules/TollTakers/*.lua data/pigui/modules/find-my-ship.lua data/pigui/modules/ai-button.lua data/pigui/modules/ship-view.lua data/pigui/modules/view-keys.lua data/pigui/modules/time-info.lua data/pigui/modules/destination.lua data/pigui/modules/flight-ui/destination-line.lua data/pigui/modules/flight-ui/target-log.lua data/pigui/modules/flight-ui/autopilot-log.lua data/pigui/modules/message-list.lua data/pigui/modules/flight-ui/notices.lua data/pigui/modules/object-data.lua data/pigui/modules/object-panel.lua > "$HOME/names.txt" 2> "$HOME/counts.txt" ||
  { grep -v '^data/[^ ]*:[0-9]* [^ ]*$' "$HOME/names.txt"; echo "FAIL  a script cannot be read"; exit 1; }
UNKNOWN=$(awk -v known="$KNOWN" 'BEGIN { split(known, k, " "); for (i in k) ok[k[i]] = 1 } !($2 in ok)' "$HOME/names.txt" | sort -u)
if [ -n "$UNKNOWN" ]; then
  printf '%s\n' "$UNKNOWN"
  echo "FAIL  nothing defines these names at the line where they are used"
  exit 1
fi
echo "PASS  $(wc -l < "$HOME/names.txt" | tr -d ' ') uses of global names, all known"

# With more than 200 the file does not load, so a full one must be split before (B-333)
sort -rn "$HOME/counts.txt" | head -n 3
FULL=$(awk '$1 > 180' "$HOME/counts.txt")
if [ -n "$FULL" ]; then
  echo "FAIL  more than 180 local names at once, and Lua allows 200: split the file"
  exit 1
fi
echo "PASS  no script has more than 180 local names at once"

# A misspelled alert state is no error in Lua: the comparison is just never true
STATES=$(grep -oh "GetAlertState() *[~=]= *['\"][^'\"]*" data/modules/AIBridge/*.lua data/modules/CombatPilots/*.lua data/modules/StoryMissions/*.lua data/modules/TollTakers/*.lua |
  sed "s/.*['\"]//" | sort -u || true)
for state in $STATES; do
  grep -q "LuaPush(l, \"$state\")" src/lua/LuaPlayer.cpp || { echo "FAIL  Player:GetAlertState() never answers '$state'"; exit 1; }
done
echo "PASS  every alert state in a comparison exists"

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-26 - 1.0.0: First version, after the game closed because of such a name (B-088).
# 2026-12-28 - 1.1.0: Also the scripts of the toll taker and the pirate types.
# 2026-12-28 - 1.2.0: The alert states, after the copilot never used its ECM (B-106).
# 2026-12-28 - 1.3.0: Also the scripts of the Log Book.
# 2026-12-29 - 1.4.0: Also the button that finds the ship on the map (cs38).
# 2026-12-29 - 1.4.0: Also the script of the escape pod.
# 2026-12-29 - 1.4.0: Also the script of the ages.
# 2026-12-29 - 1.5.0: Also the script of the distress call.
# 2026-12-29 - 1.6.0: Also the script for ships that are gone (cs47).
# 2026-12-30 - 1.7.0: Also the script that says who set the speed of time (cs56).
# 2026-12-30 - 1.8.0: Also the scripts that show the destination (cs57).
# 2026-12-31 - 1.9.0: Also the script of the slow moves (cs79).
# 2026-12-30 - 1.8.0: Also the flight recorder (cs74).
# 2026-12-31 - 1.9.0: Also the pictures and the limits of the AI (cs81).
# 2026-12-31 - 1.10.0: Also the script of the slow moves (cs79).
# 2026-12-31 - 1.11.0: Also the options for the start (cs84).
# 2026-12-31 - 1.12.0: Also the script of the view keys (cs86).
# 2027-01-01 - 1.13.0: Also the button of the AI copilot (cs55).
# 2027-01-01 - 1.14.0: Also the view of ships and parts (cs76).
# 2027-01-01 - 1.15.0: Counts the local names of each function (cs93).
# 2027-01-01 - 1.16.0: Also the lines of the autopilot (cs87).
# 2027-01-01 - 1.17.0: Also the list of messages (cs94).
# 2027-01-01 - 1.18.0: Also the floating notices (cs95).
# 2027-01-01 - 1.19.0: Also the two scripts of the data panel (cs96).
#-------------------------------------------------------------------------------------/
