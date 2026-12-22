# VX-1387, unit 3 — the whole Mac run in separate processes (VX-1363)

Brief: `notes/plans/fixes/vx-1387-closing-wave-2.md`, UNIT 3 BRIEF; the design is A-1387-3 with A-1387-4. Branch `vx-1387-closing-wave-2`.

**Not done here, said first:** nothing is built. This is the proposal alone: no driver, no pins, no edit to any tool. Nothing hosted was run and no test host was launched. The four-part numbers below come from a throwaway script over December's kept enumeration, not from the tool, and December's enumeration is never the gate's truth.

## LIVE STATUS

| Piece | State |
|---|---|
| 1a — the facts the proposal rests on, read from the tools and from bundles already on this Mac | DONE |
| 1b — the PROPOSAL against A-1387-3 and A-1387-4 | IN PROGRESS |
| 2 — the pins, then the driver | NOT STARTED — waits for the ruling |
| 3 — the mutants; the existing pins of `Tools/hosted-run` and `Tools/comment-only` re-run | NOT STARTED |
| 4 — a dry PLAN over December's enumeration, by the tool | NOT STARTED |
| 5 — the WINDOW PLAN | NOT STARTED |

No revert is in flight.

## Piece 1a — the facts

Each is marked **MEASURED** (read from a named bundle, log or run of a throwaway script), **TRACED** (from the code) or **READING** (not yet shown). The bundles were read in place with `xcrun xcresulttool get test-results tests|summary`; no file inside the ones checked afterwards has a new date.

**How a bundle names its tests**

1. MEASURED: a `Test Case` node's `nodeIdentifier` is `<Type>/<test>` (`<Parent>/<Nested>/<test>` for a nested suite), and the `Unit test bundle` node above it is named `VariorumTests`. `VariorumTests/` + `nodeIdentifier` is the enumeration's identifier, character for character. On December's union product (`d3dc6d248`), four legs' bundles hold exactly the tests the enumeration of the same tests lists for the suites they named: 38 of 38, 4 of 4, 21 of 21, 6 of 6. In the last whole run without a crash (7,150 tests, `vx1323-evidence/GATE.xcresult`) every case is in December's enumeration (7,225).
2. MEASURED: a parameterized test is ONE case, `name(_:)` in both places (195 of 7,225); its arguments are `Arguments` nodes under it. A nested suite's tests carry the parent's name first (6). A skipped test is a case of its own with the result `Skipped` and a `Skip Message` under it, also when its whole suite is skipped (34 cases, 15 suites skipped whole).
3. MEASURED: the results are `Passed`, `Failed`, `Expected Failure` and `Skipped`; the tool's schema adds `unknown`. The schema has a `Repetition` node for a test run more than once; none is in any bundle read.
4. MEASURED, over the 88 kept bundles that have a console log with a run line beside them: the line's test count equals the cases in the tree, the line's known issues equal the `Expected Failure` nodes anywhere under the cases, no case appears twice, no `Repetition`. 0 disagreements.

**What a crash leaves**

5. MEASURED, on both whole runs of December whose host died at the graph table's ceiling: the bundle still holds every test exactly once (7,105 of 7,105, no repeat), the crash as one failed test ("Crash: Variorum at …"). **So a check by name passes on a crashed host.** The crash has to come from `Tools/assert-tests-ran`, which reads the marks. The run's own line in the console covers only the restarted host ("1035 tests in 177 suites" of 7,105).

**What an unreadable bundle leaves**

6. MEASURED, on a scratch copy of a real bundle with its `Info.plist` taken out: `xcresulttool` exits 64, and `Tools/assert-tests-ran` with the real console log beside it says "VERDICT: GREEN (0)", counted from the log by function name. The same with the log cut before its end. So `Tools/hosted-run` would exit 0 on such a part.
7. MEASURED: the console names a function, not its suite, and 25 function names (56 tests) belong to more than one suite. The log cannot prove which tests ran. READING: that an `xcodebuild` stopped after its verdict leaves such a bundle (the header of `Tools/hosted-run` says so; the hang has been met on phone runs only).

**The order and the cut**

8. MEASURED: a plain line-by-line search of the sources (a type's declaration at the start of a line; no reader of comments or strings) places all 1,262 enumerated types of December's tree, each in exactly one place, in the same order as December's reader, type for type.
9. MEASURED: under a named selection the suites still run in that order: 30 of 30 suites of a kept targeted run, no inversion; 1,218 suites of a whole run, no inversion.
10. MEASURED, the four-part cut over December's enumeration: 321, 291, 350 and 297 types; 1,803, 1,806, 1,800 and 1,811 tests of their own, 5 instrument tests more in each. By that whole run's clock about 10, 14, 13 and 13 minutes. Its 34 skips fall 2, 22, 4 and 6. A cut by type name puts 162 types elsewhere, as A-1387-4 says (161 with the instruments left out of the cut).

**The tools as they stand**

11. TRACED: `Tools/hosted-run --targeted --gate` takes the command this needs unchanged. Its exit is `Tools/assert-tests-ran`'s verdict; the command's own status is only written down. So if the request never reached the host (`Tools/active-host`'s refusal 89), the hold and the close would pass doing nothing and the part would read GREEN in an app nobody brought forward. Its log would then hold no `ACTIVE-HOST|CLOSE` line.
12. TRACED, counts MEASURED from the kept whole run: `Tools/hosted-run`'s note "FEWER SUITES STARTED THAN NAMED" will stand in parts 2 and 4, because a suite that skips whole prints no start line (9 and 3 such suites). It is a note, not a verdict; the check by name answers it.
13. TRACED: `Tools/WalkKit/guard.sh --author` refuses while the installed app runs or when the last input is under 2 seconds old. No test file of the target posts an event to the system's event tap (a search), so a part should not trip the next part's guard. READING.
14. READING: `xcodebuild` has not been given about 350 `-only-testing` names on this target (the most in a kept log is 36). The arguments come to about 16 KB, far under the system's limit. If it refused them, the first part would say so in seconds and the check would read INCOMPLETE.
