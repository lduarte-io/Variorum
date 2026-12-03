# VX-1151 — Lanes & colour polish before 1.7: the EXECUTION PLAN and run record

**Ticket** VX-1151 (Umbrella, Books, High) · **Branch** `vx-1151-lanes-colour-polish` · **Worktree** `~/dev/variorum-vx-1151` (Pro) · **Shape** `/architect-phase` · **Stage coordinator** dec3 (claim name `vx-1151`) · **Predecessor** VX-1085 (`notes/plans/vx-1085-execution-plan.md`, FOR A LATER READER at its top) · **Design record** `notes/plans/vx-1036-organizing-inside-a-book.md` (§4f over §4d over §4b)

**STATUS — OPEN (kicked off 2026-12-03 at her sitting; an away run; the PR is HELD for her look before any merge).**

---

## FOR A LATER READER

*(Written whole at closeout. Until then, the state in five lines.)*

- The run polishes what VX-1085 shipped, before the marker-16 deploy and the 1.7 release, which both wait for this merge.
- Her kickoff rulings are §2 (R-1151-1…6). The roster is §1; the batches are §3; LIVE STATUS is §7; each batch's brief and record are §8.
- One `Sync/` member (VX-1156) changes SyncSpec §7's `tag.path` rule; the run holds the one `Sync/`-custody slot by dec3's grant.
- `tag.color` widens from six token names to "a default's name or a six-digit hex" inside the still-undeployed marker-16 event: no new column, no marker move.
- Nothing merges without her word (R-1151-1).

---

## 1. The roster (the Linear sub-issue listing, read 2026-12-03 at kickoff — the listing is the roster)

| Member | Kind · priority | What it is |
|---|---|---|
| **VX-1156** | Bug (Confirmed) · Medium · Castle & sync | A fresh device's first sync can drop a chosen tag colour: the `tag.path` dedupe keeps the smaller id, a coin toss. The `Sync/` member. |
| **VX-1138** | Bug (Confirmed) · Low · Books | A rare three-lane NOT-coupled shape greys a lane's "+" with a sentence naming the wrong lane (`notes/plans/vx-1085-ladder-r4-opus.md`, R4-F2). |
| **VX-1150** | Feature · Medium · Settings | A full colour selector for tags: twelve opinionated defaults plus hex. Supersedes the six-token rule (R-1085-4) at this run's merge. |
| **VX-1149** | Improvement (Confirmed) · Medium · Settings | Settings ▸ Tags: the swatch row does not show a tag's current colour. |
| **VX-1134** | Improvement · Low · Books | Tag colour on the remaining name-renderings: tag-grouped headings, the rule editor's terms, the Collecting sentences, the pickers' rows. |
| **VX-1136** | Improvement (Confirmed) · Low · Books | The tag suggestion list's uncoloured rows keep a light-appearance hue in dark mode. |
| **VX-1157** | Improvement (Confirmed) · Low · Settings | Delete Unused Tags: the confirm names a lane that uses the tag. |
| **VX-1146** | Bug (Confirmed) · Medium · Books | An empty lane offers no drop target. |
| **VX-1147** | Improvement (Confirmed) · Medium · Books | A lane's new-note press scrolls the lane heading off screen. |
| **VX-1148** | Bug (Confirmed) · Medium · Books | The whole page flashes when a lane's new-note press lands. |
| **VX-1139** | Bug (Suspected) · Low · Books | The New Gathering sheet draws no "a lane for each tag" quick path. |
| **VX-1132** | Bug (Confirmed) · Medium · Performance | An idle Mac app keeps a core busy while the toolbar's wing name scrolls. |

**Riders, seated at her kickoff answer (sub-issues now):** VX-960 (Settings ▸ Tags: a new tag reads the app's wing, not the pane's — Suspected) · VX-399 (the tag-delete confirm gains the undo helper line — Wording).

**Left the run at her word (R-1151-6):** VX-1133 (a dangling-wing book's bulk tagging and outflow) — Needs Lillian, with VX-1021, as the dangling-wing family. Nothing of it is built here.

**No editor-seam line and no custody/keychain line is expected anywhere in this run. A batch that finds it needs one (`EditorTextView`, `BlockRangeIndex`, `PaneSurface`, the read tier, custody) STOPS and reports.**

## 2. The kickoff sitting — 2026-12-03 (her rulings; the run's own ids R-1151-…)

Asked as two question batches. Her picks are quoted as offered; her typed words are quoted exactly.

| id | Ruling |
|---|---|
| R-1151-1 | **The mandate** — her pick: "Away run, hold the merge". Build everything provisionally, run the ladder, the walk and the gate, dress the dev store, then HOLD the PR for her look at the twelve colours and the selector (faces that exist only in words are shown to her before the merge — the lanes precedent). Anything needing her is bundled for her next sitting. |
| R-1151-2 | **The cast** — her pick: "Opus implements". An `opus-implementer` at xhigh builds every batch, the `Sync/` one included. The ladder's round 1 is DUAL (her word in the ticket, 2026-12-01 — the dual-reviewer experiment, round 2 of 3): `opus-reviewer` then `fable-reviewer`, independent, sequential, REVIEW_PROMPT verbatim, neither seeing the other's findings; the comparison is a closeout deliverable. The Fable-reviews-`Sync/` rule is unchanged. |
| R-1151-3 | **VX-1156's road** — her pick: "Account's tag wins + carry colour". The option as she read it: "A copy this device has never uploaded always yields to the tag already on the account, so a fresh install can never retire your tag: colour, rules, lanes and applications all stay as they are. The colour carry (next option) is built too, for the rare true tie where both devices had uploaded. This changes SyncSpec §7's tag rule — a canon change, yours — and is the larger Sync diff." The carry, as she read it: "When the kept tag has no colour and the retired one has, the colour moves onto the kept tag." **The mechanism is the architect's and is PROVISIONAL — §8 batch 1 carries it (P-1151-B1-1) and why it is not the "never uploaded" test in those words.** |
| R-1151-4 | **VX-1150's selector** — her pick: "Hex field + macOS colour picker". The tag's colour popover shows the twelve swatches, none, a hex field, and a colour well that opens macOS's own picker and fills the hex. A custom colour is stored as a six-digit hex and adapted for light and dark the way the theme's custom tint is. The same control could later serve the theme's custom palette (VX-219, which waits on her). |
| R-1151-5 | **Riders** — her picks: VX-960 and VX-399 ride. |
| R-1151-6 | **The dangling-wing family** — her typed words, verbatim: "if there's a danging wing family - i'd tag vx-1021 and vx-1133 with that. seems like more of a product sitting - arguably, deleting a wing should delete the book? i don't know what happens right now, but tag those as needs lillian and add this info." Done at kickoff: both tickets are Needs Lillian, related, each carrying her words, what canon says happens today, and the question for the sitting; VX-1133 left this run's roster. |

**Standing rulings this run builds to (not re-litigated):** her 2026-12-01 sitting — VX-1150 ("there can be an opiniated 12 default tag colors though, to give people a few more options that are sure to look good no matter the theme. but there should be a full hex color selector."), VX-1156 ("it seems really annoying that a tag color you specifically chose would be removed just because you downloaded a new device - that honestly needs to go in the fix umbrella as well. 1.7 can wait for that to be fixed / done properly."), VX-1157 ("i agree we can add a wording improvement to this so it isn't a surprise."), VX-1147 (the screen should not move at all when the press's landing place is already visible; scroll only as much as needed to show the new note); the lanes design L-1…L-10 with §4d and §4f; R-1036-32 and R-1036-41; the marker-16 deploy is hers alone (R-1085-2) and no server act happens in this run.

## 3. The batches (six, strictly sequential; one acceptance unit per implementer session; a fresh `opus-implementer` each)

| # | Batch | Members | Kind · acceptance evidence |
|---|---|---|---|
| 1 | **The `tag.path` repair** | VX-1156 | Sync — one repair rule. Convergence suites on the two-client fake server for every shape in the brief, each new behaviour red-on-old by behavioural revert; `swift test` green. The live two-device round cannot run before her marker-16 deploy and rides her deploy window (recorded in the handoff). |
| 2 | **The planner's false grey** | VX-1138 | Domain — pin first on the measured shape; the narrow fix or a STOP with a proposal; the planner soak holds. |
| 3 | **The colour selector** | VX-1150 · VX-1149 · rider VX-960 | UI + domain — the stored value and its inks, the twelve, the hex road, the popover with the well, the current colour shown; the ink pins over every voice × palette × appearance; a local swatch sheet for her; hosted pins; the walk. |
| 4 | **Colour on the remaining faces and the Settings words** | VX-1134 · VX-1136 · VX-1157 · rider VX-399 | UI — each named rendering wears the colour; the dark fallback; the two confirms' sentences; hosted pins; the walk. |
| 5 | **The lane faces** | VX-1146 · VX-1147 · VX-1148 · VX-1139 | UI — one gathering page: the empty-lane drop, the new-note landing without scroll or flash (frame pins, red-on-old), the mint sheet's quick path; hosted pins; the walk. |
| 6 | **The marquee's idle cost** | VX-1132 | App shell / performance — a budget pin (no per-frame window layout while the name scrolls) and a measured idle sample on the Debug build under a stage claim. |

Then: the ladder over the COMBINED diff (round 1 DUAL, R-1151-2; hard cap five), the acceptance walk (the orchestrator's hands, dev-store Debug build), the merge gate at dec3's window (whole Mac target + whole phone target — `App/Variorum/Shared/` changes, so the phone leg is mandatory), the final comment pass, the dev-store dressing, the refreshed 1.7 notes, the closeout — and the PR HELD for her (R-1151-1).

**Sizing (said to her at kickoff):** six small units under one theme, no phase-sized unit beyond the colour selector; inside `notes/PhaseSizingGuidance.md`.

## 4. Owed at the close (beyond CLAUDE.md's standing ritual)

- **The marker-16 event's records, amended in place:** `Server/supabase/19_vx1085_lanes.sql`'s `tag.color` comment (a default's name or a six-digit hex; no DDL change — the artifact stays WRITTEN, NEVER RUN), `notes/plans/vx-1085-deploy-checklist.md` where it names the six tokens or the repair, and SyncSpec §12's HELD entry: the marker also fences the `tag.path` keeper rule (a marker-15 build keeps the smaller id; two rules on one mirror could each retire the other's keeper).
- **Canon deltas in the two-file shape:** SyncSpec §7 (`tag.path`) · AppSpec §7 (`tag.color`'s comment) and §9's Lanes line · OperationContracts (setTagColor; the dedupe sentence) · SurfaceContracts (The app — Settings ▸ Tags; The Bookcase and books — lanes, the colour sentence) · MCPSpec only if a wire answer moves · the dated entry and narratives to `notes/AppSpecRecord.md` at the merge moment · `notes/plans/run-finals-ledger.md` · `Tools/canon-size` in the handoff.
- **ReleaseNotes-1.7.md refreshed** (public copy, plain style, no ticket ids, nothing addressed to her) — a draft for her approval; no release act in this run.
- **The dual-review comparison** (overlap · each model's uniques · severities) in §9 and in the handoff.
- **MOBILE PARITY:** a `notes/MobileSoul.md` row — the phone carries `tag.color`'s wider value and reads an unknown value as no colour; VM-294 draws it.
- QUESTIONS entries for every PROVISIONAL; the rulings reconciled against what shipped; every filed ticket triaged and seated under an umbrella (her residual-umbrella wish); the filed-tickets checklist in the handoff and as the session's last chat message; the handoff `notes/handoffs/vx-1151-handoff.md`; build debris and walk evidence deleted after the merge; the slot answered "nothing further owed" to dec3.

## 5. Environment traps (binding; every batch brief carries this section verbatim)

- Work ONLY in `~/dev/variorum-vx-1151` on branch `vx-1151-lanes-colour-polish`. Never switch `~/dev/variorum` off `main`; never commit from it.
- Instance checks use the bracket form so the pattern cannot match itself: `pgrep -fl '[V]ariorum.app/Contents/MacOS'`, and discriminate by PATH (the test host matches mid-run). A real-store instance (`/Applications/Variorum.app`) is never quit or killed. No Release build and no `/Applications` act in this run.
- Headless `swift build` / `swift test` on the core package never needs the stage. EVERY `xcodebuild test` run and anything on screen needs a HELD stage claim: the ORCHESTRATOR requests it from dec3 (claim `vx-1151`) — an implementer never claims the stage itself; it ends its turn with the hosted runs listed as OWED and the exact `-only-testing` type list.
- Mac tests from `App/Variorum/`: `xcodebuild -scheme Variorum -destination 'platform=macOS'` with suite-level `-only-testing` (TYPE names — a file can hold several types — as a zsh ARRAY); confirm the "Test run with N tests" line; "Executed 0" is no verdict; "Restarting after unexpected exit" means a missing verdict. Never add a custom build configuration. zsh `pipestatus`. `xcodebuild build-for-testing` compiles without the runner and needs no stage.
- A build is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commits, never bypassed); the batch record's LIVE STATUS section written at the START and flipped in the same commit as each piece; unverified claims marked PENDING; synchronous foreground waits only (poll a log with a `grep -q … && break; sleep 5` loop — never end a turn waiting on a background run); never spawn subagents except ONE Sonnet at a time for external facts, read-only; commit before any behavioural revert, announce the revert in the record first, restore with `git restore --staged --worktree <file>` and verify by `git diff`.
- Commits: no attribution trailer of any kind. The repo is PUBLIC — every commit message and note is public copy; placeholder vocabulary for identifiers.
- **The server is UNTOUCHED this run.** No PAT use, no Supabase act. Main's builds speak marker 16 and the production mirror is at 15, so the prod test road refuses — expected.
- The dev store (`io.lduarte.Variorum.debug`) is the only store any walk or test touches; `mcp__variorum__*` tools reach her REAL app and are never called.
- A fix needs a self-traced concrete mechanism; every bug-class fix lands with a red-on-old pin verified by behavioural revert; a pin green on both sides exposes the finding as hollow — record it, do not fix it. Ambiguity that does not gate the core: build the most spec-defensible option, mark it PROVISIONAL (ids `P-1151-B<n>-<k>`) with the alternatives beside it. Ambiguity that gates the core: STOP and report.
- Comments in code follow CLAUDE.md's comment rule (what is true now and why, at most one pointer; no dates, no her-words, no round ids, no tombstones).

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

**This run adds:** colour gating and every new door are DATA in the capability registry where they are routed acts (P-1); every new door fires-and-does (P-2); no broadcast carries a colour or lane decision (P-4); a custom colour's ink is DERIVED in the token layer — no literal colour is drawn outside it (P-8); invalidation ∝ realized rows.

## 7. LIVE STATUS and ledger

| # | Item | Status |
|---|---|---|
| 1 | Kickoff: preflight read (SyncSpec whole · MCPSpec whole · OperationContracts whole · SurfaceContracts' app and Bookcase sections · QUESTIONS #288 · resiliency · sizing · the workflow transition · the board), rulings recorded, worktree + branch up, in-flight row pushed (`e49e38392`), riders seated, VX-1133/VX-1021 to Needs Lillian, VX-1151 In Progress | DONE 2026-12-03 |
| 2 | dec3: the `Sync/`-custody slot GRANTED explicitly (2026-12-03), held until "nothing further owed" at the hard stop; stage forecast logged (pin runs · the walk · the gate) | DONE 2026-12-03 |
| 3 | Batch 1 — the `tag.path` repair (VX-1156) | NOT STARTED |
| 4 | Batch 2 — the planner's false grey (VX-1138) | NOT STARTED |
| 5 | Batch 3 — the colour selector (VX-1150 · VX-1149 · VX-960) | NOT STARTED |
| 6 | Batch 4 — colour on the remaining faces and the Settings words (VX-1134 · VX-1136 · VX-1157 · VX-399) | NOT STARTED |
| 7 | Batch 5 — the lane faces (VX-1146 · VX-1147 · VX-1148 · VX-1139) | NOT STARTED |
| 8 | Batch 6 — the marquee's idle cost (VX-1132) | NOT STARTED |
| 9 | The ladder (round 1 DUAL) | NOT STARTED |
| 10 | The acceptance walk · the merge gate · the final comment pass · the dev-store dressing | NOT STARTED |
| 11 | Closeout; the PR HELD for her | NOT STARTED |

**Baselines (main `957c54696`, from VX-1141's gate on the same code, 2026-12-02):** whole Mac 6,748 tests / 1,182 suites with main's 14 known issues; whole phone 1,335 / 239 with 6 known; core counts are taken at batch 1's first full run and recorded here.

**For her next sitting (bundled; nothing here blocks the build):**

1. P-1151-B1-1 — the keeper rule's mechanism (§8 batch 1).

## 8. Batch briefs and records

*(Each brief is written at its batch's seam and is the implementer's whole context — self-contained, naming required reading by section.)*

### BATCH 1 — the `tag.path` repair (VX-1156) — the `Sync/` batch

**The product frame first.** Variorum is a writing app; its sync keeps one author's library the same on her Mac, her second Mac and her phone. Tags are hers: she names them, colours them, and builds gatherings and lanes from them. This batch makes sure a new device joining her account can never take a tag's colour away or retire the tag she has been using.

**Required reading, in full, before any code:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole — §3, §5, §6, §7 and §12 most of all) · `notes/sync-postmortem-fragments.md` · `notes/OperationContracts.md` (the Lanes entry's `setTagColor` sentence and "Tags, comments, presentation, references") · `notes/SessionResiliencyProtocol.md` · this plan's §2, §5, §6 and this brief · in `notes/plans/vx-1085-execution-plan.md` ONLY batch 2's record lines on `LanesTagColorSyncTests` (piece 5) and the flag B2-F2. Code: `Sources/VariorumCore/Sync/Repairs.swift` (`repairTagPathCollision`, `repointApplicationUnderDeadDuplicateTag`, and the OWNED-exclusivity repair for how a `created_at`-ranked rule is written and compared), `SyncEngine.swift` (`recordSeq`, `knownSeq`, the push-accept and pull-apply paths), `SeededFurnitureDedupe.swift`, `BookWingMend.swift` (its tag adoption leans on this repair), `Tests/VariorumCoreTests/LanesTagColorSyncTests.swift` and the existing `tag.path` repair tests.

**What is wrong today (traced by the orchestrator in canon and in `repairTagPathCollision`; you re-trace it yourself before building).** When two live `tag` rows share `(wing_id, path)`, the repair keeps the lexically smaller `id`, re-points the other's applications, and tombstones it. A fresh install seeds its starter tags before sign-in, so its first pull meets the account's tags of the same paths: a coin toss per tag. When her tag loses: (1) its colour stays on the dead row (pinned today as `aColourOnTheLargerIdDuplicateIsLostWithItsRowOnBothDevices`); (2) every application of it is rewritten and pushed, ∝ its wearers; (3) by the grammar's letter — dead terms match nothing — any `reading.query_spec`, `reading.lanes` or `reading.auto_tag_ids` naming the retired id goes dead (claimed from canon, NOT yet pinned).

**Her ruling (R-1151-3):** the account's tag wins, and the colour carry is built too.

**The architect's mechanism — P-1151-B1-1, PROVISIONAL, pre-ruled with a stop condition.**

- **Rule K — the keeper.** Of two live rows colliding on `(wing_id, path)`, the EARLIER-CREATED keeps (`tag.created_at` ascending); equal stamps fall to the smaller `id`, as today. Converged bytes only — every device holding the same two rows picks the same keeper (the measure the OWNED-exclusivity repair adopted, SyncSpec §7).
- **Why not "the copy this device never uploaded yields", in those words.** That test reads local-only knowledge (`sync_row_seq`). The orchestrator's trace: a push the server accepted while the device died before recording the accept leaves the device believing its row was never uploaded; if another device already pulled that row live beside a rival, the two devices can each retire the other's keeper — both tags dead. Rule K gives her chosen outcome on the everyday road (a fresh install's seed copy is minted at install time, later than the account's tag) without any local-only fact. Where it differs from her option's words: a device carrying long-unsynced tags of its own that joins an account holding a NEWER same-path tag keeps the older one, whichever side it came from.
- **Rule C — the carry.** After the keeper is chosen: when the keeper's stored `color` is NULL and the duplicate's is not, the keeper takes the duplicate's stored value byte for byte (never parsed — `Sync/` does not interpret a colour), with its explicit outbox row. A keeper that already holds any non-NULL value keeps its own.
- **PREMISE CHECK — do this FIRST and write its result into the record before building. STOP and end your turn with a report, building nothing of Rule K, if any premise fails:**
  1. Every `tag` row carries a non-NULL `created_at` in one format that the repair can order exactly as the OWNED repair orders `reading_post.created_at` (reuse its comparison; say what it is).
  2. The seeders mint starter tags through `createTag` with the live date dependency, so a fresh install's seed tags are stamped at install time (name the call sites you read). A seeder that stamps a FIXED date fails this premise.
  3. No other code depends on the smaller-id keeper in a way Rule K would make disagree: enumerate every reader — `repointApplicationUnderDeadDuplicateTag` (its doc claims it is byte-identical to the collision repair), the seeded-furniture fold's tag-path judgement, the sample-library dedupe's reserved tag, `BookWingMend`'s adoption, the cross-wing adopt — and give each a verdict (UNAFFECTED with the reason, or CHANGED with the change).
  4. The incoming row and the local rival are both readable with their `created_at` and `color` at the repair's call site, in both arrangements (incoming keeper, local keeper).
- **Also in the premise step — the confirm pin for claim (3):** build a pin that folds two same-path tags where the loser is named by a gathering's rule, by a lane's rule and by a book's outflow set, and assert what the reads do afterwards. RED confirms the dead-term class; GREEN means record-only. **Either way this batch does NOT repair rule terms** — report the result; the orchestrator tickets it.

**Deliverables (each its own commit, pushed; LIVE STATUS flipped in the same commit):**

1. The premise check's record and the confirm pin.
2. Rule K in `repairTagPathCollision`, with every reader from premise 3 aligned.
3. Rule C, with explicit outbox rows in both arrangements (when the incoming row is the keeper, the row that LANDS carries the colour and stays enqueued so its push ships it).
4. **Convergence tests on the two-client fake server (a sync change without one is unreviewed).** At least: (a) the fresh-device road — the account's older coloured tag meets a newer uncoloured copy holding the SMALLER id: the account's tag keeps, its colour stands, its applications are NOT rewritten (assert no outbox row for them), both devices converge, in both pull/push orders; (b) equal stamps fall to the smaller id and the colour carries onto an uncoloured keeper, both devices, outbox rows asserted; (c) both coloured — the keeper keeps its own; (d) a duplicate arriving already dead still has its late applications re-pointed; (e) three copies of one path (two fresh devices and the account) converge to the earliest; (f) idempotence — a second pass writes nothing; (g) the seeded-furniture fold still folds a seeded gathering whose rule names the retired tag; (h) the old pin `aColourOnTheLargerIdDuplicateIsLostWithItsRowOnBothDevices` is replaced by its opposite. Every repair test asserts its outbox rows.
5. Red-on-old for Rule K and for Rule C separately, each verified by behavioural revert (commit first; announce the revert in the record; restore and verify).
6. `swift test` — the whole core package, green; record the counts and any known issues by name.
7. **Drafts in the record, not applied to canon:** SyncSpec §7's `tag.path` line as it should read; OperationContracts' dedupe sentence; one sentence for SyncSpec §12's HELD marker-16 entry (the marker also fences this rule).

**Out of scope, stop if reached:** any change to another §7 repair's rank; `Server/`; custody or keychain code; the seeders; repairing rule, lane or outflow terms.

**The record:** append `#### BATCH 1 RECORD` under this brief — LIVE STATUS first (per piece: DONE (hash) · IN-PROGRESS · NOT-STARTED; unverified claims PENDING), then the premise check, the traces, the pins with their red-on-old evidence, every PROVISIONAL with its alternatives, and anything found outside the batch (reported, never fixed).

**Hosted runs owed:** none expected (headless core). If you find a Mac-hosted suite that exercises this repair (`TutorialFurnitureFoldTests` is one), list it with its exact type names as OWED — the orchestrator runs it at a stage window.

#### BATCH 1 RECORD

*Implementer: `opus-implementer` (xhigh), session 1. No revert is in flight.*

**LIVE STATUS**

| # | Deliverable | Status |
|---|---|---|
| 1 | The premise check (four premises) and the confirm pin for claim (3) | IN-PROGRESS — reading done; verdicts being written |
| 2 | Rule K in `repairTagPathCollision`, every reader aligned | NOT-STARTED — gated on deliverable 1 |
| 3 | Rule C, explicit outbox rows in both arrangements | NOT-STARTED — gated on deliverable 1 |
| 4 | Convergence tests (a)–(h) on the two-client fake server | NOT-STARTED — gated on deliverable 1 |
| 5 | Red-on-old for K and for C, by behavioural revert | NOT-STARTED — gated on deliverable 1 |
| 6 | `swift test`, the whole core package | NOT-STARTED |
| 7 | Canon drafts (SyncSpec §7, OperationContracts, SyncSpec §12) in this record | NOT-STARTED |

## 9. THE LADDER

*(Opens after batch 6.)*
