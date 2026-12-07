# VX-1261 UNIT 1 — the profile: where the hour goes, measured (VX-1266)

**NOT DONE (first line, kept current):** piece 1 is done (the 860 s were the parameterized tests); pieces 2–4 are open; no probe is written; no window has run. No test, product file, scheme, canon, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1261-faster-test-runs.md`, UNIT 1 BRIEF; S-1…S-6, A-1261-1…8, the ENVIRONMENT TRAPS and the WINDOW PLAN shape bind. This unit measures and reads; it changes no test. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none (this unit reverts nothing). **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; VX-1266's text under THE ROSTER; `vx-1233-dec-5-sitting.md` THE TEST HARNESS and THE WINDOW's 701-D/701-E rows, "What the whole-target leg adds", INV-701-READ's "Why the real pin passes alone…"; `vx-1260/unit-4-waits.md` Tables 1 and 3 and the second session's settle-hop trace; `HostedEventWait.swift`; `Tools/assert-tests-ran`) | DONE |
| 1 | Piece 1 — the run's time accounted whole (the BEFORE log and bundle) | DONE (this commit) — below; one READING left for the window (the 144-s tail is the log archive's collection) |
| 2 | Piece 2 — what the slowest hundred tests and fifty slowest suites wait on | IN-PROGRESS — rankings done; reading the suites |
| 3 | Piece 3 — alone against in-run; what piles up (the probe) | NOT STARTED |
| 4 | The WINDOW PLAN, then READY | NOT STARTED |
| 5 | The window, read | NOT STARTED |
| 6 | Piece 4 — the levers table, the recommended order and cut | NOT STARTED |
| 7 | Cleanup: probe deleted (source kept as text), `git status --porcelain` empty | NOT STARTED |

## THE BEFORE RUN (the evidence read; READ ONLY, nothing copied but numbers and short lines)

`~/dev/variorum/App/Variorum/DerivedData/vx1260-evidence/gate/normal/`: `normal.log` (153,752,041 bytes, 1,413,944 lines), `normal.xcresult`, `meta.txt`, `assert.txt`, `focus.log`.

- `meta.txt`: START 2026-12-06 17:17:44, load 1.18 1.95 2.57; products `vx1260-final`, sha `22c318245`, no knobs; xcodebuild exit 0; END 18:15:07, load 1.49 2.56 2.65.
- The run's own line: "━ Test run with 6952 tests in 1216 suites passed after 3265.475 seconds with 15 known issues."
- `assert-tests-ran`: executed 6919 (passed 6914, failed 0, expected failures 5), skipped 33, from the result bundle — GREEN.
- The bundle's summary: `startTime` 17:17:45.605, `finishTime` 18:14:55.702 (3,430.1 s); xcodebuild's own "3429.801 elapsed -- Testing started completed" at 18:14:55.667.

## PIECE 1 — the run's time, accounted whole (MEASURED from the BEFORE log and bundle unless marked)

**The 860 s is not outside the tests: it is the 174 parameterized tests the first reading did not count.** A parameterized test's end line reads "✔ Test name(arg:) with N test cases passed after D seconds." and, in this log, begins with a zero-width space (U+200B) — 172 of the 6,919 end lines do. Counted with them, the tests' own durations are 6,919 end lines summing to **3,264.043 s** — 6,745 plain tests 2,407.107 s (the first reading's 6,743 lines and 2,407 s) plus 174 parameterized tests (452 cases) **856.936 s**. The run's line says 3,265.475 s: **1.43 s of the run lies outside every test's reported duration.**

- **Where the remainder falls.** Inside the 1,200 leaf suites the tests account for all but 0.84 s of the suites' own durations. Against the wall clock (the log's timestamped lines — 1,393,830 of its 1,413,944 lines carry one): at 4,216 test ends bracketed by timestamps under 0.5 s apart, the wall clock since the run's start minus the running sum of test durations stays between 0.19 s and **1.72 s** for the whole run, growing to 1.41 s by the end. No gap hides anywhere — not at suite boundaries, not late in the run. The result bundle's own times carry durations only (`xcresulttool get test-results tests | test-details | activities` give no start times), so the timeline is the log's.
- **The parse traps, for the next reader of a log:** the U+200B prefix; suites with no display name ("◇ Suite ChromeMinHeightTests started."); and the app's stderr and xcodebuild's console lines interleave byte-wise — one suite-start line in this log is cut mid-word by an app log line. The test lines are xcodebuild's console chunks; the app's lines are the host's own stderr.
- **By size (all 6,919 tests):** 138 tests of 5 s or more take 1,371.0 s; 595 of 1–5 s take 1,304.8 s; 1,829 of 0.05–1 s take 532.5 s; 4,357 under 0.05 s take 55.7 s.
- **By concentration:** the 10 slowest leaf suites 757.6 s (23 %), the 50 slowest 1,751.5 s (54 %), 100 → 2,295.0 s (70 %), 200 → 2,820.0 s (86 %); the 100 slowest tests 1,158.0 s (35 %), 200 → 1,645.7 s (50 %), 500 → 2,385.0 s (73 %).
- **By run order (quarters of 1,729–1,730 tests):** 549.2 · 994.5 · 795.9 · 924.4 s. (The first reading's 438 · 580 · 693 · 696 s lacked the parameterized tests.) Not monotonic: the mix of tests decides it; whether a test costs more late is piece 3's.

**xcodebuild's 178 s outside the run line (3,443 s of wall clock: `meta.txt` START 17:17:44 → END 18:15:07):**

| Span | Seconds | What (source) |
|---|---|---|
| 17:17:44 → 17:17:48.0 | ≈ 4.0 | xcodebuild starts, the test session sets up (`Session-…log` "Beginning test session" 17:17:46.113), the host launches and bootstraps (authorization for the host's pid 17:17:47.038), XCTest's "All tests" line 17:17:47.998 |
| 17:17:48.0 → 18:12:13.47 | 3,265.475 | **the run** (its own line); the tests' durations 3,264.043 |
| 18:12:13.47 → 18:12:14.16 | 0.7 | the host ends its session ("Wait … completed after 3265.701s", "confirming end of session with the harness") and disconnects ("Lost connection to test process" 18:12:14.164) |
| 18:12:14.46 → 18:12:27.12 | 13.0 | xcodebuild flushes its delegate queue — "delegateBlockQueue.count: 249343" — the forwarded console chunks, to the session log's last line |
| 18:12:27 → 18:12:32 | ≈ 5 | the scheduler's "finished successfully" 18:12:31; the session's system log archive ends at 18:12:32 (its `Info.plist` `EndTimeRef`) |
| 18:12:32 → 18:14:55.67 | **≈ 143.7** | nothing logged by any of the bundle's logs; then "IDETestOperationsObserverDebug: 3429.801 elapsed -- Testing started completed". **READING (strongly supported):** xcodebuild collecting the session's system log archive — `test-session-systemlogs-2026.12.06_17-17-45--0700.logarchive`, 331 MB inside the bundle (754 MB with the session log and stdout when exported), covering 17:17:45 → 18:12:32; testmanagerd's log ends "Moved logarchive from /var/tmp/test-session-systemlogs-…". Not shown by a timed run with the collection off. |
| 18:14:55.67 → 18:15:07 | 11.3 | the result bundle written (every `Data/` file's mtime 18:15:07; 16,106 files) |

Sum 3,443.0 s. **The tail recurs in every kept whole run** — xcodebuild's "Testing started completed" minus the run's own seconds: 129.8 (701-E), 164.3 (BEFORE), 168.5 (whole-1), 169.8 (active-1), 174.7 (the activated gate). In 25 kept runs of 2.7–220.7 s it is 1.5–16.8 s. It grows with the session's length, as a log archive of the session's span would.

**The switch (TRACED in Xcode 27.1's own binaries, `strings`):** `IDEFoundation` carries the defaults `IDETestingCollectLogArchives` and `IDETestingDisableLogArchiveCollection-LocalComputer` ("Capturing log archives", "Requesting logarchive from", `isLogArchiveCollectionEnabled`), separate from `CollectTestDiagnosticsOnFailure` (xcodebuild's `-collect-test-diagnostics on-failure|never`, "verbose diagnostics (such as a sysdiagnose or logarchive) … when a failure occurs"). Which of them governs this archive, and what passing it on the command line does, is NOT verified (a window leg can show it — WINDOW PLAN).

**The app's own log volume (MEASURED):** 1,393,816 of the log's lines are the host's; 1,378,160 of them are AppKit's pair "[AppKit] Invalid view geometry: width is infinity." / "… width is too large." (689,089 + 689,084), 7,285 SwiftUI "Modifying state during view update", 857 × 3 SQLCipher "hmac check failed" lines (protection tests opening with a wrong key). The geometry pairs are carried by 1,407 tests (2,309.5 s of the run). Through the first three tenths of the run they are near zero (115 · 1,500 · 96 lines a tenth); from test ≈ 2,500 they appear in a third to a half of the tests, most often in a FIXED count per test whatever its length — 364 from test ≈ 2,620, then 408 from ≈ 3,000 to the end (816 = twice that in some) — so a bounded set of ≈ 204 views is laid out again by those tests, not a pile that keeps growing. Who holds those views and what re-lays them out is NOT traced (a READING: views left by the Library suites around order 2,537–2,630, re-laid out by a shared change some later tests make). Its cost in seconds is not measured; the 13-s flush above is the forwarding of these lines.

**The per-test defaults files (VX-964), counted:** `~/Library/Containers/io.lduarte.Variorum.debug/Data/Library/Preferences` holds 30,538 plists (120 MB, the oldest born 2026-07-22); 280 were born during the BEFORE run and 200 during the activated gate run.

## FOR THE ORCHESTRATOR

*(None yet.)*
