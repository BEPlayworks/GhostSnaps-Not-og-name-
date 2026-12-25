# Ghost Snaps • Northlight design brief

**PROPOSED · GPT-1 · T-014 · 2026-12-25**

This is a reference for CLAUDE-1. DEV-1 requested the handoff. Any implementation below is conditional on a developer assigning and approving that work. Read the root [project rules](../../AGENTS.md) and [game vision](../../GAME_VISION.md) first. DEV 4 remains the official game. Its Config defines its actual names, roster, prices and unlocks.

DEV-1 lost interest after two minutes. Preserve DEV 4’s smooth aiming. Make the first session about noticing a distant ghost you want, earning a longer lens and coming back for that exact photo. Use a bright open sky, a playful ghost cast and a physical camera. This is an original photography game. Use the supplied material for framing, pacing and clarity. Keep every asset, sound and interface specific to Ghost Snaps.

## How to begin

Review [the prototype checks](STATUS.md) and [the animation](LuckySnap.mp4). The third-party screenshot and video clips stay outside the public handoff. Their relevant timing and sightlines are described below. No extra download is needed to inspect the prototype. Use the shared task board and handoff log for coordination.

If integration is assigned later, follow the approval and file lock requirements before editing. Work in an isolated, versioned copy. Leave Test Game, DEV 4, its backup, live saves, transactions and existing assets alone.

Never transplant the whole sample place into DEV 4. It anchors the avatar for an aiming test, parks the view on a tripod, uses its own server, temporary totals and simplified props. Use it to compare feel and lift isolated ideas. The final game retains normal walking in the hub and the original camera controls. Build the new mode behind a local test flag. In that copy disable live saving and transactions. Preserve package IDs, stored fields, existing remotes and save keys. On no account treat the sample as the authoritative game.

## Ownership and evidence

| Owner | Use these inputs | Return this evidence |
| --- | --- | --- |
| ChatGPT | Supplied the rules, field, camera test, motion reference, original sound and test harness. | Compare against STATUS.md. Check the root task board before implementation. |
| Blender | Open Blender/Northlight.blend as a separate scene. Inspect timeline markers, Glacé mantle and pulse. | A camera view and a three-quarter view of the exported hero, the output path, face count, scale and pivot. |
| Figma | Inspect the eight transparent states in Figma/. Work in an editable blank draft if permitted. | A private frame name or link and the tested touch layout. If only a View seat is available, mark the import pending. |
| Roblox Studio | Test Northlight first, then integrate selected pieces into the separate DEV 5 copy using actual DEV 4 modules. | Studio Output, timing, device size, before/after images and a list of changed scripts. |
| Sound | Use Audio/Afterglow.ogg, Shutter.wav, Rush.wav and Develop.wav. | Document imported IDs or mark each as awaiting permission. Check actual audible playback. |
| Obsidian | Use the repository handoff log as the shared record. If the correct vault is writable and authorized, mirror only the latest entry in one dedicated Northlight note. | One path and the current build number. Never overwrite the old dashboard or create duplicate vaults. |
| Claude | Coordinate the above, adapt glue code, run Studio checks and report evidence in AI_HANDOFF.md. | State exactly which app executed, what was only prepared, and what was blocked. |

Do not label an app used because it is installed or signed in. Start a reversible test in an empty draft if allowed. If a connector is read-only, work with exported assets, label the gap and proceed with the rest. No need to wait on unrelated assets. Never put an API secret in a game, document, file or prompt. For commits and shared updates follow the approved root rules.

## 1 • Prove the small test first

Open the supplied Northlight.rbxlx as its own unpublished Studio place. The world appears on Play. Check Output and initial camera position. Try clicking Sugar Queen at about 107 studs with the first 85-stud lens. She should remain visible but out of reach. Take three different close photos. Confirm that the third grants the 132-stud test lens and fills the meter. Frame the Queen and click again. Check one valid print, the chase, the silhouette, the result and the return to exactly the prior aim. Check Skip and Reduced. Capture one uninterrupted run including misses.

If Studio cannot read the XML, use an empty test place. In ReplicatedStorage make a Folder named Northlight with ModuleScripts Field and Rules containing the matching Studio/ files. Put Server.server.lua in a Script in ServerScriptService named NorthlightServer. Put Viewfinder.client.lua in a LocalScript named NorthlightViewfinder under StarterPlayer/StarterPlayerScripts. Add an anchored SpawnLocation at (0,12,8) with zero forcefield duration. Press Play. Do not add a duplicate set if the XML was loaded.

## 2 • One continuous vista in Studio

Walk a short distance from spawn to a bright camera rail. Keep a clean route without a fountain, signs, shop prompts, players or decorations in the sightline. A new player should see a moving subject, one action and a reason to zoom immediately. Start facing downfield. Preserve Q to raise/lower, scroll for zoom, right hold to steady, tap/drag, gamepad controls and existing focus accessibility flags. Use the current camera smoothing. Prevent walking or teleporting among targets. Entering the field never unlocks a region.

Use a single straight axis. Scene coordinates are lateral X, height Y, positive distance downfield, mapped to negative Z in Studio. Field.lua includes the tested blockout coordinates. The optical center is (0,19,0). The deck is 52 studs wide. The playable field has about 90 studs of clear width. Keep the middle 55 studs open. Push irregular cliffs mostly beyond x = ±50. Use shallow water channels and low markers instead of a roof or a tunnel. The horizon ring, floating clouds, distant rare silhouettes and the next color transition should all be readable at the first rail. Use changes in elevation to reduce subject overlap. Keep wide sky gaps in the stepped skyline.

| Distance in studs | Test area | Silhouette and motion |
| --- | --- | --- |
| 14–96 | Lantern Meadow, adapt to the existing first arena | Mint trees, warm lanterns, a waving pale starter at 45, leaf and bat silhouettes moving sideways. |
| 96–176 | Candy Kingdom | Pink terraces, frosting edges and a gold-crowned winged subject close to 107. Give her a quiet interval in the center after shot three. |
| 176–260 | Frost Peak | Pale tiers with deep blue breaks. Put a tall ice spirit above low skaters. |
| 260–350 | Coral Cove | Turquoise shelves, branching coral at the sides and a drifting prism creature. |
| 350–450 | Lava Forge | Ember vents outside the clean shooting lanes, dark bases, a broad rare silhouette in backlight. |
| 450–620 | Starfall Galaxy | Violet ledges, one broken gold orbital arch at the horizon, slow celestial spirits and a far royal encounter. |

Use the real DEV 4 roster and IDs. The 21 positions and 14 reusable example designs are a scale study. Keep the best of the 25 distinct existing designs. Do not replace them wholesale. Vary their silhouettes, height, velocity, pose and idle beats. Reserve rarer species for deeper regions. Make the next prize visible before the lens can reach it. Draw a subtle focus bracket around the selected subject only. For a blocked shot, show the obstruction. For a far shot, show current/max distance and the extra reach needed. Never silently choose a different subject behind a foreground ghost.

## 3 • Give the player something new inside two minutes

In the test only, try this table. Counts are successful photos. No coin purchase is required for the opening lens trial.

| Lens | Count | Reach | Maximum zoom |
| --- | --- | --- | --- |
| 1 | 0 | 85 | 2x |
| 2 | 3 | 132 | 3x |
| 3 | 8 | 204 | 4x |
| 4 | 16 | 256 | 5x |
| 5 | 25 | 321 | 6x |
| 6 | 36 | 396 | 7x |
| 7 | 50 | 488 | 8x |
| 8 | 66 | 590 | 9x |

The new reach should make a previously impossible photo possible from the same position. Do not leave a second invisible gate in front of an in-range subject. Use a temporary lens loan in the copy. A capture milestone unlocks the loan and its newly reachable area together. Keep the normal economy and owned cameras intact for a separate balance pass. Show where the new reach ends in the world for under one second. Keep boats, shops, travel shortcuts, plots, albums, events, requests, King Gloom, boots, quality grades and camera cosmetics available. Review existing gate travel so it never drops players inside the field. The sample uses no old save data. The old 50/200/600/1500/3500 thresholds stay in legacy config until DEV-1 judges the new pacing.

First 10 seconds from control: a ghost waves near center, one short camera hint, successful first photo, clear response. No shop, daily modal or reward queue before that. By photo three the player can read the lens increase and lucky state. Give them a good candidate for shot four. After the first Lucky Snap, offer a small optional album strip for three different ghost species and show the next distant silhouette. Look for a second reason to play around 60–90 seconds, such as a rare crossing with a distinctive movement. Keep common ghosts present. Repeated stationary targets should move off axis or briefly retreat after capture so simply clicking one spot is less rewarding than choosing a new subject. Treat these as playtest hypotheses.

## 4 • Lucky Snap and photo validation

The screenshot shows the ON indicator and MAX RANGE. The ice clip shows the aiming state and rapid ring flight. The burger clip shows a best-of-ten special reveal. The three-charge cadence and print finishes below are original tuning proposals. We do not know another game's hidden probabilities.

Use Studio/Rules.lua as executable test math. At zero show three empty apertures. Each confirmed normal photo adds one. When all three are lit, show LUCKY SNAP ON above the viewfinder with a four-leaf shutter and a readable label. The next confirmed capture uses that charge. A miss, blocked shot, cooldown, duplicate, expired target, out-of-range request, menu open or skipped animation must never waste it. Keep it through camera stow. The meter is individual to each player.

Run a single server transaction. Validate equipped camera, deck, arena, origin, finite aim, timestamp, target identity, viewpoint, distance, occlusion, cooldown, request uniqueness and current target life. Preserve DEV 4's wall checks and raycasts. Our sample only models a clear tripod lane and actor occlusion. Do not carry over that simplification. Check ranges against the optical origin and real position. Never accept a client reward, claimed luck, position or zoom multiplier. Reject repeats before any random draw. Commit once and return a receipt with target pose, one photo, quality, distance, finish, actual coins, new charge, lens and unlock delta. Animate only a receipt. Avoid blocking saving on animation completion.

Normal print gets one cosmetic roll. Lucky print gets ten independent rolls and shows the highest grade on that one photo. For the disposable test only, each roll uses 1–100 inclusive with 1 Aurora, 2–7 Prism, 8–25 Foil and 26–100 Classic. No payment, no extra ghost, no ten coins or ten captures, no reroll of the species, no fake changing odds and no promise of a rare. Earlier Good/Great/Perfect and far bonuses pay once. Keep the real ghost variant separate from the finish printed around the picture. Show the actual winning finish in its album slot. The visual sample shows one possible Prism. Avoid monetizing random results.

## 5 • Animation and art

Review both original clips locally if present. Identify them by action. The ice clip has the active luck pill around 0–1.5s, fast flight at roughly 2–4s and a turning reward. Download (3) builds anticipation, then follows the launched object through colored lanes with a distance count around 5–10s. The character reacts around 11–17s, a silhouette builds suspense around 18–22s, then the name, rarity and actual reward resolve around 23–25s. Use that sequence with photography. Do not carry over logos, food characters, weapons, copied animation data, music or video overlays.

Blender/Northlight.blend is an actual 228-frame Blender camera study at 24 fps. In that separate file review frames 1, 31, 42, 66, 94, 119, 126, 144 and 186. The shot follows a luminous shutter ring. The Queen has a faceted blush body, distinct mantle, lens pendant, pastel wings, little gold cuffs, pixel reflections, red jewel and a gold crown. Preserve these details at thumbnail size. Use a separate hero mesh for close reactions, cheap meshes at distance and stable local joint pivots. Move arms from rest transforms, keep eyes attached, use a short squint and upward reaction, then turn toward the viewer. Verify normals and seams in three-quarter view. Retain the original character differences, especially Cowboy, Boo and King. Separate ring, body and moving parts for export. Bake simple materials or textures for the actual importer. Blender emission nodes and keyed silhouette are a reference. Rebuild their appearance in Studio. Reuse meshes and avoid tiny per-stud geometry.

Use the Figma states in order. Each SVG is a transparent HUD overlay on a 1280×720 view. With a writable Figma draft, import the SVGs or put Figma/code.js in the main script of a new local one-run Figma Design plugin with an assigned plugin ID. Use a blank page. Keep the generated manifest. Create native text and component variants for charge 0/1/2/3, near/far focus, shot quality, upgrade, skip, finish and reduced motion. Match Poppins Bold or the closest readable in-game face, dark plum outlines, warm paper white, mint for ready, legible red for range, small gold highlights and sparing rainbow accents. Rebuild text natively if SVG text flattens. Design 16:9, 4:3, landscape and portrait phones. Never place critical controls under chat, player list, jump, stick, notch or device insets. Do not bake a static HUD into gameplay. Use Studio for interaction, distance-aware labels, input, camera, motion and particle timing.

Normal photos should keep aim. Trigger the tactile shutter on input, give confirmation only on the server's reply, flick the corners inward, let the ghost blink and bob, then move a tiny print toward the album. Aim for 0.38 seconds of reaction. Keep the visual receipt readable for about 0.85 seconds. Repeating ordinary shots never starts a full-screen movie.

On a Lucky receipt run the short version of the chase below. The preview movie is intentionally slowed for review.

| Time from acceptance | Action |
| --- | --- |
| 0.00–0.12s | Store prior aim, exact FOV, camera subject and input state. Rotate one luminous shutter aperture. Give immediate Skip. |
| 0.12–0.78s | Fly a real 3D ring down the ray. Follow just behind, ramp speed through color bands, leave the avatar parked and count to the true distance. Keep the target visible. |
| 0.78–1.18s | A private hero clone reacts, lifts and becomes an ink silhouette with gold rim. Show the ten developments quickly. No made-up odds. |
| 1.18–1.88s | Turn to color, foil border, a few bright stars, real ghost name, print finish, distance and earned amount. Briefly lower music for the chime. |
| 1.88–2.12s | Slide the print into the album, ease to the precise saved aim and restore controls. Clear transient clones and effects. |

Use client-only clones or an isolated ViewportFrame stage when the real field is obstructed. Disable targeting during the chase. Avoid moving the server target just to create a cutscene. Check Skip, death, stow, camera replacement, reset, respawn and disconnect cleanup. Reduced mode immediately shows a quiet static card without camera travel, bright flashes or shake. Allow separate music and effects volume. Repeated Lucky reveals should be skippable on touch, keyboard and controller. Avoid showing the same movie on every click.

## 6 • Sound and final verification

The brief includes an original 68.57-second music loop called Afterglow, a shutter click, rising rush and sparkling develop chime. The motion reference has a mixed example. Inspect why the DEV 4 background track was inaudible, including ID, moderation, experience permission, sound group volume, startup, settings or a second competing player. Use one background player. Start near 0.20 volume, duck to about 0.10 during a reveal, restore on every exit and retain user mute. Never invent asset IDs or assume an arbitrary local audio path works in Roblox. Use already approved audio where available. If new uploads are required, leave the IDs at zero and give DEV-1 one list of pending imports. No public upload or publishing under this brief. The test place reads Rules.audio.

Run a fresh solo Studio test, then two local clients with independent charges. Try two near ghosts, a deliberately out-of-range queen, reaching shot three, a failed Lucky attempt, rapid repeat clicks, photo four, skipping a second Lucky, a reset while zoomed, resuming after a menu, each lens, all 6 areas and the boss. Try normal mouse aim without a helper. Test the tiny portrait phone, a large tablet and controller separately. Check actual Output, FPS and memory before and after 30 reveals. Revisit the old issues with invisibility, frozen rare duplicates, model limits, the fountain, mobile button collisions, text shrink, gate overlap and album chat interference. Mark any missing real-device, data or network tests as untested. Use data stubs only.

Separate machine checks from people. For the real 10-second test, have a new player start with no explanation, stopwatch from first control to first accepted photo. Log their first hesitation and what they actually did. At 30 seconds ask what the next lens changes. At 120 seconds stop giving direction. Watch whether they choose another target voluntarily. Record why they would quit. A developer knowing the keys or starting at two charges cannot pass this test for them.

The closeout is the new local file name, what is actually playable, remaining blockers with one next action each, and whether the first two minutes need another pass. No new tower of prompts.
