---
name: other-repositories
description: Pioneer's other repositories on GitHub -- what each one is, whether we use it, and its license. Read it before taking a file or text from one of them.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# Pioneer's other repositories

**What this is.** The other public repositories of the project [pioneerspacesim](https://github.com/pioneerspacesim) on GitHub, as they were on
2026-12-29. **What this is not:** the game itself, which is [pioneerspacesim/pioneer](https://github.com/pioneerspacesim/pioneer), the one that we carry.

**In short:** we use none of them today. The library repository matters when we make a Windows version.

## 1. The list

| Repository | What it is | Last change | Do we use it? | License |
| --- | --- | --- | --- | --- |
| [pioneer-thirdparty](https://github.com/pioneerspacesim/pioneer-thirdparty) | The libraries that the game needs, as source code, and ready-made files for Windows (sec. 2) | 2026-06 | **No.** Our Mac build gets its libraries elsewhere | Each library has its own. Not reviewed yet |
| [pioneer-assets](https://github.com/pioneerspacesim/pioneer-assets) | The artists' source files for ships, stations, buildings, weapons, icons and music (Blender, SVG, PSD and others) | 2018-08 | **No.** The game has the finished versions | **None stated.** Ask before any use (sec. 3) |
| [pioneer-developer-docs](https://github.com/pioneerspacesim/pioneer-developer-docs) | The source of [dev.pioneerspacesim.net](https://dev.pioneerspacesim.net/): coding rules, how upstream makes a release, and design ideas | 2026-10 | **To read only.** The game's own README sends developers there | **None stated.** Copy no text |
| [Pioneer-Manual](https://github.com/pioneerspacesim/Pioneer-Manual) | A manual from 2011 that was never finished. One chapter is written, "Flying Your Ship" | 2011-10 | **No.** [Our copy of the wiki's manual](../wiki/manual.md) is newer (2024) | GNU FDL 1.3. The wiki is CC BY-SA 3.0, so do not mix the texts |
| [pioneer-hugo](https://github.com/pioneerspacesim/pioneer-hugo) | The website [pioneerspacesim.net](https://pioneerspacesim.net). Hugo is a tool that makes websites from text files | 2026-06 | **No.** It is not part of the game | MIT for the theme. None stated for the rest |
| [pioneer-web](https://github.com/pioneerspacesim/pioneer-web) | An older website | 2019-01 | **No** | None stated |

## 2. The libraries: pioneer-thirdparty

- **As source code:** assimp, SDL2, SDL2_image, SDL2_net, libogg, libvorbis and libsigc++.
- **Ready-made for Windows:** most of these, and also FreeType, OpenAL and image libraries, for 32 and 64 bits.
- **Our Mac build does not use it.** [build-mac.sh](../CustomCodeBuildScripts/build-mac.sh) takes some libraries from Homebrew and builds four itself ([mac-build.md](mac-build.md) sec. 4).
  The game's switch for this repository, `USE_PIONEER_THIRDPARTY`, is off unless somebody turns it on.
- **A Windows build with Visual Studio needs it**, in a folder beside the game. [COMPILING.txt](../COMPILING.txt) explains how. In our plan Windows comes in r7 ([backlog](backlog.md), B-038).
- **Before we publish a Windows version:** review the license of each library that goes into it, as we did for the Mac
  ([third-party-notices.txt](../CustomCodeBuildScripts/mac-app/third-party-notices.txt)).

## 3. Before you take anything from them

1. **No license stated means no permission.** Being public on GitHub does not make a file free to use.
2. **For the art:** the finished ships and stations in our game have a license ([licenses/](../licenses/)). A source file in `pioneer-assets` may show the same ship, but nothing there says that the
   same license holds. Find out who made it first.
3. **Asking the people of Pioneer** is contact with upstream, so Chris decides that ([README.md](README.md) sec. 3).

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris asked whether we had documented `pioneer-thirdparty`). |
