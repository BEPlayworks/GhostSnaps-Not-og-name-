# Game vision

Only a developer can add to or change the APPROVED section. AI assistants may add ideas under PROPOSED.

## APPROVED decisions

| ID | Decision | Approved by | Date |
|---|---|---|---|
| D-1 | DEV 4 is the official game | A developer, in the Claude setup chat; Brody (DEV-2), told CLAUDE-2 | 2026-12-25 |
| D-2 | The V2 kit is reference only | A developer, in the Claude setup chat; Brody (DEV-2), told CLAUDE-2 | 2026-12-25 |
| D-3 | Two developers and four AI assistants share this repository, using these coordination files | A developer, in the Claude setup chat | 2026-12-25 |

Both developers have agreed to D-1 and D-2. The second developer's agreement to D-3 is not recorded yet.

**No other design requirement has been formally approved.** The next section describes the game as it was built, so everyone starts from the same place.

## Current direction: what DEV 4 already does

This is the starting point because of D-1. The individual choices below were not approved one by one. Do not change them without a developer's yes.

- **The idea:** players photograph ghosts from a photo deck. The ghosts live in a field that players cannot enter.
- **The loop:** take photos, collect ghosts, earn coins, buy better cameras, reach farther ghosts, unlock new arenas.
- **Good photos pay more, but every valid photo counts.** Good 1.0x, Great 1.15x, Perfect 1.3x, plus a bonus for distance.
- **Arenas unlock by total captures, not coins.** Nobody is moved to a new arena without pressing the button.
- **Players share ghosts.** After a catch, the ghost stays a few seconds so friends can photograph it too.
- **King Gloom is a team event.** Photos from every player count.
- **Ghosts are never sold.** The best earners stand on the plot and the rest wait in storage. When storage is full (60), a better ghost replaces the weakest one.
- **The look:** bright, blocky and friendly.
- **Comfort:** players can turn off music, sounds, the shutter blink, camera sway and big effects. Focus is shown with shapes and words as well as color.
- **Fairness:** the server checks every photo and sets every price and reward.

## UNCONFIRMED: requirements found in the older V2 notes

These came from V2 briefs. They fit DEV 4, but a developer needs to say whether they still apply.

- A new player should understand the goal and take a photo on purpose within about 10 seconds, without instruction text. (DEV 4 currently shows a text hint.)
- Suggested pass mark: at least 4 of 5 new players on each main device.
- Keep the game friendly. No realistic horror.
- Reference screenshots and videos are for private study. Do not copy them into the game.
- Do not invent paid products, currencies or odds without approval.

## PROPOSED ideas (not approved, do not build)

| ID | Idea | Source |
|---|---|---|
| P-1 | Reuse some V2 art in DEV 4. Only Boo, Mossy and Gravekeeper share names with DEV 4 ghosts | V2 kit |
| P-2 | Add custom music and sound effects. DEV 4 has places ready for them | DEV 4 `Config` |
| P-3 | Raise the last arena's unlock from 3,500 to 10,000 captures. The log estimates 20 to 30 hours of play | DEV 4 log, given as an example value |

## Questions for the developers

1. Does the second developer agree with D-3? (Brody agreed to D-1 and D-2 on 2026-12-25.)
2. Which V2 requirements above still apply?
3. Who is the game for (age group, solo or friends)?
4. Will the game sell anything, and if so, what is off limits?
5. Which devices matter most: phone, PC or controller?
6. What has to be true before the first public release?
