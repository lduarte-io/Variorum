# INV-701 — the Esc pin (VX-701) against VX-982's diff

**NOT DONE BY THIS INVESTIGATOR (first line, kept current):** step 1 and step 2's builds are done; NOT done: no hosted run of any kind — no `xcodebuild test`, no `test-without-building`, nothing on screen (the stage is the orchestrator's; every leg below waits for its GO); no fix of any kind; no tracked source or test file changed; nothing written to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md` or Linear.

Unit INV-701 of the VX-1233 sitting (`notes/plans/vx-1233-dec-5-sitting.md`, INV-701 BRIEF). The pin: `TakesFindBoardTests.escWithNoBuiltPaneForTheRingIsANamedBoundary`, its `:400` precondition ("the field took the keyboard") with `:428` ("Known issue was not recorded"). Her question: did VX-982 (merge `12ab7cea2`, first parent `ea1651659`) change this failure's mechanism or its odds?

Evidence classes, on every claim: **TRACED** (in code, hop by hop) · **MEASURED** (in a named run or log) · **READING** (not yet proven). PENDING marks what a window owes.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the sitting record whole; `SessionResiliencyProtocol`; TEXTKIT2 §0, §3's 27.0 findings, §4; the vx-984 record's FOR A LATER READER and UNIT 4 RECORD whole; the VX-984 probe source; the vx-982 record's FOR A LATER READER and merge gate; `TakesFindBoardTests.swift` whole; `TakesFindController`, `TakesFindBar`, `PaneSurface`'s keyboard claims) | DONE |
| 2 | Step 1 — the static trace: VX-982's diff hunk by hunk against the pin's road | DONE (`822e46b59`) — §2 |
| 3 | Step 1 — the serial host's run order, from a real log; VX-982's suites before the pin and what each can leave | DONE (`822e46b59`) — §3 |
| 4 | Step 1 — the one red and one green whole-target log still on disk, read side by side | DONE (`822e46b59`) — §4 |
| 5 | Step 1 — what the static trace says about her question, and what it cannot | DONE (`822e46b59`) — §5 |
| 6 | Step 2 — the probe written (throwaway, ignored path) and the products built headless | DONE (this commit) — §6; all four products BUILT (§7's table), the probe's three files byte-identical in all four trees, every tree's `git status --porcelain` empty |
| 7 | Step 2 — the window plan with each leg's predicted reading | DONE (`74bca130b`; products filled in this commit) — §7 |
| 8 | The window's legs (the orchestrator's GO) | NOT STARTED — waits for the GO |

## 1. A CORRECTION TO THE RECORD'S PREMISE — VX-1151's gate reddened this pin too (MEASURED)

The sitting record says the pin failed in two of the three whole-Mac runs made after VX-982 merged and "not in VX-1151's gate". **It failed in all three.** VX-1151's merge gate (`a97393a49`, run 07:39:03–08:36:29 on 2026-12-04, 6,939 tests in 1,213 suites) has, in its own console log (the gate's session scratch log on the Pro, read read-only; its result bundle was in the since-removed pinned checkout):

- `✘ Test escWithNoBuiltPaneForTheRingIsANamedBoundary() recorded an issue at TakesFindBoardTests.swift:400:13: Expectation failed: model.find.fieldHoldsKeyboard`
- `✘ … recorded an issue at TakesFindBoardTests.swift:428:27: Known issue was not recorded`
- `✘ … failed after 11.677 seconds with 2 issues.` — and the run's total "16 issues (including 13 known issues)" (14 is main's count when the boundary records).

VX-1151's own record agrees once read closely (`notes/plans/vx-1151-execution-plan.md` on its branch, its §9 merge gate: "The three unknown issues, named: VX-701, pre-declared … Re-run alone: 7 tests in 1 suite passed … with 1 known issue"); its summary line "VX-701 green alone" is where "not in VX-1151's gate" came from.

So, by the records and this log, every whole-Mac run of the night of 2026-12-03/04 is accounted for:

| Run | Tree | Contains VX-982's code | Contains VX-1168's code | The pin |
|---|---|---|---|---|
| VX-1166's gate, 12-03 17:13 | pre-982 | no | no | recorded (14 known) |
| VX-982's own gate, 12-03 23:13 | `6c29ab35f` — its code is byte-identical to the merge `12ab7cea2` (`git diff 6c29ab35f 12ab7cea2 -- App Sources Tests Package.swift` is empty) | **yes** | no | **recorded** (14 known — the record's list names the boundary among them) |
| VX-1168's gate, 12-04 01:03 | `78c34aace` (VX-982 merged in) | yes | yes | **red**, `:400` + `:428` |
| VX-984's gate, 12-04 03:05 | `ddd7919cf` | yes | yes | **red**, `:400` + `:428` |
| VX-1151's gate, 12-04 07:39 | `a97393a49` | yes | yes | **red**, `:400` + `:428` (MEASURED above) |

(TRACED for ancestry: `git merge-base --is-ancestor` of `12ab7cea2` and `b4fb8cafc` against each tree.) **The three reds share VX-1168's diff as well as VX-982's; the one run carrying VX-982's code alone recorded the boundary.** The gate history therefore cannot attribute the reds to VX-982 rather than VX-1168, or to anything else that differed that night.

The record survey before that night (a READING from the records' known-issue counts, not exhaustive): the seven sightings of 2026-10-15 → 11-20 (the vx-984 record's table, four of them in two days, 11-19/11-20), then at least seven whole-Mac runs recorded green on this pin — VX-1082 (11-25, 6,532), VM-260 (11-28, 6,652), VX-1101 (11-29, 6,697), VX-1110 (11-29, 6,699), VX-1141 (12-02, 6,748 — MEASURED: its console log has no `:400` line and the boundary's known issue recorded), VX-1166 (12-03, 6,748), VX-982 (12-03, 6,801) — then three reds in a row.

**One environmental hypothesis checked and ruled out (MEASURED):** the display did not sleep during any of these gates. The power log (`pmset -g log`) shows a `caffeinate` holding `PreventUserIdleDisplaySleep` in every hour of 12-03 and 12-04, and the first "Display is turned off" after 12-02 is at 2026-12-04 23:42:51 (clamshell), after the last red. A screen-lock state was not measured.

## 2. VX-982'S DIFF ON THIS PIN'S ROAD — hunk by hunk

The diff read whole: `git diff ea1651659 12ab7cea2 -- App/Variorum` (36 files; 26 product, 13 test changed or added). The pin's road (vx-984 UNIT 4's focus road, re-read here): `find.open()` → `TakesBoardView`'s body inserts `TakesFindBar` above the article → the bar's `.onAppear` sets `fieldFocused = true` (the road's one request) → SwiftUI makes the field editor AppKit's first responder → SwiftUI reflects focus → `.onChange(of: fieldFocused)` → `fieldFocusChanged(true)` → `fieldHoldsKeyboard = true`; the claims that can take the keyboard back are `PaneSurface`'s `noteLiveness` (C1, gated on the face's `fieldHoldsKeyboard`), `PaneTextView.viewDidMoveToWindow` (C2: an armed `claimsKeyboardOnAttach` claims unconditionally; a re-attach re-takes only while the window itself holds the keyboard), `applyFindRequestIfAsked` (C3, `open()` issues none) and AppKit's detach rule (C4).

**The pin's world, TRACED first, because it decides the one hunk that sits on the board:** the in-memory store carries no `fan_style` setting, so the projection's `fanStyle` is `.stack` (`AppearanceQueries.swift:31`'s default; `TakesQueries.swift:105` reads it); the fixture's 60 blocks have one take each and `expandedBlocks` starts empty. So `TakesBoardView.railEngaged` (`:1010–1019`) is `false` at every render (its first guard is `fanStyle == .marginGrid`), and `articleMeasure` is 680 at every render.

| Hunk (file, VX-982 member) | On the pin's road? | Why (class) |
|---|---|---|
| `TakesBoardView` — the header's control line (`:576`) and the article's `LazyVStack` (`:857`, the stack that holds block 40's pane) now lay out the measure through `TakesRailGlideColumn` (VX-967) | **ON the surface, OFF the mechanism** | The modifier keeps the old `.frame(maxWidth: measure).frame(maxWidth: .infinity).padding(.horizontal, 24)` byte for byte and adds three things (`TakesRailGlide.swift:124–134`): a `.transaction` closure that only clears an animation carrying the glide's mark; a `GeometryEffect` built with `shown == measure`, which draws `offset(measure, shown) = 0` — an identity translation; and `.transaction(value: engaged)`, which fires only when `engaged` changes. In this pin `engaged` is `false` and `measure` 680 at every render, so no glide starts, nothing is marked, and the effect is identity at every draw (TRACED). **One READING stays open:** whether an identity `GeometryEffect` wrapped around a lazy stack of `NSViewRepresentable`s changes how SwiftUI realizes or re-hosts those platform views (a detach/re-attach is C4's road). Nothing in this repo can answer it; §7's instrument logs every pane attach and detach and every first-responder change, which would show it. |
| `TakesBoardView` — `handleRouted` gains `case .exportBlock, .adjacentBlock: return false`; one doc line | OFF | A routed command arm; the pin dispatches none (TRACED). |
| `LensesBoardView` — the same two routed arms | OFF | Not mounted by the pin. |
| `TakesBottomBar` — the history door's help text now reads `BlockHistoryPath.doorHelp` | OFF | The same string, moved (`HistoryWords.swift`'s new constant is the old literal byte for byte). |
| `TakesRailGlide.swift` (new) | OFF beyond the row above | Its DEBUG oracle (`TakesRailGlideOracle.note`) takes a `Mutex` per draw; no main-actor work, no timer, no task. |
| `TakesViewModel.paneEdited` — the snapshot is `shownTextIfKnown`, `basedOn: shown` (VX-972) | OFF | Runs only on a keystroke; the Esc pin types nothing. In the preceding test (`ledgerRowSeven…`, which types "K2"), the take is in the projection, so `shown` is non-nil and the call is the old one (TRACED). |
| `TakesViewModel` — Lock, Archive, Delete and Seal flush first (`landTypingBeforeFreezingATake`, VX-324 · VX-1173) | OFF | The pin presses none of those doors. |
| `TakesViewModel` — history requests go through `presentBlockHistory` (VX-971); `flushPendingText`'s refusal copy | OFF | No history door, no flush in the pin. |
| `PaneTextAuthority` — `liveEdits`, bumped by `bufferEdited`; `confirmsOutsideWrite(…, editsAtSuspicion:)` (A-982-5) | OFF | A counter and an extra decline condition on the outside-write confirmation; the pin makes no edit and no outside write, so no suspicion is raised (TRACED). `isPaneLive`/`livePane` are untouched. |
| `OutsideWriteConfirmation` — captures `liveEdits` at the suspicion | OFF | Same reason. |
| `WriteTakesPanel` moved to `Core/Views/` and extended (VX-403, VX-971, VX-325) | OFF | Write's panel; the pin mounts `TakesBoardView` alone, whose model has `writePanelBlockID == nil`. |
| `CommandRouter` (panel attachments with a window id, `palettesShownBy`, `activeWindowID`), `PaletteOverPanel.swift` (new), `CommandPalette`, `RootView` (palette adoption), `ShellActions` (undo/redo flush every open post; `jumpToAdjacentBlock`; `exportBlock`), `Capability`/`CapabilityRegistry`, `EditorCommands` | OFF | All per-session or per-window state reached only through ⌘K, the undo doors, the block-jump and export doors; nothing static, no event monitor, no timer, no window ordering (TRACED by reading every non-comment line). The host app's own main window does run `RootView` in the test host (the app's `WindowGroup` mounts it; only the Open-strip restore is skipped under `XCTestConfigurationFilePath`), but nothing in that window presses those doors. |
| `MembershipChoice`, `BookArrivals`, `BookStateDoors`, `CanvasViewModel`, `EditorView`, `CommitBar`, `HistoryWords` | OFF | Book doors, Canvas and Write; not on the board. |

**Verdict, TRACED:** no hunk of VX-982's product diff changes a step of this pin's focus road or adds a claim, a timer, a task or wall-clock-paced work on the Takes board in the pin's state. The one hunk that wraps the board's views (the glide column) is inert there by its own keys; the only open question about it is SwiftUI-internal (the identity `GeometryEffect`), and §7 measures it.

## 3. THE SERIAL HOST'S RUN ORDER, AND WHAT RUNS BEFORE THE PIN

**The order rule, MEASURED** from VX-1151's gate log (1,183 suite starts mapped back to their files by display name; 6 unmapped) and cross-checked on VX-1141's (12-02): in a whole-target hosted run Swift Testing runs suites **sorted by source file name, byte order** (uppercase before lowercase — `AppMenuServicesTests` before `AppearanceChoiceTests`; a subfolder does not count — `Protection/U2WordsTests.swift` runs among the U's), and within a file by line. So `TakesFindBoardTests` runs where `TakesFindBoardTests.swift` sorts: #992 of 1,183 suites in VX-1151's gate (≈44 min into the run, the pin at 08:23:14), #968 of 1,152 in VX-1141's (≈47 min in). Inside the suite the Esc pin is the second test, right after `ledgerRowSevenTracedAndAFindStepMakesTheTakeTypeable` (source order), as unit 4 assumed. The 30 suites just before it (#962–#991) are the `TakePane*`/`TakeStructure*`/`TakesArticle*`/`TakesBar*`/`TakesBoard*`/`TakesCallout*`…`TakesExpansionMemory*` block (VX-1151's log: ~4 min).

**The suites VX-982 added or changed that run BEFORE the pin** (positions from VX-1151's gate):

| Suite (position) | What it mounts | What it can leave in the host (TRACED from its body) |
|---|---|---|
| `BlockHistoryPaneTests` (#24, 5 lines changed) | as before | The change is a label/word read; nothing new. |
| `BookDeleteWithNotesFlushFirstTests` (#67) | no window, no hosting view — `TakesViewModel`/book doors over an in-memory store | at most one autosave debounce task (500 ms, one-shot); the coordinator has no retry loop (`AutosaveCoordinator.swift:172`) |
| `BookOwnFlushFirstTests` (#142) | none (model-level) | the same |
| `BookSealFlushFirstTests` (#159) | none | the same |
| `CopyInFlushFirstTests` (#295) | none | the same |
| `OutsideWriteConfirmationRaceTests` (#618) | none | the same |
| `PaneEditsSinceSuspicionTests` (#637) | none — pure `PaneTextAuthority` values | nothing |
| `PaneSnapshotIfKnownTests` (#645) | none | one debounce at most |
| `TakeDoorFlushFirstTests` (#960) | none — every test flushes before it reads | one debounce at most; it ended ≈4 min and 31 suites before the pin (MEASURED: its suite passed by 08:19:03, the pin started 08:23:14) |

None creates an `NSWindow` or `NSHostingView`, calls `makeKeyAndOrderFront` or `makeFirstResponder`, opens a sheet, installs an event monitor, starts a timer or touches `NSApp` (TRACED: each file read for those calls; none present). So none can leave a window, a first responder, a key or active state, a sheet, an animation or a monitor in the host — the state the pin's two live readings are about. The one thing each can leave is a one-shot 500-ms debounce task on its own dead in-memory store, minutes before the pin.

VX-982's other added suites run AFTER the pin: `TakesRailGlideTests` (#1005), `UndoDoorFlushFirstTests` (#1086), `WriteTakesPanelRoutedTests` (#1181). They cannot touch it.

**The confound's suites (for completeness, TRACED the same way):** VX-1168's added suites before the pin — `MCPBookSettingsFacesTests` (#485), `MCPDivergeFacesTests` (#490), `MCPDuplicateBookFacesTests` (#492), `MCPRestoreFacesTests` (#510), `MCPShelvesFacesTests` (#519), plus `BookcaseBoardTests`' additions (#178–180) — are word tables over pure values: no window, no hosting view, no task. VX-1168's product change is `MCPPaneCopy` (words) and `TutorialSeeder`. Nothing VX-1168 added before the pin can leave window or focus state either.

## 4. THE RED AND THE GREEN, SIDE BY SIDE — what the host logged during the pin

Only two whole-target console logs of this era survive on the Pro (VX-1168's and VX-984's gate logs were deleted with their sessions' scratch): **VX-1151's gate (red)** and **VX-1141's gate (green, 12-02, pre-982)**. Both carry the host's own NSLog lines during the pin — AppKit's "Invalid view geometry: width is infinity / too large" pairs (each burst ≈ one SwiftUI pass measuring every realized pane), SwiftUI's "Modifying state during view update", and the Takes article landing's DEBUG story and signpost. Grouped into bursts (a gap of 40 ms or more ends one), times from the pin's start (MEASURED, both logs):

| | GREEN (VX-1141's gate) | RED (VX-1151's gate) |
|---|---|---|
| Showing 1's landing ends | +1.083 s, `settled`, 0 hops, 1,025 ms | +1.119 s, `settled`, 0 hops, 1,008 ms |
| Showing 2's landing ends | +2.959 s: "HOP 1 at 478 ms (unreported) … **HOP 2 at 897 ms (top was 2.5)** … DONE: her gesture" — `handedover` at 1,015 ms, i.e. `open()` ended it **118 ms after HOP 2** | +3.146 s: "HOP 1 at 481 ms (unreported) … **HOP 2 at 991 ms (top was 2.5)** … DONE: her gesture" — `handedover` at 1,009 ms: `open()` ended it **18 ms after HOP 2** |
| After `open()` | ONE burst: +3.247 s, 408 geometry lines **and one "Modifying state during view update"** | +3.177 s 26 · +3.248 s 22 · **+3.556 s 386** · +3.799 s 22 · **+4.113 s 386** — two full passes, ~0.56 s apart, and **no "Modifying state" line** |
| Then | +3.801 s: 408 (the staging of block 56, after the precondition held); the known issue recorded; passed after 4.389 s | silence until the `:400` issue; the staging's 408 at **+10.903 s**; the `:428` issue; failed after 11.677 s |

The entry landing took the same path in both — two hops, HOP 1 unreported at ≈ 480 ms, HOP 2 at a 2.5-pt residual — on a pre-982 tree and on a tree with VX-982's glide wrapper (MEASURED, one run each), so in these two runs the wrapper did not change how the landing converged.

What those lines show (MEASURED): in the red, `open()` ran 18 ms after the entry landing's last correction was decided; the board then re-measured its realized panes twice instead of once; and the single "Modifying state during view update" that accompanies the bar's appearance in the green never printed. 7.5 s passed between `open()` and the staging in the red, against 0.84 s in the green.

What they suggest (READINGS — none proven):
- The green's lone "Modifying state" line at the bar's first pass is plausibly the focus reflection (`fieldFocusChanged(true)` writing the observed model from inside a view update); its absence in the red fits the field never being reported focused.
- The 18-ms adjacency names a candidate trigger: the landing's correction is decided in a main-queue `asyncAfter` (`LandingAuthority.arm`, `:786–791`), which in a hosted pin runs at the test's awaits (TEXTKIT2's probe-11 fact), and it reaches the view as an observed count (`articleLandingCorrections` → `TakesBoardView`'s `.onChange`, `:916`) spent on the NEXT update — the same update in which `open()`'s bar is inserted. (When the correction is spent after `open()` its step finds the landing already cleared, so it probably scrolls nothing — which leaves the second pass unexplained.)
- The 7.5 s is too long for 20 turns at the pace this run's earlier turns kept; the likelier arithmetic is the 20 turns plus the 4-s `landingOverBy` loop running to its wall-clock end — i.e. a landing PENDING again after `open()` had cleared one. That would be a re-landing armed after `open()`, which the instrument can name.

Two runs are not a pattern; one red log is all that survives. These are inputs to §7's legs, not findings.

## 5. WHAT THE STATIC TRACE SAYS ABOUT HER QUESTION — and what it cannot

- **Mechanism: VX-982 did not change it, as far as code can show (TRACED).** No hunk alters the focus road or adds a keyboard claim, a timer, a task or a paced job on the Takes board in the pin's state; the one hunk on the board's views is inert there by its own keys, with one SwiftUI-internal reading left (the identity geometry effect), which §7 measures.
- **Leftovers: VX-982 added nothing before the pin that can leave window or focus state (TRACED).** Its eight suites before the pin are model-level; the nearest ends four minutes earlier.
- **Odds: not shown, either way.** The gate history (MEASURED, §1) has VX-982's code alone recording the boundary once, then three reds on trees that ALSO carry VX-1168's diff (whose added suites are pure and cannot leave focus state either, by the same trace). Three reds in a row after at least seven greens is unlikely at the earlier month's rate, so something changed that night — but the runs cannot say whether it was VX-982, VX-1168, a combination, or the night itself. Only runs can: §7's A/B.
- **What "should not have merged" would need:** a red that follows VX-982's code across runs (or a forcing that reds only with it). Nothing on record shows that; VX-982's own gate — its code alone — recorded the boundary.

## 6. THE INSTRUMENT (throwaway; never committed — the ignored `App/Variorum/VariorumTests/scratchpad/` of each build tree, and DerivedData)

Three files, the same bytes in every build tree (sha256): `ZZVX701ProbeTests.swift` `d82b2e5143f12c610ab61fd114477c03edde54a301e221f5ed8e53b6761f9770` · `TakesFindBoard0ZZVX701Pre.swift` `e4f4f5487616109ff1155dd98a1a6ce024b6a0cf46eba5c0a95dbe20530cbffc` · `TakesFindBoardTestsZZVX701Post.swift` `5025aeaf9c54e5dc27f35ef81c8963fe0c4d8a7bcced39562d6392bc995d3bb0`. Every line they print starts `VX701|HH:mm:ss.SSS|` (wall clock, flushed at once, so it interleaves with the host's own NSLog lines by time).

- **The REAL pin, unmodified, in its real place — instrumented from outside it.** The design: the run orders suites by file name (§3), so `TakesFindBoard0ZZVX701Pre.swift` runs immediately BEFORE `TakesFindBoardTests.swift` and `TakesFindBoardTestsZZVX701Post.swift` immediately AFTER it (byte order: `0` < `T`; `.` < `Z`; `B` < `P` for `TakesFindPlanTests.swift` next). Why this and not a copy of the pin: a copy runs somewhere else in the order, after other suites, which is the very variable under study; a source edit to the pin is out of bounds. The PRE suite mounts nothing: it photographs the host (`SNAP PRE`: load, `NSApp.isActive`, the key/main/modal window, every window in `NSApp.windows` with its class, size, visibility, key/main state, level, occlusion, sheet and first responder; thread count, RSS, CPU; the main queue's hop latency ×10, a 20-ms nested pump's real length ×5, a 20-ms sleep's overshoot ×5), then arms `ZZVX701Global` — swizzled `NSWindow.makeFirstResponder` (asked, result, before, after, key, the caller's stack), `NSWindow.makeKeyAndOrderFront` (which also hangs a KVO on that window's `firstResponder`, so AppKit's own drops — C4 — are seen), `PaneTextView.viewWillMove(toWindow:)` / `viewDidMoveToWindow` (pane identity tag, liveness, whether it held the keyboard; a re-created pane is a NEW tag, a re-host is a willMove/didMove pair) and key/active notifications. Every armed line is `VX701|…|G|…`. So the real pin's red names, in its own run: whether the field editor ever became first responder (H2 if never), who took the keyboard from it and by which road (C1's `noteLiveness`, C2's attach claim, a SwiftUI re-host — each has its own frames), and whether a pane was re-created or re-hosted after `open()` (the glide wrapper's open reading, §2). The real pin's model flags are out of reach from outside it; its own `:400` is the verdict.
- **The POST suite:** disarms first (`G|UNINSTALLED events=N`), photographs the host again (`SNAP POST`), then runs the pin's body with VX-984's full per-turn logging twice (`inplace-1`, `inplace-2`) in the state the real suite left — VX-984 A-984-24's "control case placed so it runs late" at its nearest place.
- **The forced suite `ZZVX701ProbeTests`** (sorts LAST; a whole-target leg skips it): the VX-984 probe body (its responder, model and per-turn logging, its SUMMARY line), extended with the landing's own story (`model.board.article.landingStory` — every `LAND`, `HOP n at … ms`, `content=`, `DONE:` line) and its correction count in every state line, a soft check in place of each `#require` so a forced case always reaches its SUMMARY, and three new moments for ⌘F, each a forcing the red's log (§4) suggests:
  - `earliest` — ⌘F the first millisecond block 40's pane reads on screen (the pin checks only every two turns);
  - `hop1` / `hop2` — ⌘F within a millisecond of the entry landing's first / second correction hop (the red's `open()` came 18 ms after HOP 2, the green's 118 ms); a case whose landing makes fewer hops says `NO-HOP-n` and falls back to the pin's reveal;
  - `escBoundaryRepeatedInOneHost` — the control body 30 times in one host process, a host photo every tenth: whatever a mount leaves behind accumulates as it does across a whole-target run;
  - and VX-984's four forcings kept (`flood`, `pump`, `keySteal`, `dbHeldToOpen`) for a re-read on another tree.

## 7. THE WINDOW PLAN (every leg RUNS prebuilt products — `test-without-building`; no build, no source or scheme edit inside the window)

**The products** (each `build-for-testing`, scheme `Variorum`, `platform=macOS`, configuration `Debug`, from that tree's `App/Variorum/`, with §6's three files in its ignored scratchpad):

| Tag | Tree (code) | Build tree | DerivedData | Built |
|---|---|---|---|---|
| `main` | `81406a289` = main's code (the branch tip and `fa358e3cf` are code-identical to it) — VX-982 + VX-1168 + VX-984 | `~/dev/variorum-vx-1233` (this branch's tree) | `App/Variorum/DerivedData/vx1233-701main` (3.2 GB) | **TEST BUILD SUCCEEDED** 20:41 (one earlier attempt stopped on the probe's own compile error, fixed in the probe); the probe's symbols are in the built `VariorumTests` binary; run description `InProcessParallelizationEnabled = false` |
| `pre` | `ea1651659` — main just before VX-982 | `~/dev/variorum-vx-1233-701pre` (detached) | `App/Variorum/DerivedData/vx1233-701pre` (3.1 GB) | **TEST BUILD SUCCEEDED** 20:46 |
| `at982` | `12ab7cea2` — VX-982's merge, nothing after | `~/dev/variorum-vx-1233-701at982` (detached) | `App/Variorum/DerivedData/vx1233-701at982` (3.2 GB) | **TEST BUILD SUCCEEDED** 20:53 |
| `at1168` | `b4fb8cafc` — VX-982 + VX-1168, before VX-984 (the smallest tree holding everything the three reds share) | `~/dev/variorum-vx-1233-701at1168` (detached) | `App/Variorum/DerivedData/vx1233-701at1168` (3.2 GB) | **TEST BUILD SUCCEEDED** 20:53 |

Every product: the probe's symbols present in its built `VariorumTests` binary (`nm`, 346 matches each); its run description `InProcessParallelizationEnabled = false` (serial). Built 20:30–20:53 on 2026-12-05 beside the other investigator's builds (load up to ~69 during the overlap). The run descriptions are at `<DerivedData>/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`.

**Per-tree notes for the legs:** leg D's list on `pre` drops `TakeDoorFlushFirstTests` (VX-982's; absent there — checked on all three older trees, nothing else missing). Leg E/F's `--expect-at-least` per tree, from each tree's last whole-target count plus the four probe tests, rounded down: `pre` 6,700 (VX-1166's 6,748) · `at982` 6,750 (VX-982's 6,801) · `at1168` 6,800 (VX-1168's 6,845) · `main` 6,800 (6,857 by VX-1151's record). **Selector fallback:** legs B and C select one parameterized function (`…/escBoundaryAtTheLandingsMoments(_:)`); if that form executes nothing, the gate fails closed and the leg re-runs as `-only-testing:VariorumTests/ZZVX701ProbeTests` (all 43 cases, ≈ 8–9 min).

**The command shape, every leg** (from the product's tree's `App/Variorum/`; `X` its `Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`; `W` a fresh scratch folder; a fresh result bundle per leg; started in its own session — perl `POSIX::setsid` — and polled in calls well under three minutes; a run at 0% CPU for three minutes is `sample`d into the scratchpad and stopped by its own PID only):
`xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' -resultBundlePath "$W/<leg>.xcresult" "${only[@]}" 2>&1 | tee "$W/<leg>.log"` · `print -r -- "xcodebuild exit: ${pipestatus[1]}"` · `../../Tools/assert-tests-ran "$W/<leg>.xcresult" "$W/<leg>.log" --expect-at-least <N>`. **The reading:** `grep -a '^VX701|' "$W/<leg>.log"` (the SUMMARY lines; `G|` lines for the real pin; `SNAP` lines) beside the host's own lines in the same log (`TakesArticle landing`, the geometry bursts — §4's tool).

**Preconditions at the GO:** zero Variorum instances by path (`pgrep -lf "MacOS/Variorum$"`, `pgrep -lx Variorum`; the installed app's folder written bracketed); `git status --porcelain` empty in all four trees; `uptime` and every other `xcodebuild`/`swift-frontend` recorded (a leg starts only with no other build running — the other investigator's builds included); the `.ips` count; the display awake (`caffeinate -d` held — §1's check showed the gates ran with the display on).

| Leg | Products · selection | Length (from past logs) | Predicted, before it runs |
|---|---|---|---|
| **A — the pin alone** | `main` · `only=(-only-testing:VariorumTests/TakesFindBoardTests)` · `--expect-at-least 7` | ≈ 0.5 min (VX-1151's re-run: 8.2 s of tests; VX-984's leg A: 28 s with the launch) | GREEN: 7 executed, 1 expected failure (the boundary). |
| **B — the forced moments** | `main` · `only=(-only-testing:"VariorumTests/ZZVX701ProbeTests/escBoundaryAtTheLandingsMoments(_:)")` · `--expect-at-least 1` (one parameterized node; the nine cases are counted from their nine SUMMARY lines — fewer is a missing verdict) | ≈ 2–3 min (VX-984's leg B: nine cases 1 min 35 s) | `control-1/2`: **HELD** (thirteen of thirteen in VX-984). `earliest-1/2`: **HELD**, low confidence (on-screen alone is not the adjacency the red showed). `hop1-1/2`: **HELD**, with block 40's pane never built at ⌘F (⌘F ends the landing before its row reports) — a different staging, read for its responder log only. `hop2-1/2/3`: **the leg's question** — the red's 18-ms adjacency, made 1 ms: STARVED (the sightings' `:400` + `:428` signature, its `G`-free probe log naming the claim) says the trigger is the landing's last correction meeting the bar's insertion; HELD ×3 retires that reading. |
| **C — one host, thirty mounts** | `main` · `only=(-only-testing:"VariorumTests/ZZVX701ProbeTests/escBoundaryRepeatedInOneHost(_:)")` · `--expect-at-least 1`, the thirty counted from SUMMARY lines | ≈ 6 min (≈10–12 s a case) | **All 30 HELD** — the trace has the class needing something other suites leave, not repetition of this one; the three host photos (cases 1, 11, 21) say what thirty mounts leave (window count, visible windows, main-queue latency). A STARVED late in the series says accumulation in one host is enough, and its case number is the dose. |
| **D — the slice in run order** | `main` · `only=(-only-testing:VariorumTests/{ZZVX701PreProbe,TakeCardDoorTests,TakeChoiceBadgeTests,TakeDoorFlushFirstTests,TakeLabelLineTests,TakePaneDurabilityTests,TakePaneMeasureTests,TakeToBlockDoorTests,CopyAllTakesDoorTests,TakesArticleRenderTests,TakesArticleScrollTests,TakesArticleWatchTests,TakesBarTakeCountTests,TakesPanelBlockLabelTests,TakeMovedReceiptWordingTests,TakesProseFaceTests,TakesBoardSoakTests,TakesBoardTests,QuitFinalizeSurfacesTests,TakesBufferConvergenceTests,TakesPresentationTests,LensesReorderTests,TakesCalloutOneLawTests,TakesCardHeightTests,TakesChooseRingTests,TakesDivideTests,TakesEmptyBlockFaceTests,TakesEmptyStateTests,TakesEntryBandTests,TakesExpansionMemoryTests,TakesExpansionRemountTests,TakesSeededEntryLandingTests,TakesLateRemeasureReaimTests,TakesSlotSplitExpandAllTests,TakesExpansionCostTests,TakesFindBoardTests,ZZVX701PostProbe})` — the 35 suites that run in positions #958–#992 of a whole-target run (§3), each a top-level type (checked), plus the two probes; the runner orders them itself · `--expect-at-least 300` (the bundle's count is the reading) | ≈ 5–6 min (VX-1151's log: #960 → #992 took ≈ 4 min) | **No red** (VX-984's 94-suite slice, most of these suites, was green); the PRE photo says what these 35 leave; the `G|` log shows the real pin's road green — the baseline a red is read against. |
| **E — the instrumented whole target** (the run VX-701's ticket asks for) | `main` · `only=(-only-testing:VariorumTests)` and `-skip-testing:VariorumTests/ZZVX701ProbeTests` · `--expect-at-least 6800` | ≈ 55–56 min (whole-Mac gates of this size: 3,234–3,310 s; the pin ≈ 44 min in) | **A red is possible, not assured.** The night of 12-04 reddened it three of three on trees like this one; the seven runs before were green. If it reds: the `G|` lines name the road (the field editor's arrival or not, the claim's caller, any pane re-created or re-hosted after `open()`), and the PRE photo names what the host held. If it is green: the PRE/POST photos and the `G|` log are the green baseline for the next red. Every other red is read against its own known class and traced only if new. |
| **F — the A/B for her question** (only after A–E, and only as the orchestrator rules) | Leg E's shape on `pre`, `at982`, `at1168` (and `main`), **round-robin** — `at1168`, `pre`, `at982`, `main`, then again — so time-of-night drift falls on every arm alike; each run's `--expect-at-least` its tree's whole-target count less ~50 | ≈ 56 min each | **Per arm, the night's rate if it holds:** reds on `at1168`/`main`, fewer or none on `pre`; `at982` is the open cell. **The honest count:** with rates like the night's (three of three) against the fortnight before (none of seven), four runs an arm can separate two arms (all four red against none gives a one-sided Fisher p ≈ 0.014; three against none, ≈ 0.07); five an arm is the comfortable size. Two arms × 4–5 = 8–10 runs ≈ 7.5–9.5 h of exclusive stage; three arms ≈ 11–14 h. The VX-982 question proper is `pre` against `at982`; `at982` against `at1168` is VX-1168's. **Cheaper, first:** if B or C finds a forced red, the A/B is that forcing on the four products — ≈ 3–6 min each. |

**At the end of every leg:** zero instances by path; `git status --porcelain` empty in the four trees; the new `.ips` count; Problem Reporter not up; the logs and bundles kept in the scratch folder for the record.

**What I need ruled (the orchestrator):** (1) the GO for A–E (≈ 70 min of exclusive stage, E alone ≈ 56); (2) whether F runs, on which arms, and how many runs — it is the only road to her "odds" question unless B or C forces the class; (3) whether `at1168` is wanted (it is built either way, so F can choose).

## 8. FOOTPRINT (for the cleanup; nothing here is tracked)

- **Worktrees created by INV-701** (detached, never committed to): `~/dev/variorum-vx-1233-701pre` (`ea1651659`) · `~/dev/variorum-vx-1233-701at982` (`12ab7cea2`) · `~/dev/variorum-vx-1233-701at1168` (`b4fb8cafc`). Remove with `git worktree remove` once the window's legs are read (each holds its probe copy and its DerivedData, so `--force` is needed — nothing in them is tracked or wanted).
- **DerivedData:** `vx1233-701main` in this branch's tree (`App/Variorum/DerivedData/`, 3.2 GB) · `vx1233-701pre` (3.1 GB), `vx1233-701at982` (3.2 GB), `vx1233-701at1168` (3.2 GB), each inside its own worktree.
- **Probe copies:** the three files of §6 in the ignored `App/Variorum/VariorumTests/scratchpad/` of this tree and of the three worktrees. In THIS tree they are not tracked and not built by anyone else, but a later `xcodebuild` from this tree would compile them into its product — delete them here when the window is done.
- **Not INV-701's:** `~/dev/variorum-vx-1233-soak` and `~/dev/variorum-vx-1233-soak-pre982` (INV-746's), and its DerivedData folders.
- **Scratch logs** (session scratch, not in the repo): the four build logs; the two gate logs read in §1/§4 were read in place, never copied or written.

## 9. THE WINDOW, READ (INV-701-READ — a fresh reader of the window's logs, 2026-12-05)

**NOT DONE BY THIS READER (first line, kept current):** nothing hosted, built or launched; no tracked source or test file changed; no fix of any kind; leg E (the instrumented whole target) had not finished when this section was written, so nothing here reads it; nothing written to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md` or Linear. §§1–8 above are INV-701's and stand as written (its LIVE STATUS row 8, "NOT STARTED", is superseded by the sitting record's THE WINDOW and by this section).

| # | Piece | State |
|---|---|---|
| R1 | Required reading (CLAUDE.md and its canon; the sitting record's KICKOFF, THE INVESTIGATION, THE WINDOW, ENVIRONMENT TRAPS; this file whole; TEXTKIT2 §0, §3's 27.0 findings, §4; the vx-984 record's UNIT 4 focus road, C1–C5, H1–H4; `TakesFindController`, `TakesFindBar`, `PaneSurface`'s keyboard claims, `TakesArticleScroll`'s landing and `LandingAuthority`'s watch, all read only) | DONE |
| R2 | §9.1 the road in every STARVED case · §9.2 the four trees | DONE (`1b5b60851`) |
| R3 | §9.3 what places the pin's own ⌘F · §9.4 leg D's other red · §9.5 her hands · §9.6 the fix's shapes · §9.7 not verified | DONE (this commit) |
| R4 | Leg E | NOT READ — not finished while this section was written |

**Sources.** The window's logs, in the session's scratch: legs 701-A, -B, -C, -D on main's code and 701-B on each tree, two rounds (`pre` = `ea1651659`, `at982` = `12ab7cea2`, `at1168` = `b4fb8cafc`, `main` = `81406a289`); per leg its log, verdict, machine state and WindowServer focus log. The probe's source is §6's three files (the sha256s there). Read in place, as §4 did: the two whole-target gate logs (VX-1141's green, VX-1151's red). Names: `bN` is block N of the pin's 60-block fixture (the probe's names); the global instrument's `G|` lines name a pane by its take's id, whose last four hex digits are `2 + 3(N−1)` for block N (`0059` = block 30, `0077` = block 40). Every forced case also prints the host's own landing story (`TakesArticle landing — …`) and the shipped signpost (`[landing] … ms=… end=…`), whose `ms` at a `handedover` end is the moment `open()` ended the landing, on the landing's own clock.

### 9.1 The road in every STARVED case

Twenty-five cases starved, all of them `hop2` (§9.2's table). In every one of the 25 (MEASURED, the probe's window logs each `makeFirstResponder` with its caller's stack and each first-responder change by KVO):

1. **At ⌘F** block 40's LIVE pane holds the keyboard (`fr=PANE[article|b40 … live=true]`). The window is not key and the app not active (`key=false appKey=nil active=false` at all 81 forced opens, starved or held).
2. **`open()`** (`TakesFindController.swift:116–132`) ends the landing and presents the bar; the bar's `.onAppear` writes `fieldFocused = true` (`TakesFindBar.swift:87`) — the road's one request (TRACED, VX-984 U4's focus road, step 3).
3. **93–101 ms later, in the next SwiftUI update** — the probe's first settle turn's forced `hosting.layoutSubtreeIfNeeded()` (frames: `NSHostingView.layout` → `ViewGraphRootValueUpdater.render` → `UpdateGroup.dispatchActions`) — **SwiftUI's focus bridge, `SwiftUI.FocusBridge.moveFocus(to:designatedPlatformResponder:)`, calls `NSWindow.makeFirstResponder` with block 30's READ pane** (`PANE[article|b30 … live=false]`). The bar's text field is never asked. In the two held `hop2` cases and in every `control`, `earliest` and `hop1` case, the SAME call from the SAME frames at the same moment (90–115 ms after ⌘F, all 56 held cases) asks for the find field (`AppKitTextField`, the field editor following) — twice, with AppKit's end-editing drop to the window between.
4. **Nothing moves the keyboard again.** Zero further first-responder changes in all 25: no `PaneSurface` claim (C1 `noteLiveness`, C2 the attach claim, C3 a find request) and no detach drop (C4). `fieldHoldsKeyboard` never changes (no watch line in any of the 25; in each held `hop2` case two — true, then false at Esc). The 20-turn settle ends with the bar on screen, its field attached and not editing (`field=… win=true ed=false`), block 40's pane still live and on screen, and the keyboard in block 30's read pane (20 turns in ≈0.85 s, ≈45 ms a turn).
5. **After the staging and Esc** (the ring moved to block 56, block 40's pane gone read; `close()`'s hand-back addressed to block 56's take, which has no pane — TRACED, U4), block 30's read pane still holds the keyboard, so `window.firstResponder is PaneTextView` reads true and the known issue goes unrecorded: `afterEsc=PANE[article|b30 … live=false]` in all 25 — the sightings' `:400` + `:428` pair.

**The answer to the brief's question 1.** The field editor never became first responder (MEASURED, 25 of 25). The keyboard was TAKEN from block 40's live pane by SwiftUI's own focus bridge executing the bar's one focus request against the wrong platform view — block 30's READ pane — and KEPT there because nothing on the board asks again (TRACED: C1–C3 are the board's only claims and none fires in this state; the bar re-asks only on a second ⌘F, `TakesFindBar.swift:92`). No Variorum frame is in the taking call; the product line whose request it carried is `TakesFindBar.swift:87`.

**Which hypothesis.** None of U4's H1–H4 as written. H2's outcome (the field is never made first responder) but not H2's mechanism (a key window another suite took — the host had no key window in every held case too). Call it **H5 — SwiftUI's focus bridge executes the field's request against a pane.** Not H1 (no pane claim fires), not H3 (the field never gets it), not H4 (the field never held it).

**What this corrects.** VX-984 U4 read the starved state as the keyboard still with block 40's pane. In the forced cases it LEFT block 40's pane, for block 30's read pane. The whole-target reds were never instrumented; which pane held the keyboard there is not known.

**Why block 30, and why SwiftUI picked a pane at all: NOT SHOWN.** The forced legs log responders, not the realized rows, and SwiftUI's resolution is not readable from this repo. A READING to test: the landing correction's pass just before ⌘F (§9.2) changed which rows the lazy column held and where (the column re-estimated from 3603 to 3745 pt), and the very next update — the one inserting the bar — resolved the field's focus item through a platform-view mapping that pass had disturbed. For scale only (MEASURED, the real pin's green road in leg D, the `G|` attach and detach log): at that ⌘F the column held blocks 22–41 attached, so block 30 sits in the middle of the realized rows, not first.

### 9.2 The four trees

| Tree | Runs | `hop2` STARVED | `hop2` HELD | `control` · `earliest` · `hop1` HELD |
|---|---|---|---|---|
| `pre` — `ea1651659`, before VX-982 | 2 | 5 (2 + 3) | 1 | 12 of 12 |
| `at982` — `12ab7cea2` | 2 | 6 (3 + 3) | 0 | 12 of 12 |
| `at1168` — `b4fb8cafc` | 2 | 6 (3 + 3) | 0 | 12 of 12 |
| `main` — `81406a289` | 3 (701-B, -main-1, -main-2) | 8 (2 + 3 + 3) | 1 | 18 of 18 |
| **all** | 9 | **25 of 27** | 2 | **54 of 54** |

(The brief's line "5 of 6 on main across its runs": this reader counts 8 of 9 over main's three runs.)

**The road is the same on every tree (MEASURED).** In all 25 starved cases, on all four trees: one call, `FocusBridge.moveFocus(to:designatedPlatformResponder:)`; one target, block 30's read pane; at 93–101 ms (KVO) after ⌘F; nothing after.

**The two HELD `hop2` cases are misses of the forcing, not a tree resisting (MEASURED).** The probe opens within a millisecond of FINDING `HOP 2` in the story, but the host's own story says what ran in between: in all 25 starved cases a `content=3745` line — the lazy column's re-estimate, reported from a layout pass — stands after `HOP 2` and before ⌘F; in the 2 held cases none does. On the landing's own clock (the signpost's hand-over `ms` minus `HOP 2 at … ms`), the starved cases opened 45–66 ms after the correction, the held ones 27 and 29 ms after. So in 25 cases the main run loop ran a whole pass during the probe's 1-ms sleeps before the check saw `HOP 2`, and in 2 it did not. **Wherever the forcing reached the order "the correction is decided, its pass runs, then ⌘F", the field starved: 25 of 25, on every tree.**

**Her question (the brief's question 2).** VX-982's diff did not create this mechanism and did not change it (MEASURED): the tree from before VX-982 starves by the same call, the same pane and the same order — 5 of 5 where the order was reached (and the one held case there opened 27 ms after the correction, before its pass, like main's). What the forcing cannot say is whether any merge moved the ODDS of a whole-target red: those turn on where the real pin's own ⌘F falls against the landing's corrections (§9.3), which the alone legs show is the same on all four trees, and which only whole-target runs per tree (leg E, and F if run) can show.

### 9.3 What places the pin's own ⌘F before or after the second correction

**The two clocks (TRACED).** The pin's ⌘F is counted in TURNS: `mount` settles until an article pane is built, then 8 more turns (`TakesFindBoardTests.swift:155–171`), then the reveal loop (`:385–397`; 0 turns in every measured run, `pin (after 0 turns)`), then `open()` (`:398`). The landing starts at its first decided step, inside the mount. Its corrections are decided on the WALL clock: the watch's `asyncAfter` (`LandingAuthority.swift:786–791`) under the Takes article's policy (`:287–291` — quiet 0.25 s, hold 1.0 s, ceiling 0.6 s, spaced by the hold), run at the pin's awaits; a correction bumps `articleLandingCorrections` (`LandingAuthority.swift:823–830` → `TakesArticleScroll.swift:959–961`), and the board spends it on its next update (`TakesBoardView.swift:916–918` → `spendArticleLanding`). So where ⌘F lands on the landing's clock is the number of turns since the landing began times what a turn costs in that host.

**The numbers (MEASURED; ms on the landing's own clock, from the host's story and signpost):**

| Where | Code | HOP 1 | HOP 2 | The pin's ⌘F (hand-over) |
|---|---|---|---|---|
| alone, the probe's pin road (`control`, `earliest`, `hop1`; 54 cases) | all four trees | 319–334 | 724–747 (all 27 `hop2` cases; every one "top was 1.5") | 539–605 |
| alone, 30 mounts in one host (leg C) | main | 321–340 | — | 544–608 |
| the real pin alone (leg A) | main | 321 | — | 531 |
| the real pin after the 35 suites before it (leg D) | main | 347 | — | 631 |
| whole target, VX-1141's gate (green) | before VX-982 | 478 | 897 ("top was 2.5") | 1,015 |
| whole target, VX-1151's gate (red) | VX-982 + VX-1168 | 481 | 991 ("top was 2.5") | 1,009 |

- **Alone, the pin's ⌘F falls 120–200 ms BEFORE the second correction, on every tree.** No tree moves HOP 1, HOP 2 or ⌘F (per tree: HOP 1 319–334 / 320–330 / 320–327 / 320–330, HOP 2 730–747 / 728–738 / 730–743 / 724–747, ⌘F 548–605 / 541–600 / 539–600 / 541–603 for main / pre / at982 / at1168). Thirty mounts in one host do not move it; the 35 suites before the pin move ⌘F 100 ms later (631 against 531) — still before.
- **In both surviving whole-target logs the pin's ⌘F falls AFTER the second correction AND after its pass** (each story has a `content=` line after `HOP 2`: 4140 in the green, 4160 in the red): 118 ms after the correction in the green, 18 ms in the red. The road up to ⌘F took 2.96 s (green) and 3.15 s (red) from the pin's start, against 1.72 s (leg A) and 2.04 s (leg D) alone; in both gates showing 1's landing settled on its own at ≈1.0 s before the pin's turns reached the line that ends it, where alone the pin ends it at 0.49–0.62 s. The whole target stretches the pin's turns against the landing's clock by roughly 1.7×, enough to carry ⌘F past a second correction that itself moved only from ≈0.74 s to 0.90–0.99 s.
- **The vulnerable window, from all 29 cases with ⌘F after the second correction:** after the correction's pass and 18–66 ms after the correction, STARVED (25 forced, the red gate); before the pass, 27–29 ms after, HELD (2 forced); 118 ms after, HELD (the green gate). The far edge lies somewhere between 66 and 118 ms; nothing measures it finer.

**The reading (READING, from the measured inputs):** in a whole-target run the pin's ⌘F lands about one second into the landing, within roughly 0–120 ms after a small correction the landing makes at 0.9–1.0 s; a shift of tens of milliseconds in either clock decides red or green. That fits a failure seen only in whole-target runs, flipping between runs and nights with no code change to flip it. **What stretches the pin's turns in a whole-target run is NOT SHOWN** — leg E's PRE photo at the pin's place is the first read. Leg D's photo after the 35 suites before the pin shows no backlog (main-queue hop 0.0–0.1 ms, a 20-ms pump 20–22 ms, a 20-ms sleep 20.6–22.2 ms) but 146 windows alive in the host (138 hidden, 106 holding a hosting view); leg C shows each mount of the control body leaving two windows and about 35 MB behind.

**Why only this pin (TRACED).** The pin before it (`ledgerRowSeven…`, the same precondition, never seen red) opens the bar only after its mount, 16 more turns and a wait for block 40's pane to hold the keyboard (`:267`, `:284`, `:289`) — at least 24 turns after its landing began, past that landing's end on either clock. The only other test that opens the bar (`TakesEntryBandTests.swift:570`) waits for the landing to end first. So the Esc pin is the one test that presses ⌘F inside a pending landing (its own comment, `:396–397`, says it does so on purpose).

**A difference the forcing does not reproduce (MEASURED; its cause NOT SHOWN).** After the starve, the red gate's remaining turns ran slow: ≈27 turns (20 starved, 6 staging, 1 Esc) in about 8.1 s from the hand-over to the pin's last host line, ≈0.3 s a turn — against ≥19 turns in 0.98 s in the green (≤52 ms a turn) and ≈45 ms a turn in every forced starved case. It is not a landing armed again after ⌘F: no landing ending was filed after the hand-over in the red pin's span, and Esc's `close()` → `clearArticleLanding()` files any landing still pending (TRACED: `TakesFindController.swift:138`, `TakesArticleScroll.swift:546–559`) — which retires §4's third reading.

### 9.4 Leg D's other red — `TakesExpansionMemoryTests.swift`'s `theWalksNoteLandsOnceAndStays`, `w2MarginGridP25toP35`

**What its lines say (MEASURED, its W2 trace, story and signpost):** 40 blocks, margin grid, fans open from the board's birth; the entry landing to block 35 made 27 aims; her block rested at 20.0, then 19.7, then 17.5 pt from the page's top while the column's height stood still (4848) and the aims climbed from 12 to 26; the watch then corrected once from quiet — "HOP 1 at 610 ms (top was −2.43)" — and the landing settled at 1,138 ms (`hops=1`). The pin holds that this landing never needs a correction (`:1009`, VX-770 W2), so the one correction is the red. This is VX-953's parked margin-grid sighting again (first recorded 2026-11-09, before VX-982 existed).

**Same family or not:** the same subsystem — the Takes article's entry landing correcting a 1–3-pt residual from quiet, the watch and step §9.3 traces — and NOT the same failure. It has no find bar, no focus and no keyboard; its red IS a correction. The Esc pin's correction is routine (in its fixture every landing that lives past ≈0.75 s makes it: 27 of 27 forced, both gates), and its red is the find bar's focus meeting that correction's pass. READING: making the entry landing's small late corrections rarer would shrink both, and would not answer the focus misroute itself. On VX-982 (READING, not traced through SwiftUI): in this world the rail is engaged from the first render (fans open at birth; `TakesBoardView.swift:1010–1019`), so the glide's transaction, keyed to the rail's change, should not fire during the landing.

### 9.5 Can her hands reach it?

**The moment exists in the product (TRACED).** The bar opens through one call (`TakesBoardView.swift:470`, the routed `.find(.show)` — ⌘F, the Edit menu's Find, and whatever routes to it), at any moment of any article landing; every entry into Takes from Write runs a watched entry landing whose small corrections are decided from quiet, a few hundred milliseconds to about a second in. A ⌘F pressed just after a correction's pass is a moment her hands can make.

**That the misroute happens in the app is NOT SHOWN.** Every forced case ran in the inactive test host with no key window; in the app the window is key and the app active, and SwiftUI's focus bridge may resolve differently there. INV-FRONT's legs showed the host can be brought forward (front-L4, L5, L6), so the `hop2` forcing on an activated host — or a DEBUG-traced live walk that times ⌘F after a correction — is the experiment that would settle it.

**What she would see if it does (READING from the traced roads):** the bar appears, its field without a focus ring or caret; her typed letters go to a READ pane, which takes no text; Esc does not close the bar (the bar's Esc is the field's own `.onExitCommand`, `TakesFindBar.swift:55`); ⌘G and the bar's buttons still work (routed and clicked, not focus-bound); a click in the field, or ⌘F again (`:92`, a fresh request), asks again — whether that lands is not measured.

### 9.6 The fix's shapes (none built)

**A pin that reds on today's code — the forcing made a pin.** The Esc pin's showing 2, but in place of the reveal loop, wait for the order every starved case had, by construction rather than by timing: the entry landing's second correction decided (`articleLandingCorrections == 2`); then one forced layout pass and a check that the column reported its re-estimate after it (the landing story's last line a `content=` after `HOP 2`, or the article's content height changed since the correction); then `find.open()` with no await between; then the 20-turn settle, `#expect(model.find.fieldHoldsKeyboard)` and the first responder the field editor, not a `PaneTextView`. Non-vacuity: two corrections counted, the content change seen, block 40's pane live and holding the keyboard at ⌘F. Predicted red — 25 of 25 forced cases that reached this order starved, on all four trees — but the construction itself is untested: it must be run red on today's tree first, and more than once, before anything is built on it.

**Test-side, for the boundary pin — and what it stops pinning.** Let the entry landing end before ⌘F (wait for `model.articleLanding == nil`; the watch settles at its hold, ≈1.0–1.2 s alone). No correction can then meet the bar, and the pin holds only its boundary. It stops pinning that ⌘F inside a pending landing ends the landing and still gives the field the keyboard — which is exactly the race, so it must not land without the red pin above beside it (as a named known issue until a product fix, or as that fix's pin). A-984-18's oracle narrowing (`:431` to "the window, or nothing" with the known issue narrowed to the ring's take) is independent: it stops a starve hiding behind the boundary, and fixes nothing.

**Product-side — hers to rule, reviewed as the editor seam is.** Three roads, by what they change:
- (a) **the request** — the bar asks again while it opens: if the field does not hold the keyboard after the update that inserts it, `fieldFocused = true` once more on the next turn, bounded, and only while nothing of hers has moved the keyboard (`TakesFindBar`, chrome; the cheapest; must never fight a click elsewhere).
- (b) **the sequencing** — `open()` ends the landing and lets the column's pending pass run before the bar is inserted (the bar presented a turn later; `TakesFindController` / `TakesBoardView`).
- (c) **the target** — take SwiftUI's focus bridge out of the road with an AppKit field that makes itself first responder when it attaches (the panes' own attach-claim pattern, C2); the largest, and it changes the focus road the face pins read.
- A fourth, (d), a READ pane that refuses the keyboard unless her click asks, sits in `PaneSurface` itself, reaches selection and copy in every read pane, and is the least contained.
Any of them takes the red pin above as its red-on-old; (a) and (b) need a window showing the field holds in the 25-of-25 order, and a walk showing her ⌘F in the app.

### 9.7 What this reader did not verify

- Leg E: not finished while this section was written; nothing here reads it.
- Why SwiftUI picked block 30's read pane (no realized-row log in the forced legs; SwiftUI's internals).
- Whether the misroute happens with a key window and an active app (every forced case ran inactive).
- Whether a ⌘F adjacent to the FIRST correction starves. The `hop1` forcing never reached it: HOP 1 fell inside the mount (≈320 ms) and the probe opened ≈240–280 ms after it, at the control's moment, as `earliest` did (all with `hopsAtOpen=1`, 539–605 ms). "Every `hop1` held" says nothing about HOP 1.
- Whether the starve needs a CORRECTION's pass or any pass that re-estimates the column: in these cases they are the same pass.
- The whole-target numbers: one red and one green log, from different trees, read in place; per-tree whole-target timing (leg E, F).
- What stretches the pin's turns in a whole-target run, and why the red gate's turns after the starve ran ≈0.3 s each.
