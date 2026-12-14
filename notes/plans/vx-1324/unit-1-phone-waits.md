# VX-1324 UNIT 1 — the phone's fixed waits wait for their events (VX-1266; session 1a)

**NOT DONE (first line, kept current):** session 1a is in pieces 1–2 (the trace, headless; the BEFORE and probe products). Nothing is converted: no test, helper or wait in the committed tree has changed. The window (piece 2's measurement) has not run; THE PROPOSAL (piece 3) is not written; pieces 4–6 are the build after the architect's ruling.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 1 BRIEF, SESSION 1a; its BINDING PRINCIPLES (S-1…S-6, VX-1260's H-1…H-5), A-1324-1…11, the review foci and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; `vx-1261/unit-4-phone.md` whole; `vx-1261/unit-3-slow-classes.md` L2 whole; VX-1260's H-1…H-5; `HostedEventWait.swift`; the phone harness whole — `MobileSurfaceDriver.swift`, `MobileRenderedPixels.swift`, `MobileEditorTestSupport.swift`; the eight suites whole; the target's predicate waits; the product views and models the acts drive, as far as naming each act's event) | DONE |
| 1 | Piece 1 — the trace (the harness mounts and the eight suites, every fixed-settle site classed and its event named) | IN-PROGRESS |
| 2 | Piece 2 — the BEFORE products, the probe products, the WINDOW PLAN; READY | NOT-STARTED |
| 3 | Piece 3 — THE PROPOSAL; PROPOSAL | NOT-STARTED (after the window is read) |
| 4–6 | The build, nothing pins less, measured | NOT-STARTED (after the architect's ruling) |

## FENCE CHECK (A-1324-4)

- At the session's start (`git fetch origin`; `git diff --name-only origin/main...origin/<branch>` limited to `App/Variorum/VariorumMobileTests`, `Tools`, the project file): `vx-1170-takes-compare-follow-ups` (`5a6ab5b83`), `vx-1186-tag-fold` (`3fcffad95`), `vx-1232-lanes-tags-polish-2` (`3c066dd27`) — none has changed a file there. No tag-delete branch exists on the remote. **YIELDED: none.**

## FOR THE ORCHESTRATOR

*(none yet)*
