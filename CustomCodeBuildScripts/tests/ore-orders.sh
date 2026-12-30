#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ore-orders.sh
# Version: 1.0.0
# Changed: 2026-12-29 10:22:24 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs50 -- CustomCodeDoc/change-sets/cs50-ore-orders.md
#   Orders for ore on the Bulletin Board: the offer, the answers, deliveries in parts, the date, saving, and the texts. It runs
#   ore-orders.lua with the game's own Lua, and starts no game: the stations and the hold are stand-ins.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 60 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

cd "$ROOT"
LUA=contrib/lua/src
cc -w -DLUA_USE_POSIX -I"$LUA" -o "$HOME/lua" $(find "$LUA" -name 'l*.c' ! -name luac.c) -lm
"$HOME/lua" CustomCodeBuildScripts/tests/ore-orders.lua

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs50.
#-------------------------------------------------------------------------------------/
