#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/unit.sh
# Version: 1.0.1
# Changed: 2026-12-28 07:26:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Runs the unit tests in src/test/ ten times, because an error between threads shows only
#   now and then. Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 120 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

for run in 1 2 3 4 5 6 7 8 9 10; do
  echo "== run $run of 10"
  "$ROOT/build/unittest"
done

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-25 - 1.0.0: First version (Chris: "we should have a test suite to run").
# 2026-12-28 - 1.0.1: 120 seconds, not 60. The ten runs took 57 on a busy Mac.
#-------------------------------------------------------------------------------------/
