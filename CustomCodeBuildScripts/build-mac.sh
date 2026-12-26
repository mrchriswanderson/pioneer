#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/build-mac.sh
# Version: 1.0.0
# Changed: 2026-12-25 06:05:02 PM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   Compiles Pioneer from source on a Mac, together with the four libraries that
#   Homebrew does not provide here: freetype, assimp, SDL2_image and libsigc++ 2.
#
#   It installs nothing on the Mac. The libraries go to out/ and the game to build/.
#   Git ignores both, so delete them to start again. A library is built only once.
#
#   It expects these on the Mac: Apple Command Line Tools, and from Homebrew cmake,
#   ninja, pkgconf, sdl2-compat and libvorbis.
#
#   Usage:
#     CustomCodeBuildScripts/build-mac.sh            # libraries, then the game
#     CustomCodeBuildScripts/build-mac.sh --deps     # only the libraries
#     CustomCodeBuildScripts/build-mac.sh --help
#     CustomCodeBuildScripts/build-mac.sh --version
#
#   Then start the game from the repository root: build/pioneer
#
#   Exit status: 0 built, 1 a step failed, 2 wrong usage (nothing was run).
#   Full documentation: CustomCodeDoc/mac-build.md
#-------------------------------------------------------------------------------------/

set -euo pipefail

# Function usage - Print the header's Notes
usage() { awk 'NR > 2 && /^#-+\/$/ { exit } found { sub(/^# ?/, ""); print } /^# Notes:/ { found = 1 }' "${BASH_SOURCE[0]}"; }

# Function version - Print the script's name and the header's version
version() { printf '%s %s\n' "$(basename "${BASH_SOURCE[0]}")" "$(sed -n 's/^# Version: //p' "${BASH_SOURCE[0]}" | head -n 1)"; }

DEPS_ONLY=false
case "${1:-}" in
  "")           ;;
  -h|--help)    usage; exit 0 ;;
  -V|--version) version; exit 0 ;;
  --deps)       DEPS_ONLY=true ;;
  *)            echo "[build-mac] Error: unknown option '$1'. Nothing was run." >&2; usage >&2; exit 2 ;;
esac

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SOURCES="$ROOT/out/deps-src"
BUILDS="$ROOT/out/deps-build"
PREFIX="$ROOT/out/deps"
VENV="$ROOT/out/venv"

# Exact versions, so that every checkout builds the same thing.
FREETYPE_COMMIT=37515cf56ba3349656049edbed89ffc6f6466f2d   # 2.15.0
ASSIMP_COMMIT=a79ff6bbce54d3e01186a918dc6374ed55317426     # 6.0.6
SDL2_IMAGE_COMMIT=12cb2e40330d256d9b1329647be8f366546d715c # 2.8.12
SIGCPP_VERSION=2.12.2
SIGCPP_SHA256=7d4cdf1e4332ebfee8085ad960075045e7763cb291b3ccf4744d7cbf08a22b75
MESON_VERSION=1.11.2 # The newest that runs on the Python 3.9 of the Command Line Tools
MESON_SHA256=7e4f6e83fec83e3eaac928e058b073c7557b282c35b6a2024cea143a39926a39

export PKG_CONFIG_PATH="$PREFIX/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"

# Function info - Print one log line
info() { echo "[build-mac] Info: $*"; }

# Function fail - Print an error and stop
fail() { echo "[build-mac] Error: $*" >&2; exit 1; }

# Function check_tools - Stop early when something from the Mac is missing
check_tools() {
  local tool module
  [ "$(uname -s)" = Darwin ] || fail "this script is for a Mac. On Linux, follow COMPILING.txt."
  for tool in c++ git curl cmake ninja pkg-config python3; do
    command -v "$tool" >/dev/null || fail "$tool is missing. See the list in --help."
  done
  for module in sdl2 vorbisfile; do
    pkg-config --exists "$module" || fail "the library $module is missing. See the list in --help."
  done
}

# Function fetch_commit - Check out one exact commit of a library
fetch_commit() {
  local name=$1 url=$2 commit=$3
  local folder="$SOURCES/$name"
  if [ "$(git -C "$folder" rev-parse HEAD 2>/dev/null)" = "$commit" ]; then return 0; fi
  info "fetching $name"
  rm -rf "$folder"
  git init -q "$folder"
  git -C "$folder" fetch -q --depth 1 "$url" "$commit"
  git -C "$folder" checkout -q --detach FETCH_HEAD
}

# Function build_with_cmake - Build one library and install it in out/deps
build_with_cmake() {
  local name=$1 commit=$2
  shift 2
  local marker="$PREFIX/.built-$name-$commit"
  if [ -f "$marker" ]; then info "$name is already built"; return 0; fi
  info "building $name"
  cmake -S "$SOURCES/$name" -B "$BUILDS/$name" -G Ninja -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_INSTALL_NAME_DIR="$PREFIX/lib" -DBUILD_SHARED_LIBS=ON "$@"
  cmake --build "$BUILDS/$name"
  cmake --install "$BUILDS/$name" >/dev/null
  touch "$marker"
}

# Function build_sigcpp - Build libsigc++, which uses meson instead of cmake
build_sigcpp() {
  local marker="$PREFIX/.built-sigcpp-$SIGCPP_VERSION"
  local archive="$SOURCES/libsigc++-$SIGCPP_VERSION.tar.xz"
  if [ -f "$marker" ]; then info "libsigc++ is already built"; return 0; fi
  info "building libsigc++"
  # The release archive, because a Git checkout lacks the generated headers.
  if [ ! -f "$archive" ]; then
    curl -fsSL -o "$archive" \
      "https://github.com/libsigcplusplus/libsigcplusplus/releases/download/$SIGCPP_VERSION/libsigc%2B%2B-$SIGCPP_VERSION.tar.xz"
  fi
  echo "$SIGCPP_SHA256  $archive" | shasum -a 256 -c - || fail "$archive is not the expected file. Delete it and try again."
  tar -xf "$archive" -C "$SOURCES"
  if [ ! -x "$VENV/bin/meson" ]; then
    python3 -m venv "$VENV"
    echo "meson==$MESON_VERSION --hash=sha256:$MESON_SHA256" > "$VENV/requirements.txt"
    "$VENV/bin/pip" --disable-pip-version-check install -q --only-binary :all: --require-hashes -r "$VENV/requirements.txt"
  fi
  rm -rf "$BUILDS/sigcpp"
  "$VENV/bin/meson" setup "$BUILDS/sigcpp" "$SOURCES/libsigc++-$SIGCPP_VERSION" \
    --prefix "$PREFIX" --libdir lib --buildtype release -Dbuild-examples=false -Dbuild-tests=false
  "$VENV/bin/meson" compile -C "$BUILDS/sigcpp"
  "$VENV/bin/meson" install -C "$BUILDS/sigcpp" >/dev/null
  touch "$marker"
}

# Function build_libraries - Fetch and build the four libraries
build_libraries() {
  mkdir -p "$SOURCES" "$BUILDS" "$PREFIX"
  fetch_commit freetype https://github.com/freetype/freetype "$FREETYPE_COMMIT"
  build_with_cmake freetype "$FREETYPE_COMMIT" -DFT_DISABLE_HARFBUZZ=ON -DFT_DISABLE_BROTLI=ON \
    -DFT_DISABLE_BZIP2=ON -DFT_DISABLE_PNG=ON
  fetch_commit assimp https://github.com/assimp/assimp "$ASSIMP_COMMIT"
  # Its own minizip, because it does not find the headers of the Homebrew one.
  build_with_cmake assimp "$ASSIMP_COMMIT" -DASSIMP_BUILD_MINIZIP=ON -DASSIMP_BUILD_TESTS=OFF \
    -DASSIMP_BUILD_ASSIMP_TOOLS=OFF -DASSIMP_BUILD_SAMPLES=OFF -DASSIMP_WARNINGS_AS_ERRORS=OFF
  fetch_commit SDL2_image https://github.com/libsdl-org/SDL_image "$SDL2_IMAGE_COMMIT"
  build_with_cmake SDL2_image "$SDL2_IMAGE_COMMIT" -DSDL2IMAGE_VENDORED=OFF -DSDL2IMAGE_BACKEND_STB=ON \
    -DSDL2IMAGE_SAMPLES=OFF -DSDL2IMAGE_TESTS=OFF -DSDL2IMAGE_AVIF=OFF -DSDL2IMAGE_JXL=OFF \
    -DSDL2IMAGE_TIF=OFF -DSDL2IMAGE_WEBP=OFF
  build_sigcpp
}

# Function build_game - Configure and compile Pioneer
build_game() {
  info "building Pioneer"
  # No OpenAL: Apple's has no AL/al.h. The sound then goes through SDL.
  cmake -S "$ROOT" -B "$ROOT/build" -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_EXPORT_COMPILE_COMMANDS=ON -DCMAKE_PREFIX_PATH="$PREFIX" -DBUILD_WITH_OPENAL=OFF
  cmake --build "$ROOT/build"
}

check_tools
build_libraries
if [ "$DEPS_ONLY" = true ]; then info "the libraries are in $PREFIX"; exit 0; fi
build_game
info "done. Start the game from the repository root with: build/pioneer"

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-25 - 1.0.0: First version (Chris: set up the environment to compile on the Mac).
#-------------------------------------------------------------------------------------/
