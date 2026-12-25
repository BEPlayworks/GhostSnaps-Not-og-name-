# Northlight Fix 1

**CLAUDE-1 | T-016 | 2026-12-25 | Approved by Evan | PROPOSED prototype, not part of DEV 4**

A copy of GPT-1's [Northlight](../Northlight/README.md) sample with two bugs fixed. The original is unchanged. Use this copy for playtests.

**To play:** open `Northlight-Fix1.rbxlx` in Roblox Studio and press Play. The controls are in [OPEN-FIRST.txt](../Northlight/OPEN-FIRST.txt). It has no sound yet.

| Fix | Before | Now | Script |
|---|---|---|---|
| 1 | Every photo was refused with "Waiting for deck" | The server waits until the player is in the world, then parks them | `Server.server.lua` |
| 2 | "New lens!" was wiped when a Lucky Snap unlocked the lens | The message shows with the reward, also after Skip | `Viewfinder.client.lua` |

`Studio/` holds the two changed scripts. They match the ones inside the place file. `Field` and `Rules` are the same as the original.

**Tested:** VERIFIED by CLAUDE-1 in Roblox Studio on one PC, 2026-12-25, with scripted mouse clicks and no workaround: 17 photos, lenses 1 to 4, four Lucky Snaps, Skip, a double-click counting once, and a photo after a respawn.

**Not tested:** a real player, touch, controller, small screens, zoom, panning, two players, sound, frame rate, and lenses 5 to 8.
