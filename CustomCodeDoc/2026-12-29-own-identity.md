---
name: 2026-12-29-own-identity
description: A draft plan for a name and a look of our own -- where Pioneer's name, logo and links appear, what a new name touches, what must stay, what it costs, and in which order. Read it before you rename anything.
metadata:
  status: draft -- for Chris to review, nothing is decided
  owner: Chris
  written: 2026-12-29
---

# A name and a look of our own

**What this is.** A plan for the day when this fork gets its own name, logo and pages (B-054). **What this is not:** a decision. The name, the pictures and the time are Chris's
choice, and no name is proposed here. It is also not legal advice.

**In short:**

1. **Now:** our own README, and links in the game that lead to us and not to Pioneer's developers.
2. **With r4 or r5:** the new name, icon and start screen, all in one release.
3. **Later:** our own art, piece by piece.
4. **Always:** the credit to the Pioneer developers, the licenses and the copyright lines.

## 1. Why

- **It is fair to Pioneer.** Today our players are sent to Pioneer's bug page, chat and forum with problems that we made. Its developers have also said that they accept no code written by AI.
- **It is honest to players.** They should see at once that this is another game, made with AI, for the Mac first.
- **The licenses do not cover the name.** GPL 3 and CC BY-SA 3.0 let us use the code and the art. They do not give us a right to appear as Pioneer.

## 2. Where the name, the logo and the links are

Counted on `master` on 2026-12-29.

| Place | What is there now | Where to change it | Size |
| --- | --- | --- | --- |
| **README** | Pioneer's own text, with its bug page, chat, forum, downloads and badges | `README.md` | Small |
| **GitHub page** | The description "A game of lonely space adventure" and the link to pioneerspacesim.net | Settings of the repository | Small |
| **Sponsor link** | Leads to Pioneer's donation page | `.github/FUNDING.yml` | Small |
| **Templates for bugs and pull requests** | Lead to Pioneer's pages. Our bug page is switched off, so nobody sees the first kind today | `.github/ISSUE_TEMPLATE/`, `.github/contributing.md` | Small |
| **About window** | Pioneer's website, bug page, forums, chats, manual and donations | `data/pigui/modules/about-window.lua` | Small |
| **Error message** | Asks players to report to "the Pioneer issue tracker on Github" | `data/lang/ui-core/en.json`, and the same text in the other languages | Small |
| **Window title** | "Pioneer" | `src/Pi.h`; the model editor in `src/editor/EditorApp.cpp` | Small |
| **Start screen** | "Pioneer" as text | `data/pigui/views/mainmenu.lua` | Small |
| **Texts in the game** | 10 English texts in 6 files name Pioneer | `data/lang/*/en.json`. The other languages need a translation, or show the English text | Medium |
| **Icon** | Pioneer's badge, in many sizes | `application-icon/`, `data/icons/badge.png`, `data/icons/badge32-8b.png` | Medium, needs a picture |
| **Mac app** | `Pioneer.app`, its name, its ID `io.github.mrchriswanderson.pioneer` and the names of the downloads | `CustomCodeBuildScripts/package-mac-app.sh`, `CustomCodeBuildScripts/mac-app/` | Medium |
| **Folder of saved games** | `~/Library/Application Support/Pioneer`, the same as the original game uses | `src/posix/FileSystemPosix.cpp`, `copilot/src/game.ts`, four of our test scripts | **Medium, with care:** sec. 3 |
| **Copilot** | "Pioneer copilot", the MCP server `pioneer`, `PIONEER_USER_DIR`, `PIONEER_CAPTAIN` | `copilot/` | Medium. Players have to connect it again |
| **Handbook, wiki, our documents** | "this fork of Pioneer" | `business-brain/`, `wiki/`, our GitHub wiki, `CustomCodeDoc/` | Medium |
| **Releases** | "Pioneer for Mac r2.1 ... (unofficial)" | Only new releases. The old pages stay as they are | Small |
| **Repository name** | `mrchriswanderson/pioneer` | Settings. About 20 of our files hold the address | Medium: sec. 3 |

**Leave the inner names alone:** `PIONEER_VERSION`, the program file `pioneer`, and the names of functions and folders. Players never see them, and each change makes the next version from
Pioneer harder to take in.

## 3. What needs care

- **Saved games.** With a new folder, every player would seem to have lost them. The first start has to copy them from the old folder, and leave the old folder as it is. It is worth it: today our
  game and the original share one folder, with one settings file.
- **The Mac app's ID.** macOS sees an app with a new ID as another app. The player has to allow it once more.
- **The repository's address.** GitHub sends old addresses on to the new one, as long as nobody makes a new repository with the old name. Our scripts check the address, so they change in the same step.
- **The link to the original on GitHub.** GitHub shows "forked from pioneerspacesim/pioneer". That is honest credit. Keep it.
- **Copilot and game together.** Both look for the same folder, so both have to change in the same release.

## 4. What must stay

| What | Why |
| --- | --- |
| `AUTHORS.txt` and `licenses/`, unchanged | Credit and license texts |
| The copyright lines in every source file | GPL 3 sec. 4 and 5 |
| The license page and the lists of software in the About window | GPL 3 sec. 5: a program that shows such notices has to go on showing them |
| "Based on Pioneer, by the Pioneer developers" on the front page and in the game | Fair, and CC BY-SA 3.0 asks for the credit |
| A notice that our version is changed, and since when | GPL 3 sec. 5 and CC BY-SA 3.0 |
| The code under GPL 3, the art based on Pioneer's under CC BY-SA | Both licenses ask for it. **The game stays open source**, and Chris is fine with that (2026-12-29) |
| The source and license of each page from Pioneer's wiki | CC BY-SA 3.0 |

## 5. Which order

| Step | What | When | Needs from Chris |
| --- | --- | --- | --- |
| 1 | Our own README. The GitHub description and link | Now | A yes to the draft |
| 2 | The About window and the error message lead to us, and say "changed version". A `LICENSE` file | A small release, r3.1 or r4 | Where players report bugs: our own GitHub issue page is the simplest |
| 3 | The files without a clear source are replaced (B-179) | Any time before step 7. The star colors first | A yes to each new sound |
| 4 | Choose a name, and check that it is free: GitHub, web addresses, Steam, trademark registers | Before r4 or r5 | **The name** |
| 5 | An icon, a logo and a start picture | With step 4 | **The pictures** |
| 6 | The new name everywhere in sec. 2, in one release | r4 or r5 (Claude's proposal) | The release |
| 7 | Steam | r7 (B-178), if it is possible: sec. 7 | The decision, and the accounts |
| 8 | Ships and stations of our own, piece by piece | After that, no end date | Which first |

**Not in r3:** it is ready, and a new name touches too much.

**Mac first** means: we build, test and publish on the Mac. The code stays able to run on Windows and Linux, but nothing waits for them. Windows is planned for r7.

## 6. What it costs

| What | Cost |
| --- | --- |
| Steps 1 to 3 and 6 | Work for the agents, no money |
| Merging new versions from Pioneer | A little more each time, because the start screen, the About window and the texts differ. Keeping the inner names keeps this small |
| The name and the pictures | Chris's time. Money only for a web address, or when an artist makes the pictures |
| An app that opens without the warning of macOS | A membership in the Apple Developer Program, 99 US dollars a year ([Apple](https://developer.apple.com/programs/enroll/)) |
| Steam | See B-178 in the [backlog](backlog.md) |

## 7. Steam

The game on Steam is planned for r7. Cost, time, Mac and AI rules are in the [backlog](backlog.md), B-178. Two things there touch this plan:

- **Our own name and pictures, and a clear source for every file (B-179), come first.** The publisher promises Valve that it has all necessary rights.
- **Whether a GPL game like ours may be on Steam at all is open.** Valve's page says that an application with open source code from others that is incompatible with the Steamworks SDK
  [must not be distributed on Steam](https://partner.steamgames.com/doc/sdk/uploading/distributing_opensource?l=english), and names the GPL as the best-known problem. Leaving the SDK out may solve
  it, but the page does not say so. **Ask Steam or a lawyer before any work for Steam.** The other way is a permission from the authors of the code, and the Pioneer developers are many.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris: "Maybe at some point we need to change the name of our repo, or at least give ourselves some new images for the name"). |
