# VX-1260 — the final comment pass over every file the run touched (LIVE STATUS row 6)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** nothing the brief owes is left: the pass, its proof and the three builds are done (final code `bd385ecf9` — `9c9a99eeb` plus the VX-1312 pointer correction; the products below). NOT run, and not owed: any hosted run, the ladder, the gate. No product file, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord, Linear or `Tools/WalkKit/README.md` touched; no hosted run of any kind.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, COMMENT PASS BRIEF. The rule is CLAUDE.md's "Comments in code" (VX-1141). Comments only: no behaviour change of any kind.

**The pre-pass state:** `c9405d802` (the branch tip when this pass began; its code equals unit 5's final code `bc278d820`). The file list: `git diff --name-only origin/main HEAD -- ':!notes'` at that tip — 25 files (18 Mac test files, 2 phone test files, 3 core test files, `Tools/active-host`, `Tools/active-host-pins.zsh`).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its loaded canon; the plan whole — FINDINGS, ARCHITECT'S RULINGS, ENVIRONMENT TRAPS, the COMMENT PASS BRIEF; every unit record under `notes/plans/vx-1260/`; the orchestrator's handoff; QUESTIONS #157 (7) to check the Esc boundary's road letters) | DONE |
| 2 | The proof instrument (THE PROOF below) | DONE — mutation-checked: a changed string or code token is caught, a changed comment or inter-token spacing is not |
| 3 | The pass, file by file (THE FILES below) | DONE — 11 files edited (10 Swift, 1 script) in three commits: `ad6c29b77`, `991d840cf`, `9c9a99eeb`; 14 files read and left as they are |
| 4 | The proof run over every Swift file against `c9405d802` | DONE at `9c9a99eeb` — "swift files: 10 edited (comments only), 13 untouched, 0 differing in code"; "every changed Swift line is a whole comment line (or blank)"; the script: every changed line a `#` comment line, its 40 headless pins "0 failing of 40" |
| 5 | The builds: Mac `build-for-testing` into `DerivedData/vx1260-final`, phone into `DerivedData/vx1260-final-phone`, `swift build` of the core package | DONE at code `9c9a99eeb` — THE FINAL PRODUCTS below |
| 6 | The final SHA, the tree clean and pushed | DONE — final code `bd385ecf9` (the coordinator's correction: the arrival poll's pointer VX-1300 → VX-1312, one comment line; the stripped comparison still "0 differing in code"; the Mac products rebuilt incrementally into `DerivedData/vx1260-final` at it, "** TEST BUILD SUCCEEDED **" 15:13; the phone and core products need no rebuild — the file is Mac-only); every later commit touches only this record |

## THE FILES AND WHAT CHANGED IN EACH

Edited (every change a whole comment line; the reason in the right-hand column):

| File | What changed | Why (the rule's clause) |
|---|---|---|
| `VariorumTests/TakesFindBoardTests.swift` | The misroute helper's doc keeps one pointer (the record where it was measured; `VX-1293` stays in its known issue's text). The forced pin's doc: "the race the Esc pin above used to meet by timing" → "the race ⌘F pressed inside the pending landing can meet". | At most one pointer; what is true now, no history |
| `VariorumTests/HostedEventWait.swift` | The header's pointer: "H-1 and H-2" → "H-1" (the poll's doc carries H-2 where it applies). | At most one pointer |
| `VariorumTests/TakesBoardSoakTests.swift` | The header's AD-2 line ("a bloomed block's rail/pager cards never exceed the visible page capacity") was FALSE — the strip carries every take — and now says the invariant as it is. Invariant 5's doc (moved by the run from the body) loses "(13b 4D — JUSTIFIED EDIT, her ruling)" and the "flips from … to …" history, keeping S4-24 as its one pointer. The forced pin's red-on-old sentence is conditional ("would return … and read"), not past. | False now → corrected in place; batch ids, status words and history out; one pointer |
| `VariorumTests/AAAActiveHostHoldTests.swift` | The recorder's doc drops its inventory of the two suites that post a resign (it says what such a suite does instead). | No caller inventory a pin does not derive |
| `VariorumTests/ActiveHostRecorderTests.swift` | The posted-resign pin's doc drops the same inventory; the real-resign pin's doc drops "the window's leg D". | No inventory; no window/leg ids |
| `Tools/active-host` | The usage header (also `--help`'s output) said the close fails "without one resign" — FALSE since the close counts only real resigns and also fails on another app taking the front or the app not active/frontmost at the end; it now says what the close judges. The header keeps one pointer (the plan path; `VX-1263` dropped). The shrink comment names the measured fact without its count ("shrank to the road's own two suites"). The ROAD paragraph reflowed. | False now → corrected; one pointer; no count a pin does not derive |
| `VariorumTests/OutlineLandingTeardownTests.swift` | The header said "Its harness is copied (not shared)" — FALSE since its waits moved onto the shared `HostedEventWait`; it now says the book is built here and the waits are shared. | False now → corrected in place |
| `VariorumTests/ModeSwitchFeelTests.swift` | Read's landing wait: "no earlier than the 2 s after the selection it always waited" → "no earlier than 2 s after the selection". The Takes pause drops "— Write and Read do" (an inventory of the probe's registrants). | No history; no inventory |
| `VariorumTests/ModeSwitchCarryTests.swift` | `readLandingEnded`'s doc: "the 1.5 s this rig always waited" → "1.5 s after the call". | No history |
| `VariorumTests/TakesEntryBandTests.swift` | The arrival poll's doc said what an old wait "lost" and so implied the poll closes the 1.2-s window; the run MEASURED that the arrival comes inside the shared mount's own turns, before any wait begins (unit 4's R3, ruled (a)). The doc now says that, with VX-1312 as its one pointer (the coordinator's correction: the plan's VX-1300 was a number named before the board gave one; VX-1300 is another effort's umbrella). | False impression → corrected; no history |
| `VariorumTests/IndexTierMetricsTests.swift` | The TK2 residual's doc (moved by the run from the body) loses "the rider's" and "— the RIDER record"; the measured TK2 mechanism is kept whole. | Record names out; the TK2 mechanism kept (always necessary) |

Read and left as they are (their touched comments already follow the rule, or say what is true now): `BookMintLandingTests.swift`, `CommentPanelHostLifecycleTests.swift`, `LanePlusLandingTests.swift` (the flash's mechanism and the stretch's measured bound kept whole), `LibraryWhenGridKeysTests.swift`, `NoteOpenLandingTests.swift`, `TagColorEscapeTests.swift`, `TakesArticleScrollTests.swift`, `zzzActiveHostCloseTests.swift`, `MobileFilterRowGeometryTests.swift`, `MobileTrashTests.swift`, `PairCatchUpTests.swift`, `PairInvariantPinsTests.swift`, `TagPathFoldTermsTests.swift`, `Tools/active-host-pins.zsh`.

**Unit 5's two `try … matching:` comment lines, read as asked:** both are true for the Testing module this Xcode ships — its matching overloads take a NON-throwing `when precondition: () -> Bool` (read in the module's interface), so they rethrow only on a false precondition, and with none the body's thrown error is recorded and matched (unit 5's FB5 and FB3 measured it). The tests' doc sentences carry no date, id or status word. Kept as written.

**Untouched comments left as they are, though they carry legacy ids** (the brief: comments the run did not touch stay unless false now): `TakesFindBoardTests`' other pins (R1-M1, U7/U8, 18l-c, the ladder's round 1), `TakesArticleScrollTests`' R1-2/R3-1 pins, `OutlineLandingTeardownTests`' header (18l-b U4, R2-12). Each was checked for being false now; none is.

## THE PROOF (how "comments only" was checked)

1. **A comment-stripping comparison** (a Python lexer in the session scratchpad, not in the tree): for each of the 23 Swift files, the pre-pass copy (`git show c9405d802:<file>`) and the edited file are each stripped of `//`, `///` and nested `/* */` comments, with every string literal kept byte for byte (plain, multi-line `"""`, raw `#"…"#`, and `\(…)` interpolation with strings and comments inside it); whitespace outside string literals is normalised (a run holding a newline → one newline, any other run → one space). The two stripped forms are compared with `cmp`. A lexer slip exits 2, so it can never read as "equal". Mutation-checked on a copy: a changed string literal and a changed constant are DETECTED; a changed comment and a doubled space between tokens read equal.
2. **A changed-line check:** `git diff -U0 c9405d802 -- <the Swift files>` — every removed or added line is a whole comment line (only whitespace before `//`) or blank.
3. **The script:** `git diff -U0` of `Tools/` — every changed line begins with `#` (comment lines; the header is what `--help` prints, so `--help` shows the corrected text, and nothing executes it); `zsh Tools/active-host-pins.zsh` → "active-host pins: 0 failing of 40".

Result at `9c9a99eeb`: "swift files: 10 edited (comments only), 13 untouched, 0 differing in code" · "every changed Swift line is a whole comment line (or blank)".

## THE FINAL PRODUCTS (built at code `9c9a99eeb`, headless, no stage)

- **Mac:** from `App/Variorum/`, `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1260-final` — "** TEST BUILD SUCCEEDED **" 15:09, 0 errors, no warning in any of the run's files. Run description `DerivedData/vx1260-final/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`. The built `VariorumTests` binary holds no `ZZVX` string (no probe) and holds the flash pin's words ("not VX-1258's flash").
- **Phone:** `xcodebuild build-for-testing -scheme VariorumMobile -destination 'generic/platform=iOS Simulator' -configuration Debug -derivedDataPath DerivedData/vx1260-final-phone` — "** TEST BUILD SUCCEEDED **" 15:11, 0 errors. Run description `DerivedData/vx1260-final-phone/Build/Products/VariorumMobile_VariorumMobile_iphonesimulator27.1-arm64-x86_64.xctestrun`. No `ZZVX` string in the built `VariorumMobileTests`; "the walk returned ZERO elements" present. Its warnings in `MobileTrashTests.swift` (`:85`, `:99`, `:140`, an unneeded `try`) are main's lines, outside the run's two hunks (`:847`, `:854–865`).
- **Core package:** `swift build` at the repo root — "Build complete!" (incremental).
- `git status --porcelain` empty after each build.

## FOR THE ORCHESTRATOR

1. **One edit outside the run's own wording, because it was false now:** `TakesBoardSoakTests.swift`'s header bullet on invariant 5 (pre-dating this run: the AD-2 "never exceed the page capacity" wording the S4-24 hybrid reversed). Corrected in place, as the brief's "unless they are false now" asks.
2. **Line numbers moved in some files.** Where a comment lost or gained a line, `file:line` citations in the unit records now point a few lines off (for example unit 2's `TakesBoardSoakTests.swift:236` and `:660`: that file is three lines shorter above them). Nothing in code depends on them; the records are history and were not edited.
