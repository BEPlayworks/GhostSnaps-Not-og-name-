# GHOST SNAPS — Simple 50-Item Improvement List

**Purpose:** A clear master checklist for improving GHOST SNAPS. The list is ordered from highest priority to lowest priority.

## Priority 1 — Make the game reliable and secure

1. Test saving and loading under difficult conditions.
2. Check every remote event for exploits and invalid requests.
3. Test the camera system against cheating and impossible shots.
4. Balance prices, rewards, and income across the whole game.
5. Improve the new-player tutorial.
6. Make the first five minutes fun and easy to understand.
7. Test and improve mobile controls.
8. Test multiplayer gameplay with several players.
9. Test what happens when models or assets fail to load.
10. Measure and improve game performance.
11. Test old player saves after game updates.
12. Find and fix progression blockers and softlocks.
13. Test server shutdowns and player reconnects.
14. Test ghost spawning in busy and empty servers.
15. Complete a full playthrough test with a new player.

## Priority 2 — Improve gameplay and progression

16. Add more unique ghost behaviors.
17. Make rare and legendary ghost encounters more exciting.
18. Give ghosts more personality through animations.
19. Make each rarity easier to recognize.
20. Improve camera upgrade reveals and previews.
21. Make every camera upgrade feel worthwhile.
22. Add more rewards between arena unlocks.
23. Give players reasons to revisit older arenas.
24. Add collection achievements.
25. Improve ghost storage and organization.
26. Add more plot customization.
27. Make collecting passive income more satisfying.
28. Add daily and weekly challenges.
29. Improve the King Gloom event.
30. Add more ways for players to interact.

## Priority 3 — Improve visuals, animations, and audio

31. Improve every ghost's idle, movement, and special animations.
32. Add more ghost facial expressions and reactions.
33. Improve the ghost photo-capture animation.
34. Improve camera raising, focusing, zooming, and shutter animations.
35. Create unique 3D models for all eight cameras.
36. Improve the design and detail of all six arenas.
37. Give every arena its own lighting and atmosphere.
38. Improve particles and visual effects.
39. Add and improve sound effects throughout the game.
40. Add distinct music for arenas, menus, and events.

## Priority 4 — Polish and prepare for release

41. Review and improve every UI screen and menu.
42. Create a consistent color system.
43. Improve text readability and accessibility.
44. Improve the loading screen.
45. Improve arena entrances and transitions.
46. Add more collectibles and exploration rewards.
47. Add more rotating events.
48. Add a complete in-game help guide.
49. Review fair, optional monetization ideas.
50. Complete a release-readiness test of the entire game.

---

# Detailed Project Summary and Development Brief

Use this section as the background information when asking ChatGPT to create a detailed Claude prompt, development plan, or implementation prompt.

## 1. What GHOST SNAPS is

GHOST SNAPS is a Roblox ghost-photography and collection simulator. Players explore themed arenas, find ghosts, photograph them, earn currency and experience, collect different ghost types, and use their collection to generate passive income. Players upgrade cameras and other equipment, improve their plots, complete collections, and unlock new arenas.

The game should feel like a polished, replayable Roblox simulator. The goal is not to replace its existing identity or rebuild it from scratch. The goal is to improve its reliability, depth, presentation, and overall quality while protecting working systems.

## 2. Main gameplay loop

The core loop is:

1. Explore an arena.
2. Find ghosts with different rarities, sizes, variants, and behaviors.
3. Use the camera to aim, focus, zoom, and photograph ghosts.
4. Earn rewards and add captured ghosts to the collection.
5. Display ghosts on the player's plot.
6. Earn passive income from displayed ghosts.
7. Upgrade cameras, equipment, storage, and plots.
8. Complete albums and achievements.
9. Unlock new arenas and discover more ghosts.
10. Participate in events and multiplayer activities.

Improvements should make this loop clearer, more rewarding, and more enjoyable without making progression unfair or excessively grindy.

## 3. Existing content and systems identified in the supplied scripts

The supplied combined script file contains 26 Luau scripts. The configuration includes:

- Eight camera tiers.
- Five boot tiers.
- Seven plot-capacity tiers.
- Six arenas.
- Twenty-five configured ghost definitions.
- Five ghost rarity levels: Common, Uncommon, Rare, Legendary, and Titan.
- Four ghost sizes: Normal, Big, Huge, and Titanic.
- Five variants: Normal, Shiny, Golden, Diamond, and Rainbow.
- Multiple ghost behaviors, including Friendly, Sleepy, Shy, Playful, Bouncy, Diver, Guardian, and Titan.
- Four configured server-wide events: Golden Hour, Giant Invasion, King Gloom, and Star Shower.
- Ghost albums, research, passive income, daily rewards, gifts, chests, sparks, and other progression/economy systems.

The six configured arenas are Grumble Graves, Candy Kingdom, Frost Peak, Coral Cove, Lava Forge, and Starfall Galaxy. Their configured capture requirements increase as players progress.

The code is organized across shared configuration/assets, server-side systems, and client-side systems. The named systems include Data, Capture, Economy, Events, Ghosts, Property, Arenas, World, Camera, GhostVisuals, Interface, Menus, Photo, Play, Props, and Models.

## 4. Important existing technical foundations to preserve

The supplied code already contains systems that should be investigated and improved rather than casually replaced:

- **Data:** Includes session locking and save migrations. Thoroughly test saving, loading, failed requests, server shutdown, reconnects, and old save versions.
- **Capture:** Performs server-side checks involving camera ownership, shot origin, aim, timing, zoom, focus, range, visibility, deck position, and ghost state. Preserve server authority over rewards and capture validation.
- **Models:** Uses Roblox EditableMesh functionality with a simpler parts-based fallback. Test both paths, permissions, device support, and memory use.
- **Props:** Includes chunk-based nearby rendering. Profile the current approach before replacing it.
- **Config:** Centralizes important progression and gameplay values. Balance related values together rather than changing prices or rewards in isolation.
- **Client/server split:** Keep important economy, ownership, saving, and capture decisions on the server. Client-side visuals should not be trusted for rewards or progression.

Specific configuration details to verify:
- The configuration identifies the build as `DEV 4 Development Tester`.
- The configured save name is `GhostSnapsDEV`, with a separate Studio suffix. Confirm production save configuration and migration plans before release.
- `StudioCaptures` lowers the second arena requirement to five captures in Studio. Confirm production uses the intended real requirement.
- `SoundsId` is empty. Identify which sounds currently work, configure the custom sound bundle if intended, and test every sound trigger.
- The game has a starter-music fallback and volume setting. Confirm music behavior and player volume controls.

These are observations from the supplied source file, not proof that a feature is broken or absent in the running game.

## 5. What each priority group is trying to accomplish

### Priority 1: Reliability, security, and testing

Before adding more content, make sure the existing game works reliably. Test saving and loading, remote-event security, camera validation, economy balance, ghost spawning, multiplayer, mobile controls, asset failures, and performance. Test the full experience with a fresh account. Record reproducible bugs and fix the most serious ones first.

### Priority 2: Gameplay and progression

Make the game more interesting to play over time. Ghosts should feel different from one another, rare encounters should feel special, camera upgrades should be meaningful, and players should have clear goals between major arena unlocks. Improve collection management, plot customization, achievements, challenges, social play, and special events. Balance rewards so players feel progress without making the game pay-to-win or overly grindy.

### Priority 3: Visuals, animations, and audio

Give the game a consistent, memorable visual identity. Review every ghost animation, facial expression, camera animation, capture sequence, arena, lighting setup, particle effect, sound effect, and music track. Each arena should feel distinct. Ghosts should have personality. Camera actions and rare discoveries should feel satisfying. Audio should reinforce gameplay and provide useful feedback without becoming repetitive or overwhelming.

Use Blender for suitable custom assets, such as ghost models, camera models, landmarks, props, and environmental decorations. Check that any Blender-created asset can be imported into Roblox, is appropriately optimized, and fits the existing asset architecture. Do not create assets merely for decoration if they harm performance or readability.

### Priority 4: UI, accessibility, content, and release polish

Make all menus and screens feel like one coherent game. Use a consistent color system, readable text, clear buttons, useful feedback, and responsive layouts. Improve loading and arena transitions. Add content only when it supports the core loop. Review optional monetization for fairness. Finish with a complete release test across devices and multiplayer conditions.

## 6. Visual and audio quality standards

When reviewing visuals, check:
- Model quality, proportions, silhouettes, materials, textures, and consistency.
- Whether each ghost is recognizable from a distance.
- Whether each arena has a distinct theme, palette, landmark, and atmosphere.
- Lighting, fog, shadows, color correction, and readability.
- Animation smoothness, timing, transitions, and personality.
- Particle effects for clarity and performance.
- UI spacing, hierarchy, icon consistency, typography, contrast, and scaling.
- Whether important information can be understood without relying only on color.

When reviewing audio, check:
- Camera focus and shutter feedback.
- Capture success and failure feedback.
- Rarity and discovery sounds.
- Purchases, rewards, coins, unlocks, and collection completion.
- Ghost movement and appearances.
- Arena-specific background music and event music.
- Volume settings, sound overlap, repetition, and appropriate licensing/Roblox asset permissions.

Do not invent sound IDs or assume an asset is usable. Verify that chosen assets are available and permitted for the experience.

## 7. How development should be managed

The original game must be protected.

- Keep the original Roblox place and original scripts unchanged.
- Use a separate development/test place for experiments.
- Use a separate Git branch for each substantial feature or improvement.
- Create a commit or backup before changes.
- Have Claude inspect the relevant scripts and explain its proposed changes before editing.
- Implement one feature or tightly related group at a time.
- Ask Claude to list every file changed and explain why.
- Test changes in Roblox Studio before moving them into the main development branch.
- Test multiplayer, mobile, and performance where relevant.
- Compare before-and-after behavior and visuals.
- Do not merge changes that fail tests.
- Keep a changelog and a list of known issues.

## 8. What a future Claude implementation prompt should require

When turning this roadmap into a prompt, instruct Claude to:

1. Read the complete repository and this roadmap before doing any work.
2. Map each of the 50 items to the actual scripts, modules, assets, and UI involved.
3. Mark each item as implemented, partially implemented, missing, or requiring in-game verification.
4. Give evidence: file names, relevant functions, configuration values, and code paths.
5. Identify dependencies, risks, and the best implementation order.
6. Separate confirmed code problems from ideas and items that require playtesting.
7. Recommend measurable acceptance tests for each task.
8. Do not edit code during the initial audit and planning phase.
9. Do not overwrite, delete, or restructure existing systems without a clear reason and approval.
10. After the plan is approved, work in small changes on the development branch and test each change before continuing.

## 9. What success looks like

GHOST SNAPS should become a stable, polished, easy-to-understand, replayable ghost-photography simulator. Its core loop should be satisfying, progression should feel fair, ghosts should have memorable personalities, arenas should feel distinct, audio and visuals should reinforce gameplay, and the experience should work reliably across desktop and mobile devices.

The most important rule is to improve the existing game systematically. Do not rewrite working systems just to make the code look different. Protect player data, preserve server-side security, measure performance, and prove each change works before merging it.
