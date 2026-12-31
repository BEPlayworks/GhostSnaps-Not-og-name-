# Task board

**Before starting:** get the latest version from GitHub, check "File locks" and "In progress", then claim your task. See Rules 1 and 2 in `AGENTS.md`.

**Task numbers:** use the next free number. If two people pick the same one, the later push changes theirs.

## File locks

Only the lock holder may edit that file.

| File | Locked by | Since | Task |
|---|---|---|---|
| `GhostSnaps/DEV4/GhostSnapsDEV4_GameplayPrototype.rbxl` | Free | | |

## In progress

| ID | Task | Owner | Started | Files or systems |
|---|---|---|---|---|
| T-027 | CaptureExperience V1: the whole capture loop in its own test place (platform, camera equip, aiming, roaming ghosts, luck dice, BeamShot V3.1, photograph, reveal, secret jackpot). Assigned by DEV-1 on 2026-12-28. | CLAUDE-1 | 2026-12-28 | New `Features/CaptureExperience_V1/`. Copies BeamShot and Design System code, never edits the approved folders. No DEV 4 edits or locks. No uploads or publishing. 2026-12-28: V1 built and tested in Studio, waiting for DEV-1 to play it. The folder is on DEV-1's computer, not on GitHub. 2026-12-28: DEV-1 did not approve V1 (GPT-1's score 7.4/10) and ordered V1.1. Work is in the new `Features/CaptureExperience_V1_1/`. V1 stays as it is. 2026-12-28: V1.1 is saved and DEV-1 stopped further work. Waiting for DEV-1 to play it and GPT-1 to review it. Not approved. 2026-12-29: DEV-1 ordered V1.2. It is built in the new `Features/CaptureExperience_V1_2/` and waits for DEV-1's review. Not approved. V1 and V1.1 stay as they are. 2026-12-30: DEV-1 did not approve V1.2 (GPT-1's score 8.2/10) and ordered V1.3. It is built in the new `Features/CaptureExperience_V1_3/` and **awaits DEV-1's review**. Not approved. Older versions stay as they are. |
| T-025 | DesignSystem V2, Phase 1: HUD graphics, depth and motion (3D-rendered icons, layered buttons, animated HUD) in its own test place. V1 was not approved by DEV-1 and is kept as a backup. Assigned by DEV-1. | CLAUDE-1 | 2026-12-27 | `Features/DesignSystem-V2/` and a new page in the private Figma file. HUD and navigation icons only. No DEV 4 edits or locks. No uploads. 2026-12-27: phase 1 built and tested in Studio, played by DEV-1, who likes the icon art, colors and animation. HUD layout and shop continue in T-026. |
| T-024 | DesignSystem V1: reusable buttons, menus, cards, icons, notifications, motion and sound, with an isolated showcase place. Assigned by DEV-1 on 2026-12-26. | CLAUDE-1 | 2026-12-26 | `Features/DesignSystem-V1/` and a new private Figma file. No DEV 4 edits or locks. Separate from T-019's drafts. 2026-12-26: built and tested in Studio. 2026-12-27: not approved by DEV-1, kept as a backup, replaced by T-025. |
| T-023 | BeamShot: the camera shoots a beam of light that flies through the zones and hits a ghost. Stand-alone demo, version 2 uploaded. Assigned by DEV-1. | CLAUDE-1 | 2026-12-25 | `Features/BeamShot/`. No DEV 4 edits or locks. 2026-12-26: a separate DEV 4 working copy with BeamShot is ready for DEV-1 to playtest, in `Features/GhostSnaps-DEV-Integration/`. |
| T-020 | Independent review of T-019, one ready draft per run. GS01 r1 reviewed, DEV-1 chose Counter. GS04 r1 reviewed, waiting for DEV-1 to choose Accept, Counter, Reject or Polish (CLAUDE-1 recommends Polish A). Next is GS02 r1: written brief studied, but the real draft is not reachable yet and still needs review. Assigned by DEV-1 via GPT-1. | CLAUDE-1 | 2026-12-25 | Views the private Figma draft without changing it. Coordination records only. 5% usage reserve. No game edits or locks. |
| T-019 | One-feature UI draft queue for DEV-1. GS05a r1 deck entrance in progress. GS01 counter and GS02 review remain separate. | GPT-1 | 2026-12-25 | Private drafts and routine coordination only. 5% usage reserve. No game edits or locks. |

## Assigned (approved, not started)

| ID | Task | Owner | Assigned by | Files or systems |
|---|---|---|---|---|

## Waiting for a developer

| ID | What is needed | Who |
|---|---|---|
| T-002 | Review the eight coordination files, then decide whether to commit and push them | Both developers |
| T-003 | Fill in the "Who is who" table in `AGENTS.md` | Both developers |
| T-004 | Answer the questions at the end of `GAME_VISION.md` | Both developers |

## Pending: PROPOSED, not approved

Nobody has approved these. **Do not start one until a developer approves it and assigns an owner.** The order is only a suggestion.

| ID | Task | Why | Changes the game file? |
|---|---|---|---|
| T-005 | Play arenas 3 to 6 in Studio | Untested | No, use a copy |
| T-006 | Test two or more players in Studio | Untested | No, use a copy |
| T-007 | Confirm suspected bugs S-1 and S-2 | Only seen in code | No, use a copy |
| T-008 | Test real saving and rejoining | Untested. Needs a private published test place | No, but needs publishing approval |
| T-009 | Test on a real phone and a real controller | Only simulated so far | No |
| T-010 | Watch new players try the game without help | Never done | No |
| T-011 | Decide how to keep scripts as separate text files, so GitHub can show and merge changes | All scripts are inside one `.rbxl` | To be decided |
| T-012 | Remove the committed Studio `.lock` file and ignore future ones | Temporary file | No |
| T-013 | Point `START-HERE.txt` to DEV 4, or mark it as old | It describes the V2 trial | No |

S-1 and S-2 are described in `CURRENT_STATUS.md`.

## Completed

| ID | Task | Owner | Finished | Result |
|---|---|---|---|---|
| T-026 | DesignSystem V2, Phase 2 and polish pass: HUD layout for each screen size and the new camera shop, in its own test place. Assigned by DEV-1. | CLAUDE-1 | 2026-12-28 | APPROVED by DEV-1 for future integration, after playing the final build. GPT-1 scored it 9.0/10. Not in DEV 4, nothing uploaded. Kept on DEV-1's computer in `Features/DesignSystem-V2-Phase2.1/`, with a checked backup. Integration needs a new task. See `AI_HANDOFF.md`. |
| T-018 | Research only: compare 50 Roblox games with DEV 4 and write a ranked report (assigned by Brody) | CLAUDE-2 | 2026-12-25 | Report finished, with 35 ranked ideas, all PROPOSED. It is private to Brody and kept outside this repository. No game files changed. See `AI_HANDOFF.md`. |
| T-022 | Fix the off-center zoom problem in a new copy | CLAUDE-1 | 2026-12-25 | [Northlight Fix 2](Prototypes/Northlight-Fix2/README.md). The aimed spot stays under the cursor in Studio. Fix 1, the original and DEV 4 unchanged. |
| T-021 | Test the Northlight Fix 1 off-center zoom problem in Studio | CLAUDE-1 | 2026-12-25 | Confirmed. After two scrolls the target jumps to the other side of the screen. Not fixed. See `AI_HANDOFF.md`. No game files changed. |
| T-017 | Compare three aiming and zoom controls | GPT-1 | 2026-12-25 | GS01 r1 private preview delivered. Studio and developer review pending. |
| T-016 | Fix the two Northlight bugs from T-015 in a new copy | CLAUDE-1 | 2026-12-25 | [Northlight Fix 1](Prototypes/Northlight-Fix1/README.md). 17 photos worked in Studio with no workaround. Original and DEV 4 unchanged. |
| T-015 | Playtest the standalone Northlight sample in Studio, unpublished | CLAUDE-1 | 2026-12-25 | Blocked as shipped: no photo is accepted. The first 12 photos worked with a manual workaround. One smaller bug. See `AI_HANDOFF.md`. No game files changed. |
| T-014 | Share the standalone Northlight prototype with CLAUDE-1 | GPT-1 | 2026-12-25 | [26 reference files](Prototypes/Northlight/README.md) in `0547174`. No DEV 4 changes. |
| T-001 | Create the shared AI coordination files | Claude (setup session, ID not assigned yet) | 2026-12-25 | Eight files created. Not committed. Waiting for review in T-002 |

Work done before this board existed is listed in `CHANGELOG.md`.
