# VX-1170 UNIT 4 — the pane guard: road (e) as adjudicated (VX-788 · VX-787 · VX-791's count · VX-794's numbers)

**NOT DONE (first line, kept current):** pieces 2 (the probe's text kept), 3 (the FIX and FIX-clean products), 4 (the window plan), 5, 6 — pieces 0 and 1 are DONE; the PRE product is built. No window run; no revert in flight (none is planned: the PRE product is built from the tree BEFORE the guard commit).

The brief is `notes/plans/vx-1170-takes-compare-follow-ups.md`, UNIT 4 BRIEF (pieces 0–6), governed by A-1170-20 (with A-1170-15/-16, A-1170-19, S-1…S-5 and the ENVIRONMENT TRAPS). The design note is `notes/plans/vx-1170/design-vx-788.md`; its cold read is `notes/plans/vx-1170/design-vx-788-cold-read.md`. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code or history, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading: CLAUDE.md and its canon; the plan whole (A-1170-20, A-1170-15/-16, A-1170-19, S-1…S-5, the fence, ENVIRONMENT TRAPS); the note whole; the cold read whole; `notes/TEXTKIT2_NOTES.md` in full; `Surface/PaneSurface.swift` whole; the probe texts under `probes/` (unit 3's probe, runners, the bare rig and its outputs; unit 1's pass probe); units 1–2's FOR THE ORCHESTRATOR sections (unit 3's note has none); `notes/SessionResiliencyProtocol.md` | DONE |
| 0 | The note amended per the cold read (its own commit) | DONE (this commit) — every finding applied in place as A-1170-20 rules it; the note's AMENDMENTS list says where each landed |
| 1 | Pins first (the seam pin, the two TK facts' pins, the DEBUG observation seam and the DEBUG commit trace), then the guard (NIT 13's shape + MINOR 5's branch guard) — separate commits | DONE — 1a (this commit): `PaneFirstWidthTests.swift` (4 tests) + in `PaneSurface.swift` the DEBUG observation seam (`PaneTextView.notePublishedHeight` and its counters) and the DEBUG `PaneCommitTrace` (launch flag `VARIORUM_TRACE_PANE_COMMITS=1`), no behaviour change; BUILT — the PRE product's first build (`23ec3fd0f`, `DerivedData/vx1170-u4-pre`, 17:04→17:08, no probe) **TEST BUILD SUCCEEDED**; it showed two isolation warnings in the zero-frame pin (a nested func in a nonisolated closure), fixed in the next commit (the voice switched inline, the unused helper gone); no warning in `PaneSurface.swift` but the pre-existing one at the publisher's default scheduler. 1b the guard: DONE (this commit) — `install`'s `measure` closure answers nil at `bounds.width <= 0` (the two TK tags at its comment), `reconvergeIfDiverged` guards only its measure/publish branch (`noteConvergenceCheck()` and `if restoreRender { scheduleRenderRestore() }` byte-unchanged), the publisher's `measure` doc and the width hook's comment corrected in place (both falsified by the guard). `PaneSurface.swift` only |
| 2 | The natural-cycle probe (MAJOR 1, MINOR 7's two empty-pane stagings, the VX-794 landing shape) | NOT STARTED |
| 3 | Headless products: PRE (the guard's revert), FIX, FIX-clean | IN PROGRESS — **PRE BUILT**: `App/Variorum/DerivedData/vx1170-u4-pre`, tree `f9bb1b04b` (pieces 0–1a, NO guard) + the natural probe in the scratchpad (sha256 `12f4c7d5a069…`), 17:09:19 → 17:10:12 incremental over the 17:04 → 17:08 first build, TEST BUILD SUCCEEDED, porcelain empty before and after, 3.2 GB. **The guard's revert IS this product:** no working-tree revert is made; the FIX tree differs from `f9bb1b04b` in `App/` and `Sources/` by exactly the guard commit (checked with `git diff` at the FIX build). FIX and FIX-clean: NOT STARTED |
| 4 | The WINDOW PLAN; READY | NOT STARTED |
| 5 | Walk rows for the acceptance walk | NOT STARTED |
| 6 | Dispositions (VX-787, VX-791, VX-794, VX-788's wording) | NOT STARTED — waits on the window |
