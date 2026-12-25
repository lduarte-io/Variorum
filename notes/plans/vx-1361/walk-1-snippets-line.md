# VX-1361 — walk 1's finding: the Snippets page still says what was added after ⌥⌘Z

*The fixer's record (one session, one small fix in the run's own work). The finding: `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCHES 2 AND 3 — WALK 1", rows E1, E6, E9 and "What walk 1 found beside", item 1. Part of VX-1358.*

**Not done (said first):** no hosted test has run on any of this and nothing was on screen; nothing here is walked. The fixed state is built, the old one is not. Every red and green below is a prediction or an off-screen reading, and says which.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| W0 | The reading; the trace; the options | DONE, **by reading** (`2507bd1b4`) |
| W1 | The seam a pin needs on the old code: the page's line can be read as drawn (`BlocksAreaView.messageLine`, no longer private) | DONE (`f1ee66d8a`) |
| W2 | The pins, before the fix (`SnippetsDropTests`: two pins, one guard) | DONE (`2276b5d53`), compiled as written. Their questions read OFF SCREEN with no window (THE PINS), 23:52, on the built library of `4eb75e436` (the old code of this finding): **the two RED, 1 issue each, three times of three; the guard green**. On the fixed build, 23:57: **all three green, ten times of ten** |
| W3 | The fix (`SnippetsSurface.swift` · `BlocksAreaView.swift` · `ImportModel.swift`) | DONE (`96a82fc31`), compiled as written |
| W4 | Canon: one sentence of SurfaceContracts, in place | DONE (`0f2f86d24`) |
| W5 | The checks: the left-windows scan, the standing source pins, the four core suites | DONE (THE CHECKS, below) |
| W6 | The one build into `App/Variorum/DerivedData/vx1361-b3` | **"\*\* TEST BUILD SUCCEEDED \*\*", ended 2026-12-24 23:56:25** (begun 23:55:01), from `0f2f86d24`, no error line; log `bft-w1-fixed-1.log`. The app's and the test bundle's signatures verify |
| W7 | THE WINDOW PLAN | DONE (this commit) |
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

**The off-screen reading** (`probes/snippets-line-offscreen.txt`: a print-only program, no window and no event). It is not the pins' own bodies: the page is not mounted there. Its model is started as the page starts it and the drop is handed to the import as the page hands it; everything else is the pins' own questions. In all ten readings on the fixed build the line had gone by the first look after the undo's door closed. **What only the hosted leg shows:** that the mounted page's own `.task` is what listens, and that the real targets' drop goes the same way.

**What guards the fix's own second step** (a card's older words staying down) is the last question of the clock's pin. On the code before the fix that question is red for the drop's own words, so the pin is red on old for the clock and not for this.

## THE FIX AS BUILT (three product files)

- **`Features/Import/ImportModel.swift`** — what a gesture came to (`Outcome`) carries the undo entry of what landed, read on the store's runner in the same turn that registered it (`UndoStack.newestEntryID` before, `entryIDs(newerThan:)` after: the road the stack documents and the MCP door uses). Nil where nothing landed. No words, no landing and no undo entry changes; the sidebar does not read it.
- **`Features/Pool/SnippetsSurface.swift`** — `say`: a refusal stands as it did; a receipt keeps its entry and starts the seam's clock (`StatusCenter.dismissAfter`, the app's one auto-dismiss number, read when it is said). `start`, which runs while the page is up, listens to the stack's finished undos and takes the receipt off when the entry undone is the receipt's own; the listener goes with the page. Whatever sets or clears the receipt ends the clock and forgets the entry, so an older drop's clock can never take a newer act's words.
- **`Features/Pool/BlocksAreaView.swift`** — the line's rule gains one step. A card's words sit behind the page's (`PoolViewModel` keeps its own, in a file this fix may not edit), so once a drop's receipt goes by itself an older "… ⌥⌘Z puts it back …" of a card's would have come up in its place. After a drop has spoken they stay down until the next act.

**What does not change:** what a drop does, its words, what it lights, one ⌥⌘Z entry a drop; every other act's words on that line; the sidebar's import; the seam. ⇧⌥⌘Z brings the snippet back and says "Redid: Import" on the seam; the line stays empty.

**A receipt that names a skip beside what landed** ("Added to ‹group›. Skipped: a.png (not plain text).") passes whole, as the sidebar's does (P-1361-B2-3): it is one receipt. Alternative, not built: the Skipped half stands.

## THE CHECKS

- **The left-windows scan**, its own code in a print-only program over this tree, 23:54: 925 files, 346 make a window, **0 tests uncovered**, nothing unparsed. The three new tests are in the file's one suite, which carries the trait.
- **The standing source pins, headless over this tree, all as they ask** (round 2's program, twenty pins, 557 questions): `DeadVocabularyTests` (4), `StatusSeamVocabularyTests` (2), `RawErrorSweepTests` (2), `CopyRegisterPinTests`' source walk, `NoLiteralColourTests` (2), `ChromeLineLimitTests` (1), `AlertCancelSweepTests` (2), `DragPayloadTests`' three walks, `OpenListDragFaceTests`' three that read the sources.
- **The pins that ask one of the three product files for words by name** (`DragPayloadTests`, `VX1134TagNameInkTests`, `BlockTagSheetVoiceTests`): none of what they ask for is on a changed line. The product diff adds no string, no colour, no alert, no drag or drop spelling and no DEBUG name.
- **The four core suites that read the app's sources**, by filter, ended 23:58: "✔ Test run with 6 tests in 2 suites passed after 15.369 seconds." and "✔ Test run with 5 tests in 2 suites passed after 1.610 seconds." (log `core-w1-pins.log`).
- **`SnippetsGroupDoorsTests`' own four bodies**, which make no window, off screen on the fixed build: all green. The receipts of the page's other acts are as they were.
- **Files:** three product files, one test file, one sentence of `notes/SurfaceContracts.md`, this record and its probe. Nothing under `Features/MCP/`, `Features/Takes/`, `App/Variorum/Shared/` or `Sources/`; `DocumentImporter.swift` untouched.
- **Machinery.** One build of the app, six small compiles of print-only programs at `nice -n 10` (one of them failed, for a missing helper), one core run, one at a time. No debugger, sampler or tracer; no stage claim; no app started; no preference file left.

## THE WINDOW PLAN (every leg `test-without-building` through `Tools/hosted-run --targeted`; normal host, no knobs)

**1. The product.** `App/Variorum/DerivedData/vx1361-b3`, built from `0f2f86d24` (23:56:25); every commit after it is `notes/` only (`git diff --stat 0f2f86d24 HEAD -- App Sources Tests Package.swift` prints nothing).

**2. The commands** are round 1's (`ladder-round-1.md`, THE WINDOW PLAN, the zsh lists as they stand: `X`, `pins`, `reg`), from `~/dev/variorum-vx-1361/App/Variorum`, with one list for P0 and one more offered:

```zsh
p0=(-only-testing:VariorumTests/SnippetsDropTests)
snip=(
  SnippetsGroupDoorsTests SnippetFilterTests SnippetOpenTargetTests SnippetTagDoorTests SnippetsLandingTests
  BlockTagSheetVoiceTests VX1134TagNameInkTests PoolDragTests PoolSelectionTests
)
snip=(${snip/#/-only-testing:VariorumTests/})
# ../../Tools/hosted-run --targeted --evidence DerivedData/vx1361-w1-w/<leg> --expect-at-least <N> \
#   -- xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' "${sel[@]}"
```

**How the counts moved from round 2's.** Counted from the declarations, a parameterized test once; the same count on round 2's tree (`4eb75e436`) gives its three totals exactly (9, 219, 702). One suite has moved since: `SnippetsDropTests`, 5 to 8, by the three tests of this fix. It is in `pins` and not in `reg`. So P0 is another suite than round 2's (`ImportFacesTests`, 9, whose code did not change) and executes 8; F1 goes from 219 to 222; F2 stays at 700 executed of 702. Every name is a declared type, none is an XCTest class, none is named twice, and no two of the lists share one.

**`snip` is offered, not asked for:** neither list of round 1's holds the page model's own suites, since that round did not change `SnippetsSurface.swift`. These nine are the suites that call the page's model or its cards' model, or read `BlocksAreaView.swift` by name.

**3. The legs, in this order. P0 first and alone: if it is not green, stop there.**

| Leg | Selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **P0** | `p0` · 8 | "✔ Test run with 8 tests in 1 suite passed", no issue, no restart, no warning of a missing random source | under 1 |
| **F1** | `pins` · 222 | "✔ Test run with 222 tests in 35 suites passed" | ≈ 5 |
| **F2** | `reg` · 700 | "✔ Test run with 702 tests in 115 suites passed", two of them skipped by their own knob (`SidebarSectionWindowMountTests`' two trace legs), so 700 execute | ≈ 6 |
| **F3**, offered | `snip` · 36 | "✔ Test run with 36 tests in 9 suites passed" | under 1 |

**4. RED ON OLD, in place (O-1361-6's road), at the orchestrator's word, after the green legs.** With everything committed, and named in the plan first. **Three** product files go back to the pins' own commit, uncommitted, and no test file:

```zsh
cd ~/dev/variorum-vx-1361; P=App/Variorum/Variorum/Features
for f in Pool/SnippetsSurface.swift Pool/BlocksAreaView.swift Import/ImportModel.swift; do
  git show 2276b5d53:$P/$f > $P/$f
done
```

That content is round 2's built state of the three files (`4eb75e436`'s) but for the one word that lets a pin read the line, with its comment (`f1ee66d8a`): the fix goes, and nothing else, since the fix is one commit and no other has touched the three since. No test names a symbol the fix added. The way back: `git restore --worktree` of the three, an empty `git diff`, a clean `git status`, one more incremental build.

| Leg | Selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **O1** | `p0` · 8 | 8 tests in 1 suite. **Exactly these 2 fail, by 2 issues**; 6 pass | under 1 |

| The red | Issues | What it prints |
|---|---|---|
| `SnippetsDropTests.undoingTheDropTakesItsWordsOffTheLine` | 1, `:238` | "with the snippet gone the line says: Added to scraps." |
| `SnippetsDropTests.whatLandedPassesAsAReceiptDoes` | 1, `:258` | "past the clock the line says: Added to scraps." |

Green on both sides, by design: `whatDidNotLandStands`, this fix's guard, and the five tests of batch 3, whose fix is not put back. A red that says "the drop is said", "the undo is over", "the later act is undone" or "the drop is undone" is the rig's or the undo's and not red on old. Either of the two green in the leg is hollow: recorded, never "fixed".

**5. For the walk** (Snippets with a group picked; the seam's clock is 6 s, so take the first still at once):

| Row | What to do | What must be seen |
|---|---|---|
| E1, E2 again | a file dropped on the zone, words on the listing | "Added to ‹group›." on the page's line at once; gone by 8 s, and nothing older in its place |
| E6, E9 again | a drop, then ⌥⌘Z within 5 s; once with a group picked, once with all snippets | the snippet and the words go together; the line is empty |
| E3 again | a picture dropped | "Skipped: b2-photo.png (not plain text)." in the refusal's ink, still there at 15 s |
| new | a card's snippet deleted (its words on the line), then a drop, then 8 s | the line is empty, not the delete's words |

## FOR THE ORCHESTRATOR

1. **The page's other receipts stand through their own ⌥⌘Z, as they did before this run:** "Snippet moved to ‹group›." after the move is undone, "… ⌥⌘Z puts it back …" after it has. By reading. The same two mechanisms would mend them (the clock is one line; the token wants each act to hand over what it registered, and a move or a delete of several registers one entry a snippet); a card's own act lives in `PoolSection.swift`. A ticket, if she wants the line to behave alike for everything it says.
2. **P-1361-B3-4's sentence is narrowed by this one:** "it stands until the next act that speaks there or until she leaves the page" now holds of a drop's refusal and no longer of its receipt. The questions bundle's item (g) carries the old sentence.
3. **The copy list's line numbers moved again**, by this fix's lines, for sixteen entries: six of `BlocksAreaView.swift` (list lines 312 to 317, each 2 lines on) and ten of `ImportModel.swift` (list line 1980, 6 lines on; 3804 to 3811 and 3814, each 7 on). No words changed. Not edited: it was not on this session's list of files.
4. **SurfaceContracts still gives the page's line as the place for a drop's words** (P-1361-B3-4, unchanged): under her quiet style the undo's own "Undid: Import" is drawn nowhere on this page, as before. What she sees at the undo is the snippet and the words going.
