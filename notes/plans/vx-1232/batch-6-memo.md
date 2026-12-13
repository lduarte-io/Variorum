# VX-1232 BATCH 6 — the lane door's steering: a design memo (VX-1183)

*The memo writer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 6 BRIEF". The deliverable is `notes/plans/vx-1232/memo-lane-door-steering.md`. Nothing in this record is canon; what another file should say is under FOR THE ORCHESTRATOR.*

**Not done (said first):** no product or test code changes (the planner is read, never edited — A-1232-4); no app build, no hosted run, no stage claim, no walk (the memo's evidence is headless). The probe's headless run waits for the orchestrator's word that builds are free (a quiet window was on when this batch started); until then every example outcome and count in the memo is marked PENDING.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: CLAUDE.md and its canon; the plan's ROSTER row for VX-1183, A-1232-4, A-1232-8, ENVIRONMENT TRAPS, the BATCH 6 BRIEF; `notes/plans/vx-1151-execution-plan.md` BATCH 2 (brief, record, the trace, "Found outside the batch"); `notes/plans/vx-1085-execution-plan.md` FOR A LATER READER and its planner PROVISIONALs (P-1085-R1-1, P-1085-R2-1/R2-2 as amended); SurfaceContracts "Lanes in a gathering"; the code, read only — `Domain/GatheringMint.swift` whole, `Queries/GatheringMintQueries.swift` whole, `Domain/GatheringLanes.swift`, the op `newPostInGathering(inLane:)`, the faces `GatheringNoteDoor.swift` and `BookLanes.swift` (`LaneMintDoor`, `mintHelp`, `mintLane`, `generalMintFace`), `BookView.generalMintLane`; the suites `LaneMintSweepTests`, `LanesSoakTests` (invariant 7), `MintInLaneTests` | DONE |
| 1 | The memo's prose, all six parts, examples traced by hand against the code | DONE (this commit) — outcomes PENDING the probe |
| 2 | The probe (`Tests/VariorumCoreTests/scratchpad/ZZVX1183SteeringProbeTests.swift`, ignored): the worked examples asked of the real door and op; the sweep's draw replayed, split by door, classified, four simulated options asked only where today's door greys | WRITTEN, NOT BUILT — waits for builds |
| 3 | The ticket's count reproduced by the committed suite (`swift test --filter LaneMintSweepTests`: 703 = 420 + 283) and by the probe's replay | PENDING (builds) |
| 4 | The memo's PENDINGs filled from the probe's output; the probe's text kept in this record; the probe deleted; `git status --porcelain` empty | PENDING |

## The mechanism, traced by hand (the code as read on this branch)

- The lane door (`Queries.gatheringMintOutcome(lane:)`) makes up to three asks of the one planner (`GatheringMint.outcome`): the gathering's rule and the lane's together; the same with every earlier lane conjoined as a NOT (first lane wins); and VX-1138's last resort, the first composition with `accepts: files in this lane`. A plan that files in the lane is returned; else `filesUnderLane(name:)`, named after the lane the first ask's plan files under.
- The planner takes a tag only for a positive need — a top-level tag conjunct, or one option of an any-of group. A top-level NOT conjunct is only checked at the end, and a NOT only steers which option a group takes (`keepsNegations`). So the steered ask's `NOT (NOT #x)` — an earlier lane that is itself `NOT #x` — is a need no walk takes a tag for; and a compound earlier lane (`#x AND NOT #y`) turns into `NOT (#x AND NOT #y)`, which is met by wearing #y, which no walk takes either.
- The general doors (the foot's "+ new note", ⌥⌘N) mint into the lane of the note she is on (`BookView.generalMintLane` → `BookLanes.mintLane`) and wear that lane's face (`BookLanes.generalMintFace`), so a false grey on a lane holding a note greys them too while she is on that note.
- The MCP door calls `gatheringWireMintOutcome` without a lane (`Operations+MCPWrites.swift`); the lane parameter exists, no tool passes it. The phone has no lane mint (no `newPostInGathering` in `VariorumMobile/` or `Shared/`).

## FOR THE ORCHESTRATOR

1. *(filled when the probe has run)*
