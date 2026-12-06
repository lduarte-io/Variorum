# INV-FRONT — why the hosted test app cannot come to the front, and what would let it

**NOT DONE BY THIS INVESTIGATOR (first line, kept current):** no hosted run of any kind — no `xcodebuild test`, no `test-without-building`, no `osascript` or System Events act, nothing on screen (the stage is the orchestrator's; every leg below waits for its GO); no fix; no tracked source, test, scheme or tool file changed; nothing written to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md` or Linear.

Unit INV-FRONT of the VX-1233 sitting (`notes/plans/vx-1233-dec-5-sitting.md`, INV-FRONT BRIEF). Her words: "I also don't know why the test app can't be brought to the front - maybe we should fix that."

Evidence classes, on every claim: **TRACED** (in code or a committed file, hop by hop) · **MEASURED** (in a named run or log) · **READING** (not yet proven) · **EXTERNAL** (a public source, quoted, with its class: documented or reported). PENDING marks what a window owes.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the sitting record's kickoff, facts, INV-FRONT brief, environment traps; `SessionResiliencyProtocol`; INV-701's and INV-746's findings; `WindowsTests`' host facts; VX-1151's W-3 rows and live trace; VX-984's unit 4 record; the walk kit) | DONE |
| 2 | Build tree `~/dev/variorum-vx-1233-front` (detached, `origin/main` = `83e793193`) | DONE |
| 3 | Question 1 — the host's state and why (the trace; the external facts) | IN PROGRESS |
| 4 | Question 3 — what an active host would cost (suites, her keyboard, the pointer-injection class) | IN PROGRESS |
| 5 | The probe (throwaway, ignored scratchpad path of the build tree) and its products (`build-for-testing`) | NOT STARTED |
| 6 | Question 2 + the window plan — candidates cheapest first, each leg's command and predicted reading | NOT STARTED |
| 7 | Question 4 — the options for her | NOT STARTED |
| 8 | The window's legs (the orchestrator's GO) | NOT STARTED — waits for the GO |
