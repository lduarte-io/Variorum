# VX-1186 — the tag fold: execution plan and record

**STATUS: OPEN 2026-12-13 — /architect-phase, an overnight run with the author away. Holds wave 2's `Sync/`-custody slot (the coordinator dec11's explicit grant). Branch `vx-1186-tag-fold`, worktree `~/dev/variorum-vx-1186`, the Pro.**

The rulings this run builds: `notes/plans/vx-1186/design-sitting.md` (R-1186-2, -9, -10, and the earlier R-1151-3, -8). The design: `notes/plans/vx-1186/design.md`. The evidence it starts from: `notes/plans/vx-1151-execution-plan.md`, batch 1.

## FOR A LATER READER

*Written at closeout, from the settled facts. Until then the state is section 7 (LIVE STATUS).*

## 1. The roster (the Linear sub-issue listing, read 2026-12-13 at kickoff — the listing is the roster)

| Ticket | What | Built by |
|---|---|---|
| VX-1178 | a note can lose the tag, or the tag can vanish, on four rare roads of the shipped fold (R1–R4) | batch 1 |
| VX-1156 | a fresh device's first sync can drop a chosen tag colour | batch 1 (the keeper and the carry) and batch 3 (the seed stamp) |
| VX-1172 | a rule, a lane or a book's tagging list that named the retired tag goes dead | batch 2 |
| VX-1171 | the sample books' tags tie on their fixed date | batch 3 |
| VX-1325 | past folds are healed once, the plain case only | batch 3 |
| VX-1187 | a fresh device may end with two Prince books (unverified) | batch 3: the confirm pin first |

Owed here from VX-1151's ladder (R1-F2): the stale `tag.color` comment in `Sources/VariorumCore/Sync/SyncSchema.swift` — batch 1.

## 2. The kickoff (2026-12-13)

Her kickoff message is kept verbatim in `notes/handoffs/vx-1321-handoff.md`, "Kickoff for the tag fold". Its binding lines, quoted:

- "Write the design first, as a file in `notes/plans/vx-1186/`, and have one Opus cold reader check it against SyncSpec and the randomized test before any `Sync/` line is written: every earlier attempt was stopped by a check, and a design read is the cheapest one."
- "The schema change is its own commit, before the code that uses it. The column rides the undeployed marker-16 event: amend `Server/supabase/19_vx1085_lanes.sql` and its deploy checklist in place, and SyncSpec §12's held entry. **Never run a deploy: the server is mine alone.**"
- "The design must say how a retired tag's row is kept from the purge while anything still names it (SyncSpec §9)."
- "The bar is the randomized test `TagPathFoldSoakTests` with no known issue left in it, and the convergence pins beside it."
- "What a deliberate delete does is not yours: it is the tag-delete build (VX-1323) … leave `deleteTag`, the unused sweep and their words as they are, and write down for it, in your record's FOR A LATER READER, how to tell a tag that sync retired from one I deleted."
- "This is an overnight run and I am away: do not wait for me. … What needs me is held and bundled for the morning while the rest continues; anything I should try with my own hands goes onto VX-1286."

**The cast (CLAUDE.md's standing default, confirmed by the kickoff):** Fable orchestrates; `opus-implementer` builds; `opus-reviewer` cold-reviews; no Fable review round. Every reviewer and every `Sync/` implementer reads SyncSpec in full first.

**The fence (hers):** this run owns `Sources/VariorumCore/Sync/`, the tag schema and its migration, `Domain/RuleGrammar` and the queries that read a rule's or a lane's tags. VX-1232 owns the lanes' and gatherings' faces and book pages; VX-1086 the Library, the sidebar and Settings ▸ Wings; VX-1170 the Takes and Compare boards and the editor seam. A line this run needs in another effort's file is asked through dec11 first. Agreed with dec11 on 2026-12-13: VX-1232 does VX-1231 (comment-only, `Domain/GatheringMint.swift`) in its own run; VX-1086's batch 1 edits wing comparisons in `Operations+Intake.swift`, `ShelfQueries.swift` and `Timeline.swift` as minimal hunks, and this run's batch 2 adds its resolve calls beside them without restructuring. Also granted to VX-1086 the same night: ONE hunk in `Queries.ruleMatchSQL` (`Queries/ReadingAssembly.swift`) — the wing predicate and its bound argument only, for the dangling-wing rule, with its pin — and the `livingBooks(db, wingID:)` line in `Operations+Intake.swift`; a changed signature is sent here in one line. Batch 2 merges main in first and adds its resolve call in that function beside the hunk. As written on its branch (`b859d8fb8`), relayed by dec11: `ruleMatchSQL(_ term:, wingID:, starredNoteIDs:)` keeps its signature; its bound arguments now BEGIN with three copies of `wingID` (the effective-wing comparison) and every later argument follows in its old order; `livingBooks` compares the effective wing with one argument. **Granted TO this run by VX-1232, through dec11:** batch 2 makes the one hunk in `App/Variorum/Variorum/Features/BookView/BookIndexGrouping.swift` itself (the `Snapshot` map, `fetch` filling it by one core call, the two matches of a stored id against the live tags), with its pin in that file's own hosted suite; no VX-1232 member plans an edit there, and a neighbouring hunk of theirs (an Outline heading id's spelling) would come to dec11 first. No objection to VX-1086's listed wing-comparison hunks elsewhere (`Operations+Shelf`, `+ReadingFilter`, `+Versions`, `+Ownership`, `+StarredGathering`, `TourQueries`, the book name guard).

## 3. The batches (strictly sequential; one agent at a time; a fresh `opus-implementer` per batch)

| # | Unit | Its evidence |
|---|---|---|
| 0 | The design, and ONE Opus cold read of it against SyncSpec and the randomized test | the findings file, each finding dispositioned here before batch 1's brief is written |
| 1 | **The schema event and the fold's write side** (`Sync/`), one unit in two sessions. **1a:** `v1_40`, the mirror artifact and its checklist, the resolver, the oracle's two new invariants, the keeper with the drain's order and hold. **1b:** the pointer retirement, the one dedupe rule, the settle, the merge overlay, the belt B1, the push's pre-pass | 1a: the schema's pins, and the randomized test's map equal to the one VX-1151's session 3a measured for this tree. 1b: the randomized test with no known issue on the default run and on seeds 1–1000; the convergence pins; red-on-old by revert for each mechanism; the whole core package |
| 2 | **The read side**: one resolver, and every stored tag id read through it (VX-1172, R-1186-2) | the sweep table, every row FIXED with a named pin or SAFE with its mechanism; `TagPathFoldTermsTests` un-armed and widened; the whole core package |
| 3 | **Three small units in one session**: the seed stamp (VX-1171), the heal with its loop repair B2 (VX-1325), VX-1187's confirm pin | a pin each; the heal and B2 dropped whole to the residual ticket if the plain case proves complex |
| L | The ladder over the whole diff (`notes/REVIEW_PROMPT.md` verbatim, a fresh `opus-reviewer` per round, up to five rounds) | findings and dispositions repo-first |
| C | Closeout: canon in the two-file shape, the final comment pass, the gate through dec11, the PR | the gate's own result lines |

**Sizing, said plainly for her:** two phase-sized units (1 and 2) under one theme, which is the guidance's ceiling, plus one session of three small riders (batch 3). Nothing is split.

## 4. Owed at the close (beyond CLAUDE.md's standing ritual)

- In the FOR A LATER READER: how to tell a tag that sync retired from one she deleted, for VX-1323.
- SyncSpec §7's `tag.path` line, §6's metadata row (the overlay), §12's held marker-16 entry; AppSpec §7's `tag` DDL and §6's trigger sentence; OperationContracts' dedupe sentence — each in place, one pointer.
- The residual ticket for what the heal does not reach (the sitting's amendment), seated under the residual umbrella.
- The morning bundle (section 9), and anything for her own hands onto VX-1286.
- The `Sync/`-custody slot released to dec11 with "nothing further owed" at the hard stop; dec11 then starts VX-1323.

## 5. Environment traps (binding; every batch brief carries this section verbatim)

- Work ONLY in `~/dev/variorum-vx-1186` on branch `vx-1186-tag-fold`. Never switch `~/dev/variorum` off `main`; never commit from it.
- Instance checks use the bracket form so the pattern cannot match itself: `pgrep -fl '[V]ariorum.app/Contents/MacOS'`, and discriminate by PATH (the test host matches mid-run). A real-store instance (`/Applications/Variorum.app`) is never quit or killed. No Release build and no `/Applications` act in this run.
- Headless `swift build` / `swift test` on the core package never needs the stage; a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`. EVERY `xcodebuild test` run and anything on screen needs a HELD stage claim: the ORCHESTRATOR requests it from dec11 (claim `vx-1186`) — an implementer never claims the stage itself; it ends its turn with the hosted runs listed as OWED and the exact `-only-testing` type list.
- Mac tests from `App/Variorum/`: `xcodebuild -scheme Variorum -destination 'platform=macOS'` with suite-level `-only-testing` (TYPE names — a file can hold several types — as a zsh ARRAY); confirm the "Test run with N tests" line; "Executed 0" is no verdict; "Restarting after unexpected exit" means a missing verdict. Never add a custom build configuration. zsh `pipestatus`. `xcodebuild build-for-testing` compiles without the runner and needs no stage.
- A build is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commits, never bypassed); the batch record's LIVE STATUS section written at the START and flipped in the same commit as each piece; unverified claims marked PENDING; synchronous foreground waits only (poll a log with a `grep -q … && break; sleep 5` loop — never end a turn waiting on a background run); never spawn subagents except ONE Sonnet at a time for external facts, read-only; commit before any behavioural revert, announce the revert in the record first, restore with `git restore --staged --worktree <file>` and verify by `git diff`.
- Other sessions share this machine and other worktrees share this repository: stage and commit by explicit path only, never `git add -A` or `git commit -a`.
- Commits: no attribution trailer of any kind. The repo is PUBLIC — every commit message and note is public copy; placeholder vocabulary for identifiers.
- **The server is UNTOUCHED this run.** No PAT use, no Supabase act, no deploy: the mirror artifact is edited as a file and never executed. Main's builds speak marker 16 and the production mirror is at 15, so the prod test road refuses — expected.
- The dev store (`io.lduarte.Variorum.debug`) is the only store any walk or test touches; `mcp__variorum__*` tools reach her REAL app and are never called.
- A fix needs a self-traced concrete mechanism; every bug-class fix lands with a red-on-old pin verified by behavioural revert; a pin green on both sides exposes the finding as hollow — record it, do not fix it. Ambiguity that does not gate the core: build the most spec-defensible option, mark it PROVISIONAL (ids `P-1186-B<n>-<k>`) with the alternatives beside it. Ambiguity that gates the core: STOP and report.
- Comments in code follow CLAUDE.md's comment rule (what is true now and why, at most one pointer; no dates, no her-words, no round ids, no tombstones).
- Out of this run's hands, STOP if reached: `deleteTag`, the unused-tag sweep, their words and their undo (VX-1323); any other §7 repair's rank; custody or keychain code; an editor-seam file; a face owned by another effort of the wave.

## 6. Binding principles — the 13b constitution, P-1…P-9 (copied byte-verbatim from the `/architect-phase` skill; binding in every batch, with the skill's applying notes)

- **P-1 — One capability registry.** Every user-facing act is declared
  exactly once: verb, scope (block/take/post/book), per-mode availability
  rule, its doors (menu / context / bar / shortcut / palette), and its
  refusal copy. Surfaces render their doors FROM the registry; gating is
  data, never per-view if-statements. A registry-walk test asserts every
  declared door exists and every rendered door is declared. This kills the
  D3/D4 class structurally — the capability matrix stays green by
  construction instead of by audit.
- **P-2 — Fire-and-DO (R115).** A rendered door either performs the act —
  including any mode-switch choreography, done visibly for the user — or
  delivers the operations layer's real refusal. A door that can never act in
  its context isn't rendered. Lecture-and-redirect is retired.
- **P-3 — One text surface, one liveness authority.** ONE TK2 surface
  component (live + read modes; one measurement brain — the width-gated
  remeasure; the shared canary) that every pane composes; the live editor
  core's identity machinery (`BlockRangeIndex`, crystallization) becomes its
  live mode, not a sibling implementation. "What text does this pane show,
  and is it live" is answered by ONE pure, unit-tested authority
  (`PaneTextAuthority`); views never re-derive it. Its invariants stated as
  code: exactly one live pane; the live pane is buffer-authoritative; read
  panes are projection-authoritative once caught up.
- **P-4 — Broadcasts carry signals, never decisions.** NotificationCenter
  may announce that something happened (mode changed, post opened); no
  listener derives business state or availability from a broadcast, and no
  flow's correctness depends on broadcast ordering. Cross-feature flows
  route through composition. (Stage 0's survey enumerates today's
  notification bus; Stage 1 disciplines it.)
- **P-5 — The friction doctrine (R116).** Repeated pushback against a rule
  marks an under-architected feature. The response is never another patch:
  write the feature's DESIGN MEMO — intended behavior whole, edge cases
  enumerated on paper, refusal wordings, undo story — get the author's
  rulings on the product-flavored edges, then build to the memo. Happy path
  ships first, but the edges are *decided at design time*, not discovered by
  the author. First two memos owed: **merge** and **the W ceremony**.
- **P-6 — The tutorial is the executable spec (R113).** The guided tutorial
  flow is the contract for every happy path. It stays green — automated
  where the harness allows, screenshot-walked otherwise — and any change
  that breaks a tutorial step is a regression by definition.
- **P-7 — Find bugs before she does.** Every layer keeps a proactive
  harness: the ops-layer soaks (exist), the board/view-model invariant soak
  (Stage 1), the registry walk (P-1), the per-batch scripted screenshot
  walkthrough. Red-on-old stays absolute: no bug-class fix without a pin
  that fails on the pre-fix code.
- **P-8 — Standing law, consolidated.** P1–P3 performance invariants bind
  the rebuilt layer exactly as they bind the substrate (invalidation ∝
  realized rows; one live editor; virtualized long views). Overlays, never
  rendering attributes. Chrome `fixedSize` texts always carry a `lineLimit`
  (the b6dae25 class). `Theme/VoiceControls.swift` is THE chrome vocabulary.
  Complexity lives in the store; restraint lives in the UI.
- **P-9 — No god objects in the frontend either.** A view model mixing
  board layout, text authority, and gesture routing splits by concern
  (`TakesViewModel` at 890 lines is the standing counterexample). Same
  hygiene rule as the substrate, applied where it was being waived.

**This run adds:** the fold changes no door and adds none, so P-1 and P-2 bind only by exclusion — nothing user-facing is routed around the registry; P-7 is this run's spine: the randomized test is extended BEFORE the build and the build lands only behind it; a class fixed here that recurs adjacent gets its sweep table (the read side's table is the first).

## 7. LIVE STATUS and ledger

| # | Item | Status |
|---|---|---|
| 0a | Preflight, the worktree, the in-flight row, the announce to dec11, the slot's grant | DONE (main `f71ee91c4`) |
| 0b | The design file | DONE (`ee4c54e74`) |
| 0c | The cold design read | DONE (`73b2831e8`) — 0 BLOCKER · 2 MAJOR · 13 MINOR · 1 SUSPICION |
| 0d | The findings dispositioned; the design amended | DONE (section 8, batch 0) |
| 1a | Batch 1a — the schema event, the resolver, the oracle, the keeper and the drain | DONE (tip `629f2cc14`) — verified by the orchestrator (below); its hosted suites are OWED to one stage window after batch 1b |
| 1b | Batch 1b — the pointer's write side, to the bar | IN-PROGRESS — a fresh `opus-implementer`; its record is `#### BATCH 1b RECORD` in section 8 (opened) |
| 2 | Batch 2 — the read side | NOT-STARTED |
| 3 | Batch 3 — the seed stamp, the heal, the Prince pin | NOT-STARTED |
| L | The ladder | NOT-STARTED |
| C | Closeout, the gate, the PR | NOT-STARTED |

## 8. Batch briefs and records

*(Each brief is written at its batch's seam and is the implementer's whole context — self-contained, naming required reading by section.)*

### BATCH 0 — THE COLD DESIGN READ: findings and dispositions (the architect, 2026-12-13)

One Opus reader (xhigh, no framing beyond the design's own section 13) read the design against SyncSpec in full and against the randomized test's generator and oracle. Its file is `notes/plans/vx-1186/design-read-opus.md` (commit `73b2831e8`), kept verbatim. **0 BLOCKER · 2 MAJOR · 13 MINOR · 1 SUSPICION; no weave of the randomized test's own acts found red on I1–I7.** No test was run by it (a coordinator QUIET window; the design was unbuilt). Every finding has a disposition; "design §n" means the design file was corrected in place.

| # | Finding | Disposition |
|---|---|---|
| M1 | MAJOR — a wing move leaves a retired-copy id naming a tag left in the source wing: positive terms die, "not" terms widen | **ACCEPTED.** `adoptReadingTags` and its three callers join the read side's inventory; a retired id is resolved and adopted by its root's path, as a live id is today (design §7, edge E30). Batch 2 |
| M2 | MAJOR — the heal's test heals three cases it must not (a sample tag restored with its fixed stamp; clock skew; a same-named tag made offline before her delete) | **ACCEPTED, the test narrowed.** Four tests, all required: a live twin; the twin's stamp before the retirement's; the twin's recorded `server_seq` below the retired copy's (clock-free — every one of the three wrong cases reaches the server after the delete did); no wearing dead on the retired copy's stamp without a live twin wearing (design §8, edge E33). If the build finds even this complex, the heal is dropped to its residual ticket, by her amendment |
| m1 | B2's revival can hit the live-unique index and wedge a pull for good | **ACCEPTED.** B2 never revives into an occupied path: it points the member at the live tag instead. B2 moves to batch 3 with the heal, the only writer of a pointer that can loop; until then a loop is inert (F3: unresolved, nothing moved, nothing stamped) (design §2, §5, §8, E27) |
| m2 | F4/I7 promise no live sub-tag under a dead tag; the settle leaves sub-tags under a deleted root | **ACCEPTED.** F4 and I7 are scoped to applications, plus sub-tags of a retired tag whose root is live (design §2, §11) |
| m3 | The settle's place among the post-batch repairs is unspecified; the wing mend and the sample-library dedupe read unsettled rows wrongly | **ACCEPTED.** The settle runs first, before the Journal keeper, in the pull's apply and in a push chunk's pass (design §5, E28) |
| m4 | Local revival roads (put back, restore, an undone untag) can leave a live application under a retired tag with no occasion | **ACCEPTED, by a `Sync/`-only occasion:** the push's pre-pass settles any such row in the outbox before a drain iteration; the window until the next round is recorded (design §5, E31) |
| m5 | The settle and W2 disagree on where a dead application is filed | **ACCEPTED.** One filing everywhere: an application that dies because its class is deleted is re-filed to the deleted root with the root's stamp; a dedupe's loser keeps its `tag_id`; no settle write touches a tag's `updated_at` (design §4, §5) |
| m6 | Three colour roads beyond the recorded window | **RECORDED for her, not built around** (design §5, the four costs; section 9 here). The ride is narrowed to a non-NULL colour. Each is outside what the randomized test asks (it skips a path with a clear or with two coloured copies), and each is the standing metadata rule or the absence of a pre-image, which this run does not redesign |
| m7 | B1's provisional retirement can be pushed through an echo-skipped dirty rival | **ACCEPTED.** B1 fires only when the arriving dead row's `sync_version` is above the rival's local one; otherwise the ordinary fold runs (design §5, E32). B1's write is named as the one un-enqueued repair write, and SyncSpec §7 says so at closeout |
| m8 | An old-history loss neither B1 nor the heal covers (a device offline since before an old fold, tombstone before survivor) | **RECORDED** on the heal's residual list (design §8). Same as today |
| m9 | A rename racing a fold retires a tag whose name no longer collides | **RECORDED** (design §5, W5). The rename class is VX-391's and outside the randomized test; the overlay stays unconditional |
| m10 | Marker 16 does not fence a main build cut before this run | **ACCEPTED as a checklist line; the marker stays 16 as her kickoff says.** Moving the undeployed event to 17 is put to her (section 9), not taken (design §3) |
| m11 | The new plain column widens the E2EE disclosure | **ACCEPTED.** One line for the disclosure record, written into SyncSpec §12's entry at closeout and named to her (design §3; section 9) |
| m12 | A fold replays no intake for living books | **HELD FOR HER** (a product call; section 9). Not built (design §7) |
| m13 | SyncSpec lines contradicted without being named (§7's enqueue rule and orphan directions, §12's meaning-change rule, §3's cascade sentence, §9's ordering authority, the Journal keeper's doc) | **ACCEPTED.** Each is named in the design (§3, §5, §6) and is a closeout canon line; the drafts are batch 1b's last deliverable |
| S1 | SUSPICION — the orphan repair's direction 1 still sweeps same-stamp rows for a landed retirement | **ACCEPTED.** The skip is explicit, keyed on the landed row's pointer (design §5, W3) |

**The twelve under-specified places**, each now settled in the design: the settle's place and passes (§5) · the filing of a dead application and `updated_at` (§4, §5) · the resolver's three answers (§7) · B2's revival (§8) · the hold's cut, after EACH qualifying row (§6) · a re-parent writes `parent_id` only (§5) · local occasions (§5, the pre-pass); the undo of a delete whose parent was retired is VX-1323's (§12) · acting, validating and moving sites (§7) · an id handed in by an AI client is resolved, PROVISIONAL (§7) · intake replay, held (§7) · the heal's write (§8) · the Index's group choice, its file and its owner (§7).

**What the read changed in the plan:** batch 1 is two implementer sessions of one unit — **1a** (the schema event, the resolver, the oracle's two new invariants, the keeper with the drain's order and hold) and **1b** (the pointer's write side to the bar). 1a's tree is the one session 3a of VX-1151 measured as "the prototype whole", so its randomized-test map has a known answer to be checked against: I3 green, I4 red on exactly 581, 862 and 921. B2 and the heal are one package in batch 3.

### BATCH 1a — the schema event, the resolver, the oracle, the keeper and the drain (`Sync/`)

**The product frame first.** Variorum is a writing app; its sync keeps one author's library the same on her Macs and her phone. Tags are hers. When two devices each made a tag of one name before they met, sync folds the two into one. This run makes sure the copy that is folded away never takes a note's tag, a rule or a lane with it. This batch lays the ground: the one new column, the function that reads a folded tag as the tag it became, two new checks in the randomized test, and the rule for which copy keeps.

**Required reading, in full, before any code:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole) · `notes/sync-postmortem-fragments.md` · `notes/SessionResiliencyProtocol.md` · this plan's sections 2, 5, 6 and this brief · `notes/plans/vx-1186/design.md` (whole — it is the design you build; sections 2, 3, 4, 6, 7's first paragraph and 11 are this batch's) · `notes/plans/vx-1186/design-read-opus.md` (the cold read, so you know what was already attacked) · in `notes/plans/vx-1151-execution-plan.md`: "BATCH 1 RECORD" (the premise check — verify what you rely on, do not re-derive it), "BATCH 1, SESSION 2 — RECORD", "BATCH 1 — THE DESIGN AS SETTLED" and "BATCH 1, SESSION 3a — RECORD". Code: `Sources/VariorumCore/Persistence/Migrations.swift` (v1_38 and v1_39 for the house form) and `Triggers.swift` · `Sources/VariorumCore/Sync/SyncSchema.swift` (the `tag` entry, the classification walk) · `Sync/Repairs.swift` (`repairTagPathCollision`, `ownedClaimOutranks`) · `Sync/SyncEngine.swift` (`push`, `drainChunks`, `precedesInDrain`, the Journal's hold) · `Sync/PurgeJanitor.swift` (`collect`) and `PurgeFamily.swift` (`deleteOrder`) · `Models/Tag.swift` · `Server/supabase/19_vx1085_lanes.sql` and `18_vx808_arrivals_pins.sql` (its sibling's shape) · `notes/plans/vx-1085-deploy-checklist.md` · the tests `TagPathFoldSoakTests`, `TagPathDrainConvergenceTests`, `TagPathFoldTermsTests`, `TheDrainOrderTests`, `JournalDrainOrderTests`, the trigger tests and the tests that pin the mirror artifacts against the registry · the sketch `notes/plans/vx-1151/batch1-s2-rank-order-prototype.patch` (a sketch only: no docs, no pins, written before the pointer existed).

**Deliverables, in this order. Each its own commit, pushed; open `#### BATCH 1a RECORD` under this brief FIRST with a LIVE STATUS table and flip it in the same commit as each piece.**

1. **The schema commit (design §3), before any code that reads the column.**
   - Migration `v1_40_tag_fold_pointer`: the column with its foreign key, the partial index, the cascade trigger re-created with the one added condition. `v1_39` is never edited. Follow the house form for a migration's comment (what is true now and why, one pointer); no dates.
   - `Triggers.swift` creates the trigger for a fresh store: bring its definition to the same text, so a fresh store and a migrated store hold the identical trigger (pin that they do).
   - `Tag` gains the field; `SyncSchema`'s `tag` entry gains the column, classified plain. Correct the `tag.color` comment there in place (it says a theme-token name and "lost with its row"; the column holds a default's name or `#RRGGBB`, and a duplicate's colour is now carried).
   - Pins: the trigger still cascades a delete (no pointer) and does NOT cascade a row written dead with a pointer in one statement, nor one landed by `SyncRow.apply`; a row already dead gaining or losing a pointer fires nothing; the foreign key refuses a pointer to a missing row at commit; `tag` is in neither the purge's tombstone roots nor `PurgeFamily.deleteOrder` (design §3, "The purge"; edge E29).
   - The mirror: `Server/supabase/19_vx1085_lanes.sql` amended IN PLACE — header, the re-run guard's column test, `alter table tag add column folded_into text;` (no foreign key, no constraint), the verify tail. `notes/plans/vx-1085-deploy-checklist.md` amended in place: the column, the verify line, and one new requirement before the deploy — every device that will sync carries a build at or after this run's merge (design §3, the second point of "The mirror"). The marker stays 16. Bring the in-repo pins that compare the artifacts with the client registry up to date. **You edit these files; you never execute them, and you make no network act of any kind.**
2. **The resolver (design §7, first paragraph), read-only, in `Sources/VariorumCore/Queries/`.** Three answers: LIVE(root), DELETED(root), UNRESOLVED (unknown id, a loop, past the hop bound). It stops at any live row whatever that row's pointer says (design F1). A batch form for several ids. Pins for each answer, a chain of two hops, a loop, the hop bound, a live row carrying a stray pointer.
3. **The oracle's two new invariants (design §11), in `TagPathFoldSoakTests`, added BEFORE the build they will judge.** I6: for every path with no delete, every tag id ever minted at it resolves, on every device, to the one live tag of the path. I7: no live application is filed under a dead tag on any device. Run the default seeds on the tree as it stands after deliverable 2 and record what each shows (I6 is expected red — nothing writes a pointer yet; I7 is expected green). Commit them held exactly, in the file's own known-issue form, so the suite stays green and any change fails loud. Do not change the generator.
4. **The keeper, the drain's order and the hold (design §4 "K", §6) — ONE commit, because the order and the hold are what make the keeper safe.**
   - K: one function — `created_at` ascending as bytes, ties to the smaller id (`ownedClaimOutranks`'s measure). `repairTagPathCollision` keeps by it. In this commit the retired row is still a plain tombstone (the pointer's write side is the next batch's): do not write `folded_into` yet.
   - D: inside `tag`, `precedesInDrain` orders by K's function.
   - H: a DELETED `tag` row (tombstoned, `folded_into` NULL) that a live `tag` row of the same `(wing_id, path)` follows in the same drain batch — the chunk is cut right after EACH such row; if the server does not accept it (rejected or deferred), the drain iteration ends there. Give it each clause the Journal's hold has, or record exactly why one does not apply.
   - The Journal keeper's doc that calls its own rule "the `tag.path` pattern — the smaller id keeps" is corrected in place; the Journal keeper's rank does not change.
   - Pins: `TagPathDrainConvergenceTests` green with its armed assertion un-armed; `TheDrainOrderTests` updated for the new comparator, with a pin for the hold's cut and its refusal; `SyncRepairTests.duplicateTagPathsKeepTheLexicallySmallerID` replaced by what is now true (name it for the earlier-created keeper; keep an equal-stamps case that falls to the id).
5. **The randomized test's map on this tree, checked against a known answer.** VX-1151's session 3a measured exactly this tree ("the prototype whole") over seeds 1–1000: I1 and I2 green, **I3 green, I4 red on exactly 581, 862 and 921**. Run the default seeds and then `TAG_FOLD_SOAK_SEEDS=1-1000`, and record the result beside that. Re-baseline `knownRed` to what this tree shows (I3's entry leaves; I4's becomes the measured set), I5, I6 and I7 held as they show. **If your map differs from session 3a's, STOP and report the seed and its trace before anything else — either the sketch and your build differ, or the earlier record is wrong, and the next batch must not start on a guess.**
6. Red-on-old by behavioural revert, separately, for K, for D and for H (commit first; announce each revert in the record before it starts; restore with `git restore --staged --worktree`; verify by `git diff`).
7. The whole core package: `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test` in the earlier closes' shape (`--skip PurgeSweepTeardownTests`, then that suite alone; VX-978). Counts, and every known issue by test name.
8. `xcodebuild build-for-testing` for the `Variorum` scheme and for `VariorumMobile` (a model field and a migration reach both apps; this needs no stage). Then the hosted suites that exercise what you changed, listed as OWED with their exact TYPE names — at least the furniture fold's real-seed guard and any hosted suite that reads `Tag` rows, the migration list or the trigger set.

**Out of scope, STOP if reached:** writing `folded_into` anywhere but the migration and tests; the settle, the merge overlay, B1 (batch 1b); any read site but the resolver itself (batch 2); the heal and B2 (batch 3); `deleteTag`, the unused sweep, their words and undo; another §7 repair's rank; executing anything under `Server/`.

**Where the design is silent,** propose in the record, build the most spec-defensible reading, and mark it PROVISIONAL (`P-1186-B1a-<k>`) with the alternative beside it. A fork that changes what a later batch must build comes back to the architect before you build that half: end your turn with the proposal.

**The coordinator may call a QUIET window** (another effort's timing-sensitive tests). When the orchestrator messages you QUIET, finish the run in flight, start no `swift build`, `swift test` or `xcodebuild` until the orchestrator lifts it, and keep reading and typing. **QUIET IS ON AS THIS BRIEF IS HANDED TO YOU:** start no build or test until the orchestrator's message lifts it; the required reading comes first in any case.

**The record:** LIVE STATUS first (per piece: DONE (hash) · IN-PROGRESS — exactly what remains · NOT-STARTED; unverified claims PENDING; "no revert is in flight" stated), then the pins with their red-on-old evidence, every PROVISIONAL, the two randomized-test results set beside session 3a's, the whole-core counts, the hosted suites OWED, and anything found outside the batch (reported, never fixed). Your final message is a short summary pointing at the record: what is DONE with hashes, what is not, the map, the counts, the OWED list.

**The environment traps: this plan's section 5, binding verbatim.**

#### BATCH 1a RECORD

**NOT DONE (first, by contract): the hosted suites were not run** — they need a held stage claim, which is the orchestrator's (the OWED list below, by type name). Everything else the brief lists is done. Nothing of batch 1b, 2 or 3 was built: `folded_into` is written by no production road, only by the migration's schema and by tests.

*The implementer's working record (`opus-implementer`, xhigh). Opened before any code. Two QUIET windows were called during the batch (at hand-off, lifted 03:59; again mid-deliverable 7, lifted 04:44); no build or test was started inside either, and the run in flight when the second was called finished first.*

**LIVE STATUS** (no revert is in flight: deliverable 6's three reverts ran one at a time on the committed tree and each was restored by `git restore --staged --worktree`, `git diff` empty after each)

| # | Deliverable | Status |
|---|---|---|
| R | Required reading (brief's list, in full) | DONE |
| 1 | The schema commit: `v1_40_tag_fold_pointer`, `Triggers.swift`, `Tag.foldedInto`, `SyncSchema` (+ the `tag.color` comment), the pins, the mirror artifact and its checklist | DONE (`1246cfae6`) — `TagFoldPointerSchemaTests` (10) green; with the suites it touches, 156 tests in 11 suites green |
| 2 | The resolver (`Queries/`), three answers, batch form, pins | DONE (`a8ff3cc15`) — `TagFoldResolutionTests` 9 tests green |
| 3 | The oracle's I6 and I7 in `TagPathFoldSoakTests`, held as they show on the default seeds | DONE (`c625ff0fa`) — default run 27 seeds: I6 RED ×14, I7 green, I1–I5 exactly session 3a's; held, 1 test passed with 4 known issues |
| 4 | K, D and H in one commit; the Journal keeper's doc corrected; the pins | DONE (`97153342d`) — the nine suites it touches: 58 tests passed, 10 known issues (`TagPathFoldTermsTests` 6, batch 2's; the R4 arm of the new keeper pin 4, batch 1b's). **The soak is NOT re-baselined in this commit: it fails on this tree until deliverable 5 records its map** |
| 5 | The randomized test's map, default seeds and seeds 1–1000, beside session 3a's (I3 green; I4 red on exactly 581, 862, 921) | DONE (`17aaa7278`) — **the map EQUALS session 3a's prototype-tree map**: seeds 1–1000 I1 · I2 · I3 green, I4 red on exactly 581, 862, 921, I5 red ×78 (3a: ×78); I6 red ×496, I7 green; `knownRed` re-baselined; the default run passes with 3 known issues |
| 6 | Red-on-old by behavioural revert: K, D, H separately | DONE (`99ece47df`) — each RED reverted, GREEN restored (below) |
| 7 | The whole core package (`--skip PurgeSweepTeardownTests`, then that suite alone) | DONE (`9eda9527a`) — run 2 on `77534d70a`: `VariorumCoreTests` **4,587 tests / 634 suites passed, 18 known issues**; `VariorumMCPTests` **925 / 159 passed**; `PurgeSweepTeardownTests` alone **4 tests passed** |
| 8 | `build-for-testing` for `Variorum` and `VariorumMobile`; the hosted suites OWED by type name | DONE (this commit, "deliverable 8") — `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug` **TEST BUILD SUCCEEDED**; `-scheme VariorumMobile -destination 'generic/platform=iOS Simulator' -configuration Debug` **TEST BUILD SUCCEEDED** (both on `9eda9527a`, no stage); the hosted runs are OWED (below) |

##### Deliverable 1 — the schema event, as built

- **`v1_40_tag_fold_pointer`** (`Persistence/Migrations.swift`): `ALTER TABLE tag ADD COLUMN folded_into TEXT REFERENCES tag(id)`, the partial index `idx_tag_folded_into … WHERE folded_into IS NOT NULL`, `DROP TRIGGER cascade_tag_tombstone`, then `createTagTombstoneCascade(db)`. `v1_39` is untouched.
- **The trigger's one home** (`Persistence/Triggers.swift`): `createTagTombstoneCascade` holds the current text (`WHEN OLD.deleted_at IS NULL AND NEW.deleted_at IS NOT NULL AND NEW.folded_into IS NULL`, body unchanged). **Read of the brief, recorded:** the brief says "`Triggers.swift` creates the trigger for a fresh store: bring its definition to the same text". There is no separate fresh-store road — a fresh store runs `v1_core` and then every later migration, `v1_40` included — so a fresh store and a migrated store hold the identical trigger by construction, and that is pinned. `v1_core`'s historical text (inside `createTombstoneCascades`) is deliberately NOT changed: a probe on the system SQLite showed a trigger naming `NEW.folded_into` creates fine but fails every `UPDATE … deleted_at` on `tag` with "no such column: NEW.folded_into" until the column exists, so editing `v1_core` would break any store stepping through the migrations between `v1_core` and `v1_40` that tombstones a tag (and it would edit a shipped migration's output). Its comment now says `v1_40` replaces it.
- **`Tag.foldedInto`** (`Models/Tag.swift`), an optional init parameter defaulting to nil.
- **`SyncSchema`**: `tag.folded_into` PLAIN; the stale `tag.color` comment corrected in place (twelve defaults by name or `#RRGGBB`; the fold's colour handling pointed at design §5 rather than restated).
- **The mirror** (`Server/supabase/19_vx1085_lanes.sql`, amended in place, never executed): header (the fold pointer rides the event; the marker also fences the fold's meaning; the pre-fold marker-16 build's unknown-column road and the checklist's requirement), the re-run guard's `folded_here` column test, `alter table tag add column folded_into text;`, the verify tail (three columns; `folded_into is not null` count). The marker stays 16. **No network act was made.**
- **The checklist** (`notes/plans/vx-1085-deploy-checklist.md`, amended in place): the column in "What the event is", the new "Before the window" requirement (every device that will sync carries a build from VX-1186's merge or later), the verify step (`column_rows` 3, `folded_tags` 0) and its `!` query, the migrations named at install (`v1_39` and `v1_40`), an "If something is off" line for the unknown-column road, and the §12 entry template with the column, the fence sentence and the disclosure line.
- **Pins** (`Tests/VariorumCoreTests/TagFoldPointerSchemaTests.swift`, 10): the column nullable with no default, the declared FK to `tag(id)`, the partial index, PLAIN; the v1_39 → v1_40 transition exact (every pre-existing tag and application value byte-identical, the pointer NULL on all four rows, the outbox untouched, the guard present, the migrated store's cascade still taking a delete's wearings); fresh and migrated stores hold the byte-identical trigger and index; a delete with no pointer still cascades (and never to a sub-tag); a retirement written with its pointer in one statement cascades nothing; one landed by `SyncRow.apply` in apply mode cascades nothing; a dead row gaining or losing a pointer, or re-stamped, fires nothing; the FK refuses a pointer to a missing row at once in an ordinary write and at COMMIT under `defer_foreign_keys`, leaving nothing behind; the record round-trips the pointer; E29 — `tag` is in neither `PurgeFamily.deleteOrder` nor `Operations.purgeableTables`, the janitor collects a long-dead note as a root and never a long-dead (retired or deleted) tag, and the note's family carries its wearing and never the tag.
##### Deliverable 2 — the resolver, as built

`Sources/VariorumCore/Queries/TagFoldResolution.swift`: `TagResolution` (`.live(rootID:)` · `.deleted(rootID:)` · `.unresolved`, with `liveRootID`), `Queries.resolveTag(_:id:)` and the batch form `Queries.resolveTags(_:ids:)` (each distinct id once, by the same rule). One primary-key read per step; it stops at the first LIVE row whatever its pointer says (F1), at a dead row with no pointer (DELETED), at an unknown id, at a revisited row (a loop) or past `Queries.tagFoldHopBound` = 32 follows (UNRESOLVED, F3). The bound is an implementation constant, not a product choice: a chain only grows when a survivor is itself later folded, so a real chain is a few copies of one path long. Pins (`TagFoldResolutionTests`, 9): live → itself; retired → its survivor; a chain of two hops; deleted, and a chain ending at a delete; unknown; a two-row loop and a self-loop; exactly 32 hops resolve and 33 do not; a live row with a stray pointer resolves to itself and stops a chain that reaches it; the batch form agrees with the single form id by id (duplicates asked once; an empty ask answers empty).

##### Deliverable 3 — the oracle's I6 and I7, measured on the tree after deliverable 2

Added to `TagPathFoldSoakTests` (the generator untouched — the ledger's mint record gained the minted id, nothing else): **I6** — for each path her acts never deleted a tag of, every id her acts minted there resolves (`Queries.resolveTags`), on every device, to the one live tag of the path; **I7** — no live `post_tag` or `block_tag` row on any device is filed under a dead tag. Both counted in the coverage line and required to be asked on the default run. Held in the file's own form: I6's measured set joins `knownRed`; I7 has no entry (green, so any red fails).

**The default run on this tree** (the keeper still the smaller id, nothing writes a pointer; `swift test --filter TagPathFoldSoakTests`, 27 seeds, 3.3–3.6 s): I1 · I2 green; **I3 RED ×2 (482, 570) and I4 RED ×3 (438, 829, 862) — exactly session 3a's map for today's tree**; I5 RED ×2 (4, 829); **I6 RED ×14 (1, 2, 4, 6, 7, 8, 11, 12, 13, 438, 581, 829, 862, 921)** — every one a retired copy reading as `deleted(rootID: itself)` (seed 1: both devices' `ideas BB2` and `monday BB0`), as expected with no pointer written; **I7 green**. Coverage: folds 32 · stranding splits 31 · delete-then-remints 22 · rejects 13 · asked I3 48 · I4 41 · I5 11 · I6 28 · I7 27. Held form: 1 test passed with 4 known issues.

##### Deliverable 4 — K, D and H, as built

- **K** (`Sync/Repairs.swift`): `SyncEngine.TagRank` (id + `created_at` bytes; a payload missing `created_at` ranks as "") and `SyncEngine.tagKeeperOutranks` — `created_at` ascending as UTF-8 bytes, ties to the smaller id (`ownedClaimOutranks`'s measure; identical on these ASCII values). `repairTagPathCollision` reads the rival's `created_at` and keeps by it. The retired row is still a plain tombstone: nothing writes `folded_into`.
- **D** (`Sync/SyncEngine.swift`): inside `tag`, `precedesInDrain` returns `tagKeeperOutranks` — the fold's own function, so the two are one rule. Other tables are byte-unchanged (ascending id; the deleted-Journal mark first inside `reading`).
- **H** (`Sync/SyncEngine.swift`): `tagDeletesHeldInDrain(batch)` — the `tag` rows of the sorted batch that are tombstoned with no pointer AND that a live `tag` row of the same `(wing_id, path)` follows later in the batch. `drainChunks` cuts right after EACH such row (and, as before, after the last deleted-Journal tombstone); the push computes the set once per iteration and a held row the server does not accept (rejected or deferred; `.purged` passes, as for the Journal) ends the iteration.
- **H against each clause of the Journal's hold:** (1) *sorted ahead of every other row of its table* — NOT applied, and deliberately: D already sends her delete before the newer recreation, and sending every tag tombstone first is the AR-2 belt, which session 2 of VX-1151 pinned reopening F-3; a delete K ranks AFTER a live same-path row is E11's clock-skew road, where K keeps that earlier row on every device and nothing should be held. (2) *a cut right after it* — applied, after EACH qualifying row (the Journal cuts after the last one only because its marked tombstones sort contiguously first; held tag deletes interleave with other paths' rows). (3) *a rejected or deferred row ends the iteration, `.purged` passes* — applied, the same clause in the same place. (4) *the merged tombstone re-leads* — holds by construction: a merge keeps `created_at` (immutable bytes), so the row re-sorts to the same place, still dirty. (5) *belt (b), the tombstone-wins overlay carrying the mark* — the overlay's pointer leg is W5, batch 1b's; nothing to carry here, since a merged delete stays a delete by the standing tombstone-wins rule. (6) *belt (c), direction 1 reads the arriving mark first* — W3's skip, batch 1b's.
- **Docs corrected in place:** the Journal keeper's "the `tag.path` pattern — the smaller id keeps" (now "the smaller id keeps", no claim about tags); direction 1's R2-7 note now says the push sorts `reading`'s rows by id; v1_39's migration comment points at design §5 for the duplicate's colour instead of stating the smaller-id keeper; `precedesInDrain`, `drainChunks` and the drain guard's comments state K's order and the tag hold.
- **Pins:** `TheDrainOrderTests` — `insideTagTheDrainIsTheKeepersRank` (earlier-created first whatever the id, equal stamps to the smaller id, the comparator equal to `tagKeeperOutranks` on every pair, a strict weak order), `aTagDeleteThatASamePathTagFollowsIsHeldAndEndsAChunk` (held: a delete a live twin follows; not held: a retirement, a delete with no twin after, a delete a twin precedes, a twin in another wing; a cut after each held row; the stride inside each cut; byte-identical plain stride with nothing held), `aRejectedTagDeleteEndsTheIterationBeforeItsRecreation` (one iteration: the delete rejected, the recreation not on the server and still enqueued; the next push lands the merged delete first), `aDeferredTagDeleteHoldsItsRecreationUntilTheNextRound` (E13: the server's row names a parent this store has never seen, the reject defers, the recreation waits; after the next round's pull the delete lands first and both devices converge with the recreation the one live tag). `TagPathDrainConvergenceTests.aRejectedDeleteHoldsTheRecreationBehindIt` — its armed seq assertion un-armed, green. `SyncRepairTests.duplicateTagPathsKeepTheLexicallySmallerID` replaced by `duplicateTagPathsKeepTheEarlierCreated(earlierCopyHasTheSmallerID:)` (A's copy the earlier by clock, its id the smaller in one arm, the larger in the other: the earlier copy keeps in both) and `equalStampsFallToTheSmallerID` (both stamps set to one fixed value before any push: the smaller id keeps and the wearing moves to it).
- **Found by the new keeper pin, held, not fixed (batch 1b's):** in the arm where the earlier-created copy holds the LARGER id, both copies worn on the SAME note, the note ends wearing nothing on both devices — R4, the crossed dedupe, traced by diagnostic: A's arrival leg (`repointApplicationUnderDeadDuplicateTag`) tombstones B's application because the keeper is already worn there, while B's pure-duplicate rule (`repairDuplicateCollision` on `post_tag`) tombstones A's because it is the larger id. K exposes it in the harness exactly as VX-1151's session 3a recorded. The arm's two wearing assertions per device are held under `withKnownIssue("R4: …")`, so the pin fails loud the day the one dedupe rule closes it; the keeper assertion stays unwrapped and green in both arms.

##### Deliverable 5 — the randomized test's map on this tree, beside the known answer

The tree: deliverables 1–4 (the schema, the resolver, the oracle, K + D + H; nothing writes `folded_into`). Headless `swift test --skip-build --filter TagPathFoldSoakTests`; logs local and gitignored under `.build/vx1186-b1a/`.

| Run | I1 | I2 | I3 | I4 | I5 | I6 | I7 |
|---|---|---|---|---|---|---|---|
| VX-1151 session 3a, tree 3 "the prototype whole", seeds 1–1000 (173 s) | green | green | **green** | **RED ×3: 581, 862, 921** | RED ×78 | — (not in its oracle) | — |
| **This tree, seeds 1–1000** (`TAG_FOLD_SOAK_SEEDS=1-1000`, 124.9 s) | green | green | **green** | **RED ×3: 581, 862, 921** | RED ×78 (first 4, 26, 46, 62, 67, 75, 85, 92) | RED ×496 (first 1, 2, 4, 6, 7, 8, 11, 12, 13, 23) | green |
| This tree, the default run (27 seeds, 4.0 s) | green | green | green | RED ×3: 581, 862, 921 | RED ×1: 4 | RED ×14: 1, 2, 4, 6, 7, 8, 11, 12, 13, 438, 581, 829, 862, 921 | green |

**The map equals the known answer** on I1–I4 seed for seed, and on I5's count; no STOP. Coverage over 1–1000: folds 1,271 · stranding splits 1,257 · delete-then-remints 708 · rejects 366 · asked I3 1,741 · I4 1,704 · I5 420 · I6 1,135 · I7 1,000 (3a's: 1,260 folds · 1,207 splits · 711 remints · 385 rejects on today's tree — the scripts are the same; the sync steps land differently once the keeper and drain change). The I4 reds are the roads 3a traced on this tree (862 R2, 581 and 921 R4); not re-traced here. **Re-baselined** (`TagFoldSoakRun.knownRed`): I3's entry leaves (482 and 570 green — H closes R1); I4 = {581, 862, 921}; I6 unchanged on the default seeds; I7 has no entry (green); I5 stays armed whole (it still reds on seed 4). The file's header and the I3/I4 road strings now say what this tree shows. Held form: 1 test passed with 3 known issues.

##### Deliverable 6 — red-on-old by behavioural revert, one mechanism at a time

Each on the committed tree (`17aaa7278`, record `2d436c212` announcing them), applied as an edit, built, run (`SyncRepairTests`, `TagPathDrainConvergenceTests`, `TheDrainOrderTests`, `LanesTagColorSyncTests`, and for H also `JournalDrainOrderTests`; then the soak's default run), restored by `git restore --staged --worktree <file>`, `git diff` empty after each. Green on the restored tree is deliverable 4's run and deliverable 5's held default run.

| Reverted | The revert | RED with it reverted |
|---|---|---|
| **K** | `repairTagPathCollision` keeps `row.rowID < rivalID` again (D and H left in) | `SyncRepairTests.duplicateTagPathsKeepTheEarlierCreated(earlierCopyHasTheSmallerID: false)` — on B the incoming earlier copy no longer keeps (B's own copy stands, A's dies), and on both devices the one live `ideas` is not the earlier-created copy: 5 issues. The soak's held map breaks: I3 red on 862, I4 red on 2, 438, 829 beyond the map |
| **D** | `precedesInDrain` drops its `tag` branch (ascending id inside `tag`; K and H left in) | `TheDrainOrderTests.insideTagTheDrainIsTheKeepersRank` (11 issues); `TagPathDrainConvergenceTests.aStrandedApplicationReachesTheKeeperWhenTheRetirementArrivesThroughTheFeed(olderCopyHasTheSmallerID: false)` (the stranded application dies — session 2's arm); `…aDeleteThenRecreateInOnePushLeavesTheRecreationLiveAndWornEverywhere(recreationHasTheSmallerID: true)` (the recreation retired — E9); `…aRejectedDeleteHoldsTheRecreationBehindIt`, `TheDrainOrderTests.aRejectedTagDeleteEndsTheIterationBeforeItsRecreation` and `…aDeferredTagDeleteHoldsItsRecreationUntilTheNextRound` (with the recreation the smaller id, it no longer FOLLOWS the delete, so H's predicate finds nothing to hold). The soak: I3 red on 16, 17 and I4 on 7 — exactly session 3a's tree-2 first reds |
| **H** | `tagDeletesHeldInDrain` answers empty (no cut, no hold; K and D left in) | `TheDrainOrderTests.aTagDeleteThatASamePathTagFollowsIsHeldAndEndsAChunk`, `…aRejectedTagDeleteEndsTheIterationBeforeItsRecreation`, `…aDeferredTagDeleteHoldsItsRecreationUntilTheNextRound`, `TagPathDrainConvergenceTests.aRejectedDeleteHoldsTheRecreationBehindIt`. The soak: I3 red on exactly 482 and 570 — R1 reopens |

Logs: `.build/vx1186-b1a/rev-{k,d,h}.log` and `rev-{k,d,h}-soak.log` (local, gitignored).

##### Deliverable 7 — the whole core package

**Run 1** (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test --skip PurgeSweepTeardownTests`, tree `99ece47df`): `VariorumMCPTests` **925 tests / 159 suites ✔**; `VariorumCoreTests` **4,587 tests / 634 suites ✘ — 23 issues, 18 of them known**, 214.2 s. The 5 real issues, all in `MigrationTests`, all one cause — the suite's exact index sets did not know v1_40's `idx_tag_folded_into`: `allIndexesExist` (1), `theDaySearchIndexArrivesForAnOlderStore` (2), `theDeadPlacementByBlockIndexArrivesForAnOlderStore` (1), `theDeferredFKChildIndexesArriveForAnOlderStore` (1). **Fixed in the pin (changed on purpose):** a `foldPointerIndexes` set joins `expectedIndexes` and each older-store arrival pin's expected difference. PENDING its re-run.

**Run 2** (the same command, tree `77534d70a` — the index pins taught, two comments corrected): `VariorumMCPTests` **925 tests / 159 suites ✔** (48.7 s); `VariorumCoreTests` **4,587 tests / 634 suites ✔ with 18 known issues** (297.6 s), exit 0. **`PurgeSweepTeardownTests` alone** (`swift test --skip-build --filter PurgeSweepTeardownTests`): **4 tests / 1 suite ✔**. No load failure was seen in either run (no hang, no `PerfBenchmarkTests` miss).

**The 18 known issues, by test (identical in both runs):** `theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` (4) and `theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` (1) — the baseline's Castle pair (VX-529); `TagPathFoldTermsTests.termsNamingTheRetiredDuplicateReachNothingAfterTheFold` (6) — the dead-term pin, batch 2's (VX-1172); `TagPathFoldSoakTests.randomWeavesLoseNoTagNoWearingAndNoColour` (3) — I4, I5 and I6 held (deliverable 5); `SyncRepairTests.duplicateTagPathsKeepTheEarlierCreated(earlierCopyHasTheSmallerID: false)` (4) — R4 held, batch 1b's. Gone since VX-1151 session 2's count: `TagPathDrainConvergenceTests.aRejectedDeleteHoldsTheRecreationBehindIt`'s (un-armed, green).

##### Hosted suites OWED (exact TYPE names, by grep on this tree; a file can hold several)

The orchestrator runs these at a stage window — an implementer never claims the stage. Why each: `Tag` gained a field, `v1_40` runs on every store the app opens, and the fold's keeper and drain changed.

- **Mac** (`-only-testing:VariorumTests/<Type>`): `TutorialFurnitureFoldTests` (the furniture fold's REAL-SEED guard — named by the brief), `LaunchFurnitureTests`, `SampleLibraryTests`, `EncryptionExplainedSeedTests`, `SampleLibraryDedupeFactsTests`, `LibraryTagListingTests`, `CaptureTagDoorsTests`, `TagSweepTests`, `TagAndFolderTests`, `FreeTypedTagTests`, `VX1157UnusedTagLanesTests`, `MastheadTagsObservationTests`, `BookCardTagsTests`, `LibraryTagFaceTests`, `NoteTagDeclarationTests`.
- **Phone** (`-only-testing:VariorumMobileTests/<Type>`): `MobileTagManagerTests`, `MobileNoteTagsTests`, `MobileWingTagManagerTests`, `MobileTutorialBookShapeTests`, `MobilePhoneStoreEncryptionTests` (the phone as a migrator of an existing store).

No hosted suite was found that pins the migration list, the trigger set or the index set by name (those pins are the core's `MigrationTests`, `TriggerCoverageTests` and this batch's `TagFoldPointerSchemaTests`).

##### PROVISIONALs

None made: nothing in this batch needed a product decision the design and the rulings do not make. Two implementation readings are recorded where they sit (not product behaviour): `Triggers.swift`'s one home for the cascade text with `v1_core`'s historical text left alone (deliverable 1), and the resolver's hop bound of 32 (deliverable 2).

##### Found outside the batch (reported, never fixed)

1. **Canon that K makes stale, for the closeout's canon pass** (beyond design §4/m13's list, which names SyncSpec §7's `tag.path` line and the Journal keeper's code doc, now corrected): SyncSpec §7's Journal-keeper paragraph says two Journals "converge at apply time on the `tag.path` pattern" — the Journal keeper still keeps the smaller id while the tag keeper now keeps the earlier-created, so the phrase no longer names one pattern.
2. **Two `LanesTagColorSyncTests` pins reason by id and pass under K by clock coincidence** (`furniturePair` runs B's clock 1,000 s ahead, so A's copy is both the smaller id and the earlier): `theTagPathRepairKeepsTheKeepersColourAndTheDuplicatesDiesWithItsRow` ("keeps the lexically smaller id — A's (AA… < BB…)") and `aColourOnTheLargerIdDuplicateIsLostWithItsRowOnBothDevices` ("the smaller-id keeper"). Their assertions still hold on this tree; their docs are stale. Batch 1b's colour rule flips the second one on purpose (it is VX-1151's pin (h)) and is the natural place to correct both.
3. **R4 surfaces in a plain two-device scenario under K** (recorded under deliverable 4): the earlier-created copy holding the larger id, both copies worn on the same note → the note wears nothing on both devices. Held as a known issue in `duplicateTagPathsKeepTheEarlierCreated(earlierCopyHasTheSmallerID: false)` for batch 1b's one dedupe rule. With production's random ids this needs no Rule K (session 3a's finding); K only makes it reachable in the harness's prefixed ids.

- **Pins changed on purpose:** `LanesTagColorMigrationTests.aMigratedStoreGainsBothColumnsNullAndNothingElseMoves` now migrates to `v1_39` only (v1_40 moves the tag table's machinery on purpose and has its own pins); `…aFreshStoreAndAMigratedStoreAgree` expects `folded_into` after `color`; `LanesTagColorArtifactTests` — the guard's `folded_here` test, the third `alter`, and the client's added set `{reading.lanes, tag.color, tag.folded_into}` (computed from the migrator, never listed by hand); `theTransactionIsTheTwoColumnsThenTheMarkerAndNothingElse` renamed `theTransactionIsTheColumnsThenTheMarkerAndNothingElse`; `SyncSchemaTests.theLanesAndTagColourColumnsTakeTheirRuledSides` — `folded_into` in `tag`'s plain set.

#### BATCH 1a — THE ORCHESTRATOR'S VERIFICATION (2026-12-13 05:10)

The implementer's record above is accepted whole. Checked, not trusted: thirteen commits `43787d855`…`629f2cc14`, the tree clean, nothing in flight; `git diff` over `Sources/` read line by line for `Sync/SyncEngine.swift` and `Sync/Repairs.swift` (K is one function called by the fold and by the comparator; the hold is a pure function over the sorted batch, cut after each held row, holding on anything but accepted or purged); no production line writes `folded_into` (grep: the migration, the model, the registry, the resolver's read, the hold's read). The fold's suites re-run by the orchestrator at the tip: **"Test run with 30 tests in 6 suites passed after 12.420 seconds with 9 known issues"** (`TagPathFoldSoakTests` 3 — I4, I5, I6 held; `TagPathFoldTermsTests` 6 — batch 2's). The 1–1000 map equals VX-1151 session 3a's for this tree exactly (I3 green; I4 red on 581, 862, 921), so the earlier record and this build agree and batch 1b starts from a measured tree.

**The implementer's one different reading is sustained:** `v1_core`'s historical trigger text is left as it was and `v1_40` re-creates the trigger through the one function that holds its current text — a trigger naming a column that does not exist yet would break every store still stepping through the older migrations. A fresh store runs `v1_40` too, so both hold the identical trigger (pinned).

**Found outside the batch, dispositioned:** (1) R4 in a plain two-device case under K — expected, held in the keeper pin's larger-id arm, closed by batch 1b's one dedupe rule; (2) SyncSpec §7's Journal paragraph still says "the `tag.path` pattern" — a closeout canon line, added to batch 1b's drafts; (3) two `LanesTagColorSyncTests` docs reason by id — batch 1b corrects both where its colour rule changes the second on purpose.

**Hosted suites OWED from 1a** (run with 1b's in one window): Mac — `TutorialFurnitureFoldTests`, `LaunchFurnitureTests`, `SampleLibraryTests`, `EncryptionExplainedSeedTests`, `SampleLibraryDedupeFactsTests`, `LibraryTagListingTests`, `CaptureTagDoorsTests`, `TagSweepTests`, `TagAndFolderTests`, `FreeTypedTagTests`, `VX1157UnusedTagLanesTests`, `MastheadTagsObservationTests`, `BookCardTagsTests`, `LibraryTagFaceTests`, `NoteTagDeclarationTests`. Phone — `MobileTagManagerTests`, `MobileNoteTagsTests`, `MobileWingTagManagerTests`, `MobileTutorialBookShapeTests`, `MobilePhoneStoreEncryptionTests`.

### BATCH 1b — the pointer's write side, to the bar (`Sync/`)

**The product frame first.** Variorum is a writing app; its sync keeps one author's library the same on her Macs and her phone. When two devices each made a tag of one name before they met, sync folds the two into one. Batch 1a laid the ground (the pointer column, the trigger that no longer cascades a row carrying a pointer, the resolver, the rule for which copy keeps, the drain's order and hold). This batch makes the fold itself safe: the copy folded away records what it became, takes nothing with it, and every device that meets anything filed under it does the same thing with it. It ends when the randomized test has no known issue left.

**Required reading, in full, before any code:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole) · `notes/sync-postmortem-fragments.md` · `notes/SessionResiliencyProtocol.md` · this plan's sections 2, 5, 6, the "BATCH 0" dispositions, the BATCH 1a brief, its record and the verification above, and this brief · `notes/plans/vx-1186/design.md` whole (sections 2, 4, 5, 10 and 11 are this batch's; section 6 is built) · `notes/plans/vx-1186/design-read-opus.md` · in `notes/plans/vx-1151-execution-plan.md`: "BATCH 1 — THE DESIGN AS SETTLED" (its edge table E1–E16) and "BATCH 1, SESSION 3a — RECORD" (R1–R4 with their seeds). Code: `Sync/Repairs.swift` (whole), `Sync/SyncEngine.swift` (push with its per-chunk repair pass, `pullRound`, `foreignKeysSatisfiable`), `Sync/Merge.swift`, `Sync/SyncSchema.swift` (`SyncRow`), `Sync/BookWingMend.swift`, `Sync/SampleLibraryDedupe.swift` and `Sync/SeededFurnitureDedupe.swift` (how each reads applications and tags — the settle runs before them), `Queries/TagFoldResolution.swift`, `Persistence/Triggers.swift`, `Operations/Operations+Tag.swift` (read only: the delete's undo revives by `tag_id` and stamp), and the tests `TagPathFoldSoakTests`, `TagPathDrainConvergenceTests`, `TagPathFoldTermsTests`, `SyncRepairTests`, `LanesTagColorSyncTests`, `FurnitureConvergenceRepairTests`, with the fake server and the fault-injecting transport.

**Deliverables, in this order. Each its own commit, pushed; open `#### BATCH 1b RECORD` under this brief FIRST with a LIVE STATUS table and flip it in the same commit as each piece. After each piece that changes the fold, run the randomized test's default seeds and record its map; a red on I1–I4 that the piece was not expected to leave is traced before the next piece starts.**

1. **The one dedupe rule (design §4; closes R4).** One helper, called by the fold, by the arrival leg and by the pure-duplicate repair for `post_tag` and `block_tag`: of two live applications of one class on one target, the smaller id survives and is the one filed under the root; the other is tombstoned, keeps its `tag_id`, and takes the repair's stamp. Un-arm the keeper pin's larger-id arm. Pin R4 by hand (E19: three devices, both id orders). Red-on-old by revert.
2. **The retirement writes the pointer, and the settle (design §5: W1, "The settle", W2, W3, W4; §2's invariants).**
   - W1: the duplicate is written RETIRED in one write (`deleted_at`, `updated_at`, `folded_into`). Enqueued explicitly, or left enqueued by the landing rule when it is the incoming row.
   - The settle, ONE function, idempotent, every write enqueued explicitly, no write touching a tag's `updated_at`: for a dead tag resolved LIVE — applications move by the one dedupe rule, live sub-tags are re-parented (`parent_id` only); resolved DELETED — live applications are RE-FILED to the deleted root and stamped with the root's own `deleted_at`; UNRESOLVED — nothing. Colour is deliverable 4.
   - Its occasions (design §5, "The settle's occasions"), all ∝ the batch: tag rows landed or merged in a pull's apply and in a push chunk's reject-merge pass; and it runs FIRST among the post-batch repairs, before the Journal keeper, the wing mend, the sample-library dedupe and the furniture fold.
   - W2 replaces `repointApplicationUnderDeadDuplicateTag`: resolve the tag, then treat the row as an application of what it resolved to; keep today's by-name re-point byte for byte for a DELETED root with a live tag at its `(wing_id, path)` (design D-6).
   - W3: the orphan repair's direction 1 skips a landed retirement explicitly, keyed on the landed row's pointer. W4: a delete landing over a locally retired row is settled by the DELETED arm.
   - Pins: E17 (R2 by hand), E18's application half (R3 by hand), E20 (the survivor not yet visible: the pull stalls at the retirement and lands both next round; and the push-reject twin is deferred), E21, E22, E23, E24 (a sub-tag: re-parented on both devices; a rename and a delete of the survivor carry it), E27's first half (a loop injected by hand is inert: unresolved, nothing moved, nothing stamped), E28 (the furniture fold's, the sample-library dedupe's, the wing mend's and the Journal keeper's own pins green UNMODIFIED — say so by name), and the settle's idempotence (a second pass writes nothing; assert the outbox). Every repair pin asserts its outbox rows.
   - Red-on-old by revert for the trigger guard's effect (restore the old trigger text in a scratch migration state or revert the retirement's pointer write — say which you did and why it is the honest revert) and for the settle.
3. **The merge overlay (design §5, W5).** A local retirement meeting a live server row keeps its pointer with its tombstone. Every other pairing lands the server's row whole, and each is pinned once: local deleted / server retired; local retired / server deleted; two different survivors. RUN B B5's defer is left as it is; its comment's "keeper first" clause is corrected in place. Rename `aRejectDeliveredRetirementCascadesTheStrandedApplicationBeforeTheKeeperArrives` for what is now true. Red-on-old by revert for the overlay's pointer (without it a retirement racing an edit lands as a plain delete — show the wearings die).
4. **The colour (design §5, "The colour", and W5's ride).** Rule 1 (carry) and rule 2 (spent, only when the root is not in the outbox), members taken in K's order; a non-NULL local colour rides a merge into a retired server row when colour is the row's only divergence. Pins: the VX-1151 brief's (b), (c) and (h) — (h) replaces `aColourOnTheLargerIdDuplicateIsLostWithItsRowOnBothDevices` with its opposite; E18's colour half; E25 (coloured after retirement elsewhere; both coloured; cleared on the survivor once the retired copy is spent: not re-carried). Correct the two `LanesTagColorSyncTests` docs that reason by id. Red-on-old by revert for rule 1.
5. **B1 (design §5).** The pull hands the apply the `tag` ids that arrive tombstoned anywhere in the downloaded batch — the part past a stall included — each with its `sync_version`. A fold whose rival is in that set, with the arriving version above the rival's local one, does not consult K: the incoming row lands live and the rival is written retired into it with NO new outbox row. Otherwise the ordinary fold runs. Pins: E26 (a fold made by the old smaller-id rule against K's order, met by a device still holding the retired copy live — tombstone before survivor, survivor before tombstone, and with a stall between: the survivor stands, nothing is retired into a deleted tag) and E32 (her Undo of a delete, then a pull replaying the delete beside a newer same-path tag: the ordinary fold runs, nothing provisional is pushed). Red-on-old by revert.
6. **The push's pre-pass (design §5, the third occasion).** Before a drain iteration builds its batch, any live application or live sub-tag in the outbox that is filed under a retired tag is settled. Cost ∝ the outbox. Pin E31 (a note put back, and an untag undone, under a tag a fold retired meanwhile: after the device's next round the note wears the survivor on both devices).
7. **The remaining convergence pins:** the VX-1151 brief's (a), (d), (e), (f) and (g) (its "Deliverables" item 4 lists them), and anything in the design's §10 not yet pinned above except E29 (done in 1a), E30 (batch 2) and E33 with E27's second half (batch 3).
8. **THE BAR.** `TagPathFoldSoakTests` with NO known issue: `knownRed` empty, I5, I6 and I7 un-armed, the file's doc brought to what is true. The default seeds, then `TAG_FOLD_SOAK_SEEDS=1-1000`: every invariant green on every seed; record the coverage line. **A red seed here is never held as a known issue. Trace it. If the fix is inside the design, make it with its pin. If it needs a rule the design does not have, STOP and end your turn with the seed, the script and your proposal.**
9. The whole core package (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`, the earlier closes' shape): counts and every known issue by test name (expected: the two Castle tests and `TagPathFoldTermsTests`' six, which are batch 2's).
10. `xcodebuild build-for-testing` for `Variorum` and `VariorumMobile`; the hosted suites that exercise what you changed, OWED by exact TYPE name, added to batch 1a's list above.
11. **Canon DRAFTS in the record — never applied by you:** SyncSpec §7's `tag.path` line (the keeper, the pointer, the settle, the one dedupe rule, B1 as the one un-enqueued repair write, the orphan directions as they now are for a retirement) and its Journal paragraph's "the `tag.path` pattern"; §6's metadata row (the overlay's pointer and the colour ride); §3's cascade sentence; §9's one sentence on the drain's rank; §12's held marker-16 entry (the column, the meaning of `tag.deleted_at`, the disclosure line); AppSpec §7's `tag` DDL and §6's sentence on what triggers own; OperationContracts' dedupe sentence in the Lanes entry.

**Out of scope, STOP if reached:** any read site but the resolver (batch 2); the wing move's re-point (batch 2); the heal and B2 (batch 3); the seeders; `deleteTag`, the unused sweep, their words and undo; another §7 repair's rank; executing anything under `Server/`; a new migration (the schema is done — if you believe one is needed, STOP and say why).

**Where the design is silent,** propose in the record, build the most spec-defensible reading, mark it PROVISIONAL (`P-1186-B1b-<k>`) with the alternative beside it. A fork that changes what a later batch must build, or that the design's own words contradict, comes back to the architect before you build that half.

**The coordinator may call a QUIET window.** When the orchestrator messages you QUIET, finish the run in flight, start no `swift build`, `swift test` or `xcodebuild` until the orchestrator lifts it, and keep reading and typing.

**The record:** LIVE STATUS first; then per piece the pins with their red-on-old evidence and the randomized test's map after it; every PROVISIONAL; the final default and 1–1000 results with the coverage line; the whole-core counts; the hosted suites OWED; the canon drafts; anything found outside the batch (reported, never fixed). Your final message is a short summary pointing at the record.

**The environment traps: this plan's section 5, binding verbatim.**

#### BATCH 1b RECORD

**NOT DONE (first, by contract): the batch is open; nothing below is built yet.** This line is rewritten at the batch's close.

*The implementer's working record (`opus-implementer`, xhigh). Opened before any code. No QUIET window was on at hand-off.*

**LIVE STATUS** (no revert is in flight: deliverable 1's revert ran on the committed tree `4711d8007` and was restored by `git restore --staged --worktree`, `git diff` empty after)

| # | Deliverable | Status |
|---|---|---|
| R | Required reading (brief's list, in full) | DONE |
| 1 | The one dedupe rule (closes R4); the keeper pin's larger-id arm un-armed; E19 by hand; red-on-old | DONE (`4711d8007`) — 51 tests in 8 suites green; the soak's I4 re-baselined to {862}; RED with it reverted (below) |
| 2 | W1 writes the pointer; the settle (W2, W3, W4); its occasions, first among the post-batch repairs; the pins; red-on-old for the trigger guard and for the settle | NOT-STARTED |
| 3 | The merge overlay (W5); B5's comment; the rename; red-on-old for the overlay's pointer | NOT-STARTED |
| 4 | The colour: rule 1 (carry), rule 2 (spent), W5's ride; pins (b), (c), (h), E18's colour half, E25; the two `LanesTagColorSyncTests` docs; red-on-old for rule 1 | NOT-STARTED |
| 5 | B1; pins E26, E32; red-on-old | NOT-STARTED |
| 6 | The push's pre-pass; pin E31 | NOT-STARTED |
| 7 | The remaining convergence pins: VX-1151's (a), (d), (e), (f), (g) and the rest of design §10 | NOT-STARTED |
| 8 | THE BAR: `TagPathFoldSoakTests` with no known issue, default seeds and 1–1000 | NOT-STARTED |
| 9 | The whole core package | NOT-STARTED |
| 10 | `build-for-testing` for both apps; the hosted suites OWED | NOT-STARTED |
| 11 | Canon drafts in the record | NOT-STARTED |

##### Deliverable 1 — the one dedupe rule, as built

- **`fileUnderRoot`** (`Sync/TagFold.swift`, new): of the live applications of one fold class on one target — every live row of the table on the target whose tag resolves (`Queries.resolveTags`) to the live root, plus the subject — the smallest id survives and is filed under the root; every other is tombstoned on the repair's stamp keeping its own `tag_id`; non-survivors are tombstoned before the survivor is re-pointed, so the live-unique index never sees two live rows of a pair; every local write enqueued explicitly; returns whether the subject survives. Cost ∝ the target's live applications.
- **Its three callers** (`Sync/Repairs.swift`): the fold's application loop in `repairTagPathCollision` (each live application of the duplicate is the subject, the keeper the root); the arrival leg `repointApplicationUnderDeadDuplicateTag` (the arriving row the subject; re-pointed when it survives, else tombstoned keeping its `tag_id`); the pure-duplicate repair for `post_tag`/`block_tag` (`fileArrivingApplicationUnderLiveTag` — the arriving row's own live tag is the root; `repairDuplicateCollision` now serves `edge`, `reading_post` and the furniture pairs only).
- **PROVISIONAL P-1186-B1b-1 (the by-name leg's collision).** Design W2/D-6 keeps today's by-name re-point "byte for byte" for a DELETED root with a live tag at its path; design §4 says every site where two live applications of one class meet on one target — "an application's arrival" named — calls the one helper. They differ in one arm only: the by-name leg meeting a target that already wears the live tag. Built: the one rule there too (the leg's re-filing onto the live same-path tag is kept; the collision keeps the smaller id), because the pure-duplicate repair the same rows meet on other devices now keeps the smaller id, so today's "the existing wearing stands" would leave the crossed dedupe (R4's mechanism) open on the delete-then-remake road and on a fold made before this build. *Alternative:* today's bytes exactly (the arriving row tombstoned whenever the live tag is already worn there) — then the crossed dedupe stays on that road, outside the soak (its I4 does not judge a path with a delete). For the architect.
- **Pins:** `SyncRepairTests.duplicateTagPathsKeepTheEarlierCreated(earlierCopyHasTheSmallerID: false)` un-armed (no known issue: the note wears the keeper once on both devices); **E19** `TagFoldDedupeRuleTests.threeDevicesKeepOneWearingWhicheverApplicationIsTheSmaller(keepersApplicationIsTheLarger:)` — A mints the keeper, C wears it, B (never having pulled) mints and wears its own copy on the same note; three devices to quiescence; byte-identical, the note wears the keeper exactly once, the smaller application the survivor — both id orders (C's prefix `CC` or `0C`).
- **Run on this tree** (headless): `SyncRepairTests`, `TagFoldDedupeRuleTests`, `TagPathDrainConvergenceTests`, `TheDrainOrderTests`, `LanesTagColorSyncTests`, `TagFoldPointerSchemaTests`, `TagFoldResolutionTests`, `JournalDrainOrderTests`: **"Test run with 51 tests in 8 suites passed after 1.262 seconds."** (no known issue).
- **The soak's map after it** (default run, 27 seeds, 4.2 s): I1 · I2 · I3 green; **I4 RED ×1 (862 — R2, deliverable 2's)**, 581 and 921 (R4) now green; I5 RED ×1 (4); I6 RED ×14 (unchanged); I7 green. Coverage: folds 32 · stranding splits 33 · delete-then-remints 22 · rejects 14 · asked I3 49 · I4 41 · I5 10 · I6 28 · I7 27. `knownRed` I4 re-baselined to {862}; the header's crossed-dedupe road removed.
- **Red-on-old by revert** (`Sync/Repairs.swift` restored to its text at `a42ce4314` — the fold keeping the keeper's application, the arrival leg tombstoning the arriving row whenever the keeper is worn, the pure duplicate keeping the smaller of one `tag_id` pair; `TagFold.swift` left in, unused): **RED** — `duplicateTagPathsKeepTheEarlierCreated(earlierCopyHasTheSmallerID: false)` (4 issues: the note wears nothing on either device) and `threeDevicesKeepOneWearingWhicheverApplicationIsTheSmaller(keepersApplicationIsTheLarger: true)` (6 issues: all three devices); the arms where the keeper's application is the smaller stay green on old, as R4's mechanism says. "Test run with 13 tests in 2 suites failed … with 10 issues." Restored by `git restore --staged --worktree`; `git diff` empty.

## 9. Held for her (the morning bundle — nothing here stops the run)

1. **The cascade trigger gains one condition** (design D-3): a tag row that carries a fold pointer does not cascade to its applications. It is the one trigger change in the run, made so that "a retirement never takes anything with it" holds on every road by construction. PROVISIONAL until she has seen it; the alternative is in the design.
2. **The pointer is a declared foreign key** (D-2), **a retired row stays tombstoned** (D-1), **applications and sub-tags move while rules are read through** (D-4), **the two colour rules** (D-5), **the by-name re-point kept for deletes** (D-6): each PROVISIONAL with its alternative in the design.
3. The marker-16 artifact gains one column. Her deploy window keeps its shape; the checklist says what changed.
4. **A question: move the undeployed server event to marker 17?** A main build cut after the lanes event and before this run speaks marker 16 without the new column; against the deployed mirror it fails its first pulled tag with an unknown-column error instead of the clean "update first" refusal. Kept at 16 as her kickoff says, with a checklist line (every syncing device carries a build from this run's merge or later before the deploy). Moving to 17 is one changed line in the artifact and one constant, and gives the clean refusal. Her call.
5. **A question: should a fold make a living book catch up?** After a fold a book collecting by the surviving tag hears every new tagging, and a gathering shows every note at once; but the book never heard taggings made with the other copy before the two met. A catch-up would ring those notes at Arrivals. Not built; her option text for R-1186-2 can be read either way.
6. **The colour's four recorded costs** (design §5): each is a rare race in which a colour she cleared comes back once, a clearing does not reach the survivor, or a carried colour wins over one she set the same moment on another device. None loses a colour she chose on the tag she kept.
7. **One line for the encryption disclosure list:** the pointer tells the server that two of her tags once stood at the same place and name, without their names.
8. **The heal is narrower than the sitting's one test** (design §8): four tests, all required, so that a tag she deleted and re-made is never healed; what they leave out is on the residual ticket.
