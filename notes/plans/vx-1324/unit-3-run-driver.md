# VX-1324 UNIT 3 — the run driver: one hosted run, its files written, a hang after the verdict stopped and said, its claim released (VX-1313, VX-1315, VX-1332's third point)

**NOT DONE (first line, kept current):** pieces 0–2 are done and piece 3's cases are written and green on the script (34 of 34); NOT yet done: the mutants' red run (each rule taken out of a copy), the help text (piece 4), the window plan (piece 5) and the close. Nothing has run on the stage and nothing will in this session.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 3 BRIEF; its BINDING PRINCIPLES, A-1324-7 (the diagnostics option), A-1324-10 (this unit's charter and its limits), A-1324-13 (why it runs now), the review foci and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **The real stage (`~/.variorum`):** never claimed, renewed or released by this session; every pin that runs `Tools/stage` runs it under a throwaway `HOME` of its own. **A QUIET is on:** no `xcodebuild`, `swift build` or `swift test` runs in this session; the pins are shell cases over PATH shims.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading, myself: CLAUDE.md and its canon; the plan whole; `notes/SessionResiliencyProtocol.md`; the eleven kept throwaways whole (`vx-1261/probes/u1-leg`, `u2-leg`, `u2b-leg`, `u2b-w1`, `u2b-w2`, `u3-leg`, `u3-w1`, `u5-leg`, `u5-window`, `r1fix-w`; `vx-1324/probes/u1-w1`); `Tools/active-host` and `Tools/active-host-pins.zsh` whole; `Tools/assert-tests-ran` whole; `Tools/stage` whole; VX-1313's sighting (`vx-1261/unit-4-phone.md`, "Outside the run line", and its kept files, READ ONLY: `meta.txt`, `assert.txt`, the log's head and tail, the sample's header and stack); `notes/KnownFlakes.md`'s last section | DONE |
| 1 | Piece 1 — what the throwaways share, and what the driver does about each | DONE (this commit) |
| 2 | Piece 2 — the script, `Tools/hosted-run` | DONE (this commit) — `zsh -n` clean, executable |
| 3 | Piece 3 — its pins, `Tools/hosted-run-pins.zsh`, each case red on a copy missing its rule | IN-PROGRESS — the 34 cases written and green on the script (`hosted-run pins: 0 failing of 34`); **REMAINS: the `--mutants` run (each rule taken out of a copy: its cases must go red) and its record** |
| 4 | Piece 4 — the convention text `Tools/assert-tests-ran --help` prints | NOT-STARTED |
| 5 | Piece 5 — the WINDOW PLAN for the driver's stage evidence | NOT-STARTED |
| 6 | Close: `zsh -n` clean, both scripts executable, the fence re-checked, nothing outside `Tools/` and this record | NOT-STARTED |

## THE FENCE (A-1324-4)

Before the first edit (2026-12-13, after `git fetch origin`): `git diff --name-only origin/main...origin/<branch>` for `vx-1170-takes-compare-follow-ups`, `vx-1186-tag-fold` and `vx-1232-lanes-tags-polish-2` — none changes a file under `Tools/`. No tag-delete build branch exists on origin. **YIELDED: none.**

## PIECE 1 — WHAT THE THROWAWAYS SHARE (TRACED: each kept driver read whole)

The leg runners are `u1-leg`, `u2-leg`, `u2b-leg`, `u3-leg` (unit 2's second runner with one line changed), `u5-leg` and `u1-w1`'s `leg()`; the window drivers (`u2b-w1`, `u2b-w2`, `u3-w1`, `u5-window`, `r1fix-w`) call a leg runner once per leg. Two more drivers ran and are not kept as text; what they did is read off their kept output: the VX-1260 phone gate's runner (`vx1260-evidence/gate/phone/meta.txt`: start, `uptime`, the device and the tree, the command's exit, end, `uptime`, the verdict's exit) and VX-1261's whole-run runner (`vx1261-evidence/gate-normal/meta.txt`, which ends "STAGE RELEASED (was 'vx-1261')").

| What a kept driver does | Which did it | What the driver does about it |
|---|---|---|
| Runs ONE hosted command: `xcodebuild test-without-building -xctestrun <products> -destination …`, the suites as `-only-testing` built from TYPE names | every leg runner; every window driver through one | Takes the command WHOLE after `--`, as typed; it builds no names (the caller's zsh array stays the caller's, counted by the caller) |
| Its output to `LEG.log` (out and errors together); the bundle at `LEG.xcresult`, a fresh path | every leg runner | `console.log` and `result.xcresult` in the evidence folder; the driver adds `-resultBundlePath` itself and refuses a command that sets its own, so the bundle is always fresh and always where the result file says |
| Meta at the start: the time, `uptime`, the types and their count, the knobs and extra arguments, other builds running, the crash-report count | every leg runner (the tree from `u2b-leg` on; Variorum instances from `u2-leg` on; millisecond stamps in `u5-leg`; the destination in `u1-w1`) | `meta.txt`'s first half holds all of these, the tree's SHA and whether it is clean, the products named by the command, the destination, every `TEST_RUNNER_*` knob in its environment, and a free `--note` for what the products are |
| Other builds found by `pgrep -fl 'xcodebuild\|swift-build\|swift-frontend'` | every leg runner | By executable NAME, not by command-line pattern — a pattern matches the driver's own command line, which holds the word xcodebuild |
| Meta at the end: the command's exit, the time, `uptime`, Variorum instances, the crash-report count, Problem Reporter, the run's own line, xcodebuild's "Testing started completed" seconds, restarts | every leg runner (`u1-w1` adds the suites started) | `meta.txt`'s second half holds all of these, and the names against the suites the log shows started |
| Crash reports counted as `Variorum-*.ips` by NAME, at both ends | `u1-leg` … `u5-leg` | Counted by TIME from a marker the driver writes at the start, `Retired/` included (`u1-w1`'s road): a count by name misses a report of another name, and a report the system retires mid-run |
| `Tools/assert-tests-ran <bundle> <log> --expect-at-least N` into `LEG.assert`, its exit beside it | every leg runner | The same reading, into `result.txt` with its exit; `--expect-at-least` is REQUIRED (the driver refuses to start without it); the driver's own exit IS the verdict, never the command's |
| A done file for a poller (`LEG.done`, `W1.alldone`) | every leg runner and window driver | `result.txt` is written LAST and whole (a temporary file, then a rename): its presence means the driver has finished |
| The run through `Tools/active-host` when asked (`ACTIVE=1` in the knob list) | `u2b-leg`, `u3-leg` | Composes by one word: `… -- ../../Tools/active-host xcodebuild …` (PIECE 2 says which process it may stop then) |
| The verdict line watched, and xcodebuild sampled and stopped by its own PID once it sat 60 s after the verdict (VX-1313) | `u1-w1` only — the first throwaway after the sighting | Yes, with a stated grace and an IDLE test (no CPU, no new output) so a working command is never stopped; sampled, stopped, and said by name |
| `-collect-test-diagnostics never` on every leg | `u1-w1` (by hand, as A-1324-7 allows until this unit lands) | Added on `--targeted`; refused on `--whole` (VX-1315) |
| The claim released at the end | VX-1261's whole-run runner (not kept as text) | `--claim <name>`: checked held at the start, released on every way out after the run starts, never with `--force` |
| A window refuses a folder that already holds one (`REFUSE: $W already holds a window`) | `u5-window` | Refuses an evidence folder that already holds a run |
| Answers a probe's HOLD and SAMPLE lines (`vmmap`, `leaks`, `sample`) mid-run | `u2-leg` only | Stays out: one window's need |
| Two legs at once; the Debug defaults and the container snapshotted between legs; the disk and a footprint sampled through a whole run | `u5-window`; VX-1261's whole-run runner | Stays out: one window's need each (VX-1320's defaults count is unit 5's) |
| `cd ~/dev/<worktree>/App/Variorum` hard-coded, products and evidence paths fixed in the script | every throwaway | Runs in the caller's folder; its only path of its own is the evidence folder it is given |

## PIECE 2 — THE SCRIPT

**Written: `Tools/hosted-run`** (its header is its help: `Tools/hosted-run --help`). The design it was written to, kept:

- **Name: `Tools/hosted-run`.** It runs one HOSTED test command (an `xcodebuild` test that needs the stage); it reads beside `Tools/active-host` and `Tools/assert-tests-ran`, the two it composes with. "Driver" is the plan's word for it; as a file name it would read like the window drivers, which run many legs, where this runs one.
- **Usage:** `Tools/hosted-run (--targeted | --whole) --evidence <folder> --expect-at-least <N> [--claim <name>] [--note <text>] [--grace <seconds>] [--poll <seconds>] -- <command…>`, the command `xcodebuild test|test-without-building …` or `…/active-host [--app <path>] [--] xcodebuild …`. Knobs ride its environment (`TEST_RUNNER_X=1 Tools/hosted-run …`), recorded in the meta.
- **Refusals before anything starts**, each with its own exit and nothing run: 70 usage (`--expect-at-least` missing or not a whole number ≥ 1, neither or both modes, no command, not an xcodebuild test command, a command that sets its own `-resultBundlePath`); 71 the evidence folder already holds a run; 72 the mode's rule (a whole run naming suites or carrying `-collect-test-diagnostics`; a targeted run naming none, or carrying the option with another value); 73 the stage not held under the claim name given. A refusal releases nothing: no run started, so the caller keeps its GO and corrects the command.
- **The hang (VX-1313):** once the run's verdict line is in the log, the driver watches the xcodebuild it started for a grace (default 120 s): a poll in which the log grew or the xcodebuild's process tree used CPU restarts the clock. A full grace of nothing: sample it into the evidence folder, re-check it is still the same process and still silent, stop it (TERM; KILL if it is still there a grace later), say so by name; the verdict is read from the console log. A command still working is never stopped; a command that exits by itself is never signalled; a command that never prints a verdict is never stopped by this rule.
- **Which process it may stop:** only one in its own process tree — the xcodebuild it started (its own child), or, with `Tools/active-host` between them, the one xcodebuild under its own child (a stop of `active-host` alone would leave xcodebuild running orphaned). Found by walking the tree from its child, never by name across the machine; exactly one, or nothing is stopped.
- **The claim:** given `--claim <name>`, the stage must be held under that name at the start (`Tools/stage status`'s own words) or it refuses (73); it releases that name (`Tools/stage release --who <name>`, never `--force`) the moment the run has ended — after a pass, a fail, a stopped hang, or being told to stop (INT, TERM, HUP: it stops its own run first, then releases) — and the result file says what the release answered. Without a name it touches the stage not at all. `--claim` is for a run that is the claim's last stage act; a leg followed by more stage acts (a simulator to delete, another leg) runs without it and its caller releases.
- **Exit:** the verdict (`Tools/assert-tests-ran`'s 0–4) when the run ran; 128+n when it was told to stop; 70–73 for the refusals.
