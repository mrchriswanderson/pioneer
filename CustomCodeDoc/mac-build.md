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

Expected: `Status: SUCCESS!` with 9 test cases, and `pioneer 20260907-dev`. Then start the game from the repository root:
`build/pioneer`. Run one copy at a time: a second one warns that the headtracking port 4242 is in use.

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

## History

| When | What |
| --- | --- |
| 2026-12-25 | First version. |
