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

**The fence (hers):** this run owns `Sources/VariorumCore/Sync/`, the tag schema and its migration, `Domain/RuleGrammar` and the queries that read a rule's or a lane's tags. VX-1232 owns the lanes' and gatherings' faces and book pages; VX-1086 the Library, the sidebar and Settings ▸ Wings; VX-1170 the Takes and Compare boards and the editor seam. A line this run needs in another effort's file is asked through dec11 first. Agreed with dec11 on 2026-12-13: VX-1232 does VX-1231 (comment-only, `Domain/GatheringMint.swift`) in its own run; VX-1086's batch 1 edits wing comparisons in `Operations+Intake.swift`, `ShelfQueries.swift` and `Timeline.swift` as minimal hunks, and this run's batch 2 adds its resolve calls beside them without restructuring. Also granted to VX-1086 the same night: ONE hunk in `Queries.ruleMatchSQL` (`Queries/ReadingAssembly.swift`) — the wing predicate and its bound argument only, for the dangling-wing rule, with its pin — and the `livingBooks(db, wingID:)` line in `Operations+Intake.swift`; a changed signature is sent here in one line. Batch 2 merges main in first and adds its resolve call in that function beside the hunk. No objection to VX-1086's listed wing-comparison hunks elsewhere (`Operations+Shelf`, `+ReadingFilter`, `+Versions`, `+Ownership`, `+StarredGathering`, `TourQueries`, the book name guard).

## 3. The batches (strictly sequential; one agent at a time; a fresh `opus-implementer` per batch)

| # | Unit | Its evidence |
|---|---|---|
| 0 | The design, and ONE Opus cold read of it against SyncSpec and the randomized test | the findings file, each finding dispositioned here before batch 1's brief is written |
| 1 | **The schema event and the fold's write side** (`Sync/`): `v1_40`, the mirror artifact and its checklist, the keeper, the drain, the pointer retirement, the one dedupe rule, the settle, the merge overlay, the two belts | the randomized test with no known issue on the default run and on seeds 1–1000; the convergence pins; red-on-old by revert for each mechanism; the whole core package |
| 2 | **The read side**: one resolver, and every stored tag id read through it (VX-1172, R-1186-2) | the sweep table, every row FIXED with a named pin or SAFE with its mechanism; `TagPathFoldTermsTests` un-armed and widened; the whole core package |
| 3 | **Three small units in one session**: the seed stamp (VX-1171), the heal (VX-1325), VX-1187's confirm pin | a pin each; the heal dropped whole to its residual ticket if the plain case proves complex |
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
| 0c | The cold design read | IN-PROGRESS — one Opus reader, findings to `notes/plans/vx-1186/design-read-opus.md` |
| 0d | The findings dispositioned; the design amended; batch 1's brief written | NOT-STARTED |
| 1 | Batch 1 — the schema event and the write side | NOT-STARTED |
| 2 | Batch 2 — the read side | NOT-STARTED |
| 3 | Batch 3 — the seed stamp, the heal, the Prince pin | NOT-STARTED |
| L | The ladder | NOT-STARTED |
| C | Closeout, the gate, the PR | NOT-STARTED |

## 8. Batch briefs and records

*(Each brief is written at its batch's seam and is the implementer's whole context — self-contained, naming required reading by section.)*

## 9. Held for her (the morning bundle — nothing here stops the run)

1. **The cascade trigger gains one condition** (design D-3): a tag row that carries a fold pointer does not cascade to its applications. It is the one trigger change in the run, made so that "a retirement never takes anything with it" holds on every road by construction. PROVISIONAL until she has seen it; the alternative is in the design.
2. **The pointer is a declared foreign key** (D-2), **a retired row stays tombstoned** (D-1), **applications and sub-tags move while rules are read through** (D-4), **the two colour rules** (D-5), **the by-name re-point kept for deletes** (D-6): each PROVISIONAL with its alternative in the design.
3. The marker-16 artifact gains one column. Her deploy window keeps its shape; the checklist says what changed.
