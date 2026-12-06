# When a tag goes away — what happens to everything that names it

*A design memo for the author, written by the VX-1278 session on 2026-12-06. Nothing here is built and nothing here is decided. It is meant to be read with the tag fold's memo (`notes/plans/vx-1151/memo-tag-fold.md`), because the fold is this same question arriving by sync.*

*How to read the "today" statements: each one was read in the code on main at `8ce29ba06`, and the file that does it is named in the trace table of `notes/plans/vx-1278/record.md`. Where something was not traced to its line, the sentence says "a reading". Nothing was run: no build, no test, no app.*

## In one paragraph

A tag has a name, and underneath it an identity the app never shows you. Notes wear the tag. Everything else that depends on it — a gathering's rule, a lane, a book's collecting rule, the tags a book puts on notes written in it — remembers the identity, not the name. When the tag goes away, the app takes it off every note and changes nothing else. Each thing that named it is left holding an identity that no longer exists: a rule term that matches nothing and reads "(deleted tag)". This was chosen on purpose in September, so that renaming a tag could never break a rule and so that undoing a delete puts everything back exactly. What it costs is what you saw at your look: a lane that stays with nothing in it, a gathering that is empty for good, a book that stops collecting without saying so — and, when the cause is a sync fold rather than your delete, rules that die for a tag that still exists. This memo lists every place a tag is named, what each does today under each way a tag can go away, and the choices. The questions for you are at the end.

## 1. The one fact under everything

**A rule remembers which tag, not what it is called.** If a gathering's rule is "walk", the gathering stores the identity of the tag that is called walk today. Rename walk to hikes and the gathering follows, because the identity did not change. Delete walk and make a new tag called walk, and the gathering does not see it: the new tag has a new identity and only shares the name.

**The standing rule** is from the books-and-gatherings design of 2026-09-30, proposed as a default and ratified by you with the rest of that list. The record's words: "Rules reference tag ids, never paths — renameTag can never break a rule; the rule's display derives from the live path. A term whose tag is deleted matches nothing and reads "(deleted tag)"; machinery never rewrites a rule." (`notes/plans/phase-13i-sitting-record-2026-09-30.md`, §19 and §24.)

It has been pushed on three times since: the lanes run's flag on 2026-12-01 (you kept the rule and asked for a warning sentence), the fold's finding on 2026-12-03 (VX-1172), and your look on 2026-12-05 ("why is the lane kept if the tag is gone ?").

**Nothing is erased.** A deleted tag stays in the library, marked deleted, with its name. So does the record of which notes wore it, marked deleted at the same instant (it leaves only if the note itself is later erased from the Trash). No door erases a tag: the Trash's "Delete Now" road does not cover tags. This matters for the choices below: what a delete does today could in principle be put back later, because the facts are still there. What is missing is a door.

## 2. The ways a tag goes away

**You delete it.** Settings ▸ Tags on the Mac, or the phone's tag list. The tag and every tag under it are marked deleted, and they come off every note and every block that wore them. Nothing else is touched. The confirm says: "Deleting “walk” takes it off every note that wears it. You can undo this with Undo Delete Tag." It says nothing about lanes, rules, gatherings or books. One undo entry puts back the tags and puts them back on the notes, exactly, as long as the app has stayed open. After you quit there is no way back (VX-238, parked for a design of its own, which this memo also serves).

**The unused sweep takes it.** "Delete N unused tags…" in Settings ▸ Tags, on the Mac only. A tag is unused when no note or block wears it or any tag under it, counting notes in the Trash that could still come back. Being named by a rule, a lane or a book does not count today. You ruled on 2026-12-05 that it should ("A tag that a lane or a rule still names doesn't count as "unused". Delete Unused Tags never offers it." — R-1233-17, VX-1277); that is not built yet. The sweep is otherwise the same delete, with one undo entry for the lot.

**Sync folds two same-named tags into one.** Two devices each make a tag called walk before they have synced, or a fresh install's starter tag meets the account's. Each device then keeps one of the two (today, whichever has the smaller random identity) and retires the other, moving the retired tag's notes onto the keeper. To the rest of the app, the retired tag is exactly a deleted tag: the same mark, nothing to tell them apart. Nobody asked for anything to go away, and a tag of that name is still there.

**A fourth, found while tracing: moving everything in a wing to another wing.** That move retires the old wing's whole set of tags. It is the one place where the app already does the careful thing: before the tags go, every rule, lane, "notes written here are tagged" list and group-by in the wing is re-pointed, by name, to the same-named tag in the destination wing. Nothing is left pointing at a tag that is gone. It is worth knowing as a precedent: the app can already carry a rule from one tag to another by name.

**What does not make a tag go away:** taking a tag off a note, renaming it, or anything an AI client can do. No AI tool deletes a tag.

## 3. Everything that can name a tag

| What | What it remembers | Where it lives |
|---|---|---|
| A note or a block wearing the tag | the tag's identity | the library, synced |
| A gathering's rule ("Gathers from: …") | identity, one per tag in the rule | the gathering, synced |
| A gathering's lanes | identity, one per tag in each lane's rule | the gathering, synced |
| A book's collecting rule ("Gathers from: …" on a book) | identity | the book, synced |
| A book's "Notes written here are tagged: …" | identity, a list | the book, synced |
| A stored group-by on an older gathering or book | identity, one tag | the book, synced |
| The Index's "group ▾" choice | identity, one tag | this Mac only, per book |
| An Arrivals row's "tagged …" reason | identity of the tag whose tagging rang it | the book's Arrivals, synced |
| Sub-tags | their parent | the library, synced |
| What an AI client can reach through a shared gathering | nothing of its own: it is whatever the gathering's rule shows at that moment | — |
| Things that go by name, never by identity: `{#walk}` typed into a new note, an imported document's tags, the tag an AI client names, a search for `#walk`, the starter tags (quicknote, the sample books') | the name | not stored; looked up each time |

That is the whole list (the inventory beside this memo, `notes/plans/vx-1278/inventory.md`, shows what was checked and found to hold no tag: lenses, the canvas, the search index, grants, settings, and every per-device preference but the Index's group choice).

The last row matters more than it looks. Everything that goes by name finds the tag called walk if one exists and **makes a new one if none does**. So after walk is deleted, typing `{#walk}` in a new note, or an AI client tagging a note "walk", quietly makes a second walk — a new identity that none of the old rules see.

## 4. What happens today, thing by thing

One thing to hold on to through this section. **The sweep only ever takes a tag that no note wears.** So at the moment it runs, no page changes: a rule that named the tag was already matching nothing. What the sweep breaks is the future — the lane, gathering or book that was waiting for its first note of that tag can now never get one. Under each heading below, "the sweep" therefore means that future loss, unless it says otherwise.

### A note or a block wearing the tag

- **You delete it.** The tag comes off. A book that had collected the note because of this tag keeps the note: a book's notes are its own once they are in, and nothing ever takes one out for losing a tag. Undo puts the tag back on exactly the notes that had it, if they still exist.
- **The sweep.** Does not apply: no note wears it.
- **The fold.** The note should end up wearing the surviving tag. The fold memo's four rare roads (VX-1178) are the cases where it loses the tag instead.

### A gathering's rule

A gathering holds no notes of its own; it shows whatever its rule matches at that moment. A term for a deleted tag matches no note. What that does depends on the shape of the rule:

| The rule | After walk is gone it shows |
|---|---|
| walk | nothing, for good |
| garden or walk | garden's notes |
| garden and walk | nothing, for good |
| garden and not walk | every garden note |
| not walk | every note in the wing |

- **You delete it.** The gathering is not deleted and its rule is not changed. Its page says "This gathering shows no notes yet." Its settings read "Gathers from: (deleted tag)" — the name is not shown there, although the library still knows it. Its "+ new note" is greyed with "Its rule needs #walk, which no longer exists." Undo brings it all back to life with no further step, because the rule was never touched.
- **A rule with "not".** This is the case the ticket asked about: does "todo and not done" start showing done notes when done is deleted? Yes, at once — every todo note shows, because nothing is "done" any more. After your own delete that is at least consistent: you took done off every note. It is the fold where it is wrong (below).
- **The sweep.** A gathering made for a tag you have not used yet is left with a rule that can never match, and nothing tells you. The sweep's sheet names lanes that use a checked tag; it does not look at gatherings' rules, books' rules or "notes written here are tagged" lists.
- **The fold.** If the gathering's rule names the copy that was retired, the gathering goes dead on every device — while a tag of that name exists and notes wear it. With "not" it is worse than dead: "todo and not done" starts showing notes that do wear the surviving done, because the rule is excluding a tag nobody wears. Only the starter gatherings the app itself makes (Quicknotes and the like) are repaired after a fold today. This is VX-1172, confirmed by a test that is kept as a known failure.

### A lane in a gathering

A lane is a small rule of its own; a note files under the first lane, in order, whose rule it matches. So everything in the table above applies to a lane's rule too, with two additions.

- **You delete it.** The lane stays. If you never named it and its rule is exactly the one tag, its heading reads "(deleted tag)"; if you named it, it keeps your name and simply stays empty. Nothing can be filed in it again: a drag into it is refused ("walk needs #walk, which no longer exists."), and its "+" is greyed with the same reason. Its notes are not lost: they fall through to the next lane they match, or to "unfiled". The ways back are Undo Delete Tag, Edit Rule… on the lane, or Remove Lane.
- **A lane whose rule says "not".** A lane "not walk" matches every note once walk is gone. Because the first matching lane wins, such a lane swallows every note that reaches it, and the lanes after it go empty.
- **An unnamed lane with a longer rule** takes its heading from the first tag in its rule that still exists. A lane "walk or hike" that read "walk" will read "hike" after walk is deleted.
- **The sweep.** This is the case you saw at step 10: the sheet says "Also named by the lane “walk” in “outdoors” — the lane will stay, empty." Your ruling R-1233-17 ends it for the sweep once VX-1277 is built.
- **The fold.** As for a gathering's rule: the lane goes dead and its notes fall out of it, though they still wear a tag of that name.

### A book's collecting rule

A book that collects by a rule listens for one thing: a tag being put on a note. When that happens it checks its rule and either seats the note or rings Arrivals.

- **You delete it.** The book keeps every note it has. It stops hearing that tag, since the tag can no longer be put on anything. If the deleted tag was the whole rule, the book has silently stopped collecting; its settings read "Gathers from: (deleted tag)" and still describe it as collecting. Nothing is rung, nothing is said.
- **A rule with "not".** Nothing happens at the delete, because deleting a tag is not a tagging. But the next time the book catches up — after you reopen it, un-archive it, put it back from the Trash, or edit its rule — it checks every note in the wing against the rule, and "todo and not done" now matches notes it used to hold out. They ring at Arrivals, where you can dismiss them. (This sits beside R-1236-27: a rule's "not" is checked when a tag is put on, never when one comes off.)
- **The sweep.** A book whose rule names a tag no note wears yet stops being able to collect.
- **The fold.** The book stops hearing the surviving tag: a note tagged walk on any device no longer reaches a book whose rule names the retired walk.

### "Notes written here are tagged: …"

- **You delete it.** A note written in the book, or added to it by hand, is no longer given that tag. No message. The rule editor shows the entry as "(deleted tag)". Then one more thing happens that is easy to miss: **the next time that sheet is saved, for any reason, the dead entry is dropped for good.** After that, Undo Delete Tag brings the tag back but the book no longer names it.
- **The sweep.** A new book set to tag its notes "poems", before any note wears poems, has an unused tag by today's definition. The sweep offers it; deleting it turns the book's tagging off.
- **The fold.** The book stops tagging its new notes, though the tag exists.

### Group-by

Two different things. An older gathering or book can carry a stored group-by tag (no door sets one today; the Index's control replaced it). And the Index's "group ▾" control remembers, on this Mac only, which tag family you chose for each book.

- **Any of the three ways.** The headings go and the notes show in one flat run. Nothing is said. Undo brings the headings back. The Index's remembered choice is on one Mac and never syncs, so after a fold nothing that travels by sync can repair it.

### An Arrivals row

A row that is waiting because the note was tagged says "Tagged #walk". After the tag is gone it says "Tagged". The row itself is unaffected.

### Sub-tags

Deleting a tag deletes every tag under it, and the confirm says how many. Each of them comes off its notes, and each rule, lane or book that named one of them is left as described above. A rule that names a parent matches notes wearing any tag under it, so deleting one child only removes that child's notes from the parent's gathering; the rule stays alive.

Under a fold only the one retired tag is marked; any tags under it are left with a parent that is gone (a reading: nothing was found that re-parents them, and VX-391 records a neighbouring problem).

### The same name again

You delete walk, and later a tag called walk exists again — you made it in Settings, typed `{#walk}`, imported a document that carries it, or an AI client tagged a note "walk". It is a new tag. Notes tagged from now on wear the new one; every rule, lane and book from before still names the old one and stays dead. The Bookcase can then show a gathering you called "walks" that is empty while the Library is full of notes tagged walk, and the only cue is "(deleted tag)" in its settings.

Two further facts. Undo Delete Tag refuses while a live tag has the same name ("A tag named “walk” already exists — rename it, then try again."). And under sync, a note tagged with the old walk on a device that had not yet heard of the delete is moved onto the new walk when it arrives, if a new walk exists by then; if none does, that tagging is lost with the tag.

### Undo, and its limits

One entry, "Delete Tag" (or "Delete Unused Tags"). It lives in the app's memory for the session: quit, and it is gone. It exists only on the device that did the delete. It puts back the tags and their place on notes that still exist; because rules were never rewritten, everything that named them works again untouched. It seats no note and rings no Arrivals. The fold has no undo at all.

### Two devices

- **One device deletes walk while another, offline, tags a note walk.** When they meet, the tagging dies with the tag, silently. If that tagging had brought the note into a book on the second device, the note stays in the book.
- **One device deletes walk while another, offline, builds a lane or a rule on it.** The lane or rule arrives naming a deleted tag and is dead on every device from then on.
- **One device deletes walk; another has an older build.** Whatever the delete does, it does on the device that deletes. Anything a newer build adds to the delete does not happen when an older build, or the phone before its next install, is the one deleting.

### An AI client

No tool deletes a tag, and none lists the tags. A client names a tag by its name and the app finds it or makes it — so a client that tags a note "walk" after walk was deleted makes the second walk described above. A client reading a rule sees a deleted tag's term as an empty value, with no name, and the app refuses that value if the client sends the rule back unchanged. A book's "notes written here are tagged" list simply leaves the deleted tag out. And because a shared gathering reaches exactly what its rule shows, **anything that changes what a rule shows changes what a client can read**: when "project and not private-draft" loses its "not" to a fold, a client with that gathering shared can read notes the rule was holding back. The Private mark is separate and is not affected by any of this.

### The phone

The phone's tag list deletes with the same confirm and the same result. It has no "Delete unused tags". It has no rule editor, no lanes settings and no book-settings rule sentence, so on the phone a gathering whose tag died is simply empty, a dead lane is simply absent, and there is nothing to fix it with. Its undo for the delete is in a note's ⋯ sheet, not on the tag list (a reading; VM-101 is the ticket for an undo there).
