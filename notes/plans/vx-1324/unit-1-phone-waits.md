# VX-1324 UNIT 1 — the phone's fixed waits wait for their events (VX-1266; session 1a)

**NOT DONE (first line, kept current):** session 1a has done piece 1 (the trace) and piece 2's builds (the BEFORE and PROBE products) and its WINDOW PLAN, and said READY; the window has NOT run (it waits for the GO). Nothing is converted: no test, helper or wait in the committed tree has changed. THE PROPOSAL (piece 3) waits for the window; pieces 4–6 wait for the architect's ruling.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 1 BRIEF, SESSION 1a; its BINDING PRINCIPLES (S-1…S-6, VX-1260's H-1…H-5), A-1324-1…11, the review foci and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; `vx-1261/unit-4-phone.md` whole; `vx-1261/unit-3-slow-classes.md` L2 whole; VX-1260's H-1…H-5; `HostedEventWait.swift`; the phone harness whole — `MobileSurfaceDriver.swift`, `MobileRenderedPixels.swift`, `MobileEditorTestSupport.swift`; the eight suites whole; the target's predicate waits; the product views and models the acts drive, as far as naming each act's event) | DONE |
| 1 | Piece 1 — the trace (the harness mounts and the eight suites, every fixed-settle site classed and its event named) | DONE (this commit) — 248 sites in eight suites, every one classed; the shapes table; four sites without a readable positive signal and one CLAIM window named |
| 2 | Piece 2 — the BEFORE products, the probe products, the WINDOW PLAN; READY | READY (this commit) — BEFORE `DerivedData/vx1324-u1-before` (`37bce4a67`) and PROBE `DerivedData/vx1324-u1-probe` (the probe on `6be259c65`, the same code) built; the probe's three files restored, `git diff -- App` empty; **the window (B1–B3, PROBE, D) waits for the GO** |
| 3 | Piece 3 — THE PROPOSAL; PROPOSAL | NOT-STARTED (after the window is read) |
| 4–6 | The build, nothing pins less, measured | NOT-STARTED (after the architect's ruling) |

## QUIET (dec11, through the orchestrator)

- **19:22 2026-12-13 — QUIET called** (about two hours: another effort's timing window, then a merge gate). The BEFORE build already running finished under it, as told (`** TEST BUILD SUCCEEDED **`, exit 0). No build or test has started since. The probe products wait for the lift.

## PIECE 1 — THE TRACE (TRACED; product files read only)

### The shapes (each act's event, named once; the site tables below point at these)

Every site below is a fixed `settle(N)` (turns of a 20-ms sleep, a yield and a forced layout pass; about 23 ms a turn — `vx-1261/unit-4-phone.md`). The CLASS is the brief's: **PRESENCE** (the read is of a thing that must exist — the wait is for that thing), **ABSENCE** (the positive event that must come first is named), **GEOMETRY / PIXELS** (the positive event, then the frames holding across one more forced pass), **STORE** (the model's or the store's own state).

| Shape | What the act is (TRACED) | The event the next read depends on | Class |
|---|---|---|---|
| **K0** | The harness mount: `withHostedSurface` / `withSceneSurface` / `MobileFilterRowGeometryTests.withHostedRow` settle 20 turns before the body (`MobileSurfaceDriver.swift`, `MobileRenderedPixels.swift`, the rig's own loop) | The tree's first laid-out frame — and whatever store read the view's `.task` starts, which has NO generic signal: each view's own load is K1 | PRESENCE (+ STORE per view) |
| **K1** | The body's first settle after a mount whose view starts a store read: the tray section's `.task { model.start() }` (an observation; `MobileNoteTrayModel.loaded` raised by `adopt`); the block list sheet's `.task { model.start() }` (an observation; `rows` written by `adopt`, no loaded flag); the Trash's `.task(id: restartToken) { startTrash() }` (`trashListingLoaded`, lowered at each restart, raised by the answer); the Archive's `.task { start() }` (`archived` written, no flag); Versions' `.task { load() }` (a one-shot read; `versions` written, no flag); the Library's `.task(id: hold) { hold(_:) }` (the listing landed; `landedWing[listing]`, `booklessLoaded`) beside a shelf model the TEST starts; the shell's Bookcase (its shelf model's observation); Write (`MobileWriteScreen`: the editor loaded by the test before the mount, then the top's own `.task(id:)` reads — membership, tags, references) | That view's own load has landed (the model fact) AND the tree shows it (the row or the empty line the next line reads). A write the model does not flag (block list, Archive, Versions) is seen by `withObservationTracking` on the written property, armed before the mount — a write is seen even when the value is equal (an empty listing) | STORE then PRESENCE |
| **A-SHEET** | A door raising a SwiftUI `.sheet` (UIKit's modal presentation, animated) | `host.presentedViewController` is the sheet (not an alert), its transition finished (`isBeingPresented == false`, no finite animation in flight), and its tree holds the label the next line reads; plus K1 when the sheet's content starts a read | PRESENCE |
| **A-POPOVER** | Write's stack door (`MobileWriteView.stackDoor`: `.popover(isPresented: $stackOpen)`) | The popover presented, its rows ("Blocks", "Lenses", …) in the tree | PRESENCE |
| **A-POP→SHEET** | A row of the stack popover: `stackOpen = false`; the popover's `onDisappear` spawns `Task { blocksPresented / lensesPresented = true }` (`openStackChoice`) | The popover gone AND the chosen sheet presented and settled with its label (and its content's read, K1) | PRESENCE |
| **A-DONE** | A sheet's Done / a programmatic dismiss | `presentedViewController == nil` (the dismissal completed); then whatever the dismissal starts (Write's blocks sheet `onDismiss` → `Task { lenses.refresh() }`) | ABSENCE of the sheet, positive event = the dismissal's completion |
| **A-ALERT** | A door raising `.alert` / a confirm (UIKit `UIAlertController`) — a synchronous model flip (`pendingConfirm`, `deleteConfirmPresented`, `pendingRestore`) or, for Empty Trash, a `Task` that reads the counts first (`requestEmptyTrash`) | `surface.presentedAlert != nil` (title, message and actions exist at presentation) | PRESENCE |
| **A-CONFIRM** | `tapAlertAction` / `activateAlertAction`: the action's handler spawns `Task { … }` (a purge, a delete road, a restore) | The act's own landing — the model's `status` / `receipt` set by the road's last line, or the road's final write (`isSelecting` false on a landed delete; the `versions` re-read after a verb); then the listing's re-delivery where the next line acts on the listing | STORE |
| **A-TASK** | A row's Button spawning `Task { await model.act() }` (Put back, Un-archive, Save a Version) | The act's landing: `status` / `receipt` / `statusMessage` set after the op's transaction | STORE |
| **A-STATE** | A synchronous model or `@State` flip re-rendering in place (the takes disclosure, picking mode, a row toggle, a segment, a filter whose rows are already in memory, the reader's back door) | The flip's model fact (synchronous) and the tree showing what the flip makes appear (the next line's label) | PRESENCE (an ABSENCE read names the label that appears) |
| **A-RESTART** | A change that restarts a `.task(id:)` query: the Trash's kind filter (`restartToken`), the Library's sort and its bookless and scraps filters | The RESTARTED query's first answer — never the old answer still standing: the Trash's `trashListingLoaded` is still true from the old query until the task restarts, so the wait is for a write to the listing after the act (observation tracking armed at the act) with the flag up; the Library's listing landed for the new question | STORE |
| **A-PUSH** | The shell's `NavigationStack` push (the Trash door, a book row, the Read door, Versions) or the Today door opening a note in Write | The pushed screen's label on screen, the navigation transition finished (no finite animation in flight); for a note, `router.editors.registeredPostIDs` non-empty and Write's tree up | PRESENCE (+ GEOMETRY before pixels) |
| **A-TAB** | A bar door: `MobileShellView.selectPage` — `popToRoot(tab, animated: false)`, `withAnimation(.interactiveSpring) { tab = target }`, and a `Task` (the editors' hand-off) | The target door `.selected` on screen, the band's spring finished (no finite animation), the page's root label on screen | PRESENCE + GEOMETRY |
| **A-SCROLL** | `setContentOffset(_, animated: false)` / a `contentInset` change, then the app's own reaction (the note top's give-way, the band's condensing) | The offset applied (synchronous), then the frames the test reads holding across one more forced pass with no finite animation in flight | GEOMETRY |
| **A-READ** | Versions' row: `Task { model.read(item) }` — `reading` set at once, `readingBlocks` after a store read | `model.reading` set AND `readingBlocks` landed (non-empty for every moment these tests save) and the reader's verbs in the tree | STORE + PRESENCE |
| **A-VERB** | Versions' Restore / Promote / Delete road: `status`, `closeReader()`, then `await load()` | The road's last write — `versions` re-read after the act (tracked), `status` set | STORE |
| **P** | A pixel or frame read after any shape above | That shape's event, then no finite animation in flight and the frames held across one more forced pass, then the render | PIXELS / GEOMETRY |
| **CLAIM** | A fixed window that IS the claim — "nothing flips by itself across these turns" (`MobileNoteTopRowTests.aShortPageAtItsFootNeverUndoesItsOwnTop`: its 60-turn trace and its two settles) | None — the time window is what the test pins | keep fixed (H-1's exception, reason: an absence over time) |
| **DUP** | A settle with no act between it and the settle before it | None — the settle before already waited | drop into the previous site's wait |
| **SYNC** | A settle after an act whose effect the next line reads synchronously (a closure the test passed, called inside the activation; a model write the test made itself) | The effect holds before the settle starts | 0 turns needed; the read can follow at once |
| **LOOP** | An existing predicate loop (`settleUntil`, the mounts' `for _ in 0..<300 { if … break; settle(1) }`, `for _ in 0..<100 where …`, `eventually`) | Already its event — but bounded by a COUNT and silent at the bound (the next `#expect` fails, not the wait) | an event wait already; only its bound's failure is not by name |

**Two facts that shape every wait (TRACED):**
1. **Finite animation in flight.** A sheet's presentation, a push, the band's spring and SwiftUI's animated layout are Core Animation animations on layers of the test's own window. A layer tree with no FINITE animation (duration and repeat count finite — a caret's blink repeats forever and is excluded) is a test-side, by-construction signal that every transition has ended; `drawHierarchy(afterScreenUpdates:)` draws what is on screen, so a pixel read mid-transition reads a frame of the transition. The probe measures when this signal falls in each settle (PIECE 2).
2. **No generic "the view's reads have landed".** A `.task` read crosses to the store's queue and back; nothing generic in the harness can see it land (that quiesce point is VX-1298's seam). So the mount (K0) can be an event wait only where the call site names its view's load (K1); a body that reads loaded rows straight after a generic mount wait would be reading early. This decides the mount proposal (PIECE 3).

### The sites, suite by suite (`Lnnn N SHAPE` — the line of the `settle(N)`, its N, its shape; the event is the shape's unless a note says more)

**`MobileNoteTrayTests` (54 sites; 21 mounts, each K0 + the first site).** The tray section is mounted alone in 15 tests (`traySurface`), the block list sheet with a tray in 4, Write in 2.

| Test | Sites |
|---|---|
| `theArchivedSectionKeepsBlocksForeverAndPutsThemBack` | L143 40 K1 (`tray.loaded`; the archived row's Put back door present — the positive event before the two "no clock" absences) · L155 40 A-TASK (`putBackArchived` → `tray.status` set; the store read after the surface closes) |
| `theLeavingSectionShowsDeletedBlocksWithTheirClock` | L180 40 K1 (ABSENCE of the forever promise after the row's "days left" is present) · L191 40 A-TASK |
| `deletedTakesFoldClosedAndNameTheirBlockWhenOpened` | L210 40 K1 (the disclosure's label present; ABSENCE of the take's doors) · L222 40 A-STATE (`takesShown` → the take's Put back door present) |
| `aDeletedTakeComesBackAndTheReceiptSaysWhere` | L247 40 K1 · L249 40 A-STATE · L253 40 A-TASK (`putBackTake` → `status`) · L266 40 K1 (a second model) · L268 40 A-STATE · L271 40 A-TASK |
| `aTakeCanBeEndedEarlyHereAndItAsksEveryTime` | L300 40 K1 · L302 40 A-STATE · L307 40 A-ALERT · L320 40 A-CONFIRM (`status` set; and the observation's re-delivery, `tray.takes.count == 1`, because the next act activates a row of the listing: two rows share one label and the purged row's door must have left the tree) · L326 40 DUP (folds into L320's wait) · L330 40 A-ALERT |
| `theDeleteNowConfirmDrivesInsideTheRealBlocksSheet` | L361 40 K1 (`list.rows` written; the segment strip present) · L364 40 A-STATE + K1 (the Leaving segment's tray section starts its `.task` → `tray.loaded`; the disclosure present) · L367 40 A-STATE · L371 40 A-ALERT · L382 40 A-CONFIRM (`tray.status`) |
| `thePurgeDoorIsOnLeavingAndNowhereElseInThisNote` | L404 40 K1 (ABSENCE; positive = `tray.archived` non-empty and its row's Put back present) · L421 40 K1 (ABSENCE; positive = `list.rows` non-empty and a row's label present) |
| `anOriginalJoinsLeavingOnlyWhenItsFamilyStartsCountingDown` | L469 40 K1 (ABSENCE of the family line; positive = `tray.loaded` and the Leaving explainer present) · L484 40 K1 · L493 40 A-TASK (`putBackOriginal` → `status`) |
| `everyTrayListingIsWindowedAndSaysSo` | L556 40 K1 (`loaded`; the two markers present) |
| `theTruncationMarkerRendersAndIsTheFilterlessSentence` | L579 40 K1 |
| `theTwoSectionsCarryOnlyTheirOwnPromises` | L606 40 K1 · L615 40 K1 (each ABSENCE after its own promise is present) |
| `anEmptyTraySaysSoInTheHomesOwnNoun` | L632 40 K1 (`loaded`; the empty line present) · L638 40 K1 |
| `theBlocksSheetCarriesTheTrayInThreeSegments` | L700 40 K1 (`list.rows`; the strip and "A fanned block" present; two ABSENCES after) · L719 40 A-STATE + K1 (Archived segment; `tray.loaded`) · L725 40 A-STATE (Leaving; the "-day clock" line present — the same snapshot already delivered every list) |
| `theSheetWithoutATrayRendersNoSegmentStrip` | L742 40 K1 (ABSENCE of the strip; positive = `list.rows` non-empty and a row present) |
| `theBlocksChipOnTheRealScreenOpensTheTray` | L771 40 K1 (Write; the stack door present) · L774 40 A-POPOVER · L777 60 A-POP→SHEET (+ the sheet's `list.rows`) · L781 40 A-STATE + K1 (Archived; the forever promise present) |
| `puttingATakeBackClearsTheLensChipsFallbackMarker` (the slowest phone test, 13.95 s) | L827 60 K1 (Write; the stack door present, its value calm) · L837 40 A-POPOVER · L839 60 A-POP→SHEET (the lens sheet; the lens's row present) · L842 60 A-TASK (choosing the lens in the sheet — the lens's choice landed; **UNNAMED from the test side**: the lenses model is the screen's own `@State`, the test holds no handle; nearest positive event: the lens row's chosen state in the sheet's tree — to be confirmed in the build by reading `MobileLensSheet`) · L844 60 A-DONE (then the stack door's value says "fell back" — the lenses model's own read; reachable only through the tree) · L848 40 A-POPOVER (the fallback row label present) · L856 60 A-POP→SHEET · L859 40 A-STATE + K1 (Leaving; the disclosure present) · L862 40 A-STATE · L866 40 A-TASK (the take put back: its row leaves the tree and "nothing leaving" appears — the positive event) · L868 60 A-DONE then `onDismiss → Task { lenses.refresh() }` — **the heal has NO positive signal a test can read**: the claim that follows IS the heal ("fell back" gone); a wait for it would turn the claim into the wait (H-1) · L873 40 A-POPOVER |
| (also `takesStillNeverRowInTheGlobalTrash`, `everyTraySentenceIsTheSharedOne`, `theRoadPhrasesAreComposedFromTheDoorNotWrittenAgain`: no mount, no settle) | — |

**`MobileBlockSelectionTests` (in `MobileBlockListTests.swift`; 41 sites in the file, all in this suite but two `settle { }` polls in `MobileBlockListTests` that are already event waits; 10 mounts).** The sheet is mounted alone in 8 tests, Write in 1.

| Test | Sites |
|---|---|
| `pickingTwoBlocksAndConfirmingDeletesExactlyThoseTwo` | L318 40 K1 (`list.rows` written, 4 rows; Select present) · L322 40 A-STATE (`isSelecting`; the picking exit present) · L326 40 A-STATE (`selection.count == 1`) · L328 40 A-STATE (count 2; "Delete 2 Blocks…" present) · L335 40 A-ALERT · L345 80 A-CONFIRM (the road's end on a landing: `!list.isSelecting`, set after the closure and the re-read) |
| `atRestThereIsNoBannerAndNoDeleteDoor` | L425 40 K1 (ABSENCES after the row and Select are present) |
| `thereIsNoMergeSelectedDoorAndTheAbsenceIsRuled` | L452 40 K1 · L454 40 A-STATE · L456 40 A-STATE · L458 40 A-STATE (ABSENCE of "merge" after the delete verb is present) |
| `theSheetsOwnDoneLeavesPickingModeAndDropsThePicks` | L492 40 K1 · L494 40 A-STATE · L496 40 A-STATE · L509 40 A-STATE (the sheet is mounted, not presented: Done's `dismiss()` does nothing and `exitSelection()` is synchronous) |
| `whilePickingTheHeaderNeverDrawsOneWordOnTwoDoors` (×2 voices) | L544 40 K1 · L546 40 A-STATE |
| `thePickingDoorsSpokenNameHoldsTheWordItDraws` (×2 voices) | L591 40 K1 · L593 40 A-STATE |
| `theDonePickingDoorSurvivesTheLastRowLeaving` | L629 40 K1 · L631 40 A-STATE · L639 60 after an AWAITED `list.refresh()` (rows already `[]`): the tree re-rendered — the picking exit present over the empty sheet · L647 40 A-STATE (the read is `list.isSelecting` alone — synchronous: SYNC) |
| `theExitFollowsTheActsOutcomeNotTheListingsReRead` | L682 40 K1 · L684 40 A-STATE · L686 40 A-STATE · L689 40 A-ALERT · L693 80 A-CONFIRM (landed: `!isSelecting`) · L710 40 K1 · L712 40 A-STATE · L714 40 A-STATE · L716 40 A-ALERT · L720 80 A-CONFIRM, **the refused road: no state changes by design** (the claim is that nothing changes) — positive event: the road's last write, `adopt` inside the `refresh()` after the closure, seen as a write to `list.rows` by observation tracking armed before the tap (equal rows are still a write) |
| `theRealScreenWiresPickingToTheOneDeleteRoad` | L754 60 K1 (Write) · L759 40 A-POPOVER · L761 60 A-POP→SHEET (+ rows; Select present) · L765 40 A-STATE · L767 40 A-STATE · L769 40 A-STATE · L773 40 A-ALERT · L777 120 A-CONFIRM (the real road `deleteWholeBlockRun`, then the re-read, then `exitSelection` — the positive event is Select back in the tree, which follows the road's end; then the store and the undo stack are read) |

**`MobileScreenEdgeGroundsTests` (18 sites; 7 scene mounts; every test ends in pixels — P after its last event).**

| Test | Sites |
|---|---|
| `onARootTheRoomRunsToBothEdges` (×2) | L86 40 K1 (the Bookcase: "New Book" on screen) → P |
| `inANoteThePaperRunsToBothEdges` (×2) | L124 50 K1 (the Today door on screen) · `eventually { registeredPostIDs }` LOOP · L130 60 A-PUSH (Write's tree up, the push ended) → P |
| `theBandStillDrawsNothingPastItsOwnWidth` | L163 40 K1 → P |
| `onAPushedListThePaperRunsUpAndTheBarsRoomDown` (×2) | L205 40 K1 · L208 40 A-TAB (the Library door selected; the Trash door on screen) · L212 50 A-PUSH (the Trash's empty line on screen) → P · L245 60 A-TAB (the current tab: pop to root; "All" on screen and the Trash's line gone — the positive event is "All") → P |
| `aScrolledPagesWordsStayOutOfTheStatusBar` (×2) | L274 40 K1 · `openTheLongBooksReadPage`: L412 50 A-PUSH (the book's contents, its Read door on screen) · L424 / L431 / L435 / L441 50 each A-PUSH (the Read page) inside the road loop, which already tests `arrived()` after each · L447 30 (the Read page laid out) · L280 30 A-SCROLL → P |
| `aPagesWordsStopAtTheBandsFoot` (×2) | L317 40 K1 · the road (as above) → P |
| `onTheReadPageItsOwnRoomFillsBothStrips` (×2) | L355 40 K1 · the road → P |

**`MobileNoteTopRowTests` (17 sites; Write mounted by the suite's own `mounted()` on a bare `HostedSurface` — no harness mount settle — plus one scene test).**

| Test | Sites |
|---|---|
| `mounted()` (every test but the last) | L118–121 LOOP (`settle(1)` until the editor's storage is filled; bounded at 300, silent) · L122 30 K1 (Write's top laid out: "Rename Note" and "Copy Note" present, frames holding) |
| `theIconRowIsWhatStaysAsSheScrolls` (×2) | L156 40 A-SCROLL (300 pt: the title leaves, the row holds the top) · L172 40 A-SCROLL (back) |
| `aShortPageAtItsFootNeverUndoesItsOwnTop` (×2) | L247 10 A-SCROLL (a `contentInset` change; the reach holds) · L259–269 60 × `settle(1)` CLAIM (the trace window: flips with no hand on the page) · L273 40 ×2 CLAIM (settles two and three: "the same at every settle") |
| `aLongTitleWrapsCentredAndIsNeverCut` (×2) | only `mounted()` |
| `theHashOpensTheTagsInPlaceAndTheSameHashClosesThem` (×2) | L331 30 A-STATE (the strip opens in place: "Add Tag" present, no presented controller) then GEOMETRY reads · L343 40 A-SCROLL · L353 30 A-STATE (the strip closes: ABSENCE of "Add Tag" — the positive event is the hash door's own state; **not traced to a readable signal yet**: the strip's open state is the screen's `@State`) · L358 30 A-STATE · L360 40 A-SHEET (the tags sheet) |
| `theSealAndTheDateHeadTheNoteSheet` (×2) | L379 40 A-SHEET (the Note sheet: seal, date, first row present; frames read) · `settleUntil { model.isSealed }` LOOP · L398 20 A-STATE (the unlock door present) · L403 30 A-ALERT (the Entry Date alert) |
| `theBookDoorIsGreyWhileTheNoteIsInNoBook` (×2 dark, two scene mounts each) | L428 60 K1 → P — the door's ink depends on the membership chip's own read (`.task(id: model.postID) { membership.refreshChip() }`, the screen's `@State`): **the read's landing has no signal the test holds**; the door's accessibility value is the candidate (to check in the build) |

**`MobileTabBarTests` (29 sites; 8 mounts — 12 of `theBarHasThreeCells…`'s cases mount the bar alone).**

| Test | Sites |
|---|---|
| `theBarHasThreeCellsAThirdWideAndFiftySixTall` (12 mounts) | K0 + L171 12 (a static bar, no store: the tree's first layout, frames held) |
| `eachDoorCallsTheTabRoadWithItsOwnPage` | K0 + L211 10 (static) · L215 4 SYNC (the closure the test passed records each tap inside `activate`) |
| `onTheMountedShellTheDoorsAreFiftySixTallAndAThirdOfTheScreen` | L234 30 K1 (the shell; the bar's three doors on screen) → GEOMETRY |
| `aPushedListWearsTheBarAndATabTapReturnsToThatRoot` | L263 30 K1 · L269 40 A-TAB · L272 40 A-PUSH (the Trash's line) · L282 40 A-TAB (pop; "All" present — positive before "the Trash is gone") · L288 40 A-PUSH · L291 40 A-TAB (Bookcase selected; positive before the Trash's absence) |
| `insideANoteTheBarIsGoneAndTheVersionsListingWearsIt` | L314 50 K1 · L317 60 A-PUSH (a note in Write; positive = Write's Note door present, before the bar's absence) · L325 50 A-SHEET (the Note sheet) · L327 60 A-DONE→A-PUSH (the Versions row dismisses the sheet and the shell pushes; the empty line present) · L334 60 A-TAB (Library selected; positive before the listing's absence) · L337–339 LOOP (`registeredPostIDs` empty; 100 turns, silent) |
| `theMessageLineClearsTheBarWhereverABarIsOnScreen` | L361 30 K1 · L371 40 A-TAB · L374 40 A-PUSH · L382 40 A-TAB · L384 60 A-PUSH (a note; `line.chromeInset` is the line's model value fed by a measured geometry — GEOMETRY: hold) |
| `aWingLandingAfterAListWasLeftShowsTheBookcaseItself` | L408 40 K1 · L416 50 A-PUSH (the book's contents) · L420 40 A-TAB · L423 30 A-SHEET (the wing list) · `eventually { wing == work }` LOOP · L427 40 A-DONE + A-TAB (the list gone, the Bookcase selected, "Work" on screen — positive before "the contents are gone") |
| `theVersionsReaderDoesNotWearTheBar` | L463 40 K1 (`versions` written) · L468 40 A-READ (positive = the reader's back door present, before the bar's absence) · L472 20 A-STATE (`closeReader` is synchronous; the bar present) |

**`MobileFilterTests` (30 sites; 12 mounts — the Library alone in 9, the Archive in 2, the shell in 1).**

| Test | Sites |
|---|---|
| `theLibrarysFilterRowCarriesHerFiveDoorsAndEachSwitchesTheListing` | L74 50 K1 (the notes listing landed; both notes present) · L88 40 A-STATE (books: the shelf model's rows, already delivered; "Poems" present before the notes' absence) · L97 40 A-RESTART (notes: the hold re-asks; "Shelved note" present) · L105 40 A-RESTART (bookless: `booklessLoaded`) · L113 60 A-RESTART (scraps: the scraps model's observation starts) · L120 40 A-RESTART (all) |
| `aBookRowOpensThatBookAndWearsTheShelfsOwnFaces` | L163 50 K1 (books preset: the shelf's rows) · L179 20 SYNC (`onOpen` is called inside the row's action) |
| `theBooksListingIsWindowedAndSaysSo` | L214 50 K1 |
| `anEmptyBooksListingSpeaks` | L250 40 K1 (the shelf's first delivery — empty; the "no books" line present) |
| `theArchivedDoorTrailsNoteListingsOnly` | L279 40 K1 · L282 40 A-STATE (books; positive = the books listing's row/line present, before the Archived door's absence) · L287 40 A-RESTART (notes; the door present) |
| `theLibrarysAllDoorIsTheBooksAndNotesUnion` | L334 60 K1 (all three rows, in order) · L363 20 SYNC · L369 40 A-RESTART (notes; "Older note" present before "Poems"' absence) |
| `theSortGlyphSpeaksItsVerbOpensItsMenuAndReallySorts` | L468 50 K1 · L487 30 A-POPOVER (a SwiftUI `Menu`: `presentedViewController != nil`) · L491 20 (after `host.dismiss(animated: false)`: presented nil — synchronous or next turn) · L496 60 A-RESTART (`setSort(.entryDate)`: the hold re-asks under the new sort; the order flips and the door re-speaks) |
| `theSortDoorRendersOnTheAllFilterOnly` | L533 40 K1 · 4 × L537 30 A-STATE / A-RESTART (each filter's own listing present before the sort door's absence) · L542 30 A-RESTART (all; the sort door present) |
| `theArchiveRoomInheritsTheRowNarrowedToWhatCanExistThere` | L575 50 K1 (the Archive: `archived` written; "Set aside" present before three absences) · L594 30 A-STATE (`filter` is a stored property; `visible` is computed) |
| `bothRoomsSpeakTheSameFilterWordsFromOneDeclaration` | L632 40 K1 · L642 40 K1 |
| `theShellGivesTheLibraryTheShelfsOwnBooks` | L678 50 K1 · L689 50 A-TAB · L692 60 A-STATE (books: the shell's own shelf model, already observing; "Aster" present) |

**`MobileTrashTests` (30 sites; 19 mounts + one bare `HostedSurface`).**

| Test | Sites |
|---|---|
| `theTwoRoomsCarryOnlyTheirOwnPromises` | L88 40 K1 (`trashListingLoaded`; "30 days" present before an absence) · L102 40 K1 (the Archive; `archived` holds the note) |
| `theCombinedSurfacesNameIsGoneFromThePhone` | L148 40 K1 (the Library; positive = the two room doors present, before the old name's absence) |
| `theFirstPaintSaysNothingBeforeTheListingAnswers` | (a bare `HostedSurface`, synchronous layouts — no mount settle) · L204 40 K1 (`trashListingLoaded`; the row present before the empty line's absence) |
| `anEmptyTrashSaysSoOnceTheListingAnswers` | L220 40 K1 |
| `theKindFilterIsARealControlAndReallyFilters` | L244 40 K1 · L249 40 A-RESTART (book) · L254 40 A-RESTART (all) |
| `theRealPutBackButtonRestoresANote` | L274 40 K1 · L278 40 A-TASK (`receipt` set; the store read after the surface closes) |
| `aSavedVersionsDoorsAnnounceThemselvesAsSavedVersions` | L318 40 K1 |
| `theRealUnarchiveButtonBringsANoteBack` | L425 40 K1 · L428 40 A-TASK (`receipt`) |
| `deleteNowPresentsARealConfirmEveryTime` | L455 40 K1 · L459 40 A-ALERT · L488 40 A-CONFIRM (`receipt`; the intent and the purge are written before it) |
| `emptyTrashNamesEverythingItWillTake` | L524 40 K1 · L527 40 A-ALERT (via `requestEmptyTrash`'s `Task`) · L544 40 A-CONFIRM (`receipt`) |
| `bothRoomsSayWhenTheWindowIsHidingSomething` | L597 40 K1 · L612 40 K1 |
| `bothRoomsOpenNoteDoorsReallyOpenTheRightNote` | L650 40 K1 · L653 20 SYNC (`onOpen` inside the action) · L676 40 K1 · L679 20 SYNC |
| `thePurgeDoorsExistNowhereButInTheTrashRoom` | L706 30 K1 (an empty Trash: `trashListingLoaded`, the empty line present, before Empty Trash's absence) · L719 40 K1 (Archive) · L740 40 K1 (Library; the Trash door present) · L755 30 K1 (Write; the Note door present) · L757 40 A-SHEET (the Note sheet's rows present, before the purge verbs' absence) |
| `anEmptyAccessibilityTreeIsDiagnosedRatherThanReadAsAnAbsentDoor` | K0 only, over `EmptyView` — **a mount wait that demanded an element would fail here**: the test exists to see an empty tree reported as the server; whatever the mount becomes, this call site keeps a mount that waits for nothing |

**`MobileVersionsTests` (29 sites; 11 mounts).**

| Test | Sites |
|---|---|
| `theNoteMenuCarriesBothTimeControls` | L52 30 K1 (Write) · L54 40 A-SHEET (positive = the two rows present, before the block grain's absence) |
| `theVersionsRowReallyAsksTheShellToPush` | L79 30 K1 · L81 40 A-SHEET · L84 30 A-DONE → the closure (`pushed.value`, the test's own handle) |
| `theSaveVersionRowReallySavesAMoment` | L100 30 K1 · L102 40 A-SHEET · L105 40 A-TASK (`editor.statusMessage` set; the store read after) |
| `theRoomListsEveryMoment` | L129 40 K1 (`versions` written, one row present) |
| `aRowsTapReadsTheMomentAndTheVerbsSitOnIt` | L155 40 K1 · L163 40 A-READ · L179 20 A-STATE (`closeReader`, synchronous: SYNC for the model read) |
| `restoreConfirmsAndThenMakesTheNoteSayItAgain` | L210 40 K1 · L214 40 A-READ · L217 40 A-ALERT · L237 40 A-CONFIRM → A-VERB (the store read after) |
| `promoteIsFastAndHasNoConfirm` | L274 40 K1 · L278 40 A-READ · L281 40 A-VERB (the alert's ABSENCE after the verb's landing — the positive event) |
| `deleteConfirmsAndSendsTheMomentToTheTrash` | L316 40 K1 · L320 40 A-READ · L323 40 A-ALERT · L332 40 A-CONFIRM → A-VERB |
| `anEmptyRoomInvitesTheFirstMoment` | L441 40 K1 (`versions` written, empty; the empty line present) |
| `theVersionsListingIsWindowedAndSaysSo` | L541 40 K1 |
| `theVersionsRowOpensTheRoomThroughTheWholeShell` | L605 50 K1 · L609 60 A-PUSH · L612 50 A-SHEET · L615 60 A-DONE → A-PUSH (the empty line present) |

### What the trace says before anything is measured

- **Every site has an event but four** (ABSENCE without a readable positive signal, or a CLAIM): `MobileNoteTrayTests` L842 (the lens chosen — likely readable in the sheet's tree), L868 (the lens chip's heal: the claim IS the event), `MobileNoteTopRowTests` L353 (the tag strip's close), L428 (the membership read behind the book door's ink); and the CLAIM windows of `aShortPageAtItsFootNeverUndoesItsOwnTop`, which stay fixed. These keep their fixed settles unless the architect rules otherwise (the brief).
- **The existing predicate waits (LOOP) are event waits bounded by a count and silent at the bound**; converting them to the shared wait gives them a wall-clock bound and a failure by name, with no change of event.
- **Three tests read a synchronous effect after a settle (SYNC)**, and four settles are duplicates or follow a synchronous dismiss; their turns are spare by construction.
- **Every ABSENCE read in these suites already has a positive premise in the test** (a row present, a door present), or the trace names the label the wait must see first.

## PIECE 2 — THE MEASUREMENT BEFORE ANYTHING IS BUILT (S-2)

### The products

- **BEFORE: `App/Variorum/DerivedData/vx1324-u1-before`** — `xcodebuild build-for-testing -scheme VariorumMobile -configuration Debug -destination 'generic/platform=iOS Simulator'` at `37bce4a67` (the branch's base code: `git diff 714994c53 37bce4a67 -- App Sources Tools` is empty, and the plan records `714994c53`'s code as `6340d7887`'s, the phone's BEFORE run's code). `** TEST BUILD SUCCEEDED **`, exit 0 (MEASURED, its build log). Run description: `Build/Products/VariorumMobile_VariorumMobile_iphonesimulator27.1-arm64-x86_64.xctestrun`. 2.9 GB.
- **PROBE: `App/Variorum/DerivedData/vx1324-u1-probe`** — the probe applied to the tree at `6be259c65` (whose code is the base: `git diff 37bce4a67 6be259c65 -- App Sources Package.swift` empty), `build-for-testing` as BEFORE's, started 20:40 after the QUIET lifted: `** TEST BUILD SUCCEEDED **`, exit 0 (MEASURED, its build log); the test binary carries the probe's `settle-probe` string and BEFORE's does not (`grep -ac`: 2 against 0); 2.9 GB. Then the three files restored (`git restore --staged --worktree`), `git diff -- App` empty. The probe as applied is the text's EDIT blocks exactly, but for its `import QuartzCore` line, left out (UIKit brings it). The probe is `probes/u1-settle-probe.swift.txt`: six edits to the harness (`MobileSurfaceDriver.swift`, `MobileRenderedPixels.swift`, `MobileFilterRowGeometryTests.swift`'s rig) that, with `VARIORUM_SETTLE_PROBE=1` in the host, print one `[settle-probe]` line per fixed settle of more than two turns and per mount: the last turn (and its milliseconds) at which the visible tree (each element's label, value, traits and frame), the presented-controller chain (with its being-presented and being-dismissed marks), the scroll offsets or a FINITE animation in the window's layer tree changed. It changes no verdict; off, it is one Bool read. Applied to the committed tree, built into its own products, then restored (`git restore --staged --worktree` on the three files; `git diff` empty) before anything else is committed (ENVIRONMENT TRAPS). The reader is `probes/u1-probe-read.py.txt`; the window's driver `probes/u1-w1.zsh.txt`.

### WINDOW PLAN — window 1 (every leg RUNS prebuilt products with `test-without-building`; no build, no source or scheme edit inside the window)

1. **The products:** BEFORE (`37bce4a67`) and PROBE (the probe on `6be259c65`, the same code), both `** TEST BUILD SUCCEEDED **`, exit 0. They differ in the probe's three files only. The kept texts' sha256 prefixes: `u1-settle-probe.swift.txt` `fcfa30bcc29b`, `u1-w1.zsh.txt` `8de8e8de993e`, `u1-probe-read.py.txt` `1bce26ab0f6d`.
2. **Preconditions at the GO:** the claim line as relayed; zero Variorum instances by both strict forms (`pgrep -lx Variorum`, `pgrep -lf "MacOS/Variorum$"`); `git status --porcelain` empty; no other `xcodebuild`/`swift-build`/`swift-frontend` of mine; `uptime`; the crash-report marker touched.
3. **The device:** a FRESH iPhone 17 Pro on iOS 26.2 created under the claim (`xcrun simctl create vx1324-u1 com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro com.apple.CoreSimulator.SimRuntime.iOS-26-2`), booted by UDID (`simctl bootstatus -b`), then inside it: `launchctl disable system/com.apple.intelligencetasksd`, `launchctl bootout system/com.apple.intelligencetasksd`, and the harness's own remediation line (`defaults write com.apple.Accessibility ApplicationAccessibilityEnabled -bool true` — `MobileSurfaceDriver.swift`'s `AccessibilityServer`, so the first launch is armed); five minutes after boot, `uptime` read — no leg starts with the load in double figures. A launch that executes zero tests is one fresh boot and a retry, never a verdict. The standing phone-suite device is never touched.
4. **The command:** the driver `probes/u1-w1.zsh.txt`, copied to the session's scratch, run from `App/Variorum` with the device's UDID, started in its own session (perl `POSIX::setsid`) and polled for `DerivedData/vx1324-u1-w1/W1.alldone` in calls under three minutes. Each leg: `xcodebuild test-without-building -xctestrun <products> -destination 'platform=iOS Simulator,id=<simulator-udid>' -resultBundlePath <leg>.xcresult -collect-test-diagnostics never <the TYPE array as -only-testing:VariorumMobileTests/…>` (the diagnostics option by hand on these targeted legs, A-1324-7), then `Tools/assert-tests-ran <bundle> <log> --expect-at-least <n>`; `<leg>.meta` carries the tree, products, `uptime` at both ends, instances by path at both ends, other builds, new crash reports since the leg began (by time, `Retired/` included), Problem Reporter, the run's own line, suites started, restarts. If xcodebuild has not exited 60 s after the verdict line (VX-1313), the driver samples it (`sample <pid> 5`) and stops that one PID — its own child — and says so in the meta; the verdict is then read from the console log.
5. **The legs, in this order, each predicted before it runs.** `eight` = `(MobileNoteTrayTests MobileBlockSelectionTests MobileScreenEdgeGroundsTests MobileNoteTopRowTests MobileTabBarTests MobileFilterTests MobileTrashTests MobileVersionsTests)` — **8 TYPE names, 109 tests** (19 + 14 + 7 + 6 + 13 + 12 + 21 + 17; 16 of their cases are a parameterized test's). `probe` = `eight` + `(MobileShelfRenderedLayoutTests MobileWriteScrollAuthorityTests MobileFilterRowGeometryTests MobileFaintOnDoorsRenderedTests MobileSettingsGearTests MobilePhoneControlsTests MobileRootTopGivesWayTests MobileDeletionTests MobileProtectionPassphraseTests MobileRefusalLeavesItsNoteTests MobileLibraryPagingTests)` — **19 TYPE names, 188 tests**: the profile's twenty slowest less `MobileNoRawErrorPinTests` (a source scan with no settle — 15.5 s that would read nothing; P4 is unit 2's). Every name is a top-level suite (checked by `grep '^struct <name>'`).

| Leg | Products · TYPE array (count) · knob | `--expect-at-least` | Predicted | Minutes |
|---|---|---|---|---|
| B1 · B2 · B3 | BEFORE · `eight` (8) · none | 109 | Each "✔ Test run with 109 tests in 8 suites passed after ≈ 335–355 s" (the eight's seconds inside the whole run: 61.9 + 53.1 + 51.1 + 37.8 + 37.1 + 36.2 + 35.0 + 31.9 = 344.1 s; the phone's turn costs the same early and late in a run, so alone ≈ in-run — the first measurement of a phone suite alone, compared suite by suite with the profile's table); 8 suites started; 0 restarts; GREEN | 3 × ≈ 7 (6 the run, the launch and the xcodebuild tail; up to 1 more if the tail hangs) |
| PROBE | PROBE · `probe` (19) · `TEST_RUNNER_VARIORUM_SETTLE_PROBE=1` | 188 | "✔ Test run with 188 tests in 19 suites passed" — the same verdicts as an unprobed run; seconds ≈ 560 s × 1.3–2.0 (every turn walks the tree once more); one `[settle-probe]` line per settle of N > 2 and per mount — on the order of 1,000 lines. **The reading I expect, named before it runs (a READING):** a sheet's or a push's last change at ≈ 350–550 ms after its act (the presentation's animation); a synchronous flip quiet within 1–2 turns; a store read's landing within 1–4 turns; the mount's tree quiet within 2–4 of its 20 turns, its view's own load inside that; very few sites still changing in the last quarter of their N | ≈ 12–19 |
| D (A-1324-14; unit 3's leg, run as `notes/plans/vx-1324/unit-3-run-driver.md` PIECE 5 (2) writes it, WITHOUT `--claim`) | BEFORE · `(MobileLineDirectionTests MobileCRLFCaptureTests)` (2) · none — through the driver: `../../Tools/hosted-run --targeted --evidence DerivedData/vx1324-u3-w1/driver-leg --expect-at-least 12 --note "unit 3: the driver on a targeted phone leg; products vx1324-u1-before (37bce4a67)" -- xcodebuild test-without-building -xctestrun $X -destination "platform=iOS Simulator,id=$UDID" "${only[@]}"`, after `W1.alldone`, on the same device, started in its own session and polled for its `result.txt` | 12 | Unit 3's prediction is unit 3's (its PIECE 5 (2)); the reading against it is the orchestrator's. I return the evidence folder's path, `result.txt` whole, and `meta.txt`'s lines naming the command as run and the suites named against started. Without `--claim` it releases nothing: the claim is released by me after the device is deleted | ≈ 1–2 (up to 2 more if VX-1313's hang shows) |

6. **Minutes, honestly:** the device ≈ 1, its settle 5, the B legs ≈ 21, the probe ≈ 12–19, leg D ≈ 1–4, the cleanup ≈ 2 → **≈ 42–52; asking 60.** **QUIET: yes** for B1–B3 and PROBE — the B legs are the like-for-like BEFORE (S-2) and the probe's readings are in milliseconds; leg D needs none.
7. **Predicted reds:** none. Any failing test in any leg is mine to explain; the probe changes no verdict, so a probe-leg red that the B legs did not show would be the probe's fault and is said so.
8. **At the end:** shut the device down and delete it; zero instances by both forms; `git status --porcelain` empty; new crash reports and Problem Reporter; `Tools/stage release --who vx-1324`; the result lines in the ENVIRONMENT TRAPS' form.
9. **After the window (no stage):** the reader over `PROBE.log`; the per-suite seconds of B1–B3 against the profile's; then THE PROPOSAL (piece 3) and the return (A-1324-6).

## WORKING NOTES FOR THE PROPOSAL (not the proposal — piece 3 is written after the window; kept here so a successor need not re-derive them)

- **The wait's shape:** `try await surface.wait("‹event›", sourceLocation:) { predicate }` on `HostedSurface` and `SceneHostedSurface` — the harness's own turn (the 20-ms sleep, the yield, the forced layout pass stays), the predicate read after each turn's layout pass, one wall-clock bound (10 s, the Mac's `HostedEventWait.bound`); expiry fails BY NAME through `#require` at the wait's call site ("WAIT EXPIRED — ‹event› within 10 s; on screen: …; presented: …"), one issue and the test ends (a thrown `ExpectationFailedError` is not recorded twice).
- **Write-seen events (TRACED mechanism, to be pinned):** `withObservationTracking` armed BEFORE an act fires on the first set of a tracked property, equal value or not — the test-side event for a road whose last step re-writes an unchanged listing (the refused delete's `adopt`, an empty Archive's first delivery, a restarted Trash query). A token the wait reads (`let read = surface.expectWrite { model.rows }` · act · `try await surface.wait("…", until: read.landed)`).
- **Transitions ended:** no FINITE animation anywhere in the window's layer tree (a caret's infinite blink excluded) — the signal for sheets, pushes and the band's spring; then a GEOMETRY/PIXELS read waits for its frames to hold across one more forced pass.
- **The mount:** no generic signal for "the view's `.task` reads have landed" exists (PIECE 1, fact 2), so the 20-turn mount stays the DEFAULT for every unconverted call site, and a converted call site names its load (`withHostedSurface(view, mounted: "the tray's first read") { tray.loaded }`); `anEmptyAccessibilityTreeIsDiagnosedRatherThanReadAsAnAbsentDoor` keeps a mount that waits for nothing.
- **The audit knob** (`VARIORUM_PHONE_WAIT_AUDIT=1`): after each converted wait returns, keep turning for the old settle's N (a per-site horizon) and record by name anything the tree's signature (the probe's) or the call site's own facts moved.
- **The forcings, test-side and by construction (to check against `AppDatabase`'s API, READ ONLY):** a STORE event held back by a barrier write enqueued on the store's serial writer BEFORE the act's task can run (the act's `Task` runs only at the wait's first await), sleeping 1.5 s ("late") or past the bound ("never"); a PRESENCE/GEOMETRY event held back by the window's layer `speed` (0.2 late, 0 never) — Core Animation time, so the transition's completion moves and nothing else does.

## FENCE CHECK (A-1324-4)

- At the session's start (`git fetch origin`; `git diff --name-only origin/main...origin/<branch>` limited to `App/Variorum/VariorumMobileTests`, `Tools`, the project file): `vx-1170-takes-compare-follow-ups` (`5a6ab5b83`), `vx-1186-tag-fold` (`3fcffad95`), `vx-1232-lanes-tags-polish-2` (`3c066dd27`) — none has changed a file there. No tag-delete branch exists on the remote. **YIELDED: none.**

## FOR THE ORCHESTRATOR

0. **Items 1–4 below are RULED (A-1324-12): all accepted as proposed.** Leg D is added last (A-1324-14).

1. **"Alone, three launches"** is read as one `test-without-building` launch holding the eight suites together, three times (the Mac's L2 precedent ran its four rig suites per launch); each suite's seconds come from its own end line in each launch. Twenty-four single-suite launches would add about twelve minutes of launches for no reading the profile asks for. Yours to overrule before the GO.
2. **The probe leg is nineteen suites, not twenty:** `MobileNoRawErrorPinTests` (the profile's #18) is a source scan with no settle — 15.5 s that would print nothing; its lever is unit 2's (P4).
3. **The window's driver starts each leg's xcodebuild as its own child with `&`** and waits on it before the next leg, so it can see VX-1313's hang (the verdict in, xcodebuild alive 60 s later) and stop exactly that PID after sampling it. The driver itself is started in its own session and polled, as the ENVIRONMENT TRAPS say. It claims nothing, releases nothing, posts no event.
4. **The diagnostics option** (`-collect-test-diagnostics never`) is on every leg of this window by hand (A-1324-7: targeted legs, until unit 3's driver exists).
5. **The heal and the membership chip (PIECE 1):** two sites wait on a read the screen does inside its own `@State` model with no signal a test holds (`MobileNoteTrayTests` L868, `MobileNoteTopRowTests` L428). The proposal will offer how each is handled; neither needs app code to stay as it is today.
