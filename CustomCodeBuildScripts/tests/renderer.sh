#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/renderer.sh
# Version: 1.0.0
# Changed: 2026-12-25 06:46:35 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Draws near and far objects with the Mac's own graphics driver and checks the picture:
#   src/test/TestRendererGL.cpp. Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 30 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

# The shaders are read from data/ in the current folder.
cd "$ROOT"
"$ROOT/build/unittest" --no-skip --test-case="Renderer*" | tee "$HOME/result.txt"

# A name that matches no test case also ends with success.
grep -q 'test cases: *1 | *1 passed' "$HOME/result.txt"

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-25 - 1.0.0: First version (Chris: "we should have a test suite to run").
#-------------------------------------------------------------------------------------/
