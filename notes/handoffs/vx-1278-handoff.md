# VX-1278 handoff — the tag-delete design memo is written

**The memo: `notes/plans/vx-1278/memo-tag-delete.md`**

Read it beside the tag fold's memo, `notes/plans/vx-1151/memo-tag-fold.md`. Nothing in the app, the tests or canon changed, and nothing was decided. The design sitting is yours to start.

## Your checklist

1. **Read the memo.** It is long because the list is long; sections 1 to 4 are what happens today, section 5 the choices, section 7 how it meets the fold, section 9 the ten questions.
2. **Start the design sitting when you are ready**, for this memo and the fold's together. A message you can paste into a fresh session is at the foot of this file; change it as you like.
3. **Two small tickets were filed** (below). Neither needs you.
4. **The other small things the memo found** have no ticket, because your answers settle each of them one way or the other. They are listed below so none is lost.

## What the memo found, in six lines

- A rule remembers which tag, not what it is called. So a deleted tag's rules stay pointing at nothing, and a new tag of the same name does not reconnect them.
- **"Not" is the surprising case.** A term for a deleted tag matches no note, so "not" over it matches every note. "todo and not done" shows every todo note once done is gone. After your own delete that is consistent. After a sync fold it is wrong: notes still wear the surviving tag and the rule has stopped excluding them. A gathering shared with an AI client reaches whatever its rule shows, so its reach widens with it.
- **Nothing tells a fold from your delete today.** A tag sync retired and a tag you deleted carry the same mark. Anything you choose for "deleted on purpose" needs the two told apart. The fold memo's choice A does exactly that.
- **Nothing is erased.** A deleted tag, its name and the record of which notes wore it all stay in the library. A way to put a tag back after the session (VX-238) is possible, and it would move no note between books.
- **Quicknotes can be broken for good** by deleting the quicknote tag: the next quick note makes a new tag of that name, and the gathering never sees it.
- **The app already carries rules from one tag to another by name in one place:** moving everything in a wing to another wing. That is a fourth way a tag goes away, and the only one that leaves nothing behind.

## The questions, in the memo's order

1. When you delete a tag on purpose and things still name it: leave them and say so, clean up, stop, or show a list?
2. For a fold: is the bar that nothing which named the retired copy changes what it shows?
3. Do you want a way to put a deleted tag back after the session?
4. A gathering whose whole rule is the deleted tag: Trash, stay, or ask?
5. A rule that needed the deleted tag together with another: removed, or widened to the other tag?
6. The same name again: does what named the old tag attach to the new one?
7. The sweep: what counts as "still names"?
8. The phone: does its delete do what the Mac's does?
9. Does deleting a tag stay yours alone, never an AI client's?
10. Should a deleted tag's term show the name it had?

Each has my lean in the memo, marked as mine.

## Small things found, with no ticket (your answers settle them)

- The collect door's refusal tells you to recreate the tag in Settings ▸ Tags; recreating it makes a different tag and the refusal stays. The phone says the same sentence.
- The quicknote tag can be deleted, by hand or by the sweep, and Quicknotes then never shows another quick note. The classics tag and the sample books' tags look to be in the same position (a reading).
- Saving the rule editor for any reason drops a deleted tag from "Notes written here are tagged", so a later Undo Delete Tag does not bring that back.
- An AI client cannot send back a rule or a set of lanes it has just read if one term is a deleted tag.
- The Bookcase row for a gathering leaves a deleted tag out of its tags, so a gathering whose only tag died shows none.
- The single delete's confirm says nothing about lanes, rules, gatherings or books (the line you saw is on the sweep's sheet only).
- A tag that sync retired in a fold leaves any tags under it with a parent that is gone (a reading; VX-391 is a neighbouring ticket).

## What to trust, and what not

- Every "today" statement in the memo was read in the code on main at `8ce29ba06`. The trace table in `notes/plans/vx-1278/record.md` names the file for each.
- **Nothing was run**: no build, no test, no app, on either Mac or the phone. The behaviours are read from the code, not watched.
- Sentences marked "a reading" were not traced to their line: whether the phone's tag list offers the undo without opening a note; the classics and sample-book tags; a retired tag's sub-tags after a fold.
- One Opus reader built the inventory beside the memo (`notes/plans/vx-1278/inventory.md`). I re-read in the code every item the memo relies on. Its list of tests (its section H) I did not re-open.
- The "not" behaviour is pinned by a test only in the small pure rule; nothing pins it where a gathering is assembled, where a book catches up, or where a shared gathering's reach is worked out.

## The closeout's lines

- **Canon:** unchanged. `Tools/canon-size`: 126,529 / 150,000, no crossing.
- **Mobile parity:** nothing mobile-visible.
- **Rulings reconciled:** none were made here. The standing ones the memo meets are named in it: the September rule that nothing rewrites a rule, R-1233-17 (VX-1277), R-1236-27, your October words on VX-238, and the fold being its own run (R-1151-9).
- **The board:** VX-1278 is Done with the merge. A comment pointing at the memo is on VX-1186 (the fold's umbrella), VX-238 (the way back), VX-1277 (the sweep) and VX-1172 (the fold's dead terms).

## Tickets filed

Tickets filed:
- [ ] VX-1294 (Low, Bug, Todo, 1.7): binding a gathering whose unnamed lane has lost its tag makes a chapter named "(deleted tag)".
- [ ] VX-1295 (Low, Bug, Todo, 1.7): a rule made only of deleted tags still promises "new matches keep joining" when bound or spawned, and reads as collecting to an AI client.

Both sit under the lanes and tags polish round (VX-1232), which runs after the fold. Both were read in the code, not run, so each carries the Suspected label. Both carry the `1.7` label, at your word after the handoff (2026-12-06): "seat those tickets in pre 1.7".

## A message for the design sitting (paste into a fresh session, and change what you like)

> /architect-phase VX-1186
>
> The design sitting for the tag fold and for what happens when a tag is deleted, together. Read first: `notes/plans/vx-1278/memo-tag-delete.md` and `notes/plans/vx-1151/memo-tag-fold.md`, both whole; `notes/plans/vx-1278/record.md`'s FOR A LATER READER; SyncSpec in full. This is a sitting, not a build: no plan and no reviewers until I have ruled. Bring me the questions three at a time, the context written inside each one, the most important first, and stop after each round until I say ready. Start with the tag-delete memo's question 1 and the fold memo's choice between A, B, C and D, because the others lean on those two. Record my answers in my words.
