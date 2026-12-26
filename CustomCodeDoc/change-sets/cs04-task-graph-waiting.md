---
name: cs04-task-graph-waiting
description: Change set cs04 -- a thread that waits for tasks is always woken when they finish. Read it before you change TaskGraph.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# cs04: a waiting thread is always woken

| | |
| --- | --- |
| **Change set** | cs04 |
| **Work item** | none yet |
| **Status** | `COMMITTED` |
| **Touches** | `src/core/TaskGraph.h`, `src/core/TaskGraph.cpp`; new: `src/core/WakeAllSignal.h`, `src/test/TestTaskGraphWaiting.cpp` |
| **Related** | [cs05](cs05-test-suite.md) runs the tests; pioneerspacesim/pioneer#5302 brought the code |

## 1. Why (Chris, 2026-12-25)

"Yes fix the separate change". `build/unittest` sometimes never ended: 4 of 100 runs on the Mac.

`TaskGraph` shares work between threads. A thread that waits in `WaitForTaskSet` sleeps on a semaphore, and each finished task
wakes **one** sleeping thread. With two threads asleep, each waiting for its own tasks, the wake-up can reach the wrong
one. That thread sees that its own tasks are not finished and sleeps again. The right one is never woken.

**Does it affect the game?** Not that we know of. In upstream's code only the main thread waits this way, in `src/Background.cpp`. New code
that waits on other threads would be affected. Nothing here is special to a Mac; we have not tried to make it happen elsewhere.
Upstream's `master` had no fix on 2026-12-25.

## 2. The design

- **`WakeAllSignal` replaces that semaphore.** It counts events and wakes every sleeping thread, and each looks again whether its own
  tasks are finished. A thread reads the count before it looks, so an event in between is not missed.
- The other semaphore, which wakes threads for new work, stays: any thread can take any task.
- **`IsComplete` now reads with `memory_order_acquire`.** Before, a thread could in theory see that tasks were finished and not yet see
  what they had written. ARM processors, so every new Mac, allow that. We found this by reading; we have not seen it happen.

## 3. Tests (2026-12-25)

`src/test/TestTaskGraphWaiting.cpp` has two tests. The first puts two threads to sleep and finishes the task of one. The second
repeats the situation that hung.

| On the Mac (M5) | Before | After |
| --- | --- | --- |
| "a finished task wakes the thread that waits for it" | failed in 10 of 12 runs | passed in 60 of 60 |
| "many threads wait at the same time" | hung in 9 of 9 runs | passed in 60 of 60 |
| Upstream's own test, "Task Graph" | hung in 6 of 60 runs | passed in 200 of 200 |
| All of `build/unittest` | hung in 4 of 100 runs (measured earlier) | passed in 60 of 60 |

**Not run:** Linux and Windows. ThreadSanitizer, the compiler's own check for errors between threads, crashes at its start
on this version of macOS.

## History

| When | What |
| --- | --- |
| 2026-12-25 | First version. |
