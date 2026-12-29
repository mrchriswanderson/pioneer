---
name: cs39-our-readme
description: Change set cs39 -- the front page of the repository is our own, and says that this is an independent, changed version. Read it before you change README.md or merge a new upstream version.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs39: a README of our own

| | |
| --- | --- |
| **Change set** | cs39 |
| **Work item** | B-054 |
| **Status** | `AWAITING REVIEW`: Chris decides on the text |
| **Touches** | `README.md` |

## 1. Why

- The front page was Pioneer's own. It did not say that this is a changed version, and it sent our players to Pioneer's bug page, chat and forum.
- GPL 3 sec. 5 asks for a clear notice that the work was changed, with a date. The downloads had one, the front page had none.

## 2. What it says

At the top: independent, changed, made with AI, for the Mac first, based on Pioneer. Then how to play, how to build, the thanks to the Pioneer developers, and the licenses.

**It still uses the name Pioneer,** because we have no other one yet. It shows none of Pioneer's logos or badges.

## 3. At an upstream merge

Upstream's README will conflict with ours. Keep ours, and read upstream's change: it may name a new license, a new rule or a new page that ours should mention.

## 4. Tests

Every link to a file of ours was checked, and `verify-fork.sh` has a guard for the notice at the top. **Not tested:** nothing in the game changes.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version, a draft for Chris. |
