# VX-1261 UNIT 2 — what a test leaves behind, let go (VX-1266; lever L1, with VX-953's trace and the log-archive pair)

**NOT DONE (first line, kept current):** the FIRST SESSION is in progress — nothing measured in a window yet; the holder, the trigger, VX-953's trace and the log-archive pair are all PENDING. No committed test, product file, scheme, canon, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched. The second session (pieces 5–6, the teardown built) has not started and waits on the architect's ruling.

The brief is `notes/plans/vx-1261-faster-test-runs.md`, UNIT 2 BRIEF, FIRST SESSION (pieces 1–4, then RETURN with the proposal). S-1…S-6, A-1261-9/-10/-11, F-1261-1/-2/-4, the ENVIRONMENT TRAPS and the WINDOW PLAN shape bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none (this session reverts nothing). **Probes in the tree:** none yet (they will live only under the ignored `App/Variorum/VariorumTests/scratchpad/`).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; unit 1's record whole and its probe text; `vx-1233-dec-5-sitting.md` THE WINDOW's 701-D/701-E rows, "What the whole-target leg adds", "Leg D's other red"; TEXTKIT2_NOTES §0, §3, §4; the VX-229 suite whole and `vx-282-editor-notes-fixes.md` § U5 with the u5b heap table and u5c/u5d; `TakesExpansionMemoryTests.swift` around the arm; VX-953's text and comments (Linear, read-only); the common window shapes; `HostedEventWait.swift`; `Tools/assert-tests-ran --help`; `Tools/active-host`'s header) | DONE |
| 1 | Piece 1 — the holder, named (probe + `heap`/`leaks` reference trees on my leg's host) | IN-PROGRESS — the probe being written |
| 2 | Piece 2 — the trigger, named (candidate shared changes against N leftovers; the like-for-like slice) | NOT-STARTED |
| 3 | Piece 3 — VX-953's margin-grid red, traced (A-1261-11; bounded) | IN-PROGRESS — the kept logs read (below); the legs PENDING |
| 4 | Piece 4 — the log-archive pair (A-1261-10) | NOT-STARTED — one Sonnet lookup first |
| 5 | The WINDOW PLAN, then READY | NOT-STARTED |
| 6 | The window(s), read | NOT-STARTED |
| 7 | The proposal (the teardown's shape), FOR THE ORCHESTRATOR, cleanup | NOT-STARTED |

## THE INSTRUMENTS, checked before any window (headless, on a throwaway process of my own — no window, no app, no stage)

- `leaks <pid> -outputGraph=<f>.memgraph -noContent -quiet` writes a memgraph whose reverse traces (`leaks <f>.memgraph -traceTree=<address>`) and address lists (`heap <f>.memgraph -addresses=<class-pattern>`) work offline, after the window — so a hold on the stage costs one capture, and the analysis costs no stage time. Checked: a trace names the holding object, its field (`__strong things`) and the root (`Region … __DATA __common: 'holder'`).
- The autorelease-pool contents are NOT in a content-free memgraph; `leaks <pid> -autoreleasePools` reads them LIVE and marks with `**` every object held only by a pool (checked: an object autoreleased into an unpopped pool shows as `** 0: <ZZTCPooled …>` under its `POOL BOUNDARY`).
- The Debug test host carries `com.apple.security.get-task-allow = true` (the products' entitlements), so `leaks`/`heap` may read it (VX-282's heap decider read the same app).
- The sandboxed host can be signalled through its own container's `Data/tmp/` (my shell may create files there; checked with one file, removed).
- Suites run in the order of their FILE BASENAME (a `Protection/` suite runs among the S files, in the BEFORE log), so a probe file named `ZZ…` runs last and one named `AAA…` runs right after the active-host hold, wherever it sits.

## PIECE 3 — VX-953's margin-grid red: the kept logs read first (MEASURED unless marked)

The failing case is `TakesSeededEntryLandingTests.theWalksNoteLandsOnceAndStays(_:)`, case `w2MarginGridP25toP35` (the suite lives in `TakesExpansionMemoryTests.swift`; the second showing's landing must end with `articleLandingCorrections == 0`). Its own per-turn trace (`W2-TRACE`) in the four kept runs that hold it:

| Run | Shape | Turns of the second showing | Where her block rests before the watch's quiet look | Corrections |
|---|---|---|---|---|
| VX-1233 701-D (35-suite slice) | slice | fast — samples 47–50 ms apart (293, 406, 453, 502 ms), aims 4 → 26 | 17.5 pt (home 20.0), offset 2,659.0 | **1** ("HOP 1" at ≈ 600 ms), red |
| unit 1 P2 (the same slice) | slice | fast — 275, 387, 434, 481 ms, aims 4 → 26 | 17.0 pt, offset 2,659.5 | **1** ("HOP 1 at 600 ms (top was -2.75)"), red |
| VX-1233 701-E (whole run) | whole | slow — first sample at 937 ms, aims 9 → 10 | 20.0 pt, offset 2,482.0 | 0, green |
| BEFORE (VX-1260's gate) | whole | slow — first sample at 642 ms, aims 4 → 9 | 20.0 pt, offset 2,656.5 | 0, green |

- **Reading (not yet shown):** the red goes with FAST turns, not slow ones. In both slice reds the board aims 26 times inside 500 ms and its last aim leaves her block 2.5–3 pt above home; the watch's quiet look (about 0.25 s after the last report) then corrects once. In both whole runs, where every turn is slower, the landing aims 9–10 times and rests exactly home. The three other margin-grid cases rest home in all four runs. So the red is not, on this evidence, a leftover slowing the slice: if anything the slice's turns are as fast as a fresh host's. Whether it reds ALONE (no preceding suite) is the first leg (PENDING).
- The trace's samples show one more fact: between the sample at 481 ms and the next at 698 ms in P2 (217 ms, about four turns' worth) there is no sample at all — the board was busy; the correction fell inside that gap.

## PIECE 4 — the log-archive pair: what the kept bundles already say, and Apple's documentation

**Apple's documentation (one Sonnet lookup, read-only; Apple's own text unless marked):** `xcodebuild`'s man page: "-collect-test-diagnostics [on-failure | never] — Whether or not verbose and long-running diagnostics, like sysdiagnoses or log archives, are collected when testing. If not specified, the value in the test plan will be used." The test-plan documentation (developer.apple.com, "Organizing tests to improve feedback"): "Collect Test Diagnostics on Failure: Collect diagnostic information in any situation where a test fails, only when testing with `xcodebuild`, or never." Xcode 14's release notes: "XCTest captures a sysdiagnose once testing has finished and an error or failure is encountered. This behavior is controllable from a Test Plan or the `xcodebuild` command line interface." An Apple staff forum answer (thread 698054): "The command line setting overrides the test plan setting." Apple documents NO default, says nothing about passing runs, and does not document the two `IDETesting…LogArchive…` defaults unit 1 found in Xcode's binaries (no third-party source names them either). This machine's `man xcodebuild` (Xcode 27.1) carries the same text.

**What decides the archive — MEASURED across unit 1's 43 kept bundles (`xcresulttool export diagnostics`, then the bundle's own `Session-*.log`):** an archive is collected in a run exactly when XCTest RECORDED AT LEAST ONE ISSUE during it — and the issues that do it in this target are **Runtime Issues**: SwiftUI's "Modifying state during view update" and AppKit's "Invalid view geometry", which XCTest attributes to the test whose frame logged them (`_XCT_testWithIdentifier:… didRecordIssue:Runtime Issue at TakesCardHeightTests.swift:200: Modifying state during view …`). Pass or fail and run length do not decide it:

| Leg (unit 1) | Run line's seconds | xcodebuild's "Testing started completed" | Tail | Archive | Recorded issues |
|---|---|---|---|---|---|
| `TakesCardHeightTests` alone ×3 | 11.6 | 25.6 · 27.9 · 20.5 | 8.9–16.3 s | yes ×3 (≈ 229 MB) | 47 Runtime Issues (A1) |
| `LibraryReturnPlaceMountTests` ×3 | 27.4–27.6 | 38.1–40.2 | 10.6–12.8 s | yes ×3 | 1,118 (A1) |
| `MembershipChoiceTests` ×3 | 19.4 | 28.0–35.3 | 8.6–15.9 s | yes ×3 | 32 (A1) |
| P1 (the census probe, 1 test) | 3.2 | 24.7 | 21.5 s | yes | 160 |
| `WriteTakesPanelRoutedCommandTests` ×3 | 25.8–25.9 | 27.4–27.5 | 1.5 s | no ×3 | 0 (99 "Modifying state" lines in its log, none recorded) |
| `MastheadLayoutTests` · `CalmButtonDisabledFaceTests` · `OutlineRoomTests` · `PrinceFreshStoreTests` · `VX347…` · `BookIndex…` · `BookMasthead…` ×3 each | 5.9–23.1 | — | 1.5–1.6 s | no | 0 |

So the BEFORE run's 144-s tail is the price of a whole run that records Runtime Issues (it does, in hundreds of tests) — not of a whole run as such. Leg pair S2/S3 measures what `never` does to it (PENDING).
