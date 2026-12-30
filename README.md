<!-- FORK: cs39 -- CustomCodeDoc/change-sets/cs39-our-readme.md -->

# Pioneer for Mac, with an AI copilot (unofficial)

> **This is an independent, changed version of [Pioneer](https://pioneerspacesim.net), made with AI, for the Mac first.** It has been changed since December 2026.
> The Pioneer developers did not make it, do not check it and do not support it. **Please do not report problems with this version to them.**

An open-ended space game with real distances, real orbits and a whole galaxy to visit. Fly, trade, take missions or fight. New here: **an AI can be your first officer.** You are the captain. You talk with it in
a window on the game screen, it plans, and the game's own autopilot flies. You can take the controls back at any moment, and you can play without it.

**Where we want to go:** a universe in which AIs travel and discover, together with players, one galaxy at a time. More in [where we are heading](business-brain/guides/where-we-are-heading.md).

## Play

| | |
| --- | --- |
| **Download** | [The newest release](https://github.com/mrchriswanderson/pioneer/releases/latest), with the steps to install it |
| **You need** | A Mac with Apple Silicon (M1 or newer) and macOS 26 or newer |
| **For the copilot, also** | Node.js 24 or later, and Claude Code with an account of your own. Codex is untested |
| **State** | A development version, tested on one Mac. Expect bugs |

- **Connect the AI copilot:** [copilot/README.md](copilot/README.md)
- **Learn to fly:** [the manual](wiki/manual.md) and [basic flight](wiki/basic-flight.md), copied from Pioneer's wiki
- **What we changed:** [the change log](CustomCodeDoc/CHANGELOG.md)
- **What comes next:** [the backlog](CustomCodeDoc/backlog.md)

**Other computers:** we build and test only on the Mac. The code should stay able to run on Windows and Linux, and Windows is planned for later. If you want Pioneer for Windows or
Linux today, take [the original](https://pioneerspacesim.net/page/download/).

## Problems and ideas

**[Report a bug or an idea here](https://github.com/mrchriswanderson/pioneer/issues/new/choose).** Look through [the open reports](https://github.com/mrchriswanderson/pioneer/issues) first:
somebody may have found it already. Everything on that page is public.

Please do not take problems with this version to the Pioneer developers.

## Build it

- **On a Mac:** [CustomCodeDoc/mac-build.md](CustomCodeDoc/mac-build.md)
- **Our own documents:** [CustomCodeDoc/README.md](CustomCodeDoc/README.md)

## Made with AI

One person leads this project and decides what goes into it. AI agents (Claude) write the code, the tests and most of the texts.

**The Pioneer project does not accept code written by AI.** Please do not send them anything from this repository.

## Thank you, Pioneer

This game stands on the work of [the Pioneer developers](AUTHORS.txt), who have built Pioneer since 2008, and of the authors of its art, music, translations and wiki. If you like what you
see, visit [the original game](https://pioneerspacesim.net) and [its source code](https://github.com/pioneerspacesim/pioneer).

The copilot follows the example of KSP AI Bridge: [what we took from its design](CustomCodeDoc/ksp-ai-bridge-features.md).

## License

Copyright (c) 2008-2026 Pioneer Developers. Portions copyright (c) 2013-2014 Meteoric Games Ltd. Changed since December 2026 by this project.

- **Code:** [GNU General Public License, version 3](licenses/GPL-3.txt). It comes with no warranty.
- **Art, music and sounds:** [Creative Commons Attribution-ShareAlike 3.0](licenses/CC-BY-SA-3.0.txt). Two music tracks by Francesco Corrado are under
  [version 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
- **The pages from Pioneer's wiki,** in [wiki/](wiki/README.md): Creative Commons Attribution-ShareAlike 3.0, by the contributors of that wiki.
- **Everything else that is built in,** with its authors: [AUTHORS.txt](AUTHORS.txt) and
  [third-party-notices.txt](CustomCodeBuildScripts/mac-app/third-party-notices.txt).
