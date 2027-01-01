---
name: cs83-coronatrix-feet
description: Change set cs83 -- the Coronatrix stands on landing feet with clamps, not on wheels. Read it before you change its landing gear, give another ship feet, or merge a new Coronatrix from upstream.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-31
---

# cs83: landing feet for the Coronatrix

| | |
| --- | --- |
| **Change set** | cs83 |
| **Work item** | B-367, [issue 364](https://github.com/mrchriswanderson/pioneer/issues/364). For r4 (Chris, 2026-12-31). The other 13 ships with wheels have no release yet |
| **Status** | `LIVE-VERIFIED` in hidden games, for r4 |
| **Needs** | Nothing. `ships/kit.mjs` is the same file as in cs77 (the Heterodon) |
| **Touches** | `data/models/ships/coronatrix/coronatrix_hi.dae`, `data/models/ships/coronatrix/coronatrix_mid.dae`, `data/models/ships/coronatrix/coronatrix_low.dae`. New: `data/models/ships/coronatrix/README.md` |

## 1. What the player sees

The Coronatrix lands on three feet, each with a flat pad and four clamps. Before, it had wheels, but no ship ever rolls (Chris: "we dock and do not move or
fly", "any reason we have wheels?"). The police Coronatrix uses the same shape, so it has the feet too.

The clamps do not move. To let them close after docking, the game needs a new animation, which is not part of this.

## 2. How

`node CustomCodeBuildScripts/ships/feet.mjs` reads the original files out of git, takes the wheels off, and puts a foot on the same leg.

- **Only the wheels change.** They are a piece of their own in each mesh. Legs, doors, names, animations, `tag_landing` and the collision file stay as they are.
- **The sole is as high as the bottom of the wheels** in the finest detail level, in all three levels.
- **No foot reaches outside the box around the wheels.** The script stops when one does.
- **The rear pads are cut at a slant on the inner side.** The rear legs fold in at an angle, and a square pad stood 13 cm out of the closed doors.
- **No new texture.** The feet use two small metal parts of the ship's own one, so all paint jobs and the police colors work.

**At an upstream merge:** if upstream changed one of the three files, take upstream's, set the new commit in `fork-settings.sh` (`UPSTREAM_NOW`), and run the script again. It
stops when the wheels are not what it expects.

**For the next ship:** add it to `SHIPS` in `feet.mjs`, then compare pictures of the closed gear before and after. The box alone is not enough, as the rear pads showed.

## 3. Tests

Done on 2026-12-31, outside the game:

- **The same as before:** width, height, length, docking size, weight and turning of both ships (ship-check). The game's own loader finds the same nozzles, lights, points and gear animation.
- **Gear closed:** seven views of each detail level, before and after. At most 6 of 540,000 pixels differ, all beside the small door of a rear leg, where the leg shows a little with wheels too.
- **Gear moving:** pictures at five moments. The feet pass the doors as the wheels did.
- **Lowest point with the gear down:** 2 mm lower than before in the finest level, 9 mm in the others, whose wheels were less round.
- **Fewer triangles:** 31,332 instead of 34,892 in the finest level.

Done on 2027-01-01, in hidden games:

- **Open ground:** the Coronatrix took off from a pad on the Moon, came down 500 m away with its gear out, and stood there with its hull at 100%. The feet reach the ground.
- **Flights by autopilot:** both ships docked at a station in orbit, landed on a pad on Mars from orbit, and left both again. No hull was lost, except up to 1% at the takeoff from Mars, where three test ships started at the same moment and touched.
- **"Ships and parts"** shows the feet and moves the gear.

**Not looked at in the game:** the feet in the two coarser detail levels, and the police ship from outside.

## 4. License

The model is by the Pioneer developers, under Creative Commons Attribution-ShareAlike 3.0. The changed files keep that license. The feet are made by Claude (AI) for
this fork, under the same license. The change is written down in the README beside the model.

## History

| When | What |
| --- | --- |
| 2026-12-31 | First version (Chris). |
| 2027-01-01 | Landed and docked in hidden games. |
