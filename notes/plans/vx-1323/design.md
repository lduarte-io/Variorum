# VX-1323 — the tag-delete build: the design

**What this is.** The architect's design for the run, written before any code and read by every implementer and reviewer of it. Her rulings are `notes/plans/vx-1186/design-sitting.md` (R-1186-1, -4, -5, -6, -7, -8, and her two confirmations after round 2); nothing here re-asks them. What happens today, thing by thing, is `notes/plans/vx-1278/memo-tag-delete.md` with its trace table in `notes/plans/vx-1278/record.md`. How a tag that sync retired is told from one she deleted is the tag fold's record (`notes/plans/vx-1186-execution-plan.md`, FOR A LATER READER, "FOR VX-1323").

Everything below marked PROVISIONAL is built as written and listed for her in the plan's section 9. A sentence the app says is always PROVISIONAL here (her kickoff): the table in section 11 of this file is the one list, kept current by every batch that adds or changes a sentence.

## 1. The rule under all of it (hers)

The app never edits the inside of a rule and never widens one. Her own delete removes a whole lane or a whole gathering whose rule can never match again, and an entry of a book's "notes written here are tagged" list, and only on the device that deletes. A leftover can still arrive by sync or from an older build, and it must read honestly.

Three consequences the build holds to:

- **No write of this run changes a term inside a stored rule.** A rule is removed whole (a lane leaves its gathering's list; a gathering goes to the Trash) or left byte for byte.
- **Nothing is set off by a row arriving.** No `Sync/` line changes, no apply-time hook, no launch pass. A tag's deletion that arrives by sync removes nothing here. The rows her delete writes (a gathering's tombstone, a `lanes` value, a tagging list, a group-by) travel as ordinary row changes.
- **A deleted tag is told from a retired one by the pointer.** `folded_into IS NOT NULL` is sync's retirement and reads as its survivor everywhere (`Queries.resolveTag`); `deleted_at IS NOT NULL AND folded_into IS NULL` is a delete.

## 2. D-1 — "can never match again" (pure, `Domain/RuleGrammar`)

One pure function, the only home of the question:

`RuleGrammar.canNeverMatch(_ term: RuleTerm, isDead: (String) -> Bool) -> Bool`

It answers true exactly when the rule is false for every note once each dead tag term is read as matching no note, with every other term free: a live tag, the star and a legacy term may each be true or false, independently.

- Fold the constants first (a dead tag is false; `and` with a false is false; `or` of all false is false; `not` flips). A constant answer is final.
- Where a residue is left, decide it exactly by trying every assignment of its distinct free terms, while there are at most twelve of them. Past twelve it answers false: the rule is kept.
- The dead term `""` is dead. A tag id is dead when its fold class does not resolve live; the caller resolves first (`Queries.resolveTag`), so a term naming a retired copy is as live as its survivor.

It is sound in the one direction that matters: it never calls dead a rule that some note could match, because free terms are treated as independent and subtree matching can only make fewer assignments possible, never more. Its table, from the sitting: `walk` dead; `garden and walk` dead; `garden or walk` kept; `garden and not walk` kept; `not walk` kept (it matches every note).

A rule that is NULL or malformed is never "can never match" for this build: it names no tag, and nothing here touches it.

**The honest twin, same file:** `RuleGrammar.collects(_ term: RuleTerm?, isDead:) -> Bool` is true when an applying act can still bring a note in. A book hears a tagging only for a live tag its rule names, and a starring only where its rule has a star term, and it then seats the note only if the rule matches. So the rule collects exactly when, for at least one such heard term read as TRUE, the rule can still match (the same exact search, the same bound of twelve; past the bound it answers true, as the doors did before). `garden and not walk` collects; `walk or star` with walk dead collects; `not walk` alone does not: the only act it hears is a tagging of walk, which makes it false (**PROVISIONAL P-1323-D7**; the alternative: a rule made only of exclusions keeps today's promise). The bind and spawn doors' "keeps collecting" promise and the AI door's `collecting` fact read this one predicate (VX-1295). `hearsApplyingActs` keeps its meaning for intake's own callers; its doc comment is corrected in place.

## 3. D-2 — what names a tag (one read, three users)

`Queries.tagReferences(db, tagIDs:)`: every reading of the tags' wing (read as surfaces read a wing: a dangling wing is Home's) that holds, in its collecting rule (`query_spec`), a lane's rule (`lanes`), its tagging list (`auto_tag_ids`) or its stored group-by (`grouping_tag_id`), an id whose fold class root is one of the given tags. A stored id is always read through its fold class, so a reference to a retired copy is a reference to its survivor.

A lanes value is read on a gathering only: a bound book keeps its old lanes value on its row, inert, and no face reads it, so it names nothing (the architect's ruling on P-1323-B1-1, the plan's batch 1 dispositions).

It covers every reading that is live (finished, sealed and archived included) and every reading in the Trash that could still come back (the Trash listing's own predicate, `Queries.isTrashRow(book:)`). Each answer says which reading, its name and kind, where it stands (live, archived, in the Trash) and which of the four places name the tag, a lane by its index and heading.

Cost is the wing's readings and the tags their rules name: author-scale metadata, never the corpus.

Its three users: the sweep's rule (D-6), the delete's plan (D-3), and later the view of everything that references a tag (VX-1322), which this run does not build and must not make harder: the read is one home, returns facts and no sentences.

## 4. D-3 — what her delete removes

Read while the tag is still live, as `Queries.tagDeletionPlan(db, tagID:)`, from D-2's references and D-1's rule, with "dead" meaning already dead or in the subtree being deleted:

| What names a tag of the subtree | What the delete does |
|---|---|
| A live gathering (archived included) whose rule can never match again | It goes to the Trash on the delete's own stamp. Quicknotes is such a gathering and gets nothing special. |
| A lane, in a gathering that stays, whose own rule can never match again | The lane is removed from the gathering's lanes value, the other lanes in their order. |
| A reading's "notes written here are tagged" list | The entry is removed; the rest of the list stays in its order. |
| A reading's stored group-by | It is cleared. |
| A live book whose collecting rule can never match again | Nothing is written. The book is named in the confirm (R-1186-4). |
| A rule or a lane that still works | Nothing is written. It shows the deleted tag's name (section 8). |
| Anything in the Trash | Nothing is written. |

Readings are judged one by one: a lane is judged by its own rule, never the gathering's and its own together; a gathering that goes keeps its lanes value untouched on its row, so Put back returns it whole.

**PROVISIONAL P-1323-D1 — an archived gathering goes like a live one.** Its rule can never match again and it would unarchive into the same empty page. The confirm marks it "(archived)"; Put back returns it archived. The alternative: leave an archived gathering alone, as a leftover that says why.

**PROVISIONAL P-1323-D2 — a lane or gathering that was already dead goes too, when it names the tag she is deleting.** A lane "walk and hike" whose hike was deleted earlier names walk and can never match once walk is gone. The alternative: remove only what could still match before this delete.

## 5. D-4 — the act never removes more than the confirm listed

The door reads the plan, shows it, and hands it back with the delete. Inside the one transaction the operation reads the plan again and acts on what is in BOTH: a gathering by its id; a lane by its gathering and its exact stored value (name and rule); a tagging-list entry and a group-by by their reading. Something that became dead after the confirm was drawn (a lane that arrived by sync a moment ago) is not removed: it stays as a leftover and reads honestly. Something the confirm listed that is no longer there is skipped. This is the unused sweep's rule (`deleteUnusedTags`: confirmed and still qualifying, decided inside the write) carried to the single delete.

The subtree itself keeps today's rule: every live tag under the tag's path when the write runs.

The carrier's exact shape is the implementer's to propose before it is built (the reserved fork); the rule above is fixed.

**One stamp.** The tags, their applications (the cascade trigger) and every gathering the act sends to the Trash share the delete's one stamp. This is what keeps a later Put back (VX-238) possible at no cost: the store itself records which gatherings went with which tag.

**Stamps and receipts.** The removals are identity-level writes on reading rows: no touch, no churn. The delete answers what it actually did, so a door can say it.

## 6. D-5 — one undo, everything back (R-1186-1)

The entry stays "Delete Tag" (and "Delete Unused Tags" for the sweep, whose parts beside the tags are empty by D-6). Its inverse runs in ONE transaction, all or nothing:

1. **The tags and their applications**, as today (`revertTagDeletion`): rows still dead on the act's stamp, parents first, paths rebuilt, onto live notes and blocks only. Two additions the fold asks for: a row that now carries `folded_into` is not revived (sync retired it since; it lives on as its survivor), and a revived child whose stored parent is a retired copy takes its parent through the resolver. A live tag holding the same path still refuses the whole undo (`duplicateTagPath`) and keeps the entry.
2. **Each gathering the act sent to the Trash** that is still dead on the act's stamp comes back through `restoreReading`'s own body, with no catch-up and nothing rung. One put back by hand, or gone for good, is left alone.
3. **Each lanes value, tagging list and group-by** the act changed is put back only while the stored value still reads exactly as the act left it. Changed since, by her or by sync, it is left alone: her newer edit stands.

It answers what it revived; nothing revived is the quiet answer that retires the entry. The redo is the delete again over exactly what the undo brought back, on a fresh stamp, through the same body with the undo's own parts as its confirmed set, so a redo never removes something the undo did not return.

No part of this is kept after the session. A later Put back (VX-238) returns the tag and its place on notes, and finds the gatherings by the shared stamp; removed lanes do not come back with it, which her option for R-1186-3 already says.

## 7. D-6 — "unused" (R-1186-5, VX-1277)

A tag is unused when nothing wears it (today's one brain, `Queries.tagSubtreeIsWorn`, a wearer in the Trash that could come back counting) AND nothing names it: D-2's read finds no reference to the tag or to any tag under it. Both halves are subtree-honest, so "unused" stays closed downward and the listing's one-question-per-subtree shape holds.

`Queries.unusedTags` lists by that rule; `deleteUnusedTags` re-checks both halves inside its write; the listing's observed region grows by the reading columns the new half reads. The sweep sheet's "Also named by the lane …" lines (VX-1157) and their read (`Queries.laneTagUses`, `TagManagerCopy.laneLines`) retire whole, since such a tag is never offered; their vocabulary is grepped out of the comments in the same batch.

The AI door's `tag_unused_in_reach` (on `remove_tag`) keeps its meaning: no note in the client's reach wears the tag. It is a fact about wearers the client can read, and adding "nothing names it" would make the answer depend on readings the client may not reach (MCPSpec, R-825).

## 8. D-7 — the leftover reads honestly (VX-1327, VX-1294, VX-1295)

**The name it had.** One read answers, for a stored tag id: live (its path, through folds), deleted (the path the dead row still holds) or unknown (no row here, or the dead term `""`). Every face that draws a rule's term, a lane's heading, a tagging list or an Arrivals reason takes its words from it: a deleted tag reads "#walk (deleted)"; an unknown one keeps "(deleted tag)". The batch that builds the faces writes the sweep table: every site of "(deleted tag)" and every site that leaves a dead tag out, each FIXED with a named pin or SAFE with its reason.

**The places that say why, each with its own way out:**

| Leftover | Where it says so | Its own way out |
|---|---|---|
| A gathering whose rule can never match | its own page, in the empty state's place | Delete Gathering…, the existing door, drawn there |
| A lane whose rule can never match | under its heading on the page, and on its row in the gathering's settings | Remove Lane, the existing act |
| A book whose collecting rule can never match | its settings' Collecting section | none needed: Edit… is already there, and the book keeps every note |
| A tagging-list entry for a deleted tag | the rule editor's outflow row | its own remove |

**PROVISIONAL P-1323-D3 — the rule editor's Save keeps a deleted tagging-list entry she did not remove.** Today any Save of that sheet drops it silently. The alternative: keep today's drop.

**Corrected sentences (R-1186-4, R-1186-6):** binding or spawning a book from a rule that cannot collect no longer promises that new matches keep joining (the doors read `collects`); the collect door's refusal no longer says "recreate it (Settings → Tags) first".

**VX-1294 — PROVISIONAL P-1323-D4.** Binding a gathering whose unnamed one-tag lane has lost its tag names the chapter by the name the tag had, plain ("walk"). The alternatives: no chapter for a lane that can never hold a note; "Lane N".

**The phone** has no rule editor and no lanes settings. It gets the name read wherever it already lists a rule's tags, and the gathering page's sentence; its existing Delete Gathering door is the way out. What it still lacks is the MOBILE PARITY line's.

## 9. D-8 — the AI door (MCPSpec read in full before this section was written)

- **No AI road deletes a tag (R-1186-8).** MCPSpec gains the line beside "Private, Seal and Own stay hers alone", and AppSpec §12's always-loaded MCP rules its twin. A pin walks the door's tool sources and fails if any names `deleteTag` or `deleteUnusedTags`.
- **A deleted tag's term, read.** Today a dead term reads `{"tag": null}`. **PROVISIONAL P-1323-D5:** it reads as one key, `{"deleted_tag": {"id": "…", "name": "walk"}}` (`name` null when unknown), on every read that returns a rule or a lane's rule. A lane's `heading` follows section 8. The name is a fact of the readable rule itself, so the answer stays a pure function of what the client can reach.
- **A deleted tag's term, sent back. PROVISIONAL P-1323-D6:** `set_book_rule` and `set_gathering_lanes` take a `deleted_tag` term back only when its id is one the reading's stored rule, or stored lanes, holds at that moment, and store it as it was; any other id refuses in words. So a client can change the rule around a leftover without losing it, and can never introduce a dead term or bring one back to life. The alternative: keep refusing, so a client edits such a rule only by leaving the dead term out.
- **`collecting`** reads `RuleGrammar.collects` beside its standing conditions (VX-1295).
- **A new tag is new (R-1186-6).** Every find-or-make-by-name road keeps today's behaviour; nothing in the door changes.
- **What a client is told about deleting.** `remove_tag`'s description, where the unused fact lives, says the deletion is the author's alone and can remove lanes and gatherings that depend on the tag. `MCPSession.instructions` changes only if the sentence fits its pinned cap. Both wordings are PROVISIONAL.

## 10. What is recorded, not built

- **Her delete losing to a fold (the fold's W5).** Where a device deletes a tag while sync retires that same row into a survivor, the tag lives on as its survivor and what the delete removed beside it was removed for a tag that still stands: a gathering in the Trash for thirty days, a lane gone. No `Sync/` line is this run's, so this is ticketed at the close and listed for her.
- **A lanes value is one synced value, the later edit winning whole.** A lane edit made on another device at about the same time can lose to the removal, or the removal to it. Either way the result reads honestly.
- **An older build, or the phone before its next install, deletes the old way** and leaves leftovers, which every new build shows honestly.

## 11. The sentences (every one PROVISIONAL; the one list for her)

Kept current by each batch: the sentence as built, and its place.

| # | Place | The sentence as built | Batch |
|---|---|---|---|
| 1 | Settings ▸ Tags, the hover of the "Delete N unused tags…" door (`TagManagerCopy.doorHelp`) — corrected: it said only what wears a tag | "Tags no note, snippet or thing in the Trash wears, and no book or gathering names — you choose which go" | 1 |
| 2 | Settings ▸ Tags, the unused-tags sheet's line under its title (`TagManagerCopy.sheetLine`; its line limit 3 → 4) — corrected likewise | "No note or block wears these and no book or gathering names them — not even in the Trash. Uncheck any you want to keep; ⌥⌘Z puts the rest back." | 1 |
| 3 | The same sheet, above its buttons — RETIRED with VX-1157's lane lines (P-1151-B4-2's words), since a tag a lane names is never listed | (gone) "Also named by the lane “monday” in “week” — the lane will stay, empty." and its family: "…the lanes “a” and “b” in “…” — the lanes will stay.", "Also named by N lanes in “…”…", "Also named by lanes in N more gatherings." | 1 |
| 4 | Settings ▸ Tags, the delete confirm both doors open (`TagDeletion.consequence(name:subtreeCount:plan:)`) — its shape when the plan names more than the tag | the tag's sentence (today's, both arms, unchanged); a blank line; one line for each kind below that the plan holds, in this order; a blank line; the road back (row 9). With nothing beside the tag but a stored group-by (no face), it reads exactly as today: "Deleting “walk” takes it off every note that wears it. You can undo this with Undo Delete Tag." | 3 |
| 5 | The same confirm, the lanes that go, by gathering (`TagDeletion.lanesLine`) | "It also removes the lane “walk” from “week”." · "It also removes the lanes “walk” and “fast walks” from “outdoors”." · "It also removes 3 lanes from “outdoors”." · several gatherings: "It also removes the lane “walk” from “week” and the lanes “a” and “b” from “month”." · past two gatherings: "It also removes the lane “walk” from “g1”, the lane “walk” from “g2” and lanes from 2 more gatherings." | 3 |
| 6 | The same confirm, the gatherings that go to the Trash (`TagDeletion.trashLine`) | "The gathering “walks” goes to the Trash for 30 days." · "The gatherings “walks” and “hikes” go to the Trash for 30 days." · "The gatherings “walks”, “hikes” and 1 more go to the Trash for 30 days." | 3 |
| 7 | The same confirm, the books whose new notes stop being tagged with it (`TagDeletion.taggingLine`) | "Notes written in “notebook” will no longer be tagged with it." ("with them" when the tag has sub-tags) · "Notes written in “notebook” or “journal” will no longer be tagged with it." · "Notes written in “notebook”, “journal” or 1 more book will no longer be tagged with it." | 3 |
| 8 | The same confirm, the books that keep their notes and stop collecting (`TagDeletion.stoppingLine`; R-1186-4) | "The book “walk book” keeps its notes and stops collecting new ones." · "The books “a” and “b” keep their notes and stop collecting new ones." · "The books “a”, “b” and 1 more keep their notes and stop collecting new ones." | 3 |
| 9 | Both confirms, the road back when more than the tag goes (`TagDeletion.undoAllLine`) — with nothing beside the tag the road back stays "You can undo this with Undo Delete Tag." | "One Undo Delete Tag puts all of it back while the app stays open." | 3 |
| 10 | Both confirms and the Mac's receipt (row 16): an archived reading wherever one is named (`TagDeletion.named`; P-1323-D1, P-1323-B3-1) | "“walks” (archived)" | 3 |
| 11 | The phone, Settings ▸ Manage Tags, the delete confirm (`TagDeletion.shortConsequence`; R-1186-7) — its shape | one paragraph: the tag's sentence (today's), then each line below the plan holds, in the Mac's order, then the road back (row 9). With nothing beside the tag it reads exactly as today | 3 |
| 12 | The phone's confirm, the lanes (`TagDeletion.shortLanesLine`; the phone has no lanes screen, so it counts them) | "Also removes a lane." · "Also removes 2 lanes." | 3 |
| 13 | The phone's confirm, the gatherings (`TagDeletion.shortTrashLine`) — the clock added at the ladder's round 1 (R1-1: every deletion door names the Trash and its clock) | "The gathering “walks” goes to the Trash for 30 days." · "The gatherings “walks” and “hikes” go to the Trash for 30 days." · "3 gatherings go to the Trash for 30 days." | 3, 4 |
| 14 | The phone's confirm, the tagging lists (`TagDeletion.shortTaggingLine`) | "“notebook” stops tagging new notes with it." ("with them" with sub-tags) · "“notebook” and “journal” stop tagging new notes with it." · "3 books stop tagging new notes with it." | 3 |
| 15 | The phone's confirm, the books that stop collecting (`TagDeletion.shortStoppingLine`) | "The book “walk book” stops collecting." · "The books “a” and “b” stop collecting." · "3 books stop collecting." | 3 |
| 16 | Settings ▸ Tags, the pane's message line after a delete (`TagManagerCopy.deleteReceipt`, the sweep's receipt idiom; its line limit 3) — from the act's own answer, so it names only what the act did; nothing when only the tags went (as today) | "Deleted “walk” and a lane. ⌥⌘Z puts it all back." · "Deleted “walk”, its 2 sub-tags and 2 lanes. …" · "Deleted “walk”. The gathering “walks” is in the Trash. …" ("The gatherings “walks” and “hikes” are in the Trash." · "3 gatherings are in the Trash.") · "New notes in “notebook” are no longer tagged with it." ("…in “notebook” or “journal”…" · "…in 3 books…"; "with them" with sub-tags) · all at once: "Deleted “walk”, its 1 sub-tag and a lane. The gathering “walks” is in the Trash. New notes in “notebook” are no longer tagged with them. ⌥⌘Z puts it all back." | 3 |
| 17 | The AI door: `set_book_rule`, `set_gathering_lanes` and `create_gathering`, a `deleted_tag` term the act cannot keep — one sentence whatever the id is (not held, live, unknown, another reading's), naming only the term's place in the argument (`MCPBookFacts.deletedTagNotHeldWords`; the one refusal chain, and `create_gathering`'s parse; P-1323-D6) | "‹place› can't be written: a deleted tag's term is kept only where the stored rule or lanes already hold it, sent back exactly as list_books read it. Leave it out, or name a tag by its path." — ‹place› as `rule.or[1].deleted_tag`, `lanes[1].rule.deleted_tag`, `rule.deleted_tag` | 5 |
| 18 | The same three tools, a `deleted_tag` term not shaped as the read gives it (`MCPBookFacts.deletedTagShapeWords`; the object closed: `id` required, `name` a string or null; P-1323-B5-2) | "‹place› must be a deleted tag's term exactly as list_books read it: {"id": "…", "name": …} (name optional)." | 5 |
| 19 | The same tools, a rule's `tag` path blank once its leading `#` is dropped (`"#"`, `"# "`) — an EXISTING sentence at a new input (P-1323-B5-3); before, `"#"` reached the act and refused as `“” isn't a tag path — …` | "‹place›.tag must be a tag's path, e.g. "percy/pt-en"." (unchanged words) | 5 |
| 20 | The AI door, `list_books`' description (after the lanes sentence; P-1323-D5) | "A tag the author deleted reads {"deleted_tag": {"id": …, "name": …}} in a rule or a lane's rule — name is the path it had, null when unknown; it matches no note, and set_book_rule and set_gathering_lanes take it back only exactly as read." | 5 |
| 21 | The AI door, `remove_tag`'s description — its last sentence about deleting, extended (R-1186-8) | "…notes beyond your reach are not counted, and deleting a tag is the author's alone: it can also remove the lanes and gatherings that depend on the tag." | 5 |
| 22 | The AI door, `set_book_rule`'s description (P-1323-D6) | "A {"deleted_tag": …} term (a tag the author deleted, as list_books reads it) may be sent back only exactly as read, where this book's rule already holds it; it stays as it was." | 5 |
| 23 | The AI door, `set_gathering_lanes`' description (P-1323-D6) | "A {"deleted_tag": …} term (a tag the author deleted, as list_books reads it) may be sent back only exactly as read, where the gathering's lanes already hold it; it stays as it was." | 5 |
| 24 | A gathering's page in its empty state's place, a gathering whose rule can never match again because a tag it needs was deleted (`TagNameWords.gatheringNeverMatches` through `BookEmptyStateCopy.line(for:standing:)`: the Outline, List, Read ▸ Pages and the spread; the phone's book page through `MobileBookViewModel.neverMatchesLine`) | "This gathering can never show a note: a tag its rule needs, #walk, was deleted." · "…: tags its rule needs, #walk and #hike, were deleted." · "…: tags its rule needs, #walk, #hike and 1 more, were deleted." · "…: a tag its rule needs was deleted." (no row here names it) | 4 |
| 25 | The door drawn beside row 24 on the Mac (`BookEmptyStateCopy.deleteDoor`; the existing act and its confirm) | "Delete Gathering…" | 4 |
| 26 | A lane whose rule can never match again: on the page, inside the empty lane's room, with "Remove Lane" (the registry's verb) beside it; and under its row in Gathering Settings ▸ Lanes, whose own "remove" is beside it (`TagNameWords.laneNeverMatches`) | "This lane can never hold a note: a tag its rule needs, #walk, was deleted." (the plural shapes of row 24) | 4 |
| 27 | Book Settings ▸ Collecting, a book whose collecting rule can never match again (R-1186-4; `TagNameWords.bookStopped`), above the sentences; Edit… is its way on | "This book has stopped collecting: a tag its rule needs, #walk, was deleted. It keeps every note it has." | 4 |
| 28 | A deleted tag's term wherever a rule, a tagging list or a gathering's Bookcase row names it (`TagNameWords.term`: the Collecting sentences, Lanes rows, the rule editor's pills, the outflow chooser's rows, the Bookcase row; the phone's shelf row and Book Details by leaf, `leafTerm`) | "#walk (deleted)" (the phone's row: "#walk (deleted)" by the tag's leaf); an id no row names keeps "(deleted tag)" | 4 |
| 29 | A lane heading, an unnamed one-tag lane over a deleted tag (`GatheringLanes.displayName` through `Queries.gatheringLanes`: the page, the navigator, List, Index, the Library's info panel, Book and Read, the AI door's lane `heading`); the bind's chapter for it (P-1323-D4) | heading "walk (deleted)"; chapter "walk" | 4 |
| 30 | An Arrivals row's why-it-waits, a tagged row whose tag was since deleted (`ArrivalsReviewCopy`) | "Tagged #walk (deleted)" (and " by ‹client›" as before) | 4 |
| 31 | The collect door's refusal reason over a deleted tag (`Operations+SmartCollect`; the Mac says "That book can't take this note: ‹reason›") — corrected (R-1186-6): it said "…which doesn't exist right now — recreate it (Settings → Tags) first" | "its filter needs the tag #walk, which was deleted" · "its filter needs a tag that was deleted" | 4 |
| 32 | The bind sheet's last paragraph, a rule that can never match (`BindCopy.neverCollects`; VX-1295; the cause named only where a deleted tag is it — the ladder's R2-1) | deleted cause: "It stays the same book on your Bookcase — same name, same star — but it won't collect: a tag its rule needs, #walk, was deleted, so its rule can never match again." · no deleted cause (a rule that could never match, a deleted tag beside it or not): "It stays the same book on your Bookcase — same name, same star — but it won't collect: its rule can never match." | 4, R2 |
| 33 | The bind sheet's last paragraph, a rule no tagging or starring can bring a note in by — only exclusions (P-1323-D7) or only legacy terms (`BindCopy.collectsOnlyAtCatchUp`) — corrected: it said "Its rule names no tag or star", false of "not walk" | "It stays the same book on your Bookcase — same name, same star. No tagging or starring brings a note in by its rule, so it collects only when it catches up (reopened, restored, or its rule edited)." | 4 |
| 34 | The bind's receipt, its last sentence (`BindCopy.bound`) | "It won't collect: its rule can never match again." (a deleted cause) · "It won't collect: its rule can never match." (none) — beside the standing "It keeps collecting." and "It collects only when it catches up." | 4, R2 |
| 35 | The spawn sheet's body (`BindCopy.spawnMessage`) — the two arms that no longer promise joining | never, a deleted cause: "A new book with the same rule. It starts empty and won't collect: a tag its rule needs, #walk, was deleted, so its rule can never match again. The gathering stays as it is." (the word "the" became "its" at round 3: the bind's one clause, `BindCopy.neverWhy`) · never, no deleted cause: "A new book with the same rule. It starts empty and won't collect: its rule can never match. The gathering stays as it is." · catch-up (corrected, said "Its rule names no tag or star"): "A new book with the same rule: the notes it matches now join it. No tagging or starring brings a note in by its rule, so later matches join only when it catches up. The gathering stays as it is." | 4, R2, R3 |
| 36 | The spawn's receipt (`BindCopy.spawned`) | never, a deleted cause: "Made “walks (book)” — it won't collect: its rule can never match again." · never, no deleted cause: "Made “never (book)” — it won't collect: its rule can never match." · catch-up (corrected): "Made “x” — N notes joined; it collects only when it catches up (no tagging or starring brings a note in by its rule)." | 4, R2 |
| — | The AI door, `MCPSession.instructions` — UNCHANGED: no sentence fits the pinned bound (3,098 of 3,100 characters) and its "Three acts are the author's alone: …" sentence is pinned word for word | (byte-unchanged) | 5 |
