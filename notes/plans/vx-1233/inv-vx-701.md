# INV-701 — the Esc pin (VX-701) against VX-982's diff

**NOT DONE BY THIS INVESTIGATOR (first line, kept current):** no hosted run of any kind — no `xcodebuild test`, no `test-without-building`, nothing on screen (the stage is the orchestrator's; every leg below waits for its GO); no fix of any kind; no tracked source or test file changed; nothing written to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md` or Linear.

Unit INV-701 of the VX-1233 sitting (`notes/plans/vx-1233-dec-5-sitting.md`, INV-701 BRIEF). The pin: `TakesFindBoardTests.escWithNoBuiltPaneForTheRingIsANamedBoundary`, its `:400` precondition ("the field took the keyboard") with `:428` ("Known issue was not recorded"). Her question: did VX-982 (merge `12ab7cea2`, first parent `ea1651659`) change this failure's mechanism or its odds?

Evidence classes, on every claim: **TRACED** (in code, hop by hop) · **MEASURED** (in a named run or log) · **READING** (not yet proven). PENDING marks what a window owes.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the sitting record whole; `SessionResiliencyProtocol`; TEXTKIT2 §0, §3's 27.0 findings, §4; the vx-984 record's FOR A LATER READER and UNIT 4 RECORD whole; the VX-984 probe source; the vx-982 record's FOR A LATER READER and merge gate; `TakesFindBoardTests.swift` whole; `TakesFindController`, `TakesFindBar`, `PaneSurface`'s keyboard claims) | DONE |
| 2 | Step 1 — the static trace: VX-982's diff hunk by hunk against the pin's road | DONE (this commit) — §2 |
| 3 | Step 1 — the serial host's run order, from a real log; VX-982's suites before the pin and what each can leave | DONE (this commit) — §3 |
| 4 | Step 1 — the one red and one green whole-target log still on disk, read side by side | DONE (this commit) — §4 |
| 5 | Step 1 — what the static trace says about her question, and what it cannot | DONE (this commit) — §5 |
| 6 | Step 2 — the probe written (throwaway, ignored path) and the products built headless | NOT STARTED — §6 will carry the products' paths and SHAs |
| 7 | Step 2 — the window plan with each leg's predicted reading | NOT STARTED — §7 |
| 8 | The window's legs (the orchestrator's GO) | NOT STARTED |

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
