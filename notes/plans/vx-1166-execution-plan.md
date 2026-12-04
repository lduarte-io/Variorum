# VX-1166 — MCP parity, the structural acts: execution plan and running record

**Ticket: VX-1166 (umbrella under VX-1046) · Branch: `vx-1166-mcp-structural-acts` · Worktree: `~/dev/variorum-vx-1166` · the Pro**

**STATUS: OPEN — /architect-phase, kicked off 2026-12-03. Seven batches built and checked; gates A, B and C green; the ladder closed after round 1 (0 BLOCKER · 0 MAJOR); the closing wire walk GREEN. The merge gate and the closeout remain.**

## FOR A LATER READER

*(Written at the closeout, from the settled facts. Until then the LIVE STATUS table below is the truth.)*

## LIVE STATUS

| Batch | Members | What | State | Tip |
|---|---|---|---|---|
| 1 | VX-1047 · VX-1048 | `extract_block` · `move_span_to_take` (the passage acts) | DONE (the implementer's) — the batch record at this file's end; app-target types owed a staged run, listed there | 190701cec + the record's closing commit |
| 2 | VX-1049 | `take_to_block` (one take, or a block's whole fan) | DONE (the implementer's) — the batch record at this file's end; app-target types owed a staged run, listed there (the same eight as batch 1's) | e25b10d7b + the record's closing commit |
| 3 | VX-159 | `divide_block` grown: the `takes` presets and the per-take `cuts` | DONE (the implementer's) — the batch record at this file's end; app-target types owed a staged run, listed there (the same eight) | b35bd310e + the record's closing commit |
| 4 | VX-159 · VX-1179 | `merge_blocks` grown: `takes` and the hand `pairings`; the second block decided first on every form (VX-1179, seam 3b) | DONE (the implementer's) — the batch record at this file's end; app-target types owed a staged run, listed there (the same eight) | f23934d4e + the record's closing commit |
| 5 | all · rider VX-1176 | the guide's MCP chapter, the canon lines (VX-1176's two phrases among them), the sweep's row-15 accounting, the final comment pass | DONE (the implementer's) — the batch record at this file's end; app-target types owed a staged run, listed there (the eight, plus the guide's whole-book suites) | 50a69c056 + the record's closing commit |
| 6 | rider VX-1177 | `editTakesAtomically`'s contract line in `notes/OperationContracts.md` and AppSpec §9 (docs only) | DONE — checked at seam 6 | 41861b92f |
| 7 | ladder round 1 | F1 (the dead `divideBlock(_:cut:…)` overload deleted, its five test calls moved) · F7 (one comment) | DONE — checked line by line at seam 8 | 07c48e9ec |
| — | — | the closing wire walk · the merge gate · closeout | IN-PROGRESS | — |

Stage windows: `vx1166-gate-a`, `-b` and `-c` RAN GREEN (records below). Owed: the closing wire walk, the merge gate.

## 1. Kickoff (2026-12-03, ~11:15–11:56 MST)

**Her words at launch:** "VX-1166 the stage-coordinator is dec3".

**What the umbrella is** (the ticket, her words quoted there): one of four cut from VX-1046 at her word, 2026-12-03 — "i want you to split 1046 into 4 umbrellas"; her Nov 24 ruling on the parity tickets stands for all four — "agreed, put these into todo though. they are important to get done soon." This cut is the structural editing family, the parity audit's first gap (`notes/plans/vx-981/mcp-parity-audit.md` rows 1–4 and 12).

**Members — the sub-issue listing, read 2026-12-03 (the roster, never the description):** VX-1047 (extract a passage into its own block) · VX-1048 (a passage out of a take into a new take) · VX-1049 (a take, or a block's whole fan, into blocks) · VX-159 (the divide and merge presets). All Medium, Feature, MCP.

**Her kickoff rulings (four dialog picks, 2026-12-03; each was the option listed first):**

- **R-1166-1 — the cast.** Her pick: "Fable first, Opus after". Round 1 of the ladder is a fresh `fable-reviewer`; later rounds are a fresh `opus-reviewer` each. An `opus-implementer` builds every batch, one fresh session per batch. The orchestrator is Fable and never implements.
- **R-1166-2 — riders.** Her pick: "None ride". Offered and not taken: VX-1135 · VX-1071 and VX-1072 · VX-1020; named as also open: VX-930 · VX-875 · VX-131 · VX-161 · VX-316.
- **R-1166-3 — VX-159's wire shape.** Her pick: "Grow the two tools". The shape as shown to her:

  ```
  divide_block
    block_id, second_half_starts_with
    takes: "top" (today) | "bottom" | "both"
    -- or, choosing per take --
    cuts: [
      {take_id, second_half_starts_with}    this take is cut
      {take_id, whole_on: "first"|"second"} rides whole
    ]
    a take not named stays with the original

  merge_blocks
    first_block_id, second_block_id
    takes: "all" (today) | "shown"
    -- or, pairing by hand --
    pairings: [
      {first_take_id, second_take_id,
       join: "newline" (default)|"space"|"none"}
    ]
    carry_take_ids: [...]   ride whole, unjoined
  ```

  The question also said, and so it binds: a call without the new arguments answers exactly as today, and cuts are addressed by quoted words (`second_half_starts_with`, exactly once), never by offsets.
- **R-1166-4 — VX-1047's wire shape.** Her pick: "Name where it starts or ends". The shape as shown to her:

  ```
  extract_block
    block_id
    starts_with: "words..."
       the passage runs from these words
       to the END of the shown take
    -- or --
    ends_with: "...words"
       the passage runs from the START
       through these words

    the quoted words must appear exactly once
  ```

**Standing from earlier sittings:** the edit rung for every act here (the audit's rung rules S and W, accepted at the Nov 24 sitting — `notes/plans/vx-1045-nov-24-sitting.md`); the twelve stated exceptions stay hers (`notes/MCPSpec.md`); Private, Seal and Own stay hers alone.

**The stage coordinator is `dec3`** (announced 11:50; its answer): no `Sync/`-custody slot needed or held by this run; `UndoLabelVocabularyTests.swift` overlaps VX-1162, which merges first — after merging main in, this run re-runs that suite and whatever dec3's trial merge names; the merge gate is the whole Mac target plus a phone leg (Core `Operations/` compiles into VariorumMobile); the closing walk uses this run's Debug `variorum-mcp` shim only, never the configured `variorum` server, with the test client denied at release and the dev store's posture stated in the result line. REQUEST early with minutes; READY only when able to start at once; GO only from dec3.

**Overlap check against the in-flight table:** VX-1162 (`Operations+Deletion`, `ReadingAssembly`, the undo-label tests) · VX-1151 (`Operations+Readings`, `Sync/`) · VX-982 (the registry, `Features/Takes`, the editor seam). This run's files: `Sources/VariorumMCP/`, `Operations+MCPEdits`, `Operations+MCPWrites`, `Operations+Structural`, `Operations+SpanToTake`, `Operations+TakeStructure`, the app's `Features/MCP/`, the guide's MCP chapter. One shared test file (above); no shared source file.

## 2. Binding principles

The 13b constitution, carried byte-verbatim from `.claude/skills/architect-phase/SKILL.md`, binding in this run. The names inside the rules (D3/D4, Stage 0/1, `TakesViewModel`) are their provenance.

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

**How they bear on this run.** P-2: a wire tool either performs the act or delivers the operations layer's real refusal in words. P-7: every new arm lands with its pins, and a call that passes no new argument is pinned byte-unchanged before the tool grows. P-8: complexity lives in the store — each tool is a thin projection of an operation that already exists; no tool re-implements a structural rule. P-1 and P-3 are untouched (no capability declaration and no text surface is expected to change; an implementer that finds one stops and reports).

## 3. The design

### 3a. The laws every new tool and every new form obeys

Each is `notes/MCPSpec.md`'s, read in full by every implementer; the pointers name where the existing code keeps it.

1. **The edit rung, decided twice.** The snapshot decision (`onNote` / `onBlock`, `spendsAfter: false`) speaks the refusal and raises the just-in-time ask. The act then runs with a `WriteGuard` (`guardEdit`) that re-decides inside the operation's OWN write transaction on rows read there, and stamps a once grant it spends in that same transaction. `MCPWriteTools+Edit.swift`'s header is the text.
2. **One client-named undo entry per landed act**, with exact-row redo: `registeringUndo(as: label(.act))` around the operation, as `divideBlock` and `mergeBlocks` do in `Operations+MCPEdits.swift`. An undo writes back only while the rows still read the act's result, else it retires quietly (VX-276).
3. **Her pending typing lands first.** Every act here reads a take's stored text, so every job's `flushesHerEditorFirst` is true.
4. **Hidden is missing.** An id that is unreachable, dead, or not the kind the argument asks answers the ONE not-shared shape, byte for byte. Every answer and every refusal is a pure function of what the client can reach (R-825); each new arm joins the two-store catalog (`Tests/VariorumMCPTests/MCPTwoStoreCatalogArms.swift`).
5. **The published schema is enforced.** `additionalProperties: false`; every argument name classified in `MCPNullIdentifiers` (VX-396) and `MCPNullCharacters` (VX-357 — a quoted locator is a locator, never stored text).
6. **No raw Swift case and no GRDB text on the wire.** Every `OperationError` a new road can reach is worded through the one chain (`MCPWireRefusalCopy.spoken`; her doors' words live in the shared `OpsRefusalTable`), walked by `MCPWireRefusalSweepTests`.
7. **A quoted locator must occur EXACTLY ONCE** in the stored text of the take it addresses, matched byte for byte (`.literal`). None and several each refuse in words, naming which argument and, for several, that more of the text is needed. The offset it gives is re-verified inside the act's transaction against the text it was measured on (the `expectedText` class — a moved buffer refuses as `bufferChangedSinceGesture`, never a cut in a place nobody chose). The cut falls exactly at the locator's edge: no snapping on the wire, as `divide_block` today.
8. **Receipts, Activity and the undo label speak in words** — `MCPWriteReceipt`, `MCPPaneCopy`, `Operations.MCPWriteAct`. Authored sentences are drafted, built, and listed in the batch record for her wording pass.
9. **A structural act answers ids, not digests** (P-VX254-1: `divide_block` and `merge_blocks` answer none). The one exception here is `move_span_to_take`, which rewrites a take's words and so answers `sha256` as `edit_take` does.

### 3b. Tool by tool

**`extract_block` (VX-1047 — her ⌘⇧E; R-1166-4).** Arguments: `block_id` and exactly one of `starts_with` · `ends_with`. The shown take is the block's rendered take. `starts_with`: the passage runs from the locator's first character to the take's end and the new block stands AFTER the source. `ends_with`: the passage runs from the take's start through the locator's last character and the new block stands BEFORE the source. The act is `Operations.extract(_:span:)`, which gains `guardedBy:`; the wire body (`extractBlock`, beside `divideBlock`) carries the measured-take guard `divideBlock` carries. The source block keeps its identity and its whole fan: only the shown take loses the passage, and the answer says how many other takes kept theirs. Refusals in words: both or neither locator; a locator found nowhere or more than once; a passage that is the whole take (nothing would remain — the answer names `move_block`); a cut off a character boundary; the operation's own (a sealed note, a locked shown take). Answer: `note_id`, `block_id` (the source), `new_block_id`, `new_take_id`, `placed` (`"before"` · `"after"`), `other_takes_untouched`. Undo act: a new `MCPWriteAct` case.

**`move_span_to_take` (VX-1048 — her "move the selected words into a new take").** Arguments: `take_id` and `passage`, the exact words to move, which must occur exactly once in the take's stored text (law 7). The act is `Operations.moveSpanToNewTake(from:span:expectedText:)`, which gains `guardedBy:`: the quiet savepoint first, the passage leaves the take exactly as quoted, a new take on the same block holds it (fan's end, never chosen, no label). Refusals in words: the locator's two; a passage that would leave the take blank as stored (see P-1166-2); the operation's own (sealed, locked, archived or dead take). Answer: `note_id`, `block_id`, `take_id`, `sha256` (the source take's text as it now stands), `new_take_id`, `new_take_sha256`, and `savepoint_commit_id` when the savepoint was written (absent when it deduped). Undo act: a new case.

**`take_to_block` (VX-1049 — her ⌥⌘⏎ and ⇧⌥⌘⏎).** Arguments: exactly one of `take_id` (that take becomes the block below its block — `takeToBlockBelow`) · `block_id` (every other take of the block becomes its own block below it, in fan order, the shown take staying — `takesToBlocks`). Both operations gain `guardedBy:`. The source takes are archived on their block with their commits, labels and locks; the new blocks carry the lineage edge. Refusals in words: both or neither argument; the operations' own (a blank take; the block's only take; an archived take; no other take with prose; a sealed note). Answer, one take: `note_id`, `block_id`, `new_block_id`, `new_take_id`, `archived_take_id`. Answer, the fan: `note_id`, `block_id`, `kept_take_id`, `blocks` (each `block_id`, `take_id`, `source_take_id`, in order), `skipped_blank_takes`. Undo act: one new case for each form.

**`divide_block` grown (VX-159; R-1166-3).** Two forms, never both in one call.
- *The preset form:* `second_half_starts_with` (the shown take's cut, as today) and `takes` — `"top"` (the default; a call without `takes` is today's call, byte for byte), `"bottom"` (the shown take is cut and every other take rides whole onto the SECOND block — `KeepOnTopDivide.compose(keepBelow:)`), `"both"` (every other take is copied whole onto both blocks — `divideDuplicating`, which gains `guardedBy:`). On a block with one take every preset is the plain divide.
- *The per-take form:* `cuts`, a list of at least one entry, each naming a live active take of the block once — `{take_id, second_half_starts_with}` (that take is cut where the words begin, the locator read in THAT take's text) or `{take_id, whole_on: "first" | "second"}` (that take rides whole). A take not named stays with the original block, which is preserved whole in lineage. The act is `divideW` (its parking rule expresses `whole_on`; `displayedVariantID` nil keeps the rendered take as each side's anchor). Refusals in words: a mixed or empty form; an entry with both or neither of its two keys; a take named twice; a take that is not a live active take of this block (the not-shared shape where it is unreachable); an empty take named at all; every take riding to one side (`divideSideWouldBeEmpty`); a cut at a take's very start or end written as a cut (the answer names `whole_on`).
- Answer: today's keys unchanged for today's call; each new form adds what it did in counts — `kept_below`, `copied_to_both`, or for the per-take form `cut`, `whole_on_first`, `whole_on_second`, `stayed_behind`.

**`merge_blocks` grown (VX-159; R-1166-3).** Two forms, never both in one call.
- *The preset form:* `takes` — `"all"` (the default; today's call byte for byte) or `"shown"` (only the two shown takes are joined, by a newline; every other take stays with the released sources — `mergeCeremony` with the one pairing and no carry). Where neither block has a fan both presets are the plain merge.
- *The per-pairing form:* `pairings`, each `{first_take_id, second_take_id, join}` with `join` one of `"newline"` (the default) · `"space"` · `"none"`, and `carry_take_ids`, takes of either block that ride whole. At least one pairing or one carry. The act is `mergeCeremony`. Refusals in words: a mixed form; nothing named (`mergedBlockWouldHaveNoTake`); a take in two pairings or both paired and carried (`takePairedTwice`); a take on the wrong side or not a live active take; the operation's own (not adjacent, sealed).
- Answer: today's keys unchanged for today's call; the new forms add `paired`, `carried`, `stayed_behind`.

### 3c. PROVISIONAL calls (logged to `notes/QUESTIONS.md` at the merge)

- **P-1166-1 — tool and argument names.** `extract_block`, `move_span_to_take` and `take_to_block` are the tickets' proposed names. `move_span_to_take`'s locator is named `passage`; the ticket wrote `old_str`, `edit_take`'s word for a passage that is replaced. Options: (a) `passage` — built; (b) `old_str`.
- **P-1166-2 — a move that would leave the take blank refuses.** Her own door lets the selection be the whole take and leaves an empty take behind. On the wire `edit_take` never empties a take (R-VX171-2, a door-only rule), and this act would do the same thing by another road. Options: (a) refuse, in `edit_take`'s blank sentence adapted — built; (b) allow, as her door does.
- **P-1166-3 — no snapping on the wire.** Her editor settles a cut onto word and sentence edges before it calls the operation; the wire's cut is exactly where the quoted words begin or end, as `divide_block`'s has always been. For `extract_block` this goes past OverallModel §7, which says one snapping rule serves extract's span edges and that the floor of a block is a word: quoted words that begin or end inside a word make a block of part of a word (ladder round 1, F2). Options: (a) exact — built; (b) run the wire's cuts through `BoundarySnapping`; (c) refuse, in words, an edge that falls inside a word.
- **P-1166-4 — what the grown answers carry.** Counts only for the divide and merge forms, ids and two digests for `move_span_to_take` (§3b). Options: (a) as written — built; (b) every minted take's id in the divide and merge answers.
- **P-1166-5 — a preset, or the per-take form, on a block with one take is the plain divide or merge, never a refusal** (widened at seam 2b: her own ceremony door refuses on a fanless block and points at ⌘⇧D; the wire performs the act the arguments plainly ask for). Options: (a) the plain act — built; (b) the ceremony's shape, the original released and two fresh blocks; (c) refuse in words, as her ceremony door does.
- **P-1166-6 — `divide_block`'s refusal for a cut inside a character changes its words** (AR-1166-1 as revised at seam 2b). Today that call reaches the operation's `invalidCut` sentence, which speaks of word and sentence cuts the wire never makes; nothing lands either way. Her R-1166-3 says a call without the new arguments answers exactly as today, which this bends for that one refusal. Options: (a) the wire's own inside-a-character sentence — built in batch 3; (b) leave today's sentence.
- **P-1166-7 — `divide_block`'s refusal for quoted words that follow only spaces or line breaks changes its words** (seam 2b). Today that call reaches the same `invalidCut` sentence; nothing lands either way. Options: (a) today's own true sentence for it, "The block already begins there — a divide needs text before the cut." — built in batch 3; (b) leave today's sentence.
- **P-1166-8 — the wire has two rules for "the quoted words appear exactly once", and this run leaves both standing.** `edit_take`'s replace form counts bytes (her ratified P-771-10), and this run's `extract_block` and `move_span_to_take` follow it; `divide_block` has always counted by characters, and keeps that rule for every `second_half_starts_with` it reads, so every call that lands today lands the same. The two differ only when the quoted words also sit inside a single character (an accent, one face of a family emoji): the byte rule refuses and asks for more words where the character rule lands. Options: (a) leave both — built; (b) one rule on bytes (a `divide_block` call that lands today in that rare case would refuse); (c) one rule on characters (changes `edit_take`'s ratified rule). The parity audit's row 1 proposed `extract_block` match "as `divide_block` matches"; batch 1 built it on the byte rule, the conservative one.
- **PB1-1…5** — batch 1's five calls, with their options, in BATCH 1 — RECORD.
- **PB1-6 — the passage tools say a locator refusal before a seal or lock refusal** (ladder round 1, F3), as the `cuts` form and the hand pairing do (PB3-4, PB4-6); `divide_block`'s top-level form keeps the seal and lock first. Options: (a) as built; (b) the seal and lock first, as the divide's top-level form.
- **PB2-1, PB2-2** — batch 2's two calls (the one-take answer names `shown_take_id`; where each form's Open › lands), in BATCH 2 — RECORD.
- **P-1166-9 — today's `merge_blocks` call changes one refusal: a second block naming nothing, beside a fanned first block, answers the one not-shared shape** where it answered the "text changed while that gesture was landing" sentence (VX-1179, seam 3b). This one is the fence's law being met, not a choice between options: hidden and missing must answer alike. It is listed here because her R-1166-3 says a call without the new arguments answers exactly as today.
- **PB4-1…8** — batch 4's eight calls, with their options, in BATCH 4 — RECORD.
- **PB3-1…4** — batch 3's four calls (each divide form's answer keys; the 200 cap on `cuts`; an entry's take judged by the block's live active fan alone; an entry's locator refusal said ahead of a seal), in BATCH 3 — RECORD.

Authored sentences (descriptions, refusals, receipts, Activity lines, undo labels, the guide's lines) are provisional as a family and are listed per batch for her wording pass.

### 3d. Canon and docs this run owes (batch 5 and the closeout)

`notes/MCPSpec.md`: the parity passage gains the five acts; the flush-first list gains them; the digest sentence gains `move_span_to_take`; the stated-exceptions pointer stays. `notes/SurfaceContracts.md` Doors: one clause. `notes/OperationContracts.md`: the pointer clause on each operation the wire now wraps (`renameTag`'s line is the form). AppSpec §9: no line changes (a write guard is no contract change). The guide's MCP chapter, lesson 3's Edit card, names each new act (`TutorialMCPChapterTests` is its truth pin); a lesson edit stales the real store's seeded guide, whose re-seed is hers, behind the A1 rail. `MCPSession.instructions` stands at 3,061 of 3,100 characters and is not expected to change. Noted for the handoff, not this run's to write: `notes/OperationContracts.md` has no bullet for `takeToBlockBelow` / `takesToBlocks`; the public MCP guide page on the site lists the door's acts.

## 4. Acceptance units and their evidence

One unit is one tool family; one unit per implementer session.

| Evidence | What it is | Where it runs |
|---|---|---|
| The state-transition suite | For each wire body in Core: the exact rows after the act (minted ids, the edge, placements, archived takes, the savepoint), undo then redo landing on the same rows, a guard refusal rolling the whole act back, a once grant spent inside the act's transaction | headless `swift test` |
| The server suite | Through a real session (`Tests/VariorumMCPTests`, the harness client): each answer's JSON, every refusal arm's words, hidden-equals-missing byte identity, the two-store arms, the schema and null-identifier tables, the refusal sweep | headless `swift test` |
| The unchanged-call pins (batches 3 and 4) | Before `divide_block` or `merge_blocks` grows: a pin of today's answer bytes for today's call on a single-take and a fanned block, green on the old tree, green after | headless |
| The app pins | Whatever the app's door changes: the flush-first job list, the receipt and Activity words, the guide chapter's truth pin | `xcodebuild test`, a staged window by dec3's GO, run by the orchestrator |
| The closing wire walk (use-shaped; closes the run's units) | A real client through the Debug shim calls every new tool and form against the dev-store Debug app while her side is watched: the receipt line and its Open ›, ⌥⌘Z naming the client and undoing the act whole, typing left pending in the take landing before the act | the stage, one claim, after batch 5 |

These are features, so no red-on-old revert applies to the new arms; a pin written for a defect found on the way (an implementer's or a reviewer's) is red on the pre-fix tree, verified by revert.

## 5. The batches

1. **The passage acts** — `extract_block` and `move_span_to_take` (VX-1047, VX-1048): the same locator law, two operations, one guard pattern.
2. **Takes into blocks** — `take_to_block` (VX-1049).
3. **The divide forms** — `divide_block` grown (VX-159).
4. **The merge forms** — `merge_blocks` grown (VX-159).
5. **Words and canon** — the guide's MCP chapter, Activity's words where a batch left a gap, the canon lines of §3d, the final comment pass over every file the run touched (CLAUDE.md, "Comments in code").

Then the ladder over `git diff origin/main...HEAD` (R-1166-1, amended by R-1166-5), the closing wire walk on the final tree, the merge gate, the closeout. (The walk follows the ladder so it walks the tree the merge gate tests.) Five implementer sessions, each one unit: inside the sizing guidance.

## 6. Environment and checkpoint rules (carried verbatim into every brief)

- Work only in `~/dev/variorum-vx-1166`, on `vx-1166-mcp-structural-acts`. Never commit from `~/dev/variorum`. Stage files by path; never `git add -A`. Never `git checkout` over uncommitted work, never rewrite history, never force-push.
- Headless `swift build` and `swift test --filter <Name>` run freely. **Never run `xcodebuild test`:** every such run needs the stage, and only the orchestrator asks dec3 for it. `xcodebuild build-for-testing` is legal headless, from `App/Variorum/`, with `-derivedDataPath DerivedData/vx1166`. Never add a build configuration.
- Never launch a Variorum app. Never touch `/Applications/Variorum.app`, the real store or its container, or any `mcp__variorum__*` tool.
- The checkpoint protocol (`notes/SessionResiliencyProtocol.md`, binding from the first commit): commit per coherent piece and push after every commit; write your batch record's LIVE STATUS at the start and flip it in the same commit as each piece; claims not yet verified are marked PENDING; wait on long runs in the foreground with a polling loop (`grep -q '<exit line>' <log> && break; sleep 5`), never by ending your turn; before any behavioural revert, commit first and name the revert in the record.
- No subagents, except at most one Sonnet at a time for an EXTERNAL fact, read-only.
- Commits carry no trailer; each message ends `Part of VX-<member>`. The repository is public: commit messages and notes are public copy.
- Comments say what is true now and why, with at most one pointer; no dates, no ruling narratives, no ticket status (CLAUDE.md, "Comments in code").
- Swift Testing's "Test run with N tests" counts skipped tests; read the skipped lines before calling a gated suite run. `-only-testing` takes TYPE names. In zsh, a pipeline's status is `pipestatus`.
- If files change under you that you did not change, another writer is in the tree: write nothing more, report, stop.
- A design fork this plan did not settle is the architect's: return with your proposal BEFORE building that half.

## 7. The ledger

| # | Item | Status |
|---|---|---|
| 1 | VX-1047 `extract_block` | BUILT (batch 1); app pins green in gates A and B |
| 2 | VX-1048 `move_span_to_take` | BUILT (batch 1); app pins green in gates A and B |
| 3 | VX-1049 `take_to_block` | BUILT (batch 2); app pins green in gate B |
| 4 | VX-159 the divide forms | BUILT (batch 3); app pins green in gate B |
| 5 | VX-159 the merge forms | BUILT (batch 4); app pins green in gate C |
| 6 | The guide's MCP chapter, the canon lines, the comment pass | BUILT (batch 5); the guide's pins and the tutorial walk green in gate C; the older markers → VX-1184 (her pick) |
| 7 | The closing wire walk | GREEN — every line, the last in pass 4 (records below) |
| 8 | The ladder (R-1166-1 as amended by R-1166-5: every round `opus-reviewer`) | CLOSED after round 1 — no round 2 earned; F1 and F7 fixed and checked |
| 9 | P-1166-1…9, PB1–PB4 and the authored sentences → `notes/QUESTIONS.md` | the merge moment |
| 10 | Handoff notes: the missing OperationContracts bullet for `takeToBlockBelow` / `takesToBlocks`; the site's MCP guide page; the real store's field-guide re-seed (lesson 3 changed); OverallModel §3's own list naming only the edit bracket | the closeout |
| 11 | `divide_block`'s locator: today's counting rule kept everywhere, the inside-a-character and begins-there sentences where `invalidCut` spoke (AR-1166-1 as revised at SEAM 2b; P-1166-6, -7, -8) | BUILT (batch 3) |
| 12 | `notes/OperationContracts.md` pointer clauses for the operations the wire now wraps | DONE (batch 5) |
| 13 | A take holding only spaces or line breaks becomes a block of whitespace through `takeToBlockBelow` / `takesToBlocks`, on her doors and the wire alike (batch 2's find) | a ticket at the closeout |
| 14 | VX-1176 (rider): AppSpec §9's quiet-auto-commits item names both brackets; MCPSpec's line | DONE (batch 5) |
| 15 | The refusal sweep walked `fannedBlock` for `divide_block`, where the measured guard refuses first | DONE (batch 5: proven unreachable, moved to the by-hand set) |
| 16 | VX-1179 (found in batch 4, seated): `merge_blocks` told a hidden second block from a missing one beside a fanned first block | FIXED (batch 4, piece 7; red on the pre-fix tree) |
| 17 | `blocksNotAdjacent`'s table sentence is also what a wire client hears for two blocks in the wrong order or in two notes (today's call already says it) | her wording pass, listed in the handoff |
| 18 | `notes/OperationContracts.md`'s `divide` line has no wire clause, though `divide_block` has always run it on a one-take block (batch 5's find; older than this run) | the handoff |
| 19 | VX-1177 (rider): `editTakesAtomically` has no contract line in `notes/OperationContracts.md` or AppSpec §9's operation list | DONE (batch 6) |
| 20 | The structural-undo lines (OperationContracts' "Structural undo and redo", AppSpec §9's, OverallModel §3's) say structural undo covers structural operations only, while `editTakesAtomically` and the wire's `edit_take` and `restore_commit` register entries on it (batch 6's find; older than this run) | the handoff — hers |
| 21 | `notes/SurfaceContracts.md` has no line for Delete in Every Take or Replace All in Every Take; `Operations+TakeEdits.swift`'s comments break the comment rule (batch 6's finds; outside VX-1184's scope) | a ticket at the closeout |

## BATCH 1 — BRIEF (VX-1047 and VX-1048)

**You are this run's batch 1 implementer.** Read, in full and yourself: this file's §1 (the rulings), §2, §3a, §3b's first two tools, §3c, §4 and §6; `notes/MCPSpec.md`; `notes/OperationContracts.md`; `notes/SessionResiliencyProtocol.md`. Then the code you will extend: `Sources/VariorumMCP/MCPWriteTools+Edit.swift` (whole), `MCPToolCatalog.swift`'s `editTake` and `divideBlock` declarations and its tool list, `Sources/VariorumCore/Operations/Operations+MCPEdits.swift` (`editTakeUnderInsurance`, `divideBlock`), `Operations+Structural.swift`'s `extract`, `Operations+SpanToTake.swift`, `Operations+MCPWrites.swift` (`MCPWriteAct`, the receipt types). `rename_tag` (VX-1050) is the newest tool and shows every place a new tool touches: `grep -rln "rename_tag\|renameTag" Sources App/Variorum Tests`.

**Build, in this order, a commit per piece:**

1. Your record section at this file's end (`## BATCH 1 — RECORD`, LIVE STATUS first), and the Linear-facing commit trailer form in every message (`Part of VX-1047` / `Part of VX-1048`).
2. Core, its own commit: `guardedBy:` (default nil, run first inside the transaction) on `extract` and `moveSpanToNewTake`; no behaviour change for any existing caller, every existing pin green unmodified.
3. Core: the wire bodies in `Operations+MCPEdits.swift` — `extractBlock` and the span move's — each ONE undo entry under a client-named label, with the measured-take guard (§3a law 7), plus the two new `MCPWriteAct` cases and their words; the state-transition suite of §4 for both.
4. The MCP target: the two declarations, the parse (every form refusal said before any decision), the jobs (`flushesHerEditorFirst` true), the perform bodies, the refusal words, the null-identifier and null-character tables, the answers of §3b; the server suite of §4, the two-store arms, the refusal sweep.
5. The app's side, only what compiles against the new cases (receipt and Activity words in `Features/MCP/`, any exhaustive switch): build it (`xcodebuild build-for-testing`, headless) and name in your record every app-target TYPE whose tests the orchestrator must run in a staged window.

**The edges to settle on paper before code** (write each verdict in your record; a fork you cannot settle from the spec comes back to the architect first): what `extract` does to the seam's whitespace and whether the wire answer should say so; whether `BoundarySnapping.extractableSpan` can refuse a locator-made span that is a clean prefix or suffix, and the words for it; how the locator behaves when the quoted words straddle the take's only occurrence at offset 0 (`starts_with`) or at the end (`ends_with`); what "blank as stored" means for P-1166-2 (reuse `edit_take`'s test, `StoredText.stripped` then whitespace trimming); whether the span move's quiet savepoint dedupes and how the answer reports it.

**Your premise check.** This brief was written from a reading of the code, not a build. Where a premise here is wrong — an operation's signature, where a table lives, what an existing guard checks — say so in your record and follow the code and the spec, not the brief.

**Done means:** every piece committed and pushed; `swift test --filter` green for every suite you touched and for the whole `VariorumMCPTests` target and the Core suites that construct the operations you changed (name the counts and the skipped lines); the app target builds for testing; your record lists the authored sentences, the provisional calls you made, the app-target types owed a staged run, and anything you found that is not this batch's. Your final message summarizes the record; the record is the deliverable.

## BATCH 1 — RECORD

*The implementer's working record (an `opus-implementer` session). **Not done by this batch:** no `xcodebuild test` run (the app-target types below are owed a staged run, the orchestrator's to ask of dec3); no walk (the run's closing wire walk follows batch 5); the phone target not built (Core's changes here are additive — a defaulted guard parameter, a new result field, new functions — and the phone leg is the merge gate's); no canon, guide or `notes/OperationContracts.md` line (§3d, batch 5).*

### LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | This record, and the commit trailer form (`Part of VX-1047` / `Part of VX-1048`) | DONE (43dfa84f1) |
| 2 | Core: `guardedBy:` on `extract` and `moveSpanToNewTake` (default nil, run first inside the transaction); existing pins unmodified | DONE (f04633df3) — `swift build` clean; `StructuralExtractTests`, `SpanToTakeTests`, `DivergeAndExtractSeamTests` unmodified: 50 tests in 5 suites passed, 0 skipped |
| 3 | Core: the wire bodies (`extractBlock`, `moveSpanToNewTakeForClient`) in `Operations+MCPEdits`, the locator rule in `Domain/UniqueReplacement`, the two `MCPWriteAct` cases; the state-transition suite | DONE (f3ba337fc) — `UniqueReplacement.locate` (+2 tests in `UniqueReplacementTests`); `SpanToTakeResult.source` (additive); `MCPWriteAct.extract` ("‹client›'s extract") and `.spanMove` ("‹client›'s move into a new take"); new suite `MCPPassageActsTests` (7 tests). Runs: `MCPPassageActsTests` + `UniqueReplacementTests` 15 tests in 2 suites passed; `MCPEditActsTests`, `StructuralExtractTests`, `SpanToTakeTests`, `MCPDeliberateActsTests`, `MCPWriteActsTests`, `DivergeAndExtractSeamTests` 93 tests in 8 suites passed; 0 skipped in either. The app target does NOT compile until piece 5 (its one exhaustive switch over `MCPWriteAct`) |
| 4 | The MCP target: declarations, parse, jobs, perform bodies, refusal words, the null tables, answers; the server suite, the two-store arms, the flush list | DONE (584715078) — `MCPToolCatalog.extractBlock` / `.moveSpanToTake` (appended to the edit list); `EditJob.extract` / `.moveSpan` (flush first: true; null characters written: 0 — locators); the new file `Sources/VariorumMCP/MCPWriteTools+Passages.swift` (parse, perform bodies, the locator diagnosis, every word); `MCPNullIdentifiers.otherKeys` += `ends_with`, `passage`, `starts_with`. Tests: new suite `MCPPassageActsServerTests` (7); two pins in `MCPHerEditorServerTests` (her typing lands first, for each act) and both tools in its flush list; five two-store arms (`MCPTwoStoreCatalogArms`); the catalog pins grown (`MCPServerTests`' edit set, `MCPWriteServerTests`' suggest proof, `MCPEditServerTests`' edit-tool set and its rung proof). Runs: `MCPPassageActsServerTests` + `MCPNullIdentifierTests` + `MCPHerEditorServerTests` 30 tests in 3 suites passed; `MCPServerTests`, `MCPWriteServerTests`, `MCPEditServerTests`, `MCPTwoStoreCatalogServerTests`, `MCPUndeclaredArgumentsServerTests`, `MCPWireNeutralityTests`, `MCPAdviceServerTests`, `MCPNullCharacterServerTests`, `MCPSpellingNoOpServerTests`, `MCPListWingsServerTests` 86 tests in 11 suites — one failure (the edit rung's proof lacked the two tools), fixed, `MCPEditServerTests` 10 in 1 passed; 0 skipped. The whole target's run is piece 6 |
| 5 | The app: receipt and Activity words (`Features/MCP/MCPPaneCopy.swift`), the refusal sweep's row for `spanNotExtractable`; `xcodebuild build-for-testing` | DONE (190701cec) — `xcodebuild -scheme Variorum -destination 'platform=macOS' -derivedDataPath DerivedData/vx1166 build-for-testing` from `App/Variorum/`: ** TEST BUILD SUCCEEDED **, 0 errors, no warning in a touched file |
| 6 | The closing runs: every touched suite, the whole `VariorumMCPTests` target, the Core suites over the changed operations | DONE (this commit) — the whole `VariorumMCPTests` target (`swift test --filter 'VariorumMCPTests\.'`): **778 tests in 144 suites passed**, 0 skipped (the log's only "skipped" words are test names). The Core suites over every changed operation and type (`CommentTravelTests`, `DanglingWingReadersTests`, `DivergeAndExtractSeamTests`, `InvariantSweepTests`, the six `Lineage…Tests`, every `MCP…ActsTests`, `MCPUndoDivergenceTests`, `SpanToTakeTests`, `StructuralExtractTests`, `SyncConvergenceTests`, `TrashLineageP1Tests`, `UndoQuietPressTests`, `UniqueReplacementTests`, `UndoLabelVocabularyTests`, `UndoStackTests`): **390 tests in 38 suites passed**, 0 skipped. After them one description clause was sharpened (extract's far-end trim, said); `MCPPassageActsServerTests`, `MCPWireNeutralityTests`, `MCPServerTests`, `MCPUndeclaredArgumentsServerTests` re-run: 32 tests in 4 suites passed |

### Behavioural revert — done and restored

None in flight. The flush-first mutation check (named at 0bf73a3eb before it ran): with `EditJob.flushesHerEditorFirst` answering `false` for `.extract` and `.moveSpan`, both her-editor pins went RED (`aWireExtractCutsHerLatestTextAndNothingReadsTwice` — "Second line." read twice, the source and the new take wrong, 3 issues; `aWireSpanMoveReadsHerLatestText` — the take's remainder wrong, 1 issue); restored by `git checkout -- Sources/VariorumMCP/MCPWriteTools+Edit.swift`, `git diff` clean after.

### Premise check (the brief against the code)

- `Operations.extract(_:span:)` and `Operations.moveSpanToNewTake(from:span:expectedText:)` are as the brief says; neither takes a guard today.
- `MCPWriteReceipt` lives in `Sources/VariorumMCP/MCPWriteSupport.swift`, not `Operations+MCPWrites.swift` (which holds `MCPWriteAct`).
- `extract`'s own undo entry is labelled "Extract" and `moveSpanToNewTake`'s "Move into a New Take" (registered directly); `registeringUndo(as:)` relabels both through `UndoStack.withCompound`, exactly as `divideBlock` relabels `divide`.
- `spanNotExtractable` is today a "graph: unreachable" row of the app's refusal sweep (`App/Variorum/VariorumTests/MCPWireRefusalSweepTests.swift`). `extract_block` refuses every span the op would refuse, in its own words and with the op's own predicate, BEFORE the op runs, and the measured guard refuses a moved text first — so the case stays unreachable on the wire, now by hand: its row moves from the graph set to the by-hand set (17 graph → 16, 12 by hand → 13, the total 34 unchanged).
- `moveSpanToNewTake`'s result carries the minted take and the savepoint, not the source take as it now stands; the answer's `sha256` needs it, so `SpanToTakeResult` gains `source` (additive; no caller reads a field that changed).
- The app has ONE exhaustive switch over `MCPWriteAct` (`MCPPaneCopy.phrase`); the Activity words are string-keyed with a fallback, so they compile without words, and get them anyway.

### The edges, settled on paper

1. **The seam's whitespace.** `extract` halves the take with `BoundarySnapping.seamTrimmedHalves` at the passage's inner edge and trims the passage's own outer edge: whitespace at the cut is kept on neither side, except that a blank line there (k newlines → k−1) stays with the EARLIER block, whichever block that is; the source's far edge is untouched. The answer does not say so (P-VX254-1: a structural act answers ids); the description says it in one clause so a client that reads back is not surprised. Authored, listed below.
2. **Can `extractableSpan` refuse a locator-made span that is a clean prefix or suffix?** Yes, in exactly three cases, each said in the tool's words before the op runs: (a) the locator's inner edge falls inside a character (a `.literal` byte match can begin or end inside a cluster — a combining accent, an emoji sequence); (b) the passage holds no words (only whitespace); (c) the passage is the whole take, or leaves only whitespace behind — the answer names `move_block`. Order of diagnosis: (a), (b), (c). Past those, `extractableSpan` is non-nil by construction — the three checks are its predicate, case by case (prefix for `ends_with`, suffix for `starts_with`) — so no further check is coded; the op's own `spanNotExtractable` stays the belt.
3. **The locator at the take's edges.** `starts_with` found at offset 0 (or after only whitespace) and `ends_with` ending at the take's end (or before only whitespace) are the whole take — refused as (c). The other two edges are legal: `ends_with` at the very start extracts just the quoted words; `starts_with` running to the very end extracts just the quoted words.
4. **"Blank as stored" for P-1166-2.** The remainder is the measured stored text with the passage removed; it is blank when `trimmingCharacters(in: .whitespacesAndNewlines)` leaves nothing — `edit_take`'s replace-form test (`StoredText.stripped` is the identity on stored text, which never holds U+0000). Checked in the MCP target at measure time; the op's `expectedText` precondition makes the check exact (a moved buffer refuses first).
5. **The span move's savepoint.** It dedupes (`isDirty` against the take's last savepoint — the standing quiet-occasion rule): when the take's latest commit already holds the pre-move words, none is written and the answer omits `savepoint_commit_id` (the absent-otherwise shape); the description says the cover holds either way. The savepoint stays unnamed, as her door writes it (§3b names the act as the op); naming it for the client, as `edit_take`'s bracket is named, would be a change to the op — an observation for the architect, not built.
6. **One locator rule.** "Exactly once, byte for byte, overlaps count" is `UniqueReplacement`'s rule (`edit_take`'s replace form). Both new locators use it through a new pure `UniqueReplacement.locate` answering the UTF-16 range of the one occurrence, so no tool re-implements the count (P-8). `divide_block`'s own `cut` is untouched (batch 3's unchanged-call pin owns it).

### Provisional calls made here

§3c's P-1166-1…5 built as written. Beside them, each the most spec-defensible option, none gating the core:

- **PB1-1 — the span move's savepoint stays unnamed**, as her door writes it (the plan names the act as her op). (a) unnamed — built; (b) named for the client, as `edit_take`'s bracket is ("before ‹client›'s move") — a message parameter on the op.
- **PB1-2 — the receipts' Open › landings**: `extract_block` opens Write at the NEW block; `move_span_to_take` opens Takes at the block (`add_take`'s landing — the new take is a fan card). (a) as built; (b) both open Write at the block.
- **PB1-3 — a whitespace-only passage**: `move_span_to_take` takes it (her door moves any selection; a blank take is legal at `add_take`) while `extract_block` refuses it (her Extract's op refuses a blank span). (a) as built; (b) the span move refuses it too.
- **PB1-4 — `other_takes_untouched` counts the block's other live ACTIVE takes** (an archived take is no fan card). (a) as built; (b) archived ones too.
- **PB1-5 — an edge inside a character** speaks the wire's own sentence on both tools (her table's `invalidCut` sentence speaks of word and sentence cuts the wire never makes, so the span move's op refusal is pre-empted the way extract's is).

### Authored sentences (for her wording pass)

The two descriptions and their four argument descriptions (`MCPToolCatalog.extractBlock`, `.moveSpanToTake`). The undo labels: "‹client›'s extract", "‹client›'s move into a new take". The refusals (`MCPWriteTools+Passages.swift`, verbatim with `‹arg›` for the argument named):

- "Pass starts_with or ends_with, not both: the passage runs from starts_with to the end of the take, or from its start through ends_with."
- "Pass starts_with (the passage runs from these words to the end of the block's shown take) or ends_with (from the take's start through these words)."
- "passage is required: the exact words to move, as they stand in the take."
- "‹arg› can't be empty: it is words quoted exactly as they stand in the take."
- "‹arg› doesn't occur in ‹the block's shown take | the take's current text› (0 times) — it must match the stored text exactly, byte for byte (read_note with with_ids: true gives it). Nothing was written."
- "‹arg› occurs N times in ‹…› — it must occur exactly once, so give more of the words around it. Nothing was written."
- "‹arg› ‹begins | ends | begins or ends› inside a character (a letter and its accent, an emoji) — quote whole characters. Nothing was written."
- "The passage from starts_with to the end of the take holds no words — only spaces or line breaks. Nothing was written." (and "The passage from the take's start through ends_with …")
- "That passage is all of the take's words, so nothing would stay in this block — move_block moves a whole block. Nothing was written."
- "move_span_to_take never leaves a take blank, and that passage is all of its words. For a new take holding the whole text, use add_take." (P-1166-2)

The receipt words (`MCPPaneCopy.phrase`): "extracted a passage into its own block" / "extracted N passages into blocks"; "moved a passage into a new take" / "moved N passages into new takes". The Activity words (`MCPPaneCopy`'s two string tables): refused — "extracting a passage in ‹note›", "moving a passage into a new take in ‹note›"; landed — "extracted a passage in ‹note›" / "extracted N passages in ‹note›", "moved a passage into a new take in ‹note›" / "moved N passages into new takes in ‹note›".

### App-target test types owed a staged run

`-only-testing` TYPE names, all in `App/Variorum/VariorumTests`: `MCPWireRefusalSweepTests` (edited — the moved row and the 16/13 count); `MCPWingFacesTests` (its Activity-line walk now meets the two tools); `MCPEditParityFacesTests` and `MCPLibraryParityFacesTests` (their walks over every tool name); `MCPDeliberateFacesTests` and `TutorialMCPChapterTests` (every `MCPWriteAct` case and the catalog's facts); `MCPEditFacesTests` (the edit rung's receipt words, beside the new ones); `MCPHerEditorDoorTests` (the Mac's flush door, which both acts now ask for). Plus whatever dec3's trial merge names (§1: `UndoLabelVocabularyTests` is Core-side and green above).

### Found, not this batch's

1. **`divide_block`'s locator (batch 3's surface).** `MCPWriteTools.cut(in:before:)` counts by Foundation's `.literal` search stepping one Character at a time, and never checks that the cut is a character boundary: a quoted second half beginning inside a cluster reaches the op's `invalidCut`, whose table sentence ("cuts land between words, at sentence ends, and at line breaks") describes a snapping the wire never does. Batch 3 grows `divide_block` and could read its cut through `UniqueReplacement.locate` with this batch's inside-a-character words — but today's zero/several sentences are pinned byte-unchanged for today's call, so the choice is the architect's.
2. **The sweep's own count line.** `MCPWireRefusalSweepTests`' U-graph header read "16 since VX-549" while the set held 17 (`notInLineage` joined at VX-827 U3b); it reads 16 now, after this batch's move — corrected in passing.
3. **`notes/OperationContracts.md`** — `extract`'s and `moveSpanToNewTake`'s lines owe the wire pointer clause (§3d, batch 5).

## SEAM 1 — the architect's check of batch 1 and its rulings (2026-12-03, 12:37 MST)

**Verified, not trusted.** The tree was clean and every commit pushed (tip `0d2aaeee1`). I read the Core diff and `MCPWriteTools+Passages.swift` line by line against §3a:

- The grant guard runs first inside each operation's own transaction (`extract`, `moveSpanToNewTake`: `try guardian?(db)` before any row is read), and `extractBlock`'s measured guard re-reads the rendered take there — its id and its text — before the cut.
- The stored text of the take is read only inside the decided body (`onBlock` / `onNote`), so no locator refusal reads text a client cannot reach.
- `extractSpan`'s three checks are `BoundarySnapping.extractableSpan`'s predicate case by case (a suffix for `starts_with`, a prefix for `ends_with`), so the operation's `spanNotExtractable` stays the belt and never the wire's voice.
- Both jobs flush her typing first; the implementer's mutation check turned that off and both her-editor pins went red.

My own headless re-runs: `MCPPassageActsTests` + `UniqueReplacementTests` 15 tests in 2 suites passed; `MCPPassageActsServerTests` + `MCPHerEditorServerTests` + `MCPTwoStoreCatalogServerTests` 28 tests in 3 suites passed. The implementer's whole-target counts (778 in 144; 390 in 38) stand as its claim. Owed: the eight app-target types in a staged window (`vx1166-gate-a`), and the use-shaped evidence, the closing wire walk.

**AR-1166-1 — `divide_block`'s locator (the implementer's find 1).** Batch 3 moves `divide_block`'s cut onto `UniqueReplacement.locate`, the one locator rule, for the shown take's cut and for every per-take cut. Today's three sentences (found nowhere, found more than once, the block already begins there) stay byte for byte and are pinned on the old tree first. The one change to today's call: a cut inside a character speaks the wire's own inside-a-character sentence where it reached `invalidCut`'s words — a refusal's wording, red on old, logged as P-1166-6 because her R-1166-3 says "exactly as today". If the unchanged-call pins show any other difference between the two counting rules, batch 3 stops and reports before choosing.

**PB1-1…5 stand as provisional**, each the most spec-defensible option; they join the bundle for her.

**The gate tree.** App-target runs happen in a second worktree, `~/dev/variorum-vx-1166-gate`, detached at the commit under test with its own DerivedData (`DerivedData/vx1166-gate`), so an implementer's builds in the main worktree never move the products under a staged run. It is removed at the closeout.

## BATCH 2 — BRIEF (VX-1049)

**You are this run's batch 2 implementer.** Read, in full and yourself: this file's §1, §2, §3a, §3b's `take_to_block`, §3c, §4, §6, BATCH 1 — RECORD (its premise check, edges and found items are facts you build on) and SEAM 1; `notes/MCPSpec.md`; `notes/OperationContracts.md`; `notes/SessionResiliencyProtocol.md`. Then the code: `Sources/VariorumCore/Operations/Operations+TakeStructure.swift` (whole — its header is the contract of the two operations), `Operations+MCPEdits.swift` (batch 1's `extractBlock` is the newest wire body), `Sources/VariorumMCP/MCPWriteTools+Passages.swift` (batch 1's tool file — the model for yours), `MCPWriteTools+Edit.swift`, and batch 1's test files (`Tests/VariorumCoreTests/MCPPassageActsTests.swift`, `Tests/VariorumMCPTests/MCPPassageActsServerTests.swift`). Batch 1's commits show every place a new tool touches: `git show --stat f3ba337fc 584715078 190701cec`.

**Build, a commit per piece:**

1. Your record section at this file's end (`## BATCH 2 — RECORD`, LIVE STATUS first); every commit message ends `Part of VX-1049`.
2. Core, its own commit: `guardedBy:` (default nil, run first inside the transaction) on `takeToBlockBelow` and `takesToBlocks`; her doors unchanged, every existing pin green unmodified.
3. Core: the wire bodies in `Operations+MCPEdits.swift`, each ONE client-named undo entry; one new `MCPWriteAct` case for each form, with its words; the state-transition suite of §4 (the minted blocks and takes, the lineage edges, the archived sources, comments copied, undo then redo on the same rows, a guard refusal rolling everything back).
4. The MCP target: `take_to_block`'s declaration (exactly one of `take_id` · `block_id`), the parse, the job (`flushesHerEditorFirst` true — the copy must hold her latest words), the perform bodies, the refusal words, the answers of §3b, the two-store arms, the catalog pins, the server suite, and a her-editor pin with its mutation check.
5. The app's side: the receipt and Activity words in `Features/MCP/MCPPaneCopy.swift`, the refusal sweep's rows for every `OperationError` the new roads can reach; `xcodebuild build-for-testing` headless; name in your record every app-target TYPE owed a staged run.

**The edges to settle on paper before code** (each verdict in your record; a fork the spec does not settle comes back to the architect first):

- What the source block shows after its SHOWN take leaves by the one-take form (the operation leaves the chosen pointer alone and the block renders its default), and whether the answer should name the take it now shows.
- The whole-fan form when the block's shown take is blank, and when every other take is blank: what the operation does, and the words.
- A locked take (the operation permits it) and an archived take (it refuses): the words on the wire.
- Whether her doors' sentences in `OpsRefusalTable` for `emptyTakeCannotBecomeABlock` and the last-take refusal read true to a wire client, or need the wire's own words (batch 1's PB1-5 is the precedent).
- Where the receipt's Open › lands for each form (batch 1's PB1-2: Write at the new block).
- Whether either operation composes anything OUTSIDE its transaction that a measured guard must re-verify (batch 1's `extractBlock` needed one because the cut was measured before the act; a body that reads everything inside its own transaction needs only the grant guard — say which this is, and why).

**Your premise check.** This brief was written from a reading of the code, not a build: where a premise is wrong, say so in your record and follow the code and the spec.

**Done means:** every piece committed and pushed; `swift test` green for every suite you touched, for the whole `VariorumMCPTests` target and for the Core suites that construct the operations you changed (counts named, skipped lines read); the app target builds for testing; your record lists the authored sentences, your provisional calls with options, the app-target types owed a staged run, and anything found that is not this batch's. Your final message summarizes the record; the record is the deliverable.

## BATCH 2 — RECORD

*The implementer's working record (an `opus-implementer` session) — DONE: every piece committed and pushed. **Not done by this batch:** no `xcodebuild test` run (the app-target types below are owed a staged run, the orchestrator's to ask of dec3); no walk (the run's closing wire walk follows batch 5); the phone target not built (Core's changes are additive — a defaulted guard parameter, one new result field, new functions); no canon, guide or `notes/OperationContracts.md` line (§3d, batch 5).*

### LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | This record: the premise check and the edges settled on paper; the commit trailer `Part of VX-1049` | DONE (51f313428) |
| 2 | Core: `guardedBy:` on `takeToBlockBelow` and `takesToBlocks` (default nil, run first inside the transaction); her doors unchanged, `TakeStructureTests` green unmodified | DONE (ca3163483) — `swift build` clean; `TakeToBlockBelowTests`, `TakesToBlocksTests`, `BlockTakesProjectionTests` unmodified: 19 tests in 3 suites passed, 0 skipped |
| 3 | Core: the wire bodies in `Operations+MCPEdits` (`takeToBlockForClient`, `takesToBlocksForClient`), each ONE client-named undo entry; `TakeToBlockResult.shownVariantID` (additive, read in the act's transaction — edge 1); two `MCPWriteAct` cases; the state-transition suite (`MCPTakeToBlockActsTests`) | DONE (c91458bdc) — `MCPWriteAct.takeToBlock` ("‹client›'s move into a block below") and `.takesToBlocks` ("‹client›'s conversion of takes into blocks"); new suite `MCPTakeToBlockActsTests` (6 tests: both forms' exact rows with undo then redo on the same rows, the shown take moved and named, a blank shown take staying, the guard first rolling everything back, the ops' own refusals). Run: `MCPTakeToBlockActsTests`, `TakeToBlockBelowTests`, `TakesToBlocksTests`, `BlockTakesProjectionTests`, `MCPPassageActsTests`, `MCPEditActsTests`, `MCPWriteActsTests`, `MCPDeliberateActsTests`, `UndoLabelVocabularyTests`, `MCPUndoDivergenceTests`, `UndoQuietPressTests`: 115 tests in 11 suites passed, 0 skipped. The app target does NOT compile until piece 5 (its one exhaustive switch over `MCPWriteAct`) |
| 4 | The MCP target: `take_to_block`'s declaration, the parse (exactly one of `take_id` · `block_id`, said at the call door), the job (flush first: true; null characters written: 0), the perform bodies, the answers, the null-identifier table if needed; the server suite (`MCPTakeToBlockServerTests`), the two-store arms, the catalog pins, a her-editor pin per form with the mutation check | DONE (f769a8568; the mutation check after it went RED as expected and is restored) — `MCPToolCatalog.takeToBlock` (appended to the edit list); `EditJob.takeToBlock(TakeToBlockSource)` (flush first: true; null characters written: 0 — ids only); the new file `Sources/VariorumMCP/MCPWriteTools+TakeBlocks.swift` (parse, perform bodies, the two form sentences); `take_id`/`block_id` were already classified identifiers (no table change). Tests: new suite `MCPTakeToBlockServerTests` (7); two her-editor pins (`aWireTakeToBlockCopiesHerLatestWords`, `aWireTakesToBlocksCopiesHerLatestWords`) and both forms in its flush list; four two-store arms (the chosen other take, the block's other takes, a hidden take, a hidden block); the catalog pins grown (`MCPServerTests`' edit set, `MCPWriteServerTests`' suggest proof, `MCPEditServerTests`' edit-tool set and its rung proof). Runs: `MCPTakeToBlockServerTests` 7 tests passed; `MCPHerEditorServerTests`, `MCPServerTests`, `MCPWriteServerTests`, `MCPEditServerTests`, `MCPTwoStoreCatalogServerTests` 57 tests in 5 suites passed (before the pins grew: 3 issues — the catalog's handled set, the suggest proof's completeness, the two-store walk's coverage); 0 skipped. The whole target's run is piece 6 |
| 5 | The app: receipt and Activity words (`Features/MCP/MCPPaneCopy.swift`); the refusal sweep checked (edge 4 — no row moves); `xcodebuild build-for-testing` | DONE (e25b10d7b, 850d67dab) — `xcodebuild -scheme Variorum -destination 'platform=macOS' -derivedDataPath DerivedData/vx1166 build-for-testing` from `App/Variorum/`: ** TEST BUILD SUCCEEDED **, 0 errors, no warning in a touched file. The refusal sweep needs no edit (edge 4) — its walk is owed a staged run all the same (below) |
| 6 | The closing runs: every touched suite, the whole `VariorumMCPTests` target, the Core suites over the changed operations | DONE (this commit) — the whole `VariorumMCPTests` target (`swift test --filter 'VariorumMCPTests\.'`): **787 tests in 145 suites passed**, 0 skipped (the log's only "skipped" words are test names; batch 1's 778 in 144 plus this batch's 7-test suite and two her-editor pins). The Core suites over every changed operation and the act enum (`VariorumCoreTests.` + every `MCP…ActsTests`, `MCPUndoDivergenceTests`, `TakeToBlockBelowTests`, `TakesToBlocksTests`, `BlockTakesProjectionTests`, `UndoQuietPressTests`, `UndoLabelVocabularyTests`, `UndoStackTests`, `CommentTravelTests`, `InvariantSweepTests`, every `Lineage…Tests`, `SyncConvergenceTests`, `SpanToTakeTests`, `StructuralExtractTests`): **404 tests in 43 suites passed**, 0 skipped. After them two comments were trimmed to the one-pointer rule (the catalog's schema comment, a test's doc line); `MCPTakeToBlockServerTests`, `MCPServerTests`, `MCPWireNeutralityTests` re-run: 26 tests in 3 suites passed |

### Behavioural revert — done and restored

None in flight. The flush-first mutation check (named at f769a8568 before it ran): with `EditJob.flushesHerEditorFirst` answering `false` for `.takeToBlock`, both her-editor pins went RED (`aWireTakeToBlockCopiesHerLatestWords` — the new block's take and the archived original each without her late words, 2 issues; `aWireTakesToBlocksCopiesHerLatestWords` — the new block's take without them and her words read nowhere on the page, 2 issues); restored by `git checkout -- Sources/VariorumMCP/MCPWriteTools+Edit.swift`, `git diff` clean after, both pins green again.

### Premise check (the brief against the code)

- `takeToBlockBelow(_:variantID:)` and `takesToBlocks(_:)` are as §3b says; neither takes a guard. Her doors: the Mac's Write (`EditorSurfaceController`: the caret's take, which in Write is the SHOWN take), the Takes and Lenses boards (`TakesStructureController`), the phone's takes browser — each calls the op unchanged.
- ⌥⌘⏎ is `takeToBlockBelow`, ⇧⌥⌘⏎ is `takesToBlocks` ("Turn All Takes into Blocks" in the registry; "Turn Takes into Blocks" is its undo label).
- The op's lineage edge is `derived_from` with origin `manual` (the CHECK vocabulary has no take-to-block origin); comments are COPIED onto every new block, the source keeps its own; presentation inherited; touch without churn; one undo entry from do-time pre-images (`registerStructuralEntry(minting:archivingTakes:)`, whose halves already carry VX-276's quiet retire).
- "Blank" in both ops means EMPTY (`workingText.isEmpty`): a take holding only spaces or line breaks is not blank to them — it becomes a block of whitespace on her doors and so on the wire (the one rule, P-8; recorded under Found).
- The refusal sweep (`MCPWireRefusalSweepTests`): every `OperationError` these roads can reach — `lockedPost`, `archivedVariant`, `lastActiveVariant`, `emptyTakeCannotBecomeABlock`, `noConvertibleTakes` — is already a WALKED case (worded by her table, absent from `unspokenOnTheWire`); `variantNotFound`, `blockNotPlaced` and `noRenderableVariant` are not reachable on these roads (the grant guard runs first and answers a dead take or an unplaced block with the one not-shared shape). No sweep row moves; the counts stay 34 and 76.
- `notes/OperationContracts.md` has no bullet for either operation (§3d's handoff note stands).

### The edges, settled on paper

1. **The one-take form on the SHOWN take.** The op archives it and leaves the slot's chosen pointer naming it; the block's default is reassigned to its most recently updated live active take (`reassignDefaultIfNeeded`), and the read-time fallback renders that default — so the source block now shows ANOTHER take, picked by recency, which a client cannot predict from the fan order, while the moved words stand in the new block right below. Verdict: the answer names it — `shown_take_id`, the take the source block shows after the act, on EVERY one-take answer (a constant key set; unchanged from before when a take the block did not show moved). Read inside the act's own transaction (`TakeToBlockResult.shownVariantID`, additive), never a second read. It is an id (P-VX254-1) and the fan form's `kept_take_id` is the same fact for that form. §3b's one-take keys grow by this one — PROVISIONAL PB2-1.
2. **The fan form, blank takes.** The SHOWN take stays on the source block whatever it holds — when it is blank the block keeps showing nothing and every other take with text becomes a block below; the act lands (her door's behaviour; P-2). `kept_take_id` names it; the description says the shown take stays. When every OTHER take is blank, or the block has one take, the op refuses `noConvertibleTakes` — her table's sentence ("This block has no other takes with text in them — nothing to turn into blocks.") is true on the wire. Blank others beside convertible ones are skipped and counted (`skipped_blank_takes`).
3. **A locked take; an archived take.** A locked take moves (the op permits it, as `archiveVariant` does): the archived original keeps its lock, the copy is born unlocked — the description says the lock stays with the original; nothing refuses. An archived take named by `take_id` refuses `archivedVariant` — "That take is archived — unarchive it first." — true on the wire (`unarchive_take` is an edit-rung tool), and a fact of a note the client was just allowed to edit (no hidden cause). The fan form never meets an archived take (they ride nowhere).
4. **Her table's sentences on the wire.** `emptyTakeCannotBecomeABlock` ("That take is empty — there's no text to become a block.") reads true. `lastActiveVariant` ("This block has only one take — a block keeps at least one take, so delete the block instead, or divide it (⌘⇧D) to split it into blocks.") reads true too: both roads it names exist on the wire (`delete_block`, `divide_block`), and the wire already speaks this sentence for `archive_take` on a block's last take; the chord is the author's key, said as it is said to her (R-13n-4: a refusal speaks to the client exactly as it speaks to her). PB1-5's departure applied where her sentence described a behaviour FALSE on the wire (a snapping the wire never does); nothing here is false, so her words stand and the wire gets no sentence of its own. The seal's sentence is the wire's standing one for every edit act.
5. **The receipt's Open ›.** One take: Write at the NEW block (her Write door hands the caret to the new block; batch 1's extract precedent, PB1-2). The fan: Write at the SOURCE block (her Write door keeps the caret there; the source still shows what it showed, and the new blocks follow right below it). PROVISIONAL PB2-2.
6. **A measured guard?** No — the grant guard alone. Both operations read every fact they act on inside their own transaction: the one-take form re-reads the named take (`convertibleTake`: live, active, of this block) and copies its text there; the fan form reads the fan and the shown take there. The wire hands them ids only — nothing measured before the act (no offset, no text, no arrangement) — so there is no premise to re-verify. The one-take form's block is resolved from the take before the act: a take's `block_id` never changes after its insert (no operation rewrites it — AR-1's reason for archive-not-move), the op re-checks it inside (`take.blockId == blockID`), and a take dead or no longer placed by then answers the grant guard's not-shared shape first (the guard re-resolves the note from the take on the act's own rows). A take a sync apply adds to the fan between the client's read and the act is converted too — the act's meaning on her door as well — and the answer lists every block it made.

### Provisional calls made here

- **PB2-1 — the one-take answer names the take the source now shows** (`shown_take_id`, every one-take answer; edge 1). (a) always present — built; (b) present only when the shown take moved; (c) none, §3b's five keys.
- **PB2-2 — the receipts' Open ›**: the one-take form opens Write at the new block; the fan form opens Write at the source block (edge 5). (a) as built; (b) the fan form opens at its first new block; (c) both open Takes at the source block, where the archived originals are listed.

### Authored sentences (for her wording pass)

The description and its two argument descriptions (`MCPToolCatalog.takeToBlock`). The undo labels: "‹client›'s move into a block below" (one take), "‹client›'s conversion of takes into blocks" (the fan). The call door's refusals (`MCPWriteTools+TakeBlocks.swift`), verbatim:

- "Pass take_id or block_id, not both: take_id makes that one take a block below its block; block_id makes every other take of the block a block below it."
- "Pass take_id (that take becomes a block right below its block) or block_id (every other take of the block becomes a block below it)."
- (an empty id: the standing "take_id is required." / "block_id is required.")

Every other refusal is the author's own table's sentence through the one chain (edge 4) — none authored here. The receipt words (`MCPPaneCopy.phrase`): "moved a take into a block of its own" / "moved N takes into blocks"; "turned a take into a block of its own" / "turned N takes into blocks" (N the blocks the acts made, summed over a run). The Activity words (`MCPPaneCopy`'s two string tables): refused — "moving a take into a block in ‹note›" (logged on the take), "turning a block's takes into blocks in ‹note›" (logged on the block); landed — "moved a take into a block in ‹note›" / "moved N takes into blocks in ‹note›", "turned a block's takes into blocks in ‹note›" / "turned the takes of N blocks into blocks in ‹note›".

### App-target test types owed a staged run

`-only-testing` TYPE names, all in `App/Variorum/VariorumTests` — none edited by this batch; each walks or speaks something it changed: `MCPWireRefusalSweepTests` (the chain the new roads reach; edge 4 says its counts stay 34 and 76 — the run proves it); `MCPWingFacesTests` (its Activity-line walk meets `take_to_block`); `MCPEditParityFacesTests` and `MCPLibraryParityFacesTests` (their walks over every tool name); `MCPDeliberateFacesTests` and `TutorialMCPChapterTests` (every `MCPWriteAct` case and the catalog's facts); `MCPEditFacesTests` (the edit rung's receipt words, beside the new ones); `MCPHerEditorDoorTests` (the Mac's flush door, which `take_to_block` now asks for). Batch 1's eight (`vx1166-gate-a`) are the same set: one staged window at this batch's tip covers both batches.

### Found, not this batch's

1. **"Blank" is "empty" to both operations** (`takeToBlockBelow`, `takesToBlocks`): a take of only spaces or line breaks becomes a block holding them, on her doors and so on the wire. The one rule is the op's; whether whitespace counts as blank there is hers (her doors and the wire would move together).

## GATE A RAN — batch 1's app-target types (2026-12-03, 12:49:24–12:50:39 MST, claim `vx-1166` by dec3's GO)

In the gate tree `~/dev/variorum-vx-1166-gate` at `03708f5e3` (batch 1's code), `xcodebuild test-without-building`, DerivedData `vx1166-gate`, eight types by `-only-testing:VariorumTests/<Type>`: `MCPWireRefusalSweepTests` · `MCPWingFacesTests` · `MCPEditParityFacesTests` · `MCPLibraryParityFacesTests` · `MCPDeliberateFacesTests` · `TutorialMCPChapterTests` · `MCPEditFacesTests` · `MCPHerEditorDoorTests`.

**GREEN.** One launch: "Test run with 41 tests in 8 suites passed after 9.835 seconds." · `** TEST EXECUTE SUCCEEDED **` · exit 0. No red, no known issue, no skipped line, no "Restarting after unexpected exit". No Variorum instance before or after; no simulator; no dev-store posture change. Load averages 70 at the start and 128 at the end (other sessions' builds); nothing in the window was timing-sensitive. Released and the result line sent to dec3.

Batch 1's app-target evidence is complete. Its use-shaped evidence, the closing wire walk, is still owed.

## SEAM 2 — the architect's check of batch 2 (2026-12-03, 13:10 MST)

**Verified, not trusted.** The tree was clean and every commit pushed (tip `713d2d98d`). I read the Core diff and `MCPWriteTools+TakeBlocks.swift` line by line: the grant guard runs first inside each operation's own transaction; both operations read the take, the fan and the shown take there, so the grant guard is the whole guard, as the implementer ruled on paper; the take's block id read ahead of the act only names the operation, which re-checks it. My own headless re-runs: `MCPTakeToBlockActsTests` 6 tests in 1 suite passed; `MCPTakeToBlockServerTests` + `MCPHerEditorServerTests` + `MCPTwoStoreCatalogServerTests` + `MCPPassageActsServerTests` 37 tests in 4 suites passed. The implementer's whole-target counts (787 in 145; 404 in 43) stand as its claim. Owed: the same eight app-target types at this tip (the next pin window), and the closing wire walk.

**PB2-1 and PB2-2 stand as provisional.** PB2-1 adds one key to §3b's one-take answer (`shown_take_id`); it is the better answer — a client cannot otherwise know what the block reads as after its shown take leaves.

**Its find** (a take of only whitespace becomes a block of whitespace, on her doors too) is ledger row 13: a ticket at the closeout, not this run's to change.

## BATCH 3 — BRIEF (VX-159, the divide forms)

**You are this run's batch 3 implementer.** Read, in full and yourself: this file's §1 (R-1166-3 fixes the shape and says a call without the new arguments answers exactly as today), §2, §3a, §3b's "`divide_block` grown", §3c (P-1166-3, -4, -5, -6), §4, §6, SEAM 1 (AR-1166-1 is yours to build), BATCH 1 — RECORD (its locator rule and its find 1) and SEAM 2; `notes/MCPSpec.md`; `notes/OperationContracts.md`; `notes/SessionResiliencyProtocol.md`. Then the code: `Sources/VariorumMCP/MCPWriteTools+Edit.swift` (the `.divide` job, `cut(in:before:)`), `MCPToolCatalog.swift`'s `divideBlock`, `Sources/VariorumCore/Operations/Operations+MCPEdits.swift` (`divideBlock` and its measured guard), `Operations+Structural.swift` (`divide`, `divideW` and its parking rule, `divideDuplicating`), `Sources/VariorumCore/Domain/KeepOnTopDivide.swift` (both compositions), `Domain/UniqueReplacement.swift` (`locate`), and the existing divide pins (`grep -rln "divide_block\|divideBlock" Tests App/Variorum/VariorumTests`). `set_gathering_lanes` in the catalog is the precedent for a closed object inside a list argument.

**Do not touch `merge_blocks`** — batch 4 owns it.

**Build, a commit per piece:**

1. Your record section at this file's end (`## BATCH 3 — RECORD`, LIVE STATUS first); every commit message ends `Part of VX-159`.
2. **The unchanged-call pins, FIRST, before any product line changes** (§4): through a real session, today's `divide_block` call on a single-take block and on a fanned block — the whole answer, byte for byte — and today's three refusal sentences (the words found nowhere; found more than once; the block already begins there). Commit them green on the untouched tree. They stay green, unedited, to the end of the batch.
3. AR-1166-1: `divide_block`'s cut read through `UniqueReplacement.locate`. A cut inside a character speaks batch 1's inside-a-character sentence where it reached the operation's `invalidCut` words: a pin that is red before the change (verified by revert, the revert named in your record first). If piece 2's pins show ANY other difference between the two counting rules, stop and report before choosing.
4. Core, its own commit: `guardedBy:` on `divideDuplicating` (default nil, run first inside the transaction); her doors unchanged, existing pins green unmodified.
5. Core: the wire body grows the two presets and the per-take form (one function with a form argument, or siblings beside `divideBlock` — your choice, said in the record), each ONE undo entry under the client's divide label, each under a measured guard that re-verifies inside the act's transaction everything the composition was built from (the live active fan's ids and texts, and the rendered take — today's guard is the model); the state-transition suite of §4 for every form.
6. The MCP target: the declaration (`takes`, `cuts` — each entry a closed object), the parse (every form refusal said before any decision), the perform body, the refusal words, the null tables at the depth the schema describes, the answers of §3b, the two-store arms, the catalog pins, the server suite.
7. The app's side: whatever compiles against the change, and the refusal sweep's rows for every `OperationError` the new roads can now reach (`divideSideWouldBeEmpty`, `invalidCut` and the rest — batch 1 moved one row by proof; do the same honest accounting). `xcodebuild build-for-testing` headless; name every app-target TYPE owed a staged run.

**The edges to settle on paper before code** (each verdict in your record; a fork the spec does not settle comes back to the architect first):

- **Whose take is it?** A `cuts` entry's `take_id` is judged by membership in THIS block's live active fan alone: an id that is not such a take gets one sentence, the same whether the id names nothing, an archived take, or a take somewhere the client cannot reach. Never look up where else an id lives (§3a law 4).
- The per-take form on a block with ONE take: `divideW` would release the block and mint two fresh ones where the plain divide keeps the block as its first half. Which does the wire do, and why (P-1166-5's spirit is that a form on a fanless block is the plain act).
- `whole_on` for an empty take (the operation refuses an empty take's cut), and the words. An entry whose quoted words begin the take (a cut at its very start): the words, naming `whole_on: "second"`.
- Every named take riding to one side (`divideSideWouldBeEmpty`): whether her table's sentence reads true on the wire.
- Which keys each new form's answer carries beside the two block ids (P-1166-4: counts), and whether `takes: "top"` passed explicitly is byte-identical to the call without it (it must be).
- `takes: "both"` and `divideDuplicating`'s own contract: what it does with archived takes, locks and labels, and what the answer should count.
- A sensible cap on `cuts` (the door's other lists cap at 200) and its sentence.
- Which take anchors each side's shown take in the per-take form when the block's rendered take is not among the entries (`displayedVariantID` nil keeps the rendered take; an entry-less rendered take stays behind — say what each new block then shows).

**Your premise check.** This brief was written from a reading of the code, not a build: where a premise is wrong, say so in your record and follow the code and the spec.

**Done means:** every piece committed and pushed; piece 2's pins green and unedited; `swift test` green for every suite you touched, the whole `VariorumMCPTests` target and the Core suites over the operations you changed (counts named, skipped lines read); the app target builds for testing; your record lists the authored sentences, your provisional calls with options, the app-target types owed a staged run, and anything found that is not this batch's. Your final message summarizes the record; the record is the deliverable.

## BATCH 3 — RECORD

*The implementer's working record (an `opus-implementer` session, stopped once for the architect at SEAM 2b and resumed in the same session) — DONE: every piece committed and pushed. **Not done by this batch:** no `xcodebuild test` run (the app-target types below are owed a staged run, the orchestrator's to ask of dec3); no walk (the run's closing wire walk follows batch 5); the phone target not built (Core's changes are additive — a defaulted guard parameter, a public fan read, a new arrangement function and enum, new result fields; today's `divideBlock(_:cut:…)` signature unchanged); `merge_blocks` untouched (batch 4); no canon, guide or `notes/OperationContracts.md` line (§3d, batch 5) — `divideDuplicating`'s line owes its wire pointer clause there (ledger row 12).*

### LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | This record; the commit trailer `Part of VX-159` | DONE (this commit) |
| 2 | The unchanged-call pins, FIRST, green on the untouched tree: today's `divide_block` on a single-take and a fanned block (the whole answer, byte for byte) and today's three refusal sentences | DONE (this commit) — new suite `MCPDivideUnchangedCallServerTests` (3 tests: the single-take answer, the fanned answer with an empty take staying behind — each byte for byte, with its receipt and its one undo — and the three sentences on both blocks, nothing written). Run on the untouched tree (tip a8eb1827b's product code): 3 tests in 1 suite passed, 0 skipped. These stay UNEDITED to the batch's end |
| 3 | AR-1166-1 as revised at SEAM 2b: today's counting rule factored into ONE core (`MCPWriteTools.cutOccurrence`, nothing it counts changed) for every `second_half_starts_with`; the operation's `invalidCut` on the shown take said in its true words — inside a character (P-1166-6), only spaces or line breaks before (P-1166-7) | DONE (this commit) — new suite `MCPDivideFormsServerTests`, its first three tests: the inside-a-character sentence on four blocks (an accent, a family emoji's joiner — row (B) —, a flag, one and fanned), the begins-there sentence on a block with one take and a fanned one, and the seal and a locked take still speaking first (green on both trees — the change's reach). Written before the fix and run on it: 2 of 3 RED, 6 issues, each "Refused: invalidCut(…)"; after the fix, with piece 2's pins: 6 tests in 2 suites passed, 0 skipped. The revert check after this commit is named below |
| 4 | Core: `guardedBy:` on `divideDuplicating` (default nil, first inside the transaction); her doors unchanged | DONE (this commit) — `swift build` clean; `StructuralDivideDuplicatingTests` + `StructuralDivideTests` unmodified: 42 tests in 2 suites passed, 0 skipped |
| 5 | Core: the wire body grows the presets (`bottom`, `both`) and the per-take form, each ONE undo entry under the client's divide label, each under a measured guard; the state-transition suite | DONE (this commit) — ONE function with an arrangement argument: `Operations.divideBlock(_:arranging:measuredFan:shownTakeID:expectedText:undoLabel:guardedBy:)` over `MCPDivideArrangement` (`.shown(cut:others: .onTop / .below / .copiedToBoth)`, `.perTake([take id: .at(offset) / .wholeOnFirst / .wholeOnSecond])`); today's `divideBlock(_:cut:…)` reads the fan as before and calls it with `.shown(…, .onTop)` — the same road, the same guard. `MCPDivideResult` grows `keptBelow`, `copiedToBoth`, `cut`, `wholeOnFirst`, `wholeOnSecond` (an explicit init, every new count defaulting to 0). `Queries.liveActiveFan` is the one fan read (`Operations.liveActiveFan` calls it), so the wire measures in the fan the guard re-checks. New suite `MCPDivideFormsActsTests` (6 tests: keep-below's rows, labels and lineage; copy-to-both's rows, comments and the archived take staying; the per-take form's placements and anchors, the shown take named and not; every arrangement on a one-take block the plain divide, a locked take refusing; a stale composition or a refusing guard rolling the whole act back, no entry). Run: `MCPDivideFormsActsTests` + `MCPEditActsTests` 20 tests in 2 suites passed, 0 skipped |
| 6 | The MCP target: declaration (`takes`, `cuts`), parse, perform, words, null tables, answers, two-store arms, catalog pins, server suite | DONE — landed at 4861d6acf: the declaration (`takes` enum; `cuts` a closed object list, 1–200; `required` now `block_id` alone), `EditJob.divide(blockID:form:)`, the new file `Sources/VariorumMCP/MCPWriteTools+DivideForms.swift` (parse, perform, every word, the per-entry placements on the one counting core), `cuts` and `whole_on` classified in `MCPNullIdentifiers.otherKeys`; `MCPDivideFormsServerTests` grows to 10 tests (top passed = the call without takes byte for byte; bottom and both with their counts and the plain divide on one take; the per-take form and its one-take plain divide; every call-door refusal, the schema at the entry's depth — VX-606 and VX-396; every entry refusal, a hidden or archived take reading as an id naming nothing; the rung and hidden-equals-missing; the once grant). Runs: `MCPDivideFormsServerTests` 10 tests passed; the touched neighbours (`MCPDivideUnchangedCallServerTests`, `MCPNullIdentifierTests`, `MCPServerTests`, `MCPEditServerTests`, `MCPWriteServerTests`, `MCPUndeclaredArgumentsServerTests`, `MCPWireNeutralityTests`, `MCPHerEditorServerTests`, `MCPWriteDigestServerTests`, `MCPTwoStoreCatalogServerTests`, `MCPNullCharacterServerTests`) with the new suite's first 3: 96 tests in 13 suites passed, 0 skipped. Then (this commit): four two-store arms (`MCPTwoStoreCatalogArms`, after the tray's arms — work's block back from the tray divided `takes: "bottom"`, the plain divide, LANDED; a `cuts` entry naming a hidden take, the membership sentence; a hidden block in each form, the one shape — the answer table read: each as intended), `MCPTwoStoreCatalogServerTests` 2 tests passed; a her-editor pin `aWirePerTakeDivideCutsHerLatestText` and the per-take form in the flush list (`MCPHerEditorServerTests` 21 tests passed, 0 skipped). The flush-first mutation check ran RED as expected and is restored (Behavioural revert, below). DONE (4861d6acf, fc2bf2859, this commit) |
| 7 | The app's side: the refusal sweep's honest accounting; `xcodebuild build-for-testing`; the app-target types owed a staged run | DONE (this commit) — nothing in the app compiled against the changed signatures (no app file names `EditJob`, `MCPDivideResult` or the job's old case; the receipt, Activity and undo words are the `.divide` act's, unchanged). The refusal sweep (`MCPWireRefusalSweepTests`, edited — A JUSTIFIED EDIT): every `OperationError` the divide roads can throw, accounted — `lockedPost`, `lockedVariant` (the plain divide on a locked take), `bufferChangedSinceGesture`, `blockNotPlaced`, `variantNotFound`, `archivedVariant` stay WALKED (her words true on the wire, or met on other roads); `divideSideWouldBeEmpty` (edge 4) and `invalidCut` (P-1166-6/7 say both of its facts in the wire's words on the top-level road and the per-take form checks them first; batch 1's tools pre-empt it) move from the walk to the by-hand set; `noMarkedVariants`' proof grows to the per-take form (the parse refuses an empty `cuts`). Counts: unspoken 34 → 36 (16 graph + 15 by hand + 1 posture + 4 by their tool), walked 76 → 74. `xcodebuild -scheme Variorum -destination 'platform=macOS' -derivedDataPath DerivedData/vx1166 build-for-testing` from `App/Variorum/`: first run failed on the sweep's own edit (a concatenated `#expect` message is no `Comment`), fixed to one literal; second run ** TEST BUILD SUCCEEDED **, 0 errors, no warning in a touched file |
| 8 | The closing runs: every touched suite, the whole `VariorumMCPTests` target, the Core suites over the changed operations | DONE (this commit) — the whole `VariorumMCPTests` target (`swift test --filter 'VariorumMCPTests\.'`): **801 tests in 147 suites passed**, 0 skipped, no failure (batch 2's 787 in 145 + the 3 unchanged-call pins + the 10 forms tests + 1 her-editor pin; 2 new suites). The Core suites over every changed operation and read (`CommentTravelTests`, `InvariantSweepTests`, every `Lineage…Tests`, every `MCP…ActsTests`, `NoteTrayTakesTests`, `PoolTrayQueryTests`, `PurgeOpsTests`, `RecoveryOpsTests`, `RedoStackTests`, `RestoreCostTests`, every `Structural…Tests`, the `Trash…Tests`, `VX1110FamilyScanTests`, every `Undo…Tests`, `SyncConvergenceTests`, `MCPUndoDivergenceTests`, `UniqueReplacementTests`): **636 tests in 62 suites passed**, 0 skipped. After them a comment pass over the batch's sources (one pointer each; a ladder id dropped from a moved doc); `MCPDivideFormsServerTests`, `MCPDivideUnchangedCallServerTests`, `MCPDivideFormsActsTests`, `MCPEditActsTests` re-run: 33 tests in 4 suites passed. Piece 2's pins: `git diff 1484d8d38 HEAD` on their file is empty — unedited, green throughout |

### Behavioural revert

None in flight. Piece 6's flush-first mutation check (named at fc2bf2859 before it ran): with `EditJob.flushesHerEditorFirst` answering `false` for `.divide`, `MCPHerEditorServerTests` went RED — 21 tests, 4 issues: `everyListedActAsksForHerFlushByName` (1), `aWireDivideCutsHerLatestTextAndNothingReadsTwice` (1), `aWirePerTakeDivideCutsHerLatestText` (2 — its entry's words found nowhere in the stored take, so nothing divided); restored by `git checkout HEAD -- Sources/VariorumMCP/MCPWriteTools+Edit.swift`, `git diff` clean after.

Piece 3's revert check (named here before it ran, at fb713ce75): `Sources/VariorumMCP/MCPWriteTools+Edit.swift` checked out from f16c372e3 (the pre-fix text) and `MCPDivideFormsServerTests` + `MCPDivideUnchangedCallServerTests` run — RED as expected: 6 tests in 2 suites, 6 issues, all in `aCutInsideACharacterSaysSo` (4) and `quotedWordsAfterOnlySpacesSayTheBlockBeginsThere` (2), each answer "Refused: invalidCut(…)"; the unchanged-call pins and the seal-and-lock pin green. Restored by `git checkout HEAD -- Sources/VariorumMCP/MCPWriteTools+Edit.swift`; `git diff` clean after.

### Premise check (the brief against the code)

- `divideBlock(_:cut:shownTakeID:expectedText:undoLabel:guardedBy:)` is as the brief says: one take → `divide`, a fan → `KeepOnTopDivide.compose` → `divideW`; its measured guard re-reads the live active fan (ids and texts) and the rendered take (id and text) inside the act's transaction. `divideDuplicating` took no guard (piece 4 gives it one). `KeepOnTopDivide.compose(keepBelow:)` exists.
- `divideW` copies marked takes, so a LOCKED take is no refusal there (a parked take keeps its label; cut halves mint unlabelled); `divideDuplicating` likewise copies a locked shown take. Only the plain `divide` refuses a locked take (`ensureEditable`). The seal is `placedContext`'s for all three.
- Her own ceremony door REFUSES on a block with one take (`FannedDefaultsCopy.divideCeremonyNeedsAFan`: "This block has one take — ⌘⇧D divides it in place. Divide choosing takes is for arranging a fan's takes across the two new blocks."); `divideW` itself accepts one (release-A semantics). This is why the per-take form on a one-take block is a question (below).
- `divideSideWouldBeEmpty`'s words are Mac-local (`OpsRefusalCopy.macWords`) and name the sheet's controls ("Every checked take is parked at the same end … park one at the other end") — not true on the wire.
- The receipt (`.divide`, "divided a block"), the Activity words ("dividing a block in ‹note›" / "divided a block in ‹note›") and the undo act (`MCPWriteAct.divide`, "‹client›'s divide") exist; every new form lands as that act, so `MCPPaneCopy` needs no new words.
- `read_note` with `with_ids: true` lists every live active take of each block (`take_id`), so a `cuts` entry's ids and texts are readable by the client.
- `requiredText` refuses a blank `second_half_starts_with` ("second_half_starts_with is required.") — today's answer for an all-whitespace locator.

### The two counting rules, side by side (a throwaway probe, never committed)

`MCPWriteTools.cut(in:before:)` (today: Foundation's `.literal` search, stepping one Character past each match) against `UniqueReplacement.locate` (every byte occurrence, overlaps counted) on the untouched tree. The log is kept at the scratchpad's `b3-probe-kept.log`; the rows:

| Text · quoted words | Today | `locate` |
|---|---|---|
| ordinary prose, found once / twice / nowhere / another case / holding U+0000 / NFC against NFD either way | the same offset, or the same refusal | identical |
| a decomposed "é" quoted from its base letter (`cafe\u{301}` · `e\u{301} au`) | offset 3 | found at 3, on a character boundary — identical |
| one occurrence that begins INSIDE a character (`e\u{301}e\u{301}` · `\u{301}e`; `cafe\u{301}` · `\u{301} au`; CRLF · `\nThere`; a flag pair; a skin tone) | the offset inside the cluster → the operation's `invalidCut` words | found, off a character boundary → **AR-1166-1's case** |
| (B) several occurrences, ALL inside characters (a ZWJ family emoji · `\u{200D}`) | counts 1 (the Character step skips the rest) → `invalidCut` words | 2 → "appears more than once" |
| (C) one occurrence ON a character boundary plus another inside that same character (`Hi.\n\u{301}\u{301}` · `\u{301}`; equally a family emoji `👨‍👨‍👧` quoted as `👨`) | counts 1 → **the cut LANDS** at offset 4 | 2 → "appears more than once" — **a call that lands today would refuse** |

The unchanged-call pins (piece 2) show no difference. (B) and (C) are both rooted in an occurrence that begins inside a character, but (C) turns a call that LANDS today into a refusal — beyond AR-1166-1's one refusal-wording change, so it is QUESTION Q1 below and piece 3 waits on it.

### The edges, settled on paper

1. **Whose take is it?** A `cuts` entry's `take_id` is judged only by membership in the block's live ACTIVE fan, read after the block's decision (and re-verified by the measured guard inside the act). Anything else — an id naming nothing, an archived take of this block, a take elsewhere the client may or may not reach — gets ONE sentence naming the entry: "cuts[i].take_id isn't one of this block's takes — each entry names one of its takes as read_note with with_ids: true lists them. Nothing was written." No lookup elsewhere, so the answer is a pure function of the reachable block (§3a law 4).
2. **The per-take form on a block with ONE take** — QUESTION Q2 below (the spec does not settle it).
3. **An empty take named at all** (either key) refuses before its locator is read: "cuts[i] names an empty take — it has no words to send to either block. Leave it out: a take not named stays with the original block. Nothing was written." **Quoted words that begin the take** (offset 0, or nothing but spaces and line breaks before them — the seam trim would leave the first half empty): "cuts[i].second_half_starts_with begins the take — a cut needs words before it. To send the whole take to the second block, use whole_on: "second". Nothing was written."
4. **Every take riding to one side** (`divideSideWouldBeEmpty`): her Mac sentence names the sheet's controls ("checked", "parked") and is not true on the wire. The wire says it first, at the parse — a fact of the arguments alone (no cut entry, and every `whole_on` the same side): "Every entry in cuts sends its take whole to the ‹first|second› block, so the other block would have no take — cut at least one take (second_half_starts_with), or send one whole to the other block." Past the parse, every cut entry splits its take (the checks of edge 3), so both sides are born with a take: the case becomes unreachable on the wire, proven by hand — the refusal sweep's honest accounting moves it from the walked set to the by-hand set (piece 7).
5. **The answers** (P-1166-4: counts). Today's call and `takes: "top"` passed explicitly share ONE road and answer today's keys byte for byte (`note_id`, `first_block_id`, `second_block_id`, `kept_on_top`, `stayed_behind`). `takes: "bottom"`: `note_id`, `first_block_id`, `second_block_id`, `kept_below`, `stayed_behind` (the same composition's empty takes that cannot park). `takes: "both"`: `note_id`, `first_block_id`, `second_block_id`, `copied_to_both`. The per-take form: `note_id`, `first_block_id`, `second_block_id`, `cut`, `whole_on_first`, `whole_on_second`, `stayed_behind` (the live active takes not named). Each form's keys are constant whatever the fan (a block with one take answers the form's keys with zero counts).
6. **`takes: "both"` and `divideDuplicating`'s contract.** Every other ACTIVE take is copied whole onto both blocks with fresh ids, labels riding, never born locked, commits never copied, empty takes included; archived takes stay with the original; the shown take's halves lead each side and are each side's shown take. `copied_to_both` counts the other active takes copied (one count, each copied twice). A locked shown take on a fanned block is copied, not refused (her door's semantics), as top and bottom do.
7. **A cap on `cuts`**: the door's standing list cap, 200 (`MCPWriteTools.listCap`), stated in the description and the schema's `maxItems`; past it, at the parse: "cuts holds at most 200 entries (this call named N)." (`note_ids`' register.)
8. **Which take each new block shows** (the per-take form; `displayedVariantID` nil keeps the block's RENDERED take as the anchor): when the rendered take is cut, each new block shows its half; when it rides whole, its block shows it and the other block shows its first contributing take in fan order; when the rendered take is not named (it stays behind with the original), each new block shows its first contributing take in fan order. The description says so in one clause; the answer stays counts (P-1166-4).
9. **The measured guard, for every form**: today's, unchanged in kind — inside the act's transaction, the live active fan's ids AND texts equal the fan the wire measured in (every per-take offset is positional in its own take's text; a whole ride parks at its take's length), and the rendered take is still the measured one with the measured text; anything moved refuses as `bufferChangedSinceGesture`. The wire passes the fan it measured in (one read after the decision), so the guard checks what was measured, not a second read.
10. **The form refusals at the call door** (before any decision): `cuts` with `second_half_starts_with` or `takes` (a mixed form); `cuts` empty; an entry with both or neither of its two keys; `whole_on` not "first"/"second"; a take named twice; `takes` not "top"/"bottom"/"both"; a blank locator in an entry. A call with neither form is today's call missing its locator and answers today's "second_half_starts_with is required."
11. **The per-take locator** — RULED at SEAM 2b (Q1), replacing the draft: every `second_half_starts_with` the tool reads, top-level and per entry, counts by today's rule (`MCPWriteTools.cutOccurrence`, factored out of `cut(in:before:)` with nothing it counts changed); `UniqueReplacement.locate` is not used by this tool. A `cuts` entry speaks today's three facts with its path and "that take's text" — found nowhere, found more than once (no count named; the rule stops at two), the words begin the take (edge 3's sentence) — and the inside-a-character fact in batch 1's sentence with its path. The top-level road keeps today's three sentences byte for byte.
12. **The whitespace-led cut on today's call and the presets** — RULED at SEAM 2b (Q3 (b), P-1166-7): where only spaces or line breaks stand before the quoted words, the call answered the operation's `invalidCut` sentence; it now answers "The block already begins there — a divide needs text before the cut." The per-take form says edge 3's sentence for the same fact. **How both wording changes are built (piece 3):** the top-level road says them only where the operation REFUSED `invalidCut` on the shown take (`MCPWriteTools.invalidCutWords`, read on the measured text after the refusal) — so a seal or a locked take, which the operation says first, keeps its place exactly as before (pinned), and nothing else about today's call moves. The per-take form, being new, says its facts before the act (batch 1's order).

### Questions for the architect — RULED at SEAM 2b

Q1: none of the options as written — `divide_block` keeps today's counting rule for every `second_half_starts_with` (edge 11); the inside-a-character sentence stands where `invalidCut` spoke (P-1166-6); the two wire counting rules go to her as P-1166-8. Q2: (a), the plain divide (P-1166-5 widened). Q3: (b) (P-1166-7, edge 12). The questions as asked, kept:

- **Q1 — the counting difference (C).** With `UniqueReplacement.locate` as the one locator, a quoted second half whose bytes occur once on a character boundary and again inside that same character (`\u{301}` in `Hi.\n\u{301}\u{301}`; `👨` in `👨‍👨‍👧`) refuses "appears more than once" where today the cut lands; and (B) several occurrences all inside characters say "appears more than once" where today `invalidCut`'s words speak. Options: (a) `locate` whole — the one rule batch 1's tools already speak; the bytes really do occur twice, so today's landing contradicts the tool's own description ("those words must appear exactly once in that text"); both changes logged under P-1166-6, widened. (b) today's Character-stepping count kept for the preset forms (today's call), `locate` for the per-take form only — two counting rules on one tool. (c) `locate` counting only occurrences that begin on a character boundary — a third variant of the rule, unlike batch 1's. **Proposal: (a).**
- **Q2 — the per-take form on a block with ONE take.** Options: (a) the plain divide (P-1166-5's spirit — her ⌘⇧D; the block keeps its id as the first half; `{take_id, second_half_starts_with}` is today's call in another spelling, answered in the per-take form's keys with `cut: 1`; a lone `whole_on` entry is already refused at the parse, every take to one side). (b) `divideW` as §3b's letter says — release-A semantics (the original preserved whole in lineage, two fresh blocks), which the operation accepts deliberately but her doors never do on a fanless block. (c) refuse in words, as her ceremony door does ("This block has one take — divide it with second_half_starts_with, without cuts."). **Proposal: (a).**
- **Q3 — the whitespace-led cut** (edge 12; not gating, built as (a) unless ruled). (a) Left as today on the presets (her `invalidCut` sentence); (b) the presets, today's call included, say "The block already begins there — a divide needs text before the cut." there too — a second refusal-wording bend of R-1166-3, P-1166-6's sibling.

**Resumed after the rulings** (the same session, by the orchestrator's message): piece 3 built as ruled; pieces 5–8 follow.

## SEAM 2b — the architect's rulings on batch 3's three questions (2026-12-03, 13:25 MST)

The implementer stopped where the brief told it to, with the unchanged-call pins green on the untouched tree (`1484d8d38`), `divideDuplicating`'s guard (`35180d3c9`), and a probe of the two counting rules in its record. The rulings:

**Q1 — AR-1166-1 is revised: `divide_block` keeps today's counting rule, everywhere it reads `second_half_starts_with`.** The probe's row (C) is a call that lands today and would refuse under `UniqueReplacement.locate`. Her R-1166-3 says a call without the new arguments answers exactly as today; turning a landing call into a refusal is not the architect's to bend, so none of the implementer's options (a), (b), (c) is taken as written. Instead:

- `cut(in:before:)`'s count (Foundation's literal search, stepping one character past each match) becomes one small counting core, and it is THE rule of `second_half_starts_with` in this tool: the top-level locator (today's call and all three presets) and every `cuts` entry's locator read through it. One tool, one meaning for one argument name. `UniqueReplacement.locate` is not used by `divide_block`.
- The top-level road keeps today's three sentences byte for byte (piece 2's pins). A `cuts` entry speaks the same three facts with its path and "that take's text": found nowhere; found more than once (no count named — today's rule stops at two); the words begin the take (edge 3's sentence, naming `whole_on: "second"`).
- The one wording change AR-1166-1 kept: where the one counted occurrence begins inside a character — the probe's rows "one occurrence inside a character" and (B) — the tool speaks batch 1's inside-a-character sentence where it reached `invalidCut`'s words. Red on old, by revert, on the top-level road. P-1166-6.
- The wire's two counting rules (bytes for `edit_take`, `extract_block`, `move_span_to_take`; characters for `divide_block`) stand side by side and go to her as P-1166-8.

**Q2 — (a), the plain divide.** The per-take form on a block with one take, naming that take with a cut, is today's divide in another spelling: the block keeps its id as the first half, answered in the per-take form's keys with `cut: 1`. A locked take there refuses as today's call does. P-1166-5, widened.

**Q3 — (b): the whitespace-led cut says the sentence that is true of it.** On today's call and the presets, quoted words with only spaces or line breaks before them answer "The block already begins there — a divide needs text before the cut." where they reached `invalidCut`'s words. A refusal's wording, nothing lands either way; red on old, by revert. P-1166-7. The per-take form keeps edge 3's sentence for the same fact.

**The edges as settled in BATCH 3 — RECORD stand**, with edge 11 replaced by Q1's ruling above and edge 12 by Q3's. Edge 4's accounting is right: with at least one cut entry, or `whole_on` entries on both sides, each new block is born with a take, so `divideSideWouldBeEmpty` is said at the parse and is unreachable past it.

**What piece 3 is now:** the counting core factored out of `cut(in:before:)` with no change to what it counts; the inside-a-character check and the whitespace-led check added on the top-level road, each with a red-on-old pin verified by revert; piece 2's pins green and unedited throughout.

### App-target test types owed a staged run

`-only-testing` TYPE names, all in `App/Variorum/VariorumTests`: `MCPWireRefusalSweepTests` (EDITED — the two moved rows and the counts 36 and 74; its walk is the proof the edit is honest); `MCPHerEditorDoorTests` (the Mac's flush door, which `divide_block` asks for in every form); `TutorialMCPChapterTests` (the catalog's facts, `divide_block`'s grown description among them); `MCPEditParityFacesTests` and `MCPLibraryParityFacesTests` (their walks over every tool name and declaration); `MCPDeliberateFacesTests`, `MCPEditFacesTests` and `MCPWingFacesTests` (the act enum, the edit rung's receipt words, the Activity walk — unchanged words, run with the rest). The same eight as batches 1 and 2: one staged window at this batch's tip covers all three batches.

### Provisional calls made here

The run's P-1166-5 (widened), -6, -7 and -8 are built as SEAM 2b ruled. Beside them, each the most spec-defensible option, none gating the core:

- **PB3-1 — each form's answer keys** (edge 5): today's keys for `top` and the call without `takes`; `kept_below` + `stayed_behind` for `bottom`; `copied_to_both` for `both`; `cut`, `whole_on_first`, `whole_on_second`, `stayed_behind` for `cuts` — constant per form, zeros on a one-take block. (a) as built; (b) every form carries every count key.
- **PB3-2 — `cuts` capped at 200** (edge 7, the door's standing list cap). (a) 200 — built; (b) no cap below the block's own fan.
- **PB3-3 — an entry's take is judged by the block's live active fan alone** (edge 1): an archived take of this block reads as an id naming nothing ("isn't one of this block's takes"). (a) as built; (b) an archived take of the block gets its own sentence (`unarchive_take` first).
- **PB3-4 — the per-take refusals say their facts BEFORE the act** (batch 1's order), so a sealed note hears an entry's locator refusal ahead of the seal; the top-level road says its two new sentences only where the operation refused `invalidCut`, so the seal and a locked take keep their place there (pinned). (a) as built; (b) the per-take form too says its facts only after the operation refuses.

### Authored sentences (for her wording pass)

`divide_block`'s description and its argument descriptions (`MCPToolCatalog.divideBlock`: `second_half_starts_with`, `takes`, `cuts`, and the entry's `take_id`, `second_half_starts_with`, `whole_on`). No new undo label, receipt or Activity words — every form lands as the `.divide` act ("‹client›'s divide", "divided a block"). The refusals, verbatim (`MCPWriteTools+DivideForms.swift`, `‹i›` the entry's index, `‹path›` = `cuts[‹i›]`):

- (top-level, P-1166-7) "The block already begins there — a divide needs text before the cut." — today's own sentence, now also where only spaces or line breaks stand before the words; (top-level, P-1166-6) batch 1's "second_half_starts_with begins inside a character (a letter and its accent, an emoji) — quote whole characters. Nothing was written."
- "Pass cuts, or second_half_starts_with (with takes), not both: second_half_starts_with cuts the block's shown take; cuts places each take you name."
- "takes must be "top", "bottom" or "both"."
- "cuts needs at least one entry: {take_id, second_half_starts_with} or {take_id, whole_on}." · "cuts must be an array." · "cuts holds at most 200 entries (this call named N)."
- "‹path› must be an object: {take_id, second_half_starts_with} or {take_id, whole_on}." · "‹path›.take_id is required." · "‹path›.‹key› must be a string."
- "‹path› gives both second_half_starts_with and whole_on — an entry either cuts its take or sends it whole."
- "‹path› needs second_half_starts_with (where its take is cut) or whole_on ("first" or "second": the block it goes to whole)."
- "‹path›.whole_on must be "first" or "second"." · "‹path›.second_half_starts_with can't be blank: the words the second block begins with, quoted as they stand in the take."
- "‹path›.take_id names the same take as cuts[‹j›] — each take goes in one entry."
- "Every entry in cuts sends its take whole to the ‹first|second› block, so the other block would have no take — cut at least one take (second_half_starts_with), or send one whole to the other block."
- "‹path›.take_id isn't one of this block's takes — each entry names one of its takes, as read_note with with_ids: true lists them. Nothing was written."
- "‹path› names an empty take — it has no words to send to either block. Leave it out: a take not named stays with the original block. Nothing was written."
- "‹path›.second_half_starts_with isn't in that take's text (read_note with with_ids: true gives it). Nothing was written." · "‹path›.second_half_starts_with appears more than once in that take's text — give more of it. Nothing was written."
- "‹path›.second_half_starts_with begins the take — a cut needs words before it. To send the whole take to the second block, use whole_on: "second". Nothing was written." · "‹path›.second_half_starts_with begins inside a character (a letter and its accent, an emoji) — quote whole characters. Nothing was written."

### Found, not this batch's

1. **`fannedBlock` is unreachable on the wire too, and still walked** by the refusal sweep: `divide_block` calls the plain `divide` only when the measured fan holds one take, and a take arriving since refuses as `bufferChangedSinceGesture` in the measured guard first — true before this batch as well (today's guard). Its walk is harmless (her words are worded, never a raw case); a later sweep pass may move it to the by-hand set with that proof.
2. **The fan read had three homes** (`Operations.liveActiveFan`, `divideWRows`, `divideDuplicating` inline): this batch made `Queries.liveActiveFan` the one read for the MCP road and `Operations.liveActiveFan`; the two operations' inline copies are unchanged (not this batch's to refactor).


## THE RIDER VX-1176 (seated 2026-12-03, mid-run, at her word relayed by dec3)

**Her routing word, verbatim (recorded on the ticket and in `notes/plans/fixes/vx-1162-doc-residuals.md`, round 1's F3 disposition):** "message the coordinator dec3 to tell one of the MCP sessions about this ticket so they can add it / handle it." dec3 chose this run (the subject is the note-edit wire, and this run already edits MCPSpec). Her kickoff pick R-1166-2, "None ride", was about the riders offered then; this one is hers, later. Verified before seating: the ticket's own text and VX-1162's record both carry her words. Seated as a sub-issue of VX-1166; the roster is now five.

**VX-1176 (Low · Debt · MCP · Confirmed).** The wire's `restore_commit` writes the same before/after savepoint bracket as `edit_take` (`Operations+MCPNoteEdits.swift`: a before auto-commit when the take is dirty, an after at +1 ms), and canon lags: AppSpec §9's quiet-auto-commits list names only the `edit_take` bracket, and `notes/MCPSpec.md` says only "a commit restored (insured by before/after commits)". The fix is canon wording, exactly the ticket's two places: one phrase in §9's MCP item naming both brackets, and MCPSpec's line. No code. It rides batch 5 (words and canon). The fixing session reads `notes/MCPSpec.md` in full first.

**Noted beside it, not in the ticket's two places:** OverallModel §3 names "the MCP door's `edit_take` bracket" in its own list of insurance occasions and points at AppSpec §9 for the full list. Whether that sentence should also name the restore bracket is a flag for her in the handoff, not a line this run changes.

## SEAM 3 — the architect's check of batch 3, and main merged in (2026-12-03, 14:05 MST)

**Verified, not trusted.** The tree was clean and every commit pushed (tip `ab014333f`). The unchanged-call pins are byte-identical to the commit that wrote them on the untouched tree (`git diff 1484d8d38 HEAD` on `MCPDivideUnchangedCallServerTests.swift` is empty). I read `Operations+MCPEdits.swift`'s diff and `MCPWriteTools+DivideForms.swift`'s parse and perform bodies line by line:

- One measured guard for every arrangement, inside the act's transaction: the live active fan's ids and texts as measured, and the rendered take with its text.
- The fan and the shown take are read only inside the decided body; a `cuts` entry's take is judged by the block's own fan alone, so every per-take refusal is a fact of the block the client was just allowed.
- Every `second_half_starts_with` reads through the one counting core (`cutOccurrence`), today's rule; `UniqueReplacement.locate` is not used by this tool (seam 2b's Q1).
- On the shown-take road the wire translates only the operation's `invalidCut` on the shown take, so a seal or a locked take still speaks first.
- A block with one take takes the plain divide in every form (Q2).

**Main merged in:** `ed28a8fcd` merges `0b46e4c0e` (VX-1162, PR #54) — clean, no conflict. On the merged tree, headless: `UndoLabelVocabularyTests` with `MCPDivideFormsActsTests`, `MCPTakeToBlockActsTests`, `MCPPassageActsTests`, `UndoStackTests`, `RedoStackTests`: 68 tests in 7 suites passed. `MCPDivideFormsServerTests`, `MCPDivideUnchangedCallServerTests`, `MCPTwoStoreCatalogServerTests`, `MCPHerEditorServerTests`, `MCPEditServerTests`: 46 tests in 5 suites passed. The undo-label pin scans every literal label for a model word; this run's four labels speak of takes and blocks, and the merged file carries VX-1160's label beside them with nothing to reconcile by hand. The implementer's whole-target counts (801 in 147; 636 in 62) stand as its claim, taken before the merge-in.

**PB3-1…4 stand as provisional.** Its two finds: ledger row 15 (the sweep's `fannedBlock` row, older than this run), and the inline copies of the fan read inside `divideWRows` and `divideDuplicating`, which this run leaves alone.

## BATCH 4 — BRIEF (VX-159, the merge forms)

**You are this run's batch 4 implementer.** Read, in full and yourself: this file's §1 (R-1166-3 fixes the shape and says a call without the new arguments answers exactly as today), §2, §3a, §3b's "`merge_blocks` grown", §3c, §4, §6, BATCH 3 — RECORD and SEAM 2b and SEAM 3 (batch 3 grew `divide_block` the same way; its record is your nearest precedent); `notes/MCPSpec.md`; `notes/OperationContracts.md`; `notes/SessionResiliencyProtocol.md`. Then the code: `Sources/VariorumCore/Operations/Operations+MCPEdits.swift` (`mergeBlocks`, its measured guard, and batch 3's `divideBlock(_:arranging:…)`), `Operations+Structural.swift` (`merge`, `mergeCeremony`, `MergePairing` and its joins), `Sources/VariorumCore/Domain/CarryAllMerge.swift`, `Sources/VariorumMCP/MCPWriteTools+DivideForms.swift` (the model for your tool file), `MCPWriteTools+Edit.swift` (the `.merge` job), `MCPToolCatalog.swift`'s `mergeBlocks`, and the existing merge pins (`grep -rln "merge_blocks\|mergeBlocks" Tests App/Variorum/VariorumTests`).

**Do not change `divide_block`** or any other tool's behaviour.

**Build, a commit per piece:**

1. Your record section at this file's end (`## BATCH 4 — RECORD`, LIVE STATUS first); every commit message ends `Part of VX-159`.
2. **The unchanged-call pins, FIRST, before any product line changes** (§4): through a real session, today's `merge_blocks` call on two single-take blocks and on a pair where a block carries a fan — the whole answer byte for byte, with its receipt and its one undo — and today's refusal sentences (a block with itself; two blocks that are not adjacent; whatever else today's call can say). Commit them green on the untouched tree. They stay green, unedited, to the end of the batch.
3. Core: the wire body grows `takes: "shown"` and the per-pairing form (one function over an arrangement, as batch 3 did for divide), each ONE undo entry under the client's merge label, each under a measured guard that re-verifies inside the act's transaction what the composition was built from (today's guard is the model: both fans' membership and both rendered takes); the state-transition suite of §4 for every form.
4. The MCP target: the declaration (`takes`; `pairings`, each a closed object `{first_take_id, second_take_id, join}`; `carry_take_ids`), the parse (every form refusal said before any decision), the perform body, the refusal words, the null tables at the depth the schema describes, the answers of §3b, the two-store arms, the catalog pins, the server suite, a her-editor pin for a new form with its mutation check.
5. The app's side: whatever compiles against the change, and the refusal sweep's honest accounting for every `OperationError` the new roads can reach or can no longer reach (`takePairedTwice`, `mergedBlockWouldHaveNoTake` and the rest). `xcodebuild build-for-testing` headless; name every app-target TYPE owed a staged run.

**The edges to settle on paper before code** (each verdict in your record; a fork the spec does not settle comes back to the architect first):

- **Whose take is it?** A pairing's `first_take_id` is judged by membership in the FIRST block's live active fan alone, its `second_take_id` by the second block's, a carried take by either block's; anything else gets one sentence naming the entry, the same whatever else the id may name (batch 3's PB3-3; §3a law 4).
- `takes: "shown"` and the per-pairing form where neither block has a fan: the plain merge mints one fresh block either way, so say whether any form's rows differ from today's call there, and which operation each takes (`mergeCeremony` with no fan is byte-identical to `merge` only for the newline join).
- A take in two pairings, or both paired and carried: said at the parse from the arguments alone, so `takePairedTwice` is unreachable past it — the sweep's accounting.
- `join`: the three values and the default; what an empty take does in a pairing and as a carry; a locked take (the operation copies it).
- Which take the merged block shows (the operation's recorded rule: the pairing of the two rendered takes when it exists, else the first pairing given, a carry only when no pairing exists), and the one clause of description that says it.
- Which keys each new form's answer carries beside `note_id` and `block_id` (P-1166-4: counts — `paired`, `carried`, `stayed_behind`), and that `takes: "all"` passed explicitly is byte-identical to the call without it.
- Caps on `pairings` and `carry_take_ids` (the door's 200) and their sentences.
- What today's call does when a shown take vanished since the read (the measured guard's refusal), unchanged.

**Your premise check.** This brief was written from a reading of the code, not a build: where a premise is wrong, say so in your record and follow the code and the spec.

**Done means:** every piece committed and pushed; piece 2's pins green and unedited; `swift test` green for every suite you touched, the whole `VariorumMCPTests` target and the Core suites over the operations you changed (counts named, skipped lines read); the app target builds for testing; your record lists the authored sentences, your provisional calls with options, the app-target types owed a staged run, and anything found that is not this batch's. Your final message summarizes the record; the record is the deliverable.

## BATCH 4 — RECORD

*The implementer's working record (an `opus-implementer` session, stopped once for the architect at Q1 and resumed in the same session after SEAM 3b) — DONE: every piece committed and pushed. **Not done by this batch:** no `xcodebuild test` run (the app-target types are owed a staged run, the orchestrator's to ask of dec3); no walk (the run's closing wire walk follows batch 5); the phone target not built; `divide_block` and every other tool untouched; no canon, guide or `notes/OperationContracts.md` line (§3d, batch 5).*

### LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | This record; the commit trailer `Part of VX-159` | DONE (945e7ef9c) |
| 2 | The unchanged-call pins, FIRST, green on the untouched tree: today's `merge_blocks` on two single-take blocks and on a fanned pair (the whole answer byte for byte, its receipt and its one undo) and today's refusal sentences | DONE (8dac1018f) — new suite `MCPMergeUnchangedCallServerTests` (3 tests: the plain merge — the answer byte for byte, the rendering join, the block after the pair untouched, the receipt and its landing, the one undo putting all three back; the fanned merge — both blocks fanned, the second SHOWING a take that is not its first, an empty and a labelled take carried, `carried: 3`, the merged fan in order, the joined take shown, the undo; thirteen refusals byte for byte — itself, each id left out, an empty id, a number, the wrong order, a block between, two notes, a sealed note, a hidden or missing block on either side — nothing written, no receipt, no entry). Run on the untouched product tree: 3 tests in 1 suite passed, 0 skipped. These stay UNEDITED to the batch's end |
| 3 | Core: the wire body grows `takes: "shown"` and the per-pairing form (one function over an arrangement), each ONE undo entry under the client's merge label, each under a measured guard; the state-transition suite | DONE (this commit) — ONE function with an arrangement argument: `Operations.mergeBlocks(_:_:arranging:measured:undoLabel:guardedBy:)` over `MCPMergeArrangement` (`.everyTake` — today's road: the plain `merge` on a fanless pair, else the carry-all; `.shownOnly` — the plain `merge`, her "Only the two shown"; `.byHand(pairings:carries:)` — `mergeCeremony`) and `MCPMergeMeasure` (both live active fans and both shown takes, as the caller read them). Today's `mergeBlocks(_:_:undoLabel:guardedBy:)` keeps its own read (`liveActiveFan`, `renderedVariant`) and calls it with `.everyTake` — the same road, the same guard. `MCPMergeResult` grows `paired` and `stayedBehind` (an explicit init). New suite `MCPMergeFormsActsTests` (5 tests: only-the-shown's rows — the shown takes joined, the other takes left whole on the released sources, the lock kept, both edges, both comments, undo then redo on the same rows; the hand pairing — each join as asked, an empty take paired, carries in the op's order with labels riding and copies unlocked, the first pairing shown, undo then redo; which take shows — the shown pairing given second, a carry-only merge; every form on a fanless pair — the plain merge's rows for all-takes, only-the-shown and a newline pairing, the space join and a carry alone as asked; a take arriving, the second block re-chosen, a stale measure or a refusing guard rolling everything back, the ops' own adjacency and seal refusals riding, no entry). Run: `MCPMergeFormsActsTests` + `MCPEditActsTests` (today's merge pins unmodified): 19 tests in 2 suites passed, 0 skipped |
| 4 | The MCP target: declaration (`takes`, `pairings`, `carry_take_ids`), parse, perform, words, null tables, answers, two-store arms, catalog pins, server suite, a her-editor pin with its mutation check | DONE (fb1039016; the mutation checks after it went RED as expected and are restored — Behavioural revert, below; a comment pass in the next commit) — landed: the declaration (`takes` enum all/shown; `pairings` a closed object list `{first_take_id, second_take_id, join}`, at most 200; `carry_take_ids` a string list, at most 200; `required` unchanged), `EditJob.merge(firstBlockID:secondBlockID:form:)`, the new file `Sources/VariorumMCP/MCPWriteTools+MergeForms.swift` (parse with every form refusal at the call door; the perform body — `takes: "all"` and the call without it ONE road, today's; `shown`; the hand pairing with the second block decided first, then both fans measured in the same snapshot and every entry judged by its named block's fan; every word), `MCPNullIdentifiers` (`carry_take_ids`, `first_take_id`, `second_take_id` identifiers; `join`, `pairings` other). Tests: new suite `MCPMergeFormsServerTests` (8 tests); five two-store arms (`MCPTwoStoreCatalogArms`, after batch 3's divide arms — work's divided block put back by `takes: "shown"`, LANDED, its tail captured from batch 3's takes-bottom arm, a capture-only edit; a pairing and a carry naming a hidden take; a hidden SECOND block in the hand pairing naming its real take; a hidden first block with takes shown — the answer table read: each as intended); a her-editor pin `aWirePairingMergeJoinsHerLatestText` and the hand pairing in the flush list. Runs: `MCPMergeFormsServerTests` 8 tests passed; `MCPTwoStoreCatalogServerTests` 2 passed; `MCPHerEditorServerTests` 22 passed; the neighbours (`MCPMergeUnchangedCallServerTests`, `MCPNullIdentifierTests`, `MCPEditServerTests`, `MCPHerEditorServerTests`, `MCPUndeclaredArgumentsServerTests`, `MCPWireNeutralityTests`, `MCPServerTests`, `MCPWriteServerTests`, `MCPWriteDigestServerTests`, `MCPNullCharacterServerTests`, `MCPTwoStoreCatalogServerTests`) 94 tests in 12 suites passed; 0 skipped. |
| 5 | The app's side: whatever compiles against the change; the refusal sweep's honest accounting; `xcodebuild build-for-testing`; the app-target types owed a staged run | DONE (this commit) — nothing in the app compiled against the change (no app file names `EditJob` or `MCPMergeResult`; every form lands as the `.merge` act, whose receipt, Activity and undo words exist). The refusal sweep (`MCPWireRefusalSweepTests`, edited — A JUSTIFIED EDIT): every `OperationError` the merge roads can throw, accounted — `blocksNotAdjacent`, `lockedPost`, `blockNotPlaced`, `noRenderableVariant`, `bufferChangedSinceGesture` stay WALKED (today's road meets each; her words); `variantNotFound` and `archivedVariant` are unreachable on the merge road now (every named take is judged by its block's fan first and the measured guard re-checks both fans inside the act) but stay walked — other wire roads meet them; `mergedBlockWouldHaveNoTake` and `takePairedTwice` move from the walk to the by-hand set (merge_blocks is `mergeCeremony`'s only wire caller; its parse says both facts first; the carry-all always passes one pairing over distinct ids). Counts: unspoken 36 → 38 (16 graph + 17 by hand + 1 posture + 4 by their tool), walked 74 → 72. `xcodebuild -scheme Variorum -destination 'platform=macOS' -derivedDataPath DerivedData/vx1166 build-for-testing` from `App/Variorum/`: ** TEST BUILD SUCCEEDED **, 0 errors, no warning in a touched file |
| 6 | The closing runs: every touched suite, the whole `VariorumMCPTests` target, the Core suites over the changed operations | DONE (this commit), on the tree at 5c458eb82 — the whole `VariorumMCPTests` target (`swift test --filter 'VariorumMCPTests\.'`): **813 tests in 149 suites passed**, 0 failed, no skipped line (batch 3's 801 in 147 + the 3 unchanged-call pins + the 8 forms tests + 1 her-editor pin; 2 new suites). The Core suites over the changed operation and the act enum (every `MCP…ActsTests`, `MCPUndoDivergenceTests`, `MCPCommentHersTests`, `MCPCommentWordsTests`, `MergeJoinTests`, `StructuralMergeTests`, `StructuralMergeCeremonyTests`, `StructuralFlightFenceTests`, `StructuralSessionSyncTests`, `CommentTravelTests`, `InvariantSweepTests`, every `Lineage…Tests`, `UndoLabelVocabularyTests`, `UndoQuietPressTests`, every `UndoStack…Tests`, `RedoStackTests`, `NewBlockUndoTests`, `TrashLineageP1Tests`, `NoteTrayTakesTests`, `SyncConvergenceTests`, `UniqueReplacementTests`): **491 tests in 61 suites passed**, 0 failed; the skipped lines read — two, both the env-gated `VX653LineageProbeTests` probe (its suite and `seamHistoryCost()`), which the name filter caught and which never runs ungated (Swift Testing counts them in the 491). Piece 2's pins: `git diff 8dac1018f HEAD` on their file is empty — unedited, green throughout |
| 7 | VX-1179 (Q1, RULED at SEAM 3b: option (b), at the wire): `merge_blocks` decides the second block's note FIRST on every form, today's call and `takes: "all"` included, by the guard's own rule and words; Core untouched. Pins first, red on the pre-fix tree, verified by revert; commits end `Part of VX-1179` | DONE (f23934d4e; the revert check and the re-runs in this commit) — landed: the pins and the fix. Pins: new suite `MCPMergeSecondBlockReachServerTests` (2 tests — a hidden, a missing and a dead second block answering the one not-shared shape byte for byte beside a fanned and a single-take first block, in today's call, `takes: "all"` and `takes: "shown"`; a second block in a note shared at READ answering the rung's words, no ask, beside either first block, in every form and the hand pairing) and the two-store arm "merge_blocks · card's fanned block with a hidden block" (after the existing merge arm). Written BEFORE the fix and run on the pre-fix tree (c1d6a216b's product code): RED as predicted — `aSecondBlockBeyondReachAMissingOneAndADeadOneAnswerAlike` 4 issues, exactly the fanned first block's missing and dead second blocks in today's call and `takes: "all"`, each "Refused: bufferChangedSinceGesture(…)"; the walk 1 issue ("merge_blocks · card's fanned block with a hidden block varies with what the client cannot reach"); everything else in both tests green on the pre-fix tree (the class check, below). The fix (`MCPWriteTools+MergeForms.swift`): `performMerge` decides the second block's note first on every form (`decideSecondBlock` — the guard's rule, never consuming; `refused(_, .note)` — the guard's words), before any read or composition; the hand pairing's measure is its own read after it; Core untouched. After the fix: `MCPMergeSecondBlockReachServerTests`, `MCPTwoStoreCatalogServerTests`, `MCPMergeUnchangedCallServerTests` (unedited — `git diff 8dac1018f HEAD` on its file empty), `MCPMergeFormsServerTests`: 15 tests in 4 suites passed, 0 skipped. The revert check RED as expected and restored (Behavioural revert, below). The closing re-runs on f23934d4e: the whole `VariorumMCPTests` target **815 tests in 150 suites passed**, 0 failed, no skipped line (piece 6's 813 in 149 + this suite's 2); the Core suites of piece 6, unchanged by this piece, **491 tests in 61 suites passed**, the same two gated-probe skipped lines. No app file changed, so no rebuild was owed (piece 5's test build stands) |

### Behavioural revert

None in flight. Piece 7's revert check (named at f23934d4e before it ran): `Sources/VariorumMCP/MCPWriteTools+MergeForms.swift` checked out from c1d6a216b (the pre-fix text) and `MCPMergeSecondBlockReachServerTests` + `MCPTwoStoreCatalogServerTests` run — RED as expected, 4 tests in 2 suites, 5 issues: `aSecondBlockBeyondReachAMissingOneAndADeadOneAnswerAlike` 4 (a fanned first block with the missing and the dead second block, today's call and `takes: "all"`, each "Refused: bufferChangedSinceGesture(…)") and the walk 1 ("merge_blocks · card's fanned block with a hidden block varies with what the client cannot reach"); the lower-rung test green on both trees. Restored by `git checkout HEAD -- Sources/VariorumMCP/MCPWriteTools+MergeForms.swift`; `git status` clean after.

Pieces 4's two, both named here before they ran, at fb1039016:

1. **The flush-first mutation** — `EditJob.flushesHerEditorFirst` answering `false` for `.merge`: `MCPHerEditorServerTests` RED, 22 tests, 3 issues — `everyListedActAsksForHerFlushByName` (1), `aWireMergeJoinsHerLatestText` (1 — today's road), `aWirePairingMergeJoinsHerLatestText` (1 — her late words missing from the joined take, landing on the released block). Restored by `git checkout HEAD -- Sources/VariorumMCP/MCPWriteTools+Edit.swift`; `git diff` clean after.
2. **The second-block-first mutation** — the `guard decision.isAllowed` line in `performMerge` removed: `MCPMergeFormsServerTests` RED (`theRungDecidesAndTheSecondBlockIsDecidedBeforeAnyEntry`, 4 issues — a hidden or missing second block answering an entry's "isn't one of the second block's takes" / "isn't one of the two blocks' takes" where the not-shared shape stands) and `MCPTwoStoreCatalogServerTests` RED ("merge_blocks · a hidden second block, a pairing naming its take varies with what the client cannot reach" — store A the not-shared shape through the guard, store B the entry's sentence: the oracle the decision closes). Restored by `git checkout HEAD -- Sources/VariorumMCP/MCPWriteTools+MergeForms.swift`; `git diff` clean after.

### Premise check (the brief against the code)

- `Operations.mergeBlocks(_:_:undoLabel:guardedBy:)` is as the brief says: two blocks with one take each → `merge`; a fan on either side → `CarryAllMerge.compose` over `mergeCeremony` (the two rendered takes paired by `MergeJoinRule.door`, every other live active take carried, EMPTY takes included). Its measured guard re-checks both fans' MEMBERSHIP (ids, not texts — the ops read the texts inside the same transaction) and both RENDERED takes' ids; anything moved refuses as `bufferChangedSinceGesture`. `MCPEditActsTests`' stale-composition pin (its leg 3) covers today's race.
- **Her "Only the two shown" is the plain `merge`, not `mergeCeremony`** (`App/Variorum/Variorum/Features/Editor/MergeArrangement.swift`: "\"only the shown ones\" is plain `Operations.merge`, link by link"). §3b wrote `mergeCeremony` with the one pairing and no carry. The rows are byte-identical either way (one minted take, text rendered(B) + "\n" + rendered(C), unlabelled, chosen and default; the same edges, comments, presentation rule, release and one undo entry — OperationContracts: "a merge with no fan is byte-identical to `merge`", and a fanned pair's extra takes simply stay with the released sources on both roads). The wire follows her door: `takes: "shown"` is `merge`.
- `mergeCeremony`: pairings joined by each pairing's explicit `MergeJoin` (`.newline` · `.space` · `.nothing`, the wire's "none"); carries land in MECHANICAL order (the first block's takes in fan order, then the second's), labels riding; paired takes are minted unlabelled; every minted take is born unlocked (`mintFanBlock`); a locked source take is copied, never refused. Chosen and default: the pairing of the two RENDERED takes when given, else the first pairing given, else index 0 — the first carry in mechanical order. Refusals: `blocksNotAdjacent`, the seal (`placedContext`), `mergedBlockWouldHaveNoTake` (no pairing, no carry), `takePairedTwice` (any id twice across pairings and carries, sides ignored), `variantNotFound` / `archivedVariant` (a take not live-active on its named side). The undo entry it registers ("Merge Takes") is relabelled by `registeringUndo(as:)`, as `divideW`'s is.
- Her ceremony DOOR refuses a pair where neither block has a fan (`FannedDefaultsCopy.mergeCeremonyNeedsAFan`); the operation itself accepts one (edge 2).
- Her ceremony sheet lists an empty take ("an empty take") among the pairable and carryable takes, and badges a locked one — both legal in her ceremony.
- Today's refusals, as the pins read them: the parse's own ("A block can't merge with itself.", each id required, a non-string); the first block's snapshot decision (`onBlock` — the not-shared shape, or the rung sentence with her ask); the SECOND block's note decided only by the guard inside the act's transaction (the not-shared shape or the rung's words, no ask); then the operation's own (`blocksNotAdjacent` for the wrong order, a block between, two notes; `lockedPost` for a seal), through the one chain.
- `MCPWireRefusalSweepTests` walks `mergedBlockWouldHaveNoTake` and `takePairedTwice` through her Mac table, whose sentences name the ceremony sheet's controls ("pair takes with ＋, or check “carry”", "remove the duplicate first") — not true on the wire. Today neither is reachable (the carry-all always passes one pairing; its ids are distinct by construction).
- No app file names `EditJob` or `MCPMergeResult`; the receipt (`.merge`), the Activity words ("merging blocks in ‹note›" / "merged blocks in ‹note›") and the undo act (`MCPWriteAct.merge`, "‹client›'s merge") exist, and every new form lands as that act.

### The edges, settled on paper

1. **Whose take is it?** A pairing's `first_take_id` is judged by membership in the FIRST block's live active fan alone, its `second_take_id` by the second block's, a carried take by either block's; anything else — an id naming nothing, an archived take, a take of the other block on the wrong side, a take anywhere else — gets ONE sentence naming the entry: "pairings[‹i›].first_take_id isn't one of the first block's takes — read_note with with_ids: true lists each block's takes. Nothing was written." (and "…second_take_id isn't one of the second block's takes…", "carry_take_ids[‹i›] isn't one of the two blocks' takes…"). **The second block is decided first:** today the second block's note is decided only inside the act's guard, so a membership sentence about it before the act would be an oracle (a hidden block's fan holding the id or not). The per-pairing form therefore decides the second block's note in the measuring snapshot, with the guard's own rule and words (`MCPGrantAuthority.decide` at edit, `refused(_, .note)` — the not-shared shape, or the rung's words), BEFORE any entry is judged; the guard decides it again inside the act. Measured in ONE snapshot after the first block's decision and her flush: the second block's decision facts, both fans, both shown takes. Every per-pairing refusal is then a fact of two blocks the client may edit. The entry refusals are said before the act (PB3-4's order).
2. **Fanless pairs, and which operation each form takes.** `takes: "all"` (and a call without `takes`) is today's road, unchanged: the plain `merge` where neither block has a fan, else the carry-all. `takes: "shown"` is the plain `merge` always (her door) — on a fanless pair byte-identical to today's call; on a fanned pair the other takes stay with the released sources. The per-pairing form is `mergeCeremony` always, on any pair: a fanless pair's one newline pairing of its two takes mints exactly the plain merge's rows (OperationContracts' byte-identity); a `space` or `none` join, or a carry, is the arrangement the arguments ask for — no plain-merge equivalent exists, and nothing about the merged block's identity differs (both roads mint a fresh block, unlike a divide). Her door's fanless refusal is not the wire's: P-1166-5's spirit, the act the arguments plainly ask for — PROVISIONAL PB4-2.
3. **A take named twice** (two pairings, both sides of one pairing, paired and carried, carried twice) is said at the parse from the arguments alone, by id: "‹path› names the same take as ‹earlier› — a take goes in one pairing or one carry." So `takePairedTwice` is unreachable past the parse; **nothing named** (`pairings` and `carry_take_ids` both empty or one empty and the other absent) is said at the parse — "Name at least one pairing or one take in carry_take_ids: the merged block needs a take. …" — so `mergedBlockWouldHaveNoTake` is too. The sweep moves both from the walk to the by-hand set (piece 5).
4. **`join`:** `"newline"` (the default — her door's rendering join, R-13u4-3), `"space"`, `"none"` (`MergeJoin.nothing`); anything else at the parse: "pairings[‹i›].join must be "newline", "space" or "none"." **An empty take** pairs and carries as her ceremony lets it: paired, the join still stands ("" + "\n" + "Two." — the rendering join, byte for byte); carried, it rides as an empty take. **A locked take** is copied (paired or carried); the copy is born unlocked; the original keeps its lock on the released source.
5. **Which take the merged block shows** — the operation's recorded rule, said in one clause of the description: the pairing of the two shown takes when it is given, else the first pairing given, else the first carried take (the first block's before the second's, in fan order). `takes: "shown"` shows its one joined take.
6. **The answers** (P-1166-4: counts). Today's call and `takes: "all"` passed explicitly share ONE road and answer today's keys byte for byte (`block_id`, `carried`, `note_id`). `takes: "shown"` and the per-pairing form answer `note_id`, `block_id`, `paired`, `carried`, `stayed_behind` — constant per form: "shown" is `paired: 1`, `carried: 0`, `stayed_behind` the two blocks' other live active takes; the per-pairing form counts its pairings, its carries, and the live active takes it did not name.
7. **Caps:** `pairings` and `carry_take_ids` each at most 200 (the door's list cap, `MCPWriteTools.listCap`), in the schema's `maxItems` and at the parse: "pairings holds at most 200 entries (this call named N)." · "carry_take_ids holds at most 200 entries (this call named N)." (batch 3's `cuts` register). No `minItems`: one list may be empty while the other names a take.
8. **Today's call when a shown take vanished since the read** — unchanged: today's function keeps its own read and its measured guard (`bufferChangedSinceGesture`), the new arrangement function carrying the same guard for every form. The wire's new forms measure in their own snapshot and hand the measure to the act, whose guard re-checks it (both fans' ids, both shown takes' ids).
9. **The form refusals at the call door** (before any decision): `takes` with `pairings` or `carry_take_ids` (mixed); `takes` not "all"/"shown"; `pairings` or `carry_take_ids` not an array, or holding the wrong shape; nothing named; a cap; an entry not an object; an entry's id missing or not a string; a bad `join`; a take named twice. A carried id that is empty is an id naming nothing (edge 1's sentence).

### Q1 — RULED at SEAM 3b (option (b), VX-1179) and built as piece 7

`merge_blocks` decides the second block's note first on every form — today's call and `takes: "all"` included — by the guard's own rule (`decideSecondBlock`, never consuming) and words (`refused(_, .note)`), before anything about the second block is read or composed; no ask is raised for it (PB4-8, now every form's). Core's `mergeBlocks` is unchanged. P-1166-9 records the one refusal of today's call that changes: a second block naming nothing, or dead, beside a fanned first block answers the not-shared shape where it answered "The text changed while that gesture was landing…".

**The same class, checked once more, as asked** (each a pin in `MCPMergeSecondBlockReachServerTests`, green on both trees):
- With a SINGLE-TAKE first block, a hidden, a missing and a dead second block already answered alike before the fix — the not-shared shape, through the in-transaction guard (the plain road composes nothing first) — in today's call, `takes: "all"` and `takes: "shown"`. Unchanged after.
- A second block in a note shared at a lower rung (READ) answers "This client may only read here." — the guard's words, no ask — beside a fanned and a single-take first block, a fanned and a single-take second block, in today's call, both presets and the hand pairing, identically before and after the fix (before: the guard inside the act; after: the same rule, decided first).
- Nothing else of today's call moves: the unchanged-call pins (`MCPMergeUnchangedCallServerTests`, unedited) stay green — their hidden and missing second blocks sit beside a single-take first block, and a second block in a reachable note decides allowed, so adjacency and the seal speak as before.

**The question as asked (kept):**

**Found while building the reach pin** (`MCPMergeFormsServerTests.theRungDecidesAndTheSecondBlockIsDecidedBeforeAnyEntry`, its first draft): today's `merge_blocks` call — and `takes: "all"`, the same road — answers a SECOND block beyond reach and a second block naming nothing DIFFERENTLY whenever the first block carries a fan. The traced mechanism: `Operations.mergeBlocks(_:_:undoLabel:guardedBy:)` reads both fans and both shown takes, and on the carry-all road composes `CarryAllMerge.compose` BEFORE the act's transaction — so before the guard that decides the second block's note. A hidden block has a fan and a shown take, so the composition builds, the act runs, and the guard answers the not-shared shape. A block id naming nothing (or a dead block) has neither, so `compose` returns nil and the call refuses `bufferChangedSinceGesture` outside any transaction — her words "The text changed while that gesture was landing — nothing was altered; try it again on the current text." (this headless harness: "Refused: bufferChangedSinceGesture(variantID: ‹the first block's shown take›)"). Where neither block carries a fan the plain road runs the guard first and both answer the not-shared shape. So a client holding a fanned block can tell whether an id names a block somewhere it cannot see — R-825's class (MCPSpec: nothing on the wire varies with what the client cannot reach, refusals included). Older than this run (the U3 composition guard, 13n-b); the two-store catalog never met it because its one merge arm's first block has no fan. Nothing lands on either answer.

**Why it is the architect's:** R-1166-3 says a call without the new arguments answers exactly as today, and the fix changes today's answer for this case (a refusal's words only — P-1166-6's and -7's kind). The new forms are clear of it: `takes: "shown"` runs the guard first, and the hand pairing decides the second block before anything (edge 1).

**Options:**
- **(a) Fix it in Core — PROPOSED.** When the carry-all cannot be composed, the act's guard speaks first: the measured guard runs inside a write transaction that always rolls back, so the caller's decision answers a block beyond reach (the not-shared shape) and nothing is written or spent; only past it does today's `bufferChangedSinceGesture` stand (the race it was written for). Today's call then answers a second block naming nothing exactly as it answers a hidden one — and as it already does when the first block has no fan. Red-on-old by revert: a server pin (today's call, a fanned first block, a hidden and a missing second block) and a two-store arm (card's fanned second block merged with a hidden block — store A the not-shared shape, store B today's race sentence: the walk goes red on the old tree). Logged with the run's bends as P-1166-9.
- **(b) The same fix at the wire:** decide the second block's note before today's road too, as the hand pairing does. The same observable change; Core's ordering left as it is for any future caller.
- **(c) Leave today's answer** and file a ticket (Low · Bug · MCP · Confirmed); R-1166-3 kept to the letter, the oracle standing until her call.

Nothing of the batch waits on it: pieces 1–5 are built and pushed, and the closing runs (piece 6) are taken on the tree as it stands. Under (a) or (b) the fix lands as its own piece with its pins red on the pre-fix tree, then the touched suites re-run.

### App-target test types owed a staged run

`-only-testing` TYPE names, all in `App/Variorum/VariorumTests`: `MCPWireRefusalSweepTests` (EDITED — the two moved rows and the counts 38 and 72; its walk is the proof the edit is honest); `MCPHerEditorDoorTests` (the Mac's flush door, which `merge_blocks` asks for in every form); `TutorialMCPChapterTests` (the catalog's facts — `merge_blocks`' grown description, which must still name no `sha256`); `MCPEditParityFacesTests` and `MCPLibraryParityFacesTests` (their walks over every tool name and declaration); `MCPDeliberateFacesTests`, `MCPEditFacesTests` and `MCPWingFacesTests` (the act enum, the edit rung's receipt words, the Activity walk — unchanged words, run with the rest). The same eight as batches 1–3: one staged window at this batch's tip covers all four batches.

### Provisional calls made here

The run's P-1166-4 and P-1166-5 are built as the plan reads them for the merge (P-1166-5 for the merge: edge 2). Beside them, each the most spec-defensible option, none gating the core:

- **PB4-1 — `takes: "shown"` is the plain `merge`**, her "Only the two shown" door's own composition (§3b wrote `mergeCeremony` with the one pairing; the rows are byte-identical, so nothing observable rides on it). (a) `merge` — built; (b) `mergeCeremony` with the one pairing.
- **PB4-2 — the hand pairing on a pair with no fan is the act asked, never a refusal** (edge 2): a newline pairing of the two takes mints the plain merge's rows; `space`, `none` or a carry alone mint what they ask. (a) as built; (b) refuse any arrangement the plain merge cannot express there; (c) refuse the hand form on a fanless pair, as her door does.
- **PB4-3 — each new form's answer keys** (edge 6): `paired`, `carried`, `stayed_behind` beside `note_id` and `block_id`, constant for `shown` and the hand pairing; `takes: "all"` and the call without it keep today's three. (a) as built; (b) `shown` answers `stayed_behind` alone.
- **PB4-4 — `pairings` and `carry_take_ids` each capped at 200** (edge 7, the door's list cap). (a) 200 each — built; (b) no cap below the two fans.
- **PB4-5 — a named take is judged by its named block's live active fan alone** (edge 1): a take of the other block, an archived take and an id naming nothing read alike ("isn't one of the first block's takes"). (a) as built; (b) a take of the other block, or an archived one, gets its own sentence.
- **PB4-6 — the hand pairing's entry refusals are said before the act** (PB3-4's order): a sealed note, or a pair that is not adjacent, hears an entry's refusal ahead of the operation's own. (a) as built; (b) the operation's refusals first.
- **PB4-7 — empty takes pair and carry as her ceremony sheet lets them** (edge 4): a pairing's join stands beside an empty take; a carry-only merge whose first carry is empty shows an empty take. (a) as built; (b) refuse an empty take named at all, as the divide's per-take form does.
- **PB4-8 — the second block decided first speaks the guard's words** (edge 1): the not-shared shape, or the rung's words with no ask raised for the second block — exactly what today's guard says inside the act. (a) as built; (b) raise her ask for the second block's note too.

### Authored sentences (for her wording pass)

`merge_blocks`' description and its argument descriptions (`MCPToolCatalog.mergeBlocks`: `takes`, `pairings`, the entry's `first_take_id`, `second_take_id`, `join`, and `carry_take_ids`). No new undo label, receipt or Activity words — every form lands as the `.merge` act ("‹client›'s merge", "merged blocks"). The refusals, verbatim (`MCPWriteTools+MergeForms.swift`, `‹i›` the entry's index):

- "Pass takes, or pairings and carry_take_ids, not both: takes says which takes come along; pairings and carry_take_ids name each one."
- "takes must be "all" or "shown"."
- "Name at least one take: each entry in pairings ({first_take_id, second_take_id}) joins a take of each block, and carry_take_ids rides takes whole — the merged block needs one."
- "pairings must be an array." · (the standing) "carry_take_ids must be an array." · "carry_take_ids must hold strings."
- "pairings holds at most 200 entries (this call named N)." · "carry_take_ids holds at most 200 entries (this call named N)."
- "pairings[‹i›] must be an object: {first_take_id, second_take_id, join}." · "pairings[‹i›].first_take_id is required." · "pairings[‹i›].second_take_id is required." · "pairings[‹i›].‹key› must be a string."
- "pairings[‹i›].join must be "newline", "space" or "none"."
- "‹path› names the same take as ‹earlier path› — a take goes in one pairing or one carry."
- "pairings[‹i›].first_take_id isn't one of the first block's takes — read_note with with_ids: true lists each block's takes. Nothing was written." (and "…second_take_id isn't one of the second block's takes…", "carry_take_ids[‹i›] isn't one of the two blocks' takes…")

### Found, not this batch's

1. **`notes/OperationContracts.md`'s `mergeCeremony` line** lists "only the two shown" among the ceremony's presets, while her door runs that preset as the plain `merge` (`MergeArrangement.swift`); the rows are identical, but batch 5's pointer clauses on `merge` / `mergeCeremony` may want to say which operation the wire's `shown` is (PB4-1).
2. **`blocksNotAdjacent`'s sentence on the wire** — "Something sits between these blocks — a block that hasn't arrived yet, or one that landed since you selected. Nothing was changed." — is her table's, written for a race inside one note; a client that names the blocks in the wrong order, or blocks of two notes, hears it too. Today's call already does; the new forms reach it the same way. A wording observation for her pass, not changed here.
3. **Q1** (above) was this batch's tool's: ruled at SEAM 3b as VX-1179 and fixed in piece 7.

## GATE B RAN — batches 1–3's app-target types on the merged tree (2026-12-03, 14:12:45–14:13:30 MST, claim `vx-1166` by dec3's GO)

In the gate tree at `04517157d` (batches 1–3, main merged in at `ed28a8fcd`), `xcodebuild test-without-building`, DerivedData `vx1166-gate`, the same eight types as gate A: `MCPWireRefusalSweepTests` (edited by batch 3) · `MCPWingFacesTests` · `MCPEditParityFacesTests` · `MCPLibraryParityFacesTests` · `MCPDeliberateFacesTests` · `TutorialMCPChapterTests` · `MCPEditFacesTests` · `MCPHerEditorDoorTests`.

**GREEN.** One launch: "Test run with 41 tests in 8 suites passed after 8.922 seconds." · `** TEST EXECUTE SUCCEEDED **` · exit 0. No red, no known issue, no skipped line, no "Restarting after unexpected exit". No Variorum instance before or after; no simulator; no dev-store posture change. Load averages 62 at the start, 47 at the end. Released and the result line sent to dec3.

Batches 1–3's app-target evidence is complete on the merged tree, the refusal sweep's new accounting included (36 by hand, 74 walked). Owed: a last pin window for batches 4–5, and the closing wire walk.

## SEAM 3b — the architect's ruling on batch 4's question: VX-1179 (2026-12-03, 14:45 MST)

**The find, traced by the implementer and re-traced by me in `Operations.mergeBlocks`.** The wire body reads both fans, then composes the carry-all merge (`CarryAllMerge.compose`) BEFORE the act's transaction, and so before the guard that decides the second block's note. With a fanned first block: a second block the client cannot reach has a fan and a shown take, the composition succeeds, the act runs and the guard answers the one not-shared shape; a second block id naming nothing, or a dead block, has no shown take, the composition returns nil, and the call refuses `bufferChangedSinceGesture` in her words. Two different answers for hidden and missing: an oracle the fence's law forbids (`notes/MCPSpec.md`: everything unreachable answers one uniform not-shared shape; R-825). Nothing lands either way. It is older than this run, and the two-store catalog missed it because its one merge arm's first block has no fan.

**It is a defect, so it is a ticket: VX-1179** (Medium · Bug · Confirmed · MCP), minted and seated under VX-1166 as found in the run, fixed here while the code is open. The roster is six.

**The ruling: the implementer's option (b), at the wire.** `merge_blocks` decides the second block's note FIRST on every form — today's call and `takes: "all"` included — by the guard's own rule and in the guard's own words, exactly as the hand-pairing form already does (PB4-8: no ask is raised for the second block, which is today's posture too, since today only the in-transaction guard ever decided it). Core's `mergeBlocks` is not changed: the fix lives where the door's decisions live, one mechanism for every form, and no write transaction is opened to roll back. Not option (a).

**Pins first, red on the pre-fix tree, verified by revert:** a server pin with a fanned first block and, in turn, a hidden second block and a missing one — the two answers byte-identical; and a two-store arm whose first block carries a fan. The unchanged-call pins of piece 2 stay green and unedited; if this fix would touch a byte they pin, stop and report.

**What this changes on today's call:** one refusal, for a second block that does not exist beside a fanned first block. P-1166-9 records it beside the other two refusal changes, for her eyes; unlike those it is not a matter of preference.

## SEAM 4 — the architect's check of batch 4 and of VX-1179's fix (2026-12-03, 14:56 MST)

**Verified, not trusted.** The tree was clean and every commit pushed (tip `4b2009f1f`). Both sets of unchanged-call pins are byte-identical to the commits that wrote them on the untouched tree (`git diff 8dac1018f HEAD` on `MCPMergeUnchangedCallServerTests.swift` and `git diff 1484d8d38 HEAD` on `MCPDivideUnchangedCallServerTests.swift` are both empty). I read the Core diff (`mergeBlocks(_:_:arranging:measured:…)`) and `MCPWriteTools+MergeForms.swift`'s perform body and `decideSecondBlock`:

- One measured guard for every arrangement, inside the act's transaction: both fans' membership and both shown takes.
- The second block's note is decided first on every form, by the guard's own rule, before either fan is read or anything is composed (VX-1179); the in-transaction guard still re-decides both notes and spends there.
- A named take is judged by its own block's fan alone, after both blocks are allowed.
- `takes: "shown"` is her door's plain `merge` (PB4-1); the rows are those §3b described.

My own headless re-runs: `MCPMergeFormsActsTests` + `MCPDivideFormsActsTests` + `MCPEditActsTests` 25 tests in 3 suites passed; `MCPMergeFormsServerTests`, `MCPMergeUnchangedCallServerTests`, `MCPMergeSecondBlockReachServerTests`, `MCPDivideUnchangedCallServerTests`, `MCPTwoStoreCatalogServerTests`, `MCPHerEditorServerTests` 40 tests in 6 suites passed. The implementer's whole-target counts (815 in 150; 491 in 61) and its red-on-old evidence for VX-1179 (the two new pins and the two-store arm red on the pre-fix tree, red again under the revert) stand as its claim.

**PB4-1…8 stand as provisional.** Owed for batch 4: the eight app-target types at the final tip (the last pin window), and the closing wire walk.

## BATCH 5 — BRIEF (words and canon; the rider VX-1176)

**You are this run's batch 5 implementer.** No tool's behaviour changes in this batch. Read, in full and yourself: this whole file (every batch record's "Authored sentences", "Provisional calls" and "Found" sections are your inputs; §3d lists what the run owes); `CLAUDE.md`'s "Canon hygiene — the two-file rule" and "Comments in code"; `notes/MCPSpec.md` IN FULL; `notes/OperationContracts.md` IN FULL; `notes/SurfaceContracts.md`'s "Doors to the outside"; AppSpec §9 and §12 (auto-loaded). Then `App/Variorum/Variorum/Features/Tutorial/TutorialSeeder.swift`'s chapter "AI & the MCP door" and its truth pin `App/Variorum/VariorumTests/TutorialMCPChapterTests.swift`, and the five tools' declarations in `Sources/VariorumMCP/MCPToolCatalog.swift`.

**The rule for every canon line:** a contract line changed IN PLACE under the section it belongs to, saying what is true now, plus ONE pointer (this plan file, a ruling id, or a ticket). No dates, none of her words, no narrative, no tallies. Add nothing the run did not build; remove and compress nothing. Where you are unsure a line is yours to change, do not change it — list it in your record for the architect.

**Build, a commit per piece:**

1. Your record section at this file's end (`## BATCH 5 — RECORD`, LIVE STATUS first). Commit trailers: `Part of VX-1166` for the run's lines, `Part of VX-1176` for piece 3.
2. **The guide's MCP chapter.** Lesson 3's Edit card names each act this door gained: a passage made its own block; a passage moved into a new take; a take, or a block's whole fan, made blocks; a divide that keeps the other takes below, copies them to both, or places each take; a merge of only the two shown, or pairing by hand. Seven lessons stays seven; her register, sentence case, plain words; `TutorialMCPChapterTests` extended to pin the new sentences against the catalog (it runs in a staged window — name it). `MCPSession.instructions` is NOT edited unless a truth pin requires it (3,061 of 3,100 characters); if one does, stop and report.
3. **VX-1176 (the rider), exactly its two places.** AppSpec §9's quiet-auto-commits item names both of the door's brackets (`edit_take`'s and `restore_commit`'s — read `Operations+MCPNoteEdits.swift`'s restore road first and say what it writes: the naming, the dedupe, the +1 ms); `notes/MCPSpec.md`'s line says the same. OverallModel §3's own sentence is NOT changed (a flag for her, already in THE RIDER VX-1176).
4. **`notes/MCPSpec.md`, the run's lines in place:** the edit rung's acts gain the five (each with its form in a clause: the locator rule, the answers' shape, the one undo); the pending-typing list gains `extract_block`, `move_span_to_take` and `take_to_block`; the digest sentence gains `move_span_to_take`; `divide_block`'s and `merge_blocks`' forms; `merge_blocks` deciding its second block before anything is read (VX-1179). Pointer: this plan file.
5. **`notes/SurfaceContracts.md`, Doors:** one clause for the structural acts beside the lanes clause. **`notes/OperationContracts.md`:** the wire's pointer clause on each operation the door now wraps (`extract`, `moveSpanToNewTake`, `divideDuplicating`, `divideW`'s per-take road, `merge` and `mergeCeremony`'s hand road) in `renameTag`'s form. Batch 4's find about the `mergeCeremony` line's presets: read it, and change it only if the line is false as written; otherwise record why it stands. There is no bullet for `takeToBlockBelow` / `takesToBlocks` in that file: do NOT write one (a flag for her). **`notes/plans/vx-981/mcp-parity-audit.md`:** rows 1–4 and 12 gain their CLOSED note in row 5's form.
6. **The refusal sweep's row 15:** `fannedBlock` is walked for `divide_block` though the measured guard refuses first. Either prove it unreachable and move it to the by-hand set with its proof line (batches 1, 3 and 4 show the form), or prove it reachable and leave it; say which in your record. A test file in the app target: build it (`xcodebuild build-for-testing`, headless).
7. **The final comment pass** over every source and test file this run touched (`git diff --name-only origin/main...HEAD` minus `notes/`): a claim the run falsified is corrected in place; comments are reduced to what CLAUDE.md's rule calls necessary (what is true now and why, one pointer at most; test oracle explanations always stay). No behaviour change: every suite you touch stays green.
8. `Tools/canon-size` run, its line in your record. The closing runs: the whole `VariorumMCPTests` target and the Core suites the earlier batches named, green, counts and skipped lines read; the app target builds for testing; the app-target TYPES owed a staged run named.

**In your record, for the architect's word-by-word read:** every canon line you changed, as old text → new text, file by file; the guide's new sentences verbatim; anything you chose not to change and why.

**Your premise check** applies as in every batch: where this brief is wrong about the code or the canon, say so and follow the spec.

**Done means:** every piece committed and pushed; no behaviour change; the suites green; your record complete as above. Your final message summarizes the record; the record is the deliverable.

## BATCH 5 — RECORD

*The implementer's working record (an `opus-implementer` session) — DONE: every piece committed and pushed. **Not done by this batch:** no `xcodebuild test` run (the app-target types below are owed a staged run, the orchestrator's to ask of dec3 — `TutorialMCPChapterTests` and the sweep among them, so the guide's new pin has not yet run); no walk (the run's closing wire walk follows this batch); the 167 pre-existing history markers in the touched files not reduced (piece 7); MCPSpec's field-guide sentence, `divide`'s OperationContracts line and OverallModel §3 not changed (listed for the architect); no tool's or operation's behaviour changed; no `MCPSession.instructions` edit (no truth pin required one); none of the shared ledgers (`notes/QUESTIONS.md`, `notes/AppSpecRecord.md`, the master plan, `notes/TICKETS.md`) touched — they are the merge moment's.*

### LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | This record; the commit trailers `Part of VX-1166` (the run's lines) and `Part of VX-1176` (piece 3) | DONE (this commit) |
| 2 | The guide's MCP chapter: lesson 3's Edit card names each act this door gained; `TutorialMCPChapterTests` extended against the catalog | DONE (this commit) — two sentences after the card's in-a-note list (verbatim under "The guide's new sentences", below); the pin's `editStep` literal grown with them (a justified edit of the card's own pin), `extract_block`, `move_span_to_take`, `take_to_block` in its edit-rung loop, each act and form read from its tool's description; lesson 6's digest loop grown (`move_span_to_take` answers `sha256`; `extract_block`, `take_to_block` answer none). The test build PENDING (piece 8's `build-for-testing`); the run itself owed a staged window |
| 3 | VX-1176: AppSpec §9's quiet-auto-commits item and `notes/MCPSpec.md`'s line name both of the door's brackets | DONE (this commit) — the restore road read first (below); the two lines as old → new under "Canon changes"; OverallModel §3 untouched (the flag stands in THE RIDER VX-1176) |
| 4 | `notes/MCPSpec.md`: the run's lines in place (the edit rung's five acts, the pending-typing list, the digest sentence, the divide and merge forms, VX-1179) | DONE (this commit) — four changes, each old → new under "Canon changes": the EDIT rung's list (one clause), the pending-typing list, the digest sentence, and one new passage, THE STRUCTURAL ACTS, after `rename_tag`'s; its one pointer the plan file |
| 5 | `notes/SurfaceContracts.md` Doors' clause; `notes/OperationContracts.md`'s pointer clauses; the parity audit's CLOSED notes | DONE (this commit) — one SurfaceContracts sentence; six OperationContracts clauses in `renameTag`'s form; the `mergeCeremony` presets line read and left (why, below); no `takeToBlockBelow` / `takesToBlocks` bullet written; the audit's rows 1–4 and 12 closed in row 5's form |
| 6 | The refusal sweep's row 15 (`fannedBlock` for `divide_block`): proven unreachable and moved, or proven reachable and left | DONE (this commit) — PROVEN UNREACHABLE and moved to the by-hand set with its proof line (below); counts 38 → 39 unspoken (16 graph + 18 by hand + 1 posture + 4 by their tool), 72 → 71 walked; the run's own comments in the file reduced to the rule (piece 7's, done here since the file was open). The test build PENDING (piece 8); its run owed a staged window |
| 7 | The final comment pass over every source and test file the run touched | DONE (this commit) — comment-only (proved per file: the non-comment lines of every edited Swift file equal HEAD's); the falsified claim corrected, the run's own comments brought to the rule; the pre-existing remainder left and counted (below). Suites PENDING (piece 8) |
| 8 | `Tools/canon-size`; the closing runs (the whole `VariorumMCPTests` target, the Core suites the earlier batches named); `xcodebuild build-for-testing`; the app-target types owed a staged run | DONE (this commit) — `Tools/canon-size`: **124,842 total (harness limit 150,000, headroom 25,158)** — CLAUDE.md 26,791 · CoreDescription 7,812 · OverallModel 18,765 · AppSpec 71,474 (+75 over VX-1162's close, the §9 phrase). On the tree at 50a69c056: the whole `VariorumMCPTests` target (`swift test --filter 'VariorumMCPTests\.'`) **815 tests in 150 suites passed**, 0 failed, no skipped line (the log's six "skipped" words are three test names, started and passed — `MCPProviderNeutralityTests`, which parses the seeder's O-4 fence, among the green); the Core suites the four batches named, as one filter (the union of their lists — every `MCP…ActsTests`, every `Structural…Tests`, every `…Lineage…Tests`, every `Undo…Tests`, every `Trash…Tests`, `RedoStackTests`, `NewBlockUndoTests`, `MergeJoinTests`, `MCPUndoDivergenceTests`, `MCPCommentHersTests`, `MCPCommentWordsTests`, `CommentTravelTests`, `InvariantSweepTests`, `NoteTrayTakesTests`, `PoolTrayQueryTests`, `PurgeOpsTests`, `RecoveryOpsTests`, `RestoreCostTests`, `VX1110FamilyScanTests`, `SyncConvergenceTests`, `UniqueReplacementTests`, `DanglingWingReadersTests`, `DivergeAndExtractSeamTests`, `SpanToTakeTests`, `TakeToBlockBelowTests`, `TakesToBlocksTests`, `BlockTakesProjectionTests`) **714 tests in 74 suites passed**, 0 failed; the skipped lines read — two, the env-gated `VX653LineageProbeTests` suite and its `seamHistoryCost()`, counted in the 714 and never run ungated. `xcodebuild -scheme Variorum -destination 'platform=macOS' -derivedDataPath DerivedData/vx1166 build-for-testing` from `App/Variorum/`, twice (after pieces 2 and 6, and after piece 7): ** TEST BUILD SUCCEEDED ** both, 0 errors; the only warnings in a touched file are six pre-existing main-actor warnings on `lineageRowTitle` in `TutorialSeeder.swift` (lines 1343–1663, nowhere near the Edit card). Headless premise check of the guide pin (it cannot run headless): the pinned `editStep` literal, assembled as Swift assembles it, is contained in the seeded card; every description substring the new `#expect`s read is in the catalog; `extract_block`, `take_to_block`, `divide_block` and `merge_blocks` name no `sha256`; `move_span_to_take` carries the digest sentence |

### Premise check (the brief against the code and the canon)

- **The wire's restore bracket** (`Operations.restoreCommitForClient`, `Operations+MCPNoteEdits.swift`): inside the act's one transaction, after the guard and `editableVariant`, a take already reading the commit's words writes nothing; otherwise a `kind='auto'` commit "before ‹client›'s restore" of the words it replaces, written only when the take is dirty against its last commit (`isDirty` — the standing dedupe), then her `restoreCommitRows`, then "after ‹client›'s restore" of the restored words, also only when dirty, stamped `now + 0.001` s. `edit_take`'s bracket (`editTakeUnderInsurance`, `Operations+MCPEdits.swift`) is the same shape: "before/after ‹client›'s edit", each deduped by `isDirty`, the after at +1 ms. So "each deduped, the after-stamp +1 ms" is true of both.
- **AppSpec §9's quiet-auto-commits item** in this tree already carries VX-1142's every-take occasion (main merged in at `ed28a8fcd`); the MCP phrase is its last item.
- **`notes/MCPSpec.md`** says the edit bracket's mechanics in one place ("edit_take brackets with the door's own quiet before/after savepoints (…)") and names the restore's insurance in the EDIT rung's list ("a commit restored (insured by before/after commits)"). The ticket's MCPSpec line is the first: it is where a bracket's names, dedupe and stamp are said, so it now says both. The second stays as written: it is true, and it points at that bracket by its words.

### The guide's new sentences (verbatim; PROVISIONAL words for her pass)

Lesson 3 ("how much, where, how long"), the Edit card, inserted after "…and edit, delete or restore any comment." and before "Across the library, …":

> It can pull a passage at the start or end of a block out into a block of its own, move a passage out of a take into a new take, and turn a take into a block of its own, or every take a block has except the one it shows. When it divides a block that has other takes, it can keep them on the top block or the bottom one, copy them to both, or decide where each take goes; when it merges two blocks, it can bring every take along, join only the two shown, or choose which takes to join.

The vocabulary follows the guide's own structure chapter ("keep the takes on the top block … keep them on the bottom, copy them to both"; "bring every take … only the two you were looking at"). The card's commits sentence ("When it rewrites the words of a take, Variorum first commits the words it replaces … and then commits the new words …") is left as it is: its pin and its seed comment scope it to `edit_take`'s rewrite (and `restore_commit`'s, the same bracket); `move_span_to_take` writes only the before-savepoint, and the new sentence does not claim a commit for it (the tool's description says it).

### Canon changes, file by file (old → new)

**`notes/AppSpec.md` §9, "Quiet auto-commits" — its last item (piece 3, VX-1176):**
- old:
  > and the MCP door's `edit_take` bracket ("before/after ‹client›'s edit", deduped, the after-stamp +1 ms; `notes/MCPSpec.md`).
- new:
  > and the MCP door's two brackets, `edit_take`'s and `restore_commit`'s ("before/after ‹client›'s edit", "before/after ‹client›'s restore", each deduped, the after-stamp +1 ms; `notes/MCPSpec.md`).
- The one pointer stays `notes/MCPSpec.md` (the door's home, which carries VX-1176).

**`notes/MCPSpec.md` — the bracket sentence (piece 3, VX-1176):**
- old:
  > edit_take brackets with the door's own quiet before/after savepoints ("before/after <client>'s edit", deduped, +1 ms after-stamp — one of AppSpec §9's insurance occasions);
- new:
  > edit_take and restore_commit bracket with the door's own quiet before/after savepoints ("before/after <client>'s edit", "before/after <client>'s restore", each deduped, +1 ms after-stamp — one of AppSpec §9's insurance occasions; VX-1176);

**`notes/MCPSpec.md` — the EDIT rung's list ("The EDIT rung is as capable as her at the keyboard (R-VX184-1)"; piece 4):**
- old:
  > a note renamed; a lens deleted; across the library
- new:
  > a note renamed; a lens deleted; a passage made its own block or moved into a new take, a take or a block's other takes made blocks, and a divide or merge in any of her sheets' arrangements (THE STRUCTURAL ACTS, below); across the library

**`notes/MCPSpec.md` — "Her pending typing lands first (VX-275 · VX-323, her ruling (a))", the list (piece 4):**
- old:
  > and since VX-771 `copy_note_to_wing` (the same copy) — the door flushes
- new:
  > and since VX-771 `copy_note_to_wing` (the same copy), and `extract_block`, `move_span_to_take` and `take_to_block` (each cuts or copies a take's stored words; THE STRUCTURAL ACTS) — the door flushes

**`notes/MCPSpec.md` — the write digest's sentence ("The write digest (VX-254)"; piece 4):**
- old:
  > `insert_blocks`, `duplicate_note`, `edit_take` and `restore_commit` answer it per take; `divide_block`, `merge_blocks` and `save_version` answer none
- new:
  > `insert_blocks`, `duplicate_note`, `edit_take`, `restore_commit` and `move_span_to_take` (the source take as it now stands, and `new_take_sha256` for the new take) answer it per take; `divide_block`, `merge_blocks`, `extract_block`, `take_to_block` and `save_version` answer none
- `extract_block` and `take_to_block` join the "answer none" half because the sentence lists both halves and both are true of them (§3a law 9 — a structural act answers ids); the pointer that follows, P-VX254-1/2, is that rule's. The architect may prefer the brief's letter (only `move_span_to_take`): then the second half's two names come out.

**`notes/MCPSpec.md` — a new passage after `rename_tag`'s, before "No wire answer shows a raw Swift case (VX-362)" (piece 4; `divide_block`'s and `merge_blocks`' forms and VX-1179 are in it):**
- old (the seam it lands in):
  > `replace_tag`'s reach-only contrast said in both descriptions. **No wire answer shows a raw Swift case (VX-362):**
- new (the passage, verbatim):
  > **THE STRUCTURAL ACTS (EDIT; the record `notes/plans/vx-1166-execution-plan.md`, its §3c calls PROVISIONAL):** her structural doors on the wire, each at EDIT on the note, flushing her pending typing first, decided twice (the snapshot decision with her ask, then the guard inside the operation's own transaction), each landed act ONE client-named ⌥⌘Z entry with exact-row redo, every refusal in words through the one chain. A quoted locator — `starts_with`, `ends_with`, `passage` — must occur EXACTLY ONCE in its take's stored text, byte for byte (`edit_take`'s replace rule), found after her pending typing has landed and re-verified inside the act's transaction (a moved text refuses as `bufferChangedSinceGesture`); none or several refuse naming the count, an edge inside a character refuses in words, and the cut falls exactly at the locator's edge, never snapped. **`extract_block`** (her Extract): `block_id` and exactly one of `starts_with` (the passage runs from those words to the END of the shown take, the new block standing after) · `ends_with` (from the take's START through those words, the new block standing before); the block keeps its identity and every other take, only the shown take losing the passage, with extract's own seam trim; a passage holding no words, or all of the take's words (the answer naming `move_block`), refuses; it answers `note_id`, `block_id`, `new_block_id`, `new_take_id`, `placed` and `other_takes_untouched`. **`move_span_to_take`** (her Move into a New Take): `take_id` and `passage`; the quiet savepoint first (deduped — `savepoint_commit_id` only when one was written), the passage leaving the take exactly as quoted for a new take at the fan's end, unlabelled and never chosen; a passage that would leave the take blank refuses (`edit_take`'s blank rule); it answers `sha256` of the take as it now stands, `new_take_id` and `new_take_sha256`. **`take_to_block`** (her Move Take into a Block Below and Turn All Takes into Blocks): exactly one of `take_id` (that take becomes a block right below its block, the answer naming the take the block now shows, `shown_take_id`) · `block_id` (every other take holding text becomes a block below it in fan order, the shown take staying, `skipped_blank_takes` counting the empty ones); each source take archived on its block with its commits, label and lock, each new block holding a copy of its words and label with the block's comments and a lineage edge. **`divide_block` takes her divide sheet's forms, never mixed:** `second_half_starts_with` with `takes` — `"top"` (the default; a call without it answers as it always did), `"bottom"` (the other takes ride whole onto the second block), `"both"` (copied whole onto both, `divideDuplicating`) — or `cuts` (at most 200), one entry per take placed, `{take_id, second_half_starts_with}` cut where those words begin in that take's own text or `{take_id, whole_on: "first" | "second"}`, a take not named staying with the original, preserved whole in lineage (`divideW`); an entry's take is judged by the block's live active fan alone; on a block with one take every form is the plain divide; every `second_half_starts_with` keeps the tool's own character-stepping count; a cut inside a character, or after only spaces or line breaks, refuses in its own words; each new block shows the shown take's half where it has one, else its first take; the answer adds each form's counts. **`merge_blocks` takes her merge sheet's forms, never mixed:** `takes` — `"all"` (the default; the call it always was) · `"shown"` (the plain merge of the two shown takes, the other takes staying with the released sources) — or `pairings` (`{first_take_id, second_take_id, join: "newline" | "space" | "none"}`) and `carry_take_ids`, at most 200 each (`mergeCeremony`), a take in one pairing or one carry at most, at least one named, each judged by its named block's live active fan alone (a carry by either block's); the merged block shows the pairing of the two shown takes when given, else the first pairing, else the first carried take; the new forms answer `paired`, `carried` and `stayed_behind`. `merge_blocks` decides the second block's note FIRST on every form, by the guard's own rule and words with no ask raised for it, before either fan is read, so a hidden and a missing second block answer alike. Every divide and merge form re-verifies inside the act's transaction what its arrangement was built from — the fans and the shown takes — and anything moved refuses as `bufferChangedSinceGesture`.
- One pointer, the plan file, in the passage's head; no ruling ids, tickets or dates inside it (VX-1179's fix is said without its number — the record carries it). "its §3c calls PROVISIONAL" marks the whole family once rather than per clause; the merge moment's QUESTIONS number may replace that phrase.

**`notes/SurfaceContracts.md` — Doors to the outside, the MCP door's bullet, after the lanes sentences and before "Level 3 (chat) is deferred." (piece 5):**
- old:
  > never what it assembles or what a grant reaches (VX-1079, VX-1050; `notes/MCPSpec.md`). Level 3 (chat) is deferred.
- new:
  > never what it assembles or what a grant reaches (VX-1079, VX-1050; `notes/MCPSpec.md`). At edit an AI client also makes her structural acts — a passage at a block's start or end made its own block, a passage moved into a new take (each named by quoted words that occur exactly once, the cut falling exactly there), a take or a block's other takes made blocks, and a divide or merge in every arrangement her sheets offer — each one client-named ⌥⌘Z entry, her pending typing landing first (`notes/plans/vx-1166-execution-plan.md`). Level 3 (chat) is deferred.

**`notes/OperationContracts.md` — the wire's pointer clause on each operation the door now wraps, appended to the operation's own line in `renameTag`'s form ("The wire's `rename_tag` wraps it in one client-named undo (`notes/MCPSpec.md`, VX-1050).") (piece 5):**
- `extract` — appended after "…and the editor may hint.":
  > The wire's `extract_block` wraps it in one client-named undo (`notes/MCPSpec.md`, VX-1047).
- `moveSpanToNewTake` — appended after "…and empty is legal (I10 untouched).":
  > The wire's `move_span_to_take` wraps it in one client-named undo (`notes/MCPSpec.md`, VX-1048).
- `divideW` — appended after "…The sheet's presets: … choose per take.":
  > The wire's `divide_block` wraps it in one client-named undo on a fanned block: its `cuts` form is this operation with `displayedVariantID` nil, and its `takes` `"top"` and `"bottom"` the keep-on-top and keep-below compositions over it (`notes/MCPSpec.md`, VX-159).
- `divideDuplicating` — appended after "…reads twice.":
  > The wire's `divide_block` with `takes: "both"` wraps it in one client-named undo on a fanned block (`notes/MCPSpec.md`, VX-159).
- `merge` — appended after "…adjacency required.":
  > The wire's `merge_blocks` wraps it in one client-named undo with `takes: "shown"`, and by default on a pair with no fan (`notes/MCPSpec.md`, VX-159).
- `mergeCeremony` — appended after "…byte-identical to `merge`.":
  > The wire's `merge_blocks` wraps it in one client-named undo with `pairings` and `carry_take_ids`, and by default on a fanned pair as the carry-all (`notes/MCPSpec.md`, VX-159).
- Each clause names the default road beside the new form where the same operation carries both (today's `divide_block` on a fanned block is keep-on-top over `divideW`; today's `merge_blocks` is `merge` on a pair with no fan and the carry-all over `mergeCeremony` otherwise), so no clause reads as the operation's only wire road. "On a fanned block" is said where a block with one take takes the plain `divide` instead (P-1166-5). `renameTag`'s form carries two pointers (the spec and the ticket); these follow it.

**`notes/plans/vx-981/mcp-parity-audit.md` — rows 1–4 and 12, the Recommendation cell replaced by the CLOSED note, as row 5's was (not canon; piece 5):** each now reads "CLOSED at VX-1166 (2026-12-03): ‹the tool› built … one client-named undo (`notes/MCPSpec.md`; the record `notes/plans/vx-1166-execution-plan.md` BATCH n)" — row 1 naming R-1166-4 and the byte rule (P-1166-8), row 2 `passage` (P-1166-1) and the blank refusal (P-1166-2), rows 3 and 4 R-1166-3 and the unchanged call, row 4 VX-1179, row 12 the two forms. The replaced recommendations stay in the audit's history (`9de8a16d5`); P-1166-8's mention of row 1's proposal ("as `divide_block` matches") reads there. The date is this batch's; if the run merges on another day the closeout corrects it.

### Lines read and left (for the architect)

- **`notes/OperationContracts.md`, `mergeCeremony`'s "Presets: bring every take (default), only the two shown, pair by hand."** (batch 4's find 1). Read against the code: the line names the sheet's presets, which is true; it does not say which operation runs "only the two shown". Her door runs that preset as the plain `merge` (`MergeArrangement.swift`), and so does the wire (PB4-1); the rows are those `mergeCeremony` with the one pairing would mint (the line's own last sentence: "A merge with no fan is byte-identical to `merge`", and on a fanned pair both leave the other takes with the released sources). Not false as written, so it stands; the `merge` line's new clause says where the wire's `shown` lands.
- **`notes/OperationContracts.md` has no bullet for `takeToBlockBelow` / `takesToBlocks`** — not written (the brief's flag for her; §3d's handoff note).
- **`notes/OperationContracts.md`, `divide`'s line** — the wire's `divide_block` reaches the plain `divide` on a block with one take (every form — P-1166-5), as today's call always did. The brief's list does not name `divide`, so no clause was added there; the architect may want one in the same form.
- **`notes/OperationContracts.md`, the split taxonomy's header** ("One snapping rule serves every cut: plain divide, the ceremony's per-take cuts, `CutPropagation`'s seeding and extract's span edges all consult the Domain `BoundarySnapping`"). Her doors snap before they call; the operations themselves consult `BoundarySnapping` for their predicates and seam trims, which the wire's acts reach too. The wire's cuts are never snapped (P-1166-3, and `divide_block` before this run) — said in MCPSpec's passage; the header is left as it is.
- **`notes/MCPSpec.md`, the EDIT rung's "a commit restored (insured by before/after commits)"** — true, and the bracket sentence now names the restore's bracket; left (piece 3's premise check).
- **`notes/MCPSpec.md`, "The docs teach the as-built door (VX-197)"** — "lesson 3 naming every rung's acts this door gained through VX-809 (…) and through VX-1085 (…)". Lesson 3 now also names this run's acts (piece 2). The sentence is not false as written (it lists what lesson 3 names, not all it names), and the brief does not name it, so it is unchanged; the architect may want "and through VX-1166 (a passage made its own block or moved into a new take, takes made blocks, the divide's and merge's forms)" there.
- **`notes/OverallModel.md` §3** names "the MCP door's `edit_take` bracket" only — not this batch's to change (THE RIDER VX-1176's flag for her).

### The refusal sweep's row 15 — `fannedBlock`, proven unreachable on the wire

- **Its one thrower** is `Operations.divideRows` (`Operations+Structural.swift`): a placed block whose live active takes number anything but one refuses `fannedBlock`. `divideRows` has two callers, `divide` and `splitBlockAtNewlines`.
- **`splitBlockAtNewlines` has no wire caller**: `grep -rn 'splitBlockAtNewlines(' Sources App/Variorum/Variorum App/Variorum/Shared` finds only her doors (`BlockTOCView`, `TakesStructureController`, `EditorSurfaceController`).
- **`divide` has one caller under `Sources/`**: `Operations.divideBlock(_:arranging:measuredFan:…)` (`Operations+MCPEdits.swift`), which calls it only when the MEASURED fan holds at most one take (`fan.count <= 1`) and passes the measured guard as `divide`'s `guardedBy`. `divide` runs that guard FIRST inside its own transaction, before `divideRows`; the guard refuses `bufferChangedSinceGesture` unless the live active fan's ids equal the measured fan's (and the shown take is the measured one with the measured text). So when `divideRows` counts, the live active fan IS the measured fan: one take passes its check.
- **The measured fan cannot be empty**: a live placed block always has a live active take (I10 — `archiveVariant` / `deleteVariant` refuse the last one, and SyncSpec §7's two I10 repairs, the double-tombstone and the archive/archive races, restore one inside the apply that would break it). So `fannedBlock` is unreachable on every `divide_block` form — and was before this run (today's road had the same guard and the same `fan.count` test).
- **The proof line** (`unspokenOnTheWire["fannedBlock"]`): "divide_block calls the plain divide only when its measured fan holds one take, and the measured guard runs first in divide's transaction, refusing unless the live active fan is still exactly that fan (I10 keeps it from being empty); splitBlockAtNewlines, divide's other road to it, has no wire caller".
- Her doors still meet it (her table words it, `OpsRefusalTable`); the walk simply no longer carries it as a wire case.

### The final comment pass (piece 7)

**Scope as done:** every Swift file in `git diff --name-only origin/main...HEAD` outside `notes/`, plus this batch's three. Read for (a) claims the run falsified, anywhere in those files, and (b) the run's OWN comment lines (the lines its diff adds) against CLAUDE.md's rule. Every edit is comment-only: for each edited file the non-comment lines equal HEAD's (`diff` of the files with `//` lines stripped — all fifteen "comment-only").

**(a) A claim the run falsified, corrected in place:**
- `Operations+MCPEdits.swift`'s header said the wire's structural acts compose ONE way ("a divide on a fanned block is keep-on-top …, a merge where either side carries a fan is the carry-all merge …, and every other case is the plain op"). Now: those are the defaults, and the divide's and merge's other arrangements are her sheets' presets and hand placement (`MCPDivideArrangement`, `MCPMergeArrangement`).
- No other falsified claim found: the headers of `MCPWriteTools+Edit.swift` and `MCPToolCatalog.swift` list the rung's ORIGINAL tools as provenance ("U3 the EDIT rung (`edit_take`, `divide_block`, …)"), which stays true; the refusal sweep's header tallies are the original sweep's, kept as its oracle.

**(b) The run's own comments, brought to the rule:**
- Ladder and review ids out: "(U3 ladder round 1, F2)" and "(the 13d F-3 class, never a fallback)" in `mergeBlocks`' guard (`Operations+MCPEdits.swift`; the run had moved both from the old body) — the guard's reason kept, "never a fallback to another take"; "SEAM 2b" / "SEAM 3b" from three test headers; "batch 1's inside-a-character sentence" → "the passage tools' inside-a-character sentence"; the sweep's "VX-159 (A JUSTIFIED EDIT — … BATCH 3 — RECORD, piece 7)" blocks folded into one present-tense line per count.
- Status words out: the four "MARK: - The words (one family; drafted for her wording pass)" → "(one family)"; "(PROVISIONAL PB2-1)" → "(PB2-1)" (`MCPTakeToBlockServerTests`); "PROVISIONAL words" out of this batch's own pin comment.
- Pointers to one: "(R-825; VX-1179)" → "(R-825)" in `MCPWriteTools+MergeForms.swift`'s header.
- Time-relative words made timeless: "a call without `takes` is the call it always was" → "the default, so a call without `takes` keeps them on top" / "… brings every take"; "answers as that call always did" → "is refused for them"; "is the call it always was" → "is the default, `takes: "all"`"; "a call with neither is today's call" (the catalog) → "a call naming neither form is the default, `takes: "all"`"; "Every call that landed before the per-take form lands the same (P-1166-8 records …)" → "Both forms count alike (P-1166-8: the passage tools count bytes instead)"; "Today's keep-on-top / carry-all road" → "The default …"; "Features: no red-on-old owed (the arrangements did not exist on the wire)" → "These pin a feature, so no red-on-old is owed"; "today's call" → "the call naming no form" / "with no form" in the merge forms, reach and two-store files; "today's rule" → "the tool's counting rule".

**Left as they are, deliberately:**
- `MCPDivideUnchangedCallServerTests.swift` and `MCPMergeUnchangedCallServerTests.swift` — unedited since the commits that wrote them (the seams verify `git diff 1484d8d38 HEAD` / `git diff 8dac1018f HEAD` empty). Their "today's call" names their oracle: the call's answer as it stood before the run, pinned byte for byte.
- `MCPMergeSecondBlockReachServerTests`' case label `"today's call"` — a string in the test's table (failure-message text), not a comment; no code changed in this pass.
- **The pre-existing remainder**: 167 comment lines in the touched files still carry other efforts' batch, ladder or round ids, "SEAM", or the word PROVISIONAL (per file, most first: `MCPToolCatalog.swift` 34, `TutorialMCPChapterTests.swift` 24, `MCPTwoStoreCatalogArms.swift` 19, `MCPPaneCopy.swift` 16, `MCPServerTests.swift` 12, `MCPWriteServerTests.swift` 10, `MCPWriteTools+Edit.swift` 8, `MCPWireRefusalSweepTests.swift` 8, `TutorialSeeder.swift` 6, `Operations+MCPWrites.swift` 5, `Operations+MCPEdits.swift` 5, `MCPHerEditorServerTests.swift` 4, `Operations+Structural.swift` 4, and 1–2 in eight more). None is this run's, and none is false of the code as far as this pass read; reducing them is a whole-file rewrite of other efforts' records across 21 files, which this batch did not take on without the architect's word. The test files' "A JUSTIFIED EDIT, the ritual" labels are the pin-edit convention those files keep.

### App-target test types owed a staged run

`-only-testing` TYPE names, all in `App/Variorum/VariorumTests`:
- **EDITED by this batch:** `TutorialMCPChapterTests` (the Edit card's grown pin, the edit-rung loop, the descriptions, the digest loops) and `MCPWireRefusalSweepTests` (`fannedBlock` moved; the counts 39 and 71 — its walk is the proof the edit is honest).
- **Batch 4's eight, still owed at this tip** (gate B ran batches 1–3 only): the two above plus `MCPWingFacesTests`, `MCPEditParityFacesTests`, `MCPLibraryParityFacesTests`, `MCPDeliberateFacesTests`, `MCPEditFacesTests`, `MCPHerEditorDoorTests`.
- **Because the seed (a source) changed:** `TutorialWalkTests` and `TutorialCurrencyTests` (whole-guide walks), and the two source scans that read `TutorialSeeder.swift` by path, `HelpMenuNamingTests` and `StarDoorTests`. None is expected to move (no chord, em dash, shouted word or "savepoint" in the new sentences; the card stays one paragraph); the merge gate's whole Mac target covers them in any case.

### Found, not this batch's

1. **`notes/MCPSpec.md`'s field-guide sentence** ("lesson 3 naming every rung's acts this door gained through VX-809 … and through VX-1085 …") could name this run's acts; not named in the brief, so unchanged (Lines read and left, above).
2. **`notes/OperationContracts.md`'s `divide` line** carries no wire clause although `divide_block` reaches the plain `divide` on a one-take block (true before this run too).
3. **167 pre-existing history markers** in the run's touched files (piece 7's remainder, counted per file there).
4. **Six main-actor warnings** on `TutorialSeeder.lineageRowTitle` (pre-existing, outside the MCP chapter).

## HER RULING R-1166-5 — the cast after the Fable limit (2026-12-03, ~15:01 MST)

**Her words, verbatim:** "I've changed your model to opus because we hit the Fable limit - continue your work. Opus only reviews are fine."

**What it changes.** R-1166-1 said ladder round 1 is a fresh `fable-reviewer`. From here every ladder round is a fresh `opus-reviewer` (her word: "Opus only reviews are fine"). The orchestrator is now Opus as well; the role is unchanged (the orchestrator never implements). Implementers were Opus already. Nothing in this run touches `Sync/`, custody or the editor seam, so CLAUDE.md's Fable-required class does not apply. Under a same-model ladder the orchestrator arbitrates disputes against the spec.

## SEAM 5 — the architect's check of batch 5 (2026-12-03, 15:19 MST)

**Verified, not trusted.** Tree clean, every commit pushed (tip `db09df7ca`). I read every canon change by word-diff against what each seam verified in the code:

- AppSpec §9, quiet auto-commits: the door's two brackets named, `edit_take`'s and `restore_commit`'s, each deduped, the after-stamp +1 ms (VX-1176; batch 5 read `restoreCommitForClient` first).
- `notes/MCPSpec.md`: the bracket sentence (VX-1176); the edit rung's acts; the pending-typing list; the digest sentence (`move_span_to_take` answers digests; `extract_block` and `take_to_block`, structural acts, answer none — kept, it is true and §3a law 9); the new passage THE STRUCTURAL ACTS, each clause matching the tool as built and checked at seams 1–4.
- `notes/SurfaceContracts.md`, Doors: one sentence.
- `notes/OperationContracts.md`: the wire clause on `extract`, `moveSpanToNewTake`, `divideW`, `divideDuplicating`, `merge` and `mergeCeremony`, in `renameTag`'s form. Its choice to leave `mergeCeremony`'s presets line stands: the line is not false.

**One canon fix of my own**, a completion, not a new rule: MCPSpec's field-guide sentence, which lists the acts lesson 3 names per effort, gains "and through VX-1166 (a passage made its own block or moved into a new take, takes made blocks, and every arrangement of her divide and merge sheets)" — lesson 3 now names them, so the sentence was incomplete.

**Owed in gate C** (12 app-target types): `TutorialMCPChapterTests` and `MCPWireRefusalSweepTests` (edited here), `MCPWingFacesTests`, `MCPEditParityFacesTests`, `MCPLibraryParityFacesTests`, `MCPDeliberateFacesTests`, `MCPEditFacesTests`, `MCPHerEditorDoorTests`, and, because the seed file changed, `TutorialWalkTests`, `TutorialCurrencyTests`, `HelpMenuNamingTests`, `StarDoorTests`.

**`Tools/canon-size`** (batch 5's run): 124,842 of 150,000. Re-run at the merge moment.

**Her pick on the older comment markers:** "Ticket a VariorumMCP pass" — this run leaves them; **VX-1184** (Low · Debt · Confirmed · MCP, Backlog, blocked by VX-1166 · VX-1167 · VX-1168 · VX-1169) holds a comment-only pass over `Sources/VariorumMCP/` and its tests, after the four parity umbrellas merge.

**The older comment markers (batch 5's piece 7 note).** 167 comment lines in 21 files this run touched carry earlier efforts' batch, run and status markers that CLAUDE.md's comment rule forbids; the repo-wide comment pass (VX-1141) did not reach `Sources/VariorumMCP/`. The closeout rule says a touched file's comments are reduced to what is necessary; three sibling MCP umbrellas edit the same files. Put to her at this seam; her answer is recorded below when it comes.

## THE SECOND RIDER: VX-1177 (seated 2026-12-03, 15:56 MST, at her word relayed by dec3)

**Her ruling, as relayed by dec3 from her VX-1162 handoff sitting:** VX-1177 is a "Rider on vx-1166". The merged VX-1162 record and handoff carry it ("VX-1177 relayed to it through dec3 as your rider"); it was already a sub-issue of VX-1166. Roster: seven — VX-1047 · VX-1048 · VX-1049 · VX-159 · riders VX-1176 and VX-1177 · VX-1179, found in the run.

**VX-1177 (Low · Debt · Takes & Lenses · Confirmed).** `editTakesAtomically` — the operation behind the Mac's Delete in Every Take and Replace in Every Take — has no contract line in `notes/OperationContracts.md` or in AppSpec §9's per-operation list, though §9's insurance list names it. The fix is canon wording only: its full contract, derived from the code and its tests, under its §9 subsection in OperationContracts, plus §9's one line. It rides batch 6, docs only. It is not an MCP act.

## BATCH 6 — BRIEF (the rider VX-1177: `editTakesAtomically`'s contract)

**You are this run's batch 6 implementer. Docs only: no source or test file changes.** Read, in full and yourself: `CLAUDE.md` (especially "Canon hygiene — the two-file rule"); AppSpec §9 (auto-loaded) and `notes/OperationContracts.md` IN FULL; this file's "THE SECOND RIDER: VX-1177"; `notes/plans/fixes/vx-1162-doc-residuals.md`'s F4 disposition. Then the code and its proof: `Sources/VariorumCore/Operations/Operations+TakeEdits.swift` (whole), every test that calls `editTakesAtomically` (`grep -rln editTakesAtomically Tests App/Variorum/VariorumTests`), and the doors that call it (`grep -rn editTakesAtomically App/Variorum`). `notes/AppSpecDeltaArchive.md` holds the operation's original rulings — search it for the operation's name and for "Every Take"; it is a frozen archive, read for meaning only.

**Build, a commit per piece, every message ending `Part of VX-1177`:**

1. Your record section at this file's end (`## BATCH 6 — RECORD`, LIVE STATUS first).
2. **The contract, derived from the code and its tests, written in `notes/OperationContracts.md`** under the §9 subsection it belongs to (the operation edits takes' buffers across blocks: "Blocks, variants, savepoints" is the likely home — say why if you place it elsewhere), in the file's own register: what rows it writes, its refusals, what it stamps (touch, churn), its insurance savepoints, its undo posture (one entry? a compound? structural?), the seal and the lock, and its doors. Each clause must be something a line of code or a test proves; cite neither in the canon text, but list in your record, clause by clause, the line or test that proves it. One pointer at the end (this plan file, or VX-1177).
3. **AppSpec §9's one line** for the operation, in the same subsection, in the one-line register of the lines around it.
4. `Tools/canon-size`, its line in your record.

**Change nothing else in canon.** Where the code and an existing canon line disagree, do not change the existing line — list it in your record for the architect. In your record: both new lines verbatim, and the proof list.

**Done means:** every piece committed and pushed; no source or test file touched; your record complete. Your final message summarizes it.

## BATCH 6 — RECORD

*The implementer's working record (an `opus-implementer` session) for the rider VX-1177. Docs only. **Not done by this batch:** no source or test file touched; no build, no test run (none needed, none owed — nothing executable changed); no walk (a canon wording batch has no surface); no existing canon line changed (the disagreements found are listed below for the architect); none of the shared ledgers (`notes/QUESTIONS.md`, `notes/AppSpecRecord.md`, the master plan, `notes/TICKETS.md`) touched — they are the merge moment's.*

### LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | This record | DONE (`786cacc4b`) |
| 2 | `notes/OperationContracts.md`: `editTakesAtomically`'s contract under "Blocks, variants, savepoints" | DONE (`29763f26c`) — placed after `moveSpanToNewTake`'s line (why, below); verbatim and its proof below |
| 3 | AppSpec §9: the operation's one line, same subsection | DONE (`6046c7828`) — after `moveSpanToNewTake`'s line, as in OperationContracts; verbatim and its proof below |
| 4 | `Tools/canon-size`, its line here; the record closed | DONE (this commit) — **125,330 total (harness limit 150,000, headroom 24,670)**: CLAUDE.md 26,791 · CoreDescription 7,812 · OverallModel 18,765 · AppSpec 71,962 (+488 over batch 5's 71,474, the one line). The lines read and left, and what was found, are below |

### Where it sits, and why

"Blocks, variants, savepoints", directly after `moveSpanToNewTake`: the operation writes take buffers and nothing structural (no block, placement, edge or take is minted or released), and its neighbour there is the one other buffer-writing operation that registers a structural-undo entry and keeps an insurance savepoint. "The split taxonomy" is for operations that change block boundaries, which this one never does.

### The OperationContracts line (verbatim)

> - **editTakesAtomically(edits, undoLabel)** rewrites the buffers of any number of takes, across any number of blocks, in one transaction. Each `TakeEdit` names a take, its whole new text and the edit's churn cost (`charDelta`), and may carry an `expectedText`. All or nothing: a dead take (`variantNotFound`), an archived one (`archivedVariant`), a locked one (`lockedVariant`), one under a sealed post (`lockedPost`) or one whose buffer no longer holds its `expectedText` (`bufferChangedSinceGesture`) refuses the whole batch, and nothing is written. An edit whose text, U+0000 removed, already equals the buffer writes nothing — no savepoint, no stamp — so a batch of only such edits is a pure compare-and-set that registers no undo entry. Each take it changes is first insured by one quiet `auto` savepoint when dirty (its buffer differs from its last savepoint, or it has none and is not empty), then gets the new `working_text` and `updated_at`, and stamps its post as a text edit does — touch, and its own `charDelta` as churn (§10); a take whose block has no placement stamps nothing. One structural-undo entry under the caller's label covers every take it changed — the inverse puts back each pre-edit text, the redo each post-edit text — and inside a compound it is one leg of the compound's entry. The doors are the Mac's: **Delete in Every Take** (the Block menu and Write's context menu; fired from the Takes or Lenses board, it moves to Write and runs there) and **Replace All in Every Take** (Edit ▸ Find; its undo entry reads "Replace in Every Take"). Each flushes first and lands through the one structural door, whose rewrite clears text undo, so ⌥⌘Z, never ⌘Z, takes the act back; for each block it acts on it sends the shown take's edit and every other live, active take's where the passage is found without guessing, each edit carrying the text it was planned against as its `expectedText`; another take that is locked, or that the passage cannot be found in without guessing, is skipped and named, never sent. Inside their own compounds, the cross-block compound (both platforms) runs it first as a no-op compare-and-set of its surviving ends and then for their edits when they do not join, and the Mac's Make Block across blocks runs it as a no-op compare-and-set of its divided edges (VX-1177).

### The proof, clause by clause

Paths are repo-relative; `TakeEdits` = `Sources/VariorumCore/Operations/Operations+TakeEdits.swift`, `ESC` = `App/Variorum/Variorum/Features/Editor/EditorSurfaceController.swift`. Line numbers are this tree's (`786cacc4b`).

| Clause | Proved by |
|---|---|
| rewrites the buffers of any number of takes, across any number of blocks | `TakeEdits:49` takes `[TakeEdit]`; `:54–77` loops every edit, each resolving its own take (`editableVariant`), no block constraint. Tests: `BoundaryFluidityTests.deleteInEveryTakeAppliesWhereUniqueAndReportsSkips` (two takes of one block); `CrossBlockCompoundTests.aFanOnASurvivingEndKeepsTwoBlocksAndTouchesOnlyTheChosenTake` (ends of two blocks through `CrossBlockCompound.swift:574–581`) |
| in one transaction | `TakeEdits:51` — the whole loop is one `database.write`; `Sources/VariorumCore/Persistence/AppDatabase.swift:188–190` hands it to the GRDB writer's `write`, one transaction |
| each `TakeEdit` names a take, its whole new text, the churn cost, an optional `expectedText` | `TakeEdits:16–36` (`variantID`, `newText`, `charDelta`, `expectedText: String? = nil`); `:71` the new text replaces the buffer whole |
| a dead take refuses (`variantNotFound`) | `TakeEdits:55` → `Operations+Variant.swift:678` → `Operations.swift:148–153` |
| an archived one (`archivedVariant`) | `Operations+Variant.swift:679–681` |
| a locked one (`lockedVariant`) | `Operations+Variant.swift:682–684` |
| one under a sealed post (`lockedPost`) | `Operations+Variant.swift:685` → `Operations.swift:188–192` → `:180–184` (`container.locked`, the seal) |
| a stale `expectedText` refuses (`bufferChangedSinceGesture`) | `TakeEdits:56–58`; the doc `:20–24` |
| refuses the whole batch, and nothing is written | every refusal above throws inside the one write (`TakeEdits:51`), so the transaction rolls back — earlier targets' buffers and any insurance savepoint already inserted included; the doc `:38–39` ("all-or-nothing"). Test: `CrossBlockCompoundTests.aLockedTakeInTheRunRefusesTheWholeGestureNamingTheLock` (nothing changed — through the compound) |
| an edit whose text, U+0000 removed, equals the buffer writes nothing — no savepoint, no stamp | `TakeEdits:62` (`StoredText.stripped`), `:63` `continue` before the insurance (`:64–66`), the write (`:71–73`) and the stamp (`:74–76`). U+0000 test: `StoredTextNullStripTests.theCrossBlockCompoundStoresItsTextWithoutTheNull` |
| a batch of only such edits is a pure compare-and-set that registers no undo entry | the guards and the CAS run before the no-op check (`TakeEdits:55–58` before `:63`); `:80` returns before `registerStructuralEntry` when no take changed. Callers that rely on it: `CrossBlockCompound.swift:555–564`, `ESC:2123–2142` |
| each take it changes is first insured by one quiet `auto` savepoint when dirty | `TakeEdits:64–66` (`insertCommit(…, kind: .auto, message: nil)`, before the write at `:71–73`) |
| dirty = differs from its last savepoint, or none and not empty | `Operations+Variant.swift:763–773` (`isDirty`) |
| then gets the new `working_text` and `updated_at` | `TakeEdits:71–73` |
| stamps its post as a text edit does — touch, and its own `charDelta` as churn (§10) | `TakeEdits:74–76` (`registerTextChange`, `charDelta: edit.charDelta`, `forceMajorRevision: false`) → `Operations+Variant.swift:801–825` (`last_touched_at`, `Churn.accumulate`, a crossed threshold stamps `last_major_revision_at` and rebaselines) |
| a take whose block has no placement stamps nothing | `Operations+Variant.swift:804` |
| one structural-undo entry under the caller's label covers every take it changed | `TakeEdits:67–70` collects a pre-image per changed take; `:85–88` registers once with `label: undoLabel`; `Operations+UndoInverses.swift:579–605` → one `undoStack.register`. Tests: `TakesFindReplaceTests.replaceAllInEveryTakeReachesTheTakeTheNoteDoesNotShow` (depth 1, top label "Replace in Every Take", two takes changed) |
| the inverse puts back each pre-edit text, the redo each post-edit text | `Operations+UndoInverses.swift:319–340` (`preImage.text`), `:496–509` (`preImage.postOpText`). Tests: `RedoStackTests.redoingATextEditPutsThePostEditTextBack` (both halves, label); `TakesFindReplaceTests.undoReturnsEveryTakeTheActTouched` and `BoundaryFluidityTests.deleteInEveryTakeAppliesWhereUniqueAndReportsSkips` (one undo returns every take) |
| inside a compound it is one leg of the compound's entry | `Sources/VariorumCore/Operations/UndoStack.swift:271–274` (a registration under a collector is collected) and `:357–371` (the compound registers one entry over its legs). Test: `CrossBlockCompoundTests.theWholeGestureIsOneUndoEntryAndRedoReturnsTheExactRows` (depth +1 for the whole compound) |
| the doors are the Mac's | callers of the operation, by grep: `ESC:2587` and `:2834` (the two doors), `:2142` (Make Block), `CrossBlockCompound.swift:557`, `:580`; `App/Variorum/VariorumMobile` carries no "Every Take" door (grep) |
| Delete in Every Take: the Block menu and Write's context menu | `App/Variorum/Variorum/Registry/CapabilityRegistry.swift:255–259` (`doors: [.menuBar, .contextMenu]`); `App/Variorum/Variorum/EditorCommands.swift:808` `CommandMenu("Block")` holding `:844–845`; `App/Variorum/Variorum/Features/Editor/EditorViewModel.swift:2930` (Write's context menu) holding `:2988–2990`. Test: `StructuralGestureTests.contextMenuItemsFireAndSpeak` (`:408`, Write's context menu titles) |
| fired from the Takes or Lenses board, it moves to Write and runs there | `CapabilityRegistry.swift:257` (`takesAccess: .moveAndExecute`); `App/Variorum/Variorum/Features/Takes/TakesBoardView.swift:387–389`, `…/LensesBoardView.swift:225–227` (`moveToWriteAndRun(.deleteInEveryTake)`) |
| Replace All in Every Take: Edit ▸ Find; undo entry "Replace in Every Take" | `EditorCommands.swift:721` (`CommandGroup(after: .pasteboard)`, the Edit menu), `:754` `Menu("Find")`, `:779–782`; `ESC:2834` (`undoLabel: "Replace in Every Take"`). Tests: `TakesFindReplaceTests.theActIsDeclaredKeylessAndRenderedInTheFindMenu`, `…replaceAllInEveryTakeReachesTheTakeTheNoteDoesNotShow` (`topLabel`) |
| each flushes first and lands through the one structural door | `ESC:2534–2538`, `:2745–2749` (flush, refuse when still dirty); `:2586`, `:2833` (`runStructural`), which flushes again at `:2899–2906` |
| whose rewrite clears text undo, so ⌥⌘Z, never ⌘Z, takes the act back | both doors pass `seam: nil` (`ESC:2591`, `:2836`) → `applyStructuralResult` → `renderFull` (`:2959–2960`) → `textView.undoManager?.removeAllActions()` (`:181`); the differential road clears too (`:3014`). The doc `ESC:2690–2696` (QUESTIONS #63(c)) |
| for each block it acts on, the shown take's edit and every other live, active take's where the passage is found without guessing | Delete: `ESC:2551` (live, active takes), `:2552–2560` (shown take), `:2566–2576` (`TakeSpanMatch.uniqueRange`); Replace: `:2786–2789` (shown take), `:2797–2807` (other live takes, archived skipped), `TakesReplacePlan.apply` (every occurrence when the gesture covered every one, else only a lone occurrence). Tests: `BoundaryFluidityTests.deleteInEveryTakeAppliesWhereUniqueAndReportsSkips`; `TakesReplaceRuleTests.aGestureThatCoveredEveryOccurrenceCarriesAllOfThem`, `…aPartialGestureOnlyReachesAnUnambiguousOccurrence` |
| each edit carrying the text it was planned against as its `expectedText` | `ESC:2558`, `:2572`, `:2789`, `:2811` |
| another take that is locked, or that the passage cannot be found in without guessing, is skipped and named, never sent | Delete: `ESC:2562–2565` "(locked)", `:2575` "(no unique match)", the receipt `:2596–2600`; Replace: `:2803–2806` "(locked)", `:2814–2817` "(no match)" / "(appears more than once)", the receipt `:2839–2841` (or the refusal `:2826–2829` when nothing is sent). Tests: `TakesFindReplaceTests.aLockedTakeIsSkippedAndNamed`; `BoundaryFluidityTests.deleteInEveryTakeAppliesWhereUniqueAndReportsSkips` ("Skipped 1") |
| the cross-block compound (both platforms) runs it first as a no-op compare-and-set of its surviving ends, then for their edits when they do not join | `App/Variorum/Shared/EditorBrain/CrossBlockCompound.swift:553–564` (inside `withCompound`, `newText == expectedText == oldText`), `:571–581` (the not-joining road's edits); called by `ESC:2450` (Mac) and `App/Variorum/VariorumMobile/Features/Write/MobileStructural.swift:843` (phone) |
| the Mac's Make Block across blocks runs it as a no-op compare-and-set of its divided edges | `ESC:2123–2135` (edge checks, `newText == expectedText`, `charDelta: 0`), `:2137–2142` (first, inside the "Make Block" compound) |

The archive's rulings, read for meaning only and matching the above: `notes/AppSpecDeltaArchive.md:73` (the #11 rulings — the NAMED command, unique match per take, apply-and-report) and `:109` (Replace All in Every Take, the same shape, one transaction, structural undo); QUESTIONS #63(b)–(d).

### The AppSpec §9 line (verbatim)

After `moveSpanToNewTake`'s line in "Blocks, variants, savepoints":

> - **editTakesAtomically(edits, undoLabel)** rewrites the buffers of any number of takes, across blocks, in one transaction, all or nothing: a take it may not edit, or one whose buffer no longer holds its `expectedText`, refuses the whole batch; each take it changes is first insured by a quiet savepoint when dirty; an edit that changes nothing writes nothing; one undo entry under the caller's label; the Mac's Delete in Every Take and Replace All in Every Take are its doors (VX-1177).

Every clause is one of the OperationContracts line's, proved in the table above: "any number of takes, across blocks", "in one transaction", "all or nothing … refuses the whole batch" (the five refusals and the rollback), "insured by a quiet savepoint when dirty", "an edit that changes nothing writes nothing", "one undo entry under the caller's label", "the Mac's … are its doors". Touch, churn, the seal and the lock are left to §9's conventions, which already say them for every text-changing operation ("Text-changing operations update `container.last_touched_at` and churn", "A sealed post refuses every authoring write", "A locked take guards its buffer: edits refuse"), as the neighbouring one-liners leave them.

### Lines read and left (for the architect — code and canon disagree; not changed here)

1. **`notes/OperationContracts.md`, "Structural undo and redo" (`:44`).** It says structural undo covers "structural operations only" and lists them — `editTakesAtomically` is not in the list — and it says "Excluded: text editing (⌘Z stays NSTextView's)". The operation is a text edit that registers a structural-undo entry (`Operations+TakeEdits.swift:85–88`), and its Mac doors clear text undo so ⌥⌘Z is the road back (QUESTIONS #63(c), the doc at `EditorSurfaceController.swift:2690–2696`). The same line states `moveNoteToLane`'s exception to "tag applications" in its own place; this exception is unstated. The wire's `edit_take` and `restore_commit` register text entries the same way (`Operations+MCPEdits.swift:188`, `Operations+MCPNoteEdits.swift:445`) — MCPSpec says their one ⌥⌘Z entry; whether this line should name the class is the architect's call.
2. **AppSpec §9, "Structural undo and redo" (`:520`)** — "cover structural operations only": the same reading as 1, in one line.
3. **`notes/OverallModel.md` §3 (`:35`)** — "Structural undo … cover structural operations only … Command-Z inside a buffer is ordinary text undo; the two stacks never interleave." The operation's edits sit on the structural stack; "never interleave" still holds (the rewrite clears text undo). Its insurance list also omits the every-take occasion, but it defers to §9 for the full list ("AppSpec §9 carries the full list"), so it is not false — batch 5 flagged the same paragraph for VX-1176.

### Found, not this batch's

1. **`notes/SurfaceContracts.md` carries no line for either door** (no "every take" anywhere in it): Delete in Every Take's and Replace All in Every Take's per-take rules (unique match, every occurrence when the gesture covered every one, skipped takes named with their reasons, the sealed note's refusal at the door) live only in QUESTIONS #63 and the archive. The OperationContracts line names the doors and what they send; their surface contract is a SurfaceContracts line the architect may want ticketed.
2. **`Operations+TakeEdits.swift`'s comments** break CLAUDE.md's comment rule (dates, "author, 2026-07-13", "Phase 11, Step A9", "13c 1B (A10)", "A12" at `:5–12` and `:81–84`), and the header's "Both faces ride it: the VISIBLE-TAKE cross-block edit (#11a …)" names a road 13u1 retired into the one compound (which still calls the operation for its ends). No source file was touched here; VX-1184's pass covers `Sources/VariorumMCP/` only, so this file is outside every open pass this record knows of.

## SEAM 6 — the architect's check of batch 6, and main merged in again (2026-12-03, 16:05 MST)

**Verified, not trusted.** Docs only, as briefed: three notes files changed, no source or test file. I read both new lines in place and spot-checked three of their clauses against `Operations+TakeEdits.swift` and its doors: the Mac doors' undo labels ("Delete in Every Take", "Replace in Every Take"), the quiet savepoint only for a dirty take (`isDirty`), and a batch that changes nothing returning before any undo entry is registered. Each line ends with its one pointer (VX-1177). `Tools/canon-size`: 125,330 of 150,000.

**Its finds:** ledger rows 20 and 21. Row 20 — the structural-undo lines in three canon files say the stack covers structural operations only, while three buffer-writing operations register entries on it — is older than this run and touches OverallModel, which is hers; it goes to the handoff.

**Main merged in again:** `8a3ef2235` merges `1667c1ec3` (VX-978, PR #55: two core test files, no file this run touches). Gate C's code tree (`35ff30cca`) is unchanged by it except for those two core tests, which no gate-C type runs; the merge gate runs on the final tree.

## GATE C RAN — the final code tip's app-target types (2026-12-03, 16:05:50–16:07:55 MST, claim `vx-1166` by dec3's GO)

In the gate tree at `35ff30cca` (all five batches, VX-1179's fix, main merged in at `ed28a8fcd`), `xcodebuild test-without-building`, DerivedData `vx1166-gate`, 24 types: the 8 MCP face types of gates A and B · `TutorialCurrencyTests` · `HelpMenuNamingTests` · the tutorial walk's 11 (`TutorialBookShapeTests` `TutorialDoorTests` `TutorialWritingActsTests` `TutorialTakesActsTests` `TutorialStructureActsTests` `TutorialLookingActsTests` `TutorialLibraryActsTests` `TutorialDeletionActsTests` `TutorialWherePlacesActsTests` `TutorialPrivacyChapterTests` `TutorialFannedMatrixTests`) · `StarTargetingTests` `StarDeclarationTests` `StarActingTests`. Two names handed over by batch 5 were file names; they were expanded to the types each file declares.

**GREEN.** One launch: "Test run with 156 tests in 24 suites passed after 93.914 seconds." · `** TEST EXECUTE SUCCEEDED **` · exit 0. 24 names → 24 suites executed; no skipped line, no known issue, no "Restarting after unexpected exit"; no Variorum instance before or after; no simulator. Released and the result line sent to dec3.

Every batch's app-target evidence is complete, the tutorial walk (the acceptance spine) included. Batch 6 (docs) and the merge-in of `1667c1ec3` (VX-978's two core tests) came after the tested tree and touch no file these types cover. Owed: the closing wire walk, then the merge gate on the final tree.

## THE LADDER

Every round a fresh `opus-reviewer` (R-1166-5), running `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = VX-1166 and no framing; the diff is `git diff origin/main...HEAD` on this branch. Findings files: `notes/plans/fixes/vx-1166-ladder-round<N>.md`. Same-model ladder: the orchestrator arbitrates disputes against the spec. A round earns the next only by a new BLOCKER or MAJOR; the cap is five.

## SEAM 7 — ladder round 1 closed (2026-12-03, 16:22 MST)

The findings and every disposition are `notes/plans/fixes/vx-1166-ladder-round1.md`. **0 BLOCKER · 0 MAJOR · 3 MINOR · 4 NIT — no round 2 earned.** Canon fixed by the orchestrator: MCPSpec's `"top"` and `"all"` clauses (F4). Recorded: P-1166-3 rewritten to name OverallModel §7 with a third option (F2); PB1-6 (F3). **Correction to BATCH 4 — RECORD's edge 1 (F5):** since VX-1179's fix the hand pairing reads the second block's decision and its measure in two reads, not one snapshot; the in-transaction guard re-decides both notes and re-verifies the measure, so nothing between the reads can land an act. Code fixes F1 and F7 go to a fresh implementer (BATCH 7 — BRIEF below); as the final round's fixes, the orchestrator checks them line by line.

## BATCH 7 — BRIEF (ladder round 1's fixes F1 and F7)

**You are this run's batch 7 implementer.** Read: `notes/plans/fixes/vx-1166-ladder-round1.md` whole (F1, F7 and their dispositions), this file's §6 and SEAM 7. Two fixes, nothing else:

1. **F1.** Delete `Operations.divideBlock(_:cut:shownTakeID:expectedText:undoLabel:guardedBy:)` (`Sources/VariorumCore/Operations/Operations+MCPEdits.swift`). Move each of its callers — `grep -rn "divideBlock(" Sources App Tests` (the reviewer found four in `Tests/VariorumCoreTests/MCPEditActsTests.swift`) — to `divideBlock(_:arranging: .shown(cut:others: .onTop), measuredFan:shownTakeID:expectedText:undoLabel:guardedBy:)`, reading the fan as the deleted overload did (`liveActiveFan` in one read). Each moved test asserts exactly what it asserted before; none is weakened. If any caller lives outside the tests, stop and report.
2. **F7.** `liveActiveFan`'s doc comment in the same file: drop the claim that `Queries.liveActiveFan` is "the one read" (the same read stays inline in the structural operations).

One commit per fix, each ending `Part of VX-159`. Run `swift build`, the moved tests' suite, `MCPDivideFormsActsTests`, `MCPDivideUnchangedCallServerTests` and the whole `VariorumMCPTests` target; counts and skipped lines in a short `## BATCH 7 — RECORD` at this file's end. No app or canon file changes.

## BATCH 7 — RECORD

*The implementer's working record (an `opus-implementer` session) — DONE: both fixes committed and pushed. **Not done by this batch:** no `xcodebuild test` (the app target never called the deleted overload — `git grep -n "divideBlock("` finds no caller under `App/`), no walk, no app or canon file touched.*

### LIVE STATUS

| Piece | What | State |
|---|---|---|
| F1 | delete `divideBlock(_:cut:shownTakeID:expectedText:undoLabel:guardedBy:)`; move its callers to `divideBlock(_:arranging: .shown(cut:others: .onTop), measuredFan:…)` | DONE — `86f9d8b11`. The only callers were five calls in `Tests/VariorumCoreTests/MCPEditActsTests.swift` (the reviewer counted four; the composition guard's single-take leg is the fifth); none under `Sources/` or `App/` (`git grep -n "divideBlock("`) |
| F7 | `liveActiveFan`'s doc comment drops "the one read" | DONE — `07c48e9ec`. Now "`Queries.liveActiveFan` is the read the wire measures with" (the reviewer's suggested words); the same SQL stays inline in the structural operations, untouched |
| runs | `swift build`, `MCPEditActsTests`, `MCPDivideFormsActsTests`, `MCPDivideUnchangedCallServerTests`, the whole `VariorumMCPTests` target | DONE — green at `07c48e9ec` (below) |

### The moved tests (`MCPEditActsTests`)

Each call keeps its block, cut, shown take, expected text, label and guard; the cut moves into `.shown(cut:others: .onTop)` and the fan is read by a new private helper `liveActiveFan(_:_:)` (one `Queries.liveActiveFan` read, the SQL the deleted overload's `Operations.liveActiveFan` ran) INSIDE the same expression, so in the `#expect(throws:)` legs it is read inside the closure, where the deleted overload read it. Not one assertion line changed (`git show 86f9d8b11 -- Tests/`).

- `aSingleTakeDivideIsInPlaceAndAFannedOneKeepsTheOtherTakesOnTop` — three calls: the one-take in-place divide, the fanned keep-on-top divide, the stale-text refusal.
- `aCompositionStaleAtTheActRefusesInsteadOfMisShaping` — two calls: leg (1), a bystander take growing inside the transaction; leg (2), the shown take swapped on the single-take road.

### Runs (headless, the final tip `07c48e9ec`)

- `swift build` — complete, exit 0; `swift build --build-tests` — complete, exit 0.
- `swift test --skip-build --filter "MCPEditActsTests|MCPDivideFormsActsTests|MCPDivideUnchangedCallServerTests"` — **20 tests in 2 suites passed** (Core: `MCPEditActsTests` + `MCPDivideFormsActsTests`) and **3 tests in 1 suite passed** (`MCPDivideUnchangedCallServerTests`). No skipped line, no `✘`.
- `swift test --skip-build --filter VariorumMCPTests` — **815 tests in 150 suites passed** (the reviewer's and batch 5's count). No skipped line: the ten lines matching "skip" are test NAMES (`nextLineSkipsBlankLinesUpToTheBound`, `aNotificationIsSkippedAndAPingAnsweredBeforeTheSentence`, `aSkippedCloseLineLeavesTheGenericSentence`, `aNotificationBeforeInitializeIsSkippedSilently`, `aContendedWriteLockSkipsTheLineAndNeverBlocksTheStop` — each a started and a passed line). No `✘`.
- One build warning read: `MCPEditActsTests.swift`'s `#require` on `RuleGrammar.encode` in the chapter test is redundant — pre-existing, not this batch's lines.

## SEAM 8 — the final round's fixes checked; the code tree is final (2026-12-03, 16:28 MST)

**Line by line against F1 and F7** (the final round's fixes, which no later round reads):
- **F1** (`86f9d8b11`): the overload `divideBlock(_:cut:shownTakeID:expectedText:undoLabel:guardedBy:)` and its doc are deleted. The reviewer counted four callers; there were five, all in `MCPEditActsTests` (the fifth the single-take leg of the composition-guard test). Each now calls `divideBlock(_:arranging: .shown(cut:others: .onTop), measuredFan:…)` with the same block, cut, shown take, expected text, label and guard, the fan read by a private test helper through `Queries.liveActiveFan` inside the same expression, so inside each `#expect(throws:)` closure as before. No assertion line changed (`git show 86f9d8b11 -- Tests/`). `git grep "divideBlock("` finds no caller of the deleted form anywhere.
- **F7** (`07c48e9ec`): `liveActiveFan`'s doc says "`Queries.liveActiveFan` is the read the wire measures with" — true, and no longer "the one read".
- The implementer's runs: `MCPEditActsTests` + `MCPDivideFormsActsTests` 20 tests in 2 suites passed; `MCPDivideUnchangedCallServerTests` 3 in 1; the whole `VariorumMCPTests` target 815 in 150; no skipped result.

**The code tree is final at `07c48e9ec`.** What follows is notes only until the merge: the walk's record, the closeout docs. The gate tree moves to this tip and is built once, for the walk and for the merge gate's Mac leg.

## THE CLOSING WIRE WALK — BRIEF (the walker: a fresh Opus session, under the orchestrator's stage claim)

**What this walk is for.** It is the run's use-shaped evidence (§4): a real MCP client, through the Debug app's own embedded `variorum-mcp` shim, calls every new tool and form against the DEV-STORE Debug app while her side is watched — the receipt and its Open ›, ⌥⌘Z naming the client and taking the act back whole, her pending typing landing before the act. Pins already prove the rows; this proves the use.

**Read first, yourself:** this file's §3b (the five tools), §3a; `Tools/WalkKit/README.md` whole (the step-0 environment traps and "Walker facts"); `Tools/WalkKit/vx771-lock-drop-walk.zsh` and `Tools/WalkKit/castle-walk-lib.zsh` (the guarded primitives — reuse them: the FIFO-held shim client `vw_*`, the setup key from the pane's own Copy setup act into a mode-600 file, `guard.sh`, `keys.sh`, region captures); `notes/MCPSpec.md`'s THE STRUCTURAL ACTS passage.

**The stage.** The orchestrator holds the claim (`vx-1166`) for the window and tells you when you may start; you never claim, renew or release it. Report "DONE" or "STOPPED" to the orchestrator and end your turn; the orchestrator verifies and releases.

**The app and the tree.** The gate worktree `~/dev/variorum-vx-1166-gate` at the final code tip, built for testing in `App/Variorum/DerivedData/vx1166-gate`: the Debug app is `…/vx1166-gate/Build/Products/Debug/Variorum.app` and its shim `…/Contents/MacOS/variorum-mcp` (check both exist; never build anything else). Evidence goes ONLY to `~/dev/variorum-vx-1166-gate/App/Variorum/DerivedData/vx1166-walk-evidence/` (gitignored): `WALK.md` (every line's call, answer and verdict), region captures (`screencapture -x -R…`, never full screen), the posture lines. Source the lib with `WK_REPO=~/dev/variorum-vx-1166-gate`, `WK_EV=` that folder, `WK_APP=` that app, `VW_CLIENT=vx1166-walk`.

**Hard rails (any one about to break ⇒ STOP and report):**
- The DEV store only (`io.lduarte.Variorum.debug`). Never `/Applications/Variorum.app`, never her real store or container, never the configured `variorum` MCP server and never any `mcp__variorum__*` tool — the Debug app's own embedded shim is the only door.
- Never sign in, never press Resume Sync, never change the protection posture (no Castle step, no passphrase, no words). If the store opens locked or in Castle, STOP.
- The client is `vx1166-walk`, approved by hand for this walk and DENIED at its end. Any other approved client stays as found.
- Keys through `Tools/WalkKit/keys.sh` (System Events), never cliclick `kp:`/`t:`; acts ≥2.2 s apart; never silence `guard.sh`; a guard refusal means someone is at the machine: STOP.
- Never kill a Variorum process; quit by the menu, and wait until `pgrep -lf "MacOS/Variorum$"` is empty.
- Never write the walk guard's literal app pattern on a command line: spell it `/Applications/[V]ariorum.app/Contents/MacOS`, with the bracket, or `guard.sh`'s `pgrep -f` reads your own probe as her app (dec3's rule).
- At the end `git status --porcelain` in the gate tree is empty: every capture lives in the gitignored evidence folder, nothing untracked in the public repo (dec3's rule).
- Export the Debug prefs (`defaults export io.lduarte.Variorum.debug`) BEFORE the first launch; at the end re-export, diff, and delete every key the walk added until nothing differs.

**The walk, in order.** Before W1: posture line (instances, store posture as the lobby or Bookcase shows it, sync signed in or out, MCP server on or off, approved clients, the `ai_marks` switch); launch plainly; dismiss What's New if shown; Settings ▸ MCP: the server on (note if you turned it on); Connect ▸ Any MCP client ▸ the copy icon → the key file; start the shim client; Allow its connection request by hand; grant it EDIT on the Home wing until it disconnects through the grant sheet. Every line below: the call and its whole answer in `WALK.md`, her side captured, then ⌥⌘Z (Edit menu read first: it must name `vx1166-walk`'s act) and the capture that the act is gone — unless the line says otherwise.

- **W0 — seed (no undo).** `create_note` in Home, title "vx1166 walk", blocks: B1 "First sentence here. Second sentence follows." · B2 "Alpha block." · B3 "Beta block." · B4 "Gamma block. Delta tail." · B5 "Epsilon block." Then `add_take` on B2 ("Alpha other.") and on B3 ("Beta other."), and on B5 ("Epsilon other."). Open the note in Write (the receipt's Open ›).
- **W1 — `extract_block`** `{block_id: B4, starts_with: "Delta"}`: a new block "Delta tail." stands after B4; the status seam's receipt; its Open › lands in Write at the new block; ⌥⌘Z.
- **W2 — `move_span_to_take`** `{take_id: B1's take, passage: "Second sentence follows."}`: in Takes, B1 gains a take holding the passage and keeps the rest; the answer carries `sha256` and `new_take_sha256`; ⌥⌘Z.
- **W3 — `take_to_block`**, both forms: `{take_id: B2's "Alpha other." take}` (a block "Alpha other." below B2; `shown_take_id` named); ⌥⌘Z; then `{block_id: B3}` (a block "Beta other." below B3); ⌥⌘Z.
- **W4 — `divide_block`** on B5 (fanned): `{second_half_starts_with: "block.", takes: "bottom"}` — in Takes, "Epsilon other." rides with the SECOND block; ⌥⌘Z. Then `takes: "both"` — "Epsilon other." on both blocks; ⌥⌘Z. Then the per-take form `{cuts: [{take_id: shown, second_half_starts_with: "block."}, {take_id: "Epsilon other." take, whole_on: "first"}]}`; ⌥⌘Z.
- **W5 — `merge_blocks`** on B2 and B3 (both fanned): `{takes: "shown"}` — one block "Alpha block.\nBeta block.", the other takes left in lineage; ⌥⌘Z. Then `{pairings: [{first_take_id: "Alpha other.", second_take_id: "Beta other.", join: "space"}]}` — one block "Alpha other. Beta other."; ⌥⌘Z.
- **W6 — her typing lands first.** In Write, click at the end of B1's text and type " Typed now." (keys.sh), then at once call `extract_block {block_id: B1, ends_with: "here."}` — the act lands, and the source block's remaining text ends with "Typed now." (the wire read her latest words). ⌥⌘Z.
- **W7 — a refusal in words, nothing written.** `extract_block {block_id: B1, starts_with: "e"}` (found more than once): the answer's words captured; her note unchanged.
- **W8 — the end.** Delete the walk note (`delete_note`); Settings ▸ MCP ▸ Clients ▸ `vx1166-walk` ▸ Deny… and confirm; the server back to as found; quit by the menu; the prefs diff to nothing; the closing posture line. The note in the Trash is left there (the dev store's content is agents' to manage).

**STOP rules:** an answer or a face that differs from the line's expectation (capture it, write it, stop — never retry around it); an unexpected dialog or sheet; the screen locked; the guard refusing; anything that would cross a rail. Report the line, the evidence path, and the store's posture as you leave it.

**Your report:** per line GREEN or RED with the evidence file names; the posture lines (found and left); anything the walk taught.

## THE CLOSING WIRE WALK — pass 1 (2026-12-03, 16:31–16:48 MST, claim `vx-1166` by dec3's GO; an Opus walker)

Evidence (local, gitignored): `~/dev/variorum-vx-1166-gate/App/Variorum/DerivedData/vx1166-walk-evidence/` — `WALK.md` has every call with its whole answer, her side, the captures and the verdicts; `read_note` dumps are the state witnesses.

| Line | Verdict | What was seen |
|---|---|---|
| W0 seed | GREEN | `create_note` made five blocks, three `add_take` calls landed; ⌥⌘O opened the note at the last change |
| W1 `extract_block` | GREEN | "Delta tail." stood after B4 (`placed: "after"`); ⌥⌘O landed in Write at the new block; Edit read "Undo vx1166-walk's extract"; ⌥⌘Z made the block whole |
| W2 `move_span_to_take` | GREEN | B1 kept "First sentence here. " and gained an unlabelled, unchosen take; `sha256`, `new_take_sha256`, `savepoint_commit_id` answered; the undo restored one take |
| W3a `take_to_block` (take) | GREEN | the receipt's own Open › landed at the new block "Alpha other."; `shown_take_id` named; undo restored |
| W3b `take_to_block` (block) | GREEN | "Beta other." below B3; Open › at the source block (PB2-2); undo restored |
| W4a `divide_block` `"bottom"` | GREEN | "Epsilon other." rode with the second block (`kept_below: 1`); undo put every original id back |
| W4b `"both"` | GREEN | "Epsilon other." on both blocks (`copied_to_both: 1`); undo restored |
| W4c `cuts` | GREEN | the first block held "Epsilon" and "Epsilon other.", the second "block." (`cut: 1`, `whole_on_first: 1`); undo restored |
| W5a `merge_blocks` `"shown"` | GREEN | one take "Alpha block.\nBeta block." (`paired: 1`, `stayed_behind: 2`); undo restored the original ids |
| W5b pairings, join space | GREEN | one block "Alpha other. Beta other."; undo restored |
| W6 her typing first | RED → a driving artifact (below); re-walked in pass 2 | |
| W7, W8 | not run (the stop); cleanup only | |

**W6, traced from the rows.** The walker typed " Typed now." through `keys.sh` and called `extract_block {block_id: B1, ends_with: "here."}` the moment `keys.sh` returned. `keys.sh` returns when the keystrokes are POSTED, not when the app has consumed them. The door flushed what had reached her editor — the first character, the space — and the act measured and cut that text. The remaining keystrokes then landed in her editor's buffer as it stood before the act, and her next save met a row that no longer held its expected text, so it took the rescue (AppSpec §9's `autosave`, VX-849): her text kept the row ("First sentence here. Second sentence follows. Typed now.") and the act's remainder became a take labelled "conflict". Nothing was lost; the page read the extracted passage twice.

**Disposition.** The run's contract is that her pending typing — typing that has reached her editor — lands before the act; the flush is pinned (both mutation checks went red with it off). What W6 drove was typing still in the event queue when the act ran, which no flush can reach; the rescue is the designed net for that race and it held. So W6 as driven is not a defect of this run, and pass 2 re-walks it cleanly: wait until her editor's AX text shows the typed words, then call. The race's FACE — the act's change and her later keystrokes side by side, with a conflict take — is the same for every wire text act since the door flushed first (`edit_take` included), and goes to her as a ticket at the closeout: whether an act should wait for her keystrokes to settle, or the page should say what happened.

Left after pass 1 (the walker's lines): no instance; unlocked, not in Castle, signed out, Resume Sync never pressed; MCP server and marks ON as found; prefs restored, diff empty (1,383 keys); client `vx1166-walk` DENIED; the walk note left in Home as the stop's evidence; no Problem Reporter; 0 `.ips`; the gate tree's `git status --porcelain` empty.

## THE CLOSING WIRE WALK — pass 2 (16:51–16:55 MST)

**W6′ RED as driven — the typing never reached her editor.** The walker clicked the caret to the end of B4 in Write and typed " Typed now." through `keys.sh`; 40 AX polls over 7.7 s never showed the words, and no field in the app held them (the WalkKit fact: synthetic typing into the full-document editor can drop characters). The walker's wait loop then fell through and sent the call anyway — a breach of the STOP rule, recorded. The call (`extract_block {block_id: B4, ends_with: "block."}`) landed as designed: "Gamma block." before B4, B4 "Delta tail.", no conflict take, the Edit menu naming `vx1166-walk2`'s extract. W7 and W8 not run; cleanup as in pass 1: `vx1166-walk2` denied, quit by the menu, the prefs diff empty against both before-files (1,383 keys), no instance, no Problem Reporter, 0 `.ips`, the gate tree's porcelain empty; the walk note left in Home (seven blocks, the pass-2 extract not undone — the app quit, so its undo stack is gone).

**Pass 3** drives her pending edit by PASTE (the clipboard: her word) rather than synthetic typing, and quotes the pasted words as the locator, so the act can only land if the door flushed her pending edit first: paste " Typed now." at the end of B4, wait until the editor's AX text shows it (STOP, no call, if it never does), then at once `extract_block {block_id: B4, starts_with: "Typed"}`. GREEN: the act lands; "Typed now." stands after B4; B4 reads "Delta tail."; no conflict take.

## THE CLOSING WIRE WALK — passes 3 and 4, and the result (16:56–17:05 MST)

**Pass 3 stopped correctly before any act.** Pass 2's typed words had reached her editor late — after the act had answered — and saved cleanly onto the text the act left, with no rescue (a quiet savepoint at the pass's leaving reads "Delta tail. Typed now."). So the line's premise ("Typed" only in her pending edit) no longer held, and the walker stopped rather than improvise. Pass 2's "landed nowhere" is corrected in `WALK.md`. Unproven but likely: pass 2's poll walked the whole accessibility tree about five times a second and starved the queued key events.

**Pass 4 — W6‴ GREEN.** At the end of B4 ("Delta tail. Typed now."), " Pasted now." was pasted (⌘V through `keys.sh`) and the focused element's value showed it 0.14 s later; at once `extract_block {block_id: B4, starts_with: "Pasted"}` — a word that existed only in her unsaved paste — landed (`placed: "after"`): her page showed "Pasted now." as its own block after B4, B4 read "Delta tail. Typed now.", and the rows held no conflict take, then or after a 4 s settle. The Edit menu read "Undo vx1166-walk4's extract"; ⌥⌘Z put B4 back whole, same take id. **W7 GREEN:** `starts_with: "e"` refused "starts_with occurs 3 times in the block's shown take — it must occur exactly once, so give more of the words around it. Nothing was written."; `read_note` byte-identical before and after. **W8 GREEN:** `delete_note` → her seam "vx1166-walk4 deleted “vx1166 walk” (it's in the Trash) · ⌥⌘Z undoes"; the Trash lists the note, 30 days left.

**The walk's result: every line GREEN** — W0–W5 in pass 1, W6 by pass 4, W7, W8. Passes 1–3's W6 attempts were driving artifacts, recorded above; the race pass 1 exposed (keystrokes still in flight when an act lands) is a ticket at the closeout for her.

**Left, verified by the orchestrator before the release (17:05:51):** no Variorum instance, no `variorum-mcp`, no Problem Reporter, 0 `.ips` (0 before); the Debug prefs exported again — 1,383 keys, no key added, removed or changed against the pre-walk export; the gate tree's `git status --porcelain` empty; the clipboard empty. The walker's lines: unlocked, not in Castle, signed out, Resume Sync never pressed, the MCP server and marks ON as found; clients `vx1166-walk`, `-walk2`, `-walk3`, `-walk4` DENIED, `variorum-de` and `claude-code` approved as found and untouched.

**Observed, not this run's:** each structural undo leaves the blocks its act had minted in the Trash as deleted blocks (the inverse tombstones exactly what was minted), so a walk of undone acts leaves a handful of small blocks there beside the note. Her own ⌥⌘Z does the same; noted for the handoff.

**Walker facts worth keeping (WalkKit README candidates, for a later effort):** the quiet receipt fades in about 6 s (⌥⌘O is its twin); `vis-ax … press` exits 2 even when the press lands; a whole-tree AX poll may starve key events — poll the focused element only; paste is a reliable way to stage pending text in the editor; `read_note` with ids is the cheap state witness.

## CLOSEOUT — BRIEF (docs only; the merge gate's result and the merge itself are PENDING slots)

**You are this run's closeout implementer. Docs only, no source, test or canon file** (the run's canon lines are already in and were read word by word at seams 5 and 6). Read this whole file, `CLAUDE.md` (the closeout ritual, the two-file rule), `notes/plans/fixes/vx-1166-ladder-round1.md`, and the forms of the shared ledgers on main: the newest entry of `notes/QUESTIONS.md` (#288 is the bundle form), of `notes/AppSpecRecord.md` (the VX-1162 entry), of `notes/plans/run-finals-ledger.md`, the master plan's "Latest closeout" paragraph, the newest `notes/MobileSoul.md` PL row, and one recent handoff (`notes/handoffs/vx-1162-handoff.md`). Write only in this worktree, in two files:

1. **This file:** fill FOR A LATER READER at the top (at most a page: what the run built, her rulings by id, the evidence lines that matter, the open items) and add **THE RULINGS RECONCILED** before the closeout: re-read each of her rulings R-1166-1…5, her VX-1184 pick and her two rider words against what shipped, and say for each whether it shipped exactly, or what remains. Leave `PENDING(merge-gate)`, `PENDING(PR)` and `PENDING(merge)` slots where those facts belong. Flip the STATUS line only at the merge (the orchestrator does it).
2. **`notes/plans/fixes/vx-1166-closeout-drafts.md`** (new): the texts the orchestrator pastes on main at the merge moment, each under its own heading — §1 the QUESTIONS bundle (`#291` PROVISIONAL — the number re-checked at the merge), in #288's form: her four kickoff rulings and R-1166-5 are settled, not here; P-1166-1…9, PB1-1…6, PB2-1…2, PB3-1…4, PB4-1…8 each in one line with the option built and the alternatives, the biggest first (P-1166-3 with OverallModel §7, P-1166-8, P-1166-6/-7/-9 as the bends of "exactly as today"); then the authored sentences as one line pointing at the batch records; then "held for you": the structural-undo canon lines (ledger row 20, OverallModel hers), OverallModel §3's own insurance list (THE RIDER VX-1176), `blocksNotAdjacent`'s words on the wire (row 17), the walk's typing race (pass 1), the real store's field-guide re-seed (lesson 3 changed). §2 the AppSpecRecord dated entry (the VX-1162 entry's form). §3 the master plan's new "Latest closeout" paragraph and the note that the in-flight row retires. §4 the run-finals-ledger bullet. §5 the MobileSoul line — "nothing mobile-visible" unless you find a phone-visible change (the MCP door is the Mac's; say why in one line). §6 the handoff `notes/handoffs/vx-1166-handoff.md` text: her checklist at the top in plain words, self-contained, with the tickets-filed list left as a `PENDING(tickets)` slot.

Plain words throughout, no ticket ids or ruling ids in her checklist's lines without the thing they name. One commit per file, each ending `Part of VX-1166`, pushed. No absolute home paths. Your final message: the two commits and anything you could not settle.
