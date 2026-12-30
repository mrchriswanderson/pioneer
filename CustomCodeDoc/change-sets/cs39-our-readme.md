---
name: cs39-our-readme
description: Change set cs39 -- the front page and the bug page of the repository are our own, and say that this is an independent, changed version. Read it before you change README.md or the bug form, or merge a new upstream version.
metadata:
  status: approved by Chris on 2026-12-29
  owner: Chris
  written: 2026-12-29
---

# cs39: a README and a bug page of our own

| | |
| --- | --- |
| **Change set** | cs39 |
| **Work item** | B-054 |
| **Status** | `COMMITTED`: Chris approved it on 2026-12-29 |
| **Touches** | `README.md`, `.github/ISSUE_TEMPLATE/bug_report.yml`, `.github/ISSUE_TEMPLATE/config.yml`; removes `.github/ISSUE_TEMPLATE/bug_report.md` |

## 1. Why

- The front page was Pioneer's own. It did not say that this is a changed version, and it sent our players to Pioneer's bug page, chat and forum.
- GPL 3 sec. 5 asks for a clear notice that the work was changed, with a date. The downloads had one, the front page had none.

## 2. What it says

At the top: independent, changed, made with AI, for the Mac first, based on Pioneer. Then how to play, how to build, the thanks to the Pioneer developers, and the licenses.

**It still uses the name Pioneer,** because we have no other one yet. It shows none of Pioneer's logos or badges.

**The bug page** is GitHub Issues of our own repository. `bug_report.yml` is a short form of our own and replaces upstream's `bug_report.md`. `config.yml` no longer leads to Pioneer's
forum, chat and wiki. The form warns that everything is public.

## 3. At an upstream merge

Upstream's `bug_report.md` may come back or conflict: leave it out. Keep our `config.yml`.


Upstream's README will conflict with ours. Keep ours, and read upstream's change: it may name a new license, a new rule or a new page that ours should mention.

## 4. Tests

Every link to a file of ours was checked, and `verify-fork.sh` has a guard for the notice at the top. Both files of the bug page were read as YAML. **Not tested:** nothing in the game changes.

## History

| When | What |
| --- | --- |
| 2026-12-29 | Approved by Chris, with a bug page on GitHub Issues. |
| 2026-12-29 | First version, a draft for Chris. |
