---
name: head-tracking
description: Head tracking in Pioneer -- what it does, how to switch it on, which devices and programs could be used on a Mac, and what a later release could add. Read it before you work on head tracking.
metadata:
  status: draft -- the code was read; no device was tried
  owner: Chris
  written: 2026-12-28
---

# Head tracking

**What this is.** What the game can do today, and the option for a later release ([backlog.md](backlog.md), B-095). **What this is not:** a promise. No release is
chosen, and **nothing about devices here was tried with Pioneer**.

## 1. What the game does today

You turn your head, and the view in the cockpit turns with it. It does not steer the ship.

- The game does not talk to a device. It listens for the **opentrack UDP** format: six numbers (x, y, z, yaw, pitch, roll), as 64-bit floating point.
- Only the turning (yaw, pitch, roll) is used, and only in the cockpit view. Leaning (x, y, z) is read and ignored.
- There is no switch on the settings screen. The code is upstream's: `src/ship/Headtracker.cpp` and `src/ship/ShipViewController.cpp`.

## 2. How to switch it on

It is **off** in this fork ([cs17](change-sets/cs17-headtracking-off.md)).

1. Close the game. Open `config.ini`; on a Mac it is in `~/Library/Application Support/Pioneer/`.
2. Set `HeadtrackingPort=4242`. `HeadtrackingIP` can stay away; then the game listens on this computer only, at `127.0.0.1`.
3. In [opentrack](https://github.com/opentrack/opentrack), choose the output **UDP over network**, with address `127.0.0.1` and port `4242`, and start it.
4. Start a flight.

With one copy of the game at a time: a second one shows an error, because the port is taken.

## 3. Programs and devices

**opentrack** is a free program that takes a tracker or a camera, and passes the position of the head on to games. We link to it and use no code from it. If that
ever changes, check its license first.

| What | On a Mac | Source |
| --- | --- | --- |
| **opentrack** | Made for Windows and Linux first. There is a separate Mac version: ready-made copies are sold, others are free but not signed | [opentrack](https://github.com/opentrack/opentrack), [Mac version](https://matatata.github.io/MacOpentrack.html), [its downloads](https://github.com/matatata/opentrack/releases) |
| **A webcam** | The downloads page of the Mac version says that its face tracking with a webcam is included | [AI face tracking](https://github.com/opentrack/opentrack/wiki/AI-Face-Tracking) |
| **An iPhone** | Apps such as SmoothTrack send the head's position to opentrack over the network. $14.99 and iOS 26, in a copy of its page from October 2026 | [SmoothTrack](https://apps.apple.com/us/app/smoothtrack/id1528839485) |
| **TrackIR, Tobii** | Made for Windows, as far as we know. Not checked. Ask the maker before you buy one for a Mac | |

The Mac version's page also warns that macOS may slow opentrack down while another app is in front. A game is always in front, so this needs a test.

## 4. What a later release could add

1. A switch on the settings screen, with the port, and a line that says whether data arrives.
2. A test from start to end on a Mac. An iPhone or the webcam first, because they need no extra device.
3. Leaning in the cockpit, with the numbers that are ignored today.
4. No error box when the port is taken, but a line on the settings screen.

## History

| When | What |
| --- | --- |
| 2026-12-28 | First version (Chris: "Document the head tracking option for a later release."). |
