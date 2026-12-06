# VX-1260 — the final comment pass over every file the run touched (LIVE STATUS row 6)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** the pass is starting — no file edited yet; the proof, the final builds and the final SHA are all still owed. No product file, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, COMMENT PASS BRIEF. The rule is CLAUDE.md's "Comments in code" (VX-1141). Comments only: no behaviour change of any kind.

**The pre-pass state:** `c9405d802` (the branch tip when this pass began; its code equals unit 5's final code `bc278d820` and the comment-pass brief's tree). The file list: `git diff --name-only origin/main HEAD -- ':!notes'` at that tip — 25 files (20 Mac and phone test files, 3 core test files, `Tools/active-host`, `Tools/active-host-pins.zsh`).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its loaded canon; the plan whole — FINDINGS, ARCHITECT'S RULINGS, ENVIRONMENT TRAPS, the COMMENT PASS BRIEF; every unit record under `notes/plans/vx-1260/`; the orchestrator's handoff) | DONE |
| 2 | The proof instrument (a comment-stripping comparison, written to the session scratchpad; how it works is written here when it is used) | NOT STARTED |
| 3 | The pass, file by file (the table below fills as each file lands) | NOT STARTED |
| 4 | The proof run over every Swift file against `c9405d802` | NOT STARTED |
| 5 | The builds: Mac `build-for-testing` into `DerivedData/vx1260-final`, phone into `DerivedData/vx1260-final-phone`, `swift build` of the core package | NOT STARTED |
| 6 | The final SHA, the tree clean and pushed | NOT STARTED |

## THE FILES AND WHAT CHANGED IN EACH

*(Filled as each file lands.)*

## FOR THE ORCHESTRATOR

*(Filled as the pass finds anything.)*
