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
| R1 | Finding 1: the pins, then the fix | NOT STARTED. The AI section's half is STOPPED: its line is under `Features/MCP/` |
| R2 | Finding 5: the pins, then the fix | NOT STARTED |
| R3 | Finding 3: the pins, then the fix, the sweep's entry with it | NOT STARTED |
| R4 | Finding 6: the pin, then the fix | NOT STARTED |
| R5 | Finding 9 (a test); findings 4, 10 and 11 (comments) | NOT STARTED |
| R6 | The left-windows scan and the standing source pins against the diff | NOT STARTED |
| R7 | The build into `App/Variorum/DerivedData/vx1361-b3` | NOT STARTED |
| R8 | THE WINDOW PLAN, exact | NOT STARTED |
| R9 | The window, red on old in place, the way back | PENDING the orchestrator |

**What a fresh session does next:** the first row above that is not DONE.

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

(Per finding: the pin, its red on the old code, the fix, the commits.)
