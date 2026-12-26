---
name: cs09-beam-crash
description: Change set cs09 -- the game no longer stops when a ship is destroyed while its beam laser is still in flight. Read it before you change Beam.cpp.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# cs09: a beam that outlives its ship

| | |
| --- | --- |
| **Change set** | cs09 |
| **Work item** | B-081 |
| **Status** | `COMMITTED` |
| **Touches** | `src/Beam.cpp` |
| **Related** | [cs08](cs08-scan-and-pilots.md), whose tests found it |

## 1. Why

The game crashed during fights between many ships: 3 of 4 long test runs on 2026-12-26 ended with a memory error. A debugger showed the place, `Beam::StaticUpdate`.

A beam laser's shot lives for a moment after it is fired. When the ship that fired it is destroyed in that moment, the shot loses its link to the ship
(`NotifyRemoved` sets `m_parent` to null). `StaticUpdate` then asked that missing ship for its shape. The other lasers do not do this.
**This is upstream's bug**, not special to a Mac or to this fork.

## 2. The design

The shape is needed only so that a shot does not hit its own ship. With no ship there is nothing to leave out, so the shot goes on without it.

## 3. Tests

- The same fights again with the change: see [cs08](cs08-scan-and-pilots.md) sec. 5.

## History

| When | What |
| --- | --- |
| 2026-12-26 | First version. |
