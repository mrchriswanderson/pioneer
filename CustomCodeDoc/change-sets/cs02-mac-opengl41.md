---
name: cs02-mac-opengl41
description: Change set cs02 -- the renderer also works with OpenGL 4.1, so that the game runs on a Mac. Read it before you change the renderer or a shader.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# cs02: the game runs on a Mac's OpenGL 4.1

| | |
| --- | --- |
| **Change set** | cs02 |
| **Work item** | none yet |
| **Status** | `COMMITTED` |
| **Touches** | `src/main.cpp`; in `src/graphics/opengl/`: see sec. 2; `data/shaders/opengl/attributes.glsl`, `data/shaders/opengl/ground_shadow.frag` |
| **Related** | [cs01](cs01-mac-build.md), pioneerspacesim/pioneer#5902 |

## 1. Why (Chris, 2026-12-25)

"I would like us to start working on the versions that we need for it to run on a Mac". It should run on Windows too.

Apple's OpenGL stops at 4.1. The game asked for parts of 4.3 and 4.5 and stopped with
"OpenGL extension GL_ARB_vertex_attrib_binding not supported".

## 2. The design

**The game asks the driver what it has.** A driver with the newer features, as before on Windows and Linux, keeps using them.
Only a driver without them takes the new path.

| Missing on a Mac | What we do | Files |
| --- | --- | --- |
| The Mac's video driver in the list for SDL | `cocoa` is added. SDL skips names that a system does not have | `src/main.cpp` |
| `GL_ARB_vertex_attrib_binding` | The layout of a vertex and its buffer are set together, with `glVertexAttribPointer` | `src/graphics/opengl/VertexBufferGL.cpp`, `src/graphics/opengl/VertexBufferGL.h`, `src/graphics/opengl/CommandBufferGL.cpp`, `src/graphics/opengl/RenderStateCache.cpp`, `src/graphics/opengl/RenderStateCache.h` |
| `GL_ARB_clip_control` and `GL_NV_depth_buffer_float` | Each fragment shader writes the depth itself | `src/graphics/opengl/RendererGL.cpp`, `src/graphics/opengl/Program.cpp`, `src/graphics/opengl/Program.h`, `data/shaders/opengl/attributes.glsl`, `data/shaders/opengl/ground_shadow.frag` |
| `inverse()` in GLSL 140 | On a Mac the shaders are GLSL 150 | `src/graphics/opengl/Program.cpp` |

**Why the shaders write the depth.** The game stores far objects near 0, where a floating-point number is most precise. Without
clip control, OpenGL moves far objects to 0.5, and that precision is gone. So `Program.cpp` renames each shader's `main()` and
adds a new one that writes `clip z / clip w`, the value it would have had. No shader needs an edit for it, except
one that reads `gl_FragCoord.z`: it must use `PI_FRAGMENT_Z`.

**The price:** the graphics chip can no longer skip hidden pixels before it runs the fragment shader.

## 3. Tests (2026-12-25)

**On the Mac** (M5, OpenGL 4.1):

- The game starts and stays up, with no shader errors. Looked at: the menu, Earth from orbit, Cydonia on Mars, Deimos, two space
  stations, the system map and the sector map. Near and far objects cover each other as they should.
- 300 to 520 frames per second in two scenes, at 1280x720 with VSync off.
- `build/unittest`: 9 of 9 test cases.

**On Linux** (Ubuntu 26.04 in Docker, ARM, drawing in software with Mesa, OpenGL 4.6):

- It builds, 9 of 9 unit test cases pass, and the game draws a space station on the path it always used.
- A second build with the new path forced on draws the same picture.

**Not tested:** Windows; Linux on a real graphics chip; ground shadows by eye (their shaders compile); long flights; combat.

**Known:** on a Mac the log shows `GL_INVALID_ENUM` in `TextureGL`, line 120, when the anti-aliased texture is made. No effect was seen.

## History

| When | What |
| --- | --- |
| 2026-12-25 | First version. |
