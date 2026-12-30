#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/pirate-chase.sh
# Version: 1.0.0
# Changed: 2026-12-29 07:57:51 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs46 -- CustomCodeDoc/change-sets/cs46-pirate-sensors.md
#   What a pirate knows about the player, and when it loses the player. It runs
#   pirate-chase.lua with the game's own Lua, and starts no game: ships and a moon are
#   stand-ins. Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 60 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

cd "$ROOT"
LUA=contrib/lua/src
cc -w -DLUA_USE_POSIX -I"$LUA" -o "$HOME/lua" $(find "$LUA" -name 'l*.c' ! -name luac.c) -lm
"$HOME/lua" CustomCodeBuildScripts/tests/pirate-chase.lua

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version (cs46).
#-------------------------------------------------------------------------------------/
