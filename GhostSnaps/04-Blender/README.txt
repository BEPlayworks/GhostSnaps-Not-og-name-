BLENDER   /   Models and acting studies

Open Art/Collection.blend in Blender. It is self-contained with the palette packed. G01 Boo is visible. The other 36 collections are hidden so they can share one portrait position. In the Outliner, use the filter to show the monitor and camera restriction columns. Disable the previous collection, enable the monitor for your chosen one, then enable its render camera icon if rendering. Frame the selection. Use Material Preview. Scrub the timeline at 30 fps. Boo waves and blinks, X01 Cowboy tips his hat and E01 King opens his gauntlets and bows. Other poses are future art directions in Catalog.json. The character outfits are original first drafts.

Renders holds 512×512 transparent PNGs for Figma and Studio. Models has 37 static glTF models in separate rigid parts with a shared palette. These are unskinned meshes, with no Roblox animation IDs. Keep the .bin sidecar and Palette.png in the same directory as each .gltf. Import only the chosen .gltf. The top-level Palette.png is a backup of the texture. Use the prepared PNGs for consistent framing. If re-rendering a new subject in the .blend, reframe the orthographic camera for its silhouette.

Optional rebuild for an experienced operator
BuildCollection.py is included for reproducibility. A rebuild is unnecessary for viewing. It must run as a fresh background Blender process with the factory startup file. It will refuse an existing output directory. In a terminal opened in this folder, if Blender is on PATH, the command is
blender --background --factory-startup --python-exit-code 1 --python BuildCollection.py -- Art-v2
Use only a new output folder. Do not run this script inside a live Blender MCP session. A new build changes neither your old Boo prototype nor Test Game. The generated file is from Blender 4.3.2. Your 5.3.1 installation was not exercised. If its Python API differs, the existing source models and renders remain available.
