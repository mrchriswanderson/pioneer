#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/loose-cargo.sh
# Version: 1.0.0
# Changed: 2026-12-29 10:12:41 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs48 -- CustomCodeDoc/change-sets/cs48-traders-drop-cargo.md
#   A trader that is hit drops a container, and the AI's order 'collect' picks loose cargo up. It runs loose-cargo.lua with
#   the game's own Lua, and starts no game: the ships and space are stand-ins. So it does not show the flight.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 60 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

cd "$ROOT"
LUA=contrib/lua/src
cc -w -DLUA_USE_POSIX -I"$LUA" -o "$HOME/lua" $(find "$LUA" -name 'l*.c' ! -name luac.c) -lm
"$HOME/lua" CustomCodeBuildScripts/tests/loose-cargo.lua

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs48.
#-------------------------------------------------------------------------------------/
