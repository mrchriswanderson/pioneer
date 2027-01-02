#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/fork-settings.sh
# Version: 1.5.0
# Changed: 2027-01-01 06:35:00 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   What differs between our forks: where upstream is and which upstream commit we carry.
#   verify-fork.sh and check-upstream.sh read this file; it does nothing when run by itself.
#   Those two scripts came from our other forks. The differences are in their change logs.
#
#   At every upstream merge, set UPSTREAM_NOW to the full commit that was merged.
#   Never change UPSTREAM_START.
#-------------------------------------------------------------------------------------/
# shellcheck disable=SC2034  # read by the scripts that load this file

FORK_REPO="mrchriswanderson/pioneer"
UPSTREAM_REPO="pioneerspacesim/pioneer"
UPSTREAM_URL="https://github.com/pioneerspacesim/pioneer.git"
UPSTREAM_BRANCH="master"

# The release that is being built. The game shows it on the screen, with the commit. At a release tag it shows the tag.
FORK_RELEASE="r3.2.1-dev"

# The upstream commit this fork started from, and the one master carries now.
UPSTREAM_START="5aa96504b9c53cd2d27684506f6bbc3e896ef10c"
UPSTREAM_NOW="5aa96504b9c53cd2d27684506f6bbc3e896ef10c"

# Kept exactly as upstream has them.
LICENSE_FILES="AUTHORS.txt licenses/GPL-3.txt licenses/CC-BY-SA-3.0.txt licenses/SIL-1.1.txt licenses/DejaVu-license.txt"

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-25 - 1.0.0: First version, from our other forks (Chris: "as we have done with other forked projects").
# 2026-12-26 - 1.1.0: FORK_RELEASE, for the version on the screen (Chris).
# 2026-12-29 - 1.2.0: r3-dev, because master carries r3 now.
# 2026-12-29 - 1.3.0: r3.1-dev, because r3 is published.
# 2026-12-30 - 1.4.0: r3.2-dev, because r3.1 is published.
# 2027-01-01 - 1.5.0: r3.2.1-dev, a small release with one repair (Chris).
#-------------------------------------------------------------------------------------/
