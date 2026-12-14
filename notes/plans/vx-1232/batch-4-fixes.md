# VX-1232 BATCH 4, PHASE B — the sweep's fixes on this run's surfaces (VX-1276)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 4 — PHASE B BRIEF", with the orchestrator's additions (the navigator end zone's dead band; the Book Panel's D2 seat; suspect 1 held for leg C's verdict) and the coordinator's sharpening (a fix that changes what a DROP DOES is PROVISIONAL `P-1232-B4-<n>`; a change to a ruled landing is a STOP). Nothing here is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

**Not done (said first):** everything below is IN PROGRESS. Suspect 1 (the laned gathering's card line) waits for leg C's verdict; fix 7 (the book page's declared payload type) waits for leg E's verdict. No hosted run, no stage, no app launch by this session.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: CLAUDE.md and its canon; the plan's ARCHITECT'S RULINGS (A-1232-16 whole), THE FENCE, ENVIRONMENT TRAPS, BATCH 4 — LEG A, READ, LEGS D AND B, READ, the PHASE B BRIEF; the sweep record's inventory (S1–S10b, R1–R26, the suspects); the walk reports `batch-4-look-a.md`, `-b.md` (B not driven yet); batch 2's record (VX-1228, VX-1230, its window plan); `notes/SessionResiliencyProtocol.md`; SurfaceContracts' "Inside a book"; the code named | DONE |
| 1 | This record, LIVE STATUS first | DONE (this commit) |
| 2 | PART A — the oracle and the one rule, kept on the old tree (no behaviour change) | DONE (`a222560ed`; compiled — `bft-A4` TEST BUILD SUCCEEDED in `DerivedData/vx1232-b4`) |
| 3–7 | B1 — fixes 1 to 5's LIGHT (one mechanism: the page's and navigator's targets read the one rule through one hover state per face): note rows' no-ops dark (1), a chapter over rows lights its boundary (2), headings' no-ops dark (3), the end zones' overlay line (4), a note over an end zone lights where it lands (5's light) | WRITTEN, NOT YET COMPILED — the coordinator's QUIET (no new build until LIFT); committed as written (this commit) |
| 7b | B2 — fix 5's REACH: the end zones reach up over the gap above them; the navigator's zone fills the room under the last row (the dead band) — PROVISIONAL `P-1232-B4-1` (a drop in the old dead band now acts) | WRITTEN, NOT YET COMPILED (QUIET) — this commit |
| 8 | Fix 6 — the Book Panel's seats and false-offer rule | NOT STARTED |
| 9 | Fix 7 — the declared payload type (only if leg E confirmed the hazard) | WAITING for leg E's verdict |
| 10 | Suspect 1 — the laned gathering's card line | WAITING for leg C's verdict |
| 11 | Both trees built; the WINDOW PLAN; the re-walk checklist | NOT STARTED |
