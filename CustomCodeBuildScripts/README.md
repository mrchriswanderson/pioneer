---
name: custom-code-build-scripts
description: Our build and check scripts for this fork -- what each one does and when to run it.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# Our scripts

All of them run in bash 3.2 and newer, so also on a Mac. None of them commits, merges, pushes or switches branches.

| Script | What it does | When |
| --- | --- | --- |
| [build-mac.sh](build-mac.sh) | Compiles the game on a Mac, with the libraries it needs. Needs the network the first time | [mac-build.md](../CustomCodeDoc/mac-build.md) |
| [package-mac-app.sh](package-mac-app.sh) | Packs the compiled game as an app to double-click, and with `--release` as a download. Its parts are in `mac-app/` | After `build-mac.sh`: [mac-build.md](../CustomCodeDoc/mac-build.md) sec. 5 |
| [test-mac.sh](test-mac.sh) | Builds the game on a Mac and runs every test in [tests/](tests/), each with a time limit | After a change, and before every hand-off: [testing.md](../CustomCodeDoc/testing.md) |
| [measure-fights.sh](measure-fights.sh) | Flies test fights in a hidden game and prints who wins. Its other part is in `measure/` | After a change of turning, weapons, pilots or pirates: [cs22](../CustomCodeDoc/change-sets/cs22-fight-tuning.md) |
| [mined-rocks/](mined-rocks/) | Makes the rocks of mining as models, and draws pictures of them. Needs Node | After a change of the rocks: [cs51](../CustomCodeDoc/change-sets/cs51-mined-rocks.md) |
| `dds.mjs` | Writes textures as DDS files. Used by `mined-rocks/` and `ships/` | Not started by hand |
| [ships/](ships/) | Makes ships as models with their textures, without Blender, and draws pictures of them. Needs Node. The first is the mining ship Heterodon | After a change of such a ship: `node export.mjs`, then `node pictures.mjs <folder>` |
| [ships/feet.mjs](ships/feet.mjs) | Takes the wheels off a ship of the original game and puts landing feet on. `--check` only compares. Needs Node | After a change of the feet: [cs83](../CustomCodeDoc/change-sets/cs83-coronatrix-feet.md) |
| [verify-fork.sh](verify-fork.sh) | Checks the remotes, the branch, the license files, our changes to upstream's files, the guards, and the headers of the Markdown files. Offline | Before every hand-off, and during a merge |
| [check-upstream.sh](check-upstream.sh) | Shows what is new upstream. With a version, it checks and previews that merge. Needs GitHub and git 2.38 | When we watch upstream, and before a merge |
| [fork-settings.sh](fork-settings.sh) | The upstream address and the upstream commit we carry | Edited at every merge |

`verify-fork.sh` and `check-upstream.sh` come from our other forks. Their change logs name what is different here.

## History

| When | What |
| --- | --- |
| 2026-12-31 | `ships/feet.mjs`. |
| 2026-12-30 | `ships/`. |
| 2026-12-30 | `mined-rocks/`. |
| 2026-12-28 | `measure-fights.sh`. |
| 2026-12-25 | `test-mac.sh`. |
| 2026-12-25 | `package-mac-app.sh`. |
| 2026-12-25 | First version. |
