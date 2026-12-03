# VX-982 — Umbrella: editor & take-panel fixes (the run record)

Ticket: VX-982 (umbrella; the members are its sub-issues) · Branch: `vx-982-editor-take-panel-fixes` · Worktree: `~/dev/variorum-vx-982` (the Pro) · One PR, titled `VX-982: …` · Shape: `/architect-phase` · Stage coordinator: dec3 (claim name `vx-982`)

**STATUS: OPEN — kicked off 2026-12-03. Read LIVE STATUS, then the batch whose row is open.**

## FOR A LATER READER

*(Written at the closeout from the settled facts. Until then this record is live.)*

## KICKOFF (2026-12-03, author-attended)

Her kickoff line: `/architect-phase VX-982 the stage-coordinator is dec3`. Her rulings came as dialog picks, no prose; each is recorded as the option she chose, in the words she was shown.

- **R-982-1 — the cast: "Standing cast (Recommended)"** — "Opus implements each batch; a fresh Fable reviewer per ladder round; I orchestrate and never implement." The run is editor-seam class (pane authority, the autosave flush doors, the take panel); no `Sync/`, no custody.
- **R-982-2 — riders: VX-324 and VX-608 ride.** VX-687 was offered and not picked; it stays where it is (see THE ROSTER's note). VX-403 rides by CLAUDE.md's next-touch rule (said in the question; she did not object).
- **R-982-3 — VX-325, ⌘K while Write's take panel is up: "Open over the panel (Recommended)"** — "The palette shows on top of the take panel. Block and take commands act on the panel's block (the #221 rule the menu bar already follows); the nine cut/join/add verbs stay grey; opening a note or going elsewhere takes the panel away with Write. The larger build: the panel hosts the palette while it is up." (The options not picked: close the panel, then open · refuse with a line.)
- **R-982-4 — VX-971, the take panel's bottom-bar history button: "Open over the panel (Recommended)"** — "The same History & Lineage surface opens as a sheet on top of the panel, for the panel's block; back returns to the panel with her place kept. The sheet form already exists as the fallback for hosts with no full page." (The options not picked: close the panel and open the full page · hide the door there.)

Preflight, done by the orchestrator before the first spawn: CLAUDE.md and the loaded canon · the master plan's in-flight table · the workflow-transition record · the board snapshot · `notes/SessionResiliencyProtocol.md` · `notes/SurfaceContracts.md` (The app, The note) · `notes/OperationContracts.md` whole · `notes/TEXTKIT2_NOTES.md` whole · the parent records' named sections (`vx-849-typed-over-rescue.md`: FOR A LATER READER, batch 3's corners C1 · C2 · R1 · G3 and P-849-1's door enumeration, the batch 3 adjudication, THE B34-WALK WINDOW, THE SWEEP FIX; `vx-849-ladder-round1.md` R1-M1; `vx-282-editor-notes-fixes.md` § U3's mechanism and observations) · QUESTIONS #221 and #274. `notes/QUESTIONS.md` was read by section for these surfaces, not whole. `notes/MCPSpec.md` is NOT read: no operation changes in this plan — a batch that proposes a change inside `Sources/VariorumCore/Operations/` stops and returns first, and the spec is read before that ruling.

Overlap, declared: `Registry/Capability*.swift` with VX-1151 (the later merger re-runs CapabilityRegistryTests and ShellChromeTests after its merge-in; dec3 names the side at the merge broadcast). VX-1162 touches an undo LABEL in `Operations/`; this run touches the undo DOORS in `Registry/ShellActions` — different files.

## THE ROSTER (the sub-issue listing, read 2026-12-03 at kickoff; re-listed before the ladder)

| Member | Kind · evidence · priority | What | Batch |
|---|---|---|---|
| VX-966 | Bug · Confirmed · Medium | The ⌥⌘Z and ⇧⌥⌘Z doors run with her typing still in the autosave debounce; the inverse rewrites the take and her pending autosave is then rescued as a `'conflict'` card | 1 |
| VX-608 (rider) | Bug · Test-only · Low | `DestructiveUndoWarningTests.redoNeverAsks` is red on main: a structural redo after a confirmed destructive undo does not re-apply. Untraced: product or pin | 1 |
| VX-324 (rider) | Bug · Suspected · Medium | The Takes board's Lock, Archive and Delete-take doors may not land her typing first. Probe first | 1 |
| VX-1173 (born in batch 1's sweep) | Bug · Suspected · Medium | The Takes and Lenses boards' Seal (`TakesViewModel.toggleSeal`) seals with no flush: the seal's savepoints miss her pending words and the sealed note then refuses them. Probe first | 2 (piece 0 — batch 1's unit, carried by the next session) |
| VX-972 | Debt · Confirmed · Low | `TakesViewModel.paneEdited` and `CanvasViewModel.paneEdited` keep the fabricated-empty snapshot; adopt `PaneTextAuthority.shownTextIfKnown` | 2 |
| VX-968 | Bug · Suspected · Low | The outside-write ring-end confirmation's face-only race (corner R1). Pin first | 2 |
| VX-403 (rider, by rule) | Debt · Low | `WriteTakesPanel.swift` moves to the shared home at this touch | 3 |
| VX-971 | Bug · Confirmed · Low | The take panel's history button does nothing while the panel is up — R-982-4 | 3 |
| VX-325 | Bug · Confirmed · Low | ⌘K does not open while the take panel is up — R-982-3 | 3 |
| VX-320 | Bug · Confirmed · Medium | File ▸ Export Block… exports Write's caret block while the panel is up | 3 |
| VX-334 | Bug · Confirmed · Medium | ⌃⌘↑/↓ move Write's caret beneath the panel and their menu items stay live | 3 |
| VX-967 | Bug · Suspected · Low | Margin grid with follow-the-scroll: a note's first fan re-centres the column. Trace first; the choice goes to her before any build | 4 |

Notes. VX-608 was seated under VX-984 (test hygiene) before this run; it is re-seated under VX-982 at her pick. VX-687 (not picked) reports the same two doors as VX-325 and VX-971 from one walk sighting; batch 3's evidence is offered to her at the handoff as grounds to close it — it is not a member and nothing is built for it.

## THE CAST

R-982-1. The orchestrator (Fable) briefs, verifies, adjudicates and records, and never implements. One fresh `opus-implementer` per batch, strictly sequential, briefed by this file's named sections. The ladder: a fresh `fable-reviewer` per round over the run's whole diff, `notes/REVIEW_PROMPT.md` verbatim with zero framing; cross-model flow (the reviewer's final call, the implementer applies confirmed fixes with red-on-old pins, the next fresh reviewer re-checks; a final round's fixes get the orchestrator's line-by-line check); hard cap five rounds. Implementer and reviewer may each run at most one Sonnet subagent, read-only, for external facts only.

## THE BATCHES (four, strictly sequential; one acceptance unit per implementer session)

| # | The unit | Members | Evidence of its kind |
|---|---|---|---|
| 1 | **Her own doors land her typing first.** A deliberate act of hers at the undo, redo and take doors never acts on pre-keystroke text and never mints a `'conflict'` card | VX-608 (trace) → VX-966 → VX-324 (probe) | State-transition pins on the hosted doors, each red by behavioral revert; the gate walk's rows (type, then ⌥⌘Z inside the debounce; type, then Lock inside the debounce) |
| 2 | **A pane's snapshot is what the pane knows.** No fabricated snapshot reaches the guarded autosave; the ring-end confirmation does not end her ring on a photograph older than her own landed write | VX-972 → VX-968 (pin first) | Pins on Takes and Canvas red by revert; VX-968's pin IS its confirm — red proceeds to a fix, green on both sides is record-only |
| 3 | **With the take panel up, every door acts on the panel's block or is grey.** | VX-403 (the move, its own commit) → VX-971 → VX-325 → VX-320 → VX-334 | The registry walk, hosted pins, and the acceptance walk on the dev-store Debug build (use-shaped: each door pressed with the panel up, on a panel opened from another block's badge) |
| 4 | **The margin rail's first engagement.** | VX-967 | Her pick first (the trace and options are the orchestrator's to bring); then a pin of the picked behavior and a walk capture |

Sizing: four small units under one theme, each well under a phase-sized unit; within `notes/PhaseSizingGuidance.md`.

Architect rulings made at planning (each built as stated; product-flavoured ones are PROVISIONAL and in HER BUNDLE):
- **A-982-1 (VX-966): the flush sits inside the door's latch and BEFORE the warning read**, on both doors. The warning's question — would this undo discard text edited since the operation — is then asked of rows that hold her latest words, and the inverse's standing insurance savepoint keeps them. It flushes every open post with pending typing (an entry carries a label, never its rows; ∝ the notes open, P1 — the MCP door's P-VX275-1 precedent). The flush's outcome is not consulted (the Delete door's and the wire's posture); the guarded autosave stays the net beneath.
- **A-982-2 (VX-320): Export Block under the panel exports the panel's block** — the #221 contract line, applied to a door that sits off the routed road.
- **A-982-3 (VX-334), PROVISIONAL: ⌃⌘↑/↓ are grey while the panel is up**, as registry data, and a dispatch that bypasses the grey menu speaks the grey verbs' existing line. The alternative for her: step the PANEL to the neighbouring block (new behavior, not built).

## THE CONSTITUTION (the 13b P-1…P-9 and their application notes, carried byte-verbatim from the `/architect-phase` skill; binding on every batch)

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

### Applying the constitution — precisions proven in 13b's build record (added 2026-07-22 at the author's EOL-directive review; the P-1…P-9 block above stays byte-verbatim — these bind the same way, as application notes)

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

This run adds: a door's reach under the take panel is DATA in the capability registry, never a per-view `if` (P-1); every door touched here fires-and-does or is not drawn (P-2); every liveness or snapshot question is asked of `PaneTextAuthority`, never re-derived by a view model (P-3); no flush or ring decision rides a broadcast (P-4).

## ENVIRONMENT TRAPS (binding; every batch brief carries this section verbatim)

- Work ONLY in `~/dev/variorum-vx-982` on branch `vx-982-editor-take-panel-fixes`. Never touch `~/dev/variorum` (main's checkout) or another effort's worktree. Other sessions are building on this Mac at the same time.
- Instance checks: `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`, discriminated by PATH (the test host matches mid-run). Never quit or kill a real-store instance. No Release build, nothing into `/Applications`. Never put the literal path of her installed app's executable folder in any command line — write it with a bracket, `/Applications/[V]ariorum.app/Contents/MacOS`, so a walk guard's `pgrep -f` cannot read your own command as her app.
- Headless work needs no stage and runs freely: `swift build` / `swift test` on the core package, and `xcodebuild build` / `build-for-testing` from `App/Variorum/` (scheme `Variorum`, destination `platform=macOS`, configuration exactly `Debug`; `-derivedDataPath DerivedData/vx982-b<N>` — gitignored, per batch). NEVER add a custom build configuration.
- **EVERY `xcodebuild test` run and anything on screen needs a HELD stage claim, and the claim comes only through the orchestrator** (dec3 coordinates; claim name `vx-982`). An implementer never claims, never asks dec3, and never runs `xcodebuild test` until the orchestrator's message carries the GO. It prepares a WINDOW PLAN instead (below) and ends its turn; the orchestrator resumes it inside the window.
- Hosted tests: suite-level `-only-testing` with TYPE names (never file names — a wrong name runs 0 tests silently), the list a zsh ARRAY; confirm the "Test run with N tests in M suites" line and read the `skipped:` lines; "Executed 0" is no verdict; "Restarting after unexpected exit" means a missing verdict. zsh `pipestatus` for piped exits.
- Waiting: synchronous foreground waits only. Poll a log with a loop (`grep -q '<EXIT LINE>' <log> && break; sleep 5`), repeated past the Bash timeout; never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on. A build or test is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commit, never bypassed); the batch record's LIVE STATUS lines from the FIRST commit, flipped in the same commit as each piece; every unverified claim marked PENDING; commit BEFORE any behavioral revert, name the revert in the record before it starts, restore with `git restore --staged --worktree <file>` and verify with `git diff` empty. Never `git checkout <commit> -- <file>` (it stages). Never `git add -A`; add by path. Never rewrite pushed history. No attribution trailer on any commit.
- Commit messages say `Part of VX-<member>` and state the traced mechanism and the pin. The repo is PUBLIC: every commit message and note is public copy; no personal identifiers.
- No `Sync/`, no custody or keychain line, no schema, no server in this run. A change that would touch `Sources/VariorumCore/Sync/`, `Sources/VariorumCore/Operations/`, or `App/Variorum/Shared/` is a STOP-AND-RETURN: say what and why before writing it (`Shared/` compiles into the phone target and adds the phone suites to the gate; `Operations/` is wire-called and owes an MCPSpec read).
- Comments in code follow CLAUDE.md's comment rule (VX-1141): what is true now and why, at most one pointer; no dates, no ladder or batch ids, no "VX-982 batch 1" narration. Test oracle explanations and measured TextKit/AppKit mechanism notes are kept.
- No subagents, except at most one Sonnet subagent, read-only, for an EXTERNAL fact. Repo reading is never delegated.

**The WINDOW PLAN an implementer leaves in its batch record:** (1) the built tree's SHA and the DerivedData path; (2) the green pass — the TYPE-name array covering the new pins and every suite that exercises a changed SOURCE file (grep the tests for the changed types), with the expected totals; (3) each revert cycle — the member, the exact lines reverted, the pins predicted RED and the ones predicted to stay green, named before it runs; (4) minutes, honestly, per leg.

## STAGE & COORDINATION

dec3 holds the Pro's stage. The protocol: REQUEST early (what, minutes, claim name) · READY separately, only when able to start now · GO only from dec3 with the exact claim line · RELEASE, then one result line naming every failing test, zero instances, Problem Reporter, new `.ips` count. Forecast logged with dec3 at the announce: two or three short hosted pin windows, one acceptance walk on the dev-store Debug build, the merge gate (whole Mac; the whole phone target only if `App/Variorum/Shared/` changed). For the walk: dismiss a What's New sheet after the Debug launch; no `mcp__variorum__*` call (that door is her real app's); `git status --porcelain` at release so no captures folder sits untracked. Merges serialize through dec3.

## LIVE STATUS (the orchestrator flips rows; an implementer flips its own batch's lines in its own commits)

| # | Item | Status |
|---|---|---|
| 1 | Kickoff: preflight, worktree and branch, in-flight row on main (`8ab414842`), dec3 announced and acknowledged, her four rulings, riders seated, eleven tickets In Progress | DONE 2026-12-03 |
| 2 | Batch 1 — her own doors land her typing first (VX-608 · VX-966 · VX-324) | **UNIT CLOSED pending the ladder** — built at `54faf94bb`; the hosted window ran 2026-12-03 (BATCH 1 — THE WINDOW): green pass 194/23, both reverts red exactly as predicted, VX-608's ten repetitions green. Owed: the walk rows W1 · W1b · W2 at the run's acceptance walk; VX-1173 (the unit's last cell) in the next session |
| 3 | Batch 2 — VX-1173 first (batch 1's last cell), then a pane's snapshot is what the pane knows (VX-972 · VX-968) | NOT STARTED — brief written after batch 1's window |
| 4 | Batch 3 — the take panel's doors (VX-403 · VX-971 · VX-325 · VX-320 · VX-334) | NOT STARTED |
| 5 | Batch 4 — the margin rail's first engagement (VX-967) | NOT STARTED — her pick first |
| 6 | The ladder (Fable) | NOT STARTED |
| 7 | The acceptance walk · the merge gate | NOT STARTED |
| 8 | Closeout | NOT STARTED |

## HER BUNDLE (held for her; each built to the stated default and flipped at her word)

- **P-982-1 (VX-334): ⌃⌘↑/↓ grey under the take panel** (A-982-3). The alternative: the keys step the panel to the previous or next block.
- **To know, not to rule (VX-966):** once her typing lands before the undo door asks its question, typing and then pressing ⌥⌘Z inside the half-second debounce on an entry whose undo overwrites that take meets the existing discard confirm (her A12 rule, working as written: the undo would discard text edited since the operation). Before, the confirm did not appear in that race and a `'conflict'` card did.
- **VX-967 — her choice (asked in chat at the kickoff report; the trace and the four options are in "VX-967 — THE TRACE AND HER CHOICE" below).** Recommended: (b) ease it.
- **To know (VX-324, A-982-4):** Lock, Archive and Delete on a take now land her typing first, and if a pending write on the note cannot be saved they refuse in the board's existing words — "Unsaved changes couldn't be written — resolve that first, then retry." — rather than freeze a take with her words stranded. Unlock is not gated.
- **VX-1173 (born, seated under VX-982):** the boards' Seal has the same gap. Folded into this run as the class sweep's last cell unless she says otherwise.
- VX-687: close on batch 3's evidence, or keep it open for a real-hands check?

## BATCH 1 BRIEF — her own doors land her typing first (VX-608 trace → VX-966 → VX-324 probe)

**You are the batch 1 implementer for VX-982.** One acceptance unit: a deliberate act of hers at the undo, redo and take doors never acts on pre-keystroke text and never mints a `'conflict'` card. Three members, in this order. Read before writing anything: this file's KICKOFF, THE BATCHES, THE CONSTITUTION, ENVIRONMENT TRAPS and this brief; `notes/SessionResiliencyProtocol.md`; `notes/OperationContracts.md` whole (the doors here call `commit`, `lockVariant`, `archiveVariant`, `deleteVariant` and structural undo and redo — read their lines and AppSpec §9's quiet auto-commit occasions); `notes/SurfaceContracts.md` "The note"; `notes/TEXTKIT2_NOTES.md` (the run is editor-seam class; the hosted-pin harness facts in §3 bind your pins — a run loop nested in a main-actor test runs no main-queue hop; an `await` does); `notes/plans/fixes/vx-849-typed-over-rescue.md` — its FOR A LATER READER, batch 3's corner C2 and "P-849-1's door enumeration" (search the file for those words); `notes/plans/fixes/vx-849-ladder-round1.md` R1-M1; for VX-324 `notes/plans/fixes/vx-246-mcp-door-fixes-ai-docs.md` (U3 UNIT RECORD → OWED 2); for VX-608 `notes/plans/fixes/vx-439-sidebar-bar-export-quick-wins.md` (the Ledger's "B2 STAGE LEG").

Open your record FIRST: add `### BATCH 1 RECORD` under UNIT RECORDS in this file with a LIVE STATUS line per piece, commit and push it before any code.

**Piece 1 — VX-608, TRACE FIRST (no fix until the mechanism is named).** `DestructiveUndoWarningTests.redoNeverAsks` was red on main on 2026-10-27 with three issues: after a confirmed destructive undo, the redo did not re-divide (`redoDepth` stayed 1, no "Redid" receipt). Read the pin, `ShellActions.structuralUndo` / `structuralRedo` (`App/Variorum/Variorum/Registry/ShellActions.swift`), the session's undo door latch, and `UndoStack`'s undo-with-insurance and redo roads in the core package. Decide by trace which it is: (a) the PRODUCT — a redo after an insured undo genuinely does not re-apply (AppSpec §9: undo and redo round-trip to the same rows; "a redo re-applies exactly what its undo un-did") — or (b) the PIN — it reads a transient (the door's work runs in a `Task`; the VX-333 class). Where the core package can show it, write a headless `swift test` that reproduces the door's sequence against `UndoStack` — that needs no stage. Outcomes: (b) → fix the pin so it awaits what it asserts, keep every assertion, explain the oracle in the test; (a) with the fix in the app target's door → build it with a red-on-old pin; **(a) with the fix inside `Sources/VariorumCore/` → STOP AND RETURN** with the mechanism and your proposed fix before writing it. If the trace needs the hosted red reproduced first, say so in your WINDOW PLAN as a "trace leg" on the untouched pin and return after it.

**Piece 2 — VX-966, the undo and redo doors land her typing first (A-982-1).** Re-trace on this tree before building: `structuralUndo` and `structuralRedo` submit the warning read and the inverse (or the re-apply) while her typing may still sit in a post's `AutosaveCoordinator` debounce; the inverse rewrites the take; her pending autosave then lands with a snapshot of the pre-undo text; `Operations.autosave`'s guard finds the row changed and RESCUES — her text keeps the row and the undo's restored words become a `'conflict'` take. The design, ruled:
- The flush runs inside the door's `Task`, after the press-time latch is taken and BEFORE `pendingUndoWarning` is read (undo) and before `redoReporting` (redo). A second press during the flush still finds the latch held and refuses in the existing words.
- It flushes every open post that has pending typing, through the honest flush (`AutosaveCoordinator.flushNow` waits for a write in flight). `AppSession` already carries session-wide flush roads (`flushEveryOpenPost`, `flushPendingTypingBeforeRound`) — CALL one; do not edit `App/Variorum/Shared/`. If neither fits as it stands, stop and return. The outcome of the flush is not consulted.
- Nothing else about the doors changes: the A12 confirm, the receipts and refusals, the navigate-away, the one latch.
- Pins, hosted, red on the old door by behavioral revert (R1-M1 names the first): **(i)** undo pressed with typing pending on the take the inverse rewrites → the row holds the undo's text, her typed words are in that take's last savepoint (the standing insurance), and the block has NO `'conflict'` take; **(ii)** the same race asks A12's confirm (through the injectable `confirm:` seam) — and a declined confirm leaves her typed words on the row, saved; **(iii)** the redo twin of (i); **(iv)** a control: with nothing pending the doors behave exactly as before — the existing `DestructiveUndoWarningTests` and the undo and redo suites pass UNMODIFIED (apart from piece 1's pin, if piece 1 changes it). A headless caller in the insurance class MUST pass `confirm:` — the default runs a modal alert and a test host waits forever.
- The phone: READ its undo door and state in your record whether it already flushes first (SurfaceContracts says its fence runs "from the act's flush"). Do not edit phone code. That line is the run's MOBILE PARITY evidence.

**Piece 3 — VX-324, PROBE FIRST (Suspected).** The Takes board's Lock, Archive and Delete-take doors call their operation through `TakesViewModel.run` without flushing. Suspected: she types in a take's pane and presses that take's Lock inside the debounce → the lock's insurance commit holds the stale row, and her autosave is then refused by the locked take, so her last words are on screen and nowhere in the store. Write ONE red-first probe per door (Lock, Archive take, Delete take) on the take she is typing in: after the door, the store must hold her typed words where that door's contract keeps text (Lock: the row and the insurance savepoint; Archive: the archived take's row; Delete: the tombstoned take's row, so Put back returns them). A probe GREEN on both sides (with and without your fix) DISMISSES that door — record it, build nothing. A RED probe proceeds: flush-first at that door (the board already has `flushPendingText()`), never inside `run` itself (its no-flush is by design, for cost). Then the class sweep, as a table in your record: these three doors × every host that draws them (the Takes board, Write's take panel — its own `TakesViewModel` instance —, Lenses, Compare, Canvas, the book Index, anything else `grep` finds), each cell FIXED with its named pin or provably SAFE with the mechanism stated. Any OTHER door you meet whose operation reads `working_text` rows into something that lasts (a commit, a seal's auto-commit, a version, a copy) without a flush: LIST it in your record for the orchestrator; do not widen.

**Leaving the batch.** Build headless (`build-for-testing` into `DerivedData/vx982-b1`), write your WINDOW PLAN (ENVIRONMENT TRAPS says what it holds), write your self-assessment (what you are least sure of, every PROVISIONAL reading, every stopped cell and why), commit, push, and END YOUR TURN with the one line `READY FOR WINDOW — batch 1` followed by the plan's location. Do not wait for the stage. The orchestrator obtains the GO and resumes you to run the window in the foreground, flip the PENDING lines and close the record.

## BATCH 2 BRIEF — the boards' Seal (VX-1173, probe first), then a pane's snapshot is what the pane knows (VX-972 → VX-968, pin first)

**You are the batch 2 implementer for VX-982.** Read before writing anything: this file's KICKOFF, THE BATCHES, THE CONSTITUTION, ENVIRONMENT TRAPS, the BATCH 1 RECORD's piece 3 (the trace, the fix, the sweep table) and BATCH 1 ADJUDICATION, and this brief; `notes/SessionResiliencyProtocol.md`; `notes/OperationContracts.md` whole (`autosave`'s line, `lockPost`, `sealReading`, the quiet auto-commit occasions in AppSpec §9); `notes/SurfaceContracts.md` "The note"; `notes/TEXTKIT2_NOTES.md` (§3's harness facts bind your pins); `notes/plans/fixes/vx-849-typed-over-rescue.md` — its FOR A LATER READER, batch 3's corners G1, G3 and R1 (search for "R1 — a residual") and THE SWEEP FIX; `notes/plans/fixes/vx-849-ladder-round1.md`'s concurrences. Open `### BATCH 2 RECORD` under UNIT RECORDS first (a LIVE STATUS line per piece), commit and push it before any code.

**Piece 0 — VX-1173, the boards' Seal (PROBE FIRST; batch 1's unit and its last cell).** `TakesViewModel.toggleSeal()` runs `lockPost` through `run` with no flush. Traced by reading, not observed: the seal's quiet savepoints are taken from rows that do not yet hold what she typed inside the debounce, and the sealed note then refuses her pending autosave. Write one red-first probe beside `TakeDoorFlushFirstTests` (same harness): typing pending in a take's pane, Seal pressed on the board → the note is sealed, the row holds her words, the seal's quiet savepoint holds her words, nothing is pending, no refusal on the line. GREEN on both sides dismisses it (re-run once first — the pins race the real 500 ms debounce). RED proceeds: the flush goes first in the SEAL direction only, through the board's `flushPendingText()` contract exactly as A-982-4 rules for Lock (Unseal is not gated — it is the road that lets a refused write land). Then the class sweep as a table: every door that reaches `lockPost` or `sealReading` × every host that draws it (the Takes bar's button, the routed Seal on the Takes and Lenses boards, Write's own, the take panel, the note menus and ⌘K, the book's Seal and Finish doors, the phone — read only), each FIXED with its named pin or provably SAFE with the mechanism stated. A book-level door that proves unsafe is a STOP-AND-RETURN, not a silent widen.

**Piece 1 — VX-972, Takes and Canvas adopt `shownTextIfKnown`.** `TakesViewModel.paneEdited` (`currentStoreText(variantID:) ?? ""`) and `CanvasViewModel.paneEdited` (`storeText(…) ?? ""`) hand the guarded autosave a FABRICATED empty snapshot when the board has not projected the take's face; the autosave then finds the row is not empty and rescues spuriously (a `'conflict'` take of the real stored words). `PaneTextAuthority.shownTextIfKnown(variantID:storeText:)` answers nil only when nothing knows the take, and nil is the coordinator's "no snapshot" — the unguarded write. `CompareBoardView`'s `paneEdited` is the worked adoption: the snapshot is `shownTextIfKnown`'s answer, the churn cost is built from `shown ?? ""`. Each sibling is that adoption plus a pin that drives `paneEdited` on an unprojected take (the state `CompareLeavingSavepointTests` reaches after `setPeer`): red on old (a second take minted, or two savepoints at the leaving), green on new; and the G3 pins (`OutsideWriteRescueCompositionTests`, `PaneTextAuthorityTests`) stay green unmodified — a KNOWN snapshot must rescue exactly as before. Both roads are unreachable on today's production doors; say so in the record and do not invent a door to reach them.

**Piece 2 — VX-968, the ring-end confirmation's face-only race (PIN FIRST; Suspected, Low).** The corner as recorded: a confirmation (`Surface/OutsideWriteConfirmation`) whose fresh read ran WHILE her write was in flight, and which resumes AFTER that write landed, holds a pre-write photograph with nothing unlanded, so it can end her ring though no outside write stands; the pane then adopts her own landed words (no loss — G3). The window is one read wide and needs a flush door to start and land a write inside it. Build the pin FIRST, deterministically (hold the confirmation's read, start and land her write, release the read — a seam in the test, never a sleep): RED confirms the corner; a pin that cannot be made red by a staging a real door can produce is the answer too — record it and build nothing. **If it is red, STOP AND RETURN with your proposed fix before building it.** The recorded shape (a per-take landing mark read before and after the confirmation's read, across the five owners' closures) probably wants a line in `App/Variorum/Shared/AutosaveCoordinator.swift`, and a `Shared/` change adds the whole phone target to this run's gate: the architect rules whether a Low, face-only corner earns that, or whether an app-side shape exists.

**Leaving the batch:** as batch 1 — headless `build-for-testing` into `DerivedData/vx982-b2`, the revert products prebuilt the way batch 1 did (apply, build into its own DerivedData, restore at once, `git diff` empty; name each revert in the record before it is applied), a WINDOW PLAN, a self-assessment, everything committed and pushed, and END YOUR TURN with `READY FOR WINDOW — batch 2` (or `STOPPED — <reason>`). The orchestrator runs the hosted legs. Delete nothing under `DerivedData/` that you did not build.

## UNIT RECORDS

### BATCH 1 RECORD (the implementer — Opus, xhigh; opened 2026-12-03)

**Not done (said first; kept current):** no hosted test has RUN — the seven hosted pins' green, both red-by-revert cycles, VX-608's hosted confirmation and the acceptance walk are PENDING the window (no stage, no `xcodebuild test` in this session). NO REVERT IN FLIGHT (both revert products built, the worktree restored, `git diff` empty).

**LIVE STATUS (this batch's lines; flipped in the same commit as each piece; every unverified claim PENDING)**

| Piece | Member | Status |
|---|---|---|
| 0 | Record opened, required reading done | DONE (`c4b831fed`) |
| 1 | VX-608 — trace `DestructiveUndoWarningTests.redoNeverAsks` (product or pin) | DONE (this commit) — **THE PIN, already fixed** at `c5cd4d9bc` (VX-500's REDO REGRESSION RECORD, 2026-11-04, filed under VX-539): the settle exited on `redoDepth == 1` (flipped mid-flight on the runner) and pressed the redo into the undo's still-held one-flight latch. Verified on this tree by reading; the core half shown headless by a new pin (green, below). No product change. The hosted confirmation is a WINDOW leg (PENDING) |
| 2 | VX-966 — ⌥⌘Z / ⇧⌥⌘Z land her pending typing first (A-982-1) | DONE (built; runs PENDING the window) — 2a the three hosted pins on the PRE-FIX door (`91a8a12f9`, the red-on-old SHA); 2b the flush in both doors (this commit; `build-for-testing` green). Red by revert R-966 and the green pass: PENDING the window. MOBILE PARITY read: below |
| 3 | VX-324 — probe the Takes board's Lock / Archive / Delete-take doors | DONE (built; runs PENDING the window) — 3a the four probes on the PRE-FIX doors (`fc67693fb`, the red-on-old SHA); 3b flush-first at the three model doors + the sweep table (this commit; `build-for-testing` green). The trace predicts all three doors RED on old; each probe's red is PENDING the window's revert R-324 — a probe green on both sides there DISMISSES its door and its fix line comes out (the WINDOW PLAN's rule) |
| 4 | Headless `build-for-testing` (`DerivedData/vx982-b1`) · the two revert products · WINDOW PLAN · self-assessment | DONE (this commit) — three products built (green at the code tip `54faf94bb`; R-966; R-324), worktree restored; core `swift test --filter RedoStackTests` 27/2 green; the WINDOW PLAN and SELF-ASSESSMENT below. **READY FOR WINDOW** — every hosted claim PENDING |

#### Piece 1 — VX-608: the trace (product or pin) — verdict THE PIN, already fixed

**The mechanism, named on this tree.** The red of 2026-10-27 (`vx-439-sidebar-bar-export-quick-wins.md`, the Ledger's "B2 STAGE LEG — RESULTS": `redoDepth` stays 1, no "Redid", the slots merged; identical on main `dd469951e`) is the same red VX-500's closing window caught on 2026-11-04 and traced to a named line (`notes/plans/fixes/vx-500-sync-followups.md`, REDO REGRESSION RECORD, THE TRACE):
- the pin waited on `h.session.undoStack.redoDepth == 1` alone. That flips inside `UndoStack.undoReporting` (`Sources/VariorumCore/Operations/UndoStack.swift`, `redoEntries.append` under the lock), which runs on the runner's actor — MID-FLIGHT: the undo door's `Task` (`ShellActions.structuralUndo`) has not yet resumed on the main actor, run `await leaveNotesTheActLeftDead()` (a real suspension — a `database.read`, and the harness's editor post is held, so the candidate list is non-empty), spoken "Undid: Divide", or released the one-flight latch in its `defer`;
- the pin then pressed `structuralRedo()` synchronously; `AppSession.beginStructuralUndoDoor()` found the latch held and the redo door refused `anotherIsLanding` — the designed P33 behaviour, pinned by this same suite's `aRedoPressedInsideAnUndosFlightRefusesAndTheUndoDoesWhatItAsked`;
- the undo flight then landed: its quiet "Undid" receipt replaced the refusal toast (`StatusCenter.place` — one message at a time), nothing retried the redo, and the "Redid" settle timed out: exactly the three issues.
VX-500's probe measured it: the latch held at the settle's exit in 21/30 iterations on its branch and 27/30 on main `81e175985` — a load-dependent race, not a product behaviour.

**Why (a) — the product — is false.** `UndoStack.redoReporting` → `registerStructuralEntry`'s redo → `reapplyStructural` (`Operations+UndoInverses.swift`) re-applies exactly the parts the insured undo changed: the minted block revives on its stamp, the first half's buffer (back at its pre-image after the undo, so no second insurance) takes its post-op text. Shown headless with no door, no latch and no editor — **`RedoStackTests.aRedoAfterAnInsuredUndoReAppliesTheDivide`** (new; the door's exact sequence: divide at 16 → edit the first half → `pendingUndoWarning` = ("Divide", 1) → `undoReporting` changed, the edited words in the auto savepoint → `redoReporting` changed, the two blocks back as ["First sentence.", "Second one."], depth 1, redo 0): **GREEN headless** — "Test run with 1 test in 1 suite passed after 0.064 seconds."

**The fix is already on this tree.** `c5cd4d9bc` ("VX-500 closing-window fix: the redoNeverAsks settle joins the family's compound predicate … Part of VX-539") changed the settle to `redoDepth == 1 && status.spoken contains "Undid"` — "Undid" is spoken in the same synchronous main-actor job whose `defer` releases the latch, so once it is observable the redo door is free. Re-read here: `structuralUndo`'s receipt is still the last statement before the `do` block closes, with no `await` between it and the `defer` — the invariant the pin's comment names holds. VX-500 recorded probe v2 at 0/30 held, 30/30 landed, and five consecutive green runs of the suite. VX-608 was born from the 2026-10-27 red before that fix landed and was never linked to it.

**Disposition (proposed for the orchestrator): ALREADY FIXED by `c5cd4d9bc` — the pin, not the product; no change in this batch.** Piece 2's flush lands BEFORE the warning read, never between the receipt and the `defer`, so it cannot re-open the window. Hosted confirmation: the WINDOW's green pass runs `DestructiveUndoWarningTests` whole (piece 2 changes its door anyway), plus a repetition leg on the suite (PENDING).

#### Piece 2 — VX-966: the undo and redo doors land her typing first (A-982-1), as built

**The mechanism, re-traced on this tree (inputs → wrong state).** `ShellActions.structuralUndo` takes the latch, then in its `Task` reads `undoStack.pendingUndoWarning` on the runner and runs `undoReporting` — with no flush. Her typing sits in the post's `AutosaveCoordinator` (`pending[take]`, snapshot `expectedText` = the text she typed over). (1) `pendingUndoWarning` → `Operations.insuranceTargets` reads the take's ROW, which still holds the act's post-op text → `wouldInsure` false → no warning, no confirm. (2) `revertStructural` finds the row at its post-op text → no insurance savepoint → writes the pre-image. (3) Her debounce fires: `Operations.autosave(take, her text, expectedText: the post-op text)` finds the row changed → RESCUES: her words keep the row (the undo is undone by her own keystrokes) and the undo's restored words become a `'conflict'` take. `structuralRedo` is the twin through `redoReporting` → `reapplyStructural` (its insurance needs the row to differ from the pre-image — it does not, until her typing lands). Confirmed by reading `UndoStack.pendingUndoWarning`, `Operations+UndoInverses.swift` (`wouldInsure`, `revertStructural`, `reapplyStructural`), `Operations.autosave`'s guard arm, and `AutosaveCoordinator.record/flushNow`.

**The fix (A-982-1, built as ruled).** `App/Variorum/Variorum/Registry/ShellActions.swift`: both doors' `Task` bodies begin `await session.flushEveryOpenPost()` after the latch's `defer` and before the `do` — so before `pendingUndoWarning` (undo) and before `redoReporting` (redo). The latch is taken at press time as before, so a press during the flush refuses `anotherIsLanding`. `flushEveryOpenPost` is the existing session road (`App/Variorum/Shared/AppSession.swift`, untouched) the MCP door uses for the same reason (P-VX275-1: the act names no note the door can resolve; ∝ the notes open, P1); every coordinator's `flushNow` is the honest flush (it waits for a write in flight). The flush's outcome is not consulted. Nothing else changed: the A12 confirm, receipts, refusals, the navigate-away, the one latch — and the receipt is still the last statement before the `defer` (VX-608's invariant). The doc comments state the rule in place (pointer A-982-1).

**The pins (hosted; `UndoDoorFlushFirstTests`, `.serialized`; written and committed on the pre-fix door at `91a8a12f9`; runs PENDING the window):**
- **(i)** `anUndoUnderPendingTypingKeepsHerWordsInTheSavepointAndMintsNoCard` — divide, type into the first half (pending), ⌥⌘Z approved → the row holds the undo's text, the take's last quiet savepoint holds her words, the block has no second take, the note is the one seed block. Predicted RED on old: 3 issues (row = her words; no savepoint; a `'conflict'` take) + the slots line.
- **(ii)** `theSameRaceAsksTheConfirmAndACancelKeepsHerWordsSaved` — the same race, confirm declined → asked ("Divide", 1), "cancelled" spoken, nothing pending, her words on the row, both blocks standing, depth 1 / redo 0, no card. Predicted RED on old: never asked (the undo ran instead).
- **(iii)** `aRedoUnderPendingTypingKeepsHerWordsInTheSavepointAndMintsNoCard` — divide, undo (clean), reload, type into the restored block (pending), ⇧⌥⌘Z → the row holds the post-op first half, her words in the quiet savepoint, no card, both blocks with their ids. Predicted RED on old: row = her whole paragraph (beside the revived second block), no savepoint, a card.
- **(iv) the control** — the suites that drive these doors with nothing pending run UNMODIFIED in the green pass (`DestructiveUndoWarningTests`, `BlockDeletionAndRedoTests`, `StatusCenterTests`, `DocumentImportDoorTests`, `TagAndFolderTests`, `TutorialDeletionActsTests`, `TutorialStructureActsTests`, `VX385PoolQuietReceiptTests`, `UndoWarningWordsTests` …).

**MOBILE PARITY (read, not edited):** the phone's undo door ALREADY flushes first — `App/Variorum/VariorumMobile/Features/Write/MobileUndoDoor.swift`: `beginUndo(from:)` and `redo()` take the door's `inFlight` latch, then `guard await model.flushPendingText() else { return }` BEFORE `pendingUndoWarning` / `redoReporting` (its header states the A12 reason). Two differences, recorded, not changed: the phone flushes its own note's model only (the Mac flushes every open post — the phone shows one note at a time), and it CONSULTS the outcome (refuses on a failed flush; the Mac, by A-982-1, does not). The run's MOBILE PARITY line: nothing mobile-visible changes; the Mac door now matches the phone's flush-first order.

#### Piece 3 — VX-324: the take card's Lock, Archive and Delete (probe first), as built

**The trace (inputs → wrong state), per door, on this tree.** The doors are `TakesViewModel.setTakeLocked` / `archiveTake` (also ⌘⇧A's `archiveFocusedTake`) / `deleteTake`, each `run { ops in … }` with no flush (`run` is flush-free by design, its cost note). She types in a take's pane → `paneEdited` → `autosave.record(take, text, basedOn: the pane's text)` (pending, 500 ms debounce) → she presses the door inside the debounce:
- **Lock** → `lockVariant` → `setVariantLockRows`: `isDirty` on the ROW (her words not on it) → the insurance savepoint holds the row as it stood → `locked = 1`. Her debounce fires → `Operations.autosave` → `editableVariant` throws `lockedVariant` → the coordinator puts the entry back (keep-pending) and reports the error. Her words: on screen, in memory, NOT in the store; a quit or remount drops them.
- **Archive** → `archiveVariantRows` → `status = 'archived'`. Her autosave → `editableVariant` throws `archivedVariant` → same stranding.
- **Delete** (a take the note does not show — `deleteVariantRows` refuses the chosen one) → tombstoned. Her autosave → `liveVariant` throws `variantNotFound` → same stranding; Put back (`restoreVariant`) returns the row as it stood, without her words.
The refusals are the guards' canon (AppSpec §9: a locked take guards its buffer; `Operations.autosave`'s doc: "the take's guards refuse FIRST … a refused autosave mints nothing and the coordinator's keep-pending posture holds the bytes"). So the prediction is RED for all three doors — NOT yet observed: the probes are hosted and the stage is the window's.

**The probes (hosted; `TakeDoorFlushFirstTests`, `.serialized`; committed on the pre-fix doors at `fc67693fb`):** a note with one fanned block (the chosen take + a spare she types in); a board model on the post's one coordinator; her typing pending in the spare's live pane; the door; `flushPendingText()` to land whatever can still land; then the store:
- `lockingTheTakeSheIsTypingInKeepsHerWordsOnTheRowAndInTheSavepoint` — locked, row = her words, last quiet savepoint = her words, nothing pending, no refusal. Predicted RED on old: row, savepoint, pending, refusal (4 issues).
- `archivingTheTakeSheIsTypingInKeepsHerWordsOnTheArchivedTake` — archived, row = her words, nothing pending, no refusal. Predicted RED on old: 3 issues.
- `deletingTheTakeSheIsTypingInKeepsHerWordsForPutBack` — tombstoned, row = her words, nothing pending, no refusal; Put back returns her words. Predicted RED on old: 4 issues.
- `thePanelsArchiveKeyKeepsHerWordsOnTheArchivedTake` — the Write take panel's host (`writePanelBlockID` set, the panel's pane live), ⌘⇧A's `archiveFocusedTake`. Predicted RED on old: 3 issues.

**The fix (built pending the window's red).** `App/Variorum/Variorum/Features/Takes/TakesViewModel.swift`: one private home, `landTypingBeforeFreezingATake()` = the board's own pending-text contract `flushPendingText()` (the honest flush; a write that still will not land REFUSES the act in the board's standing words "Unsaved changes couldn't be written — resolve that first, then retry." rather than freezing the take with her words stranded). Called first by `archiveTake`, by `setTakeLocked` when LOCKING (Unlock is untouched: it is the road that lets a refused write land again — gating it on the flush would deadlock), and by `deleteTake`. Never inside `run`. The doc on the helper states the rule; the two doors point at it.

**The class sweep (the three doors × every host that draws them; grep of the Mac app: the only callers of `lockVariant` / `archiveVariant` / `deleteVariant` are `TakesViewModel` and `EditorViewModel.archiveCaretTake`):**

| Host | Lock | Archive | Delete take |
|---|---|---|---|
| Takes board (`TakesBoardView`, PostDetail ▸ Takes): card ⋯ (`TakeCardMenu` via `cardActs`), article right-click (`TakesCellView.menuSpecs`), ⌘⇧A (`.archive` → `archiveFocusedTake`), archived card's Delete | FIXED — `lockingTheTake…` | FIXED — `archivingTheTake…` (⌘⇧A routes into the same door) | FIXED — `deletingTheTake…` (the archived card's Delete is the same door; a take with no live pane has nothing pending — the flush is a no-op) |
| Lenses board (`LensesBoardView`): the same cell menus, ⌘⇧A | FIXED — same model door, host-independent (the flush precedes `run`; only the archive RECEIPT reads `host`, after the act); pin as above | FIXED — same | FIXED — same |
| The book spread's Takes sheet (`SpreadBookView` → `TakesBoardView`) | FIXED — it IS the Takes board's model | FIXED — same | FIXED — same |
| Write's take panel (`EditorView` → `WriteTakesPanel`, its own `TakesViewModel`, `writePanelBlockID` set): card ⋯, archived card's Delete, ⌘⇧A | FIXED — same model door; the panel's coordinator is the post's ONE coordinator, so Write's own pending typing flushes too | FIXED — `thePanelsArchiveKeyKeepsHerWords…` | FIXED — same model door |
| The book Index's take panel (`BookIndexView` → `WriteTakesPanel`) | FIXED — the panel above | FIXED — same | FIXED — same |
| Write's full-document editor | N/A — no lock door | SAFE — `archiveCaretTake` (⌘⇧A) awaits `autosave.flushNow()` on the post's one coordinator before `archiveVariant` | N/A — no delete-take door |
| Compare · Canvas · Read ▸ edit · Blocks · the book Index's edit model | N/A — no door reaches these ops (grep) | N/A | N/A |
| The MCP door (`lock_take` / `archive_take` / `delete_take` — not her door, the same op class) | SAFE — the pre-act flush of every open post (VX-246 U3, `MCPWriteTools…flushesHerEditorFirst`; record `vx-246-mcp-door-fixes-ai-docs.md` U3) | SAFE — same | SAFE — same |

**Listed for the orchestrator, NOT widened (a door met whose op reads `working_text` rows into something lasting with no flush):**
- **`TakesViewModel.toggleSeal()`** — the boards' Seal: the Takes bar's Seal button (`TakesBottomBar`), and the routed `.toggleSeal` handled by `TakesBoardView` and `LensesBoardView` (so ⌘K / File ▸ Seal on a board reaches it, not `ShellActions.toggleSeal`'s flushing fallback). It runs `run { lockPost }` with no flush: `sealPost` → `autoCommitDirtyVariants` savepoints the ROWS (without her pending words), then the sealed post refuses her autosave → stranded, exactly this ticket's class one door over. Write's own seal (`EditorViewModel.toggleSeal`) flushes first. Proposed: the same flush-first at `TakesViewModel.toggleSeal`'s seal direction (a new ticket or a batch-2/3 rider — the orchestrator's call).


#### THE REVERTS, named before either is applied (both run in the WINDOW against products built headless here)

The tree is committed at `54faf94bb` (all code; later commits are this record only). Each revert is applied to the worktree, built headless into its OWN DerivedData, and restored at once with `git restore --staged --worktree <file>` (`git diff` empty after) — so the window runs `test-without-building` against a product whose code IS the reverted code, and no revert sits in the worktree during the window. None of these pins reads a source file at run time.
- **R-966** — `App/Variorum/Variorum/Registry/ShellActions.swift`: delete the two lines `            await session.flushEveryOpenPost()` (in `structuralUndo`'s `Task` and in `structuralRedo`'s `Task`). Product: `App/Variorum/DerivedData/vx982-b1-r966`.
- **R-324** — `App/Variorum/Variorum/Features/Takes/TakesViewModel.swift`: delete `        guard await landTypingBeforeFreezingATake() else { return }` in `archiveTake` and in `deleteTake`, and the three-line `if locked { guard … }` block in `setTakeLocked` (the helper stays, uncalled). Product: `App/Variorum/DerivedData/vx982-b1-r324`.

**Both revert products BUILT and the worktree RESTORED (NO REVERT IN FLIGHT):** R-966 applied → `build-for-testing` into `DerivedData/vx982-b1-r966` "TEST BUILD SUCCEEDED" → `git restore --staged --worktree` → `git diff` empty, both flush lines back; R-324 the same into `DerivedData/vx982-b1-r324` → restored, `git diff` empty, the three call lines back. The green product `DerivedData/vx982-b1` re-built at the tip after both restores ("TEST BUILD SUCCEEDED").

#### WINDOW PLAN (batch 1 — for the orchestrator's GO; the implementer runs it in the foreground under the held claim)

**(1) The tree and the products.** Code tip `54faf94bb` (every later commit is this record only). All three products sit in this worktree's `App/Variorum/` and are run with `test-without-building` (no build in the window):
- GREEN — `DerivedData/vx982-b1` (the tip's code);
- R-966 — `DerivedData/vx982-b1-r966` (the tip minus R-966's two lines — THE REVERTS above);
- R-324 — `DerivedData/vx982-b1-r324` (the tip minus R-324's three call sites).
Before the first leg: `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"` read by PATH (the test host is the dev-store Debug app; zero dev instances; her app is never touched). Each leg logs to the scratchpad and is waited on with a foreground poll (`grep -q '\*\* TEST' $LOG && break; sleep 5`, repeated past the Bash timeout); read the "Test run with N tests in M suites" line AND the `skipped:` lines; "Executed 0" is no verdict.

The common prefix (zsh, from `App/Variorum`):
```
run() { local dd=$1 log=$2; shift 2; xcodebuild test-without-building -scheme Variorum -destination 'platform=macOS' -derivedDataPath DerivedData/$dd ${@/#/-only-testing:VariorumTests/} > $log 2>&1; print "EXIT=$?" >> $log; }
```

**(2) Leg A — the green pass (GREEN product).** Every new pin and every suite that drives a changed door or its flush family:
```
G=(UndoDoorFlushFirstTests TakeDoorFlushFirstTests DestructiveUndoWarningTests UndoWarningWordsTests BlockDeletionAndRedoTests StatusCenterTests DocumentImportDoorTests TagAndFolderTests VX385PoolQuietReceiptTests TutorialDeletionActsTests TutorialStructureActsTests TutorialTakesActsTests TakeCardDoorTests TakeCardMenuTitleTests ShowTakeDoorTests ArchivedListingTests TakeLabelFaceTests BlockHistoryPaneTests RestoreFlushFirstInsuranceTests OutsideWriteRingEndTests CopyDoorFlushTests BranchDoorFlushTests AutosaveCoordinatorTests)
run vx982-b1 $LOG_A $G
```
Expected: all GREEN — about **194 tests in 23 suites** (counted from `@Test` lines; parameterized or nested suites can move the reported number a little — read it). The 7 new pins among them (3 + 4). The WIDE sweep — every suite that references `ShellActions` (~50 types) or `TakesViewModel` (~100) — is left to the run's merge gate (the whole Mac target), not this window.

**(3) Leg B — revert R-966 (R-966 product).** `run vx982-b1-r966 $LOG_B UndoDoorFlushFirstTests DestructiveUndoWarningTests TakeDoorFlushFirstTests`.
- Predicted RED, exactly the three `UndoDoorFlushFirstTests`: (i) `anUndoUnderPending…` — row = "First sentence. rewritten", no quiet savepoint, a second take (the `'conflict'` card), the slots line (4 issues); (ii) `theSameRaceAsks…` — never asked, no "cancelled", still pending, row = the seed, one block, depth 0, redo 1, a card (≈8 issues); (iii) `aRedoUnderPending…` — row = "First sentence. Indeed. Second one.", no savepoint, a card, the slot texts (4 issues; the block-ids line holds).
- Predicted GREEN: `DestructiveUndoWarningTests` 7/7 (nothing pending — the old door is its own baseline), `TakeDoorFlushFirstTests` 4/4.

**(4) Leg C — revert R-324 (R-324 product).** `run vx982-b1-r324 $LOG_C TakeDoorFlushFirstTests UndoDoorFlushFirstTests TakeCardDoorTests`.
- Predicted RED, exactly the four `TakeDoorFlushFirstTests`: Lock — row, savepoint, still pending, a refusal on the line (4); Archive — row, pending, refusal (3); Delete — row, pending, refusal, Put back's text (4); the panel's ⌘⇧A — row, pending, refusal (3).
- Predicted GREEN: `UndoDoorFlushFirstTests` 3/3, `TakeCardDoorTests` 16/16.
- **THE PROBE RULE (the brief's):** a `TakeDoorFlushFirstTests` probe that stays GREEN under R-324 DISMISSES its door as HOLLOW — first re-run that one test once on the R-324 product (a loaded host can let the 500 ms debounce fire before the door and fake a green); if it is green again, the door's call line comes out of `TakesViewModel` in a follow-up commit, its pin is kept as a guard, and the record says DISMISSED AS HOLLOW.

**(5) Leg D — VX-608's confirmation (GREEN product).** `xcodebuild test-without-building -scheme Variorum -destination 'platform=macOS' -derivedDataPath DerivedData/vx982-b1 -only-testing:VariorumTests/DestructiveUndoWarningTests -test-iterations 10 > $LOG_D 2>&1` (the flag is in this Xcode's `xcodebuild -help`). Expected: 10 iterations, every one 7/7 GREEN, `redoNeverAsks` included.

**(6) Leg E — the acceptance walk (USE; the dev-store Debug build `App/Variorum/DerivedData/vx982-b1/Build/Products/Debug/Variorum.app`, `Tools/WalkKit/` — `keys.sh` for every key, `click.sh` for the pointer, the guard order; captures to `notes/plans/walk-shots-vx982-b1/` — gitignored by the `walk-shots-*/` pattern; both voices).** Preconditions: her app absent (the guard's exit 3 otherwise — the coordinator's arrangement), zero dev instances, the What's New sheet dismissed after launch, `defaults read io.lduarte.Variorum.debug appearanceChoice` and the voice READ first and restored last, no `mcp__variorum__*` call, `git status --porcelain` clean at release.
- **Fixture:** one note holding "First sentence. Second one." (staged through the Bookcase's quick-entry band — synthetic typing into Write's editor drops characters; one character landing is all a row needs).
- **W1 — type, then ⌥⌘Z inside the debounce.** Write: divide at "Second" (the menu's Divide), click at the end of the first block, then ONE `keys.sh` call: `keystroke "x"` · `delay 0.1` · `keystroke "z" using {option down, command down}`. Expected: the A12 confirm "Undo Divide?" appears (an AppKit modal — `screencapture -R` its frame, read `value of static text 1 of window 1`, press `button "Undo"` by name); the note reads one block; Takes (⌘2) shows no second take on it (no ⑂2); the block's History & Lineage shows a quiet moment holding "First sentence.x". (On the old door: no dialog and a `'conflict'` card — her bundle's "to know" line.)
- **W1b — type, then ⇧⌥⌘Z inside the debounce.** In the one block, ONE `keys.sh` call: `keystroke "y"` · `delay 0.1` · `keystroke "z" using {shift down, option down, command down}`. Expected: two blocks again, no card, the quiet moment holds the typed "y".
- **W2 — type, then Lock inside the debounce.** Takes (⌘2): make a spare take on a block (⌘T), click into the spare's pane; read the AX path of its card's ⌄ menu button ("This take's acts") with `entire contents` BEFORE the timed act; then ONE `keys.sh` call: `keystroke "z"` · `delay 0.1` · click that menu button · `delay 0.15` · `click menu item "<the lock row>"` of its menu. Expected: the take locked; its text ends in her "z"; History's newest quiet moment holds it; no "Unsaved changes couldn't be written" line. **If the menu chain cannot be made inside 500 ms** (the evidence says so: the lock's moment lacks the "z"), the row is walked with ⌘⇧A instead — `keystroke "z"` · `delay 0.1` · `keystroke "a" using {command down, shift down}` — and the archived listing's card shows the "z"; the record says which road ran.
- One capture per row per voice: Terminal, then Study (voice flipped through Settings by AX — the README's 18k facts), the geometry re-read after the flip.

**(7) Minutes, honestly.** Leg A ≈ 8 (the tutorial suites are the slow part; host launch ≈ 1); Leg B ≈ 3; Leg C ≈ 3 (+2 if a probe needs its re-run); Leg D ≈ 3; Leg E ≈ 40 (fixture ≈ 8, W1+W1b ≈ 8 per voice, W2 ≈ 8 per voice, restore ≈ 5). Hosted total ≈ 17–20; with the walk ≈ 60.

#### SELF-ASSESSMENT (the implementer, before the window)

- **Least sure of — the probes and pins are TRACED red, not OBSERVED red.** Nothing hosted ran in this session. The mechanisms are read line by line (the guards in `Operations.editableVariant`, `wouldInsure`, `autosave`'s rescue arm, `AutosaveCoordinator`'s keep-pending), but legs B and C are the first time any of the seven pins meets a red. The one honest way a revert could read green falsely: every pin's "pending" is the harness's REAL 500 ms debounce, and a door's two runner turns must finish before it fires; on a loaded host the debounce could win and the old road would land her words first. Hence the re-run rule in leg C before any dismissal (and the same reading for leg B).
- **A reading, flagged for the architect (not product invention — the words are existing copy):** the three take doors CONSULT the flush (`flushPendingText`'s contract: a write that will not land refuses the act with "Unsaved changes couldn't be written — resolve that first, then retry."). A-982-1's undo door does NOT consult. Why they differ: after an undo the take is still editable, so the guarded autosave is a net beneath; Lock, Archive and Delete make the take refuse every write, so there is no net — an act that proceeded would freeze or bury the take with her words stranded. The cost: while ANY take on the note holds a refused write (a remote seal or lock landed mid-typing), these three doors refuse — the board's divide/split doors already behave so. If the architect prefers A-982-1's not-consulted posture, it is one line per door (`_ = await flushPendingText()`).
- **Unlock is untouched by design:** a refused write is exactly what an Unlock lets land again; gating Unlock on the flush would deadlock it.
- **`flushEveryOpenPost` on every ⌥⌘Z / ⇧⌥⌘Z press** calls `flushNow` on every open note's coordinator, and a clean coordinator's `flushNow` still notifies its settled observers (each surface's "apply a deferred projection" cue). The MCP door already pays this on every wire act; ∝ the notes open (P1). Recorded, not measured.
- **PROVISIONAL readings:** none. A-982-1 is built as ruled; VX-324's fix adds no words.
- **Stopped cells:** none. No `Sources/VariorumCore/` (outside a test), `Operations/`, `Sync/` or `App/Variorum/Shared/` line changed.
- **Listed for the orchestrator rather than widened:** `TakesViewModel.toggleSeal()` (the boards' Seal) seals with no flush — the same stranding one door over (piece 3's section). VX-608's disposition (already fixed by `c5cd4d9bc` — the ticket's red predates that fix).
- **MOBILE PARITY:** nothing mobile-visible; the phone's undo door already flushes first (piece 2's section).

### BATCH 1 ADJUDICATION (the orchestrator, 2026-12-03 — repo-first, before the window and before batch 2 spawns)

Verified, not trusted: eight commits `c4b831fed…1cb3e06d4` on the branch, pushed, tree clean; the product diff read whole — two lines in `ShellActions.swift` (one `await session.flushEveryOpenPost()` in each door's `Task`, after the latch's `defer`, before the warning read and before the re-apply) and one private helper plus three call sites in `TakesViewModel.swift`; no line under `Sources/VariorumCore/` outside `Tests/`, none under `App/Variorum/Shared/`. `c5cd4d9bc` is an ancestor of this tip and `DestructiveUndoWarningTests` carries its compound settle. `TakesViewModel.toggleSeal` read: `run { lockPost }` with no flush, as reported. Three products on disk (3.1 GB each).

1. **VX-608 → ALREADY FIXED by `c5cd4d9bc` (the pin, never the product). SUSTAINED.** No product change in this run. The new headless pin (`RedoStackTests.aRedoAfterAnInsuredUndoReAppliesTheDivide`) stays as the core half's proof. The ticket closes at the merge on leg D's ten iterations.
2. **VX-966 → built as ruled (A-982-1). SUSTAINED.** For the ladder's eye, recorded and not changed: `flushEveryOpenPost` calls `flushNow` on clean coordinators too, and a clean `flushNow` still notifies its settled observers; `flushPendingTypingBeforeRound`'s dirty-only walk is the cheaper sibling. The wire's door pays the same on every act.
3. **A-982-4 (VX-324): the three take doors CONSULT the flush; Unlock is not gated. RULED as built.** After an undo the take is still editable and the guarded autosave is a net beneath, so A-982-1 does not consult. Lock, Archive and Delete leave a take that refuses every write, so there is no net: a door that went ahead would freeze or bury the take with her words stranded. The refusal is the board's own standing contract and sentence (`flushPendingText`, the divide and delete-block doors'), no new words. In HER BUNDLE as a line to know.
4. **The boards' Seal → VX-1173, minted and seated under VX-982.** It is this unit's class one door over (a door that freezes text without landing her typing), so the sweep is not closed without it. Batch 1's implementer ended at about 483k tokens — at the cutover guideline — so the cell goes to the NEXT fresh session as its piece 0, probe first, with batch 1's own acceptance sentence. Told to her the same turn; hers to redirect.
5. **The window.** The hosted legs A–D run on the three prebuilt products with `test-without-building`: no edit, no build, no revert in the tree. They are the orchestrator's hands (verification), not a resumed implementer's. Leg E's rows (W1, W1b, W2) join the run's ONE acceptance walk after batch 3, as forecast to dec3. The revert legs' one false reading — a loaded host letting the real 500 ms debounce fire before the old door, a green under revert — is met by the plan's re-run rule before anything is called hollow.
6. **Disk:** each batch leaves about 9 GB of products. A batch's revert products are deleted when its window closes green; the green product is kept until the next batch's build replaces it.

### BATCH 1 — THE WINDOW (claim `vx-982`, 2026-12-03 11:58:02–12:01:21, dec3's GO; the orchestrator's hands; `test-without-building` on the three prebuilt products at `54faf94bb` — no build, no edit, no revert in the tree)

**UNIT CLOSED — batch 1, pending the ladder.** Every PENDING line of the BATCH 1 RECORD above is answered here.

- **Leg A, the green pass (`vx982-b1`):** "Test run with 194 tests in 23 suites passed after 38.932 seconds", TEST EXECUTE SUCCEEDED, 23 suite-pass lines, no issue. The seven new pins among them.
- **Leg B, revert R-966 (`vx982-b1-r966`):** "Test run with 14 tests in 3 suites failed … with 16 issues" — RED exactly the three `UndoDoorFlushFirstTests`, at the predicted counts: `anUndoUnderPendingTypingKeepsHerWordsInTheSavepointAndMintsNoCard` (4) · `theSameRaceAsksTheConfirmAndACancelKeepsHerWordsSaved` (8) · `aRedoUnderPendingTypingKeepsHerWordsInTheSavepointAndMintsNoCard` (4). `DestructiveUndoWarningTests` 7/7 and `TakeDoorFlushFirstTests` 4/4 green. **VX-966's pins are red on the old door, by run.**
- **Leg C, revert R-324 (`vx982-b1-r324`):** "Test run with 23 tests in 3 suites failed … with 14 issues" — RED exactly the four `TakeDoorFlushFirstTests`, at the predicted counts: Lock (4) · Archive (3) · Delete with Put back (4) · the panel's ⌘⇧A (3). `UndoDoorFlushFirstTests` 3/3 and `TakeCardDoorTests` 16/16 green. **All three of VX-324's doors are CONFIRMED by run; none is dismissed.** The ticket's evidence label moves from Suspected to Confirmed.
- **Leg D, VX-608 (`vx982-b1`, `-test-iterations 10`):** `DestructiveUndoWarningTests` — every test started through "repetition 10", "Test run with 7 tests in 1 suite passed", no issue. `redoNeverAsks` held ten of ten.
- No revert-leg green appeared, so the debounce-load re-run rule was never needed. No "Restarting after unexpected exit" in any log; zero Variorum instances before and after; no Problem Reporter; no new `.ips`; the worktree's porcelain clean. The two revert products are deleted (6.2 GB); `vx982-b1` stays until batch 2's build replaces it.

## VX-967 — THE TRACE AND HER CHOICE

**The trace (the orchestrator's read, 2026-12-03; code only, nothing run).** `TakesBoardView.articleMeasure` is 680 pt at rest and `680 + 16 + rail width` while the margin rail is engaged (`articleMeasure(engagedRailWidth:)`; the 13b 3F rule D2/AD-6, pinned by `TakesBoardTests` — 680 at rest, 932 with a one-column 236-pt rail). The composition is centred (`.frame(maxWidth: articleMeasure, alignment: .leading)` then `.frame(maxWidth: .infinity)`), so engaging the rail moves the prose's left edge LEFT by half the added width — 126 pt with a one-column rail — and the header's control line with it. `railEngaged` is true in margin grid while a fan is expanded, and with follow-the-scroll ON whenever the note has ANY fanned block. So the first fan a note ever gets under follow-the-scroll (her ⌘T, an AI's `add_take`, a sync's take, a rescue's `'conflict'` take) flips the measure at once. The file carries no `.animation` and no `withAnimation`: the move is a jump. The same jump happens in plain margin grid every time the first fan opens and the last closes — that one is the rule as designed.

**The options put to her:**
- (a) Leave it. It is the margin grid's ruled composition: at rest the page sits where Write puts it, and the rail takes room only while a fan is there. VX-967 closes as designed.
- (b) Ease it. Same rule, same places; the column glides to its new place instead of jumping (none under Reduce Motion). Applies wherever the rail engages or lets go.
- (c) Keep the prose still. The article keeps its left edge and the rail takes its room to the right, so the composition is no longer centred while engaged. A larger change to D2's look; needs a narrow-window rule.
- (d) Under follow-the-scroll, always keep the rail's room in margin grid, fans or not. Nothing moves when the first fan arrives; a fan-less note then sits off-centre in that posture, against D2's "never shift for an empty reserve".

Recommended: (b). **Her answer: PENDING.** Batch 4 builds nothing before it.

### BATCH 2 RECORD (the implementer — Opus, xhigh; opened 2026-12-03)

**Not done (said first; kept current):** no hosted test has RUN — every hosted pin's green and every red-by-revert cycle is PENDING the orchestrator's window (no stage, no `xcodebuild test` in this session). NO REVERT IN FLIGHT.

**Required reading, done in this session (never delegated):** CLAUDE.md and the loaded canon; this file's KICKOFF, THE ROSTER, THE BATCHES, THE CONSTITUTION, ENVIRONMENT TRAPS, HER BUNDLE, the BATCH 2 BRIEF, the BATCH 1 RECORD (piece 3, THE REVERTS, the WINDOW PLAN, the self-assessment), BATCH 1 ADJUDICATION, BATCH 1 — THE WINDOW; `notes/SessionResiliencyProtocol.md`; `notes/OperationContracts.md` whole; `notes/SurfaceContracts.md` "The note"; `notes/TEXTKIT2_NOTES.md` whole; `notes/plans/fixes/vx-849-typed-over-rescue.md` FOR A LATER READER, batch 3's sweep table and corners G1 · G3 · R1, THE SWEEP FIX; `notes/plans/fixes/vx-849-ladder-round1.md` (findings and concurrences).

**LIVE STATUS (this batch's lines; flipped in the same commit as each piece; every unverified claim PENDING)**

| Piece | Member | Status |
|---|---|---|
| 0 | VX-1173 — the boards' Seal (`TakesViewModel.toggleSeal`): probe first, then the class sweep over every door reaching `lockPost` / `sealReading` | DONE (built; runs PENDING the window) — 0a the probe + the Unseal guard on the PRE-FIX board (`17c7abfea`, the red-on-old SHA); 0b flush-first in the seal direction + the sweep table (this commit; incremental `build-for-testing` green). Red by revert R-1173: PENDING the window. **ONE CELL STOPPED (no code): the book's Seal door is UNSAFE by trace — STOP-AND-RETURN, below** |
| 1 | VX-972 — `TakesViewModel.paneEdited` and `CanvasViewModel.paneEdited` adopt `PaneTextAuthority.shownTextIfKnown` | DONE (built; runs PENDING the window) — 1a the two pins on the PRE-FIX boards (`dfefa8eb1`, the red-on-old SHA); 1b the two adoptions (this commit; incremental `build-for-testing` green). Red by revert R-972 and G3's suites green unmodified: PENDING the window |
| 2 | VX-968 — the ring-end confirmation's face-only race: pin first; red ⇒ STOP AND RETURN with the proposed fix | **STOPPED at the brief's return point — the corner is RED.** The pin (this commit) is deterministic and RED by trace; RED OBSERVED headless on byte copies of the two deciding files (the instrument, below); the hosted run PENDING the window (predicted RED). The proposed fix is returned to the architect, NOT built |
| 3 | Headless `build-for-testing` (`DerivedData/vx982-b2`) · the revert products · WINDOW PLAN · self-assessment | NOT STARTED |

#### Piece 0 — VX-1173: the boards' Seal (probe first)

**The trace (inputs → wrong state), on this tree.** The Takes bar's Seal (`TakesBottomBar`) and the routed `.toggleSeal` on the Takes and Lenses boards (`TakesBoardView`, `LensesBoardView` — so ⌘K and the note menus reach it on a board, never `ShellActions.toggleSeal`'s fallback) all call `TakesViewModel.toggleSeal()`, which runs `run { lockPost }` — `run` is flush-free by design. She types in a take's pane → `paneEdited` → `autosave.record(take, text, basedOn:)` (pending, the real 500 ms debounce) → she presses Seal inside it → `lockPost` → `sealPost` → `autoCommitDirtyVariants` savepoints each dirty live take from its ROW (her words are not on it) → `locked = 1`. Her debounce fires → `Operations.autosave` → `editableVariant` → `ensurePlacementUnlocked` throws `lockedPost` → the coordinator puts the entry back (keep-pending) and reports the error. Her words: on screen, in memory, NOT in the store — not on the row and not in the seal's quiet savepoint; a quit or remount drops them. The class is VX-324's, one door over. Predicted RED on the old door — NOT yet observed (hosted; the window's).

**The probes (hosted; `TakeDoorFlushFirstTests`, beside batch 1's four; committed on the PRE-FIX board at piece 0a):**
- `sealingTheNoteSheIsTypingInKeepsHerWordsOnTheRowAndInTheSealsSavepoint` — the fixture's spare take typed into (pending), `toggleSeal()`, then `flushPendingText()` to land whatever can still land → sealed, the row = her words, the take's last quiet savepoint = her words, nothing pending, no refusal. Predicted RED on old: row, savepoint, still pending, a refusal on the line (4 issues; "the seal landed" holds both sides).
- `unsealingWithARefusedWritePendingActsAndHerWordsThenLand` — a GUARD (green on both sides): typing pending, the note sealed from elsewhere (`lockPost` direct — a remote seal mid-typing), her flush refused, the board re-adopts (sealed) → `toggleSeal()` UNSEALS with the write still pending → her flush then lands her words. Pins "Unseal is never gated" (A-982-4's Unlock reason: it is the road that lets a refused write land).

#### Piece 1 — VX-972: Takes and Canvas adopt `shownTextIfKnown`

**The trace (inputs → wrong state).** `TakesViewModel.paneEdited` builds the edit's `old` as `authority.shownText(variantID:, storeText: currentStoreText(variantID:) ?? "")`, and `CanvasViewModel.paneEdited` as `authority.shownText(variantID:, storeText: storeText(blockID:variantID:) ?? "")`; `old` is both the churn cost's base and the guarded autosave's snapshot (`record(…, basedOn: old)`). On a take the board's projection does not carry (minted after its last delivery) with no live holding and no buffer, `old` is a FABRICATED `""`: `Operations.autosave(…, expectedText: "")` finds the row holding the take's words ≠ `""` → RESCUES: her text keeps the row and the take's own stored words become a `'conflict'` take nobody displaced. `PaneTextAuthority.shownTextIfKnown(variantID:storeText:)` answers nil exactly when nothing knows (no live holding, no buffer, no stored text), and nil is the coordinator's "no snapshot" — the unguarded write. Identical to `shownText` wherever anything is known, so every KNOWN snapshot (G3's) is byte-unchanged.

**Production reach: none today.** A pane renders from its board's projection (a Takes cell or a canvas card exists only for a projected take), so no production door reaches `paneEdited` on an unprojected take — the same reach THE SWEEP FIX recorded for Compare. No door is invented to reach it; each pin calls `paneEdited` directly.

**The pins (hosted; `PaneSnapshotIfKnownTests`, NEW; committed on the PRE-FIX boards at piece 1a):** one note, one block; the board adopts its projection, THEN `branchVariant` mints a take carrying the block's text (the projection does not carry it — asserted as a fixture line); `paneEdited` on that take; her write lands; the block's takes are read.
- `aKeystrokeOnATakeTheTakesBoardHasNotSeenMintsNoCard` — the Takes board model. Predicted RED on old: the takes are [chosen, branch, a third], and a `'conflict'` take exists (2 issues).
- `aKeystrokeOnATakeTheCanvasHasNotSeenMintsNoCard` — the canvas model, the same staging. Predicted RED on old: the same 2 issues.
(A blank take would be HOLLOW here: its row is `""`, the fabricated snapshot matches, nothing rescues — hence the branch.)

**The fix (A-982-4's shape, built pending the window's red).** `App/Variorum/Variorum/Features/Takes/TakesViewModel.swift`: `toggleSeal()` calls `landTypingBeforeFreezingATake()` — the board's pending-text contract `flushPendingText()` — first when SEALING (`!projection.sealed`); a write that still will not land refuses the act in the board's standing words ("Unsaved changes couldn't be written — resolve that first, then retry."). Unseal is untouched: it is the road that lets a refused write land (pinned by the guard). The helper's doc now names Seal beside Lock, Archive and Delete; no new words, no new helper.

**The class sweep — every door that reaches `lockPost` or `sealReading` × every host that draws it (grep of the Mac app, the phone and the core for `lockPost(` / `sealReading(` / `sealPost(` callers):**

| Door · host | Reaches | Verdict |
|---|---|---|
| The Takes bar's Seal button (`TakesBottomBar`) on the Takes board (`TakesBoardView`), the book spread's Takes sheet (`SpreadBookView` → `TakesBoardView`) and the Lenses board (`LensesBoardView`) | `TakesViewModel.toggleSeal` → `lockPost` | FIXED — `sealingTheNoteSheIsTypingIn…` (one model door, host-independent: the flush precedes `run`) |
| The routed `.toggleSeal` (⌘K, File, the note menus) with the Takes or Lenses board mounted (`TakesBoardView`/`LensesBoardView` handle it) | `TakesViewModel.toggleSeal` | FIXED — the same door and pin |
| Write's take panel (`WriteTakesPanel`, its own `TakesViewModel`) | the panel passes `.toggleSeal` on (`return false` — "the NOTE's own commands") → the router's next handler, Write's (`CommandRouter.dispatch` walks handlers until one takes it); the panel draws no Seal button (`TakesBottomBar` is hosted by the two boards only) | SAFE — Write's own door, next row |
| Write's own Seal (`EditorView`'s routed `.toggleSeal`, `CommitBar`'s note menu → `EditorViewModel.toggleSeal`) | `finalizeWork()` then `autosave.flushNow()` on the post's ONE coordinator (`session.autosave(forPost:)` — the panel's and Write's typing alike), then `lockPost` | SAFE — her pending typing on the note lands before the freeze. Posture recorded, not changed: it does not CONSULT the flush (A-982-1's posture); a write that will not land was already refused before the press, so the seal strands nothing that would have landed |
| The shell's fallback (`ShellActions.toggleSeal`) where no mounted surface handles the dispatch — Compare, Blocks, Canvas, Read's faces, the book's Index | `session.flushExistingAutosave(forPost:)` (the honest flush on the active post's one coordinator), then `lockPost` | SAFE — same mechanism and posture as Write's. A Compare peer column is another post: its typing is never under this seal |
| **The book's Seal (`BookStateDoors.open(.sealBook)` → the confirm → `perform(.sealBook)`)** | `sealReading` → forks shared members, then `sealPost` on every member — insurance from the ROWS — with NO flush of any member's coordinator | **UNSAFE by trace — STOPPED, no code (the brief's STOP-AND-RETURN).** Below |
| The book's Finish (`lockReading`) and Unseal / Reopen | Finish freezes assembly, never text (`OperationContracts`, Book archive / sealReading: Finished = text editable); Unseal/Reopen freeze nothing | N/A to the class — her autosave still lands |
| The MCP door | no wire road seals a note or a book (Seal is hers alone — AppSpec §12) | N/A |
| The tutorial seeders (`TutorialSeeder`, `MobileTutorialSeeder`) | `lockPost` on freshly seeded content, inside the seeding transaction road | N/A — nothing typed exists |
| The phone (read only): the note's ⋯ sheet Lock (`MobileEditorViewModel.lockNote`) | `guard await flushPendingText() else { return }` then `lockPost`; `unlockNote` not gated | SAFE — already A-982-4's exact shape (flush first, consulted; Unlock free). The phone has no book Seal door (its book details carry Finish only) |

**THE STOPPED CELL — the book's Seal door (STOP-AND-RETURN; nothing built).** The trace: `BookStateDoors.perform(.sealBook)` runs `ops.sealReading(readingID)` straight after the confirm, through the runner, with no flush. Inside: shared members are forked in place first (the fork copies the member's ROWS), the finish runs, then `sealPost` on every member — `autoCommitDirtyVariants` from the rows — and `locked = 1`. A member note with her typing still in its coordinator's debounce then: (a) a SOLELY-membered or owned note — her autosave refuses `lockedPost`, keep-pending: her words reach neither the row nor the seal's savepoint (VX-1173's exact stranding); (b) a SHARED member — the sealed book holds a fork made from the rows without her words, while her write lands on the original (which lives on, unsealed, elsewhere): no loss, but the sealed edition lacks her last words. Reach: the confirm is a sheet over its window, so her typing must precede the door in that window — type, the door, the confirm's default button inside the 500 ms debounce (keyboard-fast) — or come from another window (her note in Write in one window, the book's confirm in another: easily inside the debounce). Proposed shape for the architect (not built): flush first at `perform(.sealBook)` — either every open post (`session.flushEveryOpenPost()`, A-982-1's road, ∝ the notes open) or the book's members' open coordinators — and whether it CONSULTS (A-982-4: a freezing door consults; the refusal would need the book door's words — `BookStateCopy` has none for this today, so the wording is hers or a reuse of the board's sentence). Files it would touch: `App/Variorum/Variorum/Features/Readings/BookStateDoors.swift` only (no `Shared/`, no `Operations/`). A hosted probe would be `BookStateDoors.perform(.sealBook)` with a member's typing pending in its coordinator (red predicted: the member's row and savepoint lack her words; pending; for a shared member, the book's fork lacks them).

**Met while sweeping, NOT widened (a door whose op copies `working_text` rows into something lasting with no flush):** the book's Own door (`perform(.ownBook)` → `setReadingOwned(true)` forks every member also membered elsewhere from its rows, no flush — her pending words land on the original, the owned book's fork lacks them; the same shape as the book Seal's shared-member arm). For the orchestrator's ticket pass.

**The fix (built pending the window's red) — Compare's worked adoption, twice.** `TakesViewModel.paneEdited` and `CanvasViewModel.paneEdited`: `let shown = authority.shownTextIfKnown(variantID:, storeText: <the board's stored text, nil when its projection does not carry the take>)`; the churn cost is built from `shown ?? ""` (exactly the old `old`); the coordinator is handed `basedOn: shown`. Every KNOWN snapshot is byte-identical to before (`shownTextIfKnown` = `shownText` whenever a live holding, a buffer or a stored text exists), so G3's rescue is untouched — `OutsideWriteRescueCompositionTests` (its Takes and Canvas gap-keystroke pins included) and `PaneTextAuthorityTests` run UNMODIFIED in the green pass. The two edited comments were brought to the comment rule as they were rewritten (the batch/round ids they carried are gone; the rule they state is kept). The TOC model and the book Index take `oldText` from the pane itself (always known): N/A, as THE SWEEP FIX recorded.

#### Piece 2 — VX-968: the ring-end confirmation's face-only race (pin first) — RED; STOPPED, the fix proposed

**The trace (inputs → wrong state), on this tree.** All five ring owners (Takes/Lenses/Write's panel, Compare, Canvas, Read ▸ edit and the Blocks workbench, the book Index) end a ring through ONE seam, `OutsideWriteConfirmation.endRing` (grep: five call sites, no other). It spawns a main-actor `Task` that reads the take's row FRESH off the main thread (`storedText` — `Variant.fetchOne(db, key:)` on a pool reader), then, back on the main actor, asks `PaneTextAuthority.confirmsOutsideWrite`: the same live pane, nothing of hers UNLANDED (`isUnlanded`, G1), and the stored words ≠ what the pane holds (`liveHeld`). The corner: (1) an outside write lands while she paused (an AI's `edit_take`, a sync apply); (2) the owner adopts its delivery → suspicion → the confirmation spawned; (3) she types — `liveHeld` = her words, the record built on her holding (G3); (4) the confirmation's read takes its photograph (the outside words) and is still out when (5) her write starts AND lands (a debounce firing or any flush door): the guarded autosave rescues — her words keep the row, the outside words become the `'conflict'` take — and the write's turn ends (`isUnlanded` false); (6) the read returns its photograph and the confirmation resumes: same pane ✓, nothing unlanded ✓, photograph ≠ her holding ✓ → CONFIRMED → the owner's `blur()` → her ring ends mid-typing, though the row holds exactly what her pane holds. Data-safe (G3): the pane adopts her own landed words, the outside words sit on the card. Every other ordering keeps the ring: a read after her landing reads her words (dispelled); a resume while her words are pending or in flight declines (G1).

**The pin (hosted; `OutsideWriteConfirmationRaceTests`, NEW, committed here; deterministic — no sleep decides an order):** `aConfirmationWhoseReadPredatesHerLandedWriteLeavesTheRing` (the Takes board, `takes-main`, an on-disk pool store). The confirmation's read is HELD inside SQLite: `ConfirmationReadHold` installs a profile hook (`Database.trace(options: .profile)`) on EVERY reader connection of the pool (as many concurrent reads as `maximumReaderCount`, held open together so each lands on its own connection) and, once armed for the take, blocks the FIRST by-key read of that take as its statement finishes — after the row is read, inside the read, before it returns; the writer is never hooked (WAL: her write commits past the open reader). Staging: focus the ring (holding the base text) → the AI's `editTakeUnderInsurance` → read the delivery → arm → ONE main-actor turn: `adopt(delivery)` (suspicion, confirmation spawned) + `paneEdited` (her keystroke) → wait until the hold holds (fixture: the held statement IS `SELECT * FROM "variant" WHERE "id" = ?`, the confirmation's — the only app road issuing it) → `await coordinator.flushNow()` (her write starts and lands; fixtures: nothing unlanded, her words on the row, the AI's on the card) → release → assert the ring STAYS for 0.4 s. **RED TODAY (predicted for the window): the ring ends — 1 issue; every fixture line green.** It is NOT in the green pass; it has its own window leg.

**THE INSTRUMENT (headless red, no stage — the VX-849 method):** byte copies of the committed `Surface/PaneTextAuthority.swift` and `Surface/OutsideWriteConfirmation.swift` in an UNTRACKED scratch folder of the core test target (`Tests/VariorumCoreTests/ScratchVX968/`), a minimal owner stand-in (`isUnlanded` as a set; her write as the core's guarded `Operations.autosave`), the same read hold, an on-disk keyed pool store (`AppDatabase.openStore(at:custody: .inMemory())`). `swift test --filter ScratchConfirmationRaceTests`: **HELD → `✘` exactly the ring line** — "ringEnded=true stored=<her words> cards=[<the AI's words>] caught=SELECT * FROM "variant" WHERE "id" = ?" (the hook caught exactly the confirmation's statement; the rescue and the row as predicted); **CONTROL (the same staging, no hold, the confirmation let run while her keystroke is pending) → `✔` the ring stays.** An observation from the first run, before the control waited: with NO hold and only 50 yields before her (synchronous) write, the unheld read was still out across the write and the ring ended too — the window is the read's whole flight, not a theoretical instant. Copies verified byte-identical (`cmp`) before deletion; the folder deleted; `git status` clean of it.

**STOP AND RETURN — the proposed fix (NOT built; the architect rules):**
- **(A) RECOMMENDED — app-side, no `Shared/` line: confirm only if she has not edited the live pane since the suspicion.** `PaneTextAuthority` keeps a count of the live pane's edits (bumped in `bufferEdited` for the live take, re-based at a focus migration and a blur — beside `liveHeld`, the same kind of fact); `OutsideWriteConfirmation.endRing` captures it synchronously when it is handed the suspicion (before its `Task`), and the resume confirms only if it is unchanged, beside today's three conditions. Why it closes the corner EXACTLY: a suspicion requires nothing of hers unlanded, so any write of hers that lands inside the confirmation's window was recorded by a keystroke AFTER the suspicion — no such keystroke, no such landing. Why declining is safe whenever she did type: her edit is built on her holding (G3), so whatever stood on the row is rescued into a card by her own write (the ring's ruled posture for that composition — the VX-849 record's "B's road": the ring deliberately stays); an outside write landing AFTER hers brings its own delivery and its own suspicion, judged afresh. All five owners at once (one seam); Mac-only (`Surface/` is the Mac target's; the phone has no `PaneTextAuthority`), so the phone suites stay out of the gate. Files: `App/Variorum/Variorum/Surface/PaneTextAuthority.swift`, `App/Variorum/Variorum/Surface/OutsideWriteConfirmation.swift`. The pin above turns green; the standing seam suites (`OutsideWriteRingEndTests`, `OutsideWriteLivePaneTests`, `OutsideWriteRescueCompositionTests`, `PaneTextAuthorityTests`, `PaneOutsideWriteRuleTests`) must stay green unmodified. A text-equality variant (`liveHeld` unchanged since the suspicion) is smaller but leaves a type-and-revert sub-corner open; the count has none.
- **(B) The recorded shape — a per-take landing mark in `App/Variorum/Shared/AutosaveCoordinator.swift`** (a counter bumped as each write's turn ends), read by the confirmation before its fresh read and after; changed ⇒ decline. Closes the corner too, and also declines when ANOTHER surface's write on the take lands inside the window (which would have ended the ring correctly; that write's own delivery then ends it). Costs a `Shared/` line — the phone target joins the run's gate — plus a closure on `endRing` for the five owners.
- **(C) Leave it** (Low, face-only, data-safe by G3): the pin then becomes a recorded known issue (`withKnownIssue`) or is removed, and VX-968 closes as recorded.
No product behavior is decided by (A) or (B): the outcome is what every non-raced ordering already gives.
