# VX-1261 — the final comment pass (A-1261-15; the plan's LIVE STATUS row 6)

**NOT DONE (first line, kept current):** nothing is edited yet. The five files are read; the grep has not run; no comment-stripped comparison and no `build-for-testing` yet.

The brief is `notes/plans/vx-1261-faster-test-runs.md`, COMMENT PASS BRIEF; A-1261-12 and A-1261-15, the FINDINGS (F-1261-6 and F-1261-7 above all) and the ENVIRONMENT TRAPS bind. Comments only: no code line, no string literal (a `@Suite`/`@Test` display name, an `#expect` message, a `print` tag), no identifier changes. `notes/TEXTKIT2_NOTES.md` is not this pass's to edit.

**The pre-pass state:** `5c32e40a8` (the branch's HEAD when this pass began). Every comparison below is against it.

**How the comment rule is applied here** (CLAUDE.md "Comments in code"; the form VX-1202 wrote down for test files, `notes/plans/vx-1202-docs-and-comment-pass.md`, THE COMMENT RULE, AS THIS PASS APPLIES IT): forbidden markers come out — dates, her words, run, unit, batch, ladder, round, walk and leg ids, status words, counts no pin derives, line-number pointers — and the substance stays. A test's ORACLE explanation (why an assertion proves the rule, what red looks like and which revert shows it, why a fixture is shaped as it is) and a measured AppKit/SwiftUI mechanism note are always kept. At most one pointer per comment. A comment that carries none of that and is true is left exactly as it is.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's FINDINGS and ARCHITECT'S RULINGS; `unit-2-leftovers.md` whole; `unit-3-slow-classes.md` section L2; the five files whole) | DONE |
| 1 | The five files: falsified claims corrected in place, comments reduced to what is necessary | NOT STARTED |
| 2 | The grep of A-1261-15's vocabulary over `VariorumTests/` and `VariorumMobileTests/`: every hit with its verdict, falsified claims corrected in place | NOT STARTED |
| 3 | The proof: the comment-stripped comparison of every touched Swift file against `5c32e40a8`; the coverage scan's headless reading; `build-for-testing` into `DerivedData/vx1261-final`, with no probe in it | NOT STARTED |
| 4 | The return; `git status --porcelain` empty | NOT STARTED |

## FOR THE ORCHESTRATOR

*(None yet.)*
