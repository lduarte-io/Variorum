# When a tag goes away — what happens to everything that names it

*A design memo for the author, written by the VX-1278 session on 2026-12-06. Nothing here is built and nothing here is decided. It is meant to be read with the tag fold's memo (`notes/plans/vx-1151/memo-tag-fold.md`), because the fold is this same question arriving by sync.*

*How to read the "today" statements: each one was read in the code on main at `8ce29ba06`, and the file that does it is named in the trace table of `notes/plans/vx-1278/record.md`. Where something was not traced to its line, the sentence says "a reading". Nothing was run: no build, no test, no app.*

## In one paragraph

A tag has a name, and underneath it an identity the app never shows you. Notes wear the tag. Everything else that depends on it — a gathering's rule, a lane, a book's collecting rule, the tags a book puts on notes written in it — remembers the identity, not the name. When the tag goes away, the app takes it off every note and changes nothing else. Each thing that named it is left holding an identity that no longer exists: a rule term that matches nothing and reads "(deleted tag)". This was chosen on purpose in September, so that renaming a tag could never break a rule and so that undoing a delete puts everything back exactly. What it costs is what you saw at your look: a lane that stays with nothing in it, a gathering that is empty for good, a book that stops collecting without saying so — and, when the cause is a sync fold rather than your delete, rules that die for a tag that still exists. This memo lists every place a tag is named, what each does today under each way a tag can go away, and the choices. The questions for you are at the end.

## 1. The one fact under everything

**A rule remembers which tag, not what it is called.** If a gathering's rule is "walk", the gathering stores the identity of the tag that is called walk today. Rename walk to hikes and the gathering follows, because the identity did not change. Delete walk and make a new tag called walk, and the gathering does not see it: the new tag has a new identity and only shares the name.

**The standing rule** is from the books-and-gatherings design of 2026-09-30, proposed as a default and ratified by you with the rest of that list. The record's words: "Rules reference TAG IDs, never paths — `renameTag` can never break a rule; the rule's display derives from the live path. A term whose tag is deleted matches nothing and reads "(deleted tag)"; machinery never rewrites a rule." (`notes/plans/phase-13i-sitting-record-2026-09-30.md`, §19 and §24.)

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

The last row matters more than it looks. Everything in it that writes — a typed token, an import, an AI client's tagging, the quick note — finds the tag called walk if one exists and **makes a new one if none does** (a search just finds nothing). So after walk is deleted, typing `{#walk}` in a new note, or an AI client tagging a note "walk", makes a second walk without a word — a new identity that none of the old rules see.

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

- **You delete it.** The gathering is not deleted and its rule is not changed. Its page says "This gathering shows no notes yet." Its settings read "Gathers from: (deleted tag)" — the name is not shown there, although the library still knows it. On the Bookcase its row simply stops listing that tag. Its "+ new note" is greyed with "Its rule needs #walk, which no longer exists." Undo brings it all back to life with no further step, because the rule was never touched.
- **Quicknotes is such a gathering.** Its rule is the tag quicknote, and nothing stops you deleting that tag. If you do, the next quick note makes a new tag called quicknote and wears it, and the Quicknotes gathering — still naming the old one — never shows a quick note again.
- **A rule with "not".** This is the case the ticket asked about: does "todo and not done" start showing done notes when done is deleted? Yes, at once — every todo note shows, because nothing is "done" any more. After your own delete that is at least consistent: you took done off every note. It is the fold where it is wrong (below).
- **The sweep.** A gathering made for a tag you have not used yet is left with a rule that can never match, and nothing tells you. The sweep's sheet names lanes that use a checked tag; it does not look at gatherings' rules, books' rules or "notes written here are tagged" lists.
- **The fold.** If the gathering's rule names the copy that was retired, the gathering goes dead on every device — while a tag of that name exists and notes wear it. With "not" it is worse than dead: "todo and not done" starts showing notes that do wear the surviving done, because the rule is excluding a tag nobody wears. The one repair that exists is narrow: when two untouched copies of a starter gathering meet (a fresh install's and the account's), the kept copy's rule is moved to the living tag of that name. Nothing else is repaired. This is VX-1172, confirmed by a test that is kept as a known failure.

### A lane in a gathering

A lane is a small rule of its own; a note files under the first lane, in order, whose rule it matches. So everything in the table above applies to a lane's rule too, with a few additions.

- **You delete it.** The lane stays. If you never named it and its rule is exactly the one tag, its heading reads "(deleted tag)"; if you named it, it keeps your name and simply stays empty. Nothing can be filed in it again: a drag into it is refused ("‹lane› needs #walk, which no longer exists."), and its "+" is greyed for the same reason. Its notes are not lost: they fall through to the next lane they match, or to "unfiled". The ways back are Undo Delete Tag, Edit Rule… on the lane, or Remove Lane.
- **A lane whose rule says "not".** A lane "not walk" matches every note once walk is gone. Because the first matching lane wins, such a lane swallows every note that reaches it, and the lanes after it go empty.
- **An unnamed lane with a longer rule** takes its heading from the first tag in its rule that still exists. A lane "walk or hike" that read "walk" will read "hike" after walk is deleted.
- **The sweep.** This is step 10 of your look. The sheet's line for it reads "Also named by the lane “walk” in “outdoors” — the lane will stay, empty." Your ruling R-1233-17 ends it for the sweep once VX-1277 is built.
- **Binding into a book.** Bind a gathering whose unnamed lane has lost its tag, and the book gets a chapter that is really named "(deleted tag)".
- **The fold.** As for a gathering's rule: the lane goes dead and its notes fall out of it, though they still wear a tag of that name.

### A book's collecting rule

A book that collects by a rule listens for one thing: a tag being put on a note. When that happens it checks its rule and either seats the note or rings Arrivals.

- **You delete it.** The book keeps every note it has. It stops hearing that tag, since the tag can no longer be put on anything. If the deleted tag was the whole rule, the book has silently stopped collecting; its settings read "Gathers from: (deleted tag)". Nothing is rung and nothing is said, and two places still say the opposite: binding or spawning a book from such a rule promises that "new matches keep joining", and an AI client reading the book is told it is collecting.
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

No tool deletes a tag, and none lists the tags. When a client takes a tag off a note and nothing it can see wears that tag any more, the app tells it so, so that it can suggest the delete to you; that check looks at notes only, as the sweep does. A client names a tag by its name and the app finds it or makes it — so a client that tags a note "walk" after walk was deleted makes the second walk described above. A client reading a rule sees a deleted tag's term as an empty value, with no name, and the app refuses that value if the client sends the rule back unchanged. A book's "notes written here are tagged" list simply leaves the deleted tag out. And because a shared gathering reaches exactly what its rule shows, **anything that changes what a rule shows changes what a client can read**: when "project and not private-draft" loses its "not" to a fold, a client with that gathering shared can read notes the rule was holding back. The Private mark is separate and is not affected by any of this.

### The phone

The phone's tag list deletes with the same confirm and the same result. It has no "Delete unused tags". It lists a gathering's tags on its row, but it has no rule editor and no lanes settings, so on the phone a gathering whose tag died is simply empty, a dead lane is simply absent, and there is nothing to fix either with. Its undo for the delete is in a note's ⋯ sheet; whether the tag list itself offers it was not traced (VM-101 is the ticket for an undo there).

## 5. The choices

These are not six rival plans. They answer different parts of the question and several can hold at once — you have already chosen the fourth one for the sweep. For each: what it is, then what it would do to the phone, to sync, to undo and to an AI client.

### Leave it, and say so

Today's rule, made honest. Nothing rewrites a rule. The delete's confirm names what depends on the tag ("Also named by the lane “walk” in “outdoors”, the gathering “walks”, and the book “Field notes”, which collects by it."). Wherever a deleted tag's term shows, it shows the name it had — "#walk (deleted)" — instead of "(deleted tag)". A lane or gathering left empty this way says why on its own page.

- **Phone.** The confirm's sentences are shared, so the phone says the same. It has nowhere to repair a rule, so it can only tell you.
- **Sync.** Nothing new travels. Every device reads the same rows the same way.
- **Undo.** Exactly as today, and complete, because nothing else was changed. A later "put back a deleted tag" door would be complete for the same reason.
- **AI client.** It can be told the term's old name. Nothing else changes.
- **Cost.** The leftovers stay until you clear them by hand, one place at a time. This is what you have pushed on three times.

### Clean up as part of the delete

Your leaning at the look. In the same act, the delete edits everything in the wing that names the tag: it takes the tag out of "notes written here are tagged" lists, clears a group-by, and rewrites or removes the rules and lanes (how, exactly, is questions 4 and 5). The confirm says what will change, and one undo puts all of it back.

- **Phone.** The delete lives in the code both apps share, so the phone would clean up too — once it has that build. Until then a delete made on the phone leaves dead terms behind, and they sync to the Mac. The phone's confirm would be naming lanes and rules the phone has no screens for.
- **Sync.** One delete becomes many changed rows, one for each gathering and book it touched. They travel as ordinary changes. Two things follow from SyncSpec. First, a gathering's lanes travel as one value and the later edit wins whole, so a lane edit made on another device at about the same time can be lost to the cleanup, or the cleanup to it. Second, cleanup happens only where the delete happens: a lane built on walk on a device that was offline arrives afterwards and is dead on arrival. So dead terms still occur under this choice, and the app still needs a reading for them. Cleanup must also never be set off by a tag's deletion *arriving* by sync, because a device cannot tell your delete from a fold today (section 7).
- **Undo.** The one entry grows. It must remember how every rule, lane list, tagging list and group-by stood before, and put back any gathering it removed. The app has this pattern already for an AI client's rule edits: the undo restores a value only if it still reads as the act left it. After the session nothing remembers how the rules stood, so a later "put back a deleted tag" door would return the tag and its place on notes, not the lanes and rules — unless the delete keeps a record of what it changed.
- **AI client.** Clean rules to read, no empty values. If a tag-delete tool were ever added, this would make it a much larger act than it looks. And any rewrite that makes a rule match more makes a client with that gathering shared able to read more (question 5).
- **Cost.** The largest build, and the September rule's opposite: the app begins rewriting rules, inside the one act that has no way back after the session.

### Ask at the door

Before deleting, a sheet lists each thing that names the tag and what will happen to it, perhaps with a choice per item (remove this lane, keep that gathering). It is one of the other choices underneath, with your eyes on it. When nothing names the tag — the usual case — the door is today's two sentences.

- **Phone.** Needs its own sheet, or applies the default answer and says so.
- **Sync, undo.** As the choice underneath.
- **AI client.** Nothing.
- **Cost.** A heavier door for a rare act, and a second design for the phone.

### Refuse while something names it

"walk is named by the lane “walk” in “outdoors” and the gathering “walks”. Remove it there first." This is what R-1233-17 does for the sweep, by never offering such a tag. For the single delete you said the opposite in the same ruling: "Deleting that one tag on purpose still works, with today's warning."

- **Phone.** It can say the sentence but gives you no way to act on it, so a tag that is named anywhere could not be deleted from the phone.
- **Sync.** Nothing new travels. A tag can still die under a rule through a fold or an offline race.
- **Undo.** Nothing to undo.
- **AI client.** Nothing.
- **Cost.** A tag used in five places takes five visits. The smallest build and the safest.

### Follow the name

A term whose tag is gone is read as the living tag of the same name in the same wing, when there is one. Nothing stored changes. It would heal the fold's dead rules without waiting for anything else; it would make a re-made walk light the old lane up again; it would fix Quicknotes; and it would make true a sentence the app already says ("…recreate it (Settings → Tags) first", on the collect door, which today is false). The app already does this in three narrow places: the whole-wing move, a tagging that arrives late under a retired duplicate, and the starter gatherings after a fold.

- **Phone.** Reads the same way: the reading lives in the shared code.
- **Sync.** Nothing travels. Every device works out the same answer from the same rows.
- **Undo.** Unaffected.
- **AI client.** Sees a live term with its name.
- **Cost.** Two things. "Deleted" stops being final for rules: make a tag called walk a year later — or let an AI client, or a typed `{#walk}`, make one — and an old dead lane comes back to life. And it follows the name the tag had when it went: rename the surviving walk to hikes and the term goes dead again, which is the very break identities were chosen to prevent. The fold memo's choice A (a retired tag records which tag it was folded into) follows the identity instead and has neither weakness, but covers only folds.

### A way back after the session

VX-238, parked on 2026-10-13 for a design memo: a list of deleted tags with Put back. It is possible because nothing is erased, and the undo's own machinery would do the work.

Your doubt then: "what if a note has been tagged and is now owned by its new tag, and the old tag was also the tag on an owned book? what are all the interactions of bringing back a tag?" What today's undo does answers most of it. Bringing a tag back puts it on the notes that had it and still exist. It is not a tagging: no book hears it, nothing is seated, nothing rings at Arrivals, and a note that has left a book stays out of it. So it never moves a note between books and never touches ownership. What it does do: every rule that named the tag matches again, so gatherings show those notes again at once and books hear the tag again from then on. If a tag of the same name was made in the meantime, it refuses until one of the two is renamed.

- **Phone.** A list and a button.
- **Sync.** The returned rows travel as ordinary changes, as an undo's do today.
- **AI client.** Nothing.
- **Cost.** Two open edges. It is only complete if the delete did not rewrite rules, or kept a record of what it rewrote. And the list would show tags that sync retired in a fold as if you had deleted them, unless a retired tag is marked as such — the fold memo's choice A again.

## 6. What each choice means, thing by thing

| | Leave it, and say so | Clean up at the delete | Refuse while named |
|---|---|---|---|
| A lane whose rule is exactly the tag | Stays, empty, headed "#walk (deleted)". The confirm names it. | The lane is removed. Its notes were already going to fall to the next lane. | The delete names the lane and stops. |
| A lane or gathering rule with other terms | Stays as it is; shows what section 4's table says. | The tag is taken out of the rule. What that means for "garden and walk" is question 5. | Stops. |
| A gathering whose rule is exactly the tag | Stays, empty, and says why. | Question 4: it goes to the Trash with the tag, or stays, or the confirm asks. | Stops. |
| A book's collecting rule | Stays; the book says it no longer collects by that tag. | The tag is taken out; if it was the whole rule the rule is cleared and the book says "collects nothing by itself". A book is never deleted: it holds real notes. | Stops. |
| "Notes written here are tagged" | The entry reads "#walk (deleted)" until the sheet is next saved. | The entry is removed. | Stops, or is simply removed — it changes no page. |
| Group-by | Falls back to no headings. | Cleared. | — |
| An Arrivals row's reason | "Tagged" | "Tagged" | — |
| Quicknotes, when its tag is the one deleted | Empty for good, and new quick notes never show in it. | Treated as any gathering whose rule is exactly the tag. | The tag cannot be deleted while Quicknotes names it. |

"Follow the name" is not a column because it does nothing at the moment of a delete: no tag of that name exists then. It matters later, if one is made, and at once in a fold.

One rule the cleanup column needs: **a cleanup must not ring a book's Arrivals.** Editing a book's rule normally makes the book catch up, and ring every note in the wing that matches and has not been judged. A cleanup should change the rule without that catch-up; otherwise deleting a tag could fill a book's Arrivals.

## 7. How this meets the fold

For a fold there is no real choice about the outcome: nobody deleted anything, a tag of that name is still there, and everything that named the retired copy should follow the survivor. The fold memo already says so. This memo adds four things to it.

1. **The damage is wider than "the rule goes dead".** A rule with "not" does not go empty, it starts showing notes it was excluding. A book stops hearing the tag. A book stops tagging its new notes. And a client with a gathering shared can come to read notes the rule was holding back.
2. **One of the places is on a single Mac.** The Index's "group ▾" choice never syncs, so a repair that rewrites synced rules cannot reach it. Only a way of *reading* a retired tag as its survivor heals it.
3. **Today nothing tells a fold from your delete.** A retired copy and a tag you deleted carry the same mark. So anything you choose for "deleted on purpose" — a cleanup, a deleted-tags list, a refusal — would do the wrong thing after a fold unless the two can be told apart: remove a lane for a tag that still exists, or list a tag you never deleted. The fold memo's choice A is exactly that distinction. Its choices B, C and D leave the two alike, and then the only way to tell them apart is the guess "a living tag of the same name exists", which is "follow the name".
4. **The timing argument is the same.** Choice A's one new column is free to add while the lanes-and-colour server change is still undeployed (SyncSpec records it as held for your window), and costs a server event of its own afterwards.

So the two sittings' decisions lean on each other in one direction: choosing A for the fold makes every choice in this memo cleaner, and choosing cleanup or a way back *without* A is fragile.

## 8. Small things found on the way

None of these is a design question. Each is a place where the app says or does something that is not true today. Most are settled one way or another by your answers below, so only the two that stand whatever you rule have tickets of their own (both Low, under the lanes and tags polish round, VX-1232).

- The collect door's refusal says "…which doesn't exist right now — recreate it (Settings → Tags) first". Recreating it makes a different tag, and the refusal stays. The phone says the same sentence.
- The quicknote tag can be deleted, by hand or by the sweep once no note wears it, and Quicknotes then goes quiet for good (section 4). The classics tag and the sample books' tags look to be in the same position (a reading).
- **VX-1294.** Binding a gathering whose unnamed lane has lost its tag makes a chapter named "(deleted tag)".
- **VX-1295.** Binding or spawning a book from a rule made only of deleted tags promises that "new matches keep joining"; an AI client reading such a book is told it is collecting.
- Saving the rule editor for any reason silently drops a deleted tag from "notes written here are tagged", so a later Undo Delete Tag does not bring that back.
- An AI client cannot send back a rule or a set of lanes it has just read if one term is a deleted tag.
- The Bookcase row for a gathering lists its rule's tags but leaves a deleted one out, so a gathering whose only tag died shows no tag at all.

## 9. The questions

Most important first. Each can be answered by itself; where one answer changes another question, it says so. "My lean" is mine, to argue with.

**1. When you delete a tag on purpose and things still name it, what should the delete do?**
(a) Leave them and say so: the confirm names them, and a deleted term shows its old name. (b) Clean up: the delete fixes each rule, lane and book as part of the same act, the confirm says what will change, and one undo puts it back. (c) Stop and send you to remove it from those places first. (d) Show a list and let you choose per item.
*My lean: (b), done only by the delete itself and never set off by sync, with today's reading kept for whatever slips through.* It is the only answer that ends the leftovers you keep meeting. Its cost is the largest build here, and it weakens a later way back (question 3).

**2. For a fold: is the bar that nothing which named the retired copy changes what it shows — rules, lanes, a book's collecting and tagging, group-by, and what a shared gathering lets a client read?**
If yes, this is VX-1172's bar for the fold run, and it points at the fold memo's choice A. (The choice between A, B, C and D is the fold memo's own question; this one only fixes what "repaired" has to mean.)
*My lean: yes.* The "not" case and the AI-reach case are the two that make it more than tidiness.

**3. Do you want a way to put a deleted tag back after the session (VX-238)?**
(a) Yes, with this work. (b) Yes, later — and then the cleanup of question 1 must keep a record of what it changed, so that later is possible. (c) No: undo while the app is open is enough.
*My lean: (b).* Your October doubt about books and ownership has a clean answer (section 5): putting a tag back moves no note. What remains is real but small.

**4. A gathering whose whole rule is the deleted tag: what happens to it?**
(a) It goes to the Trash with the tag, the confirm says so, and undo or Put back returns it. (b) It stays, empty, and says why. (c) The confirm asks each time.
*My lean: (a).* A gathering holds no notes, so nothing of yours is lost. Quicknotes would be treated the same way unless you want its tag protected (question 6).

**5. A rule that needed the deleted tag together with another — a lane "garden and walk". After walk is deleted:**
(a) It can never match again, so it is removed like a lane that was only walk. (b) It becomes "garden" and shows every garden note.
*My lean: (a).* (b) is closer to your words at the look ("have the tag rule that was a part of it deleted"), but it makes a lane, a gathering or a book suddenly take in more than it did, and makes a shared gathering reach more. For "or" and for "not" the two answers agree: "garden or walk" becomes "garden", and so does "garden and not walk".

**6. The same name again. A tag called walk exists again after you deleted walk. Should what named the old one attach to the new one?**
(a) No: a deleted tag is gone and a new walk is a new tag (today). (b) Yes, whenever a tag of that name exists. (c) Only by your hand: making a tag whose name matches a deleted one offers to put the old one back instead.
*My lean: (c) if you answer yes to question 3, otherwise (a).* This matters most if question 1 is (a); under (b) little is left naming the old tag. Quicknotes and the starter tags are the special case: say whether the quicknote tag should be protected from deletion, or re-attach by name.

**7. The sweep, once VX-1277 is built: what counts as "still names"?**
A gathering's rule, a lane and a book's collecting rule are your words. Also: a "notes written here are tagged" list? A stored group-by? A finished or archived book or gathering? One in the Trash that could come back?
*My lean: all of them except the Trash.* The whole-wing move already counts every one of these as "in use".

**8. The phone. When the phone deletes a tag that things name, does it do what the Mac does?**
(a) The same, through the shared code, with shorter words. (b) It refuses and points to the Mac. (c) It deletes the old way until the mobile catch-up reaches tags.
*My lean: (a).* (c) is what happens by default if nothing is said, and it puts dead terms back into the library from the phone.

**9. An AI client and tag deletion: does it stay yours alone?**
No tool deletes a tag today, and a client can already tell you a tag has become unused in what it can see.
*My lean: yes, yours alone, and written down as a rule beside Private, Seal and Own.* Under question 1 (b) a tag delete can remove lanes and gatherings; that is not an act to hand over.

**10. Wherever a deleted tag's term still shows, should it show the name it had — "#walk (deleted)" — instead of "(deleted tag)"?**
This stands under every answer above, because a dead term can always arrive by sync.
*My lean: yes.* The library still knows the name; only two refusals use it today.
