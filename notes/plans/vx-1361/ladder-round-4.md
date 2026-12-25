# VX-1361 — the ladder, round 4

**Why a fourth round.** The third round was the ladder's final round by its own rule (no new BLOCKER or MAJOR). After it, three pieces of code were written that no reviewer had read: the third round's own two small fixes, the fix for the fault the second walk found (a book's row lit for a note it already holds), and unit 2 (the same mend for the run's other surfaces that leaned on a drag's payload). An Opus cold review is mandatory per fix, so a fourth round read the whole diff cold and the change since the third round.

**Reviewer:** a FRESH `opus-reviewer`, `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `VX-1361`, one environment line (the worktree, the branch, the record's and the three earlier rounds' paths, the tree the third round read, where the change since it is recorded, CLAUDE.md's rule on reading the editor notes and the MCP spec in full, the machine's rules), zero framing. Spawned 2026-12-25 03:39. Tree reviewed: the tip `f1fce4024` when it began and `c5790a4c3` when it ended (only `notes/` moved between); the code is that of the built `f59e7d79b`; against `origin/main` (merge-base `6ad788f43`).

**Result: no BLOCKER, no MAJOR, 3 MINOR, 2 NIT.** A round with no new BLOCKER or MAJOR earns no further round: **this is the ladder's FINAL round**, and what it changes gets the orchestrator's line-by-line check, recorded at the end of this file.

**Said plainly about this round.** The reviewer read the whole product diff, every product and test change since `413b3da61`, and `DragPayloadTests` and `BookcaseDropLightTests` in full; it did not re-read the other test files line by line. It read `notes/TEXTKIT2_NOTES.md` and `notes/MCPSpec.md` in full. It ran no test and no build: the result files and logs were enough for it. When it read, unit 2 had been built and read off screen, and no hosted leg or walk had covered unit 2.

## WHICH COMMITS EACH ROUND READ (for the ready line)

- **Round 3** read the tree at `413b3da61`, the code of `01b5c8ebc`: the five batches, rounds 1 and 2 with their fixes, the comment pass, the first walk's fix.
- **Only round 4** read what came after: round 3's own fixes (`cedae9d65` · `bdebca902` · `74ff1f07a` · `1db4bad4a` · `17b7efb80` · `a6f9a5166`), the second walk's fix (`78c3c8b92` · `f73b5e6ef` · `dd6a02f6c` · `37b0b2fa4` · `2942d00bc`) and unit 2 (`90fa2a9dd` · `1350081cc` · `6b2ed4195` · `3c319da88` · `0f37bf18e` · `f59e7d79b`). Round 4 read the whole diff as well.
- **No reviewer reads** what round 4's own dispositions change: comments and notes only, checked by the orchestrator below and by `Tools/comment-only`.

## THE FINDINGS, VERBATIM

(The reviewer's text as received. One change: the absolute path of the worktree is written `~/dev/variorum-vx-1361`, since this file is public.)

**Round 4: no BLOCKER, no MAJOR, 3 MINOR, 2 NIT.** Round 3's fixes, walk 2's fix and unit 2 do what their records say, by reading. No hosted test or walk has covered unit 2 yet.

**Reviewed:** worktree `~/dev/variorum-vx-1361` against merge-base `6ad788f43`. The tip was `f1fce4024` when I began and `c5790a4c3` when I finished; only `notes/` moved in between. The code is that of the built `f59e7d79b`.

**Specs:** the diff touches one file beside the editor seam (`Features/Editor/BlockDecor.swift`) and one under `Features/MCP/` (`MCPTrailSection.swift`). I read `notes/TEXTKIT2_NOTES.md` and `notes/MCPSpec.md` in full first. Nothing is under `Sources/`, `Tests/`, `App/Variorum/Shared/`, the phone, sync, custody or a schema.

**Limits:**
- I read the whole product diff, every product and test change since `413b3da61`, and `DragPayloadTests` and `BookcaseDropLightTests` in full. I did not re-read the other test files line by line.
- I ran no test and no build. The result files and logs were enough.
- I wrote nothing in the repo, so these findings still need to go into the round's record.

Paths are under `App/Variorum/Variorum/` unless they start with `notes/`.

### Findings

**1. [MINOR; its trigger is SPECULATIVE] · `Features/Shelf/ShelfViewModel.swift:211-215`, `Features/Shelf/BookcaseStrip.swift:97-102`; `notes/plans/vx-1361/walk-2-note-row-light.md:86` and `:357` (D5) · A finished drag's late words can still misjudge a Bookcase light, and the record says nothing can tell them apart.**
- **Mechanism:**
  1. Note A is let go over nothing. Its session has not ended yet (`ended` was measured 1.8 s after a release).
  2. Note B's drag begins and is held over a book's row, judged as B.
  3. A says `active` once more. `noteDragSaid` sees a different note, clears the standing and reads A. The row goes dark, then is judged by A, until B's next word.
- **Shelf names are worse.** Their light is chosen once, as the hover begins, so a hover that starts after a late word keeps A's judgement until the pointer leaves.
- **New with the late fixes.** Before them, a first drag was named once by its payload and nothing overwrote it. What a drop does is right in every case.
- **What is not known:** only the late `ended` was measured. No record shows `active` arriving after a release. D1 mended the two sidebar lists on that same premise.
- **The record is off in two ways.** It bounds the effect at one word (0.35 s), but repeated words could last until the session ends. It says no condition tells a late word from a new drag, but `DragSession.id` is public and `Hashable` in the SDK.
- **Fix:** one shared rule where the newest session wins. `initial`, or an id not heard before, takes the flight; a word from an older id is ignored. It would also replace `landed` on the two lists and close D3. The natural time is VX-1468, which would otherwise copy this road to six more surfaces. For this run, correct the two record lines.
- **Pin:** words for A (session 1), B (session 2), A (session 1) must judge B; then A (session 3) must judge A. By reading, red on this tip. It needs a seam that carries the session's id first.

**2. [MINOR] · `Features/Library/OpenListDrag.swift:146-158`, `Features/MCP/MCPTrailSection.swift:338-350`; `notes/TEXTKIT2_NOTES.md` §3 and §5 · The two sidebar reorders now rest wholly on a macOS behaviour that no pin holds and no re-check list names.**
- **Mechanism:** the drops stand only once the drag's session has spoken, and the payload no longer says anything. If a point release stops delivering `initial` and `active`, those rows have no target, no line and no landing. Every pin stays green, because the pins call `dragSessionUpdated` by hand.
- **Measured on 27.0.1 and recorded only in this run's notes:**
  - AppKit asks only the front drop target, even one that takes no hits.
  - SwiftUI sends one more `dropUpdated` after `performDrop`.
  - A text file arrives as plain text.
  - A payload can be kept for a row's next drag.
- The diff adds no `TK(…)` tag. `TEXTKIT2_NOTES.md` is the file re-read after every macOS update, it already holds the drag sequence, and §5 says tags added elsewhere join its table.
- **Fix:** at the closeout, one §3 entry and its §5 rows, with `pin: none` for the session's words.
- **Pin:** none applies; this is a clarity finding.

**3. [MINOR] · `notes/plans/fixes/vx-1361-drags-and-doors.md`, CLOSEOUT and LIVE STATUS; `notes/copy-pass/all-user-facing-strings.md`; `notes/SurfaceContracts.md` · The closeout and the copy list are not level with the late fixes.**
- `:297` and `:322-330`: "Known and left" omits the repeated drag that shows no line on six older surfaces (VX-1468), so the run's sentence above it claims too much. `:326` says round 3's two gaps "are being fixed".
- `:299`: the diff is now 37 product files (+1,470 −507) and 26 test files (+4,588 −114).
- `:316`: says round 3's fixes have no evidence and walk 2 has not run. It names neither walk 2's fix nor unit 2.
- `:318`: omits P-1361-L3-1 and stops at O-1361-14; there are 15.
- `:215` says the copy list is done. The late commits moved two files: 27 of 29 `ShelfViewModel.swift` entries and 15 of 16 `BookcaseStrip.swift` entries now name a wrong line (2 and 4 at `83cb5db24`, by a text match).
- `SurfaceContracts.md` says nothing of how long a card's own words stand on the Snippets line. Round 3 left this for the orchestrator (its item 3).
- **Fix:** correct in place at the closeout. No pin applies.

**4. [NIT] · `Core/Views/NoteDragToken.swift:43`, `OpenListDrag.swift:47`, `BookcaseStrip.swift:107`, `MCPTrailSection.swift:248` · Four comments state the kept payload more flatly than it was measured.**
- They say SwiftUI does not run the closure again for a row's next drag. The record says a row redrawn by a landed move does run it again, and that what decides is unproven.
- `Core/Views/DragChipCanvas.swift:115-118`, the source of two of these surfaces, still says the payload is made when the drag begins. So does `Core/Views/ReorderLineList.swift:94`, in a file this run edits. Both are knowingly left for the ticket.
- **Fix:** say it may keep the payload, give the fact one home with pointers to it, and correct those two now.

**5. [NIT] · Two small clarity points.**
- `variorumBookcaseDragBegan`, `dragBegan(_:)` and `_ = beginDrag(drag)` (`BookcaseStrip.swift:90` and `:99`, `ShelfViewModel.swift:129-134`) now run at every word of a hold, and a function that makes a token is called only for its side effect. The note's twin was renamed. Split recording from making the token.
- `Features/Pool/BlocksAreaView.swift:436` decides whether a refusal still holds by comparing its rendered sentence with `SnippetsCopy.noGroupToAddTo`. It works today, but a reworded or combined sentence would silently stop matching. Use a typed case.

### Review foci

1. **Raw ids:** clean but for the Lenses and Compare grips (VX-1354), by the three roads the closeout names. I listed every drag source and drop target in the app.
2. **Red on old:** clean by reading for the late pins. I read the product code at both pin commits:
   - the two lists' states hear only the session's end;
   - the Bookcase's session function is empty;
   - a note is read once, as its drag begins.

   Each pin therefore fails for its traced reason, not a missing symbol. The old-code hosted leg for the late fixes is still owed.
3. **Lights:** finding 1. I found no other new false light. The known ones are in the closeout, less the omission in finding 3.
4. **What a drop does:** unchanged by the late fixes. The life of a card's words is recorded as P-1361-L3-1.
5. **Raw errors:** nothing raw added. `message(for:)` and the phone are untouched.
6. **Editor seam:** clean. `BlockDecor.swift` has no TextKit 1 call, forced layout or storage write, and the editor drop pin drives all four steps.
7. **Types:** clean. `io.lduarte.variorum.note-item` matches in the token and the plist.
8. **Comments:** finding 4. The added product comments carry no dates, round or batch ids, or status words.
9. **DEBUG-only names:** none added outside their guard, by reading and by the text sweep against main. The Release build is still owed, as the record says.

### Clean bill

- **Walk 2's fix:** the hold re-reads the note at each book's row, the last read asked for wins, and a missing note is dark. Its cost is the note's own books and the wing's gatherings, each asked of one note by its key, never the corpus.
- **The light and the refusal agree for books:** wing, finished, already in, and the note cap, which both count by the same membership rule.
- **Unit 2's state rule:**
  - a word after a landed drop starts nothing;
  - another row's late word or late end does not touch the row in flight;
  - a missed end is healed by the next drag's `initial`;
  - the drop still lands on its token, whichever of drop and end comes first.
- **No wrong row from a kept payload:** this run's four tokens carry ids. `ReorderLineList`'s carries an index, but its rows are identified by that index.
- **The AI section:** only the drag state, one row modifier and comments changed. Row order, listing and the wire are untouched, and it agrees with `MCPSpec.md`.
- **Snippets' line:** a card's words draw only while a card's own act was the last. Both card menu rows go through the one door that sets that. The "no group" sentence asks the same question as the drop.
- **Overlapping imports:** each gesture's words, refusal and undo entry are its own.
- **Hosted claims checked in the result files:** round 3's window (11, 225, 700 of 702 and 36 green) and walk 2's fix (21, 229 and 700 of 702 green). Unit 2's build log says "TEST BUILD SUCCEEDED", and its core log shows 6 and 5 tests passed.
- **Hygiene:** no home path in the added lines, and no attribution trailer in the commits.

**Still owed, and the record says so:** unit 2's three hosted legs, the old-code leg for the late fixes, walks 3 and 4, the Release archive step and the whole Mac run. Walk row N5 is the only proof that a note's row speaks at a repeated drag, and U1 the same for the Open list. If either fails, that fix is incomplete.

## THE ORCHESTRATOR'S DISPOSITIONS (the standing cast: Opus reviewed, Opus built; the orchestrator arbitrates against the spec)

**The rule that shapes all five: the walks run on the build of `f59e7d79b`, and no compiled line changes after it in this run.** Every disposition below is a comment, a note or a ticket. A change of compiled code now would need a new build, its legs, a new copy for the walks and a reviewer of its own, for findings the reviewer itself ranks MINOR with a speculative trigger, and NIT.

- **1 — a finished drag's late words on the Bookcase: AGREED AS A LIMIT; THE RECORD CORRECTED NOW; THE RULE DEFERRED TO VX-1468, with a line on that ticket.** The trigger is unmeasured (no record shows `active` after a release), what a drop does is right in every case, and the reviewer's own fix is a shared rule by the session's id, whose natural time is the ticket that takes this road to six more surfaces and would also replace the `landed` flag. Said plainly, because it is not the same call as D1: for the two sidebar lists the same unmeasured premise WAS mended tonight, by one condition, before the build; the Bookcase's twin is not, because its mend is a change of the seam (it must carry the session's id) and would be new compiled code after the build the walks run on. Until VX-1468: a second drag begun within about two seconds of a cancelled one may, if a session speaks `active` after its release, show a book's row dark or judged by the first note until the second drag's next word, and a shelf's name may keep the first drag's judgement for one hover. The two lines of `walk-2-note-row-light.md` that bound the effect at one word and say nothing can tell the two apart are corrected (the session's id can).
- **2 — the sidebar's reorders rest on a macOS behaviour no pin holds: AGREED.** One entry in `notes/TEXTKIT2_NOTES.md` §3 with its §5 rows, `pin: none` for the session's words, naming the five behaviours this run measured or leans on (the front drop target alone is asked; one more `dropUpdated` after `performDrop`; a text file arrives as plain text; a payload may be kept for a row's next drag; a drag's session says `initial`, `active` and `ended` to its source), and the `TK(…)` tags at the sites that lean on them, comments only. So the list re-read after every macOS update names them.
- **3 — the closeout and the copy list: AGREED.** The plan's CLOSEOUT and LIVE STATUS are the orchestrator's and are corrected in place; the copy list's line numbers for `ShelfViewModel.swift` and `BookcaseStrip.swift`, and one sentence of `notes/SurfaceContracts.md` for how long a card's own words stand on the Snippets line (PROVISIONAL P-1361-L3-1, one pointer), are the documents session's.
- **4 — four comments too flat, and two older ones in files this run edits: AGREED, comments only.** The fact gets one home (`NoteDragToken`'s doc: SwiftUI MAY keep a row's payload for its next drag; a row redrawn by a landed move makes it again; what decides is not known) and the other sites point to it; `DragChipCanvas.swift` and `ReorderLineList.swift` say the same in one line each, leaving their behaviour for VX-1468.
- **5 — two clarity points: DEFERRED, each with its home.** Splitting the Bookcase's recording from the making of its token is part of the seam VX-1468 reworks (a line on that ticket). The typed case for the "no group" refusal is a change of how the Snippets page keeps its line, which VX-1464 already opens (a line on that ticket). Neither changes behaviour today; both would be compiled changes after the walks' build.

## THE DOCUMENTS SESSION'S RECORD

(A fresh session's. Part 1, reading and planning, 2026-12-25 03:50 to 03:58; part 2, the writing, from 04:12, at the orchestrator's word, after its hosted legs. Every time below is read from `date`.)

### LIVE STATUS

**Not done (said first):** the four closeout drafts were NOT brought level (item E): the orchestrator took it out of this session at 04:12, and a fresh session does it at the close, when the last walks and the gate have their lines. The drafts stand as they were after round 3. The app was not built, no hosted or core test was run, nothing was put on screen.

| # | Piece | State |
|---|---|---|
| A | Finding 4, comments: the fact's one home and its pointers; the fifth flat comment (A7) and the five test files' docs, at the orchestrator's yes | DONE `105f30c1b` |
| B | Finding 2: the editor notes' entry, seven rows, eleven tags; the sixth fact, at the orchestrator's yes | DONE `7a8fa77b2` |
| C | Finding 1, two lines of the walk-2 record | DONE `1541c9a61` |
| D | Finding 3, one sentence of the contract, its own commit | DONE `4df818ae9` |
| D2 | Finding 3, the copy list, written last: 61 places | DONE `df17fe75d` |
| E | The four closeout drafts | NOT DONE, on purpose (above); the plan for them stands below |
| F | The checks | DONE 04:17, below |

### AS LANDED, WHERE IT DIFFERS FROM THE TEXT BELOW

- **B has six bullets and seven rows, not five and six.** The sixth fact stands fourth: AppKit has its answer before SwiftUI runs a `dropDestination`'s action (`probes/drop-answers.swift.txt`; batch 3's record, WHAT THE PROBES ANSWERED, 2; O-1361-5 for the scope it runs outside). Its tag is on `ShelfViewModel.drop(_:onShelfName:)`, whose doc already stated it with the same pointer. It says what was read, AppKit's answer, and that the image itself was not looked at.
- **The five test docs** (`DragPayloadTests` · `OpenListDragTests` · `MCPTrailTests` · `BookcaseDropLightTests` · `BookcaseDragFaceTests`): "does not run it again" and "keeps" are now "may not run it again" and "may keep", with `NoteDragToken` named; the lines were wrapped again, and no word of an oracle's explanation went. In `DragPayloadTests` one more claim was as flat and is true now: that "the session speaks at every drag was measured" says "a session speaks at a drag whose payload was kept".
- **`MCPTrailSection.swift`:** A4's two lines and one tag line. Nothing else.
- A, C and D otherwise landed as written.

### THE CHECKS (F)

- **`Tools/comment-only --base f59e7d79b App Sources Tests Package.swift`:** "comment-only: YES — 16 changed Swift file(s), each identical with comments stripped". Eleven are the app's, five are tests.
- **The source pins, a print-only program over the working tree, 04:17** (`probes/round-4-source-pins.txt`; linked to the library of `f59e7d79b`; five small compiles at `nice -n 10`, four of them stopped by a missing helper; the count of other builds read 0 before four of the five and was not read before the third): **120 bodies of 33 suites, 1,365 questions, 0 not as asked, no window on screen.** Among them the walks over every source (`DeadVocabularyTests`, `StatusSeamVocabularyTests`, `RawErrorSweepTests`, `VocabularySweepTests`, `CopyRegisterPinTests`, `NoLiteralColourTests`, `ChromeLineLimitTests`, `AlertCancelSweepTests`, `DuplicateDoorsTests`), the left-windows scan's suite, `DragPayloadTests`' five walks, `OpenListDragFaceTests`' four, and the bodies that read the sidebar's, the AI section's and the Bookcase strip's files by name. **Not read:** `MCPIconTwinsTests` and `VX1134TagNameInkTests`, each of which needs another file's helper; the two strings the first looks for are on no added line. And nothing that makes a window or an editor.
- **`Tools/canon-size`:** "132649  total (harness limit 150000, headroom 17351)": unmoved, since no loaded file changed.
- **The copy list, by a program: only numbers differ in its 61 changed lines.** `ShelfViewModel.swift` 27 of 29 places · `BookcaseStrip.swift` 13 of 17 · `ShelfView.swift` 12 of 49 · `ImportModel.swift` 8 of 10 (a tag of B moved them) · `SidebarView.swift` 1 of 7 · none of `LibraryCatalogView.swift`'s 33 or `PoolPostsView.swift`'s 21; the other nine changed files have no place in it. 38 places whose words had left these files before this run keep their numbers, as the list's own note says.

**When the walks' rows N5 and U1 have passed, only ONE of the two 27.0 facts moves to 27.0.1.** Those rows show that a session speaks at a repeated drag: the tag on `saysNoteInFlight` (N5) and the three on `dragSessionUpdated` (`OpenListDrag.swift` by U1; `MCPTrailSection.swift` by U5 if it can be walked, `BookcaseStrip.swift` by U6 to U8), the last row of §5 and the entry's last bullet. They do not show whether a payload was kept, since the payload no longer says anything on those rows: the tag on `NoteDragToken` itself, its row and its bullet stay at 27.0 until a trace counts payloads there.

### AGREE OR DISPUTE

| Finding | | In a line |
|---|---|---|
| 1 | AGREE | Read in the SDK myself: `DragSession.id` is public, its `ID` is `Hashable` (macOS 26 on). One caution for the limit's wording: "about two seconds" rests on ONE timed end, 1.8 s after a cancelled release; the end after a landed drop was never timed |
| 2 | AGREE, with one correction of fact | Two of the five were NOT measured on 27.0.1. A payload kept, and a session's words, were traced in VX-283's windows of 2026-10-15 and 16; this Mac went to 27.0.1 on 2026-10-26 (its install history), so they were read on **27.0**. On 27.0.1 walk 2 saw a consequence of the first, with no trace beside it, and nothing has read the second. The tags say 27.0. And `pin: none` is right for three of the five only: the extra update has a pin on its consequence, and a text file's type has a real one |
| 3 | AGREE, and the copy list is wider than two files | By the list's own rule: `ShelfViewModel.swift` 27 of 29 and `BookcaseStrip.swift` 13 of 17 places, as the reviewer counted, and `ShelfView.swift` 12 of 49 and `SidebarView.swift` 1 of 7 too |
| 4 | AGREE, and a fifth comment says it as flatly | `Features/Library/SidebarView.swift:1411-1413`, the Open row's own source. Not in the finding or the brief: its text is below, at the orchestrator's yes |
| 5 | nothing here | Deferred to VX-1468 and VX-1464 |

### A — FINDING 4, THE EXACT TEXT (paths under `App/Variorum/Variorum/`; line numbers of `f59e7d79b`)

**A1, the home: `Core/Views/NoteDragToken.swift`, before `:19`** (the struct has no doc of its own today; nothing is replaced). The first line is B's tag.

```swift
/// TK(macOS 27.0; pin: none)
/// **When this is made, as any `draggable` payload in the app.** SwiftUI runs
/// `draggable`'s closure as a row's first drag begins, and may keep what it
/// made for the row's next drag and not run the closure again. A row that a
/// landed move has redrawn makes it again; what decides is not known
/// (`notes/plans/vx-1361/walk-2-note-row-light.md`). So a payload carries only
/// what stays true of the row, and whatever must be true at every drag has to
/// be said by the drag's session (`View.saysNoteInFlight`).
```

**A1b, the same file, `:41-46`.** Old:

```swift
    /// **A dragged note's row says which note it carries, while it is dragged.**
    /// By the drag's SESSION, never by the closure that makes `draggable`'s
    /// payload: SwiftUI keeps a row's payload for its next drag and does not run
    /// that closure again, while a session speaks at every drag, as it begins
    /// and all through the hold (`notes/plans/vx-1361/walk-2-note-row-light.md`).
    /// Its end says nothing: it can come after another row's drag has begun.
```
New (the tag is B's):
```swift
    /// TK(macOS 27.0; pin: none)
    /// **A dragged note's row says which note it carries, while it is dragged.**
    /// By the drag's SESSION, which speaks as a drag begins and all through the
    /// hold, never by the closure that makes the payload, which may not run
    /// (`NoteDragToken`). Its end says nothing: it can come after another row's
    /// drag has begun.
```

**A2, `Features/Library/OpenListDrag.swift:45-49`.** Old:
```swift
//  · The source's half: the row's drag SESSION says that it is in flight, at
//    every word, and its end — wherever the release fell — clears it. Never
//    the closure that makes the payload: SwiftUI keeps a row's payload for its
//    next drag and does not run that closure again
//    (`notes/plans/vx-1361/walk-2-note-row-light.md`).
```
New:
```swift
//  · The source's half: the row's drag SESSION says that it is in flight, at
//    every word, and its end — wherever the release fell — clears it. Never
//    the closure that makes the payload, which may not run (`NoteDragToken`).
```

**A3, `Features/Shelf/BookcaseStrip.swift:106-108`.** Old:
```swift
    /// A book's row and a shelf's name say through their drag's session what is
    /// dragged. The closure that makes the payload says it too, but SwiftUI
    /// keeps a payload for the same thing's next drag and does not run it again.
```
New:
```swift
    /// A book's row and a shelf's name say through their drag's session what is
    /// dragged. The closure that makes the payload says it too, but it may not
    /// run at a repeated drag (`NoteDragToken`).
```

**A4, `Features/MCP/MCPTrailSection.swift:248-249`.** Old:
```swift
    /// The payload. It says nothing of what is in flight: SwiftUI keeps it for
    /// the row's next drag (the Open list's trace).
```
New:
```swift
    /// The payload. It says nothing of what is in flight: SwiftUI may keep it
    /// for the row's next drag (`NoteDragToken`).
```

**A5, `Core/Views/DragChipCanvas.swift:114-118`.** Old:
```swift
/// **A row as a drag source whose image is a chip at the grab point** — the
/// payload made when the drag BEGINS (`draggable`'s payload is an autoclosure
/// SwiftUI runs then, never while drawing), the preview the chip on a canvas
/// centred over the row, the chip where the pointer last hovered (which is
/// where a press lands). The Bookcase's `BookDragSource` shape, generic.
```
New:
```swift
/// **A row as a drag source whose image is a chip at the grab point** — the
/// payload made when the row's first drag BEGINS (`draggable`'s payload is an
/// autoclosure SwiftUI runs then, never while drawing, and may not run at the
/// row's next drag: `NoteDragToken`), the preview the chip on a canvas centred
/// over the row, the chip where the pointer last hovered (which is where a
/// press lands). The Bookcase's `BookDragSource` shape, generic.
```

**A6, `Core/Views/ReorderLineList.swift:94-95`.** Old:
```swift
    /// A drag began on row `index` (the payload is made when a drag BEGINS —
    /// `ChipDragSource`). Returns the row's token.
```
New:
```swift
    /// A drag began on row `index`: called as the row's payload is made, so at
    /// its first drag, and it may not be at the next (`NoteDragToken`). Returns
    /// the row's token.
```

**A7, ONLY AT THE ORCHESTRATOR'S YES: `Features/Library/SidebarView.swift:1411-1413`.** Old:
```swift
        // The source's session tells the list which row is in flight, and its
        // END clears it wherever the release fell. The payload tells it
        // nothing: SwiftUI keeps it for the row's next drag.
```
New:
```swift
        // The source's session tells the list which row is in flight, and its
        // END clears it wherever the release fell. The payload tells it
        // nothing: SwiftUI may keep it for the row's next drag (`NoteDragToken`).
```

### B — FINDING 2, THE EXACT TEXT

**B1, `notes/TEXTKIT2_NOTES.md` §3, a new block after `:201`** (the last dated block, before "**Spell check / completion**"):

> **macOS 27.0.1 and 27.0 measured findings (VX-1361, the drags and doors run, 2026-12-24 and 25 — SwiftUI's drops, and the source's half of a drag. The first three were read on 27.0.1 by print-only programs, in windows never ordered in; the last two rest on VX-283's traced windows of driven drags, on 27.0, and have not been traced on 27.0.1. The record `notes/plans/fixes/vx-1361-drags-and-doors.md`; the programs `notes/plans/vx-1361/probes/`)**
> - **AppKit asks only the FRONT drop target under the pointer, and it asks one that takes no hits.** Every SwiftUI drop target is an AppKit view of its own, registered for all data whatever it takes (`swiftui-drop-views.swift.txt`). Over the real sidebar AppKit's own search named an Open row's half, an AI section row's half or the Open list's end zone, for a file and for words alike, though the halves then carried `.allowsHitTesting(false)` at rest; each answered no operation, and the column's import behind them, which takes both when it is asked itself, was never asked (`open-list-at-rest.txt`). In the app it is a file that lands nothing and says nothing: over a Bookcase book's row and over an Open row (the record's walk rows C6b and S7). **The rule:** a target that stands in front of another hands on what it does not take (`OnBoardDrop`), or does not stand while it has nothing to take (`OpenListDropInFlight`, the halves of the AI section's rows); turning its hits off takes nothing out of the way. No pin holds AppKit's side: the hosted rig finds the front target itself (`SwiftUIDropDrive.targets(in:at:)`). Re-measure at the next point release.
> - **SwiftUI sends a drop delegate one more `dropUpdated` as AppKit concludes a drop, after `performDrop`, and no `dropExited` follows** (`light-after-a-drop.swift.txt`), so a light set from an update stands after the drop. **The rule:** an update sets no light; a target puts out its own in `performDrop` and in `dropExited`. `BookcaseDropLightTests.aFileOverWhatStandsOnTheBoardIsTheBoardsImport` drives AppKit's steps to the end and asks that the outline is out: it pins the consequence, and stays green should the extra update go away. Re-measure at the next point release.
> - **A text file held over a target that takes `[.fileURL, .plainText]` comes as its CONTENT type** (a `.md` as `net.daringfireball.markdown`, a `.txt` as `public.plain-text`) **with no `public.file-url`, and the item it loads is an `NSURL`.** A picture and a folder come as file URLs, and a target that takes `[.fileURL]` alone is handed every file as one (`dropped-file-provider.swift.txt`). A door that reads plain text as data or a string gets nil: nothing imported, nothing said. **The rule:** the door asks such an item for a URL too and sends it down the file road (`ImportModel.loadPlainText`), and what lights for a text file is the light for plain text (`PlainImportDrop`). Pinned in `SidebarImportDropTests`: the type by `theColumnLightsWhileADropThereWouldImport`, the landing by `aTextFileDroppedOnTheColumnBecomesANote`. Re-measure at the next point release.
> - **SwiftUI may keep a row's `draggable` payload for the row's next drag, and then does not run the closure again.** Traced once, on 27.0: an Open row dragged again after a cancelled drag began a session and made no payload (VX-283's window U2c, G4a, `notes/plans/fixes/vx-283-sidebar-library-polish.md`). On 27.0.1 a Library row dragged again showed what follows from it, with no trace beside it (VX-1361's walk 2). The other side was traced on 27.0.1: one card of a book's page made its payload at each of four drags, there and back, each of them landing (VX-1232's W-T, `notes/plans/vx-1232-execution-plan.md`). What decides is not known; Apple's pages say nothing of when or how often the closure runs. **The rule:** a payload carries only what stays true of the row, and whatever must be true at every drag is said by the drag's session. The fact's home in the code is `NoteDragToken`'s doc, the trace `notes/plans/vx-1361/walk-2-note-row-light.md`; six older surfaces still record what is dragged in that closure (VX-1468). Re-measure at the next point release.
> - **A drag's session tells its source `initial` as it begins, `active` about every 0.35 s while it is held, and `ended` after the release** (`onDragSessionUpdated`; on 27.0, VX-283's windows U2b and U2c). In the one drag that was timed, `initial` came 15 ms after the payload and `ended` 1.8 s after a cancelled release. At the drag whose payload was kept the session was heard too, 22 updates, counted and not told apart. Not on record: the end after a landed drop, and whether an `active` ever comes after a release. **What stands on it:** the Open list's and the AI section's reorders, whose drops exist only while a session has said that a row is in flight, and the Bookcase's lights. Should a release stop sending these words, those rows take no drop and draw no line, and every pin stays green, because the pins say the words by hand. **Re-measure by hand at the next point release:** an Open row dragged out over the note's text and let go, then the same row down one (the line stands and the row moves); a Library row held twice over a book that does not have its note (outlined both times).

**B2, `notes/TEXTKIT2_NOTES.md` §5, six rows at the table's end (after `:303`):**

> | `OpenListDropInFlight` · `OnBoardDrop` header | AppKit asks only the front drop target under the pointer, one that takes no hits included, and never the one behind it | macOS 27.0.1 | none (the hosted rig finds the front target itself; the probe `notes/plans/vx-1361/probes/open-list-at-rest.txt`, re-run by hand) |
> | `OnBoardDrop.dropUpdated` | SwiftUI sends a drop delegate one more `dropUpdated` after `performDrop`, with no exit to follow | macOS 27.0.1 | `BookcaseDropLightTests.aFileOverWhatStandsOnTheBoardIsTheBoardsImport` (pins the consequence; the fact is the probe `notes/plans/vx-1361/probes/light-after-a-drop.swift.txt`, re-run by hand) |
> | `PlainImportDrop.dropEntered` | a text file held over a target that takes file URLs and plain text comes as its content type, which is plain text | macOS 27.0.1 | `SidebarImportDropTests.theColumnLightsWhileADropThereWouldImport` |
> | `ImportModel.loadPlainText` | that item carries no `public.file-url` and loads as an `NSURL` | macOS 27.0.1 | `SidebarImportDropTests.aTextFileDroppedOnTheColumnBecomesANote` (pins the consequence) |
> | `NoteDragToken` | SwiftUI may keep a row's `draggable` payload for the row's next drag and not run its closure again | macOS 27.0 | none (§3 names the two traces) |
> | `OpenListDragState.dragSessionUpdated` · `MCPTrailDragState.dragSessionUpdated` · `ShelfViewModel.dragSessionUpdated` · `View.saysNoteInFlight` | a drag's session says `initial`, `active` about every 0.35 s, and `ended` to its source | macOS 27.0 | none (the pins say the words by hand; §3 gives the two drags that re-measure it) |

**B3, the tags** (one added line each, the first of its comment block, as §5 asks; nothing replaced but where shown):

| Where | The line |
|---|---|
| `Core/Views/NoteDragToken.swift`, two | in A1 and A1b above |
| `Features/Library/OpenListDrag.swift`, before `:139` (`dragSessionUpdated`'s doc) | `    /// TK(macOS 27.0; pin: none)` |
| the same file, before `:265` (`OpenListDropInFlight`'s doc) | `/// TK(macOS 27.0.1; pin: none)` |
| `Features/MCP/MCPTrailSection.swift`, before `:334` (`dragSessionUpdated`'s doc) | `    /// TK(macOS 27.0; pin: none)` |
| `Features/Shelf/BookcaseStrip.swift`, before `:94` (`dragSessionUpdated`'s doc) | `    /// TK(macOS 27.0; pin: none)` |
| `Features/Shelf/OnBoardDrop.swift`, before `:5` (the header) | `//  TK(macOS 27.0.1; pin: none)` |
| the same file, before `:61` (in `dropUpdated`) | `        // TK(macOS 27.0.1; pin: BookcaseDropLightTests.aFileOverWhatStandsOnTheBoardIsTheBoardsImport — pins the consequence)` |
| `Features/Import/PlainImportDrop.swift`, before `:33` (in `dropEntered`), two lines | `        // TK(macOS 27.0.1; pin: SidebarImportDropTests.theColumnLightsWhileADropThereWouldImport)` · `        // A text file is plain text here: it comes as its own content type.` |
| `Features/Import/ImportModel.swift`, before `:271` (`loadPlainText`'s doc) | `    /// TK(macOS 27.0.1; pin: SidebarImportDropTests.aTextFileDroppedOnTheColumnBecomesANote — pins the consequence)` |

A site that only points to one of these (`MCPTrailRow`'s halves, `ShelfView`'s row target) gets no tag of its own: the tag stands where the fact is stated.

### C — FINDING 1, THE EXACT TEXT (`notes/plans/vx-1361/walk-2-note-row-light.md`, two lines in place)

**`:86`.** Old: "**A limit, by reading:** if one row's last `active` came after another row's drag had begun, the board would judge by the first note until the second's next word, about 0.35 s, and then read again."

New: "**A limit, by reading:** if one row's session went on saying `active` after another row's drag had begun, each such word would make the board judge by the first note until the second's next word (about 0.35 s), and so again and again until the first session ends; the one end that was timed came 1.8 s after a cancelled release, and no record shows an `active` after a release. A late word can be told from a new drag, by the session's id (`DragSession.id`); the rule by it is VX-1468's."

**`:357`, D5.** In its "What" cell, old: "for up to about 0.35 s after b's drag began, a hover that begins is judged by a, and stays so for that hover." New: "after each such word of a's, until b's next one (about 0.35 s) and for as long as a's session goes on speaking, a hover that begins is judged by a, and stays so for that hover." In its last cell, old: "none: nothing is ever cleared there, so no condition tells a late word from a new drag". New: "none in this run: nothing is ever cleared there, so what stands cannot tell a late word from a new drag; the session's id can (`DragSession.id`), and the rule by it is VX-1468's".

### D — FINDING 3, THE EXACT TEXT (`notes/SurfaceContracts.md:20`, one sentence added)

After "…a refusal stands until the next act there (PROVISIONAL P-1361-W1-1)." and before "With no group at all neither target lights…":

> What a card's own menu did there or refused (a snippet deleted, a snippet archived) is drawn on that line only while it was the page's last act: the page's next act of any kind, one that says nothing included, or leaving the page ends it (PROVISIONAL P-1361-L3-1).

Read against the code: `messageLine` draws a card's words only past `guard area.cardSpokeLast`, which only `cardActs` (the menu's two rows) sets and every other `clear()` takes back; a page opened again has a new model, whose flag is down.

### D2 — THE COPY LIST, COUNTED (03:57; a program over the list, by the list's own rule: the words' opening is on the line it names)

Changed product files since `83cb5db24`: eleven. Places in the list, places that moved, and places whose words had left the file before this run (they keep the number they were compiled with, as the list's own note says):

| File | Places | Moved | Words gone before |
|---|---|---|---|
| `ShelfViewModel.swift` | 29 | 27 | 2 |
| `BookcaseStrip.swift` | 17 | 13 | 4 |
| `ShelfView.swift` | 49 | 12 | 16 |
| `SidebarView.swift` | 7 | 1 | 1 |
| `LibraryCatalogView.swift` | 33 | 0 | 14 |
| `PoolPostsView.swift` | 21 | 0 | 1 |
| `NoteDragToken` · `SidebarLayout` · `OpenListDrag` · `MCPTrailSection` · `NoteRowDrop` | 0 | | |

Fifty-three to move today. A and B add and take lines in `ImportModel.swift` (10 places) and in `BookcaseStrip.swift`, so the list is written after them and counted again. No word changes.

### E — THE FOUR DRAFTS, WHAT CHANGES IN EACH

| Draft | What is brought level |
|---|---|
| `appspec-record-entry.md` | its head (four rounds, walk 2 driven); the Bookcase paragraph (a note's standing read as the hold reaches a row; walk 2's one row and its mechanism) and the Open list and AI section sentence (a repeated drag; O-1361-15); what was measured about drops, two facts more; the cast (walk 2's driver, walk 2's fix, unit 2's two sessions, round 4's reviewer, this session); O-1361-15; the ladder, four rounds with their counts and which commits each read, and the limit round 4 named; the evidence (round 3's four lines and walk 2's fix's three, quoted; build 17576 of `f59e7d79b`; unit 2's three lines, the old-code leg and the gate as blanks); walk 2 as driven; canon; the tickets by number |
| `master-plan-lines.md` | the closeout paragraph and the run-finals line: the same, by the same lines; the mobile check's command run again |
| `questions-bundle.md` | its head; (h) and (i) as they stand; (n) unchanged in what lights, and (5) with what unit 2 changed for a repeated drag; the tickets born, by number. P-1361-L3-1 is (i) already, with its options; read again against the contract's new sentence |
| `tickets-to-file.md` | its head: filed, VX-1452 to VX-1468; the item for VX-1468, which the draft lacks; the lines posted on VX-790, VX-1095, VX-388, VX-118, VX-1434, VX-38, VX-1464 and VX-1468, and those still owed on VX-375, VX-1339 and VX-1401 |

Her fifth answer stands as the plan quotes it; no other sentence of hers enters. Blanks ⟨…⟩: unit 2's three hosted lines, the old-code leg, the three walks owed, the gate, the Release step, the numbers of the merge.

### READ, TEXT READY, as part 1 ended; its five points are answered above (03:57)

**The files part 2 touches.** Comments only: `Core/Views/NoteDragToken.swift` · `Core/Views/DragChipCanvas.swift` · `Core/Views/ReorderLineList.swift` · `Features/Library/OpenListDrag.swift` · `Features/MCP/MCPTrailSection.swift` · `Features/Shelf/BookcaseStrip.swift` · `Features/Shelf/OnBoardDrop.swift` · `Features/Import/PlainImportDrop.swift` · `Features/Import/ImportModel.swift` · and `Features/Library/SidebarView.swift` at a yes. Documents: `notes/TEXTKIT2_NOTES.md` · `notes/plans/vx-1361/walk-2-note-row-light.md` · `notes/SurfaceContracts.md` (its own commit) · `notes/copy-pass/all-user-facing-strings.md` · the four drafts · this section · the print-only program's text under `probes/`.

**What I cannot do as the dispositions word it, and what I need:**
1. **27.0, not 27.0.1, for the kept payload and the session's words** (AGREE OR DISPUTE, 2). The text above says so. If walk rows N5 and U1 pass on this Mac before the merge, both tags and both rows move to 27.0.1, and the two bullets gain one sentence each; that is a comment and a note, and yours to ask for then.
2. **A7, yes or no:** the fifth flat comment, in `SidebarView.swift`.
3. **Six docs in five test files say it as flatly, and I leave them** (the brief keeps the tests out of my hands): `DragPayloadTests.swift:341-346` (also "the session speaks at every drag was measured") · `OpenListDragTests.swift:772-774` · `MCPTrailTests.swift:643-645` · `BookcaseDropLightTests.swift:538-540` · `BookcaseDragFaceTests.swift:144-145`. VX-1463 is the ticket for comments of that kind; or say the word and they change with A, comments only.
4. **`MCPTrailSection.swift` changes at two comments, not one:** A4, and the tag before `:334`, since finding 2 names that function. Nothing else of the file.
5. **A sixth thing measured, left out because the disposition names five:** AppKit has its answer before SwiftUI runs a `dropDestination`'s action, so the `false` an action returns reaches nobody and the image does not slide back (`probes/drop-answers.swift.txt`). Round 2 corrected seven comments to it. One bullet more, if you want it in the list that is read after every update.

## THE ORCHESTRATOR'S LINE-BY-LINE CHECK OF THE FINAL ROUND'S CHANGES (read from the diff `f59e7d79b..0128ec4df` by the orchestrator, 2026-12-25 04:19)

No later round reads these changes, so each is read here against the finding it answers.

**No compiled line changed.** `Tools/comment-only --base f59e7d79b -- App`, run by the orchestrator: "comment-only: YES — 16 changed Swift file(s), each identical with comments stripped" (eleven app files, five test files). The product stays the build of `f59e7d79b`, 17576.

**Finding 4 — the comments (`105f30c1b`).** Every added product comment line was read. The fact has one home, the doc of `NoteDragToken`: SwiftUI runs the closure as a row's first drag begins and MAY keep what it made for the row's next drag; a row a landed move has redrawn makes it again; what decides is not known; so whatever must be true at every drag is said by the drag's session. The Open list's head, the Bookcase strip, the AI section's payload, the sidebar's Open row source, `DragChipCanvas` and `ReorderLineList` each say "may" in one line and point to that home; none states it flatly any more, and the two older ones no longer say the payload is made whenever a drag begins. The five test files' docs say the same and keep their oracle explanations whole. No date, round or batch id, status word or second pointer on an added line. One change beyond the answer given, read and right: `DragPayloadTests`' doc no longer says a session's speaking at EVERY drag was measured; it says a session speaks at a drag whose payload was kept, which is what was measured.

**Finding 2 — the editor notes (`7a8fa77b2`).** One entry in `notes/TEXTKIT2_NOTES.md` §3 and seven rows in §5, in that file's form, with eleven tags at the sites that lean on each fact. Six facts, each said as far as it was measured and where: the front drop target alone is asked; one more `dropUpdated` after `performDrop`; a text file comes as its content type and loads as a URL; AppKit has its answer before a `dropDestination`'s action runs; a payload may be kept for a row's next drag; a drag's session says `initial`, `active` and `ended` to its source. The first four are tagged macOS 27.0.1 (this run's print-only programs); the last two are tagged 27.0, because their traces are VX-283's of October, before this Mac's update, and the entry says so and says what 27.0.1 has (walk 2's one sighting, untraced). `pin: none` stands only where no pin can hold the system's side; two rows name the pin that holds the consequence. **For the close:** a walk row that passes can move the session's words to 27.0.1 (N5, U1; U6 to U8 for the Bookcase's own drags); nothing in the walks can move the kept payload, since the mended rows no longer depend on it.

**Finding 1 — the record (`1541c9a61`).** The two lines of `walk-2-note-row-light.md` now say that a late word's effect is not bounded at one word (it can repeat until the first session ends; the one end that was timed came 1.8 s after a cancelled release) and that a late word CAN be told from a new drag, by the session's id; the rule is VX-1468's, on the ticket.

**Finding 3 — the closeout, the contract, the copy list.** The plan's CLOSEOUT and LIVE STATUS were corrected by the orchestrator (the counts, the state of the evidence, the calls, VX-1468 and the mend's limit under "Known and left", row 8). `notes/SurfaceContracts.md` (`4df818ae9`): one sentence added in place, in the bullet on what is dropped on Snippets: what a card's own menu did there is drawn on the page's line only while it was the page's last act; the page's next act of any kind, or leaving the page, ends it (PROVISIONAL P-1361-L3-1). It says what is built, and touches no other line. `Tools/canon-size`: "132649  total (harness limit 150000, headroom 17351)" (the contract file is not in the loaded set). The copy list (`df17fe75d`): 61 places moved in five files, numbers only.

**Finding 5 — deferred, each on its ticket:** the split of the Bookcase's recording from its token (VX-1468) and the typed case for the "no group" refusal (VX-1464); both lines posted.

**Read again over the changed comments, off screen:** 120 bodies of 33 source-reading suites, 1,365 questions, 0 not as asked (the documents session's print-only program; it did not read the build count before one of its five small compiles, and says so). `MCPIconTwinsTests` and `VX1134TagNameInkTests` were not in that program. **Owed on the stage:** one short hosted leg of the pins list on these sources.

**Not done in this round, on purpose:** the four closeout drafts; a fresh session brings them level at the close, with the last walks' and the gate's lines.
