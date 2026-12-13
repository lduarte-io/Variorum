# VX-1232 BATCH 3 — the gathering's sheets and the inline tag field (VX-1274 · VX-1275 · VX-1225)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 3 BRIEF". Nothing in this record is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

**Not done (said first):** no hosted run, no stage claim and no walk by this session; every red/green below is PENDING the window. **Nothing has compiled yet:** builds were free 06:53–07:20 and the first headless build of the fixed tree (`DerivedData/vx1232-b3`, packages cloned from `vx1232-b2f`, no build database) reached the test target's module emit with no error before the coordinator's QUIET (07:20); it was stopped by its own PID (25200) and its nine orphaned `swift-frontend` children by theirs. Every commit below is written-not-compiled until a build after QUIET OFF says otherwise.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's KICKOFF, ROSTER rows, BINDING PRINCIPLES, ARCHITECT'S RULINGS incl. A-1232-7's answers, FENCE, TRAPS, this brief; SessionResiliencyProtocol; SurfaceContracts "The Bookcase and books" and "The app"; OperationContracts in full; the dec-5 sitting's THE LOOK 11 and 13 and R-1233-18; INV-1225 whole; VX-1151's BATCH 5b; batch 2's record) | DONE |
| 1 | This record, LIVE STATUS first | DONE (`3c3c964b5`) |
| 2a | VX-1274 + VX-1275 part A — the one reorder component (`Core/Views/ReorderLineList.swift`: its token, its pure rule `ReorderGaps`, its state, its DEBUG oracle `ReorderLineProbe`), the token's declared type, `DragTitleChip`'s `voiced`, the lanes' pure moves forwarded to the one rule, `GatheringLaneEdits.arranged`, the mint model's lane order, the two sheets' names for the oracle and their menu declarations, the registry walk's two lines; the pins `LaneReorderTests`, `NewGatheringLanesListTests` | WRITTEN, NOT COMPILED (`abb0280b1`) |
| 2b | VX-1274 part B — Gathering Settings' Lanes rows on the component, their right-click twins (Move Up / Move Down); the retired `book-lane:` string payload | WRITTEN, NOT COMPILED (`027d1b662`) |
| 3 | VX-1275 part B — New Gathering lists its lanes on the component (PROVISIONAL `P-1232-B3-1`); the retired one-line sentence; the registry's comments for the new renderers | WRITTEN, NOT COMPILED (`84599181f`) |
| 4a | VX-1225 part A — the match list's DEBUG oracle (`TagMatchListProbe` in `TagInlineField.swift`) and the pins `TagMatchListOverPageTests` (the masthead in Write and in Takes, a book card) | WRITTEN, NOT COMPILED (`ba15152a4`) |
| 4b | VX-1225 part B — the masthead's `.zIndex(1)` made outermost (`PostDetailView.swift`, dec11's answer in); the book card's clip replaced by its rounded ground (`BookView.swift`) | WRITTEN, NOT COMPILED (this commit) |
| 4c | VX-1225 — the field's `.transition` then its DEBUG probe (`MastheadTagCluster.swift`): measured FIRST by the headless probe written in the session scratch (`b3/probe/main.swift` — the z-index cases INV's way, the transition cases by an offscreen window's custom transition); changed only if the trait is lost | THE PROBE IS WRITTEN, NOT RUN (QUIET) |
| 4d | VX-1225 — the sweep of every `.zIndex` / `.transition` site in the app target | DONE by reading — see "THE SWEEP" (to be written) |
| 5 | Headless builds — fixed `DerivedData/vx1232-b3`, old `DerivedData/vx1232-b3-old` | HELD (builds not free) |
| 6 | The WINDOW PLAN and the walk checklist, then READY | NOT-STARTED |

No revert is in flight in this worktree.
