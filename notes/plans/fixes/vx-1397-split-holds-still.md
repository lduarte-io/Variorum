# VX-1397 — Run: two notes side by side hold still

**STATUS: OPEN — kicked off 2026-12-23 under /architect-phase. Nothing is built yet. The run is in batch 0 (reproduce, measure, pin red, trace, propose).**
Run ticket: VX-1397 · Members (its sub-issues): VX-582, VX-328 · Branch: `vx-1397-split-holds-still` · Worktree: `~/dev/variorum-vx-1397` (the Pro) · PR: one, titled `VX-1397: …` · Stage: the wave's stage holder is the session `dec23-stage`; this run's claim name is `vx-1397` · Merge: not before 1.7 is released (the wave's rule); the run builds to ready-to-merge and queues.

## FOR A LATER READER

*(Written at the closeout. Until then the run is open and a successor reads this file whole.)*

## Resume (for a fresh orchestrator session)

Start in `~/dev/variorum` with `/architect-phase vx-1397`. Read this file whole, then `LIVE STATUS` at its end. The cast is the standing one: Fable orchestrates, Opus implements (`opus-implementer`) and cold-reviews (`opus-reviewer`), one at a time. The effort belongs to a wave with a stage holder (`dec23-stage`: every `xcodebuild test`, every Debug-app launch and every merge goes through it) and a wave coordinator (told at kickoff, at a waiting question, at a block, at a merge ask and at a stop). Her real library and `/Applications/Variorum.app` are never touched, and the Variorum MCP tools are never used.

## Members

- **VX-582** (Improvement, App shell, Medium): two notes side by side jump when the active side changes.
- **VX-328** (Bug, Library & sidebar, Medium): with a split open, the Library in the right pane draws past the divider and clips the left pane's header. Seen at VX-246's live round on the dev store, in both voices; never traced.

## Her words (dated; the run is built to these)

- 2026-10-21, her improvements note (on VX-582): "i really hate how the two notes side by side are such a mess right now... like the whole screen jerks because the chrome moves, not sure if it even remembers where you were, etc."
- 2026-12-21: "being able to have two notes open side by side better is also important (right now it jumps around, the top bar changes height as you switch active editors, you can't have anything but write open but that's not clear, it's a mess.)"
- 2026-12-21, of a list of requirements for the two-note experience: "I like the design requirements on the two-note experience."
- 2026-12-23: "I also don't get why the two notes side by side in write and takes is a design question".

Her complaint has three parts, and all three are in scope: (1) it jumps; (2) the top bar changes height; (3) "you can't have anything but write open but that's not clear".

## The requirements she approved (2026-12-21)

The list she liked is approved direction. Its wording was not hers, and the source wording stays in her private planning record; these are the same seven requirements in this run's words.

- **Q-1** Changing which pane is active never changes the geometry of either pane.
- **Q-2** Each pane keeps its own scroll place, selection and mode.
- **Q-3** The active pane is shown by colour, contrast or a quiet accent, never by a change of size.
- **Q-4** She can always tell what the inactive pane is showing.
- **Q-5** A mode that works side by side looks the same when its pane is not the active one.
- **Q-6** A combination that does not work side by side says so.
- **Q-7** Opening a side panel (an outline, an inspector) has predictable effects on the workspace.

## Done means

Repeated focus switches leave **the header's height, the first visible line, the selection, Find and undo** as they were, at both widths. And it is clear what the other pane is showing: she can tell which modes work side by side and which do not. The run is walked in the Debug app.

- "Both widths": a laptop-size window with each pane near its minimum, and a large-display window. The wave coordinator confirmed this reading at kickoff and said the line is its own; she has named no widths. If an answer turns on a width, she is asked.
- Q-7 is direction, and is outside the done line above. Batch 0 measures what a side panel does to a split today. A jump of the same class is fixed here; anything else is ticketed, and she is told which.

## What is in the app today (read at kickoff, 2026-12-23; code pointers, not yet measured)

The split was built at Phase 13f, batch 4 (`notes/plans/phase-13f-workspace.md`: the proposal, and "THE ARCHITECT'S RULING on the Batch 4 proposal").

- **The mount rule** (`Workspace/WorkspaceNavigation.swift`, `PaneMount`): exactly one pane, in exactly one window, mounts a live surface. Every other pane renders read-cheap. `RootView.paneDetail` is the fork: a live note pane is a `PostDetailView` (masthead, mode row, editor); an unfocused one is `readCheapNote` — `ReadPostView` in a fresh `ScrollView` keyed `pane-read-<id>`, or `ReadTakesView` when the note's remembered mode is Takes. Lenses, Compare, Canvas and Blocks keep "the mode LABEL and plain read text".
- **The header** (`Workspace/PaneHost.swift`): the context bar, then — only when split and not focused — a one-line name line ("click to edit"). The focused pane brings its own masthead inside `PostDetailView`. The file's own header says the difference between a full masthead and a thin name line IS the focus signal. That sentence is the 13f architect's, approved at that gate; it is not a ruling of hers.
- **So a focus switch re-creates both panes**: the pane she leaves loses its `PostDetailView` (and with it the text view, its selection, its Find state and its text undo stack) and gets a read view in a new scroll view; the pane she enters gets a fresh `PostDetailView`. The expected mechanism of each part of her complaint, to be MEASURED in batch 0 and not assumed: the header height (masthead and mode row ⇄ name line), the place (a new scroll view; the read tier's own padding and measure), the selection, Find and undo (the editor is destroyed).
- **Why it was built so:** three app-scoped singletons assume one mounted detail — `CommandRouter`'s single detail registration, its LIFO handler stack, `EditorRouter.active`. The alternative (both panes mounted, liveness suppressed in the unfocused one) was named and rejected at that gate as multiplying mechanisms, with the recorded cost "an unfocused pane whose remembered mode is Takes shows read prose until focused" sent to her walk's visual list. The gate also ruled that if that alternative is ever adopted, the flight latch moves to a post-keyed shared authority FIRST (condition c, pinned by `PaneMount.liveCount`).
- **Rulings of hers that bind this run** (13f sittings, rounds 2 and 7): two panes in v1 and the architecture must not foreclose free tiling; one live editor across all windows; the split never shows the same note twice ("definitely not two live side by sides - we already offer that for one note").
- **Existing pins:** `VariorumTests/PaneSplitTests.swift` (the mount rule, the layout, the split's doors, click-to-focus, the unfocused pane's line) and `WindowsTests.swift` (`PaneMountWindowTests`).

## Binding principles (the 13b constitution, P-1…P-9 — copied byte-verbatim from the architect-phase skill at kickoff)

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

The skill's application notes bind too (`.claude/skills/architect-phase/SKILL.md`, "Applying the constitution"). The two that matter most here: **P-3 keeps two deliberate surface kinds** — the full-document editor (`EditorTextView` + `BlockRangeIndex` + crystallization) is never absorbed into the pane surface, and any liveness extension extends the authority's one-live-ring contract ON the authority, never a second mechanism beside it; and **the overlay/sink delivery law** — an equality-gated sink delivers its stored state at wire time, and geometry refreshes trigger on every input axis.

## Cast and reading

- Orchestrator: Fable (this session). Never implements.
- Implementer: `opus-implementer`, a fresh one per batch, one at a time. Reviewer: `opus-reviewer`, a fresh one per ladder round, running `notes/REVIEW_PROMPT.md` verbatim.
- **Required reading for every implementer and reviewer of this run:** this file whole; CLAUDE.md and its loaded canon; `notes/SessionResiliencyProtocol.md`; `notes/TEXTKIT2_NOTES.md` in full (the run touches or borders the editor seam); `notes/SurfaceContracts.md`, the sections "The app", "The Library" and "The note"; the 13f record's batch-4 proposal and ruling (`notes/plans/phase-13f-workspace.md`, "THE PROPOSAL (the gate)" through "THE ARCHITECT'S RULING on the Batch 4 proposal").

## Checkpoint rules (restated for every brief)

Commit per coherent piece and push after every commit. Keep the batch record's LIVE STATUS current in the same commit as each piece; mark unverified claims PENDING. Foreground waits only: never end a turn waiting on a background build or test. If a message moves a running build or test to the background, poll its output in the foreground until its result line prints. No subagents except one read-only Sonnet for external facts. Commit before any revert, and name the revert in the record before it starts. A build is stopped only by the PID your own command started; never `pkill` or `killall` by pattern. Commits carry no attribution trailer. Beside a live implementer the orchestrator writes nothing in the worktree.

## Environment traps (carried verbatim into every brief)

- Instance checks use `pgrep -fl 'Variorum.app/Contents/MacOS'` AND discriminate by PATH (the test host matches mid-run). Treat real-store instances by STORE, not path — NEVER quit or kill one. No Release builds and no `/Applications` installs.
- The stage: every `xcodebuild test`, any simulator boot, launching the Debug app, walks and dev-store resets need a HELD claim, and in this wave the GO comes from the session `dec23-stage` through the orchestrator. `swift build`, `swift test`, `xcodebuild build` and `build-for-testing` never need it. An implementer never claims the stage itself: it builds to ready, says READY in its return, and runs only after the orchestrator hands it the GO and the claim name.
- Mac tests run from `App/Variorum/`, with suite-level `-only-testing` only (TYPE names, never file names: a wrong name runs 0 tests silently); confirm the "Test run with N tests" line, and read the `skipped:` lines before claiming a gated suite ran. `-collect-test-diagnostics never` goes on targeted runs only.
- A whole-package `swift test` is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24` (core runs only).
- zsh `pipestatus`. NEVER add a custom build configuration (anything not named exactly "Debug" builds the packages Release and strips the DEBUG oracles).
- Suites flash the test host's windows on screen; the test host IS the dev-store app. A test that posts keys to "the key window" can type into the app's own front surface: guard key-posting cells so an unexpected key window fails the premise by name.
- Walks: `cliclick` clicks and drags, keys through `Tools/WalkKit/keys.sh` (never cliclick `kp:`/`t:`), on the DEV-STORE Debug build only (`io.lduarte.Variorum.debug`), acts spaced ≥ 2.2 s, the guard's stderr never discarded, region captures (`screencapture -x -R`), screens in a gitignored `*-screens` folder. The Debug app never signs into her account. Dismiss the What's-New sheet before walking.
- Each worktree builds into its own `App/Variorum/DerivedData/<tag>/`; never delete another effort's folder.
- Never `git checkout` over uncommitted work; push after every commit; never force-push, never rewrite history.
- The repo is public: commit messages, records and ticket titles are public copy. Nothing from her private planning folder goes into the repo except a ruling's own sentence and its date.

## Acceptance units (planned at kickoff; evidence named before the first spawn)

| Unit | What | Evidence of its kind |
|---|---|---|
| **B0** | Reproduce and measure the jumping; red pins on today's code; the mechanism traced per symptom; VX-328 reproduced and traced; the approach proposed with its alternatives. No product code. | The measured table at both widths; each pin red on today's code; the orchestrator's own look at the Debug app. |
| **U1** | Focus switches hold still (VX-582, parts 1 and 2 of her complaint): header height, first visible line, selection, Find, undo. | The B0 pins green, revert-verified; the orchestrator's walk in the Debug app at both widths with the measurement repeated. |
| **U2** | What the other pane is showing is clear, and which modes work side by side is clear (part 3 of her complaint; Q-3 to Q-6). | A walk through every mode pair in the Debug app; her look. |
| **U3** | VX-328: the Library in the right pane stays inside its pane. | A red-on-old pin; the walk in both voices. |

U1 and U2 are the two phase-sized units; U3 is small. The shape of U1 and U2 is settled only after B0's proposal is ruled.

## Ledger (running; every row owned)

| # | Item | Owner | Status |
|---|---|---|---|
| 1 | B0: reproduce, measure, pin red, trace, propose | implementer B0 | NOT STARTED |
| 2 | The architecture ruling on B0's proposal | orchestrator | waits on 1 |
| 3 | Her product questions (the focus signal; which modes are offered side by side) | her, asked in the run's tab | to be put once B0's facts are in hand |
| 4 | U1 | implementer | waits on 2 |
| 5 | U2 | implementer | waits on 2 and 3 |
| 6 | U3 (VX-328) | implementer | waits on 1's trace |
| 7 | The review ladder over the whole diff | reviewer | — |
| 8 | Riders | orchestrator | checked 2026-12-23: none nearby to offer; see "Riders" |

## Riders (checked at kickoff)

None offered. The open tickets in this run's Areas were searched for the split, panes, headers, the mode row, focus and windows (the board snapshot of 2026-12-23 23:04). One sits on this run's fork and belongs to another run: VX-1339 (a drag hovering over another window redraws that window's note as an empty page and flips its mode row) is a member of the drags run (VX-1361), whose lead traces it; the two leads tell each other before either touches `Workspace/` for it. VX-37 (the pane stability family) is about a take pane's measuring, not the split. VX-123 (open panes left on dead notes) is Parked.

## Neighbours (other efforts of the wave near these surfaces)

- **VX-1361, the drags run** (branch `vx-1361-drags-and-doors`), as its lead said at kickoff: `Features/Editor/BlockDecor.swift` (Write's block grip), one line each in `Features/Library/LibraryCatalogView.swift` and `Features/Pool/PoolPostsView.swift` (a row's drag payload), `Features/Library/SidebarView.swift` (drops), `VariorumInfo.plist`. No change planned to a pane's scroll place, selection or undo. VX-328's fix may touch `LibraryCatalogView`'s layout: keep that commit small and separate, and tell that lead first.

## Batch 0 brief — reproduce, measure, pin red, trace, propose (a fresh `opus-implementer`; PROPOSAL GATE — no product behaviour changes in this batch)

**Why this batch exists.** Her complaint is concrete and nobody has measured it. Before anything is built, the jumping is reproduced in today's code, each part of it is given a number, each number becomes a pin that is RED today, and each is traced to its mechanism. Then the ways to build the fix are argued against those facts, and the architect rules. Nothing here is assumed from the "What is in the app today" section above: that section is a reading of the code, and this batch checks it.

**Read first** (the "Required reading" list above, whole), then `VariorumTests/PaneSplitTests.swift` and `WindowsTests.swift` for how the shell is mounted under test (`aSplitWindowMountsExactlyOneDetailAndOneCommandHandler` mounts a real split window).

**Write your batch record** as a new section under "Batch records" in this file, named `### Batch 0`, opened with its LIVE STATUS, from your first commit. Commit per piece, push after each. The checkpoint rules and the environment traps above bind.

### A. The instrument and the red pins

A hosted suite in `App/Variorum/VariorumTests/` (suggested type name `SplitFocusStabilityTests`; one type, so `-only-testing` names it) that mounts the real shell with a split of two notes, each long enough to scroll well past one viewport (an in-memory store; stage prose through the store, never synthetic typing into the full-document editor, except where a typed edit is the thing measured — then drive it through the editor's own input road as the existing editor pins do). Two window sizes: a laptop-size window with each pane near its minimum, and a large-display window. Read the pane floor from `PaneLayout` and name the two sizes you chose and why.

For each size, switch the active pane A → B → A, five times, and after every switch read, for BOTH panes:

1. **The header's height**: where the first line of prose starts, measured from the pane's top (everything above the words: the context bar, the masthead and the mode row, or the name line). Also the prose column's left edge and its measure.
2. **The first visible line**: which line it is (block id and the line within the block, or a character offset) and its y from the pane's top.
3. **The selection**: the selected range.
4. **Find**: whether the bar is up, its words, and which match is current.
5. **Text undo**: type a few characters in pane A, go to B, come back: does ⌘Z still take them out.
6. **The mode**: with pane A left in each of Write, Takes, Read, Lenses, Compare and Blocks in turn, what pane A renders while B is active (the view that is mounted, and what it says about itself), and whether A comes back in that mode at the place it was left.

Each "as it was" in the run's done line becomes one pin, RED on today's code, whose failure message carries the measured numbers. They are the pins unit U1 turns green, so write them to state the wanted behaviour, not today's. Where a reading needs a seam that does not exist, prefer the oracles and probes the suites already use; a new DEBUG-only read seam in product code is allowed only if it changes no behaviour, and the record names it.

Measure only, no pin yet, and record the numbers:

7. **A side panel** (requirement Q-7): with a side panel open in the active pane (the inspector that holds References, Snippets and the tray; the comments panel), what a focus switch does to both panes.
8. **Two windows**: the same readings when the other WINDOW becomes key. It is the same fork (`PaneMount`'s key-window gate), and the ruling needs to know whether a fix for the split leaves windows as they are, fixes them too, or breaks them.

### B. The trace

Per symptom, the mechanism with `file:line`: what makes the header's height change; what moves the first visible line (and by how much, and whether it is the same amount every time); what drops the selection, Find and the undo stack; what the inactive pane shows per mode and where that is decided. Say what you measured and what you only read.

### C. VX-328

Reproduce the Library in the right pane drawing past the divider and clipping the left pane's header, in both voices. It was seen in October and never traced; much has merged since. If it reproduces: the trace, and a red pin. If it does not reproduce on today's code: say so with the evidence (the readings of both panes' frames against the divider), name what you believe fixed it, and leave a characterization pin that would catch its return.

### D. The proposal (the gate)

Written into your batch record. Argue the build shapes against what you measured. Two are already on the record from the 13f gate, and you must treat both seriously; add any other you find.

- **Keep the mount rule and make the swap exact**: one pane mounts a live surface, as today; the header keeps one height in both states; the read tier is typeset so the same first line stands at the same place; the scroll place, selection, Find and text undo are carried across the re-mount.
- **Keep each pane's surface mounted and move liveness with focus instead of with mounting**: the alternative the 13f gate named and rejected. That gate also recorded its precondition (the flight latch to a post-keyed shared authority first) and what it costs (the three app-scoped singletons that assume one mounted detail).

For each shape, say plainly:

- which of the done line's five properties it delivers EXACTLY, which only approximately, and why — naming the TEXTKIT2_NOTES facts it rests on or fights (estimated heights, the first-measure drift, what a jump can and cannot land);
- what it does to P-3's one-live-ring and to the existing mount-rule pins, and what the new invariant would be, stated so a pin can hold it;
- every mode's surface (Write, Takes, Read, Lenses, Compare, Blocks, Canvas): what registers a handler or owns an authority, and what "not the active pane" would mean for it;
- the windows case: the key-window gate, and one note showing in two windows;
- what an inactive pane costs while it waits and what it must do when its note changes underneath it (another window, an AI client's edit, a sync apply) — against P1 and P3;
- her standing rulings (free tiling not foreclosed; never the same note twice in a split; one live editor);
- the editor-seam files it touches, its size in acceptance units, and its pin plan.

Then recommend one, and say what finding would change your mind. **Build neither.** Stop at the gate.

### E. The stage

Do every headless piece first: the reading, the trace, the suite compiling under `xcodebuild build-for-testing` (no stage needed; build into `App/Variorum/DerivedData/vx1397`, which the orchestrator has already built once on this branch's base — check that no other `xcodebuild` is writing that folder before you start one). **Before any `xcodebuild` at all, run `Tools/stage status`: while it shows a claim by `vx-1397`, the orchestrator is using the built app for its own look — wait and check again every minute, in the foreground.** When your suites compile and everything that does not need a run is written, END YOUR TURN with one line: `READY: <type names>, <minutes>`. The orchestrator gets the GO from the stage holder, claims the stage as `vx-1397`, and resumes you with the claim line. Run only then; quote each run's own result line; say when you are done with the screen so the claim can be released. Do not claim or release the stage yourself.

## Sitting records

*(Her rulings land here the turn she gives them, in her words.)*

## Batch records

*(One section per batch, written by its implementer, opened with its LIVE STATUS.)*

### Batch 0 — reproduce, measure, pin red, trace, propose (implementer: Opus)

**LIVE STATUS**

| Piece | State |
|---|---|
| Required reading | DONE (2026-12-23): this file, the canon, the resiliency protocol, TEXTKIT2_NOTES in full, SurfaceContracts (The app, The Library, The note), the 13f batch-4 proposal and ruling, the split's code and its two pin files |
| A. The instrument and the red pins | WRITTEN, COMPILES, NOT RUN: `SplitShellHarness.swift` (the instrument), `SplitFocusStabilityTests` (the pins), `SplitFocusMeasurements` (prints, asserts nothing about the split). Every red claim is PENDING the first run |
| B. The trace | IN PROGRESS: read, not yet written down |
| C. VX-328, widened by the orchestrator's look (`vx-1397-orchestrator-look.md`, its section 2) to every surface a pane can hold | IN PROGRESS: `SplitPaneOverdrawTests` now covers the seven note modes, the Library in five states, the Bookcase, the Pool, Snippets, a snippet group, Archived, the Trash, a tag's notes, a saved version and a book's five modes; written, not run |
| D. The proposal | NOT STARTED |
| E. The run on the stage | NOT STARTED: needs a GO |

No product code changes in this batch.

**Two throwaway builds, never committed (named here before either starts).** Each is one local edit to product code, built, its built products set aside, and the edit undone with `git checkout -- <file>` on a file this batch does not otherwise touch. A fresh session that finds either edit in `git diff` undoes it.

- **P-1, both panes mounted:** `PaneMount.kind(of:focused:windowIsKey:)` in `Workspace/WorkspaceNavigation.swift` answers by window alone (`windowIsKey ? .live : .readCheap`). It is not the second build shape; it is the cheapest way to MEASURE what a pane keeps when its surface is not taken down, and what breaks when nothing else changes.
- **R-350, the Library's clip taken out:** the two lines VX-350 added to `LibraryCatalogView`'s list column (`.frame(minWidth: 0, …)`, `.clipped()`), to test the belief that they are what stopped the Library drawing past the divider.

## LIVE STATUS (the orchestrator's)

- 2026-12-23 kickoff: run ticket VX-1397 minted, members seated as sub-issues and moved to In Progress; branch and worktree made; the in-flight row is on main (`e5661b292`). Preflight read: the loaded canon, the wave's accepted lineup (this run's section and the rules for every tab), both tickets, the 13f split record's proposal and ruling, the resiliency protocol, the split's code (`PaneHost`, `PaneMount`, `RootView.paneDetail`), the board snapshot of 23:04.
- Next: B0's brief, the stage request, the implementer.
- 2026-12-23: also read `notes/TEXTKIT2_NOTES.md` in full and `notes/SurfaceContracts.md`'s section "The note". Finding for the closeout: `SurfaceContracts.md` holds no contract line for the split at all (two panes, the active pane's sign, what an inactive pane shows) — this run writes it. The stage holder queued one 15-minute look and three test windows. Batch 0's brief is written above. A base `build-for-testing` of the branch runs into `App/Variorum/DerivedData/vx1397`.
