# VX-1334 handoff — a change made right after a lost upload reply is kept (2026-12-25)

**State: DRAFT, written before the merge gate. The fix is built, reviewed in five rounds and shown on the real server; the gate's three runs are PENDING and their lines go in below when they have run.** The record is `notes/plans/fixes/vx-1334-lost-reply-change.md`, FOR A LATER READER at its top.

**What "fixed" does not cover, first:** when ANOTHER device changed the same thing in the gap, that device's version still wins whole and your later change is dropped without a word, today and after this fix. That is VX-1279, which stays open.

## Your checklist

What changed for you: a device sends a change to the server, the server takes it, and the reply is lost on the way back (a tunnel, a sleeping laptop). If you then changed the same thing again before the next sync (a title, a tag's colour, a lock, a setting, more words in the same take), the next sync used to put your FIRST version back and drop the second, saying nothing. Now the second stands on both devices. Nothing you see in the app changes otherwise, and nothing was deployed: there is no server change.

1. **Two questions wait for you; neither holds the merge.** Both are on your questions page with examples, and in the record's section 4. They are built on the answers I recommend and marked provisional, and they belong to the sync session you said you want to have.
   - **A note or a book you delete and put back right after a lost reply** goes back to the Trash at the next sync, as it does in 1.7; one more Put back returns it (with one rare two-device exception, which your page describes). Should the put-back stand instead? I recommend yes, built together with the repair for VX-1407, so that neither answer loses words. Under it sits one more case: put back and deleted again, your second delete stands.
   - **A single paragraph you delete and put back right after a lost reply** stays put back, as built. The cost is VX-1436, a rare two-device order in which the other device's unsent typing in that paragraph is overwritten. 1.7 already does this whenever the reply is heard.
2. **Your ruling on a tag, as shipped** (2026-12-24: "The recommendation looks like it's now b, to wait. I also think that losing a tag is not the end of the world, it's not as bad as the actual text loss class of bug."). Delete a tag, lose that reply, press undo: at the next sync the tag is deleted again, as in 1.7, and there is no way back for a tag. On this fix the act also ends in half: the lane and the tagging-list entry your undo restored stay, while the tag is gone and a gathering whose rule named it is back in the Trash. No words are involved. It is held as a known failure on VX-1440 for your sync session.
3. **A decision made for you: the last tidy-up of code comments was kept small.** The usual last step before a merge rewrites the comments of every file a fix touched. Here that came back as about 4,700 changed lines in 22 files, most of them comments this fix neither wrote nor made untrue, every database migration's among them. No review round reads that step, so I kept only what this fix owes: its own comments cleaned up and the sentences it made untrue corrected (246 lines, read whole; a tool confirms only comments changed). Every other comment is back as it was. **The way back:** the larger rewrite is kept in the branch's history (commits `5575e7b55` to `712e4a52b`) and has its own ticket, PENDING(ticket), to be done with a review of its own; say so if you would rather have had it merged with this fix.
4. **My recommendation about releasing: do not put this fix in a release before VX-1407's repair and VX-1436's fix, unless you accept three rare cases meanwhile.** After a lost reply the app now does what it already does when the reply is heard. The reply-heard road has three rare holes, each needing a second device that syncs inside the gap (VX-1407, VX-1436, VX-1437), and the old lost-reply road happened to shield them. This fix creates none of them and can newly reach them. The release is yours either way.
5. **Older builds and a library this fix has opened.** The fix adds one small table that stays on the device. As with every such change, a library opened once by a build with this fix is refused by an older build afterwards. Devices on 1.7 and devices with the fix sync with each other as before.
6. **One thing no test can show** (a notice): how the real server writes back a number with a fraction. Only a Canvas position carries one, and Canvas is not in the released app. Everything else a note is made of was read back from the real server and compared equal.
7. **Tickets that need your call:** VX-1440 (item 1's first question and item 2) and VX-1436 (item 1's second question), both in Needs Lillian. VX-1407 already waits for you with the delete rule (VX-1443).

## What the run did

- **The bug was wider than the ticket.** Not only a new tag's colour: any detail of any row, after any upload whose reply was lost. Shown first by failing tests on two test devices with the app's own sync engine and a server stand-in that can lose a reply.
- **The rule you chose** (2026-12-24, by choosing the option "Remember what was sent"): before each upload the device notes a check value for every row it sends; a row coming back that is this device's own earlier sending never replaces a later change; anything else is handled as before. It needs one device-only table (`sync_sent`, local migration `v1_41`) and no server change.
- **Reviews.** A cold read of the design before anything was built (4 major findings, all taken). Then five review rounds of the built fix, the most the standing rule allows. Round 1 found a regression of the first build (a redone divide lost its second half) and it was fixed. Rounds 2 to 5 found no fault in the rule for one row; each found one more consequence of where "as today" was kept or dropped, and each is held by a test under a ticket and was put to you. No sixth round ran, by your ruling.
- **On the real server.** One ordinary sync round on a test account: 33 rows the test app had sent came back and every one compared equal ("first-run-walk PASSED for 'std'"; 0 differed on each of the app's 13 comparison lines).
- **The merge gate.** PENDING(gate): the whole phone target, the whole Mac target with the test app in front in four parts and the normal-host pass beside it, the whole core package. Each run's own line goes here, with the known failures this fix added named by ticket: 116 in the core (VX-1440 80, VX-1436 14, VX-1437 8, VX-1407 14).
- **Not done here, on purpose:** the rule for two devices changing one row (VX-1279); anything from the sync design review (VX-1443); the repair for an emptied note (VX-1431). You paused those for your sync session.

## Your rulings, against what shipped

- **R-1334-1, the rule.** Its words: a row "identical to one this device sent is its own upload and never replaces your later change. Anything else is handled exactly as today." Shipped for every kind of row, with these edges, each written in `notes/SyncSpec.md` §6 and held by a test:
  - "Identical" is asked more strictly than the words say: the row must also sit exactly one version above the one the device holds, so a change another device made and unmade is never taken for the device's own.
  - "Never replaces your later change" has one built-in exception, provisional: your own delete of a note, a book or a tag meeting your later put-back still wins, as in 1.7 (items 1 and 2; VX-1440).
  - One case cannot be told apart and is accepted: the device's sending never arrived and another device wrote the very same content as the very next version. The device then keeps its later change.
  - One corner of the tag fold is accepted: after a stalled download, a tag you had put back can end folded into the other device's tag of the same name, its uses kept under that one (VX-1440).
- **R-1334-2, no riders.** None was built. The narrowed comment pass (item 3) follows from it.
- **R-1334-3, the tag.** As built: no rule for a tag's undo, no sixth round (item 2).

`Tools/canon-size`: PENDING(canon-size at the merge moment; before it: "133204  total (harness limit 150000, headroom 16796)").

MOBILE PARITY: nothing mobile-visible, and nothing owed. The rule lives in the shared core's sync engine, so the phone keeps a later change the same way from its next build, and its library takes the same device-only table. No phone face changed.

## Tickets filed by this run

Tickets filed:
- PENDING(the list, in priority order, each checked on the board at the closeout: VX-1407, VX-1436, VX-1440, VX-1437, the comment sweep's ticket).
