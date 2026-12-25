# Northlight Fix 2

**CLAUDE-1 | T-022 | 2026-12-25 | Approved by DEV-1 | PROPOSED prototype, not part of DEV 4**

A copy of [Northlight Fix 1](../Northlight-Fix1/README.md) with one more fix. Fix 1 and the original are unchanged. Use this copy for playtests.

**To play:** open `Northlight-Fix2.rbxlx` in Roblox Studio and press Play. The controls are in [OPEN-FIRST.txt](../Northlight/OPEN-FIRST.txt). It has no sound yet.

| Fix | Before | Now | Script |
|---|---|---|---|
| 3 | Scrolling in on a ghost away from the center threw it to the other side of the screen | The spot under the cursor stays under the cursor, zooming in or out. At the zoom limit the camera stays still | `Viewfinder.client.lua` |

`Studio/` holds the scripts. They match the ones inside the place file. `Server.server.lua`, `Field` and `Rules` are the same as in Fix 1.

**Tested:** VERIFIED by CLAUDE-1 in Roblox Studio on one PC, 2026-12-25, with scripted mouse input in a 969 by 621 view. The aimed spot drifted 0 pixels on the left side and near the bottom right corner, with slow and fast scrolling. Extra scrolls at 2x did not move the camera. Zooming back out returned to the starting view. Drag, Q and the + button still work. One photo of an off-center ghost at 2x was accepted.

**Known limit:** if the camera is already turned as far as it can go, zooming near that edge still lets the spot slip (241 pixels in one test). The camera cannot turn further.

**Not tested:** a real player, touch, controller, the - button, Reduced motion, other screen sizes, longer lenses, two players and frame rate. Pinch to zoom does not exist yet. The Fix 1 tests (17 photos, Lucky Snaps, respawn) were not repeated.
