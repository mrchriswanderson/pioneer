---
name: cs01-mac-build
description: Change set cs01 -- three small overloads, only on a Mac, so that the code compiles there.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# cs01: the code compiles on a Mac

| | |
| --- | --- |
| **Change set** | cs01 |
| **Work item** | none yet |
| **Status** | `COMMITTED` |
| **Touches** | `src/StringF.h`, `src/lua/LuaPushPull.h` |
| **Related** | pioneerspacesim/pioneer#6286 (open), pioneerspacesim/pioneer#6000 (closed, not merged) |

## 1. Why (Chris, 2026-12-25)

"Let us first setup the development environment to compile the code for my Mac OSX in this directory and repo."

Upstream's code did not compile there: `call to 'pi_lua_generic_push' is ambiguous`. On a Mac, `int64_t` is `long long`, so
`long`, `unsigned long` and `size_t` are types of their own. The code has a function for each fixed size and none for
those, and the compiler cannot choose.

## 2. The design

Each function gets a version for the missing types, which passes the value on as before. They stand inside
`#if defined(__APPLE__)`. On 64-bit Linux `int64_t` is `long`, so there they would be defined twice.

Homebrew solves it with the patches of the two pull requests above. Ours is smaller: it leaves out their change to the tests in
`CMakeLists.txt`, and pioneerspacesim/pioneer#6286 has no check for the Mac.

## 3. Tests (2026-12-25)

- `CustomCodeBuildScripts/build-mac.sh`: all programs compile and link.
- `build/unittest`: 9 of 9 test cases, 957 of 957 checks.
- **Not run:** a build on Linux or Windows. The new lines are not compiled there.

## History

| When | What |
| --- | --- |
| 2026-12-25 | First version. |
