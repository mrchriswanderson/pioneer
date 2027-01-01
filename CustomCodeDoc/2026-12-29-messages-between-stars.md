---
name: messages-between-stars
description: Draft for four ways to carry a message between stars (B-158) -- mail ships, whisper jump, relic link and gate -- with their limits, who had such ideas before, and what a second galaxy would need in the code (B-191). Read it before any work on communication across light years or on a new galaxy.
metadata:
  status: draft -- the relic link and the four ways are decided by Chris (2026-12-29), their limits are proposals, and nothing is built
  owner: Chris
  written: 2026-12-29
---

# Messages between the stars

**What this is.** Four ways to send a message across light years, for B-158 in the [backlog](backlog.md), and what the engine needs for a second galaxy (B-191). **What this is not:** code, or a promise. The devices and laws of relic matter are in
the [sensor concept](2026-12-26-sensors-and-ship-computer.md) sec. 5. The story line of the game is not public.

**What Chris said** (2026-12-29): "Love the Relic link, or we bak another carrier that we discover or research. But require warp ability, or even a blckhole type things."

## 1. How the galaxy talks

**Decided** (Chris, 2026-12-29): all four, found one after another. Mail ships come first, then the whisper jump, the relic link and the gate. The limits in the table are proposals.

Mail ships and data pods stay the normal way (B-158). Each carrier below beats them in one thing only, so that mail is never useless.

| Carrier | The idea | Limit | How you get it | Label |
| --- | --- | --- | --- | --- |
| **Mail ship, data pod** | A ship brings it | As old as the trip | From the start | -- |
| **Whisper jump** | A hyperdrive opens a tiny hole and pushes a few words through, without a ship | Much fuel for each message, others see the flash, and only over one short hop. So you need a chain of stations | Research, in the branch of the drives | FICTION |
| **Relic link** | Two halves of one grain | A few words. Two places only, and it runs out | Find a grain, and carry one half there | FICTION |
| **Gate** | Two black holes that are joined inside, with a station beside each. What you send in at one comes out at the other | Only between black holes, and very costly. Whoever holds it controls the news | You discover which two belong together, and many build the stations | FICTION |
| **Needle**, an extra idea | A gate that people make themselves, too narrow for anything but light. A ship with a hyperdrive carries one end away | It eats the power of a whole station. If the power fails, it closes for good | Research, very late | FICTION |

- **The whisper jump fits the game best.** Ships that jump already leave a cloud behind, and the hypercloud analyzer already reads it.
- **Every one of them needs a trip first.** You have to fly there, whatever you build. So exploring stays the beginning of everything.
- **What is real about the gate and the needle (THEORY):** in Einstein's equations, two far black holes [can be joined inside](https://arxiv.org/abs/1306.0533), but nothing gets through. A hole that lets something through [is possible on paper](https://arxiv.org/abs/1807.04726), but it
  is a long way round and no shortcut. Ours are shortcuts, so they are fiction.

**The needle was not among the four.** It stays here as an idea for after the gate.

## 2. Who has had such ideas before

| Work | What it does | What we do differently |
| --- | --- | --- |
| **Ursula K. Le Guin**, novels from 1966 on | [The ansible](https://en.wikipedia.org/wiki/Ansible): messages without delay. The word is hers, and many others have borrowed it | We do not use the word |
| **EVE Online** | [Two halves of one droplet](https://universe.eveonline.com/scientific-articles/faster-than-light-communication) link two places, and wear out with the data sent | Ours is found, not made, and everybody else waits for the mail |
| **Eclipse Phase** | [Entangled pairs in a container](https://eclipsephase.github.io/en/16/16-comms-and-mesh-gear.html). One half must be brought there, and each bit uses one up. **The closest to our link** | Its pairs are produced. Ours are found |
| **Mass Effect** | Chains of buoys, and later entangled pairs between two places | The chain is like our whisper jump, but ours needs fuel for each word |

**We take thoughts, never content.** No names, texts, art or rules from any of them.

## 3. A second galaxy

**Chris said yes to the idea** (2026-12-29): you fly through a black hole and come out in a galaxy that nobody has ever seen. One galaxy at a time.

**What the code says** (read at `1fa31ac8e`, not run):

| Today | Where | What it means |
| --- | --- | --- |
| **All stars come from one fixed number.** Everybody has the same galaxy | `UNIVERSE_SEED` in `src/gameconsts.h:14`, used in many places | Another number gives other stars. It must become a value that the galaxy carries |
| **There is one kind of galaxy,** with one picture of where stars are dense | `src/galaxy/GalaxyGenerator.cpp` | A new galaxy can get a picture of its own, so it can have another shape |
| **Sol, other places made by hand, and the powers** are loaded into it | The same file, folders `systems` and `factions` | They must stay out of a new galaxy, or Sol would be there again |
| **A saved game already keeps the name and version of its galaxy** | `ToJson` in the same file | The number has to be added there |
| **An address of a star does not say which galaxy** | `SystemPath` | Jobs, the Log Book and your map must not mix up two galaxies. This is probably the largest part |

So it is a big change in C++, much larger than the gate between two black holes. It is B-191 in the [backlog](backlog.md), without a release. In the [technology tree](2026-12-29-technology-tree.md) it is the "Gate to the next galaxy", after r10.
**Label:** FICTION.

**How sure is this?** The code was read and not run. The two physics ideas come from the summaries of the papers. The Mass Effect line comes from fan pages.

## History

| When | What |
| --- | --- |
| 2026-12-30 | A new name and new section numbers. The story line is no longer in public documents (Chris). |
| 2026-12-29 | The second galaxy (Chris said yes), and four ways to talk (Chris). |
| 2026-12-29 | First draft. |
