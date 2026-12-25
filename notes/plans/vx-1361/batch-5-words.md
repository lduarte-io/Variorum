# VX-1361 BATCH 5 — words where a door fails or does nothing (VX-1362 · VX-1348)

*The implementer's record. The brief is `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 5 BRIEF", with its "Added …" paragraph over it. Nothing here is canon; what canon or another run should take from it is under FOR THE ORCHESTRATOR.*

**Not done (said first):** nothing is built. No line under `App/` is written, product or test, and nothing was compiled or run (LIFT is not given, and builds are paused). Every mechanism below is traced BY READING on the code of `a94c58ad3` (tip `c9cb83800`); every RED and GREEN is a design's prediction. Four things need the orchestrator's word at LIFT (WHAT I ASK AT LIFT).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: the brief's records, SurfaceContracts (The app; Doors), QUESTIONS #127, the standing pins. *`notes/TEXTKIT2_NOTES.md` not read: only `EditorViewModel`'s status strings are in reach, never the surface* | DONE |
| 1 | The inventory, classed, with the road to each face | DONE |
| 2 | The traces: VX-1362's roads by hand; VX-1348 at both capture doors | DONE, by reading |
| 3 | The fixes, the sentences, the pins and the walk designed in words | DONE (this commit) |
| 4 | The seam, then the pins, then the fixes, then the copy list, each its own commit | NOT STARTED: waits for LIFT |
| 5 | The fixed state built; the DEBUG-only sweep; the exact WINDOW PLAN | NOT STARTED: waits for LIFT and for builds free |
| 6 | The window, the old state in place, O1, the way back | PENDING the orchestrator |
| 7 | The walk | PENDING its driver |

**What a fresh session does next:** nothing under `App/` before LIFT. Then row 4, from THE DESIGN and THE PINS, with the answers to WHAT I ASK AT LIFT.

## THE INVENTORY (`App/Variorum/Variorum`)

**Two ways a face gets a raw error.** A line of its own writes the error's text; or it calls a shared words home whose LAST RESORT is the error's text.

**A. Lines that write an error's text: 123** (every `String(describing:)`, `String(reflecting:)`, `\(error)` and `localizedDescription`).

| Class | Lines | What they are |
|---|---|---|
| **Reaches a face** | **86**, in 35 files | listed below |
| Kept in a model, drawn by no view today | 5 | `StarsModel` 73 · `ShelfViewModel` 370, 408, 455, 499 |
| A system's reason | 5 | `NoteExport` 91 and `DataSafetyModel` 188 (the contract promises both) · `DiffView` 192 (the same kind: a file that could not be written) · `DataSafetyModel` 373 and `ICloudDriveOffer` 178 (their one thrower, `BackupDestination.remember`, throws a sentence) |
| A log line, or an outcome only a log reads | 16 | `CommentsPanel` 852, 856 · `ScaleFixture` 147 · `BirthFurnitureSeeders` 326, 395, 512, 546 · `TutorialSeeder` 419, 436 · `JournalSegmentationClearing` 93, 115 · `OpsRefusalCopy` 470 · `ShellActions` 645, 690, 757, 776 |
| Not an error (a task key, a type's name) | 7 | `BookSettingsSheet` 793, 1320, 1324, 1325, 1326 · `PageMoveTrace` 56 · `SidebarSectionWindow` 140 |
| A comment | 4 | `CommentsPanel` 578 · `RecoveryView` 712 · `QuickEntryBar` 28, 268 |

**The 86, by the road to the face.** *Read* = nobody pressed anything, a page's own read failed. *Act* = she pressed something.

| Where it shows | Lines | Kind |
|---|---|---|
| A toast, from a book row's menu | `BookRowMenu` 494, 520, 529 | act |
| A toast, from the Bookcase | `ShelfViewModel` 712, 744, 792, 846 | act |
| A toast: New Post · Today's Entry · the seams toggle | `ShellActions` 321, 355, 943 | act |
| A toast: Export Library… · Export Block as Markdown… ("Export failed: …") | `ExportModel` 105, 126, 138 | act |
| A toast from Write · Blocks · the Canvas (Debug only) · Takes · Compare | `EditorViewModel` 580, 593, 608, 824, 867 · `BlockTOCView` 130, 187, 213, 224 · `CanvasViewModel` 172, 219, 253 · `TakesViewModel` 420, 441 · `CompareBoardView` 409, 475 | read (Canvas 253 is an act) |
| The red band over a read page | `ReadPostViewModel` 149, 169 | read |
| The line at a book page's foot | `BookStructureModel` 146 (read), 944, 1056, 1080, 1115, 1127 · `BookViewModel` 104 (read) · `BookSearchModel` 202 | act but where said |
| The line under Read's pages | `PagedReadModel` 143, 243 | read |
| The add-to-book chip's own line | `MembershipChip` 484 | act |
| The Library's message row (also Archived, the Trash and the sidebar's foot, for the last file) | `LibraryCatalogModel` 942, 1128, 1159, 1216 · `LibraryCatalogPaging` 304 · `LibrarySearchRouting` 83 · `LibraryViewModel` 77, 102 (read), 119, 144, 157, 260 | read but where said |
| A tag's folder · the Timeline | `FolderView` 53 · `TimelineView` 214 | read |
| The Pool's foot | `PoolPostsView` 81 (read), 172, 187 | act |
| Snippets, the page's line and the entry bar's | `SnippetsSurface` 301 (read), 350, 364 · `PoolSection` 74, 90 (read), 109 · `BlocksAreaView` 727 | act |
| The two tag sheets; Settings ▸ Tags | `BlockTagViews` 68 (read), 91 · `TagsViewModel` 75, 226, 311 (read) | |
| Manage Notes; the mint sheet; a book's rename | `ReadingsViewModel` 41 | read |
| The reference panel | `ReferencesViewModel` 74, 86 (read), 147, 293 | act |
| Block History, both faces; this note's tray | `CommitsFaceModel` 303 · `LineageFaceModel` 204 · `TrayPanel` 438 (read), 549, 567, 585 | act |
| A dropped file or words: the toast from the sidebar, the page's line in Snippets | `ImportModel` 120, 300 | act |
| **Settings ▸ MCP** (reserved folder) | `MCPPaneCopy` 1364 · `MCPDoor` 685 | act |

**B. Callers of a raw last resort: 128 more.**
- `OpsRefusalCopy.message(for:)`, the Mac's: 95 calls, 94 to faces and one the MCP door's. It ends in the shared table's "Refused: ‹case›", or the error's description. `ReadingsViewModel.message` and `TagsViewModel.message` end there too.
- `DeletionRefusal.words` / `.fallback` (27) and `VersionActs.words` (5): they end in "That couldn't be done — ‹case›." **Neither is in the ticket.** They serve every Put back, the Trash, Archived, Snippets' delete, Block History, the tray and the saved versions. A refusal the main table words well still comes out raw there, because these two homes never ask the main table.

**C. Operation errors with no sentence in the shared table or the Mac's: 38 of the 110 cases** (some have one on a single face, such as the comments panel or Settings ▸ MCP). Which a Mac door can meet, and what each will say: THE SENTENCES. The rest go on the pin's list, each with its proof.

**D. Text made in `Shared/` that a Mac face draws raw. Not closed by this batch** (WHAT I ASK AT LIFT, 4):
- Settings ▸ Data Safety, a failed copy: `ProtectionBackupPair` 110, 173 and `MarkdownInsurance` 163, drawn by "The copy beside your library failed: …", "Your folder: …", "Plain-text copy: …". The Mac cannot tell these from the worded reasons that arrive the same way.
- The Account sheet: `AppServices` 597 ("Owner adoption failed: …") and 651; `ErrorPresentation` 141, 184.
- The sync row's cause line (`ErrorCauseNote`), for an ordinary error. (Its hover texts are promised.)
- Open Library…'s caption (`ProtectionCopyDoors` 622, `PickedCopy` 143), under a sentence of ours.
- The library that will not open (`StoreFailureView`): the store's own reason, on the one face whose job is to carry it.
- Two more are raw in `Shared/` but closable from the Mac's side: Send Library…'s caption (`LibraryOpenDoor.swift`) and the unencrypted copy's failure (`DataSafetyPane.swift`).
- `ThemeStore` and `IdleCommitScheduler` keep raw text that no view draws.

## THE TRACES

**1. The ticket's example is not the easiest road. Five need no accident at all.** By reading:

| Road, by hand | What she reads today |
|---|---|
| **One window.** Library, a note's row ▸ Mark as Versions with… ▸ pick the note the picker itself marks "already versions" | `postsAlreadyVersionLinked(a: "‹id›", b: "‹id›")` in the Library's line. `LibraryViewModel.run` never asked the table, which has had the sentence all along |
| **One window.** Snippets ▸ open as editor ▸ note ▾ ▸ Save a Version | "That couldn't be done — wrongContainerKind(id: …, expected: …)." The menu draws note-only items for a group |
| **One window.** The same menu ▸ Seal; the word target | "Refused: wrongContainerKind(…)" |
| **One window.** Export Library… into a folder that cannot be written | "Export failed: Error Domain=NSCocoaErrorDomain Code=513 …" |
| **Two windows.** Rename Chapter… open in one, the chapter deleted in the other, then Rename | "Refused: sectionNotFound(id: …)" at the book's foot. The same shape: a lens's rename sheet, a Snippets group's rename, a note's tag sheet (its boxes are read once, at opening) |

**2. A dropped file's refusal, after batch 2.** `importFiles`' own catch (120) and `describeImportError`'s default (300) both hand raw text to the seam or to Snippets' line. The default is met inside "Skipped: a.md (…)" too, so its words must be able to sit in brackets. The reachable case is a group deleted while the drop is in the air.

**3. Quick entry with only tokens (VX-1348), at both doors.**
- *The band* (`QuickEntryModel.fileTypedText`): the capture is parsed, its tokens come out, no text is left, and the empty box's branch runs: text, name choice and picked tags cleared, no error set, nil returned. ⏎ and ⌘⏎ share that body (`submit`, `fileWithoutOpening`), so both do it. The button is grey (`canFile` asks the same question) and stays grey.
- *The pad* (`QuickNotePad.take`): the same branch, for all three of its triggers, ⏎ (with ⌘⏎ and File It), closing, and quitting. It answers "nothing to file", so nothing is said on any of them. File It is not grey there: it asks about the raw text.
- **An empty box and a box of tokens are one branch today.** That is the whole fault: only the first has nothing of hers in it.
- A box with no words and only PICKED tags is an empty box, and its ⏎ clears the picks. That is pinned (`anEmptyBoxFilesNothingAndForgetsItsPicks`) and stays.

## THE DESIGN

**1. One seam closes most of it.** `OpsRefusalCopy.message(for:)`, in the Mac's own half (`Registry/OpsRefusalCopy.swift`), ends in `macPlainWords`: the Mac's arms, the shared table, else "That couldn't be done." with the detail logged as private text. The 94 calls do not change.
- **The wire must not change with it.** `MCPDoor` hands that same function to the MCP server, which relies on the raw tail in two ways: a client reads a real reason, and the wire's own sweep finds an unworded case by its raw shape. So the raw tail gets a name of its own, `OpsRefusalCopy.wireWords(for:)`, called by the door and by its sweep. Today's answers, byte for byte.
- `ReadingsViewModel.message` and `TagsViewModel.message` end in `message(for:)`.

**2. The deletion and versions homes get a Mac half** beside it: `DeletionRefusal.macWords(_:act:)`, `.macFallback(_:)` and `VersionActs.macWords(_:)`. Each asks its own arms first, as now, then `message(for:)`. The 32 calls move to them. The shared homes keep their last resort, which `VM62MacRefusalWordsPinTests` holds.

**3. Each of the 86 lines, by kind.**
- *An act:* `OpsRefusalCopy.message(for:)`, or the face's own table where it has one (`ReadingsViewModel`, `TagsViewModel`, `TrayRefusalCopy`, `ChipRefusals`).
- *A read:* `OpsRefusalCopy.macReadWords(for:)`, the same road ending in "This couldn't be read just now." She did nothing, so "That couldn't be done." would answer a press she never made.
- *A file that could not be written:* the system's reason, as Export Note already does. A small rule decides when there is one: a Cocoa or POSIX error, or an error that carries its own sentence. Anything else says the plain words, so a Swift type's name can never arrive as "(Variorum.X error 1.)".
- *Snippets and a drop:* a group that is gone says "group", never "note".
- The five kept but undrawn lines change with the rest, so no later view can draw them raw.

**4. Quick entry.** A capture with tokens and no words is a REFUSAL, not an empty box: the text, the name choice and the picks stay, one line says why. The empty box keeps its branch. In the pad the refusal goes down the road every refusal takes, so closing and quitting are covered by the park (P-1361-B5-2). The words have one Mac home beside `CaptureLanding` (`Core/Views/`), because both doors speak them.

**5. The comments** that say otherwise are corrected in place: the heads of `OpsRefusalCopy.message(for:)`, `ReadingsViewModel.message`, `TagsViewModel.message`, `CommentsPanelRefusalCopy`, and the two capture doors' branches.

**Not touched:** `Shared/`, `Sources/`, what any act does or refuses, `DocumentImporter.swift`.

## THE SENTENCES (every one PROVISIONAL, for her; sentence case)

| The sentence | Where it shows | What it replaces |
|---|---|---|
| "Nothing was filed — that's only a tag, and a note needs some words." (also "only tags", "only a title", "only a title and tags") | under the quick-entry box on the Bookcase and the Library; in the quick note | silence, and an emptied box |
| "This couldn't be read just now." | wherever a page's own read fails (the reads above) | "Note observation failed: ‹error›" and its kin; the bare error |
| "Only a note can do that — this is a snippets group." | Save a Version, Seal, the word target, on a Snippets group opened as an editor | "Refused: wrongContainerKind(…)" |
| "That chapter isn't in this book any more — nothing changed." | a chapter's rename, delete, move; filing a note under it | "Refused: sectionNotFound(…)", "sectionNotInReading(…)" |
| "That chapter is already back." | Restore Chapter, pressed twice | "Refused: sectionNotDeleted(…)" |
| "It already has that tag — nothing changed." | the two tag sheets | "Refused: alreadyTagged(…)", "alreadyTagged(…)" |
| "It doesn't have that tag any more — nothing changed." | the same, and a pill's ✕ | "tagNotApplied(…)" |
| "That lens isn't there any more — nothing changed." | Lenses: rename, delete, choose | "Refused: lensNotFound(…)" |
| "A lens needs a name." | naming a lens | "Refused: invalidLensName(…)" |
| "That block is already archived — nothing changed." | Archive, in a note and in Snippets | "blockAlreadyArchived(…)" |
| "That block isn't archived any more — nothing changed." | Put back, in the tray and in Block History | "blockNotArchived(…)" |
| "That reference isn't there any more — nothing changed." | the reference panel | "referenceNotFound(…)" |
| "“‹file›” couldn't be added as a reference: ‹the system's reason›" | the same | "‹file›: Error Domain=…" |
| "That snippet isn't in Snippets any more — nothing was added." | a snippet dragged into a note | "Refused: blockNotInPool(…)" |
| "That group isn't there any more — nothing changed." | Snippets: rename, a new snippet, a drop of words | "containerNotFound(…)"; the table's own words would call it a note |
| "(its group isn't there any more)", "(couldn't be imported)" | inside "Skipped: a.md (…)." | "(containerNotFound(…))", "(‹error›)" |
| "This book doesn't tag its notes any more — nothing was tagged." | the offer to tag a book's members, pressed late | "Refused: readingHasNoAutoTag(…)" |
| "The gathering can't take that: ‹its reason›" | saving a filter over a gathering whose rule cannot be read | "Refused: smartFilterUnsatisfiable(…)" |

**No new words, only reached now:** "That couldn't be done." · "That note is already back." · "That note isn't in this book." · Arrivals' "… it was already judged." · Write's own sentence for a span that cannot be extracted · every sentence the table already had, on the faces that never asked it.

**Four lines lose their lead** (P-1361-B5-4): "New note failed: ", "Today's entry failed: ", "Seam toggle failed: ", "New snippet refused: ". "Export failed: " stays, with the system's reason after it.

## PROVISIONALS (each hers; built to the first form)

- **P-1361-B5-1 — quick entry holding only tokens** (her question 2, option (a)). Built: the box keeps what she typed and one line says why nothing was filed. Alternatives: (b) file an empty note wearing the tags, and the title if there is one; (c) as it is, the box empties in silence.
- **P-1361-B5-2 — the quick note, CLOSED or quit with only tokens in it.** Her question is about ⏎; closing the pad files too. Built: the same refusal, so the words are parked, the status line says "The quick note wasn't filed. Your words are kept — the next quick note opens with them.", and a quit is held back once, as for any refused capture. Alternatives: closing and quitting drop the tokens in silence, as today; or the pad parks them but never holds a quit.
- **P-1361-B5-3 — a page whose read failed** says "This couldn't be read just now." Alternatives: "That couldn't be done." everywhere; or a sentence with a road ("leave it and come back"), which is not true of the sidebar's lists.
- **P-1361-B5-4 — a failed act says the sentence alone**, without "New note failed:" before it. Alternative: keep the lead.
- **P-1361-B5-5 — the case sentences** in the table above, as a set.

## THE PINS (designed; none names a symbol the fixes add, so each compiles on the old state)

**New suite 1, the sweep — `RawErrorSweepTests`** (`DragPayloadTests`' shape). It reads every Swift file of the Mac app, comment lines blanked, and finds: an error described, reflected, interpolated or asked for its localized description; and any call of a home whose last resort is raw. Each site is on a NAMED list with its class and its reason (the log lines, the system's reasons, the seven that are no error) or it fails. A named site that is gone fails too, so the list cannot rot. **RED on old:** the 86, the five kept lines, the 32 calls and the two `message` tails. A second test proves the finder bites, on sample lines.

**New suite 2, the faces — `RefusalFaceWordsTests`.** Each drives the real model through a real refusal of the real operation and reads the line the view draws. **RED on old, each for its raw text:**

| Test | The road |
|---|---|
| `markingAPairTwiceIsSaidInWords` | the Library, the pair already linked |
| `aChapterGoneSinceTheAskIsSaidInWords` · `aChapterRestoredTwiceIsSaidInWords` | the book's own model |
| `aTagSheetReadBeforeTheChangeIsSaidInWords` (a note, a snippet; on, off) | the two sheets, the tag changed after they loaded |
| `aLensGoneSinceTheAskIsSaidInWords` | Lenses' rename |
| `aNotesActOnASnippetsGroupIsSaidInWords` (Save a Version, Seal, the target) | Write's model over a group |
| `aSnippetsGroupGoneIsCalledAGroup` (rename; words dropped; a file dropped, inside "Skipped") | the area and the import |
| `aNotePutBackTwice` · `aBlockPutBackTwice` · `aSnippetArchivedTwice` | the Trash, the tray, Snippets |
| `aReferenceRemovedTwiceIsSaidInWords` | the panel's model |
| `anExportThatCannotBeWrittenSaysTheSystemsReason` | a folder that is not there: the system's sentence, and no "Error Domain" |
| `aReadThatFailsNamesNoStatement` (the tag sheet, Write's comments) | a store with that table dropped: the old faces show SQL |

**New test 3, the whole class — `everyRefusalHasWordsOnTheMac`:** one sample of every `OperationError` (the wire's sweep holds the list) through each of the Mac's word homes: no case name, no id, no "Refused:". And the cases that fall to the plain sentence are exactly a named list, each with its proof. A new case fails here until someone looks. **RED on old.**

**VX-1348, in `CaptureMicrosyntaxDoorTests`, `QuickEntryFileWithoutOpeningTests` and `QuickNoteParkTests`:** ⏎ on a tag, on tags, on a title, on both: the box, the name choice and the picks as they were, nothing minted, the line; ⌘⏎ the same, and the status seam silent; the pad's ⏎ the same; the pad closed: parked, and the next one opens with it; words added and ⏎ again: one note, titled and tagged, the line gone. **RED on old.** Guards: an empty and a blank box still clear in silence; the button is grey for tokens alone.

**Standing pins changed on purpose, each in the fix's own commit:**
- `VM62MacRefusalWordsPinTests`: the one line that holds the Mac's `message(for:)` to "Refused: ‹case›", with its head. The shared homes' lines stay as they are.
- `aCaptureOfNothingButTokensFilesNothing`, `thePadsCaptureOfNothingButTokensFilesNothing`: they hold QUESTIONS #127(f)'s old answer.
- `MCPWireRefusalSweepTests`: its hook names the wire's own door, in the seam's commit.
- `LaneMoveFacesTests` 219 and 220 ask only that the Mac's door does not begin "Refused:", which nothing could then fail. They ask it for the words the two lines above them hold.

**The order of commits:** the seam (`wireWords`, no answer changed) · the pins · the fixes, in small pieces (the seam's tail and the case sentences; the deletion and versions homes; the faces, a folder at a time, with the files a neighbour also edits each alone) · quick entry · the copy list.

**The window, in outline** (exact when built): P0, the two new suites and the three capture suites alone · F1, with the refusal pins, the wire's sweep, `RawErrorWordsTests`, `OpsRefusalTableIntegrityTests`, `RefusalTableConvergenceTests`, `TagsRefusalWordsTests` and the seven vocabulary suites · F2, every suite that mounts a changed face · O1, P0's suites on the old state in place. No pin lands an act through something SwiftUI runs later (O-1361-5): the models are awaited.

## WHAT I ASK AT LIFT

1. **`Features/MCP/` (a stop in the traps): three single lines.** `MCPDoor` 629, the hook, to the wire's own name: **the design rests on it.** `MCPPaneCopy` 1364 and `MCPDoor` 685, two raw faces in Settings ▸ MCP; for 685 the socket's own described reason stays and anything else says the plain words. `MCPPaneCopy.swift` is also open in VX-1169. *If the first is refused:* `message(for:)` keeps its raw tail for the wire and its 94 face calls move to a new name instead, which is a far larger diff.
2. **`Features/Takes/` (a stop in the traps): six single lines.** `CompareBoardView` 409, 475, 1079 and `TakesViewModel` 420, 441, 2752. If refused, they go on the sweep's list by name with a ticket.
3. **Files VX-1397 also edits:** `EditorViewModel`, `CanvasViewModel`, `BlockTOCView`, and the two above. One line at each site, each file its own commit. Two of `EditorViewModel`'s (824, 867) stand beside its hunks, so the second merge will meet them.
4. **The faces in D.** My proposal is not to touch them: they are sync, account, backup and protection words, which this run's fence closes, and the ticket does not name them. One ticket for all of them, and the run's claim worded to match: *no raw error on a Mac face, outside sync, the account, backups and opening a library.* The two that need no `Shared/` line could come in at your word, after CastleRules is read.

## FOR THE ORCHESTRATOR (met beside the tickets; none built)

1. **The note ▾ menu draws acts a Snippets group cannot do:** Save a Version, Versions, Seal, and the bar's word target. Its other note-only items are already hidden there. This batch gives the refusal words; hiding the doors is a change of what is offered. A ticket.
2. **The Snippets entry bar drops her words on a refusal.** `BlocksAreaView.submit` empties the field before the mint, the fault the quick-entry box was cured of long ago. A ticket, and the more serious of these.
3. **An export from a Library row or a Bookcase row that fails says nothing.** `LibraryCatalogView` 1634 and 1647 and `ReadingExport` never read the exporter's error (nor its receipt). A ticket.
4. **After a tag sheet's refusal the box still shows the old state,** because the sheet reads its tags once. Words only, here.
5. **Comments in `Shared/` that will no longer be true:** `OpsRefusalTable.swift` (the plain fallback's note that the Mac's `message(for:)` keeps its shipped fallbacks), `RecoveryActs.swift` (that both platforms speak the named fallback) and `AppSession.swift` (that the park's one caller runs only after the text passed the pad's own test). Comment lines only; they need your word because the folder adds the phone's suites to the gate.
6. **Canon, for the closeout.** SurfaceContracts, The app: the status seam's paragraph (on the Mac too a refusal never shows a raw error, with the exceptions of D), Capture microsyntax (a capture of tokens alone files nothing, keeps its text and says why), The quick note (closed with only tokens, it is parked). QUESTIONS #127(f) is answered by whatever she says to question 2.

## THE COPY LIST (`notes/copy-pass/all-user-facing-strings.md`), after LIFT, its own commit

Lines to correct to the landed words, by today's numbers: 317 · 426 · 1906 · 2184 · 2228 to 2232 · 2278 · 2289 · 2318 · 2451 · 2452 · 2456 · 2467 · the sweep notes at 3930 and 3948. Stale already, their code gone: 2214 ("Comments observation failed") and 2453 ("Import failed"). 177 keeps its line, with a word that only the phone's older roads can still reach it if the Mac's calls all move. The new sentences are added under their surfaces. 1003 and the lines of D stay as they are.

## THE WALK CHECKLIST (THE LOOK's rules; the run's one Debug product; captures in the ignored `App/Variorum/DerivedData/vx1361-b5-screens/`, named for the row)

**Dressing.** Throwaway notes "B5 one", "B5 two" (marked as versions of each other), a book "B5 book" with a chapter "B5 chapter", a tag `b5tag` on neither note, a Snippets group "B5 group", a lens "B5 lens" on "B5 one". Two windows for the T rows. **The drag cases of THE LOOK do not exist here: this batch has no drag.** Rows Q1 and Q4 in both voices, the rest in the store's own.

| Row | The steps | What the captures must show |
|---|---|---|
| Q1 | The Bookcase's box: `{#b5tag}`, then ⏎ | The text still in the box, "Nothing was filed — that's only a tag, and a note needs some words." under it, File ⌘⏎ grey, no new note |
| Q2 | The same box: `{t:"B5 name"} {#b5tag}`, then ⌘⏎; then type a few words and ⏎ | First the line ("only a title and a tag"), nothing on the status line; then one note, "B5 name", tagged, the line gone |
| Q3 | The Library's box: `{#b5tag} {#b5other}`, ⏎; then clear it by hand and ⏎ | The line ("only tags"); then an empty box and no line |
| Q4 | The quick note: `{#b5tag}`, ⏎ | The pad stays, its text kept, the line in it |
| Q5 | Close that pad, then summon it again | The status line says the words are kept; the new pad opens with `{#b5tag}` |
| W1 | Library, "B5 one" ▸ Mark as Versions with… ▸ "B5 two" (marked "already versions") | "These two notes are already marked as versions of each other." and no id |
| W2 | Snippets, "B5 group" ▸ open as editor ▸ note ▾ ▸ Save a Version, then Seal | The group sentence, twice; no id |
| W3 | File ▸ Export Library… into a throwaway folder that cannot be written | "Export failed: " and the system's own sentence |
| T1 | Window 1: Rename Chapter… open. Window 2: delete that chapter. Window 1: Rename | The chapter sentence at the book's foot |
| T2 | Window 1: "B5 one" ▸ Tags… open. Window 2: add `b5tag` to it. Window 1: tick `b5tag` | The tag sentence in the sheet. Then the other way round, unticking |
| T3 | Window 1: the lens's rename sheet open. Window 2: delete the lens. Window 1: Save | The lens sentence |
| T4 | Window 1: Rename Group… open. Window 2: delete the group. Window 1: rename | "That group isn't there any more — nothing changed." |

**Reachable only by a fault, so by their pins and not by a walk:** every read that fails, New Post, Today's Entry, the seams toggle, Settings ▸ MCP's two. **By a race too quick to drive:** a second Put back, a second Archive, a snippet gone in mid-drag. Put back: the notes, the book, the tag, the group and the folder's permissions, through the app's own doors where it has one. Order of worth: Q1, Q4, W1, W2, T1, Q2, Q5, W3, T2, T4, T3, Q3. About 25 minutes.

---

# THE NARROWED BUILD (a second session; O-1361-8 narrows everything above)

**Not done (said first):** nothing is built. No line under `App/` is written, product or test, and nothing was compiled or run: LIFT is not given and builds are paused. Every reading below is by the code of tip `d4ee1667d`, and by one script that only reads (kept out of the repo). Every RED is a prediction.

## LIVE STATUS — THE NARROWED BUILD

| # | Piece | State |
|---|---|---|
| N0 | The reading, the sites found, the design in words, the list generated and checked against the tree | DONE 2026-12-24 (this commit) |
| N1 | The pins, red before the fix: `RawErrorSweepTests`, `RefusalFaceWordsTests`, the six for VX-1348 | NOT STARTED: waits for LIFT |
| N2 | The words: `Registry/OpsRefusalCopy.swift` (the read variant, the three chapter sentences), `ReadingsViewModel.plainWords` | NOT STARTED: waits for LIFT |
| N3 | The seventeen lines, a file at a time | NOT STARTED: waits for LIFT |
| N4 | VX-1348 at both capture doors | NOT STARTED: waits for LIFT |
| N5 | The copy list, its own commit | NOT STARTED: waits for LIFT |
| N6 | The fixed state built; the DEBUG-only text sweep; the exact WINDOW PLAN | NOT STARTED: waits for LIFT and builds free |
| N7 | The window, the old state in place, O1, the way back; the walk | PENDING the orchestrator |

**What a fresh session does next:** nothing under `App/` before LIFT; then N1, from the sections below.

## (a) THE NAMED SITES: 17 lines in 7 files

*Act* = she pressed something. *Read* = a page's own read. **"Fault"** = only a failure of the store itself reaches the line: no refusal of an operation does, because a typed `catch` stands above it.

| # | File and line | What it does | Where it shows | What can reach the line |
|---|---|---|---|---|
| 1 | `ShelfViewModel` 712 | Bind into a Book | a toast | fault |
| 2 | 744 | Make a Book from this Gathering | a toast | fault |
| 3 | 792 | a note dropped on a book's row | a toast | fault |
| 4 | 846 (`run`) | a shelf's name, mark and place; a book's place, word target, note cap | a toast | fault |
| 5 | `BookStructureModel` 146 | the book page's own read | the page's foot | fault (read) |
| 6 | 944 | Bind, from the book page | the page's foot | fault |
| 7 | 1056 | New Entry | the page's foot | fault |
| 8 | 1080 | New Note | the page's foot | fault |
| 9 | 1115 | a new note in a gathering or a lane | the page's foot | fault |
| 10 | 1127 (`run`) | a chapter made, renamed, deleted, restored, moved; a note filed under one; the book's name, target, cap, order | the page's foot | fault |
| 11 | `BookViewModel` 104 | the book's list of notes, read | the page's foot | fault (read) |
| 12 | `BookSearchModel` 202 | the search inside a book | the page's foot | fault (read) |
| 13 | `PagedReadModel` 143 | Read ▸ Pages, the book's extents | the line under the pages | fault (read) |
| 14 | 243 | Read ▸ Pages, one note's text | the same | fault (read) |
| 15 | `MembershipChip` 484 | a note added to a gathering, by tagging | the chip's own line | fault |
| 16 | `ImportModel` 120 | the whole drop's own `catch` | the toast, or Snippets' line | **nothing today**: every file's error is caught inside the drop, and neither the compound nor the runner throws one of its own |
| 17 | 300 | one file, or dropped words | inside "Skipped: a.md (…)", or the line itself | a group deleted while the drop is in the air (`containerNotFound`); a fault |

**A correction the first session's table hides: what her hand can meet does not reach these lines.** The two-window chapter rename is raw through the typed `catch` one line ABOVE number 10, which hands `ReadingsViewModel.message`, whose own tail ends in "Refused: ‹case›". The same tail stands above numbers 1 to 10 (never 5). So closing the seventeen lines alone would leave the walk's row raw. At those doors both arms are closed: the pair of `catch`es becomes one, through one function (next section).

**The unworded operation errors these doors can throw,** by a script over the core's own functions and then by hand: `sectionNotFound`, `sectionNotInReading`, `sectionNotDeleted` (the chapter doors; New Note and New Entry under a chapter that has gone). `postNotInReading` has its sentence already in `ReadingsViewModel`. `smartFilterUnsatisfiable` is worded at each of the three doors that can meet it. `invalidEntryDate`, `wrongContainerKind`, `versionLinkExists` and `cannotVersionLinkBlockToItself` are thrown only on input none of these doors can send.

## (b) HOW A CALLER LEARNS THE TABLE HAS NO SENTENCE, AND THE ONE FUNCTION

**The table says so itself:** `OpsRefusalCopy.words(for:roads:)` answers nil where it has none (`Shared/OpsRefusalTable.swift`, its head states it). Nothing reads the last resort's text back.

**`OpsRefusalCopy.macPlainWords(for:)` already is the function piece 1 asks for** (P-1232-B5-4): the Mac's arms, else the table's sentence, else "That couldn't be done.", the detail logged as private text. It is USED, not written again. What is added to it:
1. The plain words become a parameter with today's as its default, so its two callers do not change.
2. `macReadWords(for:)`: the same function with "This couldn't be read just now." (P-1361-B5-3).
3. The three chapter sentences, looked up by this function alone, after the table and before the plain words. **Not in `macWords`:** `message(for:)` reads that, so the Book Panel, its other faces and the door's hook would move. (The wire would in fact answer the same: it words all three itself first. The Book Panel's chapter acts would turn from raw to words.) Folding them in is VX-1434's.

**One edit in a file that is not a named site: `ReadingsViewModel.swift`.** Its book sentences (a finished book, a full one, a note not in the book, "Only hand-shaped (curated) books …") must keep speaking at the named doors, and only then may the plain road follow. So its arms are lifted into one lookup that answers nil, `message(_:)` keeps its tail and its answers byte for byte, and `plainWords(_:)` beside it ends in `macPlainWords`. Doors 1 to 4 and 6 to 10 call that. *The other way,* one line in `message`'s own tail, also moves the book rows' menu, the state doors and the Pool, which O-1361-8 does not allow. If the orchestrator prefers it, it is the smaller diff.

## (c) THE SENTENCES THESE SITES CAN SHOW (each PROVISIONAL, for her)

| The sentence | Where | What it replaces |
|---|---|---|
| "That chapter isn't in this book any more — nothing changed." | the book page's foot: a chapter's rename, delete or move, a note filed under it, a new note or entry in it | "Refused: sectionNotFound(id: …)", "Refused: sectionNotInReading(…)" |
| "That chapter is already back." | the same: Restore Last Deleted Chapter, pressed twice | "Refused: sectionNotDeleted(id: …)" |
| "This couldn't be read just now." | numbers 5 and 11 to 14 | the store's own error, its SQL included |
| "That group isn't there any more — nothing changed." | words dropped on a Snippets group that has gone | "containerNotFound(id: …)" |
| "(its group isn't there any more)" | inside "Skipped: a.md (…)." | "(containerNotFound(id: …))" |
| "(couldn't be imported)" | inside "Skipped: a.md (…)." | "(‹the store's error›)" |
| "Nothing was filed — that's only a tag, and a note needs some words." · "… only tags …" · "… only a title …" · "… only a title and a tag …" · "… only a title and tags …" | under the quick-entry box on the Bookcase and the Library; in the quick note | silence, and an emptied box |

**No new words, only reached now:** "That couldn't be done." (numbers 1 to 4, 6 to 10, 15, 16). A sentence the table already has, inside the brackets of "Skipped", drops its closing full stop. "nothing to import" and "the destination is sealed — unseal it first" stay as they are.

## (d) THE PINS, AND WHAT EACH READS ON THE OLD STATE (none names a symbol the fix adds)

**`RawErrorSweepTests`** (new; `DragPayloadTests`' shape)

| Test | On the old state |
|---|---|
| `everyRawErrorSiteIsNamed` | **RED**: 26 sites no entry allows: the 17 lines, the 8 calls of `ReadingsViewModel.message` at doors 1 to 4 and 6 to 10, and one table call in `ShelfViewModel.run` over its named count |
| `theFinderBites` (sample lines of each spelling, a comment, a log) | green, a guard |

**`RefusalFaceWordsTests`** (new). Each drives the real model through a real refusal, or a store with one table taken away, and reads the line the view draws.

| Test | On the old state |
|---|---|
| `aChapterGoneSinceTheAskIsSaidInWords` (rename, delete, move, file a note, new note, new entry) | **RED**: "Refused: sectionNotFound(id: …)" |
| `aChapterRestoredTwiceIsSaidInWords` | **RED**: "Refused: sectionNotDeleted(id: …)" |
| `wordsDroppedOnAGroupThatIsGoneCallItAGroup` | **RED**: "containerNotFound(id: …)" |
| `aFileDroppedOnAGroupThatIsGoneIsSkippedInWords` | **RED**: "Skipped: a.md (containerNotFound(id: …))." |
| `aFileTheStoreCannotTakeIsSkippedInWords` | **RED**: "Skipped: a.md (SQLite error 1: no such table …)." |
| `aBookcaseActTheStoreCannotDoSaysThePlainSentence` (bind, make a book, a dropped note, a shelf's name) | **RED**: SQLite's text in the toast |
| `aBookPagesActTheStoreCannotDoSaysThePlainSentence` (bind, new note, new entry, new in a gathering, a chapter act) | **RED**: the same, at the foot |
| `aBookPageThatCannotBeReadSaysSo` (numbers 5, 11, 12, 13, 14) | **RED**: the same, with its SQL |
| `theCasesWithNoSentenceAreNamed`: every operation error through `macPlainWords`; those that end in the plain sentence are exactly a list of 35 | **RED**: 38, the three chapter cases too |
| `aRefusalThatHadWordsKeepsThem` (a finished book, a full one, a note not in it, a gathering asked for a hand order, at the named doors) | green, a guard |
| `theSharedRoadsAnswerAsTheyDid`: `message(for:)` still ends raw for exactly the 38, so no other face and no wire answer moved | green, a guard |

**VX-1348**

| Test | On the old state |
|---|---|
| `CaptureMicrosyntaxDoorTests.aCaptureOfNothingButTokensKeepsTheBoxAndSaysWhy` (a tag, tags, a title, a title and a tag, a title and tags; the name choice and the picks kept; nothing minted). Takes the place of `aCaptureOfNothingButTokensFilesNothing` | **RED**: the box is empty and no line is set |
| `…wordsAddedToABoxOfTokensFileOneNote` (one note, titled and tagged, the line gone) | **RED**: the note has no title and no tag |
| `…thePadsCaptureOfNothingButTokensIsKeptAndSaysWhy`. Takes the place of `thePadsCaptureOfNothingButTokensFilesNothing` | **RED**: "nothing to file", an empty pad |
| `QuickEntryFileWithoutOpeningModelTests.tokensAloneKeepTheBoxAndTheStatusLineStaysQuiet` (⌘⏎; the button grey) | **RED**: the box is empty |
| `QuickNoteParkTests.aPadClosedWithOnlyTokensIsParkedAndComesBack` | **RED**: nothing is parked |
| `QuickNoteParkTests.aQuitWithOnlyTokensInThePadIsHeldOnce` | **RED**: the first quit is not held |

**Nineteen tests: 16 predicted red, 3 guards.** Standing pin changed on purpose: `anEmptyBoxFilesNothingAndSaysNothing` gives up its "{#draft}" line and the words "or nothing but tokens" (the first session missed it; it would stay green and say something false). `VM62MacRefusalWordsPinTests`, `MCPWireRefusalSweepTests` and `LaneMoveFacesTests` do NOT change: the narrowing keeps what they hold.

**The chip (15) and the drop's own `catch` (16) have the sweep as their only pin:** the first is a view's private act with no seam, the second cannot run today. No DEBUG seam is added for either.

**The window, in outline:** P0, `RawErrorSweepTests`, `RefusalFaceWordsTests`, `CaptureMicrosyntaxDoorTests`, `QuickEntryFileWithoutOpeningModelTests`, `QuickNoteParkTests`, alone · F1, `RawErrorWordsTests`, `VM62MacRefusalWordsPinTests`, `MCPWireRefusalSweepTests`, `OpsRefusalTableIntegrityTests`, `RefusalTableConvergenceTests`, `TagsRefusalWordsTests`, the import and capture suites, the seven vocabulary suites · F2, every suite that mounts a changed face · O1, P0's five on the old state.

## (e) THE SWEEP'S LIST: 257 sites, in 113 pairs of file and spelling

**Corrected by the ladder, round 1** (`ladder-round-1.md`, finding 3): 256 sites in 112 pairs, 218 of them VX-1434's. `ShelfViewModel`'s one call of the table, behind five of the Bookcase's toasts, is closed.

**What it looks for,** in every Swift file of `App/Variorum/Variorum`, comment lines blanked: `String(describing:`, `String(reflecting:`, `.localizedDescription`, an interpolated `error` or `failure`; and a call of a home whose last resort is the error's own text: `OpsRefusalCopy.message`, `DeletionRefusal.words` and `.fallback`, `VersionActs.words`, `ReadingsViewModel.message`, `TagsViewModel.message`.

**How a closed line is told from a listed one:** a closed line no longer has any of those spellings, so it is not found. A listed one is found, and one entry must allow it: the file, the spelling, a phrase of the line where one file holds two kinds, HOW MANY, what it is, and `VX-1434` where that ticket will close it. A site no entry allows fails. A count that is off fails either way, so a new line beside a listed one fails, and so does an entry whose line has been closed.

| What it is | Sites | On the list as |
|---|---|---|
| Shows on a face | 69 | VX-1434 |
| Kept in a model, drawn by no view | 5 (`ShelfViewModel` 370, 408, 455, 499 · `StarsModel` 73) | VX-1434 |
| Passes an export's own line on | 2 (`ShellActions` 459, 537) | VX-1434 |
| Calls a home that can end raw | 143, the wire's hook among them | VX-1434 |
| Calls such a home with a fixed case that has its sentence | 10 | allowed for good |
| A system's reason | 5 | allowed for good |
| A log line, or an outcome only a log reads | 16 | allowed for good |
| Not an error (a task key, a type's name) | 7 | allowed for good |

**The list, by spelling and file** (`×n` where more than one; today's lines are in the inventory above or found by the spelling):

- **`String(describing:`** (80). *Faces:* `BookRowMenu` ×3 · `CanvasViewModel` ×3 · `ExportModel` ×3 · `FolderView` · `CommitsFaceModel` · `LineageFaceModel` · `LibraryCatalogModel` ×4 · `LibraryCatalogPaging` · `LibrarySearchRouting` · `LibraryViewModel` ×6 · `MCPDoor` · `BlockTagViews` ×2 · `PoolPostsView` ×3 · `PoolSection` ×3 · `SnippetsSurface` ×3 · `ReadingsViewModel` · `ReferencesViewModel` ×4 · `BlockTOCView` ×4 · `TagsViewModel` ×3 · `TimelineView` · `TrayPanel` ×4. *Undrawn:* `ShelfViewModel` ×4 · `StarsModel`. *Logs:* `CommentsPanel` ×2 · `ScaleFixture` · `BirthFurnitureSeeders` ×4 · `TutorialSeeder` ×2 · `JournalSegmentationClearing` ×2 · `ShellActions` ×4. *No error:* `BookSettingsSheet` ×5 · `PageMoveTrace` · `SidebarSectionWindow`.
- **`String(reflecting:`** (1, a log): `OpsRefusalCopy`.
- **`.localizedDescription`** (5, system reasons): `NoteExport` · `DataSafetyModel` ×2 · `ICloudDriveOffer` · `DiffView`.
- **An interpolated error** (18). *Faces:* `EditorViewModel` ×5 · `MCPPaneCopy` · `BlocksAreaView` · `ReadPostViewModel` ×2 · `CompareBoardView` ×2 · `TakesViewModel` ×2 · `ShellActions` ×3. *Passing on:* `ShellActions` ×2.
- **`OpsRefusalCopy.message`** (96): `BookRowMenu` · `CommentsPanel` · `CopyForAI` · `EntryDateShift` · `MembershipChoice` ×3 · `NoteDuplicate` · `NoteExport` · `PrivateMark` · `PrivateMarkView` ×2 · `WingDestinationSheet` · `WingsModel+Mac` · `BookArchived` ×2 · `BookArrivals` ×4 · `BookFilterBar` ×2 · `BookIndexEditModel` · `BookIndexView` · `BookLanes` ×2 · `BookNoteTitleMenu` ×2 · `BookSettingsSheet` ×2 · `MembershipChip` ×2 · `CanvasViewModel` ×10 · `EditorViewModel` ×2 · `DocumentImportCopy` · `MCPDoor` · `QuickNoteView` · `BookStateDoors` · `DuplicateBook` · `ReadingsViewModel` ×2 · `RuleEditor` ×5 · `AppSettingsView` ×4 · `PaletteSettingsRow` · `QuickEntryBar` · `ShelfViewModel` · `StarsModel` ×2 · `BlockTOCView` ×11 · `TagsViewModel` · `CompareBoardView` ×9 · `TakeClipboard` · `TakesViewModel` ×2 · `TrayPanel` · `ShellActions` ×6. *With a fixed case:* one each in `BookRowMenu`, `MembershipChoice`, `WingDestinationSheet`, `CompareBoardView`, `CanvasViewModel`, `TakesViewModel`, `EditorViewModel`, `ReadingsViewModel`.
- **`DeletionRefusal`** (27): `CommitsFaceModel` ×6 · `LineageFaceModel` ×2 · `ArchivedView` · `LibraryViewModel` · `NoteDeletion` ×2 · `RecoveryView` ×6 · `PoolSection` ×2 · `SnippetsSurface` ×4 · `TrayPanel` ×2 · `NoteVersionsPane`.
- **`VersionActs.words`** (5): `EditorViewModel` · `CompareBoardView` · `TakesViewModel` · `NoteVersionPage` · `NoteVersionsPane`.
- **`ReadingsViewModel.message`** (8): `BookRowMenu` ×3 · `PoolPostsView` ×2 · `BookStateDoors` ×2 (one a fixed case) · `BookStructureModel` (a fixed case).
- **`TagsViewModel.message`** (17): `RemoveFromBook` · `BookCardTags` ×2 · `LibraryCatalogTagActs` ×6 · `PoolPostsView` ×2 · `SnippetsSurface` · `QuickNoteView` · `QuickEntryBar` · `MastheadTagCluster` · `TagsViewModel` ×2.

**Checked against the tree at `d4ee1667d`:** 283 sites found, 26 of them the narrowed build's, 257 left. The first session's 123 lines are all there (119, and the four comment lines the script skips); its count of calls differs only by what is counted (this one adds the two tables' own last arms, every call of the two tables, and the two lines that pass an export's line on). A pair that holds two kinds becomes two entries. None of the five wave branches pushed to origin (VX-1169, VX-1334, VX-1397, VX-1407, VX-24) adds or removes one today.

## (f) VX-1348, THE FIRST SESSION'S DESIGN AGAINST THE CODE: CONFIRMED, WITH FOUR DETAILS

- **The question is already in the capture:** `Capture.carriesTokens`. No line in `Shared/` is needed.
- **The band** (`QuickEntryModel.fileTypedText`, ⏎ and ⌘⏎ both): inside the "no text left" branch, a capture that carries tokens sets the line and returns nil, and touches nothing else. ⌘⏎ then says nothing on the status line, because a nil filing never reaches the receipt. `canFile` is not changed: the button stays grey.
- **The pad** (`QuickNotePad.take`, all three triggers): the same capture becomes a refusal carrying the same sentence and goes down the standing `.refused` arm, which already shows the line, keeps the text and parks it. The window stays open on ⏎, because only a filing dismisses it.
- **Close and quit** follow with no line of their own: the close speaks "The quick note wasn't filed. Your words are kept — the next quick note opens with them.", and a quit is held once. **What it costs, for her eye (P-1361-B5-2):** a pad holding only a tag comes back at every summon until she adds words or clears it, and the parked words live in memory, so a second quit loses them, as for any refused capture.
- **The sentence has one Mac home** beside `CaptureLanding` in `Core/Views/`, a pure function of the capture, so each of its five forms is pinned.
- **Two comments near it are corrected with it:** the pad's and the band's "takes its standing empty branch", and the head of `QuickEntryModel`, whose aside about the pad ("clears before filing too … mints as you type") has not been true for some time.

## PROVISIONALS OF THE NARROWED BUILD (each hers, built to the first form; the alternatives are in PROVISIONALS above)

P-1361-B5-1 (the box keeps the tokens and says why) · P-1361-B5-2 (the pad closed or quit with only tokens) · P-1361-B5-3 ("This couldn't be read just now.", now at five lines) · P-1361-B5-5 (the case sentences, now those in (c)). **P-1361-B5-4 does not arise here:** the lines that lose their lead are VX-1434's.

## (g) THE WALK CHECKLIST, NARROWED (THE LOOK's rules; captures in the ignored `App/Variorum/DerivedData/vx1361-b5-screens/`)

**No drag case exists: this batch has no drag.** Dressing: a book "B5 book" with a chapter "B5 chapter", nothing else; the tags come from the rows. Rows Q1 and Q4 in both voices, the rest in the store's own.

| Row | The steps | What the captures must show |
|---|---|---|
| Q1 | The Bookcase's box: `{#b5tag}`, ⏎ | The text still in the box, "Nothing was filed — that's only a tag, and a note needs some words." under it, the File button grey, no new note |
| Q2 | The same box: `{t:"B5 name"} {#b5tag}`, ⌘⏎; then add a few words and ⏎ | First the line ("only a title and a tag") and nothing on the status line; then one note, "B5 name", wearing the tag, the line gone |
| Q3 | The Library's box: `{#b5tag} {#b5other}`, ⏎, then ⌘⏎; then clear it by hand and ⏎ | The line ("only tags"), twice; then an empty box and no line |
| Q4 | The quick note: `{#b5tag}`, ⏎; then ⌘⏎ | The pad stays, its text kept, the line in it, both times |
| Q5 | Close that pad; summon it again | The status line says the words are kept; the new pad opens holding `{#b5tag}` |
| T1 | Two windows on "B5 book". Window 1: the chapter's menu ▸ Rename…, left open. Window 2: Delete Chapter. Window 1: type a name, Rename | "That chapter isn't in this book any more — nothing changed." at the book's foot, and no id |
| T2 | One window: "restore deleted chapter" at the book's foot; then the chapter's Rename… to spaces only | The chapter back; then "A chapter needs a name.", as before the change |
| Q6 | LAST. The pad open holding only `{#b5tag}`: quit; then quit again | The first quit is held and the pad says the line; the second quits |

**Reachable only by a fault or by a race too quick to drive, so by their pins:** the seventeen lines themselves, a chapter restored twice, words or a file dropped on a group that has just gone. Order of worth: Q1, Q4, T1, Q5, Q2, Q6, Q3, T2. Put back: "B5 book", the note and the two tags, through the app's own doors. The library is the dev store's; no drag, no import, no clipboard.

## FOR THE ORCHESTRATOR, FROM THE SECOND SESSION (none built)

1. **Your word on one edit:** `ReadingsViewModel.swift`, as (b) says. Without it the seventeen lines close and row T1 stays raw.
2. **`ShelfViewModel` 807 stays listed.** It is the same Bookcase toast behind New Shelf, Delete Shelf, and a book put on a shelf or starred, one line from the four named ones, and O-1361-8 does not name it.
3. **The Book Panel says the three chapter cases raw** (its own road, `BookStateCopy.refusal`). Same words, another face: VX-1434.
4. **After every merge of main the sweep runs first.** An effort that adds a raw line will fail it by file and count. That is its job, and the merging session should expect it. VX-1434 takes its entries off as it closes them.
5. **The three faults of the first session are still only listed:** the Snippets entry bar empties before the snippet is made; a row's export fails in silence; the note menu's acts on a Snippets group.
6. **A comment in `Shared/AppSession.swift`** (the park's `park(…)`) gives as its reason that the arm runs only after the pad's own test passed. After VX-1348 that is not the reason; its conclusion, that a blank capture never arrives, still holds. A comment line only; the folder needs your word.
7. **The copy list (N5), narrowed:** the new sentences under their surfaces; 1906 gains the second reader; the two sweep notes (3930, 3948) say which roads remain. The other lines the first session named belong to VX-1434 and stay, but for 2214 and 2453, whose code is long gone.

---

# THE BUILD (a third session, from THE NARROWED BUILD; 2026-12-24)

**Not done (said first):** nothing is compiled and nothing has run. Everything below is written by reading; every RED and GREEN is still a prediction.

## LIVE STATUS — THE BUILD

| # | Piece | State |
|---|---|---|
| B1 | The pins, before the fix: `RawErrorSweepTests` (2), `RefusalFaceWordsTests` (11), the six for VX-1348 | WRITTEN (`d715f5aeb`; three comments `22f296d1f`). Not compiled. PENDING red on old |
| B2 | The words: `Registry/OpsRefusalCopy.swift`, `ReadingsViewModel.plainWords` | WRITTEN (`47c1f958d`). Not compiled |
| B3 | The seventeen lines | WRITTEN (the Bookcase `8b69204ad`, the book page `e6f07106d`, one comment `972f7f051`, the import `f393137ce`). Not compiled |
| B4 | VX-1348 at both capture doors | WRITTEN (`29c2367fe`). Not compiled |
| B5 | The copy list | WRITTEN: seven bullets added, the import's lines and the books' refusal lines at their places today (the other changed files' bullets keep the places they had before this batch), three bullets whose code is gone taken out |
| B6 | The left-windows scan, the other source pins read against the diff, the fixed state built, the DEBUG-only sweep, the exact WINDOW PLAN | WAITS for the orchestrator's BUILD FREE |
| B7 | The window, the old state in place, O1, the way back; the walk | PENDING the orchestrator |

**What a fresh session does next:** nothing is compiled before BUILD FREE. Then, in this order: the left-windows scan's own code in a print-only program over the tree (the way of `batch-4-grips.md`, THE FIX SESSION); one incremental build into `App/Variorum/DerivedData/vx1361-b3`; the DEBUG-only text sweep; the WINDOW PLAN made exact from the outline below.

## THE DESIGN AGAINST THE CODE, READ AGAIN

- **The seventeen lines and the eight calls stand where (a) puts them,** to the line. The list, generated once more over the Mac app's folder by the same spellings: 283 sites, 26 of them this build's, 257 left, file by file as (e) has it.
- **The unworded cases, read off the three source files:** 38 of 110, and 35 once the three chapter cases have their sentence, the same names.
- **The Bookcase's face is the toast, and the pin must read the toast.** After a bind, a new book and a dropped note the board reads its totals again (`refreshAggregates`), and on a store that cannot be read that writes the raw error into the model's own `lastError`, one of the four undrawn lines on VX-1434's list. The status seam holds the toast.

## WHAT WAS WRITTEN (one pointer per piece)

- **The words** — `Registry/OpsRefusalCopy.swift`: `macPlainWords(for:plain:)`, `macReadWords(for:)`, and the three chapter sentences, private to them. `message(for:)` is untouched.
- **The books' second reader** — `ReadingsViewModel.plainWords`, beside `message`, both over one lookup of the books' own sentences that answers nil. `message` keeps its tail.
- **The Bookcase's four, the book page's six, the four other reads and the chip** — each ends in one of those three. Where both `catch`es would say the same they are one.
- **The import** — its reasons moved to one home, `PlainImportCopy`, in `ImportModel.swift`: the line for dropped words, and the reason inside the brackets of "Skipped".
- **Quick entry** — the band's empty branch and the quick note's `take` ask `Capture.carriesTokens`; the sentence is `CaptureWithoutWordsCopy`, beside `CaptureLanding`.
- **The sentences are those of (c), word for word**, each hers: P-1361-B5-1 and -2 (a capture of tokens alone), -3 (a read), -5 (the chapter, the group, the brackets).
- **No DEBUG symbol was added or used.** Nothing under `Features/MCP/`, `Features/Takes/`, `App/Variorum/Shared/` or `Sources/`, and none of the closed models.

## WHAT THE CODE CHANGED IN THE DESIGN

1. **Two of the Bookcase's doors keep two `catch`es** (Bind, a dropped note). Their typed one asks `bookRefusal`, which takes an operations refusal by type, and a standing pin (`VocabularySweepTests`) calls it with a bare case. Its last line now ends in `plainWords`; the second `catch` ends in `macPlainWords`. The words are the same either way.
2. **A thirteenth product file, one comment line:** `BookView.swift` said the chapter door's refusal is `ReadingsViewModel.message`'s. No open wave branch on origin touches it, or any other file here (checked 2026-12-24, after a fetch).
3. **The copy list had two more stale lines than the design named:** "Import finished." (its code is gone) and "Added to the pool." (batch 3 replaced it with "Added to ‹group›."). Both are corrected. The list still lacks the other new words of batches 2 and 3, "There is no group to add it to yet" among them: the orchestrator's, at the closeout.

## THE STANDING SOURCE PINS AGAINST THE DIFF, BY READING

| Pin | Why it cannot trip |
|---|---|
| `DeadVocabularyTests`, `CommitVocabularyTests`, `Phase13pCopySweepTests`, `SnippetsVocabularyTests` | No banned word or phrase in a new code line; the constants they read are unchanged; the group's sentence says "group" and stands outside `SnippetsCopy` |
| `VocabularySweepTests` | It calls `bookRefusal(.lockedReading(…))`, whose signature and sealed or finished words are unchanged |
| `StatusSeamVocabularyTests`, `VM61MacStatusSeamPinTests` | No door renamed or added; the words go through `refuse(_:)` as before |
| `CopyRegisterPinTests` | None of its files is touched. The new sentences say neither "token" nor "box" |
| `NoLiteralColourTests`, `ChromeLineLimitTests` | No colour and no `Text` is added |
| `VM62MacRefusalWordsPinTests`, `VM63MacWingBrainsHoistPinTests`, `MCPWireRefusalSweepTests`, `RefusalTableConvergenceTests` | `message(for:)`, the shared table and the door's hook are unchanged; no phone road is named |
| `OpsRefusalTableIntegrityTests` | It walks the shared file, untouched, and asks the Mac's file only that it still names a chord |
| `RawErrorWordsTests` | `message` still says the table's words for a refusal and the plain sentence for any other failure |
| `QuickEntryWingLabelTests`, `QuickNoteWingLandingTests`, `WingChordsAndLabelDoorTests`, `QuickEntryFileWithoutOpeningDeclarationTests` | They read phrases of the two capture files' faces; no face changed |
| `AddToBookMintTests`, `BookRenameRepaintTests` | They read the chip's picker and the book's name; neither changed |
| `LeftWindowsCoverageTests` | **PENDING its own scan, after BUILD FREE.** By reading: the two new files make no window and use no other file's rig, and the three changed suites gained tests that make none |

## THE OLD STATE, FOR THE PUT-BACK (O-1361-10), AND O1

**The state to go back to is `22f296d1f`** (the pins, before any product line). Twelve files, all under `App/Variorum/Variorum/`: `Registry/OpsRefusalCopy.swift` · `Core/Views/CaptureLanding.swift` · `Features/Readings/ReadingsViewModel.swift` · `Features/Shelf/ShelfViewModel.swift` · `Features/Shelf/QuickEntryBar.swift` · `Features/QuickNote/QuickNoteView.swift` · `Features/Import/ImportModel.swift` · `Features/BookView/BookStructureModel.swift` · `Features/BookView/BookViewModel.swift` · `Features/BookView/BookSearchModel.swift` · `Features/BookView/PagedReadModel.swift` · `Features/BookView/MembershipChip.swift`. (`Features/BookView/BookView.swift` changed by one comment and stays.) No pin names a symbol the fix adds, so the old state needs no declaration of its own.

**Nothing shared with batch 4:** `git diff --stat 22f296d1f HEAD -- App Sources Package.swift` names these thirteen and the test file of the sweep, and none of `Features/Editor/BlockDecor.swift`, `Features/Canvas/CanvasView.swift`, `Features/Canvas/CanvasViewModel.swift`. Batch 4's own diff adds or removes no line the sweep looks for, so the sweep reads the same with its three files back.

**O1: exactly these sixteen red, of the 42 in the five suites.** Each issue names a book, a tag, a file or a capture; none speaks of a card, a bar or a bank.

| Test | What its issue prints on the old state |
|---|---|
| `RawErrorSweepTests.everyRawErrorSiteIsNamed` | 26 issues: 25 of "‹file›:‹line› can show an error's own text" (`ShelfViewModel` 7, `BookStructureModel` 11, `BookViewModel` 1, `BookSearchModel` 1, `PagedReadModel` 2, `MembershipChip` 1, `ImportModel` 2), and "ShelfViewModel.swift has 2 of OpsRefusalCopy.message, 1 named" |
| `RefusalFaceWordsTests.aChapterGoneSinceTheAskIsSaidInWords` (6 cases) | "Refused: sectionNotFound(id: …)" |
| `…aChapterRestoredTwiceIsSaidInWords` | "Refused: sectionNotDeleted(id: …)" |
| `…wordsDroppedOnAGroupThatIsGoneCallItAGroup` | "containerNotFound(id: …)" |
| `…aFileDroppedOnAGroupThatIsGoneIsSkippedInWords` | "Skipped: a.md (containerNotFound(id: …))." |
| `…aFileTheStoreCannotTakeIsSkippedInWords` | "Skipped: a.md (SQLite error 1: no such table: container_block …)." |
| `…aBookcaseActTheStoreCannotDoSaysThePlainSentence` (4 cases) | "SQLite error 1: no such table: reading …" (`shelf` for the shelf's name) |
| `…aBookPagesActTheStoreCannotDoSaysThePlainSentence` (5 cases) | the same (`reading_section` for the chapter) |
| `…aBookPageThatCannotBeReadSaysSo` (5 cases) | the same, for `reading_section`, `reading_post`, `search_doc`, `container_block`, `block_comment` |
| `…theCasesWithNoSentenceAreNamed` | "a case with no sentence that nobody has looked at": the three chapter cases |
| `CaptureMicrosyntaxDoorTests.aCaptureOfNothingButTokensKeepsTheBoxAndSaysWhy` (5 cases) | an empty box, the name choice and the picks gone, "nothing was said" |
| `…wordsAddedToABoxOfTokensFileOneNote` | the title is nil and the tags are empty |
| `…thePadsCaptureOfNothingButTokensIsKeptAndSaysWhy` (5 cases) | `.nothingToFile`, an empty pad, "nothing was said" |
| `QuickEntryFileWithoutOpeningModelTests.tokensAloneKeepTheBoxAndTheStatusLineStaysQuiet` | an empty box, "nothing was said" |
| `QuickNoteParkTests.aPadClosedWithOnlyTokensIsParkedAndComesBack` | "closing a pad of tokens alone is refused, not dropped" |
| `QuickNoteParkTests.aQuitWithOnlyTokensInThePadIsHeldOnce` | "the first quit is held", an empty pad |

**Green on both sides, three guards:** `RawErrorSweepTests.theFinderBites` · `RefusalFaceWordsTests.aRefusalThatHadWordsKeepsThem` · `RefusalFaceWordsTests.theSharedRoadsAnswerAsTheyDid`.

## THE WINDOW, IN OUTLINE (replaced by THE WINDOW PLAN, at the end of this record)

- **P0**, the five suites alone, 42 tests by reading: `RawErrorSweepTests` (2) · `RefusalFaceWordsTests` (11) · `CaptureMicrosyntaxDoorTests` (14) · `QuickEntryFileWithoutOpeningModelTests` (7) · `QuickNoteParkTests` (8).
- **F1**, the pins of the table above, the seven wording suites among them, with `TagsRefusalWordsTests`, `ImportFacesTests`, `CRLFImportDoorTests`, `SidebarImportDropTests`, `SnippetsDropTests`, `CaptureTagDoorsTests`, `CaptureMicrosyntaxTests`, `LaneMoveFacesTests`, `NewNoteInBookTests`, `QuickNoteTests`.
- **F2**, every suite that mounts a changed face. **O1**, P0's five on the old state, with batch 4's.
- **The walk:** (g) above stands as written.

---

# THE BUILD SESSION (a fourth session, 2026-12-24)

**Not done (said first):** no hosted run, and nothing is walked. The fixed state is BUILT; the old state is not. Every RED and GREEN of the hosted legs is still a prediction.

## LIVE STATUS — THE BUILD SESSION

| # | Piece | State |
|---|---|---|
| S1 | Every hunk read as a compiler would, product and tests | DONE 2026-12-24 15:37. It found no line that will not compile, and the build found two, both in the tests (S5) |
| S2 | The pins read as a reviewer would; the sweep's list against its own patterns | DONE. No pin found that cannot fail, or fails for another reason |
| S3 | The mends | ONE, in the copy list (two places); no line under `App/` changed |
| S4 | The left-windows scan as a print-only program over the tree | DONE 16:38, and again on the built tree: 925 files, 346 make a window, 0 tests uncovered, nothing unparsed. `RefusalFaceWordsTests` and `RawErrorSweepTests` make no window |
| S5 | **The fixed state built** into `App/Variorum/DerivedData/vx1361-b3` | **"\*\* TEST BUILD SUCCEEDED \*\*", exit 0, ended 2026-12-24 16:55:47** (begun 16:48:19), from `c73df1045`. Two builds before it failed on one error each, test target only: 16:38:37 to 16:42:39 (mended `c69a23b45`), 16:43:21 to 16:47:58 (mended `c73df1045`). Logs `bft-b5-fixed-1.log` to `-3.log` |
| S6 | The table renamed on a real in-memory store, headless (O-1361-11) | DONE 16:57. The store takes it, so the rig stays as written ("The rename" below; `probes/refusal-rig-offscreen.txt`) |
| S7 | The four core-package suites by filter | DONE, GREEN, 17:04:33: "✔ Test run with 6 tests in 2 suites passed after 15.437 seconds." and "✔ Test run with 5 tests in 2 suites passed after 1.599 seconds.", exit 0. All 11 of their tests; log `core-b5-pins.log` |
| S8 | The DEBUG-only text sweep | DONE. Against the batch's start only line numbers differ, all for the word `_`, an argument without a label. Against main (`e76b976bc`) the new entries by name and file are batches 1 to 4's, each the same `_`. None is a DEBUG name |
| S9 | The exact WINDOW PLAN and O1's part | DONE (THE WINDOW PLAN, below) |
| S10 | The window, the old state in place with batch 4's, the way back, the walk | PENDING the orchestrator |

**What a fresh session does next:** nothing under `App/` before the orchestrator's word; then part 4 of THE WINDOW PLAN.

**The two errors the reading missed.** (1) A local function inside a main-actor closure does not take the closure's isolation, so its call of the page model's initializer was refused; it says `@MainActor` now, as other suites' do. (2) A closure whose only `try` stands inside `#expect` is taken for one that does not throw; the read stands before the expectation now. Neither changes what a pin asks.

## WHAT THE READING CHECKED

- **The product.** Each call against its declaration. The new enums and the extension are `nonisolated`, so the import's off-main closure and the nonisolated tests may call them. `CaptureWithoutWordsCopy` reads stored properties of a `nonisolated` type. The one pattern `catch` (`smartFilterUnsatisfiable(_, let reason)`) has a plain `catch` after it. Both `switch`es of `PlainImportCopy` end in `default`. `refuse(_:)` has a `String` and an `Error` form, and each changed call hands it a `String`. No caller of the removed `describeImportError` is left.
- **The words that must not move.** `ShelfViewModel.run` lost its own arm for five shelf and wing cases: none is a books' sentence or a Mac arm, so all five still come from the shared table, word for word. `message` gives every answer it gave.
- **The tests.** The test target is nonisolated by default, both new suites and their private types compile under that by reading, and the rig that makes their world is the one other suites already use. No test reaches a `private` name. No act runs outside its test's task: the one unstructured `Task` (a page's standing read) is started inside the scope and inherits it, and the import's detached read touches files only (O-1361-5).
- **The sentences.** Each is the record's table (c), word for word.
- **The unworded cases,** read off the three source files again: 110 cases, 38 unworded, the pin's 35 and the three chapter cases exactly. The sample list holds every case.
- **The sweep.** Its list is 121 entries for 113 pairs of file and spelling, 257 sites. Its own nine patterns, run over the 455 files of the Mac app's folder with comment lines blanked, find 257, the same pair by pair. No two files with a site share a name. In the files that hold two kinds, each phrase picks out exactly its own lines. The old state's 26 issues add up as O1's table has them.
- **The windows.** By reading, neither new file makes a window or names a rig that does; `CaptureMicrosyntaxDoorTests` and `QuickNoteParkTests` gained none. `QuickEntryFileWithoutOpeningTests.swift` carries the trait on its three suites. The scan itself is Part 2's.
- **The counts.** 42 tests in P0: 2 · 11 · 14 · 7 · 8, as the outline has them; 19 are this batch's, 16 predicted red on old.

## WHAT IT FOUND

1. **The copy list, two places** (`notes/copy-pass/all-user-facing-strings.md`): the bullet of the undo label "Import" pointed at the import's old line, and a second "Import" bullet at a line whose code left that file (it is the open panel's button, in `DocumentImporter.swift`). MENDED. The record's B5 row claimed more than was done and is corrected in place.
2. **The table of standing source pins above covers the hosted target only.** Four suites of the core package read the Mac app's sources too: `MCPWireNeutralityTests` (it reads `OpsRefusalCopy.swift` by name), `MCPProviderNeutralityTests`, `UndoLabelVocabularyTests`, `OutflowRetirementTests`. By reading the diff trips none: no pronoun and no provider's name in a new literal, no undo label changed, no retired column named. No hosted leg runs them; they are green (S7).

## THE RENAME, AND THE PINS OFF SCREEN

- **The store takes the rename.** Each of the seven tables the pins take away was renamed on an in-memory store with the finished schema. SQLite rewrote the views and triggers that name it (2 to 28 of them), and the next read of it threw "SQLite error 1: no such table: …". So the four pins fail on the old state for the store's own text on a face, the fault they name.
- **The pins' own bodies,** taken from the four test files that make no window, ran in the same print-only program against the built app library: 35 tests, every case, all as they ask. That is a reading, not the hosted run.
- **The sweep's own code over the old state's files** answers the 26 issues O1's table has, file by file, with batch 4's three old files in place too.
- **The type checker** took the sweep's list as it is.

**Machinery.** One compile at a time, at `nice -n 10`. Two builds of the app failed and one stood (S5); two small compiles of the print-only program; one of the scan's; one cold build of the core package (`.build`, 2.2 GB, ignored). **One slip:** the first small compile of the print-only program (16:56:45 to 16:57:10) began while the count of builds read 3, not 2 or fewer. The command printed the count and did not wait on it. Every other start waited. No debugger, sampler or tracer; no stage claim; no app started. The program's preference file was removed.

## FOR THE ORCHESTRATOR (none built)

- **#127(f)** in `notes/QUESTIONS.md` still says a capture of nothing but tokens files nothing and the box clears. P-1361-B5-1 and -2 take its other form. At the merge.
- **`notes/SurfaceContracts.md`** says nothing about a capture of tokens alone, so its microsyntax line gains a clause at the merge and loses none.

## THE WINDOW PLAN (exact; every leg `test-without-building` through `Tools/hosted-run --targeted`; normal host, no knobs)

**1. The products.** FIXED: `App/Variorum/DerivedData/vx1361-b3`, built from `c73df1045` (every commit after it is `notes/` only: `git diff --stat c73df1045 HEAD -- App Sources Package.swift` prints nothing). It holds batches 1 to 5. The app's and the test bundle's signatures verify, and both hold this batch's words. OLD: the same folder, in place, only at the orchestrator's word (part 4).

**2. The commands** (zsh, from `~/dev/variorum-vx-1361/App/Variorum`):

```zsh
X=DerivedData/vx1361-b3/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
own=(RawErrorSweepTests RefusalFaceWordsTests CaptureMicrosyntaxDoorTests
  QuickEntryFileWithoutOpeningModelTests QuickNoteParkTests)
pins=($own
  DeadVocabularyTests VocabularySweepTests Phase13pCopySweepTests CopyRegisterPinTests StatusSeamVocabularyTests
  VM61MacStatusSeamPinTests VM62MacRefusalWordsPinTests CommitVocabularyTests SnippetsVocabularyTests
  NoLiteralColourTests ChromeLineLimitTests VM63MacWingBrainsHoistPinTests MCPWireRefusalSweepTests
  RefusalTableConvergenceTests OpsRefusalTableIntegrityTests RawErrorWordsTests QuickEntryWingLabelTests
  QuickNoteWingLandingTests WingChordsAndLabelDoorTests QuickEntryFileWithoutOpeningDeclarationTests
  AddToBookMintTests BookRenameRepaintTests LeftWindowsCoverageTests TagsRefusalWordsTests ImportFacesTests
  CRLFImportDoorTests SidebarImportDropTests SnippetsDropTests CaptureTagDoorsTests CaptureMicrosyntaxTests
  LaneMoveFacesTests NewNoteInBookTests QuickNoteMintTests QuickNoteDoorTests QuickNoteWindowTests QuickNoteWordTests
)
rega=(
  BlockGripDropLineTests BlockHighlightTests BlockHistoryPaletteDoorTests BlockSelectionRegistryTests
  BlockSelectionRuleTests BlockTOCStatusTests BoardBlockSelectionTests BookDoorsEverywhereTests BookOwnFlushFirstTests
  BookSealFlushFirstTests BookcaseBoardBrainTests BookcaseCensusMenuTests BookcaseCensusOverlayTests
  BookcaseDragFaceTests BookcaseDropLightTests BookcaseGatheringCountTests BookcaseHintYieldsTests
  BookcaseMastheadPopoverTests BookcaseOutsideWriteTests BookcaseQuickEntryPlacementTests BookcaseRowFreezeTests
  BookcaseStarredShelfBrainTests BookcaseStarredShelfDropTests BookcaseViewModelTests CaptureFocusReattachTests
  CaptureHandOffTests CaptureHostsUndoFilingTests CaptureKeysTests CaptureLineEndingDoorTests
  CaptureMicrosyntaxLineEndingTests CaptureOpeningFocusBoxTests CaptureOpeningFocusRuleTests CaptureTextViewKeyTests
  CaptureTourFocusTests CaptureUndoHistoryTests CaptureUndoSyncTests CommandRouterTests CommentPanelFixLeg2Tests
  CommentPanelGeometryRuleTests CommentPanelWordsTests CommentTextAreaMountedTests CompareCompositionTests
  CompareViewModelTests ConfirmationsSettingTests DragPayloadTests GatheringRuleGateTests LifecycleFacesTests
  MCPGatheringIconTests MCPNavigationTests MCPSharedIconClickTests MCPWingFacesTests MoveAndExecuteTests
  MoveToShelfGateTests PaletteDerivationTests PoolTuckFaceTests PromoteAndPaletteTests QuickEntryBarTests
  QuickEntryFileWithoutOpeningKeyTests QuickEntryOpeningScopeTests QuickEntryReturnFlightKeyTests
  QuickEntryReturnFlightModelTests ReorderDropRuleTests SavepointCommitDoorTests SavepointNameAskTests
  SavepointNameCopyTests SavepointNameFaceTests SavepointRenameDoorTests SavepointSealedDoorTests
  SavepointTakesDoorTests SealDoorTests SealedBookMemberDoorTests ShelfModelTests SpawnAndBindLimbTests
  StaleWriteIntentTests StatusCenterTests StatusToastCardsBandTests StatusToastEmptyBandRuleTests TakeCardDoorTests
  TakesLandingTests TakesWordCountTests TimelineAndReadingsTests TitleSuggestionChipTests TourOfferCardTests
  TrashConfirmEdgeTests TrashPoolHonestyTests TrashPurgeDoorsTests TrashPurgeSharedLayerTests TrashSurfaceTests
  VX347CommitLeavesMountTests VX385PoolQuietReceiptTests VX889GatheringMintWingTests WingBookMoveDoorTests
  WingOrderBrainTests WingSwitcherTests WriteBlockSelectionTests
)
regb=(
  ArchivedBooksGroupTests ArchivedMarkTests ArrivalArmsTests AscentDoorTests AscentRoutingTests BindDoorTests
  BookAnchorTests BookArchiveDeclarationTests BookArchiveDoorActTests BookArchivedLineTests BookArrivalsReviewTests
  BookArrivalsTests BookAscentDeclarationTests BookCardHeightStabilityTests BookCardTagsTests BookCarryLiveBlockTests
  BookCarryTests BookChooserOrderTests BookDragPayloadTests BookDropFaceTests BookDropLineRuleTests BookDropTests
  BookEditHereRiderTests BookFilterBarTests BookFocusFoldTests BookFoldDisclosureTests BookIndexCarryAnchorTests
  BookIndexCarryBlockTests BookIndexColumnHeightsTests BookIndexEditingTests BookIndexLandingTests BookIndexTakesTests
  BookIndexToOutlineBlockLandingTests BookIndexToOutlineCarryTests BookLeavingRegistryTests BookLeavingSavepointTests
  BookListAIMarksFaceTests BookListAIMarksHoldTests BookListAIMarksHostTests BookListAIMarksMountedTests
  BookListModeRulesTests BookListMountedTests BookListPanelMountedTests BookListPanelRuleTests BookListPanelStateTests
  BookListPanelWidthTests BookListRowsTests BookListSelectionTests BookListTagsSwitchPlaceTests
  BookListTitleClickTests BookMastheadFitsItsColumnTests BookMastheadModeRowMountedTests BookMastheadModeRowRuleTests
  BookMastheadMountedTests BookMastheadRowHeightTests BookMastheadSourceTests BookMastheadStableWidthsTests
  BookMintArrivalTests BookMintLandingTests BookNamePerWingDoorTests BookNavigatorFollowTests
  BookNavigatorViewedPairTests BookNoteBoxOpenDoorTests BookNoteStepTests BookOpenDoorMountTests BookOpenDoorRuleTests
  BookOpenDoorShellTests BookOrderConversionTests BookOrderDialNamesTests BookOrderDialSavesTests BookOutlineCostTests
  BookOutlineLandingTests BookOutlineRowsTests BookOutlineTravelTests BookOutlineViewedTests BookPanelActingTests
  BookPanelBrainTests BookPanelDeclarationTests BookPanelMCPMarksTests BookPinBoundaryTests BookPinRegistryTests
  BookPinStoreTests BookPlaceMemoryTests BookReadMintTests BookRedesignMountTests BookSearchChapterRowsTests
  BookSearchTests BookSettingsArchiveRowTests BookSettingsSheetTests BookStateDoorsTests BookStructureModelTests
  BookTagChordTests BookTagsSwitchHostsTests BookTagsSwitchPlaceTests BookTagsSwitchTests BookViewDropGateTests
  BookViewTests BookWindowRoadTests CalloutEmojiPickerTests CalloutSwatchTests CapabilityRegistryTests
  ChapterDropLineTests ComesBackReceiptTests CompareLeavingSavepointTests ContextBarTests DeadGatheringFacesTests
  DebugOracleTwoWindowTests DivergeDoorTests DocumentImportDoorTests DuplicateBookNameDoorTests DuplicateDoorsTests
  EmptyBookFirstMintTests EmptyLaneDropTests IndexClickCaretTests IndexLandingCaretTests IndexTierMetricsTests
  InlineEditorWidthReflowTests JournalBooksTests LaneDropLineTests LaneEditFacesTests LaneMintFacesTests
  LanePlusFlashTests LaneReorderTests LaneTagsSwitchTests LanedCardDropTests LibrarySearchFaceTests
  ListLaneRowDropTests MembershipChipGatheringRowsTests MembershipChoiceTests MintArrivalScrollTests
  ModesSherlockMeasureTests MultiBookEditNoteRuleTests MultiBookEditNoteTriggerTests NavigatorReadRowsTests
  NoteBoxCompositionTests NoteBoxGeometryTests NoteBoxSlotTests OutlineCollapseFaceTests OutlineExpandPageTests
  OutlineFirstHeadingGapTests OutlineLandingTeardownTests OutlineRoomTests OutlineWritingSurfaceTests
  OwnershipBadgeTests PageDomainTests PagePaginatorTests PagedAnchorReportTests PagedReadViewTests PaneBookBlurTests
  PaneFocusCatcherTests PaneHeldModeTests PaneLayoutTests PaneLineMetricsScopeTests PaneMountTests PaneSplitDoorTests
  PaneSplitModelTests PaneUnmountTests RemoveReleaseDoorTests ScrubAndOutlineTests SearchBandQuoteBesideATagTests
  SearchFoldedWordsRoutingTests SharedMarkDoorTests SidebarNoteBoxDoorFacesTests SidebarNoteBoxTakesCellClickTests
  SpreadBookViewTests TagMatchListOverPageTests TagPathHeadingIdentityTests TourClosingCardTests
  TourEndCardAsideGateTests TourEndCardTests TourEngineTests TourEntryTests TourPoolTuckTests TourScriptTests
  TourSpotlightTests TutorialBookShapeTests TutorialBooksLessonTests TutorialBooksRitualTests TutorialCurrencyTests
  TutorialDeletionActsTests TutorialDoorTests TutorialFannedMatrixTests TutorialLibraryActsTests
  TutorialLookingActsTests TutorialPrivacyChapterTests TutorialStructureActsTests TutorialTakesActsTests
  TutorialWherePlacesActsTests TutorialWritingActsTests WingContentsArchivedWordsTests
)
own=(${own/#/-only-testing:VariorumTests/}); pins=(${pins/#/-only-testing:VariorumTests/})
rega=(${rega/#/-only-testing:VariorumTests/}); regb=(${regb/#/-only-testing:VariorumTests/})
# ../../Tools/hosted-run --targeted --evidence DerivedData/vx1361-b5-w/<leg> --expect-at-least <N> \
#   -- xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' "${sel[@]}"
```

`rega` and `regb` are together every suite of every test file that names a changed type, minus `pins`: `regb` where the file names one of the book page's (`BookStructureModel`, `BookViewModel`, `BookSearchModel`, `PagedReadModel`, `MembershipChip`), `rega` the rest (the Bookcase, the import, the two capture doors, the books' and the table's words). In two, so that each fits its own claim. **Left out:** `LibraryListFaceRigTests` (5), `MCPAsksWaitCaptureTests` (1), `MCPShareFacesCaptureTests` (1), which skip whole by their own knobs; and the 50 suites (299 tests) that only mount a page (`BookView`, `ShelfView` and their like) and name no changed type: the merge gate's whole run has them. The counts are of tests that execute, from the declarations with comments and strings taken out (a parameterized test counts once). Every name is a declared type; none is an XCTest class.

**3. The legs on the FIXED state, in this order. P0 first and alone: if it is not green, stop there.**

| Leg | Selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **P0**, the batch's own suites ALONE | `own` · 42 | "✔ Test run with 42 tests in 5 suites passed", no issue, no restart. The bodies of 35 of the 42 answered as asked off screen; the seven of `QuickEntryFileWithoutOpeningModelTests` were not in that program | ≈ 1 |
| **F1**, the pins | `pins` · 233 | "✔ Test run with 233 tests in 41 suites passed" | ≈ 3 |
| **F2a** | `rega` · 547 | "✔ Test run with 547 tests in 95 suites passed", none skipped | ≈ 5 |
| **F2b** | `regb` · 1027 | "✔ Test run with 1027 tests in 190 suites passed", none skipped. 163 of the two lists' 285 suites are in no earlier leg of this run, so a red in one is asked first whether main shows it too | ≈ 9 |

The minutes are from batch 3's 1008 tests in 8.7 minutes under load and batch 4's 825 in about 5. After each leg: zero instances by path, new `Variorum-*.ips` (and under `Retired/`), `pgrep -fl "Problem Reporter"`.

**4. The OLD state, in place, with batch 4's (O-1361-10), at the orchestrator's word.** With everything committed, and named in the plan first. Fifteen product files go back, and no test file:

```zsh
cd ~/dev/variorum-vx-1361; P=App/Variorum/Variorum
for f in Registry/OpsRefusalCopy.swift Core/Views/CaptureLanding.swift Features/Readings/ReadingsViewModel.swift \
  Features/Shelf/ShelfViewModel.swift Features/Shelf/QuickEntryBar.swift Features/QuickNote/QuickNoteView.swift \
  Features/Import/ImportModel.swift Features/BookView/BookStructureModel.swift Features/BookView/BookViewModel.swift \
  Features/BookView/BookSearchModel.swift Features/BookView/PagedReadModel.swift Features/BookView/MembershipChip.swift; do
  git show 22f296d1f:$P/$f > $P/$f                                              # batch 5's twelve
done
for f in Features/Editor/BlockDecor.swift Features/Canvas/CanvasView.swift Features/Canvas/CanvasViewModel.swift; do
  git show 5601efc94:$P/$f > $P/$f                                              # batch 4's three
done
```

Checked: `git diff --name-only 22f296d1f HEAD -- App/Variorum/Variorum Sources Package.swift` names the twelve and `BookView.swift` (one comment; it stays). The two lists share no file. No test names a symbol the fix added, so the old state compiles by reading. The way back: `git restore --worktree` of the fifteen, an empty `git diff`, a clean `git status`, one more incremental build.

| Leg | Selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **O1**, both batches' own suites on the OLD state | `own` with `BlockGripDropLineTests ReorderDropRuleTests CanvasUnplaceDragTests` · 53 | 53 tests in 8 suites. **Exactly 22 fail:** batch 4's six (its record, part 4) and batch 5's sixteen, by name in O1's table above. Batch 5's print a sentence, a raw error or an emptied box; batch 4's speak of a bar, a chip or a bank | ≈ 2 |

Of the sixteen, `everyRawErrorSiteIsNamed` is read already: its own code over the fifteen old files answers exactly the 26 issues, 25 lines and one count. The other fifteen are predictions. A pin green here is HOLLOW: recorded, never "fixed".

**≈ 20 minutes of legs in all, and the walk ((g) above).**
