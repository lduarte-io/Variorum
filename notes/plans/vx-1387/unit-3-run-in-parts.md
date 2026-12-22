# VX-1387, unit 3 — the whole Mac run in separate processes (VX-1363)

Brief: `notes/plans/fixes/vx-1387-closing-wave-2.md`, UNIT 3 BRIEF; the design is A-1387-3 with A-1387-4. Branch `vx-1387-closing-wave-2`.

**Not done here, said first:** nothing is built. This is the proposal alone: no driver, no pins, no edit to any tool. Nothing hosted was run and no test host was launched. The four-part numbers below come from a throwaway script over December's kept enumeration, not from the tool, and December's enumeration is never the gate's truth.

## LIVE STATUS

| Piece | State |
|---|---|
| 1a — the facts the proposal rests on, read from the tools and from bundles already on this Mac | DONE |
| 1b — the PROPOSAL against A-1387-3 and A-1387-4 | WRITTEN — waits for the ruling; six questions at its end |
| 2 — the pins, then the driver | NOT STARTED — waits for the ruling |
| 3 — the mutants; the existing pins of `Tools/hosted-run` and `Tools/comment-only` re-run | NOT STARTED |
| 4 — a dry PLAN over December's enumeration, by the tool | NOT STARTED |
| 5 — the WINDOW PLAN | NOT STARTED |

No revert is in flight.

## SECOND SESSION — the build

**A fresh session, said plainly.** The first session wrote pieces 1a and 1b below, returned the proposal and closed at its context line; its throwaway scripts are gone. This one builds from its record, from A-1387-7 (which answers the six questions and governs where it differs from the proposal) and from the tools themselves. A number of the first session's that the pins or the dry plan rest on is measured again here before it is used.

**LIVE STATUS, second session** (it replaces rows 2 to 5 of the table above)

| Piece | State |
|---|---|
| 2.1 — `Tools/hosted-run-parts`: `plan`, `check`, `run` | IN PROGRESS |
| 2.2 — `Tools/hosted-run-parts-pins.py`: the pins and the mutants | NOT STARTED |
| 2.3 — the dry PLAN over December's enumeration, by the tool | NOT STARTED |
| 2.4 — the neighbouring tools' pins, unchanged and quoted | NOT STARTED |
| 2.5 — the WINDOW PLAN and the closeout lines | NOT STARTED |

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
14. READING: `xcodebuild` has not been given about 350 `-only-testing` names on this target (the most in a kept log is 49). The arguments come to about 16 KB, far under the system's limit. If it refused them, the first part would say so in seconds and the check would read INCOMPLETE.

## Piece 1b — THE PROPOSAL

**The tool:** `Tools/hosted-run-parts`, one Python file (Python 3.9 and up, the standard library alone), with its pins in `Tools/hosted-run-parts-pins.py`. **Nothing else changes:** `Tools/hosted-run`, `Tools/active-host`, `Tools/assert-tests-ran` and `Tools/stage` stay byte for byte as they are, and the driver calls them. Python because the work is sets of names and JSON; the two shell tools do the process work, one part at a time, as they do now.

### The three steps and their command lines

From `App/Variorum`:

```
../../Tools/hosted-run-parts plan  --enumeration <enum.json> --out <fresh folder> [--parts 4] [--expect-at-least <E>] [--sources <test folder>]
../../Tools/hosted-run-parts run   --claim <name> [--release] --xctestrun "$X" --evidence <fresh folder> --expect-at-least <E> [--parts 4] [--sources <test folder>] [--note <text>]
../../Tools/hosted-run-parts check <the evidence folder>
```

- **PLAN** reads an enumeration and the sources and writes the part lists and the proof. No `xcodebuild`, no stage.
- **RUN** takes the fresh enumeration as its first act, plans from it, runs every part, then runs CHECK's own code and writes the result file. `--parts` takes 2 to 12; one part is `Tools/hosted-run --whole`. `--sources` defaults to `App/Variorum/VariorumTests` of the tool's own checkout, and the `.xctestrun` must lie in that same checkout, so the tree the file names is the tree that was built.
- **CHECK** reads an evidence folder again and derives the verdict from it. It runs no test, touches no stage, writes nothing and prints the text the result file holds: for an untouched folder, the same bytes. RUN's verdict and CHECK's are one piece of code.

**The evidence folder:** `enumeration/` (`enum.json`, `console.log`) · `plan/` (`plan.txt` the proof, `part-1.txt` … one type to a line, `part-1.command` … the exact line each part runs) · `part-1/` … `part-4/` (each `Tools/hosted-run`'s own folder) · `run.json` (what RUN did and when; why a part was not started) · `result.txt`, last and whole.

**The line of one part,** as RUN types it:

```
Tools/hosted-run --targeted --gate --evidence <folder>/part-2 --expect-at-least 1777 --note "part 2 of 4: …" -- \
  Tools/active-host -- xcodebuild test-without-building -xctestrun <X> -destination platform=macOS \
  -only-testing:VariorumTests/<Type> …  -only-testing:VariorumTests/GraphTableAlarmTests
```

No `--claim` (each part would release it), no `-collect-test-diagnostics` (`--gate` refuses it). `Tools/active-host` adds the hold and the close itself.

### Item by item against A-1387-3

**1, a part** — as ruled, with the line above.

**2, how many** — four by default. Nothing found changes it: there is still no per-suite profile of the table. In both December runs that died, the host died in what would be the fourth part.

**3, the boundary** — as ruled. Cut k falls where the running count of tests is nearest to k/N of the whole (a tie takes the earlier place), so every part is within the largest type's count (42 tests in December) of an even share.

**4, the enumeration.** December's measured line, unchanged but for the paths:

```
xcodebuild test-without-building -enumerate-tests -test-enumeration-style flat -test-enumeration-format json \
  -test-enumeration-output-path <folder>/enumeration/enum.json -xctestrun <X> -destination platform=macOS
```

It launches the host for about 8 seconds and runs no test, so RUN takes it only under the claim. It leaves a small result bundle in Xcode's own DerivedData folder, as in December; I add no option nobody has tried with it. The run stops at the enumeration, by name and with no part started, when: `xcodebuild` fails or has not ended in five minutes (stopped by its own pid); the file is absent or not JSON; there is an `errors` entry; there is not exactly one test plan in it; it lists no tests; it lists a **disabled** test; a test lies outside `VariorumTests` (the selection names one target, so it would be dropped silently); one identifier is listed twice (a check by name could not tell the two apart).

**A disabled test.** In the enumeration this means a test switched off in the scheme or the run file; a skip written in the code is still "enabled" there and shows as `Skipped` when it runs. "Every enabled test" therefore leaves it out, and a whole run would never have mentioned it. There are none today (0 of 7,225; the scheme skips nothing). I refuse rather than count: the day one appears, the gate covers less than it did, and that should be seen before the run.

**The order (A-1387-4)** — as ruled. Membership is the enumeration's alone. The search reads each source line by line, the ignored scratchpad included because it compiles into the target; a declaration at the start of a line wins over an indented one. **A type it cannot place** is ordered as if it stood in a file of its own name, `<Type>.swift`, and is counted and named in the plan and in the result file. Nothing is dropped or refused for it.

**5, the instruments** — as ruled: five tests in every part. They belong to no part's own list. The alarm is named in every part; the hold and the close are added by `Tools/active-host`.

**6, the proof before anything runs** — as ruled, computed from the lists as written to disk. CHECK computes it again. `plan.txt` for December's enumeration would read (numbers MEASURED by the throwaway script):

```
4 parts of 7225 tests in 1262 top-level types; types the source search could not place: 0
in every part: ActiveHostHoldTests 2, ActiveHostCloseTests 2 (Tools/active-host adds them), GraphTableAlarmTests 1 = 5 tests
part 1: 321 types, 1803 tests, 1808 with the instruments; ActiveHostRecorderTests … BackupRunTests; must execute at least 1774
part 2: 291 types, 1806 tests, 1811 with the instruments; DataSafetyRunbookTests … NoteDeletionActTests; must execute at least 1777
part 3: 350 types, 1800 tests, 1805 with the instruments; NoteDeletionNavigateAwayTests … PlannerFixtureTests; must execute at least 1771
part 4: 297 types, 1811 tests, 1816 with the instruments; PlannerDivideTests … WriteWordCountFlipTests; must execute at least 1782
PROOF: no type is in two parts; 321 + 291 + 350 + 297 + 3 = 1262 types, the enumeration's, type for type; 1803 + 1806 + 1800 + 1811 + 5 = 7225 tests, the enumeration's
```

**The floor of each part.** The caller's `--expect-at-least 7191` against 7,225 enumerated allows 34 skips. Each part must execute its own count less 34: never more than it holds, never let off more than the whole run is. The parts could then skip up to 34 each, so CHECK also holds the total, repeats taken out, against 7,191. A caller asking for more than is enumerated is refused before any part.

**7, the count across the parts lives in the driver,** not in a new mode of `Tools/assert-tests-ran`. Why: only the driver has the plan the names are checked against; `assert-tests-ran` counts and does not name, and every reader of one run depends on it as it stands; and two separate readings can be held against each other. For each part CHECK

- reads the bundle's test tree with `assert-tests-ran`'s own reader (imported, not copied) and takes each case's name (`VariorumTests/` + `nodeIdentifier`: facts 1 and 2), its result, and whether it ran more than once;
- runs `Tools/assert-tests-ran` again on the bundle and the log with the part's floor. Its verdict is the part's verdict: crash marks, failures and issues outside every test stay its business. Its executed and skipped counts must equal the driver's, its source must be the result bundle, and its verdict must be the one `Tools/hosted-run` wrote down.

Across the parts: every enumerated test has exactly one result, in the part it was planned for; each instrument test has one in every part; no result is for a test the enumeration does not list. A missing, doubled, unlisted or `unknown` result is INCOMPLETE and named.

**An unreadable bundle.** `Tools/hosted-run` then reads the console log, and that can say GREEN (fact 6). The driver never takes the log in place of the names: a part whose bundle cannot be read has shown none of its tests, so all of them are missing and the verdict is INCOMPLETE, whatever the part's own word was. That is why it is not a false pass. The result file still quotes the part's own line and says why it does not count.

**8, one gate line** — the text is below. Known issues are counted from the bundles, not from the lines, because a crashed part's own line covers only the restarted host (fact 5). With no restart the two must agree.

**9, every part runs** after a red or a crash, as ruled. The driver starts no further part in five cases, each named in the result file, each INCOMPLETE: it was told to stop; the stage is no longer held under the claim's name; `Tools/WalkKit/guard.sh --author` refuses (asked once before the enumeration and once before each part, never retried); a process still runs the built app's executable 30 seconds after the last part (looked for by exact path, never signalled); the products are not the ones enumerated (a checksum of the test bundle, the app's code and the run file, taken at the enumeration and around every part). Told to stop, it sends TERM to the `Tools/hosted-run` it started and waits for it; that tool stops its own `xcodebuild`.

**10, both states of the Mac** — nothing reads the state. The margin is named as ruled, on the line's "in use now" plus what it says the compressor holds, since the in-use figure alone can read low under memory pressure (the alarm's own header). When the alarm's process id is not the hold's, the file says the line reads a restarted host. "not read" lines are quoted and named.

**11, the pins** — below.

### The result file, a four-part run

An EXAMPLE: the counts are December's enumeration with the skips and known issues predicted for that tree; the tree, times, process ids and table figures are invented.

```
hosted-run-parts result — vx1387-shared-w/whole
tree: 012345678 — clean (the same in every part)
products: DerivedData/vx1387-shared/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun, built 2026-12-22 06:21:40, checksum 4f1c09aa72d3 (the same around every part)
enumeration: 7225 tests in 1262 top-level types, 0 disabled, 0 errors; taken 2026-12-22 06:35:02
plan: 4 parts, 1803 + 1806 + 1800 + 1811 tests and the 5 instruments, which run in every part; types the source search could not place: 0

part 1 of 4 — GREEN (0) — ActiveHostRecorderTests … BackupRunTests
  the run's own line: ━ Test run with 1808 tests in 326 suites passed after 586.204 seconds with 9 known issues.
  by name: 1808 of 1808 with one result: executed 1806 (passed 1803, failed 0, expected failures 3), skipped 2, known issues 9
  graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 11.9 MiB in use now, the highest page in use ends at 14.2 MiB (4 map entries from 0x13ba58000; pid 41844, host up 588 s; macOS 27.0.1)
  ACTIVE-HOST|CLOSE pid=41844 active since 06:35:21.301 (586 s); 0 event(s): … verdict: held the front
  restarts 0; new crash reports 0; Variorum instances at the end: none; Problem Reporter: none
part 2 of 4 — GREEN (0) — DataSafetyRunbookTests … NoteDeletionActTests
  the run's own line: ━ Test run with 1811 tests in 294 suites passed after 824.118 seconds with 6 known issues.
  by name: 1811 of 1811 with one result: executed 1789 (passed 1787, failed 0, expected failures 2), skipped 22, known issues 6
  graph table: …
  ACTIVE-HOST|CLOSE …
  restarts 0; new crash reports 0; Variorum instances at the end: none; Problem Reporter: none
part 3 of 4 — GREEN (0) — NoteDeletionNavigateAwayTests … PlannerFixtureTests
  the run's own line: ✔ Test run with 1805 tests in 353 suites passed after 758.930 seconds.
  by name: 1805 of 1805 with one result: executed 1801 (passed 1801, failed 0, expected failures 0), skipped 4, known issues 0
  graph table: …
  ACTIVE-HOST|CLOSE …
  restarts 0; new crash reports 0; Variorum instances at the end: none; Problem Reporter: none
part 4 of 4 — GREEN (0) — PlannerDivideTests … WriteWordCountFlipTests
  the run's own line: ━ Test run with 1816 tests in 300 suites passed after 756.402 seconds with 1 known issue.
  by name: 1816 of 1816 with one result: executed 1810 (passed 1809, failed 0, expected failures 1), skipped 6, known issues 1
  graph table: …
  ACTIVE-HOST|CLOSE …
  restarts 0; new crash reports 0; Variorum instances at the end: none; Problem Reporter: none

failed: none
no result: none
more than one result: none
a result and not in the enumeration: none
IN 4 PARTS, tree 012345678 (clean): 7225 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7191 of at least 7191 (1806 + 1789 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 0, known issues 16; thin margin: none; VERDICT: GREEN (0)
the claim: held as 'vx-1387' at every part; not released (no --release)
hosted-run-parts exit: 0
```

The lines that change when a run is not green:

```
part 2 of 4 — RED (1) — …
  FAILURE - 1 test case(s) failed                                        (assert-tests-ran's own lines, quoted)
failed: VariorumTests/<Type>/<test>() (part 2)

part 3 of 4 — HOST CRASH (3) — …
  HOST CRASH MARK - log: Restarting after unexpected exit, crash, or test timeout; …
  the run's own line covers only the restarted host, and so does its graph table line (pid 17526; the hold was pid 41844)

part 4 of 4 — INCOMPLETE — its results cannot be read by name (the result bundle: "… Info.plist … does not exist …"); its own word was GREEN, read from the console log, which names no suites
no result: 1811 tests, all of part 4's own (the instruments too, in that part)

part 4 of 4 — NOT STARTED — the stage is no longer held as 'vx-1387' (Tools/stage status: STAGE FREE)

IN 4 PARTS, … thin margin: part 3 (602.4 of 1,024 MiB in use; take more parts next time); VERDICT: INCOMPLETE (5) — no verdict: 1811 enumerated tests have no result
```

Lists of names over 20 are cut in the file with their count; the whole list goes to `missing.txt` beside it.

### The exit codes

0 GREEN · 1 RED · 2 ZERO EXECUTED · 3 HOST CRASH (these four are `assert-tests-ran`'s own numbers) · 5 INCOMPLETE (4 is that tool's usage code, left alone) · 129, 130, 143 told to stop (the result file is still written and says INCOMPLETE). Refusals: 70 usage · 71 the evidence folder is not fresh · 73 the stage is not held under the claim's name · 74 the enumeration · 75 the plan (its proof fails, more parts than types, a floor above what is enumerated) · 76 the guard, or an app already running at the products' path. 70, 71 and 73 mean what they mean in `Tools/hosted-run`.

### The stage

`--claim <name>` is required by RUN: it launches a host five times. It asks `Tools/stage status` before the enumeration and before every part, and prints the minutes left each time. It never claims, renews or forces. It releases only with `--release`, once, at the end, on every way out after the enumeration has started; a refusal before that releases nothing.

### The pins and their mutants

Headless: `python3 -I Tools/hosted-run-parts-pins.py [--mutants]`. A small made-up target (about 14 types with a nested suite, a parameterized test, a suite that skips whole, and file names whose order is not the types' order). Each case runs copies of the tools in a fresh folder under a throwaway HOME, with the real `Tools/stage` and the real `Tools/assert-tests-ran`; shims stand in for `xcodebuild` and `xcrun`, stand-ins for `hosted-run`, `active-host` and `guard.sh`. Two cases use the REAL `Tools/hosted-run`, so the two are known to fit. A mutant is the driver's text with one exact piece replaced; a piece that no longer occurs exactly once is STALE, never a pass.

| Pin | What it holds | The mutant that turns it red |
|---|---|---|
| `plan-same-twice` | the same enumeration, also shuffled, gives the same lists | `order-from-the-enumeration` |
| `plan-run-order` | file name in bytes, then line; never the type's name | `order-by-type-name` |
| `plan-balance` | each part within the largest type's count of an even share | `cut-by-types` |
| `plan-unplaced` | a type with no source is in a part, counted and named | `unplaced-dropped` |
| `plan-nested` | a nested suite rides with its parent; no list holds its name | `nested-named` |
| `plan-instruments` | the alarm in every part's line, the hold and close in no list | `alarm-once` |
| `plan-floors` | each floor is the part's count less the skips allowed; a floor above the total refuses (75) | `floor-shared-out` |
| `proof` | a list with a type taken out, put in twice, or unknown is refused | `proof-blind-to-missing`, `-doubled`, `-unknown` |
| `enum-refused` (eight cases) | each refusal of item 4: exit 74, no part started | `errors-pass`, `empty-passes`, `disabled-passes`, `other-target-passes`, `twice-listed-passes` |
| `run-refused` | no claim named, stage free, held by another, folder in use, guard refusing: its exit, nothing started | `claim-unasked`, `guard-unasked` |
| `run-line` | every part's line: `--targeted --gate`, no diagnostics option, `active-host` after the `--`, the same run file, its own folder, exactly its list | `no-active-host`, `not-a-gate-leg` |
| `run-red-goes-on`, `run-crash-goes-on` | the later parts still run; the verdict is the worst | `stop-at-the-first-red` |
| `run-claim-lapses`, `run-guard-refuses`, `run-app-left`, `run-products-change` | no further part, INCOMPLETE, the reason named; the app left running is never signalled | `claim-asked-once`, `guard-asked-once`, `app-left-ignored`, `products-unwatched` |
| `run-told-to-stop` | TERM reaches only its own `hosted-run`; a bystander lives; no later part; 143 | `stop-ignored` |
| `run-release` | the stage untouched without `--release`; with it, released after green, red and a stop, never forced | `always-releases`, `never-releases` |
| `run-real-green`, `run-real-hang` | the real `hosted-run`: a green run; a part stopped after its verdict with no readable bundle is INCOMPLETE | `log-accepted` |
| `check-same-text` | CHECK prints the result file's own bytes | — |
| `check-missing` | a suite dropped whole, one test dropped, a part never started | `missing-ignored` |
| `check-doubled` | a test in two parts; a test repeated inside one | `doubled-ignored`, `repetition-ignored` |
| `check-unlisted` | a result for a test not enumerated | `unlisted-ignored` |
| `check-instrument-missing` | an instrument absent from one part | `instruments-once-is-enough` |
| `check-unknown-result` | a case with no result or `unknown` | `unknown-counts` |
| `check-zero` | a part whose tests all skipped: ZERO, exit 2 | `verdict-from-names-alone` |
| `check-crash-complete` | a crash with every test present (fact 5) is HOST CRASH | `verdict-from-names-alone` |
| `check-outside-issue` | an issue outside every test is RED and quoted | `verdict-from-names-alone` |
| `check-never-in-front` | no `ACTIVE-HOST|CLOSE` line: INCOMPLETE | `front-unasked` |
| `check-total-floor` | every part over its floor, the total under: ZERO | `total-floor-unread` |
| `check-worst` | every pair of verdicts gives the worse one | `first-verdict-wins` |
| `check-counts-disagree` | the driver's counts and `assert-tests-ran`'s differ: INCOMPLETE | `counts-unmatched` |
| `check-trees-differ` | two parts on two trees: INCOMPLETE | `trees-unread` |
| `check-summary` | every number of the summary against totals worked out by hand, failures and known issues in several parts | `repeats-left-in`, `known-issues-from-the-lines` |
| `check-margin` | over half the ceiling is named, the compressor's share added; a restarted host's line said | `margin-unsaid`, `compressor-left-out` |
| `check-set-aside` | question 4 below | `set-aside-ignored` |

After them, unchanged and quoted: `zsh Tools/hosted-run-pins.zsh`, its `--mutants`, `zsh Tools/comment-only-pins.zsh`, its `--mutants`.

## FOR THE ORCHESTRATOR — what I would change in the rulings, and the questions

**Changes to A-1387-3, each with its reason** (A-1387-4 stands as it is; fact 8 supports it):

- Item 4 gains five refusals: a disabled test, a test outside `VariorumTests`, an identifier listed twice, not exactly one test plan, an enumeration that does not end.
- Item 7: the names alone pass a crashed host (fact 5) and `assert-tests-ran` alone passes an unreadable bundle (fact 6). Both are needed in every part, and their counts must agree.
- Item 8: known issues come from the bundles.
- Item 10: the margin counts what the compressor holds.

**Questions, each with what I would build:**

1. **ZERO or RED first?** Item 9 ranks RED over ZERO. `assert-tests-ran` ranks ZERO over RED inside one run. I recommend its order in both places, CRASH over ZERO over RED over GREEN with INCOMPLETE on top: the worst is then simply the highest number, and one run and four parts never rank the same facts differently. Every failing test is named in the file either way.
2. **A part never shown in front.** `Tools/hosted-run` can read GREEN when the request never reached the host (fact 11). I recommend INCOMPLETE for a part whose log holds no close line.
3. **The exceptions to "every part runs".** The five under item 9. The guard is the one to weigh: one touch of the mouse in the two seconds before a part ends the run. The alternative is to start the part anyway; `Tools/active-host` then refuses the act, and the part runs its 10 to 14 minutes in an app that is not in front, to a certain red, with someone at the machine. I recommend stopping.
4. **May one part be run again?** A hang after a verdict, or a claim that lapsed before part 4, otherwise costs the whole run. I recommend no resume mode, only a rule in CHECK: `plan/part-4.command` holds the line to type; the old folder is renamed `part-4.aside-1`, never deleted; CHECK lists every folder set aside with its own reading, and one that reads RED or HOST CRASH still counts toward the verdict. A part could then be run again for want of a reading, and never to turn a red green.
5. **A disabled test refuses the run,** or is only counted and named? I recommend refusing.
6. **The pointers.** A session composes its run from `Tools/assert-tests-ran --help`, the three phase skills' gate lines and CLAUDE.md. None of them will name this tool. I would leave all of them alone in this unit and hand you the lines for the closeout, since the first is PR #83's file and the others are yours.

**One fact to have in hand at the run:** "FEWER SUITES STARTED THAN NAMED" will stand in the folders of parts 2 and 4 (fact 12). It means suites that skip whole; the check by name is the answer to it.
