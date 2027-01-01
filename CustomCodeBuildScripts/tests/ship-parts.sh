#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ship-parts.sh
# Version: 1.1.1
# Changed: 2027-01-01 12:50:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs40 -- CustomCodeDoc/change-sets/cs40-ship-parts.md
#   FORK: cs45 -- CustomCodeDoc/change-sets/cs45-trade-ships.md
#   The AI copilot sees, sells, buys and swaps the parts of a ship, and trades the whole ship. It runs ship-parts.lua with
#   the game's own Lua, and starts no game: the station, the money and the player are
#   stand-ins. So it does not show that a real shop and a real ship agree.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 60 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

cd "$ROOT"
LUA=contrib/lua/src
cc -w -DLUA_USE_POSIX -I"$LUA" -o "$HOME/lua" $(find "$LUA" -name 'l*.c' ! -name luac.c) -lm
"$HOME/lua" CustomCodeBuildScripts/tests/ship-parts.lua

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-29 - 1.0.0: First version, for cs40.
# 2026-12-29 - 1.1.0: The trade of a whole ship, for cs45.
# 2027-01-01 - 1.1.1: A stand-in for the button of the AI copilot (cs55).
#-------------------------------------------------------------------------------------/
