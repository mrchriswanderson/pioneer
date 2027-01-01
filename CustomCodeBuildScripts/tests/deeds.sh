#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/deeds.sh
# Version: 1.0.0
# Changed: 2027-01-01 12:35:40 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs89 -- CustomCodeDoc/change-sets/cs89-deeds.md
#   The record of what the player did: how each mission ended, if the client was happy and why,
#   what is forgotten, and that an older saved game brings back the older deeds. It runs deeds.lua
#   with the game's own Lua, and starts no game: the clock, the places and the money are stand-ins.
#   The test "deeds-saved" does it in the game.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 60 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

cd "$ROOT"
LUA=contrib/lua/src
cc -w -DLUA_USE_POSIX -I"$LUA" -o "$HOME/lua" $(find "$LUA" -name 'l*.c' ! -name luac.c) -lm
"$HOME/lua" CustomCodeBuildScripts/tests/deeds.lua

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs89.
#-------------------------------------------------------------------------------------/
