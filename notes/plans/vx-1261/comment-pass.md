# VX-1261 — the final comment pass (A-1261-15; the plan's LIVE STATUS row 6)

**NOT DONE (first line; the pass is CLOSED on its evidence):** no hosted run (none is owed for a comment-only change); `notes/TEXTKIT2_NOTES.md` §3 not edited (not this pass's; the docs ticket F-1261-6 names carries its refinement); the 313 files that gained only the trait's line not reduced (A-1261-15: the grep alone); in the grep's hit files nothing changed but the four falsified claims, so their other history markers stand (FOR THE ORCHESTRATOR 4); the pure stability pins' pre-VX-820 slot fixture not re-measured (a code question, FOR THE ORCHESTRATOR 1); `VariorumUITests/` and `VariorumMobileUITests/` not grepped (the brief names the two unit-test folders).

The brief is `notes/plans/vx-1261-faster-test-runs.md`, COMMENT PASS BRIEF; A-1261-12 and A-1261-15, the FINDINGS (F-1261-6 and F-1261-7 above all) and the ENVIRONMENT TRAPS bind. Comments only: no code line, no string literal (a `@Suite`/`@Test` display name, an `#expect` message, a `print` tag), no identifier changes. `notes/TEXTKIT2_NOTES.md` is not this pass's to edit.

**The pre-pass state:** `5c32e40a8` (the branch's HEAD when this pass began). Every comparison below is against it.

**How the comment rule is applied here** (CLAUDE.md "Comments in code"; the form VX-1202 wrote down for test files, `notes/plans/vx-1202-docs-and-comment-pass.md`, THE COMMENT RULE, AS THIS PASS APPLIES IT): forbidden markers come out — dates, her words, run, unit, batch, ladder, round, walk and leg ids, status words, counts no pin derives, line-number pointers — and the substance stays. A test's ORACLE explanation (why an assertion proves the rule, what red looks like and which revert shows it, why a fixture is shaped as it is) and a measured AppKit/SwiftUI mechanism note are always kept. At most one pointer per comment. A comment that carries none of that and is true is left exactly as it is.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's FINDINGS and ARCHITECT'S RULINGS; `unit-2-leftovers.md` whole; `unit-3-slow-classes.md` section L2; the five files whole) | DONE |
| 1 | The five files: falsified claims corrected in place, comments reduced to what is necessary | DONE (this commit) — the table under PIECE 1; two files edited, three read true and left exactly as they were; both edited files SAME with comments stripped |
| 2 | The grep of A-1261-15's vocabulary over `VariorumTests/` and `VariorumMobileTests/`: every hit with its verdict, falsified claims corrected in place | DONE (this commit) — 101 comment blocks, each with its verdict under PIECE 2; four claims in two files falsified by this run and corrected in place, both files SAME with comments stripped |
| 3 | The proof: the comment-stripped comparison of every touched Swift file against `5c32e40a8`; the coverage scan's headless reading; `build-for-testing` into `DerivedData/vx1261-final`, with no probe in it | DONE (this commit) — PIECE 3: four Swift files, all SAME; the scan 0 uncovered; `** TEST BUILD SUCCEEDED **` at `960a8579b`, no probe in the products |
| 4 | The return; `git status --porcelain` empty | DONE (this commit) |

## PIECE 1 — the five files (A-1261-15's full pass)

| File | What changed | Why |
|---|---|---|
| `LeftWindowsLetGo.swift` | Three sentences, in place. (1) "Late in a whole run one such write costs most of a second" → "With a few dozen suites' leftovers standing, one such write takes most of a second". (2) "It closes and releases nothing" → "It neither closes nor releases the window itself (the runner's pool keeps the shell)". (3) The trait's doc "Every window a test made and left is emptied" → "Every window of the test's own classes that a test made is emptied". | (1) The figure was measured after the 35 Takes suites in a fresh host (F-1261-7: 611–666 ms and 967–1,021 ms a write against 108 real boards), never late in a whole run. (2) The sweep DOES release the content (`contentView = nil` frees the hosting view and its graph — the header's own next lines and F-1261-6); what it never closes or releases is the window's shell (A-1261-12). (3) The class rule: SwiftUI's sheet and popover windows a test causes are made by the test and never emptied. Everything else in the file is the measured mechanism and the rule, true as written, and stays. |
| `LeftWindowsLetGoTests.swift` | Nothing. | Every comment is the pins' oracle (red without the teardown; the runner's never-popped pool holds a window that lived through awaited turns — F-1261-6) or a test's one-line claim, true against the code. |
| `LeftWindowsCoverage.swift` | Nothing. | The scan's rules as its code implements them (blanked comments and literals, the per-file window rule, helpers to a fixed point, non-private top-level helpers, opt-outs). |
| `LeftWindowsCoverageTests.swift` | Nothing. | True: a window a suite without the trait leaves keeps its content for the run (the trait sweeps only windows born after its own test's snapshot); the scratchpad is not scanned. |
| `LibraryControlsFlowTests.swift` | Comments only, 40 hunks (`git diff -U0`). **Markers out:** the run, batch, walk, finding, window and ladder ids (`the VX-283 run, U3`, `U3b`, `U3c`, `13n-c walk's F-R1-1`, `W2`, `T2`, `T3`, `F-1`, `F-2`, `the walker's`, `R1-6`, `R2-3`, `the first window's red`), the date, "the orchestrator's ruling", "RULED", her quoted words in the VX-350 doc (paraphrased as the contract), the appended amendment notes (`*(U3b — CHANGED IN PLACE BY THE RULING…)*`, `*(U3c — ANNOTATED, not rewritten…)*`, `*(U3b: the field's 211 is now…)*`) collapsed into the present sentence, the "it was 1240 with 210" history, and a dangling log path (`u3c/logs/probe-lines.txt`, in no tracked file) replaced by the probe's type name. **One pointer:** the header names the VX-283 record (`notes/plans/fixes/vx-283-sidebar-library-polish.md`), where all three rulings and the R-L/R-S/R-P reverts live (the bare ids P-U3-2 and P-U3-5 collide with another run's ids in QUESTIONS). **Kept whole:** the three mechanisms, every RED ON OLD revert (R-L, R-S, R-P) and what red looked like ("On old: …"), every GUARD's reason, the measured widths and thresholds, the CGFloat-vs-Int macro note, every comment this run wrote (the listing hold, the audit, the one wait, the mount's events). **Claims made true:** see the next table. | A-1261-15 names this file for a full pass; CLAUDE.md's comment rule as VX-1202 applied it to test files. |

**Claims in `LibraryControlsFlowTests.swift` that were false, corrected in place:**

| Where | Was | Now | What made it false |
|---|---|---|---|
| The typing pin's fallback (inline, in `typingWithThePanelOpenNeverChangesTheLineCount`) | "The field editor's road did not reach the binding in this host" | "The keystrokes did not reach the model as typed: in this host a later chunk replaces the field's text rather than adding to it (the field editor selects the text when the field becomes first responder again), so the same text goes through the binding itself" | **This run measured it** (`unit-3-slow-classes.md`, WINDOW 1, READ): every `[library rig typed]` line shows the binding ran inside the insert, the query at the insert's return holding the chunk alone — the fallback fires because the chunk replaced the text. |
| The probe's doc (`LibraryControlsU3cProbe`) | the row's height "as the SWEEP read it (right after the act's own settle) and again after a settle that waits for the search to land and the row to hold still" | "as the SWEEP reads it (right after the act's own wait) and again after `settleLanded`'s further waits, until the row's frame holds" | **This run** made the act's own `settle` the event wait (the search landed, the row held still), so the old contrast no longer holds (unit 3's FOR THE ORCHESTRATOR 3). |
| The probe's doc and `states(room:)`'s doc | "the sweep's seven, verbatim" / "The sweep's seven states VERBATIM" | "the sweep's states without its `order ▾` picks, verbatim" | VX-820 added three `order ▾` picks to the sweep's states (now ten); the probe's list is the other seven. |
| The header's stable-widths paragraph; the typing pin's doc | "the relevance label wrapped…", "the relevance label carried no line limit", "the label holds one line", "the sort slot stays one line (the relevance label then; the `order ▾` door since VX-820)" | "the sort slot's label wrapped…", "the slot's label carried no line limit", "the slot holds one line", "the sort slot stays one line (the `order ▾` door while searching — VX-820)"; R-S's third part "the slot label's line policy removed" | VX-820 replaced the plain relevance label with the `order ▾` door (`LibraryCatalogView`, one line by `VoicedMenu`'s policy); the label no longer exists. |
| `Read.sortSlot`'s doc | "the door, or the relevance label" | "the `sort ▾` door, or the `order ▾` door while searching" | VX-820, as above. |
| `withThePanelOpenTheDefaultWindowHasOneLineCount`'s doc | "Every sort × direction, the relevance label, a typed word and a question longer than the prompt" | "Every sort × direction, a typed word, a question longer than the prompt and the `order ▾` door's picks" | Its acts are `states` (which carry the order picks since VX-820) plus every sort × direction. |
| `VX350NarrowLibraryTests`' doc | every state "(three sorts, a typed word, a question past the prompt, empty again)" | "(three sorts, a typed word, a question past the prompt, the `order ▾` door's picks, empty again)" | VX-820 added the three order picks to its `states`. |
| `theDecisionIsOneAnswerPerWidthWhateverTheSortSlotShows`' doc | "Every form the slot can take (…, the relevance label)" | "Every form the slot was measured in (…, and the plain relevance label the `order ▾` door replaced — VX-820)" | The pure pin's five fixed widths were measured when the slot held that label (the commit that wrote it, `a33f09b86`); the slot can no longer take it. FOR THE ORCHESTRATOR 1. |
| The offscreen-thresholds doc | "the in-app Terminal row measures ≈20 pt wider than this harness (U3's first window: the field 222 where these numbers give 242), so a wider sidebar…" + the appended annotation | one present statement: the harness's thresholds, the in-app pickers' widths, the in-app thresholds pinned by the guard below | The appended annotation already said the "≈20 pt" reading was the scope picker; the superseded sentence is gone and the annotation is now the sentence. |

## PIECE 2 — the grep of A-1261-15's vocabulary (MEASURED by the kept script; the verdicts TRACED, each block read whole)

**How it was searched.** `probes/comment-grep.py.txt`, read-only, over every Swift file under `App/Variorum/VariorumTests/` and `App/Variorum/VariorumMobileTests/` (the ignored `scratchpad/` skipped; the five files of piece 1 skipped, as they were read whole there). It reads COMMENTS ONLY — `//` and `/* */`, never code or a string literal — and reports each hit as its whole comment block. Four classes, A-1261-15's words: **holder** — who holds a dropped window, autorelease pools and the test body (`autorelease`, the runner's or the main thread's pool, never-popped, a drained pool, "held by the runner"); **left** — leftover or left windows and views (leftover, a left window/view/mount/board, "left behind", leaves a window, piles up, accumulates); **released** — a mount released after its test (released, deinit, freed, let go, teardown, outlives, survives, kept alive, retained), counted only in a block that also names a window, mount or view AND a test's boundary (the next test, the test's end, an earlier test, the run); **settle** — the Library rig's settles (`settle`, a fixed wait, `0.35`), counted only in a block about the Library, its catalog or its controls rig. The first, unnarrowed run read 1,107 blocks, nearly all noise ("the Pool" is a surface, `settle` a helper name in hundreds of suites, a key "released"); the narrowed run reads **101**. A second sweep, for a window or mount "is released when closed" with no boundary word (F-1261-2's shape), found 7 blocks, none about a test's leftovers (`BlockHistoryHostTests.swift:151`, `BlockHistoryPaneTests.swift:33` and `:103`, `LibrarySearchCommitsFacetTests.swift:161`, `ShellChromeTests.swift:104`, `MobileDeletionTests.swift:336`, `MobileNoteOpenOnceTests.swift:675` — product claims of an editor or a panel gone from a surface, and a phone probe). Outside the grep, `CommentPanelHostLifecycleTests.swift` was read for every comment naming the runner (its line 418's claim is the fourth correction below). No comment outside the rig's own file describes the Library controls rig's settles; `VX350SearchToggleMountTests` keeps its own fixed settle in code with no comment claiming to share the rig's (unit 3's FOR THE ORCHESTRATOR 1 owns it), and `NoteRowSelectionTests.withCatalog` is an unrelated helper of the same name.

**The claims this run falsified, corrected in place (comments only; nothing else in these files changed):**

| Where | Was | Now | What falsified it |
|---|---|---|---|
| `CommentPanelHostLifecycleTests.swift`, the header's VX-229 paragraph | "even with every turn drained in its own `autoreleasepool` (u5c) — its cause is UNTRACED (not the pool this rig drains)" | "…(u5c): each time a test awaits, AppKit's window work autoreleases every window — the dismissed hosts' sheet and popover windows, which hold the panels, among them — into the runner's never-popped main-thread pool, which no pool of this rig reaches (`notes/plans/vx-1261/unit-2-leftovers.md`, PIECE 1)" | F-1261-6: traced to the holder — VX-229's `CommentsPanelModel` is held by `SheetHostingView._rootView.content.storage` of a dismissed `SheetPresentationWindow`, and those windows sit in the runner's pool (unit 2, PIECE 1's chain). |
| `CommentPanelHostLifecycleTests.swift`, `CommentHostRig.turns(_:)`'s doc ("One DRAINED turn") | "…whatever that work autoreleases (a dismissed popover's or sheet's window, its hosting controller) drains at the turn's end… A `Task.yield` keeps the test task's own continuations fair." | "…what the slice itself autoreleases drains at the turn's end… The `Task.yield` that keeps the test task's own continuations fair hands that loop a pass too, and one pass is enough: AppKit's window work there autoreleases every window, the dismissed hosts' among them, into that pool — so these turns do not free a dismissed panel either." *(Its "one pass is enough" claimed more than was measured; reworded by ladder round 1's m2 to "hands that loop passes too, and AppKit's window work there autoreleases every window … (a window outlived its test after three awaited yields, the fewest measured)".)* | Unit 2's PIECE 1 variants: three awaited `Task.yield()`s are enough for a window to outlive its test (V4; fewer was not measured), and VX-229's own drained shape followed by three awaited yields keeps window, hosting view and model alive (V9: w1 h1 m1). |
| `CommentPanelHostLifecycleTests.swift`, `aDismissedPopoverLetsGoOfItsPanelsModelAndItsObservation`'s doc | "The drained-pool turns are what make the runner model the app here (W1's red was the runner's own retention)." | "The drained-pool turns model the app's pool per event for what each slice autoreleases; they do not reach the runner's own retention (W1's red, the file's header)." | The same measurement; and the sentence contradicted the cell's own known issue (the runner retains with the drained turns in place). |
| `TakesEntryBandTests.swift`, inside `theEntryLandingFlashesItsRowOnceItArrives` | "(Keyed by THIS board — a dropped board of an earlier test can outlive it in the runner's autorelease pool, TEXTKIT2 §3's C8 note.)" | "(Keyed by THIS board — the oracle is process-wide, and only this board's records answer the claim; an earlier test's board is emptied when its test ends, `.leftWindowsLetGo`.)" | This run's teardown: an earlier test's board, mounted in a window of the test's classes, has its content cleared at its test's end — hosting view, graph and models freed (window 2: 0 of 147 test windows holding content after the slice); the suite carries the trait and the coverage scan pins it on every window-making suite. The oracle is reset at this test's start, so the key's remaining reason is that the table is process-wide. |

**The blocks read TRUE against this run's findings (the reason each stands):**
- 1 `ArrivalsDoorPlacementTests.swift:88` — a book view's teardown "past the test's dependency scope": with the trait the sweep still runs after the test body, outside its `withDependencies` scope.
- 3 `AutosaveRegistryLifecycleTests.swift:138` — the dead view's text stack in "a main-thread autorelease pool the test runner keeps open under async test bodies", alive for the run: F-1261-6 in substance (the pool held 1,344 text stacks after the Takes slice, one entry each); the suite makes no window.
- 4, 5 `BoardCommentGutterTests.swift:381`, `:432` — a closed board's hosting view alive within ONE test (two boards in one session); the trait acts only at the test's end.
- 7 `BookLeavingSavepointTests.swift:1` — an unmounted editor's model alive "for the rest of the async test body", its text stack in the pool the runner keeps open: bounded to the test body, and F-1261-6.
- 19 `CommentPanelHostLifecycleTests.swift:152` — window lookups autorelease, so the predicate runs in a pool.
- 20 `DebugOracleTeardownTests.swift:1` — a closed mount's late `onDisappear`, including in a later test's world: still possible for SwiftUI's own sheet and popover windows, which the trait never empties (this file's sibling measured a dismissed sheet whose `.onDisappear` never ran in the runner).
- 85, 86, 87, 88, 90, 91, 92, 93, 98, 100 (the phone's tests) — the phone harness's own leftovers, first responders and per-frame pool drains; this run measured the Mac test host only and its trait is the Mac target's.

**Every block, with its verdict** ("out" = the words matched but the claim is not about a test's left window, the runner's pool or the Library rig's settles: a product behaviour; churn or cost arithmetic; another rig's own settle; the product's Pool surface; a value remembered in the shared defaults or container; the test host named as the dev-store app):

| # | Block | Class | Verdict |
|---|---|---|---|
| 1 | `VariorumTests/ArrivalsDoorPlacementTests.swift:88-91` | released | TRUE |
| 2 | `VariorumTests/AutosaveCoordinatorTests.swift:153-153` | left | out: churn or cost |
| 3 | `VariorumTests/AutosaveRegistryLifecycleTests.swift:138-161` | holder,released | TRUE |
| 4 | `VariorumTests/BoardCommentGutterTests.swift:381-394` | left | TRUE |
| 5 | `VariorumTests/BoardCommentGutterTests.swift:432-434` | left | TRUE |
| 6 | `VariorumTests/BoardCommentGutterTests.swift:663-677` | released | out: product |
| 7 | `VariorumTests/BookLeavingSavepointTests.swift:1-48` | holder | TRUE |
| 8 | `VariorumTests/BookMastheadFitsItsColumnTests.swift:1-42` | left | out: product |
| 9 | `VariorumTests/BookOpenDoorTests.swift:1-38` | left | out: product |
| 10 | `VariorumTests/BookOutlineLandingTests.swift:614-622` | settle | out: another rig's settle |
| 11 | `VariorumTests/BookViewTests.swift:370-379` | left | out: product |
| 12 | `VariorumTests/CanvasBankTests.swift:327-333` | settle | out: another rig's settle |
| 13 | `VariorumTests/CanvasDragTests.swift:143-162` | settle | out: another rig's settle |
| 14 | `VariorumTests/CaptureFocusReportTests.swift:1-43` | settle | out: another rig's settle |
| 15 | `VariorumTests/CaptureUndoAndFocusTests.swift:1-45` | released | out: product |
| 16 | `VariorumTests/CaretPressTests.swift:251-252` | settle | out: another rig's settle |
| 17 | `VariorumTests/CommentPanelHostLifecycleTests.swift:1-40` | holder | **FALSIFIED — corrected** |
| 18 | `VariorumTests/CommentPanelHostLifecycleTests.swift:122-130` | holder | **FALSIFIED — corrected** |
| 19 | `VariorumTests/CommentPanelHostLifecycleTests.swift:152-153` | holder | TRUE |
| 20 | `VariorumTests/DebugOracleTeardownTests.swift:1-26` | left,released | TRUE |
| 21 | `VariorumTests/EditorChurnCostTests.swift:97-108` | left | out: churn or cost |
| 22 | `VariorumTests/EditorChurnCostTests.swift:113-117` | left | out: churn or cost |
| 23 | `VariorumTests/EditorSeamCostTests.swift:1-37` | left | out: churn or cost |
| 24 | `VariorumTests/EditorSeamCostTests.swift:122-123` | left | out: churn or cost |
| 25 | `VariorumTests/EditorSeamCostTests.swift:224-232` | left | out: churn or cost |
| 26 | `VariorumTests/EditorSessionTests.swift:123-123` | left | out: product |
| 27 | `VariorumTests/EditorUndoLifecycleTests.swift:1-27` | released | out: product |
| 28 | `VariorumTests/EditorUndoLifecycleTests.swift:115-116` | settle | out: another rig's settle |
| 29 | `VariorumTests/FanBadgePlacementTests.swift:500-515` | released | out: product |
| 30 | `VariorumTests/FannedDefaultsTests.swift:538-551` | left | out: product |
| 31 | `VariorumTests/FindAndReplaceTests.swift:217-219` | left | out: churn or cost |
| 32 | `VariorumTests/IndexLandingCaretTests.swift:168-171` | left | out: a remembered value |
| 33 | `VariorumTests/IndexLandingCaretTests.swift:262-263` | left | out: a remembered value |
| 34 | `VariorumTests/InlineHeightReportTests.swift:1-23` | left | out: product |
| 35 | `VariorumTests/JekyllTakemaniaSeedTests.swift:242-243` | left | out: product |
| 36 | `VariorumTests/LibraryDayFilterTests.swift:394-403` | left | out: product |
| 37 | `VariorumTests/LibraryInfiniteScrollTests.swift:249-260` | settle | out: another rig's settle |
| 38 | `VariorumTests/LibraryPortabilityDoorTests.swift:1-24` | settle | out: product |
| 39 | `VariorumTests/MarkdownCaretFaceTests.swift:496-501` | left | out: product |
| 40 | `VariorumTests/MarkdownFaceTests.swift:223-225` | left | out: product |
| 41 | `VariorumTests/NoteBoxTests.swift:83-83` | left | out: product |
| 42 | `VariorumTests/NoteMemoryDefaultsTests.swift:37-38` | left | out: a remembered value |
| 43 | `VariorumTests/OriginBlockDoorTests.swift:1-39` | released | out: product |
| 44 | `VariorumTests/OutlineLandingTeardownTests.swift:111-126` | released | out: product |
| 45 | `VariorumTests/PaneSplitTests.swift:465-466` | left | out: product |
| 46 | `VariorumTests/PoolPageTests.swift:1-11` | holder | out: the product's Pool |
| 47 | `VariorumTests/PrinceFreshStoreTests.swift:1-24` | released | out: the test host as the app |
| 48 | `VariorumTests/PrinceFreshStoreTests.swift:151-155` | settle | out: product |
| 49 | `VariorumTests/QuickEntryLaunchFocusTests.swift:1-49` | settle | out: another rig's settle |
| 50 | `VariorumTests/QuickNoteTests.swift:60-69` | holder | out: the product's Pool |
| 51 | `VariorumTests/QuitPurgeQuiesceTests.swift:1-24` | released | out: product |
| 52 | `VariorumTests/RestoreLandingRewriteHopTests.swift:1-51` | left | out: product |
| 53 | `VariorumTests/ReturnKeyTraceTests.swift:978-986` | left | out: product |
| 54 | `VariorumTests/ReturnKeyTraceTests.swift:1298-1307` | left | out: product |
| 55 | `VariorumTests/SearchBandQuoteBesideATagTests.swift:1-23` | left | out: product |
| 56 | `VariorumTests/SettingsTitleClearanceTests.swift:1-33` | released | out: product |
| 57 | `VariorumTests/SideColumnTests.swift:1-21` | settle | out: another rig's settle |
| 58 | `VariorumTests/SidebarSectionWindowTests.swift:685-687` | settle | out: another rig's settle |
| 59 | `VariorumTests/SidebarSectionWindowTests.swift:976-987` | settle | out: another rig's settle |
| 60 | `VariorumTests/SurfaceSizeMemoryTests.swift:339-339` | left | out: a remembered value |
| 61 | `VariorumTests/SurfaceSizeMemoryTests.swift:671-673` | left | out: a remembered value |
| 62 | `VariorumTests/TakesArticleScrollTests.swift:2232-2234` | left | out: product |
| 63 | `VariorumTests/TakesArticleScrollTests.swift:2349-2351` | left | out: product |
| 64 | `VariorumTests/TakesBoardSoakTests.swift:78-88` | left | out: product |
| 65 | `VariorumTests/TakesEntryBandTests.swift:535-536` | holder,released | **FALSIFIED — corrected** |
| 66 | `VariorumTests/TakesExpansionMemoryTests.swift:1-31` | released | out: product |
| 67 | `VariorumTests/TakesSlotDragTests.swift:183-191` | settle | out: another rig's settle |
| 68 | `VariorumTests/TourTests.swift:1-26` | released | out: the test host as the app |
| 69 | `VariorumTests/TutorialWalkTests.swift:2108-2112` | holder | out: the product's Pool |
| 70 | `VariorumTests/TutorialWalkTests.swift:3561-3583` | left | out: product |
| 71 | `VariorumTests/TypedReturnTests.swift:202-210` | left | out: product |
| 72 | `VariorumTests/VisualWalkProbeTests.swift:1-17` | released | out: the test host as the app |
| 73 | `VariorumTests/WindowsTests.swift:1-36` | released | out: product |
| 74 | `VariorumTests/Protection/ProtectionPairRetentionTests.swift:1-20` | left | out: product |
| 75 | `VariorumTests/Protection/ProtectionPairRetentionTests.swift:100-102` | left | out: product |
| 76 | `VariorumTests/Protection/RoadLockRouteTests.swift:94-98` | left | out: product |
| 77 | `VariorumTests/Protection/RoadLockRouteTests.swift:130-130` | left | out: product |
| 78 | `VariorumTests/Protection/RoadLockTests.swift:47-51` | left | out: product |
| 79 | `VariorumTests/Protection/RoadLockTests.swift:56-56` | left | out: product |
| 80 | `VariorumMobileTests/MobileCrossBlockEditTests.swift:133-141` | released | out: product |
| 81 | `VariorumMobileTests/MobileEditRoutingTests.swift:710-712` | left | out: product |
| 82 | `VariorumMobileTests/MobileEditRoutingTests.swift:736-750` | left | out: product |
| 83 | `VariorumMobileTests/MobileEditorSeamCostTests.swift:49-54` | left | out: churn or cost |
| 84 | `VariorumMobileTests/MobileEditorTests.swift:642-650` | left | out: product |
| 85 | `VariorumMobileTests/MobileHerPathsPerfTests.swift:1-104` | left,released | TRUE (phone) |
| 86 | `VariorumMobileTests/MobileHerPathsPerfTests.swift:1108-1108` | released | TRUE (phone) |
| 87 | `VariorumMobileTests/MobileLivenessTests.swift:1082-1089` | released | TRUE (phone) |
| 88 | `VariorumMobileTests/MobileMarkdownCaretTests.swift:53-54` | released | TRUE (phone) |
| 89 | `VariorumMobileTests/MobileNavigationTests.swift:479-486` | left | out: product |
| 90 | `VariorumMobileTests/MobilePerfWalkTests.swift:255-261` | holder,left | TRUE (phone) |
| 91 | `VariorumMobileTests/MobilePerfWalkTests.swift:310-311` | holder | TRUE (phone) |
| 92 | `VariorumMobileTests/MobilePerfWalkTests.swift:669-680` | holder | TRUE (phone) |
| 93 | `VariorumMobileTests/MobileStructuralFlightFenceTests.swift:1-45` | left | TRUE (phone) |
| 94 | `VariorumMobileTests/MobileTabBarStaysStillTests.swift:1-34` | settle | out: another rig's settle |
| 95 | `VariorumMobileTests/MobileTabBarTests.swift:1-33` | left,settle | out: another rig's settle |
| 96 | `VariorumMobileTests/MobileTabBarTests.swift:391-399` | left | out: product |
| 97 | `VariorumMobileTests/MobileTakeStructureTests.swift:553-560` | left | out: product |
| 98 | `VariorumMobileTests/MobileTimingTests.swift:1-27` | left | TRUE (phone) |
| 99 | `VariorumMobileTests/MobileTutorialWalkTests.swift:572-575` | left | out: product |
| 100 | `VariorumMobileTests/MobileTypedTextFaceTests.swift:1-51` | left | TRUE (phone) |
| 101 | `VariorumMobileTests/MobileUnarmedEditRoutingTests.swift:130-134` | left | out: product |

Tally: **FALSIFIED — corrected** 3 · TRUE 7 · TRUE (phone) 10 · out: a remembered value 5 · out: another rig's settle 14 · out: churn or cost 8 · out: product 48 · out: the product's Pool 3 · out: the test host as the app 3

## PIECE 3 — the proof that it is comments only (MEASURED)

- **The comment-stripped comparison.** `probes/comment-strip.py.txt` (read-only; kept as text): each file's CODE — every comment removed, every string literal kept byte for byte (interpolations, raw and multi-line literals followed), the code's whitespace runs collapsed to one space — from `git show 5c32e40a8:<path>` against the working file. Its own check before use, on a constructed source: a comment edit and a comment removed whole read SAME; a code edit, a plain literal edit, an edit inside an interpolation's nested literal, a raw literal edit and a multi-line literal edit (including a `//` inside one) each read DIFFERS; the five untouched files read SAME. **The run, over every Swift file `git diff --name-only 5c32e40a8 HEAD -- '*.swift'` lists (four), exit 0:**
  - `SAME App/Variorum/VariorumTests/CommentPanelHostLifecycleTests.swift` (comment lines 164 → 171; lines 659 → 666)
  - `SAME App/Variorum/VariorumTests/LeftWindowsLetGo.swift` (46 → 46; 116 → 116)
  - `SAME App/Variorum/VariorumTests/LibraryControlsFlowTests.swift` (400 → 399; 1,446 → 1,445)
  - `SAME App/Variorum/VariorumTests/TakesEntryBandTests.swift` (152 → 153; 643 → 644)
  The only other files changed since `5c32e40a8` are this record and its two kept scripts. No `@Suite`/`@Test` display name, `#expect` message, `print` tag or identifier changed (they are literals or code, which the comparison keeps).
- **The coverage scan's headless reading.** `LeftWindowsCoverage.swift` compiled as it stands (`swiftc -Onone`, with a three-line driver in the session's scratch: `sources(in:skipping: ["scratchpad/"])`, then `scan(_:optOuts: [])`) over `App/Variorum/VariorumTests/`: **"left-windows coverage: 872 files, 316 make a window, 344 helpers, uncovered 0, unparsed 0"** — unit 2's reading exactly. (The scan blanks comments before it reads, so no comment can move it; this is the brief's check that it still holds.)
- **The products.** `xcodebuild -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1261-final build-for-testing` from `App/Variorum/`, a fresh products folder, at `960a8579b` (the comment pass's final code; every later commit is notes only): **`** TEST BUILD SUCCEEDED **`**, exit 0, 0 errors (224 warning lines in the log, not compared against an earlier build's). Run description `DerivedData/vx1261-final/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`; 3.2 GB. **No probe in them:** before the build `App/Variorum/VariorumTests/scratchpad/` did not exist and `git status --porcelain --ignored App/Variorum/VariorumTests` was empty; in the built `VariorumTests.xctest/Contents/MacOS/VariorumTests`, `strings -a` finds 0 lines matching `U2CENSUS|U2BPROBE|U2PROBE|U1PROBE|ZZ VX-1261|VX1261_PROBE` and `nm -a` 0 symbols matching `ZZVX1261|U2Census|U2bAProbe|U2bBProbe|U1Probe`; the positive controls are present (1,224 `LeftWindowsLetGo` symbols; the rig's `VARIORUM_LIBRARY_RIG_AUDIT` string). The build log is `DerivedData/vx1261-final-build.log` (ignored).

## THE RETURN

- **Files and what changed:** PIECE 1's table (two of the five files edited; three read true and unchanged) and PIECE 2's correction table (two more files, four claims).
- **The grep's hits and verdicts:** PIECE 2 — 101 blocks: 3 falsified and corrected (four claims, one found beside them in the same file), 17 true (7 on the Mac, 10 the phone's own), 81 out of the vocabulary; plus the 7-block release-claim sweep, all out.
- **The proof:** PIECE 3.
- **Final SHA:** the commit that carries this section (the code is `960a8579b`'s); **products:** `App/Variorum/DerivedData/vx1261-final`.

## FOR THE ORCHESTRATOR

1. **A pure pin's fixture predates VX-820 (a test-code question, not a comment's).** `LibraryControlsFlowRuleTests.theDecisionIsOneAnswerPerWidthWhateverTheSortSlotShows` and `aOneLineRowNeverPutsTheFieldUnderItsFloor` run the rule over five fixed slot widths per voice (Terminal 103 · 157 · 160 · 174 · 181; Study 72 · 112 · 117 · 127 · 134), measured offscreen when the search's slot was the plain relevance label. The `order ▾` door's forms are measured live against `sortWidest` by `theSortSlotIsCountedAtItsWidestForm`, so the widest the rule counts is still guarded; but the pure stability pins have never seen the order door's narrower forms. Whether to re-measure the fixture is a code change — a ticket, or nothing. The comment now says what the fixture is.
2. **The other comments that cite `notes/TEXTKIT2_NOTES.md` §3 for the runner's pool** (`AutosaveRegistryLifecycleTests.swift`, `BookLeavingSavepointTests.swift`, `CommentPanelHostLifecycleTests.swift`) read true in substance and stay; when the docs ticket F-1261-6 names refines §3 (the autoreleases come from AppKit's passes during a test's awaits, not from the body's synchronous code), their pointers stay valid.
3. **A READING for the ladder, not a comment matter:** the sweep's `contentView = nil` runs after the test body, so whatever SwiftUI teardown it triggers (a view's `onDisappear`) runs outside the test's own `withDependencies` scope. Nothing measured shows harm (row 2w's whole run passed, and `DebugOracleTeardownTests` pins that a late teardown takes only its own record); it is noted because `ArrivalsDoorPlacementTests`' comment names the same class (a teardown past the test's dependency scope).
4. **Markers left in the grep's files by the brief's rule** ("change nothing else in those files"): `CommentPanelHostLifecycleTests.swift` still carries its run and leg ids and a date around the corrected sentences (`VX-282 U5`, `W1`, `u5b`, `u5c`, `2026-10-14`); the other hit files' history markers were not this pass's.
