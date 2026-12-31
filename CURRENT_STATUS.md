# Current status

**Last updated:** 2026-12-25, by Claude (workspace setup)
**Current version:** DEV 4, a playable prototype. Not published, according to its log.
**Game file:** `GhostSnaps/DEV4/GhostSnapsDEV4_GameplayPrototype.rbxl`

Labels are explained in `AGENTS.md`, Rule 4.

## Where this information comes from

- **The log:** `GhostSnaps/DEV4/Development Log.md`, dated 2026-12-25. Everything marked VERIFIED below was tested by whoever wrote that log. Nobody has repeated those tests since.
- **The code:** Claude read `Config`, all the server scripts and most of the player scripts on 2026-12-25. `Interface`, `GhostVisuals`, `Play`, `Props`, `Models`, `Kit`, `GhostModels` and `WorldModels` were only searched or partly read.
- Claude did **not** run the game.

## VERIFIED in Roblox Studio (reported by the DEV 4 log)

| Feature | What the log reports |
|---|---|
| First capture | Real key presses and one click, no aim helper: 5.35 s and 8.13 s after getting control |
| Photos | Near, middle and far, out of range, blocked view, fast clicking, big ghosts |
| King Gloom | Tested. The log gives no details |
| Keeping players out of ghost fields and locked arenas | Walking, jumping and teleporting were all stopped. **Checked on an earlier DEV 4 build** |
| Arena unlock | Unlocking and entering arena 2 |
| Shop | Buying the second camera |
| World items | Crate and lanterns |
| Other | Settings, resetting while aiming, chat |
| Phone and tablet layout | **Simulated** iPhone 7, iPhone 16 Pro Max and iPad |
| Controller | Triggers and D-pad by **simulated** input |
| Speed | 60 fps on one PC, slowest frame 36 ms |

Later captures in those tests used a test-only aim helper that is not in the game file.

## IN CODE, UNTESTED (no test recorded)

- Arenas 3 to 6: Frost Peak, Coral Cove, Lava Forge, Starfall Galaxy
- Real saving, and upgrading saves from older versions
- Two or more players at once
- Buying cameras 3 to 8, boots and extra ghost spots
- Ghost plots and income over time
- Album pages and the 20% page bonus
- Requests, chests, stars and free gifts
- Events other than King Gloom: Golden Hour, Giant Invasion, Star Shower
- Choosing which ghost follows you
- Trampolines, speed arrows and double jumps

Some of these appear in `DEV4_Studio_screenshots.png`, but the log records no test of them.

## Never tested at all

- A real phone or a real controller
- Whether a new player understands the game without help. `GhostSnaps/06-Test/Trials.csv` is empty

## Not in the game

- **The new HUD and Camera Shop (T-026).** APPROVED by DEV-1 on 2026-12-28 for future integration, after playing the separate test place. Tested only in Studio on one PC. DEV 4 still has its own HUD and shop.
- **CaptureExperience V1 (T-027).** The whole capture loop in a separate test place. VERIFIED by CLAUDE-1 in Studio on 2026-12-28 on one PC with one player, mostly scripted. DEV-1 did not approve V1.
- **CaptureExperience V1.1 (T-027).** The improved version, also a separate test place. VERIFIED by CLAUDE-1 in Studio on 2026-12-28 on one PC with one player, scripted. A few slow frames are not explained. No person has played it. Not approved. DEV 4 still has its own capture.
- **CaptureExperience V1.2 (T-027).** The third version, also a separate test place. VERIFIED by CLAUDE-1 in Studio on 2026-12-29 on one PC with one player, scripted. No person has played it. All sounds are stand-ins. DEV-1 did not approve V1.2. DEV 4 still has its own capture.
- **CaptureExperience V1.3 (T-027).** The fourth version, also a separate test place. VERIFIED by CLAUDE-1 in Studio on 2026-12-30 on one PC, scripted, including a two-player test. No person has played it. All sounds are stand-ins. Not approved, waiting for DEV-1. DEV 4 still has its own capture.
- **Custom music and sounds.** `MusicId` and `SoundsId` in `Config` are empty. A Roblox library track plays, and a few basic sounds stand in. Most effects are silent.
- **Paid items.** A search of all scripts found no game passes or products.
- **The V2 Blender models.** DEV 4 builds its own models from code.

## Known risks and suspected bugs

Found by reading code. **Not confirmed in the game.**

| ID | Issue | Where |
|---|---|---|
| S-1 | Every new catch replaces the follower ghost the player chose | `caught` in the server `Main` script |
| S-2 | Catching King Gloom does not add to the captures that unlock arenas. This could be on purpose | `Events` gives the reward without calling `Arenas.count` |
| S-3 | A published game needs "Allow Mesh / Image APIs" turned on in its Security settings. Without it, players see plain blocks | Comment in `Models` |
| S-4 | All scripts live inside one `.rbxl` file, so GitHub cannot show or merge code changes | The repository |
| S-5 | `GhostSnapsDEV4_GameplayPrototype.rbxl.lock`, a temporary Studio file, was committed | `GhostSnaps/DEV4/` |
| S-6 | `START-HERE.txt` describes the old V2 trial and never mentions DEV 4 | `GhostSnaps/` |

## What the game contains

Numbers are from DEV 4's `Config` script.

| Arena | Captures to unlock | Regular ghosts |
|---|---|---|
| 1 Grumble Graves | 0 | Boo, Mossy, Peek, Gravekeeper |
| 2 Candy Kingdom | 50 (5 in Studio only) | Gummy, Swirl, Sundae, Queen Cupcake |
| 3 Frost Peak | 200 | Flurry, Waddle, Shiver, Big Yeti |
| 4 Coral Cove | 600 | Bubbles, Inky, Pinchy, Captain Bones |
| 5 Lava Forge | 1,500 | Wick, Magmo, Sizzle, Emberwing |
| 6 Starfall Galaxy | 3,500 | Comet, Orbit, Zorp, Nova |

- 1 boss: King Gloom, who appears in arena 1
- 8 cameras, 5 boots, and 4 to 10 ghost spots
- 5 colors (Normal, Shiny, Golden, Diamond, Rainbow) and 4 sizes (Normal, Big, Huge, Titanic)
- 4 rotating events

## Other material in the repository (reference only)

- `GhostSnaps/DEV4/Backup/`: DEV 3 backup
- `GhostSnaps/01-References` to `06-Test`: V2 design kit with 37 Blender models, 16 icons, 8 layout boards and briefs
- `GhostSnaps/FirstPhotoLite/`: a later fix for the small FirstPhoto trial. Its own notes say it still needs a Studio retest, and no result is recorded
