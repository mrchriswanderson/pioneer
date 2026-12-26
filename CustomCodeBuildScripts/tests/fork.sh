#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/fork.sh
# Version: 1.0.0
# Changed: 2026-12-25 06:46:35 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Checks our changes to upstream's files: CustomCodeBuildScripts/verify-fork.sh.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 30 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

"$ROOT/CustomCodeBuildScripts/verify-fork.sh"

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-25 - 1.0.0: First version (Chris: "we should have a test suite to run").
#-------------------------------------------------------------------------------------/
