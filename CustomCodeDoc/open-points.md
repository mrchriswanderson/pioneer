---
name: open-points
description: What is not decided or not done yet for this fork. Read it before you start work here.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# Open points

## 1. The renderer in the long term

The game runs on a Mac since [cs02](change-sets/cs02-mac-opengl41.md), with OpenGL 4.1. Apple has marked OpenGL as outdated and
gets no newer version. Which graphics interface could replace it:

| | Mac | Windows | Linux |
| --- | --- | --- | --- |
| **OpenGL 4.1** (now) | yes, outdated | yes | yes |
| **Vulkan** | through MoltenVK, which turns it into Metal | yes | yes |
| **Metal** | yes | no | no |

A new renderer would be a new folder beside `src/graphics/opengl/`, behind the interface in `src/graphics/Renderer.h`. The shaders
are written for OpenGL and would need a translation.

## 2. To decide or do

| Point | Who | Notes |
| --- | --- | --- |
| The renderer in the long term | Chris | Sec. 1 |
| Licenses of what we add | Chris | `CustomCodeDoc/` may be public (Chris, 2026-12-25). What may not be published stays out of this repository |
| A work item for this fork | Chris | None exists yet |
| `build/unittest` sometimes hangs | Chris | On 2026-12-25, 4 of 100 runs on the Mac never ended; the other 96 passed. The one we looked at was stuck in "Wait on Other Threads" in `src/test/TestTaskGraph.cpp`: two threads waited in `TaskGraph::WaitForTaskSet`, and one wake-up reaches only one of them. This is upstream's code, which we have not changed. Stop the run and start it again |
| The `oss` remote | Chris | [upstream-merge-and-review.md](upstream-merge-and-review.md) sec. 2 |

An agent's own memory and resume notes are not kept here.

## History

| When | What |
| --- | --- |
| 2026-12-25 | First version. |
