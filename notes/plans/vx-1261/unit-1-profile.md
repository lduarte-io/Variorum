# VX-1261 UNIT 1 — the profile: where the hour goes, measured (VX-1266)

**NOT DONE (first line, kept current):** pieces 1 and 2 are done (the 860 s were the parameterized tests; the slow hundred classed); piece 3's kept-log half is done and its hosted half waits on the window (the probe is built, the WINDOW PLAN written); piece 4 (the levers) is open. No test, product file, scheme, canon, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1261-faster-test-runs.md`, UNIT 1 BRIEF; S-1…S-6, A-1261-1…8, the ENVIRONMENT TRAPS and the WINDOW PLAN shape bind. This unit measures and reads; it changes no test. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none (this unit reverts nothing). **Probes in the tree:** `App/Variorum/VariorumTests/scratchpad/ZZVX1261U1ProbeTests.swift` (ignored; its text kept as `notes/plans/vx-1261/probes/ZZVX1261U1ProbeTests.swift.txt`, sha256 `fb3aced8…e655e`, identical).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; VX-1266's text under THE ROSTER; `vx-1233-dec-5-sitting.md` THE TEST HARNESS and THE WINDOW's 701-D/701-E rows, "What the whole-target leg adds", INV-701-READ's "Why the real pin passes alone…"; `vx-1260/unit-4-waits.md` Tables 1 and 3 and the second session's settle-hop trace; `HostedEventWait.swift`; `Tools/assert-tests-ran`) | DONE |
| 1 | Piece 1 — the run's time accounted whole (the BEFORE log and bundle) | DONE (this commit) — below; one READING left for the window (the 144-s tail is the log archive's collection) |
| 2 | Piece 2 — what the slowest hundred tests and fifty slowest suites wait on | DONE (this commit) — every one classed; the T rows traced, the G rows READINGS from the wait vocabulary |
| 3 | Piece 3 — alone against in-run; what piles up (the probe) | IN-PROGRESS — the kept logs' half written below (MEASURED); the probe built (`DerivedData/vx1261-u1`, `** TEST BUILD SUCCEEDED **` at `4edc1938d`); the hosted half PENDING the window |
| 4 | The WINDOW PLAN, then READY | DONE (this commit) — the plan below; READY sent |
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

## PIECE 2 — what the slow tests wait on (the BEFORE run's seconds; classes by reading)

**The classes** (a test's PRIMARY class is where most of its seconds go; ALSO names a second):
- **FIX** — a fixed wall-clock wait (Table 3's T4: `settle(0.35)`, `timeout: 1.5) { false }`, `wait(seconds: 1) { false }`) standing in for "the layout, the query or Write's settle hop has landed". No product clock decides what the test reads after it, or only Write's settle hop, which is no clock (VX-1260 unit 4's second session, `HostedEventWait.swift`'s header).
- **TURN** — a fixed count of turns (T3: `until: { false }, maxTurns: N`, `turns(40)`, `pump()` = 6 turns) standing in for the same. A turn is a forced draw, a 20-ms pump, a yield and a 20-ms sleep: ≈ 45 ms alone, more in a whole run (piece 3).
- **CLOCK-PIN** — a wait through a product clock whose real pace the test PINS (Table 1's C-number): the landings' hold and quiet look (C1), the arrival state's life (C2), the flash (C3). S-3: these keep their pace.
- **CLOCK-SIT** — a product clock sat through that the test does not pin (C28's 3-s settle debounce under the real services; C8's paging; C9's sidebar settle).
- **SEED** — a large fixture built per test: the sample library's books seeded through the operations (Sherlock ≈ 3.9 s a test; the Welcome launch set ≈ 6.5 s).
- **SERV** — the real services booted per test (`AppBootstrap`, `AppServices`, the protection road, a fake server).
- **NEVER** — a bounded wait for an event the test host never delivers, so it runs to its bound in every run (VX-229's rig: the runner keeps the dismissed panel).
- **SWEEP** — the multiplier: mounts or states repeated across widths, voices, modes or cases (as ALSO it multiplies the primary's wait).
- **SCAN** — a scan over the source tree.
- **WORK** — real work that is the test's point (a randomized soak, a pixel comparison, a measured cost).
- **MOUNT** — a heavy surface mounted per test with event waits: the seconds are the mount and its renders.

**Evidence per row:** T = TRACED (the test's lines and its helper read by me); L = MEASURED in the log (its logged seeds, its silences); G = READING (classed from the file's wait vocabulary, counted by pattern, and the per-test durations — not read line by line).

**Across the whole run, where a count is cheap (MEASURED):** 75 tests whose log shows a sample-library seed hold **322.3 s** (13 suites; the seeding roads that do not log — `SampleLibrarySeeder.seed` called directly — are not in it, so it is a floor); the Library controls rig's two suites hold **290.2 s**, of which the fixed settles' floor, by the rig's arithmetic, is ≈ 230 s (VX-175's sweep 2 × 13 × (0.5 + 10 × 0.35) + mounts ≈ 106 s of 131.2; VX-350's 2 × 10 × (0.5 + 9 × 0.35) + mounts ≈ 75 s of 93.5; the rest ≈ 49 s over the other eight tests); the real-services suites (VX-509, VX-544, VX-510) **96.6 s**, ≈ 6.1 s of each drill arm two silences of ≈ 3.07 s each.

### The fifty slowest suites

| # | Suite (leaf) | Tests | Seconds | Class | Also | Ev. | What the seconds are |
|---|---|---|---|---|---|---|---|
| 1 | VX-175 — the Library's controls row fits the default window with the p | 8 | 184.2 | FIX | SWEEP | T | `settle(0.35)` after every state act, `settle(0.5)` per resize, 1.2 + 1.0 s at the mount (`LibraryControlsFlowTests.swift` rig); 13 widths × 10 states × 2 voices in the sweep — a fixed-wait floor of ≈ 106 s of its 131 s |
| 2 | VX-350 — the Library's controls and panel at narrow widths | 2 | 106.0 | FIX | SWEEP | T | the same rig: 10 rooms × 9 states × 2 voices (floor ≈ 75 s of 93.5 s), 7 widths × 2 voices |
| 3 | The Welcome arrangement — the shelf, the classics, the quicknote (13i- | 16 | 84.6 | SEED |  | T+L | the launch set seeded per test (49 logged seeds in 13 tests, ≈ 6.5 s a test); the claims are the arrangement's |
| 4 | Outline's landing (Act 10 correction round, batch B) | 27 | 67.5 | CLOCK-PIN | TURN | T | C1 `bookOutline` (1-s hold, 0.25-s quiet) — the landings are the claim; `{ false }` settles of 3–24 turns between steps |
| 5 | The takes article's scroll memory and its reveal rule (17p a, row 1) | 41 | 59.0 | TURN | CLOCK-PIN | T | 54 `{ false }` settles of 2–20 turns, two boards a test (A then B); C1 `takesArticle` landings pinned |
| 6 | The sample library — Sherlock as a real book | 17 | 58.2 | SEED |  | T+L | Sherlock seeded per test (≈ 3.9 s each, 15 of 17 tests); here the seed IS the claim |
| 7 | 13s-b U2 — the tour starts in the real shell | 11 | 51.2 | TURN | SEED | T | the real shell mounted; `settle(turns: 30/40) { false }` per tour step; the Prince seeded in some |
| 8 | Opening a note: the start on the run's first open, where she was on a  | 12 | 49.9 | FIX | CLOCK-PIN | T | fixed `timeout: 1.5 / 0.5) { false }` settles (Write's settle hop — no clock, VX-1260 R1) and C1 landings in Read and Takes |
| 9 | 18l-c U8 — the mode switch's comfort band and flash on Write and note  | 8 | 49.8 | FIX | CLOCK-PIN | T | fixed 1.5 / 0.5 / 0.6 s settles; `carryIntoRead` waits for Read's `DONE` (C1 `readNoteEdit`) with a 2-s floor; C3 flash pinned |
| 10 | Write's take panel — every routed command acts on the panel's block (V | 38 | 47.1 | MOUNT | TURN | G | 38 tests ≈ 1.2 s each: the editor and its take panel sheet mounted per test; event waits with turn bounds, 21 fixed-turn sites |
| 11 | Note Read's far landing arrives at its anchor and holds (18l U1) | 7 | 46.7 | CLOCK-PIN | SEED | T+L | C1 `readNote` landings pinned; Sherlock seeded in two tests (8.8–8.9 s) |
| 12 | Read ▸ Scroll's chapter landing (ladder R1-4, pin-first; batch H) | 9 | 45.0 | CLOCK-PIN | MOUNT | G | C1 `readingFlow` landings pinned over long books (reveals of far stories) |
| 13 | VX-509 — THE STANDING FIRST-RUN DRILL: every first-run arm to its firs | 11 | 40.9 | SERV | CLOCK-SIT | T+L | real services booted per arm; two ≈ 3.07-s silences per arm in the log — READING: C28's 3-s settle debounce, which `AppServices` builds at its default (`Shared/AppServices.swift:220`), sat through |
| 14 | VX-544 — her offline typed unlock syncs once the vault answers (bootst | 5 | 38.6 | SERV | CLOCK-SIT | T | real services; a fixed 3.5-s sleep to let a settle window (C28) pass, then event waits up to 10 s |
| 15 | 18l U0 — the Outline's live note keeps its height across a width chang | 1 | 38.4 | TURN | SWEEP | T | 15 widths × 25 fixed turns × 2 voices (≈ 465 turns a voice) |
| 16 | VX-756 — open takes, another block in Write, back to Takes: one settle | 2 | 38.2 | CLOCK-PIN | FIX | T | C1 landings pinned; fixed `wait(seconds: 1) { false }` and 0.2 s; 4 fan styles × walk returns |
| 17 | The launch's furniture — the field guide at a fresh store's birth (17y | 18 | 37.2 | SEED |  | T+L | the launch's seeds per test (15 logged seeds in 10 tests) |
| 18 | The board soak (13b 1a, P-7) | 5 | 35.3 | WORK | TURN | T | a randomized soak — its steps are its point (unit 2's settle shape) |
| 19 | VX-229 (GUARD, a known issue in the runner) — a dismissed comments hos | 3 | 33.4 | NEVER |  | T | `turns(until: alive.isEmpty, max: 150)` after each dismissal: the runner keeps the panel (the known issue), so every wait runs its full 150 drained turns |
| 20 | The flow's estimate measured against Sherlock (batch H) | 1 | 29.4 | SEED | WORK | T+L | Sherlock seeded, then each story's estimate read against its mount (a fixed 3-s settle, 0.1-s steps) |
| 21 | VX-347 — ⌘S always commits; only ⎋ doesn't (the product's presenter) | 13 | 28.7 | TURN | MOUNT | G | drained fixed turns (`turns(40)`, `turns(60)`) and event waits; the product's presenter mounted per test |
| 22 | VX-823 — the Library comes back where she left it (mounted) | 5 | 28.1 | FIX |  | T | fixed `settle(timeout: 0.4 / 0.7 / 1 / 1.5)` between steps |
| 23 | The outline's room (18d batch 3, U-13) | 9 | 24.8 | TURN |  | G | fixed loops of turns and 30-ms sleeps around drags |
| 24 | The membership choice (13i-c U4) | 20 | 24.6 | TURN |  | G | `settle(until: { false })` — 60 rounds of 10 yields — after every act; event waits |
| 25 | Take card heights on long blocks (QoL batch 2 — L3 · L4) | 17 | 24.2 | TURN |  | G | `{ false }` settles of 4–12 turns |
| 26 | VX-895 — the search sheet's group header follows the picked facet | 3 | 24.0 | FIX | SWEEP | T | fixed 1.0- and 0.8-s settles per facet pick × 2 voices |
| 27 | The Prince seeds fresh stores only — R-633-16 (VX-633 U2b) | 11 | 23.4 | SEED |  | T+L | launch seeds per test |
| 28 | VX-1036 ladder R2-2 — a tags switch move keeps her place in the Outlin | 7 | 23.3 | MOUNT |  | G | event waits; fixed 0.1-s turns |
| 29 | The masthead title LEADS in every mode (17o batch d, row 11 — her U-8) | 14 | 22.6 | TURN | SWEEP | T | `settle(until: { false }, maxTurns: 6/8)` × voices × modes × widths |
| 30 | VX-1106 — the book's mode row sits at one height in every mode | 1 | 22.2 | TURN | SWEEP | G | a 12-turn settle per mode × voices |
| 31 | 18l-c U8 — the Takes entry landing's comfort band and arrival flash | 11 | 21.1 | CLOCK-PIN | TURN | T | C1/C2 pinned (the arrival and its 1.2-s state); fixed-turn settles |
| 32 | Every door into Write lands where the caret was (17o batch b — rows 7  | 11 | 20.9 | FIX |  | G | fixed settles (Write's settle hop) |
| 33 | Tutorial contract — books & the bookcase, the eleven lessons (§25) | 13 | 20.7 | SEED | MOUNT | L | lesson one seeds four books (9 s); the rest ≈ 1 s mounts |
| 34 | Write keeps the page's top air and its lines still (18l U0b — KnownIss | 7 | 20.6 | SWEEP | TURN | G | parameterized cases × pumps |
| 35 | The Takes article's landing is watched by the one authority (18l-b U2) | 12 | 20.3 | CLOCK-PIN | TURN | G | C1 `takesArticle` pinned; fixed-turn settles |
| 36 | A re-font at a paragraph-gap top keeps HER line at the top (18k C6b —  | 4 | 20.0 | SWEEP | TURN | G | parameterized cases × pumps |
| 37 | VX-887 — the mode row, mounted with its real faces | 5 | 19.7 | TURN | SWEEP | G | resize sweeps both ways × voices, 4–12-turn settles |
| 38 | 18o U2 — row 66 (R-18k-5): the launch honours a seeded book's tombston | 7 | 19.6 | SEED |  | L | seeds per test |
| 39 | 17y B1 (k) — the Library scrolls through every note; the books leave r | 5 | 19.5 | MOUNT | CLOCK-SIT | G | a long listing scrolled; C8's 200-ms paging between pages |
| 40 | Calm buttons are honest when disabled (VX-194) | 3 | 19.0 | WORK | SWEEP | T | bitmaps rendered (`cacheDisplay`, 8 run-loop slices each) and compared pixel by pixel in Debug-built Swift loops, every voice × role |
| 41 | The book Index's column knows its own heights (13u4 UNIT F3) | 5 | 18.5 | CLOCK-PIN | TURN | G | C1 `bookIndex` pinned; fixed-turn settles |
| 42 | Note Read's derived heights match what its rows draw (18l U1) | 2 | 17.5 | SEED |  | L | Sherlock seeded (3 seeds in 2 tests) |
| 43 | VX-510 unit A — the first round after the act (planted road, real serv | 5 | 17.1 | SERV | CLOCK-SIT | G | the same real-services rig (C28) |
| 44 | U1b — the scrolling sections' windows, as drawn | 9 | 16.7 | FIX | CLOCK-SIT | G | `settle(minimum: 0.5)`; C9's sidebar settle |
| 45 | 18l-c U5 — the index tiers speak ONE metrics vocabulary | 2 | 16.3 | SWEEP | MOUNT | G | 2 voices × 5 shapes, a theme adoption wait each |
| 46 | VX-281 ladder R1 — the shared icon clicked on every host (R1-5), its o | 8 | 16.2 | MOUNT |  | G | event waits on each host |
| 47 | L6 — in-post find & replace (QoL batch 3) | 17 | 15.9 | TURN |  | G | `pump()` — 6 turns — after every step |
| 48 | VX-1069 — words that fold to nothing drop out of the band's quote besi | 4 | 15.3 | FIX | SWEEP | G | fixed settles × voices |
| 49 | 18l-c U7 — search in Takes, on a mounted board | 8 | 15.2 | MOUNT | CLOCK-PIN | T | event waits (VX-1260); the board mounted per test |
| 50 | VX-292 U4 — the first-open tour offer, a card in the band | 8 | 14.8 | TURN | SWEEP | G | fixed-turn settles × 4 cases |

Fifty slowest suites by primary class: FIX 9 suites 495.0 s · TURN 12 suites 346.1 s · SEED 8 suites 290.6 s · CLOCK-PIN 7 suites 257.2 s · MOUNT 5 suites 121.3 s · SERV 3 suites 96.6 s · SWEEP 3 suites 56.8 s · WORK 2 suites 54.4 s · NEVER 1 suites 33.4 s

### The hundred slowest tests

| # | Seconds | Test | Suite | Class | Also |
|---|---|---|---|---|---|
| 1 | 131.2 | `withThePanelClosedEachWidthHasOneLineCount(voice:)` | VX-175 — the Library's controls row fits the default wi | FIX | SWEEP |
| 2 | 93.5 | `atNarrowRoomsTheFieldIsNeverAPillAndTheRowFits(voice:)` | VX-350 — the Library's controls and panel at narrow wid | FIX | SWEEP |
| 3 | 38.4 | `theLiveNoteIsAsTallAsItsTextAfterTheWindowNarrowsAndWidens(_:)` | 18l U0 — the Outline's live note keeps its height acros | TURN | SWEEP |
| 4 | 29.4 | `theEstimateIsWithinTheStatedBoundOfEverySherlockStory()` | The flow's estimate measured against Sherlock (batch H) | SEED | WORK |
| 5 | 22.2 | `theModeRowSitsAtOneHeightInEveryMode(voice:)` | VX-1106 — the book's mode row sits at one height in eve | TURN | SWEEP |
| 6 | 19.8 | `withThePanelOpenTheDefaultWindowHasOneLineCount(voice:)` | VX-175 — the Library's controls row fits the default wi | FIX | SWEEP |
| 7 | 19.2 | `theWalksNoteLandsOnceAndStays(_:)` | VX-756 — open takes, another block in Write, back to Ta | CLOCK-PIN | FIX |
| 8 | 18.9 | `openTakesEnteredOnAnotherBlockLandOnceAndStay(style:)` | VX-756 — open takes, another block in Write, back to Ta | CLOCK-PIN | FIX |
| 9 | 15.3 | `theBandDrawsTheTagAlonesCountsLine(voice:)` | VX-1069 — words that fold to nothing drop out of the ba | FIX | SWEEP |
| 10 | 14.5 | `theCardSitsInTheBandAboveTheWordsCardAndItsLeavingMovesNothing(withW…` | VX-292 U4 — the first-open tour offer, a card in the ba | TURN | SWEEP |
| 11 | 14.3 | `randomizedBoardSoakHoldsEveryInvariant(seed:)` | The board soak (13b 1a, P-7) | WORK | TURN |
| 12 | 13.9 | `noViewPaintsALiteralColour()` | No literal colour outside the token layer (18j) | SCAN |  |
| 13 | 13.4 | `thePanelTakesItsWidthFirstAndStaysWholeOnTheWindow(voice:)` | VX-1105 — the List panel's width: the Library's rule, w | SWEEP | MOUNT |
| 14 | 12.8 | `typingWithThePanelOpenNeverChangesTheLineCount(voice:)` | VX-175 — the Library's controls row fits the default wi | FIX | SWEEP |
| 15 | 12.6 | `atNarrowWindowsThePanelStaysWhole(voice:)` | VX-350 — the Library's controls and panel at narrow wid | FIX | SWEEP |
| 16 | 12.1 | `aDismissedPopoverLetsGoOfItsPanelsModelAndItsObservation()` | VX-229 (GUARD, a known issue in the runner) — a dismiss | NEVER |  |
| 17 | 12.1 | `herStep9TheNetworkComingBackHealsItByItself()` | VX-544 — her offline typed unlock syncs once the vault  | SERV | CLOCK-SIT |
| 18 | 12.1 | `theDrawnGroupsHeaderFollowsEveryFacetPick(voice:)` | VX-895 — the search sheet's group header follows the pi | FIX | SWEEP |
| 19 | 11.7 | `theDrawnCountsLineIsThePickedFacetsOwnNumbers(voice:)` | VX-895 — the search sheet's group header follows the pi | FIX | SWEEP |
| 20 | 11.7 | `theEditFacesDerivedHeightsAreNearWhatItsRowsDraw(_:)` | Note Read's derived heights match what its rows draw (1 | SEED |  |
| 21 | 11.4 | `atRestTheFirstHeaderDrawsOneLine(voice:dark:)` | VX-349 — the List's first header draws one line at rest | FIX | SWEEP |
| 22 | 11.2 | `aResizeSweepHasOneAnswerPerWidthBothWays(voice:)` | VX-887 — the mode row, mounted with its real faces | TURN | SWEEP |
| 23 | 11.1 | `theTakePanelsNestedCommentsSheetLetsGoOfItsPanel()` | VX-229 (GUARD, a known issue in the runner) — a dismiss | NEVER |  |
| 24 | 10.8 | `theSheetSaysWhyForAFieldOfOnlyPunctuationAndNothingMatchesOtherwise(…` | R-980-5 — a field of only punctuation says why its answ | FIX | SWEEP |
| 25 | 10.8 | `aDisabledCalmButtonIsVisiblyDistinctAndQuieterInEveryVoiceAndRole()` | Calm buttons are honest when disabled (VX-194) | WORK | SWEEP |
| 26 | 10.6 | `theFieldCollapsesOnFocusLossOnceTheNoteCarriesATag()` | The masthead's one tag door (correction round, row 15) | TURN |  |
| 27 | 10.5 | `theSearchDoorOpensTheFieldBelowAndTypingNeverMovesTheLines(voice:)` | VX-350 — the 🔍 door opens the field below the controls | FIX | SWEEP |
| 28 | 10.4 | `theSlotHeightHandleFollowsThePointerOneToOneInsteadOfHalfOfIt()` | 13e rider — the takes slot-height drag (the E12 class) | TURN |  |
| 29 | 10.4 | `theListsSwitchMovesNoPageFromWhereItCanBeClicked(voice:)` | VX-1111 — the List's tags switch, where a door can reac | SWEEP | MOUNT |
| 30 | 10.2 | `aDismissedSheetLetsGoOfItsPanel()` | VX-229 (GUARD, a known issue in the runner) — a dismiss | NEVER |  |
| 31 | 10.0 | `anExistingStoreNeverGainsThePrinceAtLaunch(_:)` | The Prince seeds fresh stores only — R-633-16 (VX-633 U | SEED |  |
| 32 | 9.5 | `openingACollapsedStoryLandsAtItsTopWithThreeStoriesExpanded()` | Outline's landing (Act 10 correction round, batch B) | CLOCK-PIN | TURN |
| 33 | 9.5 | `herScrollToTheVeryEndClampsToTheLastNoteAndNinePointsUpTheTopEdgeAns…` | Outline's landing (Act 10 correction round, batch B) | CLOCK-PIN | TURN |
| 34 | 9.1 | `aRevealOfAFarChaptersFirstStoryLandsAtThatChaptersHeading()` | Read ▸ Scroll's chapter landing (ladder R1-4, pin-first | CLOCK-PIN | MOUNT |
| 35 | 9.1 | `randomizedCompareBoardSoakHoldsEveryInvariant(seed:)` | The board soak (13b 1a, P-7) | WORK | TURN |
| 36 | 9.0 | `aGapTopRefontKeepsHerLineAtTheTop(_:)` | A re-font at a paragraph-gap top keeps HER line at the  | SWEEP | TURN |
| 37 | 9.0 | `lessonOneTheThreeKinds()` | Tutorial contract — books & the bookcase, the eleven le | SEED | MOUNT |
| 38 | 8.9 | `onTheRealStoryTheReadFaceLandsAColdFarBlockAtItsAnchorAndItStays()` | Note Read's far landing arrives at its anchor and holds | CLOCK-PIN | SEED |
| 39 | 8.8 | `onTheRealStoryTheEditFaceLandsAColdFarBlockCentredAndItStays()` | Note Read's far landing arrives at its anchor and holds | CLOCK-PIN | SEED |
| 40 | 8.7 | `ritualOneTheClassicsWalk()` | Tutorial rituals — books & the bookcase, R1…R5 (§25) | SEED |  |
| 41 | 8.6 | `aModeRoundTripAfterAReopenStillRevealsTheCaret()` | Opening a note: the start on the run's first open, wher | FIX | CLOCK-PIN |
| 42 | 8.6 | `theLibraryComesBackWhereSheLeftItThroughTheShell(openedFromARow:)` | VX-823 — the Library comes back where she left it, thro | FIX |  |
| 43 | 8.6 | `theBarKeepsItsScrubberAndSpeaksApproximately()` | Read pagination — the surface (13c 2C) | MOUNT | CLOCK-PIN |
| 44 | 8.6 | `anEntryLandingStillReachesAFarBlockWithFansOpenAboveIt(style:)` | VX-428 — a seeded board still lands where it should (mo | CLOCK-PIN | MOUNT |
| 45 | 8.5 | `restoreTutorialPutsTheGuideOnWelcome()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 46 | 8.3 | `theReadEditLivePaneIsItsReadTierLineForLine(_:_:)` | 18l-c U5 — the index tiers speak ONE metrics vocabulary | SWEEP | MOUNT |
| 47 | 8.3 | `noShippedWordSpeaksTheRetiredVocabulary()` | No dead vocabulary in the shipped words (13i-d U6) | SCAN |  |
| 48 | 8.1 | `theMastheadsRowIsTheWidthsOwnAnswerThroughEveryState(voice:)` | VX-887 — the book's masthead, mounted | TURN | SWEEP |
| 49 | 8.1 | `aModeSwitchIntoWriteFlashesTheCaretsLineAndAReopenDoesNot()` | 18l-c U8 — the mode switch's comfort band and flash on  | FIX | CLOCK-PIN |
| 50 | 8.1 | `theOrderPopoverNeverOutlivesItsBoard()` | librarywalkpolish VR-115/VR-118 — one masthead popover  | TURN |  |
| 51 | 8.0 | `theNavigatorIsTheWidthSheLeftItAtAcrossARemount()` | The outline's room (18d batch 3, U-13) | TURN |  |
| 52 | 8.0 | `theBookIndexsLivePaneIsItsReadTierLineForLine(_:_:)` | 18l-c U5 — the index tiers speak ONE metrics vocabulary | SWEEP | MOUNT |
| 53 | 7.9 | `aClickIntoTheLandedBlockDuringTheHoldDoesNotMoveThePage(_:)` | Note Read's far landing arrives at its anchor and holds | CLOCK-PIN | SEED |
| 54 | 7.8 | `aPageLandingReDrawsNoRowAlreadyBuilt(cards:)` | 17y B1 (k) — the Library scrolls through every note; th | MOUNT | CLOCK-SIT |
| 55 | 7.7 | `aFlowTornDownMidLandingLeaksNoDoneIntoTheNextFlow()` | Read ▸ Scroll's chapter landing (ladder R1-4, pin-first | CLOCK-PIN | MOUNT |
| 56 | 7.7 | `theIndexsChapterPanelIsTheWidthSheLeftItAtAndKeepsItsOwnMemory()` | The outline's room (18d batch 3, U-13) | TURN |  |
| 57 | 7.6 | `writeOpensAtTheStart(_:)` | Opening a note: the start on the run's first open, wher | FIX | CLOCK-PIN |
| 58 | 7.6 | `"A fresh store seeds the tutorial with the new chapter AND both book…` | The 5a drill — the tutorial's chapter + both seeded boo | SEED |  |
| 59 | 7.6 | `everyOrderFormDecidesAtItsOwnLineAndNoActiveTabMovesIt(voice:)` | VX-887 — the mode row, mounted with its real faces | TURN | SWEEP |
| 60 | 7.5 | `randomizedCanvasBoardSoakHoldsEveryInvariant(seed:)` | The board soak (13b 1a, P-7) | WORK | TURN |
| 61 | 7.4 | `aSearchNeverSqueezesTheSegmentedControlsOrFlipsTheRow(voice:)` | VX-175 — the Library's controls row fits the default wi | FIX | SWEEP |
| 62 | 7.4 | `theAnswerSheetComesBackWhereSheLeftIt()` | VX-823 — the Library comes back where she left it (moun | FIX |  |
| 63 | 7.3 | `anUndoneAIsTakesCloseTheFansTheyCollapsed(style:)` | VX-733 — an undo that collapses an open fan takes its w | SWEEP | TURN |
| 64 | 7.2 | `theColumnDoesNotMoveUnderALandingWhileTheBookIsStillLoading()` | The book Index's column knows its own heights (13u4 UNI | CLOCK-PIN | TURN |
| 65 | 7.2 | `aClaimedElsewhereStoryComesBackIntoAnOwnedBookAsACopy()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 66 | 7.1 | `theTitleLeadsWithRowTwoAndReachesPastTheOldCenteredMeasure()` | The masthead title LEADS in every mode (17o batch d, ro | TURN | SWEEP |
| 67 | 7.1 | `aMissingPrinceIsRestoredBeforeTheTourStartsOnTheBookcase()` | 13s-b U2 — the tour starts in the real shell | TURN | SEED |
| 68 | 7.1 | `theClassicsSeedReadsPristineAndAForeignTagStillEdits()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 69 | 7.0 | `aRevealOfTheTwelfthStoryWithElevenUnloadedAboveLandsAndHolds()` | Read ▸ Scroll's chapter landing (ladder R1-4, pin-first | CLOCK-PIN | MOUNT |
| 70 | 6.9 | `theTitleLinesAreRealizedOnlyWithTheirNearStories()` | VX-881 — the title lines in Read ▸ Scroll (hosted) | CLOCK-PIN | MOUNT |
| 71 | 6.8 | `aSecondArrangementWritesNothing()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 72 | 6.8 | `theFlowRealizesOnlyTheNearStoriesAtTheMount()` | Read ▸ Scroll's chapter landing (ladder R1-4, pin-first | CLOCK-PIN | MOUNT |
| 73 | 6.8 | `theClassicsDoorSpeaksAReceiptWhenItsArrangementWrote()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 74 | 6.7 | `stepsOneAndTwoNeverPutTheCaretBackInTheQuickEntry()` | VX-112 — the tour's steps 1–2 never put the caret back  | TURN |  |
| 75 | 6.7 | `aReopenLetsGoOfTheOutgoingSessionsPendingLoad()` | VX-544 — her offline typed unlock syncs once the vault  | SERV | CLOCK-SIT |
| 76 | 6.7 | `aStoryOwnedElsewhereComesBackIntoAPlainBookAsACopy()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 77 | 6.7 | `aCaretLineMidBandComesBackExactly()` | 18l-c U8 — the mode switch's comfort band and flash on  | FIX | CLOCK-PIN |
| 78 | 6.7 | `aSharedSherlockStoryLeavesSherlockPlainAndForksNothing()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 79 | 6.6 | `herOfflineTypedUnlockSyncsAtTheNextRoundOnceTheVaultAnswers()` | VX-544 — her offline typed unlock syncs once the vault  | SERV | CLOCK-SIT |
| 80 | 6.6 | `theCaptureAtAGapTopNamesHerLine(_:)` | A re-font at a paragraph-gap top keeps HER line at the  | SWEEP | TURN |
| 81 | 6.6 | `theRestoreDoorArrangesAnExistingStoreAdoptingHerWelcome()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 82 | 6.6 | `theArrangementTagsTheClassicsAndMintsNoGathering()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 83 | 6.6 | `aSignOutLetsGoOfTheOfflineUnlocksPendingLoad()` | VX-544 — her offline typed unlock syncs once the vault  | SERV | CLOCK-SIT |
| 84 | 6.6 | `aTailReturnOnAFloatingViewportLeavesTheLinesAboveItStill(_:)` | Write keeps the lines above a tail ⏎ still on a floatin | SWEEP | TURN |
| 85 | 6.6 | `theLockLetsGoOfTheOfflineUnlocksPendingLoad()` | VX-544 — her offline typed unlock syncs once the vault  | SERV | CLOCK-SIT |
| 86 | 6.6 | `arm3_theCastleSetUpUnderAlwaysAskRunsItsFirstRound()` | VX-509 — THE STANDING FIRST-RUN DRILL: every first-run  | SERV | CLOCK-SIT |
| 87 | 6.6 | `arm5_theCastleJoinRunsItsFirstRound()` | VX-509 — THE STANDING FIRST-RUN DRILL: every first-run  | SERV | CLOCK-SIT |
| 88 | 6.6 | `arm4_theCastleSetUpUnderTouchIDRunsItsFirstRound()` | VX-509 — THE STANDING FIRST-RUN DRILL: every first-run  | SERV | CLOCK-SIT |
| 89 | 6.6 | `anExistingStoresLaunchIsNeverRetrofitted()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 90 | 6.6 | `theClassicsDoorMintsTheGatheringOnWelcomeAndAdoptsOnASecondPress()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 91 | 6.6 | `theTakePanelsNestedSheetKeepsTheDraftForTheReopen()` | VX-257 — a host's closing keeps the half-typed comment; | NEVER |  |
| 92 | 6.5 | `restoringSherlockSaysStoriesCameBack()` | The Welcome arrangement — the shelf, the classics, the  | SEED |  |
| 93 | 6.5 | `theRowsWearTheTablesGeometry(voice:)` | librarywalkpolish VR-113 — the List's face on the lazy  | SWEEP | MOUNT |
| 94 | 6.5 | `theExplicitRestoreStillMintsAndAWholeCopyReadsPresent(_:)` | 18o U2 — row 66 (R-18k-5): the launch honours a seeded  | SEED |  |
| 95 | 6.4 | `aCaretLineInTheBottomRoomRisesTheMinimumIntoTheBand()` | 18l-c U8 — the mode switch's comfort band and flash on  | FIX | CLOCK-PIN |
| 96 | 6.4 | `deepInABookATitlesToggleLeavesTheLineSheWasReadingWhereItWas()` | VX-1098 — Read's note-titles switch keeps the reading p | CLOCK-PIN | MOUNT |
| 97 | 6.4 | `rapidClickingAcrossExpandedStoriesSettlesWithProseOnScreen()` | Outline's landing (Act 10 correction round, batch B) | CLOCK-PIN | TURN |
| 98 | 6.3 | `aCaretOffThePageLandsAtTheTopAirNeverFlush()` | 18l-c U8 — the mode switch's comfort band and flash on  | FIX | CLOCK-PIN |
| 99 | 6.3 | `aSeededRemountCostsOnlyWhatIsOnScreen(style:)` | VX-428 — what a seeded remount costs (measured; P3-boun | WORK |  |
| 100 | 6.3 | `theListComesBackWhereSheLeftItDeepInTheLibrary()` | VX-823 — the Library comes back where she left it (moun | FIX |  |

Hundred slowest tests by primary class: FIX 21 tests 415.1 s · TURN 14 tests 167.6 s · SEED 19 tests 165.5 s · CLOCK-PIN 16 tests 149.0 s · SWEEP 9 tests 76.1 s · SERV 8 tests 58.3 s · WORK 5 tests 47.9 s · NEVER 4 tests 39.9 s · SCAN 2 tests 22.2 s · MOUNT 2 tests 16.4 s

## PIECE 3 — does a test cost more late in a run than alone?

### What the kept logs already show (MEASURED; same products, same machine, the same night)

VX-1233's window kept solo legs run on the very products of its whole-run leg 701-E (`DerivedData/vx1233-701main`, main's code `81406a289`, quiet, load ≈ 1–2). Per test, matched by suite and name:

| Solo leg (fresh host) | Tests in common | Alone | Same tests inside 701-E | Ratio (sum) | Per-test ratio, tests ≥ 0.5 s alone |
|---|---|---|---|---|---|
| 701-D — the 35 suites before the Esc pin, in run order (701-E orders 5,451–5,694) | 244 | 220.6 s | 279.6 s | **1.27×** | median 1.31× (quartiles 1.17 · 1.31 · 1.40; 81 tests) |
| front-Fctl — ten at-risk suites (701-E orders 257–6,570) | 56 | 55.5 s | 90.7 s | **1.63×** | median 1.60× (quartiles 1.19 · 1.60 · 2.26; 35 tests) |
| 701-A — `TakesFindBoardTests` alone | 7 | 7.9 s | 14.7 s | **1.85×** | median 1.96× |
| VX-1260's `lane-solo` (`LanePlusLandingTests`, a clock-bound suite) against whole-1 (order ≈ 2,465) | 2 | 3.63 s | 3.81 s | 1.05× | — |

- **A gradient, one suite:** `TakesFindBoardTests` took 7.92 s alone (701-A), 9.95 s after 35 suites in the same host (701-D), and 14.67 s inside the whole run (701-E).
- **Per suite, within 701-D → 701-E:** the turn-paced Takes suites stretch most (`TakesCardHeightTests` 16.25 → 23.81 s, 1.47×; the search board 1.47×; VX-428's seeded board 1.44×), the landing-paced ones least (VX-756 35.51 → 38.08 s, 1.07×; the entry band 1.13×). In front-Fctl, `VX347CommitLeavesMountTests` (drained fixed turns) 13.46 → 31.72 s (2.36×) and the two-window mounts 1.79 → 5.77 s (3.22×).
- **Reading (not yet shown):** what stretches is per-turn work, not wall-clock waits — a fixed sleep or a product clock takes its seconds whatever the host holds; a draw, a layout, a run-loop slice take longer late in a run. What makes them longer is the window's question.

### How the tests make and drop their windows (TRACED by count; the holder a READING until leg H)

Across `VariorumTests` (868 files): `NSWindow(` 433 sites in 271 files; `isReleasedWhenClosed = false` 417 sites in 275 files (never `true`); `.close()` 751 sites in 294 files; `orderOut(nil)` 601 in 260; **`contentView = nil` 73 sites in only 50 files**; `autoreleasepool` 12 sites in 2 files (VX-229's and VX-347's drained turns). So the common teardown orders the window out and closes it with its hosting view, SwiftUI graph, session and models still attached. A closed window with `isReleasedWhenClosed = false` lives while anything holds it. TEXTKIT2_NOTES §3 records one holder, measured at 18k C8: "a dropped mounted editor can outlive its test, held by the runner's long-lived main-thread autorelease pool under async test bodies"; VX-229's file header says the runner keeps dismissed panels "even with every turn drained in its own `autoreleasepool`". And the BEFORE run's session log shows the whole run is ONE wait on the main thread ("Wait <XCTWaiterWait …> completed after 3265.701s"). VX-1233 photographed 21 windows at a solo leg's start, 146 after 701-D's 35 suites and 1,150 at order ≈ 5,690 of a whole run, 8 of them visible.

## WINDOW PLAN (every leg RUNS prebuilt products — `test-without-building`; no build, no source or scheme edit inside the window)

1. **The products.** Built at `4edc1938d` — its code is byte-identical to the BEFORE run's (`git diff bfc79e377 4edc1938d -- . ':!notes'` and against `origin/main` both empty) — plus the ignored probe `App/Variorum/VariorumTests/scratchpad/ZZVX1261U1ProbeTests.swift` (its text `notes/plans/vx-1261/probes/ZZVX1261U1ProbeTests.swift.txt`, sha256 `fb3aced882be45f9cda7fd353cc0cddaa1290f4538514377e519b4addf9e655e`, identical). `App/Variorum/DerivedData/vx1261-u1`: `build-for-testing`, scheme `Variorum`, `platform=macOS`, `Debug` — `** TEST BUILD SUCCEEDED **`. Run description `DerivedData/vx1261-u1/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`. Every probe type is gated by `VX1261_PROBE=1`, so it skips unless a leg passes `TEST_RUNNER_VX1261_PROBE=1`.
2. **Preconditions at the GO:** zero Variorum instances by path (`pgrep -lx Variorum`, `pgrep -lf "MacOS/Variorum$"`, the installed app's folder bracketed); `git status --porcelain` empty; the code unchanged since the build (`git diff --stat 4edc1938d HEAD -- ':!notes'` empty); `uptime` and every other `xcodebuild`/`swift-build`/`swift-frontend`; the `Variorum-*.ips` count; Problem Reporter not up.
3. **The command, each leg:** the runner `notes/plans/vx-1261/probes/u1-leg.zsh.txt` (a copy in the session's scratch runs), started in its own session with perl `POSIX::setsid` and polled for `LEG.done` in calls under two minutes: `env <knobs> xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' -resultBundlePath "$W/LEG.xcresult" <extra> "${only[@]}" > "$W/LEG.log"`, then `Tools/assert-tests-ran "$W/LEG.xcresult" "$W/LEG.log" --expect-at-least <n>`; it writes `LEG.meta` (start and end `uptime`, the other builds, the `.ips` count at both ends, Problem Reporter, the run's line, xcodebuild's "Testing started completed" seconds, restarts). `W=DerivedData/vx1261-u1/window`. `only` is a zsh array of `-only-testing:VariorumTests/<TYPE>`. A run at 0 % CPU for three minutes is `sample`d into `$W` and only my own PID stopped.
4. **The samples:** during leg K, at each "U1PROBE SAMPLE-NOW pid=… N=…" line, `sample <pid> 8 -file $W/K-sample-N<n>.txt` (read-only; the probe turns for 12 s after the line).
5. **The legs, in this order, each predicted before it runs:**

| Leg | TYPE array (count) · knobs | `--expect-at-least` | Predicted | Minutes |
|---|---|---|---|---|
| P1 | `(ZZVX1261U1CensusProbe)` (1) · `TEST_RUNNER_VX1261_PROBE=1` | 1 | "1 test in 1 suite passed". The census: a handful of windows (READING: ≤ 21, VX-1233's count at a solo leg's start); `turnMed` ≈ 42–50 ms (a turn's 40 ms of pump and sleep plus the draw); `mountMed` (a fresh catalog, five turns, torn down) a few hundred ms. This is the fresh baseline for P2, K, B, E | 0.7 |
| H | `(ZZVX1261U1HolderProbe)` (1 type, 2 tests) · `TEST_RUNNER_VX1261_PROBE=1` | 2 | "2 tests in 1 suite passed". READING to be shown: `unpooled=true pooled=false testShaped=true` after ten turns and still `unpooled=true testShaped=true` in the next test — the main thread's autorelease pool, not drained inside a test body or between tests, is what holds a dropped window; `pooled=false` names it. Any other reading is recorded as it falls | 0.5 |
| B | `(ZZVX1261U1PileBareProbe)` (1) · `TEST_RUNNER_VX1261_PROBE=1 TEST_RUNNER_VX1261_STEPS=0,300,1150 TEST_RUNNER_VX1261_SAMPLE_SECONDS=6` | 1 | Passes. Bare hidden windows (a `Text` in a hosting view, ordered out): `turnMed` FLAT within ≈ 10 % from N=0 to N=1150 (READING) — AppKit's per-window cost for a window that is out and idle is small | 1.5 |
| K | `(ZZVX1261U1PileKeptProbe)` (1) · `TEST_RUNNER_VX1261_PROBE=1 TEST_RUNNER_VX1261_STEPS=0,100,300,600,1150 TEST_RUNNER_VX1261_SAMPLE_SECONDS=12` | 1 | Passes. The Library catalog left 1,150 times the common way (own session and in-memory store, content kept). NOT PREDICTED in size — this is the measurement: the leading reading is that `turnMed` and `mountMed` grow with N, toward the whole run's 1.3–1.9×; flat would say piled windows of this kind are not what slows turns. `buildMs` per step shows whether a mount itself slows as N grows. RELEASED (the probe's own references dropped): READING — `alive` stays ≈ N (the pool holds them too), so in-process release is not reachable this way. Two samples (N=0, N=1150) | 6–9 |
| E | `(ZZVX1261U1PileEmptiedProbe)` (1) · `TEST_RUNNER_VX1261_PROBE=1 TEST_RUNNER_VX1261_STEPS=0,300,600 TEST_RUNNER_VX1261_SAMPLE_SECONDS=6` | 1 | Passes. The same catalog with its content emptied before close (the 50-file teardown): set beside K at N=300 and N=600 — if K grows and E does not, what costs is the content a left window keeps | 3 |
| P2 | the 35 types of VX-1233's 701-D (`TakeCardDoorTests TakeChoiceBadgeTests TakeDoorFlushFirstTests TakeLabelLineTests TakePaneDurabilityTests TakePaneMeasureTests TakeToBlockDoorTests CopyAllTakesDoorTests TakesArticleRenderTests TakesArticleScrollTests TakesArticleWatchTests TakesBarTakeCountTests TakesPanelBlockLabelTests TakeMovedReceiptWordingTests TakesProseFaceTests TakesBoardSoakTests TakesBoardTests QuitFinalizeSurfacesTests TakesBufferConvergenceTests TakesPresentationTests LensesReorderTests TakesCalloutOneLawTests TakesCardHeightTests TakesChooseRingTests TakesDivideTests TakesEmptyBlockFaceTests TakesEmptyStateTests TakesEntryBandTests TakesExpansionMemoryTests TakesExpansionRemountTests TakesSeededEntryLandingTests TakesLateRemeasureReaimTests TakesSlotSplitExpandAllTests TakesExpansionCostTests TakesFindBoardTests`) + `ZZVX1261U1CensusProbe` (36) · `TEST_RUNNER_VX1261_PROBE=1` | 244 | The 35 suites green (243 tests in the BEFORE run, 270.9 s there; 701-D's 220.6 s alone on older code) + the census. The census photographs what REAL tests leave: ≈ 146 windows (VX-1233's photo) by content kind, and `turnMed`/`mountMed` set beside P1's. Any red among the 35 is named and read against the BEFORE run (VX-953's margin-grid arm is the one known sighting in this block) | 4.5 |
| A1, A2, A3 | twelve launches each, one TYPE per launch (12 types, 143 tests in the BEFORE run): `BookMastheadModeRowMountedTests` (5) · `BookIndexColumnHeightsTests` (5) · `CalmButtonDisabledFaceTests` (3) · `LibraryReturnPlaceMountTests` (5) · `MembershipChoiceTests` (20) · `MastheadLayoutTests` (14) · `OutlineRoomTests` (9) · `PrinceFreshStoreTests` (11) · `TakesCardHeightTests` (17) · `VX895SearchFacetHeaderTests` (3) · `VX347CommitLeavesMountTests` (13) · `WriteTakesPanelRoutedCommandTests` (38) · no knobs · rounds interleaved (all twelve, then again, then again) | each suite's count | Every launch green with its count. Set beside the BEFORE run's seconds for the same suite (19.7 · 18.5 · 19.0 · 28.1 · 24.6 · 22.6 · 24.8 · 23.4 · 24.2 · 24.0 · 28.7 · 47.0 s; orders 496–6,871). Predicted (READING): the turn-paced suites (mode row, membership, masthead, outline room, card heights, VX-347, the take panel) ≥ 1.2× faster alone, the more so the later their place in the run; the fixed-wait and clock-paced ones (VX-823's mounted return, the Index's heights, VX-895) ≈ 1.0–1.15×; the CPU-bound ones (the pixel comparison, the Prince's seeds) an open question — the thing that says whether plain CPU work slows late too | 17 |
| L | `(CalmButtonDisabledFaceTests)` (3) · extra `-IDETestingCollectLogArchives NO` (an argument-domain default for this one xcodebuild process; writes nothing) | 3 | Green. Predicted: the bundle's exported diagnostics hold NO `test-session-systemlogs-*.logarchive`, and xcodebuild's "Testing started completed" minus the run's own seconds is shorter than in A1–A3's three launches of the same suite (which collect it). If the archive is still there, leg L2 runs the same with `-IDETestingDisableLogArchiveCollection-LocalComputer YES` instead (≈ 0.7 min more). The hour-scale saving stays an estimate (≈ 144 s) either way | 0.7 (+0.7) |

6. **Minutes, honestly:** ≈ 0.7 + 0.5 + 1.5 + 9 + 3 + 4.5 + 17 + 1.4 ≈ **38 minutes**, checks between legs ≈ 5 → **asking 45**. **QUIET: yes** — every leg is a timing. If the window must be cut short, the order above keeps the core (P1, H, B, K first).
7. **At the end:** zero instances by path; `git status --porcelain` empty; the new `.ips` count; Problem Reporter not up; `Tools/stage release --who vx-1261`; the result lines in the ENVIRONMENT TRAPS' form, every failing test named.
8. **After the window (no stage):** the probe `cmp`-checked against its kept text and deleted (with the ignored scratchpad folder); one last `build-for-testing` into `DerivedData/vx1261-u1` with no probe, its SHA here; `strings`/`nm` show no probe symbol; `git status --porcelain` empty.

## FOR THE ORCHESTRATOR

*(None yet.)*
