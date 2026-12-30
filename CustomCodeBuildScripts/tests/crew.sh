#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/crew.sh
# Version: 1.2.0
# Changed: 2026-12-30 02:55:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs70 -- CustomCodeDoc/change-sets/cs70-ai-hires-crew.md
#   FORK: cs71 -- CustomCodeDoc/change-sets/cs71-crew-in-cabins.md
#   The AI copilot and the player test, hire and dismiss crew. It runs crew.lua with the game's own Lua, and starts no game:
#   the dice, the money, the station and the player are stand-ins. So it does not show that the screen looks right.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 60 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

cd "$ROOT"
LUA=contrib/lua/src
cc -w -DLUA_USE_POSIX -I"$LUA" -o "$HOME/lua" $(find "$LUA" -name 'l*.c' ! -name luac.c) -lm
"$HOME/lua" CustomCodeBuildScripts/tests/crew.lua

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs70.
# 2026-12-30 - 1.1.0: Crew in passenger cabins, for cs71.
# 2026-12-30 - 1.2.0: The AI's orders for the hull repair, and the crew page, for cs73.
#-------------------------------------------------------------------------------------/
