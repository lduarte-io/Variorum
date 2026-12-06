# VX-1202 — the docs and comment pass

**Ticket** VX-1202 (umbrella; the members are its sub-issues) · **Branches** `vx-1202-docs-pass` (PR 1), then `vx-1202-comment-pass` (PR 2) · **Worktree** `~/dev/variorum-vx-1202` · the Pro · /architect-phase, overnight, the author away

**STATUS: OPEN (2026-12-06). PR 1 building. Nothing merged.**

## FOR A LATER READER

*(Written at the closeout, from the settled facts. Until then: the kickoff, the roster and the ledger below are the state.)*

## HER KICKOFF (2026-12-06, verbatim; the same message is in `notes/handoffs/vx-1233-handoff.md`)

> /architect-phase VX-1202
>
> The docs and comment pass. Read first: `notes/plans/vx-1236-course-findings-intake.md` — its FOR A LATER READER, then the SITTING RECORD (my rulings R-1236-1 to R-1236-33); then in `notes/plans/vx-1233-dec-5-sitting.md` the FOR A LATER READER and R-1233-33, R-1233-40 and R-1233-42 (its "THE DOCS RECONCILIATION ROUND" is a draft from before my rulings: background only); then CLAUDE.md's canon-hygiene and comment rules. The members are VX-1202's sub-issues: list them, and skip the Done and Canceled ones and VX-1236 itself.
>
> **Everything is ruled. Apply; never re-decide.** My rulings are on each ticket and in the VX-1236 sitting record. Where I worded a sentence, land it exactly as quoted: VX-1237 (five sentences, plus OverallModel §7's last sentence, which follows I4) and VX-1251 (four Castle sentences). VX-1241 to VX-1248: the build stands and the document changes (VX-1242 by S4-27e; its stale sentence stands twice in OperationContracts). VX-1256: a one-line dated correction in the three lanes-run records that say "round 5 clean"; the other ten records stay as they are. QUESTIONS #289 and #290 were ruled on 2026-12-03, as built: nothing lands for them. An item the record marks "as reported" is traced in the code before its line lands; if the trace disagrees, leave the line and list it for me.
>
> **What comes to me before it lands:** VX-1253 and VX-1254, as drafts in plain words. For VX-1253, offer me the places where the 90-day rule could be taught and do not assume one: I did not say the AI door's instructions should change.
>
> **Two PRs.** First: canon, specs, runbooks and skills. Second: code comments, the MCP comment pass VX-1184 included, with a build and the MCP tests. VX-1251 and VX-485 ride the second whole — the two rule lines, the fixture and the regenerated page together, CastleRules read in full first. Rule 8's old words stand in three more places that follow in the same change (the walk's roads table in `LifecycleProse.swift`, a comment in `LifecycleFixture.swift`, a comment in `Assess.swift`), and the Protection suite under `Tests/VariorumCoreTests` runs with it. Any of VX-1253's strings I approve ride the second PR too, with the tests that pin them. A hosted test run needs the stage: ask the wave's coordinator. When the first PR merges, Linear will mark VX-1202 Done: move it back. A PR's title names no member.
>
> **One sentence is edited once,** in one commit naming both tickets: VX-1192 with VX-1241 (the ⌥⌘Z lines); VX-1245 with VX-1238's A-10 and VX-1244's SurfaceContracts clause (the "every AI write" sentence); VX-1247 with VX-1239's A-19 (one SyncSpec §7 paragraph); VX-1184 takes the twin of VX-1240's A-22 in `MCPSession.swift`.
>
> **Out of this run:** the site's and the launch notes' copy (VX-1288); my letter stays as written. The site sentences that VX-1244, VX-1253 and VX-1254 settle are on VX-1201, so the site's page is edited once, later; nothing in the site's repo is touched here. A field-guide sentence about the 90 days goes onto VX-1284.
>
> **The fence with the harness run (VX-1260, then VX-1261), which runs beside you.** It owns the hosted test targets' code, the scripts in `Tools/` and the schemes. You own canon, specs, runbooks, the skills, CLAUDE.md and comments in non-test code. In test files you make comment-only edits (VX-1184's MCP suites, VX-1240's A-24) and you edit the Castle lifecycle fixture (VX-1251, VX-485). In `Tools/` you touch only `WalkKit/README.md` (VX-1193). Where one of your edits meets a file the harness run has changed, yours yields: drop it and list it. VX-1235 and VX-1268 are rules I have already worded: land them as written.
>
> This is an overnight run and I am away: do not wait for me. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. No kickoff sitting is needed: the shape is settled above. What needs me (the two drafts, anything you list) is held and bundled for the morning while the rest continues. The stage coordinator is dec5, a session on this Mac: announce yourself to it, and ask it before any hosted test run and before each merge.

## HER ANSWERS AT THE KICKOFF (2026-12-06, by the question tool, before she left; her picks as given)

Her words first: "ok I want you to run overnight, as stated. let me know now if there's any issue you need help with, before I'm away".

- **R-1202-1 — VX-949, the restore runbook's §7: "Reuse the guide's sentences (Recommended)".** Asked because the runbook is app wording about keys that she had not worded: the app writes the same text into every backup as `RESTORE.md`, and a test fails if the `notes/` file and the app's copy differ. The lost-device steps are rewritten using only sentences already in the field guide's recipe; it lands in the second PR with its test, and the before and after go in the handoff. If the guide's sentences do not fit the runbook's case, it becomes a draft for her instead.
- **R-1202-2 — VX-485, the walk's never-list line: "Rule 27's own words (Recommended)".** The line becomes: "Recovery of a library whose every key-file copy and every backup are gone, unless it syncs: the account's passphrase or twelve words recover a synced library from the account [27]". It lands with the other walk sentences.
- **R-1202-3 — merging overnight: "Yes, merge both (Recommended)".** Each PR merges once its review ladder is clean and the coordinator `dec5` agrees, without waiting for her read. The handoff shows her every changed sentence, before and after.

## WHAT GOVERNS THIS RUN

1. **Everything is ruled. Apply; never re-decide.** Her rulings: `notes/plans/vx-1236-course-findings-intake.md` (the SITTING RECORD, R-1236-1 … R-1236-33) and `notes/plans/vx-1233-dec-5-sitting.md` (R-1233-24, -33, -40, -42). A sentence she worded lands exactly as quoted, character for character.
2. **A line lands only after its code side is traced by the session that writes it.** An item the intake marks "as reported" is traced before its line lands; if the trace disagrees, the line is left as it is and the item goes on the list for her (HELD FOR HER, below).
3. **Canon hygiene (CLAUDE.md, the two-file rule).** In CLAUDE.md, AppSpec, OverallModel, CoreDescription, SurfaceContracts and OperationContracts a contract line changes in place, under its own section, with at most ONE pointer (a ruling id, a QUESTIONS number, or a `notes/` path). No dates, none of her words, no tallies, no cast, no ticket narrative. The dated narrative goes to `notes/AppSpecRecord.md` at the closeout, by the orchestrator. A session never removes or compresses canon to make its change fit; `Tools/canon-size` reports.
4. **One sentence is edited once,** in one commit naming every ticket it serves: VX-1192 with VX-1241 (the ⌥⌘Z lines); VX-1245 with VX-1238's A-10 and VX-1244's SurfaceContracts clause (the "every AI write" sentence); VX-1247 with VX-1239's A-19 (one SyncSpec §7 paragraph); VX-1184 takes the twin of VX-1240's A-22 in `MCPSession.swift`.
5. **Two PRs, both titled `VX-1202: …`, naming no member.** PR 1: canon, specs, runbooks and skills. PR 2: code comments (VX-1184 included), the Castle wording whole (VX-1251, VX-485), with a build and the MCP and Protection tests.
6. **The fence with the harness run** (VX-1260, then VX-1261; branch `vx-1260-what-the-gate-sees` and its successor). It owns the hosted test targets' code, the scripts in `Tools/` and the schemes. This run owns canon, specs, runbooks, the skills, CLAUDE.md and comments in non-test code. In test files this run makes comment-only edits (VX-1184's MCP suites, VX-1240's A-24) and edits the Castle lifecycle fixture (VX-1251, VX-485). In `Tools/` it touches only `WalkKit/README.md` (VX-1193). Where an edit of this run meets a file the harness run has changed, this run's edit yields: it is dropped and listed.
7. **Out of this run:** the site's and the launch notes' copy (VX-1288); `LETTER.md` stays as written; nothing in the site's repo is touched. Site sentences ride VX-1201; a field-guide sentence about the 90 days rides VX-1284.
8. **Held for her, never improvised:** VX-1253 and VX-1254 come to her as drafts in plain words before anything of theirs lands.

## THE CAST

CLAUDE.md's standing cast: Fable orchestrates; `opus-implementer` builds each batch, one fresh session per batch; `opus-reviewer` cold-reviews each PR's whole diff by `notes/REVIEW_PROMPT.md` verbatim, a fresh reviewer per round. Strictly one agent at a time. The stage coordinator is `dec5`: it is asked before any hosted test run, for the `Sync/`-custody slot before PR 2's comment edits in `Sync/` and `Protection/`, and before each merge.

## BINDING PRINCIPLES — the 13b constitution (carried verbatim, as the skill requires; this run changes no behaviour, so they bind chiefly as what a doc line must not contradict)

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

## THE ROSTER (the sub-issue listing of VX-1202, 2026-12-06; Done and Canceled skipped: VX-1236, VX-1257, VX-1250)

| Ticket | What lands | PR · batch |
|---|---|---|
| VX-1237 | OverallModel I3, I4, I5 and §7's last sentence; CoreDescription pillars 3 and 7 — her wording, exact | 1 · 1A |
| VX-1192 + VX-1241 | The ⌥⌘Z lines in AppSpec §9, OperationContracts and OverallModel §3; Save a Version is one ⌥⌘Z entry | 1 · 1A |
| VX-1238 | A-05 … A-09, A-11 … A-14, A-34 (A-10 rides VX-1245) | 1 · 1A |
| VX-1242 | OperationContracts' "never `name`", both places | 1 · 1A |
| VX-1243 | A branch lands right after its source | 1 · 1A |
| VX-1200 | OperationContracts entries for `takeToBlockBelow` and `takesToBlocks`; AppSpec §9's one line | 1 · 1A |
| VX-1191 | `divide`'s wire clause in OperationContracts | 1 · 1A |
| VX-1195 | SurfaceContracts' line for Delete and Replace in Every Take (PR 1); `Operations+TakeEdits.swift`'s comments (PR 2) | 1 · 1A, then 2 · 2B |
| VX-1030 | Three SurfaceContracts lines | 1 · 1A |
| VX-1245 + A-10 + VX-1244's clause | The "every AI write" sentence: AppSpec §12, SurfaceContracts, MCPSpec | 1 · 1B |
| VX-1244 | MCPSpec's undo sentence and its SurfaceContracts twin | 1 · 1B |
| VX-1248 | MCPSpec's one line on an unknown tool name | 1 · 1B |
| VX-1239 | SyncSpec A-15 … A-18 (A-19 rides VX-1247) | 1 · 1B |
| VX-1247 + A-19 | SyncSpec §1 and §7: the phone premise and the divide outcome | 1 · 1B |
| VX-1246 | SyncSpec §6's metadata row | 1 · 1B |
| VX-1235 | The gate rule and the Dec 3 window's lessons in the three skills | 1 · 1C |
| VX-1268 | Three run rules in the phase skills and CLAUDE.md | 1 · 1C |
| VX-1193 | `Tools/WalkKit/README.md`: the walker facts | 1 · 1C |
| VX-1256 | A one-line dated correction in the three lanes-run records (E-01) | 1 · the closeout (shared ledgers move at the merge moment) |
| VX-1253 | Drafts for her; nothing lands without her yes | held |
| VX-1254 | A draft for her of `notes/mcp-invisibility-residuals.md`; nothing lands without her yes | held |
| VX-1184 | The comment pass over `Sources/VariorumMCP/`, `Tests/VariorumMCPTests/` and the app's `MCP*` suites; A-22's twin | 2 · 2A |
| VX-1240 | Thirteen stale comments (A-20 … A-31, A-33) | 2 · 2B |
| VX-1251 + VX-485 | CastleRules rule 8 and the ledger line; the lifecycle fixture, its prose and the regenerated page; the three places rule 8's old words follow | 2 · 2C |
| VX-949 | The restore runbook's §7 aligned to the guide's recipe. **Moved to PR 2 by the orchestrator:** the runbook is `notes/DataSafetyRunbook.md` AND the app's own copy of it (`DataSafetyCopy.swift`, written into every backup as `RESTORE.md`), and a hosted test (`DataSafetyRunbookTests`) fails when the two differ. It cannot land in a headless docs PR | 2 · 2C |

## THE LEDGER (every item owned; a row closes with its commit, or with its reason)

Status words: TODO · DONE (commit) · LEFT (the trace disagreed; listed for her) · YIELDED (met a harness file; listed) · HELD (hers first).

| # | Item | Ticket | Status |
|---|---|---|---|
| 1 | I4, her wording (R-1236-24) | VX-1237 | DONE (1A, the VX-1237 commit) |
| 2 | OverallModel §7's last sentence follows I4 (R-1236-24) | VX-1237 | DONE (1A, the VX-1237 commit) |
| 3 | I5, her wording (R-1236-25) | VX-1237 | DONE (1A, the VX-1237 commit) |
| 4 | I3, her wording (R-1236-26) | VX-1237 | DONE (1A, the VX-1237 commit) |
| 5 | CoreDescription pillar 3, her wording (R-1236-23) | VX-1237 | DONE (1A, the VX-1237 commit) |
| 6 | CoreDescription pillar 7, her wording (R-1236-18) | VX-1237 | DONE (1A, the VX-1237 commit) |
| 7 | The ⌥⌘Z lines: OperationContracts "Structural undo and redo", AppSpec §9's line, OverallModel §3 — which buffer-writing acts also take a ⌥⌘Z entry; the two stacks still never mix | VX-1192 | DONE (1A, the VX-1192 + VX-1241 commit) |
| 7a | The same OperationContracts entry's exclusion list: true of her doors only (every wire write takes a client-named entry); `reorderTake` and `archiveBlock` named if the trace confirms they register — found by batch 1A, a rider on VX-1192 | VX-1192 | TODO (batch 1B) |
| 8 | OverallModel §3's insurance list gains the restore bracket | VX-1192 | DONE (1A, the VX-1192 + VX-1241 commit) |
| 9 | Save a Version is one ⌥⌘Z entry; Restore and Promote register none (OperationContracts, AppSpec §9) (R-1236-6) | VX-1241 | DONE (1A, the VX-1192 + VX-1241 commit) |
| 10 | A-05 AppSpec §4: an edit's rows | VX-1238 | DONE (1A, the VX-1238 commit) |
| 11 | A-06 AppSpec §6: the uniqueness rule's scope | VX-1238 | DONE (1A, the VX-1238 commit) |
| 12 | A-07 AppSpec §9: "every mutation" and the rows sync applies | VX-1238 | DONE (1A, the VX-1238 commit) |
| 13 | A-08 AppSpec §12 and SurfaceContracts: the Library's Timeline | VX-1238 | DONE (1A, the VX-1238 commit) |
| 14 | A-09 AppSpec §12 and SurfaceContracts: the colour pin's allow-list | VX-1238 | DONE (1A, the VX-1238 commit) |
| 15 | A-11 SurfaceContracts, Takes: R-18l-13's other half | VX-1238 | DONE (1A, the VX-1238 commit) |
| 16 | A-12 SurfaceContracts: the preset count (AS REPORTED — trace first) | VX-1238 | DONE (1A, the VX-1238 commit) |
| 17 | A-13 AppSpec §6 and §9 (and OperationContracts): the thinning of old quiet commits gets its contract line | VX-1238 | DONE (1A, the VX-1238 commit) |
| 18 | A-14 TEXTKIT2_NOTES: the opening and the dev context | VX-1238 | DONE (1A, the VX-1238 commit) |
| 19 | A-34 OperationContracts' intake entry and AppSpec §9's intake line: a rule's "not" (R-1236-27) | VX-1238 | DONE (1A, the VX-1238 commit) |
| 20 | OperationContracts "never `name`", the `poolDragCopy` entry and the presentation entry (S4-27e) | VX-1242 | DONE (1A, the VX-1242 commit) |
| 21 | AppSpec §9 (and OperationContracts where it repeats it): a branch lands right after its source (R-1236-7) | VX-1243 | DONE (1A, the VX-1243 commit) |
| 22 | OperationContracts: entries for `takeToBlockBelow` and `takesToBlocks`; AppSpec §9's one line | VX-1200 | DONE (1A, the VX-1200 commit) |
| 23 | OperationContracts: `divide`'s wire clause, in `renameTag`'s form | VX-1191 | DONE (1A, the VX-1191 commit) |
| 24 | SurfaceContracts: the line for Delete in Every Take and Replace All in Every Take | VX-1195 | DONE (1A, the VX-1195 commit) |
| 25 | SurfaceContracts: the Finished door's quoted words; the two ratified PROVISIONAL marks (P-849-5, P-849-4) | VX-1030 | DONE before this run (`65cf22003`, the VX-1033 sitting, on main); verified, nothing to change |
| 26 | The "every AI write" sentence — AppSpec §12, SurfaceContracts' MCP door paragraph, MCPSpec: decided and run in one uninterrupted turn, edit-rung acts re-check inside the transaction (R-1236-8); `save_commit` registers no undo entry (A-10); undoing an AI's text edit (R-1236-5) | VX-1245 + VX-1238 + VX-1244 | TODO |
| 27 | MCPSpec's undo sentence: the text restore named as its own case (R-1236-5) | VX-1244 | TODO |
| 28 | MCPSpec: an unknown tool name is answered as a tool result marked as an error (R-1236-11) | VX-1248 | TODO |
| 29 | A-15 SyncSpec §2: the endpoints | VX-1239 | TODO |
| 30 | A-16 SyncSpec §3: the local store, by layer | VX-1239 | TODO |
| 31 | A-17 SyncSpec §3: the local-only list | VX-1239 | TODO |
| 32 | A-18 SyncSpec §7: the I2 race's name (the test AS REPORTED — trace first) | VX-1239 | TODO |
| 33 | SyncSpec §1 and §7: the phone premise goes; §7 states the duplication as what happens today and points at VX-1281 (R-1236-10); A-19 the divide outcome, in the same paragraph (the test AS REPORTED — trace first) | VX-1247 + VX-1239 | TODO |
| 34 | SyncSpec §6's metadata row, as built, pointing at the fix VX-1279 (R-1236-9) | VX-1246 | TODO |
| 35 | The gate rule's four lines (R-1233-24) in the stage-coordinator skill, architect-phase and run-phase | VX-1235 | TODO |
| 36 | The Dec 3 window's four lessons in the stage-coordinator skill | VX-1235 | TODO |
| 37 | Three run rules in the phase skills and CLAUDE.md | VX-1268 | TODO |
| 38 | `Tools/WalkKit/README.md`: six walker facts | VX-1193 | TODO |
| 39 | E-01: a one-line dated correction in the lanes run's handoff, the run-finals ledger and AppSpecRecord (R-1233-42) | VX-1256 | TODO (closeout) |
| 40 | The facts for her two drafts, gathered | VX-1253, VX-1254 | TODO |
| 41 | Her draft: how an AI edit's commits are named; where the 90-day rule could be taught | VX-1253 | HELD |
| 42 | Her draft: `notes/mcp-invisibility-residuals.md`, narrowed (R-1236-3) | VX-1254 | HELD |
| 43 | The comment pass over the MCP sources and suites | VX-1184 | TODO (PR 2) |
| 44 | A-22's twin in `VariorumMCP/MCPSession.swift` | VX-1184 | TODO (PR 2) |
| 45 | A-20 … A-31, A-33: thirteen comments (A-27 and A-31 AS REPORTED — trace first) | VX-1240 | TODO (PR 2) |
| 46 | `Operations+TakeEdits.swift`'s comments | VX-1195 | TODO (PR 2) |
| 47 | CastleRules rule 8: "this Mac's own keychain" (R-1236-21) | VX-1251 | TODO (PR 2) |
| 48 | CastleRules' ledger line: "detects and says so, never repairs" (R-1236-17) | VX-1251 | TODO (PR 2) |
| 49 | The walk's stage 1, her wording (R-1236-22) | VX-1251 | TODO (PR 2) |
| 50 | The walk's stage 11, her wording (R-1236-19; its Standard half checked against the fixture's scenario first) | VX-1251 | TODO (PR 2) |
| 51 | Rule 8's old words in the walk's roads table, a `LifecycleFixture.swift` comment and an `Assess.swift` comment | VX-1251 | TODO (PR 2) |
| 52 | The walk's never-list line reads rule 27's synced-libraries exception, in the words of R-1202-2 | VX-485 | TODO (PR 2) |
| 53 | The page regenerated from the fixture; the Protection suite green | VX-1251 + VX-485 | TODO (PR 2) |
| 54 | The restore runbook's §7 aligned to the guide's recipe, reusing only the guide's sentences (R-1202-1); the `notes/` file and the app's copy together | VX-949 | TODO (PR 2) |
| 55 | `App/Variorum/Shared/BookStateCopy.swift`: the Finished confirm's doc comment still quotes "N waiting at the door will be dismissed" (the string says "at Arrivals") — found by batch 1A, a rider on VX-1030 | VX-1030 | TODO (PR 2, batch 2B) |
| 56 | `NoLiteralColourTests.swift`: its doc comment lists `SharedPageStyle` among the allowed files, and the allow-list holds no such file — found by batch 1A; the same file as A-24, comment-only | VX-1240 | TODO (PR 2, batch 2B) |

## ENVIRONMENT TRAPS (binding; every brief carries this section)

- Work only in `~/dev/variorum-vx-1202`, on the branch your brief names. Never touch `~/dev/variorum` (main's checkout), `~/dev/variorum-vm-271`, or any worktree of the harness run.
- This run needs no app on screen. Never launch, quit or kill any Variorum instance; no Release build; nothing into `/Applications`. Never put the literal path of the installed app's executable folder in a command line.
- Headless work needs no stage and runs freely: `swift build` and `swift test` on the package (a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`), and `xcodebuild build` / `build-for-testing` from `App/Variorum/` (scheme `Variorum`, destination `platform=macOS`, configuration exactly `Debug`, `-derivedDataPath DerivedData/vx1202-<tag>`, which is gitignored). NEVER add a custom build configuration.
- **EVERY `xcodebuild test` / `test-without-building` run needs a HELD stage claim, and the claim comes only through the orchestrator**, who asks the coordinator `dec5`. An implementer never claims the stage and never runs a hosted test unless the orchestrator's message carries the GO.
- Waiting: synchronous foreground waits only. Poll a long run's log in short separate calls; never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on. Stop a build or test only by the PID your own command started.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commit, never bypassed); your LIVE STATUS section in this file from your FIRST commit, flipped in the same commit as each piece; every unverified claim marked PENDING. Never `git add -A`; add by path. Never rewrite pushed history. No attribution trailer on any commit. A commit message says `Part of VX-<member>` for each member it serves and states what changed and the trace behind it.
- The repo is PUBLIC: every commit message and note is public copy — no personal identifiers, no absolute home paths (write `~/…`), no session scratch paths in tracked files.
- Do NOT write to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md`, `notes/plans/run-finals-ledger.md` or Linear. What you find beyond your brief comes back in your record; the orchestrator files tickets.
- **The fence:** before you edit a file, check it against the harness run: `git fetch origin && git diff --name-only origin/main...origin/vx-1260-what-the-gate-sees` (and any `origin/vx-1261-*` branch). A file on that list is not edited: record the item as YIELDED with the edit you would have made.
- No subagents, except at most one Sonnet subagent (`model: "sonnet"`), read-only, for an EXTERNAL fact. Repo reading is never delegated.

## BATCH 1A — BRIEF: the loaded canon and the two contracts files (PR 1, branch `vx-1202-docs-pass`)

**Read first, in full:** CLAUDE.md (the canon-hygiene rule and the comment rule above all); this file's WHAT GOVERNS THIS RUN, THE LEDGER rows 1–25, ENVIRONMENT TRAPS and this brief; `notes/plans/vx-1236-course-findings-intake.md` (FOR A LATER READER, section A, section B rows B-01 to B-03, the SITTING RECORD); `notes/OperationContracts.md` in full; the sections of `notes/SurfaceContracts.md` you edit (The app, The Library, The note's Takes and take-panel lines, the Bookcase's book settings sheet, Library protection); `notes/SessionResiliencyProtocol.md` (the implementer rules).

**What you change:** `notes/OverallModel.md`, `notes/CoreDescription.md`, `notes/AppSpec.md`, `notes/OperationContracts.md`, `notes/SurfaceContracts.md`, `notes/TEXTKIT2_NOTES.md`, and your LIVE STATUS section in this file. Nothing else. No code, no test, no skill, no other record.

**How each line is written.** Find the sentence by its exact text (the intake quotes it). Trace the code side yourself before you write: name the file and symbol in your commit message. Change the sentence in place; keep the paragraph's voice; add at most one pointer, and prefer the ruling id (R-1236-N) or the fix file. Add no date, no quote of hers, no tally and no ticket narrative to these files. Keep every addition as short as the truth allows: the loaded set is 126,529 of 150,000 and every session pays for each word. Do not tidy, re-flow or improve any sentence you were not sent to change.

**The items** (ledger numbers):

- **1–6, VX-1237 — her wording, exact.** The six sentences are quoted in the intake's SITTING RECORD under R-1236-24 (I4, and §7's last sentence: "a newline inside it is content forever" in place of "Enter inside it is pure content forever"), R-1236-25 (I5), R-1236-26 (I3), R-1236-23 (pillar 3: the clause from "the default wing **Home**" through "sent to one."; the sentences around it stay), R-1236-18 (pillar 7: the whole pillar's text after its number). Copy each character for character, including the bold markers; add no pointer inside her sentences. In OverallModel §3 the words "appends — never truncates" stay.
- **7–9, VX-1192 with VX-1241 — one commit naming both.** Trace every registration on the structural undo stack that a buffer-writing act makes (at least `editTakesAtomically`, the wire's `edit_take` and `restore_commit`, and `saveNoteVersion`; find the others, if any, by reading the registration sites, and say in your record what you read). Then: OperationContracts' "Structural undo and redo" entry, AppSpec §9's "Structural undo and redo" line and OverallModel §3's structural-undo paragraph each say which buffer-writing acts also take a ⌥⌘Z entry, and that the two stacks still never interleave. OverallModel §3's list of insurance savepoints names the wire's restore bracket beside the edit bracket (AppSpec §9 already names both). The whole-note version lines (OperationContracts' entry and AppSpec §9's line) say Save a Version is one ⌥⌘Z entry and Restore and Promote register none. OverallModel is hers and its wording here is yours to draft within "what is true now": change as few words as the truth needs, and quote your before and after in your record so she can read them in the handoff.
- **10–19, VX-1238.** A-05 to A-09, A-11 to A-14 and A-34, each as the intake's section A states it. A-10 is NOT yours (batch 1B). **A-12 is "as reported": count the presets in the code before you write; if the count agrees with canon's sentence as it stands, leave the sentence and record why.** A-13: one contract line names the thinning (quiet commits older than 90 days, beyond a take's newest ten, removed by default; never a ⌘S commit; off under "keep every one") in AppSpec §9 and its full entry in OperationContracts, and AppSpec §6's "cleaned up only by the purge design" is corrected in place; read `Domain/SavepointPruning.swift` and its caller for the exact rule and say only what the code does. A-34: one line, in OperationContracts' intake entry and AppSpec §9's intake line, saying a rule's "not" is checked when a tag is put on, never when one comes off, so taking the excluded tag off does not bring the note in, and that a gathering is the tool for a list that should change as tags come off (pointer R-1236-27). A-14: TEXTKIT2_NOTES' opening and dev context only; the machine is on macOS 27.0.1 and Xcode 27.1 (CLAUDE.md, Environment); change no measured finding.
- **20, VX-1242.** Both "never `name`" sentences in OperationContracts say the name is copied (pointer S4-27e). Read `Operations+Pool.swift` first.
- **21, VX-1243.** AppSpec §9's `branchVariant` line says a branch lands right after its source; a blank take and a take brought back from a commit go to the fan's end, as those lines already say. Read `Operations+Variant.swift` first. Fix OperationContracts' entry too if it repeats "the next fan position".
- **22, VX-1200.** Derive the contracts of `takeToBlockBelow` and `takesToBlocks` from `Operations+TakeStructure.swift` and its tests: rows, refusals, stamps, undo posture, doors (⌥⌘⏎ and ⇧⌥⌘⏎; the wire's `take_to_block`). Write them in OperationContracts in the form of `editTakesAtomically`'s entry, and add AppSpec §9's one line under "Blocks, variants, savepoints" or "The split taxonomy", whichever its neighbours make right. AppSpec §9's conventions paragraph already names both operations' stamping: keep it consistent.
- **23, VX-1191.** One clause on `divide`'s line in OperationContracts, in the form `renameTag`'s entry uses for its wire pointer. Read the wire's `divide_block` first and say what it runs on a one-take block.
- **24, VX-1195 (its SurfaceContracts half).** One line for the two doors, Delete in Every Take and Replace All in Every Take, under the surface they belong to. Their per-take rules are in `notes/QUESTIONS.md` #63 (search the heading) and in the code (`editTakesAtomically`'s callers in the app); write only what is built and ruled.
- **25, VX-1030.** Three SurfaceContracts lines: the Finished door's quoted words become the shipped words ("N waiting at Arrivals will be dismissed." — read `App/Variorum/Shared/BookStateCopy.swift`); the Takes bullet and the Library protection line each drop the PROVISIONAL mark that QUESTIONS #274's addendum 2 ratified (read that addendum first; keep each line's pointer, minus the word PROVISIONAL and its P-number only if the addendum says it is ratified).

**Commits:** one per ledger group above (1–6 may be one commit or two, one per file; 7–9 is exactly one). Push after each. Flip your LIVE STATUS lines and the ledger rows' Status cells in the same commit.

**When you finish:** run `Tools/canon-size` and put its total line in your record. Write, under your LIVE STATUS, a table of every sentence you changed: file and section · before · after · the code or ruling it rests on. That table is what the orchestrator checks line by line and what the handoff shows her. List anything LEFT or YIELDED with its reason. Then stop; do not start another batch.

## BATCH 1B — BRIEF: SyncSpec, MCPSpec and the AI-write sentence (PR 1, branch `vx-1202-docs-pass`)

**Read first, in full:** CLAUDE.md; this file's WHAT GOVERNS THIS RUN, THE LEDGER rows 26–34, ENVIRONMENT TRAPS and this brief; `notes/plans/vx-1236-course-findings-intake.md` (FOR A LATER READER, section A's SyncSpec table, section B, the SITTING RECORD's R-1236-5, -8, -9, -10, -11); `notes/SyncSpec.md` in full; `notes/MCPSpec.md` in full; SurfaceContracts' Doors section (the MCP door paragraph); `notes/SessionResiliencyProtocol.md` (the implementer rules).

**What you change:** `notes/SyncSpec.md`, `notes/MCPSpec.md`, the one MCP-door sentence in `notes/AppSpec.md` §12, its twin in `notes/SurfaceContracts.md`, and your LIVE STATUS section in this file. Nothing else. No code: nothing under `Sources/`, `Server/` or `App/` changes.

**How each line is written:** as batch 1A's rule — find by exact text, trace the code side yourself, change in place, at most one pointer, nothing but what is true now. SyncSpec and MCPSpec are specs, not loaded canon: they may keep the pointers they have, but add no narrative.

**The items:**

- **26, VX-1245 with VX-1238's A-10 and VX-1244's SurfaceContracts clause — ONE commit naming all three tickets.** The sentence in AppSpec §12 ("every AI write is one of §9's operations with the grant check inside its transaction and one ⌥⌘Z entry naming the client"), its twin in SurfaceContracts' MCP door paragraph, and MCPSpec's statement of the same rule are each edited once, to say: an AI write is one of §9's operations, decided and run in one uninterrupted turn, with edit-rung acts re-checking the grant inside the transaction (R-1236-8); each undoable write is one ⌥⌘Z entry naming the client, and `save_commit` registers none (A-10; `MCPWriteAct.isUndoable`); and, where the SurfaceContracts paragraph speaks of an undo that leaves her change alone, that undoing an AI's text edit asks first, keeps her newer words as a commit, then restores the earlier text (R-1236-5). Trace before writing: `MCPWriteTools`' header (the one serial body), `onNote`'s `spendsAfter`, which tools decide on a read just before the act (the intake's B-05 names eight), `MCPWriteAct.isUndoable`, `revertStructural` and `StructuralUndoCopy`. The sync-instant gap stays as the 13n-b record accepted it (P-13nb-U2-8): do not restate it in loaded canon; MCPSpec may point at it.
- **27, VX-1244.** MCPSpec's sentence "an MCP undo writes back only while the row still reads the act's value; otherwise it is quiet and retires its entry" stays true of the metadata acts and gains the text restore as its own case (R-1236-5).
- **28, VX-1248.** MCPSpec gains one line: an unknown tool name is answered as a tool result marked as an error (`MCPReadTools.call`; R-1236-11). Say what the door does. Make no claim about what the outside MCP specification lists: that side is "as reported" and is not traced here.
- **29–32, VX-1239.** A-15 (§2's endpoints against §5's four calls of a quiet round: read `Sync/` for the calls a round makes and name them as §5 does), A-16 (§3: the file on disk is encrypted with SQLCipher; rows inside the open database are plain until the wire seam seals them), A-17 (§3's local-only list gains `protection_record` and the MCP grants family; read `SyncSchema.localOnlyTables`), A-18 (§7's "move/move race": **the test is "as reported" — read `placementRaceConvergesToTheHigherSeq` and `moveBlock` first**; then name the race for what makes it, two placements of one released block).
- **33, VX-1247 with A-19 — ONE commit naming VX-1247 and VX-1239.** §1 stops resting hand-rolled sync on "mobile's surface is deliberately narrow"; §7 stops saying "structural editing is desktop-only by product design". §7 states the duplication as what happens today when two devices divide the same block, corrected to what the pinned test shows (**"as reported": read `SyncConvergenceTests.concurrentDivideOfTheSameBlockConvergesToDocumentedDuplication` first**: an everyday one-take divide keeps the original as each device's first half, so three paragraphs, and the two first halves meet as a text race, one becoming a conflict take; a divide that mints both halves gives the B₁C₁B₂C₂ reading), and points at VX-1281 for what is done about it. Check the phone's structural doors exist (`MobileStructural.swift`) before you write.
- **34, VX-1246.** §6's metadata row says what is built: the server's row wins whole; the device's change is dropped, except a local delete mark and the daily Journal's delete mark; the fix is VX-1279. Read `Sync/Merge.swift` first.

- **7a, a rider on VX-1192 found by batch 1A (the same OperationContracts entry, "Structural undo and redo", which batch 1A rewrote).** Its last list still reads "Excluded: typing (…), commits, locks, tag applications." That holds for her own doors only: batch 1A's trace found that every MCP-door write registers one client-named entry (`lock_take`, the tag tools, comments, labels, renames — `Operations+MCPNoteEdits.swift`, `Operations+MCPWrites.swift`, `UndoStack`'s header), and that the entry's list of covered operations omits `reorderTake` and `archiveBlock`, which register. Trace both yourself (read the registration sites; say what you read). Then make the entry true in place, in as few words as it takes: the exclusions are her doors', the wire's writes each take one client-named entry (pointer `notes/MCPSpec.md`), and the covered list names the two omitted operations if your trace confirms they register. AppSpec §9's one line needs no change unless it says something your trace falsifies. One commit, `Part of VX-1192`.

**If a trace disagrees with the intake:** leave the sentence, mark the row LEFT, and write what you found.

**Commits:** one per item, except 26 (one commit, three tickets) and 33 (one commit, two tickets). Push after each. Flip your LIVE STATUS lines and the ledger rows in the same commit.

**When you finish:** run `Tools/canon-size`; write the changed-sentence table (file and section · before · after · what it rests on) under your LIVE STATUS; list anything LEFT or YIELDED. Then stop.

## BATCH 1C — BRIEF: the skills, CLAUDE.md, the walker README; the facts for her two drafts (PR 1, branch `vx-1202-docs-pass`)

**Read first, in full:** CLAUDE.md; this file's WHAT GOVERNS THIS RUN, THE LEDGER rows 35–42, ENVIRONMENT TRAPS and this brief; the three skill files (`.claude/skills/stage-coordinator/SKILL.md`, `.claude/skills/architect-phase/SKILL.md`, `.claude/skills/run-phase/SKILL.md`); `notes/handoffs/coordinator-2026-12-03-handoff.md`; in `notes/plans/vx-1233-dec-5-sitting.md` the entries R-1233-24 and THE TEST HARNESS items 2 and 5–7; `Tools/WalkKit/README.md`; `notes/plans/vx-1166-execution-plan.md`'s "THE CLOSING WIRE WALK — passes 3 and 4"; `notes/SessionResiliencyProtocol.md` (the implementer rules).

**What you change:** the three skill files, `CLAUDE.md`, `Tools/WalkKit/README.md`, one new file `notes/plans/vx-1202/drafts-facts.md`, and your LIVE STATUS section in this file. Nothing else. No code, no script, no test.

**The items:**

- **35, VX-1235 — the gate rule, as she ruled it (R-1233-24).** The four lines land in the stage-coordinator skill, architect-phase and run-phase, in the words put to her and agreed: (1) a failure is a known flake only if the test is on a short written list with an open ticket and passes alone right after — anything else is a red gate; (2) it is never called green — the gate line quotes the run's own result and says "passed with one named flake: X", and the sighting goes on the flake's ticket that day; (3) no pass when the run's own changes touch the code that test covers — a short written trace of why it is unrelated, or one more whole run; (4) twice in a row and it stops being a flake — the next merge waits until it is traced or fixed, unless she says go. One home states the four lines whole; the other two skills carry them whole too (a session loads one skill, never its siblings). Her call on the Dec 3 coordinator's reading of VX-982's gate stands as an outcome and is not a precedent: write no line that makes it one.
- **36, VX-1235 — the Dec 3 window's lessons, in the stage-coordinator skill:** the quiet period holds until a gate's LAST timing-sensitive leg ends, not at the Mac leg's end when a phone leg follows; `-only-testing` silently drops a nested suite, so name the parent and count names against suites executed; a merge check diffs from the merge's second parent, never the merge commit itself against main; a quiet order reaches an orchestrator, not the helpers it already spawned. Read the coordinator's handoff for each lesson's facts; write each as a rule in the skill's own voice, where the skill already speaks of that step.
- **37, VX-1268 — three rules, as the ticket words them.** (a) A failing run's log outlives the closeout: a red's log lines (or the log) are kept until the failure's ticket closes. This amends the phase skills' closeout sentence that all run evidence is deleted once the PR merges: change that sentence in place in both phase skills, so the delete-everything rule carries its one exception. (b) A recurring failure keeps an open ticket: a sighting reopens the ticket or mints its successor the same day. (c) A handoff and a gate line quote the run's own result line. (b) and (c) land in both phase skills where they speak of gates, closeouts and handoffs, in the stage-coordinator skill where it speaks of the gate line, and in CLAUDE.md as one short line each, in place, under the section each belongs to (the closeout ritual for (c); "Keeping small tickets moving" or Testing for (b)) — CLAUDE.md is loaded canon: no dates, no narrative, one pointer at most (`notes/plans/vx-1233-dec-5-sitting.md`). The two sections the phase skills mark "IDENTICAL in both phase skills" stay identical: if you touch one, touch its twin the same way.
- **38, VX-1193.** `Tools/WalkKit/README.md` gains the six walker facts from the VX-1166 closing wire walk, in the README's own form: the quiet receipt fades in about 6 s (⌥⌘O is its twin after the fade); `vis-ax … press` exits 2 even when the press lands; a whole-tree accessibility poll a few times a second can starve queued key events — poll the focused element only; synthetic typing into the full-document editor can arrive late, while a paste lands at once and is the reliable way to stage pending text; `keys.sh` returns when keys are posted, not consumed; `read_note` with ids is a cheap state witness. Check each against the run record's wording before you write it. This is the only file under `Tools/` you touch.
- **40 — the facts for her two drafts (you gather; the orchestrator writes the drafts; nothing of VX-1253 or VX-1254 lands).** Write `notes/plans/vx-1202/drafts-facts.md`:
  - *VX-1253.* Quote, with file and symbol, every string in the repo that tells a person or an AI client that commits stay, or how long quiet commits are kept: `MCPSession.instructions`, the tool descriptions in `MCPToolCatalog.swift` that say "commits stay", the Settings line ("Old quiet commits: Tidy them after 90 days (recommended)") and its help line, the field guide's passages that explain commits and quiet commits (the tutorial sources under `App/Variorum/Shared/`), the guide's MCP chapter. For each: what it says today, who reads it, and which tests pin its words (name the test and the assertion). Then list every place in the app where a person learns what a commit or a quiet commit is, whether or not it mentions the 90 days. State the rule itself from `Domain/SavepointPruning.swift` and its caller, exactly. Offer no wording and choose no place.
  - *VX-1254.* Quote `notes/mcp-invisibility-residuals.md`'s sentences that say an AI cannot count a hidden note, and QUESTIONS #218's ruling text on the capped book (search the heading in `notes/QUESTIONS.md`; quote, do not paraphrase). Trace the code: where a capped book's note limit crosses the wire and where the at-capacity refusal counts hidden members. Offer no wording.

**Commits:** one per item (35 and 36 may share one; 37 is one). Push after each. Flip your LIVE STATUS lines and the ledger rows in the same commit.

**When you finish:** write the changed-passage table (file · before · after) for 35–38 under your LIVE STATUS, and run `Tools/canon-size` (CLAUDE.md is in the loaded set). Then stop.

## PR 2 — THE COMMENT PASS AND THE CASTLE WORDING (branch `vx-1202-comment-pass`, cut from main after PR 1 merges)

### THE NO-BEHAVIOUR RULE (binding on every PR 2 batch)

PR 2 changes comments. It changes no executable token, with exactly three named exceptions, each a string a person reads: the Castle lifecycle fixture and its prose (batch 2C), the restore runbook's app copy (batch 2C), and nothing else. The orchestrator proves it per batch: every changed Swift file, with comments stripped, must be byte-identical before and after, except the files a batch's brief names as string edits. An implementer who finds that a comment cannot be made true without changing code leaves the comment, and reports it.

### THE COMMENT RULE, AS THIS PASS APPLIES IT (CLAUDE.md "Comments in code" is the text)

- A comment states what is true NOW and why it must stay so, plus at most one pointer. Correct in place; never append an amendment under a superseded sentence.
- OUT, wherever a comment is touched: dates; her verbatim words; ladder, round, batch, unit and run ids ("VX-771 batch 1 —", "the VX-809 run, batch 2", "U3", "round 2's F-4"); tombstones for deleted code; status words (PROVISIONAL, RATIFIED, pending, shipped — cite the number, status lives in QUESTIONS); counts and caller inventories no pin derives; line-number pointers; cross-platform absence claims without a named pin; future tense about plans.
- The one pointer: a ruling id, a QUESTIONS number or a `notes/` path where the comment has one; a ticket id (VX-n, VM-n) where that is the comment's only anchor. Follow the form the VX-1141 pass left in `Sources/VariorumCore/Operations/` (read three of its files before you start, to see it).
- ALWAYS KEPT, never stripped: a test's ORACLE explanation (why this assertion proves the rule, what red looks like, why a fixture is shaped as it is) and any measured mechanism doc. Take the forbidden markers out of such a comment and keep its substance. When in doubt, a line STAYS.
- This is not a rewrite: a comment that carries none of the forbidden content is left exactly as it is, unless the code beside it falsifies it (then it is corrected in place, and listed in your record).
- Every corrected sentence is re-read against the code beside it at edit time. A claim you cannot confirm is not "fixed" by guess: leave it and list it.
- Doc comments that are part of a published string (a tool description, `MCPSession.instructions`, any string literal) are NOT comments: do not touch a string literal anywhere.

### BATCH 2A — BRIEF: the MCP comment pass (VX-1184), in four sessions

One fresh implementer per session, in order; each session's file set is disjoint:

- **2A-1:** `Sources/VariorumMCP/` — every Swift file. Includes ledger row 44: the stale claim in `MCPSession.swift` that is the twin of A-22 (a lock stops the server and the client stays disconnected; since VX-818 a lock ends no connection — the door answers every call while locked with one flat sentence and resumes the same connections at the unlock). Read `notes/MCPSpec.md` in full first.
- **2A-2:** `Tests/VariorumMCPTests/` — the first half of its Swift files in `git ls-files` order (the brief message names the last file of the half).
- **2A-3:** `Tests/VariorumMCPTests/` — the second half.
- **2A-4:** the app's `MCP*` test suites — `git ls-files 'App/Variorum/VariorumTests/*MCP*'`. These are hosted test targets, which the harness run owns: comment-only edits, and any file the harness branch has changed is skipped and listed (the fence check, per file, before the first edit and again before your last commit).

**Read first, in full:** CLAUDE.md (the comment rule above all); this file's WHAT GOVERNS THIS RUN, THE NO-BEHAVIOUR RULE, THE COMMENT RULE AS THIS PASS APPLIES IT, ENVIRONMENT TRAPS and this brief; `notes/MCPSpec.md` in full (the door's contract: a corrected comment must agree with it); `notes/SessionResiliencyProtocol.md` (the implementer rules).

**How to work a file.** Find its marker-carrying comments (a grep for batch, round, ladder, run, unit ids, dates, PROVISIONAL/RATIFIED, quotes of hers is the map; read every comment in the file all the same, since a marker has many spellings). Correct each in place. File headers become present purpose: what the file is, its pieces, its invariants, one pointer — ten lines or fewer, unless the header is a mechanism or oracle doc, which keeps its substance. Then prove the file to yourself: with comments stripped it must be byte-identical to its state before your edit (the orchestrator runs the same check; `swift build` and the file's own tests are the second proof).

**Commits:** per coherent group of files (a folder, or about ten files), each pushed. LIVE STATUS names the files done and the files left, so a successor can finish from the record alone.

**Verification before you stop:** `swift build`; for 2A-1 to 2A-3 the MCP package tests (`swift test --filter VariorumMCPTests`), result line quoted in your record; for 2A-4 `xcodebuild build-for-testing` from `App/Variorum/` (no hosted run: the orchestrator asks the coordinator for the stage and runs the MCP suites at the PR's gate). Record the count of comment lines changed and removed, and every comment you left because you could not confirm it.

### BATCH 2B — BRIEF: thirteen stale comments (VX-1240) and `Operations+TakeEdits.swift` (VX-1195)

**Read first, in full:** CLAUDE.md; this file's WHAT GOVERNS THIS RUN, THE NO-BEHAVIOUR RULE, THE COMMENT RULE AS THIS PASS APPLIES IT, ENVIRONMENT TRAPS and this brief; the intake's section A "Comments (VX-1240)" table; and, because three sites sit on guarded seams, each seam's spec IN FULL before you touch its file: `notes/SyncSpec.md` (A-29, `Sync/SyncEncryption.swift`), `notes/CastleRules.md` (A-28, the custody files under `Protection/`; A-33, `ProtectionCopy.swift`), `notes/TEXTKIT2_NOTES.md` (A-25 `BlockRangeIndex`, A-26 `CrossBlockCompound`, both on the editor seam).

**The items (ledger rows 45, 46, 55 and 56).** A-20 to A-31 and A-33 as the intake states each: where, what it says, what is true. Correct each comment in place to what is true now. **A-27 and A-31 are "as reported": trace first** (A-27: where GRDB runs a tracked observation's fetch — read `AppDatabase.observe` and the VX-647 fix record under `notes/plans/fixes/`; A-31: the attribution comes out under the comment rule whatever the record says, since attributions are not code comments' business — say in your record what the use-report record shows). If a trace disagrees with the intake, leave the comment and list it. A-22 is the comment in `Domain/MCPConnectionEnd.swift`; its twin in `MCPSession.swift` was batch 2A-1's. A-24 is a comment-only edit in a hosted test file (`NoLiteralColourTests.swift`): the fence check applies; the line-number pointer becomes a symbol name. A-28 covers `VaultModel.swift` (the header and `rowKey`'s doc) and `Leaves.swift`: what is true is that nothing stored with a row names its key — `SyncEncryption.decryptFromWire` tries the current sync key, then each earlier one in sorted order, and only the right one authenticates; read that function first. VX-1195's comment half: `Sources/VariorumCore/Operations/Operations+TakeEdits.swift`'s comments drop their dates, phase and batch ids and the description of a retired road; what they say is checked against OperationContracts' `editTakesAtomically` entry. Two riders found by batch 1A, each traced before it is edited: row 55, `App/Variorum/Shared/BookStateCopy.swift`'s doc comment on the Finished confirm quotes the old words ("N waiting at the door will be dismissed") while the string says "at Arrivals"; row 56, `NoLiteralColourTests.swift`'s doc comment lists `SharedPageStyle` among the allowed files, and the allow-list holds no such file (comment-only, the fence check applies).

**The `Sync/`-custody slot:** the orchestrator asks the coordinator for it before this batch starts; do not start until the orchestrator's message says the slot is held.

**Commits:** one per item or per file. **Verification:** `swift build`; `swift test --filter` for the suites that exercise each changed source file (name them in your record; at least the Sync, Protection, Operations and Domain suites touched), result lines quoted; `xcodebuild build-for-testing` for the app-side files.

### BATCH 2C — BRIEF: the Castle wording whole (VX-1251, VX-485) and the restore runbook (VX-949)

**Read first, in full:** CLAUDE.md; this file's HER ANSWERS AT THE KICKOFF, WHAT GOVERNS THIS RUN, THE NO-BEHAVIOUR RULE, ENVIRONMENT TRAPS and this brief; `notes/CastleRules.md` IN FULL; the intake's section C and its SITTING RECORD entries R-1236-16, -17, -19, -21, -22; the Lifecycle folder under `Tests/VariorumCoreTests/Protection/Scenario/Lifecycle/` (the fixture, the prose, the page, the checks, the walk and the two test files).

**The Castle rules and the walk are frozen: you change sentences that describe protection, never how it works, and only these sentences.**

- **Row 47, rule 8 (R-1236-21):** in `notes/CastleRules.md`, "(this Mac's login keychain: your login password or Touch ID)" becomes "(this Mac's own keychain: your login password or Touch ID)". Trace first: `Shared/KeychainCustody.swift` saves the on-device copy with `kSecUseDataProtectionKeychain`.
- **Row 48, the ledger line (R-1236-17):** in CastleRules' "Considered and not pursued", "the app detects and refuses, never repairs" becomes "the app detects and says so, never repairs" (rule 21's own behaviour).
- CastleRules' status header keeps its own convention (each amendment named with its date and ruling): add one clause for these two, pointing at `notes/plans/vx-1236-course-findings-intake.md` (R-1236-17, R-1236-21).
- **Row 49, the walk's stage 1 (R-1236-22), her wording, exact:** "A random key is made. The key file is written beside the library, with the key locked under its twelve words and under a key Variorum keeps in your iCloud Keychain. A copy of the library's key is also saved in this Mac's own keychain, so most days the library opens without typing." Keep the fixture's existing markup conventions (the bold on "twelve words" as the sentence has it today, the rule citations the sentence already carries) and say in your record exactly how you carried them.
- **Row 50, the walk's stage 11 (R-1236-19), her wording, exact:** "The library and its key file move with you. What may not move is what lets Variorum open the library without typing: the key it keeps in your iCloud Keychain, and the copy of the library's key it keeps in the old Mac's own keychain. Whether either arrives is Apple's behaviour, so Variorum cannot guarantee an outcome [25]. In Standard, if either one is there, the first open uses it and saves the other again; if neither is, it asks for your passphrase or your twelve words first [8]. In Castle nothing is kept in iCloud Keychain, and Variorum never saves a Touch ID copy by itself: the new Mac asks for your passphrase or words at every open until you turn Touch ID on again in Settings [9]." It replaces the stage's "What happens" sentences from "This Mac's keychain items may or may not arrive" through "the same way"; the stage's last sentence (nothing is taken over; the device ID) stays. **Before it lands, check its Standard half** ("if either one is there, the first open uses it and saves the other again; if neither is, it asks … first") against the fixture's own scenario and the code (`Assess` and the open path): if the scenario and the code do not bear it out, leave stage 11 as it is and report exactly what you found.
- **The pinned quotes.** The fixture carries quotes of the old sentences beside the facts the scenario asserts (stage 1's "…and under this Mac's quiet roads.", stage 11's "If the quiet roads didn't survive the move…" and "Castle re-arms Touch ID on the new hardware the same way."). Each quote must become the matching words of her new sentence, bound to a fact the scenario really asserts. Where her new sentence states something the scenario does not walk (for example that the new Mac asks at every open until Touch ID is turned on again), read how `LifecycleChecks` and `LifecycleWalk` bind a quote to a fact, and bind the new quote to the nearest fact the walk truly proves; if no fact proves it, say so in your record and bind nothing false: a quote without a proving fact is listed for the orchestrator, never invented. You may not weaken or delete an assertion to make a sentence fit.
- **Row 51, rule 8's old words in three more places:** the walk's roads table in `LifecycleProse.swift` ("This Mac's login keychain: your login password or Touch ID [8]" becomes "This Mac's own keychain: your login password or Touch ID [8]"), the comment in `LifecycleFixture.swift` that says "this Mac's login keychain", and the comment in `Assess.swift` that quotes rule 8.
- **Row 52, the never-list line (VX-485; R-1202-2), exact:** "Recovery of a library whose every key-file copy and every backup are gone, unless it syncs: the account's passphrase or twelve words recover a synced library from the account [27]".
- **Row 53:** regenerate `notes/plans/vx-266/castle-lifecycle.html` by the road `LifecyclePageTests.swift`'s header gives (never hand-edit the page), then run the whole Protection suite under `Tests/VariorumCoreTests` (`swift test --filter` on its suites; quote the result lines) and `swift build`.
- **Row 54, the restore runbook's §7 (VX-949; R-1202-1).** The runbook is `notes/DataSafetyRunbook.md` and the app's own copy in `App/Variorum/Variorum/Features/Settings/DataSafetyCopy.swift`; `DataSafetyRunbookTests` fails when they differ. Find the field guide's compromise-recovery recipe (the protection chapter; VX-916 landed it — `notes/plans/fixes/vx-915-recents-sweep.md` BATCH 4 names where). Where §7 advises Replace All Keys for a case the recipe ends in Use Castle, rewrite §7's steps USING ONLY SENTENCES THE GUIDE'S RECIPE ALREADY HAS (her ruling R-1202-1), in both files identically. If the recipe's sentences do not fit the runbook's case (a different scenario, a step the guide does not word), change nothing and return the mismatch with a draft: it is held for her. The hosted `DataSafetyRunbookTests` run is the orchestrator's to arrange (the stage); you run `xcodebuild build-for-testing` only.

**The custody slot** covers `Assess.swift`: do not start until the orchestrator's message says the slot is held.

**Commits:** rows 47–48 one commit; rows 49–53 one commit (the fixture, the prose, the three places and the regenerated page together, so no commit leaves the page test red); row 54 its own. Each says `Part of VX-1251`, `Part of VX-485` or `Part of VX-949`.

### REVIEW FOCI — PR 2 (written at plan time, before any implementation)

1. Any edit that changed BEHAVIOUR rather than comments: an executable token, a string literal outside the three named exceptions, a test assertion.
2. Any deleted or shortened comment that was load-bearing: a test's oracle explanation, a measured mechanism doc, a guard-order or refusal contract, a coupling warning that names its pin.
3. Any corrected sentence that is still wrong against the code beside it or against its spec (MCPSpec for the door's files; SyncSpec, CastleRules and TEXTKIT2_NOTES for the three seams — read in full before those files are judged).
4. The forbidden content is gone from every comment the pass touched, and nothing forbidden was added.
5. The Castle sentences stand exactly as she worded them (R-1236-19, -21, -22, -17; R-1202-2); every pinned quote is bound to a fact the scenario asserts; no assertion was weakened; the committed page equals the render.
6. The restore runbook's new sentences are the field guide's own; the `notes/` file and the app's copy are identical.
7. No file the harness branch changed was edited.

## REVIEW FOCI — PR 1 (written at plan time, before any implementation)

1. Every sentence the intake's SITTING RECORD quotes as her wording stands in canon character for character (VX-1237's six).
2. No line this PR adds or changes in CLAUDE.md, AppSpec, OverallModel, CoreDescription, SurfaceContracts or OperationContracts carries a date, her words, a tally, a cast or ticket narrative; each has at most one pointer.
3. Each changed contract line is true of the code on this branch: pick the code side of every changed line and read it.
4. No sentence outside the items in THE LEDGER changed (no drive-by rewording, no re-flowed paragraphs).
5. The paired sentences were edited once, and the twins agree with each other (AppSpec §9 against OperationContracts; AppSpec §12 against SurfaceContracts against MCPSpec; SyncSpec §1 against §7).
6. The skills' gate rule reads the same in all three skills and matches R-1233-24; the two "IDENTICAL in both phase skills" sections are still identical.
7. Nothing of VX-1253 or VX-1254 landed; no code, test, script or site file changed; nothing the harness branch changed was edited.

## THE LADDER AND THE CLOSEOUT (the orchestrator's, per PR)

1. After the PR's last batch: the orchestrator checks every changed sentence against its ruling and its trace, line by line.
2. Round 1: a fresh `opus-reviewer` with `notes/REVIEW_PROMPT.md` verbatim. Findings land here before any fix. Each round that finds a new BLOCKER or MAJOR earns the next; hard cap five.
3. Fixes by a fresh implementer; a final round's fixes get the orchestrator's line-by-line check.
4. The closeout, at the merge moment, on latest main: the AppSpecRecord entry and narratives, VX-1256's three correction lines, the run-finals ledger line, `Tools/canon-size`, the master plan (PR 2's merge retires the in-flight row), the handoff. The coordinator `dec5` is asked before the merge, with the tip SHA.
5. After PR 1 merges: VX-1202 is moved back to In Progress on the board; PR 1's members close; `vx-1202-comment-pass` is cut from the new main.

## FOUND BY THE RUN (each ticketed or routed at the closeout; nothing here is built unless a row above says so)

- **MCPSpec's one-take divide clause** ("on a block with one take every form is the plain divide"): batch 1A's trace found that a per-take `whole_on` placement on a one-take block does not reach the plain divide (`plainCut` returns nil); it goes to `divideW`, which refuses `divideSideWouldBeEmpty`. A refusal either way, by a different error. To ticket (Docs, Low).
- **QUESTIONS #63** still reads "Status: open — walk at the checkpoint" though Delete and Replace in Every Take shipped; SurfaceContracts' new line points at it. For her: a status flip in QUESTIONS is hers.
- **VX-1194** ("count whitespace as blank", ruled, not built): the new `takeToBlockBelow` / `takesToBlocks` contract lines say "empty" and "holding text" because that is what the code does today. A note goes on VX-1194 so its run changes the two lines with the code.
- Rows 7a, 55 and 56 above are batch 1A's other findings, taken as riders because each sits in a sentence or file this run already edits.

## HELD FOR HER (bundled for the morning)

- VX-1253: the drafts (`notes/plans/vx-1202/drafts-for-her.md`, written once batch 1C's facts are in).
- VX-1254: the draft of the residuals note (the same file).
- *(Anything LEFT or YIELDED is added here as it happens.)*

## LIVE STATUS

**Orchestrator (2026-12-06):** preflight done; worktree seated; the in-flight row on main (`89cf17ccc`); the coordinator `dec5` told. **Batch 1A is checked line by line against its rulings and traces (her six sentences verified by exact-text match in the two files; the other 33 rows of its table read against the intake and the ticket rulings): accepted.** Three of its findings became riders (rows 7a, 55, 56); the rest are in FOUND BY THE RUN. PR 2's briefs are written above. Batch 1B is next.

| Batch | State |
|---|---|
| 1A — loaded canon and the contracts files | DONE (`271790872` … `16bf3698e`); checked by the orchestrator and accepted (the implementer's section below) |
| 1B — SyncSpec, MCPSpec, the AI-write sentence | IN PROGRESS (the implementer's section below) |
| 1C — skills, CLAUDE.md, the walker README, the drafts' facts | NOT STARTED |
| PR 1 ladder | NOT STARTED |
| 2A — the MCP comment pass, four sessions | NOT STARTED |
| 2B — thirteen comments and `Operations+TakeEdits.swift` | NOT STARTED |
| 2C — the Castle wording whole; the restore runbook | NOT STARTED |
| PR 2 ladder | NOT STARTED |

### Batch 1A — LIVE STATUS (the implementer's)

**Read in full before any edit:** CLAUDE.md and the auto-loaded canon; this file's WHAT GOVERNS THIS RUN, THE LEDGER, ENVIRONMENT TRAPS and BATCH 1A — BRIEF; the intake (`notes/plans/vx-1236-course-findings-intake.md`) whole; `notes/OperationContracts.md` whole; SurfaceContracts' The app, The Library, The note, the book settings sheet and the Library protection line; `notes/SessionResiliencyProtocol.md`'s implementer rules; TEXTKIT2_NOTES' opening and §0–§1. **The fence:** `git diff --name-only origin/main...origin/vx-1260-what-the-gate-sees` lists only `notes/plans/vx-1260-what-the-gate-sees.md`; no `vx-1261-*` branch exists. Nothing of this batch's six files meets the harness run.

| Ledger rows | State |
|---|---|
| 1–6 (VX-1237, her six sentences) | DONE (this commit) — each checked character for character against the intake's quotes by script |
| 7–9 (VX-1192 + VX-1241, the ⌥⌘Z lines) | DONE (the VX-1192 + VX-1241 commit) — the registration sites read are under "Traces" below |
| 10–19 (VX-1238) | DONE (the VX-1238 commit) — A-12 traced first and holds (sixteen presets); traces below |
| 20 (VX-1242) | DONE (the VX-1242 commit) |
| 21 (VX-1243) | DONE (the VX-1243 commit) |
| 22 (VX-1200) | DONE (the VX-1200 commit) |
| 23 (VX-1191) | DONE (the VX-1191 commit) |
| 24 (VX-1195) | DONE (the VX-1195 commit) — the SurfaceContracts half; the file's comments are PR 2 (row 46) |
| 25 (VX-1030) | DONE before this run — all three lines already landed at `65cf22003` (the VX-1033 sitting); verified against the code, no edit |
| `Tools/canon-size` · the changed-sentence table | DONE — `128872  total (harness limit 150000, headroom 21128)` (main read 126,529 before this batch: +2,343, of which her six sentences are about 1,040); the table is at the end of this section, every quote checked by script against `origin/main` and the branch |

**LEFT:** none — the one "as reported" item (A-12) traced and agreed with the intake. **YIELDED:** none — the harness branch touches none of the six files. **Already done before this run:** row 25 (VX-1030), see Traces.

**Found beyond the brief (for the orchestrator to ticket or route; nothing here was changed):**

1. OperationContracts' "Structural undo and redo" still lists "commits, locks, tag applications" as excluded; that holds for her doors only. Every MCP-door write registers one client-named entry — `lock_take`, the tag tools, comments, labels, renames (`Operations+MCPNoteEdits.swift`, `Operations+MCPWrites.swift`; `UndoStack`'s header says so). AppSpec §12's AI-write sentence (batch 1B) carries the wire's rule; the OperationContracts exclusion list does not point at it. The same list also omits `reorderTake` ("Reorder Take") and `archiveBlock` ("Archive Block"), which register; the list reads as examples, so that is minor.
2. MCPSpec's `divide_block` clause says "on a block with one take every form is the plain divide". A per-take `whole_on` placement on a one-take block does not reach the plain divide (`plainCut` returns nil) and goes to `divideW`, which refuses (`divideSideWouldBeEmpty`) where the plain divide would refuse `invalidCut` — a refusal either way, by a different error. MCPSpec is batch 1B's file.
3. `App/Variorum/Shared/BookStateCopy.swift`'s doc comment on the Finished confirm still quotes the old words ("N waiting at the door will be dismissed"); the string itself is right. A stale comment for PR 2.
4. `App/Variorum/VariorumTests/NoLiteralColourTests.swift`'s doc comment numbers `SharedPageStyle` among the allowed files, but `allowed` holds no such file (it sits in `Shared/Theme`, which the walk does not scan). A stale test comment; VX-1240's A-24 edits the same file in PR 2.
5. VX-1194 ("Count whitespace as blank", ruled) is not built: both take→block operations treat only an EMPTY take as blank (`workingText.isEmpty`), so the new OperationContracts entry says "empty". When VX-1194 lands, that entry and AppSpec's "holding text" change with it.
6. QUESTIONS #63 still reads "Status: open — walk at the checkpoint", though the act shipped at 13e's closeout; the new SurfaceContracts line points at it. A QUESTIONS hygiene item for whoever holds that file.

**Traces (what each piece rests on; the changed-sentence table at the end quotes every before and after).**

- **7–9, the registration sites read.** Every `undoStack?.register(` call under `Sources/VariorumCore/Operations/` (87 sites by grep) and the app's `withCompound(` callers. The entries whose inverse restores a buffer (`registerStructuralEntry(… restoringTexts:)`) are the structural ops (divide, extract, Split at Newlines) plus exactly three buffer-writing acts: `editTakesAtomically` (`Operations+TakeEdits.swift`; her Delete in Every Take and Replace in Every Take in `EditorSurfaceController`, and a leg inside the cross-block compound and Make Block), the wire's `edit_take` (`editTakeUnderInsurance`, `Operations+MCPEdits.swift`) and the wire's `restore_commit` (`restoreCommitForClient`, `Operations+MCPNoteEdits.swift`). Her own `restoreCommit` and `autosave` register none. `saveNoteVersion` registers one entry, "Save a Version" (`registerMintedContainerEntry` — the inverse tombstones the copy, `revertMintedContainer`); `restoreNoteVersion` registers none and clears the redo future; `promoteNoteVersion` registers none. `UndoStack.register` is internal, so the app reaches the stack only through these operations and `withCompound`. The wire's other metadata writes (labels, locks, tags, comments …) also register one client-named entry each: batch 1B's sentence, not this one (see "Found beyond the brief").
- **10–19, VX-1238.** A-05: `autosave` writes the `variant` row, then `registerTextChange` updates the placed note's `container` row (`last_touched_at`, churn) — two rows (`Operations+Variant.swift`). A-06: every `CREATE UNIQUE INDEX` on a synced table is partial on `deleted_at` (`Persistence/Migrations.swift`); the bare ones are local-only — `uq_search_doc_src` (`Persistence/SearchIndex.swift`) and the MCP grant family's (`Persistence/MCPGrantSchema.swift`). A-07: the pull applies rows directly (`Sync/SyncEngine.swift`), the repairs write raw `UPDATE`s (`Sync/Repairs.swift`), the purge raw `DELETE`s (`Sync/PurgeFamily.swift`). A-08: `LibraryCatalogModel.Mode` is `list`, `notes` (worded "Cards") and `timeline`, the last drawing `TimelineView`. A-09: `NoLiteralColourTests` allows five whole files (`EditorView`, `ReadPostView`, `PaneSurface` — the canary banners; `VoiceControls`; `DataSafetyPane`) and three forms in one file each (`Color(hue:` in `TakesShared` and `NoteTagChips`, the hashed identity hues; `srgbRed:` in `BlockDecor`, the callout washes' table); `Shared/` outside `Shared/Theme` has no allow-list. A-11: `TakesArticleScroll.resolveEntryLandingAgainstTheMemory` — a different block ⇒ the landing wins; the same block ⇒ the restore runs and the landing reveals her block only if the restored page does not hold it (R-18l-13). **A-12 (as reported — traced first):** `PalettePreset.all` holds sixteen presets (the fifteen seed builds and the sea-glass), and `.default` (Classic) is "no palette" — `PalettePreset.resolved(.default)` is nil, the voice's own colours byte-identical; the picker (`PaletteCopy.Group`) shows those sixteen, Classic and Your own. The trace agrees with the intake: "seventeen presets" counted Classic, which no preset backs and the derivation never touches, so the line reads "sixteen presets" and its own later clause keeps naming Classic. A-13: `Domain/SavepointPruning.prunable` (quiet rows only, the newest ten kept, older than 90 days pruned) consulted per take by `PurgeJanitor.prunableSavepoints` under `Queries.historyPruning == .standard`, minting through `requestPurge` (which refuses a manual savepoint, `deliberateSavepointNeverPruned`); `LocalPurge` prunes by the same brain; the Settings words are `HistoryPruningCopy`. A-14: CLAUDE.md, Environment (macOS 27.0.1 / Xcode 27.1; deployment target macOS 26); `EditorTextView` is the note's one TK2 text view. A-34: `intakeAfterTagging` consults a living book only for an applied tag under a tag its rule names; `removeTag` fires no intake (`Operations+Intake.swift`, `Operations+Tag.swift`); a gathering assembles at read.
- **20, VX-1242.** `poolDragCopy` mints the copy with `name: source.name` beside `presentation` and copies the live comments (`Operations+Pool.swift`, the S4-27e comment at the mint). No other "never `name`" sentence stands in AppSpec, SurfaceContracts, OverallModel or MCPSpec (grep).
- **21, VX-1243.** `branchVariant` places the new take at `FractionalIndex.between(source.fanPosition, next)` — between its source and the take after it; `newBlankVariant` at `between(MAX(fan_position), nil)` with a nil parent; `bringBackCommitAsTake` at the fan's end (`Operations+Variant.swift`). OperationContracts' "**newBlankVariant(block)** is the same with empty text" would now have claimed a parent and a place beside the source, so it says what the code does; AppSpec's blank-take clause gains "at the fan's end".
- **22, VX-1200.** Derived from `Operations+TakeStructure.swift` whole and `TakeStructureTests` (its two suites' test names are the contract's clauses): `placedContext` (`blockNotFound`, `blockNotPlaced`, `lockedPost`), `convertibleTake` (`variantNotFound`, `archivedVariant`), the empty-take guard (`emptyTakeCannotBecomeABlock`), `ensureNotLastActive` (`lastActiveVariant`), `noConvertibleTakes`; `mintBlock` at `.after(…)` with the source's presentation and the take's label, `insertLineageEdge(originOp: "manual")`, `copyLiveComments`, `archiveTakeRow` (the default reassigned, the chosen pointer left), `touchContainer`; `registerTakeConversions` → `registerStructuralEntry(minting:archivingTakes:)` under "Move Take into a Block" / "Turn Takes into Blocks". Doors: `CapabilityRegistry` (⌥⌘⏎, ⇧⌥⌘⏎; menu bar and context menu — the Block menu in `EditorCommands`, the take card menu in `TakesShared`), the phone's `MobileTakesBrowser`; the wire's `takeToBlockForClient` / `takesToBlocksForClient` through `registeringUndo(as:)`. Placed in "The split taxonomy" after `mergeCeremony` in both files, beside the other block-minting structural acts; AppSpec §9's conventions paragraph already stamps both as touch-without-churn, which the entry repeats.
- **23, VX-1191.** `Operations.divideBlock` (`Operations+MCPEdits.swift`): when the measured fan has one take and the arrangement yields a cut in it (`plainCut` — any `takes` form, or a per-take `.at` cut on the shown take), it runs `divide(blockID, cut:, guardedBy:)` inside `registeringUndo(as: undoLabel)` — the plain divide, the block keeping its identity as the first half (P-1166-5). The clause follows `renameTag`'s form, the VX id the divide family's other wire clauses cite (VX-159).
- **24, VX-1195.** `EditorSurfaceController.deleteInEveryTake` and `.replaceInEveryTake` (the two doors' whole bodies), `TakesReplacePlan` (`EditorFind.swift` — every occurrence when the gesture covered every one, else unique-or-skip), `TakeSpanMatch.uniqueRange`, and `CapabilityRegistry`'s `.deleteInEveryTake` (`.menuBar`, `.contextMenu`, `.moveAndExecute`, no shortcut) and `.replaceAllInEveryTake` (`.menuBar`, the find family, no shortcut); QUESTIONS #63 (a)–(h). Skip reasons as shipped: Delete "(locked)" and "(no unique match)"; Replace "(archived)", "(locked)", "(no match)", "(appears more than once)". A new bullet in The note, after "Her own doors land her pending typing first".
- **25, VX-1030 — already landed.** `git log -S 'P-849-5' -- notes/SurfaceContracts.md` finds `65cf22003` ("VX-1033 sitting: VX-1030's three SurfaceContracts lines corrected as ruled"), an ancestor of this branch: the Finished confirm already reads "N waiting at Arrivals will be dismissed." (`BookStateCopy` — `"\(count) waiting at \(ArrivalsCopy.word) will be dismissed."`, `ArrivalsCopy.word` = "Arrivals"), and neither the Takes bullet's "(QUESTIONS #274; VX-849)" nor the protection line's "(… — QUESTIONS #274; VX-443)" carries PROVISIONAL or a P-849 number any longer (QUESTIONS #274 addendum 2 ratified P-849-4 and P-849-5). Nothing to change; the ticket can close with the run. One stale code comment seen on the way: `BookStateCopy.swift` still quotes the old words ("N waiting at the door will be dismissed") in its doc line — PR 2's ground, listed below.

**The changed-sentence table** (file and section · before · after · what it rests on). "…" marks unchanged text left out; every quote is exact.

| File and section | Before | After | Rests on |
|---|---|---|---|
| OverallModel §4, I3 (ledger 4) | The same block can show version A in one reading and version B in another. | The note's choice is stored on its pointer to the block, so another place can keep a different choice for the same block without changing the note: a lens does. A book always shows the note's own choice; a book that needs different words gets its own copy of the note. | R-1236-26, her wording exact; `lens_choice` is the one stored per-place choice, `reading_post` has no take column |
| OverallModel §4, I4 (ledger 1) | **I4 — Internal newlines are content, not structure.** Pressing return edits a block's text; it is not a split. Block boundaries change only via the explicit structural operations. Different variants of one block may have different internal paragraph structure. | **I4 — A newline inside a block is content, not structure.** A newline in a block's text never turns into a block boundary; boundaries change only through the explicit structural operations. On the Mac the Return key is one of those while the segmentation chip is on (it divides the block at the caret, or makes a new block), and ⇧⏎ types the newline that stays inside the block. Different variants of one block may have different internal paragraph structure. | R-1236-24, her wording exact; `TypedReturn.act` (AppSpec §7's Return paragraph) |
| OverallModel §4, I5 (ledger 3) | **I5 — Commits are append-only per variant.** | **I5 — Commits are append-only per variant.** Nothing edits a commit's text, and going back to an earlier commit never drops the later ones. Old quiet commits are tidied: by default, once a take's quiet commits are older than 90 days, only its newest ten are kept. A commit made with ⌘S is never tidied. | R-1236-25, her wording exact; `Domain/SavepointPruning` |
| OverallModel §7, the last sentence (ledger 2) | Once a block exists, Enter inside it is pure content forever — crystallization never touches existing blocks, so I4 holds unconditionally. | Once a block exists, a newline inside it is content forever — crystallization never touches existing blocks, so I4 holds unconditionally. | R-1236-24's §7 clause, exact |
| CoreDescription, pillar 3 (ledger 5) | the default wing **Home** is undeletable and holds quick notes, the daily Journal book, and the tutorial. | the default wing **Home** is undeletable and is where quick notes, the daily Journal book, and the tutorial start; the Journal can be moved to another wing, and a quick note can be sent to one. | R-1236-23, her wording exact; `QuickNoteView.landingWingID` (VX-841), the Journal's wing move (VX-435) |
| CoreDescription, pillar 7 (ledger 6) | **Sane sorting.** Sort by when 80%+ of something was edited. Fixing one typo must never reshuffle the library. | **Sane sorting.** The Library sorts by last edited by default, so it shows what changed most recently. Sorting by last major edit is an option available in the library view. | R-1236-18, her wording exact |
| OverallModel §3, the insurance list (ledger 8) | and the MCP door's `edit_take` bracket (before/after savepoints; AppSpec §9, `notes/MCPSpec.md`). | and the MCP door's `edit_take` and `restore_commit` brackets (before/after savepoints; AppSpec §9, `notes/MCPSpec.md`). | `restoreCommitForClient` brackets the restore with "before/after ‹client›'s restore" quiet commits (`Operations+MCPNoteEdits.swift`) |
| OverallModel §3, structural undo (ledger 7) | **Structural undo — and structural REDO** (both session-scoped and in-memory) cover structural operations only — inverses are cheap pointer restores … | **Structural undo — and structural REDO** (both session-scoped and in-memory) cover structural operations — inverses are cheap pointer restores … (any new structural act clears the redo future). Three acts that rewrite takes' text take one entry each too, their undo putting the replaced text back: Delete and Replace All in Every Take (`editTakesAtomically`) and the MCP door's `edit_take` and `restore_commit`. [the next sentence, "Command-Z inside a buffer is ordinary text undo; the two stacks never interleave.", unchanged] | the three `registerStructuralEntry(… restoringTexts:)` sites outside the structural ops (Traces, 7–9); her ruling "Fix all three, OverallModel too" (the VX-1166 handoff) |
| AppSpec §9, Structural undo and redo (ledger 7) | are session-scoped and in-memory and cover structural operations only; each registration carries … | are session-scoped and in-memory and cover structural operations plus three buffer-writing acts, one entry each (`editTakesAtomically` and the wire's `edit_take` and `restore_commit`); ⌘Z stays text undo and the two stacks never interleave; each registration carries … | as above |
| OperationContracts, Structural undo and redo (ledger 7) | are session-scoped and in-memory and cover structural operations only: divide in all forms, … the conversions and the composites below. | are session-scoped and in-memory and cover structural operations: divide in all forms, … the conversions and the composites below. Three buffer-writing acts register one entry each too, whose inverse puts back the texts the act replaced: `editTakesAtomically` (above) and the wire's `edit_take` and `restore_commit` (`notes/MCPSpec.md`). | as above |
| OperationContracts, Structural undo and redo, the exclusions (ledger 7) | Excluded: text editing (⌘Z stays NSTextView's), commits, locks, tag applications. | Excluded: typing (⌘Z stays NSTextView's; the two stacks never interleave), commits, locks, tag applications. | "text editing" would now contradict the three acts the entry names; typing in a buffer registers nothing (`autosave`) |
| AppSpec §9, the versions line (ledger 9) | a version's one home is Note ▸ Versions; no undo entry (PROVISIONAL #229). | a version's one home is Note ▸ Versions; Save a Version is one ⌥⌘Z entry, and restore and promote register none (R-1236-6; PROVISIONAL #229). | R-1236-6; `saveNoteVersion` → `registerMintedContainerEntry(label: "Save a Version")`; `restoreNoteVersion` and `promoteNoteVersion` register none |
| OperationContracts, the versions entry (ledger 9) | No undo entry; mobile-visible through the shared operation (PROVISIONAL #229). | `saveNoteVersion` is one ⌥⌘Z entry, "Save a Version", whose undo tombstones the copy; `restoreNoteVersion` and `promoteNoteVersion` register none (R-1236-6); mobile-visible through the shared operation (PROVISIONAL #229). | as above; `revertMintedContainer` tombstones the minted container |
| AppSpec §4, Storage (ledger 10, A-05) | tiny writes (an edit writes one `variant` row) | tiny writes (an edit writes its `variant` row and stamps its note's `container` row) | `autosave` → `registerTextChange` (`Operations+Variant.swift`) |
| AppSpec §6, uniqueness (ledger 11, A-06) | Every uniqueness rule is a partial unique index `… WHERE deleted_at IS NULL`, … | Every uniqueness rule on a synced table is a partial unique index `… WHERE deleted_at IS NULL`, … | `uq_search_doc_src` (`SearchIndex.swift`) and the MCP grant indexes (`MCPGrantSchema.swift`) are bare and local-only; every synced one is partial (`Migrations.swift`) |
| AppSpec §9, the opening (ledger 12, A-07) | Every mutation is one of these operations, one transaction each, through the operations layer. | Every mutation is one of these operations, one transaction each, through the operations layer, except sync's own writes: arriving rows are applied as rows, and the apply-time repairs and the purge write their own SQL (SyncSpec §5, §7). | `Sync/SyncEngine.swift` (the apply), `Sync/Repairs.swift` (raw `UPDATE`s), `Sync/PurgeFamily.swift` (raw `DELETE`s) |
| AppSpec §12, The Library (ledger 13, A-08) | Everything, as List or Cards (Cards always shows notes), … | Everything, as List, Cards or Timeline (Cards always shows notes), … | `LibraryCatalogModel.Mode` — `list`, `notes` ("Cards"), `timeline` |
| AppSpec §12, the closing paragraph (ledger 13, A-08) | … infinite scroll, timeline as a Library view mode, the collapsible block index — are capabilities … | … infinite scroll, the collapsible block index — are capabilities … | the Timeline is built (`TimelineView`) |
| SurfaceContracts, The Library (ledger 13, A-08) | **List and Cards** carry a muted time stamp … | **List, Cards and Timeline** are the Library's modes. List and Cards carry a muted time stamp … | as above |
| SurfaceContracts, the closing paragraph (ledger 13, A-08) | … infinite scroll, timeline as a Library view mode, the collapsible block index — are capabilities … | … infinite scroll, the collapsible block index — are capabilities … | as above (the paragraph is AppSpec §12's twin) |
| AppSpec §12, The app (ledger 14, A-09) | No literal colour exists outside the token layer (pinned). | No literal colour exists outside the token layer but on the pin's named allow-list (pinned). | `NoLiteralColourTests` (`allowed`, `allowedForms`) |
| SurfaceContracts, The app (ledger 14, A-09) | No literal colour exists outside the token layer (pinned). | No literal colour exists outside the token layer but on the pin's named allow-list — the three TextKit 2 canary banners, `VoiceControls`' alarm faces, the Data Safety pane's warnings, the two hashed identity hues and the callout washes' table (pinned). | as above, entry by entry |
| SurfaceContracts, Takes (ledger 15, A-11) | an entry landing outranks the memory when the note's current block changed. | an entry landing outranks the memory when the note's current block changed, and when it has not the remembered page comes back and her block is revealed only if that page does not show it (R-18l-13). | `TakesArticleScroll.resolveEntryLandingAgainstTheMemory` |
| SurfaceContracts, The app (ledger 16, A-12 — as reported, traced first) | A colour palette layers under the voice: seventeen presets plus custom hex … | A colour palette layers under the voice: sixteen presets plus custom hex … | `PalettePreset.all` holds sixteen; `.default` (Classic) has no preset (`resolved(.default)` is nil); the trace agrees with the intake |
| AppSpec §6, `commit_point` (ledger 17, A-13) | … commits become unreachable when their variant is tombstoned and are cleaned up only by the purge design. | … commits become unreachable when their variant is tombstoned and are cleaned up only by the purge design, which also thins a live take's old quiet commits (§9). | `PurgeJanitor.prunableSavepoints` → `requestPurge` |
| AppSpec §9, Blocks, variants, savepoints — NEW line after Quiet auto-commits (ledger 17, A-13) | (none) | **Thinning old quiet commits:** by default the purge road removes a take's quiet commits older than 90 days beyond its newest ten (`Domain/SavepointPruning`); a ⌘S commit is never thinned, and the `history_pruning` setting's "keep every one" thins nothing. | `SavepointPruning.prunable`, `Queries.historyPruning`, `HistoryPruningCopy` ("Keep every one, forever") |
| OperationContracts, Blocks, variants, savepoints — NEW entry after Quiet auto-commits (ledger 17, A-13) | (none) | **Thinning old quiet commits** (`Domain/SavepointPruning`; the purge janitor's pruning pass). Under the synced `history_pruning` setting's default (`standard`), each sweep reads a bounded batch of live takes holding more than ten quiet commits and mints one purge intent for every quiet (`auto`) commit older than 90 days that is not among the take's newest ten (newest by `created_at`, ties by id), skipping rows an intent already names; the commits then leave by the purge road — once every device has seen the deletion on a synced store, at once on one that never synced (`LocalPurge`). A ⌘S (`manual`) commit is never thinned: the rule reads only `auto` rows, and `requestPurge` refuses a manual one (`deliberateSavepointNeverPruned`). `never` ("Keep every one, forever") mints nothing; intents already minted, here or by another device, are honoured in either mode. No undo entry. | `SavepointPruning`, `PurgeJanitor.prunableSavepoints` (the batch query, the intent skip), `LocalPurge`, `requestPurge`'s `deliberateSavepointNeverPruned`, `HistoryPruning`'s doc (intents already minted are honoured) |
| TEXTKIT2_NOTES, the opening (ledger 18, A-14) | architecture (per-block editor, viewport perf invariant, variant/diff highlighting), | architecture (one text view per note, viewport perf invariant, variant/diff highlighting), | `EditorTextView`, the note's one TK2 text view |
| TEXTKIT2_NOTES, Dev context (ledger 18, A-14) | **Dev context (re-baselined 2026-07-06):** development and acceptance are one machine — the author's M3 running Tahoe, building against the macOS 26 SDK (Xcode 26). … TK2 behavior shifts between Tahoe updates, … | **Dev context:** development and acceptance are one machine — the author's M3 on macOS 27.0.1, building with Xcode 27.1 for a macOS 26 deployment target. … TK2 behavior shifts between macOS updates, … | CLAUDE.md, Environment; the stale date left with the stale content, no new date added |
| AppSpec §9, the intake line (ledger 19, A-34) | un-tag and un-star are non-events; tombstone means decided; | un-tag and un-star are non-events, so a rule's "not" is checked when a tag is put on, never when one comes off — taking the excluded tag off brings no note in, and a gathering is the list that changes as tags come off (R-1236-27); tombstone means decided; | R-1236-27; `intakeAfterTagging`, `removeTag` (no intake) |
| OperationContracts, Intake is event-driven (ledger 19, A-34) | un-tag and un-star are non-events; insert-only; | un-tag and un-star are non-events, so a rule's "not" is checked when a tag is put on, never when one comes off — taking the excluded tag off brings no note in, and a gathering is the list that changes as tags come off (R-1236-27); insert-only; | as above |
| OperationContracts, poolDragCopy (ledger 20) | and copies comments and presentation but never `name`. | and copies comments, presentation and `name` (S4-27e). | S4-27e; `Operations+Pool.swift` (`name: source.name`) |
| OperationContracts, setBlockPresentation (ledger 20) | poolDragCopy copies it and the comments but never `name`. | poolDragCopy copies it, the comments and `name` (S4-27e). | as above |
| AppSpec §9, branchVariant (ledger 21) | mints a take inheriting the text at the next fan position; **newBlankVariant(block)** mints an empty one. | mints a take inheriting the text, right after its source in the fan (R-1236-7); **newBlankVariant(block)** mints an empty one at the fan's end. | R-1236-7; `branchVariant` → `between(source.fanPosition, next)`; `newBlankVariant` → `between(MAX, nil)` |
| OperationContracts, branchVariant (ledger 21) | inserts a variant with `parent = fromVariant`, the text copied, at the next fan position. This is the default gesture. **newBlankVariant(block)** is the same with empty text. | inserts a variant with `parent = fromVariant`, the text copied, right after its source in the fan (R-1236-7). This is the default gesture. **newBlankVariant(block)** inserts an empty variant with no parent at the fan's end. | as above (the blank take has a nil parent) |
| AppSpec §9, The split taxonomy — NEW line after mergeCeremony (ledger 22) | (none) | **takeToBlockBelow(block, take) / takesToBlocks(block)** — a take, or every other take holding text, becomes a block of its own below its block, derived_from it; each source take is archived there with its commits, label and lock, the shown take stays, and one undo entry takes it all back. | `Operations+TakeStructure.swift`, `TakeStructureTests` |
| OperationContracts, The split taxonomy — NEW entry after mergeCeremony (ledger 22) | (none) | **takeToBlockBelow(block, take) / takesToBlocks(block)** — a take becomes a block of its own, and the source block survives. `takeToBlockBelow` mints a block directly below the source whose one take carries a copy of the named take's text and label, places it, adds the edge new derived_from source with origin `manual`, and archives the named take on the source block, where it keeps its commits, label and lock (the default moves as `archiveVariant` moves it; a chosen pointer naming it is left to the read-time fallback). `takesToBlocks` does the same, in fan order, for every other active take that holds text, each new block below the one before: the take the slot shows stays, empty takes are skipped and counted, archived takes stay. Each new block inherits the source's presentation and gets copies of its live comments; its take is never born locked, and commits are never copied. Refusals: a dead block (`blockNotFound`), an unplaced one (`blockNotPlaced`) and a sealed note (`lockedPost`); for `takeToBlockBelow`, a take that is not a live take of the block (`variantNotFound`), an archived one (`archivedVariant`), an empty one (`emptyTakeCannotBecomeABlock`) and the block's last active take (`lastActiveVariant`, I10) — a locked take is allowed, as `archiveVariant` allows it; for `takesToBlocks`, a block with no other take holding text (`noConvertibleTakes`). Touch without churn. One undo entry ("Move Take into a Block" · "Turn Takes into Blocks") whose inverse tombstones every minted block and un-archives every source take, its default restored, with an exact-row redo. Doors: Move Take into a Block Below (⌥⌘⏎) and Turn All Takes into Blocks (⇧⌥⌘⏎), on the Block menu and a take card's context menu, and the phone's takes browser. The wire's `take_to_block` wraps either in one client-named undo (`notes/MCPSpec.md`, VX-1049). | `Operations+TakeStructure.swift` whole, `TakeStructureTests`, `CapabilityRegistry`, `EditorCommands`' Block menu, `TakesShared`'s card menu, `MobileTakesBrowser`, `takeToBlockForClient` / `takesToBlocksForClient` |
| OperationContracts, divide (ledger 23) | (none — the entry ended "keep-below is the mirror and the second preset.") | The wire's `divide_block` wraps it in one client-named undo on a one-take block (`notes/MCPSpec.md`, VX-159). | `Operations.divideBlock` → `divide(…)` under `registeringUndo(as:)` when `fan.count <= 1` and `plainCut` gives a cut |
| SurfaceContracts, The note — NEW bullet after "Her own doors land her pending typing first" (ledger 24) | (none) | **Delete in Every Take and Replace All in Every Take** (`editTakesAtomically`; QUESTIONS #63): Delete in Every Take (the Block menu and Write's context menu; from Takes or Lenses it moves to Write and runs there) takes the selected words out of the take each block shows and out of every other active take where they occur exactly once; Replace All in Every Take (Edit ▸ Find, Write only) carries the find bar's replacement into the other takes of the blocks its matches touch — every occurrence when the gesture covered every one in the shown take, else only where the phrase occurs exactly once. Neither has a shortcut. A locked take, one with no match or more than one, and for Replace an archived take, is skipped and named in the receipt; a sealed note, the open tail, a locked shown take, or nothing selected or found refuses in words. Each is one act, undone with ⌥⌘Z, never ⌘Z. | `EditorSurfaceController.deleteInEveryTake` / `.replaceInEveryTake`, `TakesReplacePlan`, `TakeSpanMatch.uniqueRange`, `CapabilityRegistry`, QUESTIONS #63 |

### Batch 1B — LIVE STATUS (the implementer's)

**Read in full before any edit:** CLAUDE.md and the auto-loaded canon; this file's HER KICKOFF, HER ANSWERS AT THE KICKOFF, WHAT GOVERNS THIS RUN, THE LEDGER, ENVIRONMENT TRAPS and BATCH 1B — BRIEF; the intake (`notes/plans/vx-1236-course-findings-intake.md`): FOR A LATER READER, section A (the SyncSpec table among it), section B, the SITTING RECORD (R-1236-5, -8, -9, -10, -11 and the rest); `notes/SyncSpec.md` whole (the lockstep record's one long line read in four parts); `notes/MCPSpec.md` whole (its two long lines read in eight parts); SurfaceContracts' Doors section; `notes/SessionResiliencyProtocol.md`'s implementer rules. **The fence:** `git diff --name-only origin/main...origin/vx-1260-what-the-gate-sees` lists `App/Variorum/VariorumTests/TakesFindBoardTests.swift` and two of its own plan files; no `vx-1261-*` branch exists. None of this batch's files meets the harness run.

| Ledger rows | State |
|---|---|
| 26 (VX-1245 + VX-1238 A-10 + VX-1244, the AI-write sentence) | NOT-STARTED |
| 27 (VX-1244, MCPSpec's undo sentence) | NOT-STARTED |
| 28 (VX-1248, the unknown tool) | NOT-STARTED |
| 29–32 (VX-1239, A-15 … A-18) | NOT-STARTED |
| 33 (VX-1247 + VX-1239 A-19) | NOT-STARTED |
| 34 (VX-1246, §6's metadata row) | NOT-STARTED |
| 7a (VX-1192 rider, the exclusion list) | NOT-STARTED |
| `Tools/canon-size` · the changed-sentence table | NOT-STARTED |
