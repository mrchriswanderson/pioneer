---
name: fighting-and-staying-alive
description: "When to run and when to fight, how shields, guns, missiles and ECM work, and what happens when the ship is lost."
metadata:
  status: current
  title: "Fighting and staying alive"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-30
  license: CC-BY-SA-3.0
---

# Fighting and staying alive

> **This page is by our fork.** It is not a copy from the official wiki. It describes release r3.2. 

**In short:** run early, keep your shields full, and do not shoot near a station. A lost cargo costs less than a lost ship.

## Run or fight?

| Where you are | Do this |
| --- | --- |
| Near a station | **Dock.** Do not shoot, not even back. Within 50 km of a station every shot is a crime |
| Far away, with fuel in the hyperdrive | **Jump** to another star |
| Cargo on board, or several attackers | **Run**, or pay. See [Pirates](pirates.md) |
| No shields | **Run**, always |
| Shields, a gun, and one weak attacker | You can fight. Run when your hull is below half |

**The ship of the Mars start is not a fighter.** In our tests, flown by the autopilot, it won every fight against a weak pirate, about half against a middle one, and about a third against a strong one or three raiders. Those are small numbers of fights, so take them as a hint.

## Prepare before you leave

1. Full tank, whole hull, full shields.
2. Know where the nearest station is.
3. With an AI, set the standing order. See [Playing with your AI](playing-with-your-ai.md#when-something-happens).
4. Save.

## Shields and hull

- **Shields take the hits first.** When they are empty, the hull takes the rest.
- **Shields fill up by themselves,** from empty to full in about four minutes. The hull does not.
- So **get away for a few minutes** when the shields are down, and come back only if you want to.
- A repair costs about 0.1% of the ship's price for each 1% of damage. For the ship of the Mars start, 10% costs about $500.

## The keys

| Key | What it does |
| --- | --- |
| **T** | Selects the next enemy |
| **Y** | Selects what is in front of you |
| **Space** | Fires the guns |
| **M** | Fires a missile at the selected ship |
| The **ECM** button on the screen | Works against missiles |

You can change them in the settings. A left click on a ship also selects it.

## Guns

- **Pulse cannons** shoot slow bolts. Aim ahead of a moving target.
- **Beam lasers** cost more and hit at once.
- **Mining cannons** fire too slowly for a fight.
- Come close and slow down beside the enemy. At high speed, both miss.

## Missiles

- They need a place on the ship and an enemy that you have selected. **One missile is used for each shot.**
- **Guided** missiles follow the target. **Unguided** ones fly straight, but ECM hardly troubles them.
- The Coronatrix has two bays for five guided missiles each, at about $60 a missile. **They are empty at the start.**
- The AI does not fire missiles. You can: **Take controls** first.

## When a missile comes at you

- **ECM** (from $6,000) can destroy missiles within 4 km. The nearer the missile, the better the chance. After each use it needs a few seconds. Near a station it is a crime.
- **Without ECM,** full shields are your only protection. We have not tested how well a ship can dodge missiles.

## The law

Fines are for crimes, also when you did not start the fight:

| Crime | Up to |
| --- | --- |
| Destroying a ship | $1,500,000 |
| Hitting a ship | $100,000 |
| Shooting near a station | $500 |

An unpaid fine stops your next launch, and above $5,500 the police hunt you. More about pirates and their memory: [Groups and reputation](groups-and-reputation.md).

## When the ship is lost

The game goes on. The [escape pod](whats-new-in-r3.1.md#the-escape-pod) saves everybody on board, and you get a simple ship without a gun. **Money and reputation stay. The ship, its parts and its cargo are gone,** and there is no insurance yet.

Out of fuel is not the end either: see the [distress call](whats-new-in-r3.1.md#a-distress-call-when-the-fuel-is-gone).

## Practice

**Combat practice** in the main menu starts a fight near Mars. Nothing is saved, and your own games stay as they are. It is the best place to learn the keys. There is no escape pod in it.

*Read in the code of r3.1. r3.2 changed nothing here. The results come from test fights of the autopilot, not of people.*
