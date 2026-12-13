# VX-1086 — ROUND-1 FIXES record (the ladder's round 1, with F-1)

**NOT DONE (first line, kept current):** the session has just started — nothing is built yet. No hosted suite will run here (every hosted pin is compiled and OWED to the orchestrator's window, one revert each); no walk; no canon, QUESTIONS or plan-file line is touched.

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by `notes/plans/vx-1086-execution-plan.md` §10 "ROUND-1 FIXES — the brief" and the dispositions table above it. Worktree `~/dev/variorum-vx-1086`, branch `vx-1086-wings`, from `b19aac1ee`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon; the plan's §2, §3, §6, §7, §9 (batch 4's "THE ARCHITECT'S READ" — F-1 — and the four batch briefs with their adjudications), §10 (ROUND 1's dispositions, the fix brief); `notes/plans/vx-1086-ladder-r1-opus.md` whole; `notes/OperationContracts.md` in full; `notes/SyncSpec.md` §6 and §8; the four batch records; `notes/SessionResiliencyProtocol.md`'s implementer protocol.

## LIVE STATUS

| # | Row | Status |
|---|---|---|
| 0 | This record | DONE (this commit) |
| 1 | M-1 `createWing` reads Home's place | DONE (this commit) — pins `WingChoiceOperationsTests.aWingMadeAfterHomeWasPlacedLastLandsAfterHome` and `.eachWingMadeAfterHomeWasPutLastLandsLast` RED on the pre-fix tree ("✘ Test run with 13 tests in 1 suite failed after 0.080 seconds with 3 issues." — `:293`, `:310`, `:312`); after the fix GREEN with the wing neighbours ("✔ Test run with 60 tests in 12 suites passed after 0.449 seconds.") |
| 2 | M-2 the pane's "what it holds" keyed on the SET of wings | DONE (this commit) — `WingsPane.holdsKey` sorts the ids; the DEBUG oracle counts the reads (`WingsPaneGeometry.holdsReads`); hosted pin `WingsPaneHoldsReadTests.aReorderRedrawsTheCardsAndReadsNothingTheWingsHold` compiles (Mac `build-for-testing` "** TEST BUILD SUCCEEDED **"), OWED with its one revert |
| 3 | F-1 a star door reads the store-wide star set | NOT-STARTED |
| 4 | m-1 one act generation for the session | NOT-STARTED |
| 5 | m-2 the switched-out set joins the All Wings re-ask key | NOT-STARTED |
| 6 | m-3 the All Wings pick clears when the count falls to one | NOT-STARTED |
| 7 | m-4 (a) — PROVISIONAL P-1086-R1-1: the pane's New Wing… does not switch; Delete… of the standing wing says "Now in “Home”." in the main window | NOT-STARTED |
| 8 | m-7 the span's tag vocabularies read once per span | NOT-STARTED |
| 9 | m-5 the sync wording in `WingChoices.swift` | NOT-STARTED |
| 10 | m-6 thirteen "Home first" comments in this run's files | NOT-STARTED |
| 11 | n-1 · n-2 · n-3 | NOT-STARTED |
| 12 | Close: touched core suites, core whole, Mac `build-for-testing`, phone build, OWED list | NOT-STARTED |
