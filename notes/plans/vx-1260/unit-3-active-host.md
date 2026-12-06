# VX-1260 UNIT 3, FIRST SESSION — the road as a tool (VX-1263)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** the hold and the close are written and compile; the script and its pins are not committed yet; no hosted run of any kind; no product file, scheme, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, UNIT 3 BRIEF, FIRST SESSION; A-1260-4 says what the road is for; review focus 5 is about the script. Test code and `Tools/` only (A-1260-5). Evidence classes on every claim: **TRACED** (code, hop by hop) · **MEASURED** (a named run) · **READING** (not yet proven) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; `inv-front.md` whole; the sitting record's THE WINDOW `front-` rows, "What the activation legs show", "What the activated slice shows"; the probes `AAAZZFrontHold.swift.txt`, `ZZFrontProbeTests.swift.txt`; `Tools/WalkKit/guard.sh`, `keys.sh`, `click.sh`, both pins under `Tools/WalkKit/pins/`; `Tools/assert-tests-ran --help`; `Tools/stage`'s header; `AppBootstrap`'s `hostingTests` launch and the app delegate's became-active hook, read only; unit 1's record on the forced Esc test and its knob) | DONE |
| 2 | The suite-order fact, measured on the kept whole-Mac log | DONE (this commit) — below |
| 3 | The hold (`AAAActiveHostHoldTests.swift`, the first suite) and its order pin | WRITTEN, COMPILES (this commit; `** TEST BUILD SUCCEEDED **` 07:37 in `DerivedData/vx1260-u3`, no warning in the file) — hosted behaviour PENDING the window |
| 4 | The close (`zzzActiveHostCloseTests.swift`, the last suite) and its order pin | WRITTEN, COMPILES (this commit; same build, no warning in the file) — hosted behaviour PENDING the window |
| 5 | The script `Tools/active-host` (the outside act, wrapping the test command) | IN-PROGRESS — written in the tree, not committed; its pins next |
| 6 | The script's pins `Tools/active-host-pins.zsh` (headless, every fact through a seam) | NOT STARTED |
| 7 | The products: `build-for-testing` in `DerivedData/vx1260-u3` | NOT STARTED |
| 8 | The WINDOW PLAN, then READY | NOT STARTED |
| 9 | The window, read | NOT STARTED — waits for the orchestrator's GO |

## THE SUITE-ORDER FACT (MEASURED)

A serial hosted run (the scheme marks `VariorumTests` `parallelizable = "NO"`) runs its suites in the byte order of their source FILE NAMES — the directory does not count, case does (upper before lower), and suites within one file run in line order. Read on the kept whole-Mac log of this run's units 1 and 2 (`App/Variorum/DerivedData/vx1260-evidence/whole-1/whole-1.log`, gitignored, local): every `◇ Suite "…" started.` line mapped to the one file whose `@Suite("…")` carries that name — 1,190 of 1,196 suite starts mapped (6 carry no literal name), **zero out of file-name order**; the first is `AddToBookMintTests.swift`'s suite, the last `WriteWordCountFlipTests.swift`'s. The two telling cases: `Protection/CopyCountsAndRestoreListTests.swift`'s suite runs between `ContextBarShapeTests.swift`'s and `CopyDoorFlushTests.swift`'s (by its name, not by its folder), and `AppMarkTests` → `AppMenuServicesTests` → `AppearanceChoiceTests` (byte order, not case-folded). The same rule INV-FRONT's activated slice used (`AAAZZFrontHold.swift` ran first, `WindowsTests.swift`'s two suites after `VX347CommitLeavesMountTests.swift`'s).

So the hold's file is `AAAActiveHostHoldTests.swift` (before `AddToBookMintTests.swift`) and the close's `zzzActiveHostCloseTests.swift` (lower-case, so after every upper-case name, the `ZZ…` throwaway probes included). Each suite carries a pin that fails, naming the file, the day another source file of the target sorts before the hold or after the close.
