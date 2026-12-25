# Ghost Snaps DEV 4: development log
25 December 2026. Not published. Original Test Game and DEV 3 were not changed.

## What changed from DEV 3
- **Arenas:** each one now has a player area, a raised photo deck and a ghost field that players cannot enter.
- **Camera:** rebuilt with zoom, steady aim, focus colors with shapes and words, and phone and controller controls. The server checks every photo.
- **Shot quality:** Good 1.0x, Great 1.15x, Perfect 1.3x, plus a bonus for far shots.
- **8 cameras:** each has more range, more zoom, faster focus and less shake than the last (85 studs and 2x, up to 210 studs and 9x).
- **Unlocking arenas:** by total captures instead of coins. Gate board, progress bar and unlock screen are new. Nobody is moved without pressing the button.
- **Settings:** new switches for camera sway and big effects.
- **Kept:** ghosts, shop, boots, ghost spots, album, requests, events, King Gloom, music, and the save name.

## Captures needed
| Arena | Captures | Estimated nonstop play |
|---|---|---|
| 2 Candy Kingdom | 50 (5 in Studio only) | 6 to 9 min |
| 3 Frost Peak | 200 | 24 to 37 min |
| 4 Coral Cove | 600 | 1.2 to 1.9 h |
| 5 Lava Forge | 1,500 | 2.9 to 4.6 h |
| 6 Starfall Galaxy | 3,500 | 7 to 11 h |

Times come from a simulation at 7 to 11 seconds per capture, not from real players. The example value of 10,000 for the last arena would take about 20 to 30 hours at that speed.

## Problems found while testing, now fixed
- New golden, diamond or rainbow ghosts could leave frozen copies that could not be photographed. The same code is in DEV 3, which was left alone.
- The camera could lock onto a ghost that was too far away while a closer one was in the middle.
- The player stayed invisible after putting the camera away.
- Invisible walls blocked photos.
- Phone: the hint covered the camera button, the travel menu was cut off, and SNAP touched the jump button on tablets.
- The five known issues: fountain in the way, phone button overlap, ground too bright, hint over signs, shrinking button text.

## Tested in Roblox Studio
- First capture with normal key presses and one click, no aim helper: 5.35 s and 8.13 s after getting control in the last two runs. The run before the targeting fix missed its first photo.
- Later captures used a test-only aim helper that is not in the game file.
- Near, middle and far photos, out of range, blocked view, fast clicking, big ghosts, King Gloom.
- Walking, jumping and teleporting into the field or a locked arena: all stopped (checked on an earlier DEV 4 build).
- Unlocking and entering arena 2, buying the second camera, crate, lanterns, settings, reset while aiming, chat.
- Simulated iPhone 7, iPhone 16 Pro Max and iPad. Controller triggers and D-pad by simulated input.
- Speed on this PC: 60 fps, slowest frame 36 ms in the last run. About 3.4 GB memory, which includes Studio itself.

## Not tested
- A real phone, a real controller, two or more players, real saving, and playing arenas 3 to 6.
- Whether a new player understands it without help.

## Files
- Game: `GhostSnapsDEV4_GameplayPrototype.rbxl`
- Backup of DEV 3: `Backup\GhostSnapsDEV3_Backup.rbxl`
- Changed scripts: Config, Shared, WorldModels, Main (server), Data, Ghosts, Capture, Economy, World, Events, ClientMain, Camera, Interface, Photo, Menus, GhostVisuals, Props, Play. New: Arenas, Gates, FirstRun.
- Built with scripts and Roblox Studio. Blender and Figma were not used for DEV 4.
