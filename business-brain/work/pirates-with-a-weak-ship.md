---
name: pirates-with-a-weak-ship
description: The rule for a ship that would probably lose a fight -- which dangerous jobs to leave, what to set before the launch, when to jump away, and what to buy. Read it before you accept a job with a danger warning.
metadata:
  status: draft -- for Chris to review. The fights were measured, the rest was read in the code and in the record of one lost ship
  owner: Chris
  written: 2026-12-31
---

# Pirates, when your ship is weak

**What this is.** One rule, in the order of a trip. **What this is not:** how to deal with a toll taker or a band. That is in [law-and-danger.md](law-and-danger.md), sec. 3.

**The rule: a weak ship does not wait for the first hit. It jumps away while its shields are full.**

Numbers marked **(proposal)** are our suggestion. The player may choose others.

## 1. Is the ship weak?

**Weak means: less than 60% chance to win (proposal).** `pioneer_scan` gives the chance as `chance_to_win`, but only for a ship that is near. Before the job, use this table. It comes from
test fights that the autopilot flew with a Coronatrix, 16 for each number, so a number may be far off.

| Danger of the job | A pirate really waits | Won with a 1 MW pulse cannon and two small shields | Won with a 2 MW pulse cannon and the same shields |
| --- | --- | --- | --- |
| Low | 35% | 100% | 100% |
| Middle | 60% | 50% | 100% |
| High | 85% | 38% | 75% |

No laser, no shields or a damaged hull: the ship is weak, whatever the table says.

## 2. Before you say yes to the job

1. **Look for `danger` in the advert,** and ask the client.
2. **If the ship is weak for that danger, leave the job.** A few hundred dollars do not pay for a ship.
3. **High: leave it also with the better laser (proposal),** unless the player wants it. One fight in four was lost.
4. Is a star with a station in reach of the hyperdrive? `pioneer_stars` shows it. If not, you cannot jump away: leave the job.

## 3. Before the launch

1. **Hyperdrive full,** hull 100%, shields 100%. Do not plan to use up the fuel for the jump away.
2. **`pioneer_fight` `standing_order` with `if_attacked: jump`.** The ship starts with `escape`, which flies to the nearest station, even one on the ground, and does not dodge.
3. **A fresh save.** The game saves at each docking if the player has switched that on. If you are not sure, ask the player to save.

The standing order is only the net under you. A small hyperdrive needs 6 to 8 seconds to charge, and a weak ship was lost about 10 seconds after the first hit.

## 4. The first contact

1. Time goes to 1x by itself. Leave it there.
2. `pioneer_scan`, once. Tell the player in one sentence.
3. **It wants cargo and gives you time:** [law-and-danger.md](law-and-danger.md), sec. 3.
4. **It attacks, or it is armed and comes nearer, and your chance is below 60%: `pioneer_fight` `jump_away`, now.**
5. It is harmless or flies away: go on, and keep watching (sec. 5).

Near a station, dock instead. Say what the jump costs: you are in another system, and the job may fail.

## 5. The pirate falls back, and returns

**A pirate that falls back is not gone.** You have to brake for your port, and it catches up then. The ship that was lost had been 97 km ahead.

- Do not tell the player that it is shaken off. Say that it is behind you.
- **Time does not go to 1x for the same ship a second time.** You only get "alert: SHIP_NEARBY". So before the ship begins to brake, go down to 10x or less, and use short waits of about 5 seconds **(proposal)**.
- Look at `closing_speed_m_s` in `ships_near`. Above zero, it comes nearer.
- **It comes nearer again: `pioneer_time` 1x, then `jump_away` at once.** Do not scan again, and do not go on to the port.

## 6. When you cannot jump

No hyperdrive, no fuel, or no star in reach: fly to the nearest station **in orbit** with `pioneer_fly` `dock`, and choose it yourself. If your port is about as near, stay on your way.
If the pirate reaches you first, fight back with `attack`. An even course under fire is the worst choice.

## 7. So that the ship is no longer weak

In this order **(proposal)**. Prices are the base prices: look at the station's.

| Buy | About | Why |
| --- | --- | --- |
| **A 2 MW pulse cannon** in place of the 1 MW one | $1,000 | The biggest step for the money: see the table in sec. 1 |
| **A small shield generator** for each free shield place | $2,500 each | Time to charge the hyperdrive |
| A target scanner | $900 | The scan is less of a guess |
| An ECM | $6,000 | Only against missiles |

Until then, take jobs without a warning, or with low danger.

## Where this was read

`data/modules/StoryMissions/StoryMissions.lua`, `data/modules/AIBridge/AIBridge.lua`, `data/modules/Equipment/`; the fights in [cs26](../../CustomCodeDoc/change-sets/cs26-fight-tuning-2.md), sec. 3.
What the game itself should do better: [issue 425](https://github.com/mrchriswanderson/pioneer/issues/425).
