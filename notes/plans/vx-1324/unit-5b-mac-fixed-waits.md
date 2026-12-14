# VX-1324 UNIT 5, SESSION 5b — the Mac's other fixed waits, measured first; and the idle-commit sweep mark (VX-1266; VX-1320's remainder, F-1324-3)

**NOT DONE (first line, kept current):** everything below is in progress; nothing is built, nothing has run hosted, no wait is converted (none will be before the architect's ruling on PIECE 3's table).

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 5 BRIEF, SESSION 5b; its BINDING PRINCIPLES (S-1…S-6, VX-1260's H-1…H-5), A-1324-1…23 (A-1324-5: no app code; A-1324-4: the fence), F-1324-3, the review foci and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**THE QUIET RULE:** immediately before any `xcodebuild`, `swift build` or `swift test`, `[[ -e App/Variorum/DerivedData/vx1324-QUIET ]]` is checked in this worktree; if it exists nothing starts. The flag is the orchestrator's alone.

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none. **Products:** none built yet (mine go to `App/Variorum/DerivedData/vx1324-u5b-…`, one set at a time).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; VX-1260's H-1…H-5; `HostedEventWait.swift`; `vx-1261/unit-1-profile.md`; `vx-1261/unit-3-slow-classes.md` L2 whole; session 5a's record; `KeptDefaults.swift`, `KeptDefaultsTests.swift`) | DONE. `TEXTKIT2_NOTES.md` §0, §3's macOS 27.0 findings and §4 are owed before any pane- or editor-mounting suite is touched (PIECE 4, after the ruling) |
| F | The fence (A-1324-4), before the first edit of each file | IN-PROGRESS — below |
| 1 | The idle-commit mark (F-1324-3): trace, the put-back trait on the suites that compose the app's services, the guard at the composition, the pin | IN-PROGRESS — the trace |
| 2 | The account, from the kept log (headless) | NOT-STARTED |
| 3 | THE LEVERS TABLE, then RETURN with PROPOSAL | NOT-STARTED |
| 4 | The build, to the ruling | NOT-STARTED — waits for the ruling |
| 5 | The window plan, READY | NOT-STARTED |

## FENCE CHECK (A-1324-4)

- **Before the first edit (2026-12-13, after `git fetch origin`):** the open branches on the remote — `vx-1170-takes-compare-follow-ups` `a2b072613` (67 files against main), `vx-1232-lanes-tags-polish-2` `9e791b3de` (83), `vx-1323-tag-delete` `6690e92d6` (20), and `vx-1236-course-findings-intake`, `vm-271-phone-editor-design` — 37 distinct files under `App/Variorum/VariorumTests/` between them. None of piece 1's candidate files is among them: `FirstRoundRoadTests`, `Phase9cAuthWiringTests`, `SyncBeforeRoundTests`, `ProdTestRoadTests`, `TierAndOnboardingTests`, `SyncWalkFenceTests`, `Protection/SyncReachabilityTriggerTests`, `Protection/TypedUnlockRetryOccasionTests`, `Protection/FirstRoundAfterTheActTests`, `Protection/FirstRoundAfterTheReopenTests`, `Phase8ServicesTests`, `KeptDefaults*`. Every further file is checked before its first edit and listed here. **YIELDED: none yet.**
