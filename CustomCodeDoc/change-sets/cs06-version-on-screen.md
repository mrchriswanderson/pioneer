---
name: cs06-version-on-screen
description: Change set cs06 -- the release and the commit of the running game, always visible on the screen.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# cs06: the version on the screen

| | |
| --- | --- |
| **Change set** | cs06 |
| **Work item** | B-074 |
| **Status** | `COMMITTED` |
| **Touches** | New: `data/modules/ForkVersion.lua`. Ours: `CustomCodeBuildScripts/package-mac-app.sh`, `CustomCodeBuildScripts/fork-settings.sh` |

## 1. Why (Chris, 2026-12-26)

"Let us put the version somewhere on the screen so we alway know what we are running." Several copies of the game are on one Mac, and
upstream's own version in the main menu is the same in all of them that were built from the same commit.

## 2. The design

- A small line in the top right corner, in the main menu and in flight, such as `r2-dev 9b4f792ab`.
- **A `+` at the end** means that the app was packed with changes that are in no commit.
- `package-mac-app.sh` writes it to `data/fork-version.json` inside the app, never into the repository. The name is the tag of the commit, or
  `FORK_RELEASE` in `fork-settings.sh` when it has none. **Change `FORK_RELEASE` when work on the next release begins.**
- `build/pioneer`, started from the repository, has no such file. It then says "not packed" and upstream's version.

## 3. Tests

Seen in the packed app on a Mac, in the main menu and in flight.

## History

| When | What |
| --- | --- |
| 2026-12-26 | First version. |
