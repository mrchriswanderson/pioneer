#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/crew-work.sh
# Version: 1.0.0
# Changed: 2026-12-30 02:55:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs73 -- CustomCodeDoc/change-sets/cs73-hull-repair-takes-time.md
#   The crew's work along a time line, with the hull repair. It runs crew-work.lua with the game's own Lua, and starts no game:
#   the clock, the ship, the hold and the people are stand-ins. So it does not show that the screen looks right.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 60 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

cd "$ROOT"
LUA=contrib/lua/src
cc -w -DLUA_USE_POSIX -I"$LUA" -o "$HOME/lua" $(find "$LUA" -name 'l*.c' ! -name luac.c) -lm
"$HOME/lua" CustomCodeBuildScripts/tests/crew-work.lua

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-30 - 1.0.0: First version, for cs73.
#-------------------------------------------------------------------------------------/
