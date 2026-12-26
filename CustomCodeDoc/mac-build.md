---
name: mac-build
description: How to compile Pioneer from source on a Mac with Apple Silicon, what the script does and how to check the result.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# Compile on a Mac

**What this is.** The steps to compile the game on a Mac, as run on 2026-12-25. **What this is not:** how the game
runs on a Mac's OpenGL; that is in [cs02](change-sets/cs02-mac-opengl41.md).

| | |
| --- | --- |
| **Run on** | MacBook with an M5, macOS 26.6.2, Apple clang 17.0.0, cmake 4.4.3, ninja 1.13.2 |
| **Time** | About 45 seconds for the game, and about a minute more for the libraries the first time |

## 1. What the Mac needs

Apple's Command Line Tools, and from Homebrew: `cmake`, `ninja`, `pkgconf`, `sdl2-compat` and `libvorbis`. The script
checks for them and stops with the name of the first one that is missing.

## 2. Build

```bash
CustomCodeBuildScripts/build-mac.sh
```

Expected at the end: `[build-mac] Info: done.` It makes `build/pioneer`, `build/editor`, `build/modelcompiler`,
`build/savegamedump` and `build/unittest`. After a change in the code, `cmake --build build` compiles only what changed.

## 3. Check

```bash
build/unittest
build/pioneer -v
```

Expected: `Status: SUCCESS!` with 11 test cases, and `pioneer 20260907-dev`. Then start the game from the repository root:
`build/pioneer`. Run one copy at a time: a second one warns that the headtracking port 4242 is in use.

All tests with one command: [testing.md](testing.md).

## 4. The libraries

Upstream's instructions use Homebrew for all libraries. Four were missing on the Mac used here. The script builds those four in `out/`, each at an exact version:

| Library | Version | Published | License |
| --- | --- | --- | --- |
| freetype | 2.15.0 | 2026-10-11 | FreeType License or GPL-2.0 |
| assimp | 6.0.6 | 2026-11-09 | BSD-3-Clause |
| SDL2_image | 2.8.12 | 2026-05-01 | zlib |
| libsigc++ | 2.12.2 | 2026-05-17 | LGPL-2.1 or later |

They stay in `out/`, so nothing of them is published with this repository.

`OpenAL` is off, because Apple's version lacks the header that Pioneer wants. The sound then goes through SDL.

To start again from nothing, delete `out/` and `build/`.

## 5. An app to double-click, and a release

1. Pack the app. It takes about 10 seconds:

   ```bash
   CustomCodeBuildScripts/package-mac-app.sh
   ```

   Expected at the end: `[package-mac-app] Info: done.` The app is `out/Pioneer.app`. It has its own copy of the game, so
   it can be moved, and it changes only when the script runs again.
2. For a release, commit and tag first, because the downloads are named after the tag. Then build, and pack from that commit:

   ```bash
   CustomCodeBuildScripts/build-mac.sh
   CustomCodeBuildScripts/package-mac-app.sh --release
   ```

   Expected: `out/Pioneer-<tag>-mac-arm64.zip` and `out/Pioneer-copilot-<tag>.zip`, each with its checksum beside it.
3. On GitHub, make the release from that tag. Attach the zip files, the checksums and the source archive of libsigc++ from
   `out/deps-src/`. The licenses ask for the exact source of what we publish.

The app runs on Apple Silicon with macOS 26 or newer, because the libraries from Homebrew are built for the macOS of the
Mac they are on. It has no Apple developer signature. [read-me-first.txt](../CustomCodeBuildScripts/mac-app/read-me-first.txt)
tells players how to open it.

## History

| When | What |
| --- | --- |
| 2026-12-26 | Sec. 5: downloads named after the tag, and the copilot. |
| 2026-12-25 | Sec. 5: the app and the release. |
| 2026-12-25 | First version. |
