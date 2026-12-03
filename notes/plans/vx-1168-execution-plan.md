# VX-1168 — MCP parity: books, shelves and wings (execution plan and running record)

**Ticket: VX-1168 (umbrella run) · Branch: `vx-1168-mcp-books-shelves-wings` · Worktree: `~/dev/variorum-vx-1168` · the Pro · Shape: /architect-phase**

**STATUS: OPEN — kicked off 2026-12-03. Batch 1 BUILT, headless green; its Mac window ran RED by two receipt tests in its own new suite (77 of 79) — the fix is session 2a's first piece. Batch 2 building in two sessions (2a, 2b).** Cast: Fable orchestrates · a fresh `opus-implementer` per session · `opus-reviewer` on the ladder (her ruling R-1168-4). Stage coordinator: `dec3`. No `Sync/`, custody, editor seam or schema.

## FOR A LATER READER

*(Written at closeout from the settled facts. Until then: §2 holds her rulings, §5 the contracts as ruled, §9 the ledger.)*

## 0. Kickoff message (a fresh session starts here)

You are continuing VX-1168 in `~/dev/variorum-vx-1168` on `vx-1168-mcp-books-shelves-wings`. Read this file whole, then `notes/MCPSpec.md` whole, `notes/OperationContracts.md` whole and `notes/SessionResiliencyProtocol.md`. §9's ledger says what is done; §10's LIVE STATUS tables say where each batch stands; verify both against `git log` before relying on them. The cast and the stage rules are in §6 and §7. Her rulings in §2 are settled; the architect's rulings in §5 bind until a newfound constraint goes back to her.

## 1. What this effort is

One of four umbrellas cut from VX-1046 (MCP parity) at her word, 2026-12-03 ("i want you to split 1046 into 4 umbrellas"). Her Nov 24 ruling on the parity tickets stands: "agreed, put these into todo though. they are important to get done soon." (`notes/plans/vx-1045-nov-24-sitting.md`).

**This cut: books, shelves and wings as configuration.** Members, by the SUB-ISSUE listing read at kickoff (eight):

| Member | The act | Audit row (`notes/plans/vx-981/mcp-parity-audit.md`) | Batch |
|---|---|---|---|
| VX-1051 | a note's word target; a book's word target and note limit | act 6, reads 7 | 1 |
| VX-1054 | pin a note to the top of a book; pins on a book's listing | act 10, reads 5 | 1 |
| VX-1062 | a book's journal setting; a gathering's hide-owned setting | act 22 | 1 |
| VX-1060 | shelves: a book's shelf read and set, the shelf family | act 20, reads 6 | 2 |
| VX-1061 | rename a wing | act 21 | 2 |
| VX-1058 | duplicate a book | act 18 | 3 |
| VX-1059 | diverge a note for one book | act 19 | 3 |
| VX-1052 | put back a note, a book or a chapter from the Trash | act 8, reads 12 | 4 |

**Beside its siblings.** VX-1166 (the structural acts) is live in `~/dev/variorum-vx-1166` and adds to the same tool catalog, `Operations.MCPWriteAct`, `MCPPaneCopy`, `MCPTwoStoreCatalogArms`, `notes/MCPSpec.md` and the guide's MCP chapter. Merges serialize; the later merger merges main in, re-reads the merged MCPSpec lines and catalog rows for a double-seated or contradicting entry, and re-runs the whole MCP module plus the Mac suites over `MCPPaneCopy` and the guide (dec3 enforces). To keep that merge tractable this run **adds** files and lines and renames no shared symbol; a rename that proves necessary is reported to the orchestrator before it is typed.

**Riders.** None offered: the open Low and Medium MCP tickets in this code (VX-1067, VX-1137) are seated under the reads umbrella VX-1169.

**Preflight read by the orchestrator (2026-12-03):** CLAUDE.md and its loaded canon; the master plan's in-flight table and latest closeout; `notes/plans/workflow-transition-2026-10-06.md`; `notes/TICKETS.md` (its head, the MCP project and every MCP line); `notes/SessionResiliencyProtocol.md`; `notes/MCPSpec.md` whole; `notes/OperationContracts.md` whole; `notes/SurfaceContracts.md` (The Bookcase and books; Doors to the outside); the parity audit whole; the Nov 24 sitting record whole; `notes/PhaseSizingGuidance.md`; `notes/REVIEW_PROMPT.md`; the stage-coordinator skill. `notes/QUESTIONS.md` is 1.1 MB and was not read whole: its head, the numbered index from #260, #278's addenda and #288 were read.

## 2. Her rulings (the kickoff sitting, 2026-12-03, by the question tool — her answers verbatim)

**R-1168-1 — hide-owned (VX-1062).** Put to her: a gathering grant's reach follows the hide-owned setting (`Queries.gatheringMembership` composes the owned-elsewhere exclusion), so a client holding only the gathering's own grant at edit could switch hiding off and reach notes it could not reach before — the reason a gathering's rule stays hers. Her answer: **"Wing grant only (Recommended)"** — the option as put: "Changed only at edit on the gathering's whole wing, where the client already reaches every unfenced note, so nothing widens. A client holding only the gathering's own grant hears why in words. The journal setting (the other half of VX-1062) is built at edit on the book as the ticket says."

**R-1168-2 — a duplicate with copies over a book holding a note the client cannot read (VX-1058).** Put to her with three options (refuse the whole act · copy what it can read · no with-copies on the wire). Her answer, verbatim: **"I think copy what it can read is reasonable - make sure it's clear what's happening to the user in this case, but one note being non ai accessible isn't a good reason to not allow a whole book copy i think."** The option as put: "The duplicate holds copies of the readable notes only, and the answer always carries 'Notes beyond your reach, if any, were not copied.' Nothing is revealed, but a duplicate can be short without the client knowing by how much; your receipt would say how many stayed out."
*The orchestrator's reading of "make sure it's clear what's happening to the user", labelled as its own:* the client's answer carries the fixed sentence on every with-copies duplicate (it can say nothing more without telling hidden from absent, R-825), and **her** side says it exactly: the receipt and the Activity line name how many notes were not copied whenever any stayed out. Hers to correct at the bundle.

**R-1168-3 — whose deletions a client may put back (VX-1052).** Her answer: **"Anything it would hold at edit (Recommended)"** — the option as put: "Any note, book or chapter in the Trash that the client would reach at edit once it is back, whoever deleted it. This is your own Put back's parity and restore_comment's precedent. Everything else answers the one not-shared shape. No record of who deleted is needed." Said in the question and accepted with it: no Trash listing is built; the client names an id it read earlier or deleted itself, inside the 30 days.

**R-1168-4 — the cast.** Her answer: **"Opus reviewer (Recommended)"** — Fable orchestrates, a fresh Opus implementer per batch, four batches (a book's settings and pins · shelves and the wing rename · the two copies · the Trash's put back), `opus-reviewer` on the ladder.

## 3. Binding principles

The 13b constitution binds this run, carried verbatim:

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

**This run's own principles (the door's standing law, restated as checks — `notes/MCPSpec.md` is the text):**

- **G-1 — one operation, guarded inside.** Every write is one §9 operation in its `…ForClient(…, undoLabel:, guardedBy:)` form: the caller's guard runs FIRST inside the act's own transaction and spends any once grant there. The snapshot before it only speaks the refusal and raises the just-in-time ask.
- **G-2 — one client-named ⌥⌘Z per act.** Where her door registers an entry, the wire's form carries the client's label. Where her door is undo-less (every setter here, the shelf family, the wing rename, the duplicate, the restores), the wire wraps it in ONE entry that is compare-and-set both ways: a half writes only while the row still reads its partner's value, else it is quiet and the entry retires (VX-276; `Operations.setBookOrderForClient` is the pattern to copy).
- **G-3 — a no-op says so.** A value already as asked answers `changed: false`: nothing written, no undo entry, no receipt, the landed Activity line (VX-362).
- **G-4 — every answer is a pure function of what the client can reach (R-825).** Hidden and missing answer one byte-identical shape. No answer names or counts anything beyond reach. Every new tool adds its arms to `Tests/VariorumMCPTests/MCPTwoStoreCatalogArms.swift`, refusal arms included.
- **G-5 — no write widens its writer's reach** (P-13nb-U4-16). Each contract in §5 says why its act cannot; the batch pins it.
- **G-6 — Private, Seal and Own stay hers.** No new road writes `ai_private_at`, `sealed_at` or `owned`.
- **G-7 — the published schema is the enforced schema.** Closed objects (VX-606); every new identifier argument classified for the U+0000 parse (VX-396); names and other prose stored stripped (VX-357).
- **G-8 — no raw Swift case on the wire.** Every `OperationError` a new tool can reach is worded through the one refusal chain (`MCPWireRefusalCopy.spoken`, `OpsRefusalTable`) or proven unreachable; the case-walk pin grows with the tools.
- **G-9 — her side speaks in words.** Every new act has its `MCPWriteAct` case, its Activity words and its receipt in `MCPPaneCopy`; no tool id is ever shown; `list_my_activity` lists the row.
- **G-10 — the instructions are not edited.** `MCPSession.instructions` stands at 3,098 of 3,100 characters. Tool descriptions carry everything a model needs; a tool that takes a `wing_id` says `list_wings` gives it. `list_wings`' own sentence listing those tools is VX-1067's, in the reads umbrella.
- **G-11 — her pending typing lands first** before an act that reads a take's words (VX-275): here, `duplicate_book` with copies and `diverge_note_for_book`. No setter, shelf act or restore meets a take she may be typing in.
- **G-12 — new row keys carry facts only.** A key added to an existing answer (`list_books`, `list_notes`, `read_note`) appears only when it carries a fact; absent means none, false or follows-the-default, and the description says so. Existing answers stay byte-unchanged where nothing is set.

## 4. Where things live

- The catalog: `Sources/VariorumMCP/MCPToolCatalog.swift` (one entry per tool: name, rung, title, description, schema, scopes).
- The library-edit tools: `Sources/VariorumMCP/MCPWriteTools+LibraryEdits.swift` (`onBook`, `onBookOrGathering`, `onChapter`, `guardBooks`, `guardPlace`, `guardGathering`; the gathering sentence). Wing-level acts: `MCPWriteTools+TagRename.swift` (`decideWing` at edit, `guardWingEdit`). The compare-and-set wrap: `MCPWriteTools+BookOrder.swift` with `Operations+MCPBookOrder.swift`. A two-sided copy: `MCPWriteTools+DuplicateNote.swift` with `Operations+MCPDuplicate.swift`. A hidden cause: `MCPHiddenCause.swift`, `MCPBeyondReach.swift`.
- The rows: `MCPBookRules.swift` (`MCPBookFacts.facts` — a book's facts on `list_books`), `MCPReadTools.swift` (`list_books`, `list_notes`, `read_note`).
- Her operations: `Operations+Container.swift` (`setPostWordTarget`, `restoreContainer`), `Operations+Reading.swift` (`setReadingWordTarget`, `setReadingMaxPosts`, `setJournalTrait`, `duplicateReading`, `restoreReading`), `Operations+MembershipPin.swift`, `Operations+Ownership.swift` (`setReadingHideOwned`), `Operations+Shelf.swift`, `Operations+Wing.swift` (`renameWing`), `Operations+Diverge.swift`, `Operations+Sections.swift` (`restoreSection`).
- Reach: `Sources/VariorumCore/Domain/MCPGrantRule.swift`, `Queries/MCPGrantQueries.swift` (the fence's legs; `gatheringMembership`).
- Her words: `App/Variorum/Variorum/Features/MCP/MCPPaneCopy.swift` (Activity and receipts), `Operations+MCPWrites.swift` (`MCPWriteAct`).
- Tests: `Tests/VariorumMCPTests/` (the in-process harness drives the real host over its socket), `Tests/VariorumCoreTests/` (the operations' state-transition suites).

## 5. The contracts (architect's rulings A-1168-n; PROVISIONAL calls P-1168-n go to her bundle at closeout)

Tool names, argument names and decisions below are ruled. Sentences are the implementer's to write in the door's register (plain apostrophes, her copy pass later) and are PROVISIONAL by standing rule. Where a contract says "her op's words", the refusal comes from `OpsRefusalTable`.

### Batch 1 — a book's settings and pins

**A-1168-1 · `set_word_target` (VX-1051), EDIT.** Exactly one of `note_id` or `book_id`.
- Note form: `words` is required — a whole number of 1 or more, or `null` to clear. Decided at EDIT on the note (`onNote`, `guardEdit`). Her `setPostWordTarget`: a sealed note refuses in her op's words. Answer `{note_id, word_target, changed}` (`word_target` null when none).
- Book form: `words` and `max_notes`, each optional, at least one present; an absent key leaves that value as it is, `null` clears it, a number sets it (1 or more). Decided at EDIT on the book (`onBook`). One transaction and one entry cover both columns. A finished book refuses in her op's words. A gathering the client can read hears one sentence: a gathering has no word target and no note limit (her ops refuse a non-nil extent there). Answer `{book_id, word_target, max_notes, changed}` as now stored.
- A value below the call door's floor refuses at the call door, before any decision.
- Undo: G-2, compare-and-set on the columns the act wrote.
- Reads: `read_note`'s JSON forms carry `word_target` when the note has one (G-12; a saved version's read carries none; the text form is unchanged). A book's two are already on `list_books`.
- Reach (G-5): a target and a limit change no decision. Lowering `max_notes` below membership is legal, as at her door.

**A-1168-2 · `pin_note_in_book` (VX-1054), EDIT.** `book_id`, `note_id`, `pinned` (boolean, true when omitted). The book AND the note at EDIT — `move_note_in_book`'s exact decision and guard (a pin is a book's order). A gathering the client can read hears the gathering sentence; a finished or sealed book refuses in her op's words; a note that is not a member (an arrival is not) hears `notInBookWords`. Answer `{note_id, book_id, pinned, changed}`. Undo: G-2 on `reading_post.pinned_at`; undoing an unpin restores the exact earlier stamp. Read: `list_notes(book_id)` rows carry `pinned: true` on a pinned member (G-12).

**A-1168-3 · `set_book_journal` (VX-1062), EDIT — her Date-Stamped Entries door's act, whole (A-1168-11).** `book_id`, `journal` (boolean, required). Decided at EDIT on the book (`onBook`). `journal: true` turns the trait on AND, unless the book already sorts by entry date, sets its order to entry date, newest first — her door's own second step — in the same transaction and the same client-named entry; `journal: false` turns the trait off and leaves the order as it is. The trait already as asked answers `changed: false` with nothing written, whatever the order reads (her chip acts only when the trait changes). A finished book refuses the whole call in her op's words; THE daily Journal is never reached (the fence answers first), and `dailyJournalTraitIsConstitutive` is still worded or proven unreachable (G-8). A gathering the client can read hears one sentence: the journal setting is a book's. Answer `{book_id, journal, changed, order}` — `order` the book's order as now stored, in `set_book_order`'s spelling. Undo: G-2 in two parts, each compare-and-set — the profile restored to its exact earlier value, and the order restored only if this act changed it and the book still reads the act's order. Read: `list_books` book rows carry `journal: true` while the trait is on (G-12). The description says what the setting does in the product's own words, read from the code: the author's new notes in the book are dated entries named by their day; a note a client makes there with `create_note` is dated only when it passes `entry_date`; no existing note is rewritten. Reach (G-5): the trait is no fence key (VX-163) — pinned: a flip changes no decision for any note.
- **The one rule's home:** "turning the trait on sets the order to entry date, newest first, unless the book already sorts by entry date" is a pure function in `Sources/VariorumCore/Domain/` with its own test, and the wire's act reads it. Her view model (`BookSettingsModel.setJournalTrait`) is NOT edited in this run — `BookSettingsSheet.swift` is VX-1151's surface today — so pointing her door at the same function is a Debt ticket filed at closeout (ledger row 18).

**A-1168-4 · `set_hide_owned` (VX-1062), EDIT on the gathering's whole WING — R-1168-1.** `book_id` (the gathering's id, as every book tool names it), `hide_owned`: `true`, `false` or `null` (null follows the author's default). Decision: the gathering's WING at EDIT (`decideWing`, `guardWingEdit`) — never the gathering's own grant.
- A client that can READ the gathering but does not hold its wing at edit hears one sentence in words: the setting is changed at edit on the gathering's whole wing, because changing it under the gathering's own grant would widen what that grant reaches; her ask is raised at edit on the wing, as `rename_tag` raises it.
- A client that cannot read the gathering hears the one not-shared shape with no ask (a missing id has no wing to ask on).
- A book the client can read hears one sentence: hide-owned is a gathering's.
- Answer `{book_id, hide_owned, changed}`. Undo: G-2 on the three-state value. Read: `list_books` gathering rows carry `hide_owned` when it is set (G-12; absent follows the default).
- Pinned: under the gathering's own grant at edit a call writes nothing and the client's reach is unchanged; under the wing at edit a flip changes no decision of that client's for any note.
- **The name stands (A-1168-12).** Four standing pins guard R-VX184-2 by a tool's NAME (`MCPAdviceServerTests.theAdviceSaysTheThreeActsAreTheAuthorsAlone`, and the Mac's `TutorialMCPChapterTests`, `MCPEditParityFacesTests.eachNewToolSitsOnTheEditRung`, `MCPLibraryParityFacesTests`) and refuse `owned` or `own`. Each takes ONE exact-name exemption — the tool `set_hide_owned`, never a pattern — in a justified edit that says why in the pin's own comment, and R-VX184-2 gains a pin on the ACT: across every arm of `set_hide_owned`, landed and refused, the reading's `owned`, `sealed_at` and `ai_private_at` read as before. The read key is `hide_owned`, the store's own word and her sheet's ("Show or Hide Owned Notes"). *P-1168-6, hers at the bundle:* the alternative is a tool name without the word (e.g. `set_gathering_hiding`) with the four pins untouched; not taken because the wire would then name one setting two ways.
- *Recorded consequence (P-1168-1, hers at the bundle):* client A holding the wing at edit can turn hiding off on a gathering client B holds a grant on, and B's reach moves — the same way B's reach already moves when anyone tags a note into that gathering. Built as that standing law; the alternative is to keep hide-owned hers alone.

### Batch 2 — shelves and the wing rename

**A-1168-5 · `rename_wing` (VX-1061), EDIT on the wing.** `wing_id`, `name`. `decideWing` at edit, `guardWingEdit`. Home, when reached at edit, hears one sentence (Home has no row and is not renamed — her op's own refusal); beyond reach it is the one shape like any wing. Duplicate names are legal, so no collision is checked or said. Answer `{wing_id, name, changed}`. Undo: G-2 on the name.

**A-1168-6 · the shelf family (VX-1060).** A shelf is its wing's furniture, so every shelf act is decided at EDIT on the shelf's WING (the ticket's shape; `decideWing`, `guardWingEdit`), the shelf resolved again inside the act. A shelf id that is not a live shelf of a wing the client holds at edit answers the one not-shared shape.
- `list_shelves` (READ on the wing): `wing_id` → the wing's live shelves in strip order, each `{shelf_id, name, glyph?}`. No book counts (a count would need a reach-scoped read per shelf; a client reads a shelf's books from `list_books`' `shelf_id`). The wing is decided exactly as `list_notes(wing_id:)` decides it — the implementer mirrors that decision and its once-grant posture and says so in the record.
- `create_shelf`: `wing_id`, `name`, optional `glyph` → her `createShelf` (the strip's end), then her glyph rule. Answer `{shelf_id, wing_id, name, glyph?}`.
- `rename_shelf`: `shelf_id`, `name` (Welcome renames like any shelf).
- `set_shelf_glyph`: `shelf_id`, `glyph` (one grapheme, or `null` to clear; her `ShelfGlyph` rule's refusal in words).
- `move_shelf`: `shelf_id` and exactly one of `after_shelf_id`, `before_shelf_id`, `at` ("start" or "end") — `move_chapter`'s grammar; an anchor of another wing hears one sentence.
- `delete_shelf`: `shelf_id` → her delete: the shelf alone; its books read as unshelved. The act is the shelf's and reaches every book on it, hidden ones included; the answer names none of them: `{shelf_id, wing_id, deleted: true}`.
- Undo: G-2 for each. `create_shelf`'s inverse tombstones the minted row while it is unchanged; `delete_shelf`'s inverse revives the row while it is still dead on the act's stamp (her books' pointers were never rewritten, so they re-attach by themselves).
- Not on the wire, each with its reason: Make Default (a per-Mac preference, the settings exception) and the my-order sends (stepped back at her own Bookcase).
- *To verify, not to fix silently:* her Bookcase standing on a shelf that a wire `delete_shelf` removes (her default or solo'd shelf). A shelf deleted from another device by sync is the existing road; the implementer names the pin that covers it, or returns with the finding.

**A-1168-7 · `set_book_shelf` (VX-1060), EDIT on the book or gathering place.** `book_id`, `shelf_id` (a shelf's id, or `null` for unshelved). Decided with `onBookOrGathering` at edit (every shelf citizen: a book or a gathering). The act is the book's — where it sits. A `shelf_id` that is not a live shelf of the book's own wing answers ONE sentence (her op's `shelfNotFound` class; hidden is missing). Finished and sealed books re-shelve, as at her door. Answer `{book_id, shelf_id, changed}`. Undo: G-2 on `shelf_id`, restoring the earlier `shelf_position` with it. Read: `list_books` rows carry `shelf_id` and `shelf` (its name) on a shelved book or gathering (G-12; a dangling pointer reads as unshelved, so absent).
- *P-1168-2:* the shelf family mints at EDIT on the wing (the ticket's shape) though a mint elsewhere rides write new. *P-1168-3:* a book-grant holder may place its book on any live shelf of the book's wing whose id it has (it reads its own book's shelf from `list_books`).

### Batch 3 — the two copies

**A-1168-8 · `duplicate_book` (VX-1058), READ on the book + WRITE NEW on the book's wing.** `book_id`, `name` (required), `with_copies` (boolean, false when omitted). `duplicate_note`'s two-sided decision: the fence first, the once grants of both sides spent together, a book-level write-new holder hearing the wing's refusal with its ask.
- A gathering the client can read hears one sentence (a gathering is not duplicated; `create_gathering` with its rule is the road). An owned book without `with_copies` hears her op's refusal, naming `with_copies`.
- The name is checked with `rename_book`'s predicate (books the client can read, in the target's wing — VX-259, VX-816).
- Plain: her shallow duplicate whole. Every membership rides, hidden members included: nothing is copied and each note keeps its own fence.
- With copies — **R-1168-2**: a member is copied only where `duplicate_note` would copy it (readable to this client and not fenced); every other member is LEFT OUT of the duplicate, neither copied nor pointed at (one rule for owned and plain sources). The answer always carries one fixed sentence, on every with-copies duplicate, whether or not anything stayed out. Her receipt and her Activity line say how many notes were not copied whenever any were.
- The copies' tags ride as her deep duplicate's do, through the one application road heard as the client (A-809-11: a would-be seat into a fenced book bells).
- G-11: with copies flushes her pending typing first.
- The duplicate carries configuration and never state (her op): born open, unsealed, not owned, unshelved, unarchived. It grants nothing; the wing grant reaches it.
- Undo: ONE entry whose inverse tombstones exactly what the act minted on one stamp and whose redo revives those exact rows (`import_document`'s book form is the pattern).
- Answer: `book_id` (the new book), `source_book_id`, `name`, `wing_id`, `with_copies`, and the members the client can read — plain: `note_ids`; with copies: `copies` as `{note_id, source_note_id}` — the first 200 with a count, as `move_book_to_wing` answers its lists, beside the always-present sentence.
- No size cap (her door has none; `move_book_to_wing` moves a whole book the same way).

**A-1168-9 · `diverge_note_for_book` (VX-1059), EDIT on the book and EDIT on the note.** `book_id`, `note_id`. `guardBookAndNote` at edit — exactly the rung of the three tools it replaces (`duplicate_note` into the book, `remove_note_from_book`, `move_note_in_book`), so it adds one act and one undo and no new authority. A fenced note refuses with `duplicate_note`'s fenced-source sentence, in the same place in the order (the copy would shed the fence). A gathering the client can read hears the gathering sentence; a finished book her op's words; a non-member `notInBookWords`. G-11: flushes first. Her op's body unchanged (the copy takes the original's exact slot, chapter and pin; tags, references and lenses do not ride). Undo: her entry's own inverse and redo (`revertDiverge`, `reapplyDiverge`) under the client's label. Answer: `duplicate_note`'s `brief` shape for the copy (`note_id`, `source_note_id`, `block_count`, `take_count`, `fan_sha256`) with `book_id` and `section_id` where it has one.
- *P-1168-4:* the ticket proposed READ on the note plus EDIT on the book. Built at EDIT on both, because taking a note out of a book is `remove_note_from_book`'s act and that asks EDIT on the note; the weaker rung would open a road the wire does not have today. Hers to flip.

### Batch 4 — the Trash's put back

**A-1168-10 · `restore_note`, `restore_book`, `restore_chapter` (VX-1052), EDIT — R-1168-3.** `note_id` · `book_id` (a book or a gathering) · `section_id`.
- **The rule (hers):** anything in the Trash, inside the 30 days, that the client would hold at edit once it is back, whoever deleted it. Everything else answers the one not-shared shape.
- **The mechanism: restore, then decide, in one transaction.** Inside the act's transaction her restore body runs first; then the standing guard decides the restored rows at EDIT by the one rule (`guardEdit` on the note; `guardBooks` or `guardGathering` on the reading); a refusal rolls the whole transaction back, so nothing changed. The decision therefore reads exactly the state the restore leaves — the note's wing, its marks, the memberships revived on the stamp (a note that returns into a live Private book is fenced and answers as not shared) — and no second rule for "the facts of a dead row" exists beside `decide`. A rolled-back refusal is pinned: every row as before, no outbox row, no once grant spent, nothing logged beyond the refused Activity line.
- **In the Trash** means the Trash listing's own rows: its predicate (the 30-day window, the purge-intent fence) reused, never re-derived. An id that is not such a row — past the window, Delete Now'd, a cascade member that is not its own row, a saved version, an id naming nothing — is missing.
- **No ask is raised by a restore of a note or a book** (her grant sheet names live places; a dead place cannot be asked on). A client that would read the restored thing but not edit it hears the rung-too-low family's sentence with no ask.
- **A live id:** the ordinary decision at edit first; a readable live thing hears one sentence (it is not in the Trash); an unreadable one the one shape. The implementer mirrors `put_back`'s posture for a live target and says so.
- `restore_note`: her `restoreContainer` whole (exact-stamp family). The answer names the books it returned into only where the client can read them, beside `beyond_reach`.
- `restore_book`: decided on the BOOK (or gathering place) at edit; her `restoreReading` whole, a book deleted together with its notes returning whole. The act is the book's and reaches every returning member, hidden ones included; the answer names and counts only what the client can read, beside `beyond_reach`.
- `restore_chapter`: her `restoreSection`. Its book is live, so the book is decided at EDIT in the ordinary way (the snapshot and its ask as `rename_chapter`'s), the chapter resolved by a dead-tolerant lookup inside the act. A chapter whose book is itself in the Trash answers the one not-shared shape (*P-1168-5*; her op says restore the book first).
- **Undo:** ONE client-named entry. The pair is the delete tools' pair, mirrored: this act's inverse does what `delete_note`'s (or `delete_book`'s, `delete_chapter`'s) redo does, and its redo what their inverse does — those bodies reused. **Reserved fork (the implementer proposes, the architect rules, before this half is built):** the stamp the inverse writes. The architect's lean: the rows the restore revived return to their ORIGINAL stamp, so the Trash shows the thing where it stood and its clock is unmoved; a fresh stamp would restart the 30 days.
- G-11: none (nothing she can be typing in is in the Trash).
- Her side: the receipt opens the note or the book that came back; her panes need nothing new on the restore, and the inverse (the thing going back to the Trash) rides `delete_note`'s navigate-away road.
- **The batch opens with a design return:** before building, the implementer reads the Trash queries, the three restore bodies and the delete tools' undo pairs, and returns one page — the transaction's shape, the predicate it reuses, the undo pair, the refusal arms — for the architect's ruling.

### The closing piece — docs, the guide, the comment pass

- `notes/MCPSpec.md`: this run's contract lines land as a NEW bullet at the file's end (never an edit inside the long first bullet — the sibling umbrella edits it too), plus one pointer.
- The guide's MCP chapter: lesson 3 names the new acts by rung (its standing rule).
- The audit: rows 6, 8, 10, 18–22 and reads rows 5, 6, 7, 12 marked closed in place, as row 5 was.
- `notes/OperationContracts.md`, `notes/SurfaceContracts.md`: the changed lines in place with one pointer each (the orchestrator's, at closeout, with the `notes/AppSpecRecord.md` entry).
- The final comment pass over every touched file (VX-1141).

## 6. Batches, units and evidence

One fresh `opus-implementer` per batch; each batch is one operations-family unit, none phase-sized (inside `notes/PhaseSizingGuidance.md`).

| Batch | Unit | Evidence that closes it |
|---|---|---|
| 1 | a book's settings and pins: `set_word_target`, `pin_note_in_book`, `set_book_journal`, `set_hide_owned`, and their reads | the operations' state-transition suite (rows, both undo halves compare-and-set, the no-op, every refusal); the tools through the in-process harness on a real connection (allowed · rung too low with its ask · hidden and missing byte-identical · the kind sentences); the two-store arms; the whole MCP module and the touched core suites green; `MCPPaneCopy`'s Mac suites in a stage window |
| 2 | shelves and the wing rename: `list_shelves`, `create_shelf`, `rename_shelf`, `set_shelf_glyph`, `move_shelf`, `delete_shelf`, `set_book_shelf`, `rename_wing` | the same kinds |
| 3 | the two copies: `duplicate_book`, `diverge_note_for_book` | the same kinds, plus the fenced-member pins (a with-copies duplicate copies no fenced note; the answer is byte-identical between a store with a fenced member and one without) |
| 4 | the Trash's put back: `restore_note`, `restore_book`, `restore_chapter`; then the closing piece | the same kinds, plus the rollback pin and the Trash-predicate pins |

**Sessions inside a batch (amended after batch 1).** Batch 1 took two implementer sessions, each ending past 500k tokens for two tools: a fresh session spends a large part of its budget reading the door's spec and the catalog before it types. So each remaining batch is cut at its natural seam into sessions of one or two tool families, each a fresh implementer briefed from this file, each ending green and committed: **2a** batch 1's two red receipt tests (first piece), `rename_wing`, `set_book_shelf` and the `shelf_id`/`shelf` read · **2b** the shelf family and `list_shelves` · **3a** `diverge_note_for_book` · **3b** `duplicate_book` · **4a** the restores' design return and `restore_note` · **4b** `restore_book` and `restore_chapter` · **4c** the closing piece. A Mac window follows each session that changed `MCPPaneCopy` or a Mac test; no implementer is live in the worktree while a window runs (some Mac pins read the sources).

**The use-shaped round** runs once, after batch 4, under a stage claim: the dev-store Debug app with its MCP server on and a scripted test client through the Debug build's own `variorum-mcp` shim — every new tool called once and one refusal arm per family — with her side read on screen: the receipt line, the Activity words, ⌥⌘Z naming the client and undoing. Said to her at kickoff: the round is once for the run, since four efforts share the stage today; each batch closes on the harness's real-connection tests, which is this kind's evidence.

**The ladder:** one `opus-reviewer` ladder over the combined diff after batch 4, `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `vx-1168`, zero framing; fixes by a fresh implementer with red-on-old pins; a fresh reviewer per round; each round that finds a new BLOCKER or MAJOR earns the next; cap five.

## 7. Environment traps (carried verbatim into every brief)

- Work ONLY in `~/dev/variorum-vx-1168` on `vx-1168-mcp-books-shelves-wings`. Never the main checkout (`~/dev/variorum`), never another worktree, never switch branches.
- Headless `swift build` and `swift test --filter <Name>` on the core package run freely. `xcodebuild build` and `build-for-testing` are headless and free. **EVERY `xcodebuild test` needs a HELD stage claim, and an implementer never claims the stage:** when a Mac suite must run, finish everything headless, commit, and end the turn saying exactly which suites (TYPE names, never file names) need a window. The orchestrator gets the GO from the coordinator.
- Mac tests run from `App/Variorum/` with suite-level `-only-testing` as a zsh ARRAY of type names; read the executed count (`Tools/assert-tests-ran`), never the "succeeded" line alone; "Executed 0" is no verdict. Swift Testing's "N tests passed" counts skipped tests.
- Never add a build configuration (anything not named exactly "Debug" builds the packages Release and strips the DEBUG oracles).
- Never quit or kill any Variorum process. Instance checks use `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`. Never write the walk guard's literal pattern in a command line: spell it `/Applications/[V]ariorum.app/Contents/MacOS`.
- Never call an `mcp__variorum__*` tool: those reach her REAL app's door. The Debug door only, and only under a claim.
- Stop a build only by the PID your own command started; never `pkill` or `killall` by pattern.
- Synchronous foreground waits only. Wait on a log with a poll loop (`until grep -q '<line>' <log>; do sleep 5; done`), never `tail -f | grep -m1`, never a backgrounded run whose result you must act on.
- No subagents, except at most one Sonnet lookup (`model: "sonnet"`) for external facts. Reading the repo is never delegated.
- Commit per coherent piece and push after every commit. A WIP commit of a compiling state is legal and named honestly. NO `Co-Authored-By` or `Claude-Session` trailer. The repo is PUBLIC: commit messages and notes are public copy; identifiers keep the placeholder vocabulary.
- Commit by PATHSPEC (`git commit <files> -m …`); never `git add -A`. `git status` before every commit.
- The batch's LIVE STATUS table in §10 of this file is written at the START and flipped in the same commit as each piece; unverified claims are marked PENDING.
- A behavioural revert starts only after the pre-revert state is committed and the record names the revert. Restore with `git restore --staged --worktree <file>` (a `git checkout <commit> -- <file>` STAGES the file).
- Pin before fix; a pin green on both sides is recorded, not fixed.
- Comments state what is true now and why, plus at most one pointer; no dates, no ladder ids, no her-words, no status words (CLAUDE.md, "Comments in code").
- Build folders go under `App/Variorum/DerivedData/<tag>/` (gitignored); delete the ones a later build superseded. Captures go in a gitignored `*-screens` folder.
- zsh: quote globs (`--include='*.swift'`), read `pipestatus`.
- A pre-push guard refusal is fixed in the commits, never bypassed.
- If the worktree moves under you — files changing that you did not change — write nothing, report and stop.
- Past roughly 500k tokens of context, stop at the nearest committed, green sub-step and hand back with the record current.

## 8. Review foci (written at plan time, before any implementation)

1. R-825 on every new tool: hidden and missing byte-identical; no name or count of anything beyond reach; two-store arms for each tool and each refusal arm.
2. The grant guard inside each act's own transaction; once grants spent there and only when the act lands.
3. No write widens its writer's reach: hide-owned decided on the wing at edit and never on the gathering's own grant; the journal setting changes no decision; a duplicate grants nothing and copies no fenced member; a diverge refuses a fenced source.
4. No new road writes `ai_private_at`, `sealed_at` or `owned`.
5. One client-named undo entry per act; every wrapped undo-less door compare-and-set both ways; no entry overwrites a change of hers.
6. The restores: a refusal leaves no row changed; the Trash's own predicate decides what is in the Trash; no second decision rule reads dead rows.
7. P1: no new read scales with the corpus (`list_books` and `list_notes` additions ∝ the page; `list_shelves` ∝ the wing's shelves).
8. Every `OperationError` reachable from a new tool is worded.
9. Schemas closed; identifier arguments classified; prose stripped of U+0000.
10. Every new act has Activity words and a receipt; no tool id is shown to her.
11. Existing answers are byte-unchanged where no new fact is set (G-12).

## 9. Ledger

| # | Item | Owner | Status |
|---|---|---|---|
| 1 | VX-1051 `set_word_target`; `read_note`'s `word_target` | batch 1 | BUILT (`678f2b9e2`, her side `af0c605f3`); headless green; the Mac suites await batch 1's stage window |
| 2 | VX-1054 `pin_note_in_book`; `pinned` on `list_notes(book_id)` | batch 1 | BUILT (`678f2b9e2`, her side `af0c605f3`); headless green; the Mac suites await batch 1's stage window |
| 3 | VX-1062 `set_book_journal`; `journal` on `list_books` | batch 1, second session | BUILT to A-1168-11 (`a834e26e0`, `0d3c2d438`, `4f7a8459e`); headless green; the Mac suites await batch 1's stage window |
| 4 | VX-1062 `set_hide_owned` (R-1168-1); `hide_owned` on `list_books` | batch 1, second session | BUILT to A-1168-12 (`9320af047`, `4f7a8459e`, `fbdc20c00`); headless green; the Mac suites await batch 1's stage window |
| 5 | VX-1061 `rename_wing` | batch 2 | open |
| 6 | VX-1060 the shelf family and `list_shelves` | batch 2 | open |
| 7 | VX-1060 `set_book_shelf`; `shelf_id`, `shelf` on `list_books` | batch 2 | open |
| 8 | VX-1058 `duplicate_book` (R-1168-2) | batch 3 | open |
| 9 | VX-1059 `diverge_note_for_book` | batch 3 | open |
| 10 | VX-1052 `restore_note`, `restore_book`, `restore_chapter` (R-1168-3) | batch 4 | open |
| 11 | MCPSpec's new bullet; the guide's lesson 3; the audit rows closed | batch 4's closing piece | open |
| 12 | The use-shaped round on the Debug door | orchestrator, after batch 4 | open |
| 13 | The ladder (`opus-reviewer`) | orchestrator | open |
| 13a | Batch 1's two red receipt tests (`MCPBookSettingsFacesTests`) — trace, fix, re-run in a window | session 2a, first piece | open |
| 14 | Canon deltas, `notes/AppSpecRecord.md` entry, QUESTIONS bundle (P-1168-1…), `Tools/canon-size` | orchestrator, at closeout | open |
| 15 | MOBILE PARITY line | orchestrator, at closeout | open — expected "nothing mobile-visible" unless the guide's chapter is shared with the phone |
| 16 | Her real library's field guide restore after the chapter changes (hers; VX-1073's class) | her handoff | open |
| 17 | FOUND, batch 1: the wire's `create_note` into a date-stamped book dates the note only when given `entry_date`, while her own doors there mint a dated entry named by its day | orchestrator, at closeout | to ticket (MCP, Improvement) and seat under an umbrella |
| 18 | FOUND, batch 1: her Date-Stamped Entries door keeps its order rule in the view model; the pure rule A-1168-11 adds is its one home, and her door should read it | orchestrator, at closeout | to ticket (Books, Debt) — not built here (`BookSettingsSheet.swift` is VX-1151's surface today) |
| 19 | P-1168-6 and batch 1's calls P-1168-B1-1…25 and wordings | QUESTIONS bundle at closeout | open |
| 20 | FOUND, batch 1: her Length & Extent door and her Date-Stamped Entries door each run two writes as separate operations, so a refused second step leaves the first in place (the wire's forms are one transaction) | orchestrator, at closeout | to ticket (Books, Debt) with row 18 |
| 21 | The four name pins' new comments carry process words ("justified edit, the ritual") | the closing piece's comment pass | open |
| 22 | SEEN ONCE, batch 1: `MCPConnectionEndServerTests.aStopThatLetsGoOfItsHostStillSaysEachConnectionsEnd` failed in a 13-suite concurrent run, then passed alone and in the whole module; no connection code touched here | orchestrator, at closeout | check for an open flake ticket before filing (VX-984's umbrella) |

## 10. Batch records

*(Each implementer writes its batch's LIVE STATUS table here at the start and flips it per commit.)*

### Batch 1 — a book's settings and pins

**Not done in this session (first line, by the protocol):** `set_hide_owned` and its `hide_owned` read (A-1168-4) are HELD at fork F-1168-B1-1, and `set_book_journal`'s TOOL (A-1168-3) at fork F-1168-B1-2 — both returned to the architect before that half was built. (`set_book_journal`'s core act stands built to the plan's letter, and its `journal` read is the same under either answer.)

**LIVE STATUS** (opus-implementer; every count is PENDING until its run lands here):

| # | Piece | Status |
|---|---|---|
| 1 | This record | DONE (this commit) |
| 2 | Core acts — `Operations+MCPBookSettings.swift` (`setNoteWordTargetForClient`, `setBookExtentForClient`, `setMembershipPinnedForClient`, `setJournalTraitForClient`), her bodies extracted verbatim (`writePostWordTarget`, `writeReadingWordTarget`, `writeReadingMaxPosts`, `writeJournalTrait` + `ensureJournalTraitChangeable`), the `MCPWriteAct` cases (`noteWordTarget`, `bookExtent`, `pin`, `unpin`, `journalSetting`), `MCPBookSettingsActsTests` | DONE (this commit) — `MCPBookSettingsActsTests` 19/19; her doors' 14 suites over the extracted bodies 192/192, 0 skipped |
| 3 | The wire — `MCPWriteTools+BookSettings.swift`, `MCPToolCatalog+BookSettings.swift` (`set_word_target`, `pin_note_in_book`), the Job / parse / dispatch lines, the null-character and identifier classification, `MCPBookSettingsServerTests` | DONE (this commit) — `MCPBookSettingsServerTests` 14/14 (one mutation run confirmed the `pinned` read's pin bites) |
| 4 | The reads — `word_target` on `read_note`'s JSON forms, `pinned` on `list_notes(book_id)`, `journal` on `list_books`; the three descriptions | DONE (this commit) |
| 5 | The standing registries — the catalog pin (`MCPServerTests`), the suggest-grant proof walk (`MCPWriteServerTests`), the two-store arms (`MCPTwoStoreCatalogArms+BookSettings.swift`, 22 arms, every one IDENTICAL, landed and refused shapes as intended) | DONE (this commit) — the 16 catalog-walking suites 121/121 |
| 6 | Her side — `MCPPaneCopy` Activity words and receipts (the five acts; `MCPTrail.placeTitle`'s default arm already names each landing), `MCPBookSettingsFacesTests`, `build-for-testing` | DONE (this commit) — `** TEST BUILD SUCCEEDED **` into `App/Variorum/DerivedData/vx1168-b1/`; the Mac suites themselves PENDING a stage window (list below). Between piece 2's commit and this one the Mac target did not compile (the receipt switch over `MCPWriteAct` is exhaustive). This commit also silences the four unused-`write`-result warnings the extraction left in her ops (`_ = try write…`); the final incremental `build-for-testing` at `e505b30d2` succeeded with only the pre-existing warning at `Operations+Reading.swift`'s `setReadingQuerySpec` left |
| 7 | `set_hide_owned` + `hide_owned` on `list_books` (A-1168-4) | HELD — F-1168-B1-1 |
| 7b | `set_book_journal`'s tool, catalog entry, arms and Activity words (A-1168-3) | HELD — F-1168-B1-2 |
| 8 | Verification — the MCP module and the touched core suites; the Mac suites listed for one stage window | DONE at `e505b30d2` — `swift test --filter VariorumMCPTests` 782/782 in 144 suites (none skipped); the touched core suites 228/228 in 25 suites (`MCPBookSettingsActsTests`, `MCPDeliberateActsTests`, `MCPBookOrderActsTests` and her doors' suites over the extracted bodies); `build-for-testing` `** TEST BUILD SUCCEEDED **` (`App/Variorum/DerivedData/vx1168-b1/`, kept for the window). The Mac suites listed below are PENDING a stage window — never run here |

**F-1168-B1-1 — the ruled name `set_hide_owned` trips four standing pins (a newfound fact; the architect's fork).** Each pin guards R-VX184-2 ("no tool marks Private, seals or owns") by the tool's NAME: `MCPAdviceServerTests.theAdviceSaysTheThreeActsAreTheAuthorsAlone` and the Mac's `TutorialMCPChapterTests` split every name on `_` and refuse the word `owned`; the Mac's `MCPEditParityFacesTests.eachNewToolSitsOnTheEditRung` and `MCPLibraryParityFacesTests` refuse any name CONTAINING `own`. `set_hide_owned` is red in all four. Options: (a) keep the ruled name and narrow the four pins in a justified edit — the compound `hide_owned` exempted, R-VX184-2 then pinned by the act itself (the reading's `owned` column unchanged by every arm); (b) rename the tool to a name without `own` (e.g. `set_gathering_hiding`), the read key `hide_owned` kept — the store's column and her sheet's "Notes an owned book holds:" row would then be named two ways on the wire; (c) rename both the tool and the key. The implementer's pick: (a).

**F-1168-B1-2 — her Date-Stamped Entries door is a composite the contract does not name (a newfound fact; the architect's fork).** A-1168-3 builds `set_book_journal` on her `setJournalTrait`, which writes only `profile`. Her door (`BookSettingsModel.setJournalTrait`, App/Variorum/Variorum/Features/BookView/BookSettingsSheet.swift) does more: turning the trait ON also sets the book's order to entry date, newest first, unless it already sorts by entry date (PROVISIONAL P-13id-U3-2 — "the sentence she switches on says 'sorted by date', and the trait's op writes only the profile, so without this the row would turn on a sentence that is false of her book"); OFF leaves the order. Also read from the code: the trait itself makes her own new-note doors in the book mint a dated entry named by its day (`BookView.footMint` → `newEntry`), while the wire's `create_note` dates a note only when given `entry_date`. Options: (a) her door's act whole — `journal: true` also sets `entry_date desc` unless the book already sorts by entry date, in the same transaction and the same client-named entry (two parts, compare-and-set each: the profile, and the order through her `writeReadingSort`), a finished book refusing in her op's words; `false` changes the trait only; the description says both; (b) her op alone, as the contract's letter reads — then the description must not say "sorted by date", and a client wanting the order calls `set_book_order` too. The implementer's pick: (a), her door's act being what the wire mirrors (R-VX184-1). Built already and unaffected: the core act `setJournalTraitForClient` (profile only — (a) would add the order part to it) and the `journal` read.

**The implementer's calls the plan did not rule (P-1168-B1-n; each with the road not taken):**
- **P-1168-B1-1** — her bodies EXTRACTED verbatim into `write…(_ db:…) -> Bool` (`writePostWordTarget`, `writeReadingWordTarget`, `writeReadingMaxPosts`, `writeJournalTrait` + `ensureJournalTraitChangeable`; `writeReadingSort`'s precedent), her public ops now one-line callers, so each rule keeps one home; her suites ran unmodified as the parity proof. Not taken: re-typing her guards inside the wire's wrappers.
- **P-1168-B1-2** — the journal act's no-op compares the TRAIT (`profile == 'journal'`), as her chip does (it acts only when the trait changes), never her op's raw profile compare: `journal: false` on a book whose profile is NULL or `'collection'` writes nothing and never rewrites it to `'book'`; the undo restores the exact earlier profile. Not taken: her op's raw no-op (`false` on a `'collection'` book would answer `changed: true` and rewrite the profile).
- **P-1168-B1-3** — every undo half, past its compare-and-set, runs her op's guard: a book finished or sealed since (or a note sealed since) refuses and KEEPS the entry (`set_book_order`'s restore posture — reopen, then undo); a reading no longer a live BOOK (un-bound into a gathering since) is quiet. Not taken: halves quiet over a finish.
- **P-1168-B1-4** — the pin entry keys on the membership ROW and its exact stored stamp text; a note taken out and added back (a new row) leaves the entry quiet. Not taken: keying on the (note, book) pair, which would let an undo pin a fresh membership.
- **P-1168-B1-5** — the pin's receipt and its landed Activity line are keyed on the BOOK (`move_note_in_book`'s `logsOnBook` — a pin is the book's order), the receipt's detail the note; a refused row logs the side that refused.
- **P-1168-B1-6** — `journal` rides `MCPBookFacts.facts`, the one home of a book's facts, so `set_book_rule`'s answer (which echoes those facts) also carries `journal: true` on a trait book. Not taken: a `list_books`-only key.
- **P-1168-B1-7** — `pinned` is read off the listed book's membership row for every listed member, the archived line under `include_archived` included (the pin is the row's fact either way).
- **P-1168-B1-8** — `set_word_target`'s book form on a readable GATHERING answers its own sentence before `onBook` (`remove_note_from_book`'s order), a clear (`null`) included, so a gathering's legacy extent is not cleared on the wire (her op would allow that clear). Not taken: letting a gathering's clear through.
- **P-1168-B1-9** — `max_notes` beside `note_id`, and a missing `words` with `note_id`, refuse at the call door in words (VX-566's never-ignored precedent); a whole-valued double (`300.0`) is taken as a number, `2.5` refuses (`lane_index`'s tolerance).
- **P-1168-B1-10** — catalog scopes: `set_word_target` every scope (`set_starred`'s — a note under any grant, a book under its own or its wing's); `pin_note_in_book` book · wing (`move_note_in_book`'s).
- **P-1168-B1-11** — the two-store arms live in a sibling file (`Tests/VariorumMCPTests/MCPTwoStoreCatalogArms+BookSettings.swift`; the shared arms file changes by one line) and are walked after the tail, aimed at `card` and at Traveler (in Studio by then, a hidden Private member beside its readable one) — the tail forks the shared book's membership, the capped books and `list_books`' counts between the stores, so an arm reading those after it would differ for the tail's reasons, not this batch's.
- **P-1168-B1-12** — the `.journalSetting` receipt's detail is `"on"` / `"off"`, written now because the receipt switch is exhaustive; its tool is held at F-1168-B1-2.

**The wordings chosen (all PROVISIONAL — her copy pass):** the call door: "‹key› must be a whole number of 1 or more, or null to clear it." · "words is required with note_id: the note's word target, a whole number of 1 or more, or null to clear it." · "max_notes is a book's note cap — pass book_id for it; a note takes words only." · "Pass words, max_notes or both with book_id — each a whole number of 1 or more, or null to clear it." · "pinned must be true or false."; a gathering on `set_word_target`: "“X” is a gathering — it shows the notes its rule matches and holds none of its own, so it has no word target and no note cap." (`pin_note_in_book` speaks the standing `gatheringWords`, and a non-member `notInBookWords`); the undo labels: "‹client›'s word target" · "‹client›'s book extent" · "‹client›'s pin" · "‹client›'s unpin" · "‹client›'s journal setting"; the receipts: "set a word target of 1,200 words on “X”" · "cleared the word target of “X”" · "set the length and extent of “B”" · "pinned “N” in “B”" · "unpinned “N” in “B”" · "turned date-stamped entries on/off in “B”" (and their counted forms); Activity: "set the word target of …" / "set the length and extent of …" (refused: "setting …"), "pinned or unpinned a note in …" (refused: "pinning or unpinning a note in …" on the book side, "pinning or unpinning “N” in a book" on the note side); the two tool descriptions and the three read sentences in `MCPToolCatalog+BookSettings.swift` and `MCPToolCatalog.swift`.

**Found that the plan did not anticipate:** F-1168-B1-1 and F-1168-B1-2 above; her Length & Extent door runs its two setters as separate operations (a refusal speaks and the second still runs — `BookRowDoors.saveExtents`), while the wire's form is one transaction as A-1168-1 rules; the wire's `create_note` into a journal-trait book dates nothing unless given `entry_date` (her own doors there mint a dated entry). **The refusal case-walk (`MCPWireRefusalSweepTests`) needs no edit:** it walks `OperationError`'s cases, and this batch adds none; every case the two tools can reach is already worded (`lockedPost`, `lockedReading` — her table; `postNotInReading` — worded by the pin as `notInBookWords`) or provably unreachable on these roads yet worded anyway (`invalidExtent` — the call door's floor answers first; `wrongReadingKind` — the guard refuses a gathering first; `dailyJournalTraitIsConstitutive` — the fence answers THE daily Journal first, for the held tool).

**The Mac test types for one stage window** (type names; none run here): `MCPBookSettingsFacesTests` (new) · `MCPWingFacesTests` (every tool's Activity in words) · `MCPEditParityFacesTests` and `MCPLibraryParityFacesTests` (the hers-alone name pins) · `TutorialMCPChapterTests` (the name-word pin; every act undoable but a commit) · `MCPDeliberateFacesTests` · `MCPDoorErgonomicsFacesTests` · `MCPAskAndReceiptTests` · `MCPTrailModelTests` · `MCPTrailDoorTests` · `MCPGonePlaceNamesTests` · `MCPWireRefusalSweepTests`.

**The architect's rulings on the two forks (2026-12-03, recorded before any session builds them):**
- **A-1168-11 — F-1168-B1-2 → (a): the wire mirrors her door's act whole.** R-VX184-1 measures the edit rung against what she does at the keyboard, and at her keyboard the switch sets the order too. §5's A-1168-3 carries the contract as amended, the pure rule's home and why her view model is left alone. The first session's core act (`setJournalTraitForClient`, profile only) gains the order part; its no-op call P-1168-B1-2 stands.
- **A-1168-12 — F-1168-B1-1 → (a), tightened: the name `set_hide_owned` stands, each of the four pins takes ONE exact-name exemption, and R-VX184-2 is pinned on the act.** MCPSpec's rule is about what a road WRITES (`ai_private_at`, `sealed_at`, `owned`); the name pins are its proxy and this tool is their one false positive. An exemption by exact name keeps the proxy as tight as it was for every other tool. §5's A-1168-4 carries it; P-1168-6 puts the other road to her.
- **Sustained as built:** P-1168-B1-1 (her bodies extracted, her suites unmodified as the parity proof) · -3 (an undo half runs her op's guard and keeps its entry over a finish) · -4 · -5 · -6 · -7 · -8 (a gathering's clear hears the gathering sentence) · -9 · -10 · -11 · -12. The wordings stay PROVISIONAL for her copy pass.

**The orchestrator's verification of the first session (spot-check, 2026-12-03):** the eight commits `9f755e75e`…`3f659acb0` are on the branch and pushed, the tree clean; the diff is 22 files, +1,861 −50, no file under `Sync/`, custody or the editor seam; `MCPBookSettingsActsTests` re-run headless here: 19 of 19. The session ended at about 676k tokens of context, so the batch's remainder goes to a fresh implementer briefed from this record, not back to it. The Mac suites are unrun until the batch's stage window.

#### Batch 1, second session

**Not done in this session (first line, by the protocol):** the Mac suites are UNRUN (they need the batch's stage window — the list at the end of this sub-section); nothing else in the brief's scope is left. Not touched, as briefed: `notes/MCPSpec.md`, the guide's MCP chapter, `MCPSession.instructions`, `BookSettingsSheet.swift`, the §9 ledger.

Scope, from the brief: `set_book_journal`'s tool with the order part of its act (A-1168-3 as amended by A-1168-11) and `set_hide_owned` (A-1168-4 with A-1168-12). Started at `c2e49b7b5`.

**LIVE STATUS** (opus-implementer, second session; every count below is from a run that landed):

| # | Piece | Status |
|---|---|---|
| S1 | This record | DONE (`3e100b922`; closed `80b909f8f` and after) |
| S2 | The pure rule — `Domain/JournalTraitOrder.swift` (ON sets entry date, newest first, unless the book already sorts by entry date; OFF sets none) and its own test | DONE (`a834e26e0`) — `JournalTraitOrderTests` 2/2 (every field × direction, on and off) |
| S3 | The journal act's order part — `setJournalTraitForClient` writes the order in the same transaction and the same entry; the entry's two parts compare-and-set (`MCPJournalSetting` gains `order`); `MCPBookSettingsActsTests` red first, then green | DONE (`0d3c2d438`) — six new tests written first against the profile-only act: red there in three (`turningTheTraitOnAlsoSortsTheBookByEntryDateNewestFirstInTheSameEntry`, `eachPartOfTheEntryComparesAndSetsOnItsOwn`, `theTwoPartUndoIsKeptOverAFinishAndAFinishedBookRefusesTheWholeCall` — 6 issues), the other three guard the rule's edges (green on both sides by construction); then the act: `MCPBookSettingsActsTests` 25/25. The first session's `theJournalUndoIsQuietOverHerFlip…` is renamed `…OverHerFlipAndHerOrder…` and now has her change both parts (the amended contract restores the order alone over her flip — pinned in `eachPart…`); its two result comparisons carry `order` and `setOrder`. With `JournalTraitTests`, `JournalTraitOrderTests`, `BookOrderPickTests`, `MCPBookOrderActsTests`: 43/43 in 5 suites |
| S4 | The hide-owned act — her `setReadingHideOwned` body extracted (`writeReadingHideOwned`), `setReadingHideOwnedForClient` (G-2 compare-and-set on the three-state value), `MCPWriteAct.hideOwned` with its receipt and Activity words in `MCPPaneCopy` (the Mac target's switch is exhaustive), its acts suite; her suites over the extracted body unmodified as the parity proof | DONE (`9320af047`) — five act tests (`MCPBookSettingsActsTests`, now 30, the guard test growing by the hide-owned act) plus her three suites over the extracted body: 51/51 in 4 suites, none skipped (`MCPBookSettingsActsTests`, `OwnershipHideAndBadgesTests`, `MCPGatheringGrantDecideTests`, `SearchGatheringScopeTests`). Her side came forward into this commit so the Mac target compiles: the `.hideOwned` receipt, the journal receipt's three ways (on · on and sorted · off, read through the new public `MCPBookSettingDetail` spellings), and Activity words for `set_book_journal` and `set_hide_owned`. `build-for-testing` `** TEST BUILD SUCCEEDED **` (`DerivedData/vx1168-b1`) |
| S5 | The wire — `set_book_journal` and `set_hide_owned`: catalog entries, parse, dispatch, the decision arms, the guard, the answers; `hide_owned` on `list_books` gathering rows; the identifier classification; the catalog pin, the suggest-grant walk, the advice pin's one exact-name exemption; the server suites; the two-store arms | DONE (`4f7a8459e`; the mutation checks named `936fc0d4b`, their results `96e83a908`) — built; headless: `MCPBookJournalServerTests` 7/7, `MCPHideOwnedServerTests` 9/9; the 13 catalog-walking and touched suites 118 tests, green but for one `MCPWireNeutralityTests` pronoun in `set_book_journal`'s description (fixed: "until they are given a title") and one `MCPConnectionEndServerTests.aStopThatLetsGoOfItsHostStillSaysEachConnectionsEnd` failure under the concurrent run that passed 7/7 alone (this batch touches no stop or connection code — watched again at the whole-module run); the two-store walk 2/2 with this batch's 17 new arms every one IDENTICAL, landed and refused shapes as intended. Mutation checks on the committed tree, each restored by `git restore` (no revert in flight): M1 the decision on the gathering's OWN grant at edit (snapshot and guard) — `underTheGatheringsOwnGrantAtEditItWritesNothingAndTheClientsReachIsUnchanged` red (20 issues: the act lands and the hidden owned note comes into reach) and `everyArmLeavesOwnedSealedAndPrivateAsTheyWere` red; M2 the `hide_owned` read dropped — `itLandsAtEditOnTheWing…` red; M3 the advice pin's exemption dropped — `theAdviceSaysTheThreeActsAreTheAuthorsAlone` red (the name trips it, as F-1168-B1-1 found); M4 the act writing `owned = 0` — `everyArmLeaves…` (12 issues) and the act-level `hideOwnedWritesNoOwnershipSealOrPrivateMark` (5) red. Restored: `MCPHideOwnedServerTests` + `MCPAdviceServerTests` 24/24, `MCPBookSettingsActsTests` 30/30 |
| S6 | Her side — the journal receipt says the order when the act set it; Activity words for both tools; the Mac faces suite; the three Mac name pins' exact-name exemptions; `build-for-testing` | DONE (`fbdc20c00`) — the receipts and Activity words landed with S4 (`9320af047`); here `MCPBookSettingsFacesTests` grows (the `.hideOwned` label, the journal receipt's sorted way and its count, the hide-owned receipt's three ways and count, Activity for both tools landed, counted and refused, the two tools' rung and scopes) and `TutorialMCPChapterTests`, `MCPEditParityFacesTests.eachNewToolSitsOnTheEditRung` and `MCPLibraryParityFacesTests` each take ONE exact-name exemption (`where … != "set_hide_owned"`, the reason in the pin's comment, nothing else changed). `build-for-testing` `** TEST BUILD SUCCEEDED **` (`DerivedData/vx1168-b1`), no warning in a touched file. The Mac suites themselves PENDING the stage window |
| S7 | Verification — the MCP module, the touched core suites, `build-for-testing` at the tip; the Mac suites listed for one stage window | DONE at code tip `f8cee7178` — `swift test --filter VariorumMCPTests` 798/798 in 146 suites, none skipped (the first session's 782 in 144 plus this session's two suites, 16 tests; the connection-end test that failed once under the 13-suite run passed here); the touched core suites by name (`MCPBookSettingsActsTests`, `JournalTraitOrderTests`, `JournalTraitTests`, `DailyJournalRulingsTests`, `MCPFenceRekeyTests`, `JournalPrivateFacesTests`, `OwnershipHideAndBadgesTests`, `MCPGatheringGrantDecideTests`, `SearchGatheringScopeTests`, `MCPBookOrderActsTests`, `BookOrderPickTests` — the filter's substring match ran 15 suites) 110/110, and every core `MCP…ActsTests` suite 231/231 in 26, none skipped; `build-for-testing` `** TEST BUILD SUCCEEDED **` at `f8cee7178` into `App/Variorum/DerivedData/vx1168-b1/` (kept for the window). The Mac suites: PENDING the stage window |

**What was built, against the contract.** A-1168-3 as amended by A-1168-11: the pure rule `Domain/JournalTraitOrder.swift` (its own test); `Operations.setJournalTraitForClient` writes the trait and, through that rule, her door's order (`writeReadingSort`) in one transaction and ONE client-named entry with two compare-and-set parts; the tool `set_book_journal` (`MCPToolCatalog+BookSettings.swift`, `MCPWriteTools+BookSettings.swift`) at edit on the book, answering `{book_id, journal, changed, order}`; a readable gathering's sentence; the fence's one shape on THE daily Journal; the receipt saying which way and whether it sorted. A-1168-4 with A-1168-12: `writeReadingHideOwned` extracted from her `setReadingHideOwned` (her three suites unmodified as the parity proof); `Operations.setReadingHideOwnedForClient`; `MCPWriteAct.hideOwned`; the tool `set_hide_owned` (`MCPWriteTools+HideOwned.swift`) decided on the gathering's WING at edit in the snapshot and again in the act's guard, the arms as A-1168-4 states them; `hide_owned` on `list_books` gathering rows; the four name pins' one exact-name exemption each; R-VX184-2 pinned on the act (`MCPHideOwnedServerTests.everyArmLeavesOwnedSealedAndPrivateAsTheyWere`, and at the act level `MCPBookSettingsActsTests.hideOwnedWritesNoOwnershipSealOrPrivateMark`). G-8: the two tools add no `OperationError` case; every case they can reach is worded in `OpsRefusalTable` (`lockedReading`, `dailyJournalTraitIsConstitutive`, `wrongReadingKind`, `readingNotFound`) and the last three are unreachable on these roads (the fence, the guard's gathering re-resolve and the guards' liveness answer first).

**The implementer's calls the plan did not rule (P-1168-B1-13…; each with the road not taken):**
- **P-1168-B1-13** — the journal act reads the book's order INSIDE its transaction (her door reads it from the sheet's snapshot, and runs her two ops as two writes); the answer's `order` is the order as stored after the act, and on a no-op the order as it reads. Not taken: the order only when the act set it.
- **P-1168-B1-14** — the journal entry's two parts compare-and-set independently, with the extent entry's parts rule: an undo over her trait flip since restores the order alone (it still reads the act's), and its redo then re-applies only the order. Not taken: the order part conditioned on the profile part.
- **P-1168-B1-15** — past its compare-and-set each part runs her guard: a book finished since refuses `lockedReading` and keeps the entry, whichever part would write (P-1168-B1-3's posture); a book un-bound into a gathering since is quiet.
- **P-1168-B1-16** — the journal receipt's detail grows a third value, "on, sorted", and all three plus the hide-owned two are spelled once in a new public `MCPBookSettingDetail` read by both the wire and her receipt line (replacing P-1168-B1-12's two literals in `MCPPaneCopy`). Not taken: a separate receipt field.
- **P-1168-B1-17** — every refused `set_hide_owned` row logs the id the client SENT (`book`), never the resolved wing, so `MCPOwnActivity.hidesTarget` needs no row; a landed row logs `gathering`. Not taken: `rename_tag`'s wing-logged refusal (a resolved id `list_my_activity` would have to hide).
- **P-1168-B1-18** — a readable gathering whose wing is not held at edit hears ONE sentence whatever the client does hold there (nothing, read, suggest, write new, the open book), with the asked sentence appended whenever her ask was raised (AF-6: a reason the client knows — the sentence before it). Not taken: the rung-too-low words where the wing is held below edit.
- **P-1168-B1-19** — a book id: readable, the book sentence; unreadable, the one shape with no ask (a hide-owned act never asks on a book).
- **P-1168-B1-20** — the act's guard re-resolves the gathering and decides its CURRENT wing; a wing lost between the snapshot and the act speaks the wing sentence without the asked sentence (no ask is raised inside a guard); a gathering gone, bound or fenced since is the one shape; a once wing grant at edit is spent there and only by a landed act (pinned).
- **P-1168-B1-21** — catalog scopes: `set_book_journal` book · wing (`onBook`'s); `set_hide_owned` wing only, so only a wing grant at edit lists it (P-2 on the wire: a gathering-grant holder can never land it); called unlisted, its arms answer as above.
- **P-1168-B1-22** — `hide_owned` is a REQUIRED key, true · false · null, never defaulted (a missing key refuses at the call door); `journal` is a required boolean and null refuses as missing.
- **P-1168-B1-23** — `hide_owned` rides `MCPBookFacts.facts` (gatherings only, present only while set; P-1168-B1-6's one home) and is copied into `list_books`' gathering entry; a book row never carries it.
- **P-1168-B1-24** — the hide-owned entry's halves are quiet over her chips since, over a deleted gathering and over one bound into a book since; no half refuses (a gathering has no finished state).
- **P-1168-B1-25** — the two-store arms use the shared world as it stands (Traveler for the journal setting; Studio's gathering for hide-owned) and add no fixture row; hidden-equals-missing for a GATHERING id is pinned in `MCPHideOwnedServerTests` instead (a hidden gathering arm would grow the shared world's hidden half, which the sibling run edits too). The arm `list_notes · the gathering while it hides` answers `{"notes":[]}` in every store — the walk has left that gathering nothing readable by then — so it pins identity, not a hidden owned note.

**The wordings chosen (all PROVISIONAL — her copy pass):** `set_book_journal`: on a readable gathering "“X” is a gathering — it shows the notes its rule matches and holds none of its own, so it has no date-stamped entries: the journal setting is a book's."; the call door "journal is required: true turns the book's date-stamped entries on, false turns them off." · "journal must be true or false.". `set_hide_owned`: on a readable book "“X” is a book — it always shows the notes it holds, so it has no hide-owned setting: that is a gathering's."; the wing arm "“X” shows or hides notes an owned book holds only at edit on its whole wing: a grant on a gathering reaches the notes it shows, so changing this under the gathering's own grant would widen what that grant reaches." (+ " Variorum has asked the author — call again once they answer."); the call door "hide_owned is required: true hides notes an owned book holds, false shows them, null follows the author's default." · "hide_owned must be true, false or null.". The undo label "‹client›'s owned-notes setting". The receipts: "turned date-stamped entries on in “B” and sorted it by date, newest first" · "set “G” to hide notes an owned book holds" · "set “G” to show notes an owned book holds" · "set “G” to treat notes an owned book holds as the app does" · "changed whether “G” shows notes an owned book holds N times". Activity: "changed date-stamped entries in …" (refused "changing date-stamped entries in …"), "changed whether … shows notes an owned book holds" (refused "changing whether … shows notes an owned book holds"). The two tool descriptions in `MCPToolCatalog+BookSettings.swift` and `list_books`' new sentence in `MCPToolCatalog.swift`.

**Found that the plan did not anticipate:** (1) the MCP module's `MCPWireNeutralityTests` refuses any pronoun in a description — the first draft of `set_book_journal`'s said "until she titles them" (now "until they are given a title"). (2) `MCPConnectionEndServerTests.aStopThatLetsGoOfItsHostStillSaysEachConnectionsEnd` failed once (`released == nil`) in a 13-suite concurrent run, then passed alone 7/7 and in the whole-module run; this batch touches no stop or connection code — a timing flake to watch, not this batch's. (3) Her Date-Stamped Entries door runs its two ops as two writes and reads "already sorts by date" from the sheet's snapshot, so a refusal of the second leaves the first landed (the first session's Length & Extent finding, again); the wire's act is one transaction, as A-1168-11 rules. (4) Her `setReadingHideOwned` takes an ARCHIVED gathering, so the wire does too (parity; unpinned beyond her own op's suites).

**The Mac test types for the batch's one stage window** (type names; none run here; unchanged from the first session's twelve — every suite this session added to or touched is among them): `MCPBookSettingsFacesTests` · `MCPWingFacesTests` · `MCPEditParityFacesTests` · `MCPLibraryParityFacesTests` · `TutorialMCPChapterTests` · `MCPDeliberateFacesTests` · `MCPDoorErgonomicsFacesTests` · `MCPAskAndReceiptTests` · `MCPTrailModelTests` · `MCPTrailDoorTests` · `MCPGonePlaceNamesTests` · `MCPWireRefusalSweepTests`.

**The orchestrator's verification of the second session (spot-check, 2026-12-03):** eleven commits `3e100b922`…`bcc9688f5` on the branch and pushed, the tree clean; nothing outside `notes/` changed after `f8cee7178`, the commit the test bundle was built at; the four name-pin edits read line by line — each is exactly one `!= "set_hide_owned"` filter with its reason, nothing else changed in those tests; no file under `Sync/`, custody or the editor seam, and `BookSettingsSheet.swift`, `notes/MCPSpec.md` and `MCPSession` untouched. Sustained as built: P-1168-B1-13…25. The session ended at about 531k tokens. READY sent to `dec3` for the batch's one Mac window (twelve types, tested SHA `f8cee7178`).

**Batch 1's Mac window (2026-12-03, 13:52:42–13:53:30 MST, claim `vx-1168` at dec3's GO; run by the orchestrator):** `xcodebuild test-without-building` over the twelve types on the bundle built at `f8cee7178` — one launch, no restart, exit 65. `Tools/assert-tests-ran` on the bundle and the log: `executed 79 (passed 77, failed 2, expected failures 0) - skipped 0`, `VERDICT: RED`. The two reds are in the batch's own new suite, `MCPBookSettingsFacesTests`, never run before the window:
- `theJournalSettingsReceiptSaysWhenItSortedTheBook` — `MCPReceiptCopy.line` for `.journalSetting` with the detail `MCPBookSettingDetail.journalOnSorted` answers "claude-code made a change · ⌥⌘Z undoes"; the test expects "claude-code turned date-stamped entries on in “Days” and sorted it by date, newest first · ⌥⌘Z undoes".
- `theHideOwnedReceiptSaysWhichWayOrTheDefault` (two issues) — `.hideOwned` with no detail answers "claude-code made a change · ⌥⌘Z undoes" where the test expects "claude-code set “Board” to treat notes an owned book holds as the app does · ⌥⌘Z undoes"; and two `.hideOwned` receipts answer "claude-code made 2 changes · ⌥⌘Z undoes" where the test expects "claude-code changed whether “Board” shows notes an owned book holds 2 times · ⌥⌘Z undoes".
The other eleven types are green, the four name pins with their exemption among them. No instance before or after, no crash report. **Not yet traced:** whether the receipt copy lacks these arms (then her status line would say "made a change" for these acts — a face defect) or the tests build their receipts otherwise than the door does. Session 2a traces it first, fixes the side that is wrong, and its window re-runs the suite. Ledger rows 1–4 stay open on this.

### Batch 2, session 2a — batch 1's receipts, the wing rename, a book's shelf

**Not done in this session (first line, by the protocol):** the session has just started; everything below is NOT-STARTED until its row flips. The shelf family (`list_shelves`, `create_shelf`, `rename_shelf`, `set_shelf_glyph`, `move_shelf`, `delete_shelf`) is session 2b's and is not built here.

**LIVE STATUS** (opus-implementer, session 2a; every count is PENDING until its run lands here):

| Piece | Status |
|---|---|
| 1 — batch 1's two red receipt tests (ledger row 13a): trace, fix, headless proof | DONE (this commit) — the copy fixed and the tests corrected to the bar's budget; `build-for-testing` SUCCEEDED; the Mac run is PENDING (the next stage window) |
| 2 — `rename_wing` (A-1168-5, VX-1061) | NOT-STARTED |
| 3 — `set_book_shelf` and the `shelf_id` / `shelf` read on `list_books` (A-1168-7, VX-1060) | NOT-STARTED |

**Piece 1 — the traced mechanism (written before the fix).** The door emits exactly the receipts the two tests build: `MCPWriteTools+BookSettings` stamps `.journalSetting` with `MCPBookSettingDetail.journalOff` · `journalOnSorted` · `journalOn` from `result.setOrder`, and `MCPWriteTools+HideOwned` stamps `.hideOwned` with `hidesOwned` · `showsOwned`, or NO detail when `hide_owned` is null (the default); two acts on one gathering inside `MCPReceiptRun.window` share one run (`runKey ?? targetID`), so the counted form is real. The receipt copy had every arm (`MCPReceiptCopy.phrase`). The fault is `MCPReceiptCopy.line`'s budget: past `budget` (72 characters, the bar's measured width) a line falls to "made a change" / "made N changes" unless an act has a title-free arm. Measured at the tests' own client and titles: the sorted journal line is 101 characters, the default hide-owned 87, the counted hide-owned 88 — and with an EMPTY title they are 97, 83 and 84, so for any real client name these three shapes could never be said at all (the passing shapes — journal on/off, hide/show — fit only at titles of up to 13 and 7 characters). So both sides were wrong in one way: the copy's sentences overflow the bar (a face defect: her status line said "made a change" for every sorted journal setting, every hide-owned reset to the default and every counted hide-owned run), and the tests asserted lines the budget forbids. The same class as VX-943's 73-character unlink (`MCPDoorErgonomicsFacesTests`).

**Piece 1 — the fix.** (1) `MCPReceiptCopy.phrase`: hide-owned in her registry verb's words ("Show or Hide Owned Notes"), short enough to fit at an everyday name — "set “G” to hide owned notes" · "set “G” to show owned notes" · "set “G” to the default for owned notes" · "set the owned notes of “G” N times"; the sorted journal sentence kept whole (the trail's details popover reads it through `actPhrase`, which has no budget). (2) A title-free arm for a run of ONE book-setting act (`titleFreeBookSettingPhrase`, VX-979's precedent): past the budget the titles go — "a note", "a book", "a gathering" — and the act stays, never the count fallback; a run mixing acts keeps the count fallback. One `if` added to `line()`'s ladder after the version arm; no existing arm changed. (3) The two tests corrected to these lines, and a new pin `aBookSettingTooLongForTheBarKeepsWhatItDidWithoutTheTitles` over every receipt shape the wire emits for the five acts (each detail value and nil, one and counted, at a 400-character title), the exact boundary (a title of 10 keeps the default's titled form at 72; 11 takes the title-free twin) and the mixed run. RED ON OLD by mechanism: every 400-character arm answered "claude-code made a change" or "made 2 changes".

**Piece 1 — the headless proof, line by line** (`String.count` here counts the same as Python's `len` on these strings — no combining marks; client "claude-code", tail " · ⌥⌘Z undoes"): sorted journal at "Days" → titled 101 > 72 → title-free "claude-code turned date-stamped entries on, newest first · ⌥⌘Z undoes" = 69 ✓; `actPhrase` = the titled sentence (no budget) ✓; journal on+off on "Days" → counted "changed date-stamped entries in “Days” 2 times" = 71 ✓ (unchanged); hide "set “Board” to hide owned notes" = 56 ✓, show 56 ✓, default "set “Board” to the default for owned notes" = 67 ✓, counted "set the owned notes of “Board” 2 times" = 63 ✓. At a 400-character title every titled line overflows and the title-free twins measure: word target 64 (1,000,000 words: 68), cleared 53, counted 57; extent 55 / 63; pin 48 / 49; unpin 50 / 51; journal sorted 69, on 65, off 66, counted 70; hide 60, show 60, default 71, counted 67 — all ≤ 72 ✓. Boundary: "claude-code set “aaaaaaaaaa” to the default for owned notes · ⌥⌘Z undoes" = 72 ✓; at 11 a's = 73 → the twin, 71 ✓. Mixed bookExtent + journalSetting: two parts, over budget, `run.count == 2`, the arm's `allSatisfy` fails → "made 2 changes" ✓. The other tests in the suite read unchanged arms. `xcodebuild build-for-testing` at this commit's tree: `** TEST BUILD SUCCEEDED **` (DerivedData/vx1168-b2). The suite's Mac run: PENDING (the next stage window).

## 11. Sitting records

**The kickoff sitting, 2026-12-03.** Four questions by the question tool; her answers are §2, verbatim. Said to her beside them: the batching (four batches, a fresh Opus implementer each), the one use-shaped round at the end, and that no rider was found unowned.
