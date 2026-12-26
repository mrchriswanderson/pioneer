---
name: discussion-model-system-overhaul
description: "While LMR (the current Lua modelling system) is quite flexible, it is difficult to use correctly, particularly for people who do not have programming experience. LMR also has..."
metadata:
  status: archived
  title: "Discussion Model System Overhaul"
  source: "https://wiki.pioneerspacesim.net/wiki/Discussion_Model_System_Overhaul"
  revision: 2070
  revised: 2014-01-03
  license: CC-BY-SA-3.0
  categories: ["Discussions 2012", "Archived"]
---

# Discussion Model System Overhaul

> **The wiki marks this page as archived.** Check it against the code before you rely on it.

---

While LMR (the current Lua modelling system) is quite flexible, it is difficult to use correctly, particularly for people who do not have programming experience. LMR also has performance problems, which can only be partially mitigated through pre-processing and caching. There is a general consensus that we should move away from LMR for rendering normal models (that is, models created by artists, such as those for ships and buildings).

The intention is to develop a more typical asset processing pipeline for game models, with models being created in a normal 3D modelling application such as Blender, and being exported (along with equipment attachment point locations, animations and so on) to some intermediate format (possibly [COLLADA](https://collada.org/mediawiki/index.php/COLLADA_-_Digital_Asset_and_FX_Exchange_Schema)) and then processed by a command line tool to generate an efficient bianry model format. Rendering will become simpler and gain support for a standardised set of materials. LMR may be retained as a mechanism for procedural modelling (e.g., generating randomised buildings)
