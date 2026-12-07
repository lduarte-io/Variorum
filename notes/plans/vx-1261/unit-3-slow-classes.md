# VX-1261 UNIT 3 — the slow classes, shortened (VX-1266; L2, then L3)

## L2 — the Library controls rig waits for its events (first session)

**NOT DONE (first line, kept current):** nothing built yet; no window run. The traced table, the case table, the late-event and never-event legs, the before-and-after seconds and the final products are all PENDING.

The brief is `notes/plans/vx-1261-faster-test-runs.md`, UNIT 3 BRIEF, FIRST SESSION; S-1…S-6, A-1261-5, A-1261-9, VX-1260's H-1…H-4, the ENVIRONMENT TRAPS and the WINDOW PLAN shape bind. Test code only. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

### LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; unit 1's record (PIECE 2's rows, the L2 row); unit 2's record as far as the shared teardown; VX-1260's H-1…H-4 and `vx-1260/unit-4-waits.md` Tables 1 and 3 with C7–C9; `HostedEventWait.swift`; the rig and every suite that uses it, whole; READ ONLY the product code the rig waits on; SurfaceContracts, The Library; `Tools/assert-tests-ran --help`) | DONE |
| 1 | Piece 1 — what each settle waits for, traced | IN PROGRESS |
| 2 | Piece 2 — the settles become event waits | NOT STARTED |
| 3 | Piece 3 — nothing pins less: the case table; the late-event and never-event forcing | NOT STARTED |
| 4 | The WINDOW PLAN, then READY | NOT STARTED |
| 5 | The window, read; the before-and-after table | NOT STARTED |
| 6 | Cleanup, the final `build-for-testing` into `DerivedData/vx1261-u3`, the return | NOT STARTED |
