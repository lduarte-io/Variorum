# VX-1260 UNIT 2 — the soak waits for the thing (VX-1262)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** nothing is built yet — pieces 1–3, the probe, both product sets, the window and the final build are all NOT STARTED; no product file, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, UNIT 2 BRIEF; the design ruling is A-1260-6. Test code only (A-1260-5). Evidence classes on every claim: **TRACED** (code, hop by hop) · **MEASURED** (a named run) · **READING** (not yet proven) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; `inv-vx-746.md` whole; the sitting record's THE WINDOW table, the 746-L1 row and "What the soak's legs show"; the VX-746 probe source whole; TEXTKIT2 §0, §3's 27.0 findings, §4; `TakesBoardSoakTests.swift` whole; `TakesViewModel`'s `deliver` / `applyProjection` / `applyPendingIfClean` / `adopt`, `EditorProjectionPolicy.decide`, `AutosaveCoordinator`'s debounce and `notifySettled`, `AppSession.autosave(forPost:debounce:sleep:)`, the compare and canvas models' adoption roads, read only; `Tools/assert-tests-ran --help`; the architect skill's P-1…P-9; unit 1's record) | DONE |
| 2 | Piece 1 — the settle ends on a quiet turn; the mount and remount waits wait for their event (all three soaks) | NOT STARTED |
| 3 | Piece 2 — the losing order as a pin (the settle's end-of-turn hook) | NOT STARTED |
| 4 | Piece 3 — the deferral's own pin (the debounce's own flush) | NOT STARTED |
| 5 | The probe (contention legs + the explicit-draw measurement), ignored scratchpad | NOT STARTED |
| 6 | The products: new (`DerivedData/vx1260-u2`) and the behavioural revert (`DerivedData/vx1260-u2-old`) | NOT STARTED |
| 7 | The WINDOW PLAN, then READY | NOT STARTED |
| 8 | The window, read | NOT STARTED — the orchestrator's GO |
| 9 | The final tree: probe deleted (source kept as text), `-old` deleted, last `build-for-testing` in `DerivedData/vx1260-u2`, its SHA here | NOT STARTED |
