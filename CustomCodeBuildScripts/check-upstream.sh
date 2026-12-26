#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/check-upstream.sh
# Version: 1.0.1
# Changed: 2026-12-25 05:49:53 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   What has upstream done since the commit we carry, and would a given version merge cleanly?
#   It merges nothing and changes no file or branch. It does fetch from the 'oss' remote, which
#   updates refs/remotes/oss/ and, for a tag, adds refs/tags/upstream/<tag>.
#
#   Usage:
#     CustomCodeBuildScripts/check-upstream.sh            # the watch: new commits and tags
#     CustomCodeBuildScripts/check-upstream.sh TARGET     # can TARGET (a tag or a full commit) be merged?
#     CustomCodeBuildScripts/check-upstream.sh --help
#     CustomCodeBuildScripts/check-upstream.sh --version
#
#   Exit status: 0 done (TARGET merges cleanly), 1 TARGET has conflicts or must not be merged,
#   2 wrong usage or a missing requirement.
#   Full documentation: CustomCodeDoc/upstream-merge-and-review.md
#-------------------------------------------------------------------------------------/

set -euo pipefail

# Function usage - Print the header's Notes
usage() { awk 'NR > 2 && /^#-+\/$/ { exit } found { sub(/^# ?/, ""); print } /^# Notes:/ { found = 1 }' "${BASH_SOURCE[0]}"; }

# Function version - Print the script's name and the header's version
version() { printf '%s %s\n' "$(basename "${BASH_SOURCE[0]}")" "$(sed -n 's/^# Version: //p' "${BASH_SOURCE[0]}" | head -n 1)"; }

# Function stop - Print an error and end with the given exit status
stop() { echo "[check-upstream] Error: $2" >&2; exit "$1"; }

case "${1:-}" in
  -h|--help)    usage; exit 0 ;;
  -V|--version) version; exit 0 ;;
  -*)           echo "[check-upstream] Error: unknown option '$1'. Nothing was run." >&2; usage >&2; exit 2 ;;
esac
[ $# -le 1 ] || stop 2 "give one TARGET at most. Nothing was run."
TARGET_NAME=${1:-}

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"
# shellcheck source=CustomCodeBuildScripts/fork-settings.sh
. "$ROOT/CustomCodeBuildScripts/fork-settings.sh"

[ "$(git remote get-url oss 2>/dev/null || true)" = "$UPSTREAM_URL" ] \
  || stop 2 "the 'oss' remote is not $UPSTREAM_URL. Add it: CustomCodeDoc/upstream-merge-and-review.md sec. 2"
[ "$(git remote get-url --push oss)" = DISABLE ] \
  || stop 2 "oss can be pushed to. Run: git remote set-url --push oss DISABLE"

git fetch -q --no-tags oss "+refs/heads/$UPSTREAM_BRANCH:refs/remotes/oss/$UPSTREAM_BRANCH"
TIP="refs/remotes/oss/$UPSTREAM_BRANCH"

# Function watch - Show what upstream did after the commit we carry
watch() {
  echo "We carry: $(git log -1 --format='%h %cs %s' "$UPSTREAM_NOW")"
  echo "Upstream: $(git log -1 --format='%h %cs %s' "$TIP")"
  echo "Commits since, merges not counted: $(git rev-list --count --no-merges "$UPSTREAM_NOW..$TIP")"
  git log --no-merges -n 30 --format='  %h %cs %s' "$UPSTREAM_NOW..$TIP"
  echo "Newest version tags upstream:"
  # A release of Pioneer is a tag with its date, such as 20260907.
  git ls-remote --refs --tags oss '20[0-9]*' | sed 's#.*refs/tags/##' | sort | tail -n 6 | sed 's/^/  /'
}

# Function next_branch - Print the merge branch name with today's next free letter
next_branch() {
  local day letter
  day=$(TZ=America/Los_Angeles date +%Y%m%d)
  local last=""
  for letter in a b c d e f g h i j k l m n o p q r s t u v w x y z; do
    if git show-ref --quiet "refs/heads/upstream-merge/$day$letter" "refs/remotes/origin/upstream-merge/$day$letter" \
      "refs/tags/pre-merge-backup-upstream-merge-$day$letter" "refs/tags/branch/upstream-merge/$day$letter"; then last=$letter; fi
  done
  [ "$last" != z ] || stop 1 "today's letters are used up; ask the operator"
  if [ -z "$last" ]; then letter=a; else letter=$(printf '%s' "$last" | tr 'a-y' 'b-z'); fi
  printf 'upstream-merge/%s%s\n' "$day" "$letter"
}

# Function check_target - Check that TARGET is safe to merge, then preview the merge
check_target() {
  local target branch files status
  if [[ "$TARGET_NAME" =~ ^[0-9a-f]{40}$ ]]; then
    target=$TARGET_NAME
    git cat-file -e "$target^{commit}" 2>/dev/null || stop 2 "commit $target is not on upstream's $UPSTREAM_BRANCH"
  else
    git check-ref-format "refs/tags/$TARGET_NAME" || stop 2 "'$TARGET_NAME' is not a tag name or a full commit"
    # No "+": git refuses when upstream moved a tag that we already have.
    git fetch -q --no-tags oss "refs/tags/$TARGET_NAME:refs/tags/upstream/$TARGET_NAME" \
      || stop 1 "upstream has no tag $TARGET_NAME, or it moved the tag since we fetched it"
    target=$(git rev-parse "refs/tags/upstream/$TARGET_NAME^{commit}")
    case "$TARGET_NAME" in *-*) echo "Note: $TARGET_NAME is a pre-release." ;; esac
  fi
  echo "Target: $TARGET_NAME = $(git log -1 --format='%H %cs %s' "$target")"

  if git merge-base --is-ancestor "$target" HEAD; then echo "Already in this branch: nothing to merge."; return 0; fi
  if ! git merge-base --is-ancestor "$target" "$TIP"; then
    echo "Commits on the target that upstream's $UPSTREAM_BRANCH does not have:"
    git log --no-merges --format='  %h %cs %s' "$TIP..$target"
    stop 1 "the target is on a side branch of upstream, not on $UPSTREAM_BRANCH. The operator decides"
  fi
  git merge-base --is-ancestor "$UPSTREAM_NOW" "$target" || stop 1 "the target is older than the upstream commit we carry"

  echo "Commits to take, merges not counted: $(git rev-list --count --no-merges "$UPSTREAM_NOW..$target")"
  git diff --shortstat "$UPSTREAM_NOW" "$target"
  echo "Read these first (licenses, agent instructions, build and dependency settings):"
  git diff --name-status "$UPSTREAM_NOW" "$target" -- ':(icase,glob)**/LICENSE*' ':(icase,glob)**/NOTICE*' licenses \
    ':(glob)**/CLAUDE.md' ':(glob)**/AGENTS.md' .claude .codex .agents ':(glob)**/CMakeLists.txt' cmake CMakePresets.json \
    contrib scripts bootstrap | sed 's/^/  /'

  status=0
  files=$(git -c merge.renameLimit=30000 merge-tree --write-tree --name-only --no-messages HEAD "$target") || status=$?
  case "$status" in
    0) echo "Merge preview: clean" ;;
    1) echo "Merge preview: conflicts in"; printf '%s\n' "$files" | sed '1d; s/^/  /' ;;
    *) stop 2 "the merge preview needs git 2.38 or newer; this is $(git --version)" ;;
  esac
  branch=$(next_branch)
  echo "Branch for the merge: $branch"
  return "$status"
}

if [ -z "$TARGET_NAME" ]; then watch; else check_target; fi

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-24 - 1.0.0: First version, from the commands in the merge guide of another of our forks.
# 2026-12-25 - 1.0.1: For Pioneer: tags are dates, and the build files are those of CMake.
#-------------------------------------------------------------------------------------/
