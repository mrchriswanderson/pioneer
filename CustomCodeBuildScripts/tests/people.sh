#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/people.sh
# Version: 1.0.0
# Changed: 2027-01-01 12:41:11 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs90 -- CustomCodeDoc/change-sets/cs90-people.md
#   People who remember the player: clients of story missions keep their face and home, greet by what
#   happened last, and forget slowly. A mission that follows another one comes where its client lives,
#   and begins as the first one ended. Also the list of people at a station, and the search for a
#   person (cs91), and the work of a driver, with points, ranks and a rating (cs92). It runs people.lua with the game's own Lua and the real
#   mission files, and starts no game: the world around the scripts is a stand-in.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 60 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

cd "$ROOT"
LUA=contrib/lua/src
cc -w -DLUA_USE_POSIX -I"$LUA" -o "$HOME/lua" $(find "$LUA" -name 'l*.c' ! -name luac.c) -lm
"$HOME/lua" CustomCodeBuildScripts/tests/people.lua

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2027-01-01 - 1.0.0: First version, for cs90.
#-------------------------------------------------------------------------------------/
