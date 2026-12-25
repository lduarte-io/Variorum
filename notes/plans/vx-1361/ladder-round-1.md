# VX-1361 — the ladder, round 1

**Reviewer:** a fresh `opus-reviewer`, `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `VX-1361`, one environment line (the worktree, the branch, the record's path, the machine's rules), zero framing. Spawned 2026-12-24 18:07; findings received 18:14 (both from `date`). Tree reviewed: `50ce7cd62`, the code of `c73df1045`, against the merge-base `5485357b9`.

**Said plainly about this round.** It began before batches 2 to 5 were walked. The reviewer ran nothing (no test, no build) and checked the hosted claims against the kept logs. It read `notes/TEXTKIT2_NOTES.md` as its outline and parts, not whole; the coordinator asked it to read the file in full and re-read `BlockDecor.swift`'s hunks against it before the round closes, and its answer is recorded at the end of this file. Its context was large by then, so round 2's fresh reviewer is the real second look at the one file beside the editor seam.

**Flow (the standing cast: Opus reviews, Opus implements).** The findings go verbatim to a fresh implementer, which traces each and agrees or disputes; the orchestrator arbitrates against the spec and her rulings; the implementer applies the confirmed fixes, each bug-class fix with a pin that is red on the old code; round 2's fresh reviewer re-checks them.

## THE FINDINGS, VERBATIM

(The reviewer's text as received. One change: the absolute path of the worktree is written `~/dev/variorum-vx-1361`, since this file is public.)

Tree: `~/dev/variorum-vx-1361` at `50ce7cd62` (code of `c73df1045`), against merge-base `5485357b9`. I read the whole product diff. Nothing in it is under `Sync/`, custody, a schema, protection or `Sources/`. One file is beside the editor seam, `Features/Editor/BlockDecor.swift`. I read `TEXTKIT2_NOTES.md` only as its outline, its drag-sequence lines and the start of §3, not §3–4 whole.

I ran nothing: no test, no build. The hosted claims were checked against the kept `console.log` files.

Paths below are under `App/Variorum/` unless they start with `notes/` or `Sources/`.

### Findings

**1. [MAJOR] · `Variorum/Features/Library/OpenListDrag.swift:261` and `:346`, with `Variorum/Features/Library/SidebarView.swift:498-507` · A file or words dropped on the sidebar's Open list is swallowed: nothing lights, lands or is said.**
- **Mechanism:**
  - Every Open row carries `OpenListRowDrop`, and the room under the rows carries `OpenListEndZoneDrop`. Each is a `dropDestination(for: OpenNoteDragToken.self)` that is live at rest.
  - AppKit asks only the front target. Walk row C6b saw exactly this on the Bookcase, and O-1361-2 had it mended there with `OnBoardDrop`.
  - So a `.md` held over an open note's row is refused, and the column's import is never asked.
- **Not seen in the app for these rows.** It is walk row S7, and batch 3's record predicts it (FOR THE ORCHESTRATOR 2).
- **Why it matters:** the closeout says of VX-1337 that the import "lights only for what it will take and says what it did". The new comment at `SidebarView.swift:503` ("is asked before it is") reads as if the column were asked next.
- **Why no pin caught it:** `SidebarImportDropTests` mounts the column with no note open.
- **Fix:** use the Bookcase's shape, where the row's floor and the end zone hand anything but their own token to the column's `PlainImportDrop`. Or make both live only while the list's own drag is in flight, as the halves already are. Correct the comment.
- **Pin:** mount the column with three open notes, then hold and drop a real `.md` on the front target at a row's middle and in the end zone. Expect `.copy`, the outline, one note and one receipt. It should be red today.

**2. [MINOR] · `Variorum/Features/Import/PlainImportDrop.swift:33`; `notes/plans/fixes/vx-1361-drags-and-doors.md`, CLOSEOUT "Two limits" · The remaining Lenses and Compare grip fault is wider than the closeout says, and the run now lights it.**
- **Mechanism:** `LensesBoardView.swift:642` and `CompareBoardView.swift:2196` still drag a `String` (`lens-move:…`, `compare-move:…`). `PlainImportDrop` accepts plain text, so such a grip lights the sidebar or a Snippets target. The drop then mints a note or a snippet whose whole text is the token.
- The mint is old. The light offering it is new. Batch 2's record says so (item 5), but the closeout says only "one known id-paste remains".
- **Fix:** name all three roads in the closeout, the handoff and VX-1354: into a note's text, a note through the sidebar, a snippet through Snippets. This strengthens the rider's case; adding it is still the author's call.
- **Pin:** none for the wording. With VX-1354 added, add both grips to `noDragThatBeginsInTheAppLightsTheColumn`; they are red today.

**3. [MINOR] · `Variorum/Features/Shelf/ShelfViewModel.swift:804-806`, called at 577, 601, 628, 652, 675 · Five Bookcase toasts can still show the store's raw error, though the closeout says the Bookcase's toasts never do.**
- **Mechanism:**
  - `refuse(_ error: Error)` ends in `OpsRefusalCopy.message(for:)`, whose last resort is `String(describing:)`.
  - Its callers are New Shelf, Delete Shelf, `reshelve`, `starBook` and `dropBook`. `reshelve` and `starBook` are the act behind the drops VX-1357 just lit.
  - A store failure there toasts "SQLite error 1: …". By the unworded list in `RefusalFaceWordsTests`, only a store failure reaches it.
- Batch 5's record discloses it (second FOR THE ORCHESTRATOR, item 2). The closeout row does not. The doc at `RefusalFaceWordsTests.swift:177` ("for each kind of act it speaks for") is also untrue.
- **Fix:** end the helper in `ReadingsViewModel.plainWords(error)` and take its entry off the sweep list. If O-1361-8 bars that, narrow the closeout row and the test's doc.
- **Pin:** add `reshelve`, `starBook` and `createShelf` cases to `aBookcaseActTheStoreCannotDoSaysThePlainSentence`.

**4. [MINOR] · `Variorum/Features/Shelf/OnBoardDrop.swift:57` into `Variorum/Features/Import/DocumentImporter.swift:284` · A picture held over a book's row or a section header now lights the board, and the drop can only refuse it.**
- **Mechanism:** `BookcaseImportDrop.dropEntered` sets `targeted` for any `.fileURL`. `DocumentImporter.readFile` then throws `notADocument`.
- The board did this before the run. The rows and headers are new to it, and batch 2 made the sidebar dark for the same file. `ShelfView`'s comment "light only where a drop acts" is false for it. Recorded as batch 3's item 7, but not in the closeout's "Known and left".
- **Fix:** one light rule for both imports. The delegate's file is fenced to VX-24, so otherwise ticket it by name.
- **Pin:** the `aFileOverWhatStandsOnTheBoard…` drive with `Photo.png`, expecting darkness. Red today.

**5. [MINOR] · `Variorum/Features/Import/ImportModel.swift:188-193` · A drop carrying several pieces of text reports only the last one.**
- **Mechanism:** `for text in words { said = await importText(…) }` overwrites `said`, and also overwrites the file batch's outcome.
  - Three text items mint three notes and say "Imported 1 note.", with three undo entries.
  - A refused item followed by a good one loses its refusal.
  - Files skipped beside words that land lose "Skipped: …".
- The doc above promises the outcome of "everything it carried". The miscount is older than the run; the promise is new.
- **Fix:** gather the words into the one batch, or merge the outcomes, with a refusal never lost.
- **Pin:** `handleDrop` with two text providers, expecting "Imported 2 notes."; and with a skipped file plus words. Both red today.

**6. [MINOR] · `Variorum/Features/Shelf/NoteRowDrop.swift:28, 49, 63` · A gathering that hides owned notes lights for an owned note it already matches, though the drop changes nothing.**
- **Mechanism:** `alreadyIn` comes from `Queries.readingsContaining`, which applies the hide-owned exclusion (`ShelfQueries.swift:743`), so the gathering is missing from the set. The operation's `matchesRule` ignores the exclusion. The row lights, nothing is written, and the receipt says the gathering is already showing the note, which it is not.
- The file's head says the row "stays dark where the drop would only refuse or change nothing". Batch 3 recorded this as its item 5 ("Rare; not mended"); the closeout omits it.
- **Fix:** treat a hide-owned gathering as closed for a note owned elsewhere, or correct the head comment and ticket it.
- **Pin:** one more book in `whatTheRuleReadsOfAHeldNote`, expected dark. Red today.

**7. [MINOR] · `notes/plans/fixes/vx-1361-drags-and-doors.md`, "The run's sentence" and "Known and left" · The closeout claims more than the batch records support.**
- "Every drag shows where it will drop" is not true of findings 1 and 6, a shelf dragged to the strip's end (batch 3 item 3), or a sealed note in Lenses and Compare.
- "Known and left" omits findings 1, 3, 4 and 6 and the strip's missing end target. They sit only in the batch records, behind a general pointer.
- **Fix:** list each by surface, as OB-6 asks. No pin applies.

**8. [NIT] · `Variorum/Features/Shelf/ShelfView.swift:726-731, 790-796` · The dormant "my order" row keeps a false line.**
- While placing by hand, the line lights for any Bookcase token: the book over itself, the row right after it, and a dragged shelf, which that drop ignores. It is 1 pt in the accent, while `BookcaseDropLight.swift:7` says book rows wear the 2-pt drop ink.
- Unreachable today, since hand placing is stepped back (VX-15). Note it on that ticket.

**9. [NIT] · `VariorumTests/DragPayloadTests.swift:288` · The check on what `OnBoardDrop` takes reads `ShelfView.swift` only.**
- A later `.onBoardDrop` elsewhere taking `.token(String.self, …)` would pass the target walk. Drop the file filter.

**10. [NIT] · `Variorum/Features/Library/SidebarView.swift:505-506` · One comment carries a ticket, a provisional id and a path.** CLAUDE.md allows one pointer.

### Review foci

1. **Raw ids:** the Library, Pool and book-row roads are closed. What remains is VX-1354's three roads (finding 2).
2. **Red on old:** clean. The issue lines of batches 1 to 3, and those I read of the shared O1 leg, fail on the traced fact and not on a compile error or missing symbol.
3. **Lights:** findings 1, 2, 4, 6 and 8.
4. **What a drop does:** every change I found is recorded as ruled or PROVISIONAL.
5. **Raw errors:** finding 3. The phone's road is untouched; `Shared/` has no diff.
6. **Editor seam:** clean. `BlockDecor.swift` gains no TextKit 1 call, forced layout or storage write. The editor drop pin sends all four drag steps.
7. **Types:** clean. `io.lduarte.variorum.note-item` matches in the token, the plist and `DragTypeDeclarationTests`.
8. **Comments:** findings 1, 3, 4, 6, 8 and 10. No dates or batch narration in the added product comments.
9. **DEBUG-only names:** clean by reading. The new oracle's one use in `SidebarView.swift` is inside `#if DEBUG`. No Release build proves it yet, as the record says.

### Clean bill

- **`ReorderDropRule`:** the move is behaviour-preserving, and its two spellings agree by reading and by an exhaustive pin.
- **Write's grip:** the bar and the release ask one question. It matches the boundaries `EditorViewModel.moveBlock` already refuses, and a sealed note's refusal still speaks.
- **The Bookcase's import outline:** each target puts out only its own light, and none is set from `dropUpdated`. The after-drop case is pinned.
- **`NoteRowDropRule` for books:** it mirrors `addPostToReading`'s refusals (wing, finished, already in, cap), and the row's count uses the operation's own membership rule.
- **A note's drag costs one off-main read per open Bookcase,** proportional to gatherings, never to the corpus.
- **`message(for:)` and the wire's answers are unchanged,** held by `theSharedRoadsAnswerAsTheyDid`.
- **Tokens-only capture:** both doors keep the text, name choice and picks. The pad uses the standing refusal and park road, and an empty box still clears.
- **The Canvas:** the bank's light and the release share `dropTarget`, and a card already in the bank lights nothing.
- **Run claims checked:** the result lines quoted for batches 1 to 5 match their logs where a `console.log` exists. Batch 4's P0 and P0b have none, so I could not check those two. The diff counts match (32 product files, 1,090 added and 366 removed; 22 test files, 3,508 added).
- **Still open, as the closeout says:** batches 2 to 5 are not walked. S7 bears directly on finding 1.

## A NOTE ON ONE CLEAN-BILL LINE

"Batch 4's P0 and P0b have none": their untrimmed consoles were removed at 15:14 (3.6 GB each of printed pictures); each folder keeps `console.trimmed.log`, the whole console with each printed picture cut to its first 600 characters, with all twelve issues and the verdict line. The plan says so under "BATCH 4 — THE WINDOW, THIRD TRY".

## THE REVIEWER'S SECOND ANSWER (TEXTKIT2_NOTES read in full; received 2026-12-24 18:16; verbatim)

(a) I have now read `notes/TEXTKIT2_NOTES.md` whole, lines 1 to 323. I then re-read every `BlockDecor.swift` hunk and `BlockGripDropLineTests.swift` against it. Nothing was changed or run.

(b) One new finding. The code is older than this run, but it widens a fault the closeout already lists.

**11. [MINOR] · `App/Variorum/Variorum/Features/Editor/BlockDecor.swift:1034-1048`, `:1182`, `:1387`; `notes/plans/vx-1361/batch-4-grips.md`, FOR THE ORCHESTRATOR item 3; the closeout's "Known and left" · With seams on, a grip can lose its drag while its block is still on the page. The record describes this only with seams off, for a block scrolled off the page.**
- **Mechanism (traced by reading, not seen in the app):**
  - With seams on, `renderHandles` draws one pooled grip per visible block, and `pool` shrinks by removing the last views. Only the seams-off arm keeps the dragged block's grip.
  - Hold the lowest visible block's grip and scroll until one block fewer is visible, or let a block leave the note mid-drag. The grip in hand is then removed, whichever block it now stands beside.
  - `mouseUp` returns at `guard let superview`, so `dragEnded` never runs. The drop is lost, the bar stays up, and `dragEntryIndex` stays set until another grip is dragged.
- **Comment:** line 1034 ("A drag in flight keeps its handle alive regardless") is false with seams on.
- **Fix:** widen the ticket to both cases. The cure is to keep the grip in hand out of the pool until its release. Correct the comment when that is done, or now.
- **Pin:** in `GripWorld`, press the fourth grip, drag it to a lit boundary, render a state holding three frames, then release. Expect no bar left and the block moved. It should be red today, and red on the old code too, so VX-1391's change did not cause it.

(c) **Focus 6 stands as written.** The landing reads the cached `state.frames`, so a mouse move forces no layout, and the bar is a plain subview. The grip pins also respect the note's nested-run-loop fact: they wait for the release's act with `await`, never by pumping the run loop.

**The clean bill's "Write's grip" line needs a limit.** Corrected text:

- **Write's grip:** while the grip in hand stays on the page, the bar and the release ask one question. It matches the boundaries `EditorViewModel.moveBlock` already refuses, and a sealed note's refusal still speaks. If the page redraws with fewer blocks mid-drag, the grip can be taken down and the release is never heard (finding 11, older than this run).

**So the round stands at 1 MAJOR, 7 MINOR, 3 NIT.**

## THE IMPLEMENTER'S TRACE AND ITS AGREE OR DISPUTE

(Written by the round's implementer, per finding, before any fix.)

### LIVE STATUS

| # | Piece | State |
|---|---|---|
| R0 | The reading; the trace of each finding, with two print-only programs over the tree's own app library (built from `c73df1045`) | DONE 2026-12-24 (this commit) |
| R1 | Finding 1: the pins (`52ad1725b`), the fix (`3ab99fd65`) | DONE for the Open list. The AI section's half was STOPPED here (its line is under `Features/MCP/`) and is taken up in FINDING 1, THE AI SECTION'S HALF |
| R2 | Finding 5: the pins (`d68fbc288`), the fix (`f770f32d7`) | DONE |
| R3 | Finding 3: the pins (`ccfc992e3`), the fix (`48ab0b428`), the sweep's entry off with the pins | DONE |
| R4 | Finding 6: the pin (`e12c0f2f0`), the fix (`bb5668208`) | DONE |
| R5 | Finding 9 (`63cbd2ff4`); the comments of 4 (`1a06e6dad`), 10 (in `3ab99fd65`) and 11 (`31a6861aa`) | DONE |
| R6 | The left-windows scan and the standing source pins against the diff | DONE, headless (THE CHECKS, below) |
| R7 | The build into `App/Variorum/DerivedData/vx1361-b3` | **"\*\* TEST BUILD SUCCEEDED \*\*", ended 2026-12-24 18:44:20** (begun 18:40:31), from `31a6861aa`, no error line; log `bft-r1-fixed-1.log` |
| R8 | THE WINDOW PLAN, exact | DONE (this commit) |
| R9 | The window, red on old in place, the way back; the walk | PENDING the orchestrator. **No hosted leg has run on any of this** |

**What a fresh session does next:** nothing under `App/` before the orchestrator's word; then R9.

### THE TRACES

Findings 2, 7 and 8 are the orchestrator's own (THE ORCHESTRATOR'S BOUNDS) and were not traced here.

**1. AGREE, and it is WIDER than the finding says; neither of its two fixes works as worded.** Read off screen on the real column with three notes open (a titled window made deferred and never ordered in; the drag's target asked of AppKit's own search):
- Over a row, AppKit's target is the row's HALF (`OpenListRowHalves`), at rest too. The halves carry `.allowsHitTesting(false)` at rest, and that does not take a drop target away: it is asked, takes no file and no words, and nothing behind it is asked. The row's own drop (`:261`) stands under the half and is never reached. In the room under the rows it is the end zone's (`:346`). In each place the column's import, asked directly, answers `.copy` and lights.
- So "the halves already are" live only in flight is not true of a drop, nor is their doc's "a file never meets them". Making the row's floor and the end zone live like the halves would leave the half in front; handing on from the floor and the end zone alone would too.
- **Fix taken: the second of the two, made real.** All the list's drops, the halves included, STAND only while the list's own drag is in flight: the view that takes the drop is not there at rest, so AppKit finds the column. **Why not the first** (a delegate that hands a file on, as `OnBoardDrop` does): it would move her own reorder off the per-row `dropDestination` that the Open list's record ruled and two pins hold (`eachRowIsATargetedDropOnMainsRoadAndNoSessionFormRemains`, `eachRowsTwoHalvesAreDropsOnMainsRoadLiveOnlyWhileItsDragIsInFlight`: "no legacy drop delegate remains"), and no driven drag has ever reached those rows, so nothing but her hand could show that it still works.
- **What the fix leans on, tried off screen first** (the file's own structs with the change, in a column of the same shape): with the row's drag begun, the half, the floor and the end zone stand and take the row, the line lights, the row lands. At rest one target is left, the column's. The row's own view is not re-made as the drops come and go, so its drag is not cut. And a drop whose drag's end arrives FIRST still lands, though its target has left the window before SwiftUI runs its action: eight of eight.
- **One thing changes for another window's Open row:** at rest this list no longer takes it (it took it, showed a "+", and refused at the release). Nothing landed before and nothing lands now.
- **The other rows of the sidebar.** *The AI section's rows share the fault exactly* (`Features/MCP/MCPTrailSection.swift`, `MCPTrailRow.half(_:)`: two halves a row, `.allowsHitTesting(drag.inFlight(in: trail))`): read off screen on the real section, a file over any of its six halves is refused and the column stays dark. That file is closed to this round, so this half STOPS here; the line it needs is that the half's `dropDestination` stand only while `drag.inFlight(in: trail)`. *Not the mechanism:* the Starred list, the five areas and the mode rail have no drop target of their own, so the column is asked. The Bookcase's shelf names stand beside the board's import and not over it.

**3. AGREE.** `refuse(_ error: Error)` ends in `OpsRefusalCopy.message(for:)`; its five callers are New Shelf, Delete Shelf, `reshelve`, `starBook`, `dropBook`. The operations behind them refuse with `invalidShelfName`, `wingNotFound`, `shelfNotFound`, `readingNotFound` and `placementAnchorNotOnShelf` alone; the shared table words all five, and neither reader puts another sentence before it. So the helper's change of reader moves one thing: a failure of the store, which is said as the Mac's plain sentence. No other face calls the helper (it is private), and `message(for:)` is not touched.

**4. AGREE.** `BookcaseImportDrop.dropEntered` lights for any file URL, and `DocumentImporter.readFile` throws for a picture. Comment only, by the bounds.

**5. AGREE.** `handleDrop` hands the files to `importFiles` once and then each piece of text to `importText` in turn, and each answer overwrites `said`. The door's own rule is one gesture, one batch, one report, one undo entry (its doc, and `aMultiProviderDropRegistersOneCompoundAndOneReport`); the pieces of text never joined it. **Fix: the first of the two proposed**, the words in the one batch, so one ⌥⌘Z takes back the whole drop, as it does for files.

**6. AGREE with the fault; the proposed fix is WIDER than it.** `alreadyIn` reads `Queries.readingsContaining`, which leaves out a gathering that hides owned notes; the operation matches the rule and writes nothing. But the same gathering, for an owned note whose rule it does NOT yet meet, writes the tag: the drop acts. Closing the gathering to every owned note would leave that acting drop dark. **Fix: a gathering whose rule the note already meets counts as already in, hidden or not**, asked with the core's own pure evaluator (`GatheringLanes.matches`); the rule itself does not change. *For the orchestrator:* the receipt of both drops says the gathering shows the note, which a hiding one does not ("Already showing", "the gathering shows it now"); those words are not this round's.

**9. AGREE; the proposed fix does not work as worded.** Without the file filter the walk also meets eight `.token(` of other types (a tag's colour, a cut's word, a shortcut's key). What marks a target's take is its `hover:`, which every one must carry, so the filter becomes that.

**10. AGREE.** A comment only.

**11. AGREE** (comment only, by the bounds). With seams on, the pool is bound to frames by position and drops its last views when fewer blocks are visible; `mouseUp` returns where the handle has no superview. With seams off the handle is kept only while its block is among the frames.

## THE ORCHESTRATOR'S BOUNDS, GIVEN BEFORE THE TRACE (2026-12-24 18:16; scope only, never whether a finding is true: that is the implementer's trace)

- **1 (the Open list swallows a file or words):** in scope. It is the fault VX-1337 names on the surface this run opened, and the same shape O-1361-2 had mended on the Bookcase. If the trace agrees, fix it with its pin. No other open branch edits `OpenListDrag.swift` or `SidebarView.swift` (checked 18:14).
- **2 and 7 (the closeout's words):** the orchestrator's own, in the plan file. Not the implementer's.
- **3 (the Bookcase helper's raw last resort):** allowed as ONE widening of O-1361-8, if the trace shows it moves no other face and no wire answer: the helper `refuse(_:)` in `ShelfViewModel` ends in the second reader `plainWords`, its entry leaves the sweep pin's list, the pin gains the three cases. Two of its five callers are the acts behind drops this run lit. Recorded as O-1361-12 in the plan if applied.
- **4 (a picture lights the Bookcase):** no product fix here. What the Bookcase's import takes is the document importer's knowledge, and that file is another run's (the fence). Correct the false comment in `ShelfView`; the orchestrator tickets it by name and tells that run's lead.
- **5 (several pieces of text, one receipt):** in scope: this run made the receipt speak, so a wrong count is this run's word.
- **6 (a hide-owned gathering lights for a note it will not show):** in scope if the mend is the rule's own (the row dark, as for a note already in), small and pinned; it follows her rule that a light shows only where the drop will act. If it needs more than the rule, correct the head comment and say so; the orchestrator tickets it.
- **8:** no code. The orchestrator notes it on VX-15.
- **9, 10:** in scope (a test's filter; a comment's pointers).
- **11 (a grip can lose its drag with seams on):** no product change: it is older than this run, beside the editor seam, and its cure is new behaviour with its own ticket (the orchestrator widens the ticket already owed). The comment at `BlockDecor.swift` line 1034 is false today: correct it in place, comment only.

## THE ORCHESTRATOR'S ARBITRATION

(Written after the implementer's trace, for any finding it disputes.)

## THE FIXES AS APPLIED

**Not done (said first).** No hosted test has run and nothing was on screen: every red and green below was read OFF SCREEN, by print-only programs that run the pins' own bodies against the app library of a built tree (before the fixes, the library of `c73df1045`; after them, the build of `31a6861aa`). They are readings, not the gate. **The AI section's rows still swallowed a file or words when this was written** (finding 1's other half; fixed since, FINDING 1, THE AI SECTION'S HALF). Nothing here is walked, and her hand check of the Open list's reorder now matters more: the fix changes WHEN those drops stand, and no driven drag has ever reached those rows.

| # | The pin | On the code before the fix | The fix |
|---|---|---|---|
| **1** | `SidebarImportDropTests.aDropOverTheOpenListIsTheColumnsImport`: a row's upper half, its lower half, the margin beside it, the room under the rows; a real `.md`, then words, on the target AppKit asks there. The premise holds each place to the list: with a row in flight the front target there is the list's own | RED, 16 issues (4 a place): the held drag is refused and nothing lights. A drag refused while held is never dropped, so the pin stops there, as a real one does | `OpenListDrag.swift`: each of the list's three kinds of drop stands inside `OpenListDropInFlight`, which draws it only while the list's own drag is in flight. The road (`dropDestination` per target), the halves, the line, the door and the landing are as they were |
| **1**, the fix's own risk | `OpenListDragMountTests.aDropWhoseDragEndsBeforeItsActionStillLands` (a half, the end zone) | GREEN, a guard on both sides: on the fixed code the target has left the window before the drop's action runs, and the row lands | |
| **3** | `RefusalFaceWordsTests.aBookcaseActTheStoreCannotDoSaysThePlainSentence`, five cases more (a new shelf, a deleted one, a book put on a shelf, a starred book, one placed by hand); `RawErrorSweepTests.everyRawErrorSiteIsNamed` without the helper's entry; the guard `aRefusalThatHadWordsKeepsThem` with three of those doors' worded refusals | RED, 5 cases, each SQLite's own words in the toast; RED, 1 issue (`ShelfViewModel.swift:805`); the guard GREEN | `ShelfViewModel.refuse(_ error:)` ends in `ReadingsViewModel.plainWords` |
| **5** | `ImportFacesTests.aDropOfSeveralPiecesOfTextIsOneImport`; `…whatADropRefusesIsSaidBesideWhatItLands` (a picture beside words; blank words first; blank words last; two blanks, a guard) | RED, 2 issues ("Imported 1 note." for two, one undo leaves a note); RED in three cases, 1 issue each (the refusal lost, or "nothing to import" over a note that landed) | `ImportModel`: files and pieces of text go in as one batch (`importGesture`); `importFiles` and `importText` are that road with one kind each |
| **6** | `BookcaseDropLightTests.aGatheringLightsOnlyWhereTheDropWouldWrite`: seven gatherings, the light against what the drop's own operation then writes, one row read as drawn | RED, 5 issues: four hiding gatherings light for a drop that writes nothing, one of them as drawn | `NoteRowDrop.swift`: a hiding gathering whose rule the note meets joins `alreadyIn`. The rule is unchanged |
| **9** | `DragPayloadTests.aBooksRowTakesANotesTokenThroughItsOneHandler` over every file, a take told by its `hover:` | Green on this tree, as it was. Its bite, read over a copy of the sources with a second target in another file taking a `String`: the old filter passes, this one names the file | Test only |
| **4, 10, 11** | none (comments) | | `ShelfView.swift`, `SidebarView.swift`, `BlockDecor.swift`: no code line of the three changed in this round |

**Finding 3, which faces move (O-1361-8 widened by one helper).** Five toasts of the Bookcase, and only where the store itself fails: New Shelf, Delete Shelf, a book put on a shelf (a drop on a name or a header, Move to Shelf ▸), a book starred by a drop on "starred", a book placed by hand (stepped back today). Not moved: every refusal those operations raise (the shared table words all five, and the guard reads three of them at these doors); `message(for:)`, so every other face and the wire's hook (`theSharedRoadsAnswerAsTheyDid` answers as before). The sweep's list loses one entry: 256 sites in 112 pairs, 218 of them VX-1434's.

**An older pin mended on the way** (`d68fbc288`): `aMultiProviderDropRegistersOneCompoundAndOneReport` read the report as soon as the notes stood in the store, before the door had given it; off screen it failed six times in seven, on the old code. It waits for the door's own word now and asks what it asked.

### PROVISIONALS OF THIS ROUND (each hers; the orchestrator carries them to `notes/QUESTIONS.md`)

- **P-1361-L1-1 — what a piece of dropped text is called when it could not land beside something that did.** Built: "Imported 1 note. Skipped: dropped text (nothing to import)." Alternatives: its own first words, in quotes; or its refusal's sentence after the count. A drop of nothing but text that all fails the same way says that sentence alone, as before.
- **P-1361-L1-2 — one ⌥⌘Z takes back every piece of a drop.** Built, for text as it already was for files (the door's written rule: one gesture, one undo entry). Before, each piece of text was an entry of its own. Alternative: keep an entry a piece.

### FOR THE ORCHESTRATOR (none built)

1. **DONE since (FINDING 1, THE AI SECTION'S HALF). The AI section's rows** (finding 1's other half): in `Features/MCP/MCPTrailSection.swift`, `MCPTrailRow.half(_:)`, the `dropDestination` should stand only `if drag.inFlight(in: trail)`, as `OpenListDropInFlight` does; `.allowsHitTesting` stays, for the clicks. A pin like finding 1's, over a mounted section (the rig is in `probes/open-list-at-rest.txt`). No other branch on origin changes that file (checked 18:49).
2. **A gathering that hides owned notes answers a drop untruly:** "Already showing — it matches this gathering's rule." and "… the gathering shows it now." for a note it hides (`BookcaseCopy.collectReceipt`, half of it in `App/Variorum/Shared/`). And an owned note whose tag it lacks still lights and is tagged, though the gathering will not show it: refuse, tag and say so, or as it is. Hers; a ticket.
3. **The walk.** Row S7 (a file on an Open row, and in the room under the list): the whole column is outlined, one note, one receipt. Beside it a file on an AI section row: nothing lights and nothing lands, until item 1. And her hand check of the reorder (down one, up one, into the room under the last row), before anything else of finding 1 is called done.
4. **DONE since (round 2, `ladder-round-2.md`).** The copy list gains "dropped text" (`Features/Import/ImportModel.swift`), and its lines for that file's other words have moved.
5. **The two other `.allowsHitTesting` halves with a drop** (`Features/Settings/WingsPane.swift`) have no import behind them; nothing is swallowed there.

### THE CHECKS

- **The left-windows scan**, its own code in a print-only program over this tree: 925 files, 346 make a window, 0 tests uncovered, nothing unparsed. The two suites that gained tests without the trait (`ImportFacesTests`, `RefusalFaceWordsTests`) make no window.
- **The standing source pins, run headless over this tree, all as they ask:** `DeadVocabularyTests` (4), `NoLiteralColourTests` (2), `ChromeLineLimitTests` (1), `AlertCancelSweepTests` (2), `OpenListDragFaceTests`' three that read the sources, `DragPayloadTests`' three walks, `RawErrorSweepTests` (2). The other suites that read a changed file by name read `SidebarView.swift` or `ShelfView.swift`, where this round changed comments only; they are in F2 all the same.
- **The four core-package suites that read the app's sources**, by filter, 18:46: "✔ Test run with 6 tests in 2 suites passed after 14.815 seconds." and "✔ Test run with 5 tests in 2 suites passed after 1.516 seconds." (log `core-r1-pins.log`).
- **Every pin above, and its neighbours, off screen over the fixed build** (18:45): 28, 5 and 17 readings, all as they ask; no window on screen.
- **No DEBUG name was added or used** in the product diff. Nothing under `Features/MCP/`, `Features/Takes/`, `App/Variorum/Shared/` or `Sources/`; `DocumentImporter.swift` untouched.
- **Machinery.** One build of the app (no other running at its start), small compiles of print-only programs at `nice -n 10`, one core run. No debugger, sampler or tracer; no stage claim; no app started. The programs left fifteen empty preference files, removed by name.

## FINDING 1, THE AI SECTION'S HALF

(A fresh implementer's, under O-1361-13. It began 2026-12-24 18:51. The orchestrator changed the order at the start of the work: the trace, the pin, the fix and the reading of the source pins first; then main is merged in by the orchestrator; then the scan, the core suites, the one build and the corrected window plan.)

### LIVE STATUS

| # | Piece | State |
|---|---|---|
| A0 | The reading; the trace | DONE, **by reading** (this commit) |
| A1 | The pin and the guard, before the fix (`SidebarImportDropTests`) | DONE (`dc9d78367`), compiled as written. Off screen on the code before the fix, 19:02: **the pin RED by exactly the 8 issues predicted, the guard GREEN in both cases**; the reflection holds, so no DEBUG handle was needed |
| A2 | The fix, in `MCPTrailSection.swift` alone | DONE (`3614d5e5a`), compiled as written |
| A3 | The standing source pins read against the diff | DONE, **by reading** (this commit; below) |
| A4 | The left-windows scan over the merged tree, a print-only program, 19:02 | DONE: 925 files, 346 make a window, **0 tests uncovered**, nothing unparsed |
| A5 | **The build into `App/Variorum/DerivedData/vx1361-b3`** | **"\*\* TEST BUILD SUCCEEDED \*\*", exit 0, ended 2026-12-24 19:08:13** (begun 19:02:44), from `1e3f35094` (its code is the merge commit `4ee8656bb`'s: `git diff --stat 4ee8656bb 1e3f35094 -- App Sources Tests Package.swift` prints nothing), no error line; log `bft-r1-fixed-2.log`. The app's and the test bundle's signatures verify |
| A6 | The suite's bodies off screen on the fixed build, 19:09 (`probes/ai-section-rows-offscreen.txt`) | DONE: both cases of the pin and both of the guard green; the Open list's four and the rest of the suite's bodies green, 19 readings of 10 tests; no window on screen |
| A7 | The four core suites on the merged core, by filter, 19:10:47 | DONE: "✔ Test run with 6 tests in 2 suites passed after 15.012 seconds." and "✔ Test run with 5 tests in 2 suites passed after 1.569 seconds." (log `core-r1-pins-2.log`) |
| A8 | The source walks that are this run's own, headless over the merged tree: `DragPayloadTests`' three, `RawErrorSweepTests`' two | DONE: all as they ask, so main's two product files trip neither |
| A9 | The DEBUG-only text sweep, over the tip and over main at `6ad788f43` | DONE: the new entries by name and file are five, all the word `_`, an argument without a label, in files of batches 1 to 4. The AI section's fix adds none. None is a DEBUG name |
| A10 | THE WINDOW PLAN corrected for these two tests and for main | DONE (this commit) |
| A11 | The window, red on old in place, the way back; the walk | PENDING the orchestrator. **No hosted leg has run on any of this** |

### THE TRACE

- **Who stands in front.** `MCPTrailRow` lays two halves over the whole row (`MCPTrailSection.swift:235`), each a `dropDestination(for: MCPTrailDragToken.self)` (`:276-285`), drawn whatever is or is not in flight. The column renders the section inside itself (`SidebarView.swift`, `footerSection.content(rowHeight)`), and its import is one `.onDrop` on the whole column. So over a row there are two targets, a half in front and the column's behind.
- **Who is asked.** Every SwiftUI drop target on the Mac is an AppKit view of its own, registered for all data whatever it takes (`SwiftUIDropDrive`'s head, measured), and AppKit asks the front registered view under the pointer and no other. `.allowsHitTesting(drag.inFlight(in: trail))` (`:272`) does not take that view away. The round's first implementer read exactly this on the real section, off screen (`probes/open-list-at-rest.txt`, `ai`): over each of six halves at rest AppKit names the half.
- **What it answers.** A half takes only `io.lduarte.variorum.ai-trail-row`. A file and words are neither, so it answers no operation: nothing lights, a release there is never a drop, and `PlainImportDrop` is never asked. Nothing is said, because nothing ran.
- **The state the fix needs is there.** `MCPTrailDragState` is the section's own, set when the row's payload is made (`beginDrag`) and cleared by the drag session's end or the drop, and `inFlight(in:)` already answers no for a row that has left the trail. The fix stays inside the row.
- **What it does not touch.** The row order and what the section lists are the trail's (`MCPTrail.groups(showing:)`, `MCPTrail.reordered`), which no drop target decides; `notes/MCPSpec.md` rules both (asks float, one row per place, a row moves among its own kind), and nothing of the wire is in this file.

### THE FIX AS WRITTEN, AND WHAT EACH PIN READS (written by reading, before any compile; read off screen since, exactly so)

**The fix.** In `MCPTrailRow`, `.overlay { halves }` is now `.overlay { if drag.inFlight(in: trail) { halves } }`, and the halves' `.allowsHitTesting(drag.inFlight(in: trail))` is gone: the same condition, which decided whether the halves took hits, decides whether they stand, so a half that stands takes them. Those two lines and their comment are the whole product diff. The conditional is in an overlay behind which the row itself does not change, so the drag that began on the row is not cut when the halves come up (the Open list's drops were read to behave so).

| Pin | On the code before the fix | On the fixed code |
|---|---|---|
| `aDropOverAnAISectionRowIsTheColumnsImport` (2 cases: 3 points above and 3 points below a row's middle) | RED, **8 issues**, 4 a case: "a text file over an AI section row, just above its middle: a drop there would act" and "… so the column is lit", the same for words. A drag refused while held is never dropped, so nothing after it is asked | `.copy`, the outline, one note, "Imported 1 note." as one receipt, for the file and for the words; the section's rows as they were |
| `anAISectionRowLandsWhereItsLineShowed` (2 cases: the drag's end told after the drop, or before its action runs) | GREEN, a guard: the halves stand whatever is in flight | GREEN: the first row held over the last row's lower half, the line at that row's lower edge, the import dark, and the row lands last |

- **How the test makes the rows stand.** A real `MCPDoor` attached to the test's session, its server off, is handed three write receipts through `landReceipt`, the road a client's landed write takes; each is a row. The column is given the section through the same `FooterSection` the root composes. The section itself asks nothing about an approved client: its rows come from the trail and the dial alone, and only an approved client has a tool to write with.
- **Where a row stands** is read from the section's own layout (its frame and the row pitch the column hands it), and required before it is used: one header and three rows, all in view.
- **How the guard says that a row is in flight.** The section keeps its drag in private state and has no DEBUG handle, unlike the Open list, and no drag can be started in a test. The guard therefore holds the real section as a property of a small test view, so that SwiftUI installs its state there, draws its body, and reads the drag that body reads. It held off screen on both sides, so no handle was added to the section. The red pin does not use it: it mounts the section as the root does.
- **O-1361-5.** The import's drop runs inside AppKit's call (a `DropDelegate`), so its note is made in the test's scope. The row's landing runs after it, outside the test's scope, and reads no dependency: `moveTrailEntry` reorders the trail in memory.
- **The Open list's pin** now asks through the helper both pins share. What it asks is unchanged but for one thing: the status line is cleared before each drop, so the second drop's receipt is its own and not the first's, still standing.

**What changes beside it:** an AI section row dragged from another window's sidebar was taken by a row at rest (a "+", then a refusal at the release); now nothing at rest takes it. Nothing landed before and nothing lands now. No words, no row order, nothing the section lists and nothing of the wire changes. No PROVISIONAL call.

### THE STANDING SOURCE PINS, READ AGAINST THE DIFF

The product diff adds no string, no colour, no alert, no `fixedSize`, no drag or drop spelling and no DEBUG name; it moves one condition.

| Pin | What it reads | Against the diff |
|---|---|---|
| `MCPTrailHandModelTests.theFaceRendersItsDeclaredDoors` | the row's source: the ✕ before the symbol, `.draggable(beginDrag())`, `.dropDestination(for: MCPTrailDragToken.self)` | all still in the row |
| `MCPTrailFoldTests.theHeaderIsTheFoldsPressAndTheSidebarKeepsAFoldedSection` | the header's source; `SidebarView.swift` | neither changed |
| `DragPayloadTests`' three walks · `DragTypeDeclarationTests` | every drag source and drop target; the declared types | one `beginDrag()` and one target taking `MCPTrailDragToken`, as named |
| `MCPIconTwinsTests` | which files draw the shared glyph, this file among them | the glyph's line is unchanged |
| `OpenListDragFaceTests` | the Open list's own `.allowsHitTesting` line | that file did not change; no pin asks for the AI section's |
| `RawErrorSweepTests` · `NoLiteralColourTests` · `ChromeLineLimitTests` · `AlertCancelSweepTests` · `DeadVocabularyTests` · the vocabulary sweeps | words, colours, alerts, error text; none by line number | nothing of theirs added |
| `MCPAsksWaitTests` · `SettingsAccentInkTests` · `BadgeFamilySplitTests` | the ask's road, the pane's ink, the marks' switch | nothing of theirs in the diff |
| Core: `MCPProviderNeutralityTests` · `UndoLabelVocabularyTests` · `OutflowRetirementTests` | string literals and names under the app's folders | none added; the pin's client name is in the tests' folder, which they do not read |
| Core: `MCPWireNeutralityTests` · `MCPTagDeletionHersAloneTests` · `NoteMemorySeamSourcePinTests` | the wire's files; the acts that delete a tag; the note memory's store, the tests' folder too | none of them met |
| `LeftWindowsCoverageTests` | every test that can make a window | the file's one suite carries the trait and both new tests are in it; the scan itself runs at BUILD NOW |

### MAIN, MERGED IN BEFORE THE BUILD (`4ee8656bb`, main at `6ad788f43`)

- Under `App/` main brought two product files (`MCPPaneCopy.swift`, `TutorialSeeder.swift`) and two test files. It touched none of the five product files this round changes, nor `SidebarView.swift`, nor `SidebarImportDropTests.swift`.
- `MCPWingFacesTests.swift` names one type this run changes, `OpsRefusalCopy` (batch 5's; it asks `message(for:)`, which did not change). `TutorialMCPChapterTests.swift` names `MCPTrailSection` (its list of doors, unchanged). Both join F2. Neither makes a window.

**Machinery, said plainly.** Five small compiles of print-only programs (the first failed), one build, one core run, one at a time, none beside another build. The scratch folder is shared by the whole run: this session's first program was written into a folder an earlier, finished session had used, over five of its throwaway files (`build.sh`, `gen.py`, and `pins/`' `Main.swift`, `Drive.swift` and `build.log`); what those programs answered stands in THE CHECKS; their own text there is gone. Nothing in the repo or the build folders was touched by it.

**For the walk:** the row "a file on an AI section row: nothing lights" of FOR THE ORCHESTRATOR, item 3, turns round: the whole column is outlined, one note, one receipt. And her hand check of the Open list's reorder should take one AI section row down and up as well: no driven drag reaches either list.

## THE WINDOW PLAN (every leg `test-without-building` through `Tools/hosted-run --targeted`; normal host, no knobs)

**1. The product.** `App/Variorum/DerivedData/vx1361-b3`, built from `1e3f35094` (19:08:13); every commit after it is `notes/` only (`git diff --stat 1e3f35094 HEAD -- App Sources Package.swift` prints nothing). The app's and the test bundle's signatures verify. It holds batches 1 to 5, this round with the AI section's half, and main at `6ad788f43`.

**2. The commands** (zsh, from `~/dev/variorum-vx-1361/App/Variorum`):

```zsh
X=DerivedData/vx1361-b3/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
own=(
  SidebarImportDropTests OpenListDragMountTests OpenListDragFaceTests ImportFacesTests RefusalFaceWordsTests
  RawErrorSweepTests BookcaseDropLightTests DragPayloadTests
)
pins=($own
  OpenListDropRuleTests OpenListDropDoorTests OpenListStarredFilterTests LeftWindowsCoverageTests
  NoLiteralColourTests ChromeLineLimitTests AlertCancelSweepTests DeadVocabularyTests VocabularySweepTests
  CommitVocabularyTests StatusSeamVocabularyTests SnippetsVocabularyTests CopyRegisterPinTests
  Phase13pCopySweepTests VM61MacStatusSeamPinTests VM62MacRefusalWordsPinTests MCPWireRefusalSweepTests
  RefusalTableConvergenceTests OpsRefusalTableIntegrityTests RawErrorWordsTests SnippetsDropTests
  CRLFImportDoorTests ConfirmationsSettingTests DragTypeDeclarationTests BookcaseDragFaceTests
  BlockGripDropLineTests ReorderDropRuleTests
)
reg=(
  BindDoorTests BookAscentDeclarationTests BookCarryLiveBlockTests BookDoorsEverywhereTests
  BookIndexCarryAnchorTests BookIndexCarryBlockTests BookIndexTakesTests BookIndexToOutlineBlockLandingTests
  BookIndexToOutlineCarryTests BookNamePerWingDoorTests BookNoteBoxOpenDoorTests BookNoteTitleMenuTests
  BookOrderConversionTests BookRowMenuTests BookcaseBoardBrainTests BookcaseCensusMenuTests
  BookcaseCensusOverlayTests BookcaseGatheringCountTests BookcaseHintYieldsTests BookcaseMastheadPopoverTests
  BookcaseOutsideWriteTests BookcaseQuickEntryPlacementTests BookcaseRowFreezeTests BookcaseStarredShelfBrainTests
  BookcaseStarredShelfDropTests BookcaseViewModelTests CalloutEmojiPickerTests CalloutSwatchTests
  CapabilityRegistryTests CreationTargetTests DebugOracleOwnershipTests DebugOracleScopingTests
  DebugOracleTwoWindowTests DocumentImportDoorTests DuplicateBookNameDoorTests DuplicateDoorsTests
  GatheringKindWordTests IAAndTrashShapeTests IconTooltipTests IndependentWorkspaceTests MCPGatheringIconTests
  MCPIconTwinsTests MCPTrailDoorTests MCPTrailFoldTests MCPTrailHandDoorTests MCPTrailHandModelTests
  MCPTrailModelTests MCPWingFacesTests
  MembershipChoiceTests MoveToShelfGateTests NewBookSheetTests NoteBoxCompositionTests NoteBoxGeometryTests
  NoteBoxSlotTests NoteDeleteConfirmEdgeTests NoteDeletionActTests NoteDeletionDeclarationTests
  NoteDeletionNavigateAwayTests NoteExportTests NoteOnlyWindowTests OneTimeCodeAutoFillTests OpenListCloseDoorTests
  OpenListCloseShellTests OpenListHeightTests OpenListLandingTests OpenListLayoutMountTests
  OpenListRowCloseDoorTests OpenListWingRenameTests PaneMountWindowTests PostDetailModeMemoryTests
  PostDetailRoutingTests PrivateMarkFaceTests PromoteAndPaletteTests QuickEntryWingLabelTests SharedMarkDoorTests
  ShelfModelTests ShellChromeTests SidebarLayoutTests SidebarNoteBoxDoorFacesTests SidebarNoteBoxTakesCellClickTests
  SidebarNoteRowMenuTests SidebarRowLeadsTests SidebarSearchFieldPlaceTests SidebarSearchFieldRuleTests
  SidebarSearchFieldShellTests SidebarSectionFollowTests SidebarSectionWindowMountTests
  SidebarSectionWindowRuleTests SidebarSmokeTests SidebarTransitionBeatTests SpawnAndBindLimbTests StarActingTests
  StarDeclarationTests StarTargetingTests StarredScrollLayoutTests StarredScrollMountTests StatusToastCardsBandTests
  StatusToastEmptyBandRuleTests TourOfferCardTests TutorialBooksLessonTests TutorialBooksRitualTests
  TutorialCurrencyTests TutorialMCPChapterTests TwoWindowMountTests WindowRegistryTests WindowUnmountTests WingActAcrossWindowsTests
  WingChordsAndLabelDoorTests WingDeliberateLandingTests WingPaletteDoorsTests WingSwitcherChordTests
  WingSwitcherTests WordsBandSurfaceTests WorkspaceCloseActTests WriteTakesPanelTests
)
own=(${own/#/-only-testing:VariorumTests/}); pins=(${pins/#/-only-testing:VariorumTests/}); reg=(${reg/#/-only-testing:VariorumTests/})
# ../../Tools/hosted-run --targeted --evidence DerivedData/vx1361-r1-w/<leg> --expect-at-least <N> \
#   -- xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' "${sel[@]}"
```

`reg` is every suite of every test file that names a changed type (the Open list's drag types, `ImportModel`, `PlainImportCopy`, `NoteStanding`, `ShelfViewModel`), or the sidebar or its oracle, or reads a changed file by name; minus `pins`. Left out: `LibraryListFaceRigTests`, `MCPAsksWaitCaptureTests`, `MCPShareFacesCaptureTests`, `NoteExportMenuGateTests`, which skip whole. The counts are from the declarations with comments and strings taken out, a parameterized test counted once; the same count gives batch 5's two regression lists exactly (one more in the first, this round's own). Every name is a declared type, none is named twice, none is an XCTest class. **Since then `reg` gained three**: `MCPIconTwinsTests` (7; it reads the AI section's file by name), `TutorialMCPChapterTests` (8; it names `MCPTrailSection`) and `MCPWingFacesTests` (12; it names `OpsRefusalCopy`). A fresh count of the same kind gives this plan's first three totals exactly on `31a6861aa` (59, 216, 675) and the ones below on the merged tree; of the suites already listed only `SidebarImportDropTests` moved, 9 to 11.

**3. The legs, in this order. P0 first and alone: if it is not green, stop there.**

| Leg | Selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **P0**, the changed suites alone | `own` · 61 | "✔ Test run with 61 tests in 8 suites passed", no issue, no restart, no warning of a missing random source (every new drop lands through a delegate, and the Open list's and the AI section's landings mint nothing) | ≈ 3 |
| **F1**, the pins | `pins` · 218 | "✔ Test run with 218 tests in 35 suites passed" | ≈ 5 |
| **F2**, the regression list | `reg` · 700 | "✔ Test run with 702 tests in 115 suites passed", two of them skipped by their own knob (`SidebarSectionWindowMountTests`' two trace legs), so 700 execute | ≈ 6 |

**4. RED ON OLD, in place (O-1361-6's road), at the orchestrator's word, after P0, F1 and F2.** With everything committed, and named in the plan first. **Five** product files go back to `d0116a962`, uncommitted, and no test file. (Checked on the merged tree: main touched none of the five, and since `d0116a962` each was changed by this round's one fix commit alone, so putting that content back loses nothing of main's.)

```zsh
cd ~/dev/variorum-vx-1361; P=App/Variorum/Variorum
for f in Features/Library/OpenListDrag.swift Features/Import/ImportModel.swift \
  Features/Shelf/ShelfViewModel.swift Features/Shelf/NoteRowDrop.swift \
  Features/MCP/MCPTrailSection.swift; do
  git show d0116a962:$P/$f > $P/$f
done
```

`SidebarView.swift`, `ShelfView.swift` and `BlockDecor.swift` changed by comments alone and stay. No test names a symbol the fixes added; the pins compiled and ran against the old library already. The way back: `git restore --worktree` of the five, an empty `git diff`, a clean `git status`, one more incremental build.

| Leg | Selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **O1** | `own` · 61 | 61 tests in 8 suites. **Exactly these 7 fail, by 40 issues**; 54 pass | ≈ 3 |

| The red | Issues | What they print |
|---|---|---|
| `SidebarImportDropTests.aDropOverTheOpenListIsTheColumnsImport` (4 cases) | 16 | "a text file over a row's upper half: a drop there would act", "… so the column is lit"; the same for words, and at the other three places |
| `SidebarImportDropTests.aDropOverAnAISectionRowIsTheColumnsImport` (2 cases) | 8 | "a text file over an AI section row, just above its middle: a drop there would act", "… so the column is lit"; the same for words, and just below |
| `ImportFacesTests.aDropOfSeveralPiecesOfTextIsOneImport` | 2 | the outcome "Imported 1 note."; "one undo takes back the drop" |
| `ImportFacesTests.whatADropRefusesIsSaidBesideWhatItLands` (3 of its 4 cases) | 3 | "Imported 1 note." twice, "nothing to import" once |
| `RefusalFaceWordsTests.aBookcaseActTheStoreCannotDoSaysThePlainSentence` (the 5 new cases of 9) | 5 | "SQLite error 1: no such table: shelf …" or "… reading …" |
| `RawErrorSweepTests.everyRawErrorSiteIsNamed` | 1 | "ShelfViewModel.swift:805 can show an error's own text" |
| `BookcaseDropLightTests.aGatheringLightsOnlyWhereTheDropWouldWrite` | 5 | "its tag, hidden: the row stays dark"; "…: lights true, the drop writes false" for four gatherings |

Green on both sides, by design: `aDropWhoseDragEndsBeforeItsActionStillLands`, `anAISectionRowLandsWhereItsLineShowed`, `aRefusalThatHadWordsKeepsThem`, the two blanks' case, `aBooksRowTakesANotesTokenThroughItsOneHandler`. A red that says "is the list's" is the premise and not red on old; so is one of the AI section's that says "it is laid out", "all in view" or "each change is a row". Every number here was read off screen on the old library; a pin green in the leg is hollow: recorded, never "fixed".

## THE WINDOW AND RED ON OLD, AS RUN (the orchestrator's hands; 2026-12-24 19:46; the full record is THE LADDER in `notes/plans/fixes/vx-1361-drags-and-doors.md`)

Main (`6ad788f43`) was merged into the branch at 19:00:48, between the AI section's fix and the round's one build (19:08:13, from `1e3f35094`). On that build, each leg the gate for the next:

| Leg | The run's own line | Reading |
|---|---|---|
| P0 | "✔ Test run with 61 tests in 8 suites passed after 88.694 seconds." | 61 executed, 61 passed |
| F1 | "✔ Test run with 218 tests in 35 suites passed after 138.838 seconds." | 218 executed, 218 passed |
| F2 | "✔ Test run with 702 tests in 115 suites passed after 210.690 seconds." | 700 executed, 700 passed; 2 skipped by their own knob |
| O1, the five files back to `d0116a962`'s, in place | "✘ Test run with 61 tests in 8 suites failed after 88.780 seconds with 40 issues." | 61 executed, 54 passed, 7 failed: exactly the 7 predicted, by name and by issue count |

The five files were restored at 19:45:03 with an empty diff. Evidence: `App/Variorum/DerivedData/vx1361-r1-w/` (ignored by git). **Not walked:** nothing of this round has met the running app; its rows are in the third walk's kit.

## THE ORCHESTRATOR'S OWN DISPOSITIONS (findings 2, 7 and 8)

Recorded in THE LADDER of the plan file: finding 2 and finding 7 corrected in place in CLOSEOUT — WHAT SHIPPED (the grips' three roads; where the run's sentence is not yet true, by surface), finding 8 noted on VX-15. Finding 4's cure was taken by the publishing run into its drops batch. Finding 11's cure (a grip that loses its drag) is a ticket owed at the closeout, for both of its cases.

