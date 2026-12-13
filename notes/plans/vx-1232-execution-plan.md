# VX-1232 — Lanes and tags polish, round 2: what her look found

**STATUS: OPEN 2026-12-13 — /architect-phase, an overnight run at her word (she is away); Fable orchestrates, Opus implements and cold-reviews; the stage coordinator is dec11.** Worktree `~/dev/variorum-vx-1232`, branch `vx-1232-lanes-tags-polish-2`, the Pro. Wave 2, beside the tag fold (VX-1186), Takes & Compare (VX-1170) and Wings (VX-1086).

## FOR A LATER READER

*(Written at the closeout from the settled facts. Until then LIVE STATUS, below, is the state.)*

## KICKOFF — her message (pasted 2026-12-13 into the `vx-1232` window; verbatim)

> /architect-phase VX-1232
>
> Lanes and tags polish, round 2: what my look found. The members are VX-1232's sub-issues; skip the Done and Canceled ones. Read first: `notes/plans/vx-1233-dec-5-sitting.md`, its FOR A LATER READER and THE LOOK (my words on each item); `notes/plans/vx-1260-what-the-gate-sees.md`, the lane "+" flash's trace; `notes/plans/vx-1151-execution-plan.md`, its FOR A LATER READER and "H-3 — the flash, re-traced"; SurfaceContracts' sections for the Bookcase and books.
>
> First, the bug I meet about two presses in five. **VX-1258:** a lane's "+" flashes the notes below the new note. It is traced: the insert rebuilds the rows under the new note and they draw blank for 50 to 110 ms. Its test fails reliably when pressed repeatedly and is marked as a known issue against it; the fix removes that mark, and a gate line says so. Then the rest, the Mediums before the Lows. VX-1276 is a sweep of every drag in the app: on another effort's surface (the Takes and Compare boards, the Library, the sidebar, Settings ▸ Wings) a bad drag is written down for that effort, not edited here.
>
> Not yours: VX-1277, VX-1294 and VX-1295 moved to the tag-delete build (VX-1323). Leave tag deletion, Delete Unused Tags and their words as they are.
>
> The fence. You own the lanes' and gatherings' faces, book pages, Gathering Settings, New Gathering and the inline tag field. The tag fold (VX-1186) owns `Sync/`, `Domain/RuleGrammar` and the queries that read a rule's or a lane's tags: where a fix of yours needs a change there, bring it to dec11 before touching it. Wings (VX-1086) owns the Library, the sidebar and Settings ▸ Wings; Takes & Compare (VX-1170) owns its boards and the editor seam.
>
> This is an overnight run and I am away: do not wait for me. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. No kickoff sitting is needed: each item carries my words. The stage coordinator is dec11, a session on this Mac: announce yourself to it and take every stage act and your merge through it. What needs me is held and bundled for the morning while the rest continues; what I should try with my own hands goes onto VX-1286.

**What binds, read from it:** VX-1258 first, and its fix removes the known-issue mark with a gate line saying so. Then the Mediums before the Lows. No kickoff sitting; her words on each item are in `notes/plans/vx-1233-dec-5-sitting.md` (THE LOOK and the SITTING RECORD) and on the tickets. Nothing waits for her: what only she can give is HELD in HER BUNDLE below, and what she should try with her hands goes onto VX-1286. Every stage act and the merge go through dec11.

## THE ROSTER (the Linear sub-issue listing of VX-1232, read 2026-12-13 at kickoff; re-listed before the ladder)

Seventeen sub-issues; VX-1221 is Canceled (R-1233-19) and is skipped. Sixteen members.

| Ticket | Priority · kind | What it is · her words or the ruling | Batch |
|---|---|---|---|
| VX-1258 | High · Bug | A lane's "+" flashes the notes below the new note. "when i hit new note, the whole page briefly flashed like all the content disappeared (but only the content BELOW the note, not the content above, and the screen didn't move)." Traced (F-1260-1). | 1 |
| VX-1229 | Low · Debt, Suspected | Expanding a note mid-Outline re-mounts every row below it — the same re-key seen from an expand; "measure first". | 1 (rides: one mechanism) |
| VX-1270 | Medium · Improvement | "there's also a stutter when i drag the note back and forth, it takes a second for it to slot into its new home. we should try to improve that." Not traced. | 2 |
| VX-1228 | Medium · Improvement | A chapter heading's drop line. "bit weird, it shoudl show the line where it inserts" (R-1233-13: the lanes' rule, R-1151-12, carried to chapters). | 2 |
| VX-1230 | Low · Improvement | A laned List takes no drop among a lane's rows. R-1233-8: "i'd say that the list should accept the drop among a lane's notes, but it's fine for it to be sorted in whatever way that the gathering says." | 2 (rides: the same drag code, the same class — R-1233-18) |
| VX-1274 | Medium · Bug | Gathering Settings ▸ Lanes: "the drag is awkward, doesn't have the line showing where it'll drop. we should never have a bad drag mechanic in this app!!" | 3 |
| VX-1275 | Medium · Improvement | New Gathering: "if you choose a lot of tags, the sentence goes off the side, and if it's in the order you picked, it might as well let you re-arrange it." | 3 |
| VX-1225 | Medium · Bug | The inline tag field's match list draws under the page. "that looks like a bug - ican't see the tag fill in options." Debug-only, traced (`notes/plans/vx-1233/inv-vx-1225.md`). | 3 |
| VX-1276 | Medium · Improvement | The sweep: every drag in the app shows where it will drop (R-1233-18). On another effort's surface a bad drag is written down for that effort, not edited. | 4 |
| VX-1271 | Low · Improvement | A lane's menu opens from its title only; the empty room under an empty lane carries none and keeps its drop (R-1233-12). | 5 |
| VX-1269 | Low · Improvement, Wording | "as collected" renamed for what it is (R-1233-10): "let's ticket changing that to 'created date' or whatever it actually is, because as collected doesn't mean anything." | 5 |
| VX-1272 | Low · Improvement | The first note in an empty book moves the page a little as the "no notes yet" line leaves. "I don't think that's necessarily a huge issue ethough." | 5 |
| VX-1273 | Low · Improvement | "also this gap between walk chapter and the top is excessively tall" — the same band stands above a gathering's first lane. | 5 |
| VX-1185 | Low · Bug | Settings rings drawn in the system accent show macOS blue instead of the voice's accent. | 5 |
| VX-1196 | Low · Bug | `TagsViewModel` and `ReadingsViewModel` can still show a raw "Operation failed: …". | 5 |
| VX-1231 | Low · Debt | `GatheringMint.swift`'s comments carry an earlier run's review ids (comment-only). | 5 (after dec11's word on the file — A-1232-7) |
| VX-1183 | Low · Bug | A lane's "+" can grey where a note could still land: the planner's wider false greys. The ticket's own next step is "a short design memo …, then her call". | 6 (the memo only — A-1232-4) |

## THE BATCHES (acceptance units, strictly sequential; a fresh `opus-implementer` each; evidence named before the first spawn)

| # | Unit (one surface) | Members | The evidence that closes it |
|---|---|---|---|
| 1 | The Outline column's row identity | VX-1258 · VX-1229 | The flash guard with its known-issue mark gone: red on the old product tree pressed repeatedly, zero blank frames on the fixed tree over 45 presses in the normal host and 15 in the active host. VX-1229's mount count, red-on-old. The class table (every act that re-makes rows). The orchestrator's live look on the Debug app: a frame-stepped recording of a lane's "+", old against new. |
| 2 | The book page's and the List's note drags | VX-1270 · VX-1228 · VX-1230 | VX-1270 measured first (where the second goes), then its before and after on the Debug app; the chapter line's frame pin, red-on-old; List's drop through the one move road; the orchestrator's live drag walk of all three (a hosted test cannot drive a drop). |
| 3 | The gathering's sheets and the inline tag field | VX-1274 · VX-1275 · VX-1225 | The lanes' reorder by drag with a lit line in Gathering Settings and in New Gathering, walked live; the many-tags sheet at four and at eight tags, captured; the match list's pin (a point inside the list's lower rows is the list's), red-on-old in the Debug host; walked in a note's header and on a book card. |
| 4 | The drag sweep | VX-1276 | The inventory (every drag and drop in the Mac app, by file), each walked live and marked GOOD or named; each bad one on this run's surfaces fixed with its walk, each on another effort's surface written down for that effort and carried by dec11. |
| 5 | The small ones | VX-1271 · VX-1269 · VX-1272 · VX-1273 · VX-1185 · VX-1196 · VX-1231 | A pin per bug-class member, red-on-old; the wording sweeps green; the orchestrator's look at each face, both voices. |
| 6 | The lane door's steering — a design memo for her | VX-1183 | The memo in `notes/plans/vx-1232/memo-lane-door-steering.md`: the behaviour whole, the two kinds with worked examples, the options and their costs, a recommendation. No planner code. |

**Sizing, said plainly (`notes/PhaseSizingGuidance.md`):** none of the six is phase-sized; they are one theme (the lanes' and books' faces). Batches 3 and 5 each carry more than one small face, as VX-1151's batches 3 to 5 did; a session that finds a second real unit in its way hands back with a record.

## THE CAST

The orchestrator is Fable (this session, `vx-1232`). Implementers: `opus-implementer` (Opus, xhigh), one at a time, a fresh one per batch. The ladder: a fresh `opus-reviewer` per round, `notes/REVIEW_PROMPT.md` verbatim, hard cap five rounds. No Fable review is asked (CLAUDE.md's standing cast, R-1233-30). No diff here touches `Sync/`, custody, a schema or the editor seam; if one would, the batch stops and returns first.

## PREFLIGHT (2026-12-13; said plainly where it was partial)

Read in full: CLAUDE.md and its loaded canon; her kickoff; the wave's handoff `notes/handoffs/vx-1321-handoff.md`; `notes/plans/vx-1233-dec-5-sitting.md` — FOR A LATER READER, the whole SITTING RECORD, THE LOOK and its findings; `notes/plans/vx-1260-what-the-gate-sees.md` — FOR A LATER READER, FINDINGS, its traps; `notes/plans/vx-1260/unit-5-known-issues.md` — THE FLASH GUARD (the reading, the instrument, the mechanism, the pin); `notes/plans/vx-1151-execution-plan.md` — FOR A LATER READER, §5, "H-3 — the flash, re-traced", the round-1 window and AR-H3; `notes/plans/vx-1233/inv-vx-1225.md` (the answer); SurfaceContracts, "The Bookcase and books", whole; `notes/SessionResiliencyProtocol.md`; `notes/PhaseSizingGuidance.md`; `notes/REVIEW_PROMPT.md`; `notes/KnownFlakes.md`; the stage-coordinator skill; the master plan's in-flight table and latest closeout; every member ticket's text and VX-1258's and VX-1225's comments; QUESTIONS #294 with its addenda.

Partial: `notes/QUESTIONS.md` is read by entry, not whole (#294 and its addenda; #293, #295 and #296 by their headers) — it is past a megabyte. `notes/TICKETS.md` is read for the roster and the wave, not line by line. `notes/plans/workflow-transition-2026-10-06.md` is not re-read; CLAUDE.md's "Tracker & parallel work" carries its binding rules. `notes/OperationContracts.md` is read by whichever batch calls an operation (batch 2's `moveNoteToLane`, batch 3's gathering mint), named in that brief.

## BINDING PRINCIPLES — the 13b constitution, P-1…P-9 (copied byte-verbatim from the `/architect-phase` skill; binding in every batch, with the skill's applying notes after it)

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

**Applying the constitution — precisions proven in 13b's build record (added 2026-07-22 at the author's EOL-directive review; the P-1…P-9 block above stays byte-verbatim — these bind the same way, as application notes)**

- **P-1's scope is the ROUTED vocabulary, grown incrementally.** The
  registry covers acts routed through shared doors (menu bar, bottom
  bars, take-card context menus, shortcuts, the ⌘K palette);
  surface-local doors that already work are NOT retro-declared
  wholesale — the registry grows to cover them as work touches them
  (the 1b scope call, reviewer-sustained). Acts whose ONLY doors are
  inline on cards/rows declare the `.surface` door case rather than
  mis-filing under `.contextMenu` (the 3D precedent).
- **P-3 keeps TWO deliberate surface kinds.** The FULL-DOCUMENT editor
  (`EditorTextView` + `BlockRangeIndex` + crystallization/reconciler —
  the app's riskiest, best-tested identity machinery, AppSpec §15 risk
  1) is never absorbed into the pane surface; the PANE surface
  (`PaneSurface`) is the one component every pane composes. Both kinds
  consult the ONE authority (`PaneTextAuthority`) and the ONE per-post
  autosave coordinator (`AppSession.autosave(forPost:)`). Any liveness
  extension (cross-post editing, canvas cards) extends the authority's
  one-live-ring contract ON the authority — never a second liveness
  mechanism beside it.
- **Layer placement:** storage-coupled code lives feature-side, never
  in the shared `Registry/`/`Surface/` layers; the storage owner keeps
  its plumbing — cross-seam moves route bytes through a few NAMED
  internal primitives on the owner rather than exposing storage
  internals (the 3C seam). Parity refactors keep every pre-move name
  as computed forwards/typealiases so every existing pin compiles and
  passes UNMODIFIED — zero test edits is the parity proof (the 3C
  pattern).
- **The overlay/sink delivery law (the starved-host and N14 classes,
  each ended in 13b only after recurring adjacent):** every
  equality-gated sink delivers its stored state AT WIRE TIME — wiring
  is the delivery — and overlay geometry refreshes trigger on EVERY
  input axis (storage edits, width reflows, AND the first post-layout
  display pass); state computed before layout exists is garbage that
  equality gates then freeze. The closing form for any recurrence of a
  fixed class is the sweep table: instance × host/path, each cell
  FIXED-with-named-pin or provably SAFE with the mechanism stated.

## ARCHITECT'S RULINGS (repo-first; A-1232-n)

- **A-1232-1 — the batches and their order** are the table above. Her order is kept (the flash; the Mediums; the Lows) with two riders said plainly: VX-1229 rides batch 1 because it is the same re-key seen from an expand, and its measurement is what tells whether the fix removes it; VX-1230 rides batch 2 because it is the same drag class on the same code (R-1233-18 names it with VX-1228) and the sweep that follows would otherwise knowingly leave a ruled bad drag standing.
- **A-1232-2 — VX-1258's fix is a row identity that an insert does not change: every Outline row a direct child of the column, keyed by its own id** (the flatter column VX-1151 built as `ebc577e19` and reverted as P-1151-R1-4; kept as `notes/plans/vx-1151/vx-1148-revert-flattening.patch`, which re-applies it when reversed). The grounds: P-1151-R1-4 reverted it only because its pin was green on both sides, and F-1260-1 has since made that pin red on the shipped tree (17 of 45 presses) by the mechanism the revert's own record predicted; a row whose state survives the insert also keeps everything else it holds (its measured height, a title's hover, an open tag field), and it is the one candidate that removes VX-1229's re-mount with it. Not chosen: a re-made row that starts near (it leaves the re-make, and so VX-1229, in place); a second identity scheme beside the segments (two mechanisms for one fact). **The implementer returns before building if** the re-based column cannot keep VX-1146's rooms, R1-F8's single build of the rows, H-2's pre-mount or the tag field's lift; if `BookOutlineCostTests` or a landing pin reds for a reason the flattening causes; or if the guard still shows a blank frame with it.
- **A-1232-3 — every hosted leg runs prebuilt products.** An implementer builds the fixed tree headless into `App/Variorum/DerivedData/vx1232-b<N>` and, for the reds, a second tree with the product fix reverted and the pins kept into `DerivedData/vx1232-b<N>-old` (a throwaway worktree-local copy made by the recipe in the traps, never a history edit); a window then only runs `test-without-building`. The window's legs, their type lists, knobs, predicted totals and predicted readings are written in the batch record before READY (the WINDOW PLAN).
- **A-1232-4 — VX-1183 ends this run as a design memo for her.** Its ticket's own next step is a memo and then her call ("whether a double-negated earlier lane becomes a need the planner takes"; whether a lane's "+" should ever add a tag the rules only name under a NOT). Changing how a door steers is product behaviour, hers. The memo is this run's deliverable for it (the S4-16 condition); the planner's code is read, never edited.
- **A-1232-5 — where her words leave an amount or a wording open, the batch builds the most defensible reading, marks it PROVISIONAL (`P-1232-B<n>-<k>`) with the alternatives beside it, and the item goes onto VX-1286** for her hands: VX-1273's gap (an amount), VX-1269's name (her words: "'created date' or whatever it actually is"), VX-1275's shape, VX-1230's lit target.
- **A-1232-6 — riders: none taken.** CLAUDE.md's kickoff offer of riders is made to her at a sitting; this run has none and her message fixes the roster. The open Low and Medium Books-area tickets outside it are listed in the handoff as not taken.
- **A-1232-7 — three files sit on a neighbour's ground and are asked of dec11 before a line changes:** `Features/Takes/PostDetailView.swift` (VX-1225's one modifier order on the note's masthead; Takes & Compare's folder, and VX-1293's find bar may be in the same file); `Sources/VariorumCore/Domain/GatheringMint.swift` (VX-1231's comment-only edits; the fold reads a rule's tags there); `notes/KnownFlakes.md`'s sentence naming VX-1258 and VX-1293 together (each fix owes half of it). The tag colour selector is not changed by this run.
  - **Answered through dec11 (2026-12-13):** Takes & Compare — land VX-1225 here, in both places (`PostDetailView.swift`'s masthead `.zIndex(1)` hunk and `Features/Tags/MastheadTagCluster.swift`'s field probe line); no member of its plan touches either spot and its implementers leave that hunk alone. `notes/KnownFlakes.md`: its fix removes only VX-1293's half of the sentence, this run's removes VX-1258's; the second merger keeps both edits. `GatheringMint.swift`: the tag fold answers that VX-1231 is done here, comments only — the fold does not plan to edit that file; it reaches the planner through `Queries/GatheringMintQueries.swift`, which is the fold's and is never touched by this run.
  - **Asked of this run by Wings, answered (2026-12-13):** Wings extracts the colour popover out of `Features/Settings/TagColorDoor.swift` (the selector's brain `TagColorSelector.swift` byte-unchanged) and edits two wing comparisons in `Operations/Operations+Intake.swift`. This run edits none of the three files: VX-1185's sweep leaves both colour files alone (a blue ring found inside the popover is a note for Wings), and no member touches `Operations/`.
- **A-1232-8 — the plan file is the orchestrator's; a batch's record is its implementer's** (`notes/plans/vx-1232/batch-<N>-<slug>.md`). An implementer never edits this file, the master plan, `notes/QUESTIONS.md`, `notes/TICKETS.md`, `notes/AppSpecRecord.md`, canon or Linear; what it would say there goes under FOR THE ORCHESTRATOR in its record.
- **A-1232-9 — the live look: the batch's implementer drives and records, the orchestrator reads the raw captures and judges.** Five batches each owe a look on the Debug app, and driving a pointer is typing, not judging. Inside the window's second part the orchestrator resumes the batch's implementer (or, where that session is past its context line, a fresh `opus-implementer` briefed only by the record's walk checklist) to drive the dev-store Debug app by THE LOOK's rules below and save raw captures; the orchestrator then extracts the frames itself and reads them with its own eyes against the checklist — the verdict is the orchestrator's, never the driver's sentence. A look the captures cannot settle is repeated or driven by the orchestrator's own hands.

## Review foci (written at plan time, before any implementation; each is a mandatory check for the cold reviewer)

1. **The flash guard.** Is the known-issue wrapper wholly gone, the plain claim back, and the guard still unable to pass vacuously (its non-vacuity lines kept; samples taken; the rows it reads on the page)? Does anything else still admit a blank frame?
2. **Row identity.** After the fix, does any act still re-make rows that were already on the page — a mint from every door, an expand, a collapse, expand all and collapse all, a lane move, the tags switch, the order dial, a pin, a note arriving by sync? Is each cell of the batch's class table backed by a pin or a stated mechanism?
3. **P3 and P1.** Exactly one live editor; far rows still placeholders; nothing whose cost grows with the rows below an act (`BookOutlineCostTests`).
4. **Landings.** Every landing pin's mechanism unchanged — an anchor on every row whether realized or not, `scrollTo(id:)` reaching it — and R-1151-13's least move holding for every new-note door.
5. **Every drag built or changed** lights only where the drop would act (the false-offer rule), shows where the thing will land, and lands it there; each has its menu or keyboard twin; a rendered door acts or refuses in real words (P-2).
6. **List's drop among a lane's rows** goes through the one move road (`moveNoteToLane`): the tag-removal ask, the receipt and the single ⌥⌘Z entry are the page's own.
7. **The fence.** No line under `Sources/VariorumCore/Sync/`, `Domain/RuleGrammar`, a query that reads a rule's or a lane's tags, the Library, the sidebar, Settings ▸ Wings, the Takes and Compare boards or the editor seam — except the lines A-1232-7 names, each with dec11's recorded answer.
8. **Words.** Sentence case; no retired phrase (`DeadVocabularyTests` and the wording sweeps); "as collected" gone from every place it spoke (the dial, the saved-order receipt, the canon line); tag deletion's and Delete Unused Tags' words untouched.
9. **P-8.** Tokens only (VX-1185's rings in the voice's accent through the token layer, no literal colour); every chrome `fixedSize` with a line policy.
10. **Canon.** SurfaceContracts' lines changed in place, one pointer each, for what this run changes (the room's menu, the order's name, List's drop, the chapter line, New Gathering's lane order); nothing dated in a loaded file.
11. **Comments** in every touched file follow CLAUDE.md's comment rule; a comment the diff falsifies is corrected in place.

## THE FENCE WITH THE WAVE'S OTHER EFFORTS

This run owns the lanes' and gatherings' faces, book pages (`Features/BookView/`), Gathering Settings (`BookSettingsSheet.swift`), New Gathering (`Features/Readings/MintGatheringSheet.swift`) and the inline tag field (`Core/Views/TagInlineField.swift` and its hosts' z-order). The tag fold (VX-1186) owns `Sources/VariorumCore/Sync/`, the tag schema, `Domain/RuleGrammar` and the queries that read a rule's or a lane's tags. Wings (VX-1086) owns the Library, the sidebar, the toolbar's wing label, search across wings, ⌘K's row and Settings ▸ Wings, and reuses the tag colour selector. Takes & Compare (VX-1170) owns the Takes and Compare boards and the editor seam. The tag-delete build (VX-1323) owns `deleteTag`, the unused sweep and their words. Before a batch's first commit the orchestrator checks its file list against every open wave branch (`git diff --name-only origin/main...origin/<branch>`).

## ENVIRONMENT TRAPS (binding; every batch brief carries this section — an implementer reads it here)

- Work ONLY in `~/dev/variorum-vx-1232` on branch `vx-1232-lanes-tags-polish-2`. Never touch `~/dev/variorum` (main's checkout; READ `notes/TICKETS.md` and the kept evidence folders there, nothing else) or another effort's worktree (`~/dev/variorum-vx-1186`, `-vx-1170`, `-vx-1086`, `-vm-271`). Other sessions build on this Mac at the same time.
- Instance checks: `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`, discriminated by PATH (the test host matches mid-run). Never quit or kill a real-store instance. No Release build, nothing into `/Applications`. Never put the literal path of the installed app's executable folder in a command line — write it with a bracket, `/Applications/[V]ariorum.app/Contents/MacOS`. `mcp__variorum__*` tools reach her REAL app and are never called.
- Headless work needs no stage and runs freely: `swift build` / `swift test` on the package (a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`), and `xcodebuild build` / `build-for-testing` from `App/Variorum/` (scheme `Variorum`, destination `platform=macOS`, configuration exactly `Debug`; `-derivedDataPath DerivedData/vx1232-b<N>` — gitignored, one per batch, plus `-old` for the reverted tree). NEVER add a custom build configuration.
- **EVERY `xcodebuild test` / `test-without-building` run and anything on screen needs a HELD stage claim, and the claim comes only through the orchestrator** (dec11 coordinates; claim name `vx-1232`). An implementer never claims the stage, never messages dec11 or any other session, and never runs a hosted test until the orchestrator's message carries the GO with the exact claim line. It writes its WINDOW PLAN, commits, pushes, and ends its turn with the word READY; the orchestrator resumes it inside the window. After the window's last leg it runs `Tools/stage release --who vx-1232` and reports the result lines.
- **The result line of every hosted run quotes the run's own line** ("Test run with N tests in M suites passed|failed after … with K issues (including J known issues)"), names EVERY failing test, and adds: zero instances by path, the count of new `~/Library/Logs/DiagnosticReports/Variorum-*.ips`, and `pgrep -fl "Problem Reporter"`.
- Hosted tests: suite-level `-only-testing` with TYPE names (never file names — a wrong name runs 0 tests silently; a nested suite is named by its PARENT), the list a zsh ARRAY; every run through `Tools/assert-tests-ran` with a fresh result bundle (`Tools/assert-tests-ran --help` prints the invocation convention); read the `skipped:` lines; "Executed 0" is no verdict; "Restarting after unexpected exit" means a missing verdict; Swift Testing's count includes skipped tests. zsh `pipestatus` for piped exits. A knob reaches the test host as `TEST_RUNNER_<NAME>=…` in front of `xcodebuild` (the prefix is removed in the host). A leg that runs with the test app in front goes through `Tools/active-host` (its header is the manual).
- **The red tree (A-1232-3).** Commit the fix and the pins first. Then make the old tree WITHOUT touching history or the index: `git worktree add --detach ../variorum-vx-1232-b<N>-old HEAD`, and in THAT throwaway checkout reverse only the product fix (`git show <fix-sha> -- <product files> | git apply -R`, never the test files), build it into its own `DerivedData/vx1232-b<N>-old`, and name it in the record before the window. Remove the throwaway worktree after the window (`git worktree remove --force`). Never `git checkout <commit> -- <file>` in the effort's worktree; a file-level restore there is `git restore --staged --worktree <file>` and is verified by an empty `git diff`.
- Waiting: synchronous foreground waits only. Start a long run in its own session (perl `POSIX::setsid`) and poll its log in separate short calls, each well under three minutes (`grep -q '<EXIT LINE>' <log> && break; sleep 5`); never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on; never end your turn waiting on a run. A build or test is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- Throwaway probes live ONLY under the ignored `App/Variorum/VariorumTests/scratchpad/` (every file under `VariorumTests/` compiles into the hosted target), are named `ZZ…`, are deleted before the batch's final build, and their source is kept as text under `notes/plans/vx-1232/probes/` when they produced evidence. Walk captures go in a gitignored `*-screens` folder, never a tracked path.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commit, never bypassed); the batch record's LIVE STATUS from the FIRST commit, flipped in the same commit as each piece; every unverified claim marked PENDING. Never `git add -A`; add by path and commit by path (`git commit <paths> -m …`). Never rewrite pushed history. No attribution trailer on any commit.
- Commit messages say `Part of VX-<member>` and state the traced mechanism and the pin. The repo is PUBLIC: every commit message and note is public copy — no personal identifiers, no absolute home paths (write `~/…`), no session scratch paths in tracked files.
- A fix needs a self-traced concrete mechanism; every bug-class fix lands with a red-on-old pin verified against the old tree; a pin green on both sides exposes the finding as hollow — record it, do not fix it. Ambiguity that does not gate the core: build the most spec-defensible option, mark it PROVISIONAL (`P-1232-B<n>-<k>`) with the alternatives beside it. Ambiguity that gates the core, or a design fork the brief reserves: STOP and return.
- **STOP-AND-RETURN (say what and why in the batch record, commit, push, end your turn, before writing the line):** any line under `Sources/VariorumCore/Sync/`, `Sources/VariorumCore/Domain/RuleGrammar*`, a query that reads a rule's or a lane's tags, a schema or migration, `Package.swift` or a dependency; the editor seam (`Surface/PaneSurface.swift`, `Features/Editor/EditorTextView.swift`, `Shared/EditorBrain/BlockRangeIndex.swift`); the Takes and Compare boards; the Library, the sidebar, Settings ▸ Wings; tag deletion, Delete Unused Tags and their words; the tag colour selector (`Features/Settings/TagColorDoor.swift`, `TagColorSelector.swift`); any file under `Sources/VariorumCore/Operations/`; `Queries/GatheringMintQueries.swift`; canon, a skill file or CLAUDE.md. The three files of A-1232-7 are touched only where the brief says dec11's answer is in.
- Comments in code follow CLAUDE.md's comment rule: what is true now and why, at most one pointer; no dates, no her-words, no ladder, round or batch ids, no status words, no tombstones. Test oracle explanations and measured TextKit/AppKit/SwiftUI mechanism notes are kept.
- Every drag a batch builds or touches follows her rule (R-1233-18): a line or a lit target shows exactly where the thing will land, the ghost reads cleanly, and the drop lands there. A hosted test cannot drive `dropDestination`; the evidence is a live walk, which the orchestrator makes.
- New user-facing words are sentence case, never capitals for emphasis, and a window that runs over them adds `DeadVocabularyTests`, `VocabularySweepTests`, `CommitVocabularyTests`, `StatusSeamVocabularyTests`, `SnippetsVocabularyTests`, `CopyRegisterPinTests` and `Phase13pCopySweepTests`.
- No subagents, except at most one Sonnet subagent (`model: "sonnet"`), read-only, for an EXTERNAL fact. Repo reading is never delegated.
- Watch your context: past about 400k tokens, commit, write what remains in the record's LIVE STATUS, and return.

**The WINDOW PLAN an implementer leaves in its batch record before READY:** (1) the built trees' SHAs and DerivedData paths, fixed and old; (2) each leg — the TYPE-name array, the knobs, normal host or `Tools/active-host`, the expected totals, and the predicted reading named before it runs; (3) for each old-tree leg, exactly what is reversed, what is predicted RED and what stays green; (4) minutes per leg, honestly; (5) whether a leg wants a QUIET machine.

## STAGE & COORDINATION

dec11 holds the stage between grants. REQUEST early (what, minutes, claim `vx-1232`); READY when built and able to start now; GO only from dec11 with the exact claim line; RELEASE, then one result line quoting the run's own line with the executed count against the suites named and any new `.ips` or Problem Reporter window. Walks on the Debug app serialize with Wings' walks. The whole-Mac merge gate runs under `Tools/active-host`. The merge is asked of dec11 with the tip, after `origin/main` is merged in.

## THE LOOK — how a batch's live evidence is gathered (A-1232-9; binding on whoever drives)

- Only inside a window the orchestrator opened: the GO's claim line held under `vx-1232`. Read `Tools/WalkKit/README.md` first — "Build the helpers", "The osascript recipe", "Pitfalls met", the VisualWalk section and the drag-walk facts (17y B2, VX-179) — and check the terminal host's grants before any act (Accessibility and Screen Recording; if either is false the look is HELD, never worked around).
- The app is the batch's own built product (`App/Variorum/DerivedData/vx1232-b<N>/Build/Products/Debug/Variorum.app`; for a before-and-after, the `-old` tree's too, one at a time), on the DEV store (`io.lduarte.Variorum.debug`). It stays signed out; Resume Sync is never pressed; no Castle or posture change; a What's New sheet is dismissed if it shows. Zero instances by path before the launch and after the quit; the quit is the quit Apple Event to YOUR pid, never a kill by name; `Tools/WalkKit/guard.sh --author` before every act (her app running or her hands at the machine stops the look — final, never retried around). Never an `mcp__variorum__*` call.
- The pointer is `cliclick` (`c:`, `dd:` `dm:` `du:`, `w:`); every key goes through `Tools/WalkKit/keys.sh`. A drag is driven in small steps with waits, and captured WHILE held over each target (the lit line is the evidence), then dropped and captured again.
- Dev-store content is the agents' to dress: make whatever gatherings, lanes, chapters and notes the checklist needs through the app's own doors, and say in the record what was made.
- Captures go ONLY under the ignored `App/Variorum/DerivedData/vx1232-b<N>-screens/`: stills by `walk-cap`; motion by a screen recording of the window's rect (`screencapture -v -R…`, or the VisualWalk recorder), raw and uncut. Name each file for its checklist row. Run `words-guard` before any capture that could include Settings. Nothing from that folder is ever added to git.
- The driver's report is a table: checklist row · the file(s) · what was done · nothing about whether it "passed". The orchestrator reads the files.

## LIVE STATUS (the orchestrator flips rows; an implementer flips its own batch record's lines in its own commits)

| # | Item | State |
|---|---|---|
| 0 | Kickoff: worktree, branch, the in-flight row on main (`9d466004e`), VX-1232 In Progress, announced to dec11, this plan | DONE 2026-12-13 |
| 1 | Batch 1 — the Outline column's row identity (VX-1258 · VX-1229) | IN PROGRESS — the implementer started 2026-12-13 03:08; REQUEST 1 with dec11 (tests about 25 min, a SEAM, the orchestrator's look 15–20 min; QUIET asked for the guard legs) |
| 2 | Batch 2 — the page's and the List's note drags (VX-1270 · VX-1228 · VX-1230) | NOT STARTED — brief written at the seam |
| 3 | Batch 3 — the gathering's sheets and the inline tag field (VX-1274 · VX-1275 · VX-1225) | NOT STARTED — brief written at the seam; A-1232-7's PostDetailView ask ANSWERED (land it here) |
| 4 | Batch 4 — the drag sweep (VX-1276) | NOT STARTED |
| 5 | Batch 5 — the small ones (VX-1271 · VX-1269 · VX-1272 · VX-1273 · VX-1185 · VX-1196 · VX-1231) | NOT STARTED — A-1232-7's GatheringMint ask ANSWERED (VX-1231 is done here, comments only) |
| 6 | Batch 6 — the lane door's steering memo (VX-1183) | NOT STARTED |
| 7 | The ladder (REVIEW_PROMPT verbatim, a fresh `opus-reviewer` per round) | NOT STARTED |
| 8 | The final comment pass and the closeout docs | NOT STARTED |
| 9 | The merge gate and the merge ask | NOT STARTED |

## TICKETS FILED BY THIS RUN (triaged at the closeout; listed in the handoff)

*(none yet)*

## HER BUNDLE (held for her; each built to the stated default and flipped at her word)

*(nothing yet)*

## BATCH BRIEFS AND RECORDS

### BATCH 1 BRIEF — the Outline column's row identity (VX-1258 · VX-1229)

**You are the batch's implementer.** One acceptance unit: a book's Outline column keeps every row's identity when a row is inserted, expanded or collapsed above it, so a lane's "+" never blanks the notes below the new note.

**Required reading, in this order:** CLAUDE.md and its loaded canon · this plan: KICKOFF, THE ROSTER's rows for VX-1258 and VX-1229, BINDING PRINCIPLES, ARCHITECT'S RULINGS (A-1232-2 and A-1232-3 are yours), THE FENCE, ENVIRONMENT TRAPS and this brief · `notes/SessionResiliencyProtocol.md` · `notes/SurfaceContracts.md`, "The Bookcase and books" (the "Inside a book" and "Lanes in a gathering" paragraphs bind what the page may do) · `notes/plans/vx-1260/unit-5-known-issues.md`: "THE FLASH GUARD" (the reading, the instrument, the characterization knob), "THE MECHANISM, NAMED" and "THE FLASH PIN" · `notes/plans/vx-1151-execution-plan.md`: "H-3 — the flash, re-traced", "THE ROUND-1 FIXES' HOSTED WINDOW" (variants A and B) and AR-H3 · `notes/plans/vx-1151/vx-1148-revert-flattening.patch` · the code: `Features/BookView/BookOutlineRows.swift` (`Segment`, `segments`), `BookView.swift` (`outlineBody`, `OutlineRunRow`, `OutlinePostRow`, `outlineAnchor`, `laneRooms`, `tagFieldLift`), `BookOutlineHeights.swift`, `BookViewModel.swift` (`arrive`, `outlineRowPreMounts`, `applyEntries`), and the tests `LanePlusLandingTests.swift`, `BookOutlineCostTests`, `BookOutlineLandingTests`, `MintArrivalScrollTests`.

**Her words (VX-1258; 2026-12-05, a lane's "+" pressed while the lane was on screen):** "when i hit new note, the whole page briefly flashed like all the content disappeared (but only the content BELOW the note, not the content above, and the screen didn't move)." Her kickoff: "the bug I meet about two presses in five … Its test fails reliably when pressed repeatedly and is marked as a known issue against it; the fix removes that mark, and a gate line says so."

**The mechanism, as settled (F-1260-1; do not re-measure it, build on it):** the column draws SEGMENTS — each run of small rows one `VStack` keyed `"run-" + its first row's id`, each expanded note its own segment. A mint expands the new note, so the run under it gets a NEW key; SwiftUI re-makes every `OutlineRunRow` in it; each starts `near = false` and draws its manifest-height `Color.clear` until its first geometry report's `DispatchQueue.main.async { near = true }` has run and the body has drawn again — 37 to 113 ms in which the rows under the new note are blank, on every press. The rows above keep their run's key and never blank. The guard `LanePlusFlashTests.aLanesPlusDrawsNoBlankFrame` sees it in about one press in three.

**The fix (A-1232-2 — the architect's ruling; build it, and return before building if one of its conditions fails):** every row a direct child of the column, keyed by its own id, so an insert, an expansion or a collapse changes the identity of no other row. Start from the kept patch (reversed, it re-applies the flatter column), but READ it against today's tree and re-base by hand where the tree moved; keep VX-1146's rooms, the single build of the rows per body, H-2's pre-mount of an arrival's row and the tag field's lift. No second mechanism beside it: do not also start re-made rows near.

**The work, in order:**
1. Your batch record `notes/plans/vx-1232/batch-1-flash.md`, LIVE STATUS first, committed and pushed before any code.
2. **The class table (trigger inputs, not only consumers).** Enumerate every act that changes the column's rows or their keys — a mint from each door (a lane's "+", a chapter's "+", the page foot, the navigator foot, ⌥⌘N, "+ new entry"), expand, collapse, expand all, collapse all, a lane move, a chapter move, the tags switch, the order dial, pin and unpin, a note arriving or leaving through the book's observation — and for each say, on the OLD tree and on the fixed tree, which rows already on the page are re-made. Each cell ends FIXED with its named pin or SAFE with the mechanism stated.
3. **The fix**, as above.
4. **The guard tells the truth again.** In `LanePlusLandingTests.swift` the one claim (`blanks.isEmpty`) goes back to a plain expectation: the intermittent known issue naming VX-1258 and the narrowed judge `expectOnlyTheTracedFlash` that existed only to admit the traced flash are removed (a helper nothing calls is deleted, and any probe that named it is already gone); the repetition knob `TEST_RUNNER_VARIORUM_LANE_FLASH_REPS` and the two non-vacuity lines stay; the test's doc is corrected in place to what is true now.
5. **VX-1229 — measure first, then pin.** Count the small rows re-made below a mid-page expand and a mid-page collapse (the DEBUG face oracle `BookOutlineGeometry.runRowFaces`, or a creation count beside it) in a book long enough to show growth (the cost suite's fixture). Record the count on the old tree and on the fixed tree. If the old tree's count grows with the rows below and the fixed tree's is zero, pin it in `BookOutlineCostTests` (red-on-old). If the old tree shows no re-make, say so: the ticket is then hollow and is recorded, not fixed.
6. **The one row that is still new.** A note collapsing from expanded to a card is a new small row at a place already on the page. Measure, with the guard's own sampler, whether that card reaches a committed frame as its blank placeholder. If it does not, write the mechanism in the class table. If it does, STOP after the rest of the batch is committed and put your proposal under FOR THE ORCHESTRATOR — do not build it.
7. **Headless builds:** `build-for-testing` of the fixed tree into `DerivedData/vx1232-b1`; the old tree per the traps (the product fix reversed, the tests as you leave them) into `DerivedData/vx1232-b1-old`. Both must compile. The core package is untouched; if you find you must touch it, that is a STOP.
8. **The WINDOW PLAN**, then READY. The legs this batch owes at least:
   - the guard on the OLD products, `TEST_RUNNER_VARIORUM_LANE_FLASH_REPS=15`, the normal host: predicted RED (the measured rate is 13 of 30 presses; if a launch shows none, one more launch — two clean launches on the old tree would mean the red is not what we think, and you stop and say so);
   - the guard on the OLD products under `Tools/active-host`, 15 presses (measured 4 of 15);
   - the guard on the FIXED products: three fresh launches of 15 presses in the normal host and one of 15 under `Tools/active-host` — zero blank frames in all 60;
   - VX-1229's pin, old (RED) and fixed (GREEN);
   - on the FIXED products, every suite that reads a file you changed (grep the tests for the changed types — at least `LanePlusFlashTests`, `MintArrivalScrollTests`, `BookOutlineLandingTests`, `BookOutlineCostTests`, `LaneDropLineTests`, `EmptyLaneDropTests`, the book page's tag-card and keep-home suites) and `TutorialWalkTests`.
9. In the record: what the guard catches now; the class table; the measured counts; the one-line reverse that makes each pin red; everything FOR THE ORCHESTRATOR (a PROVISIONAL, a found-outside defect with its file, a sentence that SurfaceContracts or a comment now gets wrong).

**Not yours:** the live look on the Debug app (the orchestrator's); VX-1270's stutter (batch 2 — but if your class table shows a lane move re-makes rows on the old tree, say so in the record: it is evidence for that batch); any Outline redesign beyond the identity of rows (`BookView.swift`'s size is not this batch's).

**The evidence that closes your part:** the class table · the fix's commit · the guard plain again · VX-1229 measured and pinned or recorded hollow · both trees built, their SHAs and paths · the WINDOW PLAN · then, inside the window the orchestrator opens, every leg's own result line against its prediction.
