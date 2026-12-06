# VX-1260 UNIT 3, FIRST SESSION — the road as a tool (VX-1263)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** the hold, the close, the script and its pins are built; the script's pins green headless (34 of 34) and each of its checks shown load-bearing by a mutant; NOT done: the final products' build, the WINDOW PLAN, any hosted run of any kind (the window waits for the orchestrator's GO); no product file, scheme, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, UNIT 3 BRIEF, FIRST SESSION; A-1260-4 says what the road is for; review focus 5 is about the script. Test code and `Tools/` only (A-1260-5). Evidence classes on every claim: **TRACED** (code, hop by hop) · **MEASURED** (a named run) · **READING** (not yet proven) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; `inv-front.md` whole; the sitting record's THE WINDOW `front-` rows, "What the activation legs show", "What the activated slice shows"; the probes `AAAZZFrontHold.swift.txt`, `ZZFrontProbeTests.swift.txt`; `Tools/WalkKit/guard.sh`, `keys.sh`, `click.sh`, both pins under `Tools/WalkKit/pins/`; `Tools/assert-tests-ran --help`; `Tools/stage`'s header; `AppBootstrap`'s `hostingTests` launch and the app delegate's became-active hook, read only; unit 1's record on the forced Esc test and its knob) | DONE |
| 2 | The suite-order fact, measured on the kept whole-Mac log | DONE (this commit) — below |
| 3 | The hold (`AAAActiveHostHoldTests.swift`, the first suite) and its order pin | WRITTEN, COMPILES (this commit; `** TEST BUILD SUCCEEDED **` 07:37 in `DerivedData/vx1260-u3`, no warning in the file) — hosted behaviour PENDING the window |
| 4 | The close (`zzzActiveHostCloseTests.swift`, the last suite) and its order pin | WRITTEN, COMPILES (this commit; same build, no warning in the file) — hosted behaviour PENDING the window |
| 5 | The script `Tools/active-host` (the outside act, wrapping the test command) | DONE (this commit) — headless only; its first real act PENDING the window |
| 6 | The script's pins `Tools/active-host-pins.zsh` (headless, every fact through a seam) | DONE (this commit) — 34 of 34 PASS; 14 one-check mutants each FAIL their own cases (THE PINS below) |
| 7 | The products: `build-for-testing` in `DerivedData/vx1260-u3` | NOT STARTED |
| 8 | The WINDOW PLAN, then READY | NOT STARTED |
| 9 | The window, read | NOT STARTED — waits for the orchestrator's GO |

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
