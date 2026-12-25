# DRAFT — the tickets this run owes

**APPLIED 2026-12-25:** every ticket is on the board, listed in `notes/plans/fixes/vx-1361-drags-and-doors.md`, TICKETS FILED BY THIS RUN, and in `notes/handoffs/vx-1361-handoff.md`, Tickets filed.

**FILED 2026-12-25 01:54: this draft was filed by the orchestrator, and the numbers are in the run's plan, `notes/plans/fixes/vx-1361-drags-and-doors.md`, TICKETS FILED BY THIS RUN** (items 1 to 13 and 15, 16 are VX-1453 to VX-1467 in the plan's table; item 14 became a line on VX-790 and item 17 a line on VX-1095, which the board already held; the new umbrella is VX-1452). What follows is the draft as it stood.

**Added since the filing (last made level 2026-12-25 10:11, after the last walk; nothing below this block is changed):**
- **Filed since, and not in the draft below:** VX-1468 (02:26; Medium · Bug · Suspected · App shell · under VX-1452), "A drag repeated after a cancelled one shows no landing line: the Wings pane, the reorder lists, the Book page, the Book Panel, and the grips in Lenses and Compare" (O-1361-15). VX-1472 (07:19; Medium · Bug · Confirmed · Editor · under VX-1397), "Two notes side by side: after Find is closed with Esc, typing goes nowhere until you click in the note": seen on walk 3a and, on main's released code, on the control. VX-1475 (10:05; Low · Bug · Suspected · App shell · under VX-1452), three small things the last walks saw: a refusal line across a book page's side column, an old status sentence kept for VoiceOver, the quick note's File It not greyed.
- **Evidence turned to Confirmed:** VX-1455 (item 3 below) by walk 3b's row L1, a sealed note's grip lighting a line in Lenses and in Compare; VX-1454 (item 2) by walk 3b's rows W6 and N8, Esc doing nothing in a grip's drag and in a card's. VX-1453 (item 1) stays Suspected: no walk row looked at a grip under a scrolling page.
- **Lines posted on this run's own tickets:** on VX-1468, the ladder's fourth round, finding 1 and the first half of finding 5 (`notes/plans/vx-1361/ladder-round-4.md`), and walk 3b's rows P5 and P6: the grips of Lenses and Compare DID show their line at a repeated drag, so its prediction did not hold for those two, and its other four surfaces are unlooked at. On VX-1464, the second half of finding 5.
- **Lines posted on tickets that exist, after the last walk:** on VX-38, the Canvas board standing 48 points lower after one drag; on VX-375, that driven drags do reach the sidebar's drops, and by which drag form; on VX-1339, the trace's finding and the truer title.

**STILL OWED AT THE MERGE,** in the words of the plan's TICKETS FILED section:

> VX-1354, VX-1404 and VX-1408 moved under VX-1452; the members' states; whatever the gate finds.

**DRAFT, written before the run's last walks (walks 2 and 3); a walk's finding may change it.** Brought level on 2026-12-25 with the run after its third ladder round, whose fixes were built and not yet run in a window. Nothing here is filed: the orchestrator files. A title is public copy the moment it is filed. Each body is the one line under its title.

**How the evidence label was chosen.** *Confirmed* where one function in the code shows the whole fault and it was read again for this draft. *Suspected* where the fault was traced by reading but the screen, the pointer or the system has a part in it and nobody has seen it; the walk row that looks is named, and a sighting turns the label to Confirmed.

**Where they go.** The board snapshot of `b0ee6b1ca` was searched for homes. Two umbrellas fit some of them: VX-1212 (editor and take-panel residuals) and VX-1216 (the test harness). None fits the rest, so they want one new residual umbrella for this run, "Umbrella: VX-1361 residuals — what the drags and doors run found and left", which would also hold VX-1434 and, since the riders were not added, VX-1354, VX-1404 and VX-1408. The three under VX-1216 open only by her rule for harness work (a gate red or blocked because of the harness, or a measured bottleneck), so each is filed as Backlog with that reason.

---

## To file (seventeen; 12 to 15 are walk 1's and the third round's, 16 and 17 walk 2's)

**1. Write: a block's grip can lose its drag when the page is scrolled, and the landing line then stays on the page**
A grip is taken down while it is in hand when its block scrolls off the page (seams hidden), or when the page redraws with fewer blocks (seams shown); the release is never heard, the block does not move and the bar stays up — `notes/plans/vx-1361/ladder-round-1.md` finding 11, `notes/plans/vx-1361/batch-4-grips.md` FOR THE ORCHESTRATOR 3.
Bug · Suspected (walk row W13 looks) · Editor · **Medium** (scrolling by hand is the only way to carry a block past the fold) · seat VX-1212. Beside the editor seam. One ticket for both cases.

**2. Esc does not cancel the drag of a block's grip in Write, or of a card on the Canvas**
Both are mouse tracking and not system drags, so Esc goes to whatever holds the keyboard and the release still lands; the way out today is to bring the thing home — `notes/plans/vx-1361/batch-4-grips.md` FOR THE ORCHESTRATOR 2.
Improvement · Suspected (walk rows W6 and N8 look) · Editor · **Low** · seat VX-1212. New behaviour, beside the editor seam in Write. The Canvas half is Debug-only and could go to VX-38 instead.

**3. Lenses and Compare: a sealed note's grip lights a landing line where the drop is refused**
`reorderDropLights` never asks whether the note is sealed, on either board; Write asks since VX-1391, with one question — `notes/plans/vx-1361/batch-4-grips.md` FOR THE ORCHESTRATOR 1.
Bug · Suspected · Takes & Lenses · **Low** · the new umbrella. Cheapest beside VX-1354, which opens the same two grips.

**4. Snippets: the entry box empties before the snippet is made, so a refusal loses what was typed**
`BlocksAreaView.submit` clears the field and then asks the store; the quick-entry box was cured of the same fault — `notes/plans/vx-1361/batch-5-words.md`, FOR THE ORCHESTRATOR 2.
Bug · Confirmed (by reading) · Library & sidebar · **Medium** (it loses her words) · the new umbrella.

**5. Exporting a note or a book from its row says nothing, whether it worked or failed**
The Library row's Markdown and PDF exports and the Bookcase's book export never read the exporter's outcome, so a file that could not be written fails in silence — `notes/plans/vx-1361/batch-5-words.md`, FOR THE ORCHESTRATOR 3.
Bug · Confirmed (by reading) · Import & export · **Medium** · the new umbrella. The words it should say are VX-1434's neighbours.

**6. A Snippets group opened in the editor offers note-only acts it refuses: Save a Version, Versions, Seal, the word target**
The note menu hides its other note-only rows on a group and not these; pressing one is answered with a raw refusal — `notes/plans/vx-1361/batch-5-words.md`, FOR THE ORCHESTRATOR 1.
Bug · Confirmed (by reading) · Editor · **Low** · the new umbrella. Hiding a door changes what is offered; the refusal's words alone are VX-1434's.

**7. The Bookcase: a shelf cannot be dragged to the end of the strip**
A drop always lands before a name and nothing stands after the last one; Move to End is the road today — `notes/plans/vx-1361/batch-3-bookcase-snippets-drops.md` FOR THE ORCHESTRATOR 3.
Improvement · Confirmed · Books · **Low** · the new umbrella. The same missing end target as VX-1404, on another surface.

**8. The tag sheets: after a refused change the box still shows the old state**
Each sheet reads its tags when it opens and again only after a change that lands, so a tag changed elsewhere meanwhile is refused and its box goes on showing what is no longer true — `notes/plans/vx-1361/batch-5-words.md`, FOR THE ORCHESTRATOR 4.
Bug · Confirmed (by reading, for the block's sheet; the note's sheet by batch 5's trace) · Library & sidebar · **Low** · the new umbrella. *Named in batch 5's record and missing from the plan's own list of owed tickets.*

**9. The test runner's checker reads a test's argument as a skipped test**
`Tools/assert-tests-ran` counted one skip in a leg with none, because a parameterized case's printed argument begins with the word "skipped"; the result bundle said 0 — `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 5 — THE WINDOW, FIRST HALF", the reading note on F1.
Bug · Confirmed · Tests & tooling · **Low** · seat VX-1216. It never turned a verdict; it makes a gate line need an explanation.

**10. The operations layer should take its random source when its session is made, as it takes the clock and the ids**
`FractionalIndex.between` reads the source from its caller's context, so a landing that SwiftUI runs later mints with no test source and an issue is raised outside every test; the pins cannot land a moving shelf through its own drop — O-1361-5 in `notes/plans/fixes/vx-1361-drags-and-doors.md`; `notes/plans/vx-1361/batch-3-bookcase-snippets-drops.md` FOR THE ORCHESTRATOR 10.
Debt · Confirmed · Tests & tooling · **Low** · seat VX-1216. A core line (`Sources/VariorumCore/Operations/`), no behaviour change.

**11. Comments that are no longer true: a SwiftUI drop can be driven in a hosted test, and a parked capture may now hold only tokens**
Nine files say a `dropDestination` "cannot be driven by a synthetic drag" in the test host, which `SwiftUIDropDrive` does (a drag still cannot be STARTED there); and `AppSession`'s `park(…)` gives a reason, in its comment and its assertion, that the quick note's own test no longer supplies — `notes/plans/vx-1361/ladder-round-2.md` FOR THE ORCHESTRATOR 1; `notes/plans/vx-1361/batch-5-words.md`, FROM THE SECOND SESSION 6.
Debt · Confirmed · Tests & tooling · **Low** · seat VX-1216. The nine: `BookPanelView`, `BookLanes`, `ReorderLineList`, `LaneDropLineTests`, `BookDropFaceTests`, `LaneReorderTests`, `ListLaneRowDropTests`, `EmptyLaneDropTests`, `ChapterDropLineTests`; `LaneDropTrace` and `BookStructureTests` lean on the same sentence and want reading with them. Two more say that no synthetic drag reaches a drop in the sidebar, which a walk disproved: `Core/Views/SidebarLayout.swift` (the Open list's drop) and `OpenListDragTests` (its head, twice). The `AppSession` line is in `Shared/`, so its change brings the phone's suites into a gate.

**12. Snippets: after ⌥⌘Z the page still says a snippet was moved, deleted or archived**
"Snippet moved to ‹group›." and the delete's and the archive's words stand through the undo that takes the act back, from the bulk bar and from a card's menu alike; a drop's words on the same line go with their undo since VX-1358 — `notes/plans/vx-1361/walk-1-snippets-line.md`, FOR THE ORCHESTRATOR 1.
Bug · Confirmed (by reading) · Library & sidebar · **Low** · the new umbrella. Older than the run. The same two mechanisms would mend it: the clock is one line, and each act would hand over the undo entry it registered.

**13. Snippets: a card's menu says "Delete Scrap" and "Archive Scrap" where the app says "snippet"**
The two rows take their words from the capability registry, which still says "Scrap", while the page's own words for them, "Delete Snippet" and "Archive Snippet", are written (`SnippetsCopy`) and drawn nowhere — walk 1, row E8, `notes/plans/fixes/vx-1361-drags-and-doors.md`.
Bug · Confirmed (seen on walk 1) · Wording · Library & sidebar · **Low** · the new umbrella. Older than the run. The Snippets panel beside a note draws the same two rows.

**14. After a note is filed from the new-note box, the Edit menu offers to undo "Import"**
The box files through the same operation a dropped file does (`Operations.importPost`), whose undo entry is named "Import" unless its caller gives another name, and the box gives none; two walk drivers read it in the menu — `notes/plans/fixes/vx-1361-drags-and-doors.md`, "What walk 1 found beside", 3.
Bug · Confirmed (seen in the menu) · Wording · App shell · **Low** · the new umbrella. Older than the run. The operation already takes the name (`undoLabel:`), and the quick note gives it one, "Quick Note"; which word this box's should be is hers.

**15. Snippets: an empty group made in another window does not show in the list of groups until something else changes**
The page reads its groups again only when its snippets change, and an empty group changes none; a group's new name, given elsewhere, waits the same way — `notes/plans/vx-1361/ladder-round-3.md`, FOR THE ORCHESTRATOR 2.
Bug · Confirmed (the group read off screen, the name by reading) · Library & sidebar · **Low** · the new umbrella. Older than the run. *Not on the plan's own list of owed tickets: the third round's fix session met it.*

**16. The Bookcase: a click on the word "Unshelved" folds the group and may not unfold it again**
On walk 2 a click on the word folded Unshelved; later two clicks on the word did not unfold it, and a click on its triangle did — `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 3 — WALK 2", seen beside the rows.
Bug · Suspected (seen once, by driven clicks, one of which needed a late release; not read in the code) · Books · **Low** · the new umbrella. Older than the run.

**17. A tag put on a note by a drop on a gathering does not show on that note's row in another window's Library until the page is opened again**
On walk 2 the drop said "Tagged #… — the gathering shows it now." and the other window's open Library went on drawing the row without the tag — `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 3 — WALK 2", seen beside the rows.
Bug · Suspected (seen once; not read in the code) · Library & sidebar · **Low** · the new umbrella. Older than the run, by its look: the row's tags are read when the page is.

## Not new tickets: a line on one that exists

| What the run found | The ticket | What to add |
|---|---|---|
| A gathering that hides owned notes answers a drop untruly ("Already showing …", "… the gathering shows it now"), and an owned note that lacks its tag still lights the row and is tagged | **VX-388** (Backlog; the same fault, already filed) | This run's half: the row is dark now where the rule is already met. The untrue words are left, and whether such a drop should tag, refuse or say so is hers — `notes/plans/vx-1361/ladder-round-1.md`, FOR THE ORCHESTRATOR 2. **The plan's list owes this as a new ticket; the board already has it** |
| The Bookcase's outline lights for a picture it can only refuse, now over rows and headers too | **VX-118** | The publishing run took it into its drops batch (that run's `notes/plans/vx-24/with-the-drags-run.md`, on its own branch). Said on the ticket, it survives if that batch is cut |
| The Book Panel says the three chapter refusals raw; `ChipRefusals.message`'s comment says "never a raw dump" of a table that ends in one | **VX-1434** | Both are its lines; the sweep pin counts them |
| A press on a resting window's mode row may answer "The open note changed — that request no longer applies." | **VX-1339** and **VX-1401** | Read in the code, never seen (`notes/plans/vx-1361/batch-6-other-window.md`, FOR THE ORCHESTRATOR 4). Batch 6 also offers a truer title for VX-1339: "A window that is not in front shows Takes in its mode row, and its note reads Untitled for a moment when it comes back" |
| "No driven drag reaches a sidebar drop" is no longer true | **VX-375** | Imports dropped on the column have landed on two walks, and on walk 1 (2026-12-24, 23:22) a driven drag reordered an Open row, down one and up one, with the slower drag form; the app was the one without round 1's fix (walk 3a repeated it on the fixed build 17576: down one, up one, into the room under the last row, and again after a cancelled drag, each with its line and its landing). What the ticket still holds, if anything, is why the quick form of the drag misses |
| If SwiftUI ever cancels a Canvas drag without its end, the card stays displaced, and its light and chip with it | **VX-38** | A known limit, not seen; no road to it found by reading (`notes/plans/vx-1361/batch-4-grips.md`, FOR THE ORCHESTRATOR 7) |

Done already, so nothing to do: the stepped-back "my order" row's false line, on VX-15; the grips' three roads, on VX-1354.

## Read, and not proposed

- **The snippets' own drag type is not declared in the app's plist** (batch 1, item 3). It works because its one reader is the editor's own pasteboard road. No fault met; a SwiftUI target that wanted it would have to declare it.
- **The pointer's "+" where a drop does nothing** (P-1361-B3-8, P-1361-B2-2). It is a question VX-1232 already left with her, and stands in this run's bundle.
- **An app-wide pass over raw errors** is VX-1434, filed.
