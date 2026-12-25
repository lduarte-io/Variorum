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

(Written by the session that makes the changes above: per finding its agree or dispute in a line, what it changed and the commit; `Tools/comment-only`'s own line for the code files; the source pins read again over the changed comments.)

## THE ORCHESTRATOR'S LINE-BY-LINE CHECK OF THE FINAL ROUND'S CHANGES

(Written after the documents session: each finding against the diff that answers it, and `Tools/comment-only`'s line.)
