# VX-1186 — the tag fold: the design

**STATUS: BUILT 2026-12-13; corrected in place where the build taught better.** The heal (§8) was built and then DROPPED WHOLE under her amendment — its four tests cannot refuse an unworn tag deleted offline whose same-named twin reached the server first (VX-1325 carries the residual; one revert restores the build). The pre-pass is a belt with no standing road (`Operations+FoldedWearings.swift` files revivals under the survivor at the write). One Opus cold read ran before any `Sync/` line was written (`notes/plans/vx-1186/design-read-opus.md`: no blocker, two majors, thirteen minors, one suspicion); every finding is dispositioned in the run's plan, section 8, and this file is corrected in place to match. Not canon. The author's rulings are `notes/plans/vx-1186/design-sitting.md` (R-1186-1…12) and, from the earlier sitting, R-1151-3 and R-1151-8; nothing here re-asks them. This file is how they are built. Every decision marked **D-n** is the architect's, PROVISIONAL until she has seen it, with its alternative beside it. The run's plan and record is `notes/plans/vx-1186-execution-plan.md`.

Read with: `notes/SyncSpec.md` (whole), `notes/plans/vx-1151/memo-tag-fold.md`, and in `notes/plans/vx-1151-execution-plan.md` the BATCH 1 brief, "THE DESIGN AS SETTLED" and session 3a's record (the four loss roads R1–R4, each traced from a seed of `TagPathFoldSoakTests`).

## 1. What a fold is, and why three designs stopped

Two devices each make a tag at one `(wing_id, path)` before they have met; the dumb server holds both; each device then keeps one and retires the other (SyncSpec §7, `tag.path`). Today the retirement is a plain tombstone, indistinguishable from her own delete, and the tag's cascade trigger takes every application with it wherever that tombstone lands first. Every loss road found is one fact seen from four sides: **a retirement does damage when it arrives without its context.**

- **R1** — a rejected delete lets a same-path recreation reach the server first; a device still holding the deleted tag live folds the recreation into it; the delete lands; the path is gone.
- **R2** — the keeper is re-stamped behind its duplicate's retirement in the state-based feed; a device wearing the duplicate on an unpushed application meets the tombstone first and the cascade takes the application.
- **R3** — the same tombstone arrives through a push reject instead of the feed.
- **R4** — two rules disagree about which application of one `(note, tag)` pair survives, and each device kills the other's row.

The three earlier attempts tried to control the ORDER things arrive in (a drain belt, a rank-ordered drain with a hold). Order control closes R1 and nothing else. This design keeps that one piece for R1 and removes the rest of the dependence on order: **a retirement carries its context with it (the pointer), cascades nothing, and every device that meets anything filed under a retired tag does the same deterministic thing with it.**

## 2. The three states of a tag row

| State | `deleted_at` | `folded_into` | Means |
|---|---|---|---|
| LIVE | NULL | NULL | the tag |
| RETIRED | set | the id of the tag it was folded into | sync merged this copy into another; nothing was deleted |
| DELETED | set | NULL | her delete (or a parent's, or the wing move's retirement of a wing's vocabulary, or a fold made before this build that no heal reached) |

- **D-1 — a retired row stays tombstoned and gains the pointer.** Every existing `deleted_at IS NULL` reader (about a hundred sites: listings, find-or-create by path, the live-unique index) keeps meaning exactly what it means today, and no reader can mistake a retired copy for a second live tag. *Alternative rejected:* a retired row with `deleted_at` NULL and the live-unique index narrowed to un-folded rows. It needs no trigger change, but it changes what "live" means at every one of those sites, and a missed site lists the tag twice or files a new application under the retired copy.
- **The fold class.** Rows linked by pointers form a class; following `folded_into` from any member ends at the class's ROOT, which is LIVE or DELETED. A class whose root is deleted is deleted. One pure rule everywhere: **a retired tag is read as its root.**
- **Invariants** (each pinned): **F1** a pointer is read only on a dead row — the resolver stops at any live row. **F2** every pointer's target exists locally (D-2). **F3** a loop is never read as a delete — the resolver answers UNRESOLVED for a loop or a chain past its hop bound, a reader then shows a dead term, and the settle moves and stamps nothing (§7); loops are broken by rank in the heal's batch (§8, B2). **F4** once a batch has settled, no live application stays filed under a dead tag, and no live sub-tag stays filed under a retired tag whose root is live. (A deleted parent's live children are today's behaviour and VX-391's class.)

## 3. The schema (its own commit, before any code that reads it)

Client migration **`v1_40_tag_fold_pointer`**:

```sql
ALTER TABLE tag ADD COLUMN folded_into TEXT REFERENCES tag(id);
CREATE INDEX idx_tag_folded_into ON tag(folded_into) WHERE folded_into IS NOT NULL;
DROP TRIGGER cascade_tag_tombstone;
CREATE TRIGGER cascade_tag_tombstone
AFTER UPDATE OF deleted_at ON tag
WHEN OLD.deleted_at IS NULL AND NEW.deleted_at IS NOT NULL AND NEW.folded_into IS NULL
BEGIN  -- body unchanged: stamp the tag's live post_tag and block_tag rows
END;
```

- The column is nullable, PLAIN under E2EE (an id: structure, never words), CAS metadata with the one overlay of §5 (W5). No backfill; a bare `ADD COLUMN` writes no row. **One line joins the disclosure record:** a pointer tells the server that two of an account's tags once stood at the same wing and path — their names stay sealed, and today the same fact can only be inferred from applications being re-pointed.
- **D-2 — the pointer is a declared foreign key.** The engine introspects foreign keys from the live schema (`foreignKeyColumns`), so with no further engine line a retirement whose survivor is neither local nor in the applied prefix STALLS the pull at that row (the designed graceful stall, SyncSpec §5), a push reject carrying such a row is DEFERRED, and the deferred-FK commit check makes a dangling pointer a rolled-back batch. So the state "retired, survivor not here yet" never exists on a device, and every rule below is written for two root states instead of three. The precedent is `tag.parent_id`, which already stalls a child behind its parent. *Cost, traced:* a pull can stall for a round when the survivor's row was re-stamped inside the server's visibility band while the retirement sits just outside it; the next round carries both. A permanent stall needs a retirement on the server whose survivor never reached it: the drain (§6, D) sends a keeper before any row that points at it, a rejected keeper is by definition on the server, tags are never purged, and the heal (§8) writes a pointer only to a survivor the server has accepted. **The one road left is the mirror-reset class every foreign key here already shares** — the server's data tables emptied without every device re-initializing, after which a device folds into, or heals onto, a keeper it never re-pushed. The stall then holds that device's whole pull until it re-initializes (which re-pushes the keeper); the janitor's stall heal does not act, since tags are never in the purge ledger. Recorded, not built around. *Alternative rejected:* a soft pointer with a third "pending" state — every reader and every repair then needs a rule for a retired tag with no survivor in sight, and a rule with "not" naming it shows more notes for as long as the state lasts, which is the one outcome R-1186-2 names as widening what an AI client can read.
- **D-3 — the cascade trigger does not fire for a retirement.** The trigger still owns only tombstone propagation; the added guard is a column test on the row being written, of the same kind as the transition test beside it, and it carries no domain rule (no rank, no liveness of other rows, no reading of applications). It is what makes "a retirement never takes anything with it" true by construction on every road a row can land by — the fold, a pull, a merge, a reject — instead of by each road remembering. OverallModel §9's re-assessment is answered here: the alternative that leaves the trigger alone is for the engine to un-stamp the cascade's victims after each retirement lands (an exact-stamp revival), which is the same knowledge moved into four call sites, with a window in which the rows are dead. *This is the one place the design changes a trigger; it is listed for her in the morning bundle.*
- `SyncSchema`: `tag` gains `folded_into`, classified plain; the completeness walk fails the build otherwise. The stale `tag.color` comment there (a theme-token name; "lost with its row") is corrected in the same batch (owed from VX-1151's ladder).
- **The mirror.** `Server/supabase/19_vx1085_lanes.sql` gains `alter table tag add column folded_into text;` (no FK, no constraint — SyncSpec §2), its header, its re-run guard's column test and its verify tail amended in place; `notes/plans/vx-1085-deploy-checklist.md` and SyncSpec §12's held marker-16 entry gain the column and one sentence: the marker also fences the fold's meaning (a marker-15 build keeps the smaller id, cascades a retirement and reads no pointer). The marker stays 16, as her kickoff says. **Written, never run: the deploy is the author's alone.** Two things the marker alone does not give, both written into the checklist and SyncSpec at closeout: (1) `tag.deleted_at` changes meaning — it no longer always says "a delete, with its cascade" — which SyncSpec §12 calls a redesign-level event; this file is that design, and §7's `tag.path` line, §3's cascade sentence and §12's entry are amended with it. (2) A main build cut after the lanes event and before this run also speaks marker 16 but has no home for the column: against the deployed mirror it fails its first pulled tag row with an unknown-column error rather than §12's clean refusal. The checklist therefore requires every device that will sync to carry a build at or after this run's merge before the deploy; moving the undeployed event to marker 17 would give the clean refusal for one changed line, and is put to her as a question, not taken.

**The purge (SyncSpec §9).** A `tag` row is outside the purge altogether, traced: the janitor collects tombstone roots for `container`, `reading`, `block` and `variant` only, `PurgeFamily.deleteOrder` holds no `tag`, and a family's `post_tag`/`block_tag` rows ride their note or block, never their tag. So a retired row and its survivor both stand for as long as anything names them, with nothing to build. Two belts so it stays true: a pin that `tag` is in neither the roots nor the delete order, and the foreign key itself — a future tag purge that removed a survivor while a pointer named it would fail its own commit. A purge of tags is therefore a design of its own that must start from the pointer.

## 4. The keeper and the one dedupe rule

- **K — the keeper (R-1151-3).** Of two live rows colliding on `(wing_id, path)` the EARLIER-CREATED keeps: `created_at` ascending as bytes (one fixed-width format, premise 1 of the VX-1151 record), ties to the smaller `id`. ONE function, called by the fold and by the drain. Both inputs are converged, immutable bytes, so every device holding the same two rows names the same keeper.
- **One rule for which application survives (closes R4).** Wherever a target (a note or a block) ends up holding two live applications of one class — at the fold, at the settle, at an application's arrival, at the pure-duplicate repair — **the application with the smaller id survives and is the one filed under the root; the other is tombstoned.** Today the fold says "the keeper's application stands" and the pure-duplicate repair says "the smaller id stands"; those disagree whenever the keeper's application holds the larger id. After this change there is one sentence and every site calls one helper. The tombstoned row keeps its `tag_id` and takes the repair's own stamp.

## 5. The write side (`Sync/`)

**W1 — the fold** (replaces `repairTagPathCollision`'s body). An incoming live tag row meets a live local rival at its `(wing_id, path)`:

1. K names keeper and duplicate.
2. The duplicate is written RETIRED in one write: `deleted_at = stamp`, `updated_at = stamp`, `folded_into = keeper`. The trigger does not fire. Enqueued explicitly (or, when the duplicate is the incoming row, the landed row differs from the server's and stays enqueued — the standing `merge` rule).
3. The settle (below) runs for the duplicate at once: applications, sub-tags, colour.

**The settle** — one function, the only place anything is moved off a dead tag; idempotent; every write enqueued explicitly. For a dead tag T, resolved to its root R:

- *R live* — each live application under T moves to R by the one dedupe rule; each live tag whose `parent_id` is T is re-parented to R (`parent_id` only — its `path` is never rewritten here; where the survivor was renamed since, the child's stale path is the rename class, VX-391); colour as below.
- *R deleted* (T was deleted itself, or its class's root was) — each live application under T is RE-FILED to R and stamped dead with R's own `deleted_at`: it joins the delete's cascade exactly as an orphan arriving under a deleted tag does today, and the delete's undo, which revives by `tag_id` and stamp, finds it. The same filing at every site (here and W2). Sub-tags are left as they are (VX-391).
- *unresolved* (a loop, or a chain past the hop bound) — nothing is moved and nothing is stamped.

No settle write touches a tag's `updated_at` (a re-parent, a carried colour, a spent colour), so two devices settling the same rows write the same bytes.

**The colour (R-1151-3's carry, made order-independent).** For retired T with live root R, members taken in K's order:
- *rule 1 (carry)* — `R.color` NULL and `T.color` not NULL ⇒ R takes T's stored value byte for byte; R enqueued.
- *rule 2 (spent)* — `R.color` not NULL, `T.color` not NULL, and R is NOT in the outbox (its colour is the server's) ⇒ `T.color` becomes NULL; T enqueued.
- **D-5.** Rule 1 is state-driven so that a colour reaching a retired copy late — through a reject merge, a merge under the overlay, or a device that coloured its copy before it learned of the fold — is still carried, in any order. Rule 2 exists so that a carried colour is carried once: without it, her later clearing of the survivor's colour would be undone by the next settle that saw the retired copy still coloured. Rule 2 waits for R to be clean because a carry that a concurrent edit of R rejects must be free to run again; clearing T in the same write as the carry loses the colour on exactly that road (traced). *Recorded costs, for her:* (i) between a carry and the round trip that clears the retired copy, her clearing of the survivor's colour can be undone once; (ii) a device that coloured its copy before it learned of the fold carries that colour onto an uncoloured survivor whenever it next syncs, even where she cleared the survivor's colour in between — the server's order is the only clock there is; (iii) a clearing made on the retired copy by a device that had not yet learned of the fold does not reach the survivor; (iv) a carry that reaches the server just ahead of a colour she set on the survivor elsewhere wins the row, by the standing metadata rule (VX-1279's class). *Alternative rejected:* carry only at fold time (the VX-1151 Rule C) — it is red on I5 wherever the coloured copy is coloured after its retirement was made elsewhere.

**The settle's occasions** (all ∝ the batch or the outbox, never the corpus):
- every `tag` row a batch lands or merges (a retired row: settle it; a live row: settle every member pointing at it, transitively, by `idx_tag_folded_into`; a deleted row: settle it and its members), in the pull's apply AND in a push chunk's reject-merge pass;
- every application or sub-tag a batch lands under a dead tag (W2);
- **the push's pre-pass**: before a drain iteration builds its batch, any live application or live sub-tag in the outbox that is filed under a retired tag is settled — a belt: the local revival roads file under the survivor in their own write (`Operations+FoldedWearings.swift`), so the pre-pass meets only a row that reached the outbox some other way.

**Where it runs:** FIRST among the post-batch repairs, before the Journal keeper, the wing mend, the sample-library dedupe and the furniture fold — the mend re-points only applications of live tags, and the dedupe counts an application under a dead tag as her engagement, so both must see settled rows.

**W2 — an application arriving under a dead tag** (replaces `repointApplicationUnderDeadDuplicateTag`). Resolve the tag first, then treat the row as an application of what it resolved to:
- root live ⇒ the row lands filed under the root, by the one dedupe rule (it may be the row that survives, or the one tombstoned).
- root deleted ⇒ the row is filed under the deleted root and takes its stamp through the existing orphan rule — **unless** the root is a DELETED tag with a live tag at its `(wing_id, path)`: then today's by-name re-point is kept byte for byte. **D-6:** that by-name leg stays because it is today's behaviour for her delete-then-remake and for a fold made before this build; whether a deliberate delete should keep it is the tag-delete build's question (VX-1323), not this run's.

**W3 — a retirement landing** (a pull, a merge, a reject): no cascade; the orphan repair's direction 1 skips it explicitly, keyed on the landed row's pointer (it must not sweep rows that merely share the retirement's stamp); the settle runs post-batch.

**W4 — a delete landing over a locally retired row** (the server's delete won the row): dead to dead, no trigger; the settle's *R deleted* arm stamps whatever is still live under it.

**W5 — the merge overlay for `tag`** (SyncSpec §6's metadata row, one more named exception beside the Journal's mark):
- local RETIRED, server LIVE ⇒ the tombstone-wins overlay carries `folded_into` with `deleted_at`. Without this a retirement racing any edit of the duplicate would land as a tombstone with no pointer — her delete.
- local LIVE and dirty, server RETIRED ⇒ the server's row wins and lands retired; **a non-NULL local colour rides the merged row when colour is the row's only divergence** (the `textIsTheOnlyDivergence` pattern: every intent column but `color`, `deleted_at`, `folded_into` and `updated_at` equal). The merged row then differs from the server's, stays enqueued, and rule 1 carries the colour.
- every other pairing ⇒ the server's row wins whole, as today: local deleted against server retired lands retired; local retired against server deleted lands deleted; two different survivors land as the server's. Each is deterministic by server order, and in each the notes she saw the delete take stay untagged while the ones she never saw are settled onto whatever stands (the E11 trace's shape).
- *Recorded, not built around:* a rename of the duplicate that reaches the server before its retirement does. The overlay still lands the row retired, so the renamed tag folds into the path it was renamed away from. It is the rename class (VX-391), which the randomized test does not play.
- RUN B B5's defer (a base-0 local row, a tombstoned current row) is left as it is: a retired current row is then delivered by the next pull and merges there. Its comment's "keeper first" clause is corrected to what is now true.

**B1 — the fold never ranks against a rival the batch already says is dead.** The pull hands the apply the set of `tag` ids that arrive tombstoned anywhere in the downloaded batch, the part past a stall included. When an incoming live row's rival is in that set **and the arriving dead row's `sync_version` is above the rival's local one** (so it will land or merge, never be skipped as this device's own echo), the fold does not consult K: the incoming row lands live and the rival is written retired into it with NO new outbox row — a provisional local state the rival's own arriving row overwrites, in this transaction or after the stall. This is the one repair write that is deliberately not enqueued (a named exception to SyncSpec §7's rule, amended there at closeout). Where the test fails — the rival's death is this device's own echo and a local act has since revived it — the ordinary fold by K runs. *Why:* K is new, and a fold made by an earlier build kept the smaller id, which can be the later-created copy. A device that still holds the earlier-created copy live, and meets the survivor before the old tombstone in one batch, would by K fold the survivor into a tag that is about to arrive dead — retiring the only live tag of the path into a deleted one, on every device, and taking every wearing with it. With B1 the device follows what the batch already knows.

**B2 — a loop is broken by rank; built with the heal or not at all (§8).** K-ordered pointers only ever point from a later-ranked row to an earlier-ranked one, so they cannot loop; a pointer written against K's order — only the heal writes one — can, when it meets a K-ordered fold of the same pair across the visibility band. Until B2 exists a loop is inert by F3: unresolved, nothing moved, nothing stamped.

## 6. The drain (the piece R1 keeps)

- **D — inside `tag`, the push sends rows in K's order.** So a keeper reaches the server before any row K folded into it (which is what makes D-2's stall transient), and her delete of a tag reaches it before a same-path recreation, which is newer.
- **H — the paired cut and hold.** A DELETED `tag` row (tombstoned, no pointer) that a live `tag` row of the same `(wing_id, path)` follows in the same drain batch is her delete of a path she remade. The chunk is cut right after EACH such row, and if the server does not accept it the drain iteration ends there; the merged tombstone keeps its `created_at` and re-leads next time. The pointer makes the predicate exact: a retirement carries a pointer and never qualifies.
- D orders one table's rows of one push by a wall-clock stamp. That is drain order, not merge authority — `server_seq` stays the only ordering authority (SyncSpec §9), as with the OWNED rank and the Journal's belt; §9 gains the sentence at closeout.
- Where the recreation is the EARLIER-stamped row (clock skew, or a rename of an older tag onto the path), it drains first, K keeps it on every device, and her delete of the other lands after: the E11 trace, unchanged.

## 7. The read side (R-1186-2): one resolver

**`Queries` gains one resolver** (built in batch 1, since the settle needs it): a tag id → one of three answers. LIVE(root) — the class's live root. DELETED(root) — the chain ends at a deleted row. UNRESOLVED — the id is unknown, the chain loops, or it passes the hop bound. It follows `folded_into` by primary key; cost ∝ the ids asked. A reader treats DELETED and UNRESOLVED alike, as a dead term; the settle acts on LIVE and DELETED only.

**D-4 — what moves and what is read through.** Applications and sub-tags are MOVED (the settle), so every reader of "which notes wear this tag" and of the tag tree is correct with no change. Everything that stores a tag's id inside her own structures — a rule, a lane, a book's tagging list, a stored group-by, an Arrivals row's reason, the Index's group choice — is never rewritten BY THE FOLD (the September ruling, "machinery never rewrites a rule") and is READ THROUGH the resolver. The two rewrites that exist today stay as they are and are not the fold's: the wing move's re-point by path (below) and the seeded-furniture fold's re-point of a kept starter gathering's rule.

**The sites** — the batch's first deliverable is the sweep table, every row ending FIXED with a named pin or SAFE with its mechanism; this is the starting inventory, from a grep of every statement that looks a stored id up in `tag` — the sweep also greps record fetches by key (`Tag.fetchOne(db, key:)`, `liveTag(db,`), which a SQL grep misses:

| What stores the id | Where it is looked up (starting inventory) |
|---|---|
| a gathering's rule, a book's collecting rule | `Queries/ReadingAssembly.swift` (the rule's compile and its group-by), `Queries/CollectingQueries.swift`, `Operations/Operations+Intake.swift` (does this tagging reach this rule), `Domain/SearchComposer.swift` and `Domain/SearchTagAssociation.swift`, `Queries/ShelfQueries.swift`, `Queries/GatheringMintQueries.swift`, `Queries/MCPGrantQueries.swift` |
| a lane's rule | `Queries/LaneQueries.swift`, `Queries/ReadingAssembly.swift`, `Operations/Operations+Lanes.swift` (`moveNoteToLane`), `Domain/RuleEditing.swift` |
| every id a book or gathering stores, at a wing move | `Operations/Operations+WingBookMove.swift` (`adoptReadingTags`) |
| the collect door's plan | `Operations/Operations+SmartCollect.swift` |
| a book's tagging list (`auto_tag_ids`) | `Operations/Operations+Intake.swift` (`applyAutoTag`), `Operations/Operations+Reading.swift` (the write's liveness check) |
| a stored group-by (`grouping_tag_id`) | `Queries/ReadingAssembly.swift` |
| the label of a term or a list entry | `Queries/TagQueries.swift` (ids → paths), the MCP door's rule read (`Sources/VariorumMCP/MCPBookRules.swift`, `MCPWriteTools.swift`) |
| an Arrivals row's "tagged …" | `Queries/ArrivalQueries.swift` |
| the Index's group choice (one Mac, never synced) | `App/Variorum/Variorum/Features/BookView/BookIndexGrouping.swift` reads it: fixed in the core read it calls if it calls one; otherwise the one line is asked of that file's owner (the polish round) through the coordinator, before batch 2 ends |

**The form of every change:** the stored id is resolved in Swift before the existing statement binds it; no statement's shape and no wing predicate changes. A term whose class is deleted reads exactly as a deleted term reads today.

**Three rules for the sites that do more than read:**
- *A site that ACTS with a stored id acts with the root.* A lane's move applies the root to the note; a book's tagging list applies the root; the collect door plans with roots. (`Operations+Lanes.swift`, `Operations+SmartCollect.swift`, `Operations+Intake.swift`.)
- *A site that VALIDATES ids being written* (a rule, a set of lanes, a tagging list) accepts a retired id whose root is live and stores it as given — it is usually the stored value coming back unchanged — and refuses a deleted class as it refuses a deleted tag today. Nothing is normalized at write.
- *The wing move is the one existing rewrite, and it follows the root.* `adoptReadingTags` (`Operations+WingBookMove.swift`; reached by a book's move, a wing's whole move and the AI door's book move) already re-points every live id in a rule, a lane, the tagging list and the group-by to the destination wing's same-path tag. A retired id is resolved first and adopted by its ROOT's path, exactly as a live id is; otherwise the moved book would keep naming a tag left behind in the source wing, its positive terms would match nothing and its "not" terms everything.

**An id handed in by an AI client** (where a tool takes an id rather than a name) is resolved the same way: a client holding an id from before the fold keeps working. PROVISIONAL; MCPSpec is read in full by that batch's cast before the line is written.

**Not built, held for her:** a fold replays no intake. A living book collecting by the survivor never heard the taggings made with the other copy before the two met; from the fold on it hears every tagging. Gatherings, assembled at read, show those notes at once. Whether a fold should make such a book catch up (which rings Arrivals) is a product call.

**What an AI client sees:** exactly what the gathering shows, so it follows with the rule; a term naming a retired copy reads to the wire as its survivor's name. No tool, grant or sentence of the door changes (MCPSpec read in full by that batch's cast first).

## 8. The heal (R-1186-9), the plain case only — and B2, its companion

Built last, in the small-units batch, as one package with B2; **dropped whole to the residual ticket if the build finds it complex (her amendment).** Nothing else in this design depends on it.

Migration **`v1_41_heal_past_tag_folds`**, its own commit. A DELETED tag T (no pointer) is given `folded_into = S` only when ALL of these hold — each one is evidence of a fold, and a pair that fails any is left exactly as it is:

1. a LIVE tag S stands at T's `(wing_id, path)`;
2. S's `created_at` is earlier than T's `deleted_at` (the sitting's telling-apart);
3. the server has accepted both, and S's recorded `server_seq` is BELOW T's — S stood on the server before T's death reached it. *(Corrected by the build: this is NOT clock-free in the one direction that matters — a delete made OFFLINE can reach the server AFTER a twin that was pushed first, so an unworn deleted tag passes tests 1–3 and test 4 is vacuous for it. The case that dropped the unit; VX-1325.)*;
4. no application of T that died on T's own `deleted_at` lacks a live application of S on the same note or block. Her delete cascades every wearing onto that stamp; a fold re-points them and tombstones only the ones whose target already wore the keeper.

`updated_at` is untouched, so two devices write the same bytes; colour rule 1 runs for the pair. The write is an ordinary local write and is enqueued by the outbox trigger. Rules, lanes and lists that named T then read as S through §7.

**B2 — a loop is broken by rank.** The heal is the only writer of a pointer against K's order (the old rule kept the smaller id, which may be the later-created copy), so it is the only source of a loop. After a retirement lands, the chain from its target is walked; if it returns to the retired row, the member K ranks first is made live again (`deleted_at` and `folded_into` NULL, enqueued) — **unless a live tag already stands at its `(wing_id, path)`, in which case it is not revived: its pointer is set to that live tag instead**, so the live-unique index can never refuse the repair. Every device that sees the loop does the same thing. B2 runs before the settle.

**Left as they are, each a line on the residual ticket, none waited for:** a fold whose survivor was edited after the fold (its recorded seq is then above the retired copy's — the safe direction); a fold whose retired copy lost wearings to the old cascade (test 4 fails); a pair whose stamps come from clocks that disagree by more than the gap between them; a re-made tag that a fold then retired (both copies dead); wearings a past fold already took; **and a device that has been offline since before an old fold and still holds the retired copy live — its catch-up meets a plain old tombstone, and its unpushed wearings of that copy die with it, as they do today, unless another device healed and pushed first.**

## 9. The seed stamp (R-1186-10, VX-1171)

`SampleLibrarySeeder` mints each sample book's reserved tag outside `underClock`, so its stamp is install time. Existing copies keep their old stamps and therefore keep on every later join. Premise re-checked before the edit: nothing reads a tag's `created_at` but K, the drain's order and the heal's test.

## 10. The edges

Every row ends its batch FIXED with a named pin, or SAFE with its mechanism in the record. E1–E16 are the VX-1151 memo's table and stand as written there (E8–E10 and E12 now by the pointer as well as by order). Added:

| # | Edge | Expected |
|---|---|---|
| E17 | R2 by hand: the keeper is coloured after the retirement was pushed; a device wearing the duplicate on an unpushed application pulls the retirement first | the application ends on the survivor, both devices |
| E18 | R3 by hand: the retirement reaches the duplicate's device as a reject over its acked, dirty, coloured copy with a fresh application in the same call | the application and the colour both end on the survivor |
| E19 | R4 by hand, three devices, both id orders | the note wears the tag once |
| E20 | A retirement arrives whose survivor is not yet visible | the pull stalls at it and lands both next round; no row dies |
| E21 | Her delete of a tag races a fold of the same tag, both server orders | converged; a live tag of the path stands; the wearings she never saw are on it |
| E22 | Her delete of the SURVIVOR while a device still holds applications under the retired copy | they take the delete's stamp |
| E23 | Three copies; two devices fold the middle one into different survivors | one live root; every chain ends at it |
| E24 | A sub-tag filed under the retired copy | re-parented; a rename and a delete of the survivor carry it; the undo of its own delete finds a live parent |
| E25 | Colour: coloured after retirement elsewhere; both coloured; cleared on the survivor after a carry | carried; the keeper keeps its own; not re-carried once the retired copy is spent |
| E26 | A fold made by an earlier build against K's order, met by a device still holding the retired copy live — tombstone before the survivor, survivor before the tombstone, and with a stall between | the survivor stands; no loop; nothing retired into a deleted tag (B1) |
| E27 | A loop, injected — and the same loop with a third live copy at the path | before B2: unresolved, nothing moved or stamped (F3). With B2: the first-ranked member lives on every device; with the third copy, it is pointed at that copy and no index refuses |
| E28 | The seeded-furniture fold, the sample-library dedupe, the wing mend's tag adoption, the Journal keeper | each unchanged: named pins stay green unmodified |
| E29 | `tag` and the purge | never a root, never in a family (pinned) |
| E30 | A book or gathering whose rule, lane, tagging list and group-by each name a retired copy is moved to another wing | it shows the same notes after the move; every id was adopted by its root's path |
| E31 | A note put back, or an untag undone, under a tag a fold retired meanwhile | filed under the survivor at the write itself (`Operations+FoldedWearings.swift`); the pre-pass stands as a belt behind it |
| E32 | B1's test: her Undo of a delete, then a pull that replays the delete beside a newer same-path tag | the ordinary fold by K runs; nothing provisional is pushed |
| E33 | The heal's four tests, one pin each for a pair that must NOT heal: delete then re-make on one device; re-make on a device whose clock lags; a sample tag restored with its old fixed stamp; a same-named tag made offline elsewhere and pushed after the delete; a delete that took wearings | none is healed; the plain fresh-install fold is |

## 11. The bar

- **`TagPathFoldSoakTests` with no known issue left in it:** `knownRed` empty, I5 un-armed, on the default run AND on seeds 1–1000 (recorded). Two invariants are added to its oracle before the build, so the pointer's own promises are soaked too: **I6** — for every path with no delete, every tag id ever minted at it resolves, on every device, to the one live tag of the path; **I7** — no live application is filed under a dead tag on any device (sub-tags are outside the generator; F4's sub-tag half is pinned by E24). The generator gains nothing else in this run (no hierarchy, no rename: VX-391's class).
- The convergence pins beside it: `TagPathDrainConvergenceTests` with its armed assertion un-armed; `TagPathFoldTermsTests` un-armed and widened to a rule with "not", a book's hearing, the tagging list, group-by, an Arrivals label and a shared gathering's reach; the VX-1151 brief's pins (a)–(h); E17–E29.
- Red-on-old by behavioural revert, separately, for: the trigger guard, the one dedupe rule, the overlay's pointer, colour rule 1, the drain's order, the hold, B1; and B2 with the heal.
- Existing tests that change on purpose, each named in the batch record with its reason: `SyncRepairTests.duplicateTagPathsKeepTheLexicallySmallerID` (the keeper), `TheDrainOrderTests` (the comparator), the armed known issues in `TagPathDrainConvergenceTests` and `TagPathFoldTermsTests`; `aRejectDeliveredRetirementCascadesTheStrandedApplicationBeforeTheKeeperArrives` stays green and is renamed for what is now true.
- The whole core package; then the gate the coordinator names (core, the whole Mac, the phone suites).

## 12. What this run does not build

What a deliberate delete does and says (VX-1323: `deleteTag`, the unused sweep, their words and their undo are untouched here); rewriting any rule, lane or list; reviving wearings a past fold already took; tag hierarchy and rename in the soak (VX-391); the by-hand reconnect and Put back (VX-238).

**For the tag-delete build, how to tell the two apart:** `folded_into IS NOT NULL` — sync retired this copy and the resolver gives what it became; `deleted_at IS NOT NULL AND folded_into IS NULL` — a delete. Notes for it: the delete's undo should refuse a row that carries a pointer (it is excluded today only because the stamps differ), and should find a revived child's parent through the resolver (it requires a live `parent_id` today); "still named by something" must count a reference to a retired copy as a reference to its survivor (use the resolver); D-6's by-name leg is its to keep or end; and where her delete of a tag loses the row to a fold of the same tag (W5: local deleted, server retired), the tag lives on as its survivor — whatever the delete removed beside the tag (R-1186-1's lanes and gatherings) was removed for a tag that still stands, which that build must decide how to treat.

## 13. For the cold reader (the questions as they were asked; answered in `design-read-opus.md`)

You are asked to break this, not to bless it. Check it against SyncSpec in full and against the randomized test's script and oracle (`Tests/VariorumCoreTests/TagPathFoldSoakTests.swift`), and answer:

1. Is there a weave of the soak's acts (mint, delete, delete-and-remint, wear, untag, colour, clear, pull, push, half-landed push, clock offsets, two or three devices) on which I1–I7 would be red under this design? Give the script.
2. Is there a road outside the soak's acts — the visibility band, a mirror reset, a lost ack, a restore, the wing move, the seeded-furniture fold, the sample-library dedupe, the Journal keeper, the purge — on which a tag, a wearing, a colour or a rule's meaning is lost, or two devices stay different?
3. D-2: can the foreign key stall a pull for good? Name the road.
4. D-3: does any existing reader or test rely on the cascade firing for a tag tombstone that would now carry a pointer?
5. W5: is any merge pairing wrong, or missing?
6. B1 and B2: are they sufficient for a history holding folds made by the smaller-id rule? Is either reachable in a way that harms a store with no such history?
7. The colour rules: a road on which her chosen colour is lost, or on which her clearing is undone beyond the recorded window.
8. Anything here that contradicts SyncSpec as written, beyond the lines §3 and §5 say will be amended at closeout.

Findings as BLOCKER / MAJOR / MINOR with the mechanism traced; a suspicion without a trace is marked as one.
