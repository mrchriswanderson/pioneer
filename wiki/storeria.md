---
name: storeria
description: "Storeria is a medium freighter manufactured OPLI-Barnard Inc. Not intended for atmospheric reentry, and it's weak ventral thrusters aren't suitable for landing on planets with..."
metadata:
  status: unmarked
  title: "Storeria"
  source: "https://wiki.pioneerspacesim.net/wiki/Storeria"
  revision: 4097
  revised: 2021-07-17
  license: CC-BY-SA-3.0
  categories: ["Ships"]
---

# Storeria

| Property | Value |
|---|---|
| **Storeria** - Medium freighter ![Ship class medium freighter](https://wiki.pioneerspacesim.net/images/e/ef/Ship_class_medium_freighter.png) | |
| Image | ![Storeria silhouette.png](https://wiki.pioneerspacesim.net/images/6/65/Storeria_silhouette.png) |
| Manufacturer | [OPLI-Barnard Inc.](opli-barnard-inc.md) |
| **Ship statistics** | |
| Price | 1,219,170 Cr |
| Hull Mass | 500 t |
| Capacity | 1,650 t |
| Cargo capacity | 1,500 t |
| Crew | min. 1, max. 5 |
| **Equipment** | |
| Hyperdrive mount | yes, Default class: 7 |
| Scoop mounts | 2 |
| Max cabins | 30 |
| Weapon mounts | 2 |
| Max missiles | 1 |
| **DeltaV** | |
| Fuel tank capacity | 1,000 t |
| Exhaust Velocity | 11,900 km/s |
| deltaV | empty: 13,073 km/s, full: 4,545 km/s |
| **Acceleration** | |
| Forward acceleration | empty: 1.7 G, full: 1.45 G |
| Reverse acceleration | empty: 1.2 G, full: 0.35 G |
| Up acceleration | empty: 1.5 G, full: 0.45 G |
| Down acceleration | empty: 1.2 G, full: 0.35 G |
| Lateral acceleration | empty: 1.2 G, full: 0.35 G |
| Angular acceleration | empty: -, full: - |
| **Atmospheric characteristics** | |
| Atmo. shield mount | yes |
| Atmo. pressure limit | 3.2 atm |
| Lift coefficient | 0 |
| Aerodynamic stability | 0.7 |
| Frontal drag | 0.67 |
| Sideways drag | 1.05 |
| Top drag | 1.1 |

## Description

Storeria is a medium freighter manufactured OPLI-Barnard Inc. Not intended for atmospheric reentry, and it's weak ventral thrusters aren't suitable for landing on planets with higher gravity.

## Role

## Thrusters and turning

> **Coming in r3 of our fork.** In r2 the place of the thrusters does not count yet. How it works: [Thrusters](thrusters.md).

Time to turn around, by 180 degrees, calculated from the thrusters in the model:

| Ship | Load | Weight | Pitch | Yaw | Roll | Fuel for a turn |
|---|---|---|---|---|---|---|
| Storeria | empty | 291 t | 7.9 s | 7.9 s | 7.9 s | 307 kg |
| Storeria | full | 1,845 t | 12.1 s | 8.8 s | 9.9 s | 1,921 kg |

The model marks 27 nozzles. The tank holds 660 t.
With a full hold, the thrusters are the limit for pitch, yaw and roll. An empty ship can be limited by what the crew can stand.
