# VX-1324 UNIT 4 — the seeded-store template (VX-1266; VX-1261's lever L3)

**NOT DONE (first line, kept current):** piece 1 (the per-test table, re-derived on this tree) and the template's proposed shape are being written; NOTHING of the template is built, no test file is edited, no build or test has run in this session. The session RETURNS with the proposal before piece 2 (the brief's rule: the implementer proposes, the architect rules).

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, "UNIT 4 BRIEF — the seeded-store template … as adapted for this run", which binds `notes/plans/vx-1261-faster-test-runs.md`, "UNIT 3 BRIEF, SECOND SESSION — a seeded-store template", with this run's changes on top. This run's BINDING PRINCIPLES (S-1…S-6, VX-1260's H-1…H-5), its rulings (A-1324-1…22), its review focus 9 and its ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**THE QUIET RULE:** immediately before any `xcodebuild`, `swift build` or `swift test`, check `App/Variorum/DerivedData/vx1324-QUIET` in this worktree; if it exists, start nothing. The orchestrator writes and removes it; this session never touches it.

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none. **Products of mine:** none (`DerivedData/vx1324-u4-…` does not exist yet).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading: CLAUDE.md and its loaded canon (AppSpec §6–§7 among it); the run's plan whole; VX-1261's plan whole (its L3 brief, rulings, findings); `notes/SessionResiliencyProtocol.md`; VX-1261 unit 1's record (PIECE 2's seeding rows, PIECE 4's L3 row); the fold's record (`notes/plans/vx-1186-execution-plan.md`: FOR A LATER READER; batch 3's unit A, the seed stamp); the seeders READ ONLY (`SampleLibrarySeeder.swift` whole from the reserved identities through `place`, `LaunchFurniture.swift`, `SeededBookRestore`'s outline, `AppSession.init`, `OperationsRunner`); how a test store opens (`AppDatabase.swift` through Backup); GRDB's backup road as vendored (`v7.11.1+sqlcipher.1`: `Database.backup(to:pagesPerStep:progress:)`, `DatabaseReader.backup(to:)`); swift-dependencies' `UUIDGenerator`, `DateGenerator`, `WithRandomNumberGenerator`; every seeding suite's world and its seeding tests (piece 1 names them) | DONE |
| F | The fence (A-1324-4), before any edit | DONE — below; nothing edited yet |
| 1 | Which tests may take a copy, one by one — re-derived on this tree | IN-PROGRESS |
| P | THE PROPOSAL — the template's shape — then RETURN | NOT-STARTED |
| 2 | The template (after the ruling) | NOT-STARTED |
| 3 | The equivalence pin (after the ruling) | NOT-STARTED |
| 4 | Measured: each changed suite alone, three launches a side, before and after | NOT-STARTED |
| W | The products, the WINDOW PLAN, READY; the window | NOT-STARTED |

## FENCE CHECK (A-1324-4)

- **Before any edit (2026-12-13, after `git fetch origin`):** `git diff --name-only origin/main...origin/<branch>` for `vx-1170-takes-compare-follow-ups`, `vx-1232-lanes-tags-polish-2` and `vx-1323-tag-delete` (the three open wave branches on the remote; the tag fold and Wings have merged and no longer fence). None of them changes any file this unit would touch or read as its subject: `SampleLibraryWelcomeTests.swift`, `ReadNoteHeightsTests.swift`, `ReadNoteLandingTests.swift`, `ReadingFlowEstimateTests.swift`, `ModesSherlockMeasureTests.swift`, `TutorialBooksChapterTests.swift`, `PrinceFreshStoreTests.swift`, `TourTests.swift`, `SampleLibraryTests.swift`, `EncryptionExplainedDrillTests.swift`, the seeders under `App/Variorum/Shared/SampleLibrary/`, `TutorialSeeder.swift`, `LaunchFurniture.swift`. None of those test files carries session 5a's lines (`.keptDefaults`), and this branch has not changed any of them against `origin/main`. Re-run before the first edit after the ruling and before the final commit. **YIELDED: none.**

## YIELDED (A-1324-4)

None.
