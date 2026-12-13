# VX-1086 — BATCH 2 record: Settings ▸ Wings (VX-1088)

**NOT DONE (first line, kept current):** in progress — nothing is built yet; no hosted suite has run (they are the orchestrator's, at a stage window); no walk, no capture, no screen act.

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by `notes/plans/vx-1086-execution-plan.md` §2, §3, §6, §7 and §9 BATCH 2. Worktree `~/dev/variorum-vx-1086`, branch `vx-1086-wings`, from batch 1's close at `6661a4434`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon; the plan's §2, §3 (every P-1086-A line), §6, §7, §9 BATCH 2; batch 1's record (its first section, LIVE STATUS, and what it left for later batches); `notes/OperationContracts.md` in full; SurfaceContracts — The app (the sidebar bullet, "A tag's colour", the keyboard family) and the wing switcher's line of The Bookcase and books; the design record `notes/plans/vx-1036-organizing-inside-a-book.md` §4f's wings bullet, §4d's "Wings, as she amended them", §4b's W-1…W-9, sitting 3's rulings; mockup frame 7 (its HTML, read as text); `notes/plans/vx-1151-execution-plan.md`'s FOR A LATER READER and its batch 3 record; `notes/SessionResiliencyProtocol.md`.

## LIVE STATUS

**QUIET windows:** the first (the stage coordinator's) held every build and run until pieces 1–3 and 6 were written; at QUIET OFF the core queue ran (below). A second QUIET (the orchestrator's hosted window) arrived while the first Mac `build-for-testing` was running: that build was let finish; nothing new is started until QUIET OFF.

| # | Piece | Status |
|---|---|---|
| 0 | This record | DONE |
| 1 | Core: the pure rules (`Domain/WingChoices.swift`, `Domain/WingOrder.swift`, `Domain/WingColor.swift`; `FractionalIndex.isValidKey`) + their Swift Testing pins (`WingChoicesRulesTests`) | DONE (`591ccef77`) — GREEN: `swift test --filter 'WingChoicesRulesTests\|WingChoiceOperationsTests\|WingOperationsTests\|WingContentsMoveTests\|WingScopedReadsTests\|FractionalIndex'` → "Test run with 57 tests in 8 suites passed after 0.425 seconds." |
| 2 | Core: the read (`Queries.wingChoices`, `Queries/WingChoiceQueries.swift`) and the operations (`Operations+WingChoices.swift`; `deleteWing` prunes) + state-transition pins (`WingChoiceOperationsTests`) | DONE (`591ccef77`, `ff6d86862` — a duplicate private helper removed at the first build) — GREEN in the same run |
| 3 | The shared model (`WingsModel` reads the choices in its one tracked read; `rows` follow the order rule; `color(of:)`; the choice acts in `Shared/WingChoiceActs.swift`; `contentsMoveAsk(from:to:)` beside the current-wing forward; the menu's alerts moved into ONE `WingActAlerts` modifier that carries each ask's wing) + shared-brain pins (`WingOrderBrainTests`, Mac hosted; `MobileWingOrderTests`, phone hosted) | CODE + PINS WRITTEN (`be341da0f`, this commit; `Snapshot` made `nonisolated` at the first Mac build) — Mac compile PENDING |
| 4 | The colour door extracted (`ColorChoiceDoor` in `TagColorDoor.swift`; `TagColorDoor` a thin wrapper; zero tag-colour test edits) | CODE WRITTEN (`ff6d86862`) — Mac compile PENDING |
| 5 | The pane (`SettingsPane.wings`, six catalog rows, `Features/Settings/WingsPane.swift` + `WingsPaneCopy.swift` + `WingsPaneDrag.swift`, the five registry acts, the drag type declared in `VariorumInfo.plist`) + pins (`WingsPaneTests`) and the pins that change with the contract | CODE + PINS WRITTEN (this commit) — Mac compile PENDING |
| 6 | The legend (`Core/Views/WingDot.swift` — the ▾ list on both hosts and ⌘L's sheet) + its pin (in `WingsPaneTests`) | CODE + PIN WRITTEN (`be341da0f`, this commit) — Mac compile PENDING |
| 7 | Close: core suites, core whole, Mac `build-for-testing`, the phone build; the OWED hosted list | IN-PROGRESS — the first Mac `build-for-testing` (started before the second QUIET) is running |

**THE QUEUE (run in this order; held under QUIET):**
1. `swift build --build-tests` — RUN: one error (a private `requireLiveWing` duplicated `Operations+Shelf.swift`'s identical internal helper; the duplicate removed), then clean.
2. `swift test --filter 'WingChoicesRulesTests|WingChoiceOperationsTests|WingOperationsTests|WingContentsMoveTests|WingScopedReadsTests|FractionalIndex'` — RUN, GREEN (57 tests in 8 suites).
3. `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS'` (from `App/Variorum/`) — first run: two errors (`WingsModel.Snapshot` main-actor isolated by the target's default; made `nonisolated`); the re-run is IN FLIGHT. Then fix anything it shows and re-run until clean.
4. The phone scheme's build-for-testing (`xcodebuild build-for-testing -scheme VariorumMobile -destination 'generic/platform=iOS Simulator'`) — `Shared/` changed.
5. The core package whole: `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test`, its result line quoted here.
