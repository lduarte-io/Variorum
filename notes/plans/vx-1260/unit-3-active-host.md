# VX-1260 UNIT 3, FIRST SESSION — the road as a tool (VX-1263)

*(The SECOND SESSION's record — what the whole activated run found, handled — is the last section of this file.)*

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** the road built, pinned and read in its window; the whole activated run is the orchestrator's; the handling of what it finds is a second session's. No product file, scheme, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched; `DerivedData/vx1260-u3` left as built for the whole run.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, UNIT 3 BRIEF, FIRST SESSION; A-1260-4 says what the road is for; review focus 5 is about the script. Test code and `Tools/` only (A-1260-5). Evidence classes on every claim: **TRACED** (code, hop by hop) · **MEASURED** (a named run) · **READING** (not yet proven) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none. **The stage:** released 08:07:10.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; `inv-front.md` whole; the sitting record's THE WINDOW `front-` rows, "What the activation legs show", "What the activated slice shows"; the probes `AAAZZFrontHold.swift.txt`, `ZZFrontProbeTests.swift.txt`; `Tools/WalkKit/guard.sh`, `keys.sh`, `click.sh`, both pins under `Tools/WalkKit/pins/`; `Tools/assert-tests-ran --help`; `Tools/stage`'s header; `AppBootstrap`'s `hostingTests` launch and the app delegate's became-active hook, read only; unit 1's record on the forced Esc test and its knob) | DONE |
| 2 | The suite-order fact, measured on the kept whole-Mac log | DONE (this commit) — below |
| 3 | The hold (`AAAActiveHostHoldTests.swift`, the first suite) and its order pin | WRITTEN, COMPILES (this commit; `** TEST BUILD SUCCEEDED **` 07:37 in `DerivedData/vx1260-u3`, no warning in the file) — hosted behaviour PENDING the window |
| 4 | The close (`zzzActiveHostCloseTests.swift`, the last suite) and its order pin | WRITTEN, COMPILES (this commit; same build, no warning in the file) — hosted behaviour PENDING the window |
| 5 | The script `Tools/active-host` (the outside act, wrapping the test command) | DONE (this commit) — headless only; its first real act PENDING the window |
| 6 | The script's pins `Tools/active-host-pins.zsh` (headless, every fact through a seam) | DONE (this commit) — 34 of 34 PASS; 14 one-check mutants each FAIL their own cases (THE PINS below) |
| 7 | The products: `build-for-testing` in `DerivedData/vx1260-u3` | DONE — built at `371979653` (`** TEST BUILD SUCCEEDED **` 07:59, no warning in either suite's file; in the built `VariorumTests` binary the road's strings and `ActiveHostHoldTests` symbols present, no probe — there is no scratchpad folder in the tree); `git status --porcelain` empty |
| 8 | The WINDOW PLAN, then READY | DONE (this commit) — below |
| 9 | The window, read | DONE (this commit) — WINDOW 1, READ below: all four legs as predicted; the script misbehaved nowhere; leg B's open reading — the Esc misroute happens in an ACTIVE app with the window key, 5 of 5 reps |

## THE SUITE-ORDER FACT (MEASURED)

A serial hosted run (the scheme marks `VariorumTests` `parallelizable = "NO"`) runs its suites in the byte order of their source FILE NAMES — the directory does not count, case does (upper before lower), and suites within one file run in line order. Read on the kept whole-Mac log of this run's units 1 and 2 (`App/Variorum/DerivedData/vx1260-evidence/whole-1/whole-1.log`, gitignored, local): every `◇ Suite "…" started.` line mapped to the one file whose `@Suite("…")` carries that name — 1,190 of 1,196 suite starts mapped (6 carry no literal name), **zero out of file-name order**; the first is `AddToBookMintTests.swift`'s suite, the last `WriteWordCountFlipTests.swift`'s. The two telling cases: `Protection/CopyCountsAndRestoreListTests.swift`'s suite runs between `ContextBarShapeTests.swift`'s and `CopyDoorFlushTests.swift`'s (by its name, not by its folder), and `AppMarkTests` → `AppMenuServicesTests` → `AppearanceChoiceTests` (byte order, not case-folded). The same rule INV-FRONT's activated slice used (`AAAZZFrontHold.swift` ran first, `WindowsTests.swift`'s two suites after `VX347CommitLeavesMountTests.swift`'s).

So the hold's file is `AAAActiveHostHoldTests.swift` (before `AddToBookMintTests.swift`) and the close's `zzzActiveHostCloseTests.swift` (lower-case, so after every upper-case name, the `ZZ…` throwaway probes included). Each suite carries a pin that fails, naming the file, the day another source file of the target sorts before the hold or after the close.

## THE ROAD (TRACED; its hosted behaviour PENDING the window)

A run that wants an active test app is the ordinary test command with one word in front: `Tools/active-host xcodebuild test-without-building …`. The script starts the command with `TEST_RUNNER_VARIORUM_ACTIVE_HOST=1` (the request; the host sees `VARIORUM_ACTIVE_HOST=1`) and, if the command names suites with `-only-testing`, adds the road's two suites to the selection. The target's first suite, the HOLD (`AAAActiveHostHoldTests.swift`), reads the request, prints one `ACTIVE-HOST|READY pid=<N> …` line, and waits up to 60 s for `NSApp.isActive` — asking nothing from inside (no `activate`, no policy change), so only the outside act can end the wait; at the bound it fails by name ("this run was asked to run in an active app and the app never became active: …"). The script, reading its copy of the command's output, takes the READY line whole (its pid followed by a space), checks every fact below, and acts ONCE — the walk kit's own line, `tell application "System Events" to set frontmost of (first application process whose unix id is <N>) to true` — then reads the frontmost pid back. From the active moment the hold's record notes every resign- and become-active of the app and every other app the system makes active, each with its time and the frontmost app. The target's last suite, the CLOSE (`zzzActiveHostCloseTests.swift`), prints the record and fails by name unless the hold saw THIS process become active, no resign followed, and the app is active now. Unasked, both suites do nothing but their order pins, so the normal host is untouched. The script never quits, hides or signals a process; its exit is the command's own status when the act was made and read back, else the refusal's code.

## THE SCRIPT'S USAGE TEXT (its header, `Tools/active-host --help`)

```
active-host — run a hosted Mac test command in an ACTIVE test app, brought forward FROM OUTSIDE (VX-1263;
notes/plans/vx-1260-what-the-gate-sees.md). It wraps the command, so a gate line changes by one word:

  Tools/active-host [--app <…/Build/Products/Debug/Variorum.app>] [--] xcodebuild test|test-without-building …

  from App/Variorum:  ../../Tools/active-host xcodebuild test-without-building -xctestrun "$X" \
                        -destination 'platform=macOS' -resultBundlePath "$R" "${only[@]}" 2>&1 | tee "$LOG"
                      print -r -- "active-host exit: ${pipestatus[1]}"
                      ../../Tools/assert-tests-ran "$R" "$LOG" --expect-at-least <N>
```

The rest of the header (the road, the refusal codes, the exit rule, the pins' command) is the script's own text; the table below is the same list with its pins.

## THE REFUSALS AND THEIR PINS (`Tools/active-host-pins.zsh`, headless, MEASURED 34 of 34 PASS)

The pins copy the script under test into a fresh `Tools/` folder per case beside a STUB `WalkKit/guard.sh` (the real author guard never runs), and feed it every other fact through PATH shims checked to shadow the real tools before any case: `ps` (the process list and a pid's environment), `ioreg` (the console session), `osascript` (every call logged; the frontmost pid is the case's), `tail` (each scan logged), and `xcodebuild` (the wrapped command: logs its arguments and the request, prints the case's READY line, then stays alive until the script has written its verdict — so every check meets a live command by construction, no delay). Each case asserts the exit code, the `REFUSED (<code>)` line, and how many times the act line ran.

| Code | Refused when | Before the command starts? | Pin case(s) | The act |
|---|---|---|---|---|
| 80 | usage: no command; not `xcodebuild`; no test action; nothing says where the app lives; the path not `…/Build/Products/Debug/Variorum.app`; no executable there; the hold or the close skipped | yes — nothing runs | 8 cases | never |
| 81 | no process runs the app's executable (exact path, symlinks resolved; polled 10 s after READY) | no | "no process"; "a Variorum at another path" | never |
| 82 | more than one process runs it | both: at the act, and before the start when one already runs | "two processes"; "a process already runs" (the command never ran) | never |
| 83 | the app's path, as given or symlinks resolved, under `/Applications` or `~/Applications` | yes | `/Applications/…`; `~/Applications/…`; a DerivedData-shaped path that is a symlink to `/Applications` | never |
| 84 | the process is not a hosted test run: no `XCTestConfigurationFilePath` in its environment (`ps -E`) — the dev-store Debug app at the same path is this case | no | "the dev-store Debug app's environment"; "environment cannot be read" | never |
| 85 | the screen locked; the session not on the console; another user's console; unreadable (`ioreg -n Root -d1 -a`, `IOConsoleUsers` → this uid's `kCGSSessionOnConsoleKey` / `CGSSessionScreenIsLocked`) | no | four cases | never |
| 86 | `Tools/WalkKit/guard.sh --author` exits non-zero — final | no | guard 3; guard 4 — each also asserts the guard ran exactly ONCE | never |
| 87 | after the act the frontmost pid is not the host's within 5 s | no | "another pid is frontmost" | once |
| 88 | the READY pid is not the process at the path; the READY line names no pid; its pid runs into other text; the command ended with it incomplete | no | three cases | never |
| 89 | the command ended and no READY line came | no | one case | never |
| 0 / the command's own | every fact held, the act made once on the checked pid, read back | — | the passing case (also: the guard the LAST call before the act; the request reached the command; both road suites added), a failing command's 65 passed through, a whole-target command (nothing added), the app found by `-derivedDataPath`, by `--app`, and a READY line read mid-write (`pid=42…`, the rest written only after the script's next scan — it waits for the whole line and acts on 4242) | once, on 4242 |

**Each check is load-bearing (MEASURED, 14 mutants, pattern edits on copies in the session scratchpad — never in the tree):** with ONE check broken the pins FAIL that check's cases — env check off → the two 84 cases (the act ran); guard off → the four guard-bearing cases; the guard moved before the screen check → "the guard was not the last check before the act"; screen check off → the four 85 cases; the many-process check off → the 82 case; the READY-pid match off → the 88 case; the `/Applications` check off → the three 83 cases; only the unresolved path checked → the symlink case; the act doubled → six cases ("not once on 4242"); exit always 0 → the 65 case; no selection gain → three cases; the pre-start check off → its case; a partial READY line taken as whole → the mid-write case (exit 88, the act never ran). No mutant passed.

**Facts the script relies on, checked on this Mac (MEASURED):** `ps -E -ww -o command= -p <pid>` prints a same-user sandboxed app's environment (Tailscale's; a platform binary's prints none — read as "not a test run", fail-closed); the VX-1233 legs' photos show the hosted host's environment carries `XCTestConfigurationFilePath` (front-L0…L6, Fact); `ps -axww -o pid=,comm=` prints full executable paths; `ioreg -n Root -d1 -a` + `plutil -extract IOConsoleUsers.0.kCGSSessionOnConsoleKey raw` reads `true` here. **Not observed live:** the locked-screen key (`CGSSessionScreenIsLocked` true) — its branch is pinned through the shim only; nobody locks the screen for a test.

## WINDOW PLAN (every leg RUNS prebuilt products — `test-without-building`, no build, no source or scheme edit in the window)

1. **The products.** Tree `371979653` (code; every later commit is `notes/` only — check `git diff --stat 371979653 HEAD -- ':!notes'`, expected empty). `App/Variorum/DerivedData/vx1260-u3`, `build-for-testing` scheme `Variorum`, `platform=macOS`, `Debug`, `** TEST BUILD SUCCEEDED **` 07:59. Run description `X=DerivedData/vx1260-u3/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun` (from `App/Variorum/`).
2. **Preconditions at the GO:** zero Variorum instances by path (`pgrep -lx Variorum`; `pgrep -lf "MacOS/Variorum$"`; the installed app's folder only ever written bracketed); `git status --porcelain` empty; `uptime` and every other `xcodebuild`/`swift-build`/`swift-frontend` recorded; the `.ips` count in `~/Library/Logs/DiagnosticReports`; Problem Reporter not up; the frontmost app read once (`osascript -e 'tell application "System Events" to get unix id of first application process whose frontmost is true'` → `TERM_PID`, the terminal); Ambient off (dec5 confirms at the GO).
3. **The command shape** (zsh, from `App/Variorum/`; `W` a fresh session-scratch folder; each leg started in its own session — perl `POSIX::setsid` — and polled in calls well under three minutes for its last line: `xcodebuild exit:` / `active-host exit:`): `R=$W/<leg>.xcresult`, `… 2>&1 | tee $W/<leg>.log`, `print -r -- "… exit: ${pipestatus[1]}"`, then `../../Tools/assert-tests-ran "$R" "$W/<leg>.log" --expect-at-least <N>` and `grep -a '^ACTIVE-HOST|\|^active-host:' $W/<leg>.log`. After EVERY leg: zero instances by path, the frontmost pid read (expected `TERM_PID`), the new `.ips` count, Problem Reporter not up.

| Leg | Selection, knobs and command | Brings the app forward? | Predicted, before it runs | Minutes |
|---|---|---|---|---|
| **A** — the normal shape untouched | `only=(-only-testing:VariorumTests/ActiveHostHoldTests -only-testing:VariorumTests/ActiveHostCloseTests)`; no knob; plain `xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' -resultBundlePath "$R" "${only[@]}"`; `--expect-at-least 4`; then the system log for the leg's minutes: `/usr/bin/log show --style compact --start "<leg start>" --end "<leg end>" --predicate 'process == "launchservicesd" AND eventMessage CONTAINS "SETFRONT"'` | **no** | "Test run with 4 tests in 2 suites passed"; `assert-tests-ran` GREEN, executed 4; ZERO `ACTIVE-HOST|` lines; no `SETFRONT` in the leg's minutes (nothing moved the front); the frontmost pid `TERM_PID` before and after. High confidence. | ≈ 1 |
| **C** — fail-closed, the act withheld | the same `only`; `TEST_RUNNER_VARIORUM_ACTIVE_HOST=1 xcodebuild test-without-building …` — NO wrapper; `--expect-at-least 4` | **no** (asked, never acted on) | `ACTIVE-HOST|READY pid=<N> … the host is <a few> s old with <n> window(s)`; after ≈ 60 s `HOLD FAILED`; the hold's test fails by name "this run was asked to run in an active app and the app never became active: pid <N> waited ≈60000 ms for the outside act (Tools/active-host); the frontmost app is pid `TERM_PID` …"; the close fails by name "… the app never became active at the hold (pid <N> waited ≈60000 ms)"; the run's own line "Test run with 4 tests in 2 suites failed … with 2 issues"; `assert-tests-ran` RED (1), executed 4 (passed 2, failed 2) — RED ON PURPOSE. High confidence. | ≈ 1.5 |
| **B** — the wrapped road on the two suites, the forced Esc test at 5 reps | `only=(-only-testing:VariorumTests/TakesFindBoardTests -only-testing:VariorumTests/LibraryWhenGridKeysPopoverTests)`; `TEST_RUNNER_VARIORUM_TAKES_FIND_RACE_REPS=5 ../../Tools/active-host xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' -resultBundlePath "$R" "${only[@]}"`; `--expect-at-least 19` (8 + 7 + the road's 2 + 2) | **YES — the screen and the keyboard for ≈ 1.5 min** | The script: "the selection gains … ActiveHostHoldTests and … ActiveHostCloseTests", READY, then "brought pid <N> forward …; the frontmost pid is now <N> (GUARD OK (author: idle …))" within ≈ 1–3 s; the hold `HOLD ACTIVE … after ≈ 0.4–3 s`; the close `0 resign(s); active now: true` and passes. **The suites' own verdicts — READ AND RECORDED, not fixed:** `LibraryWhenGridKeysPopoverTests`' two premise-guarded tests red as at VX-1233's activated slice ("premise: the parent is key (or the inactive host has none) — never the popover's own window"), its other five green (high confidence). `TakesFindBoardTests`: the Esc boundary pin and its known issue — no prediction better than "as in the inactive host" (medium); **the forced Esc test ×5 — UNKNOWN, the one line this leg answers for VX-1293**: each rep's `↳` line carries `NSApp.isActive`, the window's key state and who holds the keyboard; if the misroute happens in the active app the five known issues are recorded; if not, each rep reads "Known issue was not recorded" — by A-1260-4 a product difference, recorded, never bent. The run's own line therefore RED (at least the two premise guards); `active-host exit` = xcodebuild's 65 passed through (the act made and read back). After: 0 processes at the path, the frontmost pid `TERM_PID` (the host's exit returns the front). | ≈ 1.5–2 |
| **D** — fail-closed, the front taken back mid-run | `only=(-only-testing:VariorumTests/TakesFindBoardTests)`; `TEST_RUNNER_VARIORUM_TAKES_FIND_RACE_REPS=5 ../../Tools/active-host xcodebuild test-without-building …`; `--expect-at-least 12`; once `^ACTIVE-HOST|HOLD ACTIVE` shows in the log, about 3 s later (the suite runs ≈ 17 s): `../../Tools/WalkKit/guard.sh --author` and, ONLY if it exits 0, `osascript -e "tell application \"System Events\" to set frontmost of (first application process whose unix id is $TERM_PID) to true"` — once; a non-zero guard stops the leg there | **YES — ≈ 1 min**, then the front returned to the terminal mid-run | The record's `EVENT … this app resigned active` and `EVENT … another app became active: pid TERM_PID …`; the close fails by name on both lines — "the app resigned active 1 time(s) between the hold and the close: [… (frontmost: …)]" and "the app is not active at the close; the frontmost app is pid TERM_PID …"; the run RED; `active-host exit` 65 (the act itself was made and read back). `TakesFindBoardTests`' own verdicts in a host that lost the front mid-run are read, not judged. After: 0 processes, the terminal frontmost. | ≈ 1.5 |

4. **Order and length:** A, C, then the two activated legs B and D — ≈ 6 minutes of legs, ≈ 10 with the checks; a claim of 20 minutes covers it. **QUIET: not needed** (the brief's word); B's forced reps carry their own ms lines, and every leg records `uptime`'s load.
5. **The two legs that take the screen and the keyboard are B and D.** The script runs the author guard before its act in each; D's take-back runs it again first. A non-zero guard is final: the leg stops, the claim is released, and the guard's words come back as they are.
6. **At the end:** zero instances by path; `git status --porcelain` empty; the new `.ips` count; Problem Reporter not up; the terminal frontmost; `Tools/stage release --who vx-1260`; one result line per leg quoting the run's own line.

## THE WHOLE ACTIVATED RUN — the orchestrator's command (on these products; READY for it only after this window reads clean)

```zsh
cd ~/dev/variorum-vx-1260/App/Variorum
X=DerivedData/vx1260-u3/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
W=<a fresh scratch folder>; R=$W/active-whole.xcresult; LOG=$W/active-whole.log
../../Tools/active-host xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' \
  -resultBundlePath "$R" 2>&1 | tee "$LOG"
print -r -- "active-host exit: ${pipestatus[1]}"
../../Tools/assert-tests-ran "$R" "$LOG" --expect-at-least 6913
grep -a '^ACTIVE-HOST|\|^active-host:' "$LOG"
grep -a -m2 '◇ Suite' "$LOG"    # the hold's suite must be the first
```

No `-only-testing`: the whole target runs, the hold first and the close last, nothing added. **The count:** whole-1 (units 1 and 2, the normal host) read "6942 tests in 1213 suites", executed 6909; this tree adds the road's 4 tests in 2 suites, so about 6,946 tests in 1,215 suites and **at least 6,913 executed**. It runs in its own session (setsid) and is polled. It holds the screen and the keyboard for the whole run (≈ 55 min); the author guard is read once, at the act — her arrival mid-run is not guarded (INV-FRONT §3b) — so it wants the machine left alone, as the pointer-injection suites already do.

## FOR THE ORCHESTRATOR

1. **Every hosted run now holds the road's two suites** — unasked they do nothing but their order pins, so the normal whole-Mac gate gains 4 tests in 2 suites (about 6,946 tests in 1,215 suites on this tree). Gate predictions should count them.
2. **The order rule is measured, not documented.** The order pins guard the FILE NAMES; a change of the rule itself (an Xcode update) would show as the hold's suite not first in an activated log. The whole-run command greps the first `◇ Suite` line, and the READY line prints the host's age and window count (a fresh host is a few seconds old with a handful of windows).
3. **The app's own became-active hook runs once, at the act (TRACED, read only):** `sanitizeWindowFrames()` over the host's visible windows at that moment (only the host's own — the hold is the first suite), and `calmAsks.noteActive()`, which the host's launch already ran the same day (`CalmAskScheduler.start()` calls it), so no new day of use lands in the `io.lduarte.Variorum.debug` defaults. No footprint beyond the activation itself.
4. **The close is strict by the brief's words:** any resign fails it, even when the app comes back. A grep of the Mac test target finds no `deactivate()`, `NSApp.hide` or own `activate` call outside the scratchpad, so no suite resigns on purpose today; the measuring run will say whether anything resigns by accident.
5. **The hold's bound is 60 s** (INV-FRONT's probe used 120 s): the script acts within seconds of READY; a run nobody brings forward fails by name after 60 s.
6. **Nothing outside the fence moved:** no skill, runbook, README or canon line. Adopting the road in a gate line is one word in front of the skills' commands — the docs pass's or hers. The script sits at `Tools/active-host` (not under `Tools/WalkKit/`, whose README is another effort's) and reuses the walk kit's guard and act line.
7. **The script's pins run by hand** (≈ 35 s, headless), as the walk kit's pins do; nothing runs them at a gate. Offered, not built: a core-package test that runs `zsh Tools/active-host-pins.zsh` and reads its exit, so a gate would catch a broken refusal.
8. **A host restarted mid-run** ("Restarting after unexpected exit") makes the close fail by name ("no hold ran in this host process") — by design: the crash is already a red, and the activity after it was never vouched for.
9. **The whole activated run holds her keyboard for its whole length**; the author guard is read once, at the act. Her arrival mid-run is not guarded (INV-FRONT §3b) — the same "nobody at the machine" rule the pointer-injection suites already need.

## WINDOW 1, READ (claim `vx-1260`, 08:03:15 → released 08:07:10 on 2026-12-06; the coordinator's GO for 20 minutes, NOT quiet — another session might build headless)

**Machine (MEASURED):** the coordinator's pre-checks at 08:02 read Ambient off and gone, zero Variorum instances and her installed app not running, zero simulators, no Problem Reporter, the screen unlocked, HID idle ≈ 9,800 s, load 2.0. Mine at 08:03: zero instances by path, `git status --porcelain` empty, the code unchanged since `371979653`, no other `xcodebuild`/`swift-build`/`swift-frontend`, zero Variorum `.ips`, no Problem Reporter, load 1.90; the frontmost app the terminal (`TERM_PID` = ghostty). Products `371979653` in `DerivedData/vx1260-u3`, `test-without-building`, every leg in its own session and polled. Nothing rebuilt or touched after the window: the products stand for the whole activated run.

| Leg | Start → end (load) | The run's own line | `assert-tests-ran` | Script exit | As predicted? |
|---|---|---|---|---|---|
| A — the normal host, nothing asked | 08:03:27 → 08:03:33 (1.75 → 1.77) | "✔ Test run with 4 tests in 2 suites passed after 0.013 seconds." | GREEN (0) — executed 4 (passed 4) | — (`xcodebuild exit: 0`) | yes |
| C — the request set, the act withheld (red on purpose) | 08:03:48 → 08:05:08 (1.67 → 2.83) | "✘ Test run with 4 tests in 2 suites failed after 60.072 seconds with 2 issues." | RED (1) — executed 4 (passed 2, failed 2) | — (plain `xcodebuild`) | yes |
| B — the wrapped road, `TakesFindBoardTests` + `LibraryWhenGridKeysPopoverTests`, race reps 5 (THE APP BROUGHT FORWARD) | 08:05:21 → 08:06:00 (3.00 → 3.15) | "✘ Test run with 19 tests in 4 suites failed after 19.725 seconds with 8 issues (including 6 known issues)." | RED (1) — executed 19 (passed 15, failed 2, expected failures 2) | 65 — xcodebuild's own, passed through | yes (the reds are the two predicted premise guards; the forced Esc test was the open reading) |
| D — the front taken back mid-run (red on purpose) | 08:06:25 → 08:06:59 (3.55 → 3.78) | "✘ Test run with 12 tests in 3 suites failed after 16.788 seconds with 8 issues (including 6 known issues)." | RED (1) — executed 12 (passed 9, failed 1, expected failures 2) | 65 — passed through | yes |

After EVERY leg (MEASURED): zero Variorum instances by path, the terminal frontmost, zero new Variorum `.ips`, no Problem Reporter. At the end `git status --porcelain` empty.

**Leg A — the normal shape untouched.** Zero `ACTIVE-HOST|` lines in the log; the hold's suite started first ("◇ Suite \"The active-host road's hold — the first suite of every hosted run\" started.") and the close's last; the system log for the leg's minutes holds no `SETFRONT`, only the launch-time line every hosted run has: "CPS: The requested process (pid = 78683) presents 0 windows, is not a UI element and is frontable. Denying the request."

**Leg C — the act withheld, both suites fail by name.**
```
ACTIVE-HOST|READY pid=78947 — waiting up to 60 s for this app to be brought forward from outside (Tools/active-host); nothing is asked from inside; the host is 0.9 s old with 8 window(s)
ACTIVE-HOST|HOLD FAILED pid=78947 — not active after 60028 ms; frontmost: pid 2008 com.mitchellh.ghostty
ACTIVE-HOST|CLOSE FAILED pid=78947 — the app never became active at the hold
✘ Test aRunAskedToBeActiveWaitsHereForTheOutsideAct() recorded an issue at AAAActiveHostHoldTests.swift:119:25: Issue recorded
↳ this run was asked to run in an active app and the app never became active: pid 78947 waited 60028 ms for the outside act (Tools/active-host); the frontmost app is pid 2008 com.mitchellh.ghostty
✘ Test aRunAskedToBeActiveWasActiveFromTheHoldToHere() recorded an issue at zzzActiveHostCloseTests.swift:37:25: Issue recorded
↳ this run was asked to run in an active app and the app never became active at the hold (pid 78947 waited 60028 ms)
```

**Leg B — the wrapped road.** The script's lines and the road's record, in order:
```
active-host: the hosted app: ~/dev/variorum-vx-1260/App/Variorum/DerivedData/vx1260-u3/Build/Products/Debug/Variorum.app
active-host: the selection gains VariorumTests/ActiveHostHoldTests and VariorumTests/ActiveHostCloseTests
active-host: the request: TEST_RUNNER_VARIORUM_ACTIVE_HOST=1 — waiting for the hold's READY line
ACTIVE-HOST|READY pid=79964 — waiting up to 60 s for this app to be brought forward from outside (Tools/active-host); nothing is asked from inside; the host is 0.9 s old with 8 window(s)
active-host: the hold is READY in pid 79964
ACTIVE-HOST|HOLD ACTIVE pid=79964 after 683 ms at 08:05:24.948; frontmost: pid 79964 io.lduarte.Variorum.debug (this test app); key window: #162030 AppKitWindow
active-host: brought pid 79964 forward (…/vx1260-u3/Build/Products/Debug/Variorum.app/Contents/MacOS/Variorum); the frontmost pid is now 79964 (GUARD OK (author: idle 9960s))
ACTIVE-HOST|CLOSE pid=79964 active since 08:05:24.948 (19 s); 0 event(s), 0 resign(s); active now: true; frontmost: pid 79964 io.lduarte.Variorum.debug (this test app); key window: #162030 AppKitWindow
active-host: after the run: 0 process(es) at …/vx1260-u3/Build/Products/Debug/Variorum.app/Contents/MacOS/Variorum; frontmost: 2008 ghostty
active-host: exit 65 — the command's own status
```
The system log: "SETFRONT: pid=79964 … oldFrontPid=2008" at 08:05:24.923, and "SETFRONT: pid=2008 … oldFrontPid=79964" at 08:05:43.990 as the host quit. The close passed. **The suites' own verdicts, read and recorded, not fixed:**
- **Red, both as predicted (VX-1233's activated slice):** `LibraryWhenGridKeysPopoverTests.keysAddressedToTheKeyParentReachTheGridAndTheFieldKeepsTheCaret` ("recorded an issue at LibraryWhenGridKeysTests.swift:449:6: Caught error: premise: the parent is key (or the inactive host has none) — never the popover's own window") and `LibraryWhenGridKeysPopoverTests.aDismissedPopoversGridStopsListening` (the same premise, `:495:6`). The suite's other five passed. A premise written for the inactive host — the named cause for the second session.
- **The Esc boundary** recorded its known issue as in the inactive host: "escWithNoBuiltPaneForTheRingIsANamedBoundary() recorded a known issue at TakesFindBoardTests.swift:645:52: Expectation failed: ringHoldsIt".
- **The forced Esc test, five reps in the ACTIVE app** — every rep recorded the known issue ("Expectation failed: held", `TakesFindBoardTests.swift:828:17`), every premise held, and every rep's own line reads `… the re-estimate ran before the poll saw the correction; the keyboard: block 30's READ pane; its moves since ⌘F: [block 30's READ pane]; fieldHoldsKeyboard=false; NSApp.isActive=true, window key=true, the app's key window: this window`:

| Rep | HOP 2 at (top was 1.5) | ⌘F after the decision | Who holds the keyboard | Moves since ⌘F | Host state | Known issue |
|---|---|---|---|---|---|---|
| 1 | 692 ms | 29 ms | block 30's READ pane | [block 30's READ pane] | active, window key, app key window = this window | recorded |
| 2 | 698 ms | 22 ms | block 30's READ pane | [block 30's READ pane] | the same | recorded |
| 3 | 698 ms | 32 ms | block 30's READ pane | [block 30's READ pane] | the same | recorded |
| 4 | 712 ms | 32 ms | block 30's READ pane | [block 30's READ pane] | the same | recorded |
| 5 | 720 ms | 32 ms | block 30's READ pane | [block 30's READ pane] | the same | recorded |

**What it settles for VX-1293 (MEASURED, 5 of 5, one host):** the misroute is NOT an artefact of the inactive test host. With the app active and its window key — her state when she presses ⌘F — SwiftUI's focus bridge hands the find bar's one focus request to block 30's READ pane in every rep, by the same single move unit 1 read inactive (15 of 15 there). So in her hands, ⌘F pressed right after the Takes entry landing's second correction opens the bar with its field unfocused: typing does not reach the field. The forced pin's known issue therefore holds in both hosts, and it stays the fix's red-on-old in an activated gate too. (The SwiftUI "Modifying state during view update" warnings in this leg's log — 806 — are not new: the normal-host whole-1 log holds 7,278.)

**Leg D — the front taken back mid-run.** `HOLD ACTIVE pid=80940 after 538 ms at 08:06:28.239` (the script: "brought pid 80940 forward …; the frontmost pid is now 80940 (GUARD OK (author: idle 10023s))"). I saw HOLD ACTIVE at 08:06:28; at 08:06:31 `Tools/WalkKit/guard.sh --author` read "GUARD OK (author: idle 10027s)" (exit 0), and the System Events line was sent ONCE on the terminal's pid. The record and the close:
```
ACTIVE-HOST|EVENT 08:06:31.729 another app became active: pid 2008 com.mitchellh.ghostty; frontmost: pid 2008 com.mitchellh.ghostty
ACTIVE-HOST|EVENT 08:06:31.743 this app resigned active; frontmost: pid 2008 com.mitchellh.ghostty
ACTIVE-HOST|CLOSE pid=80940 active since 08:06:28.239 (16 s); 2 event(s), 1 resign(s); active now: false; frontmost: pid 2008 com.mitchellh.ghostty; key window: none
ACTIVE-HOST|CLOSE RECORD 08:06:31.729 (+3 s) another app became active: pid 2008 com.mitchellh.ghostty; frontmost: pid 2008 com.mitchellh.ghostty
ACTIVE-HOST|CLOSE RECORD 08:06:31.743 (+3 s) this app resigned active; frontmost: pid 2008 com.mitchellh.ghostty
✘ Test aRunAskedToBeActiveWasActiveFromTheHoldToHere() recorded an issue at zzzActiveHostCloseTests.swift:50:9: Expectation failed: resigns.isEmpty
↳ this run was asked to run in an active app and the app resigned active 1 time(s) between the hold and the close: ["08:06:31.743 (frontmost: pid 2008 com.mitchellh.ghostty)"]
✘ Test aRunAskedToBeActiveWasActiveFromTheHoldToHere() recorded an issue at zzzActiveHostCloseTests.swift:52:9: Expectation failed: NSApp.isActive
↳ this run was asked to run in an active app and the app is not active at the close; the frontmost app is pid 2008 com.mitchellh.ghostty
```
The one failing test is the intended one. `TakesFindBoardTests` ran after the take-back: its boundary recorded, and the forced test's five reps all recorded the known issue with `NSApp.isActive=false, window key=false, the app's key window: none` (⌘F 37–46 ms after the decision, block 30's READ pane) — the inactive host's reading, as in unit 1's windows. Ended with "after the run: 0 process(es) …; frontmost: 2008 ghostty" and `active-host exit: 65`.

**Verified live in this window that the READY return listed as unverified:**
- **The real act and its read-back:** in B and D the script brought the checked pid forward once and read it back as frontmost; the hold saw `NSApp.isActive` 683 ms (B) and 538 ms (D) after its READY, with the app's window key.
- **`ps -E` reading the real host's environment from outside:** the script reached its act in B and D, so its hosted-run check (refusal 84) read `XCTestConfigurationFilePath` in the real host's environment.
- **The READY line's relay:** from the hold's READY to the app active took 538–683 ms, which holds the relay through `xcodebuild` and `tee`, the script's 0.25 s scan, four checks, the guard, the act and the activation — so the relay is well under half a second.

**Still not verified:** a locked screen live (pinned through the shim only); the wrapper around `xcodebuild test` with a build (pinned with the fake command only; every leg here was `test-without-building`); an hour-long run keeping the front — the whole activated run is the first.

## WHAT THIS SESSION HAD NOT VERIFIED BEFORE THE WINDOW (as written at READY; WINDOW 1, READ above says which the window settled)

- Any hosted run: the hold's wait and record, the close's verdict, the order pins inside the host (the folder read under the sandbox — `VersionSchemeTests` reads the same tree in every gate), the script's real act and read-back.
- `ps -E` on the real hosted host from outside (the VX-1233 photos read the variable names from INSIDE; if the outside read fails the script refuses 84 — fail-closed, and the leg says so).
- That `xcodebuild` relays the READY line promptly (the VX-1233 Fact leg's act came ≈ 0.9 s after its hold printed — consistent with a live relay, not proven).
- The locked-screen key live (pinned through the shim only).
- The wrapper around `xcodebuild test` (build and test) — pinned with the fake command only; every leg here is `test-without-building`.

---

# VX-1260 UNIT 3, SECOND SESSION — what the whole activated run found, handled (VX-1263)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** window 3 (A-1260-8's attempt, A-1260-9's branch and its forced states) is planned and NOT yet run; the final products (no probe) are not yet built; no whole-target run (A-1260-10: the run's merge gate is it). No product file, scheme, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched; `TakesFindBoardTests.swift` changed only for A-1260-9; `DerivedData/vx1260-u3` and `vx1260-evidence` left as they are.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, UNIT 3 BRIEF, SECOND SESSION; A-1260-4 says what "handled" means; F-1260-3, -4 and -5 and row 3w are the findings. Test code and `Tools/` only (A-1260-5). Evidence classes as in the first session: **TRACED** · **MEASURED** · **READING** · **PENDING**.

**Runs I started that are still alive:** none. **Reverts in flight:** none — THE OLD ARM was applied after `e016a92b6` (code at `c792e7467`): `AAAActiveHostHoldTests.swift` — `Recorder.resignArrived`'s posted branch disabled (every resign `.resigned`) and `judge`'s other-app and not-frontmost sentences disabled (the close's old verdict: every resign counted, plus not active now); `LibraryWhenGridKeysTests.swift` and `TagColorEscapeTests.swift` — their content at `906264ca2`, before this session. Built into `DerivedData/vx1260-u3b-old` (`** TEST BUILD SUCCEEDED **` 11:30), then RESTORED with `git restore --staged --worktree` on the three files; `git diff` empty, `git status --porcelain` empty. **Probes in the tree:** `App/Variorum/VariorumTests/scratchpad/ZZVX1263MisrouteBadSetupProbeTests.swift` (ignored path; in window 3's products; deleted before the final build, its source kept as text). The window-2 probe is deleted, its source kept: `notes/plans/vx-1260/probes/ZZVX1263EscBoundaryProbeTests.swift.txt` (sha256 `545d0f5bb611d761…`, byte-identical to the built probe). `DerivedData/vx1260-u3b-old` deleted.

## LIVE STATUS (second session)

| # | Piece | State |
|---|---|---|
| S1 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; this record whole; `Tools/active-host`, its pins, the hold and the close; `LibraryWhenGridKeysTests.swift`, `TagColorEscapeTests.swift` whole; the posting sites `BookcaseMastheadPopoverTests.swift:336`, `WindowsTests.swift:353` (and `BecameActiveOneRoundTests.swift`'s posts, on a private center); `TakesFindBoardTests.swift`'s boundary pin and unit 1's account of its waits; `inv-vx-701.md` §9; the whole activated run's log, grepped; `Tools/assert-tests-ran --help`) | DONE |
| S2 | Piece 1 — F-1260-3: the script refuses a whole-target selector (code 80); its pins | DONE (this commit) — PIECE 1 below: 40 of 40 pins PASS on the new script; on the old one the six new cases FAIL (the four `-only-testing` forms RAN the command and the act; the two `-skip-testing` forms were refused already, with the old sentence) |
| S3 | Piece 2 — F-1260-4: the hold counts only real resigns (and another app taking the front); the close's verdict one pure function; the recorder's pins | WRITTEN, COMPILES (this commit; `** TEST BUILD SUCCEEDED **` 11:24, `DerivedData/vx1260-u3b`, no warning in the files) — PIECE 2 below; hosted runs (the pins, the posting suites activated, the real resign, red on old) PENDING the window |
| S4 | Piece 3 — the premise reds: `LibraryWhenGridKeysPopoverTests` (two), `TagColorEscapeTests` (four), traced and made to hold in both shapes | WRITTEN, COMPILES (this commit; same build) — PIECE 3 below; both shapes PENDING the window |
| S5 | Piece 4 — F-1260-5: the Esc boundary pin measured in the active host (a throwaway probe for the passes between the landing's end and ⌘F; `TakesFindBoardTests.swift` unchanged) | PROBE WRITTEN, IN BOTH PRODUCT SETS — PIECE 4 below; the reading PENDING the window (legs E, F) |
| S6 | The products (`build-for-testing`, `DerivedData/vx1260-u3b`), the WINDOW PLAN, READY | DONE (this commit) — the new arm at `c792e7467` + the probe in `DerivedData/vx1260-u3b` (11:24), the old arm in `DerivedData/vx1260-u3b-old` (11:30); WINDOW PLAN below |
| S7 | Window 2, read | DONE — WINDOW 2, RESULT LINES and THE TWO STARVED REPS below; the orchestrator ruled A-1260-8, -9, -10 (the plan file) |
| S8 | Piece 5 — the shape's evidence: the proposed gate line and the background list | DONE (this commit) — PIECE 5 below; the background list's one possible entry waits on window 3 |
| S9 | A-1260-8 (one bounded attempt: the popover's field first responder, then its window key) and A-1260-9 (the boundary pin's misroute branch, its shared helper, a forced-state probe) | WRITTEN, COMPILES (this commit; `** TEST BUILD SUCCEEDED **` 11:53, `DerivedData/vx1260-u3b`, no warning in the touched files) — window 3 PENDING |
| S10 | Window 3, then the final products (no probe) in `DerivedData/vx1260-u3b` and the unit's report | PENDING the GO |

## PIECE 1 — F-1260-3: a whole-target selector is refused (MEASURED, headless)

**The mechanism (TRACED + the orchestrator's MEASURED false start):** the script counted every `-only-testing` as a suite selection and added the hold and the close to it; a target-level selector beside suite-level ones does not make a union — xcodebuild runs the narrower selection ("✔ Test run with 4 tests in 2 suites passed after 0.624 seconds."). A `-skip-testing` naming the target was already refused (code 80), as "the road's own suites cannot be skipped".

**The change (`Tools/active-host`, the selector loop):** any `-only-testing` or `-skip-testing` whose value is the whole `VariorumTests` target — joined (`:VariorumTests`) or two-word (`-only-testing VariorumTests`), alone or beside suite names, a trailing slash ignored — is refused before anything starts, code 80, with a sentence that says to drop it: "… names the whole VariorumTests target, which the road's two suites would shrink to themselves — drop it: with no -only-testing the whole target runs, the hold first and the close last" (`-skip-testing`: "… skips the whole VariorumTests target, the road's own suites with it — drop it"). The header's refusal list says the same.

**The pins (`Tools/active-host-pins.zsh`, six new cases; a new `PIN_SAYS` check — the script's output must hold the sentence):** `-only-testing:VariorumTests` alone · the two-word form · beside a suite · with a trailing slash · `-skip-testing:VariorumTests` alone · `-skip-testing VariorumTests` beside a suite. Each asserts exit 80, the `REFUSED (80)` line, the sentence, the command never started, the act never ran.

| Run | Result |
|---|---|
| `zsh Tools/active-host-pins.zsh` (the new script) | "active-host pins: 0 failing of 40" (≈ 31 s) |
| the same pins on the old script (`git show HEAD:Tools/active-host`, a scratch copy) | "6 failing of 40" — the four `-only-testing` cases: "exit 0, want 80; the act ran 1 time(s); … the command ran"; the two `-skip-testing` cases: refused 80 already, "the script never said 'skips the whole VariorumTests target'" |

## PIECE 2 — F-1260-4: only a real resign is counted (TRACED; hosted runs PENDING)

**The mechanism (TRACED + MEASURED in row 3w's log):** the hold's observer appended a resign for every `didResignActiveNotification` on the default center. Two suites POST that notification themselves to drive what closes on a resign — `BookcaseMastheadPopoverTests.swift:336` ("the app stopped being active — a menu closes") and `WindowsTests.swift:353` (`TwoWindowMountTests.theStickyKeySurvivesAppDeactivation`); `BecameActiveOneRoundTests` posts on a private center and is never heard. In the whole activated run both posts arrived while the test app stayed active and frontmost — the recorded lines read "EVENT 08:15:57.356 this app resigned active; frontmost: pid 84125 io.lduarte.Variorum.debug (this test app)" and "EVENT 09:03:41.216 …" the same, no become-active after either, "active now: true" at the close — and the close failed on `resigns.isEmpty`.

**The change (`AAAActiveHostHoldTests.swift`, `zzzActiveHostCloseTests.swift`):**
- **`ActiveHostRoad.Recorder`** (the hold makes one at the active moment): at each resign notification it reads the app's activity and the frontmost app; a resign COUNTS (`.resigned`) only when the app is no longer active or another app is frontmost — otherwise it is written down as `.postedResign` ("a resign-active notification was POSTED while this app stayed active and frontmost — written down, never counted") and never counted. Its become-active is written down (`.becameActive`). **Another app becoming active now COUNTS too** (`.otherAppBecameActive`, "the front lost") — fail-closed for review focus 5's "or that lost the front", and the second witness that keeps a real loss counted even if its resign were ever read as posted (FOR THE ORCHESTRATOR 1). Every fact comes through a seam (activity, the frontmost app, where it prints, which centers it hears), so its pins drive it with private centers.
- **`ActiveHostRoad.judge(events:activeNow:frontNow:pid:)`** — the close's verdict as one function: one sentence per failure — "… the app resigned active N time(s) …", "… another app took the front N time(s) …", "… the app is not active at the close …", and new, "… the app is not frontmost at the close …" (an unreadable frontmost app fails too). The close prints the record with each event's kind and records each sentence as an issue.
- **The close's line** now reads "CLOSE pid=… active since … (N s); E event(s): R resign(s), O other app(s) took the front, P posted resign(s) not counted; active now: …; frontmost: …; key window: …; verdict: held the front | N failure(s)", and each `CLOSE RECORD` line carries its kind (`[resigned]`, `[postedResign]`, `[becameActive]`, `[otherAppBecameActive]`).

**The pins (`ActiveHostRecorderTests.swift`, a new suite; private centers, the state fed through the seams, every wait an event wait under a 2-s bound):**
1. `aResignPostedWhileTheAppStaysActiveAndFrontmostIsWrittenDownAndNeverCounted` — the suites' post, in an active run: kinds `[.postedResign, .becameActive]`, the line says POSTED, `judge` empty.
2. `aResignWhileTheAppIsNoLongerActiveIsCountedAndFailsTheCloseByName` — the real resign: `.resigned`; the close fails by name even if the app came back (one sentence), and with three sentences if it did not.
3. `aResignWhileAnotherAppIsFrontmostCountsEvenWhenTheAppStillReadsActive` — fail-closed.
4. `anotherAppTakingTheFrontIsCountedAndThisAppsOwnActivationIsNot` — this app's own activation (posted first) is filtered; another running app's is counted and named.
5. `theCloseFailsByNameWhenTheAppIsNotActiveOrNotFrontmostAtTheEnd` — the end state alone: active and frontmost passes; not active, another app frontmost, none readable each fail by name.
6. `aStoppedRecorderHearsNothing` — read against a second recorder on the same center.

The real resign in the host — the window's leg G (the first session's leg D shape: the terminal taken back mid-run) — PENDING. Red on old — the window's legs on the OLD ARM (below) — PENDING.

## PIECE 3 — the premise reds, traced and made to hold in both shapes (TRACED; both shapes PENDING)

**What the premises assume, and why they fail when the app is active (TRACED + MEASURED in row 3w's log).** The test host shows its own window at launch (the hold's READY line: "the host is 1.2 s old with 8 window(s)"; INV-FRONT's L0: "the host's 'Running tests' window visible"). In an inactive host AppKit makes no window key, so `NSApp.keyWindow` is nil throughout. Brought forward, the host's own window became KEY at the act — "HOLD ACTIVE … key window: #162134 AppKitWindow" — and stayed key, because these two rigs ORDER their windows in (`orderFront`, `orderFrontRegardless`) and never make one key:
- `LibraryWhenGridKeysPopoverTests.present` ordered its off-display parent in with `orderFront(nil)`; its premise (`NSApp.keyWindow == nil || === parent`) then met the host's window, both tests that present failing it (`keysAddressedToTheKeyParentReachTheGridAndTheFieldKeepsTheCaret` at `:449`, `aDismissedPopoversGridStopsListening` at `:495`).
- `TagColorEscapeTests.present` ordered its window in with `orderFrontRegardless()`; `liveAddress`'s premise (`key === shown.window || key === shown.popover`, `:233`) met the host's window in three tests — "TAG COLOUR ESCAPE …: active=true key=AppKitWindow#162134(key=true …)" — and the fourth, `escapeAddressedToThePopoversOwnWindowAbandonsTheDraft`, which has no premise, failed its CLAIM (`:322`): ⎋ addressed to the popover's window while ANOTHER window is key is not delivered there (`CommentPanelKeys.delivers` asks the key window first — "delivers=Optional(false)"), so the reader passed it on and the draft stayed open. A road no keyboard takes, exactly as the suite's header warns.

**What the tests are about:** the live app's address — a SwiftUI popover's window is a CHILD of the window it hangs from, and that parent is KEY (VX-179's F-W-4), so the keyboard's events are addressed to the parent, and the popover's monitor takes them because its parent is the key window (`CommentPanelKeys.delivers`); in an inactive host, where nothing is key, the event's own window stands in. So no premise here "cannot exist in an active app": in an active app the rig simply has to arrange the live state itself.

**The change — the rig arranges the key state it needs (the shape `BlocksWorkbenchFaceTests.Rig` and 178 files already use: `makeKeyAndOrderFront`):**
- `LibraryWhenGridKeysTests.swift` `present`: `parent.makeKeyAndOrderFront(nil)` in place of `orderFront(nil)`. Its premise now says exactly its own words — the parent is key, or (only in an inactive host) nothing is — and names what it saw: "… the key window is <the popover's own window | TYPE #N, not the rig's | none> and the app is <active | inactive>".
- `TagColorEscapeTests.swift` `present`: `window.makeKey()` after `orderFrontRegardless()`. `liveAddress`: nil stands in for the parent only in an inactive host; any other key window — or none in an active app — fails by name, naming the key window and the app's activity.
- `escapeAddressedToThePopoversOwnWindowAbandonsTheDraft`: the popover MADE KEY (`shown.popover.makeKey()`), as its own doc says ("the popover made key, which `CommentPanelKeys.delivers` counts as the popover's"); a new plain premise: the popover is key, or (inactive host) nothing is — by name.

**Pins nothing less (H-4):** in an inactive host every changed line is a no-op for key status (INV-FRONT L0: a titled window's `makeKeyAndOrderFront` makes nothing key there), so the tests run exactly as before; in an active host they now reach their claims through the live address (the key parent; the key popover) instead of stopping at a premise — they pin MORE there. The premise messages name what they saw. Both shapes PENDING the window (legs C and D); red on old in the active host — the old arm's leg B — PENDING.

## PIECE 4 — F-1260-5: what the boundary pin's ⌘F meets in an active app (the instrument; the reading PENDING)

**What the kept log already says (MEASURED, row 3w's `active-1.log`, the boundary pin's showing 2 and the host's own landing story):** "LAND | … | HOP 1 at 508 ms (unreported) | content=3413 | content=3918 | HOP 2 at 1111 ms (top was 2.5) | content=4160 | DONE: settled at top=0.0 after 2 hops, 1388 ms" — then the pin's ⌘F, which waits for the landing to END, so it fell at or after 1,388 ms on the landing's clock: at least 277 ms after the second correction and after its re-estimate (`content=4160`), against the forced order's 18–66 ms. The keyboard went to block 32's READ pane (the forced cases: block 30's), the field never holding it ("precondition: the field took the keyboard — it had not after 10 s (the keyboard: block 32's READ pane)"). Alone in this host the same landing runs HOP 2 at ≈ 700 ms and ends ≈ 1.0–1.1 s; in the whole activated run every clock ran ≈ 1.5× long (HOP 1 508 ms against ≈ 320). Nothing in the pin's lines says what ran between the landing's end and ⌘F, so the brief's question needs an instrument.

**The instrument — a throwaway probe** (`App/Variorum/VariorumTests/scratchpad/ZZVX1263EscBoundaryProbeTests.swift`, ignored; in both product sets; its source kept as text after the window): the pin's showing 1 and showing 2 with the pin's own waits and order (the settle until `articleLanding == nil`, then the pin's synchronous checks, then `open()` with no await between), its window a subclass logging every `makeFirstResponder` with its caller's frames, its hosting view a subclass logging EVERY layout pass (forced by the turn or run by the run loop) with the article's content height, the clip's top and the realized rows; the landing's start, corrections and END stamped inside their writes (Observation); the story's lines as they appear; at ⌘F the activity and key state; then the settle until the field holds the keyboard (10 s). One `SUMMARY HELD|STARVED|OTHER` line per rep: the hops, the DONE line, ms from the END to ⌘F, the passes between them, the first keyboard move after ⌘F and who made it. Knobs: `TEST_RUNNER_VX1263E_REPS` (5), `TEST_RUNNER_VX1263E_LOADS` ("0"; e.g. "0,8"), `TEST_RUNNER_VX1263E_PERIOD` (16) — the load holds the main thread LOAD ms of every PERIOD inside the test process (usleep, no CPU), stretching the landing's clocks as the whole run did. `TakesFindBoardTests.swift` is unchanged.

## WINDOW PLAN (one window; every leg RUNS prebuilt products — `test-without-building`, no build, no source edit inside the window)

1. **The products.** NEW ARM: code `c792e7467` (every later commit is `notes/` only — `git diff --stat c792e7467 HEAD -- ':!notes'` expected empty) plus the ignored probe, `App/Variorum/DerivedData/vx1260-u3b`, `** TEST BUILD SUCCEEDED **` 11:24, no warning in the touched files. OLD ARM (the behavioural revert above): `App/Variorum/DerivedData/vx1260-u3b-old`, `** TEST BUILD SUCCEEDED **` 11:30. Verified in the built `VariorumTests` binaries: the new arm holds "written down, never counted" and the new premise texts, the old arm neither; both hold the probe and `ActiveHostRecorderTests`.
2. **Preconditions at the GO:** zero Variorum instances by path (`pgrep -lx Variorum`; `pgrep -lf "MacOS/Variorum$"`; the installed app's folder only ever written bracketed); `git status --porcelain` empty; `uptime` and every other `xcodebuild`/`swift-build`/`swift-frontend`; the `.ips` count; Problem Reporter not up; the frontmost app read once (`TERM_PID`); Ambient off (dec5 at the GO).
3. **The command shape** (zsh, from `App/Variorum/`; `W` a fresh session-scratch folder; each leg in its own session — perl `POSIX::setsid` — polled in calls well under three minutes for its last line; after EVERY leg: zero instances by path, the frontmost pid, the new `.ips` count, Problem Reporter, `grep -a '^ACTIVE-HOST|\|^active-host:' <log>`):

```zsh
X=DerivedData/vx1260-u3b/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
XO=DerivedData/vx1260-u3b-old/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
shape=(-only-testing:VariorumTests/ActiveHostRecorderTests -only-testing:VariorumTests/BookcaseMastheadPopoverTests
       -only-testing:VariorumTests/LibraryWhenGridKeysRuleTests -only-testing:VariorumTests/LibraryWhenGridKeysPopoverTests
       -only-testing:VariorumTests/TagColorEscapeTests -only-testing:VariorumTests/TwoWindowMountTests)
road=(-only-testing:VariorumTests/ActiveHostHoldTests -only-testing:VariorumTests/ActiveHostCloseTests)
find=(-only-testing:VariorumTests/TakesFindBoardTests -only-testing:VariorumTests/ZZVX1263EscBoundaryProbeTests)
# activated:  ../../Tools/active-host xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' \
#               -resultBundlePath "$W/<leg>.xcresult" "${sel[@]}" 2>&1 | tee "$W/<leg>.log"; print -r -- "active-host exit: ${pipestatus[1]}"
# normal:     xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' \
#               -resultBundlePath "$W/<leg>.xcresult" "${sel[@]}" "${road[@]}" 2>&1 | tee "$W/<leg>.log"; print -r -- "xcodebuild exit: ${pipestatus[1]}"
# then:       ../../Tools/assert-tests-ran "$W/<leg>.xcresult" "$W/<leg>.log" --expect-at-least <N>
```

`shape` holds 6 + 10 + 5 + 7 + 4 + 3 = 35 tests; with the road's two suites, **39 tests in 8 suites**. `find` with the road: 8 + 1 + 2 + 2 = **13 tests in 4 suites**.

| Leg | Arm · host · selection · knobs | Brings the app forward? | Predicted, before it runs | Minutes |
|---|---|---|---|---|
| **B-old** — red on old, ACTIVE | OLD (`$XO`) · `Tools/active-host` · `shape` · `--expect-at-least 39` | **YES, ≈ 1 min** | "✘ Test run with 39 tests in 8 suites failed … with 14 issues": `LibraryWhenGridKeysPopoverTests`' two premise reds ("premise: the parent is key (or the inactive host has none) — never the popover's own window", `:449`, `:495` — row 3w's text); `TagColorEscapeTests`' four (three on `:233`'s premise, `escapeAddressedToThePopoversOwnWindowAbandonsTheDraft` on its claim — row 3w's); `ActiveHostRecorderTests`: pins 1 (3 issues), 2 (1: `stayedAway.count == 3`, the old verdict has no not-frontmost sentence), 4 (1: the old verdict names no other app) and 5 (2) red, 3 and 6 green; the close RED on the two posted resigns counted ("the app resigned active 2 time(s)"; the record's two `[resigned]` lines while "frontmost: … (this test app)"). Everything else green. `assert-tests-ran` RED (executed 39: passed 28, failed 11) — red on purpose. Medium-high confidence (row 3w showed each red; the short activated slice of session 1 showed the Library pair). | ≈ 1.5 |
| **C1–C3** — the shape, ACTIVE, three fresh launches | NEW (`$X`) · `Tools/active-host` · `shape` · `--expect-at-least 39` | **YES, ≈ 1 min each** | "✔ Test run with 39 tests in 8 suites passed"; `assert-tests-ran` GREEN, executed 39; the close: "2 event(s): 0 resign(s), 0 other app(s) took the front, 2 posted resign(s) not counted; active now: true; frontmost: … (this test app); … verdict: held the front", its two `CLOSE RECORD … [postedResign]` lines at the Bookcase and TwoWindowMount posts. MEDIUM confidence for the premise suites' CLAIMS in an active host — never run there before: `TagColorEscapeTests.escapeAbandonsTheHeldDraft` (does the colour panel take key when the well activates?) and the own-window test (does the popover's window become key?) are the two most likely to fail; each would fail BY NAME, naming the key window. | ≈ 4 |
| **D1–D3** — the shape, NORMAL host, three fresh launches | NEW (`$X`) · plain `xcodebuild` · `shape` + `road` · `--expect-at-least 39` | no | "✔ Test run with 39 tests in 8 suites passed"; zero `ACTIVE-HOST|` lines; the frontmost app `TERM_PID` throughout. High confidence (the changed lines are no-ops for key status in an inactive host). | ≈ 3 |
| **E1–E3** — F-1260-5's measurement, ACTIVE, three fresh launches | NEW (`$X`) · `TEST_RUNNER_VX1263E_REPS=5 TEST_RUNNER_VX1263E_LOADS=0,8 ../../Tools/active-host …` · `find` · `--expect-at-least 13` | **YES, ≈ 2–3.5 min each** | `TakesFindBoardTests`: the boundary pin HELD with its known issue (`ringHoldsIt`) and the forced test's known issue recorded — as in session 1's leg B (medium-high; the pin's starve in row 3w came an hour into a whole run). The probe: load 0 — HELD in all five (medium). Load 8 (the clocks stretched toward row 3w's) — NO PREDICTION: this is the reading. Every rep's `SUMMARY` line says HELD or STARVED, ms from the landing's END to ⌘F, the passes between, and the first keyboard move after ⌘F with its frames. If all held: "Test run with 13 tests in 4 suites passed … with 2 known issues". A starved boundary pin or probe rep is recorded and NOT fixed (the brief: the architect rules). | ≈ 6–10 |
| **F** — the probe's control, NORMAL host, one launch | NEW · `TEST_RUNNER_VX1263E_REPS=5 TEST_RUNNER_VX1263E_LOADS=0,8 xcodebuild …` · `-only-testing:VariorumTests/ZZVX1263EscBoundaryProbeTests` · `--expect-at-least 1` | no | The same reps inactive: HELD in all ten (medium) — the inactive whole run held the pin; if load 8 starves here too, the starve is not the active app's. | ≈ 2–3 |
| **G** — a REAL resign still fails the close, ACTIVE | NEW · `../../Tools/active-host …` · `-only-testing:VariorumTests/TakesFindBoardTests` · `--expect-at-least 12`; once `^ACTIVE-HOST|HOLD ACTIVE` shows, about 3 s later: `../../Tools/WalkKit/guard.sh --author` and ONLY if it exits 0, `osascript -e "tell application \"System Events\" to set frontmost of (first application process whose unix id is $TERM_PID) to true"` once | **YES, ≈ 1 min**, then the front returned to the terminal mid-run | `EVENT … another app became active: pid TERM_PID …` and `EVENT … this app resigned active (active at the notification: false); frontmost: pid TERM_PID …`; the close RED with four sentences — "resigned active 1 time(s)", "another app took the front 1 time(s)", "not active at the close", "not frontmost at the close"; `active-host exit` 65 (the act itself made and read back). The resign read REAL is the one fact a pin cannot feed (medium-high: AppKit posts didResignActive after the app stopped being active). `TakesFindBoardTests`' own verdicts after the take-back are read, not judged. | ≈ 1.5 |

4. **Order:** B-old, C1–C3, D1–D3, E1–E3, F, G — ≈ 20–25 minutes of legs, ≈ 30–35 with the checks; a claim of **40 minutes** covers it. **QUIET:** preferred for E and F (their timings are the reading; every rep carries its own ms and the leg records `uptime`'s load), not required for the rest.
5. **The legs that take the screen and the keyboard:** B-old, C1–C3, E1–E3, G. The script runs the author guard before every act; G's take-back runs it again first. A non-zero guard is final: the leg stops, the claim is released, the guard's words come back as they are.
6. **At the end:** zero instances by path; `git status --porcelain` empty; the new `.ips` count; Problem Reporter not up; the terminal frontmost; `Tools/stage release --who vx-1260`; one result line per leg quoting the run's own line. After the window, no stage: the probe's source kept as text, the probe deleted, the final `build-for-testing` into `DerivedData/vx1260-u3b` at the final SHA, `vx1260-u3b-old` deleted (mine, throwaway).

## WINDOW 2, RESULT LINES (claim `vx-1260`, 11:34:33 → released 11:46:05 on 2026-12-06; the coordinator's GO for 40 minutes)

Pre-checks 11:34: zero instances by path, `git status --porcelain` empty, `git diff --stat c792e7467 HEAD -- ':!notes'` empty, no other build, zero Variorum `.ips`, no Problem Reporter, the terminal frontmost (pid 2008, ghostty), load 2.41 / 8.39 / 8.51. After EVERY leg: zero instances by path, the terminal frontmost, zero new Variorum `.ips`, no Problem Reporter. At the end the tree clean.

| Leg | 1-min load at start | The run's own line | `assert-tests-ran` | Against the prediction |
|---|---|---|---|---|
| B-old (OLD arm, active) | 2.60 | "✘ Test run with 39 tests in 8 suites failed after 20.214 seconds with 14 issues." | RED — executed 39 (passed 28, failed 11) | AS PREDICTED, every red named: the two Library premises (`:449`, `:495`), TagColor ×4 (`:233` ×3, `:322`), recorder pins 1 (3 issues), 2, 4, 5 (2), and the close on the two posts counted ("the app resigned active 2 time(s)", both "frontmost: … (this test app)", "active at the notification: true") |
| C1 (active) | 3.39 | "✘ Test run with 39 tests in 8 suites failed after 22.300 seconds with 1 issue." | RED — executed 39 (passed 38, failed 1) | NOT as predicted in one test: `TagColorEscapeTests.escapeAddressedToThePopoversOwnWindowAbandonsTheDraft` failed its NEW premise (`:330`): "the popover is key (or the inactive host has none); the key window is NSWindow#165215(key=true visible=true) and the app is active" — `makeKey()` on the popover's window left the door's window key. Every other test green, the three other TagColor tests and both Library tests among them; the close "2 posted resign(s) not counted … verdict: held the front" |
| C2 (active) | 3.16 | "✘ Test run with 39 tests in 8 suites failed after 22.184 seconds with 1 issue." | RED — 38 / 1 | the same one test, the same words (NSWindow#165260) |
| C3 (active) | 2.87 | "✘ Test run with 39 tests in 8 suites failed after 22.677 seconds with 1 issue." | RED — 38 / 1 | the same |
| D1 (normal) | 2.56 | "✔ Test run with 39 tests in 8 suites passed after 22.164 seconds." | GREEN — 39 | as predicted, zero `ACTIVE-HOST|` lines |
| D2 (normal) | 2.72 | "✔ Test run with 39 tests in 8 suites passed after 22.593 seconds." | GREEN — 39 | as predicted |
| D3 (normal) | 3.10 | "✔ Test run with 39 tests in 8 suites passed after 22.268 seconds." | GREEN — 39 | as predicted |
| E1 (active; probe 5 reps × loads 0, 8) | 2.74 | "━ Test run with 13 tests in 4 suites passed after 55.457 seconds with 2 known issues." | GREEN — 13 (passed 11, expected failures 2) | the boundary pin HELD (its `ringHoldsIt` known issue) and the forced test recorded its own; the probe: load 0 held 5/5, **load 8 held 3/5, STARVED 2/5** |
| E2 (active) | 1.83 | "━ Test run with 13 tests in 4 suites passed after 35.965 seconds with 2 known issues." | GREEN — 13 | boundary pin HELD; probe load 0 5/5, load 8 5/5 held |
| E3 (active) | 2.26 | "━ Test run with 13 tests in 4 suites passed after 35.769 seconds with 2 known issues." | GREEN — 13 | boundary pin HELD; probe load 0 5/5, load 8 5/5 held |
| F (normal; the probe alone) | 2.37 | "✔ Test run with 1 test in 1 suite passed after 26.056 seconds." | GREEN — 1 | the probe inactive: load 0 5/5, load 8 5/5 held |
| G (active; front taken back) | 2.55 | "✘ Test run with 12 tests in 3 suites failed after 9.613 seconds with 6 issues (including 2 known issues)." | RED — executed 12 (passed 9, failed 1, expected failures 2) | AS PREDICTED: guard "GUARD OK (author: idle 23173s)", the take-back once at 11:45:37; "EVENT 11:45:38.067 this app resigned active (active at the notification: false); frontmost: pid 2008 com.mitchellh.ghostty" and "EVENT 11:45:38.068 another app became active: pid 2008 …"; the close RED with four sentences (resigned 1, another app took the front 1, not active, not frontmost); `active-host exit: 65` |

**The two starved probe reps (E1, load 8, MEASURED):** both after the landing had ENDED — "DONE: settled at top=0.0 after 2 hops, 1086 ms" (HOP 2 at 768 ms) and "… 1113 ms" (HOP 2 at 792 ms); ⌘F 31 and 27 ms after the end, no layout pass of the board between the end and ⌘F; 55 and 54 ms after ⌘F SwiftUI's focus bridge (`FocusBridge.moveFocus(to:designatedPlatformResponder:)`, inside `NSHostingView.layout`'s update) made **block 30's READ pane** first responder, the field never holding it; `active=true`, the window key. The 28 held reps of E: the same call asked for the field editor 52–65 ms after ⌘F. Their per-rep table and what separates the two starved from the held is the next record piece.

## THE TWO STARVED REPS, READ (window 2, E1 at load 8 — MEASURED from the probe's lines)

Every rep of E and F: ⌘F came 27–70 ms after the landing's END (DONE at 1,019–1,113 ms on the landing's clock, HOP 2 at 725–800 ms), and the column's content was 3,745 at ⌘F; in the first layout pass after ⌘F it re-estimated to 3,741 and then 3,747. The two starved reps differ from the held ones in ONE thing the lines show — **where the bar's focus request was carried out:**
- **Held (all 38 others; e.g. E1 load 0 rep 1, ⌘F 27 ms after the end, no pass between):** the turn's forced layout ran its passes to the end (`PASS forced content=3741` at F+14 and F+16), and only after them the field took the keyboard (KVO `AppKitTextField`, then its field editor, F+17–18); the `makeFirstResponder` frames: `FocusBridge.moveFocus` → the field's `becomeFirstResponder`.
- **Starved (load 8 reps 4 and 5; ⌘F 31 and 27 ms after the end, no pass between):** the focus move happened INSIDE the first forced pass after ⌘F — the KVO line (block 30's READ pane) at F+17 came before that pass returned (its `PASS forced content=3741` printed at F+60: one pass ≈ 43 ms long), and the frames read `VX1263EHosting.layout` → `NSHostingView.layout` → `ViewGraphRootValueUpdater.render` → `UpdateGroup.dispatchActions` → `FocusBridge.moveFocus(to:designatedPlatformResponder:)` → `makeFirstResponder(block 30's READ pane)`. Nothing moved the keyboard again in 10 s (186–187 turns).

**The reading (READING, not traced through SwiftUI):** the same as INV-701 §9.1's — the misroute follows when the update that inserts the bar ALSO re-lays out the article column (here its re-estimate 3,745 → 3,741), so the focus item is resolved against a platform-view mapping that pass is changing. The landing's correction was one road to that coincidence; window 2 shows the landing's end is another, and in-process load (and an active app — 0 of 10 inactive, same loads) makes the coincidence reachable. The block is 30 again (row 3w's whole run: block 32). For VX-1293: its fix must hold for a column pass coinciding with the bar's insertion whatever caused the pass, not only the landing's late correction.

## A-1260-8 AND A-1260-9, AS BUILT (this commit; window 3 PENDING)

- **A-1260-8 — the one bounded attempt** (`TagColorEscapeTests.escapeAddressedToThePopoversOwnWindowAbandonsTheDraft`): the popover's hex field made first responder in the popover's window, then `makeKeyAndOrderFront(nil)` on that window — the order her click takes — then the same plain premise, its words now adding the popover window's `canBecomeKey` and first responder so a failure says why. No pointer injection. If window 3 shows the premise still unmet in an active host, the follow-up is the trait the ruling names (`.disabled(if: ActiveHostRoad.requested, "<reason>")`, the test then running only in the normal-host pass), ruled by the orchestrator at once; not built now.
- **A-1260-9 — the boundary pin's precondition** (`TakesFindBoardTests.swift`, the only change in that file): a `ResponderTrail` from just before ⌘F (no await added before `open()`); after the bound, the new shared helper `expectTheFieldTookTheKeyboardOrTheTracedMisroute(fieldTook:holder:movesSinceCommandF:)` — the field took it → the pin goes on; else, PLAIN: the state is the traced misroute (a READ pane holds the keyboard, no live pane and never the field's editor since ⌘F), any other state failing by name ("… a third state: the keyboard: …; its moves since ⌘F: …"); in the misroute, an INTERMITTENT known issue naming VX-1293 wraps only "the find field took the keyboard after ⌘F", and the pin ends there. `KeyboardHolder` and `keyboardHolder(_:in:hosting:blocks:)` lose `private` so a probe reads the very lines. H-4: on every run where the field takes the keyboard (all 3 + 28 + 10 measured alone) the pin checks all it checked before; in the misroute rep it no longer stages the Esc boundary — that rep says so by its known issue, and the boundary is held on every other run.
- **The forced states** — a throwaway probe (`ZZVX1263MisrouteBadSetupProbeTests`) calling the shared helper with each state a bound that expired can meet, beside the OLD precondition. Predicted: the field's editor at the bound, a live pane at the bound, and a read pane reached through a live pane each FAIL BY NAME ("a third state"), no known issue; the traced misroute records the known issue only; "the field took it" records nothing; the old precondition fails both states it is given alike.

## PIECE 5 — the shape's evidence, the proposed gate line, the background list (for her, H-5; this run changes no skill)

**The evidence (MEASURED, this unit):** the measuring run (row 3w) ran the whole target activated for an hour, the front held throughout; its eight reds were five causes, each now handled — the rigs' key state (five of the six premise reds: C1–C3 38/39, D1–D3 39/39, the sixth A-1260-8); the synthetic resigns (written down, never counted: C1–C3's closes "held the front" with the two posts listed; a real resign still fails by name: G); the selector shrink (refused, 40 pins); and the Esc boundary pin's starve, which is the app's own bug in an active app (F-1260-2, F-1260-5; A-1260-9). The activated shape found what the background app hides: the find bar's lost keyboard is real with the window key, and not confined to the moment after a landing correction.

**The proposed gate line (the Mac target; from `App/Variorum/`, on prebuilt products):**
```zsh
X=DerivedData/<gate>/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
# 1 — the whole target, ACTIVATED (holds the screen and the keyboard for the run; nobody at the machine)
R=<fresh>.xcresult; LOG=<fresh>.log
../../Tools/active-host xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' \
  -resultBundlePath "$R" 2>&1 | tee "$LOG"
print -r -- "active-host exit: ${pipestatus[1]}"
../../Tools/assert-tests-ran "$R" "$LOG" --expect-at-least <the floor>
grep -a '^ACTIVE-HOST|\|^active-host:' "$LOG"
# 2 — the background pass, the NORMAL host, the background list (A-1260-4)
R2=<fresh>.xcresult; LOG2=<fresh>.log
xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' -resultBundlePath "$R2" \
  "${background[@]}" 2>&1 | tee "$LOG2"
print -r -- "xcodebuild exit: ${pipestatus[1]}"
../../Tools/assert-tests-ran "$R2" "$LOG2" --expect-at-least <the list's count>
```
**How a gate reads it:** the verdict is `assert-tests-ran`'s and the run's own line, as ever, under her four gate-rule lines. The activated leg counts as activated only when its close reads "verdict: held the front" — the script's lines show the act made and read back (`brought pid N forward …; the frontmost pid is now N`), the hold's `HOLD ACTIVE`, and the close's `CLOSE … verdict: held the front`; posted resigns appear in the close's record as `[postedResign]` and are never counted. A close that fails (a real resign, another app in front, not active or not frontmost at the end) is a RED by name and the run is not an activated verdict — re-run it, never call it green. A refusal (`active-host: REFUSED (80–89)`) means no act: the run's hold fails by name after 60 s. No `-only-testing` naming the whole target on the activated line (refused, code 80). The floor: the normal whole-target floor plus the road's suites (the hold, the recorder pins, the close — 2 + 6 + 2 tests on this tree), minus any test the background trait skips in the activated leg.

**The background-pass list:** EMPTY unless window 3 shows A-1260-8's attempt cannot make the popover key in an active host; then ONE test, `TagColorEscapeTests.escapeAddressedToThePopoversOwnWindowAbandonsTheDraft` (selected by its suite, `background=(-only-testing:VariorumTests/TagColorEscapeTests)`), skipped in the activated leg by its trait and run in the normal host. Every other test of the target runs activated.

**Against (her cost, said plainly):** the activated leg holds the Pro's screen and keyboard for the whole run; the author guard is read once, at the act; a touch mid-run fails the close by name (G) — the same "nobody at the machine" the pointer-injection suites already need.

## WINDOW 3 PLAN (one short window; every leg RUNS prebuilt products — `test-without-building`; QUIET not needed)

1. **The products.** Code at this commit's parent tree plus the ignored probe `ZZVX1263MisrouteBadSetupProbeTests.swift`, `App/Variorum/DerivedData/vx1260-u3b`, `** TEST BUILD SUCCEEDED **` 11:53, no warning in the touched files; the built `VariorumTests` binary holds the new texts ("after the landing had ended", "canBecomeKey", "ZZVX1263BAD") and not the window-2 probe ("VX1263E|" absent). `X=DerivedData/vx1260-u3b/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`; `road=(-only-testing:VariorumTests/ActiveHostHoldTests -only-testing:VariorumTests/ActiveHostCloseTests)`.
2. **Preconditions and after every leg:** as window 2 (instances by path, tree clean, `uptime`, other builds, `.ips`, Problem Reporter, `TERM_PID`, the frontmost pid after each leg).

| Leg | Selection (TYPE names) · host | Front? | Predicted | Min |
|---|---|---|---|---|
| TA1–TA3 | `(-only-testing:VariorumTests/TagColorEscapeTests)` · `Tools/active-host` (the road added) · `--expect-at-least 8` | **YES** ≈ 40 s each | the three live-address tests pass (as C1–C3); `escapeAddressedToThePopoversOwnWindowAbandonsTheDraft` — THE READING: passes if the field-first, `makeKeyAndOrderFront` road makes the popover key, else fails its premise by name with `canBecomeKey=` and the key window named; the close "verdict: held the front" | ≈ 2.5 |
| TN1 | the same + `road` · normal host · `--expect-at-least 8` | no | "✔ Test run with 8 tests in 3 suites passed" (as D1–D3) | ≈ 0.7 |
| FA1–FA3 | `(-only-testing:VariorumTests/TakesFindBoardTests)` · `Tools/active-host` · `--expect-at-least 12` | **YES** ≈ 40 s each | "Test run with 12 tests in 3 suites passed … with 2 known issues" (the boundary held, as E1–E3: the boundary's `ringHoldsIt` + the forced test's); with 3 known issues if the misroute happens, the third "VX-1293: … after the landing had ended" and the boundary NOT recorded in that launch (the pin ended); any "a third state" line is a red by name | ≈ 2.5 |
| FN1 | the same + `road` · normal host · `--expect-at-least 12` | no | "… 12 tests in 3 suites passed … with 2 known issues" | ≈ 0.7 |
| BAD | `(-only-testing:VariorumTests/ZZVX1263MisrouteBadSetupProbeTests)` · normal host · `--expect-at-least 7` | no | RED on purpose: "✘ Test run with 7 tests in 1 suite failed … with 6 issues (including 1 known issue)" — `newBranchOnTheFieldsEditorAtTheBound`, `newBranchOnALivePaneAtTheBound`, `newBranchOnAReadPaneReachedThroughALivePane` each FAILED by "a third state" (no known issue); `newBranchOnTheTracedMisroute` PASSED with its one known issue; `newBranchWhenTheFieldTookIt` PASSED, nothing recorded; `oldPreconditionOnTheFieldsEditorAtTheBound` and `oldPreconditionOnTheTracedMisroute` each FAILED alike by "precondition: the field took the keyboard" (the old line could not tell them apart) | ≈ 0.7 |

3. **Order and length:** TA1–TA3, TN1, FA1–FA3, FN1, BAD — ≈ 7 minutes of legs, ≈ 12 with the checks; a claim of **20 minutes** covers it. The legs that take the screen and the keyboard: TA1–TA3, FA1–FA3; the author guard before every act is final.
4. **After the window (no stage):** the probe's source kept as text, the probe deleted; if A-1260-8's attempt failed, the trait the orchestrator rules; the final `build-for-testing` in `DerivedData/vx1260-u3b` (no probe symbol), its SHA here; the unit's report.
