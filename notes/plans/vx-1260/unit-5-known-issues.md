# VX-1260 UNIT 5 — known-issue checks a broken setup can satisfy, swept (VX-1265), and the lane "+" flash guard's provisional pin (P-1260-1, VX-1258)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** everything below is NOT STARTED or IN PROGRESS — the flash trace, the inventory, every narrowing, every window. No product file, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, UNIT 5 BRIEF. Test code only (A-1260-5). Evidence classes on every claim: **TRACED** (code, hop by hop) · **MEASURED** (a named run) · **READING** (not yet proven) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; unit 1's record; unit 3's SECOND SESSION; VX-1265's and VX-1258's text; the vx-984 record's U4 oracle reading and A-984-18; `vx-1151-execution-plan.md`'s flash mechanisms and P-1151-R1-4; `LanePlusLandingTests.swift` whole; the kept logs; the Outline's rows, keys and placeholders, read only) | IN PROGRESS |
| 2 | The flash guard — the mechanism traced (named BEFORE any pin; if it cannot be named, stop and return) | NOT STARTED |
| 3 | The inventory — one row per `withKnownIssue` site (Mac, phone, core), verdict NARROW or HOLDS | NOT STARTED |
| 4 | Each NARROW row narrowed (H-3) | NOT STARTED |
| 5 | The flash guard's intermittent known issue (only after 2) | NOT STARTED |
| 6 | The forced bad setups and the characterization — the WINDOW PLAN, READY | NOT STARTED |
| 7 | The window, read | NOT STARTED |
| 8 | The final tree: probes deleted, `git status --porcelain` empty, the last `build-for-testing` in `DerivedData/vx1260-u5`, its SHA here | NOT STARTED |
