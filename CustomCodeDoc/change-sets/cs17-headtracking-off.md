---
name: cs17-headtracking-off
description: Change set cs17 -- head tracking is off until the player sets it up, so a second copy of the game starts without an error. Read it before you change the start of head tracking.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs17: head tracking only for those who want it

| | |
| --- | --- |
| **Change set** | cs17 |
| **Work item** | B-094 |
| **Status** | `LIVE-VERIFIED` |
| **Touches** | `src/ship/ShipViewController.cpp`, `src/GameConfig.cpp` |
| **Related** | [How to switch it on, and what a later release could add](../head-tracking.md) |

## 1. Why (Chris, 2026-12-28)

"I got the head tracking error when I ran. I do not think we will have head tracking yet." And: "Turn off head tracking in the config file by default."

The game opened UDP port 4242 for head tracking at the start of every flight, for everybody. When a second copy of the game was open, the port was taken, and an
error box appeared.

## 2. The design

`HeadtrackingPort=0` is now a default setting, and 0 means off: no port is opened. The game writes it into `config.ini` with the other settings, so a player can
find it there and switch it on. An older `config.ini` without the line is off too.

- **Someone who has switched it on** still gets the error when the port is taken, because then it does not work.
- **Different from upstream:** there it is on at port 4242 without a setting. A player who used that must now set the port.
- Settings given on the command line are saved in `config.ini` too, as for every other setting.

## 3. Tests (2026-12-28, hidden test copies, beside an open game that held port 4242)

| `config.ini` | Result |
| --- | --- |
| Without the line, as an older one | No message, no port opened, and `HeadtrackingPort=0` is in the file afterwards |
| `HeadtrackingPort=0` | No message, no port opened |
| `HeadtrackingPort=4243` | Listens at 127.0.0.1:4243. Packets in opentrack's format were sent to it and taken from the port. That the view turns was not seen |
| `HeadtrackingPort=4242`, taken by the other game | The error, as before |

## History

| When | What |
| --- | --- |
| 2026-12-28 | First version. |
