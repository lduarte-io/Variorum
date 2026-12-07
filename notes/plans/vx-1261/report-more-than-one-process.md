# Can the Mac app's tests run in more than one process at once? — a report for the author (VX-1267)

This report answers one question: could the Mac app's tests run in two (or more) test processes at the same time, so a whole run takes less of the day? It recommends nothing. It says what was measured, what is only a reading, the options, and the questions only you can answer. Nothing in the project changed for it: no scheme, no setting, no test, no gate.

The working record behind it is `notes/plans/vx-1261/unit-5-processes.md`.

## The short answer

- **Yes, two can run at once, and it nearly halves the time.** Two test processes ran side by side from the same build. Each half ran at its usual pace and passed. The pair took 125 seconds against 256 seconds one after the other.
- **But not every test can share the Mac with another process today.** When the same tests ran in both processes at once, they broke each other in three of four tries. One try also left a test's setting behind in the Debug app's own settings.
- **Xcode's own "parallel testing" switch is not this.** It did not start a second process. It ran many tests at once inside the one process, and three tests that draw windows failed.

## What a whole run costs today

- The whole Mac run, after this run's earlier fix, took **2,933 seconds (about 49 minutes)** in its own result line, plus about half a minute for Xcode to finish. One more change in this run is predicted to take off about 3.5 more minutes.
- Every test runs one after another, in one copy of the Debug app. It has been that way since the test target was made in July; no decision to make it so is on record. Two later things now rest on it: your ruling to keep the width cap off the Mac scheme (R-984-6) took it as given, and the teardown this run added assumes one test at a time in a process — and now says so by name if that is ever broken.
- The tests fall into three groups:
  - **Tests that draw nothing and share nothing** — about a fifth of the time (570 seconds, 3,862 tests). They use stores in memory or in throwaway folders.
  - **Tests that draw windows, or touch something shared that could be separated** — about two thirds of the time (1,925 seconds, 2,934 tests).
  - **Tests about the pointer, the focused window or the app being in front** — the rest (437 seconds, 171 tests). Most of that is the Library row's width tests, which this run already shortened a lot.
- So the time is not hiding in tests that are easy to move. The hour is in tests that draw windows.

## What was measured (one short window on the Pro, quiet, 2026-12-07 just before 1 a.m.)

- **Two different halves at once.** Half one (59 tests) took 103 seconds alone and 106 seconds beside the other. Half two (51 tests) took 117 seconds alone and 120 seconds beside the other. Together they finished in **125 seconds instead of 256** — 51 percent less. Both passed. Xcode raised no objection to two runs at once from the same build.
- **The same nine test groups in both processes at once, twice.** One process or both failed in three of the four runs. Four failures, three different tests:
  - A protection test failed twice. Its settings live in one shared place with a fixed name, and each copy of the test empties that place when it starts. One process emptied it under the other.
  - A Takes test failed because the other process had changed the number of Takes columns in the shared settings while it was drawing.
  - A note-size test failed when a typography reading changed between two looks. The reading is that the other process changed a shared text setting in between; it was not traced to the line.
  - After the first of the two runs, the Debug app's own settings held a **Takes column count of 1 that was not there before** — a test's value, left behind because both processes saved and restored the same setting at once. The second run happened to remove it again. The settings ended the window exactly as they began, so nothing had to be put back.
- **The same nine groups in one process alone: all passed.** So the failures above come from sharing, not from the tests.
- **Xcode's "parallel testing" switch** (`-parallel-testing-enabled YES` with two workers) started only one process. Inside it, all six test groups started at the same moment. The four groups that draw nothing passed. The two that draw windows had three failures. Apple's own people say the same thing in other words: Swift Testing, which every test here uses, is not spread across processes by Xcode; it only runs tests at once inside one process.
- **Nothing reached the dev store.** Its folders were listed before and after every step and did not change. Today the test app opens no library at all when it runs tests, so the old worry that test runs move the dev store to a newer format no longer holds (VX-780 describes the older behaviour).
- **One thing about evidence.** When two runs start in the same second, only one of them gets the Mac's system log in its result. Both runs that lost it had failed, so they should have had it. The one log that was kept holds both processes' lines.
- **One unrelated failure, with one process.** A masthead layout test failed once in a one-process step of this window and passed in the six other runs that held it. It is the Terminal twin of an older closed ticket's failure (VX-499, reopened with this sighting). It is not caused by sharing.

## What two processes would share, and what goes wrong

| What | What goes wrong with two at once | What would separate it |
|---|---|---|
| **The Debug app's settings** (column counts, text spacing, panel widths, and others) | Tests save a setting, change it, and put it back. Two processes doing this at once read each other's values mid-test and can leave a test's value behind. **Seen.** | A change in the app so each test process keeps its own settings (every saved setting in the app would name its store), or keeping every test that changes a setting in one of the two processes |
| **The note memories** (which mode a note opened in, where the caret was, sizes) | All test processes use one shared place for these, and each process empties it when it starts. A process starting late empties the other's memories. Many tests also use the same made-up note numbers. **Not seen in this window, by reading only.** | A one-line change in the app so each test process names its own place. It cannot be done from the tests alone |
| **Two fixed test-only places the app uses** (one for protection reminders, one for the weekly export switch) | One process empties the other's. **Seen** (the protection test, twice). The reminders place also never empties: it holds 9,659 entries and grows every run | The same kind of one-line change in the app, or keeping those tests in one process |
| **The copy-and-paste and find text** (shared with every app on the Mac) | One process's copy lands in the other's paste. **Not tried** (those tests were left out on purpose) | A change in the app so tests can hand in their own pasteboard, or keeping those tests in one process |
| **The screen** | Both processes put windows on it. Neither is ever the front app in a normal run, so they do not fight for focus. Whether a covered test window draws more slowly is not known | Nothing for a normal run. **The run with the test app in front (the "activated" run) can only ever be one process** — only one app can be in front |
| **The order tests run in** | Some test results depend on what ran before them in the same process. One Takes test fails alone and passes in every whole run (VX-953). Splitting the run changes what comes before every test after the cut | Before a split is trusted, run each slice and compare every test's result with the whole run's; any test whose result changes is traced first |
| **The dev store, the keychain, the AI connection sockets, temporary files** | Nothing, by reading: the test app opens no library, and tests use throwaway names | — |

Two things two processes bring that one does not: each process starts clean (the earlier fix in this run made a long run's slow tail mostly go away, but a fresh process still starts emptier), and each uses its own memory (about 2.5 GB at the end of a whole run; the Pro has 18 GB).

## The options

Each option says what it would change, what it would save, what it risks, and what is not known.

1. **Stay as it is: one process, one test at a time.**
   - Changes nothing.
   - Saves nothing beyond this run's other work (about 49 minutes now, about 45 predicted).
   - Risks nothing new.

2. **Two processes at once, kept apart by a list (no change to the app).**
   - What changes: a new script in `Tools/` that starts two runs and reads both results; a list of which test groups go in which process; the gate reads two result lines instead of one. Every test that changes a shared setting, uses a fixed test place, the pasteboard, the pointer or focus goes into the same process.
   - What it would save: about half the run, by arithmetic from the measured pair — roughly 23 to 27 minutes for a whole run instead of 45 to 49. Not measured on a whole run.
   - What it risks: the note memories stay shared between the two processes (the app picks that place, not the tests). This was not seen to break anything in this window, but it was not tested head-on either. Order changes could turn a test red or green. A new test that changes a shared setting must be put on the list, or it may fail in a way that looks random. The activated run stays one process. Both runs must not start in the same second, or one loses its system log.
   - What is not known: how a whole run behaves split this way; how often the note-memory sharing would bite.

3. **Two processes at once, with small test-only changes in the app.**
   - What changes: everything in option 2, plus a few lines in the app that only run under tests, so each test process keeps its own settings, its own note memories and its own fixed test places. The settings part touches every saved setting in the app. You parked that change once, for a different reason (QUESTIONS #272: P-926-U4-2, VX-965 stays parked).
   - What it would save: the same half, with almost no list to keep — only the pointer, focus and pasteboard tests stay together.
   - What it risks: changes in the app's code, even if they only act under tests; each needs its own check that the real app is untouched.
   - What is not known: whether three or four processes would help further. Only two were tried.

4. **Xcode's own parallel-testing switch.**
   - What changes: one option on the test command, or one setting in the scheme.
   - What it does, measured: one process, many tests at once inside it. The tests that draw windows were written to run one at a time, and three of them failed in a small try. That try ran before this run's teardown gained its guard. On the tree that merges, a window test that starts while another is still inside is stopped by name before it runs, so with the switch on most window tests would be stopped, not three.
   - What it would take: rewriting how hundreds of window tests wait and clean up, so they can share one process at the same moment. That is a large change. Its saving is not measured.

## Your questions

Most important first. Each can be answered on its own.

1. **Do you want the Mac's test run split into two processes running at once?** Yes or no. No means it stays as it is.
2. **If yes: kept apart by a list only, or with a few lines in the app that only run under tests?** The list needs no change to the app, but the note memories stay shared and the list must be kept up (option 2). The app lines give each test process its own settings and note memories, and touch every saved setting in the app (option 3).
3. **May a gate's result be two result lines, one per process, read together?** Today a gate quotes one line. A split gate would quote both, and fail if either fails.
4. **Before a split is used for a gate, should every slice first be checked against a whole run, test by test, to catch tests whose result depends on what ran before them?** Once at the start, or every time the list of slices changes?
