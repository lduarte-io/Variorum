# VX-1260 UNIT 2 — the soak waits for the thing (VX-1262)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** pieces 1–3 are written and compile (headless) but NOTHING HOSTED HAS RUN — every claim about them is PENDING the window; the probe, the revert's products, the window and the final build are NOT STARTED; no product file, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, UNIT 2 BRIEF; the design ruling is A-1260-6. Test code only (A-1260-5). Evidence classes on every claim: **TRACED** (code, hop by hop) · **MEASURED** (a named run) · **READING** (not yet proven) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Probes in the tree:** `App/Variorum/VariorumTests/scratchpad/ZZVX1262SoakProbeTests.swift` (ignored path; compiled into both product sets; deleted before the final build, its source kept as text under `notes/plans/vx-1260/probes/`).

**REVERT IN FLIGHT (named before it starts):** in `App/Variorum/VariorumTests/TakesBoardSoakTests.swift`, ONLY the body of the generic `settle(_:_:tag:minTurns:endOfTurn:sourceLocation:reading:)` is restored to the old fixed loop with the hook kept — `for t in 0..<minTurns { await turn(window, hosting); endOfTurn?(t) }` (the reading and the bound unused) — on top of the committed `6029d96c3`, to build `DerivedData/vx1260-u2-old`. Restore: `git restore --staged --worktree App/Variorum/VariorumTests/TakesBoardSoakTests.swift`, then `git diff` must be empty. If this line still reads IN FLIGHT and `git diff` shows that loop, the tree is mid-revert: restore it.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; `inv-vx-746.md` whole; the sitting record's THE WINDOW table, the 746-L1 row and "What the soak's legs show"; the VX-746 probe source whole; TEXTKIT2 §0, §3's 27.0 findings, §4; `TakesBoardSoakTests.swift` whole; `TakesViewModel`'s `deliver` / `applyProjection` / `applyPendingIfClean` / `adopt`, `EditorProjectionPolicy.decide`, `AutosaveCoordinator`'s debounce and `notifySettled`, `AppSession.autosave(forPost:debounce:sleep:)`, the compare and canvas models' adoption roads, read only; `Tools/assert-tests-ran --help`; the architect skill's P-1…P-9; unit 1's record) | DONE |
| 2 | Piece 1 — the settle ends on a quiet turn; the mount and remount waits wait for their event (all three soaks) | WRITTEN, COMPILES (this commit; `** TEST BUILD SUCCEEDED **` ≈05:45 in `DerivedData/vx1260-u2`, no warning in the file) — hosted behaviour PENDING the window |
| 3 | Piece 2 — the losing order as a pin (the settle's end-of-turn hook) | WRITTEN, COMPILES (this commit) — its green on the new settle and its red on the reverted one PENDING the window |
| 4 | Piece 3 — the deferral's own pin (the debounce's own flush) | WRITTEN, COMPILES (this commit) — PENDING the window |
| 5 | The probe (contention legs + the explicit-draw measurement), ignored scratchpad | BUILT into `DerivedData/vx1260-u2` (`** TEST BUILD SUCCEEDED **` 05:47; its suite names and the two pins' names in the built `VariorumTests` binary) |
| 6 | The products: new (`DerivedData/vx1260-u2`) and the behavioural revert (`DerivedData/vx1260-u2-old`) | NEW BUILT at `6029d96c3` + the probe (05:47). OLD: IN PROGRESS — the revert named above, then the build |
| 7 | The WINDOW PLAN, then READY | NOT STARTED |
| 8 | The window, read | NOT STARTED — the orchestrator's GO |
| 9 | The final tree: probe deleted (source kept as text), `-old` deleted, last `build-for-testing` in `DerivedData/vx1260-u2`, its SHA here | NOT STARTED |
