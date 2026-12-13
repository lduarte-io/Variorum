# VX-1086 — BATCH 2 record: Settings ▸ Wings (VX-1088)

**NOT DONE (first line, kept current):** in progress — nothing is built yet; no hosted suite has run (they are the orchestrator's, at a stage window); no walk, no capture, no screen act.

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by `notes/plans/vx-1086-execution-plan.md` §2, §3, §6, §7 and §9 BATCH 2. Worktree `~/dev/variorum-vx-1086`, branch `vx-1086-wings`, from batch 1's close at `6661a4434`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon; the plan's §2, §3 (every P-1086-A line), §6, §7, §9 BATCH 2; batch 1's record (its first section, LIVE STATUS, and what it left for later batches); `notes/OperationContracts.md` in full; SurfaceContracts — The app (the sidebar bullet, "A tag's colour", the keyboard family) and the wing switcher's line of The Bookcase and books; the design record `notes/plans/vx-1036-organizing-inside-a-book.md` §4f's wings bullet, §4d's "Wings, as she amended them", §4b's W-1…W-9, sitting 3's rulings; mockup frame 7 (its HTML, read as text); `notes/plans/vx-1151-execution-plan.md`'s FOR A LATER READER and its batch 3 record; `notes/SessionResiliencyProtocol.md`.

## LIVE STATUS

**QUIET (the stage coordinator, relayed by the orchestrator):** from the start of the code work no `swift build`, `swift test` or `xcodebuild` run is started until "QUIET OFF". Code, pins and this record proceed; every build and run below is HELD and listed in THE QUEUE.

| # | Piece | Status |
|---|---|---|
| 0 | This record | DONE (this commit) |
| 1 | Core: the pure rules (`Domain/WingChoices.swift`, `Domain/WingOrder.swift`, `Domain/WingColor.swift`; `FractionalIndex.isValidKey`) + their Swift Testing pins (`WingChoicesRulesTests`) | WRITTEN (this commit) — compile and run PENDING (QUIET) |
| 2 | Core: the read (`Queries.wingChoices`, `Queries/WingChoiceQueries.swift`) and the operations (`Operations+WingChoices.swift`; `deleteWing` prunes) + state-transition pins (`WingChoiceOperationsTests`) | WRITTEN (this commit) — compile and run PENDING (QUIET) |
| 3 | The shared model (`WingsModel` reads the choices in its one tracked read; `rows` follow the order rule; `color(of:)`; the choice acts in `Shared/WingChoiceActs.swift`; `contentsMoveAsk(from:to:)` beside the current-wing forward; the menu's alerts moved into ONE `WingActAlerts` modifier that carries each ask's wing) + shared-brain pins | CODE WRITTEN (this commit) — pins NOT yet written; compile PENDING (QUIET) |
| 4 | The colour door extracted (a Tag-free door in `TagColorDoor.swift`; `TagColorDoor` a thin wrapper; zero tag-colour test edits) | NOT-STARTED |
| 5 | The pane (`SettingsPane.wings`, catalog rows, the body, the drag with its line, Move Up / Move Down, the registry) | NOT-STARTED |
| 6 | The legend (the dot in the ▾ list on both hosts and in ⌘L's sheet — `Core/Views/WingDot.swift`) | CODE WRITTEN (this commit) — pins NOT yet written; compile PENDING (QUIET) |
| 7 | Close: core suites, core whole, Mac `build-for-testing`, the phone build; the OWED hosted list | NOT-STARTED |

**THE QUEUE (held under QUIET; run in this order at QUIET OFF):**
1. `swift build --build-tests` — fix any compile error the WIP commits carry.
2. `swift test --filter 'WingChoicesRulesTests|WingChoiceOperationsTests|WingOperationsTests|WingContentsMoveTests|WingScopedReadsTests|FractionalIndex'` — all green.
