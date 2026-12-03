# VX-1151 — Lanes & colour polish before 1.7: the EXECUTION PLAN and run record

**Ticket** VX-1151 (Umbrella, Books, High) · **Branch** `vx-1151-lanes-colour-polish` · **Worktree** `~/dev/variorum-vx-1151` (Pro) · **Shape** `/architect-phase` · **Stage coordinator** dec3 (claim name `vx-1151`) · **Predecessor** VX-1085 (`notes/plans/vx-1085-execution-plan.md`, FOR A LATER READER at its top) · **Design record** `notes/plans/vx-1036-organizing-inside-a-book.md` (§4f over §4d over §4b)

**STATUS — OPEN (kicked off 2026-12-03 at her sitting; an away run; the PR is HELD for her look before any merge).**

---

## FOR A LATER READER

*(Written whole at closeout. Until then, the state in five lines.)*

- The run polishes what VX-1085 shipped, before the marker-16 deploy and the 1.7 release, which both wait for this merge.
- Her kickoff rulings are §2 (R-1151-1…6). The roster is §1; the batches are §3; LIVE STATUS is §7; each batch's brief and record are §8.
- The one `Sync/` member (VX-1156) is HELD for her: its soak found four loss roads in the shipped `tag.path` fold (VX-1178) and the fold's redesign is her decision (`notes/plans/vx-1151/memo-tag-fold.md`). No `Sync/` line has changed. The run holds the one `Sync/`-custody slot by dec3's grant until she rules.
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

**Born in the run and seated in it:** VX-1171 (the sample books' tags are stamped with the book's fixed date — batch 1, AR-3).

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
| R-1151-7 | **The cast after the Fable limit** — her words, verbatim (2026-12-03, late afternoon, after switching the orchestrator's model): "I've changed your model to opus because we hit the Fable limit - continue your work. Opus only reviews are fine." From here the orchestrator is Opus and every cold review is an `opus-reviewer`; no `fable-reviewer` runs in this run. R-1151-2's dual round therefore does not run here — the architect's reading, for her to confirm: the dual-reviewer experiment's round 2 moves to the tag-fold run, where a `Sync/` diff exists to compare on (batch 1 is held, so this run carries no `Sync/` line). |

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

Then: the ladder over the COMBINED diff (`opus-reviewer`, R-1151-7 — the dual round of R-1151-2 does not run here; hard cap five), the acceptance walk (the orchestrator's hands, dev-store Debug build), the merge gate at dec3's window (whole Mac target + whole phone target — `App/Variorum/Shared/` changes, so the phone leg is mandatory), the final comment pass, the dev-store dressing, the refreshed 1.7 notes, the closeout — and the PR HELD for her (R-1151-1).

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
| 2c | Main merged in again (`cd89a986b`: VX-978's merge `472e2bab5` and its ledger; trial-merge clean per dec3); `build-for-testing` (Variorum) SUCCEEDED on it | DONE 2026-12-03 |
| 2b | Main merged in at a seam (`78b01fd8b`: VX-1162's merge `e5d77d30f` and its ledger commit; dec3's trial-merge intersection was empty); the core package builds | DONE 2026-12-03 |
| 3 | Batch 1 — the `tag.path` repair (VX-1156 · VX-1171) | **HELD FOR HER.** Three sessions, each stopped by its own check as briefed (`3792be787` · `8daae0994` · `31c2f7506`); no `Sources/` line changed. Session 3a's soak found four loss roads in the SHIPPED fold (VX-1178) and showed the settled design closes one of them. The memo for her: `notes/plans/vx-1151/memo-tag-fold.md`. On the branch: the soak, the pins, two sketches |
| 4 | Batch 2 — the planner's false grey (VX-1138) | **CLOSED headless** (tip `e149bd6ff`; the orchestrator re-ran the six planner suites: 65 tests / 6 suites green). Pin red at the tip, green with the fix; a last-resort ask behind the lane door's two asks (`accepts`); the sweep moved 404 false greys of 10,480 doors and nothing else; the lanes soak draws NOT-coupled sets; core 4,407/614 with the 15 standing known issues, MCP 768/143. Born: VX-1183 (the steering's wider false greys — Low). Hosted regressions RAN GREEN at batch 3's stage window (row 5): `LaneMoveFacesTests` · `LaneMintFacesTests` · `LaneEditFacesTests` · `BookcaseGatheringCountTests` · `GatheringCollectReceiptTests` · `GatheringCollectStarReceiptTests` · `NewNoteInBookTests` · `TutorialMCPChapterTests`. The final comment pass owes `GatheringMint.swift`'s older ladder-round ids |
| 5 | Batch 3 — the colour selector (VX-1150 · VX-1149 · VX-960) | **BUILT headless** (tip `ec3a44d0a`; orchestrator re-ran the core colour suites: 46 tests / 10 suites green with the soak's armed issues): `TagColorChoice` (a default's name or `#RRGGBB`), twelve defaults (the six shipped inks byte-identical), derived custom inks, the popover with swatches, none, hex field and colour well; VX-1149 traced (an uncoloured tag's row drew an empty ring while its pills wore their hue); VX-960 real and fixed; the swatch sheet `notes/plans/vx-1151/tag-colours.html`; core 4,413/615 + MCP 768/143 green with the 15 standing known issues; both `build-for-testing` green. **HOSTED, the orchestrator's stage window 16:19–16:23 (claim `vx-1151`, dec3's GO):** batches 2 and 3's 38 suites — 218 tests / 38 suites GREEN, 38 of 38 executed, 1 expected skip (`TagColourSheetTests.writeTheSheet`, the opt-in generator), 0 restarts, 0 `.ips`; red-on-old by two one-line working-tree reverts in one rebuild — `VX1149RowSwatchTests` RED (3 issues) and `VX960CreateTagWingTests` RED (1 issue), restored, `git diff` and `git diff --cached` empty, re-run GREEN (4/2). **Batch 3 CLOSED** (the walk shows the twelve and the selector to her eyes later). Owed at closeout from it: `Sync/SyncSchema.swift`'s `tag.color` comment (the comment pass — a `Sync/` line, not the orchestrator's hands), artifact 19's comment and the deploy checklist; VM-294 reads through `TagColorChoice`/`TagColorInk` |
| 6 | Batch 4 — colour on the remaining faces and the Settings words (VX-1134 · VX-1136 · VX-1157 · VX-399) | IN PROGRESS (the brief is in §8) |
| 7 | Batch 5 — the lane faces (VX-1146 · VX-1147 · VX-1148 · VX-1139) | NOT STARTED |
| 8 | Batch 6 — the marquee's idle cost (VX-1132) | NOT STARTED |
| 9 | The ladder (round 1 DUAL) | NOT STARTED |
| 10 | The acceptance walk · the merge gate · the final comment pass · the dev-store dressing | NOT STARTED |
| 11 | Closeout; the PR HELD for her | NOT STARTED |

**Baselines (main `957c54696`, from VX-1141's gate on the same code, 2026-12-02):** whole Mac 6,748 tests / 1,182 suites with main's 14 known issues; whole phone 1,335 / 239 with 6 known; core counts are taken at batch 1's first full run and recorded here.

**For her next sitting (bundled):**

1. **The tag fold — her design decision (the memo `notes/plans/vx-1151/memo-tag-fold.md`; VX-1178, VX-1156, VX-1171, VX-1172).** Choices A (a fold pointer, one new column riding marker 16), B (close each road without a column), C (the measured improvement now, redesign after), D (no sync change in 1.7); whether the fold is its own run; whether 1.7 waits for it. The architect recommends A, as its own run, decided before the marker-16 deploy. Batch 1 is HELD until she rules.
2. Inside choice C only: P-1151-B1-1 (the earlier-created tag keeps, where her option's words said "a copy this device has never uploaded yields"), P-1151-B1-4 (the push sends tags in the keeper's order and holds a re-made tag behind its delete), P-1151-B1-3 (the sample books' tags stamped at install time — VX-1171).
3. VX-1172 — the dead rule, lane and outflow terms: choice A closes it; otherwise her call where it is seated.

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
| 1 | The premise check (four premises) and the confirm pin for claim (3) | DONE (`145dff363`) — **PREMISE 2 FAILS; the batch STOPPED here per the brief.** Premises 1 and 4 hold; premise 3 found two readers the list did not name, one of them a loss road under Rule K as specified. The confirm pin is RED (the dead-term class is real), committed armed under `withKnownIssue`. |
| 2 | Rule K in `repairTagPathCollision`, every reader aligned | NOT-STARTED — STOPPED: waits on the architect's ruling on premise 2 and on the drain-order finding (premise 3 (f)) |
| 3 | Rule C, explicit outbox rows in both arrangements | NOT-STARTED — STOPPED (same) |
| 4 | Convergence tests (a)–(h) on the two-client fake server | NOT-STARTED — STOPPED (same) |
| 5 | Red-on-old for K and for C, by behavioural revert | NOT-STARTED — STOPPED (same) |
| 6 | `swift test`, the whole core package | NOT-STARTED — only the filtered runs below were made |
| 7 | Canon drafts (SyncSpec §7, OperationContracts, SyncSpec §12) in this record | NOT-STARTED — STOPPED (same) |

**Session 2 — the build** (`opus-implementer`, xhigh; a fresh implementer briefed by the ruling AR-1…AR-6 and "BATCH 1, SESSION 2 — THE BUILD" below; session 1's rows above stay as they were written). No revert is in flight.

| # | Deliverable (session 2's order) | Status |
|---|---|---|
| S2-1 | The drain belt for `tag` (AR-2) and its pins | **STOPPED — the AR-2 belt is NOT built: verified by pin, it reopens RUN B's F-3 loss (a stranded application of a half-landed push dies when the retirement drains ahead of its keeper), on today's keeper rule and under Rule K alike.** The pins and the evidence landed (see "BATCH 1, SESSION 2 — RECORD" below); the drafted belt and a prototype of the proposed alternative are kept as sketches under `notes/plans/vx-1151/`. `Sources/` is byte-identical to `ac3ddd57b`. Waits on the architect's ruling |
| S2-2 | Rule K + the delete-then-recreate convergence test in both id orders + the AR-4 doc correction | NOT-STARTED — waits on the S2-1 ruling (the delete-then-recreate test itself landed early with S2-1's pins, green on today's tree) |
| S2-3 | Rule C, explicit outbox rows in both arrangements | NOT-STARTED — waits on the S2-1 ruling |
| S2-4 | Convergence tests (a)–(h) + the fixed-clock equal-stamp test | NOT-STARTED — waits on the S2-1 ruling |
| S2-5 | Red-on-old by behavioural revert: the belt (Rule K present), Rule K, Rule C | NOT-STARTED — waits on the S2-1 ruling (the evidence table below already shows each tree's red and green for the drain) |
| S2-6 | The whole core `swift test` — counts, known and failing tests by name | NOT-STARTED — not run (no `Sources/` change to verify) |
| S2-7 | AR-3's seeder change + its pin; `build-for-testing` for `Variorum` and `VariorumMobile` | NOT-STARTED — AR-3's premise checked read-only: HOLDS (below); nothing built |
| S2-8 | Canon drafts in this record (SyncSpec §7, OperationContracts, SyncSpec §12) | NOT-STARTED — their drain sentence depends on the S2-1 ruling |

**Nothing in `Sources/` changed.** The one file added is `Tests/VariorumCoreTests/TagPathFoldTermsTests.swift` (the confirm pin). No `Sync/`, `Server/`, seeder, custody or editor-seam line was touched; a scratch probe used for premise 3 (f) was deleted before the commit and never entered the tree.

##### The premise check

**Premise 1 — every `tag` row carries a non-NULL `created_at` in one orderable format: HOLDS.**
- The column is `created_at TEXT NOT NULL` since v1 (`Sources/VariorumCore/Persistence/Migrations.swift:1507`); no later migration rewrites it (v1_18 added `wing_id` at `:621`, v1_39 `color` at `:1329`).
- Every production writer goes through the `Tag` record: `Operations.insertTag` (`Operations+Tag.swift:56-60`, `createdAt: date.now`) — which `createTag`, the cross-wing `adoptPath` (`Operations+WingMove.swift:316`) and every seeder reach — and `ensureQuicknotesBook`'s inline mint (`Operations+Quicknote.swift:163, 175-179`). The record encodes dates with `DateFormatter.variorumISO8601` = `yyyy-MM-dd'T'HH:mm:ss.SSS'Z'`, UTC, `en_US_POSIX` (`Models/VariorumRecord.swift:16-21, 31-37`): fixed width, so byte order is chronological order, and it is byte-identical to the triggers' `strftime('%Y-%m-%dT%H:%M:%fZ')`.
- The mirror stores `created_at text` and returns the bytes it was given (`Server/supabase/09_phase14c_multitenant.sql:490`; read only, not touched), and the column is PLAIN, so the incoming row's stamp is the originating device's own bytes. A NULL could only come from a buggy peer, and its apply would fail the local `NOT NULL` and roll the batch back before any repair commits.
- **The comparison to reuse:** `SyncEngine.ownedClaimOutranks` (`Sync/Repairs.swift:1081-1084`) — `created_at` ascending by Swift `String <` (byte order on this ASCII format, the same order SQLite's BINARY collation gives), ties by `id <`.

**Premise 2 — the seeders mint starter tags on the live clock: FAILS.**
- **The failing seeder:** `SampleLibrarySeeder.seed` mints each sample book's reserved tag inside the skeleton turn wrapped in `underClock(book.clock)` (`App/Variorum/Shared/SampleLibrary/SampleLibrarySeeder.swift:1364-1376`), and `underClock` is `withDependencies({ $0.date = .constant(clock) }, …)` (`:1480-1485`), so `insertTag`'s `date.now` is the book's FIXED publication instant. The books and their clocks: `.sherlock` (`:282-291`, tag `sherlock holmes`, `1892-10-14T00:00:00.000Z` — `:570`), `.jekyllAndHyde` (`:319-330`, tag `jekyll and hyde`, `1886-01-05T00:00:00.000Z` — `SampleLibraryJekyllBook.swift:67`), `.prince` (`:342-355`, tag `machiavelli`, `1532-01-04T00:00:00.000Z` — `SampleLibraryPrinceBook.swift:100`). `Book.launchSet = [.prince]` (`:390`): the Prince is the fresh store's launch seed on BOTH platforms — the Mac's launch loop (`App/Variorum/Variorum/LaunchFurniture.swift:111-121`; it waits for a first clean round only when the store already belongs to an account, `SampleLibrarySeeder.swift:1145-1151`) and the phone's first-write occasion (`App/Variorum/VariorumMobile/Features/Shell/MobileFirstWriteFurniture.swift:299-304`, `gate: .unowned`). Sherlock and Jekyll mint the same way through the Help ▸ Restore doors.
- **What that does to Rule K:** two copies of one of these tags carry byte-identical `created_at`, so Rule K falls to its `id` tie-break — exactly today's coin toss — on the road it exists for: a fresh install that seeds the Prince before it signs in, meeting the account's own Prince seed at its first pull. Rule C would still carry a colour onto an uncoloured keeper, so her colour survives; what does NOT hold for these three paths is "never retire the tag she has been using" (her applications rewritten ∝ wearers; her rule, lane and outflow terms going dead — the confirm pin's class).
- **The live-clock starter tags (pass):** `tutorial` — `TutorialSeeder.restore` → `seed` (`App/Variorum/Variorum/Features/Tutorial/TutorialSeeder.swift:355-366, 465`), the runner turn under the ambient clock (`App/Variorum/Shared/OperationsRunner.swift` adds no scope); `pocket guide` — `MobileTutorialSeeder.swift:206`; `classics` — `SampleLibraryWelcome.arrange` / `restoreClassicsGathering` (`SampleLibraryWelcome.swift:225-226, 307`), no clock scope in the file; `quicknote` — `Operations+Quicknote.swift:163-179`; *Encryption Explained*'s tag — `clock: nil` (`SampleLibrarySeeder.swift:301-310`). The readme note (`BirthFurnitureSeeders.swift:417-419`) is under a fixed clock but mints no tag.

**Premise 3 — no reader depends on the smaller-id keeper in a way Rule K would make disagree: the five named readers are UNAFFECTED; two readers the list did not name are CHANGED, one of them a loss road.**
- (a) `repointApplicationUnderDeadDuplicateTag` (`Sync/Repairs.swift:389-425`) — **UNAFFECTED.** Its keeper query (`:398-405`, `ORDER BY id LIMIT 1`) can only ever find ONE live row, because `uq_tag_path_live (wing_id, path)` admits one; it re-points to "the live same-path tag", whichever rank chose it. Its doc's byte-identity claim with the collision repair (`:375-377`) stays true; its doc names no rank.
- (b) The seeded-furniture fold's tag-path judgement — **UNAFFECTED.** It reads a rule's tag by PATH, dead rows included (`Sync/SeededFurnitureDedupe.swift:315-330`), and re-points the keeper gathering's rule to the one live row at the path (`:392-421`); the gathering keeper's own rank is the smallest GATHERING id (`:250`), independent of the tag rank. Deliverable 4 (g) was to pin this.
- (c) The sample-library dedupe's reserved tag — **UNAFFECTED.** It resolves the reserved tag as the live row at the path (`Sync/SampleLibraryDedupe.swift:189-191, 306-308`) and the seed paths as every live twin (`:204-216`); no id rank anywhere (the signed-out retirement, `:380-409`, ranks readings by seq, not tags).
- (d) `BookWingMend`'s adoption — **UNAFFECTED.** The mend relocates through `Operations.relocateNote` (`Operations+WingMove.swift:113-164`), whose tags resolve through `adoptPath` → `liveTag` (`:298-333`): the one live row, else a fresh mint stamped by the engine's clock. Two devices mending one note mint two fresh same-path tags; any deterministic keeper converges them, which is all the mend's header claims (`Sync/BookWingMend.swift:50-54`).
- (e) The cross-wing adopt (`adopt`/`adoptPath`, `Operations+WingMove.swift:283-333`, used by every move/copy/import door) — **UNAFFECTED**, the same live-row lookup.
- (f) **NOT ON THE LIST — the push drain order, `SyncEngine.precedesInDrain` (`Sync/SyncEngine.swift:472-479`): CHANGED, and as Rule K is specified it opens a loss road.** The drain sends a table's rows in ascending id. Under the smaller-id rank that silently guaranteed the keeper's row reaches `server_seq` before the duplicate's — the same coincidence the Journal keeper's R2-7 comment documents for `reading`. Rule K breaks it. **The road, verified on the current tree with a scratch probe** (deleted, never committed): device B mints `monday` (old, `BB…`, `00:16:40`) and both devices sync; device A deletes it and makes `monday` again (recreated, `AA…` — smaller id — and NEWER, `01:23:21`) and applies it to a note, all before one push. The push sends the recreation live at seq 7 and the old tag's tombstone at seq 8 (ascending id), so **B meets the recreation live beside its own still-live old tag** (B's pull: 3 repairs). Today the smaller id — the recreation — keeps, the repair's retirement of the old tag agrees with the delete arriving next, and both devices converge with her new tag alive (the probe passed). **Under Rule K as specified (trace, not run):** B keeps the OLDER old tag and retires her recreation (enqueued); the old tag's own tombstone lands next and its cascade fires; A's application of the recreation then arrives under a dead tag with no live keeper and joins the cascade (enqueued); B pushes both tombstones, they are accepted, and A loses the recreation at its next pull — **no live `monday` anywhere and the note wears nothing**, from one device's ordinary act (delete a tag, make it again, before the next round), whenever the new random id sorts below the old one. Proposed alignment, inside `Sync/` and so inside this batch once ruled: within `tag`, the drain sends TOMBSTONES ahead of live rows (a delete always reaches `server_seq` before a recreation riding the same push), plus a `TheDrainOrderTests`-class pin. What that alignment leaves, recorded: a NARROW cross-chunk window — a repairer R holding its own unpushed OLDER copy retires an arriving newer duplicate D, and R's push sends D's tombstone before its own keeper; a third device that holds D live and also holds an application of D that R never saw (pushed by D's device after R's pull) cascades that application when D's tombstone lands and pushes its tombstone, which then beats R's later re-point. The smaller-id rank does not have this window when the keeper's id is smaller (the keeper lands first and the third device re-points by its own repair). Needs a concurrent same-path mint on two devices plus a third device's interleaved push.
- (g) **NOT ON THE LIST — a doc:** the Journal keeper's doc calls its own smaller-id rule "the `tag.path` pattern — the smaller id keeps" (`Sync/Repairs.swift:1137-1139`). Rule K would make that comparison false; it is a doc correction in place when Rule K lands (the Journal keeper's rank itself is out of scope).

**Premise 4 — both rows readable with `created_at` and `color` at the call site, both arrangements: HOLDS.** The incoming row is a `SyncRow` whose `columns` carry every synced column of `tag` (`Sync/SyncSchema.swift:720-785`), plaintext inland (both columns PLAIN; the seam opens anything sealed before the repair). The local rival is one indexed read away inside the same apply transaction (today's `SELECT id …` at `Repairs.swift:616-623` widens to `id, created_at, color`). Local keeper: the carry is an `UPDATE tag SET color …` on the rival plus `enqueueExplicitly`. Incoming keeper: the carry is `resolved.columns["color"]`; the row that lands then differs from the server's, so the merge path keeps its outbox entry (`Sync/Merge.swift:130-136`) and the clean-pull path never clears one (`SyncEngine.swift:883-884`) — the explicit enqueue stands on both roads. An absent `color` key (no pre-marker-16 row can reach a marker-16 client) would read as NULL.

##### The confirm pin for claim (3) — RED: the dead-term class is real

`TagPathFoldTermsTests.termsNamingTheRetiredDuplicateReachNothingAfterTheFold` (`Tests/VariorumCoreTests/TagPathFoldTermsTests.swift`, the two-client fake server, production round order). B mints `monday` offline, wears it on a shared note, and names it in a gathering's rule, in a lane's rule (on a second gathering whose own rule names a live `week` tag, so the note stays in that gathering) and in a book's outflow set; A mints `monday` offline with the smaller id. After quiescence both devices are byte-identical, B's copy is dead, A's is live, and the note's application was re-pointed to A's — all GREEN. The three desired reads, asserted unwrapped on this tree (`swift test --filter TagPathFoldTermsTests`): **1 test, 6 issues, RED on both devices** —
- `byRule.contains(noteID)` → false; `byRule → []` (the gathering whose rule names the retired id assembles EMPTY);
- `laneEntry?.laneIndex == 0` → false; `laneIndex → nil` (the note falls out of the lane, unfiled);
- `wornMonday == 1` → false; `wornMonday → 0` (a note written in the book wears no outflow tag: `applyAutoTag` skips a dead id silently, `Operations+Intake.swift:367-380`).

Committed form: the three reads wrapped in `withKnownIssue("a term naming a retired tag.path duplicate is a dead term")`, so the core suite stays green and the pin fails loud the day the terms are repaired. Re-run: 1 test passed with 6 known issues. **Per the brief, this batch repairs no term; the class is the orchestrator's to ticket.** Under Rule K the class narrows to the loser side (a fresh copy's terms, the fixed-clock ties of premise 2, a long-unsynced device's newer copy) but does not close.

##### The proposal (for the architect — nothing of it is built)

On premise 2, three roads:
- **(A) Build Rule K as specified and record the fixed-clock residual.** Every live-clock tag (every tag she makes, `tutorial`, `pocket guide`, `quicknote`, `classics`) gets her outcome; the three sample-library book tags tie and fall to the id, with Rule C still carrying a colour onto an uncoloured keeper. Strictly better than today; no further scope.
- **(B) (A) plus a seeder change, its own ticket (the seeders are outside this batch):** mint the sample library's reserved tag outside `underClock`, so its stamp is install time like every other starter tag. Every existing copy keeps its fixed historical stamp, which is OLDER than any future fresh-install copy, so Rule K keeps the account's tag on every future join. Cost: the tag's `created_at` no longer matches the book's publication clock (the m6 rationale at `SampleLibrarySeeder.swift:1281-1292` covers the book, the tag and the chapters "deliberately") — a product call on a stamp I did not find displayed anywhere.
- **(C) A tie-break ahead of the id for equal stamps** (later `updated_at`, or "the one with a colour"). Not recommended: it invents a rank, `updated_at` is a fragile engagement proxy, and colour is Rule C's job.

**Recommendation: (B)** — (A) now, the seeder change ticketed — since together they deliver her ruling on every future fresh device. And independently of the choice, **premise 3 (f) must be ruled before Rule K lands:** with the drain unchanged, Rule K loses a delete-then-recreate in about half of cases; my proposal is the tombstones-first drain inside `tag` with its pin, with the narrow cross-chunk residual recorded.

##### Found outside the batch (reported, not fixed)

- Not verified, for the orchestrator to check: a fresh Mac or phone that seeds the Prince before it signs in, then joins an account whose own Prince seed is there, may end with TWO Prince books — the Prince opts out of the pristine-copy dedupe (`joinsPristineDedupe: false`, `SampleLibrarySeeder.swift:352`) and is not among the seeded-furniture fold's grains as SyncSpec §7 lists them. The phone's road declines once it has joined an account since `prime` (`MobileFirstWriteFurniture.swift:287-292`), which narrows but does not obviously close it. If two books are the outcome, the tag coin toss is the smaller part of it.

##### Runs (all headless, `swift test --filter`, no stage)

- `TagPathFoldTermsTests`, the reads unwrapped: 1 test, **6 issues** (the three reads × two devices) — RED as recorded above.
- `TagPathFoldTermsTests`, committed form: 1 test passed, 6 known issues.
- The scratch probe (premise 3 (f)), twice — harness clocks, then the recreating device's clock ahead: passed both times; the facts are quoted above. Deleted.

**Hosted suites OWED:** none for this commit. When Rule K is built, `TutorialFurnitureFoldTests` (Mac-hosted, the real-seed drift guard) is owed after it.

**PROVISIONALs:** none made.

#### BATCH 1 — THE ARCHITECT'S RULING ON THE PREMISE CHECK (2026-12-03; binding on session 2)

Session 1's premise check is verified by the orchestrator against its commits (`06a17cfe0` · `145dff363` · `3792be787`: one test file added, nothing in `Sources/`) and accepted whole. Its report changes the build in four ways.

- **AR-1 — Rule K is built as specified.** The earlier-created tag keeps, by `ownedClaimOutranks`'s comparison (`created_at` ascending as bytes, ties to the smaller `id`). Road (B) of the proposal is taken.
- **AR-2 — SUPERSEDED by "THE DESIGN AS SETTLED" below (session 2 pinned that this belt reopens a fixed loss). As first ruled:** the drain belt comes FIRST (P-1151-B1-2). Rule K removes a property the smaller-id rule had by coincidence: the keeper always reached the server first. So, inside `tag`, a push sends tombstoned rows before live rows. The `reading` drain's marked-tombstone belt (SyncSpec §7, "Three belts", (a)) is the model: the chunk is cut after the tombstones, and a rejected or deferred tag tombstone ends that drain iteration before any live tag row is sent. Session 2 adopts each clause the `reading` belt has, or records exactly why one does not apply to `tag`. The belt is its own commit, built and pinned BEFORE Rule K (it is harmless under the smaller-id rule). Its evidence: a drain-order pin of the `TheDrainOrderTests` kind, and a two-device convergence test of delete-then-recreate in BOTH id orders ending with the recreated tag live and worn on both devices — shown RED with Rule K present and the belt reverted, GREEN with both. The narrower residual session 1 named (a third device's application landing between two chunks of the repairing device's push) is recorded; a documenting test is written only if it is cheap. *Alternatives considered:* the repair consulting the staged pull for a pending tombstone of the older row (closes only the same-pull case; a push split across rounds still loses); keeping the smaller-id rule and re-pointing every term instead (does not give her "the account's tag wins", and VX-1172 holds the term repair as her choice).
- **AR-3 — the sample books' tags are stamped at install time (VX-1171; P-1151-B1-3, PROVISIONAL).** The seeders enter this batch for this one change, as its LAST deliverable and its own commit: `SampleLibrarySeeder` mints each sample book's reserved tag outside `underClock`, so the stamp is the live clock's, like every other starter tag. Existing copies keep their historical stamps and so keep on every later join. **Premise, checked before the edit — STOP if it fails:** nothing reads that tag's `created_at` (no classifier, no manifest hash, no dedupe fact, no face, no sort). Until this lands on a device, equal stamps fall to the id and Rule C still carries the colour. *Alternative:* a tie-break ahead of the id — rejected, it invents a rank. The cost recorded for her: the tag no longer shares the book's publication date (the seeder's own comment says the three were stamped together on purpose).
- **AR-4 — the Journal keeper's doc** that calls its rule "the `tag.path` pattern — the smaller id keeps" is corrected in place when Rule K lands. The Journal keeper's rank does not change.
- **AR-5 — the dead-term class is CONFIRMED and is not repaired here.** Ticket VX-1172 (Needs Lillian: repair inside this run, or seat under the sync residuals umbrella). The armed pin stays as committed.
- **AR-6 — found outside the batch:** the possible two-Prince-books outcome is unverified; the orchestrator tickets it at closeout.

#### BATCH 1, SESSION 2 — THE BUILD (a fresh implementer; the brief above, the record above and this ruling are its whole context)

**Required reading, in full:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` whole · `notes/sync-postmortem-fragments.md` · `notes/SessionResiliencyProtocol.md` · this plan's §2, §5, §6, the BATCH 1 brief, the BATCH 1 RECORD (session 1's premise check — verify what you rely on, do not re-derive what it settled) and the architect's ruling above. Code: `Sync/Repairs.swift`, `Sync/SyncEngine.swift` (the drain: `precedesInDrain`, the `reading` belt, the chunking and the reject path), `Sync/Merge.swift`, `Tests/VariorumCoreTests/` — `TheDrainOrderTests`, `LanesTagColorSyncTests`, `TagPathFoldTermsTests`, the existing `tag.path` repair tests; for AR-3 only, `App/Variorum/Shared/SampleLibrary/SampleLibrarySeeder.swift` and its tests.

**Deliverables, in this order, each its own commit, pushed, with LIVE STATUS flipped in the same commit (continue the BATCH 1 RECORD's table; add a "session 2" line naming yourself):**

1. The drain belt and its pins (AR-2).
2. Rule K, with the delete-then-recreate convergence test in both id orders, and the AR-4 doc correction.
3. Rule C, explicit outbox rows in both arrangements.
4. The brief's convergence tests (a)–(h) — (h) replaces `aColourOnTheLargerIdDuplicateIsLostWithItsRowOnBothDevices` with its opposite; add one test of equal stamps under the fixed-clock shape (two copies stamped identically: the smaller id keeps and the colour carries).
5. Red-on-old by behavioural revert, separately for the belt (with Rule K present), for Rule K and for Rule C.
6. The whole core `swift test`: counts, and every known or failing test by name. These counts become the run's core baseline.
7. AR-3's seeder change with its pin (a hosted Mac test if that is where the seeder's tests live — then list its exact TYPE names as OWED; build it with `xcodebuild build-for-testing`, which needs no stage) and `xcodebuild build-for-testing` for the `VariorumMobile` scheme, since `Shared/` compiles into the phone.
8. The canon DRAFTS in the record (never applied by you): SyncSpec §7's `tag.path` line (the keeper, the carry, the drain belt), OperationContracts' dedupe sentence in the Lanes entry, and the sentence for SyncSpec §12's HELD marker-16 entry (the marker also fences the keeper rule and its drain belt — a marker-15 build keeps the smaller id and drains by id).

**STOP and report, building nothing further, if:** the `reading` belt's clauses cannot be given to `tag` without changing another table's drain; AR-3's premise fails; any change would touch another §7 repair's rank, `Server/`, custody or keychain code, or an editor-seam file.

#### BATCH 1, SESSION 2 — RECORD

**NOT DONE (first, by contract):** none of Rule K, Rule C, the convergence tests (a)–(h), the three behavioural reverts, the whole-core `swift test`, AR-3's seeder change, the two `build-for-testing` runs or the canon drafts was built or run. The session STOPPED inside deliverable 1, before committing any `Sources/` line, because the ruled belt (AR-2) reopens RUN B's F-3 loss — a MAJOR fixed at B5 — on today's keeper rule and under Rule K alike. `Sources/` is byte-identical to `ac3ddd57b`. What landed: three convergence pins (one assertion armed), the two drafts kept as sketches, and this record.

*Implementer: `opus-implementer` (xhigh), session 2. No revert is in flight: `git diff -- Sources` is empty, and every variant run below was applied and restored by `git apply` / `git restore --staged --worktree`, each restore checked by `git diff --stat`.*

##### The finding — AR-2's belt sends a repair's retirement ahead of its own keeper

- **What the belt does to a retirement.** AR-2 sends every `tag` tombstone ahead of every live `tag` row of a push, with a cut between them. A `tag` tombstone carries no mark that tells her delete from a repair's retirement — the `reading` belt moves only the MARKED delete first and deliberately leaves a keeper's retirement in keeper order ("the R2-7 half above is untouched", `SyncEngine.precedesInDrain`'s doc). So under AR-2 a repairer's retirement of an arriving duplicate drains AHEAD of the repairer's own still-unpushed keeper, in an earlier server call.
- **What relies on keeper-first today.** `SyncEngine.push`'s RUN B B5 Shape-A defer (`Sync/SyncEngine.swift:353-376`) defers a reject-delivered tag death so that "the next post-band pull delivers the death IN seq order, keeper first (the drain order guarantees it)". The legs that save a stranded application need the keeper STANDING when the death lands: `repairTagPathCollision` re-points the duplicate's applications only when the keeper arrives while the duplicate is still live, and `repointApplicationUnderDeadDuplicateTag` needs a live keeper when an application arrives.
- **The road, traced and pinned** (`TagPathDrainConvergenceTests.aStrandedApplicationReachesTheKeeperWhenTheRetirementArrivesThroughTheFeed`). A and B each make "ideas" offline and wear it on their own note; A's copy is the older. B's push half-lands (`pushSplitAtBoundary` at `post_tag`): its tag is accepted, its application stays stranded in the outbox. A's round meets B's copy alone and retires it, with nothing of B's to re-point. Under the belt A's push is call 1 = B's copy's tombstone, call 2 = A's copy and A's application. B's next round pulls both calls in one batch, in seq order: the tombstone merges over B's live, dirty, base-0 copy and lands it dead; the tag cascade trigger stamps B's stranded application dead with it; A's copy then lands with no rival left; the post-batch orphan sweep keeps the application enqueued; B pushes it DEAD. B's note loses the tag on both devices. On today's tree A's copy arrives first, B's own collision repair re-points the stranded application onto it, and both notes keep the tag.
- **Not a window between server calls.** Given the half-landed push and A's round landing before B's next round (the F-3 shape itself), the loss is certain; it needs no pull falling between two calls. When B rounds again first instead, B's application ships live and A's arrival leg re-points it — no loss.
- **Why no existing pin saw it.** `SyncRepairTests.aRejectDeliveredRetirementCascadesTheStrandedApplicationBeforeTheKeeperArrives` (the F-3 pin) stays green under the belt: its weave has A push its re-point before B's post-band pull, so the re-point rides B's batch. Verified with the belt applied: `SyncRepairTests`, `JournalDrainOrderTests`, `TheDrainOrderTests` and `JournalDeleteConvergenceTests` — 22 tests in 4 suites, all green.

##### The evidence (headless `swift test --filter TagPathDrainConvergenceTests`, each tree applied and restored in turn)

| Tree | stranded application, older copy smaller id | stranded application, older copy larger id | delete-then-recreate, recreation smaller id | delete-then-recreate, recreation larger id | rejected delete holds its recreation |
|---|---|---|---|---|---|
| today (`ac3ddd57b`: the smaller-id keeper, the id-ordered drain) | green | green | green | green | converges; the server-seq order is RED (armed known issue) |
| today's keeper + the AR-2 belt | **RED** — B's note untagged on both devices | green | green | green | green |
| Rule K + the id-ordered drain | green | **RED** | **RED** — the recreation retired on both devices | green | **RED** — seq order and convergence |
| Rule K + the AR-2 belt (as ruled) | **RED** | **RED** | green | green | green |
| Rule K + the proposal below (prototype) | green | green | green | green | green |

With the prototype applied, `SyncRepairTests`, `LanesTagColorSyncTests`, `TagPathFoldTermsTests` (its 6 known issues, unchanged), `JournalDrainOrderTests`, `TheDrainOrderTests` and `JournalDeleteConvergenceTests` stayed green too: 34 tests in 7 suites.

##### The proposal, for the architect (nothing of it is committed to `Sources/`; P-1151-B1-4 if ruled)

**The drain sends `tag` rows in the keeper's own rank**, and gives the `reading` belt's cut and hold to the one `tag` row that needs them.

1. **Order.** Inside `tag`, `precedesInDrain` ranks by the keeper rule itself — `created_at` ascending as bytes, ties to the smaller id (`ownedClaimOutranks`'s measure). Under today's smaller-id keeper the rank IS the id, so the order is byte-identical to today's; under Rule K it restores exactly the property AR-2 names as lost: the keeper always reaches the server first.
   - A repair's retirement: the keeper outranks the duplicate by definition, so it drains first. F-3 stays safe; and a third device holding the duplicate live meets the keeper first and re-points every application it holds, so session 1's cross-chunk residual would close with it (traced, not pinned).
   - Her delete-then-recreate: a recreation is newer than the tag it replaces, so the delete drains first. Where cross-device clock skew makes the deleted row the newer one, the recreation drains first — and Rule K then keeps the recreation on every device (it is the older), which agrees with her delete.
2. **Cut and hold** — the `reading` belt's two other clauses, scoped to a `tag` tombstone that a live `tag` row of the same `(wing_id, path)` FOLLOWS in the drain (her delete of a path she remade in the same push). A repair's retirement never qualifies: its keeper ranks ahead of it. The chunk is cut right after such a tombstone, and if the server rejects or defers it, the drain iteration ends before the recreation is sent. A merged tombstone keeps its `created_at`, so it re-sorts to the same place and re-leads its recreation in the next iteration (the `reading` belt's "re-leads" clause).
3. **One commit with Rule K**: the drain's comparator calls the repair's rank, so the two are one rule and neither lands without the other.

Alternatives: (a) AR-2 as ruled — reopens F-3 (above). (b) The proposal's order with a cut and hold after EVERY `tag` tombstone — a per-row predicate instead of a batch scan, at one extra server call per deleted or retired tag (Delete Unused Tags, a fold of several starter tags). (c) Keep the id order and repair on the apply side (a tag tombstone that lands before a later-arriving same-path keeper hands its cascade victims over post-batch) — without a mark it cannot tell her delete from a retirement, so it would hand a deleted tag's applications to a same-path recreation.

What the proposal leaves, recorded: a recreation stays held while its rejected delete waits for a later iteration or round (the `reading` belt's own cost); a delete whose server row names a parent tag this store has not seen is deferred and holds the rest of that push until the next round's pull, as the `reading` belt does.

##### AR-3's premise, checked read-only (nothing built)

**HOLDS on the tree: no code reads a tag's `created_at`.** Searched `Sources/` and `App/` for the `Tag.createdAt` property, `Column("created_at")` orderings and every SQL over `tag` naming `created_at`; every hit is another table's stamp (`post_tag`, `block_tag`, `container`, `reading_post`, `lens`, `block_comment`) or the seeder's own comment (`SampleLibrarySeeder.swift:1281-1292`). The seeded-furniture classifier excludes `created_at` from its identity (`Sync/SeededFurnitureDedupe.swift:721`); the sample-library dedupe resolves its reserved tag by path. Rule K would be the first reader.

##### What landed

- `Tests/VariorumCoreTests/TagPathDrainConvergenceTests.swift` — the three pins above, on the two-client fake server in production's round shape, every outcome asserted on both devices: the stranded application (both id arrangements), delete-then-recreate (both id orders), and the rejected delete holding its recreation (its server-seq assertion armed under `withKnownIssue`, since today's drain does not hold — it converges anyway under today's keeper). On today's tree: 3 tests passed, 1 known issue. They are the guards whichever belt is ruled must keep green.
- `notes/plans/vx-1151/batch1-s2-ar2-belt-draft.patch` — AR-2 exactly as ruled, with its docs (the evidence table's second and fourth rows ran it).
- `notes/plans/vx-1151/batch1-s2-rank-order-prototype.patch` — the proposal's prototype (Rule K + the rank-ordered drain + the paired cut and hold), the table's last row; a sketch only, with no production docs, no pins of its own and no Rule C. Both patches apply cleanly to `ac3ddd57b` (`git apply --check`).

The stop, the pins and the sketches landed in `fd5dbc33f`.

##### Runs (headless, no stage)

- **The whole core package on the stop's tree** (`Sources/` = `ac3ddd57b`, plus this session's pins) — the earlier closes' shape (`swift test --skip PurgeSweepTeardownTests`, then that suite alone; VX-978): `VariorumMCPTests` **768 tests / 143 suites ✔**; `VariorumCoreTests` **4,397 tests / 611 suites ✔ with 12 known issues** (with `PerfBenchmarkTests` also skipped — see below); exit 0. `PerfBenchmarkTests` alone **6 / 1 ✔**; `PurgeSweepTeardownTests` alone **2 / 1 ✔**. So the core is 4,405 tests, every one green or a known issue. Not a build baseline: the build changes `Sources/`, and its close re-takes these counts.
- **The 12 known issues, by test:** `theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` (4) and `theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` (1) — the baseline's Castle pair (VX-529); `TagPathFoldTermsTests.termsNamingTheRetiredDuplicateReachNothingAfterTheFold` (6) — session 1's armed dead-term pin (VX-1172); `TagPathDrainConvergenceTests.aRejectedDeleteHoldsTheRecreationBehindIt` (1) — this session's armed hold assertion.
- **Load failures seen and cleared, not counted:** (1) the first whole run (no skips) hung inside `PurgeSweepTeardownTests` after `aLockLandingMidSweepClosesOnlyAfterTheHeldReadEnds` failed its `parked` expectation under load — VX-978 exactly; stopped by its own PIDs after minutes at 0% CPU with the log frozen. (2) With the teardown suite skipped, `PerfBenchmarkTests.autosaveIsFlatInPostLength` missed its ratio bound once (small 2.0 ms, large 10.8 ms, bound 6.0 ms) during the full parallel run, on a machine also running another session's release-build tests; alone it is flat (1.78 ms vs 1.77 ms, 0.99×) and passes.
- **The variant runs** behind the evidence table: logs kept local and gitignored (`.build/vx1151-b1s2-variants/`).

**PROVISIONALs:** none made. **Hosted suites OWED:** none. **Found outside the batch:** nothing beyond the finding above.

#### BATCH 1 — THE DESIGN AS SETTLED (the architect's memo, 2026-12-03; binding on sessions 3a and 3b)

**Why a memo.** Two rulings on this repair were stopped by their implementers' checks: the first keeper rule lost a delete-then-recreate, and the drain belt ruled to fix that (AR-2) reopened an older, fixed loss (a half-landed push's stranded tag application). Both stops were right. AR-2 is SUPERSEDED by this section; AR-1 and AR-3…AR-6 stand. A later reader of batch 1 reads the BATCH 1 brief, then this section; the two session records above are the evidence behind it.

**What is built (five parts, one design):**

- **K — the keeper.** Of two live `tag` rows colliding on `(wing_id, path)`, the earlier-created keeps: `created_at` ascending as bytes, ties to the smaller `id` (ONE function, `ownedClaimOutranks`'s measure).
- **D — the drain sends `tag` rows in K's own rank.** The push's comparator calls K's function, so the two are one rule: the keeper of any fold reaches the server before its duplicate, and her delete of a tag reaches it before a same-path recreation, which is newer. Under the smaller-id rule this property held by coincidence (the drain sorts by id); D keeps it under K.
- **H — the paired cut and hold.** A `tag` tombstone that a live `tag` row of the same `(wing_id, path)` follows in the same drain batch is her delete of a path she remade. The chunk is cut right after it; if the server rejects or defers it, that drain iteration ends before the recreation is sent; the merged tombstone keeps its `created_at`, so it re-leads its recreation in the next iteration. A repair's retirement never qualifies — its keeper ranks ahead of it.
- **C — the carry.** After the keeper is chosen: keeper's stored `color` NULL and the duplicate's not ⇒ the keeper takes the duplicate's stored value byte for byte, with its explicit outbox row, in both arrangements. A keeper holding any non-NULL value keeps its own.
- **S — the seed stamp (VX-1171).** The sample books' reserved tags are minted on the live clock.

K, D and H land in ONE commit (D and H are what make K safe). C is its own commit. S is its own commit. **Not built:** repairing rule, lane and outflow terms (VX-1172).

**Verified by the orchestrator:** each push iteration loads the WHOLE outbox and sorts it (`SyncEngine.push`), so a delete and its recreation are always ranked together.

**The edges, enumerated. Every row ends the batch FIXED with a named pin, or SAFE with its mechanism stated in the record.**

| # | Edge | Expected | Evidence |
|---|---|---|---|
| E1 | A fresh install joins: the account's tag is older; the fresh copy holds the smaller id | The account's tag keeps; its colour stands; its applications are NOT rewritten (no outbox rows for them); both pull/push orders | pin (a) |
| E2 | Equal stamps (the fixed-clock shape) | The smaller id keeps; the colour carries onto an uncoloured keeper | pin (b) + the fixed-clock pin |
| E3 | Both copies coloured | The keeper keeps its own | pin (c) |
| E4 | A duplicate arrives already dead; its applications arrive later | They re-point to the live keeper | pin (d) |
| E5 | Three copies of one path | Converge to the earliest | pin (e) |
| E6 | A second repair pass | Writes nothing | pin (f) |
| E7 | A seeded gathering's rule names the retired tag | The seeded-furniture fold still folds it | pin (g) |
| E8 | A half-landed push strands an application; the retirement arrives through the feed — the older copy holding the smaller id, and the larger | The stranded application reaches the keeper; both notes keep the tag | `TagPathDrainConvergenceTests`, pin 1 (both arms) |
| E9 | Delete-then-recreate before one push — the recreation holding the smaller id, and the larger | The recreation is live and worn on both devices | pin 2 (both arms) |
| E10 | The delete is rejected by the server | The recreation is held behind it; server order delete-then-recreation | pin 3, its armed assertion un-armed |
| E11 | The live same-path row is OLDER than the deleted one (clock skew; or she deletes a tag and renames an older tag onto its path) | The older row drains first and K keeps it on every device; H does not apply. Trace what the peer does with the deleted tag's applications, and pin the converged state | a new pin |
| E12 | A third device holds the duplicate live with applications the repairer never saw | It meets the keeper first and re-points them | a pin if cheap, else the soak |
| E13 | A tag delete whose server row names a parent this store has not seen is deferred | It holds the rest of that push until the next round — the `reading` belt's own cost | recorded |
| E14 | A build at marker 15 (the smaller-id keeper, the id-ordered drain) on the same mirror | Cannot happen: the marker fences it | the SyncSpec §12 sentence |
| E15 | The five readers of session 1's premise 3 | Unchanged | recorded there |
| E16 | Terms naming the retired tag | Dead on the loser's side — VX-1172 | the armed pin, untouched |

**Evidence beyond hand-picked weaves — the soak (P-7).** Two loss roads were missed by reasoning and found by checks, so this repair lands only behind a randomized convergence soak that has shown it can find both. Session 3a builds it BEFORE any production line:

- **Shape.** A bounded, seeded, deterministic test on the fake server (two clients; three where the harness allows it cheaply) that plays random scripts of the acts that matter — mint a tag at a path from a small pool of flat paths, delete a tag, delete-then-remint, apply and remove a tag on a note, set and clear a colour, pull, push, a half-landed push (`pushSplitAtBoundary`), and clock offsets between the devices — then runs every device to quiescence. No tag hierarchy and no rename in the first generator (VX-391's subtree class is not this batch's).
- **Invariants at quiescence.** (I1) every device byte-identical. (I2) at most one live tag per `(wing_id, path)`. (I3 — no lost tag) for each path, if any tag her acts minted there was never deleted by her acts, a live tag of that path exists. (I4 — no lost wearing) for each path her acts never deleted a tag of: every application her acts made and never removed is worn — the note wears the live tag of that path. (I5 — the colour) for each path with no delete and exactly one coloured copy never cleared: the live tag wears that colour.
- **Teeth, proven before the build.** On today's tree I1–I4 are expected GREEN and I5 RED (the colour loss — Rule C's red-on-old). **If I1–I4 are red on today's tree, STOP and report — that is a loss road in the shipped code.** Then, applying the saved sketches in turn and restoring each: today's keeper + the AR-2 belt (`batch1-s2-ar2-belt-draft.patch`) must turn the soak RED; Rule K with the id-ordered drain (the prototype patch minus its `SyncEngine.swift` hunks) must turn it RED; the prototype whole (`batch1-s2-rank-order-prototype.patch`) must leave I1–I4 GREEN. A soak that cannot find the two known roads inside its budget has no teeth: tune the generator's weights until it does, and record the seeds that found them.

#### BATCH 1, SESSION 3a — THE SOAK (tests only; a fresh implementer)

**Required reading, in full:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` §3–§7 · `notes/SessionResiliencyProtocol.md` · this plan's §5, the BATCH 1 brief, and "THE DESIGN AS SETTLED" above. The two session records are reference: read session 2's "The finding" and "The evidence". Code: `Tests/VariorumCoreTests/TagPathDrainConvergenceTests.swift`, `SyncRepairTests.swift` (its harness helpers: the clients, `assertConverged`, `pushSplitAtBoundary`), `LanesTagColorSyncTests.swift`, `LanesSoakTests.swift` (the house style for a seeded soak), `Sync/Repairs.swift` (`repairTagPathCollision`), `Sync/SyncEngine.swift` (`push`, `precedesInDrain`, `drainChunks`), and the two patches under `notes/plans/vx-1151/`.

**Deliverables (each its own commit, pushed; a "session 3a" LIVE STATUS table opened first under `#### BATCH 1, SESSION 3a — RECORD`):**

1. The soak, as the memo specifies it, committed GREEN on today's tree with I5 armed as a known issue (it flips when Rule C lands). Bounded so the whole test runs in a few seconds; every seed reproducible by number.
2. The teeth runs, each tree applied by `git apply` and restored by `git restore --staged --worktree`, each restore verified by `git diff --stat` and written into the record BEFORE it starts: the three trees above, with the invariant and the seed that went red on each bad tree, and the green count on the prototype.
3. E11's trace on the prototype tree (what the peer does with the deleted tag's applications), written into the record with the converged state it reaches — a pin for it is session 3b's.
4. Nothing in `Sources/` changes in this session. `git diff ac3ddd57b -- Sources` is empty at your last commit; say so.

**STOP and report if:** I1–I4 are red on today's tree; the prototype tree is red on I1–I4 (the design is wrong — report the seed and the weave, build nothing); the harness cannot express a half-landed push in a random script without changing production code.

#### BATCH 1, SESSION 3a — RECORD

**NOT DONE (first, by contract): the soak is NOT committed green on today's tree — BOTH STOP conditions fired.** Today's tree is red on I3 and I4 (three shipped loss roads, R1–R3, each traced; a fourth, R4, probe-reproduced on today's tree), and the prototype whole is red on I4 (R2 and R4 — no part of the settled design closes them). The soak is committed in its STOP form: today's exact red map held under known issues, so the suite stays green and any change to the map fails loudly. Nothing in `Sources/` changed: `git diff ac3ddd57b -- Sources` is empty at the last commit. No `Sync/` line, no pin for E11 (session 3b's), no fix of any road.

*Implementer: `opus-implementer` (xhigh), session 3a. No tree is applied and no revert is in flight: every tree below was applied by `git apply` after a commit, run, restored by `git restore --staged --worktree`, and checked — `git diff --stat -- Sources` empty and `git diff ac3ddd57b -- Sources` empty after each.*

**LIVE STATUS**

| # | Deliverable | Status |
|---|---|---|
| 3a-1 | The soak, I1–I5 at quiescence, every seed reproducible by number | **DONE in its STOP form** — `Tests/VariorumCoreTests/TagPathFoldSoakTests.swift`; today's red map held exactly (I3 {482, 570}, I4 {438, 829, 862}), I5 armed whole; default run 27 seeds, 5.4–8.4 s, passed with 3 known issues. NOT the brief's "green on today's tree": today's tree is red (the STOP) |
| 3a-2 | The teeth runs on the three trees, each applied, run, restored, verified | **DONE** — 1,000 seeds per tree plus the default budget per tree (below): belt RED (I4 ×71, first seed 2); Rule K + id drain RED (I3 ×47 from seed 16, I4 ×29 from seed 7); **prototype RED on I4 (581, 862, 921) — the second STOP**, I3 green |
| 3a-3 | E11's trace on the prototype tree, with the converged state | **DONE** — both arms (clock skew; rename onto the path), below |
| 3a-4 | `git diff ac3ddd57b -- Sources` empty at the last commit | **DONE** — empty |

##### The STOP, in one paragraph

The soak's first run on today's tree found I3 red; tuning it found I4 red too. Four mechanisms, each traced from a red seed's script, three reproduced by a scripted probe on today's tree: **R1** a rejected tag delete lets a recreation riding the same push reach the server first, and a device holding the deleted tag live keeps it and retires the recreation — E10's unpinned id arm, closed by the paired hold (H): green on the prototype; **R2** a later edit of the keeper (her colour, or Rule C's own carry) re-stamps it behind its duplicate's retirement in the state-based feed, so a device wearing the duplicate on an unpushed application meets the retirement first and the cascade takes the application; **R3** the retirement reaches the duplicate's device through a push REJECT over an acked, dirty copy (RUN B B5's defer covers base 0 only), landing the tombstone and its cascade outside the feed's order; **R4** a crossed dedupe: the fold keeps the keeper's application where a device that re-pointed earlier keeps the smaller application id, and both rows die. R2, R3 and R4 involve no drain order; K, D, H, C and S do not address them, and Rule K exposes R4 in the harness (production's random ids reach it on today's keeper). The design needs the architect again before session 3b builds anything.

##### The soak as built

- **World:** two devices (two seeds in three) or three, prefixes AA/BB/CC, each with a seeded clock offset in 0–600 s (so copies of one path carry `created_at` in either order against their ids; whole-second ticks make equal stamps possible), on one `FakeSyncServer` (no visibility band), each through its own `FaultInjectingTransport`; three notes minted on A and synced before the script.
- **Script:** 3–5 episodes. In each, every device (random order) makes 0–2 local acts on a random path of the pool `ideas`, `monday`: a path with no live tag here is minted (and worn on a random note 3 times in 4); a live one is worn 36% · coloured 20% (one fixed token per path) · deleted 6% · deleted and minted again before any sync 12% (worn 4 times in 5) · untagged 8% · cleared 4%. Then 2–6 sync steps on random devices: a round (pull → push) 35% · a round whose push dies at the `post_tag` boundary after the tags landed (`outboxRowsAhead` + `armFailNextPush`, `pushSplitAtBoundary`'s split) 30% · a lone pull 20% · a lone push 15% (the halves of two devices' concurrent rounds interleaving). Then every device rounds until all outboxes are empty and every cursor is at the head (20 rounds at most; never quiet is I1 red).
- **Oracle:** I1–I5 as the memo states them, made exact (the file's ORACLE doc): I3 asks for a live tag of a path only when some mint there was made on a device that had already seen EVERY delete of the path (a device learns deletes at a pull that reached the head, the server at a push that emptied the pusher's outbox — an under-approximation, so the oracle never over-asks; a mint racing a delete of the path is the delete-wins race of one identity and asks nothing); I4 is judged per (note, path) with no untag of the pair and no delete of the path; I5 per path with no delete, no clear and exactly one coloured copy.
- **Reproducible:** harness ids and clocks; `TAG_FOLD_SOAK_SEEDS=17` (or `1-400`, `3,9,27`) runs exactly those seeds; `TAG_FOLD_SOAK_TRACE=1` prints each seed's script, `=2` adds every device's live tags and wearings after each step; red seeds re-ran identical in fresh processes. Seeds run one after another: in parallel they ran slower (a process-wide lock — 60 seeds took 13.6 s at width 1, 17.6 s at 4, 19.5 s at 8).
- **The default run:** seeds 1–20 plus the seeds that reached a road on some tree (438, 482, 570, 581, 829, 862, 921) — 27 seeds, 5.4 s warm (8.4 s on a cold run) on today's tree. Seeds 2 (tree 1), 7 and 16 (tree 2) sit inside 1–20; 581 and 921 are tree 3's R4 reds; I5's tooth is seed 4. Coverage over the default run: 32 folds · 31 stranding splits · 22 delete-then-remints · 13 rejects; I3 asked 48 times, I4 41, I5 11 (the test asserts each is reached).
- **The committed form:** `TagFoldSoakRun.knownRed` holds today's exact I3/I4 red map under known issues — a red at any other seed fails, and a known red that goes green fails until the map is re-baselined; I5 is armed whole (it flips loud when the carry lands). Re-baselining is the next build session's act.

##### Today's tree (seeds 1–1000)

**Today's tree, seeds 1–1000 (`TAG_FOLD_SOAK_SEEDS=1-1000`, 326 s):** I1 · I2 green; **I3 RED ×2** (482, 570); **I4 RED ×3** (438, 829, 862); I5 RED ×68 (first 4, 46, 75, 85, 92). Coverage: 1,260 folds · 1,207 stranding splits · 711 delete-then-remints · 385 rejects; I3 asked 1,737 times, I4 1,704, I5 415. Every red traced from its script:
- **R1 (I3: 482, 570)** — a REJECTED tag delete (570: its tag landed un-acked through a half-landed push, so the delete re-pushes at base 0; 482: a concurrent colour edit by another device bumped the row) lets the recreation riding the same push reach `server_seq` first; a device holding the deleted tag live keeps it (the smaller id) and retires the recreation; the delete lands; the path is gone everywhere.
- **R2 (I4: 438, 862)** — the keeper is re-stamped AFTER its duplicate's retirement in the state-based feed (438: B coloured its keeper after pushing the retirement; 862: a third device coloured the keeper). A device holding the duplicate live with an unpushed application pulls the retirement first: tombstone wins over the dirty row, the cascade takes the application, the keeper then lands with no rival, nothing re-points. Probe-reproduced on two devices.
- **R3 (I4: 829)** — the retirement reaches the duplicate's device through a PUSH REJECT, not the feed: B's copy is acked (base 1) and dirty (her colour); B's push (its round's pull ran before the retiring device's push landed) carries the colour and a fresh application in one call; the server accepts the application live and rejects the tag with its tombstone; RUN B B5's defer covers only a base-0 row, so the merge lands the tombstone and the local cascade takes the application; B pushes it dead.

**R4 on today's tree, probe-reproduced (scratch, not committed):** three devices — A mints `ideas` (AA1, the keeper by today's smaller-id rule); C pulls it and wears it on note n (application `CC0`, the LARGER id); B, never having pulled, mints its own `ideas` (BB0) and wears it on n (`BB1`, the smaller id) and pushes. A's pull folds BB0 and tombstones `BB1` (the keeper is already applied on n); B's pull retires BB0, re-points `BB1` onto AA1, then meets `CC0` and keeps the smaller id `BB1`, tombstoning `CC0`; A's tombstone of `BB1` then lands too. Converged byte-identical on all three devices: **n wears nothing.** With production's random ids the keeper's application holds the larger id half the time, so two devices suffice there.

##### The three trees (seeds 1–1000 each)

**Tree 1 — today's keeper + the AR-2 belt** (applied by `git apply`, `git diff --stat` = `SyncEngine.swift` only; restored by `git restore --staged --worktree`; `git diff --stat` EMPTY after, `git diff ac3ddd57b -- Sources` empty). Seeds 1–1000, 194 s: I1 · I2 · I3 green; **I4 RED ×71** (first seeds 2, 30, 33, 34, 48, 73, 75, 85, 101, 150; that run printed only the first 40 red seeds — 39 of them are green on today's tree, 438 is R2 on both); I5 red ×66. **The first red, seed 2:** A folds B's `monday` copy (A's own copy, unpushed, is the smaller id) and its push sends the retirement in a chunk of its own ahead of A's keeper — the belt's order and cut — and dies after that chunk; B tags a note with its copy, then pulls the retirement while no keeper exists anywhere, and the cascade takes the application (session 2's finding, met by a random script). The soak has teeth for this tree from its second seed.

**Tree 2 — Rule K with the id-ordered drain** (the prototype patch's `Repairs.swift` hunks only, `git apply --include`; `git diff --stat` = `Repairs.swift` only, 21+/3−; restored by `git restore --staged --worktree`; `git diff --stat -- Sources` EMPTY after). Seeds 1–1000, 338 s, every red seed printed: I1 · I2 green; **I3 RED ×47** (16, 17, 30, 39, 61, 84, 177, 196, 200, 220, 228, 236, 295, 308, 312, 356, 386, 394, 436, 437, 457, 475, 482, 489, 506, 520, 556, 560, 570, 599, 600, 634, 643, 651, 711, 735, 774, 775, 791, 792, 802, 831, 870, 871, 877, 945, 966 — 45 of them green on today's tree; 482 and 570 are R1 on both); **I4 RED ×29** (7, 67, 118, 129, 151, 153, 182, 184, 243, 275, 320, 351, 390, 442, 443, 498, 506, 574, 581, 582, 690, 862, 866, 874, 875, 887, 916, 921, 983 — 28 green on today's tree; 862 is R2 on both; today's 438 and 829 are green here, Rule K choosing the other keeper); I5 red ×78.
- **The first I3 red, seed 16:** A deletes B's older `ideas` and makes it again; the recreation holds the smaller id, so the id-ordered drain sends it ahead of the delete; B, still holding its older copy live, keeps that copy by Rule K and retires the recreation, then the delete lands — no live `ideas` anywhere (E9's loss, session 1's premise 3 (f)).
- **The first I4 red, seed 7:** A's newer `monday` (the smaller id) lands through a half-landed push with its application stranded; B keeps its own older copy by Rule K, and its push sends the retirement ahead of that keeper (ids ascend); A pulls the retirement first and the cascade takes the stranded application (session 2's stranded arm, the older copy holding the larger id).

**Tree 3 — the prototype whole** (Rule K + the rank-ordered drain + the paired cut and hold; `git diff --stat` = `Repairs.swift` 24, `SyncEngine.swift` 39; restored; `git diff --stat -- Sources` EMPTY after). Seeds 1–1000, 173 s: I1 · I2 green; **I3 GREEN** (R1 closed — 482 and 570 green; no I3 red anywhere); **I4 RED ×3 (581, 862, 921)**; I5 red ×78. **The second STOP condition fires: the prototype tree is red on I4.** Its three reds, each traced with `TAG_FOLD_SOAK_TRACE=2` (every device's live tags and wearings after each step):
- **862 — R2**, the same weave as on today's tree (the keeper re-stamped behind the retirement by a third device's colour); no part of the design touches it.
- **581 and 921 — R4, a CROSSED DEDUPE.** A note wears both copies of one path through two applications made on different devices. The device that holds both applications when it folds keeps the KEEPER's application and tombstones the duplicate's (`repairTagPathCollision`'s, or the arrival leg's, "keeper already applied"); a device that re-pointed the duplicate's application BEFORE the keeper's application arrived later keeps the SMALLER application id (`repairDuplicateCollision` on `post_tag`). The two rules pick different rows whenever the keeper's application holds the larger id; each device pushes its tombstone, both rows die, and the note loses the tag (921: B keeps its own `n2→BB0[BB1]` and kills A's `AA4`; C keeps `AA4` and kills `BB1`). Under today's smaller-id keeper the harness hides this: a device's tags and applications share its id prefix, so the keeper's application is the smaller id in two-device scripts. Production's ids are random, so R4 needs no Rule K there — a probe on today's tree follows. Rule K exposes it in the harness by decorrelating the keeper's rank from the ids.

**The default budget's teeth, each tree re-applied, run and restored (`git diff --stat -- Sources` empty after each):**
- *Tree 1 (the AR-2 belt):* **FAILS** — I4 red on 2, 438, 829, 862: seed 2 is a red beyond today's map (the belt's road); and the I3 known issue goes unrecorded (482 and 570 turn green — the belt's tombstones-first order closes R1). 5.0 s. So the thousand-seed run's 71 I4 reds include all three of today's, 68 of them new.
- *Tree 2 (Rule K, id-ordered drain):* **FAILS** — I3 red on 16, 17, 482, 570 (16 and 17 beyond today's map: E9's loss); I4 red on 7, 581, 862, 921 (7 the stranded arm; 581 and 921 R4). 8.0 s.
- *Tree 3 (the prototype whole):* **FAILS** — I4 red on 581, 862, 921 (581 and 921 beyond today's map: R4); the I3 known issue goes unrecorded (482 and 570 green — H closes R1); today's 438 and 829 green (Rule K chooses the other keeper there). 9.7 s.

##### E11 — deliverable 3

**On the prototype tree** — two scripted traces (scratch instrument, not committed), both converged byte-identical:
- *Clock-skew arm.* A's clock runs 5,000 s behind B's. B mints `monday` (BB0, `01:23:20`) and wears it on n1; both sync. A deletes BB0 and makes `monday` again (AA3, `00:00:04` — OLDER than the tag it replaces) and wears it on n2; meanwhile B wears BB0 on n3, unpushed. A's push (4 accepted, one iteration): the drain ranks AA3 first (seq 9), BB0's tombstone after it (seq 10); H does not apply (no live twin follows the tombstone). B's pull (2 applied · 2 merged · 3 repairs): AA3 arrives beside B's live BB0, Rule K keeps AA3 and retires BB0, re-pointing B's live BB0 applications (n1's `BB1`, n3's `BB2`) onto AA3; BB0's tombstone then lands over the retired row; A's cascade tombstone for n1's `BB1` lands over B's re-pointed row and wins (tombstone wins). B's outbox afterwards: `post_tag:BB2` alone. **Converged:** AA3 live, BB0 dead; n1 untagged (her delete took the wearing she saw); n2 wears AA3; **n3 — the wearing she never saw from A — wears AA3**, carried onto the surviving tag (the rescue direction `repointApplicationUnderDeadDuplicateTag` already accepts for an arriving application).
- *Rename-onto arm.* A deletes `monday` (BB0, B's, `00:16:40`) and renames its own older `mon` (AA3, `00:00:03`, worn on n2) onto `monday` in one push; B wears BB0 on n3, unpushed. The drain sends AA3 (seq 11) before BB0's tombstone (seq 12); B's pull keeps AA3 by Rule K, re-points n1 and n3 onto it; A's cascade tombstone takes n1. **Converged:** AA3 `monday` live, BB0 dead; n1 untagged; n2 wears AA3 (its own); n3 wears AA3 (rescued). The same converged shape as the skew arm.

##### What the generator leaves out, and why

- No tag hierarchy and no rename (the memo's first generator; VX-391's subtree class is not this batch's). E11's rename arm was traced by a scripted probe instead.
- `post_tag` only — no `block_tag` applications (the memo names notes; the fold treats both tables alike).
- No restore of a deleted tag (undo or Trash), no purge, no wings (all Home), no seeded furniture or sample-library facts (nil, inert as in production's unwired engine).
- No visibility band on the fake server, so B5's band-dependent shape (the F-3 reject at base 0) is reached only through the half-landed push's lost ack, never through the band; no lost-ack-only, duplicate-delivery or mid-table split faults — the half-landed push splits at the `post_tag` registry boundary only.
- One push batch and pull window size (200); two paths only (to keep collisions dense); one colour token per path (so I5 has one expected value — whether a keeper keeps its OWN colour beside a differently coloured duplicate, E3, is not asked).

##### Found outside the session (reported, never fixed)

- R2, R3 and R4 are shipped roads on today's tree, outside the settled design; R1 is the design's E10 in its unpinned id arm.
- For the architect, as observations only (nothing designed here): R2 and R3 are both "a duplicate's death lands on a device before its keeper does" by a road no drain order controls (the feed re-stamps a keeper; a reject delivers a tombstone outside the feed), so they meet the unmarked-tombstone question session 2's alternative (c) named; Rule C's carry is itself an edit that re-stamps a keeper, so building C as specified adds R2 occasions. R4 is two existing rules disagreeing about which application of one (note, path) pair survives — the fold's "the keeper's application stands" and the pure duplicate's "the smaller id stands".
- I5 under Rule C cannot be predicted from these runs (C is in no patch): a colour that reaches a duplicate only through a reject merge (R3's road) would not be carried by a fold-time carry.

##### Runs (headless `swift build --build-tests` / `swift test --filter`, no stage; logs local and gitignored under `.build/vx1151-b1s3a/`)

- Today's tree: the first build, 300 seeds (48 s; I3 red 70, 101, 300 — the generator was retuned after, so those numbers name other scripts now); 600 seeds; the default runs; **1–1000** (326 s) as recorded above; seeds 570, 829, 862 traced.
- Tree 1: 1–1000 (194 s) and the default run. Tree 2: 1–1000 (338 s) and the default run. Tree 3: 1–1000 (173 s), seeds 581 and 921 traced at `TRACE=2`, E11's two probes, and the default run.
- Scratch probes (deleted before the last commit, never committed): R1 (two devices), R2 (two devices), R4 (three devices) on today's tree; E11's two arms on tree 3; setup timing.
- The last run, on today's tree with nothing applied: `TagPathFoldSoakTests`, `TagPathDrainConvergenceTests`, `SyncRepairTests`, `LanesTagColorSyncTests`, `TagPathFoldTermsTests`, `TheDrainOrderTests` — **26 tests in 6 suites passed, 10 known issues** (the soak's 3, the dead-term pin's 6, the drain pin's 1).

**PROVISIONALs:** none made. **Hosted suites OWED:** none. **The whole core package:** not run (session 3b's).

#### BATCH 1 — HELD FOR HER (the architect's verdict on session 3a, 2026-12-03)

Session 3a's record is verified against its commits (tip `31c2f7506`; `git diff ac3ddd57b -- Sources` empty; the suites it names green with their known issues) and accepted whole. **Both of its STOP conditions fired, and no session 3b is briefed.**

- **The shipped fold loses tags.** On today's tree the soak is red on I3 (R1) and I4 (R2, R3), and a fourth road (R4, the crossed dedupe) is reproduced by probe. These are in the code that ships. Ticket VX-1178 (High, Needs Lillian).
- **The settled design does not close them.** K + D + H closes R1 and the fresh-install road; R2 and R4 stay red on the prototype, and Rule C's carry adds occasions for R2. By this brief's own rule — a prototype red on I1–I4 means the design is wrong — nothing of it is built.
- **This is now a design decision of hers, not a batch.** The fold's redesign has real alternatives (a fold pointer on the retired tag, riding the undeployed marker-16 event; closing each road without a column; landing the measured improvement and redesigning after), a scope question (its own run) and a release question (whether 1.7 waits). Her standing rule for a deep design problem is that she understands the space before any plan is built. The memo for her is `notes/plans/vx-1151/memo-tag-fold.md`.
- **What stays on the branch:** the soak (`TagPathFoldSoakTests`, today's red map held as known issues), the convergence pins (`TagPathDrainConvergenceTests`, `TagPathFoldTermsTests`), the two sketches under `notes/plans/vx-1151/`. No `Sync/` line. P-1151-B1-1, B1-3 and B1-4 are proposals inside the memo's choice C, not built.
- **The `Sync/`-custody slot** stays held for this effort until she rules where the fold goes; dec3 is told at that point.
- **The run continues with batches 2–6**, which touch no `Sync/` line and do not depend on this.


### BATCH 2 — the planner's false grey (VX-1138)

**What it is.** In a laned gathering, each lane has a "+" that makes a note born in that lane. One rare lane shape greys a lane's "+" and says a new note "would file under" another lane, while a note wearing the right tags sits in that very lane. The cost is a false grey with a wrong reason, never wrong data. Her word seated it in this run; it is Low.

**Required reading, in full, before any code:** `CLAUDE.md` and its loaded canon · `notes/OperationContracts.md` (the Lanes entry) · `notes/SurfaceContracts.md` — "The Bookcase and books", the "Lanes in a gathering" entry · `notes/SessionResiliencyProtocol.md` · this plan's §2, §5, §6 and this brief · `notes/plans/vx-1085-ladder-r4-opus.md` — finding **R4-F2** whole (mechanism, store probe, red-on-old pin, the reviewer's fix shapes) and review focus 2 ("The belt") · in `notes/plans/vx-1085-execution-plan.md` ONLY: FOR A LATER READER, and §9's ROUND-2, ROUND-3 and ROUND-5 fix records (the planner's musts lookahead, the scored pick, the belt — the three things this fix must not disturb). Code: `Sources/VariorumCore/Domain/GatheringMint.swift` (whole), `Sources/VariorumCore/Queries/GatheringMintQueries.swift` (the lane door's two asks), `Tests/VariorumCoreTests/` — `MintInLaneTests`, `GatheringMintPlannerTests`, `GatheringMintTests`, `LanesSoakTests`, `GatheringLaneMoveTests`.

**History you must respect.** This planner took one BLOCKER and a MAJOR in each of rounds 2, 3 and 4 of the last ladder. Every earlier fix was a local patch that moved the defect. The settled law is P-1085-R2-1 (the planner plans only what a rule NEEDS, everywhere) with the belt's guarantee (never a grey or a star the walk without the decisions avoids). **A fix here that changes any plan outside the measured grey shape is out of bounds.**

**The order of work:**

1. **The pin FIRST.** The measured shape: gathering rule `#b OR #a OR #c`; lanes `[#a AND NOT #c, NOT #a, #c AND NOT #b]`; lane index 2's "+". Assert `gatheringMintOutcome(lane: 2)` is a plan that files in lane 2 and that `newPostInGathering(inLane: 2)` lands the note there. Red at the tip confirms (the finding recorded `.blocked(.filesUnderLane("not a"))`). GREEN means the finding is hollow at this tip: record it, build nothing, end your turn.
2. **Trace the mechanism yourself** against the tip's code (line numbers in the finding are a week old), and write the trace into the record.
3. **Choose the narrowest fix inside the one planner** and say why. The finding offers two: (i) `outcome` takes an acceptance predicate the belt treats like a grey, and the lane door passes "files in this lane" on its first ask; (ii) the lane door's last resort asks the walk without the decisions. Whichever you take, it must be a no-op wherever the lane door's first ask already files in its lane.
4. **Prove the no-op by measurement, not by argument:** a sweep in the tests' own style (seeded, deterministic, bounded so it stays a unit test) over random gatherings × lanes × every lane index comparing the tip's lane-door answers before and after — every answer identical EXCEPT doors that were `filesUnderLane` greys and now plan a note that the assembly's own predicate files in that lane. Record the counts. Also extend `LanesSoakTests`' lane-set generator so it draws NOT-coupled lane sets of this shape (its invariant 7, "a lane that holds a note can take a new one", must be able to see this class).
5. **STOP condition (the friction doctrine, P-5):** if the pin is red and neither narrow fix can be made a measured no-op elsewhere — the sweep shows any other answer moving — build nothing further. Commit the pin as a recorded known-issue expectation only if that is how the suite records known issues; otherwise leave it uncommitted in the record as text. End your turn with the measurement and your proposal. The architect rules.
6. Red-on-old by behavioural revert; the whole core `swift test`; the planner's hosted families listed as OWED with exact type names (`GatheringCollectReceiptTests`, `LaneMoveFacesTests`, `LaneEditFacesTests`, `NewNoteInBookTests`, `BookcaseGatheringCountTests` and any other App-hosted suite that reads the planner — verify the list by grep, do not copy it).

**Out of scope, stop if reached:** the wire's planner arm (`starringOnlyWhereNeeded`), the lane MOVE's planner use, P-1085-R3-1's star question, any face file.

**The record:** append `#### BATCH 2 RECORD` under this brief — LIVE STATUS first, then the pin's verdict, the trace, the fix chosen and the alternative, the sweep's counts, red-on-old evidence, PROVISIONALs (`P-1151-B2-<k>`), anything found outside the batch.

#### BATCH 2 RECORD

**NOT DONE by this implementer (read first):** no `xcodebuild test`, no `xcodebuild build-for-testing` (not owed — no App or phone file calls the one changed signature, `GatheringMint.outcome`, which gained a defaulted parameter; every public `Queries` signature is unchanged), no walk or capture (the batch is headless Domain work; its acceptance is the pin, the sweep and the soak), no stage claim, no `Sources/VariorumCore/Sync/` line, no canon, `notes/QUESTIONS.md` or ticket edit, no subagent. The App-hosted suites that read the planner are OWED (the list below).

**LIVE STATUS** (an `opus-implementer`, headless only; flipped in the same commit as each piece)

| # | Step | Status |
|---|---|---|
| 1 | The pin FIRST, on the measured shape, at the tip `4a96ac598` | DONE (`dd9a420f7` — **the pins-only tree, test only**). `MintInLaneTests.aLaneWhoseFirstPlanFilesUnderAnEarlierNotLaneStillPlansIntoItself`: gathering `#b OR #a OR #c`, lanes `[a not c = #a AND NOT #c, not a = NOT #a, c not b = #c AND NOT #b]`, a note wearing `#a` and `#c` already in lane 2 (the premise, asserted — green); her door and the wire `== .plan([a, c])` unstarred; `newPostInGathering(inLane: 2)` applies `["a", "c"]`, unstarred, files in lane 2 with no `also`, one note more. **RED at the tip** (`swift test --filter MintInLaneTests/aLaneWhose…`: 1 test, **4 issues** — her door `.blocked(.filesUnderLane(name: "not a"))`, the wire the same, the op refused so no applied paths, no entry in lane 2; the premise line green). The finding is NOT hollow. Log `.build/vx1151-b2/pin-red-tip.log` (gitignored) |
| 2 | The mechanism traced against the tip's code | DONE (`c39085b68`, record only — the trace is below the table) |
| 3 | The narrowest fix inside the one planner, chosen and built | DONE (`c05e5926f`). **Built — the finding's shape (i) at shape (ii)'s place.** `GatheringMint.outcome` gains `accepts: (Plan) -> Bool = { _ in true }`; the belt reads a plan the caller rejects as a grey (`usable` — every arm, and the `.needsStar` re-ask, read a plan only where accepted; with the default every line reduces to the tip's). `Queries.gatheringMintOutcome(lane:)` keeps its first ask and its steered ask byte-unchanged and adds a LAST RESORT only where both fail: the first composition again with `accepts: files in this lane`, returned only where it plans AND files there; else the tip's grey, the tip's words. `filedLane` is split (the store read `laneRuleTags` · the pure filing) so the last resort's predicate reads rows fetched once and the filing rule keeps one home. **Why the last resort and not (i) on the first ask:** the last resort is reached only where the tip greyed `filesUnderLane`, so every other answer is untouched BY CONSTRUCTION; (i) on the first ask would answer with the walk without the decisions wherever the first plan files earlier — including doors whose steered ask PLANS today, which could change a plan the tip gives (measured in step 4). (ii) read literally — the lane door asking the walk without the decisions itself — would make that walk a road of its own, which the planner's doc forbids (`walk`: "never a road of its own"); `accepts` keeps the decision inside the one belt. Docs corrected in place: `outcome`'s "the belt holds THIS answer, not a caller's own check over it … the known shape, VX-1138" (false now) → the `accepts` paragraph; the lane door's "only where neither ask files there does the door grey" → the last resort. Run: the pin green; `swift test --filter 'MintInLaneTests\|LanesSoakTests\|GatheringMint\|GatheringLaneMoveTests'` **63 tests / 5 suites green** (log `pin-green.log`). The no-op elsewhere: measured in step 4 (0 other answers moved) |
| 4 | The no-op measured by a sweep; `LanesSoakTests`' generator draws the NOT-coupled shape | DONE (`4ea5f7fba` the sweep · `63627d817` the soak). **The sweep (`4ea5f7fba`)**: `LaneMintSweepTests.theLastResortChangesOnlyAFalseGrey` (seeds 1 · 7 · 42 · 2026, 500 gatherings each; 21 s). **Green: 10,480 lane doors (5,240 her door + 5,240 the wire), 10,076 unchanged, 404 changed (202 + 202) — every changed answer `.blocked(.filesUnderLane)` → a plan the gathering's rule matches and the lanes file in that lane; 16 of them minted and assembled through the store (the assembly's own predicate), 0 other answers moved.** All 404 came from the draws of the measured shape relabelled (12 % of draws; a scratch split, restored). **A larger uniform-only draw** (the shape share at 0, 6,000 gatherings a seed — a scratch run, restored, tree clean): 120,014 doors, **9 changed** (4 her door, 5 the wire), every one a false grey now filing in its lane, **0 other answers moved**. **Alternative (i) MEASURED** (`accepts` on the first ask, no last resort — `GatheringMintQueries.swift` temporarily altered, then `git restore --staged --worktree`; `git diff` empty after, tree clean at `682ca3fbe`): it closes the same 404 greys but **moves 47 other answers** — her door: 9 plans (7 one tag more, 1 another set of the same size, 1 smaller) and 1 grey naming another lane; the wire: 7 plans one tag more, **1 door the tip opened now greyed** (`plan` → `unreachableTerm`), and 29 greys' words changed (`filesUnderLane` → `unreachableTerm` 28, `deadTag` 1 — the belt, reading an unusable plan as a grey, returns its first walk's blocker and the lane door returns it before steering). Hence the last resort. Log `.build/vx1151-b2/sweep-alt-i.log`. **The soak extension DONE (`63627d817`):** `LanesSoakTests` gains `notCoupledLaneSequencesPreserveTheInvariants` — the same soak (every invariant, every act) on a gathering of its own, `#b OR #a OR #c`, drawing three NOT-coupled lane sets: the measured shape, it with its two earlier lanes swapped (both: the third lane plans by the last resort alone), and a guard the steered ask already plans (`[NOT #a, #c AND NOT #b]`). Its coverage line asserts the third lane held a note at least once (invariant 7 looked at the class); "undone" stays the `#week OR #a` run's (seed 42 of the new run has no undo that changed anything — an undo-less coverage gap, not an invariant). **Why a second gathering, not a lane set under `#week OR #a`:** the shape needs a gathering option the lane's own NOT rules out standing before the tag the note must wear (so the steered ask's fallback is that excluded option); with two options `#week · #a` no relabelling has it — traced: the variant `#week OR #a` CAN hold (`[#a AND NOT #week, NOT #a, #week AND NOT #done]`) greys on the tip, on the walk without the decisions and on the fix alike (the first ask's walk without the decisions plans `[week]`, filing under `NOT #a`), i.e. it is the steering's own limit (below, "Found outside the batch"), and it would red invariant 7 after this fix. The existing `#week OR #a` run is byte-identical (the same tags, ids, draws; `assertInvariants` now also returns the held lanes). Run: `swift test --filter LanesSoakTests` **2 tests (8 cases) green** (log `soak-fix2.log`) |
| 5 | STOP condition checked (P-5) | DONE — **NOT FIRED.** The pin is red at the tip and the chosen narrow fix is a measured no-op elsewhere: 0 other answers moved in 10,480 swept doors (and 0 in 120,014 uniform ones), by construction as well (the last resort runs only where the tip greyed `filesUnderLane`). The alternative (i) would have fired it (47 other answers moved) |
| 6 | Red-on-old by behavioural revert; the whole core `swift test`; hosted suites listed OWED | DONE (this commit). **Red-on-old:** the two source files set to the tip `4a96ac598`'s text (`git checkout 4a96ac598 -- …`), the tests as committed at `63627d817`; `swift test --filter 'MintInLaneTests\|LaneMintSweepTests\|LanesSoakTests\|GatheringMint\|GatheringLaneMoveTests'` **65 tests / 6 suites, 290 issues**: the pin 4 (her door and the wire `filesUnderLane("not a")`, the op refused, nothing in lane 2 — as at the tip); the sweep 4 (one per seed, "met no false grey" — 0 changed — and **0 moved answers: the test's composition of the two asks equals the tip's real door on all 10,480 doors**); the NOT-coupled soak 282 (281 invariant 7, "lane 2 holds a note but its \"+\" greys: .blocked(filesUnderLane(name: \"not a\"))", on every seed — 37 · 84 · 110 · 50 — and seed 7's "moved" coverage line, the tip's refused mints leaving a different state); the `#week OR #a` soak and every other planner pin green both sides. Restored with `git restore --staged --worktree` both files; `git diff HEAD` empty, tree clean at `0965e69d0`. Log `.build/vx1151-b2/red-on-old.log`. **The whole core package at the tip of this batch's code (`0edc5df8b`'s tree), DONE:** `swift build --build-tests`; `swift test --skip-build --skip PurgeSweepTeardownTests` detached (its own PID) and its log polled in foreground windows to the end, then that suite alone under a 150 s watchdog: **768 tests / 143 suites ✔ (the MCP door) · 4,407 tests / 614 suites ✔ with 15 known issues (core) · `PurgeSweepTeardownTests` alone 2 / 1 ✔; every exit 0; zero `✘` lines.** The 15 known issues are exactly the standing armed set, untouched: the Castle pair 5 (`PairInvariantPinsTests.theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` `:218` ×2 `:223` ×2, `PairCatchUpTests.theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` `:408`), `TagPathFoldTermsTests.termsNamingTheRetiredDuplicateReachNothingAfterTheFold` 6 (`:75` `:77` `:79`, ×2 each), `TagPathDrainConvergenceTests.aRejectedDeleteHoldsTheRecreationBehindIt` 1 (`:185`), `TagPathFoldSoakTests.randomWeavesLoseNoTagNoWearingAndNoColour` 3 (`:101` ×2, `:108`). This batch adds 3 core tests and 1 suite (the pin; `LaneMintSweepTests`; the NOT-coupled soak). The package has two test targets (the MCP door and core); no third summary line exists. Logs `core-full.log`, `purge-teardown.log` |

##### The trace (step 2 — read line by line at the tip `4a96ac598`; `GatheringMint.swift` and `GatheringMintQueries.swift` as they stand there)

The door is `Queries.gatheringMintOutcome(lane: 2)` on gathering `#b OR #a OR #c`, lanes `[#a AND NOT #c, NOT #a, #c AND NOT #b]`. `RuleGrammar.conjoin` spreads a top-level AND, and the walk flattens, so the conjunct lists are exactly as below.

1. **The first ask** plans `conjoin(gathering, lane 2)` = `[(#b OR #a OR #c), #c, NOT #b]`. `outcome` → `belted(true)` → the walk WITH the decisions: the musts are `[#c]`; the group is "already met" (`groupMet` reads the plan with the musts taken, and `#c` meets it), so it is skipped (ladder round 2's rule — the group adds nothing a must already meets); `#c` is taken; the final check passes → `plan([c])`, unstarred. The belt answers at once: it re-asks only on a grey or a star (`belted`'s first line).
2. **The filing check** (`filedLane`, the pure evaluator — outside the planner): `[c]` fails lane 0 (`#a AND NOT #c`) and meets lane 1 (`NOT #a`) → files 1, not 2.
3. **The steered ask** adds each earlier lane as a NOT: `[(#b OR #a OR #c), #c, NOT #b, NOT (#a AND NOT #c), NOT (NOT #a)]`. The walk with the decisions skips the group again (met by the must `#c`) and plans `[c]`; the final check fails `NOT (NOT #a)` → grey. The belt's grey arm asks the walk WITHOUT the decisions (`readsAhead: false` — no musts read ahead, a group met only by an exact id planned so far, its first keeper): the group's options against the NOTs as they stand when it is reached — `#b` breaks `NOT #b`; `#a` breaks `NOT (#a AND NOT #c)` because `#c` is not yet planned (nothing reads ahead in this walk); `#c` breaks `NOT (NOT #a)` — so no keeper; the fallback is the first satisfiable, `#b`; then `#c` → `[b, c]`, which fails `NOT #b` → grey. Both walks grey, so the belt returns the first grey: no plan.
4. Both asks failed → `.blocked(.filesUnderLane(name: "not a"))` — the name of the lane the FIRST ask's plan filed under.

**What lands there.** A note files in lane 2 only if it wears `#a` (to escape lane 1's `NOT #a`), `#c` (to escape lane 0 and meet lane 2) and not `#b`: `[a, c]`. The walk WITHOUT the decisions over the FIRST ask plans exactly that — the group's keepers under the lane's own `NOT #b` are `#a` and `#c`, the first is `#a`, then `#c` → `[a, c]`, filing in lane 2. The belt never asks it: the first ask's plan is unstarred and plans, and the filing check that rejects it is the lane door's, not the planner's. So the belt's guarantee ("never a grey the walk without the decisions avoids") holds for `outcome` and not for the lane door over it — R4-F2's finding, confirmed.

**Why the steering cannot repair it.** An earlier lane that is itself a NOT (`NOT #a`) becomes a double negation in the steered ask, `NOT (NOT #a)` — a positive need the planner reads only in its final check (it never takes a tag to meet a NOT conjunct; a NOT steers only an any-of group's pick). The walk with the decisions skips the one group that offers `#a` (a must meets it); the walk without them reaches that group before `#c` is planned, so `#a` cannot keep `NOT (#a AND NOT #c)`.

##### The fix chosen, and the alternative not taken

- **Built (`c05e5926f`):** the finding's shape (i) — `GatheringMint.outcome(…, accepts:)`, the belt reading a plan its caller rejects as a grey — invoked at shape (ii)'s place: the lane door's LAST RESORT, reached only where the first ask and the steered ask both failed to file in the lane. The last resort asks the first composition again with `accepts: files in this lane` and returns the answer only where it plans and files there; anything else keeps the tip's grey and its words. With the default `accepts` every line of the belt reduces to the tip's, so every other caller of the planner (her general "+", R98's collect, the wire, the move, the grant sheet's `needsStar`) is untouched.
- **Not taken — (i) on the first ask** (the finding's literal placement), measured: it closes the same 404 greys but moves **47** other answers — her door: 9 plans (7 one tag more, 1 another set of the same size, 1 smaller) and 1 grey naming another lane; the wire: 7 plans one tag more, 1 door the tip opened now greyed, 29 greys' words changed — because a door whose first plan files earlier takes the walk without the decisions before its steered ask can plan, and where that walk's plan is unusable the belt returns its first walk's blocker before the steering runs. That fails the no-op the brief requires.
- **Not taken — (ii) read literally** (the lane door asking the walk without the decisions itself): that walk is "never a road of its own" (`GatheringMint.walk`'s doc); `accepts` keeps the decision inside the one belt.

##### The sweep's counts (`LaneMintSweepTests`, committed; seeds 1 · 7 · 42 · 2026)

| Run | Lane doors compared | Unchanged | Changed | Every changed answer |
|---|---|---|---|---|
| Committed (500 gatherings a seed; 12 % the measured shape relabelled) | 10,480 (5,240 her door + 5,240 the wire) | 10,076 | 404 (202 + 202); all 404 from the shape draws | `.blocked(.filesUnderLane(…))` → a plan the gathering's rule matches and the lanes file in that lane (asserted, pure evaluator); 16 minted and assembled through the store (the assembly files each in its lane); 0 carry a droppable tag or star (scratch count) |
| Uniform only (scratch: 6,000 gatherings a seed, the shape share 0) | 120,014 | 120,005 | 9 (4 her door, 5 the wire) | the same, every one; 4 minted and assembled |
| Alternative (i) (scratch, restored) | 10,480 | 10,029 | 404 + **47 not allowed** | the 47 above |

Per seed (committed run): seed 1 — 2,642 doors, 102 changed; seed 7 — 2,624, 96; seed 42 — 2,594, 118; seed 2026 — 2,620, 88. Representative changed answers (her door; the wire's are the same): `(#b OR #a OR #c OR #d)` with lanes `[#a AND NOT #c, NOT #a, #c AND NOT #b]`, lane 2: `filesUnderLane("Lane 2")` → `[a, c]`; `(#c OR #b/x OR #a)` with lanes `[NOT #b/x, #b/x AND NOT #a, #a AND NOT #c, #d AND NOT #b]`, lane 2: `filesUnderLane("Lane 1")` → `[b/x, a]`.

##### Red-on-old evidence

The behavioural revert (step 6's row): both source files at the tip's text, the committed tests — **290 issues in 65 tests / 6 suites** (the pin 4; the sweep 4 with 0 moved answers, which also proves the test's two-ask composition equals the tip's real door on all 10,480 doors; the NOT-coupled soak 282, 281 of them invariant 7 on the class's lane on every seed). Green on the fix. Restored; tree clean.

##### PROVISIONALs

None. No product behaviour is decided here: the last resort answers with the walk without the decisions, which the belt's settled guarantee (P-1085-R2-1 with the belt) already licenses wherever the walk with them greys; the grey that remains keeps the tip's words.

##### App-hosted suites OWED (regression runs at a stage window; type names verified by grep on this tree — a file can hold several)

- **Read a LANE door, the one changed path** (the structure model reads every lane's face whenever a laned gathering is open, `GatheringMintFace.lanes`): `LaneMoveFacesTests` · `LaneMintFacesTests` (both in `LaneMoveFacesTests.swift`) · `LaneEditFacesTests`.
- **Read the planner with the default `accepts`** (unchanged by construction; the brief's named families): `BookcaseGatheringCountTests` (her door's `newPostInGathering`) · `GatheringCollectReceiptTests` · `GatheringCollectStarReceiptTests` (both in `GatheringCollectReceiptTests.swift`; R98's collect) · `NewNoteInBookTests` (`GatheringMintFace.read`) · `TutorialMCPChapterTests` (`gatheringWireMintOutcome`).
- Checked and NOT reading the planner: `VocabularySweepTests` (literal faces), `MCPGatheringGrantFacesTests` (a literal `needsStar`), `GatheringRuleGateTests` (mints a gathering's lanes, no note), `LaneTagsSwitchTests` (in `LaneEditFacesTests.swift`; the tags switch's pure placing). No hosted pin is added by this batch; no phone test file reads the planner.

##### Found outside the batch (reported, not fixed)

1. **The steering's own reach: false greys the last resort does not touch, far more common than VX-1138's slice.** The sweep's oracle (any wearing of up to three live tags, starred or not, that lands) counts, in the committed NOT-heavy draw, **1,107 `filesUnderLane` greys a note could land past before the fix and 703 after** (of 10,480 doors; 2,561 such greys in all). Of the 703, **420 need a tag the gathering's and the lane's rules name only under a NOT or not at all** — the escape from an earlier NOT lane (`#a`, lanes `[NOT #b, #c]`: lane 1's note must wear `#b`, which only lane 0's NOT names). Whether a lane's "+" should ever add such a tag is a product question; the grey ("would file under ‹lane›") is arguably the honest answer there. The other **283 need only tags the two rules name positively**, but no ask the door makes plans them: the steered ask's double negation `NOT (NOT #x)` is a need no walk takes a tag for, and the group that offers `#x` is already met, or reached before the tag its NOT pairs with is planned (e.g. `(#a OR #c)` with lanes `[NOT #b/x, #d AND NOT #b, #b/x OR #a, #c]`, lane 2 greys while `[a, b/x]` lands; and the `#week OR #a` variant traced in step 4, `[#a AND NOT #week, NOT #a, #week AND NOT #done]`, lane 2 — a lane set the soak could draw, which would red invariant 7). The uniform draw: 2,228 / 2,259 / 2,269 / 2,143 such greys per seed before, of which the fix closed 9 in all. **Proposal for the architect:** a design memo (P-5) on the steering — whether a double-negated earlier lane is a need the planner takes (`#x` from `NOT (NOT #x)` as a must of the steered ask, where a rule names `#x` positively), and whether invariant 7 is a law of every lane set or the soak's claim over the sets it draws (today the latter, by its own doc).
2. **Comments carrying ladder-round ids in the planner** (`GatheringMint.swift`, `GatheringMintQueries.swift`: "ladder round 2, R2-F1", "R4-F1", …) predate this batch; CLAUDE.md's comment rule says no round ids in code. Untouched beyond the paragraphs this fix made false; this batch's new comments carry none.
3. On one uniform-draw door (seed 2026) the last resort changed the wire's answer and not her door's — her door's two asks planned (she may star) where the wire's tags-first walk greyed; both answers are allowed by the oracle; recorded only as a property of the two planners.

### BATCH 3 — the colour selector (VX-1150 · VX-1149 · rider VX-960)

**What it is.** Her ruling (2026-12-01, verbatim): "there can be an opiniated 12 default tag colors though, to give people a few more options that are sure to look good no matter the theme. but there should be a full hex color selector." Her kickoff pick (R-1151-4): the tag's colour popover shows the twelve swatches, none, a hex field, and a colour well that opens macOS's own colour picker and fills the hex; a custom colour is stored as hex and adapted for light and dark the way the theme's custom tint is. VX-1149 (her sitting report): "The colour swatches in Settings ▸ Tags give no indication of which colour the tag currently wears; the chosen token should read as selected at a glance." VX-960 (Suspected): `TagsViewModel.createTag` reads the app's current wing where the pane's SHOWN wing is the right one (VX-889's class).

**Required reading, in full, before any code:** `CLAUDE.md` and its loaded canon (AppSpec §7's `tag.color` comment and §12's app stance) · `notes/SurfaceContracts.md` — "The app" (the Settings and token-layer lines) and "The Bookcase and books" ("Lanes in a gathering", whose last sentences are the colour contract) · `notes/OperationContracts.md` — the Lanes entry's `setTagColor` sentence · `notes/SessionResiliencyProtocol.md` · this plan's §2, §5, §6 and this brief. Code: `Sources/VariorumCore/Domain/GatheringLanes.swift` (`TagColor`), `Domain/ThemeTint.swift` (the one hex rule — reuse it, never copy it), `Models/Tag.swift`, `Operations/Operations+Lanes.swift` (`setTagColor`, `writeTagColor`), `App/Variorum/Shared/Theme/TagColorInk.swift` and `PaletteDerivation.swift` (the floors, `contrast`, the HSL stepping), `App/Variorum/Variorum/Core/Views/TagChips.swift` (`TagColorBook`, `TagChipTint`), `Features/Settings/TagColorDoor.swift`, `TagManagerCopy.swift`, `AppSettingsView.swift` (the Tags pane), `Features/Tags/TagsViewModel.swift`, `PaletteSettingsRow.swift` (how the theme's custom hex is taken today), `App/Variorum/VariorumTests/TagColorFacesTests.swift` and the ink pins. Read how VX-889's fix snapshots `shownWing` before touching VX-960.

**The design (the architect's; PROVISIONAL where marked; build to it):**

1. **The stored value.** `tag.color` holds either a DEFAULT's name (the twelve, lowercase words) or a custom colour written `#RRGGBB` — the `#` followed by `ThemeTint.normalize`'s canonical six uppercase digits. The `#` makes the two forms disjoint whatever a default is named. NULL, an unknown name or a malformed hex reads as no colour; reading never rewrites (P-1151-B3-1). One core value type owns this — e.g. `TagColorChoice { case token(TagColor), custom(UInt32) }` with `init?(stored:)` and `stored` — and every reader goes through it; `TagColor(stored:)` callers move to it. `setTagColor` takes the value type, no-op guarded on the canonical stored string; it refuses a malformed hex at the operation (the door validates first and speaks, P-2). Sync, the cross-wing adopt and the seeded-furniture classifier copy or compare the raw string and are NOT touched — verify each by reading and say so in the record.
2. **The twelve defaults (P-1151-B3-2: names and hues PROVISIONAL, hers at the look).** The six existing tokens and their inks stay BYTE-IDENTICAL (sea · clay · ochre · plum · slate · rose). Six new ones fill the family's hue gaps — today it holds a teal-green, an orange-brown, a yellow, a purple, a blue-grey and a pink-red; missing are roughly a true green, a saturated blue, a red, a cyan, a violet and a warm neutral (suggested names: moss · cobalt · brick · lagoon · iris · sand — yours to improve, lowercase one-word, in the family's register). Each new seed gets a light and a dark ink by `TagColorInk`'s own method (its header says how the six were made), clearing the same floors over the same backdrops; the existing ink pins extend to all twelve through the real resolver. The order in the popover: two rows of six, by hue around the wheel.
3. **A custom colour's inks (P-1151-B3-3).** Derived in the token layer by ONE pure function `(rgb, dark) → ink`: the seed's hue and saturation kept, lightness stepped away from the backdrop (`PaletteDerivation`'s stepping) until the ink clears the same floors the defaults clear, over every backdrop a pill can sit on in that appearance. Memoize per (value, appearance). A seeded pin sweeps hex seeds — including black, white, pure yellow, pure blue, mid greys and very desaturated colours — and asserts every derived ink clears the floors in both appearances. The swatch and the pills wear the DERIVED ink; the hex field shows her literal value. No literal colour is drawn outside the token layer (the standing lint pin stays green).
4. **The selector (R-1151-4).** The row's swatch opens the popover: the twelve swatches, "none", a hex field and a colour well (SwiftUI's `ColorPicker` or the AppKit well — your call, recorded) that opens the system colour panel and fills the hex field. Rules:
   - **The current choice reads as selected at a glance (VX-1149)** — a default by a visible ring or check on its swatch, a custom colour by a selected "custom" swatch and its hex in the field, none by its own selected state; the selected trait for VoiceOver. FIRST trace why she could not see the current choice today (the popover draws an accent ring at `padding(-3)` — find what hides it: the ring, the row swatch, a stale `tag`, the voice's accent) and pin that mechanism red-on-old.
   - **One store write per settled pick:** a swatch press, ⏎ in the hex field, or the popover closing with a changed draft. The panel's continuous changes move only the draft and its live preview; a pin at the view-model seam shows N draft changes → one operation call.
   - **No write after dismissal:** the system colour panel is a floating window that can outlive the popover; a change arriving after the popover closed writes nothing (pinned).
   - **A malformed hex** speaks one plain sentence-case line in the popover and writes nothing (P-2).
   - The capability `.setTagColor` keeps its registry declaration and door; its words in `TagManagerCopy` grow for a custom colour ("custom #3E8C77" or the like — recorded PROVISIONAL with the help and accessibility strings).
   - P-8: every chrome text states its line policy; run the two chrome lint suites.
5. **The reach.** Every place that wears a tag's chosen colour today (`TagColorBook` and its readers — the pills, the search chips, the suggestion lists, a one-tag lane's heading) wears a custom colour the same way, through the book and `TagChipTint`. Do NOT fix the suggestion lists' `dark: false` fallback (VX-1136) or extend colour to new renderings (VX-1134) — those are batch 4's; if your type change touches those lines, keep their behaviour byte-identical.
6. **VX-960.** Pin first: a wing switch between the pane's snapshot and the create act (the gesture window VX-889 named) mints the tag in the wrong wing. Red ⇒ fix by the pane's shown wing, VX-889's way. Green ⇒ record-only.
7. **The swatch sheet for her:** a self-contained local HTML file at `notes/plans/vx-1151/tag-colours.html`, GENERATED from the real tables (an opt-in test gated on an environment variable writes it; never hand-edited): each default's swatch and a sample pill on the paper and the room of both voices in light and dark, under the sea-glass default palette and two or three bold presets; plus six sample custom hexes with their derived inks. Commit it. It is the face she looks at before ruling on the twelve.
8. **The phone compiles `Shared/`:** run `xcodebuild build-for-testing -scheme VariorumMobile` (no stage needed) and the Mac's `-scheme Variorum` before you end.

**Out of scope, stop if reached:** `Sources/VariorumCore/Sync/`, `Server/`, any schema migration (the column already exists — no new one), the phone's faces (VM-294), the wire (no MCP tool reads or writes a tag colour today; confirm by grep), batch 4's renderings.

**Hosted runs owed (the orchestrator runs them at a stage window — list the exact TYPE names, verified by grep):** the tag colour face and ink suites, the Settings Tags pane suites, `CapabilityRegistryTests`, `ShellChromeTests`, the two chrome lint suites (`ChromeLineLimitTests`, `ChromeMenuRowSizeTests`), and every new hosted suite you add.

**The record:** append `#### BATCH 3 RECORD

**NOT DONE (the record's first line, by rule):** no App-hosted suite has RUN — every hosted pin below is compiled (`build-for-testing` green on both schemes at the tip) and OWED to the orchestrator's stage window, including both red-on-old proofs (VX-1149, VX-960); no walk, no capture, no screen act (no stage claim, by the brief); the swatch sheet was generated headless by compiling the committed generator source with the real token files, and its hosted byte-identity pin is owed; no canon, QUESTIONS, master-plan or marker-16 record was touched (the close's); nothing in `Sources/VariorumCore/Sync/` changed (one comment there is now false — "Found outside the batch" 1).

##### LIVE STATUS

| # | Design part | Status |
|---|---|---|
| 1 | The stored value (`TagColorChoice`, readers moved, `setTagColor` takes the value) | DONE — `bd525dfa0` (core) · `e4652e434` (the app's readers). GREEN headless: `TagColorChoiceTests` (5) and `LanesMetadataOperationsTests.setTagColorStoresACustomHexCanonicallyAndRefusesANonColour`; the colour suites 42 tests / 8 suites |
| 2 | The twelve defaults | DONE — `e4652e434`; the six shipped inks byte-identical; floor + identity pins PENDING-hosted |
| 3 | A custom colour's inks | DONE — rule `e4652e434`, pins `a61a06abc`; the sweep GREEN on the headless replica (below); hosted pins PENDING |
| 4 | The selector (VX-1149 trace + pin, the popover, one write per pick, no write after dismissal, malformed hex) | DONE — seam `e4652e434`, fix `769d1bfd5`, the panel-echo guard + the reworked drawn pin `2b209da19`; the brain's 8 pins GREEN headless (stub harness); VX-1149 red-on-old and every face pin PENDING-hosted |
| 5 | The reach | DONE — `e4652e434` (no reader changed but the book and the tint); pin `a61a06abc` PENDING-hosted |
| 6 | VX-960 (pin first) | DONE — the mechanism is REAL (traced; red-on-old PENDING-hosted): pin `5993c774c` on the pre-fix model, fix `0c99973d5` |
| 7 | The swatch sheet | DONE — `31def92e3`: `notes/plans/vx-1151/tag-colours.html`; byte-identity pin PENDING-hosted |
| 8 | Both `build-for-testing` legs; the core package whole | DONE — Mac `Variorum` and phone `VariorumMobile` TEST BUILD SUCCEEDED at `2b209da19`; core whole on `d8a43a743` (Sources/ and core tests unchanged since): `VariorumMCPTests` 768 / 143 ✔ · `VariorumCoreTests` 4,413 / 615 ✔ with the 15 standing known issues · `PurgeSweepTeardownTests` 2 / 1 ✔ |

##### VX-1149 — why the current colour could not be seen (traced before the fix)

The brief's four suspects, each settled by reading or measuring:

- **A stale tag — ruled out.** An off-screen experiment (a scratch SwiftUI program: a `List` over an `@Observable` model, the row a borderless `Button` whose label is the swatch, a never-ordered-in window, `cacheDisplay`) counted 0 → 408 swatch pixels after the model's element changed: the row re-draws on the listing's change. The listing itself is a GRDB observation over `SELECT *` (the colour column included, `Tag` Equatable over it), and the existing hosted pin already holds the model live.
- **The ring — renders.** The VX-1085 walk's capture `42-w0.png` (the popover over "week") shows the selected ring around "none", sampled `#418FF8`.
- **The voice's accent — a side finding, not the cause.** That ring is `Color.accentColor`, which inside the popover resolves to the SYSTEM accent (`#418FF8`), not the voice's `.tint(tokens.accent)` Settings applies; it is visible, but a system-blue ring beside a blue default (cobalt) is weak, so the new mark uses the label ink (P-1151-B3-8).
- **The row swatch — THE MECHANISM.** A tag with no chosen colour WEARS a colour everywhere a pill draws it — its hashed identity hue (`TagChipColor`, keyed on the path) — but the row's swatch drew an EMPTY dashed ring for it (`swatch(nil)`), and the popover's selected "none" the same ring. In a library where nothing was chosen — the dev store, and the VX-1085 walk's — every Settings row read the same while every pill read differently: the door never showed the colour the tag wears. The walk's own captures show it: `41-w0`/`43-w0` (every row a dashed ring) against `44-w0` (the Library's pills, each a distinct hue). They also show the walk's "pick" never landed: the "week" pill's ink samples `#8CC081`, the hashed hue `#69B865` laid on its fill, where sea's dark ink is `#7CC2AE` (bluish) — so the record line "the week pill in SEA" (`notes/plans/vx-1085-execution-plan.md`, the walk section) is a misread ("Found outside the batch" 3).
- **The fix:** `TagColorDoor.rowFace(_:)` answers `.chosen(choice)` for a readable colour and `.own(path:)` otherwise — the tag's own hue inside a dashed ring, so "nothing chosen" still reads as such (P-1151-B3-4); the popover's "none" cell draws the same face.
- **The pin (`VX1149RowSwatchTests`, App-hosted):** `theRowFaceIsTheChosenColourElseTheTagsOwnHue` (the pure face: an uncoloured tag, and one with an unreadable value, answer `.own`) and `theRowDoorDrawsTheColourTheTagWears(dark:)` (drawn off-screen, both appearances: two uncoloured rows of different paths must draw different pixels — on the old face both drew the same empty ring; two rows wearing sea draw the same; a chosen colour and the own hue never draw alike). **RED ON OLD, two roads:** (a) run the suite on the SEAM commit `e4652e434`, whose `rowFace` keeps the pre-fix face (`?? .empty`) — both tests red (the pure arm at its first expectation; the drawn arm at "every uncoloured row drew the same empty ring"); (b) on the tip, behavioural revert: in `TagColorDoor.rowFace` replace `?? .own(path: tag.path)` with `?? .empty` → the same two reds; restore and verify `git diff` clean.

##### The stored value — the type change and every reader moved

- `Sources/VariorumCore/Domain/TagColor.swift` (NEW; `TagColor` moved here out of `GatheringLanes.swift`): `TagColor` — the twelve, in wheel order; `TagColorChoice { case token(TagColor), custom(UInt32) }` with `init?(stored:)` (a name, or `#` + a hex `ThemeTint.value` accepts; NULL, an unknown name, a bare six digits, a malformed hex → nil; reading never rewrites — P-1151-B3-1), `init?(hex:)` (what she types, `ThemeTint`'s rule), `stored` (canonical: the name, or `#` + six UPPERCASE digits), `hex`, `isColour` (24 bits). `TagColor(stored:)` is RETIRED — no reader can read a custom colour as none by accident.
- `Operations.setTagColor(_:_: TagColorChoice?)` / `writeTagColor`: no-op guarded on `stored` (the same colour in another spelling writes once, canonically); a non-24-bit custom value refuses `invalidTint(value:)` before the transaction (the belt; her door validates first).
- Readers moved: `TagColorBook` (by id / by path / row fallback) and `TagChipTint` (all four entry points) carry `TagColorChoice` (`Core/Views/TagChips.swift`); `TagsViewModel.setTagColor` (guard on `stored`); `TagColorDoor` (`current`, `rowFace`). No other reader existed (grep `TagColor(stored`, `tag.color`, `.color` over `App/` and `Sources/` — the remaining sites copy the raw string).
- **Not touched, verified by reading:** sync (`SyncSchema` lists `color` PLAIN and the payload copies the raw column; no `Sync/` file reads it — grep); the cross-wing adopt (`Operations+WingMove.swift`'s `adoptPath` copies the source twin's raw `color` into `insertTag(color:)`); the seeded-furniture classifier (`SeededFurnitureClassifier` / `SeededFurnitureDedupe` never read a tag's colour — grep); the capture pick (`CaptureTagItems.pill` copies the raw string onto the pick, the book/tint read it); the wire (no MCP tool reads or writes a tag colour — the one `colour` in `Sources/VariorumMCP` is `MCPArgumentSchema.swift`'s doc example `blocks[0].colour`); the phone (`VariorumMobile` reads no tag colour — VM-294 draws it later; an unknown value is none there by construction).

##### The twelve (P-1151-B3-2) — inks and measured minima

Order = `TagColor.allCases` = the popover's two rows: brick · clay · sand · ochre · moss · sea / lagoon · slate · cobalt · iris · plum · rose. Seeds (light · dark): the six shipped as before (the round-2 mockup's); new — brick `#B8393A · #E87B70`, sand `#A08A6E · #CDB998`, moss `#4F8A43 · #9BC48A`, lagoon `#2696A8 · #68C6D6`, cobalt `#2F5CCF · #85A3F0`, iris `#7350C4 · #A48FEE`; each dark seed cleared as it stood, each light seed was stepped darker by the method. Worst label contrast (the pill's label on its own fill) over every room, paper and card of both voices under the default palette and every preset · over the selection wash — floors 4.5 · 3.0:

| default | light ink | light min | dark ink | dark min |
|---|---|---|---|---|
| brick | `#A13233` | 4.54 · 3.60 | `#E87B70` | 4.55 · 3.22 |
| clay | `#854A2D` | 4.60 · 3.65 | `#D9946F` | 5.00 · 3.53 |
| sand | `#675744` | 4.59 · 3.63 | `#CDB998` | 6.20 · 4.37 |
| ochre | `#6E5614` | 4.61 · 3.64 | `#D6B45A` | 5.99 · 4.23 |
| moss | `#396431` | 4.56 · 3.60 | `#9BC48A` | 6.05 · 4.29 |
| sea | `#2C6354` | 4.58 · 3.61 | `#7CC2AE` | 5.80 · 4.15 |
| lagoon | `#19626E` | 4.55 · 3.58 | `#68C6D6` | 5.98 · 4.36 |
| slate | `#475C6C` | 4.61 · 3.63 | `#9DB3C4` | 5.58 · 3.97 |
| cobalt | `#2A53BA` | 4.52 · 3.57 | `#85A3F0` | 4.95 · 3.60 |
| iris | `#6640BD` | 4.53 · 3.58 | `#A48FEE` | 4.63 · 3.30 |
| plum | `#724B7C` | 4.62 · 3.65 | `#B993C4` | 4.76 · 3.41 |
| rose | `#8C4354` | 4.55 · 3.61 | `#D891A2` | 5.02 · 3.55 |

Measured by the token layer's own `TagColorInk.labelContrast` over `TagColorInk.grounds` (the same numbers the sheet prints). Distinctness (CIEDE2000, a scratch measure): the closest pair is slate–cobalt, 10.5 light / 11.1 dark (the six alone: plum–rose 15.4 / 13.8). The method reproduces the shipped light inks from the mockup seeds exactly for sea, ochre and rose and within one 0.005 step for clay, plum and slate (the six stay as shipped, byte for byte).

##### A custom colour's ink (P-1151-B3-3) and the sweep

- **The rule** (`TagColorInk.readableInk(_:dark:over:)`, `Shared/Theme`): the seed itself if its label clears both floors over every ground; else its hue and saturation at a lightness stepped 0.005 at a time away from the grounds (darker in light, lighter in dark — `PaletteDerivation`'s correction) until it does; bounded (black clears every light ground, white every dark one), deterministic. `TagColorInk.value(.custom(seed), dark:)` memoizes per (value, appearance); `grounds(dark:)` reads the real resolver once per appearance (both voices × the default and every preset: rooms, papers, cards; washes laid on the paper). The swatch and every pill wear the derived ink; the hex field and the well show her literal value (`TagColorInk.literal`).
- **The sweep pins (App-hosted, PENDING):** `TagColorFacesTests.theCustomInksGroundsAreEveryGroundAPillCanSitOn(dark:)` (the rule's grounds equal this file's own NSColor-measured set), `everyCustomInkClearsTheFloors(dark:)` (31 named seeds — black, white, the primaries and secondaries, mid greys, very desaturated colours, the twelve's own seeds — plus 400 seeded random, both appearances: the floors over every ground; a readable seed is its own ink; a stepped saturated seed keeps its hue within 0.02), `theCustomInkIsDeterministicAndItsExtremesRead` (black in light and white in dark are their own inks; pure yellow steps darker; sea's mockup seed through the rule IS sea's shipped light ink).
- **Headless evidence (scratch, not the pin):** a replica of the rule compiled with the real `PaletteDerivation.swift` and the voices' values cleared all 6,000 derivations of 3,000 seeds (20 named + 2,980 random) × both appearances, the hue drifting at most 0.0036; `Color.resolve` and the pin's NSColor road agree byte for byte over 17,172 colours and the two translucent washes, so the grounds pin can hold exact equality. Six samples, as the sheet shows them (light · dark ink): `#FFFF00` → `#5E5E00 · #FFFF00`; `#0000FF` → `#0000FF · #8F8FFF`; `#808080` → `#5B5B5B · #9C9C9C`; `#F5F0E8` → `#6E5630 · #F5F0E8`; `#000000` → `#000000 · #9C9C9C`; `#E91E63` → `#AC1146 · #F16F9B`.

##### The selector (R-1151-4) and its pins

- **The face** (`Features/Settings/TagColorDoor.swift`): the row's swatch (VX-1149 above) opens a popover — the title; the twelve in two rows of six; then none (the tag's own hue in a dashed ring), custom (the drafted or stored custom colour's derived ink, else an empty dashed ring), the hex field (her literal value, monospaced, prompt `#3E8C77`) and the colour well (SwiftUI `ColorPicker`, no opacity — P-1151-B3-5); a malformed hex's line under them in the alarm voice. The selected choice: a 2-pt ring in the label ink and its name in the label ink, semibold, with the `.isSelected` trait (P-1151-B3-8); the custom swatch's accessibility label carries its hex ("custom #3E8C77"). P-8: every text states a line policy (the popover's `.lineLimit(1).fixedSize()`; the line `.lineLimit(2)` in a fixed width) — both lint pins' logic replicated headless over the whole `Variorum/` tree: 0 offenders.
- **The brain** (`Features/Settings/TagColorSelector.swift`, `@Observable`): the draft (hex text, a custom colour) and when a pick SETTLES — a swatch press (a default, none, or custom with a draft), ⏎ in the hex field, or the popover closing with a draft that differs; nothing after the close (`isOpen`), so the floating colour panel can never write late; the panel handing back what the well already shows, before any draft, is an echo and drafts nothing (opening the panel never turns a default custom); a malformed hex at ⏎ speaks `TagManagerCopy.hexRefusal` and keeps the popover; at the close it writes nothing, silently (P-1151-B3-7); the row moving under an open popover updates `stored`. The view's popover is presented by the selector's existence; closing calls `dismiss()` then drops it.
- **Pins (`TagColorSelectorTests`, 8, App-hosted; all 8 GREEN headless against a stub copy module in a scratch harness):** `manyWellChangesThenTheCloseAreOneWrite` (40 panel changes → 0 writes → one write of the last colour at the close; a second close writes nothing), `aChangeArrivingAfterTheCloseWritesNothing`, `aSwatchPressIsOneWriteAndTheCloseAfterItIsNone`, `picksThatChangeNothingWriteNothingAndNoneClears`, `theHexFieldSettlesAColourAndRefusesAMalformedOne` (5 digits: the line, no write, still open; typing on clears it and drafts; ⏎ writes once; a malformed field never writes at the close), `theCustomSwatchSettlesTheDraftOrSaysHowToMakeOne`, `thePanelEchoingTheWellDraftsNothing`, `theStoredColourFollowsTheRowWhileOpen`. Plus `TagColorDoorTests.theTwelveSitInTwoRowsAndACustomColourSaysItsHex` and the model's custom arm in `thePickWritesOneTagRowThroughTheOperation` (one write, canonical `#3E8C77`, the same colour again writes nothing).
- **The registry:** `.setTagColor` keeps its one declaration and its one `.surface` door on the pane (`TagManagerPane.surfaceCapabilities`), verb "Choose Colour…" unchanged; its doc comments now name the selector.

##### VX-960 — verdict: REAL (red-on-old owed at the window)

Traced: `TagsViewModel.createTag` read `session.wing.currentID`; the pane lists `shownWing`, re-read only when its keyed task restarts and the new listing LANDS. A switch from the main window moves the current wing at once, so in the gap — and for a Create pressed before the switch whose `Task` runs after it — the pane shows wing A while a root tag is born in wing B, unseen; and the New Tag alert stayed up across a switch. **Fix:** a root tag is born in the wing the model's listing names (`listedWingID`, set by `adopt(_:wing:)`), else the current wing (a host with no listing — `WingSwitcherTests.newThingsAreBornInTheCurrentWing`'s rule kept); a child in its parent's (the op's rule); the pane's wing-switch reset also dismisses the New Tag ask (VX-889's "never outlives that wing's showing"; P-1151-B3-10). **Pin (`VX960CreateTagWingTests`):** `aRootTagIsBornInTheWingThePaneLists` — RED ON OLD: run on `5993c774c` (the pin against the pre-fix model), or on the tip revert `createTag`'s `listedWingID ?? session.wing.currentID` to `session.wing.currentID` → red at "the tag was born in the app's wing"; `theSteadyStatesAreUnchanged` green on both sides.

##### PROVISIONALs (the architect's 1–3 built as briefed; 4–10 this batch's, each with its alternatives — all for her, none gating the core)

- **P-1151-B3-1** (architect) — reading never rewrites; NULL, an unknown name, a malformed hex = no colour. Built.
- **P-1151-B3-2** (architect) — the twelve's names and hues (above); the order is the wheel's, starting at red. Alternatives: other names (e.g. red · terracotta · stone · mustard · fern · sea / teal · slate · blue · violet · plum · rose), other hues; hers at the look, with the sheet.
- **P-1151-B3-3** (architect) — the custom ink rule (above), starting at the seed's own lightness (the defaults' method). Alternatives: (b) start at a fixed table lightness as the palette accent does (every custom colour lands at one depth, her literal lightness lost); (c) step in perceptual lightness (OKLCH) rather than HSL.
- **P-1151-B3-4** — "none" shows the colour the tag wears: its own hashed hue inside a dashed ring, on the row and on the popover's none cell. Alternatives: (b) keep the empty dashed ring and mark the choice only by the popover's ring (VX-1149's mechanism stands); (c) the own hue filled with no ring, "none" said only in words.
- **P-1151-B3-5** — the well is SwiftUI's `ColorPicker` (the shared system colour panel); the panel stays open after the popover closes, inert for this tag. Alternatives: (b) an AppKit `NSColorWell` deactivated on close; (c) close the shared panel when the popover closes.
- **P-1151-B3-6** — the words (`TagManagerCopy`): "custom"; "custom #3E8C77" in the hover and the accessibility value; the help "Your own colour — type a hex, or pick one with the colour well"; the field "Hex colour", prompt "#3E8C77"; the well "Pick a colour of your own"; the refusal "“‹typed›” isn't a colour — type six hex digits, like 3E8C77."; the no-draft line "Type a hex, or pick a colour with the colour well." Alternatives: the palette's own `invalidTint` sentence ("… a colour is six hex digits, like B9A7E6 or #8A7A3A. Nothing was changed."); shorter lines.
- **P-1151-B3-7** — the settling rules: ⏎ settles and closes; typing a valid hex and closing writes it; a malformed field at the close writes nothing, silently; the custom swatch with nothing drafted speaks a line. Alternatives: (b) ⏎ settles and keeps the popover open; (c) the close never writes a typed-but-unsubmitted hex.
- **P-1151-B3-8** — the selected mark: a 2-pt ring in the label ink plus the name in semibold label ink (the system accent the old ring used resolves to system blue inside the popover, which sits beside cobalt). Alternatives: (b) a check glyph on the swatch; (c) the voice's accent passed into the popover.
- **P-1151-B3-9** — with no custom colour, the well starts at the ink the tag wears now (its chosen ink, or its own hue). Alternative: a fixed neutral.
- **P-1151-B3-10** — VX-960: the New Tag ask dismisses on a wing switch (VX-889's sheet rule). Alternative: keep it open and mint in the wing it was opened over.

##### Pins that legitimately changed (each with why)

- `GatheringLanesTests.theColourFamilyIsSixTokensAndAnUnknownTokenReadsAsNone` → `theColourFamilyIsTwelveDefaultsAroundTheWheel`: the family is twelve (VX-1150 supersedes R-1085-4's six at this run's merge); the six shipped names are held as still-readable; the unknown-value arms moved to `TagColorChoiceTests.everythingElseReadsAsNoColour`, and the old arm "`#ff0000` reads as nothing — never a literal" is deliberately REVERSED: a `#` hex is now a custom colour (`aDefaultsNameAndACustomHexBothRead`).
- `LanesMetadataOperationsTests.setTagColorWritesATokenOfTheFamilyClearsAndIsNoOpGuarded`: `TagColor(stored:)` → `TagColorChoice(stored:)` (the reader retired); call sites `.token(…)` — same assertions.
- `TagColorFacesTests.theSixInksAreSixColours` → `theTwelveInksAreTwelveColours`: twelve distinct inks; the six shipped inks now pinned byte for byte in place of the six-name list.
- `TagColorDoorTests.theChoicesAreTheFamilyThenNone`: `choices` is the twelve as `.token` then none; the name list has thirteen.
- `TagColorFacesTests` book and tint comparisons (`.sea` → `.token(.sea)`) and call sites in `LaneCarriedContractsTests`, `TagPathDrainConvergenceTests`, `TagPathFoldSoakTests` (`.token(…)`): the type change only — the soak's tokens are fixed per path, so its draws and its armed known issues are byte-identical (3 known issues there, as before).

##### Hosted runs OWED (TYPE names, verified by grep; `-only-testing:VariorumTests/<Type>`)

- **This batch's own:** `TagColorFacesTests` · `TagColorDoorTests` (one file) · `TagColorSelectorTests` · `VX1149RowSwatchTests` (one file) · `TagColourSheetTests` (the always-on byte-identity pin; `writeTheSheet` is gated on `VARIORUM_TAG_COLOUR_SHEET=1`) · `VX960CreateTagWingTests`.
- **Red-on-old runs:** `VX1149RowSwatchTests` on `e4652e434` (both red) and `VX960CreateTagWingTests` on `5993c774c` (`aRootTagIsBornInTheWingThePaneLists` red, the control green) — or the tip's behavioural reverts given above.
- **The Settings ▸ Tags pane and the model's other readers:** `SettingsTagsWingFollowTests` · `TagSweepTests` · `VX889GatheringMintWingTests` · `TagAndFolderTests` · `FreeTypedTagTests` (one file) · `WingSwitcherTests` · `VM56MacWingScopePinTests`.
- **The registry and the chrome lints:** `CapabilityRegistryTests` · `ShellChromeTests` · `ChromeLineLimitTests` · `ChromeMenuRowSizeTests` · `NoLiteralColourTests`.
- **Readers of the chip, the adder and the changed sources:** `TagChipCrossCentredTests` · `CapturePickWordsTests` (reads `TagChips.swift`) · `TagSuggestOrderTests` · `NodSetTests` · `ContextBarDoorsTests` · `TagChipFitTests` · `MCPPaneTabsTests` · `MCPSharingFaceTests` · `SettingsAccountSurfaceTests` (read `AppSettingsView.swift`) · `HelpMenuNamingTests` · `DataSafetySearchIndexTests` · `DataSafetySearchIndexSettingsSearchTests` (read `CapabilityRegistry.swift`).
- Batch 2's owed list (§7 row 4) rides the same window — the orchestrator's.

##### Found outside the batch (reported, never fixed)

1. **`Sources/VariorumCore/Sync/SyncSchema.swift`'s comment on `tag.color`** ("the tag's COLOUR as a theme-token NAME (never a literal…) … which token") is now false — the column holds a default's name or a custom `#RRGGBB`. Untouched by rule (no `Sync/` line this batch); owed with the close's marker-16 records (§4), as are `Server/supabase/19_vx1085_lanes.sql`'s comment and the deploy checklist. The E2EE classification stays PLAIN (a hex is structure, not prose — `ThemeTint`'s own argument for `setting.value`), a canon line for the close.
2. `TagsViewModel.message(_:)` speaks "The operation was refused: invalidTint(…)" for the op's belt — unreachable from her door (the door validates first), but a raw-enum line if ever reached; the table's `invalidTint` sentence exists (`OpsRefusalCopy`).
3. The VX-1085 walk record's line "the pick shows AT ONCE on the Library's rows — the week pill in SEA" is a misread: the capture's ink is week's hashed hue, so that walk's pick never landed (the trace above).
4. `Color.accentColor` inside a Settings popover resolves to the system accent, not the voice's `.tint` — other Settings rings drawn in `accentColor` (e.g. `PaletteSettingsRow`'s chosen-palette ring) wear system blue too.
5. **MOBILE PARITY:** the phone reads no tag colour today; when VM-294 draws it, it must read through `TagColorChoice` (a custom hex included) and derive inks through `TagColorInk` (shared) — nothing mobile-visible changes in this batch.

### BATCH 4 — colour on the remaining tag names, and the Settings words (VX-1134 · VX-1136 · VX-1157 · rider VX-399)

**What it is.** Batch 3 made a tag's colour a twelve-default-or-custom value read through `TagColorChoice` and drawn through `TagColorBook` / `TagChipTint` / `TagColorInk`. This batch carries that colour to the places that still name a tag in plain ink, fixes the one dark-mode fallback, and adds two sentences to two Settings confirms.

- **VX-1134** (the ticket's own list — hers by seating): the book List's tag-grouped heading and the Index's tag-family grouping; the rule editor's tag terms and the Collecting sentences' tag terms; the gathering sheet's Lanes rows and outflow chooser; the book filter bar's target; the Tags… and block-tag checklist rows; the Snippets filter; the Library bulk row; the Blocks workbench; the canvas. **The rule: only the tag's NAME wears its colour — the words around it stay prose in the surface's own ink** (an attributed run on the term, never a tinted sentence). Each place is one cell of a sweep table in the record: FIXED with its named pin, or LEFT with the reason (e.g. Canvas is Debug-only; a surface whose name is not a tag's).
- **VX-1136**: the tag suggestion lists' uncoloured rows draw the hashed hue with `dark: false` whatever the appearance (`TagChips.swift` and `TagInlineField.swift` — find every such site by grep, not by this list). Fix: the real appearance, through `TagChipTint.color`, the one tint. Pin red-on-old.
- **VX-1157** — her words (2026-12-01): "i agree we can add a wording improvement to this so it isn't a surprise." The Delete Unused Tags confirm grows a sentence naming the lane(s) a checked tag's subtree is named by — the law stays (a tag named only by an EMPTY lane's rule still counts unused, and the lane survives empty). Draft: "Also named by a lane in “‹gathering›” — the lane will stay, empty." — one line per gathering, capped with a count past three (PROVISIONAL wording, `P-1151-B4-<k>`). The read is a pure query over live gatherings' `lanes` in the pane's wing (∝ the gatherings, never the corpus).
- **VX-399** — her ruling (2026-10-18, QUESTIONS #230 item 2): "adding that helper text is probably good, mint a ticket for it." The shared tag-delete confirm (`Shared/TagDeletionCopy.swift`, `TagDeletion.consequence`, both platforms read it) gains "You can undo this with Undo Delete Tag." — the undo label verified against the live one (`Operations`' undo label for deleteTag), sentence case.
- **A small one from batch 3** (its finding 2): `TagsViewModel.message` would show a raw `invalidTint(…)` case if the operation's refusal were ever reached; route it through the shared refusal words (`OpsRefusalTable`) so no face can show a raw case. Pin by calling the operation with an out-of-range value.

**Required reading, in full, before any code:** `CLAUDE.md` and its loaded canon · `notes/SurfaceContracts.md` — "The app" (the Settings ▸ Tags line), "The Bookcase and books" (the book settings sheet's Collecting sentences; "Lanes in a gathering", whose last sentence is the colour contract) · `notes/SessionResiliencyProtocol.md` · this plan's §2, §5, §6, this brief, and the BATCH 3 RECORD (what the value type and the tint brain are now). Code: `Core/Views/TagChips.swift` (`TagColorBook`, `TagChipTint`), `Shared/Theme/TagColorInk.swift`, `Core/Views/TagInlineField.swift`, `Features/Tags/NoteTagChips.swift`, `Shared/TagDeletionCopy.swift`, `Features/Settings/AppSettingsView.swift` (the Tags pane and the unused-tags sheet), `TagManagerCopy.swift`, and each VX-1134 host as you reach it.

**Out of scope, stop if reached:** `Sync/`, `Server/`, any schema change, the phone's faces (VM-294 — the phone compiles `Shared/`, so `TagDeletionCopy`'s new sentence reaches its tag manager; that is intended, say so), the lane faces (batch 5's), the wire.

**Hosted runs owed (the orchestrator runs them at a stage window — exact TYPE names, verified by grep):** every new hosted pin; the chrome lints (`ChromeLineLimitTests`, `ChromeMenuRowSizeTests`, `NoLiteralColourTests`); `CapabilityRegistryTests`; the Settings ▸ Tags suites; the readers of every file you change. `xcodebuild build-for-testing` for `Variorum` and `VariorumMobile` (no stage) before you end.

**The record:** append `#### BATCH 4 RECORD` under this brief — LIVE STATUS first, then the VX-1134 sweep table, VX-1136's red-on-old, the two sentences as built, the PROVISIONALs (`P-1151-B4-<k>`), and anything found outside the batch.

#### BATCH 4 RECORD

**NOT DONE (the record's first line, by rule):** the batch has just started — nothing below is built or verified yet.

##### LIVE STATUS

| # | Item | Status |
|---|---|---|
| 1 | VX-1134 — a tag's colour on the remaining name-renderings | NOT STARTED |
| 2 | VX-1136 — the suggestion lists' dark-mode fallback (pin first) | NOT STARTED |
| 3 | VX-1157 — Delete Unused Tags names the lanes that use a checked tag | NOT STARTED |
| 4 | VX-399 — the tag-delete confirm's undo line | NOT STARTED |
| 5 | Batch 3's finding 2 — `TagsViewModel.message` routes `invalidTint` through the shared refusal words | NOT STARTED |
| 6 | VX-1134 sweep table | NOT STARTED |
| 7 | build-for-testing ×2 (`Variorum` · `VariorumMobile`) | NOT STARTED |
| 8 | core swift test | NOT STARTED |

## 9. THE LADDER

*(Opens after batch 6.)*
