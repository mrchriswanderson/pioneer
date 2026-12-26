---
name: transparency
description: "Not updated since addition of alpha test - see this thread: http://spacesimcentral.com/ssc/topic/3358-using-blender-to-create-models/"
metadata:
  status: unmarked
  title: "Transparency"
  source: "https://wiki.pioneerspacesim.net/wiki/Transparency"
  revision: 977
  revised: 2013-02-22
  license: CC-BY-SA-3.0
  categories: ["Art"]
---

# Transparency

Not updated since addition of alpha test - see this thread: <http://spacesimcentral.com/ssc/topic/3358-using-blender-to-create-models/>

Overall transparency of a mesh is controlled by the 'opacity' setting in the .model file. See [Model system](model-system.md)

At the default of 100, the mesh is fully opaque, and the texture's alpha channel is ignored. Below 100 the mesh starts to become transparent, and the alpha channel can be used to increase transparency in specific areas.

Set opacity to 99 if you want the mesh to be opaque overall, but have transparent parts set by the alpha channel.

Alpha checks slow down rendering, so any part of a model using an alpha channel should be a separate mesh with its own texture.
