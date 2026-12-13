# VX-1186 — the cold design read (Opus)

Read in full: `notes/plans/vx-1186/design.md`, `design-sitting.md`, `notes/plans/vx-1151/memo-tag-fold.md`, `notes/SyncSpec.md`, CLAUDE.md with its loaded canon (OverallModel §4–6 and §9 included), the five named sections of `notes/plans/vx-1151-execution-plan.md`, `Sync/Repairs.swift`, `Sync/SyncEngine.swift`, `Sync/Merge.swift`, `Persistence/Triggers.swift`, `Operations/Operations+Tag.swift`, `Domain/RuleGrammar.swift`, `TagPathFoldSoakTests.swift`, `TagPathDrainConvergenceTests.swift`, `TagPathFoldTermsTests.swift`, `Support/ProductionRound.swift`. Read in part (the named functions and every tag read): `Sync/SyncSchema.swift` (the `tag` entry, `SyncRow.apply`), `Sync/PurgeJanitor.swift` (`collect`), `Sync/PurgeFamily.swift` (`deleteOrder`, `expand`, `deleteLocal`'s tail), `Sync/SeededFurnitureDedupe.swift`, `Sync/SampleLibraryDedupe.swift`, the fake server's `push`/`pull`, `FaultInjectingTransport`'s push faults, `SyncRepairTests`' tag.path pins, `Queries/ReadingAssembly.swift` (`ruleSQL`), `Operations+Intake.swift` (`intakeAfterTagging`, `appliedTag`), `Operations+WingBookMove.swift` (`adoptReadingTags`, `moveWingContents`), `Operations+WingMove.swift` (`relocateNote`, `repointPostTags`, `adopt`), `Operations+SmartCollect.swift`, `Queries/UnusedTagQueries.swift`, `Models/Tag.swift`. Not read: the remaining read-side sites of §7's table (MCP files, ArrivalQueries, LaneQueries, ShelfQueries, SearchComposer) beyond grep, and the rest of the app target. No test was run (the coordinator called a quiet window; none was needed — the design is unbuilt, so a run could only test today's code, whose facts below were read directly).

Counts: 0 BLOCKER · 2 MAJOR · 13 MINOR · 1 SUSPICION. No weave of the soak's own acts was found that turns I1–I7 red under the design as written; the two MAJORs are on roads the soak does not play.

## Findings

### MAJOR — A wing move turns every retired-copy term dead, so a gathering's "not" widens and a rule stops matching after a deliberate move (R-1186-2 broken; the site is missing from §7's inventory)

Mechanism. `Operations+WingBookMove.swift`, `adoptReadingTags` (called by `moveReadingToWing`, `moveWingContents`, and the MCP book-wing move through the same function): every rule term, lane rule, outflow id and `grouping_tag_id` is re-pointed BY PATH into the destination wing "only where they name a LIVE tag of `sourceWing`"; its `resolve` returns the stored id unchanged when `tag.deletedAt != nil`. A retired copy T is dead, so the term keeps naming T. After the move:

1. The rule names T; §7's resolver gives T's root R, which lives in the SOURCE wing (folds never cross wings).
2. `ruleSQL`'s tag term requires `applied.wing_id = root.wing_id`. The moved book's notes now wear destination-wing tags (`relocateNote` → `repointPostTags` adopted them by path), so the positive term matches nothing and `NOT T` matches every note.
3. `moveWingContents` then retires the whole source vocabulary as plain tombstones (DELETED, no pointer), so R's class is deleted and T reads as a deleted term for good.

Before the move, the design makes T read as R (the term works); after the move it is dead. What the gathering shows changes, and through a shared gathering with `not` what an AI client can read widens: the exact outcome R-1186-2 and D-2's own rationale name. The book's outflow and grouping behave the same way.

The design's §7 says "no statement's shape … changes" and D-4 says stored ids are "NEVER rewritten". But this site already rewrites live ids by design (R-13id-6), so the "resolve before the statement binds it" form does not tell an implementer what to do here. A grep of "every statement that looks a stored id up in `tag`" misses it, because the lookup is `Tag.fetchOne(db, key:)`, not SQL.

Smallest change: add `adoptReadingTags`, with all three of its callers, to the inventory. Rule that its `resolve` reads a stored id through the resolver first, so a retired id whose root is a live source-wing tag is adopted by the ROOT's path and the term is rewritten to the destination id, as a live id's is today. State that this is the move's existing rewrite and not an exception to D-4. Add an E-row: a rule, a lane, an outflow and a grouping each naming a retired copy, then the book moved, then the same notes shown.

### MAJOR — The heal's test heals the very cases the design lists as "not healed", so a tag she deleted and later re-made can be healed onto the re-made one (R-1186-9, R-1186-6)

§8's test: T is DELETED (no pointer), a LIVE S stands at T's `(wing_id, path)`, `S.created_at < T.deleted_at`, and S is server-accepted. The "Not healed" list then names two classes this test does NOT exclude. It heals them, in the forbidden direction:

- **A sample tag she deleted and then restored through Help while its stamp was the publication date.** She deletes `machiavelli` (T; `deleted_at` is in 2026). On a pre-R-1186-10 build, Help ▸ Restore re-mints the reserved tag under `underClock(book.clock)` (`SampleLibrarySeeder`, premise 2 of the VX-1151 record), so N has `created_at = 1532-01-04…`. Once N syncs, every condition holds (N live at the path, `1532… < 2026…`, N server-accepted), and the heal writes `T.folded_into = N`. Rules, lanes and lists that named her deleted tag now follow the re-made one, and colour rule 1 moves T's colour onto N. That is deterministic, not a rare race.
- **Clock skew between the delete and the re-make.** The design files this under "not healed". The test errs both ways: a fold whose survivor's clock ran ahead is missed (the safe direction), and a delete followed by a re-make on a device whose clock lags is healed (the unsafe one).
- **A third road, untraced by the sitting.** A same-path S is made offline on another device BEFORE her delete of T there. The old build never folded them (T was dead when S arrived), yet `S.created_at < T.deleted_at`, so the heal attaches her deleted tag's references to S.

R-1186-9: "A tag you deleted and later re-made is not touched." Its amendment makes the hard cases a residual. A residual should mean "not healed", not "healed wrongly".

Smallest change, either of:
- **(a)** Narrow the test with the delete's own signature. Her delete cascades T's live applications onto `T.deleted_at`, while a fold re-points them and tombstones only the ones whose target already wears the keeper. So heal only when every `post_tag`/`block_tag` row of T dead on `T.deleted_at` has a live same-target twin under S. Exclude the sample books' reserved paths outright. This errs toward "not healed" for R2-damaged folds, which is the safe side.
- **(b)** Correct the list to "may be healed wrongly" and put that to her before the build.

## SyncSpec and canon contradictions, and minor findings

### MINOR — B2's revival can violate `uq_tag_path_live` and wedge a device's pull for good

"The member K ranks first is made live again (`deleted_at` and `folded_into` NULL, enqueued)." When a live tag already stands at that `(wing_id, path)`, this UPDATE fails the live-unique index inside the apply transaction. The batch rolls back, and every later round replays the same batch. The device never syncs again (I1 red).

Road (old history only):
1. Heal pointer T→S, pushed by device A.
2. Device C still holds T live and pulls S while T's healed row sits inside the visibility band. B1 does not fire, because T is not in the batch. K folds S→T, and C pushes it.
3. Device D had already folded S into an older third copy N (S→N).
4. D merges S→T over its own S→N. W5's "two different survivors land as the server's" applies, so S→T lands.
5. D now holds the loop T→S→T while N is live. The revival of T collides with N.

The road is rare, but the outcome is total. Smallest change: the revival goes through W1. If a live tag stands at the path, the K-first loop member is not revived; it is re-pointed at that live tag, or folded against it by K.

### MINOR — F4 and I7 promise no live sub-tag under a dead tag, but the settle's "R deleted" arm leaves sub-tags as they are

§2's F4 ("no live application and no live sub-tag stays filed under a dead tag once a batch has settled", "each pinned") and §11's I7 say no live sub-tag stays under a dead tag. §5's R-deleted arm says "Sub-tags are left as they are (… VX-391 owns that class)". `deadParentStamp` has no `tag` case, so a child made offline under a deleted parent stays live.

The soak cannot see this (no hierarchy), so the I7 pin is vacuous on sub-tags and a named F4 pin would be red. Smallest change: scope F4 and I7 to applications plus sub-tags of a LIVE root, and leave deleted roots to VX-391.

### MINOR — The order of the settle among the post-batch repairs is unspecified, and two existing repairs read applications under a dead tag differently

W3 runs the settle post-batch, but §5 does not say where in `runPostApplyRepairs` (keeper → mend → sample dedupe → OWNED → Welcome → furniture). Two consequences of placing it late:

- **The mend.** `relocateNote` → `repointPostTags` joins `tag t ON … AND t.deleted_at IS NULL`, so an application still filed under a retired T is skipped. It stays in the source wing, and a later settle moves it to R there, while the note now sits in the destination wing: a cross-wing application, and the note wears nothing in its own wing.
- **The sample-library dedupe.** Its engagement read (`post_tag … AND tag_id NOT IN (seedAuthoredIDs)`) counts such an application as "a tag beyond the reserved one", so both copies are kept.

Smallest change: rule that the settle runs first, before the Journal keeper. Name it in E28.

### MINOR — The settle's occasions never visit local revival roads

`restoreContainer`, `restoreBlock`, This Note's Tray's Put back and the MCP undo of `remove_tag` all revive an application row as it was. A fold may have retired its tag meanwhile, which leaves a live application under a retired tag with no batch landing anything. It settles only when the device's own echo comes back through W2 at its next pull, and never while sync is off. Until then the note reads as untagged for that path, and gatherings and the intake listener miss it.

This is the same picture as today, but F4 and §5 ("the only place anything is moved off a dead tag") claim more. Smallest change: run the settle inside those operations, or record the window.

### MINOR — The settle's R-deleted arm and W2 disagree on where a dead application is filed, which matters to the delete's undo

- W2 (arrival): the row "is filed under the deleted root and takes its stamp".
- Settle (a local live application under T, root R deleted): "stamped dead with R's own `deleted_at`". Nothing is said about `tag_id`.

`revertTagDeletion` revives applications `WHERE tag_id = R AND deleted_at = stamp`. A wearing her delete took through the class, but still filed under T, is therefore not brought back by Undo Delete Tag. Two implementers will also write different bytes (CAS converges them, with churn). The same question is open for the dedupe's loser: re-filed to the root, or left. Pick one rule for every site.

### MINOR — Her colour choices can be lost or undone beyond the recorded window

- **(a) A stale device's older colour beats her newer clear.**
  1. Device Z, offline, colours T (later retired) with c.
  2. Elsewhere the carry ran, rule 2 spent T, and she cleared R's colour.
  3. Z syncs. W5 arm 2 rides c onto the retired T, and rule 1 carries c onto R again.

  Her clear is undone by an act made before it, at any later time. That is not "between a carry and the round trip".
- **(b) A clear made on the copy she saw does not carry.** W5 arm 2 rides the local value whatever it is, NULL included. A clear on T made before she learned of the fold rides as NULL, and rule 1 carries only non-NULL, so the survivor keeps the colour she removed.
- **(c) The machine's carry can replace her own colour on the survivor.**
  1. Device X carries c onto R (R was NULL there).
  2. At the same time she sets R to c2 on device Y.
  3. If X's push lands first, Y's push is rejected and merged server-wins, so R = c.

  E25's "the keeper keeps its own" is then false.

None of these is in the soak (I5 skips paths with a clear and paths with two coloured copies). Smallest change: record (a)–(c) beside D-5's cost for her. For (c), a carry could be refused when the survivor's server row moved since the device last saw it.

### MINOR — B1's provisional state is not always overwritten: an echo-skipped dirty rival ships it, against K

1. Her Delete Tag of T is pushed. Its Undo revives T locally: live, dirty, at the same `sync_version`.
2. The next pull replays T's own tombstone, which puts T in the arriving-dead set, and a live same-path N arrives (made elsewhere after the delete).
3. B1 retires T into N with no new outbox row, but T is already in the outbox.
4. T's echo is skipped by the stale guard (`syncVersion > local.syncVersion` is false).
5. The push sends "T retired into N" and it is accepted.

Her undo becomes a retirement into the newer N, where K would keep T. Nothing is lost, and N is on the server. But §5's "a provisional local state the rival's own arriving row overwrites" is false here, and so is R-1151-3's keeper. Smallest change: B1 applies only when the rival is clean, or B1 writes the provisional state only when the arriving dead row's version is newer than the local one.

### MINOR — B1 and the heal leave an old-history R2 shape uncovered, and it is not on the residual list

1. Device C has been offline since before an old smaller-id fold, still holds the retired copy T live, and has unpushed wearings on it.
2. C's catch-up applies T's plain old tombstone before the survivor S (`seq(T) < seq(S)`).
3. T lands DELETED, so the cascade fires and the wearings are lost. B1 never fires, because when S arrives T is already dead.

The heal cannot help on C, because C's T is live at migration time. It helps only if another device healed and pushed before C's catch-up. Whether her phone's offline wearings survive therefore depends on which device she updates first. Same as today, so not a regression. Add it to §8's list.

### MINOR — A rename racing a fold: W5 arm 1 retires a tag whose name no longer collides

1. Device X folds T into K at path p.
2. Concurrently, she renames T to q elsewhere, which lands first.
3. X's retirement is rejected. The overlay carries `deleted_at` and `folded_into` over the server's live T, now named q, and lands it retired into K.

Her q tag disappears into p: its wearings move to p and rules naming it read as p. §5's "its path already agrees" is false here. It is the rename class (VX-391), but it is not recorded. Smallest change: overlay only when the server's `(wing_id, path)` still equals K's, otherwise take the server's row. Or record it.

### MINOR — "The marker fences the fold's meaning" is not true of marker-16 builds cut before the fold

Main has spoken marker 16 since PR #46 without `folded_into`. Such a build (an installed Debug build, or a phone build installed from main between that PR and this one) passes the lockstep check against the deployed marker-16 mirror. It then throws `SyncError.unknownColumn` from `SyncRow.apply` on the first pulled `tag` row, which always carries the key. The failure is visible, not silent, but it is not §12's refusal grammar. A whole-row push of a tag by such a build would also send no `folded_into`.

The mirror artifact is still undeployed, so the cheap fix is to have it set marker 17 (and `lockstepVersion` 17) with the column, so those builds get the clean refusal. Alternatively, the deploy checklist proves no pre-fold marker-16 build exists on any device.

### MINOR — The new PLAIN column changes the E2EE disclosure envelope, and the design does not say so

The mirror's names and paths are AES-GCM with random nonces, so the server cannot tell that two tags have the same name. `folded_into` states it: this encrypted tag had the same `(wing, path)` as that one. Today it can only be inferred from application re-points.

SyncSpec §3 makes the plan file's disclosure list the record for every plain column. "An id: structure, never words" is true, but it is not the whole disclosure. Add one line to the list.

### MINOR — A fold does not replay intake, so a book collecting by R misses notes tagged with T before the fold

Intake is event-driven (`intakeAfterTagging` runs at `insertPostTag`), and the settle's moves are repair writes, which fire no intake. Suppose a living book on device Y collects by R, and on device X she tagged notes with X's copy T before the copies met. After the fold those notes wear R but were never heard by the book.

Her option text for R-1186-2 lists "a book's collecting … behave as if the two tags had always been one". Gatherings, assembled at read, meet it; books, collecting by event, do not. Today is the same. The design should say whether this is inside the bar (a catch-up for living books whose rule hears a moved application, decided once per class) or outside it, and ask her.

### MINOR — SyncSpec lines the design contradicts without naming them

Detail under question 8 below.

### SUSPICION — `enqueueSuppressedCascadeVictims` still runs for a landed retirement and can re-enqueue unrelated dead rows on the same stamp

`writeResolvedRow` appends every live→dead `tag` to `tombstonedParents`, and the victim sweep matches `deleted_at = stamp`. With no cascade, a same-stamp match is only what a folding device's dedupe tombstoned on that stamp. Today's `repairTagPathCollision` uses ONE stamp for the retirement and its dedupe tombstones, so those rows would be re-pushed (harmless churn: rejected and merged equal). W3 says direction 1 "skips it". Make the skip explicit (key it on `folded_into IS NOT NULL`) rather than relying on there being no victims.

## The design's §13 questions

**1. A soak weave red on I1–I7?** No road found. What I checked:

- R2: the pointer, the trigger guard and the settle move the application whatever arrives first.
- R3, through the reject: W5 arm 2, D-2's defer when the keeper is not local, and B5's base-0 defer.
- R4: one dedupe rule, traced across three devices in both id orders.
- R1: D and H, including a delete rejected because the server's copy was retired (it merges RETIRED, the hold releases, and the recreation folds with the keeper, so a live tag stands).
- I3: in a world with only new builds, a recreation can never reach a device before the tombstone it follows (one push's rows exit the visibility band in seq order, and H holds a rejected delete).
- I5: rule 1 is state-driven; with one coloured copy and no clear I found no loss.
- I1: the stale-colour ride and rule 2 cannot ping-pong.
- I7: on applications, holds at quiescence. On sub-tags it is vacuous (finding above).
- The soak's `halfPush` meeting H's extra cut: the fault lands less than intended, which is harmless.

**2. Roads outside the soak.**
- The wing move: MAJOR.
- The heal: MAJOR.
- Restores and Put back, and the order of the settle against the mend and the sample-library dedupe: MINOR findings.
- Lost ack and duplicate delivery: traced convergent (a rejected echo merges equal; the hold releases next iteration).
- The visibility band: D-2's one-round stall, and B2's reach (finding above).
- Mirror reset: the same dangling-referent class every FK already has (question 3).
- The purge: E29 holds (`collect` and `deleteOrder` hold no `tag`, and nothing physically deletes a tag row; grep found none).
- The seeded-furniture fold: unchanged. It reads the rule's tag by path at any liveness, and `repointKeeperRule` still rewrites a seeded keeper's term naming a dead row of the path, a retired copy included: an existing machine rewrite, which E28 keeps.
- The Journal keeper: unaffected.
- Sample-library dedupe: correct only if the settle runs first (finding above).

**3. D-2: a permanent stall?** No road found in a store this design writes. Keeper-ordered pointers always target a row drained earlier (D). A rejected or deferred keeper is already on the server. B1's provisional pointer targets a row in the batch. B2's revival removes pointers. The heal targets a server-accepted row. The one road to a dangling pointer is the mirror-reset class, which every FK already shares:
- a data-table truncate without every device re-initializing, after which a device folds an arriving copy into its own clean, never-re-pushed keeper; or
- a heal on a device whose `sync_row_seq` outlived a server truncate.

The stall then blocks that device's whole pull, and the janitor's orphan heal never acts, because tags are never in the purge ledger. State it that way rather than "cannot".

**4. D-3: anything relying on the cascade for a pointer-carrying tombstone?** No production reader found. `revertTagDeletion` relies on the cascade only for her deletes, which carry no pointer. Direction 1's victim sweep: see the SUSPICION above. Tests that will legitimately change:
- `SyncRepairTests.duplicateTagPathsKeepTheLexicallySmallerID` (it asserts the smaller-id keeper);
- `TheDrainOrderTests` (by its own doc, red when the comparator changes);
- the armed known issues in `TagPathDrainConvergenceTests` and `TagPathFoldTermsTests`.

`aRejectDeliveredRetirementCascadesTheStrandedApplicationBeforeTheKeeperArrives` stays green (B5 defers first), but its name describes the old mechanism.

**5. W5: pairings.**
- Wrong for a rename race (arm 1 retires a tag that no longer collides): finding above.
- Arm 2 carries a local NULL as well as a colour: question 7 (b).
- Missing: no pairing names what happens to her deleted tag's removals when "local deleted against server retired lands retired" erases her delete. The tag-delete build's removals (R-1186-1) would then have taken lanes and gatherings while the tag lives on as K. A note for VX-1323.
- The other pairings traced deterministic.

**6. B1 and B2 for old-history folds.**
- B1 is sufficient for the R1 shape and for the survivor-before-tombstone order within one batch, a stall included.
- Neither covers the tombstone-before-survivor order on a device still holding the retired copy live (finding above).
- B2 is reachable only through a heal pointer plus a band window. Its revival can collide with a third live copy (finding above).
- Harm with no history: B2 is unreachable. B1 can ship a provisional pointer through an echo-skipped dirty rival (finding above). That is not a loss, but K is overridden.

**7. Colours.** Three roads, finding above: (a) a stale device's older colour undoes her later clear, at any time; (b) her clear on the copy she saw never reaches the survivor; (c) a machine carry racing her colour set on the survivor can win.

**8. Contradictions with SyncSpec beyond what §3 and §5 say will be amended.**
- §7, "repair writes enqueue their outbox rows explicitly … Every repair test must assert the outbox row exists": B1's write deliberately has none.
- §7's orphan repair:
  - direction (2), a live child "joins the parent's cascade with the parent's exact stamp": W2 re-files it and gives it the ROOT's stamp;
  - direction (1) is skipped for retirements;
  - neither is named as amended.
- §12, "A change that alters the meaning of an existing synced column is a redesign-level event": `tag.deleted_at` no longer always means a delete with a cascade. That belongs in SyncSpec before code, with the fence analysis (the marker finding above), not as an additive column.
- §3, "cascade triggers … pre-produce the same child rows": now true only for a tombstone without a pointer.
- §9, "sync ordering authority is `server_seq` exclusively": D now orders the drain by a wall clock. The OWNED rank and the Journal belt are precedents, so this needs one sentence, not a fix.
- §3's disclosure record: see the E2EE finding above.
- Also stale after the build: the Journal keeper's doc ("the tag.path pattern — the smaller id keeps"), and §9's premise "nothing reads a tag's `created_at` but K" (D and the heal read it too).

## Where two implementers would build two different things

1. Where the settle runs among the post-batch repairs, and whether it runs in the push path's per-chunk pass (W3 says "a pull, a merge, a reject").
2. Whether a dead application, in the R-deleted arm and for the dedupe's loser, is re-filed to the root or keeps its `tag_id`. Whether settle writes stamp `updated_at` (sub-tag re-parents, rule 2's clear).
3. What the resolver answers for a loop before B2 runs, and past its hop bound.
4. B2's revival when a live tag stands at the path. Whether a revived member's stale `path` is rebuilt, as `revertTagDeletion` does.
5. H's cut: after each qualifying deleted row, or after the last one (as `drainChunks` does for the Journal).
6. "Its path already agrees" when re-parenting a sub-tag whose survivor was renamed.
7. Local occasions for the settle: restores, Put back, MCP undo, and the undo of a delete whose parent was retired meanwhile (`revertTagDeletion` requires a LIVE `parent_id` and will not resolve T to R).
8. The wing move's rule re-point (MAJOR above), and every write-side validation that rejects a dead id: `setReadingOutflow`'s liveness check, the collect door's `liveTag(db, tagID)` over the planner's ids (`Operations+SmartCollect.swift`), `moveNoteToLane`'s `liveTag`. Under D-4's "nothing is normalized at write", must each accept a retired id with a live root, or apply the root? `Operations+SmartCollect.swift` and `Domain/RuleEditing.swift` are not in §7's starting inventory.
9. MCP tool inputs naming a retired id (`apply_tag(T)` refuses `tagNotFound` today). Should they resolve, or keep refusing?
10. Whether a fold replays intake for living books (the intake finding above).
11. The heal's write of `updated_at` ("untouched") and its outbox row. Whether colour rule 1 in the heal enqueues the survivor.
12. "The Index's group choice … asked of its owner through the coordinator": which file, and who changes it.
