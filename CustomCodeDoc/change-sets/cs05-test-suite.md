---
name: cs05-test-suite
description: Change set cs05 -- what the test suite needs in the code, a hidden game window and a test that draws. Read it before you change the start of the game or the tests.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# cs05: the test suite

| | |
| --- | --- |
| **Change set** | cs05 |
| **Work item** | none yet |
| **Status** | `COMMITTED` |
| **Touches** | `src/Pi.cpp`, `src/main.cpp`, `src/core/Log.h`, `src/core/Log.cpp`; new: `src/test/TestRendererGL.cpp`, `src/test/TestLogBoxes.cpp`, `CustomCodeBuildScripts/tests/lua-names.c`, `CustomCodeBuildScripts/tests/lua-names.sh` |
| **Related** | [testing.md](../testing.md), [cs02](cs02-mac-opengl41.md), [cs04](cs04-task-graph-waiting.md) |

## 1. Why (Chris, 2026-12-25)

"We should have a test suite to run." Upstream has unit tests, but none that draws or starts the game, and its automatic
builds do not include a Mac.

## 2. The design

- **`HiddenWindow=1`** on the game's command line keeps its window hidden. Without it nothing changes. The
  tests need it, because a test window on the screen looks like the real game.
- **Such a game opens no message box either.** Its errors and warnings go to the log, as a line that starts with `BOX`, and the game goes on. Eight of our scripts had no guard of their own,
  and on 2026-12-29 a warning of a hidden fight showed on Chris's screen. The game does it now, so a new script cannot forget it.
- **`TestRendererGL.cpp`** draws two squares, 0.1% apart, at distances from 1 m to 10,000 km, and checks that the near one covers the
  far one. A plain `build/unittest` skips it, so upstream's own builds are not affected.

## 3. Tests (2026-12-25)

- With the depth of cs02 switched off, `TestRendererGL.cpp` fails at 1 km and further. With it, 20 of 20 checks pass.
- The runner was tried with a test that hangs, one that fails and one that passes: see [testing.md](../testing.md) sec. 4.

## History

| When | What |
| --- | --- |
| 2026-12-29 | A hidden game opens no message box. |
| 2026-12-26 | The test `lua-names`. It finds the error of B-088 in the version before the fix, and none after it. |
| 2026-12-25 | First version. |
