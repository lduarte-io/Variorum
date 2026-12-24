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
