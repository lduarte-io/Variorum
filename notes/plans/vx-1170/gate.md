# VX-1170 — the combined gate (the plan's LIVE STATUS row G; one shared whole run for this branch, #83 and main's final state)

**NOT DONE (first line, kept current):** PREPARED, TWO PLANS STANDING — L0b read the machine KEPT at 12:45, so the ONE whole run did not start; dec11 is asking Lillian whether the gate may run as TWO HALVES. The split is prepared headless below (THE SPLIT); NOTHING hosted runs until her answer comes through dec11. If L0b reads FREED before her answer, the plan snaps back to the ONE whole run exactly as READY'd (THE WINDOW PLAN, unchanged). Before that: READY — the union tree made and its Mac product built from scratch; the core whole ran green at this branch's tip (both per-product runs); the window plan and every prediction are written BEFORE anything hosted runs. Nothing hosted has run; no claim is held. The `reask`-revert and LRU-revert products are NOT built yet — by dec11's sequence change they build after the whole Mac ends.

Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (the window owes it).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading, myself: the plan's LIVE STATUS row G whole, A-1170-8, A-1170-17…-20, F-1170-12 with its POLARITY line, ENVIRONMENT TRAPS, the skill's "Reading a gate", `notes/KnownFlakes.md`, `comment-pass.md` (the LRU leg), `probes/u2-revert.diff.txt`, `notes/SessionResiliencyProtocol.md`; unit 2's record (the R1 leg's shape); vx-1324's unit 11 record (the counts) and vx-1323's gate reading (`notes/plans/vx-1323/stage-windows.md` windows 13–14) | DONE |
| 1 | The union tree | DONE — below |
| 2 | The Mac product, from scratch, from the union tree | DONE — below |
| 3 | The core whole at this branch's tip (two per-product runs, MCP first) | DONE — both green, exactly as predicted (below) |
| 4 | READY: the three SHAs, the predictions, the window plan | THIS COMMIT |
| 4b | L0b read KEPT (12:45, dec11): the whole run does not start; THE SPLIT prepared headless (enumeration, cut, lists, proof, sensitivities) | DONE — this commit; the halves run only at her word via dec11 |
| 5 | The window (at the relayed GO) — ONE whole run if FREED, or the TWO HALVES at her word | NOT STARTED |
| 6 | After the whole Mac: the `reask`-revert and LRU-revert products (fresh folders, named edits restored, diff 0) and their two legs | NOT STARTED |
| 7 | Release; the result lines in full form | NOT STARTED |

## THE THREE SHAs (MEASURED)

- **This branch's tip:** `f56b1daa1abc4c2c53e629b59609d5448febb1e6` (`vx-1170-takes-compare-follow-ups`; main `c6818f982` merged in — the merge base with `origin/main` is `c6818f982`).
- **#83's tip:** `78c121df6` (`origin/vx-1324-what-ran-green`; its code frozen at `f34f23cfb` — `git diff --name-only f34f23cfb 78c121df6` lists three files, all under `notes/plans/vx-1324/`; its merge base with `origin/main` is `c6818f982` too).
- **The combined commit:** `d3dc6d24844a703624c6560c5d242804f675dc9d` — a merge of `78c121df6` into `f56b1daa1` in the THROWAWAY detached worktree `~/dev/variorum-vx-1170-gate` (`git worktree add --detach … f56b1daa1`, then `git merge --no-ff origin/vx-1324-what-ran-green`): clean, no conflict. Never pushed, never a PR; the worktree is kept until the orchestrator's word (the merge-equality check needs the tree).
- **The union is exact (MEASURED, `git diff --stat`):** combined vs this tip = #83's diff vs main (118 files, +13,227 −92); combined vs #83's tip = this branch's diff vs main (144 files, +18,806 −468). No file is changed by both branches (the intersection of the two name lists is empty).

## THE BUILD (MEASURED)

- **The Mac product:** `~/dev/variorum-vx-1170-gate/App/Variorum/DerivedData/vx1170-gate` — the GATE worktree's ignored folder (fresh; it did not exist before). `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1170-gate -disableAutomaticPackageResolution`, 12:36:29 → 12:40:25, "** TEST BUILD SUCCEEDED **", exit 0; 0 errors, 113 warnings (none on a line this run wrote — the one in a touched file, `PaneSurface.swift:208`, dates from 13b); `git status --porcelain` empty after (the lockfile unmoved); 3.3 GB; the run file `Variorum_Variorum_macosx27.0-arm64.xctestrun`. Built beside the headless core runs (dec11: headless beside headless), load 2.4 → 15.6.
- **Not yet built (dec11's sequence):** the `reask`-revert and LRU-revert products — after the whole Mac.

## THE CORE WHOLE, at this branch's tip `f56b1daa1` — not the union: #83 changes no file under `Sources/` or `Tests/` (its 118 files are `App/Variorum/VariorumTests/`, `Tools/`, `.claude/skills/` and `notes/`), so the core at the union is the core at this tip

- **MCP (MEASURED, 12:36:40 → 12:37:24, `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test --filter 'VariorumMCPTests\.'`, exit 0):** "✔ Test run with 945 tests in 164 suites passed after 38.350 seconds." — 945 passed, 0 failed, 0 skipped lines; no hang (VX-1018 did not recur). Main's own at vx-1323's gate read 944 in 164; this branch adds one (`MCPTakeToBlockServerTests`).
- **Core (MEASURED, 12:39:33 → 12:42:11, `--filter 'VariorumCoreTests\.'`, exit 0; load 15.3 → 7.5 beside the Mac build's end):** "━ Test run with 4814 tests in 675 suites passed after 153.290 seconds with 15 known issues." — as predicted (main's 4,807 + this branch's 7); 4,788 passed lines and 5 tests passing with known issues, 0 failed, 21 skip lines (the gated probe suites); the fifteen exactly the standing set: `LostReplyChangeTests` 8 (VX-1334's eight), `PairCatchUpTests` 1 + `PairInvariantPinsTests` 4 (the Castle pair's five), `PrinceSeedConvergenceTests` 2 (VX-1187's two). No hang.

## THE PREDICTIONS (written before anything hosted runs)

**The whole-Mac totals (TRACED by count, tied to a measured line):** the raw `@Test` count over `App/Variorum/VariorumTests` reads `origin/main` 7,151, #83 7,165, this tip 7,211, the union **7,225** (main's line before the alarm read 7,150 against a raw 7,150, unit 11's tie). Suites: vx-1323's tree (main before the alarm) printed 1,250; the alarm adds one (`GraphTableAlarmTests`), #83 two (`KeptDefaultsTests`, `KeptIdleSweepMarksTests`), this branch eleven (new `@Suite` types: `CompareOutlineMintOncePerFlightTests`, `MoveTakeUndoCountTests`'s, `PaneFirstWidthTests`, `LensesReorderDropLineTests`, `CompareReorderDropLineTests`, `TakesCalloutGlyphTests`'s, `TakesFindKeyHoldTests`'s, `TakesPreProjectionFaceTests`'s, `TakesRailGlideFirstShowingTests`'s, `TakesScrollBloomCollapseTests`, `TakesStalePagesRuleTests`) — **1,264** (READING: counted from `@Suite` declarations, not tied to a printed line). Skipped: main's 34 under the in-front road; neither branch adds a skip trait — **34**, so **7,191 executed**.

**The whole Mac, predicted:** "━ Test run with 7225 tests in 1264 suites passed after ≈2,950–3,050 seconds with 16 known issues." — `assert-tests-ran` "executed 7191 (passed 7185, failed 0, expected failures 6) - skipped 34". The +74 against main: **#83's +14** (`KeptDefaultsTests` 6, `KeptIdleSweepMarksTests` 5, `LeftWindowsCoverageTests` +3) and **this run's +60** (`TakesFindKeyHoldTests` 20, `TakesFindBoardTests` +13, `PaneFirstWidthTests` 6, `ReorderDropLineTests` 6, `CompareOutlineMintColumnTests` +3, `MoveTakeUndoCountTests` 3, `TakesScrollBloomCollapseTests` 3, `TakesPreProjectionFaceTests` 2, `TakesRailGlideFirstShowingTests` 2, `TakesCalloutGlyphTests` 1, `TakesArticleScrollTests` +1); **the alarm's +1** is already in main's 7,151.

**The sixteen known issues, by name:** the standing fourteen main's FREED-state run recorded (vx-1323's gate: 14 known, 4 expected failures — none of them VX-1293's; there the forced test FAILED "Known issue was not recorded") — `IndexTierMetricsTests`' 4 (TK2's short extra line, #154 (b)), `CommentPanelHostLifecycleTests`' 9 (the runner keeps a dismissed panel alive: the popover test's 3, the sheet test's 3, the nested sheet's 3 — TRACED from the call sites), and **`ringHoldsIt`** (QUESTIONS #157 (7), the Esc boundary in `TakesFindBoardTests`) — plus **#83's two `theGuardRecordsAnIssueOutsideTheTrait()`**, in `KeptDefaultsTests` and in `KeptIdleSweepMarksTests` (unit 11 read each alone: one known issue, one expected failure).

**The VX-1293 delta, said plainly:** this run REMOVES every VX-1293 known-issue mark — main has two (`TakesFindBoardTests`: the forced test's `withKnownIssue("VX-1293: …")` and the Esc boundary helper's intermittent misroute branch); the union holds no `VX-1293` string in that file at all. Against main's FREED-state whole run the known-issue count does not move for it (neither mark recorded there), and main's ONE failure — the forced test's unrecorded known issue — is gone: the forced test is plain and passes in either machine state (the re-ask heals the misroute when it fires; the field holds directly when it does not). Against a KEPT-state run of main the count would drop by 1 (the forced test at the default repetition) or 2 (if the boundary's branch fired too). The run's own count therefore reads 16 = 14 + #83's 2, with no VX-1293 mark among them.

**The graph-table line (the alarm), expected near the end, after the coverage suite and before the active-host close:** `graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); <U> MiB in use now, the highest page in use ends at <H> MiB (4 map entries from 0x…; pid <the host's pid>, host up ≈2,950 s; macOS 27.0.1)` — step 64 as the FREED-state whole run read ten minutes in at vx-1323's gate (10.3 MB allocated in a 64 MiB region); <U> is a whole run's let-go level, not predicted (unit 8b: higher than one suite's 1.1 MiB). A step of 256 or 1,024 is said aloud. It is QUOTED beside the run's own line.

**`CapabilityRegistryTests` + `ShellChromeTests` (the first leg):** "✔ Test run with 38 tests in 2 suites passed after … seconds." — 32 + 6 (the `ShellChromeTests` type alone, the file's other two suites not named), executed 38, skipped 0. Neither branch changes either file; they join at dec11's word because three `Registry/` files moved on main.

**`TagColorEscapeTests`, normal host:** "✔ Test run with 4 tests in 1 suite passed after … seconds." with `escapeAddressedToThePopoversOwnWindowAbandonsTheDraft()` EXECUTED (the in-front road skips it; vx-1323's gate read the same line at 3.504 s).

**The `reask`-revert leg (F-1170-12; the machine-state POLARITY: the misroute FIRES in the page-KEEPING state, KEPT; a window where the forcing never misroutes ran FREED):** `(TakesFindBoardTests)`, `TEST_RUNNER_VARIORUM_TAKES_FIND_RACE_REPS=5`, `TEST_RUNNER_VX1293_REVERT=reask`, the normal host (unit 2's R1 shape), 21 tests. Its two possible readings, each said plainly:
- **If the machine is FREED (the misroute does not fire):** the forced test's five repetitions PASS on the revert — with no misroute there is nothing for the re-ask to heal, so the pin reads green on both sides IN THIS STATE; that is the machine, not a hollow pin, and the 14:45 red on 2026-12-13 (R1: "✘ Test run with 12 tests in 1 suite failed after 94.459 seconds with 9 issues (including 1 known issue).", KEPT) stands as the measured red-on-old. `aKeyTypedBeforeTheAskAgainDoesNotCancelIt()` stages the same forced order and is predicted green with it. `commandFInTheTurnTheWindowNarrowsGivesTheFieldTheKeyboard()` (the lost-request shape) may read either way — its dependence on the state is unmeasured; if red, by its "took" line. Everything else green; one known issue, `ringHoldsIt`.
- **If the machine is KEPT (the misroute fires):** RED by name as R1 — the forced test's repetitions at "held", the narrowed-window pin at "took", `aKeyTyped…` at "took"; any other red (the key-hold pins that stage the forced order) named as read; `ringHoldsIt` the one known issue.

**The LRU red leg (`comment-pass.md`):** `(PaneFirstWidthTests)`, normal host, 6 tests, on the LRU-revert product — "✘ Test run with 6 tests in 1 suite failed after … seconds with 2 issues." by exactly `aReWrittenIdentityOutlivesTheCapWhileTheOldestOtherLeaves()`'s two lines — "A, re-written before the cap was crossed, survives the crossing" and "the oldest other — written longest ago once A was re-written — leaves" — its non-vacuity lines and the other five tests green. On the gate's own product (inside the whole Mac) the pin is green.

## THE WINDOW PLAN (one claim, ~80 min, QUIET; every leg through `Tools/hosted-run`, which reads `Tools/assert-tests-ran` with a fresh bundle; the union tree's own tools; the products by path)

Fixed for every leg: from `~/dev/variorum-vx-1170-gate/App/Variorum`, `X=DerivedData/vx1170-gate/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun` (the revert legs their own folders'); evidence folders `DerivedData/vx1170-gate-w/<leg>/` (fresh, one run each); suite-level `-only-testing:VariorumTests/<TYPE>` as a zsh array with its count; knobs as `TEST_RUNNER_<NAME>=…` in front of `hosted-run`; at every leg's start and end zero Variorum instances by path (`pgrep -lf "MacOS/Variorum$"`, the test host excepted mid-run), new `~/Library/Logs/DiagnosticReports/Variorum-*.ips`, `pgrep -fl "Problem Reporter"`, `uptime`, the gate tree's porcelain; every result line names BOTH SHAs (`f56b1daa1` · `78c121df6`) and the combined `d3dc6d248`. **THE MORNING RULE (she is around):** input that is not the run's — another app taking the front, the screen locked, her app started — means STOP: the run stopped by my own xcodebuild's PID, the claim released, a report. Watched between polls by the frontmost process and `Tools/WalkKit/guard.sh --author` (read only).

| Leg | What | Host | Expect ≥ | Predicted | Minutes |
|---|---|---|---|---|---|
| W1 | `(CapabilityRegistryTests ShellChromeTests)` (2), `--targeted` | normal | 38 | "✔ Test run with 38 tests in 2 suites passed …"; 38 executed, 0 skipped | 1.5 |
| L0b | **vx-1324's leg, PLACED BY dec11** — its runner, product and line as dec11's GO says. **If L0b reads the state KEPT, the whole run does NOT start** (dec11 and Lillian decide); the window then releases and reports | — | — | FREED (the Mac was last read FREED at 11:49) | as dec11 places it |
| W2 | **THE WHOLE MAC**, `--whole`, `Tools/active-host` after the `--` (no `--claim`: legs follow) | active-host (in front) | 7191 | as above: 7225 in 1264, 16 known issues, 0 failing; the click pin `herClickAfterCommandFKeepsTheKeyboardWhereSheClicked()` at FULL strength (the active host lands the click — A-1170-18/-20); the close holding the front; the graph-table line | ≈50 |
| W3 | `(TagColorEscapeTests)` (1), `--targeted --gate` | normal | 4 | "✔ Test run with 4 tests in 1 suite passed …", the escape test executed | 0.5 |
| B2 | headless: the `reask`-revert product (below) | — | — | TEST BUILD SUCCEEDED; restored, diff 0 | ≈5 |
| B3 | headless: the LRU-revert product (below) | — | — | TEST BUILD SUCCEEDED; restored, diff 0 | ≈5 |
| W4 | `(TakesFindBoardTests)` (1) on the `reask` product, `--targeted`, REPS=5, `VX1293_REVERT=reask` | normal | 21 | the two readings above | 2.5 |
| W5 | `(PaneFirstWidthTests)` (1) on the LRU product, `--targeted` | normal | 6 | RED by the one pin's two lines | 1 |

≈ 70 min of legs and builds; ask 80. QUIET throughout (W2's landing and focus pins turn on pace; the builds run while nothing hosted does). Screen and keyboard: W2 (in front) and W4's forced orders.

**THE TABLE READ AND ITS ABORT RULE — dec11's words, exact, acted on during W2:**

> When the line `◇ Suite "The comment writing area, mounted offscreen (VX-179 U3)" started` appears, take the PID of the process whose executable path ENDS with your union product's `Build/Products/Debug/Variorum.app/Contents/MacOS/Variorum`, and run once:
>   vmmap -forkCorpse -summary <pid> | grep -a "AttributeGraph"
> Read "bytes allocated" on the `AttributeGraph_0x…` row. Not the virtual size.
> - Under 50 MB: go on.
> - 50 to 150 MB: read once more two minutes later. Go on only if it grew by less than 5 MB.
> - 150 MB or more, or grown by 5 MB or more: stop the run by your own xcodebuild's PID, release the claim, and report — a stopped run is no verdict.
> At the end the run prints its own "graph table:" line. Quote it beside the run's line; no end read of yours is needed.

The union product's executable path ends `vx1170-gate/Build/Products/Debug/Variorum.app/Contents/MacOS/Variorum`. "My own xcodebuild" is the innermost `xcodebuild` in `hosted-run`'s own process tree, found by walking down from the `hosted-run` PID I started (never by name across the machine).

**The two revert products (B2, B3), built AFTER W2/W3 and before W4/W5, one at a time, each a named working-tree edit in the gate worktree, each a FRESH folder, `-disableAutomaticPackageResolution`, `git status --porcelain` after each build, restored with `git restore --staged --worktree <file>` the moment its build ends and `git diff` empty before anything else:**
- **B2 — `DerivedData/vx1170-gate-reask-rev`:** the kept knob diff `notes/plans/vx-1170/probes/u2-revert.diff.txt` applied with `git apply -C0` — its context lines moved since (the doc lines above the function were reworded and `if look >= 2` became `if look == Self.looks`), so a plain apply refuses; with zero context it lands EXACTLY its own lines in `askAgainIfTheRequestDidNotLand()` (MEASURED by a dry run on a scratch copy: the six-line DEBUG knob at the function's top, the guard line's `clicks.arrived` → `(clicks.arrived && revert != "gate")`; +7 −1, `TakesFindBar.swift` only). Unset, the product is the fix.
- **B3 — `DerivedData/vx1170-gate-lru-rev`:** `comment-pass.md`'s one-line revert in `PaneHeightMemory.remember` (`App/Variorum/Variorum/Surface/PaneSurface.swift`): `        entries[identity] = (entry, writes)` → `        entries[identity] = (entry, entries[identity]?.write ?? writes)` (the line is present verbatim in the union tree, TRACED).

**The gate-reading rule (her rule, R-1233-24) applies to every red:** a failure is a known flake only if its test is on `notes/KnownFlakes.md` (VX-499's `MastheadLayoutTests` cases, VX-1287's `BookMintLandingTests` case) with an open ticket AND passes alone right after — anything else is a red gate; never called green; a flake's sighting goes on its ticket that day. VX-953 is never a flake. **The second term:** a red only in a file of #83's means this gate may run alone (that PR's merge waits, this one may go) — the orchestrator's and dec11's call, reported, not taken.

**After:** `Tools/stage release --who vx-1170`; the result lines in full form (each quoting its run's own line, both SHAs, the executed and skipped counts, every failing test by name, restarts, instances, `.ips`, Problem Reporter); the union worktree and its products KEPT until the orchestrator's word; red logs copied into the main checkout's ignored `App/Variorum/DerivedData/vx1170-evidence/`.

## THE SPLIT — two halves, prepared headless (dec11's spec, 2026-12-14 after L0b read KEPT at 12:45; runs ONLY at her word, relayed by dec11)

**Why:** in the page-KEEPING state a whole run's host can exhaust SwiftUI's one graph table (VX-1363); each half's host starts with an empty table. Only she can allow a gate in two halves.

### 1. The enumeration — `xcodebuild -enumerate-tests` was NOT run (STOP-class, said to dec11)
`xcodebuild test-without-building -enumerate-tests` most likely LAUNCHES the test host for an app-hosted bundle. Apple's documentation is silent ("the set of tests that would normally execute will instead be listed"). Two third-party reports of observed behaviour say it boots the host: a cmux pull request ("it launches the app host too") and a Tuist issue ("boots each test bundle to discover its tests"). Swift Testing discovers its tests from the loaded image, which needs the bundle loaded in its host. (READING, about 80%, from one read-only lookup for the external fact; nothing was run locally.) For this target the host IS the dev-store Debug app, so the enumeration is a stage act. dec11's rule sends it back: if wanted, it can be the claim's first act (E0, about 1 minute): `xcodebuild test-without-building -enumerate-tests -test-enumeration-style flat -test-enumeration-format json -test-enumeration-output-path <file> -xctestrun "$X" -destination 'platform=macOS'`. Its type set would be compared with the two lists below before either half starts. One caution from the same reports: it can exit 0 with an `errors` list and zero tests, so both are read.

**In its place, the static enumeration (MEASURED by reading; `probes/gate-split-suites.py.txt`):** vx-1324's comment-and-string reader (`probes/` of vx-1324, `u9-count-tests.py.txt`) is run over the union tree's `App/Variorum/VariorumTests`. It lists every TOP-LEVEL type that holds `@Test` functions (in its body, its nested types, or any `extension` of it) in the order a whole run takes them: source FILE names in byte order (the folder not counting), suites within a file in line order (TRACED: `AAAActiveHostHoldTests.swift`'s header; measured over a whole run in `notes/plans/vx-1260/unit-3-active-host.md`). One reader fix was needed and is in the probe. A Swift regex literal `#/…"…"…/#` in `MCPSetupTabKeyTests.swift` derails the reader, which then counted that type at 0 tests and would have DROPPED it from both halves (the "three short" of unit 11's reconciliation). The probe blanks regex literals first.
- **The enumeration's totals:** 1,262 top-level suite types; **7,225 tests**, which equals the raw `@Test` count (7,225), and the raw count is tied to a printed line (main's 7,150 at vx-1323's gate). No type name repeats. No top-level suite is `private`. No XCTest case exists in the target.
- **The order is the run's order:** 1,215 of the 1,262 types matched a suite start line in vx-1323's whole run (`GATE.log`, read in place) by display name, and their start times rise with no inversion. The 47 unmatched are of three kinds: the union's 21 new suites; suites a whole run SKIPS whole (they print "skipped", never "started"); and suites with no display name (printed unquoted).
- The full ordered table: `probes/gate-split-order.tsv.txt` (order, file, type, tests, the vx-1323 start time).

### 2. The cut — at half of GATE-STYLE time
vx-1323's whole run: 10:33:04 → 11:21:51, 2,927 s, so half is 1,463.5 s, at 10:57:27. The nearest suite start is **10:57:38, `NotePickerRankingTests` (order 623)**, 10.5 s past half; the start before it, 10:56:48, is 39 s short. **Half 1 = orders 2–622** (`ActiveHostRecorderTests` … `NoteOpenLandingTests`); **half 2 = orders 623–1261** (`NotePickerRankingTests` … `GraphTableAlarmTests`). The road's hold (order 1, `ActiveHostHoldTests`) and close (order 1262, `ActiveHostCloseTests`) are in BOTH. `Tools/active-host` adds them itself to any `-only-testing` run, so neither list names them.

| | Types named | Tests (+ the road's 4) | Skipped (from vx-1323's skip lines, by time) | Executed predicted | Known issues predicted | Minutes |
|---|---|---|---|---|---|---|
| **Half 1** (`probes/gate-split-half1.txt`) | 621 | 3,653 → **3,657** | 25 | **3,632** | **15**: `CommentPanelHostSuites` 9 (the runner's retention), `IndexTierMetricsTests` 4, `KeptDefaultsTests` 1, `KeptIdleSweepMarksTests` 1 | vx-1323's 1,474 s + the half's new suites (≈15 s) ≈ **25** |
| **Half 2** (`probes/gate-split-half2.txt`) | 639 | 3,568 → **3,572** | 9 | **3,563** | **1**: `ringHoldsIt` (`TakesFindBoardTests`, QUESTIONS #157 (7)) | vx-1323's 1,453 s + the find-bar suite's growth and the new Takes suites (≈55 s) ≈ **25** |

- **Each half's predicted line:** half 1 "━ Test run with 3657 tests in … suites passed after ≈1,490 seconds with 15 known issues."; half 2 "━ Test run with 3572 tests in … suites passed after ≈1,510 seconds with 1 known issue.". The suites figure is not predicted per half, since Swift Testing counts nested suites and the road's own.
- **The 34 skips split by vx-1323's skip lines:** 25 before 10:57:38 (the capture harnesses, the opt-in oracle and Apple-keys suites, the list-face rig, the closed-panel probe, Export Note's gate) and 9 after (the shortcuts capture, the ninth-star traces, the in-front escape test, the generator sheet, the margin-grid capture, the MCP chapter capture, What's New's capture).
- **Expected failures:** half 1 5, half 2 1 (READING — main's 4 split as `ringHoldsIt`'s 1 plus 3 among the comment-panel and index-tier tests, with #83's 2 in half 1).
- **New suites in each half:** half 1 has `CompareOutlineMintOncePerFlightTests`, `KeptDefaultsTests`, `KeptIdleSweepMarksTests`, `MoveTakeUndoCountTests`. Half 2 has the rest of this run's (`PaneFirstWidthTests`, the two drop-line suites, `TakesCalloutGlyphTests`, `TakesFindKeyHoldTests`, `TakesPreProjectionFaceTests`, `TakesRailGlideFirstShowingTests`, the two scroll-bloom suites) and the alarm. The new-suite seconds are READINGS from this run's own short windows: the find-bar and key-hold suites ≈28 s together under the active host (A-1170-33's S1), against main's find-bar suite at 11.5 s in vx-1323's run.

### 3. How each half runs
The same product (`DerivedData/vx1170-gate`). `Tools/hosted-run --targeted --gate` (a merge gate's named leg: no `-collect-test-diagnostics` at all, VX-1315 — `--whole` refuses a command that names suites) with `Tools/active-host` after the `--`. The TYPE names come from the list file as `-only-testing:VariorumTests/<Type>`; the driver refuses a list whose length is not 621 / 639 (`probes/gate-leg.zsh.txt`, legs H1 and H2). Each half gets its own evidence folder, zero-instance checks between the halves, and its own host start, so its own empty graph table.
- **The table read per half:**
  - **Half 1:** dec11's rule exactly as written above. The trigger suite (`CommentTextAreaMountedTests`, order 268) is in half 1, about 9 minutes in. The kept-state rig `BookOutlineCostTests` (order 145) runs before it, so the read sees a kept page if one stays.
  - **Half 2:** it holds no such suite. The proposed analogue at the same minutes in is the start of `SavepointNameFaceTests` (order 870; `◇ Suite "A savepoint's name (13u3 UNIT D — item 14)" started`, 9 min 51 s into half 2 by vx-1323's pacing), with the same thresholds. dec11 to confirm or name another.
- **The graph-table line:** `GraphTableAlarmTests` sorts into half 2 only, so half 1 prints no "graph table:" line. OPTION, for dec11: name it in half 1 as well. It asserts nothing, makes no window, and gives each host its own end-of-life reading. The after-check's double then becomes 5 tests, not 4. As prepared it is NOT doubled (the spec doubles only the road's suites).

### 4. THE PROOF OF COMPLETENESS (written before either half runs)
- **Disjoint:** the two lists share no type (MEASURED: their intersection is empty). The road's two suites are in neither list and run in both through `Tools/active-host`.
- **Whole:** half 1 ∪ half 2 ∪ {`ActiveHostHoldTests`, `ActiveHostCloseTests`} = the 1,262 enumerated types, SUITE FOR SUITE (MEASURED by set equality against the static enumeration; against `xcodebuild -enumerate-tests` only if E0 runs).
- **THE AFTER-CHECK, stated now:**
  - The halves' own lines: tests 3,657 + 3,572 − 4 (the road's doubles) = **7,225**.
  - Executed (`assert-tests-ran`) 3,632 + 3,563 − 4 = **7,191**.
  - Skipped 25 + 9 = **34**.
  - Known issues 15 + 1 = **16**.
  - Each half's "suites started" against its named count must be equal (hosted-run's meta).
  - A shortfall in any of these is a dropped suite and voids the gate until found.

### 5. Tests that could read differently for having a different half before them (READINGS, each with why)
- **VX-953's landing arm** — `TakesSeededEntryLandingTests.theWalksNoteLandsOnceAndStays(_:)` (order 1048, half 2). Its pre-fix red turned on pace and history: alone, the margin-card deliveries came in more, smaller re-layouts; after a long run the second showing mounted later and heard fewer steps. In half 2 about 425 suites precede it instead of about 1,047. The fix took away the cause (the rail glide at a first showing), green alone ×3 and in slices, so it should be green either way; a red is a finding, never a flake.
- **The rest of the landing family in that file and its neighbours** — `TakesExpansionMemoryTests`, `TakesExpansionRemountTests`, `TakesLateRemeasureReaimTests`, `TakesSlotSplitExpandAllTests`, `TakesExpansionCostTests` (orders 1046–1051), `TakesArticleScrollTests` (1026; the straddling-row pin's remount reads `PaneHeightMemory`), and the margin-grid suites. Why: the landing's re-aim budget turns on how fast the column re-lays (F-1170-1); a fresher host lays out faster. `PaneHeightMemory` is process-wide but cleared at every `.leftWindowsLetGo` entry, so it carries nothing across suites that wear the trait.
- **The find-bar suites** — `TakesFindBoardTests` (1052) and `TakesFindKeyHoldTests` (1053), half 2. Why: host state.
  - The forced misroute FIRES in the KEPT state — the state the halves would run in — and the re-ask heals it (measured 22 of 22 in that state).
  - The click pin's first line depends on whether AppKit spends the posted click on making the window key, which depends on what ran before: it passed inside a slice and failed alone in the INACTIVE host. Under `Tools/active-host` it passed alone 3 of 3, so both halves run it at full strength.
  - The key-hold pins branch on `NSApp.isActive`.
  - A red in any of them is VX-1293's family, read by name.
- **Anything reading a defaults domain another suite writes.**
  - Every suite that wears #83's `.keptDefaults(suite:)` or `.keptIdleSweepMarks` is checked to leave its domain as found. A suite reading the shared Debug domain without them can see a different value when its predecessors change.
  - The board header's style menu writes the GLOBAL "Takes open as" setting (seen in the walk). The Takes suites use per-test defaults suites (unit 11's grep: `"TakesArticleScroll-\(UUID())"` and the like), so they are insulated.
  - `NoteMemoryDefaultsTests` (621) and `NoteOpenLandingTests` (622) close half 1; the latter's "the start on the run's FIRST open" is session-scoped, but it mints its own notes.
  - `IdleSweepMarkTests` (721, half 2) reads marks other suites may leave (#83's guard covers the suites that wear it).
- **Cold-host and first-in-process effects at half 2's start** — `NotePickerRankingTests` onward run in a host that has drawn nothing yet: first-render and font costs land on half 2's first page-mounting suites instead of mid-run. A timed bound there could read slower. Known timed or cost suites sit in half 1 (`NoteIndexColumnScrollCostTests` 618, `BookOutlineCostTests` 145), except `TakesExpansionCostTests` (1051; "measured"). Compare's suites sort into half 1 (file names under C), where they stand exactly where a whole run puts them, after the same predecessors — no change there.
- **The written flakes** — `MastheadLayoutTests` (VX-499, 582) and `BookMintLandingTests` (VX-1287, 120) are both in half 1. Both were seen only in whole runs. Her gate rule reads them as ever.
- **The road's close in each half** must hold the front for about 25 minutes, twice instead of about 50 minutes once. One more chance for the morning rule's stop, not a different reading.
- **Not sensitive by construction:** the pure-rule suites; `LeftWindowsCoverageTests` (it reads the sources); the alarm (a reading, never a verdict — it reads half 2's host alone).

## WHAT I DID NOT VERIFY (as of READY)

- The suite count 1,264 is counted from `@Suite` declarations, not tied to a printed line.
- Which machine state the window meets: L0b read KEPT at 12:45, so W2 did not start; W4's reading follows the state at its own minute.
- That `xcodebuild -enumerate-tests` launches the host (a READING from public reports; it was not run). The halves' completeness rests on the static enumeration, tied to the raw count and to vx-1323's printed line.
- The per-half minutes and expected-failure split are READINGS from vx-1323's pacing and this run's short windows.
