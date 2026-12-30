#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/package-mac-app.sh
# Version: 1.5.0
# Changed: 2026-12-30 06:20:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Packs the compiled game as out/Pioneer.app, which starts with a double-click.
#   Run build-mac.sh first. This script compiles nothing and changes no source file.
#
#   The app holds its own copy of the game, the libraries and data/. Later changes in
#   the repository do not reach it until this script runs again, which replaces the
#   app. It can be moved to another folder. Saved games are not in it: they are in
#   ~/Library/Application Support/Pioneer, the same as for build/pioneer.
#
#   It has no Apple developer signature. On the Mac that built it, it opens as usual. On
#   another Mac it opens only after the steps in mac-app/read-me-first.txt.
#
#   --release also makes the downloads for the Releases page: out/Pioneer-<tag>-mac-*.zip,
#   and out/Pioneer-copilot-<tag>.zip if there is a copilot/ folder. <tag> is the tag of
#   the commit, or its short number if it has none. It stops unless everything is committed and the game was built from that commit,
#   because the license asks for the exact source of what we publish. It uploads nothing.
#
#   Usage:
#     CustomCodeBuildScripts/package-mac-app.sh             # out/Pioneer.app
#     TEST_NUMBER=2 CustomCodeBuildScripts/package-mac-app.sh   # shows "r3.2 test 2" on the screen
#     CustomCodeBuildScripts/package-mac-app.sh --release   # and the zip file
#     CustomCodeBuildScripts/package-mac-app.sh --help
#     CustomCodeBuildScripts/package-mac-app.sh --version
#
#   Exit status: 0 packed, 1 a step failed, 2 wrong usage (nothing was run).
#   Full documentation: CustomCodeDoc/mac-build.md
#-------------------------------------------------------------------------------------/

set -euo pipefail

# Function usage - Print the header's Notes
usage() { awk 'NR > 2 && /^#-+\/$/ { exit } found { sub(/^# ?/, ""); print } /^# Notes:/ { found = 1 }' "${BASH_SOURCE[0]}"; }

# Function version - Print the script's name and the header's version
version() { printf '%s %s\n' "$(basename "${BASH_SOURCE[0]}")" "$(sed -n 's/^# Version: //p' "${BASH_SOURCE[0]}" | head -n 1)"; }

RELEASE=false
case "${1:-}" in
  "")           ;;
  -h|--help)    usage; exit 0 ;;
  -V|--version) version; exit 0 ;;
  --release)    RELEASE=true ;;
  *)            echo "[package-mac-app] Error: unknown option '$1'. Nothing was run." >&2; usage >&2; exit 2 ;;
esac

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
GAME="$ROOT/build/pioneer"
PARTS="$ROOT/CustomCodeBuildScripts/mac-app"
APP="$ROOT/out/Pioneer.app"
# Packed here first, so that a failed step leaves the old app as it was.
WORK="$ROOT/out/app-work"
CONTENTS="$WORK/Pioneer.app/Contents"
LIBRARIES="$CONTENTS/Frameworks"

# Function info - Print a progress line
info() { echo "[package-mac-app] Info: $*"; }

# Function warn - Print a warning
warn() { echo "[package-mac-app] Warning: $*" >&2; }

# Function fail - Print an error and stop
fail() { echo "[package-mac-app] Error: $*" >&2; exit 1; }

# Function check_start - Stop early when the game is not built or the app is open
check_start() {
  [ "$(uname -s)" = Darwin ] || fail "this script is for a Mac."
  [ -x "$GAME" ] || fail "there is no build/pioneer. Run CustomCodeBuildScripts/build-mac.sh first."
  if pgrep -f "$APP/Contents/MacOS/" >/dev/null; then fail "Pioneer.app is open. Quit the game and try again."; fi
  if [ -n "$(find "$ROOT/src" "$ROOT/data/shaders" -type f -newer "$GAME" | head -n 1)" ]; then
    warn "some source files are newer than build/pioneer. Run build-mac.sh first to include them."
  fi
}

# Function check_release - Stop unless the build is exactly one commit
check_release() {
  local built commit
  [ -z "$(git -C "$ROOT" status --porcelain)" ] || fail "there are changes that are not committed. A release needs none."
  built=$(sed -n 's/^#define PIONEER_EXTRAVERSION "\(.*\)"$/\1/p' "$ROOT/build/buildopts.h")
  commit=$(git -C "$ROOT" rev-parse HEAD)
  case "$commit" in
    "${built:-none}"*) ;;
    *) fail "build/pioneer is from commit '$built', not $commit. Run build-mac.sh again." ;;
  esac
  [ -z "$(find "$ROOT/src" -type f -newer "$GAME" | head -n 1)" ] || fail "src/ is newer than build/pioneer. Run build-mac.sh again."
}

# Function outside_libraries - List the libraries of a file that do not come with macOS
outside_libraries() {
  # The first line is the file's own name. A library also lists itself, which is harmless.
  otool -L "$1" | awk 'NR > 1 { print $1 }' | grep -vE '^(/usr/lib/|/System/|@)' || true
}

# Function copy_libraries - Copy what a file needs into the app, and point the file there
copy_libraries() {
  local file=$1 library name
  for library in $(outside_libraries "$file"); do
    name=$(basename "$library")
    if [ ! -f "$LIBRARIES/$name" ]; then
      cp -L "$library" "$LIBRARIES/$name"
      chmod u+w "$LIBRARIES/$name"
      install_name_tool -id "@rpath/$name" "$LIBRARIES/$name" 2>/dev/null
      copy_libraries "$LIBRARIES/$name"
    fi
    install_name_tool -change "$library" "@rpath/$name" "$file" 2>/dev/null
  done
}

# Function add_game - Copy the game with its libraries, and sign them again
add_game() {
  local old_path file sdl3
  info "copying the game and its libraries"
  cp "$GAME" "$CONTENTS/MacOS/pioneer"
  copy_libraries "$CONTENTS/MacOS/pioneer"
  # sdl2-compat opens SDL3 while it runs, so otool does not list it. It looks for this name.
  sdl3="$(pkg-config --variable=libdir sdl3)/libSDL3.0.dylib"
  cp -L "$sdl3" "$LIBRARIES/libSDL3.dylib"
  chmod u+w "$LIBRARIES/libSDL3.dylib"
  install_name_tool -id "@rpath/libSDL3.dylib" "$LIBRARIES/libSDL3.dylib" 2>/dev/null
  copy_libraries "$LIBRARIES/libSDL3.dylib"
  otool -l "$GAME" | awk '/LC_RPATH/ { found = 1 } found && $1 == "path" { print $2; found = 0 }' |
    while read -r old_path; do
      install_name_tool -delete_rpath "$old_path" "$CONTENTS/MacOS/pioneer" 2>/dev/null
    done
  install_name_tool -add_rpath "@executable_path/../Frameworks" "$CONTENTS/MacOS/pioneer" 2>/dev/null
  # Debug entries name the folders of the Mac that built it.
  strip -S "$CONTENTS/MacOS/pioneer" 2>/dev/null
  # The changes above break the signatures, and Apple Silicon stops a file with a broken one.
  for file in "$LIBRARIES"/*.dylib "$CONTENTS/MacOS/pioneer"; do
    codesign --force --sign - "$file" 2>/dev/null || fail "could not sign $file"
    [ -z "$(outside_libraries "$file")" ] || fail "$file still needs a library outside the app."
  done
}

# Function add_launcher - Compile the small program that macOS starts
add_launcher() {
  c++ -x c -std=c11 -O2 -Wall -Wextra -o "$CONTENTS/MacOS/start-pioneer" "$PARTS/start-pioneer.c"
}

# Function add_licenses - Copy the license texts and credits, and name the source commit
add_licenses() {
  local folder="$CONTENTS/Resources/licenses" sources="$ROOT/out/deps-src"
  cp -R "$ROOT/licenses" "$folder"
  cp "$ROOT/AUTHORS.txt" "$PARTS/third-party-notices.txt" "$folder/"
  cp "$sources/assimp/LICENSE" "$folder/library-assimp.txt"
  cp "$sources/freetype/docs/FTL.TXT" "$folder/library-freetype.txt"
  cp "$sources/SDL2_image/LICENSE.txt" "$folder/library-SDL2_image.txt"
  cp "$sources"/libsigc++-*/COPYING "$folder/library-libsigcpp.txt"
  cp "$(pkg-config --variable=prefix ogg)/COPYING" "$folder/library-libogg.txt"
  cp "$(pkg-config --variable=prefix vorbisfile)/COPYING" "$folder/library-libvorbis.txt"
  cp "$(pkg-config --variable=prefix sdl2)/LICENSE.txt" "$folder/library-sdl2-compat.txt"
  cp "$(pkg-config --variable=prefix sdl3)/LICENSE.txt" "$folder/library-SDL3.txt"
  git -C "$ROOT" rev-parse HEAD > "$folder/commit.txt"
}

# Function lowest_macos - Print the oldest macOS that every program and library in the app runs on
lowest_macos() {
  local file
  for file in "$LIBRARIES"/*.dylib "$CONTENTS"/MacOS/*; do
    vtool -show-build "$file" | awk '$1 == "minos" { print $2 }'
  done | sort -t . -k 1,1n -k 2,2n | tail -n 1
}

# Function add_icon - Make the app's icon from the pictures in the repository
add_icon() {
  local pictures="$ROOT/application-icon/pngs" icons="$WORK/pioneer.iconset" size
  mkdir "$icons"
  for size in 16 32 128 256; do
    cp "$pictures/pioneer-${size}x${size}.png" "$icons/icon_${size}x${size}.png"
  done
  for size in 16 32 128; do
    cp "$pictures/pioneer-$((size * 2))x$((size * 2)).png" "$icons/icon_${size}x${size}@2x.png"
  done
  iconutil -c icns -o "$CONTENTS/Resources/pioneer.icns" "$icons"
}

# Function add_info - Write the file that describes the app to macOS
add_info() {
  local game_version
  game_version=$(sed -n 's/^#define PIONEER_VERSION "\(.*\)"$/\1/p' "$ROOT/build/buildopts.h")
  [ -n "$game_version" ] || fail "there is no version in build/buildopts.h. Run build-mac.sh again."
  cat > "$CONTENTS/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>start-pioneer</string>
  <key>CFBundleIconFile</key><string>pioneer</string>
  <key>CFBundleIdentifier</key><string>io.github.mrchriswanderson.pioneer</string>
  <key>CFBundleName</key><string>Pioneer</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$game_version</string>
  <key>CFBundleVersion</key><string>${game_version%%-*}</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.simulation-games</string>
  <key>LSMinimumSystemVersion</key><string>$(lowest_macos)</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
  plutil -lint -s "$CONTENTS/Info.plist"
}

# Function add_data - Copy the game's data
add_data() {
  info "copying data/"
  # -c shares the disk space with the original until one of them changes.
  cp -cR "$ROOT/data" "$CONTENTS/Resources/data" 2>/dev/null || {
    rm -rf "$CONTENTS/Resources/data"
    cp -R "$ROOT/data" "$CONTENTS/Resources/data"
  }
}

# Function add_version - Write the release and the commit, which the game shows on the screen
add_version() {
  local FORK_RELEASE release commit
  # shellcheck source=fork-settings.sh
  . "$ROOT/CustomCodeBuildScripts/fork-settings.sh"
  release=$FORK_RELEASE
  commit=$(git -C "$ROOT" rev-parse --short=9 HEAD)
  if [ -n "$(git -C "$ROOT" status --porcelain)" ]; then
    commit="$commit+" # changes that are in no commit
  else
    release=$(git -C "$ROOT" describe --tags --exact-match HEAD 2>/dev/null) || release=$FORK_RELEASE
  fi
  # A copy for Chris to try: TEST_NUMBER=2 makes "r3.2 test 2" of "r3.2-dev". A tagged release keeps its own name
  if [ -n "${TEST_NUMBER:-}" ] && [ "$release" = "$FORK_RELEASE" ]; then
    release="${FORK_RELEASE%-dev} test $TEST_NUMBER"
  fi
  printf '{ "version": "%s %s" }\n' "$release" "$commit" > "$CONTENTS/Resources/data/fork-version.json"
}

# Function sign_app - Seal the whole app, so that macOS can see that nothing is missing or changed
sign_app() {
  info "signing the app"
  codesign --force --sign - "$WORK/Pioneer.app" 2>/dev/null || fail "could not sign the app."
  codesign --verify --deep --strict "$WORK/Pioneer.app" || fail "the signature of the app is not valid."
}

# Function release_name - Print the tag of this commit, or its short number
release_name() {
  git -C "$ROOT" describe --tags --exact-match HEAD 2>/dev/null || git -C "$ROOT" rev-parse --short=9 HEAD
}

# Function make_checksum - Write the checksum of a download beside it
make_checksum() { (cd "$ROOT/out" && shasum -a 256 "$1" | tee "$1.sha256"); }

# Function make_copilot_zip - Pack the committed files of copilot/ and of the captain's handbook, with the licenses
make_copilot_zip() {
  local name folder
  [ -d "$ROOT/copilot" ] || return 0
  name="Pioneer-copilot-$(release_name)"
  info "making $name.zip"
  # git archive takes only committed files, so node_modules/ and local settings stay out.
  folder="$WORK/$name"
  mkdir -p "$folder/business-brain" "$folder/licenses"
  git -C "$ROOT" archive HEAD:copilot | tar -x -C "$folder"
  git -C "$ROOT" archive HEAD:business-brain | tar -x -C "$folder/business-brain"
  rm -rf "$folder/business-brain/guides/videos"
  cp "$ROOT/licenses/GPL-3.txt" "$ROOT/licenses/CC-BY-SA-3.0.txt" "$folder/licenses/"
  rm -f "$ROOT/out/$name.zip"
  ditto -c -k --norsrc --noextattr --noqtn --noacl --keepParent "$folder" "$ROOT/out/$name.zip"
  make_checksum "$name.zip"
}

# Function make_zip - Pack the app, the read-me and the licenses for download
make_zip() {
  local name folder
  name="Pioneer-$(release_name)-mac-$(uname -m)"
  folder="$WORK/$name"
  info "making $name.zip"
  mkdir "$folder"
  cp -cR "$APP" "$folder/" 2>/dev/null || cp -R "$APP" "$folder/"
  cp "$PARTS/read-me-first.txt" "$folder/Read me first.txt"
  cp -R "$APP/Contents/Resources/licenses" "$folder/licenses"
  rm -f "$ROOT/out/$name.zip"
  # No extra attributes: they hold details of this Mac, and other unzip programs turn them into files.
  ditto -c -k --norsrc --noextattr --noqtn --noacl --keepParent "$folder" "$ROOT/out/$name.zip"
  make_checksum "$name.zip"
}

check_start
if [ "$RELEASE" = true ]; then check_release; fi
rm -rf "$WORK"
mkdir -p "$CONTENTS/MacOS" "$CONTENTS/Resources" "$LIBRARIES"
add_game
add_launcher
add_icon
add_info
add_licenses
add_data
add_version
sign_app
"$CONTENTS/MacOS/start-pioneer" -v >/dev/null || fail "the packed game does not start."
rm -rf "$APP"
mv "$WORK/Pioneer.app" "$APP"
if [ "$RELEASE" = true ]; then make_zip; make_copilot_zip; fi
rm -rf "$WORK"
info "done. Double-click $APP"

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-25 - 1.0.0: First version (Chris: an app to click instead of the Terminal).
# 2026-12-25 - 1.1.0: --release makes the download. The app has the license texts and a full
#                      signature, and the launcher is compiled (Chris: a release for the Mac).
# 2026-12-26 - 1.2.0: --release names the downloads after the tag, and packs the AI copilot
#                      as a second download (Chris: publish r1).
# 2026-12-26 - 1.3.0: Writes the release and the commit for the screen (Chris: always know
#                      what we are running).
# 2026-12-26 - 1.4.0: The copilot's download has the handbook for AI captains in it (Chris:
#                      a wiki for the people who set up the AI).
# 2026-12-30 - 1.5.0: TEST_NUMBER, so that Chris can tell the test copies apart.
#-------------------------------------------------------------------------------------/
