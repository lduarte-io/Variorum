# VX-1232 BATCH 1 — the Outline column's row identity (VX-1258 · VX-1229)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 1 BRIEF". Nothing in this record is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | This record, LIVE STATUS first | DONE (this commit) |
| 2 | The class table (every act that re-makes rows; old tree and fixed tree) | IN-PROGRESS — traced by reading; the hosted cells PENDING the window |
| 3 | The fix — every Outline row a direct child of the column, keyed by its own id (A-1232-2) | NOT-STARTED — re-base the kept patch by hand on today's tree |
| 4 | The guard plain again (`LanePlusFlashTests.aLanesPlusDrawsNoBlankFrame`: the known issue and `expectOnlyTheTracedFlash` gone) | NOT-STARTED |
| 5 | VX-1229 — a creation count, measured on both trees, pinned in `BookOutlineCostTests` | NOT-STARTED |
| 6 | The one row that is still new (a note collapsing to a card) — measured with the guard's sampler | NOT-STARTED — a scratch probe, run in the window |
| 7 | Headless builds — fixed `DerivedData/vx1232-b1`, old `DerivedData/vx1232-b1-old` | NOT-STARTED |
| 8 | The WINDOW PLAN, then READY | NOT-STARTED |
| 9 | The window's legs, each against its prediction | NOT-STARTED — at the orchestrator's GO |

No revert is in flight. The old tree is made only in a throwaway worktree (`../variorum-vx-1232-b1-old`), never in this one.
