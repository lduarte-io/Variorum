# VX-1361 — walk 1's finding: the Snippets page still says what was added after ⌥⌘Z

*The fixer's record (one session, one small fix in the run's own work). The finding: `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCHES 2 AND 3 — WALK 1", rows E1, E6, E9 and "What walk 1 found beside", item 1. Part of VX-1358.*

**Not done (said first):** no hosted test has run on any of this and nothing was on screen; nothing here is walked. Every red and green below is a prediction or an off-screen reading, and says which.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| W0 | The reading; the trace; the options | DONE, **by reading** (this commit) |
| W1 | The seam a pin needs on the old code: the page's line can be read as drawn (`BlocksAreaView.messageLine`, no longer private) | DONE (`f1ee66d8a`), not compiled yet |
| W2 | The pins, before the fix (`SnippetsDropTests`: two pins, one guard) | WRITTEN (`2276b5d53`), not compiled yet. Their questions read OFF SCREEN with no window (THE PINS), 23:52, on the built library of `4eb75e436` (the old code of this finding): **the two RED, 1 issue each, three times of three; the guard green** |
| W3 | The fix (`SnippetsSurface.swift` · `BlocksAreaView.swift` · `ImportModel.swift`) | WRITTEN (this commit), not compiled yet |
| W4 | Canon: one sentence of SurfaceContracts, in place | NOT STARTED |
| W5 | The checks: the left-windows scan, the standing source pins | NOT STARTED |
| W6 | The one build into `App/Variorum/DerivedData/vx1361-b3` | NOT STARTED |
| W7 | THE WINDOW PLAN | NOT STARTED |
| W8 | The window; red on old in place; the way back; the walk of the rows E1, E6, E9 | PENDING the orchestrator |

## THE TRACE

**What the page did with its line before this run.** The line under the listing drew the first of four words: the page's own receipt, its own refusal, a card's receipt, a card's refusal (`BlocksAreaView`, over `SnippetsAreaModel` and `PoolViewModel`). The page's acts each begin by clearing the page's own two, then set one. Nothing else clears them: no clock, no undo. So "Snippet moved to ‹group›." and the delete's and the archive's words stood until the next act or until she left the page, and stood through their own ⌥⌘Z too. **A drop said nothing there at all**: the import's outcome went to nobody (batch 3's trace 4).

**What this run did.** `ae10151c9` (VX-1358) gave the drop the page's line: `BlocksAreaView.importDrop` hands `SnippetsAreaModel.say` to the import, and `say` sets the page's receipt or its refusal. The words took the line's standing life with them, and P-1361-B3-4 says so on purpose ("like theirs it stands until the next act that speaks there or until she leaves the page"). So the untrue sentence is this run's; the life it borrowed is older.

**Why it stands after ⌥⌘Z.** ⌥⌘Z is `ShellActions.structuralUndo`: it runs the newest entry's inverse on the store's runner and says "Undid: Import" on the status seam. The page learns of it only through its listing: the observation in `SnippetsAreaModel.start` delivers the rows without the snippet, and `items` and the rail's counts change. Nothing reads or writes `receipt` on that road. The seam's own line cannot take the page's place either: it is another line, and this page draws no quiet line (P-1361-B3-4), so under the quiet style she sees the snippet go and "Added to ‹group›." stay.

**What would ever clear it:** another act of the page or of a card (`clear()`), another drop (`say` clears first), or leaving the page.

**A refusal on that line stands the same way**, by the same two properties, and nothing makes it untrue: a drop that lands nothing registers no undo entry, so no ⌥⌘Z can take back what it speaks of. "Skipped: b2-photo.png (not plain text)." stays so whatever is undone.

**How the page can hear the undo.** The stack already tells it: `UndoStack.addWalkObserver` says which entry a finished undo walked, by its token (the MCP door counts its receipts by it), and `entryIDs(newerThan:)` gives the door that ran an act the token of what it registered. A drop is one compound, so it has one token. No label is compared: two drops are both "Import".

**Is it a fault, or ruled so?** Not ruled: P-1361-B3-4 is a provisional call of this run. And the run's own member VX-1338 was filed because the same import's "Imported 1 note." never faded in the sidebar's foot; there it now speaks on the seam, passes on the seam's clock, and gives way to "Undid: Import".

## THE OPTIONS — P-1361-W1-1, how long a drop's words stand on the Snippets page's line (PROVISIONAL, hers to overrule)

| | A receipt ("Added to ‹group›.", with a "Skipped: …" beside it if one was) | A refusal | After ⌥⌘Z of that drop |
|---|---|---|---|
| **(a) It passes** | goes on the seam's own clock, 6 s | stands until the next act there | the untrue words still stand for what is left of the 6 s, which is when an undo is most often pressed |
| **(b) It goes with its drop** | stands until the next act there or until she leaves, as today | the same | goes at once |
| **(c) Both — BUILT** | goes on the seam's own clock | stands until the next act there | goes at once |

**Why (c).** The Messages bullet of SurfaceContracts is the law for what the app says: a receipt is quiet and passing, and a refusal always reaches her. The same import's receipt on the sidebar does both things: it fades on the clock, and the undo's own line takes its place. (b) alone mends the words the walk saw and leaves this page the one place where an import's receipt never passes, which is what VX-1338 was filed for; (a) alone leaves the walk's sentence untrue for some seconds.

**What the line says at the undo: nothing.** "Undid: Import" is said once, by the undo's own door, on the seam. No new sentence is made, and none is said twice.

**Where it stops.** Only a DROP's words. The page's other acts' words ("Snippet moved to …", a delete's, an archive's, "Group … created.") and a card's keep the life they had before this run, through their own undo too: older, and one of them lives in a file this fix may not edit. FOR THE ORCHESTRATOR, below.

## THE PINS (`App/Variorum/VariorumTests/SnippetsDropTests.swift`)

| Test | On the code before the fix | On the fixed code |
|---|---|---|
| `undoingTheDropTakesItsWordsOffTheLine`: words dropped on the zone, a snippet typed after them, ⌥⌘Z twice through the app's own door | RED, 1 issue, its last question: "with the snippet gone the line says: Added to scraps." The rest holds: the first ⌥⌘Z takes the typed snippet and the line rightly stays | GREEN |
| `whatLandedPassesAsAReceiptDoes`: a card's words on the line, then a drop's, then the seam's clock | RED, 1 issue: "past the clock the line says: Added to scraps." | GREEN: the line is empty, the card's older words do not come back up |
| `whatDidNotLandStands`: words dropped, a picture dropped, a receipt of the seam's come and gone, ⌥⌘Z of the words | GREEN (a guard) | GREEN: "Skipped: Photo.png (not plain text)." throughout |

**What they read.** The line as the page draws it (`BlocksAreaView.messageLine`), not the model's property. Two of the three drive the real drop on the mounted page and undo it through `ShellActions.structuralUndo`; the clock's pin tells the page through `SnippetsAreaModel.say`, the entry the drop's own answer goes through, so that the words are read in the same turn they are said and no clock can beat the look.

**How they wait.**
- *The seam's clock is held* (600 s) in the suite's rig, so no pin that looks for words races the 6 s they now have; the two that are about the clock set it short themselves, after the words before them are read.
- *The end of an undo* is the undo door's own latch going down, not a time. What the stack tells its listeners is sent to the main actor before the door closes, so the line has gone by the first look; the bounded wait after it (4 s) is for a turn of the run loop, not for the undo.
- *A bounded wait's weakness, said:* its bound is wall-clock, so on a Mac so loaded that one main-actor turn takes the whole bound it could end before the thing it waits for. Each one looks once more after its bound, and every one that finds words requires them by name, so such a red would say "the drop is said" or "the undo is over", never the line's stale words, but for the last look of the first two pins. On the code before the fix those two spend their 4 s each.
- *That a refusal stands* is not asked by waiting a while: a receipt said on the seam after it, on the same clock, has to have gone first.

**O-1361-5.** The drop is a `DropDelegate`'s, so it keeps the test's scope; the snippet typed after it is minted from the test's own turn; an undo mints nothing.

**The off-screen reading** (a print-only program of this session, no window and no event; the page's model started as the page starts it, the drop handed to the import as the page hands it; everything else is the pins' own questions).

## THE FIX AS BUILT (three product files)

- **`Features/Import/ImportModel.swift`** — what a gesture came to (`Outcome`) carries the undo entry of what landed, read on the store's runner in the same turn that registered it (`UndoStack.newestEntryID` before, `entryIDs(newerThan:)` after: the road the stack documents and the MCP door uses). Nil where nothing landed. No words, no landing and no undo entry changes; the sidebar does not read it.
- **`Features/Pool/SnippetsSurface.swift`** — `say`: a refusal stands as it did; a receipt keeps its entry and starts the seam's clock (`StatusCenter.dismissAfter`, the app's one auto-dismiss number, read when it is said). `start`, which runs while the page is up, listens to the stack's finished undos and takes the receipt off when the entry undone is the receipt's own; the listener goes with the page. Whatever sets or clears the receipt ends the clock and forgets the entry, so an older drop's clock can never take a newer act's words.
- **`Features/Pool/BlocksAreaView.swift`** — the line's rule gains one step. A card's words sit behind the page's (`PoolViewModel` keeps its own, in a file this fix may not edit), so once a drop's receipt goes by itself an older "… ⌥⌘Z puts it back …" of a card's would have come up in its place. After a drop has spoken they stay down until the next act.

**What does not change:** what a drop does, its words, what it lights, one ⌥⌘Z entry a drop; every other act's words on that line; the sidebar's import; the seam. ⇧⌥⌘Z brings the snippet back and says "Redid: Import" on the seam; the line stays empty.

**A receipt that names a skip beside what landed** ("Added to ‹group›. Skipped: a.png (not plain text).") passes whole, as the sidebar's does (P-1361-B2-3): it is one receipt. Alternative, not built: the Skipped half stands.

## FOR THE ORCHESTRATOR

1. **The page's other receipts stand through their own ⌥⌘Z, as they did before this run:** "Snippet moved to ‹group›." after the move is undone, "… ⌥⌘Z puts it back …" after it has. By reading. The same two mechanisms would mend them (the clock is one line; the token wants each act to hand over what it registered, and a move or a delete of several registers one entry a snippet); a card's own act lives in `PoolSection.swift`. A ticket, if she wants the line to behave alike for everything it says.
2. **P-1361-B3-4's sentence is narrowed by this one:** "it stands until the next act that speaks there or until she leaves the page" now holds of a drop's refusal and no longer of its receipt. The questions bundle's item (g) carries the old sentence.
