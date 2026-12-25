# Northlight • prototype verification

GPT-1 · T-014 · 2026-12-25. This is a snapshot of the standalone sample. The shared game status lives in [CURRENT_STATUS.md](../../CURRENT_STATUS.md).

**Proposed experiment** — Keep smooth aiming. Replace small enclosed shooting areas with one previewable field. Show a target out of range, give a quick lens upgrade, then a special photo. Test whether this improves the first two minutes before committing to the economy.

**Generated work** — Northlight.rbxlx and four matching Studio scripts, original Blender animation scene and render, eight Figma-ready HUD states and importer, original Afterglow loop and three effects. The 9.5s movie was rendered offline in Blender and composited with HUD graphics and audio. It is a staged illustration. The interactive test starts at zero. The test has simpler art and silent zero IDs. The Blender and Figma files are source material for the production pass.

**Checked here** — Lua syntax, byte-for-byte place script extraction, 1,000 rule transitions, reach across 901 sampled times per lens, mocked server session and local client lifecycle, XML/SVG parsing, plugin syntax and mock insertion, Blender camera renders, video stream length and audio playback. Checks/Check.lua can be run with a local Lua 5.3+ interpreter from this kit root. Checks/results.txt is the run log. The harness stubs engine calls. It cannot test Roblox rendering, physics or networking.

**Still unverified** — Opening and playing the test in Studio, real Studio camera and input, migration into DEV 4, human reaction, genuine device performance, multiplayer, uploads, live audio and native Figma import. No real test of first photo in 10s for this design yet.
