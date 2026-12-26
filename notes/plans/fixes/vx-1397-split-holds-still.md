# VX-1397 — Run: two notes side by side hold still

**STATUS: OPEN, STOPPED FOR ITS WAVE ON 2026-12-25, UNMERGED. Accepted: batch 0 and the build shape; U1a (the plumbing, nothing visible); V1435 (the freeze in Read's pages beside a second note, in this run by her ruling R-1397-1). NOT ACCEPTED: U1b, the flip. It is built and on in this branch, its tests are accepted, and its walk through the real app refused it (the look file, sections 38 and 39). Not started: U2, U3, the review ladder, the merge.**
Run ticket: VX-1397 · Members (its sub-issues): VX-582, VX-328, VX-1435 · Branch: `vx-1397-split-holds-still` · Worktree: `~/dev/variorum-vx-1397` (the Pro) · PR: one, titled `VX-1397: …` · Stage: the wave's stage holder is the stage coordinator; this run's claim name is `vx-1397` · Merge: 1.7 was released on 2026-12-24, so the wave's hold is over; the road is in "The merge road" below.

## FOR A LATER READER

*(Rewritten on 2026-12-25 at 19:15 for the run's stop in this wave; the closeout writes it last. Everything below this section is the working record.)*

**What this run is.** Two notes side by side in one window jump when the active side changes (VX-582); a surface wider than its pane draws outside it (VX-328, a class); and the released app freezes when a note beside a second note is put into Read ▸ read ▸ pages (VX-1435).

**Where it stands.** UNMERGED, stopped at the seam after U1b's acceptance walk. Accepted: batch 0, U1a (the plumbing), V1435 (the freeze fix). **U1b (the flip) is NOT ACCEPTED**: its tests are, its walk refused it. The flip is ON in this branch's app; nothing was reverted.

**What the walk showed** (`clean-5`, two halves; the look file, 38 and 39). *Held:* at a laptop size and a large one, with Write, Takes, Read, Lenses, Compare or Blocks beside Write, a change of pane moves nothing but the headers' ink, the caret and the grip under the pointer. *Refuses it, F1:* after Esc in Find the keyboard is in the waiting note, and ⌘Z there undoes a step of that note, once into the wrong word. *Open and untraced:* F3 (pages move 16 to 66 pt at the change of pane after a drag of the window's edge or the divider), F5 (after far right then far left, a page at the note's end). *Also open:* F4, F6, F7, F8. *The freeze fix held:* "pages" pressed once by hand, no freeze.

**The mechanism, as settled.** Only the active pane of the key window mounted the real note view; every other pane was swapped for a read view under a thin name line, so a change of pane rebuilt both: the first line moved 47 pt (53 in Study), the page went to the top, and the selection, Find and undo were lost. The freeze: a side column took its width from the room its row ended up taking, and inside a band of pane widths it never came to rest.

**What is built** (one pointer each). *U1a:* the structural latch per note (`Surface/StructuralFlight.swift`); one verdict per pane (`Workspace/WorkspaceNavigation.swift`, `Workspace/PaneLiveness.swift`); an editor's claims (`Features/Editor/EditorPaneClaims.swift`); the authority's hold (`Surface/PaneTextAuthority.swift`). *V1435:* `Core/Views/SideColumn.swift`. *U1b:* `ShellRouter` turns `keepsWaitingSurfaces` on; the header's ink (`Workspace/PaneHeaderInk.swift`); the press that wakes a pane (`Workspace/PaneFocusCatcher.swift`); a held Compare board refuses a drop; the tour's ring says where it stands again (`Core/Views/TourSpotlight.swift`).

**Rulings.** R-1397-1 (hers): the freeze fix is in this run and ships with 1.8. The architect's, each a section of this file: batch 0's proposal (shape B; P3 kept on two conditions); what stands over a waiting page; V1435's gate; U1b's first report and first runs. In the look file: 26 and 30 (the traces), 38 (U1b refused). Provisional, hers to overrule: P-1397-1 (the sign is muted ink; the walk shows it fails for an unnamed note), P-1397-2 (one click does what it does there), P-1397-5 (a right press wakes the pane), the P3 reading. Four questions wait on her list; none holds the run.

**The evidence** (the look file, by section). U1a: 11. V1435: 13 to 20; by hand, 39. U1b's tests: 33, 34 and 37 (the last runs: "✔ Test run with 781 tests in 129 suites passed after 583.060 seconds." for part 4, the reverts red by name). The typing measurement: 23, 28, 32. The walk: 38, 39.

**A lesson for whoever reads pins here:** a lazy column leaves the text panes of rows it has taken off the page in the view tree, hidden. A reader that does not leave them out names words nobody sees; it cost this run one wrong trace and one withdrawn reading (section 30; VX-1469, closed).

**Owed, in order, by whoever resumes** (the orchestrator's handoff has each step): U1b's mend (the look file, 39: F1, then F3 and F5 driven on `main` first, F6, F7, F4) and the walk's touched steps again; main merged in (three files in common with the neighbouring run, and the local migration `v1_41`; this branch stops at `v1_40`); on the build that holds both, "one drag repeated beside the divider after switching the active pane; then a cancelled drag followed by typing; then Find and undo"; U2 (what the other pane shows and which modes work side by side; the stale Find count; F8; needs her look); U3 (VX-328 with F9; Compare's floor); the review ladder over the whole diff; the closeout; the merge. VX-1472 is owed by name before the merge.

## Resume (for a fresh orchestrator session)

Start in `~/dev/variorum` with `/architect-phase vx-1397`. Read this file whole, then `LIVE STATUS` at its end. The cast is the standing one: Fable orchestrates, Opus implements (`opus-implementer`) and cold-reviews (`opus-reviewer`), one at a time. The effort belongs to a wave with a stage holder (the stage coordinator: every `xcodebuild test`, every Debug-app launch and every merge goes through it) and a wave coordinator (told at kickoff, at a waiting question, at a block, at a merge ask and at a stop). Her real library and `/Applications/Variorum.app` are never touched, and the Variorum MCP tools are never used.

## Members

- **VX-582** (Improvement, App shell, Medium): two notes side by side jump when the active side changes.
- **VX-328** (Bug, Library & sidebar, Medium): with a split open, the Library in the right pane draws past the divider and clips the left pane's header. Seen at VX-246's live round on the dev store, in both voices; never traced.
- **VX-1435** (Bug, Editor, High; a member since 2026-12-24 by her ruling R-1397-1): the released app freezes when a note beside a second note is put into Read ▸ read ▸ pages. Found by this run's tests, confirmed by hand on the released code; the account is `vx-1397-orchestrator-look.md`, section 10.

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

- Orchestrator: Fable until 2026-12-25, 15:42:42; Opus 5.6 at xhigh from then on, at the author's word, in the same session and seat. Never implements.
- Implementer: `opus-implementer`, a fresh one per batch, one at a time. Reviewer: `opus-reviewer`, a fresh one per ladder round, running `notes/REVIEW_PROMPT.md` verbatim.
- **Required reading for every implementer and reviewer of this run:** this file whole; CLAUDE.md and its loaded canon; `notes/SessionResiliencyProtocol.md`; `notes/TEXTKIT2_NOTES.md` in full (the run touches or borders the editor seam); `notes/SurfaceContracts.md`, the sections "The app", "The Library" and "The note"; the 13f record's batch-4 proposal and ruling (`notes/plans/phase-13f-workspace.md`, "THE PROPOSAL (the gate)" through "THE ARCHITECT'S RULING on the Batch 4 proposal").

## Checkpoint rules (restated for every brief)

Commit per coherent piece and push after every commit. Keep the batch record's LIVE STATUS current in the same commit as each piece; mark unverified claims PENDING. Foreground waits only: never end a turn waiting on a background build or test. If a message moves a running build or test to the background, poll its output in the foreground until its result line prints. No subagents except one read-only Sonnet for external facts. Commit before any revert, and name the revert in the record before it starts. A build is stopped only by the PID your own command started; never `pkill` or `killall` by pattern. Commits carry no attribution trailer. Beside a live implementer the orchestrator writes nothing in the worktree.

## Environment traps (carried verbatim into every brief)

- Instance checks use `pgrep -fl 'Variorum.app/Contents/MacOS'` AND discriminate by PATH (the test host matches mid-run). Treat real-store instances by STORE, not path — NEVER quit or kill one. No Release builds and no `/Applications` installs.
- The stage: every `xcodebuild test`, any simulator boot, launching the Debug app, walks and dev-store resets need a HELD claim, and in this wave the GO comes from the stage coordinator through the orchestrator. `swift build`, `swift test`, `xcodebuild build` and `build-for-testing` never need it. An implementer never claims the stage itself: it builds to ready, says READY in its return, and runs only after the orchestrator hands it the GO and the claim name.
- A hosted test run opens no library (since VX-604). It needs the stage because it shares the Debug app's preferences and the test host: a test that writes a preference writes the Debug app's own.
- Mac tests run from `App/Variorum/`, with suite-level `-only-testing` only (TYPE names, never file names: a wrong name runs 0 tests silently); confirm the "Test run with N tests" line, and read the `skipped:` lines before claiming a gated suite ran. `-collect-test-diagnostics never` goes on targeted runs only.
- A whole-package `swift test` is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24` (core runs only).
- zsh `pipestatus`. NEVER add a custom build configuration (anything not named exactly "Debug" builds the packages Release and strips the DEBUG oracles).
- Suites flash the test host's windows on screen; the test host IS the dev-store app. A test that posts keys to "the key window" can type into the app's own front surface: guard key-posting cells so an unexpected key window fails the premise by name.
- Walks: `cliclick` clicks and drags, keys through `Tools/WalkKit/keys.sh` (never cliclick `kp:`/`t:`), on the DEV-STORE Debug build only (`io.lduarte.Variorum.debug`), acts spaced ≥ 2.2 s, the guard's stderr never discarded, region captures (`screencapture -x -R`), screens in a gitignored `*-screens` folder. The Debug app never signs into her account. Dismiss the What's-New sheet before walking.
- **No debugger and no tool that makes macOS ask for a password or a permission** (the wave's rule since 2026-12-24): never `lldb`, never attaching to a process, never a tool that raises a system prompt on the shared screen. If such a prompt appears, nobody types a password; stop and tell the orchestrator, who tells the stage holder at once.
- Each worktree builds into its own `App/Variorum/DerivedData/<tag>/`; never delete another effort's folder.
- **No Release build of the Mac app, by anyone in this run, ever.** A plain Release build leaves a copy registered with the system under her real bundle id. The Release compile check before the merge request is the release script's own archive step, in a window the stage holder places. And so that it passes: **a name that exists only under `#if DEBUG` is never used outside `#if DEBUG`** (the 1.7 release build failed on exactly that; no test gate builds Release).
- **Nobody presses Read ▸ read ▸ "pages" in a note beside a second note** — in a test, in a walk, on any build — outside a stage turn whose READY said it EXPECTS A FREEZE (VX-1435). Such a run goes through `Tools/hosted-run` WITH A WATCHER: the runner stops an xcodebuild that hangs after its verdict, and by its own help it never stops a host that never prints one, so whoever starts the run watches its log against a ceiling and, at the ceiling, sends TERM to the hosted-run process it started (which ends its own host and writes its result). A frozen Debug app is ended by ITS pid.
- While the wave's stage holder has builds held or limited, its word reaches an implementer through the orchestrator: a held build may be stopped by the orchestrator by its PID, and that stop is never a build error.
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
| 1 | B0: reproduce, measure, pin red, trace, propose | implementer B0 | DONE and accepted 2026-12-24: two stage windows, every reading taken, nothing unexplained (the second window's results: `vx-1397-orchestrator-look.md`, section 7) |
| 2 | The architecture ruling on B0's proposal | orchestrator | RULED 2026-12-24: shape B, for the split, in the key window ("THE ARCHITECT'S RULING on Batch 0's proposal") |
| 3 | Her product question: what a surface too wide for its pane should do (asked from B0's floor table) | her, asked in the run's tab | to be put once the table is measured |
| 3a | The active pane's sign, and a click on a word in the waiting pane | orchestrator | to be ruled PROVISIONAL at the gate from what is already settled (requirement Q-3; the 13f design's caret-at-the-click) and shown to her on the Debug app |
| 4 | U1a: the plumbing (nothing visible) | implementer U1a | **DONE and ACCEPTED 2026-12-24**: all 431 types of its list passed with the test app in front; every behaviour pin red under a revert (`vx-1397-orchestrator-look.md`, section 11). Remainders owned: two guards with no pin of their own → U1b; a drop on a waiting Compare board → U1b's first item; the in-split pages case disabled for VX-1435 → V1435 |
| 4b | U1b: the flip — a pane keeps its surface in every mode; one header; the sign; the click; the typing-cost measurement | implementer (the first turn's session cannot be resumed; each later turn is a fresh one) | BUILT 2026-12-24 (first turn ended 22:59, nothing run); RULED on before any run, 2026-12-25 ("THE ARCHITECT'S RULING on batch U1b's first report"); second turn (the instrument, a ninth revert, two comments) DONE 2026-12-25 00:16; **first runs READ 2026-12-25 (the look file, sections 22 and 23): NOT ACCEPTED** — parts 3, 4, 5 as predicted, the measurement read (the P3 condition holds by the rule, at its edge), part 1 red in five of its own pins, one Compare reading in part 6 the other way; third turn DONE 2026-12-25 04:38 (READY-3): all five reds repeated alone, were traced and are RULED (the look file, sections 25 and 26: two the pins' own, the tour's ring the app's and mended, Compare's two an older fault with ticket VX-1469); the fixed tree is built and set aside (`clean-3`), NOTHING of it has run. The fixed tree's quiet block and the first half of the reverts RAN (the look file, sections 28 and 29): the five former reds green, one jump test red, the three reverts red by name. **Fourth turn DONE 2026-12-25 08:07 (READY-4):** that red traced to the pins' page reader, which counted hidden panes, and mended as ruled (the look file, section 30, which withdraws the reading behind VX-1469); the old pin deleted; the final tree `clean-4` and eight reverts built, NOTHING of them run. **The final tree's runs and the third sample are READ (the look file, sections 32 to 35; 16:40 on 2026-12-25): the measurement holds by the rule; parts 1 and 5, both small runs and seven reverts as predicted; U1b's tests are NOT ACCEPTED for two reasons:** part 4 red by one case beside the Library (the instrument's: the Mac's pointer lay on a block of the note beside it, and its grip was drawn; ruled then, mended since), and the Blocks row of one guard's pin hollow. **Fifth turn DONE 2026-12-25 17:11 (READY-5), test files only; its four runs READ and U1b's TESTS ACCEPTED at 17:31 (the look file, sections 36 and 37).** **The walk's first half is READ and the batch is NOT ACCEPTED (18:24, the look file, section 38):** the changes of pane hold still, but after Find is closed a ⌘Z spends the waiting note's undo and can put a letter into it (F1, worse than the released app); a page moves once after a change of the window's size (F3). No further implementer turn in this wave. **For this wave the run stops at the seam after that walk, unmerged** **The second half READ (19:15; section 39): the batch stays NOT ACCEPTED; F3 is worse with the pointer, F5 to F9 are new; Compare's far jump, the grip, the receipt and the tour's ring held.** |
| 4a | **V1435: the freeze in Read's pages beside a second note (VX-1435; R-1397-1)** — trace, the gate, the pin, the fix | implementer V1435 (its session belongs to the first orchestrator and cannot be resumed by a successor) | cause confirmed in the shell; the gate ruled; the fix built and committed; the pins red by name on today's code and fit for a gate; **DONE and ACCEPTED 2026-12-24** (`vx-1397-orchestrator-look.md`, section 20): the pins red by name on today's column and green on the fix; all 172 types of its list green on the fix; the overflow suites red as today, the nine pixel counts cleared by a control (section 18); two walks with no freeze and the columns dragged and folded (sections 15 and 19). Remainders owned: the three presses by hand in the second voice and with a short note, and a page turned → U1b's acceptance walk; the closeout's list in the batch record; what U1a's code draws over the other pane in four surfaces → U3 and the cold reviewer |
| 5 | U2: what the flip leaves — what stands over a waiting page as ruled, the boards' edges U1a observed, the name line's and `ReadTakesView`'s end, finding F-1, the walk through every mode pair | implementer | waits on 4b |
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

## The merge road (the wave's, since 1.7's release on 2026-12-24)

1. The run is ready: the review ladder closed, the orchestrator's walk read, FOR A LATER READER written, the handoff written. Main is merged into the branch first (it moved with the release; a merge commit, never a rebase).
2. One line to the stage coordinator AND the wave coordinator: the branch, its tip, the handoff's path.
3. The coordinator's fresh Opus reader reads the run's choices against her goal (the wave's independent product read). It is also asked to check the architect's ruling against the objection on the record.
4. The stage holder gives the GO, one merge at a time, only after the coordinator's line on that read. At that point it also places: the whole-Mac gate in parts (`Tools/hosted-run-parts`), the phone's suites once on the same tree (six Mac-only lines under `Shared/`), and the one Release compile through the release script's own archive step. This run never builds Release itself.
5. The run does not widen to windows (VX-1401) without her word.

## Tickets this run has filed (triaged at the closeout)

- VX-1401 (Medium, Improvement, Needs Lillian): another window or the quick note taking the keyboard rebuilds the first window's note (finding F-5). Her scope call.
- VX-1402 (Medium, Improvement, Backlog): Read, Lenses, Compare and Blocks forget their page when mounted again (finding F-3).
- VX-1403 (Medium, Bug, Backlog): opening a side panel moves the page being read by about three lines (finding F-4).
- VX-1469: CLOSED (canceled) 2026-12-25 with its reason: the movement it described was the tests' reading of hidden panes (the look file, section 30), and the walk's step 13 shows the page standing, 0 pixels differ.
- VX-1472 (Medium, Bug, Confirmed, Editor; filed by the neighbouring run's lead and seated under VX-1397): after Find is closed with Esc in the active pane of a split, typed letters land in neither pane; on the released code. **Mended nowhere in this wave** (the coordinating session's word, 2026-12-25): the fifth turn reads its road on this tree, U1b's acceptance walk carries the step and records what this build shows, and U1b's acceptance turns on it only if this build shows it WORSE than the released app. Owed by name before the run's merge.
- VX-1489 (Medium, Bug, Suspected, Editor, Backlog): clicking a note's name opens it for renaming, but the keyboard does not go into it, with one pane alone too (the walk's F2). Seen on this branch's build; on `main` read, not tried. Related to VX-1411 and VX-1472.
- VX-1490 (Low, Bug, Suspected, Settings & onboarding, Backlog): the tour's card lets a press through to what lies under it (the walk's second half). Seen on this branch's build only.
- Written on tickets this run already carries: F1 on VX-1472; F3, F5, F6, F7 and F8 on VX-582; F9 on VX-328.

## Batch U1a brief — the plumbing: liveness follows the pane's verdict, not mounting (a fresh `opus-implementer`; nothing she can see changes)

**Read first:** the "Required reading" list near the top of this file (all of it, `notes/TEXTKIT2_NOTES.md` in full), then in this file: batch 0's record (part B, the trace; part D section 3, "Shape B in full"; section 6, the pin plan) and "THE ARCHITECT'S RULING on Batch 0's proposal" whole. The ruling's conditions (a) to (g) bind you. The checkpoint rules and the environment traps above bind you.

**The goal.** After this batch the app behaves exactly as it does today. What changes is WHY things happen: every place that registers itself, claims the keyboard or a global slot, or owns a liveness authority does so because its pane's verdict is `.live` — no longer because its view appeared. That is what lets U1b leave a surface mounted while it waits.

**The seam, ruled here so you do not need to come back for it:** `PaneMount.Kind` gains `.waiting` (mounted, not live). Whether a pane that is not the focused one of the key window answers `.waiting` or `.readCheap` is ONE input of the one pure rule, carried on `WorkspaceModel` (a stored flag, false by default in this batch; the name is yours). With it false, mounted and live are the same thing and every existing pin reads unchanged. Your new pins set it true. U1b turns it on for note panes. It is not a DEBUG switch and not a global: it is per workspace, so it is per window.

**The work, in this order:**

1. **FIRST COMMIT — the structural flight's latch is per note** (the ruling's condition b). Today `EditorSurfaceController` and `TakesViewModel` each own one. It joins the per-note object that already exists (`AppSession.autosave(forPost:)`'s registry). Its pin, red on today's code: a structural flight begun from one surface refuses a second on the same note from another surface.
2. **The verdict is delivered once.** `PaneHost` gets its pane's `PaneMount.Kind` from the shell and hands it to its subtree once (the environment). Nothing below re-derives liveness from focus, key-ness or mounting.
3. **Every claim follows the verdict.** The sites are batch 0's table in part D section 3 ("Every surface: what it registers, and what waiting means for it") and its paragraph "The keyboard": the one detail registration; the five routed-command handlers; `EditorRouter.active` and `.editing`; the place probe; every arrival that claims the keyboard (the editor's focus, find and write-intent landings, its jump to the note's end, `PaneSurface`'s attach and re-attach); the authority owners, through a held state ON `PaneTextAuthority`; the takes-board attachment and the find key hold; Read's edit attachment and its window-wide page-turn monitor. Each registers on becoming live and lets go on ceasing to be, whether or not it stays mounted. Sweep for sites that table missed (grep the claims, not the views) and list each in your record: FIXED with its pin, or provably not a claim.
4. **A waiting surface takes no edit** (condition (i) of the P3 reading): its text views are not editable; a drop, Find's replace and a routed act leave its text unchanged; ⌘Z in the active pane never reaches its history.
5. **Going into waiting lands her pending typing** and turns an open tail into its block, as leaving does today (condition f). No leaving-savepoint is written by it.

**The pins (red-on-old where there is an old; each revert-verified):**

- Every existing pin passes UNEDITED. If one must change, stop and bring it to the architect with the reason before changing it.
- With the flag true: exactly one detail is registered and it is the focused pane's; the handler count is 1; both follow the focus across five round trips (the assertions of `aSplitWindowMountsExactlyOneDetailAndOneCommandHandler`, which went red on the throwaway build P-1, now green with both panes mounted).
- With the flag true: a pane's text view and scroll view are the same objects (`===`) before and after five round trips.
- With the flag true: a waiting pane takes no edit by any road (item 4), and the keyboard is the active pane's after every switch.
- The latch pin (item 1).
- Windows as they are: the readings of `SplitFocusMeasurements.theOtherWindowBecomingKey`, asserted, with the flag true and false.
- `TutorialWalkTests` rides every run (a broken tutorial step is a regression by definition).

**Fences.** No edit to `BlockRangeIndex`, `EditorEditRouting`, crystallization or `EditorDocument`. Nothing under `Sources/VariorumCore/Sync/`, custody or a schema. No change under `App/Variorum/Shared/` without telling the orchestrator first (it adds the phone's suites to the gate). `Features/Library/LibraryCatalogView.swift`, `Features/Editor/BlockDecor.swift`, `Features/Pool/PoolPostsView.swift` and `Features/Library/SidebarView.swift` belong to a neighbouring run tonight: if you must touch one, stop and say so first. No new user-facing words in this batch. P-9 binds: a file that gains a concern here is split by concern.

**Reserved for the architect — return with a proposal before building it:** any existing pin that would have to change; any site whose liveness cannot be expressed by the one verdict; anything that seems to need one of the fenced files.

**Builds, until the orchestrator says the limit is lifted:** one at a time, at background priority with four jobs (`taskpolicy -b xcodebuild … -jobs 4`), into `App/Variorum/DerivedData/vx1397`. Leave `App/Variorum/DerivedData/vx1397-variants/` exactly as it is: its products are waiting for a stage window. Check `Tools/stage status` before any build: while it shows a claim by `vx-1397`, the orchestrator is running tests from those products — wait, checking once a minute.

**The stage.** As in batch 0: do every headless piece first; when the batch compiles and its record is pushed, END YOUR TURN with `READY: <test TYPE names>, <minutes>`. The type list is your new pins' types, plus every suite that exercises a source file you changed (grep the tests for the changed types; not only the suites whose files you edited), plus `TutorialWalkTests`. The orchestrator gets the GO and resumes you with the claim line.

**Your record:** `### Batch U1a` under "Batch records", opened with a LIVE STATUS from your first commit.

## Batch V1435 brief — the freeze in Read's pages beside a second note: trace, GATE, pin, fix (a fresh `opus-implementer`; VX-1435; her ruling R-1397-1)

**Read first:** the "Required reading" list near the top of this file (all of it, `notes/TEXTKIT2_NOTES.md` in full), then: `vx-1397-orchestrator-look.md` section 10 WHOLE (every try made on the released code, and one correction to how the samples were read); in this file, batch 0's part C (how a pane lays out what it holds: `RootView.paneRow` gives each pane `.frame(width:)` and does not clip it, and a surface wider than its pane spills over both edges; the side column sizes its panel from the width its row TOOK) and batch U1a's record (its pages pin: the case alone in a window, and the in-split case disabled by name for this ticket). The checkpoint rules and the environment traps bind you. The ruling's fences bind you.

**What is known** (measured on the released 1.7 code, by hand): two notes side by side in a window of 1270 × 840; in the active note Read, then "read", then "pages": the app freezes at that press, 4 times of 4 — either pane, sixty paragraphs or three. One core at 100%, never back. ONE note with no split does not freeze, at 1270 nor narrowed to 760 and 700, nor when "pages" is pressed again at 700 (there the surface is drawn wider than its room and cut; it does not loop). A pane in a 700 window is about 470 pt, narrower than a split's 519: width alone is not the cause. In a hosted run SwiftUI logged "[Invalid Configuration] Geometry action is cycling between duplicate values." before the same hang. Two samples of the frozen app and the hosted hang's CPU report are in `notes/plans/vx-1397-screens/vx1435/` (local, ignored): in each turn of the loop the main thread re-evaluates `NotePagesView.body` (and its `flipBar`) and re-lays the note's masthead row (`MastheadRowTwo`, `TrailingFlow`). **What is NOT known: which geometry report flips between which two values, what feeds it, and why two panes and not one narrow window.** That is your first job.

**The goal.** The three presses never freeze the app: either pane, long and short notes, both voices, the laptop and the large window, the divider at its floor as well as even; with panes as they are today AND with a pane keeping its surface while it waits (U1a's flag on). Nothing else about paged Read changes.

**The work, in this order:**

1. **Reproduce it under a test that cannot hang the run.** U1a's in-split case reached the freeze in a hosted run (the host had to be stopped from outside). A frozen main thread cannot fail a test by itself: every run that may freeze goes through `Tools/hosted-run` with a watcher that sends it TERM at a ceiling (its help says it does not stop a host that never prints a verdict); say in your READY that the run EXPECTS A FREEZE, the longest a core may spin, and how the host is ended.
2. **Trace it to a mechanism you can state in two sentences**, with `file:line`: the report that flips, its two values, the loop's steps, and why a single narrow window does not enter it. Instruments allowed: DEBUG-only trace lines that change no behaviour; the samples above; `sample <pid>` on a process YOUR turn started, inside a stage turn (developer mode is on, so it raises no prompt; if any system prompt appears, type nothing and end your turn). No debugger. Say what is measured and what is read.
3. **THE GATE — end your turn here, before any fix.** Bring: the mechanism; the smallest fix and where it sits (Read's pages view, the side column, the masthead row, or the pane row — the pane row is U3's ground: "nothing a pane holds draws outside it", the clip, content laid from the leading edge; if the true fix is that change, say so, and say what a narrower fix would be meanwhile); every other surface that has the same shape and could loop the same way (name each, FIXED-by-the-same-change or provably safe, with the reason); and **the pin's shape**: a pin that is red on the old code without freezing a test host if that is possible (a pure rule that fails to settle; a counted bound on layout turns through a DEBUG oracle), else the hosted case with the outside stop as its red. The architect rules.
4. **After the ruling: the pin first, red on the old code; then the fix; then green**, revert-verified. U1a's disabled in-split case comes back enabled (its `.disabled` line goes), with the flag off and on.

**Evidence the batch closes on:** the pin red on the released behaviour and green on the fix; every existing pin unedited; the suites that exercise each changed source file; and the orchestrator's own walk on the branch's Debug build — the three presses in a split, both panes, long and short notes, both voices: no freeze, and paged Read reads and turns as before.

**Fences.** As U1a's: no edit to `BlockRangeIndex`, `EditorEditRouting`, crystallization or `EditorDocument`; nothing under `Sync/`, custody or a schema; nothing under `App/Variorum/Shared/` without telling the orchestrator first; the neighbouring run's four files (`LibraryCatalogView`, `BlockDecor`, `PoolPostsView`, `SidebarView`) not touched without saying so first. No new user-facing words. A name that exists only under `#if DEBUG` is never used outside it.

**Builds and the stage.** Builds: one at a time, `nice -n 10 xcodebuild … -jobs 4`, Debug only, into `App/Variorum/DerivedData/vx1397` and nowhere else; before each start count `pgrep -f 'usr/bin/(xcodebuild build|swift-build|swift-test)' | wc -l` and start only at 2 or fewer; a hold relayed by the orchestrator stops everything. **Never touch `App/Variorum/DerivedData/vx1397-u1a-variants/`** (U1a's set-aside products, still owed a stage turn), and do not merge `main` into the branch until the orchestrator says so (U1a's products were built before it). The stage: as every batch — headless first; `READY: <TYPE names>, <minutes>` as the last line of your turn, with "EXPECTS A FREEZE" where it does; the orchestrator gets the GO.

**Your record:** `### Batch V1435` under "Batch records", opened with a LIVE STATUS from your first commit; commit before any revert; pathspec commits; push after each.

## Batch U1b brief — the flip: a pane keeps its surface while the other is active (a fresh `opus-implementer`; FINAL since 2026-12-24 17:15: U1a's pins ran green and its reverts red; it starts when batch V1435's fix has shown green in the shell, and builds on that tree)

**Read first:** the "Required reading" list near the top of this file (all of it, `notes/TEXTKIT2_NOTES.md` in full), then in this file: batch 0's record (the measured table, part D sections 3 and 6), "THE ARCHITECT'S RULING on Batch 0's proposal" whole, batch U1a's record whole (its sweep table and its "Observed and left alone" line above all), "THE ARCHITECT'S RULING on what stands over a waiting page", batch V1435's record (the side column now takes its width from the width its row is offered; paged Read beside a second note no longer freezes, and its pins must stay green with the flag on), and `vx-1397-orchestrator-look.md` (sections 1, 7, 11 and 16; section 16 has the fix's green and, in its last paragraph, something that is yours to name). The ruling's conditions (a) to (g), the checkpoint rules and the environment traps bind you.

**The goal.** U1a made every claim follow the pane's verdict and left the verdict's new answer unused. This batch uses it: in a split, the pane that is not the active one KEEPS the surface it holds, in whatever mode she left it. After this batch a change of pane moves nothing: not the header, not the first visible line, not the column, not the selection, not Find, not text undo, not the mode's own page.

**The work:**

1. **The flip.** `WorkspaceModel.keepsWaitingSurfaces` is true for a window's workspace, so a note pane (`.post`, and a snippet group, `.pool`) that is not the active one mounts its own detail and answers `.waiting`. A window that is not key stays exactly as it is today (the ruling's condition c): `SplitWindowsUnchangedTests` holds. A book pane and every list surface are unchanged in this batch.
2. **One header, both states.** A waiting note pane shows the same masthead and the same bottom bar as the active one: nothing in the pane changes size when focus moves. The name line ("… · write — click to edit") is no longer drawn over a pane that keeps its surface; it stays only where a pane still shows the read tier.
3. **The active pane's sign (P-1397-1, PROVISIONAL):** the waiting pane's masthead is drawn in the voice's muted ink, the active one in full ink. Token roles only, no literal colour, no border, no change of size. The existing token pins hold.
4. **A click in the waiting pane (P-1397-2, PROVISIONAL):** one click makes the pane active and puts the caret where she clicked, in a text surface; anywhere else in the pane it makes the pane active and does only what that click does there. The click catcher never consumes the event (its existing pins hold).
5. **The place she scrolls a waiting pane to** is the place it has when it becomes active (it follows from 1; batch 0's pin says so).
5a. **Two guards U1a left without a pin of their own** (`vx-1397-orchestrator-look.md`, section 11): Find's own gate in a waiting editor, and the place a surface arriving in a waiting pane reads. With every guard taken out at once (U1a's `v2`), `findReplacesNothingInIt` and `aSurfaceBornInAWaitingPaneClaimsNothing` stayed green. For each: a pin that fails when that guard ALONE is removed, or the guard taken out with the reason it was never needed. One guard to a revert.
6. **What stands over a waiting page — RULED** ("THE ARCHITECT'S RULING on what stands over a waiting page", with U1a's table of 33 rows). Yours to build from it: **FIRST, row 30** (a held board refuses a drop, at Compare's two targets; its pin red without the fix; sweep every board's drop targets for the same shape); **row 29** (a right press makes its pane the active one before its menu opens, P-1397-5); **row 31** (only the active pane's bar speaks a receipt); **row 32** (a waiting pane's controls do not light for the tour). And two things to MEASURE before building anything for them: **row 10** (a find bar in each pane: does searching in one change the words or the count the other shows) and that **one press in the other pane both closes a popover and makes that pane active**. Report both readings; build nothing for row 10 until the architect has seen them.

**The pins:**

- Batch 0's `SplitFocusStabilityTests` (seven) and `SplitModeStabilityTests` (two, twelve cases each) GREEN at both sizes, each revert-verified: red again with the flag put back to false.
- Every pin of U1a's still green, unedited. `PaneSplitDoorTests`, `PaneMountTests`, `PaneMountWindowTests` unedited.
- The name line's pins (`PaneSplitTests`, "The unfocused pane's line"): they state today's line. Where the line is no longer drawn they cannot stay as they are — bring each to the architect with what replaces it, before editing one (the ruling's condition a).
- New: the header's ink follows the verdict and its geometry does not (both voices); a click on a word in a waiting pane lands the caret on that word (batch 0 measured "clicked offset 4504 · now caret {0, 0}" on today's code); a waiting pane scrolled by her opens where she scrolled it.
- `TutorialWalkTests.swift`'s eleven types ride every run.

**The measurement that can stop this batch (the ruling's P3 condition ii).** On a quiet machine — the orchestrator asks the stage holder for the window — the time of a keystroke in the active pane: with no split, with a 120-block note waiting beside it, and with a 1,200-block note waiting beside it; and the work a waiting pane does when focus moves (it should lay out nothing). Write the instrument as a measuring test that prints and asserts only that it could read. If typing slows with the waiting note's length, STOP and report: the ruling reopens. **With the same instrument, name what becomes of SwiftUI's five lines** ("Geometry action is cycling between duplicate values", each group after "<OnScrollGeometryChange Modifier> tried to update multiple times per frame"): on today's code and on the fix alike, each case of the paged-Read suite logs five of them while the read view stands in the other pane, and none where the other pane keeps its surface (the look file, section 16, read from two logs and traced to no line). Say which view's action logs them, whether the flip takes them out of a split, and whether a waiting surface logs any of its own. Build nothing for them: report.

**Fences.** As U1a's: no edit to `BlockRangeIndex`, `EditorEditRouting`, crystallization or `EditorDocument`; nothing under `Sync/`, custody or a schema; nothing more under `App/Variorum/Shared/` without telling the orchestrator first; the neighbouring run's four files (`LibraryCatalogView`, `BlockDecor`, `PoolPostsView`, `SidebarView`) not touched without saying so first. `ReadTakesView` is NOT retired in this batch (a pane in a window that is not key still shows it); U2 decides its end. New user-facing words: none are expected; if one is needed, it is sentence case, and `DeadVocabularyTests` and the wording sweeps join your suite list.

**A book's live note (finding F-1)** is not in this batch: a book pane keeps today's behaviour.

**Builds and the stage:** main is merged in (the merge commit of 2026-12-24, 22:14): build from the branch's tip, into `App/Variorum/DerivedData/vx1397` and nowhere else; this batch's own set-aside products are in `App/Variorum/DerivedData/vx1397-u1b-variants/`. (Batch V1435 was accepted on 2026-12-24 at 23:56, so the fence its open acceptance put on `Core/Views/SideColumn.swift` and on its set-aside folder is lifted; a change to that file is still a change to an accepted batch's fix and is said to the orchestrator first.) Otherwise as in V1435's brief (`nice -n 10 xcodebuild … -jobs 4`, one at a time, Debug only, the count of running builds read first; U1a's brief names `taskpolicy -b`, which is withdrawn), with whatever limit the orchestrator relays. Nothing builds or tests, the headless core runs included, before the orchestrator has passed you a place for it. Your suite list is made the same way (every type whose code names a changed type, your new pins, batch 0's nine pins, the tour's eleven). END YOUR TURN with `READY: …` when it compiles and your record is pushed; with your table when item 6 is reached; with a STOP if the measurement says so.

**Your record:** `### Batch U1b` under "Batch records", opened with a LIVE STATUS from your first commit.

## Batch U1b, second turn — the instrument, one more revert, two comments (a fresh `opus-implementer`; tests and comments only; written 2026-12-25 after "THE ARCHITECT'S RULING on batch U1b's first report")

**You continue a batch another implementer built; its session cannot be resumed.** The batch compiles and nothing of it has run. You change no line of the app. No design latitude: the four pieces below and nothing else; whatever else you find, you report.

**Read first:** CLAUDE.md and its loaded canon; `notes/SessionResiliencyProtocol.md`; `notes/TEXTKIT2_NOTES.md` in full (the batch is on the editor seam and the instrument reads an editor); in this file: "Cast and reading", "Checkpoint rules", "Environment traps", "Batch U1b brief", `### Batch U1b` whole, "THE ARCHITECT'S RULING on batch U1b's first report" whole, and in "THE ARCHITECT'S RULING on Batch 0's proposal" the P3 paragraph and conditions (a) to (g). The rest of this file is read only where one of these sends you.

**The work:**

1. **The instrument** (`WaitingPaneCostMeasurements.aKeystrokeBesideAWaitingNote`, in `SplitWaitingMeasurements.swift`). Beside the main thread's time, read the whole process's CPU time (every thread) over the same two stretches, "whole" and "at rest", and print it in each round's row and in the totals, in the same three numbers (the middle, the quarter above it, the worst). If the DEBUG build ALREADY keeps a count of database reads, print the reads asked in each stretch and name the counter in your record; add no counter to the app. Each row also says what the other pane holds ("a waiting surface" or "the read tier"), read from the shell and not assumed, so a log says what was measured. The arrangements, the rounds and the keys do not change, and it still asserts only that it could read. Say by reading (nothing runs in your turn) whether anything in the suite's three tests presumes a waiting surface and would fail its premise on today's code, where the other pane draws the read tier.
2. **A ninth revert, `park-unspent`:** the landing's spend taken out where a note's detail appears (`RootView`), named in your record before it starts, added to `notes/plans/vx-1397/u1b-reverts.py.txt`, built once, its products set aside under that name beside the others, and undone. It must turn `SplitWaitingPlaceTests.aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock` red; write down on which line you expect it.
3. **The two comments** the first turn named as now untrue (`PaneVerdictTests`: "the app ships it off"; the header of `PaneSplitTests`: two detail surfaces "cannot co-mount"): corrected in place to what is true now, by CLAUDE.md's comment rule, in a commit of their own; `Tools/comment-only` over the two files, its answer quoted in your record. No code token of either file changes. `ShellLandingMountTests` is NOT edited and its test is NOT deleted: that waits for the runs.
4. **Three products**, set aside under `App/Variorum/DerivedData/vx1397-u1b-variants/` by a clone of `Build/Products` alone, as the first turn made the others: `clean-2` (the committed tree after pieces 1 and 3), `flip-off-2` (the same with the `flip-off` edit, undone after) and `park-unspent`. For `clean-2`, show that its app is the app of `clean` (the linker's identity, as batch V1435's record did for `new` and `new-2`). Put the three runs at the head of `notes/plans/vx-1397/u1b-run.zsh.txt`: part 2 from `clean-2`; `WaitingPaneCostMeasurements` alone from `flip-off-2` (label `part-2-today`); `SplitWaitingPlaceTests` from `park-unspent` (label `red-park-unspent`). The first nine products are not rebuilt and not touched. Leave `DerivedData/vx1397` holding the committed tree's build.

**Builds:** Debug `build-for-testing` only, from `App/Variorum/`, into `App/Variorum/DerivedData/vx1397` and nowhere else: `nice -n 10 xcodebuild … -jobs 4`, one of yours at a time. Before each start count the builds running on the Mac (`ps -axo command | grep -cE '^/Applications/Xcode.*/usr/bin/(xcodebuild|swift-build|swift-test)'`) and start only at two or fewer; wait in the foreground otherwise. No Release build, no clone of a whole DerivedData folder. **No build starts at or after 2:55 on 2026-12-25** until the orchestrator says the quiet stretch has ended; a build still running at 2:50 is stopped by its own PID and said so. Nothing is launched and no test runs in your turn: you hold no stage claim.

**Your record:** under `### Batch U1b`, a heading "Second turn" with its own LIVE STATUS from your first commit: the pieces, the revert named before it starts, the three products by their hashes, what you expect each run to print. Commit per piece, push after each. END YOUR TURN with `READY-2: …` (the products' hashes and the three run lines), or with a STOP and its reason.

## Batch U1b, third turn — trace the five reds and the Compare reading, then mend (a fresh `opus-implementer`; written 2026-12-25 after "THE ARCHITECT'S RULING on batch U1b's first runs")

**You continue a batch two implementers built; neither session can be resumed.** Its first runs are read: five of its own pins are red on its own code. **No fix without a traced mechanism written into your record first**, and each fix lands with its pin shown red on the tree before it. For each red say plainly whether the fault is the app's or the pin's; a pin is changed only with that trace, and a pin that existed before this batch is not edited at all without the orchestrator's word.

**Read first:** as the second turn's brief lists, and also "THE ARCHITECT'S RULING on batch U1b's first runs", the second turn's record under `### Batch U1b`, and the look file's sections 21 to 23 (`notes/plans/fixes/vx-1397-orchestrator-look.md`).

**The work, in this order:**

1. `PanePressTests.aClickOnAWordPutsTheCaretOnItAndMovesNoPage` (both sizes; `PanePressTests.swift:58`). Start from what differs from the measuring suite's press on a popover, where the caret landed at the clicked offset with the keyboard that pane's.
2. **Compare, three readings that may be one cause:** `SplitModeStabilityTests.aPaneComesBackInItsModeOnItsPage` (laptop, Compare; `SplitFocusStabilityTests.swift:288`); `SplitWaitingPlaceTests.aBoardSheScrolledWhileItWaitedOpensThere` (Compare; line 37); and part 6, where Compare at the narrowest pane now reads the other pane's strip as differing up to 200 pt from the divider (36 and 32.5 before; the look file, section 22). Batch 0's throwaway build, with both panes mounted and no verdict delivered, held Compare still at both sizes: look first at what the verdict does to a Compare board (the hold, what closes over it, what its panes re-make, which pane is the live one).
3. `WaitingGuardTests.aSurfaceBornWaitingStandsWhereSheWasInItsNote` (Lenses; line 108).
4. `PaneHeaderSignTests.aStepOfTheTourLightsTheActivePanesControlAlone` (line 151: the active pane's control reported no frame).
5. With no stage turn of your own, trace from the code and from the kept evidence (`notes/plans/vx-1397-screens/runs/u1b/part-1` and `part-6`: each run's log and result bundle; local). A system service took a core for about 90 seconds every five minutes during that run (02:40:29, 02:45:30, 02:50:30): call a red a timing miss only with that test's own start and end from the bundle. Where reading cannot settle a mechanism, write the one diagnostic run you need (the test, what it would print, the minutes) and END YOUR TURN with it: the orchestrator runs it and a later turn builds from what it shows.
6. Small, in commits of their own: the further comments the second turn found untrue (`ShellRouter`'s docs of `park` and `spendLanding`; the doc of `aDetailUnmountingUnderAFocusMigrationStillLandsItsText`), shown comment-only by `Tools/comment-only`; the replacement pin's failing message, which should print the caret it found. `ShellLandingMountTests` is still not edited and its test not deleted.
7. **Products, once the fixes are in:** `clean-3` and every revert again on the fixed tree (the eight of the first turn's table, `flip-off` among them, and `park-unspent`), each set aside by a clone of `Build/Products` alone, plus one revert for each fix of yours; the suite list re-made by its script if a type was added; the run lines at the runner's head. The earlier products may then go.

**Fences:** as the batch's brief has them (the editor's identity files, `Shared/`, sync, the neighbouring run's four files; a change to `Core/Views/SideColumn.swift` is said first). **Builds:** as the second turn's brief has them (Debug `build-for-testing`, `nice -n 10 … -jobs 4`, one of yours at a time, count first and start at two or fewer, into `App/Variorum/DerivedData/vx1397` only), with whatever window the orchestrator relays at your start. Nothing is launched and no test runs in your turn.

**Added before the turn starts (2026-12-25, 04:05); where a line here differs from one above, this one binds.**

- **The five reds repeated alone** (the look file, sections 24 and 25): the five suites ran again by themselves from `clean-2`, and every red came back in its same case on its same line; by each failing case's own times in the two bundles none is a miss made by a loaded Mac. Item 5's caution about the system service therefore stands only for a red that is NEW. Each of the five is the app's or the pin's: say which, from a traced mechanism. The kept evidence now also holds `notes/plans/vx-1397-screens/runs/u1b/reds-alone` (its log and bundle). The red-on-the-tree-before evidence for a fix of one of these five is those two runs; a fix still names its revert in item 7.
- **Builds until about 5:45 on 2026-12-25:** start one only when the count of running builds shows ONE or none (not "two or fewer"); after 5:45 ask the orchestrator in your READY for the terms then. Wait in the foreground otherwise.
- **The disk:** the first nine set-aside products are already deleted; `clean-2`, `flip-off-2` and `park-unspent` stand. Read `df -g /` before each set-aside: with under 40 GB free, make NO new product folder. Set aside in this order, so that what matters most exists first: `clean-3`; `park-unspent` and `flip-off` rebuilt on the fixed tree (delete the old `park-unspent` and `flip-off-2` once the rebuilt one is hashed in your record); one revert for each fix of yours; then the first turn's other seven. `clean-2` is deleted by nobody but the orchestrator. If the 40 GB line is reached, stop there, say in READY-3 which products exist and which reverts are still to build, and end the turn.
- **Two writers:** beside you the orchestrator commits only two files, by path (`vx-1397-orchestrator-look.md` and `vx-1397-orchestrator-handoff.md`). Those commits are not a second implementer; anything else moving under you is: write nothing, report, stop.

**Your record:** under `### Batch U1b`, a heading "Third turn" with its own LIVE STATUS from your first commit: per red, the mechanism, app or pin, the fix and its pin, or what could not be settled. END YOUR TURN with `READY-3: …` (the products' hashes, the prediction for every part, the reverts' named reds), with `DIAGNOSTIC: …` (item 5), or with a STOP and its reason.

## Batch U1b, fourth turn — the old pin's deletion and the second half of the reverts (a fresh `opus-implementer`; narrow; written 2026-12-25, 04:41, before the fixed tree's runs; it starts only on the orchestrator's message, which says what those runs showed)

**You continue a batch three implementers built; none can be resumed.** No design latitude: the three pieces below and nothing else; whatever else you find, you report. You change no line of the app.

**Read first:** CLAUDE.md and its loaded canon; `notes/SessionResiliencyProtocol.md`; in this file "Cast and reading", "Checkpoint rules", "Environment traps", "Batch U1b, third turn" with its added paragraph, `### Batch U1b` from "The reverts, named before any of them starts" to the end of "Third turn", and "THE ARCHITECT'S RULING on batch U1b's first report", item 1; in `notes/plans/fixes/vx-1397-orchestrator-look.md`, sections 26 and 27 and every later section (the fixed tree's runs). `notes/TEXTKIT2_NOTES.md` is not needed for this turn: it edits one test file and builds.

**The work, in this order:**

0. **FIRST, added 2026-12-25, 06:53 after the fixed tree's first runs (the look file, section 28): trace the one red of part 1 before anything else, and change nothing before its mechanism stands in your record.** `SplitWaitingPlaceTests.aCompareSheJumpedFarIntoWhileItWaitedOpensAFewRowsEarlier` failed because its mark refused what it read: WHILE THE PANE WAITED the pin read "offset 1811.0 of 8935.0, top pane "B7 …" at 167.0", where the same act read "B31 … at 283.5" in both earlier runs (`reds-alone`, `part-1`); the page once active is the traced one in all three (B27 at 294.0, 1811 of 9347). The evidence is kept: `notes/plans/vx-1397-screens/runs/u1b/part-1-fixed` (its log and bundle). Say from the code and that evidence: what `Page.top` reads and when; what the third turn's change to the scroll (`SplitShell.scroll(_:by:_:)`, `opens(_:after:_:)`) changed in the order of waits, if anything; whether the waiting board had drawn the rows the jump landed among when it was read; and whether she can make this act at all (a press on a waiting pane's scroller wakes the pane; a wheel scrolls in steps). **App or pin.** If the pin's: mend its READING so it reads a settled page, never by widening the matcher (the look file, section 26, item 4, condition iii, binds), in a commit of its own. If the app's (a waiting board that does not draw what a jump lands among), build nothing: END YOUR TURN with a STOP and the trace. The mark must then hold steadily: say in READY-4 what makes it so.
1. **The old pin goes, on one condition.** Only if the orchestrator's start message says that `red-park-unspent` showed the replacement `SplitWaitingPlaceTests.aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock` RED (condition (ii) of the ruling's item 1): delete the test `ShellLandingMountTests.aRemountAfterAFocusRoundTripLandsAtTheRememberedCaret`, and what only it used. The suite's other tests are not touched; a comment that points at the deleted test is corrected in place. A commit of its own, whose message says why (its road is gone: a change of pane no longer unmounts a note's detail in the key window; its claim is held by the replacement, green on the fixed tree and red under `park-unspent`). If the start message does not say so, skip this piece and say that you did.
2. **The final tree's clean product, `clean-4`:** built from the committed tree after piece 1 and set aside by a clone of `Build/Products` alone. Show by `git diff 34b51f47e..HEAD -- App Sources` that nothing but that test's deletion separates it from `clean-3`'s tree, and quote the answer in your record.
3. **The second half of the reverts, on that tree:** `find-gate`, `place-write`, `place-takes`, `place-read`, `place-blocks`, `rules-1`, `rules-2` (`notes/plans/vx-1397/u1b-reverts.py.txt` makes each edit), each named in your record before it starts, built once, set aside under its name, and undone before the next. Before the first clone, delete of `park-unspent-2`, `flip-off-3` and `ring-forgotten` ONLY the ones the start message names as run, read and free to go (`flip-off-3` is also the control of the typing measurement's third sample and stays until that has run). If the start message names none, do pieces 0 to 2 only, and say in READY-4 that the second half is not built. `clean-2` and `clean-3` are deleted by nobody but the orchestrator. Read `df -g /` before EACH clone: under 35 GB free, make no folder, stop and say so. The run lines for `clean-4` (the same-tree clean run: part 1 whole again, `ShellLandingMountTests`, and the two suites that hold a jump test, `SplitModeStabilityTests` and `SplitWaitingPlaceTests`, twice more by themselves) and for the seven reverts go at the runner's head, with what each must turn red and what must stay green (the first turn's table; `place-takes` now turns the Takes case red ALONE, since the Lenses case is gone).

**Builds:** Debug `build-for-testing` only, from `App/Variorum/`, into `App/Variorum/DerivedData/vx1397` and nowhere else, `nice -n 10 xcodebuild … -jobs 4`, one of yours at a time, under the terms in the orchestrator's start message (the count at which a build may start; none in the ten minutes before a quiet stretch or during one). No Release build, no clone of a whole DerivedData folder. Nothing is launched and no test runs in your turn: you hold no stage claim.

**Fences and rules:** as the third turn's brief has them. Beside you the orchestrator commits only `vx-1397-orchestrator-look.md` and `vx-1397-orchestrator-handoff.md`, by path.

**Your record:** under `### Batch U1b`, a heading "Fourth turn" with its own LIVE STATUS from your first commit. END YOUR TURN with `READY-4: …` (which pieces were done, the products' hashes, each run line with its named reds), or with a STOP and its reason.

## Batch U1b, fifth turn — the mark beside the Library, and the hollow row (a fresh `opus-implementer`; narrow; trace first, each ruled before it is mended; written 2026-12-25, 16:40; it starts only on the orchestrator's message)

**You continue a batch four implementers built; none can be resumed.** Two things the final tree's runs left open (A and B), one question that is only READ (C), and nothing else; whatever else you find, you report. **This turn changes NO line of the app** (sharpened 16:53 on 2026-12-25, before the turn started): nothing under `App/Variorum/Variorum/`, `App/Variorum/Shared/` or `Sources/` but the named revert's edit, undone before you go on. If a trace of A or B finds a fault in the app, you write it down and STOP; you mend nothing there.

**Read first:** CLAUDE.md and its loaded canon; `notes/SessionResiliencyProtocol.md` (`notes/TEXTKIT2_NOTES.md` is not needed: the turn changes test files only); in this file "Cast and reading", "Checkpoint rules", "Environment traps", batch U1a's sections 3 to 5 ("What Write's editor does", "Going into waiting"), `### Batch U1b`'s "Fourth turn", and "THE ARCHITECT'S RULING on what stands over a waiting page"; in `notes/plans/fixes/vx-1397-orchestrator-look.md` sections 30, 31, 34 and 35.

**The work, in this order. For each: the mechanism in your record first, APP or PIN said plainly, one line to the orchestrator (`TRACE-A:` / `TRACE-B:`), and no mend before its ruling lands in the look file.**

- **A. `SplitLibraryOverdrawTests.theLibraryStaysInsideItsPane`, left pane, laptop window, Terminal: TRACED AND RULED, the instrument's** (the look file, section 35, item 1: the Mac's pointer rested on the block "A2" of the note beside the Library, and Write lights the grip of the block under the pointer). Yours is the MEND only: read how the rig takes its pictures and how `BlockDecor` hears the pointer, and propose (`TRACE-A:`) a change to the rig after which no strip depends on where a pointer rests, inside the ruling's bounds (no line of the app, no tolerance in pixels, no test that moves the pointer, no pin's claim changed). The appearance setting `hoverHandles` is the first place to look. Say whether the other pins that compare pictures of a waiting page (`PaneHeaderSignTests`, `SplitPaneOverdrawTests`) have the same opening; mend them the same way only if the ruling says so.
- **B. `WaitingGuardTests.aSurfaceBornWaitingStandsWhereSheWasInItsNote`, the Blocks case,** green under `place-blocks`. The orchestrator's reading (section 35, not measured): the DEBUG record of the workbench it asks still holds what the EARLIER workbench wrote. Confirm or refute it. If the pin's: it must read the workbench that stands now, and be red under `place-blocks`. **If her row comes back without the guard by another road, you remove nothing** (this replaces what section 35 of the look file allows): write what you found, with its file and line, and STOP; the orchestrator takes it to the coordinating session before anything else is done.
- **C. VX-1472, READ ONLY: this piece changes nothing,** neither the app nor a test, and proposes no mend. The question, on this tree: when Find is closed with Esc in the active pane of a split, does the keyboard come back to that pane's note? Read the road in the code from the Esc in Write's find bar to what the window then holds as its first responder, for a note alone and for a note beside a second one; say what the flip changed on that road, if anything (compare with `git show main:<path>` where a file differs). Write the answer into your record with files and lines, and say plainly that it is a reading and not a measurement. Close the piece with one line in your record, `READ-C: …`, one of: comes back · does not come back, as on the released app · worse than the released app, and how · cannot be told by reading, and why. It waits for no ruling and holds nothing up; do it while a ruling or a build is awaited.
- **D. Products, once A and B are ruled and mended:** `clean-5` and `place-blocks-5` (the `place-blocks` edit on that tree), set aside as the fourth turn made its own. Quote `git diff --stat cbf885689..HEAD -- App Sources`: test files and nothing else. The run lines at the runner's head: part 4 whole and `WaitingGuardTests` from `clean-5`; the Blocks revert; what each must say.

**Builds, fences, two writers, the record:** as the fourth turn's brief and its start message had them (Debug `build-for-testing`, `nice -n 10`, `-jobs 4`, one at a time, count first and start at two or fewer; a clone only at 40 GB free or more), with the terms in the start message. Your record is a heading "Fifth turn" under `### Batch U1b`. Nothing is launched and no test runs in your turn. END YOUR TURN with `READY-5: …`, or with a STOP and its reason.

## Batch U1b, the acceptance walk — brief (a fresh `opus-implementer`, briefed ONLY to walk; it changes no file under `App/`, `Sources/` or `Tools/`; written 2026-12-25 before the final product's runs; it starts only on the orchestrator's message, which carries the stage holder's GO, the claim line and the library's word)

**You walk a build; you fix nothing.** Batch U1b ("the flip": in a split, the pane that is not the active one keeps its surface) is built and its tests are read. This walk is the use-shaped evidence its acceptance needs. Whatever you find, you write down; a fault is never worked around and never mended by you.

**Read first:** CLAUDE.md and its loaded canon; `notes/SessionResiliencyProtocol.md`; `Tools/WalkKit/README.md` whole; in this file "Her words", "Done means", "Checkpoint rules", "Environment traps", "THE ARCHITECT'S RULING on what stands over a waiting page", and in "THE ARCHITECT'S RULING on batch U1b's first report" items 3 to 8; in `notes/plans/fixes/vx-1397-orchestrator-look.md` sections 15 and 19 (how this run's earlier walks were driven and left) and section 30. Nothing else of this file is needed.

**The build:** the Debug app of the final clean product, `App/Variorum/DerivedData/vx1397-u1b-variants/clean-5/Build/Products/Debug/Variorum.app` (its two hashes are in the start message: read them again before launch and stop if they differ). It is the dev-store Debug app (`io.lduarte.Variorum.debug`). **The library is a FRESH one of the walk's own** (the stage holder's word of 2026-12-25): the stage holder provides an empty place, this build makes its library there at its own version with the seeded books, and the stage holder sets it aside afterwards; the start message says when the place is ready. A fresh library opens on the Bookcase with cards in the band above the quick entry (the twelve words; iCloud Keychain; the tour's offer): **press no card but the tour's in step 16, never open the twelve words, and let no card's text into a picture** (crop it out). Dismiss a What's New sheet if one shows. Never `/Applications`, never her library, never the shared test library or another session's copy, never an `mcp__variorum__*` tool, never a Release build, no debugger.

**The walk has TWO HALVES, each under a claim of its own and each walked by a fresh walker** (the start message says which half is yours): the first half is the fixtures and steps 1 to 9 with their repeats at the large size; the second half is steps 10 to 17 and the two composite pictures. **At the seam** the first walker quits the app from Home's Bookcase (⌘Q through the walk kit), leaves the walk's notes IN the library for the second half, and puts back every preference key it changed (the window's frame among them), comparing with its export. The second walker reads the first's rows in the record before it starts and takes its own export.

**The stage holder's rules for a driver, binding:** every click as `cliclick dd:x,y w:150 du:x,y`; the pointer's left button read after every click and every drag, and a button found down released at that act's own end point (at most twice, else stop and tell the orchestrator); a drag along a divider ends `… w:400 du:<end>`; keys only through `Tools/WalkKit/keys.sh`; acts at least 2.2 s apart; the guard's stderr never discarded; region captures only (`screencapture -x -R`), kept under `notes/plans/vx-1397-screens/walk-u1b/` (ignored by git). Read the wing's name after launch. Open no note, book or fixture that is not the walk's own. Before launch export the Debug app's preferences; at the end restore every key the walk changed and compare with a second export. If a system prompt appears, type nothing, stop, tell the orchestrator.

**"pages" beside a second note is pressed in THIS walk on purpose, ONCE, as its LAST act** (step 17; the stage holder's word of 2026-12-25, which holds for this build alone): this build holds the accepted fix for the freeze (VX-1435), and no freeze is expected. Everything else the walk made is put away BEFORE that press. After it read the app's processor: if it is not back to idle within 20 seconds, end the Debug app by the pid YOU launched, nothing else, stop the walk and tell the orchestrator at once. On no other build, and at no other moment of this walk, is "pages" pressed with two things side by side.

**Fixtures, all the walk's own, made through the app's doors and sent to the Trash through the app at the end:** two long notes (about sixty short paragraphs each, each paragraph beginning with the note's letter and the paragraph's number, so a first visible line can be named: "A17 …"), one of them NAMED and one left UNNAMED; a third long note with takes on a few blocks (for Takes, Lenses and Compare); a three-block note; one note holding a Markdown checkbox line and a tag.

**How "it holds still" is read: by numbers and by a script, not by eye.** For each change of pane take the same region before and after (each pane's page below its header; and each header) and compare them pixel by pixel with a small script of your own that answers in words: how many pixels differ and in which rectangle. A caret that blinks or moves to the other pane is a small named rectangle; anything else is a finding. Beside it read, wherever the walk kit or the accessibility tree gives it: each header's frame, the first visible line's words, the selection, the find bar's count, the state of Edit ▸ Undo. Write the numbers into your record; do not open a still to check what a number already says.

**The walk, at the laptop size first (a window of 1270 × 840, an even split), in this order.** Steps marked ★ are repeated at the large size: the Pro's screen is 1728 × 1117 points, so the large window is the largest that fits it (about 1728 wide; write down its frame), not the tests' 2560 × 1340.

1. ★ **The three clicks a newcomer was given:** two notes side by side in Write; click in the right note, the left note, the right note again. Say what changed at each: only the headers' ink should.
2. ★ **Write beside Write, six changes of pane:** each pane scrolled to a place of its own first, a selection made in each, one word typed in each. Across the changes: both headers' heights, both first visible lines, both selections; then ⌘Z in each pane takes back that pane's own word.
3. ★ **The other pane in each of Takes, Read, Lenses, Compare and Blocks** (the note with takes), scrolled a few wheel steps into its page, beside a note in Write: four changes of pane each; the board's page and mode as left, by the comparison; the Write pane as in step 2.
4. **The place she scrolls a waiting pane to:** scroll the waiting pane by the wheel without clicking in it, then click in it: it is active where she scrolled it.
5. ★ **A click on a word in the waiting pane:** the caret is on that word (type one letter and read where it landed; take it back with ⌘Z).
6. **A checkbox in the waiting pane:** one click ticks it and makes the pane active; one ⌘Z in that pane takes the tick back.
7. **A click in the waiting pane's title, its find field (with Find open there) and a tag:** each makes the pane active and does what that click does there, and nothing else.
8. **A right press in the waiting pane's page:** the pane is the active one and the menu is the whole menu of the note under it (still S6, a crop around the menu and both headers). Esc.
9. **Find:** ⌘F in the active pane, a word that occurs several times, step twice; change pane and back: the bar, its words and its count as left. Then **the step the neighbouring run saw on the released app (VX-1472):** Find open in the active pane, a word typed, Esc, then two letters typed: say where the keyboard is and where the two letters landed. Then ⌘Z. **Driven so (added 2026-12-25, 17:12, from the fifth turn's reading):** before Find is opened, one word is typed in EACH note, so each has a step of its own to take back; after Esc and before any key, say whether a caret blinks and in which note; after the two letters and the ⌘Z, make the other note active and press ⌘Z there once: its own word must go. If the waiting note took the ⌘Z after Esc (its word gone, or its own undo a step short), this build is WORSE than the released app on this step, whose waiting pane keeps no undo: a finding inside U1b's own work, and it counts against acceptance.
10. **A receipt:** an act in the active pane that speaks a receipt (a commit with ⌘S, named, ⏎): only the active pane's bar says it. And a standing offer while the active pane hosts no receipt line, if one can be raised without an AI client: else say that it was not walked.
11. **The objection's retests** (the look file, section 3): the divider dragged narrower and wider and the window resized, with Write, Takes and the Library on either side in turn: what each pane draws and where it stops; typing and undo in each pane afterwards; and the note already showing in one pane asked for in the other (Open Beside from its row): never the same note twice.
12. *(moved: the "pages" press is step 17, the walk's last act.)*
13. **A far jump in Compare: the app's own answer** (the tests once read a movement of three or four rows here; that was the tests' misreading of hidden panes, the look file's section 30, and this step is what shows it in the app): Compare in the laptop-size split on the long note with takes, its pane the ACTIVE one; drag the scroller far into the note; capture the page's region; change pane and back, twice, capturing after each; compare: nothing should move. Then the same after scrolling there by the wheel. If anything moved, say how much, in pixels and in rows.
14. **A press held on a block's grip in the waiting pane, then dragged:** does the drag start in that one press, or does the press only wake the pane? Say which; drop back where it came from or cancel with Esc; then type one letter and say where it landed.
15. **The sign, for the eye (stills S1 to S4):** the named note active and the unnamed note waiting, then the reverse, in each voice (Terminal, Study) in light and in dark: for each of the four looks ONE strip holding both panes' headers in both arrangements. **A list beside a note (S5):** the Library in one pane, waiting, beside a note: its bar and the absence of any name line. **Compare below its floor (S7):** the divider dragged until Compare is at its narrowest beside a note: one still of the whole window.
16. **The tour's ring** (the library is the walk's own, so the tour may run and may mend what it likes): start the tour from Help ▸ Take the Onboarding Tutorial with two notes side by side where a step of it points at a control both panes draw (Read's `edit · read` switch is one: its step visits Read); change pane and straight back: the card stays beside the ring. If no step of the tour can be brought to stand over a split without fighting the tour's own driving, say what was tried and write "not walked: held by its pin and its revert". End the tour by its own door before step 17.

**The stills the orchestrator reads are TWO composite pictures, made by your script,** so that no single still has to be opened: `sign.png` (the four strips of step 15, stacked, each labelled with its voice and appearance in its file name order: Terminal light, Terminal dark, Study light, Study dark) and `others.png` (S5's header band, S6's crop, S7 scaled to the same width). Say for each, in words, what you see: does the eye find the active pane at once; does the unnamed note's day still read while it waits; what stands in the strip beside a narrow Compare. Your words are a reading, not the acceptance.

**Leave it as found, BEFORE step 17:** the voice, the appearance and every width as they were; the walk's notes in the Trash through the app, but for the one long note and the second note step 17 stands on; the preferences compared with the export; the pointer's button up.

17. **"pages" in a split, once (the fix's remainder, by hand):** in the voice the earlier walks did NOT use for it (Study), the long note beside a second note of the walk's own, Read ▸ read ▸ pages; the processor after the press (the rule above); then one page turned, and the processor again. A three-block note and the other places of the divider are held by the pin `theThreePressesLeaveTheAppAnswering` in the real shell and are not pressed by hand. Then the voice back as it was, the last two notes to the Trash through the app, and the app quit from Home's Bookcase by ⌘Q through the walk kit (never killed, unless the rule above applies).

**Your record:** a heading "The acceptance walk" under `### Batch U1b` in this file, with its own LIVE STATUS from your first commit: one row per step — what was done, what the app did, the numbers — and under it "Found", each finding with what was done, what was seen, and whether it is inside U1b's own work (the flip, the header's ink, the press, the guards, the receipt, the tour's ring) or outside it. Commit per few steps and push; the record and nothing else. END YOUR TURN with `WALKED: …` (every step by number: held, did not hold, or not walked and why; the two composite pictures' paths; what was left as found), or with a STOP and its reason. If your own context runs short, end at a step's end and say which steps are not walked.

**Added before the first half (2026-12-25, 17:33); where it differs from the text above, this holds.**

- **Two turns of yours, one session.** In the first you READ and PREPARE, with nothing on the screen: no launch, no click, no key, no capture. Prepare every script the half needs (the region comparison that answers in words, the fixtures' text, the drivers for the repeated changes of pane, the export and compare of the preferences), try each on files of your own, and end the turn with `PREPARED:` and one line on what is ready. The second starts with the orchestrator's message: the claim is then already taken, by the orchestrator, under the name `vx-1397`, and its minutes are running. You neither claim, renew nor release the stage. Nobody runs `Tools/stage status`: read the holder with `grep '^WHO=' ~/.variorum/stage.d/claim`, and act on the screen only while it says `vx-1397`.
- **The build** is `clean-5`: the app `d1e984888efc7eb1`, the tests `df56cf6bd29d2f2d` (the first 16 characters of the SHA-256 of `Variorum.debug.dylib` and of the test bundle's binary).
- **The library's place must be EMPTY before the first half's launch.** The stage holder has moved the shared test library away; the folder `Variorum-dev` in the Debug app's container must not exist. If it does, do not launch: stop and say so. After the launch read the new folder's number (`stat -f %i`) and write it down: the second half stands on the same folder and reads the number again before it launches.
- **On that library:** the Bookcase opens with two cards; press neither. A notice about a different library gets Return, once; nothing else is answered. "hmac check failed for pgno=1" in the log at launch or quit is known. The pointer is yours for the walk.
- **The clock.** The claim is 45 minutes. Do the laptop-size steps of the half in order first, then their ★ repeats at the large size. From the 36th minute begin nothing new: leave things as found, whatever is not walked is named as not walked. If a step fights you, two tries, then say so and go on.
- **At the end of each half:** Home's Bookcase, quit through the app's own menu, the preferences and the window's frame back as exported (compared), the clipboard empty, the pointer's button read as up. Then your closing line; the orchestrator releases the stage.
- **Nothing committed** names a session, a tab, a folder of hers or a home path; no attribution trailer; commit the record alone, by its path. Numbers from the scripts go into the rows; pictures stay in the ignored folder.

**Added before the second half (2026-12-25, 18:25); where it differs from the text above, this holds.**

- **The verdict on the batch is already given, and nothing in this half changes it:** U1b is NOT accepted, on the first half's F1 (the look file, section 38). So you walk for no verdict. Read each step for what it shows; whoever mends the batch works from your rows. Read the first half's rows and its "Found" before you prepare.
- **Your half:** steps 10, 11, 13, 14, 15, 16 and 17, with the two composite pictures. Two turns of one session, as in the first half: `PREPARED:` with nothing on the screen, then the walk on the orchestrator's message.
- **The library is the first half's own:** the stage holder puts the same folder back right before the GO. Its number (`stat -f %i`) must read **265908281** before you launch; any other number, or no folder: do not launch, stop and say so. So the first half's launch script, which stops when a folder stands there, has to ask for that number instead. The same launch line, with the same one argument.
- **What the first half left you:** its scripts, in `scripts/` of the walk's ignored folder (work on a copy of your own); five notes in the Pool; an empty Open list; no seeded books. Study, dark. "For the second half's walker", at the end of its record.
- **The order, and the clock** (45 minutes from the claim; the orchestrator can ask for 8 more before the 38th): 11, 13, 14, 10, 15, 16. From the 30th minute begin nothing new of these: leave things as found. Step 17 begins by the 35th minute, walked or not walked before it, because its answer is wanted by itself; it stays the last act.
- **Step 11 looks for F3 on purpose:** the window's edge DRAGGED by the pointer (the first half set the size in one step): after each drag, both pages compared before and after each pane is next made active, and once more at the following change. The same after the divider is dragged. Say by how much the words move, at which act, and whether the app's own numbers moved with them.
- **Steps that meet a known fault:** do not press Esc in Find while two notes stand side by side, and press ⌘Z only after a click in the page you mean (F1). A note's name opens without the keyboard (F2, ticket VX-1489): click once more into the open field before typing in it.
- **Step 14:** say it as the pointer did it: pressed on the grip in the waiting pane, held, moved; did anything lift, did a line show where it would drop; then what the same press does once the pane is active.
- **Step 15** changes the voice and the appearance through the app's own doors: Settings is opened for that alone, on the pane that holds them. No other pane is opened, and nothing that shows twelve words. Both go back as they were, by the export.
- **Step 16:** there are no seeded books. If the tour asks for one, take what the app itself offers for it; if it fights you, two tries, then "not walked" with what was tried.
- **Step 17, the rule again:** ONE press of "pages", in Study, the long note beside a second note, after everything else is put away. Read the app's processor use for the 20 seconds after the press and write the readings down. Back to idle: turn one page, read it again, then go back and quit as the step says. Not idle within 20 seconds: end the Debug app by the process id you launched and nothing else, and tell the orchestrator at once. **Its result stands on a line of its own in your closing message, beginning `STEP 17:`.**

## Sitting records

*(Her rulings land here the turn she gives them, in her words.)*

### 2026-12-24, about 22:57 — her word on the wave this run is part of (given to the coordinating session, relayed whole for this sentence)

- *"I want you to continue presiding over this and finish the current efforts that are already going, but we won't start any more new work in this wave"* → for this run: it finishes as scoped; nothing new is opened from it (a fault outside its own work becomes a ticket, a wish a line in her handoff).

### 2026-12-24, about 15:15 — her answer on where VX-1435's fix goes (given to the wave coordinator in its tab, in a dialog she asked it for; relayed to this run whole, in her words)

- **R-1397-1.** The question put to her: fix the freeze in this run's last batch, as a small fix of its own for a 1.7.1, or both. Her words, whole: *"just tested this myself on my app and saw the crash. at the same time, it seems like a rare event, so I think that it's alright to leave it in the split view run for now. It should definitely be in 1.8."* → BINDING: VX-1435's fix is in THIS run; it ships with 1.8; no 1.7.1 is made for it. The orchestrator's recommendation (a fix of its own, sooner) was not taken. She saw the freeze herself in her own released app: one more sighting, on her real Mac.
- The architect's placing, under that ruling: **a batch of its own, before the flip (U1b).** The cause is not traced, and the flip mounts a second note's surface in every split, so the freeze is traced and pinned on today's layout first and the flip is then built on a tree that holds the pin. The run now holds a fourth piece (U1, U2, U3 and this one); it is in at her word.


## Batch records

*(One section per batch, written by its implementer, opened with its LIVE STATUS.)*

### Batch 0 — reproduce, measure, pin red, trace, propose (implementer: Opus)

**LIVE STATUS**

*Not done in this batch: the mode suite's corrected Write case, the waiting-pane pin (Q-5) and the book suite have been written and NOT RUN; they need a short second window. No timing has been taken on a quiet machine.*

| Piece | State |
|---|---|
| Required reading | DONE (2026-12-23) |
| A. The instrument and the red pins | RUN once (2026-12-24, 00:14 to 00:35). The table is below. Header, first visible line, the scrolled waiting pane, selection, Find and undo are RED on today's code at both sizes; the column RED at the large one |
| B. The trace | DONE: every amount measured, and what the run contradicted is listed under the table. One reading has no trace yet: opening a side panel moves the page |
| C. VX-328 and its class | DONE but for a book's List, Index, Book and Read in Study and Book's exact floor (an instrument error, corrected, waiting for the second window). VX-328 is green today; its class is red |
| D. The proposal | DONE: measured, re-read, the recommendation stands (shape B) and rests on no time; two of its own conditions stay open |
| E. The second window | READY, NOT RUN: both builds are made and set aside (`DerivedData/vx1397-variants/clean` and `p1`), the tree is clean. To run: `clean` with `SplitModeStabilityTests` and `SplitBookTests`; `p1` with `SplitModeStabilityTests`. It settles: Write's page at the laptop size (unexplained until then), the Q-5 pin (expected RED in all twelve cases on `clean`), whether a mounted board holds still (`p1`, the recommendation's open condition), a book's four other modes in Study, Book's floor, and F-1 |

**Two throwaway builds, never committed (named here before either starts).** Each is one local edit to product code, built, its built products set aside, and the edit undone with `git checkout -- <file>` on a file this batch does not otherwise touch. A fresh session that finds either edit in `git diff` undoes it.

- **P-1, both panes mounted:** `PaneMount.kind(of:focused:windowIsKey:)` in `Workspace/WorkspaceNavigation.swift` answers by window alone (`windowIsKey ? .live : .readCheap`). It is not the second build shape; it is the cheapest way to MEASURE what a pane keeps when its surface is not taken down, and what breaks when nothing else changes.
- **R-350, the Library's clip taken out:** the two lines VX-350 added to `LibraryCatalogView`'s list column (`.frame(minWidth: 0, …)`, `.clipped()`), to test the belief that they are what stopped the Library drawing past the divider.

Both were built on 2026-12-23 and undone. P-1 was built once more on 2026-12-24 (00:45 to 00:52) for the second window and undone the same way; R-350 is not needed again. `git diff` against the last commit is empty, and `DerivedData/vx1397` holds the clean tree's build.

#### Words used below

- **Active pane:** the one she is in. **Waiting pane:** the other one, on screen and not active.
- **Live editor:** Write's own text view. **Read tier:** the plain read-only view a waiting pane shows today.
- **Shape A:** keep the mount rule and make the swap exact. **Shape B:** each pane keeps its surface, and what moves is which one is live. **Shape C:** a third shape found while tracing (the editor kept alive out of the window behind the read tier).

#### A. The instrument

Three files in `App/Variorum/VariorumTests/`. No product code was needed: every reading comes off views and oracles that already exist.

- `SplitShellHarness.swift` mounts the real shell with two 120-block notes side by side and reads a pane the same way whichever surface it mounts: the pane's own rectangle (its `PaneFocusCatcherView`), where the page starts, where the first line of prose stands with the page at its start, the column's left edge and measure, the first line whose letters are on screen with its height in the pane, the selection, the find bar.
- `SplitFocusStabilityTests` (the five properties of the done line, the column, and the place she scrolls the waiting pane to) and `SplitModeStabilityTests` (each mode comes back on its page) are the PINS. They state what is wanted and know nothing about how it is built.
- `SplitFocusMeasurements` and `SplitSwitchMeasurements` print and assert nothing about the split.
- `SplitPaneOverdrawTests`, `SplitLibraryOverdrawTests` and `SplitBookTests` are part C.

**The two widths.** Laptop: 1270 × 840, the app's own fresh window (`ShellSplit.defaultWindowSize`), which fits every current Mac laptop's default display; an even split gives each pane about 514 pt, where both text tiers sit at their smallest gutters. Large: 2560 × 1340, a 27-inch desktop display; an even split gives each pane about 1159 pt, past the 736 pt at which Write's column stops growing. The floor is a share of the row and not a number of points: `PaneLayout.minimumFraction` is 0.15, which is about 154 pt in the laptop window. It is measured as well.

**THE MEASURED TABLE (the first stage window, 2026-12-24, 00:14 to 00:35).** Part 1 is today's code (`clean`), part 2 the throwaway build P-1 with both panes mounted (`p1`). Quoted words are the tests' own printed lines. Logs, load samples and result bundles: `notes/plans/vx-1397-screens/runs/part1|part2|part3` (local). Each result line:

- part 1: `✘ Test run with 19 tests in 6 suites failed after 981.181 seconds with 33 issues.`
- part 2: `✘ Test run with 12 tests in 3 suites failed after 169.547 seconds with 3 issues.`
- part 3: `✘ Test run with 1 test in 1 suite failed after 79.041 seconds with 4 issues.`

*The done line's five properties, and the column. RED and GREEN are the pins' verdicts, the same at both sizes unless said.*

| Property | Today (`clean`) | Both mounted (`p1`) |
|---|---|---|
| The header: where the first line stands from the pane's top | **RED.** Terminal: 119.0 active, 72.0 waiting, a 47.0-pt move on every switch, five trips alike. Study: 125.0 and 72.0, 53.0 pt (the look's "about 53"). The page itself starts at 95.0 (Terminal) or 101.0 (Study) active and 50.0 waiting. | GREEN |
| The first visible line | **RED.** Leaving: always "block 1 line 1 (offset 0) at y 72.0", whatever she was reading. Coming back: exact, all five trips ("block 23 line 4 (offset 5371) at y 92.0" each time, laptop; "block 32 line 5 (offset 7538) at y 94.0", large). | GREEN |
| The place she scrolled the waiting pane to | **RED.** Laptop: "waiting, pane B showed block 19 line 5 (offset 4494) at y 36.0; made active, it shows block 1 line 1 (offset 0) at y 119.0". Large: from block 37 to block 1. | GREEN |
| The column: left edge and measure | Laptop **GREEN**: 28.0 + 463.0 in both states. Large **RED**: 242.0 + 680.0 active, 28.0 + 1108.0 waiting, so every line breaks elsewhere. | GREEN |
| The selection | **RED.** "she had selected {276, 24} in A and {281, 31} in B. Coming back to each: B {281, 0} \| A {276, 0}", every time: the caret's start kept, the length gone. | GREEN |
| Find | **RED.** "she left A with Find: bar up, on match 3 of 30. Coming back: bar gone, on no match". | GREEN |
| Text undo | **RED.** "back in A, ⌘Z had nothing to undo"; the typed word was kept in the text. | GREEN |

*During a switch* (`SplitSwitchMeasurements.theSwitchItself`). The harness draws on its own schedule, so this shows the ORDER of what a pane holds, not which frames reached a display.

| Moment | `clean`, six switches | `p1`, six switches |
|---|---|---|
| +59 to +71 ms | neither pane holds a view with its note's words | nothing changes: one state per pane from the first look to the last |
| +104 to +138 ms | the pane she left holds the read text, at the top of its note | |
| +144 to +168 ms | the pane she goes to holds its editor, at the TOP of its note ("block 1 line 1 (offset 0) at y 119.0") | |
| 3 to 13 ms later | the same editor at her place | |

*What a waiting pane shows, per mode* (`theWaitingPanesFace`, both sizes alike). Its line reads "The first note · takes" and so on in every case.

| Left in | Waiting, it draws | Back, it is in |
|---|---|---|
| Write | plain read prose at the top of the note | Write, at her place |
| Takes | the takes double, at the top (page 13469 long against the board's 9723, laptop) | Takes, at her place: the same pane "A8 begins here" at the same height, though the raw offset went from 900 of 9723 to 338 of 7768 |
| Read | plain read prose at the top | Read, at the TOP |
| Lenses | plain read prose at the top | Lenses, at the TOP |
| Compare | plain read prose at the top | Compare, at the TOP |
| Blocks | plain read prose at the top | Blocks, at the TOP |

So the mode always comes back, and four modes of six lose their page for good, not only while waiting. `SplitModeStabilityTests` is RED for Read, Lenses, Compare and Blocks at both sizes and GREEN for Takes at both.

**One case is unexplained, instrument suspected:** Write at the laptop size failed the same test ("left at offset 2400.0 of 11538.0; came back at offset 2407.0 of 11546.0"), while Write at the large size passed and the first-line pin shows Write's line coming back exactly. That case compared raw scroll offsets. The page had grown 8 pt and the offset 7, which is what a re-estimate of the text ABOVE the page would do (TEXTKIT2 §2) with the line standing still; the run does not prove it. The case now compares the line, as the first-line pin does. **It stays unexplained until it is run again.**

*Everything else the brief asked to measure.*

| Asked | Read |
|---|---|
| A side panel (the tray) open in the active pane | It CLOSES when the pane waits and is not there on return ("panel nil"). Laptop: opening it widens the pane's content to 572.0 in a 519.0 pane (part C) and wraps the masthead, moving the first line from 119.0 to 141.0. **Opening it also moves her page**: from block 23 line 4 to line 1 (laptop), from block 32 line 5 to block 33 line 2 (large, where the text did not even re-wrap: 680 before and after). The mechanism of that move is NOT traced. |
| A click on a word in the waiting pane | The clicked place is lost: "clicked offset 4504 · now caret {0, 0}, page at block 1 line 1", both sizes (a note's first time active; later it is the remembered caret). |
| The other WINDOW becoming key (one pane each) | The same fork, a bigger move: the first line goes from 119.0 to 47.0 (72 pt, no name line in a one-pane window), the page to the top, and the column from 680 to 983 (laptop) or 2273 (large). Coming back is exact. |
| The divider at its floor (0.15; 155.5 pt of pane) | Active, the pane's content is 291.0 wide and spills 67.8 pt past each edge; its masthead wraps, so the first line stands at 141.0 against 72.0 waiting: a 69-pt move. |

*Times, and what they can carry.* `clean`, milliseconds until both panes hold their words: 161, 157, 167, 159, 149, 158 at 120 blocks (28,115 characters); 338, 352, 318, 370, 351, 353 at 1,200 (282,332). The machine's load was sampled every five seconds: 11 when part 1 began, 37 when it ended, 45 to 56 at the end of part 2. Around these two cases it rose from about 20 (00:23:02) to 31 (00:23:22), so even the growth from 120 to 1,200 blocks is mixed with a rising load: it is consistent with a cost that grows with the note and does not prove one. No time is compared between `clean` and `p1`.

#### B. The trace (the mechanisms read in the code; the amounts measured in the first window)

The one cause under all of it: `RootView.paneDetail` (`RootView.swift:1478`) forks on `PaneMount.kind`, so a switch takes down the active pane's `PostDetailView` and builds a read view there, and takes down the other pane's read view and builds a `PostDetailView` there. Nothing is moved from one to the other.

| Symptom | Mechanism | Measured | Where |
|---|---|---|---|
| The header changes height | The active pane's chrome is the context bar and `PostDetailView`'s masthead (two rows, 12 pt above and 8 below). The waiting pane's is the context bar and a one-line name line, drawn only when `split && !focused`. The first line then adds its own top air: 24 pt in the editor, 14 + 8 in the read tier. | 47.0 pt Terminal (45.0 of chrome, 2.0 of top air), 53.0 Study (51.0 and 2.0), both sizes; 69.0 where a narrow masthead wraps | `PaneHost.swift:126–129`, `PostDetailView.swift:304–420`; `EditorTextView.swift:875`; `RootView.swift:1664` with `PaneSurface.makeReadSurface` |
| The page's foot changes | Write's bottom bar belongs to `EditorView`; the read tier has none. | seen in the pictures, not read as a number | `EditorView.swift:183` |
| Leaving a pane throws its page to the top | `readCheapProse` builds a new SwiftUI `ScrollView` (`.id("pane-read-…")`). Nothing gives it a place, and nothing reads the place the editor just recorded. The amount is the whole of whatever she had scrolled, so it is different every time. | always to block 1, line 1: 2,113 pt in one pane and 1,507 in the other, the amounts the test had scrolled | `RootView.swift:1651–1669` |
| Coming back restores the page | The editor's teardown records the reading line with its place (`EditorRouter.scrollPlaces`), and the next mount puts it back on the first layout after the text arrives, one step after the text is first in the view. | exact to the tenth of a point, ten returns of ten in Write; the top of the note is in the view for 3 to 13 ms first | `EditorViewModel.swift:659`, `EditorSurfaceController.swift:187–208` |
| The place she scrolled the waiting pane to is lost | The arriving editor restores ITS last place. The read tier's scroll position is read by nobody. The first time a note is made active it starts at the top (R-18l-1's first open). | block 19 to block 1 (laptop), 37 to 1 (large) | the same two sites; `CommandRouter.registerDetail` |
| A click in the waiting pane does not put the caret there | The read tier reports the clicked character; the shell drops it (`onFocusRequest: { _ in … }`). The caret goes to the remembered one. | clicked at 4504, the caret at 0 | `RootView.swift:1660` |
| The column moves | The read tier's gutter (`ProseGutter.pane`) has no cap; Write's column stops at 680 and centres. Under about 736 pt of pane the two agree; past it the whole note re-wraps. This is QUESTIONS #117, still open, whose recommended answer is to cap it. | 519-pt pane: 28.0 + 463.0 both ways. 1164-pt pane: 242.0 + 680.0 against 28.0 + 1108.0. 882.5-pt pane: 101.0 + 680.0 against 28.0 + 826.5 | `ProseGutter.swift:127–162` |
| The selection is lost | The editor is destroyed. What survives is one number per note, the caret's offset in its block; the arrival sets a caret of length 0. | {276, 24} came back as {276, 0} | `EditorViewModel.swift:2133–2135`, `CommandRouter.noteFocusedBlock` |
| Find is lost | The bar is AppKit's, and it lives in the editor's own scroll view. It goes with the view. The words survive only because macOS keeps them on the shared find pasteboard. Nothing in Write remembers that the bar was up. | match 3 of 30 to no bar | `EditorTextView.swift:919` |
| Text undo is lost | Each editor owns its undo history, emptied on purpose when the editor is taken down: the recorded steps point into that editor's text system, and running one afterwards crashed (VX-656). | nothing to undo on return | `EditorView.swift:901–909` and `:550`; `EditorViewModel.swift:684` |
| What a waiting pane shows, per mode | Takes: `ReadTakesView`, a different drawing of the takes (its own padding, no 680 measure, no tool row or bottom bar, at the top of the note). Every other mode: plain read prose, whatever she had open. The mode survives as one word in the name line. | the table in A | `RootView.swift:1642–1649`, `PaneHost.swift:196–235` |
| The other window becoming the key one | The same fork through its other input: `windowIsKey` is false, so EVERY pane of the first window goes to the read tier, with no name line in a one-pane window. Summoning the quick note does it too: the pad registers as a window. | 72.0 pt of header, the page to the top; the pad itself not measured | `RootView.swift:1384`, `WindowRegistry.activeWindowID` |
| Read, Lenses, Compare and Blocks lose their page on RETURN | Only Write (`scrollPlaces`) and Takes (`takesArticlePlaces`) remember a page. Read arrives at the note's current block, so a page she only scrolled is not remembered (the test scrolls and clicks nothing; a clicked block would be landed on). I found no page memory in Lenses, Compare or Blocks. From the code this is every re-mount's behaviour, a mode switch in one pane included; the split only makes it happen on every click across. | 2,400 pt to 0 in each, both sizes | `ReadModeView.swift` (the seed, "Read keeps no page of its own"); `EditorRouter.swift:76–113` |
| A side panel closes | Its state is the detail's own `@State`, so it goes with the detail. | open, then nil, then nil | `PostDetailView.swift:191` |

**Where the run contradicted this trace, or went past it:**

- It had not seen that four modes lose their page on return. That is new, and it is the largest thing the first draft missed.
- It had not mentioned the side panel closing.
- It called the arriving page "drawn first where it is not". The run shows the view HOLDS that page for 3 to 13 ms; whether a frame of it is ever displayed is not shown.
- The first draft did not know that opening a side panel moves the page she is reading. That is measured and not traced.
- Everything else in the table was confirmed as written.

#### C. VX-328 and its class

**The mechanism.** `RootView.paneRow` gives each pane `.frame(width:)` and does not clip it (`RootView.swift:1079–1081`). SwiftUI centres content that is wider than such a frame, so it spills equally over both edges; every overflow measured is the same on both sides to within half a point. The right pane is drawn after the left one. So a surface too wide for the RIGHT pane covers the left pane's edge, and one too wide for the LEFT pane covers the sidebar and slides under the right pane. Any surface with a minimum width can do it.

**`nothingAPaneHoldsDrawsOutsideItsPane` is RED in all four settings** (30, 30, 15 and 12 faults). The two oracles agree: at the even split the pixels of the waiting pane change beside exactly the two surfaces whose frames overflow, and reach 60.0 pt (Blocks) and 22.0 pt (the side panel) from the divider where the frames say 61.0 and 23.0. With the surfaces in the LEFT pane the other pane's picture never changes (22 of 22), because the right pane is drawn over the spill; the spill there lands on the sidebar.

**The floor table.** A floor is the narrowest pane the surface fits, checked by giving it a pane of that width. "+61" means it spills 61 pt past EACH edge. The row's pane widths: laptop even 519, large even 1164; at the divider's floor, laptop 155.7 and large 349.2. "Fits all" means no overflow even at 155.7. The note measured carries three tags, a comment, a book, a version and extra takes.

| Surface | Floor, Terminal | Floor, Study | Laptop, even | Large, even | Laptop, divider at its floor (T / S) | Large, divider at its floor (T) |
|---|---|---|---|---|---|---|
| Write | 284.5 | 250.0 | fits | fits | +64 / +47 | fits |
| Write with a side panel open | 565.5 | 531.0 | **+23 T, +6 S** | fits | +205 / +187 | +108 |
| Takes | 353.0 | 302.0 | fits | fits | +98 / +72 | +1.5 |
| Read (its editable face) | 309.5 | 309.5 | fits | fits | +77 / +77 | fits |
| Lenses | 214.5 | 214.5 | fits | fits | +29 / +29 | fits |
| Compare (two notes) | 229.5 | 223.5 | fits | fits | +37 / +33 | fits |
| Blocks | 641.5 | 641.5 | **+61 T and S** | fits | +243 / +243 | +146 |
| Canvas (Debug only) | 259.5 | 213.0 | fits | fits | +52 / +28 | fits |
| Library: List, Cards, Timeline, with the info panel, searching | fits all | fits all | fits | fits | fits | fits |
| Bookcase | 438.5 | 385.5 | fits | fits | +141 / +115 | +44 |
| Pool | fits all | fits all | fits | fits | fits | fits |
| Snippets | 334.5 | 287.0 | fits | fits | +89 / +65 | fits |
| A snippet group | 277.0 | 243.0 | fits | fits | +60 / +43 | fits |
| Archived | fits all | fits all | fits | fits | fits | fits |
| Trash | fits all | fits all | fits | fits | fits | fits |
| A tag's notes | fits all | fits all | fits | fits | fits | fits |
| A saved version, full size | 409.5 | 348.5 | fits | fits | +127 / +96 | +30 |
| A book, Outline | 406.0 | 362.5 | fits | fits | +125 / +103 | +28 |
| A book, List * | 286.5 | PENDING | fits | not run | +66 / PENDING | not run |
| A book, Index * | 346.5 | PENDING | fits | not run | +96 / PENDING | not run |
| A book, Book * | above 678, under 874: PENDING | PENDING | **+67.5 T** | not run | +247 / PENDING | not run |
| A book, Read * | 342.5 | PENDING | fits | not run | +94 / PENDING | not run |

\* Measured in a pane of the shell's shape and not in the shell (514.0 even, 154.2 at the floor). **The instrument was wrong for Study there:** it never started the voice, so its "study" rows were drawn in Terminal and are thrown away (its Outline read 405.5 in both, where the shell's Study Outline read 362.0). Its floor for Book was also not found: it asked once, at 649.5, and the surface then took 678.0. Both are corrected in `SplitBookTests`, not yet run. "Not run" at the large size is arithmetic for the even split (1164 is above every floor) and unmeasured at the divider's floor.

**So at the split's default, even, three of the things measured draw outside their pane in a laptop window: Blocks, Write with a side panel open, and a book's Book mode.** By the same sum, not measured, a side panel beside Takes (about 633) or Read (about 590) would too, and beside Lenses or Compare (about 495 and 510) would just fit. In a large window nothing does at the even split. Past that it is the divider: it lets a pane go to 15% of the row, about 155 pt, and only five of the table's rows fit there.

**Where the widest floors come from:**

- **Blocks**, 641: the list keeps 320 (`BlocksWorkbenchView.swift:440`), the seam is 1, and the context panel is up to 320. The panel alone could shrink to 260, which would make the floor 581, but it is sized from the width the row TOOK and not from the width it was given (`totalWidth`, `BlocksWorkbenchView.swift:261–270`), so an overflowing row feeds itself the room back. Measured at 641 in every pane under that.
- **A side panel**, 565.5 and 531.0: the panel's own minimum of 280 (`SideColumn`), the 1-pt seam, and Write's floor beside it (284, 249.5): the sum is exact in both voices. `SideColumnLayout.contentMinimum` asks for 320 beside the panel and cannot have it.
- **The others** were not traced to the line. They differ by voice, so they are rows of words that will not shrink further.

**VX-328 itself: green today, in all four settings, in all five of the Library's states** (`SplitLibraryOverdrawTests`, `✔ … with 4 test cases passed`). VX-350 (`d6e465a77`, 2026-10-18) came four days after the sighting and gave the Library's list column a frame that yields and a clip, and folded its controls at narrow widths.

**The build R-350 (the clip taken out) turns the same pin RED in all four settings**: the Library's floor becomes 310.5 (List, Cards, the info panel; Terminal), 460.5 (Timeline) and 590.5 (searching). One caution, kept as reported: at the even split only the SEARCHING Library in Terminal overflows (35.5 pt); the rest is at the narrowest divider. So the clip matters, and alone it does not fully explain October's half-width sighting: VX-350 also made the Library's controls fold, and this build kept that. The pin stays as the characterization that would catch its return.

**The sighting's own picture is still there to be had, from another surface.** With Blocks in the right pane of a laptop split the left pane's name line reads "click t" and stops, which is October's "clicl" (`pictures/pane-right_pane-laptop_window-terminal-Blocks…`).

#### D. THE PROPOSAL (the gate)

*Drafted before the run and re-read against it. What the run changed is said in section 4.*

##### 1. What each shape can deliver, property by property

This answers the objection on the record: shape B should not be built without a demonstrated need.

| Property | Shape A: the mount rule kept | Shape B: each pane keeps its surface |
|---|---|---|
| **The header's height** | EXACT. Draw the same masthead and the same bottom bar in both states, lifted out of the live detail. | EXACT. They are the same views, never replaced. |
| **The first visible line** | EXACT once settled, not in between. It needs three things: the read tier on Write's column and top air (QUESTIONS #117), the place handed over both ways, and a landing. Landing is the fragile part of TextKit 2 (TEXTKIT2 §2: heights below the viewport are estimates). `JumpPrimitive` lands within a point, but only after the arriving text has been laid out once, so the arriving view first holds the top of the note: 3 to 13 ms in the harness, after some 70 to 100 ms in which the pane holds no words at all. That gap CAN be hidden, by holding the outgoing view on screen until the arriving one is in place; the book's Outline already does it (VX-75, VX-82). | EXACT, with no landing at all: nothing re-lays the page out, because neither the view, its width nor its text changed. |
| **The selection** | EXACT in value. The range can be handed over and set. | EXACT. macOS draws a waiting selection in its quieter grey by itself. |
| **Find** | ON RETURN ONLY. The bar belongs to the editor's own scroll view, which the read tier does not have, so the bar leaves with the active state and is shown again on return. The match can be found again from the selection. | EXACT. The bar stays where it is. |
| **Text undo** | **NOT DELIVERED.** The recorded steps live inside the text system of the editor that is destroyed; a new editor cannot run them, and trying to keep them is the crash VX-656 fixed. Delivering it means either writing a text undo of our own for the live editor, or keeping that editor alive, which is shape C or B. | EXACT. The editor and its own history are never taken down. |
| **"You can't have anything but write open"** | Each mode needs a read-only double: Takes has one, which does not match the board, and Read, Lenses, Compare and Blocks would each need one written and kept in step for good. The other choice is to say no for them. | Every mode waits as itself. |

**Column B is no longer only an argument.** With both panes mounted and nothing else changed (P-1), all seven pins are GREEN at both sizes, and no pane showed more than one state from the first look after a switch to the last.

**So the need, in one line:** undo is in the done line and shape A cannot deliver it, and Find it delivers only on return. The first visible line is NOT part of the need: shape A can hold it, with more work. If the author did not need undo, Find while waiting, or modes other than Write side by side, shape A would be enough and would be my recommendation, because it leaves the liveness machinery alone.

**One more thing the run put on shape A's side of the scales:** Read, Lenses, Compare and Blocks lose their page even on RETURN, because a re-mount forgets it. Under the mount rule each would also need a page memory of its own, as Write and Takes have.

**The objection's other half, that B buys focus and undo problems of its own.** Undo: no longer true. Since VX-656 each editor answers with its own history, so two mounted editors cannot undo each other's typing. Focus: true, and it is most of B's work; section 3 lists every place that claims the keyboard or a global slot when it arrives, and each one must ask "is my pane the live one" first.

##### 2. The three shapes

**Shape A, the swap made exact.** What it would build: the masthead and bottom bar lifted above the fork; the read tier typeset like Write; a hand-over of place, selection and find state at each switch; doubles for the other modes. Editor-seam files: `EditorViewModel` (hand-over out and in), `EditorSurfaceController` (a landing before the first draw), `ReadPostView` and its model. Size: one and a half units for Write alone, then about one per further mode. P-3 and the mount-rule pins: unchanged.

**Shape B, liveness moves, mounting does not.** Section 3.

**Shape C, the editor kept alive out of the window.** The active pane mounts a live editor as today; when she leaves, the editor and its model are put aside whole and the read tier is shown; coming back re-attaches them. It delivers the selection, Find and undo on return, because the editor was never destroyed. But the waiting face is still a second surface, so it keeps every one of shape A's typesetting and landing problems, holds the full editor in memory anyway, and works for Write alone. It costs what B costs and delivers what A delivers. I set it aside.

##### 3. Shape B in full

**The rule.** `PaneMount.Kind` gains a third answer: `.live` (the focused pane of the key window), `.waiting` (another pane of the key window: its own surface stays mounted, and nothing in it is live), `.readCheap` (a window that is not key: exactly today's behaviour). `PaneHost` puts "is this pane live" in the environment once, and everything that registers or claims something reads that one value.

**The invariants, as pins can hold them:**

1. Exactly one pane in one window is `.live`: the existing `PaneMountTests` and `PaneMountWindowTests`, with their liveness counts unchanged.
2. Only the live pane is registered: `handlerCount == 1` and `activePostID` is the focused pane's. That is `aSplitWindowMountsExactlyOneDetailAndOneCommandHandler`, kept word for word. Registration follows liveness instead of mounting.
3. A pane on screen never rebuilds its surface because focus moved: the same view object before and after a switch.
4. A waiting pane takes no edit: no key, drop, find-replace or routed act reaches it before it is live.
5. A structural act's in-flight latch is per NOTE.

**P-3.** The one-live-ring lands on the authority, as the 13b notes require: `PaneTextAuthority` gains a "held" state, one more reason for `isLive` to answer no while `livePane` is remembered, beside the seal and the structural flight. `isLive` keeps its one answer; there is no second mechanism.

**The 13f precondition.** That gate ruled that if this shape is ever adopted the flight latch moves to a post-keyed shared authority FIRST. It should, although a waiting surface has no door that could open a second flight: a book in one pane and one of its notes in the other put one post under two mounted surfaces, and the latch is what keeps a second writer out if the liveness gate is ever wrong. The per-note object exists already (`AppSession.autosave(forPost:)`); the latch joins it. `EditorSurfaceController` and `TakesViewModel` own today's two.

**Every surface: what it registers, and what waiting means for it.**

| Surface | Registers or claims today | While waiting |
|---|---|---|
| The detail (`PostDetailView`) | the one detail registration (mode, tray, history, versions, tag field); the newest-version and date facts | unregisters; keeps its mode, its side panel and its place; registers again when live |
| Write | a routed-command handler; `EditorRouter.active` (on attach and on entering a window) and `.editing` (on every caret report); the place probe; the keyboard on arrival | handler off; claims neither slot; not editable; flushes, and turns an open tail into its block, as leaving does today; its caret, selection, find bar and undo stay |
| Takes | a handler; the takes-board attachment (it greys the menus); an authority; the find key hold; the place memories | handler and attachment off; authority held, so no ring and no live card; page, open fans and find stay |
| Lenses | a handler; an authority; the columns report the tour reads | the same |
| Compare | a handler; an authority over several notes | the same. Compare can hold the OTHER pane's note as a column, so the latch must be per note |
| Read | the read-edit attachment; the place probe; its edit face's one live block; paged Read's page-turn key monitor, which is window-wide | attachment off, live block at rest, and the page-turn monitor OFF, or an arrow key would turn both panes' pages |
| Blocks | an authority; its focused block (reported to the router); no handler | the authority held; its report is already dropped for a note that is not the active one |
| Canvas (Debug only) | a handler; an authority | the same |
| A book | its own `paneFocused` gate | unchanged. Its live note already goes to the read tier when the pane waits, so a book's undo and selection are still lost on a switch: a named remainder, outside the done line |
| Lists (Library, Bookcase, Pool and the rest) | nothing | unchanged |

**The keyboard.** Every arrival that claims it (`EditorViewModel`'s focus, find and write-intent landings and its jump to the note's end; `PaneSurface`'s attach and re-attach) asks for a live pane first. Making a pane live hands the keyboard to the text view that had it there.

**A click in the waiting pane.** The click catcher sees the press before the text view does and moves the focus; the press then goes on to the text view, which puts the caret where she clicked. That is the Mac's usual behaviour and it changes today's (the caret returns to the remembered place), so it is on the author's list below.

**Windows.** Left exactly as they are by this shape: a window that is not key goes to the read tier, which today means the first line up 72.0 pt, the page to the top of the note, and the column from 680 to 983 (laptop) or 2273 (large) wide, with everything back in place on return but the selection, Find and undo (read in the code for windows; measured for the split). The same rule could later answer `.waiting` for every window; the one new thing that brings is the SAME note mounted in two windows (allowed, her round 13), which is why the latch must be per note first. I would not do it in this run: a ticket, once the split has been lived in.

**A note that changes under a waiting pane** (another window, an AI client, sync). The waiting editor takes the change by the road it has today for any outside write: at once when nothing of hers is pending, changed words only, the reading line kept (`keepUntouchedReadingLine`). Nothing of hers can be pending, because going into waiting flushes.

**Cost, against P1 and P3.** From the code: the read tier is sized to its whole content, so it lays out the ENTIRE note on every switch (`ReadPostViewModel.remeasure`), where a waiting editor keeps its viewport's layout and lays out nothing. What was measured cannot carry that claim: today's switch took 149 to 167 ms at 120 blocks and 318 to 370 at 1,200, but the machine's load rose from about 20 to 31 between the two, so the growth is only consistent with it. The two builds' times are not compared at all. Memory: one more text view and its models, and there are at most two panes (`WorkspaceModel.maximumPanes`). Standing reads: the waiting detail keeps about ten small per-note observations where the read tier keeps two; every one is bounded by its own note, but some re-run on each autosave in the other pane. That is this shape's real price, it is NOT measured, and U1 measures it on a quiet machine: the time of a keystroke in the active pane with a 1,200-block note waiting beside it, against the same keystroke with no split. **P3's letter** says everything but the focused unit is "lightweight read-only text". A waiting editor is read-only and is not live, but it is the full editor's view. Whether that reads as P3 kept or P3 relaxed is for the architect to say, and if relaxed it is the author's call.

**Her standing rulings.** Free tiling: nothing here knows "left" or "right" or two; the rule is per pane. Never the same note twice in a split: untouched (`WorkspaceModel.select`). One live editor across all windows: invariant 1.

**The overdraw, in each shape.** Neither fixes it. Both need the same small change: the pane row clips each pane and lays its content from its leading edge, so nothing draws outside a pane whatever it holds. Under B it matters more, because a surface too wide for its pane stays on screen while waiting: at a laptop's even split that is Blocks, Write with a side panel open, and a book's Book mode, and at a narrow divider most surfaces (part C's table). What a surface should DO below its floor is a separate question: be cut, fold (as the Library's controls do), stop the divider, or say it needs more room.

**Size.** Three batches, inside the two units planned. U1a: the third kind, registration that follows liveness, the per-note latch; nothing visible changes; evidence is the existing pins word for word plus invariants 3 to 5. U1b: Write waits, and the masthead stays in both panes; evidence is the pins of this batch turned green and the walk at both widths. U2: the boards wait as themselves (evidence: `SplitModeStabilityTests`, its waiting-pane pin above all), `ReadTakesView` and the name line are retired, and the active pane's sign is built as the author chooses. U3: the clip.

**Editor-seam files:** `EditorView`, `EditorViewModel` (attach, the claims, the caret report, editability), `EditorSurfaceController` (the latch only), `PaneSurface` (the attach claim), `PaneTextAuthority`. Not touched: `BlockRangeIndex`, `EditorEditRouting`, crystallization, `EditorDocument`.

##### 4. The recommendation, re-read against the numbers

**Shape B, for the split, in the key window; windows left as they are and pinned so.** It is the only one of the three that delivers all five properties of the done line; it answers "you can't have anything but write open" instead of explaining it; and the invariants that protect the app from two live surfaces keep their pins unchanged, because the rule moves from "mounted" to "live" and stays one.

**What the run changed:**

- *Stronger.* For Write, B's column was an argument and is now a measurement (P-1, seven pins of seven). And what B saves is larger than I had read: four modes of six also lose their page on return, and a side panel closes.
- *Weaker.* I had counted the first visible line as part of the need. It is not: shape A can hold it, by holding the outgoing view until the arriving one has landed. The need rests on undo, on Find while waiting, and on the modes.
- *Confirmed as a real cost.* P-1 broke exactly what the 13f gate said it would: `aSplitWindowMountsExactlyOneDetailAndOneCommandHandler` went red on the handler count and on the registered note not following the active pane. Section 3's work is that.

**The list of what would change my mind, taken in turn:**

| Condition | Where it stands |
|---|---|
| A mounted pane does NOT hold its place, selection, Find or undo across a switch | SETTLED for Write: it holds. OPEN for the other modes: P-1 ran only the Write pins. The second window runs the mode suite on P-1, and if a mounted board does not hold still, U2 is a different size |
| The active pane's typing slows with the waiting note's length | OPEN. Nothing here measured it |
| The author says undo and Find need not survive a switch, and Write (and Takes) are all she wants side by side | HERS. Then shape A, for less |

**The recommendation rests on no time.** The times taken tonight support no comparison between the builds, and only weakly the growth inside one. The one time that could overturn it is the second row above; it belongs to U1, on a quiet machine, before U1 closes. If the gate wants it first, P-1 can give a rough bound in a quiet window of about ten minutes.

**What P-1 does not show:** that ⌘S, ⌘F or a menu act reaches the right pane (it does not, by design), that the keyboard follows the active pane, that a waiting pane refuses edits, or anything about windows. Those are U1's.

##### 5. What only the author can decide (for the orchestrator to put to her)

1. **How the active pane is shown.** With both headers the same height, what marks it: full ink against muted ink in the header, the accent on one edge, or both.
2. **A click on a word in the waiting pane:** the caret goes where she clicked (the Mac's habit), or the click only wakes the pane and her old place is kept.
3. **A surface whose pane is too narrow for it:** the four choices above, asked from part C's table. The everyday case is a laptop's even split with Blocks, a side panel, or a book's Book mode; everything else fits there.
4. **The wide pane's column** (QUESTIONS #117): under shape B a waiting note keeps Write's 680-pt centred column, where today it runs the pane's full width.

##### 6. The pin plan beyond what is written

| Pin | Its assertion | State |
|---|---|---|
| `SplitModeStabilityTests.aWaitingPaneShowsItsOwnModeWhereSheLeftIt`, six modes at two sizes (Q-5) | After the other pane is made active, the waiting pane's page fills the same rectangle of the pane, its words stand in the same column (left edge and measure), its length is within a twentieth, and the same line, text pane or offset is at the top, each to 1 pt. Geometry only: a perfect double would pass | WRITTEN, compiled, not run. Expected RED in all twelve cases today |
| `SplitModeStabilityTests.aPaneComesBackInItsModeOnItsPage` | the same place on return | corrected to compare Write's line; not run since |
| The surface is never rebuilt (invariant 3) | the pane's text view and scroll view are the same objects (`===`) before and after five round trips | U1a; it names shape B's build, so it is not written here |
| A waiting pane takes no edit (invariant 4) | with a pane waiting: its text views answer `isEditable == false`; a routed act, a drop and the find bar's Replace leave its text unchanged; its undo is not reachable by ⌘Z | U1a |
| The latch is per note (invariant 5) | a structural flight begun from one surface refuses a second one on the same note from another | U1a |
| Windows as they are | the readings of `theOtherWindowBecomingKey`, asserted | U1a |
| The keyboard follows the active pane | after a switch the window's first responder is the active pane's text view, and typing lands there | U1b |
| Typing cost | the keystroke measurement above, bounded | U1b, quiet window |

#### E. Findings to ticket, or to pull in at the gate

- **F-1, a book's live note loses its state when its pane waits.** `BookViewModel.liveFocusedPostID` answers nil while the pane is not the active one, so the Outline's live editor is swapped for the read tier and a new one is made on return: from the code its selection and text undo go with it, while the page stays (one scrolling page holds the whole book). READ, NOT MEASURED. `SplitBookTests.aBooksLiveNoteAcrossASwitch` is written to measure it.
- **F-2, a book's modes overflow a narrow pane.** At a laptop's even split only Book does: 649.0 pt of surface in a 514.0-pt pane, 67.5 past each edge. At the divider's floor all five do: Outline +125, List +66, Index +96, Book +247, Read +94 (Terminal). Study PENDING.
- **F-3, Read, Lenses, Compare and Blocks forget their page** whenever they are mounted again: 2,400 pt to 0 in each, both sizes. In a split it happens on every click across. From the code it happens on a mode switch in one pane too, which was not measured.
- **F-4, opening a side panel moves the page she is reading**: three lines at the laptop size, about as much at the large one, where the text does not even re-wrap. Measured, not traced; nothing to do with the split.
- **F-5, summoning the quick note or clicking another window takes the first window's editor down** (part B's windows row): 72 pt of header, the page to the top, undo and Find gone. The windows half of this run's complaint, left out of it by the proposal.

### Batch U1a — the plumbing: liveness follows the pane's verdict, not mounting (implementer: Opus)

**LIVE STATUS**

**Part 1's second attempt met a freeze of the released app (VX-1435), not a failure of a new pin** (below). The pages pin is rewritten so that it does not go there. **READY: all four products are built with it and set aside (11:38 to 11:44); nothing has run on them. Part 1 whole comes first, then the three reverts.** No revert's edit is in the tree. **Known remainder, not this batch's to fix (the architect's word): a waiting Compare board still takes a drop** (row 30 of the last table; the next batch's first item).

*Not done in this batch so far: part 1 of the clean run is RED BY NAME and has to run again whole; two of the 38 new pins are red; none of the three reverts has run, so every "red on the old code" is PENDING.*

| Piece | State |
|---|---|
| Required reading | DONE (2026-12-24) |
| 1. The latch is per note | COMMITTED (`768751e77`) |
| 2. The verdict delivered once (`.waiting`, the workspace's flag, the environment) | COMMITTED; `19be30c5e`. The app and every existing test compile with it unedited (`** TEST BUILD SUCCEEDED **`, 02:52, before the merge below) |
| 3. Every claim follows the verdict | COMMITTED (`3f4817c05`), the same build; the table below |
| 4. A waiting surface takes no edit | COMMITTED (`ff285cd7a`), the same build |
| 5. Going into waiting lands her pending typing | COMMITTED (`ff285cd7a`), the same build |
| The pins | written: `StructuralFlightPerNoteTests`, `PaneVerdictTests`, `PaneAuthorityHoldTests`, `WaitingEditorTests`, `SplitPaneLivenessTests`, `SplitWindowsUnchangedTests`. 36 of 38 passed in the first window, and 2 are red (below). Red on the old code: PENDING |
| `main` merged into the branch | DONE, `f36cc3cec` (`main` at `7c961d4c9`: `a5b970bd1` and one notes-only commit after it), no conflict |
| The phone target still compiles | YES: `xcodebuild build -scheme VariorumMobile -destination 'generic/platform=iOS Simulator'`, no simulator booted: `** BUILD SUCCEEDED **`, 03:55. The phone's own suites are not run here |

**Builds are free for this run since 05:05.** (The orchestrator stopped the first build of `v1` at 04:21 by its own process id, for another effort's timed tests: its log ends `** TEST BUILD INTERRUPTED **`, `EXIT 75`, which is that stop and not a build error.) **No revert is in flight; the tree is clean.** (Builds were paused from 07:45 to 08:44.) Next: part 1 whole on a quiet Mac; the three reverts are built after it.

| Products, under `App/Variorum/DerivedData/vx1397-u1a-variants/` | State |
|---|---|
| `clean` | SET ASIDE with the rewritten pages pin, `** TEST BUILD SUCCEEDED **`, 11:38 |
| `v1` | SET ASIDE with the repaired pins, `** TEST BUILD SUCCEEDED **`, 11:40; its app differs from `clean`'s |
| `v2` | SET ASIDE with the repaired pins, `** TEST BUILD SUCCEEDED **`, 11:42; its app differs from `clean`'s |
| `v3` | SET ASIDE with the repaired pins, `** TEST BUILD SUCCEEDED **`, 11:43; its app differs from `clean`'s |

**The first window, 2026-12-24, 08:35 to 09:03** (tree `eed743627` in source, the `clean` products, the test app in front). Logs and bundles: `notes/plans/vx-1397-screens/runs/u1a/part-1|2|3` (local).

| | Part 1, quiet | Part 2 | Part 3 |
|---|---|---|---|
| The run's own line | `✘ Test run with 139 tests in 20 suites failed after 188.927 seconds with 3 issues (including 1 known issue).` (the second host's alone) | `━ Test run with 1302 tests in 208 suites passed after 532.579 seconds with 13 known issues.` | `✔ Test run with 1216 tests in 192 suites passed after 530.312 seconds.` |
| The whole part, from its bundle | 268 executed: 264 passed, 3 failed, 1 expected failure; 2 skipped | 1292 executed: 1289 passed, 3 expected failures; 10 skipped | 1215 executed, all passed; 1 skipped |
| Verdict | **HOST CRASH: RED BY NAME** | GREEN | GREEN |
| Types named, suites executed | 37, 39 | 204, 208 | 190, 192 |
| The front | `CLOSE FAILED`: one host restart, at 08:40:30; what ran after it was not in front | held the front | held the front |
| Load, start and end | 2.14, 2.22 | 4.31, 15.16 | 16.42, 21.76 |

Parts 2 and 3 stand. Part 1 stays red until it runs again whole, in front, on a quiet Mac. One crash report, `Variorum-2026-12-24-084027.ips`, is part 1's: `Array._checkSubscript` under `SplitPaneLivenessTests.swift:237`. Four named types only skipped and so checked nothing here: `BlockHistoryCommitsCaptureTests`, `DebugOracleSingletonWindowTests`, `NoteExportMenuGateTests`, `TakesMarginGridCaptureTests`.

**The reds:**

- `SplitPaneLivenessTests.aWaitingPanesPagesListenToNoArrow`: "the instrument never saw: the page", then the crash, which is the pin's own read past the end of an array after that wait failed. TRACED, below: the pin's fault. Until it runs again nothing is known about a waiting pane's page-turn keys.
- `WaitingEditorTests.herTypingLandsAsThePaneStartsToWait`: `Expectation failed: !h.model.hasOpenTail`, with the two blocks in the store. TRACED, below: the pin's fault.
- `ActiveHostCloseTests.aRunAskedToBeActiveWasActiveFromTheHoldToHere`: the crash's consequence.

**Part 1 again, 2026-12-24, 10:57 to 11:07: STOPPED, and not by a new pin's failure.** The repaired pages pin pressed Read's switch as it should, chose `pages`, and the app froze: its main thread never came back. The orchestrator then reproduced the freeze by hand on a Debug build of the released 1.7 code, 2 of 2, once in each pane of a split at 1270 × 840 (Read, then `read`, then `pages`). It is the released app's own fault and older than this batch: **VX-1435**, not fixed in this run unless the author says so. One note with no split did not freeze, at that size or narrowed to 760.

- What ran before it: 127 passed, 0 failed, 1 skipped; 20 suites started of the 37 types named. No result line and no close line, so the part is red by name and has to run again whole. The new pins that ran, all in front: the verdict's and the authority's nine, and nine of `SplitPaneLivenessTests`' eleven. `herTypingLandsAsThePaneStartsToWait` was not reached: its repair is still PENDING.
- The app was in front from 10:57:37; no restart; no crash report. The run was stopped through its own runner, by its process id.
- What the freeze is, as far as it was read: `[Invalid Configuration] Geometry action is cycling between duplicate values`, then one SwiftUI update that never ends. macOS's own report of the spent processor time has the main thread in `NotePagesView`'s bottom bar; the orchestrator's samples put it in `NotePagesView.flipBar` → `MastheadRowTwo` → `TrailingFlow`. This batch's one change to that view (the page-turn monitor mounted by the verdict) is cleared.
- Logs: `notes/plans/vx-1397-screens/runs/u1a/part-1-again` (local), the system's report beside them.

**The pages pin, rewritten** so that no test chooses `pages` beside a second note while VX-1435 stands:

- `pagesTurnOnAnArrowOnlyWhileTheirPaneIsLive` mounts the pages view alone in a window of ordinary width and hands it the verdict through the environment, as the pane host does: waiting, live, waiting, live. Each time it sends a real right arrow and reads the words on the leaves. Live, they turn; waiting, they do not. No product change was needed.
- `aWaitingPanesPagesListenToNoArrow`, the same thing in a split, stays in the file, disabled in these words: "paged Read freezes beside a second note (VX-1435); this case returns with that fix". It shows among the skipped tests of every run.
- No other test chooses `pages` in a split, in this batch's six types or in batch 0's seven: Read opens on `edit`, its page form is not remembered between mounts, and only that case presses the switch. `SplitBookTests` puts a BOOK in its paged Book mode beside a note; that is another view, and it ran without a freeze in batch 0's windows.

**The two traces.** Each was taken as the app's fault until the trace said otherwise. Neither is; the repaired pins' run is PENDING.

1. **The page never showed because the pin never pressed the switch.** It pressed with `selectSegment(withTag: 1)`, and SwiftUI gives its segments no tags. Measured with a small off-screen program holding Read's own picker: the tags are `[0, 0]`; `selectSegment(withTag: 1)` answers false, the control's action then sends the segment already selected, and the face stays `edit` with one switch on screen; `selectedSegment = 1` and the same action turn the face to `read` and bring the second switch. So Read was never asked for its page. The pin then read the second switch out of an array of one, which killed the host. Repaired: the press is by the segment's place (as `MCPPaneTabsTests` already does it), and everything read after a wait is `#require`d, so the pin fails and cannot crash. It also asserts more than it did: over three round trips the waiting pane shows the very leaves she left, the same views with the same words, and listens to no arrow.
2. **The tail does close; the pin looked in the moment before.** The mint commits its block off the main actor (`TailCrystallizer.crystallizeIfNeeded`: `await runner.run`), and closes the tail when it is back on the main actor (`finishMint`). The pin's wait reads the store synchronously ON the main actor and stops at the first read that has both blocks; its next line asks about the tail in the same turn, before the mint can have come back. The run's own output agrees: the failure's printed value of `hasOpenTail`, read a moment later, is `false`. The pin now waits for the mint's own end (`awaitMintSettle`, the very task that closes the tail) and then asks. That is not a longer wait: a mint that ended with the tail open would fail it, and so would a tail never minted, because the store would not have the block. Ruling (f) is met. Looked at as the app's fault, the question left is a quit in that same moment: the leaving road an app with one surface has today lands its tail through the same kind of task, awaited by nobody, so the moment is no wider than it is now.

The other new pins were read for the same two shapes (a value read after a wait that can fail, a page asked in the turn the store was read). No other array is read that way; three `⌘Z` steps now `#require` that there is something to undo.

**Then the stage again, as two claims, both quiet:** part 1 whole, then the three reverts. No walk is planned by this batch: with the flag off she can see nothing different.

**The suites for the clean run** are `notes/plans/vx-1397/u1a-suites.txt`: 431 types, a test host for each part (one host does not hold half the target safely). Regrouped at the stage holder's word: part 1 runs on a quiet Mac, parts 2 and 3 may run beside other work.

| Part | Types named | `@Test` in them | Seconds, from the last whole Mac run | Minutes expected |
|---|---|---|---|---|
| 1. Quiet: measured time (20), the new pins (6), the eleven types of `TutorialWalkTests.swift` | 37 | 267, one of them disabled | 218 and 64; the pins never timed, put at 6 minutes from their own waits | 12 |
| 2 | 204 | 1298 | about 517 | 10 |
| 3 | 190 | 1212 | about 516 | 10 |

**The rule for part 1's first group:** every type that asserts a measured time against a bound, or judges by the clock what it samples, with the types that carry a cost or an arrival in their name. A wait with a ceiling ("until it lands, or give up") is not a time bound, and stays in parts 2 and 3. The sweep read every `#expect` and `#require` of the listed types whole. To the orchestrator's fourteen it added six: `EditorWindowSmokeTests` and `InlineEditorWindowTests` (a keystroke under 16.7 ms), `PhantomSpaceTests` (6 ms per thousand words), `BookOutlineLandingTests` (a landing under 2,500 ms), `SidebarSectionWindowMountTests` (samples 100 to 150 ms after a beat) and `TakesSeededEntryLandingTests` (a rest of 250 ms). Four of the fourteen assert no time by this reading and are kept there as asked: `EditorChurnCostTests` counts characters, `NoteIndexColumnScrollCostTests` counts lookups, `MastheadLayoutTests` and `BookMintLandingTests` wait under a ceiling.

A parameterized test counts once here and once per case in a result line. `CommentPanelHostSuites` (part 2) runs as three suites, itself and the two nested in it, and the active-host runner adds its own two (`ActiveHostHoldTests`, `ActiveHostCloseTests`) to every part, so a part executes more suites than it names.

**The list was checked two ways**, because a nested or misnamed type runs nothing and says nothing. By the sources (`notes/plans/vx-1397/u1a-suites-check.py.txt`: braces tracked, comments and strings blanked): every name is declared at file scope and holds tests. By the last whole run's enumeration: every name but this batch's six new types is a top-level type there. It caught three: `TutorialWalkTests` is a file and not a type; `CommentPanelReleaseTests` and `CommentPanelHostLeavingTests` are nested in `CommentPanelHostSuites`, which now stands for both.

#### The edit under `Shared/`

Told to the orchestrator before it was made, and approved with one condition: it is the only edit under `App/Variorum/Shared/` in this batch. It is six lines in `AutosaveCoordinator.swift`: a stored `structuralFlight` with its comment, inside `#if os(macOS)`. The latch's type is a new Mac-only file (`Variorum/Surface/StructuralFlight.swift`), so the phone compiles the code it compiled before. The phone's own latch (`MobileStructural`) is untouched.

#### 1. The latch

`EditorSurfaceController` and `TakesViewModel` each held a flag of their own. Both already hold the note's one `AutosaveCoordinator`, so the latch lives there and exists exactly as long as the typing pipeline it protects.

Two things the move brought with it, neither in the brief:

- **The latch is asked and taken in one step.** Five of the board's doors look at the flag, then flush and read the store, then set it; the two ceremony roads set it without looking. On one surface that window was narrow. Shared between surfaces it would let one act start inside another's and then end the other's latch. The act itself takes it now, and one that finds it taken refuses in the standing sentence and leaves it alone.
- **A surface hears the end of an act it did not fly.** During a flight Write holds back a delivery, the header's editability, the idle clock and stashed keys, and lets them go at its own flight's end. For another surface's act it had no such end, so a change that arrived meanwhile would have stood undelivered until some later write.

#### 2. The verdict, delivered once

- `PaneMount.Kind` has a third answer, `.waiting`: the pane holds its own surface and is not the live one. `PaneMount.kind` takes one more input, `othersWait`, false by default; `WorkspaceModel.keepsWaitingSurfaces` is that input, false in the app, and it belongs to one window's workspace. `WorkspaceModel.mount(of:windowIsKey:)` is the one call the two shells make.
- `PaneHost` puts the verdict in the environment (`EnvironmentValues.paneMount`, `Workspace/PaneLiveness.swift`). Nothing below it asks about focus, key windows or mounting again. A surface with no pane host above it (a sheet's content, a pin's bare mount) is live.
- `View.followsPaneLiveness` tells a surface when it appears and at every change while it stays.

#### 3 and 4. What Write's editor does (`Features/Editor/EditorPaneClaims.swift`, a new file by P-9)

One object holds everything an editor claims for being in the live pane, takes it when the verdict arrives and lets it go when it leaves. A waiting editor is not editable, refuses a drop at the first of AppKit's four steps, gives a right-click what a page to read gives, and is passed by for ⌘S; `shouldChangeText` and Find's replacement gate ask as well, so a road that never looks at `isEditable` is shut too. Nothing in the file touches the text, the layout or the undo stack.

#### 5. Going into waiting

What leaving a pane lands today is landed as it starts to wait: an act still in flight first, with the keys typed behind it, then the buffer, then the open tail's block. The tail goes through the idle clock's own mint and not `finalizeWork`'s: that one is written for a surface nothing will type in again. No savepoint is written, because the note is still shown.

#### The sweep: every claim, and what batch 0's table missed

Swept by the claim and not by the view: every registration, keyboard claim, local event monitor, key equivalent, authority owner and app-wide slot in the Mac target. The pins named are written and not yet run.

**The table's own rows** (part D section 3):

| Claim | How it follows the verdict | Pin |
|---|---|---|
| The one detail registration (`PostDetailView`) | `register()` / `handOver()` on the verdict; `CommandRouter.handOverDetail` lets go without treating it as the note leaving | `SplitPaneLivenessTests.whatTheAppHasOneOfFollowsTheActivePane` |
| The routed-command handlers (Write, Takes, Lenses, Compare, Canvas) | `takeCommands()` / `letCommandsGo()` on the verdict | the same, and `aBoardThatWaitsHoldsNothingAndTakesItUpAgain` for the other modes |
| `takesBoardAttached`, `readEditAttached`, the lens report | with their handlers | `aBoardThatWaitsHoldsNothingAndTakesItUpAgain` |
| `EditorRouter.active`, `.editing`, the place probe | `EditorPaneClaims` | `WaitingEditorTests.itsPlacesInTheAppGoWithTheVerdictAndComeBackWithIt`, `theOrderTheTwoPanesHearInDoesNotMatter`, `oneBornInAPaneThatWaitsClaimsNothing` |
| The one live ring (Takes, Lenses, Compare, Read's `edit`, Blocks, Canvas) | `PaneTextAuthority.hold()` / `release(showing:)`: the ring keeps its place, no pane is live, and a write from elsewhere cannot end it meanwhile | `PaneAuthorityHoldTests`, `aBoardsRingIsWhereSheLeftIt` |
| The keyboard | the pane that starts to wait lets it go (`PaneKeyboard`); the live surface takes it, unless something else in its own pane holds it | `theKeyboardIsTheActivePanesAndTypingLandsThere`, `aPaneThatWaitsKeepsNoKeyboardEvenWhenNobodyTakesIt` |
| Read's page-turn keys | the monitor is mounted in the live pane only | `pagesTurnOnAnArrowOnlyWhileTheirPaneIsLive`; in a split, `aWaitingPanesPagesListenToNoArrow`, disabled until VX-1435 is fixed |

**What the table does not name:**

| Site | What it claims | What it does now |
|---|---|---|
| ⌘S in the editor's own text view (`EditorTextView.performKeyEquivalent`) | AppKit offers a key equivalent to every view in the window, and this one has no first-responder test. With two editors mounted, ⌘S commits whichever stands first in the view tree | FIXED: let go while waiting. `WaitingEditorTests.commandSPassesItByForTheLiveOne` |
| The Takes find bar's second ask for its field | asks for the keyboard again 80 ms after it opens | FIXED: a held board asks for nothing. By reading; no pin of its own |
| The Commits and Lineage faces' arrow keys | the keyboard, on appearing | FIXED: they follow the verdict. By reading; no pin of its own |
| The newest-version and entry-date facts | the router drops them at a hand-over, and the held observation speaks only on a CHANGE, so they would stay gone | FIXED: said again on becoming live. `whatTheMenusKnowOfTheNoteComesBackWithItsPane` |
| The current block | a click that wakes a waiting pane reports its block before the note is the registered one, and the report is dropped | FIXED: each surface says it again on becoming live |
| The mode a waiting detail reports | `noteMode` has no note on it: a waiting detail changing mode would set the active note's | FIXED: only the registered detail speaks |
| A tray asked for from a waiting pane's own bar | the leaving detail clears parked requests, and in a hand-over the leaving pane may go first | FIXED: a hand-over keeps a request parked for another note. `aTrayAskedForFromTheWaitingPanesBarOpensOnItsNote` |
| Write's right-click menu | its acts run on the waiting note | FIXED: a page to read's menu. `itsRightClickOffersNoActOnTheNote` |
| What stands over a waiting page (the take panel, comments, the ceremonies, the commit field, the board's own sheets held on its model) | each acts on the note she left | FIXED: they close as the pane starts to wait, as they do when it leaves |
| Write's take panel (`WriteTakesPanel`) | a sixth routed-command handler, an attachment, an authority of its own | NOT A CLAIM of a waiting pane: Write closes it as the pane starts to wait, and it lets go as it goes |
| A surface that ARRIVES in a pane that waits | the arrival read "the note's current block" from the router, which speaks for the registered note alone | FIXED: it lands on this run's place in its own note, with no reveal and no flash. `aSurfaceBornInAWaitingPaneClaimsNothing` |

**Observed and left alone, for U1b or U2:** a sheet a VIEW holds in its own state (a lens name, a diff, a picker, the tray over Read and Blocks) does not close when its pane starts to wait; a waiting board's panes keep their own right-click menu; Blocks, Compare and Canvas run structural acts that take no latch at all, today as before.

#### The behavioural reverts, named before any of them starts

Each is built once from the committed tree, its products set aside under `App/Variorum/DerivedData/vx1397-u1a-variants/<name>` (local), and undone with `git checkout -- App/Variorum/Variorum` before the next. No test source changes between them. The clean tree's products are set aside the same way, as `clean`.

| Revert | What it puts back | What must go RED |
|---|---|---|
| `v1`, mounted means live | The rule the app had: `PaneHost` says `.live` to every pane that holds a surface, an editor ignores the verdict, a window that is not key may keep a waiting surface, and Write's latch is its own again | `StructuralFlightPerNoteTests` (4 of 5: the fifth is about one surface); in `SplitPaneLivenessTests` everything but the views' identity, the board's ring, and the pages alone (they are handed their verdict and never meet the pane host); in `WaitingEditorTests` everything but the caret, selection and history; `SplitWindowsUnchangedTests` with the flag true, and not with it false; `PaneVerdictTests.aWindowThatIsNotKeyMountsNothingWhateverItKeeps` and `whetherPanesWaitIsEachWorkspacesOwn` |
| `v2`, each guard off by itself, the verdict still delivered | the pane keeps its keyboard as it starts to wait · a hand-over clears every parked request · the two facts are not said again · a drag and a right-click are answered while waiting · Find's gate and `shouldChangeText` do not ask · a waiting caret reports its place · a waiting arrival reads the active note's place · an act in flight does not hold the page open · the open tail is not minted · ⌘S stays wired and the typing history ends with the claims · a held ring can still be ended from outside · the ring comes back as a caret · the page-turn keys follow mounting | `aPaneThatWaitsKeepsNoKeyboardEvenWhenNobodyTakesIt`, `aTrayAskedForFromTheWaitingPanesBarOpensOnItsNote`, `whatTheMenusKnowOfTheNoteComesBackWithItsPane`, `aDropIsRefusedWhereThePointerIs`, `itsRightClickOffersNoActOnTheNote`, `findReplacesNothingInIt`, `noCharacterReachesItByAnyRoad`, `itTakesWhatIsWrittenElsewhereAndSpeaksForNobody`, `aSurfaceBornInAWaitingPaneClaimsNothing`, `anActStillLandingLandsWithTheKeysTypedBehindIt`, `herTypingLandsAsThePaneStartsToWait`, `commandSPassesItByForTheLiveOne`, `theCaretTheSelectionAndTheTypingHistoryAreThereWhenItIsLiveAgain`, two of `PaneAuthorityHoldTests`, `aBoardsRingIsWhereSheLeftIt`, `pagesTurnOnAnArrowOnlyWhileTheirPaneIsLive` |
| `v3`, the input unread | today's app: every pane beside the live one draws the read tier | `aPaneKeepsTheVeryViewsItHad`; `PaneVerdictTests.exactlyOnePaneIsLiveAndTheOthersWait`, `whetherPanesWaitIsEachWorkspacesOwn` |

A pin that stays green under its revert is hollow for that row, and is recorded as such.

**Batch 0's own pins** (`SplitFocusStabilityTests`, `SplitModeStabilityTests`, `SplitBookTests`) read the app as it ships, with the flag off, and are RED on today's behaviour until the flag is turned on. They are not in this batch's list; the measuring suites assert nothing.

#### What can stand over a note's page, and what happens to it when the pane starts to wait (for the architect)

*Read from the code at `bead3a615`, 2026-12-24, with no build and no run. What is measured says so; everything else is read. Paths are under `App/Variorum/Variorum/`, shortened to the file's name.*

**Four facts that settle most rows.**

1. **The comments panel is never part of a pane's layout.** It is a sheet on the window (Write, the Takes and Lenses bar, Write's take panel) or a popover on a comment's face (Takes, Compare). So is every panel with an entry field that writes to the note: the take panel, the ceremonies, the commit field, the label and lens names. The rule's "the comments panel stays, read-only" has nothing to apply to today: she cannot press in the other pane while the sheet is up, and pressing there closes the popover. A comments panel that stands beside the page while she works in the other note would be a new thing, and hers to ask for.
2. **A left press anywhere in a waiting pane makes that pane the active one before the press does anything else** (`PaneFocusCatcher.swift:131`, a monitor on the mouse going down; it covers the whole pane, side panel and bars included). So every button, row and field in a waiting pane already belongs to the active pane by the time it acts, and "taking nothing" needs no greying. What is left to shut is what does not begin with a left press in that pane: a right press, a drop, a key, and what moves by itself.
3. **No key changes panes.** A pane starts to wait because she pressed in the other one, or because the app itself opened something beside it. So a sheet on the window can only be left standing by the second road, and closing it there is a belt.
4. **What takes height or width is what must not close:** the side panel, Read's index, Blocks' panel, the two find bars, the picked-blocks banner, History & Lineage. Closing any of them moves the page (Q-1). Nothing else in the table changes a pane's geometry by closing.

**The columns:** *Press?* is whether she can press in the other pane while it is up. *Now* is what this batch does with the flag on. *Whose* is who I think rules it: A, the architect; **HERS**, the author.

| # | What, and where it is decided | How it is presented | Press? | What it claims | Now | Proposal, what "taking nothing" needs, and geometry | Whose |
|---|---|---|---|---|---|---|---|
| **In the pane's layout** | | | | | | | |
| 1 | The side panel's column and its five occupants (`PostDetailView.swift:515`, `SideColumn.swift:117`) | layout, takes width | yes | nothing of its own | stays, untouched | STAYS. Closing it re-wraps the page | A |
| 2 | · References (`ReferencePanel.swift:23`) | in 1 | yes | its web, PDF or preview view and the "Add URL…" field can hold the keyboard | stays; the pane lets the keyboard go | STAYS. An unsent URL stays in the field. Scrolling a PDF there without a press still remembers its page: her reading place, no words of the note | A |
| 3 | · Snippets (`ScrapsPanel.swift:49`) | in 1 | yes | it starts drags (`:155`) | stays | STAYS. Its drag is row 33 | A |
| 4 | · This note's tray (`TrayPanel.swift:768`) | in 1; its last question is a dialog (`:1463`) | yes; not under the dialog | nothing | stays | STAYS | A |
| 5 | · Versions (`NoteVersionsPane.swift:194`) | in 1; two dialogs (`:272`, `:286`) | yes; not under a dialog | nothing | stays | STAYS | A |
| 6 | · The Book Panel (`BookPanelView.swift:21`) | in 1 | yes | drops of its own rows only (`:607`; the token names its panel) | stays | STAYS. Its two right-click menus are row 29 | A |
| 7 | Read's index column (`NoteIndexColumn.swift:33`) | layout, takes width | yes | the filter field's keyboard | stays, the filter with it | STAYS | A |
| 8 | Blocks' panel for the focused block (`BlocksWorkbenchView.swift:236`) | layout, takes width | yes | nothing | stays | STAYS | A |
| 9 | History & Lineage (`PostDetailView.swift:454`, `CommitsFaceView.swift:31`) | layout: it takes the whole pane in place of the mode | yes | the arrow keys, by focus (`:97`) | stays; the arrow keys are let go and taken back | STAYS. She is reading it | A |
| 10 | Write's find bar (AppKit's own, `EditorTextView.swift:930`) | layout: height inside the page's scroll view | yes | its fields; ⌘G and ⌘E through the keyboard | stays; Replace changes nothing while the pane waits | STAYS (the done line's Find). **One thing to measure in U1b:** AppKit keeps the search words on one pasteboard for the whole system, and the bar's count reads it (`FindReadout.swift`), so with a find bar in each pane, searching in one may change the words or the count the other shows. PENDING; batch 0 had a find bar in one pane only | A, then **HERS** if the two cannot be kept apart |
| 11 | Takes' find bar (`TakesBoardView.swift:255`, `TakesFindBar.swift:19`) | layout: a row above the board | yes | the field; a hold on keys typed right after ⌘F (`TakesFindKeyHold.swift:330`) | stays; the hold ends and the kept keys land in its field; it no longer asks for the keyboard | STAYS. It has its own words, not the pasteboard's | A |
| 12 | The picked-blocks banner (Write: `EditorView.swift:282`; Takes: `TakesBoardView.swift:745`) | layout: a row, there only while blocks are picked | yes | nothing | stays, the picks with it | STAYS. The picks are her selection (Q-2) | A |
| 13 | Canvas's take switcher on a card (`CanvasView.swift:933`; Debug only) | in the card | yes | nothing | stays | STAYS | A |
| **Fields in place** | | | | | | | |
| 14 | The title while she renames it (`PostDetailView.swift:962`) | in the title's own box | yes | the keyboard | the pane lets the keyboard go, and the field's own rule for that FILES the name | ENDS as today. No geometry: the box is the same | A |
| 15 | The masthead's tag field (`MastheadTagCluster.swift:130`) | slides over the row, takes no width | yes | the keyboard | the keyboard is let go; then its own rule: it closes on a note that has tags and stays out, with what she typed, on a note that has none | ENDS as today, on both kinds of note | A |
| 16 | The filter fields (`NoteIndexColumn.swift:249`, `BlocksWorkbenchView.swift:396`) and "Add URL…" (`ReferencePanel.swift:94`) | in rows 2, 7 and 8 | yes | the keyboard | let go; the words stay | STAY, unsent | A |
| **Drawn over the pane** | | | | | | | |
| 17 | Takes' `show ▾` (`TakesBoardView.swift:278`) | an overlay inside the board | yes: a press in the OTHER pane does not reach the layer that closes it | nothing | closes | ENDS, as a menu does. No geometry | A |
| **Popovers** (a press anywhere else closes them) | | | | | | | |
| 18 | The commit's name, ⌘S (`SavepointNameField.swift:495`; Write, Takes, Lenses, Compare, Canvas) | popover at the bar | yes, and the press closes it | the keyboard | closed by its owner; every leave but ⎋ FILES the commit | ENDS as today | A |
| 19 | Renaming a commit in History (`CommitsFaceView.swift:331`) | popover | the same | the keyboard | untouched; the press closes it and the old name stands | ENDS as today | A |
| 20 | The comments panel on a comment's face (`CommentGutterFace.swift:150`; Takes, Compare) | popover | the same | its entry fields | untouched; the press closes it, edits file, a half-written new comment is kept as a draft | ENDS as today. Nothing to make read-only (fact 1) | A |
| 21 | Formatting (`CommitBar.swift:425`), the date (`CommitBar.swift:841`, `TakesBottomBar.swift:587`), the word target (`WordTargetFace.swift:258`), the books a note is in (`MembershipChip.swift:103`), Lenses' `?` (`LensesBoardView.swift:413`), History's take list (`CommitsFaceView.swift:434`) | popovers | the same | a field in some | untouched; the press closes them; a target typed and not sent is lost, as today | END as today | A |
| 22 | The context bar's book list (`ContextBar.swift:256`) and the sharing icon (`MCPSharedIcon.swift:116`) | popovers on the pane's bar, which a waiting pane already has today | the same | nothing | untouched | END as today | A |
| **Menus** | | | | | | | |
| 23 | Every pull-down: the mode menu, block, note, more, style, note actions, the merge roads, + column, sort and show, the `⋯` on a row, a take card's menu | the system's own menu | no: while a menu is open the first press only closes it | nothing after it closes | untouched | nothing needed | A |
| **Sheets and dialogs on the window** (she cannot press in the other pane; fact 3) | | | | | | | |
| 24 | Write's take panel (`EditorView.swift:199`, `WriteTakesPanel.swift:27`) | sheet | no | a command handler, an attachment that greys the menus, a live take of its own | closes, and lets all three go | keep the close, as the belt | A |
| 25 | Comments as a sheet (`EditorView.swift:233`, `TakesBottomBar.swift:323`, `WriteTakesPanel.swift:281`) | sheet | no | its entry fields, a key monitor (`CommentsPanel.swift:837`) | Write's and the boards' close; a half-written comment is kept | keep | A |
| 26 | The two ceremonies (`EditorView.swift:238`, `:243`; `TakesBoardView.swift:375`; `LensesBoardView.swift:205`) and "Make one block across boundaries?" (`EditorView.swift:249`) | sheets and a dialog | no | a key monitor (`DivideWSheet.swift:464`) | close; no row was touched | keep | A |
| 27 | The tray, Versions, History as sheets, where no side panel exists (`EditorView.swift:218`; `CommitBar.swift:277`, `:290`; `TakesBottomBar.swift:312`, `:331`, `:351`), and a take's label (`:339`) | sheets | no | fields in the last | close | keep | A |
| 28 | What a VIEW holds in its own state: lens names (`EditorView.swift:208`, `TakesBoardView.swift:370`, `LensesBoardView.swift:195`, `:200`, `CanvasView.swift:235`), differences (`TakesBoardView.swift:365`, `LensesBoardView.swift:190`, `CompareBoardView.swift:1412`), Compare's note picker (`:1421`) and its question (`:1436`), the tray over Read (`NoteIndexColumn.swift:202`) and Blocks (`BlocksWorkbenchView.swift:335`), "Name this block" and "Move to block #" in both, a block's tags (`CanvasView.swift:227`, `ScrapsPanel.swift:124`), History's restore question (`CommitsFaceView.swift:197`), the ownership choice (`MembershipChip.swift:256`), the note menu's own questions (delete, move to a wing), the file dialogs | sheets and dialogs | no | their fields | **untouched**: left standing if the app itself opens something beside | leave. No press can meet one over a waiting pane, and closing each would put the verdict into some twenty more places for a road that hardly exists. Each names the note it was opened on | A |
| **Not panels: what the sweep met beside them** | | | | | | | |
| 29 | Right-click menus: Write's page (`EditorTextView.swift`, `menu(for:)`), a board's pane (`PaneSurface.swift:455`), References (`ReferencePanel.swift:81`), Snippets (`ScrapsPanel.swift:158`), the Book Panel (`BookPanelView.swift:341`, `:387`), the word target (`WordTargetFace.swift:257`), Canvas (`CanvasView.swift:514`, `:791`) | the system's menu | not while open | nothing | a right press does NOT wake the pane. Write's page gives a reading page's menu; **every other one keeps its acts, and they run on the waiting note** | one change for all: a right press makes its pane the active one, as a left press does. Then no menu needs a case of its own, and Write's special case goes. No geometry | A to rule as part of P-1397-2; shown to **HER** with it |
| 30 | **Dropping a block on a waiting Compare board** (`CompareBoardView.swift:2005`, `:2302`) | drop targets on its rows | the drag begins in the other pane | the drop | **a gap in this batch.** Write refuses a drop; Compare does not ask. Two Compare boards side by side that show the same note: a block dragged from the active one and dropped on the waiting one is reordered there. Lenses cannot be reached this way: a block from another note moves nothing (`ReorderDropRule.swift:20`), and a split never shows one note twice | a held board refuses the drop at those two places, with a pin red without it. A few lines | A: mine to close in U1a, or U1b's |
| 31 | The quiet receipt line on the bottom bar (`QuietReceiptLine.swift:53`; `CommitBar.swift:457`, `:625`; `TakesBottomBar.swift:371`) | layout, but it asks for no width when it has nothing to say | yes | nothing | untouched. The words are the app's and not the note's, so with two bars up **both say them**: "Blocks joined" under a note nothing happened to | only the active pane's bar speaks. The line gives way to every door beside it, so silencing one moves nothing | A |
| 32 | The tour's rings (`TourSpotlight.swift`; anchors on Read's switch, Lenses' + column, Write's takes door, a take's card) | overlay on a control | yes | nothing | untouched: with two panes in one mode, two controls answer to one step and both light | a waiting pane's controls do not light | A |
| 33 | **A drag out of one pane into the other**: a snippet from the panel (row 3) or from the Snippets area into the note beside it | a drag | the press that starts it makes its own pane active | the drop | the note she aims at has started to wait by then, and Write refuses. Today it is refused too, by another road: the note has turned into the read tier | none of mine. The ruling says a waiting page takes no drop; two full notes side by side will make it look possible. Allowing it means the drop itself wakes the pane it lands in | **HERS** |

**The rows I would bring to her, and why.**

- **33, a drag across the divider.** It is a wish the new split invites and today's never could. Either answer is a small build; it is about what she expects.
- **29, a right press.** Defensible without her (it is P-1397-2's reading for the other button), and visible, so it belongs on the same look.
- **10, only if it measures badly:** whether two panes may search for two different things.
- **Not a row, and only if she wants it:** comments, or a take panel, that stand beside the page while she works in the other note (fact 1).

**What I could not settle by reading:** row 10's shared search words; and that a press in the other pane both closes a popover and wakes that pane in one go (the catcher hears the press first and AppKit closes the popover on the same press; the closing is measured for the comments and commit popovers, the two together are not).

### Batch V1435 — the freeze in Read's pages beside a second note (implementer: Opus)

**LIVE STATUS**

***ACCEPTED 2026-12-24, 23:56** (`vx-1397-orchestrator-look.md`, section 20).* *Legs 2b and 3 ran 21:40 to 22:09 (section 16): every pin of this batch GREEN on the fix, all 172 types of the list run on it with nothing failed, the two overflow suites red by name as on today's code. The nine pixel counts that read higher than batch 0's were settled by a control from `old-2` and `new-2` back to back (section 18): the fix moved nothing. The look at what no pin holds found nothing against it (section 19). The set-aside products under `vx1397-v1435-variants/` may go.*

| Piece | State |
|---|---|
| Required reading | DONE (2026-12-24, 15:20) |
| `main` merged into the branch | DONE, `83d3e03a9` (`main` at `e76b976bc`: notes only) |
| The mechanism | **CONFIRMED IN THE RUNNING SHELL** (leg 1, 17:57): the column went round the very seven places the off-screen program had gone round (below) |
| The gate | RULED (`cef507023`): fix 2. Its condition, that the shell agree, is met |
| The fix | COMMITTED, `3373ff7fe`, `917c524f8` and `402e4c272`, one file: `Core/Views/SideColumn.swift`. Unchanged since |
| Leg 1, today's code, the first form of the pins | RAN 17:57 to 17:59 and DID NOT END BY ITSELF: one case red by name, then the test host hung in the case's own clean-up. Traced and mended, below |
| Leg 1 again, today's column, the mended pins | RAN 18:20 to 18:29 (by the orchestrator, from `old-2`) and ENDED BY ITSELF: `✘ Test run with 20 tests in 5 suites failed after 470.975 seconds with 27 issues.`, "verdict: held the front", no restart, no crash report. RED BY NAME case by case, as the table below said |
| Leg 2a, the fix | GREEN (18:02 to 18:05, run by the orchestrator from `new`, a quiet Mac, the app in front): `✔ Test run with 95 tests in 14 suites passed after 147.712 seconds.` |
| The pins | MENDED (`5b75c6157`) and RED on today's column without hanging the host: 25 cases entered the loop in the shell (12 + 2 + 9 + 2, counted in the log; the other two of the run's 27 issues are the column alone, whose page ends its own loop), every one ended by the pin's own count at 400 places; the 20-second watch and the outside watcher never acted. GREEN on the fix in leg 2b (2026-12-24, 22:02): each by its own line in the look file's section 16 |
| The comments | DONE (`0a2b7889a`): `SideColumn.swift` and `SeamGrip.swift` say what is true now. No code moved: with comments left out, both files are the same text as in `new-2`'s tree, and the tree compiles |
| Leg 2's list | `notes/plans/vx-1397/v1435-suites.txt`, 172 types, 1065 `@Test` |

**No build of this batch is running, and no revert is in the tree.** Under `App/Variorum/DerivedData/vx1397-v1435-variants/`, **the turns still owed run from `old-2` and `new-2`**; `old` and `new` hold the first form of the pins and are kept only as what leg 1 and leg 2a ran.

| Products | Tree | The app's code · the tests (first 16 of their SHA-256) |
|---|---|---|
| `old`, today's code with the first form of the two suites | `d163f432f`, built 16:42 to 16:45 | `82d80a1146a4268d` · `3caf35ca30c32f61` |
| `new`, the fix, the first form | `402e4c272`, built 17:07 | `e1376dbd16fae18e` · `1df47ce8c8fe1efd` |
| **`new-2`**, the fix, the mended pins | `5b75c6157`, built 18:07 to 18:08 | `a2b27c898da4a92c` · `70a1a2412b7b5f1b` |
| **`old-2`**, today's column, the mended pins | the same with R-old, built 18:08 to 18:12 | `7e32ed6c3c19e713` · `1817f94f320a8f01` |

`new` and `new-2` are one app: no file of the app changed between them, and the linker's own identity is the same in both (`CA620FA6-E7A5-3506-9237-C7F0701ABE20`); the hashes differ by the signing. So leg 2a, which holds none of the changed pins, stands for `new-2`.

**One revert, named before it started; built once and UNDONE at 18:12: R-old.** `old-2` is this branch's tree with `App/Variorum/Variorum/Core/Views/SideColumn.swift` put back to `3373ff7fe~1`, built once, its products set aside, and undone with `git checkout -- App/Variorum/Variorum/Core/Views/SideColumn.swift`. A fresh session that finds that edit in `git diff` undoes it.

**The turns** (exact commands in the head of `notes/plans/vx-1397/v1435-run.zsh.txt`; leg 2b's was dry-run against a stub: `new-2`, 160 types):

| Leg | Products | What | `@Test` | Minutes | Expected |
|---|---|---|---|---|---|
| 1 again, **RAN** | `old-2` | `SideColumnRestsTests`, `PagedReadBesideANoteTests`, `SplitPaneLivenessTests` | 16 | 8 | RED by name, and the run ended by itself |
| 2a, **RAN** | `new`, the same app | the 12 types that judge a time by the clock | 91 | 3 | GREEN |
| 2b, **RAN** (21:40 to 22:02) | `new-2` | the 160 types that judge no time | 974 | 22 | GREEN, as predicted: 968 executed, 0 failed, 10 skipped by marks the tests already carry |
| 3, **RAN** (22:03 to 22:09) | `new-2` | `SplitPaneOverdrawTests`, `SplitBookTests` | 3 | 6 | RED by name as today, every width and fault count as batch 0's; nine pixel counts higher, a control asked for |

**What leg 1 showed, against what was written before it ran.** Nothing went the other way. *(Evidence: `notes/plans/vx-1397-screens/runs/v1435/old-2`, local; the orchestrator's account is `vx-1397-orchestrator-look.md`, section 14.)*

| Test | Written before | Shown |
|---|---|---|
| `SideColumnRestsTests.atEveryWidthAPaneCanHave` | red at both edges, about 14 widths leading and 20 trailing | RED: 14 and 19 |
| `PagedReadBesideANoteTests.theThreePressesLeaveTheAppAnswering`, 18 cases | red: the laptop's even split in every form, the large window at 0.77 and 0.76, the column at 500 | RED, those twelve: both voices, either pane, 3 and 60 blocks, the other pane waiting or not |
| | green: the large even split, the divider at its floor, the column at 240 | GREEN, those six |
| `….theColumnBroughtBackOverThePagesRests` | red brought back, green folded away | the same, both voices |
| `….aBooksPagesLeaveTheAppAnswering`, panes of 519, 560, 600 | Study: 250 at 519; 300 at 519 and 560; 360 at all three. Terminal: 300 at 560, 360 at 560 and 600, and "perhaps" both at 519 | Study as written. Terminal as written, and NOT at 519, where the navigator is at its least. At its first width: rests everywhere |
| `SplitPaneLivenessTests` | `aWaitingPanesPagesListenToNoArrow` red both ways, the others green | the same; the others are ELEVEN (the table had said ten) |

**A second surface has the fault, and it is measured:** a book's Read ▸ Pages beside a note, once its navigator is dragged wider than its first width. On the released code it freezes the app as Read's pages do. VX-1435 names both. The same fix covers both; its green is leg 2b's.

**What the closeout still owes from this batch:**

- Legs 2b and 3, then the orchestrator's walk: the three presses in a split, both panes, long and short notes, both voices; a book's Read ▸ Pages beside a note with its navigator dragged wide; and what no pin holds, by eye: the contents column and the side panel sliding in and out, and each dragged by its line.
- `Features/BookView/BookMastheadTitleLine.swift:11–12` still says "`SideColumn`'s fixed `.frame(width:)`". The panel now fills the width its row gives it (`.frame(minWidth: 0, maxWidth: .infinity)`), and still centres what is too wide for it. One line, in the closeout's comment sweep.
- The author is told what she can see: where a row is too wide for its room, the contents column (or the navigator, or the side panel) is narrower than before and never wider (one note in pages in a window of 700: about 251 where it was 340).
- A contract line in `notes/SurfaceContracts.md`, with the split's (which has none yet): a side column's width comes from the room its row is offered.
- `notes/TEXTKIT2_NOTES.md` holds the project's measured SwiftUI facts, and three were measured here on macOS 27.0.1, for whoever closes to weigh: a layout that stores a measured width and reads it back can keep the main thread for ever, inside one pass of the run loop; `.frame(maxWidth: .infinity)` offers its content the content's own width, so each one between a fixed frame and a row lets an overflowing row grow once more; and a CLOSED window's views still answer to `@AppStorage`, so a test takes the views out before it puts a setting back.
- Blocks' own copy of the width rule (`BlocksWorkbenchView.swift:108`) still feeds itself from the width it took. It rests; it is U3's.
- To delete once every leg is read: `App/Variorum/DerivedData/vx1397-v1435-variants/` (four products, local).

#### Leg 1 on today's code (17:57 to 17:59), and what hung

*Evidence: `notes/plans/vx-1397-screens/runs/v1435/old` (local). Run by the orchestrator.*

**The mechanism, in the app.** Study, pane B, sixty blocks, the laptop window, from the press on `pages`: the column at 251.0, 262.0, 268.0, 273.8, 269.2, 275.5, 271.0, 276.8, 272.2, 278.5, and then round: 269.25, 271.0, 272.25, 273.75, 275.5, 276.75, 278.5. The off-screen program's seven for the same pane were 269.5, 271.0, 272.5, 274.0, 275.5, 277.0, 278.5. *(Measured. The quarter points between them are the shell placing the line on a pixel.)*

**The hang came after the red.** The case was stopped at its 400th place, read its leaves, and recorded its failure. Then the log went still.

- *What looped:* the test's own clean-up. It closed the window, and then put the remembered column width back as it had found it. A closed window's views still answer to the settings they read, so the width that had let the row rest was gone and the row began again. **Measured off screen** (the probe, `after=restore`): the same order of acts gives no answer from the clean-up on. With the views taken out of the window first (`after=empty`) it answers.
- *Why nobody stopped it:* by then the count had been let go, and so had the five-second watch. Both were ended by the test's first `defer`, a line before the window closed. **Read** in the first form's code; the log agrees: neither the count's second stop nor the watch's own line is in it.
- So both sentences of this record that said neither suite freezes a host were wrong for the second. They were about the case and forgot what comes after it.

**The mend** (`ColumnTurns.swift`, which all three suites now use):

- One order for every end: the least width held, the views taken out of their windows, the settings put back, a few turns more, and only then the listener goes.
- The listener stops a loop as often as it starts, and not once.
- The watch on the main thread runs from the window's first turn to the very end. A timer on the main run loop answers for it, so no test has to remember to. Its limit is 20 seconds: over the longest honest pause of a loaded Mac, and under the 30 a run may be still.
- `SplitPaneLivenessTests.aWaitingPanesPagesListenToNoArrow` presses `pages` too, and would have hung a gate the same way with the fault back. It is counted now.
- `SideColumnRestsTests` never enters the app's own loop: its page gives up. **Measured off screen** on today's column: at 482, 519 and 545 it gives up at its 600th question and the row rests; a row that rests asks 14 times at the most. It has the watch as well.

**What a fault in the pins could still do:** if a later change made a row that will not rest even at the column's least width, the count could not stop it, and the host would end itself after 20 seconds. A run then goes on in a new host, red by name. It cannot stand still.

#### The fix as built

- `SideColumnRow`, a `Layout` in `SideColumn.swift`, lays out the panel, its line and the host's content in one pass. It asks the untouched rule (`SideColumnLayout.width`) with the width the row is OFFERED, and gives the content the rest. The row is as wide as its parts, as before, so what does not fit still spills; that is U3's.
- Nothing drawn reads a measured width any more. The width the row took is still measured, for the drag alone, and sits in a box whose writing redraws nothing.
- Offered nothing at all, the row answers with the panel at its least; asked for its ideal, with the panel at the width it was asked for.
- Everything else of the column is as it was: the grip and its place above both neighbours, the slide and fade, the remembered width, the two edges, the drag's arithmetic.
- `SideColumn.swift`'s own comments about the measured width are corrected in place. One other file still names the old frame, in its account of how a fault came about (`BookMastheadTitleLine.swift:12`, "`SideColumn`'s fixed `.frame(width:)`"); it is left for the closeout's comment sweep, because touching it would add that file to this batch.

**Laid out off screen** (`notes/plans/vx-1397/probes/v1435-row-probe.swift.txt`: the app's own rule and row, cut out of the file, under the column's own modifiers): at 1100 the leading panel is 340 and the trailing one 420, each 500 when dragged there; closing and opening put every part back; beside a page of at least 284 (Write's) the trailing row is 565.0 wide in a pane of 519 and in one of 155, which are batch 0's measured numbers.

**What was added to product code, DEBUG only and nil outside a pin:** `SeamGeometry.onLine` (`Core/Views/SeamGrip.swift`), called where the oracle already records a seam's line. A row that never rests keeps the main thread, so only a listener inside the loop can count its turns and end them (measured off screen: a write of the least width from inside the loop ends it at the next turn; the same write from another thread does not).

#### The mechanism

**In two sentences.** Read's contents column takes its width from the width its row TOOK (`SideColumn`: the report at `Core/Views/SideColumn.swift:217`, read back by `panelWidth`, `:182`), and once that row is wider than 560 pt the rule gives the column every further point (`SideColumnLayout.width`, `:76`: the row's width less 320), so the row can only come to rest where the page beside it is exactly 319 pt wide. The page never is: it is as wide as its bottom bar, the bar's label is cut to whole characters to fit what the bar is offered (`NotePagesView.swift:155`), so each new column width gives the page a new width some points off, that gives a new row, and that gives a new column, for ever.

**The report that flips** is the row's own width, `totalWidth`. The two values are not a fixed pair: on paper it is a short list of widths about 6 pt apart, gone through again and again (Study: 594.5, 589.0, 595.0, 589.5, …; the column 274.5, 269.0, 275.0, …). SwiftUI's own line says as much: values that come round again.

**Why two panes and not one narrow window.** `.frame(maxWidth: .infinity)` first asks its content how wide it is, takes that width, and then offers the content that width. One note alone has three such frames above the row (`RootView.swift:1081` and `:1084`, `SideColumn.swift:208`), so a page that asks for more than it has is offered more, three times over, until its bar has what it wants; the page is then well over 319, the column grows once to its full 340, and the row rests, wider than its room. In a split the pane is held by `.frame(width:)` (`RootView.swift:1080`), which offers the same 519 again. One growing frame is left, the bar stays short of what it wants, the page hovers about 319, and nothing rests.

**What the samples show in each turn, now with its owner.** `SideColumn.body` runs again (46 samples) beside `NotePagesView.body` (55), and the action that stores the row's width is in the same tree. `NotePagesView` is redone because `SideColumn` hands it a new closure each time; the masthead is laid out again because the note's whole column changes width with the row. *(Read from `sample-2.txt`; the values are not in it.)*

#### The paper calculation, and what it agrees with

`notes/plans/vx-1397/v1435-side-column-sim.py.txt` repeats the turn with the app's own constants and the system fonts' own letter widths, until a width comes round again. It is arithmetic, not a run of the app.

| Case | On paper | On record |
|---|---|---|
| A split at 1270 (pane 519), Study and Terminal | never rests | froze, 4 of 4 by hand (Study), once in the hosted run (Terminal) |
| One note at 700 (pane 469) | rests, the row 671.0 wide, the column 340.0 | no freeze |
| One note at 760, 950, 1270 | rests | no freeze |
| One note at any width from 200 to 1400, any column width | rests | nothing contradicts it |

**One case is checked to the half point**, on the kept screenshot of one note at 700 (`one-note-at-700-no-freeze.png`, read pixel by pixel). Every number in it follows from the nesting above:

| Read in the picture | Paper | Picture |
|---|---|---|
| The contents column's width | 340.0 | 340.0 |
| The masthead's left edge (the note's room starts at 231.0) | 220.75 | 220.5 |
| The row's left edge | 212.5 | 212.5 |
| The bottom bar's left edge | 550.0 | 550.0 |
| A leaf's height | 185.4 | 185.0 |

**What it predicts and nobody has tried.** Each is a way to prove it wrong.

- With the contents column folded away ("outline"), or dragged to its least width (240), the three presses do not freeze a split.
- The freeze belongs to a RANGE of pane widths, about 486 to 585 in Study and 495 to 594 in Terminal with the column at its first width. A column dragged wider widens the range upward: at 500, to 745; at 640, to 885.
- So a large window's split is safe even (1164), and not safe with its divider dragged into the range.
- With the note's side panel open at 420, the range moves to panes of about 907 to 1006.
- **A book's Read ▸ Pages has the same shape**: the same bar beside the same column (`PagedReadView.swift`, `BookView.swift:349`). Its navigator starts at its least width, where nothing can move, so it rests. Dragged wider it does not: at 250, panes of 479 to 525 (Study) and 522 to 542 (Terminal); at 360, 479 to 635 and 522 to 652. One book with no split rests at every width.

#### Measured off screen (2026-12-24, 16:38 to 16:48)

`notes/plans/vx-1397/probes/v1435-side-column-probe.swift.txt`: the column, the page's bar and the frames above them, with SwiftUI doing the layout, in a window that is never shown. It is not the app.

| Case | Paper | Measured |
|---|---|---|
| One note, pane 469, Study | rests, row 671.0, column 340 | rests, 671.00, column 340 |
| One note, pane 529, Terminal | rests, 664.5 | rests, 664.50 |
| One note, seven panes from 300 to 1039, both voices | rests | rests, all fourteen |
| A split, pane 519, Study | never rests | never: 25,839 rows reported in six seconds, then stopped from outside; 589.5 to 598.5, seven widths round and round (591.0 → 597.0 → 592.5 → 598.5 → 594.0 → 589.5 → 595.5) |
| A split, pane 519, Terminal | never rests, 14 widths | never: 30,645 in six seconds; 14 widths, 582.5 to 589.0 |
| The panes of a split that never rest, column at its first width | 486 to 585 (Study), 495 to 594 (Terminal) | 488 to 580, 498 to 590: the same but for some points at each edge |
| The same, column dragged to 500 | to 745, 754 | to at least 740, 750 |
| The column at its least width (240), pane 519 | rests | rests |

#### THE GATE (as brought; ruled early and provisionally: "THE ARCHITECT'S RULING at batch V1435's gate")

**1. Where the fix sits.** In the side column (`Core/Views/SideColumn.swift`), not in the masthead (it is only laid out again because the row above it changed), not in the pane row. **U3's change to the pane row does not fix this:** a clip and a leading edge change what is drawn, and the row is still offered 519 and still takes more. The two changes do not touch each other.

**2. The smallest fix that removes the cause (recommended).** The column's width is decided inside the row's own layout, from the width the row is OFFERED. `SideColumn`'s `HStack` becomes a small `Layout` of its own that asks the same rule (`SideColumnLayout.width`, untouched) with the offered width, gives the page the rest, and is as wide as the two together, as today. Nothing is stored and read back, so there is no turn to repeat: SwiftUI lays the row out once per pass and is done. The stored width stays for the drag alone, which reads it when she drags and never while drawing. About forty lines, one file, all five hosts.

- *Where a row fits its room, nothing changes:* offered and taken are the same number.
- *Where a row is too wide for its room*, the column is never wider than today and sometimes narrower, because an overflowing row no longer feeds itself room (measured off screen: a split at 519 rests with the row at 571.0 in Study and 564.5 in Terminal, the column at its least, 240; one note in pages at 700 keeps a contents column of 251 where it has 340 today, its row 589 wide where it is 671), and Takes with a side panel in a laptop split would, by the same sum, spill about 57 pt past each edge where today's rule makes it spill about 127. The spill itself is U3's.

**3. A narrower fix, if the architect wants no other host touched** (measured off screen: it rests, the row at 519.0 and the column at 240)**:** give the page `minWidth: 0` where Read and the book hand their pages to the column (one line each). The row then never takes more than it is offered and rests. It moves the spill inward: at 519 the bar (about 313) hangs some 18 pt over the contents column and 18 past the pane. The same line inside `SideColumn` would be the Library's own shape (VX-350) and would move every host's spill the same way.

**4. Every other surface of the same shape** (a part sized from the measured width of the row that holds it). The loop needs two things: the panel must follow the row's width, and what stands beside it must change its own width with the room it is offered, across the one width the rule leaves alone (319).

| Surface | Beside the panel | Verdict |
|---|---|---|
| Read ▸ pages beside its contents column (`ReadModeView.swift:168`) | the bar: about 244 to 337, by whole characters | **loops**; fixed by 2 |
| A book's Read ▸ Pages beside its navigator (`BookView.swift:349`) | the same bar | on paper **loops** in a split once the navigator is dragged wider than its first width; fixed by 2 |
| Read's `edit` and continuous faces, same column | a fixed least width of 68 (measured: 309.0 wide offered 155.7, 309.5 when it fits) | rests: a fixed width under 319 sends the column to its least, over 319 to its most, and either is an end |
| A book's Outline, List, Read ▸ Scroll beside the navigator | fixed least widths (measured, half a point apart) | rests, the same reason |
| A book's Book spread beside the navigator | it does change with its room (measured: 419 to 448 in Terminal, 419 to 561 in Study), always far over 319 | rests, at the column's most |
| A book's Index beside its chapter column (`BookIndexView.swift:713`) | fixed (measured) | rests |
| The note's side panel beside each mode (`PostDetailView.swift:278`) | Write 284 / 250, Lenses 214, Compare 229 / 223, Canvas 259 / 213, Takes 352 to 353 / 299 to 302, Blocks 641 (measured, Terminal / Study): none crosses 319 | rests. With Read ▸ pages in the note, the loop is Read's own column's, and the panel only moves the range of panes |
| A snippet group's tray (`CanvasView.swift:1112`) | Write or Canvas, as above | rests |
| Blocks' own panel (`BlocksWorkbenchView.swift:236`), a copy of the rule | the list, held at 320 or more | rests, always at the panel's most, about sixty turns of one point later |
| The Library's and a book List's info panel (`LibraryCatalogView.swift:338`, `BookListPanel.swift:112`) | the list has `minWidth: 0` and a clip | rests: the row never takes more than it is offered |
| Write's and Takes' bottom bars, which choose a form from their measured width (`CommitBar.swift:590`, `TakesBottomBar.swift:300`) | nothing: a narrower bar chooses a shorter form, and a shorter form is never wider | rests |

**5. The pin's shape.** Neither may leave a host hung (how: "Leg 1 on today's code", the mend).

- `SideColumnRestsTests.atEveryWidthAPaneCanHave`: the real `SideColumn` at every seventh pane width from 300 to 1000, leading and trailing, beside a page as wide as its label lets it be. On paper today's column fails it for panes of 461 to 552 (leading) and 496 to 629 (trailing).
- `PagedReadBesideANoteTests`: the three presses in the real shell in eighteen settings (both panes, both voices, 3 and 60 blocks, laptop and large, the divider at its floor and where a large window's pane is a laptop pane's width, the other pane waiting or not, the column at 240 and at 500); the column folded away before the press and brought back over the pages; a book's Read ▸ Pages with its navigator at its first width, 250, 300 and 360, in three panes.
- U1a's case in a split comes back enabled, both ways round.

**6. The existing pins that hold a column's width, host by host, under fix 2.** *Read, not run.* The rule is untouched and is asked with the width offered instead of the width taken, and the two differ only where a row is too wide for its room. So a pin can move only if its row overflows.

| Host | Pins that hold its width | Its row there | Unedited |
|---|---|---|---|
| Read's contents column | `OutlineRoomTests.theReadContentsColumnIsTheWidthSheLeftItAtAcrossARemount` (340, 480, 240) and `bothColumnsChromeStaysInsideThemAtTheirFloors`; `DebugOracleTwoWindowTests.oneNoteReadInTwoWindowsKeepsTheOpenWindowsFrames` | mounted 1100 and 820 wide, the `edit` face, which fits | stay green |
| The note's side panel | `SideColumnTests.theTrayColumnHoldsItsBoundaryInAnInactiveWindow` (its line at 1100 less 420 less 1); `TrayPanelMoveTests`, `NoteVersionsPaneTests` and `DebugOracleSingletonWindowTests` ask only whether the line is there | 1100 and 900 wide, fits | stay green |
| | `SplitPaneOverdrawTests.nothingAPaneHoldsDrawsOutsideItsPane` (Write with a side panel: 565.0 and 530.5 of surface in 519 and in 155.7) | overflows. The panel is at its least (280) by either width, since Write is under 319 | red today for U3, red the same way, to the same numbers |
| | `SplitPaneLivenessTests.aTrayAskedForFromTheWaitingPanesBarOpensOnItsNote` (more than 120 pt given to a panel) | the same | stays green |
| A book's navigator | `OutlineRoomTests.theNavigatorIsTheWidthSheLeftItAtAcrossARemount` (first width, 300, 360) and `theNavigatorsChaptersHaveRoom`; `BookMastheadFitsItsColumnTests`, `BookMastheadRowHeightTests`, `BookListPanelTests`, `BookNavigatorFloorTests`; `DebugOracleTwoWindowTests.aBookInTwoWindowsKeepsTheOpenWindowsDoorAndNavigator` | 1000 to 1200 wide, fits | stay green |
| | `SplitBookTests.aBooksModesStayInsideTheirPane` | overflows, with the navigator at its first width, which is its least: it cannot be narrower | red today for U3, red the same way |
| A book's Index column | `OutlineRoomTests.theIndexsChapterPanelIsTheWidthSheLeftItAtAndKeepsItsOwnMemory` (300, 420) and the floors pin; `DebugOracleTwoWindowTests`' Index case | 700 to 1400 wide, fits (it needs 346) | stay green |
| A snippet group's tray | none holds its width | | nothing to move |

The rule's own pins (`SideColumnTests`' two, `OutlineRoomTests`' mirror and ceiling) ask the pure function, which does not change. **What no pin holds today, and fix 2 changes:** the width of a column whose row overflows with a page over 319 (Takes in Terminal beside a side panel, a book's Book spread with the navigator dragged wide, Read's pages). It becomes narrower, never wider.

**Runs that may freeze** need a watcher of their own: `Tools/hosted-run` does not stop a host that never prints its verdict (the correction is in "Environment traps"; this batch's watcher is `notes/plans/vx-1397/v1435-run.zsh.txt`).

### Batch U1b — the flip: a pane keeps its surface while the other is active (implementer: Opus)

**LIVE STATUS**

**The second and third turns are at the end of this record** ("Second turn", "Third turn"), and the third's LIVE STATUS is the current one: what runs next runs from ITS products (`clean-3` and its reverts), and the products in the table below are deleted. In the second turn's words: part 2 runs from its products, not from `clean`, and there is a ninth revert.

*Built, tested, walked and verified are four different things here. Everything below is BUILT: it compiles (`** TEST BUILD SUCCEEDED **`). Nothing of it has run, nothing is walked, and row 10 is measured by nobody yet, so nothing is built for it.*

| Piece | State |
|---|---|
| Required reading | DONE (2026-12-24, 22:22) |
| Row 30, first: a held board takes no drop | BUILT, `dbda7e478`. Its pins: `WaitingBoardDropTests` (3) |
| Item 1, the flip | BUILT, `75a26c766`: `ShellRouter` turns the workspace's input on for every window. `WorkspaceModel`'s own default stays off, so U1a's `whetherPanesWaitIsEachWorkspacesOwn` stands unedited. Its pins: batch 0's nine |
| Items 2 and 3, one header and the sign | BUILT, `75a26c766` (`Workspace/PaneHeaderInk.swift`). Its pins: `PaneHeaderSignTests` |
| Item 4 and row 29, a press | BUILT, `75a26c766` and `aa8f43109` (`Workspace/PaneFocusCatcher.swift`). Its pins: `PanePressTests` |
| Item 5, the place she scrolls a waiting pane to | follows from item 1. Batch 0's pin for Write, `SplitWaitingPlaceTests` for the five boards |
| Item 5a, the two unpinned guards | Both KEPT, each with a pin that asks about it alone: `WaitingGuardTests` |
| Row 31 and row 32 | BUILT, `75a26c766`. Their pins: in `PaneHeaderSignTests` |
| Row 10 and the press on a popover | the two MEASUREMENTS are written, `SplitStandingMeasurements`. PENDING |
| The typing cost, what a change of pane lays out, the five SwiftUI lines | the instrument is written, `WaitingPaneCostMeasurements`. PENDING |
| An existing pin that cannot stay as it is | ONE, and it is not one of the name line's: see "For the architect" |
| Red on the old code | PENDING: eight reverts, BUILT and set aside (22:51 to 22:57), none has run |

**The suites:** `notes/plans/vx-1397/u1b-suites.txt`, 292 types in six parts, made and checked by `u1b-suites-make.py.txt` (which says the rule). **The runner:** `u1b-run.zsh.txt`, V1435's with its watcher, dry-run against a stub; the exact commands are in its head. **The products:** `App/Variorum/DerivedData/vx1397-u1b-variants/`.

| Products | Tree | The app's code · the tests (first 16 of their SHA-256) |
|---|---|---|
| `clean` | `aa8f43109`, built 22:47 | `66b199346bffdf1c` · `123b9e34c2ede153` |
| `flip-off` | the same with its revert, set aside 22:51 | `125f882bcfd5c903` · `9428218c1db39619` |
| `find-gate` | the same, 22:52 | `403ea0836eca5fe0` · `9a2d8fca7bdcb54e` |
| `place-write` | the same, 22:53 | `3c83738a155a5e76` · `65a9193e20d017a6` |
| `place-takes` | the same, 22:53 | `d9e2923d8a405f6d` · `67ec56db1d72325c` |
| `place-read` | the same, 22:54 | `ab450d151e8f0260` · `9f99353bff8d487c` |
| `place-blocks` | the same, 22:54 | `5f3f22124e75055a` · `525928bb7f217c68` |
| `rules-1` | the same, 22:55 | `cef873fac99942f3` · `d1698ca23401b46b` |
| `rules-2` | the same, 22:57 | `3d8fb3612772c89d` · `6be8d9ecff7da628` |

**No revert is in the tree** (undone at 22:57, `git diff` empty), and `DerivedData/vx1397` holds the clean tree's build again.

**READY, as one claim or as two.** The clean run first; the reverts only after its part 1 is green. No freeze is expected: the pages beside a note are V1435's fixed ones, and the runner has its watcher all the same.

| Turn | Types | `@Test` | Minutes | The Mac |
|---|---|---|---|---|
| Part 1: this batch and what it stands on | 15 | 70 | 15 | quiet, in front |
| Part 2: the measuring suites | 2 | 5 | 9 | quiet, in front, nothing else running: the ruling's condition (ii) is read here |
| Part 3: existing types that judge a time, and the tour's | 17 | 134 | 5 | quiet, in front |
| Part 4 · Part 5: the rest | 127 · 129 | 776 · 881 | 11 · 11 | in front; may run beside builds |
| Part 6: red for U3 | 2 | 3 | 7 | in front |
| The eight reverts | the batch's own | | 20 | in front |

*(The minutes are the earlier runs' own seconds for the types that have run before, and a guess from their waits for the seven that have not.)*

#### What is built, and the readings it rests on

- **The name line** stands where a pane draws the read tier, and that is now only a split whose window is not the key one. So it is gone from EVERY pane beside the active one, a list's and a book's included: they always kept their surface, and the line appearing over them was a change of height at every change of pane (the done line's first property). The brief also says a book pane and every list are "unchanged in this batch"; read here as their surfaces, not the line above them. Pinned: `aPageThatIsNoNotesStandsStillToo`.
- **The sign (P-1397-1).** The header is the pane's own bar and its masthead: words in full ink go to muted, lit doors in the accent go to muted. Since a list has no masthead, its bar is where it says it. What a colour MEANS keeps it: a tag's pill, the shared-with-AI and Private marks, an open field.
- **An unnamed note, PROVISIONAL and the architect's to overrule.** Its title is its day, drawn muted in the ACTIVE pane already, so muted ink would say nothing. Options: (a) one step down when it waits, faint (built: requirement Q-3 asks that the active pane can be told, and journal notes are mostly unnamed); (b) the ruling's words to the letter, muted in both, the bar's doors the only sign; (c) full ink for the day in the active pane, which changes today's look everywhere.
- **A press.** The monitor that wakes a pane hears the right button too, and it now DELIVERS the verdict before the event goes on. Asking was not enough for a menu: AppKit asks the view for its menu inside the dispatch of the press, before SwiftUI has told anyone. Measured off screen (`probes/u1b-verdict-probe.swift.txt`): the hosting view needs layout the moment the model changes, `window.layoutIfNeeded()` runs that update there and then, `displayIfNeeded()` does not. It is asked for on the left press as well, so a bar's menu and buttons are the active pane's by the time they open: what the table's second fact said, true by construction. The event is never consumed.
  - One thing follows that she can see: a click on a CHECKBOX in Write's waiting page ticks it, as well as waking the pane ("does only what that click does there").
  - A right press wakes a pane that WAITS and no other. A window that is not the key one is not made key by it, and stays exactly as it is (condition c).
- **Write's own right-click guard stays.** The table's proposal was that it would go. No press reaches a waiting page's menu any more; a menu asked for without a press (an accessibility client's) still can. And U1a's `itsRightClickOffersNoActOnTheNote` holds it: taking it out would have meant editing that pin.
- **A receipt** is said by the active pane's BAR: Write's and the boards'. A list's own message line is a list surface and is untouched.
- **The tour's rings.** A control in a waiting pane answers to no step, a list's included: the ruling's words, and one rule for every pane. With the Bookcase waiting beside a note, a step that points at one of its rows falls to its next candidate, the sidebar's.
- **The two guards of item 5a.** *Find's own gate:* an ordinary Replace types into the page, which a waiting page refuses by itself; that is why U1a's pin stayed green without the gate. **Replace All in Every Take writes the takes through an operation**, and the gate is all that stands in its way. *The place a surface born waiting reads:* the page comes back without it (Write keeps pages apart), and her caret, her ring or her row does not. It is one guard in each of four files, so the pin has a case for each mode and there is a revert for each file.

**The sweep of drop targets** (row 30's shape: a target that acts without asking whether its board waits):

| Where | Targets | |
|---|---|---|
| Compare | a cell, a column's end zone | FIXED: one function answers both (`CompareViewModel.takesDrop`), and a held board refuses |
| Lenses | a row (two layouts), the end zone | needs nothing: its grips carry their own word, no other board's is one, and a block of another note moves nothing. Pinned |
| Write | the page | U1a's |
| The text of any board | its panes | not editable while held, and AppKit takes no drag over such a view. Pinned |
| The Book Panel in a note's side column | its own rows | needs nothing: its token names its own panel, and a drag from it starts with a press in its pane |
| Takes, Read, Blocks, Canvas, References, Snippets | none | sources only, or nothing |

#### For the architect

1. **One existing pin cannot stay as it is** (condition a; NOT edited): `ShellLandingMountTests.aRemountAfterAFocusRoundTripLandsAtTheRememberedCaret`. Its claim is right and its road is gone: it opens the Bookcase beside a note and waits for the note's editor to be UNMOUNTED, and the note now keeps it. It will be red on that wait. *What replaces it, written and compiling:* `SplitWaitingPlaceTests.aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock`, the same claim over the road a surface is still made again by (its window stops being the key one and is key again). *Recommended:* once the new one is green, the old one goes. *The other choice:* keep it with one line in its rig, `router.workspace.keepsWaitingSurfaces = false`, a pin of a road the app no longer takes.
2. **No pin of the name line has to change.** `PaneHeldModeTests` asks the words and the memory, and both are still what a window that is not key shows.
3. **The unnamed note's ink** (above): (a), (b) or (c).
4. **Two comments in files that are not to be edited are now untrue** and wait for a word or for the closeout's sweep: `PaneVerdictTests` ("the app ships it off") and the header of `PaneSplitTests` (two detail surfaces "cannot co-mount").

#### The reverts, named before any of them starts

Each is one edit to the committed tree, built, its products set aside under its name, and undone with `git checkout -- App/Variorum/Variorum` before the next (`notes/plans/vx-1397/u1b-reverts.py.txt` makes each edit). A fresh session that finds such an edit in `git diff` undoes it.

| Products | The edit | What must go RED |
|---|---|---|
| `flip-off` | `ShellRouter`: the input false | Batch 0's: in `SplitFocusStabilityTests` all seven, the column at the large size only; `aPaneComesBackInItsModeOnItsPage` for Read, Lenses, Compare and Blocks at both sizes, and not for Write or Takes; `aWaitingPaneShowsItsOwnModeWhereSheLeftIt` in all twelve. Of this batch's: `aBoardSheScrolledWhileItWaitedOpensThere`, `aPageThatIsNoNotesStandsStillToo`, `theInkFollowsTheActivePaneAndNothingElseMoves`, and in `PanePressTests` the four that need a waiting editor or board (on their premises) |
| `find-gate` | `gateFindReplace`: the pane's question out | `replaceAllInEveryTakeReachesNoTakeOfANoteThatWaits`, alone |
| `place-write` · `place-takes` · `place-read` · `place-blocks` | each surface born waiting reads the active note's place again: `EditorViewModel`, `TakesChoreographer`, `ReadModeView`, `BlocksWorkbenchView` | `aSurfaceBornWaitingStandsWhereSheWasInItsNote`: write · takes and lenses · read · blocks, each alone |
| `rules-1` | the drop's `isHeld` out; the layout after a press out (two rules, no pin asks about both) | `aGripDroppedOnAWaitingCompareBoardMovesNothing`; the two right-press pins of the shell |
| `rules-2` | the right button out of `presses`; the header's three inks always the active pane's; a bar always speaks; an anchor always stands (four rules, no pin asks about two) | the mask in `aRightPressOpensTheMenuOfALivePage`; the three ink pins; the receipt's; the ring's |

A pin that stays green under its revert is hollow for that row, and is recorded so.

#### Written before the first run (2026-12-24)

| Test | Predicted |
|---|---|
| `SplitFocusStabilityTests` (7, both sizes), `SplitModeStabilityTests` (2, twelve cases each) | GREEN. A held board had never been read for its page's place (batch 0's throwaway build held nothing), so a red there is read as the app's first |
| `WaitingBoardDropTests`, `PanePressTests`, `WaitingGuardTests`, `SplitWaitingPlaceTests` | GREEN |
| `PaneHeaderSignTests` | GREEN; the two that read pixels are the least proven instrument here, and a red there is checked against its picture before it is called the app's |
| U1a's six suites, V1435's two | GREEN, unedited |
| Parts 3, 4 and 5 | GREEN but for `ShellLandingMountTests.aRemountAfterAFocusRoundTripLandsAtTheRememberedCaret`, RED on "the split's second pane has the focus and the note's detail is unmounted" |
| Part 6 (`SplitPaneOverdrawTests`, `SplitBookTests`) | RED as in V1435's leg 3: the same six issues, the same widths and faults. The counts of pixels drawn over the other pane WILL differ: that pane now draws a whole surface |
| `SplitStandingMeasurements.onePressWhileAPopoverIsUp` | one press does all three: closes it, wakes the pane, puts the caret where it fell; the commit is filed |
| `SplitStandingMeasurements.aFindBarInEachPane` | NOT PREDICTED: which word ⌘G takes in the first bar after a search in the second is what it asks |
| `WaitingPaneCostMeasurements.aKeystrokeBesideAWaitingNote` | the key and its display alike in all three arrangements; everything the main thread does for one key a little more beside a note than alone, and the SAME beside 120 blocks and beside 1,200. **The batch STOPS** if the middle of "whole" is more than 15 % higher beside 1,200 than beside 120 in every one of the three rounds |
| `….whatAChangeOfPaneLaysOut` | Write: no paragraph laid out again. Boards: no pass at a new width, no height published |
| `….whichActMakesSwiftUIComplain` | with the read tier in the other pane, the five "cycling" lines at the act that turns a pane into it; none where the pane keeps its surface. That they are the sidebar lists' own actions, made to run again by the read view's late height, is a GUESS: with the sidebar hidden they should then be gone |

**Not walked: every row.** What only a walk can say, in the Debug app: a real right press in the waiting pane (the menu is Write's whole one, and it belongs to the note under it); a click in the title, the find field and a tag of the waiting pane; the sign by eye in both voices, light and dark, on a named and an unnamed note; a list and a book beside a note; the three clicks a newcomer was given.

#### Second turn (2026-12-25; tests and comments only, no line of the app; implementer: Opus)

**LIVE STATUS**

*Nothing of this turn has run: no test, no app. What is said of a run below is a prediction.*

| Piece | State |
|---|---|
| Required reading | DONE (00:04) |
| 1. The instrument: the whole process's time beside the main thread's, and what the other pane holds | BUILT (`6d9960c08`): it compiles, no warning in it |
| 2. The ninth revert, `park-unspent` | BUILT, set aside at 00:13, UNDONE (`git diff` empty) |
| 3. The two comments | DONE (`a899882c1`), shown comment-only |
| 4. Three products: `clean-2`, `flip-off-2`, `park-unspent` | BUILT and set aside, 00:09 to 00:13. **`clean-2` does NOT carry `clean`'s linker identity**; what was shown instead is in part 4 |
| The three runs | at the head of `u1b-run.zsh.txt`, dry-run against a stub. READY; none has run |

`DerivedData/vx1397` holds the committed tree's build again (00:13). The first nine products are untouched: each one's hashes still match its own `BUILT.txt`.

**1. The instrument** (`WaitingPaneCostMeasurements.aKeystrokeBesideAWaitingNote`). Beside every reading of the main thread's time stands one of the process's, over the same two stretches: `CLOCK_PROCESS_CPUTIME_ID`, which counts every thread, the ended ones too (checked with a probe of a few lines: a second thread that computed 300 ms added 300.1 ms to it and 0.08 ms to the main thread's clock; a second of nothing added 0.01). A row now reads, in the same three numbers each: key · display · whole · the same stretch at rest · **every thread, whole · every thread, at rest · every thread, whole less rest** · load. The totals carry the same.

- *One number more than the brief lists:* "whole less rest", each key's stretch less the rest that follows it. The ruling's stop is written on that number ("the process's time net of the same stretch at rest"), so the log prints it instead of leaving it to be worked out from two middles.
- **What the other pane holds is read off the screen in every row**: "a waiting surface" (its note is in an editor that takes no edits), "the read tier" (its note is in the read tier's text view), and an issue recorded if it is neither. One test measures both apps, and each log says which it measured.
- **A counter of database reads: there is none to print.** Every counter of reads in the Mac's DEBUG build counts one surface's own: `ShelfViewModel.oneShotReads` (the Bookcase), `BookCardPreviewReads` (a book's card openings), `ReadingFlowExtentsReads` (a book's flow), `WingsPaneGeometry.holdsReads` (Settings) and the protection doors' own. `EditorViewModel.surfaceTextReads` counts text taken out of the editor, not the database. The timing recorder's "Note re-reads per save" is marked by the phone's code alone, and is switched off on the Mac. None is asked by two notes side by side, so none is printed and none is added.

**Can the suite's three tests run on today's code** (`flip-off-2`, the read tier in the other pane)? Yes, as it now stands. Read, not run:

| Test | What it presumed | On today's code |
|---|---|---|
| `aKeystrokeBesideAWaitingNote` | ONE premise that would have failed: after the split opened it asserted that the pane beside holds an editor that takes no edits. That is false of the read tier, so the control would have printed its numbers and gone red six times over | the premise is now "what the pane beside holds could be read". Everything else asks only for the note's words in the pane, and the harness finds them in either view (batch 0 timed this very arrangement on today's code, 1,200 blocks included) |
| `whatAChangeOfPaneLaysOut` | asserts nothing of the other pane | runs. Its counts describe one pane's KEPT views, so on today's code they are not a measure: the views are other views after every change ("0 paragraphs drawn" while Write waits, every one laid out again when it is back, differences that can be below zero for a board). The main thread's time in its rows is what can be compared |
| `whichActMakesSwiftUIComplain` | sets the flag itself, both ways | the same on both apps: it says nothing new as a control |

**2. The revert, named before it starts.** `park-unspent`: in `RootView`, the line where a note's detail appears and the landing is spent (`.onAppear { router.spendLanding(for: postID) }`) taken out; one edit, made by `u1b-reverts.py.txt`, built, its products set aside, undone with `git checkout -- App/Variorum/Variorum`. A fresh session that finds that line missing in `git diff` undoes it.

*What must go RED:* `SplitWaitingPlaceTests.aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock`, in two places:

- line 72, `router.landing(for: note.id) == nil`, "the landing is spent": the park still names the sixth block after it landed.
- then, ten seconds after the window is the key one again, the last wait gives up, on line 65 (the wait's own `#require`), "the editor again, with her caret in it": the detail made again is handed the parked block a second time and puts the caret at the start of the sixth block, and not where she left it, four characters into the first. This is the one that says what she would see. (Its message ends in "nil": the words are put together before the wait begins, when there is no editor. The caret it found is not in the log.)

*What must stay green:* the suite's other two tests, all eight cases: no door in them names a block.

**3. The two comments** (`a899882c1`, a commit of its own). `PaneVerdictTests`: "the app ships it off" is now "the app asks for every window (`ShellRouter.workspace`)". `PaneSplitTests`: the phrase "cannot co-mount" stands in the doc comment of `aSplitWindowMountsExactlyOneDetailAndOneCommandHandler`, and the file's header says the same thing in other words, so both places are corrected: two details are mounted at once, what the app has one of is the active pane's, and one structural act at a time is the note's own latch and leans on neither. `Tools/comment-only --base HEAD~1 --tip HEAD` over the two files:

    SAME        App/Variorum/VariorumTests/PaneSplitTests.swift (lines 656 → 657)
    SAME        App/Variorum/VariorumTests/PaneVerdictTests.swift (lines 135 → 136)
    comment-only: YES — 2 changed Swift file(s), each identical with comments stripped

**4. The products.** Clones of `Build/Products` alone, beside the first nine. The hashes are taken as the first turn took its own: the first 16 hex of `shasum -a 256` over `Variorum.app/Contents/MacOS/Variorum.debug.dylib` (the app's code) and over `VariorumTests.xctest/Contents/MacOS/VariorumTests` (the tests); done on `clean` it gives the two values in the first table.

| Products | Tree | The app's code · the tests | Linker's identity: app · tests |
|---|---|---|---|
| `clean-2` | the committed tree (its last commit to code is `a899882c1`), 00:09 | `1cc0db02b25d28df` · `78ef4d9845c21be0` | `2F86AA03…` · `87B25D85…` |
| `flip-off-2` | the same with the `flip-off` edit, 00:11 | `c7e61048b9e97a29` · `f28d11b80c23592e` | `0A40BA27…` · `87B25D85…` |
| `park-unspent` | the same with its revert, 00:13 | `892fb83e3856cf64` · `143911a496300c94` | `3DD1B6A4…` · `D1874601…` |

**Is `clean-2`'s app the app of `clean`?** The same source, not the same link. `git diff aa8f43109..HEAD` over the app, `Shared/` and `Sources/` is empty. But the linker's identity differs (`E89F4C32…` for `clean`), and it already differed before this turn built anything: the build folder the first turn left, the same tree built again after its eight reverts were undone, carried `2F86AA03…`. The identity says "one link", which V1435's pair were, and these two are not. What it is made of was read, function by function, with the addresses taken out of the instructions:

- 215,656 of the 215,661 functions both hold are the same instructions. The other five are the bodies of three views (`WingDestinationSheet`, `MCPPane`, `CompareBoardView`), and the few functions only one of them holds (12 and 11) are look-ups of those bodies' type names. The compiler spells a long SwiftUI type by its short or its long name depending on which files it compiled together. No function of Write, of the split or of the store is among them.
- `clean-2` against `flip-off-2`, the pair that is measured: **one function of 215,672 differs, the one that sets the flag.** The control differs from the flip in nothing else.
- *If one product for the whole clean run is wanted:* every part's types are in `clean-2` too, and its tests are `clean`'s but for the measuring suite and the line numbers of the two commented files. The run lines follow the brief (parts 1 and 3 to 6 from `clean`).

**The three runs** (their exact lines are at the head of `u1b-run.zsh.txt`), **and what each is expected to print, written before any of them:**

| Run | Expected |
|---|---|
| `part-2`, from `clean-2`: 5 tests, about 9 minutes | GREEN: they assert only that they could read. Nine `typing ·` rows and three `TYPING ·` totals; the six rows beside a note say "the other pane holds a waiting surface". The key, its display and the main thread's "whole": as the first turn wrote (the same beside 120 and beside 1,200). **"Every thread, whole less rest": HIGHER beside 1,200 blocks than beside 120, and it may well pass the 15 %** (why, below) |
| `part-2-today`, from `flip-off-2`: 3 tests, about 7 minutes | GREEN. The six rows say "the other pane holds the read tier". "Every thread, whole less rest" grows from 120 to 1,200 blocks as it does on the flip, by about as much. `whatAChangeOfPaneLaysOut` prints counts that are no measure here (the table above); its main thread's times should be higher than the flip's. `whichActMakesSwiftUIComplain` prints what part 2 printed |
| `red-park-unspent`, from `park-unspent`: 3 tests, about 2 minutes | RED, one test, two issues: lines 72 and 65 of `SplitWaitingPlaceTests.swift` (part 2 above). The other two tests green, eight cases |

*Why the process's time is expected to grow, on both apps (read, not measured).* A waiting editor and the read tier hold the same live read of their note (`observePost`, the whole note's rows). It is woken by any write to a take, and a save in the active note is one: so each save makes the other pane's whole note be read again and compared, and then nothing is shown, since nothing changed. That is VX-618's class, off the main thread, and its size follows the note beside. If this is right, the ruling's second reading meets its stop on the flip, the control meets it too, and the cost is today's.

*What the instrument cannot say:* the tests' library is in memory and not encrypted. A read of the author's library costs more than the one measured here, on both apps alike.

**Found and left alone** (reported, not built):

- More comments the flip made untrue. In `PaneSplitTests`, the doc of `aDetailUnmountingUnderAFocusMigrationStillLandsItsText` ("clicking the other pane makes this one read-cheap, which unmounts its detail": now only a window that stops being the key one does that). In the app, `ShellRouter`'s docs of `park` and `spendLanding` ("the shell re-mounts it whenever the pane stops being the live one — a split's other pane taking focus", "a split's focus round trip"): the split no longer does, and the second window still does.
- The name `aSplitWindowMountsExactlyOneDetailAndOneCommandHandler` says "mounts"; what it asks, and what stays true, is one REGISTERED detail and one handler. A name is code, so it stands.
- The last wait of `aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock` can only say "nil" when it fails (part 2 above). A red there names the claim and not the caret it found.

#### Third turn (2026-12-25, opened 04:12; trace first, then mend; implementer: Opus)

**LIVE STATUS**

**READY-3 (2026-12-25, 04:38).** *Everything here is BUILT and nothing of it has RUN: no test, no app, no walk. What is said of a run is a prediction. No revert is in the tree; `DerivedData/vx1397` holds the committed tree's build.*

| Piece | The fault was | State |
|---|---|---|
| 1. A click on a word (`PanePressTests`) | the PIN's: it compared the page with itself | TRACED (log and probe). BUILT: the text is taken as a copy; its message says where the caret is |
| 4. The tour's ring (`PaneHeaderSignTests`) | the APP's: a quick change of pane and back lost the ring's frame | TRACED (probe over the app's own file). BUILT: `TourSpotlight.swift`, the turn's one change to the app. The pin is unedited |
| 3. A Lenses board born waiting (`WaitingGuardTests`) | the PIN's: no Lenses board takes a ring on arriving | TRACED by reading. BUILT: that case is out, four stay |
| 2. Compare, the two reds | the APP's, and not the change of pane's: VX-1469 | TRACED in a rig that gives the app's own numbers. BUILT by road (b): both pins scroll in steps, the jump stays in view under a known-issue mark |
| 2. Compare beside a narrow pane (part 6) | the APP's: Compare's floor, U3's | TRACED by a probe. Nothing built |
| 6. The comments; the replacement pin's message | | DONE, comment-only shown; the message BUILT |
| 7. The products | | THE FIRST HALF EXISTS (below). The second half (`find-gate`, `place-write`, `place-takes`, `place-read`, `place-blocks`, `rules-1`, `rules-2`) is NOT built, by the orchestrator's word: a later turn, after the first has run and been deleted |

**Next:** the runs of `u1b-run.zsh.txt`'s head, a then b (each line dry-run against a stub: every part finds its types and its products). `ShellLandingMountTests` is unedited and its test not deleted: that waits for `red-park-unspent`.

| Products (the first half; each a clone of `Build/Products` alone) | Tree | The app's code · the tests |
|---|---|---|
| `clean-3` | the fixed tree, `34b51f47e`, 04:32:21 | `3d07f764b7a52921` · `053882d94c5ebe1a` |
| `park-unspent-2` | the same with the `park-unspent` edit, 04:33:17, undone | `31768b2b04a80ff9` · `436533152e35ce0e` |
| `flip-off-3` | the same with the `flip-off` edit, 04:34:52, undone | `0487e8216271be6b` · `df6059ca8c937751` |
| `ring-forgotten` | the same with its edit, 04:36:25, undone | `d8ecd0a4cb49f8ec` · `7889a690c37baafb` |

Beside them stands `clean-2`, which only the orchestrator deletes; the old `park-unspent` and `flip-off-2` are deleted, each after its twin was hashed here.

*The turn was cut once, about 04:26 (the account was switched), and went on from this record: nothing in the tree was lost, and the probe that had just run is written down below.*

**The architect's ruling on these traces is the look file's section 26, and it binds:** the traces and mends of reds 1, 3 and 4 accepted; red 2 by road (b) on six conditions; part 6's probe allowed.

*Changed while the turn ran (the orchestrator, 04:10):* the floor for a clone is 35 GB free; this turn builds only the first half of the products (`clean-3`, `park-unspent` and `flip-off` on the fixed tree, one revert for each fix); the first turn's other seven are the second half, built in a later turn.

**The traces.** The two headless probes named here are programs of a few lines, off screen: activation prohibited, no window shown, the app not launched.

**Red 1, `aClickOnAWordPutsTheCaretOnItAndMovesNoPage`: the pin's fault.** The log prints both strings whole. The editor holds one "q", at the clicked offset; the string it is compared with holds TWO there ("B20 beginsqq here"), so the "text before she typed" already held the "q". The line is `let text = editor.string as NSString`: written in one expression, Swift hands over the text view's own mutable string (class `NSBigMutableString`) and not a copy, so it changes as she types. Shown by a probe: after `insertText("q")` the object taken that way reads "abcq def", and the one taken through a Swift `String` first reads "abc def". The seven claims before that line passed at both sizes, the caret at the clicked offset and the keyboard among them. *The mend:* the text is taken as a `String`. Nothing in the app changes.

**Red 4, `aStepOfTheTourLightsTheActivePanesControlAlone`: the app's fault, a small one.** The third step of the pin fails, the one that comes BACK to the first pane; the first two pass within a turn or two, which is the 2.1 seconds the bundle gives the test. A probe compiled from the app's own `TourSpotlight.swift` (its imports stubbed, three lines of logging added) and driven by the pin's own loop shows the order:

| Step | What runs | The frame |
|---|---|---|
| to pane B | B's ring reports 450 · B arrives (1 → 2) · A departs (2 → 1) | B's |
| back to A, less than about 0.2 s later | A's ring, still fading out (0.25 s), is taken up again where it stood: its geometry has not changed, so it says nothing · B departs (1 → 0) and **drops the frame** · A arrives | **nil, for good** |
| back to A after 0.3 s | B departs · a new ring reports 150 · A arrives | A's |

So `TourSpotlight.frames` is dropped with the last door that leaves, and nothing makes the door that comes back say it again. What she would see: with a step of the tour pointing at a control both panes draw, a change of pane and straight back leaves the ring lit on the right control and the card in its corner, not beside it. The flip is what makes it reachable: a door used to be made again with its pane. *The mend, tried in the same probe, holds at every rest from 0 to 0.5 s:* a door remembers where its ring last stood and says so when it registers again.

**Red 3, `aSurfaceBornWaitingStandsWhereSheWasInItsNote`, Lenses: the pin's fault** (read in the code; no probe). The pin asks for a live pane on her place, and a Lenses board takes no ring when it arrives, waiting or live, in one pane or two: `TakesChoreographer.consumeLandings` stops at `guard landingEnabled`, and the app sets that in two places, both in `TakesBoardView` (its `init` and its `onAppear`). So the guard this pin is about ("read this run's place, not the active note's") is behind a door Lenses never opens. The pin's last line, that the app still says her block is the current one, passed for Lenses in both runs. *The mend:* the Lenses case goes, and `place-takes` is expected to turn the takes case red alone. Whether Lenses SHOULD arrive with a ring is a product question; nothing is built for it.

**Red 2, Compare's two reds: the app's fault, older than the flip.** *(WRONG, and withdrawn: the page never moved, the pins read hidden panes. "Fourth turn", item 0.)* A rig of the board's own nesting (`probes/u1b-compare-column-probe.swift.txt`: the shell, the detail, the board, its lazy column, its cells, panes that start 24 pt high and grow at their first width) prints the app's own readings to the tenth of a point:

| | The app, both runs | The rig |
|---|---|---|
| scrolled 2,400 at once | 2400 of 8538, B39 at 269.5 | the same |
| after changes of pane | 2400 of 9435, B36 at 312.0 | B36 at 312.0; the length passes 8846, 9145, 9435 |
| scrolled 1,811 at once while waiting | 1811 of 8935, B31 at 283.5 | the same |
| after | 1811 of 9347, B27 at 294.0 | the same |

*The mechanism.* A jump longer than a page lands among rows the lazy column has never drawn. It places about 18 of them at the 24-pt height a pane starts with; each then grows to its real height (about 300 pt in Compare's half column, 181.5 wide). The column keeps the places it gave until something runs its rows again, and then it places every row again from the top: the same offset is now three or four rows earlier in the note.

- **It is not the verdict and not the flip.** In the rig any re-run of the board does it, in one pane: the cells reading a changed authority, or the board handed in again. A change of pane is one such occasion (`RootView.body` reads the router's mode, and hands the detail in again). In the app this is read, not seen: PENDING.
- **What it needs is the jump.** Scrolled 2,400 in steps of 40 or of 400 pt, the rig's page stands through every change of pane. Panes given their height from the start never move, however they are scrolled; a wide column hardly grows and stands, which is why the large window and the other boards are green.
- `scrollPosition(id:)` and `ScrollPosition`, tried in the rig, do not hold it. Taking out the `GeometryReader`s, the drop targets or the padding changes nothing.
- **So she can meet it** by dragging the scroller, or pressing in its track, far into a long note in a narrow Compare; not by the wheel, as far as the rig shows.

*The two roads, neither taken:* (a) the app: a pane is as tall as its text the first time it is placed. That is `PaneSurface`, which every board shares and whose first height has its own pins and rulings (VX-788): a unit of its own. (b) the pins: scroll as she scrolls, in steps shorter than a page, with (a) as a ticket. `SplitModeStabilityTests` is batch 0's, so its edit needs the orchestrator's word.

**Part 6, Compare at the narrowest pane: read from the log and one kept picture, then confirmed in a probe.** The strip is 200 pt wide, so "reaching 200 pt" says only that its far end changed too. Compare in the LEFT pane says how much: 24,383 pixels, where today's code had none, and every other surface leaves the strip as it is. The waiting pane now ends in Write's bottom bar, black on the page's dark green and about 30 pt high; 200 pt of a band 30.5 pt high is 24,400 pixels. So what changed looks like that one band: the bar is gone from the window's foot and the page stands there. The read tier has no bar, so on today's code the same thing would show nothing.

*The mechanism (`probes/u1b-pane-row-height-probe.swift.txt`: the shell's row of panes, and Compare's header rebuilt from its stacks, words, fonts and paddings).* The row gives its panes a width and no height, so it is as tall as its tallest pane, and every pane in it is given that height:

| The narrow pane | The row, in a window 872 high | The other pane's bottom bar |
|---|---|---|
| needs 784 pt | 872 | 841 to 872: at the foot |
| needs 1,084 | 1,084 | 1,053 to 1,084: below the window |
| Compare's header at 519.0 pt | 872 | 841 to 872 |
| Compare's header at 155.7 pt | about 1,480: the cards wrap to a word a line | about 1,450: below the window |

The header's 1,480 is the rebuilt one's, not measured in the app; the rule needs only that it is past 872. (Its width is a check on it: 231.0 where the app's log has 229.0.) The stretch is the same with no bar in the other pane, so it is on today's code too, where the read tier has nothing at its foot to lose: the flip only makes it visible. **What she would see:** the divider dragged until Compare is at its narrowest, the note beside it loses its bottom bar, and the last lines of its page with it. The cause is Compare's floor, U3's by the build ruling; nothing is built for it here.

The probe's printed lines, run again from the committed file at 04:29:26 (one build running on the Mac); the run before the cut printed the same:

    a pane whose own content needs 784 pt, window 872, the other pane without a bottom bar
       left: y 0.0 to 872.0, width 155.7
       masthead: y 23.0 to 93.0, width 882.3
       page: y 94.0 to 872.0, width 882.3
       right: y 0.0 to 872.0, width 882.3
    a pane whose own content needs 784 pt, window 872, the other pane with a bottom bar
       bar: y 841.0 to 872.0, width 882.3
       left: y 0.0 to 872.0, width 155.7
       masthead: y 23.0 to 93.0, width 882.3
       page: y 94.0 to 841.0, width 882.3
       right: y 0.0 to 872.0, width 882.3
    a pane whose own content needs 1084 pt, window 872, the other pane without a bottom bar
       left: y 0.0 to 1084.0, width 155.7
       masthead: y 23.0 to 93.0, width 882.3
       page: y 94.0 to 1084.0, width 882.3
       right: y 0.0 to 1084.0, width 882.3
    a pane whose own content needs 1084 pt, window 872, the other pane with a bottom bar
       bar: y 1053.0 to 1084.0, width 882.3
       left: y 0.0 to 1084.0, width 155.7
       masthead: y 23.0 to 93.0, width 882.3
       page: y 94.0 to 1053.0, width 882.3
       right: y 0.0 to 1084.0, width 882.3
    a pane whose own content needs 1284 pt, window 872, the other pane without a bottom bar
       left: y 0.0 to 1284.0, width 155.7
       masthead: y 23.0 to 93.0, width 882.3
       page: y 94.0 to 1284.0, width 882.3
       right: y 0.0 to 1284.0, width 882.3
    a pane whose own content needs 1284 pt, window 872, the other pane with a bottom bar
       bar: y 1253.0 to 1284.0, width 882.3
       left: y 0.0 to 1284.0, width 155.7
       masthead: y 23.0 to 93.0, width 882.3
       page: y 94.0 to 1253.0, width 882.3
       right: y 0.0 to 1284.0, width 882.3
    Compare's header at 155.7
       bar: y 1452.0 to 1483.0, width 882.3
       cards: y 221.0 to 1483.0, width 231.0
       chips: y 184.0 to 221.0, width 156.0
       left: y 0.0 to 1483.0, width 231.0
       masthead: y 23.0 to 93.0, width 882.3
       page: y 94.0 to 1452.0, width 882.3
       right: y 0.0 to 1483.0, width 882.3
       rows: y 1483.0 to 1483.0, width 155.7
    Compare's header at 519.0
       bar: y 841.0 to 872.0, width 519.0
       cards: y 249.0 to 401.0, width 519.0
       chips: y 184.0 to 249.0, width 519.0
       left: y 0.0 to 872.0, width 519.0
       masthead: y 23.0 to 93.0, width 519.0
       page: y 94.0 to 841.0, width 519.0
       right: y 0.0 to 872.0, width 519.0
       rows: y 401.0 to 872.0, width 519.0

**The small pieces.** `ShellRouter`'s docs of `park` and `spendLanding`, and the doc of `aDetailUnmountingUnderAFocusMigrationStillLandsItsText`, in a commit of their own (`36fa07f87`); `Tools/comment-only --base 36fa07f87~1 --tip 36fa07f87` over the two files:

    comment-only: base 2f726788a03d (36fa07f87~1) · tip 36fa07f87113 (36fa07f87) · paths: App/Variorum/Variorum/ShellRouter.swift App/Variorum/VariorumTests/PaneSplitTests.swift
    SAME        App/Variorum/Variorum/ShellRouter.swift (lines 543 → 543)
    SAME        App/Variorum/VariorumTests/PaneSplitTests.swift (lines 657 → 658)
    comment-only: YES — 2 changed Swift file(s), each identical with comments stripped

The replacement pin's last wait is now a reading and not a `#require`: a red says where the caret is ("she left her caret at …; the surface made again has it at …"). Under `park-unspent` it therefore goes red on its `#expect(back, …)` line and no longer inside the wait.

**The revert of this turn's one app fix, named before it starts.** `ring-forgotten`: in `TourSpotlight.swift`, the line where a door that registers says where its ring stood, taken out; made by `u1b-reverts.py.txt`, built, set aside, undone with `git checkout -- App/Variorum/Variorum`. A fresh session that finds that line missing in `git diff` undoes it. *What must go RED:* `PaneHeaderSignTests.aStepOfTheTourLightsTheActivePanesControlAlone`, alone, on its third step ("and it says where it is", nil), as in the two runs. The two pins mended have no revert of the app: what they were red for was their own.

**What each part is expected to say on the fixed tree** (written before any build):

| Run | Expected |
|---|---|
| Part 1 | GREEN: 76 tests in 17 suites (72 of the list and the road's 4), "with 2 known issues", the two jump cases, each naming VX-1469. `aSurfaceBornWaitingStandsWhereSheWasInItsNote` has four cases, not five |
| Part 3 | GREEN, as from `clean-2` |
| Part 4 | GREEN, as from `clean-2`; `TourSpotlightTests` is the existing suite nearest the app's one change |
| Part 5 | GREEN but for `ShellLandingMountTests.aRemountAfterAFocusRoundTripLandsAtTheRememberedCaret`, red as before: the old pin is still unedited |
| Part 6 | RED as from `clean-2`, the Compare strip included: nothing is built for it |
| `park-unspent-2` | `aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock` red on "the landing is spent", and on its last `#expect`, which now names the caret it found: the start of the sixth block |
| `flip-off-3` | as the first turn's table has `flip-off`. The stepped pin red for Read, Lenses, Compare and Blocks at both sizes and green for Write and Takes; a stepped case of those four that stays green is hollow. Both jump cases red BY NAME, not excused: today's code brings Compare back at the top of its note, which the mark does not admit (each then also says that the known issue was not recorded). `aStepOfTheTour…` stays green (its rig hands the verdict itself) |
| The seven of the second half | as the first turn's table, but `place-takes` turns the takes case red alone |

**Red 2 as built (the look file, section 26, item 4).** One road for every mode and both sizes, `SplitShell.scroll(_:by:_:)`: steps of half the page's height with a display pass after each. `aPaneComesBackInItsModeOnItsPage` (batch 0's, the one edit there is a word for) and `aBoardSheScrolledWhileItWaitedOpensThere` scroll by it; what each asks, its tolerance and how far it scrolls are as they were.

- *The jump stays in view* as a test of its own beside each pin, laptop and Compare, scrolled in one jump as before: `aCompareSheJumpedFarIntoComesBackAFewRowsEarlier`, `aCompareSheJumpedFarIntoWhileItWaitedOpensAFewRowsEarlier`. (A test of its own and not a case among the pin's, so that the pin's cases keep the names the earlier runs have.) The mark covers the one line about the place. It admits: the same note, one to six rows earlier, not the first block, and the SAME OFFSET, which the ruling does not list and the trace gives: all four readings kept it. The mode and the rectangle are asked outside the mark.
- *If the jump holds still, the mark fails.* In the rig the page sometimes stood through the first change of pane and moved at a later one; the app moved both times, alike to the decimal. So "the known issue was not recorded" in one run is read as that before it is read as a cure.
- **Batch 0's other mode pin, `aWaitingPaneShowsItsOwnModeWhereSheLeftIt`, stays unedited (the orchestrator's word):** it still scrolls in one jump, its laptop Compare case could meet VX-1469, and a red there is read against that ticket by its own message and traced before anything is changed. *Why it has stayed green:* it reads the page once, after the change that makes Compare's pane WAIT, and in both kept logs the page stood through that one ("2400.0 of 8538.0 … B39 … at 269.5", active and waiting alike); the two reds were read after a change that made the pane LIVE. Why the one places the rows again and the other does not is NOT KNOWN: in the rig starting to wait moved the page too, in some runs.
- "Older than the flip" is measured in the rig alone; that one pane meets it on today's code is READ.

#### Fourth turn (2026-12-25, opened 07:39; the one red traced first, then the old pin's deletion and the second half of the reverts; implementer: Opus)

**LIVE STATUS**

**READY-4 (2026-12-25).** *Everything here is BUILT and nothing of it has RUN: no test, no app, no walk. What is said of a run is a prediction. No revert is in the tree; `DerivedData/vx1397` holds the committed tree's build. The rulings of the look file's section 30 are built whole.*

| Piece | State |
|---|---|
| Required reading | DONE (07:50) |
| 0. `aCompareSheJumpedFarIntoWhileItWaitedOpensAFewRowsEarlier`: app or pin | TRACED: **the PIN's**, below; RULED (the look file, section 30). The mend is BUILT, `cbf885689`: the reader takes the topmost pane nothing hides; the two jump tests are plain pins; each prints one line |
| 1. The old pin's deletion (its condition is met: the look file, section 29) | BUILT, `51c7544c6`: the test and nothing else, 111 lines of `ShellLandingTests.swift`. Its helpers (`settle`, `views`) serve the tests that stay, and no comment in the code points at it |
| 2. `clean-4` | BUILT and set aside, 07:54 |
| 3. The reverts: `flip-off-4`, `find-gate`, `place-write`, `place-takes`, `place-read`, `place-blocks`, `rules-1`, `rules-2` | BUILT and set aside, 07:56 to 08:03, each undone. None has run |

**Next:** the runs at the head of `u1b-run.zsh.txt`, a then b.

**The reverts, named before any of them starts.** Each is the edit `u1b-reverts.py.txt` makes under its name (`flip-off-4` is the edit `flip-off`), on the committed tree, built, set aside by a clone of `Build/Products` alone, and undone with `git checkout -- App/Variorum/Variorum` before the next. A fresh session that finds such an edit in `git diff` undoes it.

| Products | Tree | The app's code · the tests |
|---|---|---|
| `clean-4` | the final tree, `cbf885689`, 07:54:39 | `0b786ffc750ecdae` · `fa2ccfa6beb1335a` |
| `flip-off-4` | the same with the `flip-off` edit, 07:56:50, undone | `65e3cf9229529fbc` · `c82480f87e17aa63` |
| `find-gate` | the same with the `find-gate` edit, 07:58:24, undone | `cf47e1e9bdd54250` · `630adb00737ae911` |
| `place-write` | the same with the `place-write` edit, 07:58:59, undone | `0d65cbf755288bba` · `1dc17e4d938b7a8d` |
| `place-takes` | the same with the `place-takes` edit, 07:59:32, undone | `26a76fd73058740c` · `6a944599d2ec3bb6` |
| `place-read` | the same with the `place-read` edit, 08:00:25, undone | `8cccbdfe1d32683a` · `b7837e66b6ef398b` |
| `place-blocks` | the same with the `place-blocks` edit, 08:01:02, undone | `c56f435e9ecd85e2` · `129474c9e938fa38` |
| `rules-1` | the same with the `rules-1` edit, 08:01:38, undone | `f84af591a53f42eb` · `3753d39494eba0c6` |
| `rules-2` | the same with the `rules-2` edit, 08:03:06, undone | `83e974b806703bb6` · `2076adaae728fe72` |

*What separates `clean-4` from `clean-3`'s tree*, `git diff --stat 34b51f47e..HEAD -- App Sources` at `cbf885689`:

    App/Variorum/VariorumTests/ShellLandingTests.swift | 111 ---------------------
    .../VariorumTests/SplitFocusStabilityTests.swift   |  21 ++--
    .../VariorumTests/SplitWaitingPlaceTests.swift     |  45 ++++-----
    3 files changed, 33 insertions(+), 144 deletions(-)

That is the old test's deletion; the reader's one line (and the sentence of its doc that says why); the two pins and their matcher; the line each jump pin prints and its helper. No line of the app, `Shared/` or `Sources/`. *The app's hash is not `clean-3`'s all the same:* it is another link of the same sources. Its 215,682 function names are `clean-3`'s, each with the same size, and none is in one of them alone.

*What separates each revert from `clean-4`, read from the two binaries:* the functions the edit is in, and no other. `flip-off-4`: one instruction, in the closure that makes `ShellRouter.workspace`. `find-gate`: `gateFindReplace`. `place-write`: `EditorViewModel.applyProjection`. `place-takes`: `TakesChoreographer.consumeLandings`. `place-read` and `place-blocks`: one closure of each view's body. `rules-1`: `takesDrop` and the press handler. `rules-2`: the receipt line's body, the tour anchor's `stands`, `presses`, and the three inks. (By the functions' sizes; the flag's by its bytes.)

**The runs, and what each must say** (written before any of them; the exact lines are the runner's head, each checked by a script against the products and the declared types, none started).

| Run | Minutes | Must be RED | Must be GREEN |
|---|---|---|---|
| `part-1-final`, `clean-4` | 17 | nothing | all: **76 tests in 17 suites, with NO known issue** (the deleted pin was part 5's, so the count is the last run's). The two jump pins are new questions to the app; every other case of the two mode pins and of `SplitWaitingPlaceTests` in Takes, Lenses and Compare is now read off what is drawn |
| `small-1`, `small-2`, `clean-4` | 5 each | nothing | all: 12 tests in 5 suites |
| `part-4-final`, `clean-4` | 10 | nothing | 780 tests in 129 suites |
| `part-5-final`, `clean-4` | 9 | nothing: the one red of the earlier runs was the deleted pin | 884 tests in 131 suites, with the 4 known issues that are marks inside existing tests |
| `part-6-final`, `clean-4` | 6.5 | the same two tests and six issues as before, Compare's strip included (U3's) | the rest of its 7 tests |
| `red-flip-4`, `flip-off-4` | 8.5 | 19 of 28: all seven focus pins (the column at the large size only); `aPaneComesBackInItsModeOnItsPage` for Read, Lenses, Compare and Blocks at both sizes; `aWaitingPaneShowsItsOwnModeWhereSheLeftIt` in all twelve; `aBoardSheScrolledWhileItWaitedOpensThere` in all five; `aPageThatIsNoNotesStandsStillToo`; both jump pins, as plain failures; `theInkFollowsTheActivePaneAndNothingElseMoves`; `aLitDoorOfTheBarIsLitOnlyInTheActivePane`; the four of `PanePressTests` that need a waiting editor or board | `aPaneComesBackInItsModeOnItsPage` for Write and Takes; the replacement pin; `theSignIsTheVoicesOwnRoles`, the receipt's and the ring's; `aRightPressLeavesAWindowThatIsNotTheKeyOneAlone` |
| `red-find-gate` | 1 | `replaceAllInEveryTakeReachesNoTakeOfANoteThatWaits`, alone | the four cases of the other test |
| `red-place-write` · `-takes` · `-read` · `-blocks` | 1 each | `aSurfaceBornWaitingStandsWhereSheWasInItsNote`: the Write · Takes · Read · Blocks case, each alone | the other three cases; the find pin |
| `red-rules-1` | 1 | `aGripDroppedOnAWaitingCompareBoardMovesNothing`; `aRightPressOpensTheMenuOfALivePage` (on the menu's acts); `aRightPressOnABoardMakesItsNoteTheActiveOneFirst` | the other two of `WaitingBoardDropTests`, the other three of `PanePressTests` |
| `red-rules-2` | 1.5 | `aRightPressOpensTheMenuOfALivePage`, on its first line (the mask) alone; all five of `PaneHeaderSignTests` (three inks, the receipt, the ring) | the other four of `PanePressTests`, `aRightPressOnABoard…` among them: it hands the press over itself and never asks the mask |

*What makes the jump pins hold steadily now:* the reading no longer depends on which hidden panes the column still keeps. Which ones they are is a matter of moments, and it was the whole of the unsteadiness: in the rig the pane that is drawn was the same at every one of the four changes, in every run. *What would still move it:* in 4 rig runs of 42, each the first one of its program, the jump itself landed on other rows (B24, not B27). The page stood there too, and the pin does not ask which rows a jump lands on.

*The printed line.* `[VX-1397] laptop, Compare, jumped while it waited · topmost pane, the hidden ones counted: "B31 …" at 283.5, hidden · the pin reads: offset 1811.0 of 8935.0, top pane "B27 …" at 294.0` is what the rig says the app's log will hold (B7 at 167.0 may stand for B31); and for the other pin B39 at 269.5, hidden, beside B36 at 312.0. "not hidden" there, or the same pane on both sides, is not a failure by itself: it is the rig not answering for the app, and it is read before the trace is called shown.

**Found and left alone.**

- *A measurement counts hidden panes too:* `SplitWaitingMeasurements`' readings of a change of pane go through `SplitShell.inPane`, which leaves nothing hidden out. The "seven text panes fewer afterwards" of the first sample (the look file, section 23, not judged there) has the shape of the column letting its hidden panes go. A guess, not traced; the typing cost does not pass through it. So does `theWaitingPanesFace`'s "text panes" count, which only prints.
- *Texts that still hold the withdrawn reading* and are not this turn's: FOR A LATER READER, the ledger's row 4b and the filed tickets' list, where they name VX-1469.

**Item 0, the trace: the PIN's fault, and the page she sees never moved.** `Page.top` takes the topmost `PaneTextView` whose frame lies on the page. It asks whether the pane is in a window and not whether anything hides it. A lazy column leaves the panes of rows it has taken off the page in the view tree, HIDDEN, where they last stood; so the pin named a pane that is not drawn. (`SplitShell.mainPage(in:)`, a few lines away, does leave out what is hidden.)

*Shown in the third turn's rig*, whose readings are the app's to the tenth of a point, with the pin's rule beside the same rule over the panes nothing hides, and the page's pixels compared after each of four changes of pane (`probes/u1b-hidden-panes-probe.swift.txt`; the tally of 24 runs, 48 jumps):

| | The pin's rule | What is drawn at the top | The page's pixels |
|---|---|---|---|
| jumped 1,811 while it waited | "B7 at 167.0" in 23 runs (with longer rests before the jump, "B31 at 283.5" in 11 of 12) | **B27 at 294.0** | the same after every change |
| the same, later changes of pane | "B27 at 294.0", the length 9347, 9741, … | B27 at 294.0 | the same |
| jumped 2,400 while active | "B39 at 269.5" (in other runs "B38 at 288.5", "B9 at 127.0") | **B36 at 312.0** | the same after every change |
| the same, later changes | "B36 at 312.0", the length 8846, 9145, … | B36 at 312.0 | the same |

(One run in 24 landed the 1,811 jump on B24, at a length of 10033, and stood there too.)

- *Every reading the app has printed is in that table:* B31 and B7 while it waited, B27 at 294.0 once active; B39 (and B38, in `red-flip`) when left, B36 at 312.0 when back. In each pair the second is the drawn pane, and it was drawn all along. What changed between the two readings is that the column had let go of its hidden panes.
- *Shown in the app itself, by a picture kept since batch 0:* at the large size, Compare scrolled by 900, the log says `top pane "A26 begins here, in plai" at -101.0` (`runs/part1.log`), and the window's picture of that same moment (`large-mode-Compare-1-active`) begins at A9 and ends at A19. No A26 is on it. *What is not shown in the app:* the two jumps themselves, which have no picture; for them the rig speaks.

*Why it read "B7" once and "B31" twice.* The first page lays 17 or 18 rows at a pane's 24-pt start; the panes grow, the column places its rows again and hides all but the first two. The hidden panes keep the place they had while growing (B3 and B4 stand above the page's own start), except for a few that got their real place first: which ones differs from run to run (B3, B5, B9 or B7 in the rig). B7's real place is 1662, on the page after a jump to 1,811 and above everything the jump laid out. So it is a matter of moments and not of the board, and no wait makes it steady: the hidden panes stay until the column lets them go.

*The brief's other questions.*

- **What the third turn changed in the order of waits: nothing on this road.** `.jump` goes straight to `SplitShell.scroll(page, by:)`, the call the pin made before, with the same rest of 1.2 s before the reading.
- **Had the waiting board drawn the rows the jump landed among? Yes:** in the rig they are drawn by the first turn after the jump (about 90 ms), and nothing on the page changes in the rest of the 1.2 s.
- **Can she make this act?** Not on a waiting pane: a press on its scroller makes the pane the active one before the scroll. On the active pane she can, and the page stands.

*What this takes with it; for the architect.*

1. **The third turn's trace of red 2 is wrong**, and the ruling on it rests on it (the look file, section 26, item 4): there is no "placed again three or four rows off". Both stepped pins and both known-issue marks were built for a misreading. VX-1469 as filed describes a movement that nothing has shown.
2. *Its open question is answered:* `aWaitingPaneShowsItsOwnModeWhereSheLeftIt` stayed green because both its readings name the same hidden pane; the column lets them go at a later change.
3. **The same reader serves batch 0's mode pins and `SplitWaitingPlaceTests`,** in every mode that draws its words in panes (Takes, Lenses, Compare). A green there after a jump may compare one hidden pane with itself. Mended, each compares what is drawn. That they stay green is a PREDICTION, made for Compare from the rig: scrolled in steps, the pin's rule and what is drawn name the same pane (B7 at 167.0, B9 at 127.0, eight runs each), so the stepped pins already read the page. Takes and Lenses have no rig. Under `flip-off` they are still red: the page is back at offset 0.

*The mend, as proposed here; ruled in the look file's section 30 and built as ruled in `cbf885689`.* (a) `SplitFocusStabilityTests.swift`, `SplitModeStabilityTests.Page.init`: the topmost pane is chosen among those nothing hides, `!view.isHiddenOrHasHiddenAncestor` in its guard. It waits for nothing. This is batch 0's file, so it needs the word. (b) The two marks then come off, because the page stands and a mark that records nothing fails: the two jump tests stay as plain pins of the same act under names that say what they now ask, and `firstBlock` and `stands(aFewRowsBefore:)`, which only the marks used, go. The stepped scroll may stay as it is.

#### Fifth turn (2026-12-25, opened 16:53; trace first, each ruled before it is mended; tests only, no line of the app; implementer: Opus)

**LIVE STATUS** (17:10)

*Read, built and run are three things here. The traces are READ in the code and in the evidence the runs left; the mends are BUILT; **nothing has run, and nothing below was measured in the app.***

| Piece | State |
|---|---|
| Required reading | DONE (16:58) |
| A. The mark beside the Library | TRACED: **the PIN's instrument**. RULED (the look file, section 36), MENDED in `c2c879ae3`, built |
| B. The Blocks row of `aSurfaceBornWaitingStandsWhereSheWasInItsNote` | TRACED: **the PIN's**; the guard is needed and stays. RULED (the same section), MENDED in `3abcf2b28`, built |
| C. VX-1472, read only | READ: the section "C" below and its `READ-C` line. Nothing mended, no mend proposed |
| D. `clean-5` and `place-blocks-5` | `clean-5` (17:05) and `place-blocks-5` (17:06) BUILT and set aside; the revert undone at 17:06, the tree clean, and `DerivedData/vx1397` holds the committed tree's build again (17:07). The run lines and what each must say are below |

**Next, not this turn's:** the four runs, by the orchestrator. No revert is in the tree.

**A, the trace: the rig puts its window under the pointer, and the app draws what the pointer lights. PIN.** (Read, not measured; the pictures were looked at again.)

- *The rig.* `SplitWorld.mount` (`SplitShellHarness.swift`) puts every window at the screen's bottom left, wherever the pointer is. `Rig.otherPanesStrip` (`SplitPaneOverdrawTests.swift`) draws the whole window with `cacheDisplay` and cuts the 200 pt out of it, the full height of the pane: header, page and bottom bar.
- *The grip.* `BlockDecorController`'s tracking area (`BlockDecor.swift`, its `init`) hands every move, entry and exit to `noteHover(atY:)`. That finds the block among the frames of the LAST render and draws its grip. It is told of the pointer by those three events alone.
- *Why the grip was missing in the first state and stood in the other four* (open in the look file, section 35). On a calm page there are no frames until the pointer is in the page (`EditorViewModel.refreshDecorations`, `needsFrames`), and none until the note is loaded. The page beside the Library came up UNDER the resting pointer, so whatever entry it was told of came before the note had frames, and it lit nothing; a pointer at rest sends no second one. The first state is read at an even split, then with the Library at its narrowest: the pointer (1000 in the window) is in the note in both, and nothing new is said. Then the Library is given its widest: the note begins at 1115, the pointer is out of it, and the page hears the exit. The next state's even split brings the page back under the pointer: an entry, this time with a loaded note, and the grip lights. It is lit at every even and narrowest reading from then on. That is the reading of the run: the first state differs at BOTH shares, and the four later ones agree at both.
- *The grip is not the only thing.* The bottom bar of the note lies in the strip too, and its words wear a ground under the pointer (`VoicedButtonStyle`, `VoicedMenu`: `tokens.wash`). Off the run's own picture: that ground is 37, 55, 47 and the bar's is 0, 0, 0, and the strip counts a pixel from 24 in one channel. So a pointer resting on `block ▾` or on the `?` (each lies within 200 pt of the divider, one on each side) can turn the same pin red.

*What follows for `hoverHandles`:* turning it off closes the grip and leaves the bar. It would also have the test write the Debug app's own preference, and ask its question of an appearance that is not the shipped one. NOT proposed.

**A, the mend, as proposed; ruled and built (`c2c879ae3`): the rig's window stands where the pointer is not.** A pointer outside a window is in none of its tracking areas, whatever the app draws under one, now or later; nothing about AppKit's order of events is assumed. Four suites of this target already place a window so (`frameAwayFromThePointer`, in `LibraryInfiniteScrollTests` and three others).

1. `SplitShellHarness.swift`: `SplitWorld.mount` takes the window's place, `.zero` unless told, so every other suite's window stands where it stood. Beside it a pure function gives the place for a window of a size and a pointer at a point: `.zero` when the window standing there does not hold the pointer; else moved sideways, its near edge 8 pt past the pointer, on the side with more of the screen. At least half the screen's width of it stays on the screen, so it is a visible window of the same display, as today's large one is (2560 pt on a 1728-pt screen).
2. `SplitPaneOverdrawTests.swift`, the rig only: `faults` mounts its window there, before the window is ever on screen. One printed line per case says where the window and the pointer are.
3. The same file: a pointer that has COME IN since is said by name and never read as something drawn over. The mend answers for a pointer that rests; one that is moved into the window during the run makes the run no reading, and the log then says so. *As built, under the ruling's condition (a):* the rig looks where the pointer is at every turn of its rests and before every strip (`notePointer`), so one that passed through between two strips counts too. No strip is dropped: they are all compared and said, and the case is RED with "THE INSTRUMENT, not the app: the pointer came over the window, at …" first among its faults.
4. One small test in `SplitLibraryOverdrawTests` of the pure function alone: for both window sizes and every point of a grid over the screen, the window it places does not hold the point. It reads no pointer and moves none. Without it the next run cannot show the mend, because the pointer is parked. It makes part 4 **781 tests in 129 suites**; without it, 780.

*The bounds:* no line of the app; no tolerance; no pointer moved; no claim of a pin changed (surfaces, shares, the strip, its count and its floor of 24 stay as they are). With the pointer parked in the menu bar the three laptop cases stand exactly where the accepted runs had them; the large case, whose window reaches past the menu bar, moves sideways.

*The other pins that compare pictures of a waiting page:*

- **`SplitPaneOverdrawTests.nothingAPaneHoldsDrawsOutsideItsPane`: the same opening, the same mend.** It is the same function (`faults`) over all the surfaces. `SplitBookTests` compares widths, no pictures: no opening.
- **`PaneHeaderSignTests`: not this opening, and nothing is proposed.** `theInkFollowsTheActivePaneAndNothingElseMoves` reads the header by its nearness to two inks and by what differs from the ground by more than 40; the header's hover ground differs from it by 29 at most (37, 55, 47 on 17, 26, 22), and no header face changes its ink. `aLitDoorOfTheBarIsLitOnlyInTheActivePane` reads doors that have no hover face. `aReceiptIsSaidByTheActivePanesBarAlone` compares two pictures of the bottom bars with a floor of 24, so a hover face COULD count there; but nothing in the waiting bar moves between its two pictures, so a pointer at rest is told nothing new and lights the same in both. Only one moved in between them could turn it red. `aStepOfTheTourLightsTheActivePanesControlAlone` takes no picture. (The figures are off the run's own pictures; both voices wear the same grounds there. The run is a dark one, and in the light nothing was measured.)

**B, the trace: the pin reads what the workbench BEFORE the one it asks about wrote. PIN; the guard is needed.** (Read, not measured.)

- *The record.* `BlocksWorkbenchOracle` keeps one focused row per session (`BlocksWorkbenchView.swift`, `worlds`). It is written in one place, `.onChange(of: focusedBlockID)`, so only when a workbench's row CHANGES; and a workbench that leaves withdraws its panel's record (`onDisappear`, `withdrawPanel`) but not its row's.
- *The test's steps.* The workbench she used in A lands on her row: the record says `mine`. The window stops being the key one: that workbench goes. The window is key again: a second workbench is born waiting. Without the guard it asks for the registered note's place, which is B's, so it takes no row; its row was nil and stays nil, nothing changes, and nothing is written. The record still says `mine`, from the first. The `#expect` passes on it.
- *The second claim* (`focusedBlock`) is the router's: registering A again restores this run's memory of A (`CommandRouter.registerDetail`, `sessionFact`), whatever the workbench shows. It passes by itself, in every mode.
- *Her row does not come back by another road.* `focusedBlockID` has four writes: closing the panel and a row that is gone (both nil), a click, and the seed, which runs once per workbench (`seeded`). Waking only SAYS the row it has (`followsPaneLiveness`). And waking makes no third workbench: live and waiting are one branch of the shell's (`mountsSurface`, `RootView.paneDetail`) under identities that do not change. So without the guard she comes back to a list with no row lit and no panel.
- *With the guard* the seed asks `placeThisRun(in: A)`, her row in this run; the pane's verdict has reached the model by then (`followsPaneLiveness` on appearing, the rows only after a read of the store). So the mended pin is predicted green on the tree and red under `place-blocks`. That green is a new question to the app: no run has yet asked it.

**B, the mend, as proposed; ruled and built (`3abcf2b28`)** with the ruling's one line more: before the reset the pin says, as a premise, that the record holds `mine`. In `WaitingGuardTests.swift`, while the window is not the key one and no workbench stands: `BlocksWorkbenchOracle.reader(session.debugProbeScope).reset()`, the record's own door for a pin ("A pin resets before its mount"). What is read at the end is then written by the workbench born waiting, or by nobody. The claim, its words and the other three modes stay as they are; the test count stays. Under `place-blocks` the Blocks case is red by one issue, alone.

**C, VX-1472: does the keyboard come back to the note when Find is closed with Esc? READ, NOT MEASURED.** (The app's code on this tree and on `main`; AppKit's and SwiftUI's own code of this Mac, macOS 27.0.1, read as instructions from the system's library with `dyld_info -disassemble`, nothing run. What is said of AppKit below is said of that build.)

*The road, in order.*

1. **Esc is the bar's own, on both builds.** The words are typed in a field of AppKit's `NSTextFinder` bar (`EditorTextView.makeEditor`: `usesFindBar`). None of the app's key monitors takes an Esc with Write in front and no menu, panel or sheet open (`MenuLifeReporter`, `CommentsPanel`, `SavepointNameField`, `WingSwitcherSheet` ask for their own first; `CalmAsks` hands every key on). The bar's two fields answer `cancelOperation:` and `cancel:` with `-[_NSBarTextFinder deactivate]`; its Done button comes to the same call.
2. **AppKit, not the app, says where the keyboard goes.** `deactivate` asks its client for `firstResponderWhenDeactivated`, which no class of AppKit's or the app's has; so it takes the bar's `_nextKeyView`: from the bar's own field along the window's KEY-VIEW LOOP (`nextKeyView`, one after another) to the first view whose responder chain answers `performTextFinderAction:`. It makes that view the first responder, whatever it is, and only then hides the bar. If the loop ends or comes round first, the answer is nil, and the WINDOW holds the keyboard: the next letters land nowhere.
3. **The loop is made at run time**, by SwiftUI (`FocusBridge.updateDefaultKeyViewLoop`, which orders the page's focusable things and sets each one's next) or, in a window that uses AppKit's newer focus engine, by that. Where the bar's fields stand in it, whether they stand in it at all once the bar has been put in, and what follows them is nowhere in the app's code.
4. **What the app does then: one thing, and not about the keyboard.** `TypewriterScrollView.isFindBarVisible` tells the model that the bar has closed, and the model takes the count away (`refreshFindReadout`). No line gives the keyboard back to the note, on this tree or on `main`: `EditorPaneClaims.takeKeyboard` is called by landings and by the pane's becoming the live one (on `main` the same landings call `makeFirstResponder` themselves).

*A note alone:* one view on the page answers the finder, the note's own editor (a comment being written in the panel is another). The loop gives that editor or nothing. *Beside a second note:* the other pane has views that answer too, so there are three ends: her note, the other note, or the window. In the last two her letters land in neither pane, as the ticket says; which of the two it is, reading does not say. The other pane does not become the active one by it: only a press does that (`PaneFocusCatcher.presses`).

*What the flip changed on this road: no line of it.* `EditorFind.swift` differs from `main` in one guard, on the finder's REPLACE; `FindReadout.swift` and the bar's container are the same. It changed what stands in the other pane: on `main` the read tier's text views (`PaneTextView`, one to a block or take), here one whole waiting editor. Both are selectable text views, so both answer the finder and both take the keyboard and no letters.

*One thing that would be worse, if the keyboard lands in the OTHER note.* A waiting editor keeps its typing history (that is what the flip is for); the read tier has none. ⌘Z goes to the first responder's history (`EditorSurfaceDelegate.undoManager(for:)`). AppKit's undo asks `shouldChangeTextInRange:`, which refuses on a page that is not editable, and then nothing is put back in the history (`NSUndoTyping undoRedo:`): the text would stand, and one step of what she could undo in the other note would be gone without a word. On `main` the same ⌘Z finds an empty history. This is not shown to happen; it hangs on where the keyboard lands. **For the walk's step 9:** after Esc and before the two letters, whether the caret blinks, and in which note; after ⌘Z, whether the OTHER note, made active, can still undo all it could.

`READ-C: cannot be told by reading, and why: on both builds AppKit alone gives the keyboard away when the bar closes, to the next view that answers Find in a loop the system orders at run time; no line of the app takes part, and the flip changed none of that road, only what stands in the other pane.`

**D, the products.** `App/Variorum/DerivedData/vx1397-u1b-variants/`, clones of `Build/Products` alone; the hashes taken as before (the first 16 of the SHA-256 of the app's `Variorum.debug.dylib` and of the tests).

| Products | Tree | The app's code · the tests |
|---|---|---|
| `clean-5` | the final tree, `3abcf2b28`, built 17:04:49 | `d1e984888efc7eb1` · `df56cf6bd29d2f2d` |
| `place-blocks-5` | the same with the revert `place-blocks`, built 17:06:13 | `0b975c2cec3439f3` · `7f588525c9e5774f` |

*What separates this turn's tree from the fourth's*, `git diff --stat cbf885689..HEAD -- App Sources`: test files and nothing else.

```
 .../VariorumTests/SplitPaneOverdrawTests.swift     | 54 +++++++++++++++++++++-
 App/Variorum/VariorumTests/SplitShellHarness.swift | 21 ++++++++-
 App/Variorum/VariorumTests/WaitingGuardTests.swift | 10 ++++
 3 files changed, 81 insertions(+), 4 deletions(-)
```

*`clean-5`'s app is `clean-4`'s app.* Its file's hash is another (files were compiled again for the reverts between the two, and a Debug library carries their times), but the machine code in it is the same to the byte (`otool -t`, `d7255b0cbfc26f30` for both), and so are its constants and strings. So the walk may stay on `clean-4`, as its section says. *What separates `place-blocks-5` from `clean-5`:* one function by its size, the closure of the workbench's body that seeds its row.

**The runs, and what each must say** (written before any of them; the lines are in `u1b-run.zsh.txt`, "d"; each was checked against the products and the declared types, none started). The pointer rests outside every window, as before.

| Run | Minutes | Must be RED | Must be GREEN |
|---|---|---|---|
| `guards-five`, `clean-5` | 1 | nothing | 6 tests in 3 suites. The Blocks case is a NEW question to the app (does the workbench BORN WAITING light her row?): red here, on `focusedBlockID == mine`, is the app's until traced; red on "the premise: the workbench she used lit her row" is the pin's |
| `red-place-blocks-5`, `place-blocks-5` | 1 | `aSurfaceBornWaitingStandsWhereSheWasInItsNote`, the Blocks case, alone, by ONE issue: `focusedBlockID` is nil and not her block | its premise and its last line ("and the app says so too"); the cases Write, Takes and Read; `replaceAllInEveryTakeReachesNoTakeOfANoteThatWaits`. So 6 tests in 3 suites, 1 issue |
| `part-6-five`, `clean-5` | 6.5 | the same two tests in the same six cases as `part-6-final`, the same surfaces by name (below) | the rest of its 7 tests in 4 suites; no "THE INSTRUMENT" in the log |
| `part-4-five`, `clean-5` | 10 | nothing | **781 tests in 129 suites** (6 of them skipped, as before). In the log, for all four settings and both shares, `the other pane reads the same beside 5 of 5 surfaces`; no "THE INSTRUMENT" |

*`part-6-final`, from its own log, for `part-6-five` to be laid beside.* `nothingAPaneHoldsDrawsOutsideItsPane`: 30 faults · 30 · 16 · 12 (right laptop Terminal · right laptop Study · left laptop Terminal · right large Terminal). By the strips, with the pixels:

- right, laptop, Terminal: even, Blocks 26750, Write with its side panel 572; narrowest, Write 20913, Takes 37132, Read 37296, Lenses 4408, Compare 29163, Blocks 147999, Canvas 78672, Write with its side panel 119645, Bookcase 18611, Snippets 16067, a snippet group 20794, a saved version 397293, a book's Outline 403691.
- right, laptop, Study: even, Blocks 26535, Write with its side panel 36; narrowest, Write 9376, Takes 24776, Read 37086, Lenses 4433, Compare 28724, Blocks 162742, Canvas 48677, Write with its side panel 113886, Bookcase 11308, Snippets 12164, a snippet group 9468, a saved version 300856, a book's Outline 333394.
- left, laptop, Terminal: narrowest, Compare 24383, and nothing else.
- right, large, Terminal: narrowest, Takes 46, Blocks 102848, Write with its side panel 77718, Bookcase 5543, a saved version 148785, a book's Outline 144661.

`aBooksModesStayInsideTheirPane`: both voices, each by Outline, List, Index, Book and Read at the narrowest and Book at the even split.

*Where a number may differ and why:* only the large case's window stands elsewhere when the pointer is parked in the menu bar (it reaches past it, so the pointer was over it in every earlier run); its line `[VX-1397 pointer]` says where. The three laptop cases stand where they stood.

**Found and left alone.** Nothing in the app's code but what C says of a ⌘Z that lands in the other note, which is a reading and hangs on the walk. The rows of `u1b-suites.txt` stand as they are, but for part 4's count of tests (777 `@Test`); its maker was not run again, because it would deal the two halves anew by the last runs' times.

#### The acceptance walk

##### The first half (the fixtures, steps 1 to 9, and the ★ steps again at the large size; 2026-12-25; walked by a fresh walker who changes nothing in the app)

**LIVE STATUS** (18:26): WALKED, 17:53 to 18:21. Every step of this half was driven at both sizes the brief asks for. *Step 9's second part DID NOT HOLD, and by the brief's own rule it counts against acceptance (F1). Step 7's title did not hold (F2). Changes of pane held still everywhere but once after a change of the window's size (F3).* Nothing was mended; no step was skipped; "pages" was not pressed.

At the launch: hash `d1e984888efc7eb1`; the library's folder is number **265908281**, read again after the quit and the same; **no second copy written**; **the seeded books did not come up** ("No books yet"); the wing is Home; Study, dark. The window opened at 1270 × 840 (229, 155). The large window was 1728 × 1084 (0, 33). The five files arrived as five Pool notes in one act ("Imported 5 notes to the Pool").

"Only the inks" below means: of the two panes' pixels, the two names' letters and each bar's back arrow changed ink in place (4308 px of the named note's header; 3173 px of the unnamed note's, 5438 px of the takes note's), and nothing else in either pane, in either header's shapes, or in either foot. The sidebar's own highlight moves to the other note's row in the Open list.

| Step | Laptop size | Large size |
|---|---|---|
| 1. The three clicks ★ | **HELD.** Each click: only the inks, the caret, and the block's grip under the pointer. Headers 141 pt before and after; both first lines and the other pane's caret as they were. Only the active note's caret blinks | **DID NOT HOLD for the first click in each pane after the window was made large** (F3: that page's words moved 17 pt, then 32 pt). Walked again with both pages settled: **HELD**, the inks and carets alone |
| 2. Write beside Write, six changes ★ | **HELD.** Six changes: headers 141 pt, first lines (A13 at 28 pt, B21 at 12 pt), both selections and all four parts' frames the same. Pages: nothing, but at the first change the right note's selection turned from blue to grey, and stayed grey when that pane was active again (F4). One ⌘Z in each pane took back that pane's own word, the other text untouched | **HELD**, the same numbers of ink; from the third change on, against the last time the same pane was active: `EQUAL: 0 of 7492608 pixels differ` three times, and once the sidebar alone. The left page's ground stepped by 1 of 255 once, at the first change, which no eye sees |
| 3. Takes, Read, Lenses, Compare, Blocks beside Write ★ | **HELD, all five.** Four changes each, each board wheeled into its page first: only the inks; both pages and feet `nothing`; the Write pane's selection and first line as left. *Blocks at the even split draws about 60 pt over the Write page, and its right edge is cut by the window:* as already recorded, and it held still like that | **HELD, all five**, the same; Blocks fits |
| 4. A waiting pane wheeled, then clicked | **HELD.** Wheeled from B21 to B39 while the left note kept the keyboard; clicked: active, B39 still 18 pt below the edge; the inks and the caret alone | not asked |
| 5. A click on a word in the waiting pane ★ | **HELD.** On "desert" (B44): the caret inside the word, the letter landed there ("deszert"), one ⌘Z took it back; nothing moved | **HELD**, on "lamp" (B39) |
| 6. The checkbox | **HELD.** One click: `- [ ]` became `- [x]`, the pane active, its caret where it was; one ⌘Z took the tick back | not asked |
| 7. The title, the find field, a tag | **The title DID NOT HOLD (F2):** the pane wakes and the name opens, but the keyboard does not go into it. **The find field HELD:** the pane active, the keyboard in the field with its word "the" standing, the page's words still. **The tag HELD:** its words wake the pane and do nothing else | not asked |
| 8. The right press (still S6) | **HELD.** The pane active, the word under the press selected in the active blue, 42 rows in the menu, the same 42 as a right press at the same place with the pane already active. Esc closed it and changed nothing | not asked |
| 9. Find, and the VX-1472 step | **First part HELD:** "9 of 12", two steps to "11 of 12"; after a change of pane and back the bar, "lantern", the selected match and "11 of 12" as left; the count also stands while the pane waits. **Second part DID NOT HOLD (F1)** | not asked |
| Left as found | Home's Bookcase, the app quit by its own menu; the preferences equal to the export (1524 keys, 0 differ), the window's frame among them; the clipboard empty; the button up; the five notes IN the library, their words as imported | |

The button read "down" straight after 13 of 181 presses; each was released once at its own point and read up after. No system prompt, no crash, no notice about a different library, no What's New. No card was pressed.

**How the app is opened, in both halves (ruled by the stage holder, 2026-12-25; checked in the code by the orchestrator, and read again here).** With exactly this, and no other argument:

`open -n <the full path of clean-5>/Variorum.app --args -variorum.backup.secondDestination off`

*Why:* the Debug app's stored preferences name a second folder for backups, outside the test library's place, and a new library is copied there at once. With the argument this one process finds no second folder (`BackupDestination.swift` asks the preference for data, and a word is none), and nothing that is stored changes. Never an argument that begins `-VariorumReal`. *After the launch:* the newest entry of the preference `variorum.backup.log` (its second leg: `noDestination`, or `written`) says whether a second copy was written, and ONE line says it in the record: "no second copy written" or "a second copy was written". That folder is never opened, listed or cleared, and its path is written nowhere. If a copy was written all the same, the walk goes on and the closing line says so. A card or a line about a missing backup folder may show: press none, and Settings is not opened for it.

**What is ready**

- *The build:* `clean-5`, read again: the app `d1e984888efc7eb1`, the tests `df56cf6bd29d2f2d`, as the brief has them.
- *The comparison:* two pictures in, words out: how many pixels differ, in which rectangles, in points and in pixels, by zone (each pane's header, page and foot, and the sidebar), a rectangle the size of a caret and a selection's own highlight named as such; and for each header whether the drawn shapes stand in the same place when only their ink differs. Tried on pictures of its own at the walk's size, 0.3 to 0.5 s each: an equal pair (`EQUAL: 0 of 4267200 pixels differ`), one rectangle of 40 × 20 pixels changed (named to the pixel), a header in another ink with a caret beside it (`in the same place`), a header moved by 1.5 pt (`MOVED by (1.5, 0.0) pt`).
- *The numbers beside the pictures* come from the accessibility tree, read only: each header's height and its parts' frames, the paragraph at the top of each page and how far below the page's edge it stands, each selection, which element has the keyboard, the find field's words, the count, the rows of the Edit menu.
- *The fixtures:* five files for File ▸ Import…, all picked in one act, so they arrive as five notes in the Pool: `VX1397 walk A` (60 paragraphs, "A1 …" to "A60 …"), a note with NO name (60 paragraphs, "B1 …" to "B60 …"; its file's name is one space, which the import reads as no name), `VX1397 walk takes` (60 paragraphs, "T1 …"; twelve of them with one to three more takes: T2, T4, T7, T11, T15, T20, T26, T31, T37, T44, T52, T58), `VX1397 walk short` (three blocks), `VX1397 walk box` (a checkbox line, the tag `walk/box`, fourteen blocks). The word "lantern" stands twelve times in each long note, for Find.
- *The drivers:* every click in the ruled form, the button read straight after it and 0.3 s later; every act behind the walk kit's guard and at least 2.2 s after the last one; keys through `keys.sh`; no act unless the stage's claim says `vx-1397`. Their logic was tried against a pretend app, with nothing on the screen. *They are tried on the real one for the first time in the walk.* Copies are kept beside the pictures, in `scripts/` of the walk's ignored folder, for the second half.
- *The preferences:* an export, a comparison by key, and a restore that names what it leaves; tried on a preference file of the walk's own.

**How some steps are driven, where the brief leaves it open**

- *A change of pane that must keep the selections* (steps 2, 3 and 9) is a press on the empty middle of that pane's own bar, between its doors at the left and nothing at the right: a press on the page would move the caret there. Steps 1, 4, 5 and 6 press on the page itself.
- *The word typed and the selection* in step 2 are one: the word is typed, then selected from the keyboard, so the selection is known by its letters.
- *A tag in the note's header has no act of its own:* only its ✕ and the ＃ beside it do. So step 7 presses the tag's words and expects the pane to wake and nothing else.

**What cannot be driven as the brief is written**

- *The library came up WITHOUT the seeded books* (as expected before the launch). The app marks in its preferences, per kind of store and not per library, that it has seeded once, and those marks stand (`SampleLibrarySeeded`, `StarredGatheringSeeded`, `SampleLibraryWelcome`; the walk kit's README has the same fact). No step of this half needs the books. The second half's step 16 may: the tour drives its own landings.
- *The voice is not named for this half.* A fresh library opens in Study, and the stored appearance is dark: this half is walked so, and changes neither.

**Found**

*F1. Closing Find leaves the keyboard in the WAITING note, and a ⌘Z there uses up that note's undo without changing its words. Inside U1b's own work; by the brief's rule this build is worse here than the released app, and it counts against acceptance.*

- *Done, as step 9 is worded:* one word typed in each note ("oak " at the left, "elm " at the right), the right pane active, ⌘F, "lantern", Esc.
- *After Esc, before any key:* no caret blinks in either note. The header says the right note is active; the app names the LEFT note's page as the element with the keyboard, and Edit ▸ Undo is offered.
- *The two letters:* they landed in neither note.
- *⌘Z:* neither text changed. Edit ▸ Undo turned from black to grey: a step was spent, and it was the left note's.
- *Then the left note made active, and one ⌘Z there:* nothing. "oak " could no longer be taken back. *The right note kept its own step:* made active, one ⌘Z took "elm " back.
- *When the waiting note had an older step under its word* (the first run: a deleted "k"): after the same ⌘Z, the next ⌘Z in that note did not take "oak " back but put the older "k" back, four letters off its place: "A19 there was a saddle" became "A19 there wkas a saddle". A letter in the wrong word, in a note she was not in. Taken out by hand.
- *Walked four times, the same each time:* Esc in the right pane, twice (once with the undo stacks empty but for the two words); Esc in the LEFT pane with the right one waiting (the right note's "ash " could then not be taken back); and Find's own Done button (the letters landed nowhere; ⌘Z not pressed there).
- *With one pane alone it is right:* after Esc the caret is in the page, the letters land there, ⌘Z takes them back.

*F2. A press on a note's name opens the name but does not put the keyboard in it. NOT only in a split, so perhaps outside U1b; whether the released app does it is not known from this walk.*

- *In the waiting pane* (twice) *and in the active right pane* (three times, once on the unnamed note's day): the pane is the active one, the name becomes a field with its line under it, and the keyboard stays in, or goes to, the LEFT note's page. A letter lands nowhere. Esc does not close the field. A second click, into the open field, puts the keyboard there; then Esc closes it and the name is as it was.
- *In the left pane, already active:* the keyboard stays in its own page, and the letter landed IN THE NOTE'S TEXT ("there was ak saddle").
- *With one pane alone:* the same, the letter in the note's text.
- *What the split adds:* in that state one ⌘Z spent the waiting note's step, as in F1.
- Once, with the name already open, a press from the waiting state did put the keyboard in it.

*F3. After the window changes size, each pane's page moves once, at that pane's next waking. Inside "it holds still"; whether it is U1b's own work is for a trace.*

- *Seen first* at the large size's step 1: the first click in each note moved that page's words down, 17 pt at the right and 32 pt at the left (about a row); so a click aimed at a word by the app's own geometry fell on another line.
- *Then driven on purpose,* with presses on the panes' bars alone, both pages settled before each change of size: large to laptop, the left page moved 24 pt and the right 16 pt, each when its pane was next made active; laptop to large, 32 pt and 28.5 pt. A second waking moved nothing. The pane that was active during the change of size moved too, at its next waking.
- In four of the six movements the app's own numbers for the first line did not change while the drawn words did: the page was drawn out of step with them until the pane woke.
- The size was set in one step through the accessibility tree, not by dragging an edge. *The second half's step 11 drags it and should look for this.*

*F4. After a press on a pane's bar, the woken pane's selection stays grey. Inside U1b, small.* The keyboard is in the page (a letter typed replaced the selected word, ⌘Z brought it back, and then the selection was blue), but until something is typed the selection keeps the waiting pane's grey. A caret without a selection blinks as it should. A press on the page itself is right.

*Outside U1b's work, seen and left alone.* (a) Blocks wider than an even laptop pane: known. (b) The new-note button's "in Home" beside the sidebar's top slides without stop at the sidebar's stored width; it is the one thing in the window that moves at rest, and it is why whole-window comparisons differ by about 800 pixels there. (c) A note left by asking for another in its pane, and asked for again, came back 16 pt off its place once, and to the point another time. (d) Edit ▸ Undo is grey for a note that has been away from its pane.

*For the second half's walker.* The folder's number is 265908281. The five notes are in the Pool; the Open list starts empty, because the preferences are back as they were. The Open list's keys work as ⌘⇧ and the row's number; View ▸ Open Beside brings the note opened last. The menu's rows for the open notes are not readable without opening it. The scripts in the ignored folder are as they were at the end of this half; `t9.py`'s `strike` takes a word out by hand.

##### The second half (steps 11, 13, 14, 10, 15, 16, then 17, and the two composite pictures; 2026-12-25; walked by a second fresh walker who changes nothing in the app)

**LIVE STATUS** (19:14): WALKED, 18:42 to 19:09, in one opening of the app; "pages" pressed once, at 19:07:10. All steps walked but one part: step 10's standing offer (its reason is below). Everything put back and compared. This half gives no verdict on the batch; what did not hold is in the rows and under "Found". Nothing in the app was changed. Next, not this walker's: the mending of the batch, and a trace for F3 and F5.

| Step | What was done, and what the app did |
|---|---|
| 11. The edge and the divider, dragged | **DID NOT HOLD (F3, F5, F6).** Write beside Write, the window's right edge out by 200 pt and back, then the divider far right, far left and even. After each drag of this run the pages moved at the next change of pane, and after some of them once more at the one after, by 16 to 66 pt; once a page stood at its end, nearly empty. The whole run was made twice from the same start: every number the same. *Beside other surfaces:* Takes and the Library never moved, on either side; the Write page at the left of them never moved either; the Write page at the right of them moved 32 and 24 pt (Takes at the left) and 16 pt (the Library at the left). **Typing and undo afterwards HELD:** "oak " and "elm ", each after a click in its own page, landed there, and one ⌘Z took each back; the other note never changed |
| 11. What each pane draws, and where it stops | Even panes: nothing crosses but Takes' marks at the blocks' ends, 16 pt over the pane's edge (known). A pane at its narrowest, 156 pt: Write, Takes and a note's header are drawn wider than the pane and centred on it, so they run 47 to 51 pt over BOTH its edges, onto the sidebar or the note beside it (F9) |
| 11. The note already showing, asked for again | **HELD.** Open Beside from its row: *"“2026-12-25” is already open in the other pane — a split never shows one note twice. To see one note side by side, use Lenses or Compare."* That pane became the active one; the split, the divider, both notes and both texts as before |
| 13. The far jump in Compare | **HELD.** The board's scroller dragged by the pointer at the first try, to T34 of 60; two changes of pane and back: 0 pixels differ, each time and the last against the first, and the rows stand where they stood. The same after the wheel, twice (T13, T33). The scroller's own value falls a little at each change (0.6104 to 0.6070) while nothing moves |
| 14. The grip in the waiting pane | **HELD.** Pressed on A12's grip in the waiting pane, held, moved: at the press that pane became active; with the pointer moved, a line stood where the block would drop, 463 pt wide between two blocks; nothing else on the page changed, and the block itself is not drawn lifting. Moved home and let go: both texts the same. One letter then landed in that note, at the caret it had kept in A12; ⌫ took it out. The same press with the pane already active: the same line, the same place, the same letter |
| 10. A receipt | **HELD, with a remark (F8).** A click in the unnamed note at the right, ⌘S, a name, ⏎: the right pane's bar said *Committed “walkname” …*, the left bar did not change by a pixel. Gone within eleven seconds, both bars as before. **The standing offer: NOT WALKED**, because only the door for AI clients raises one |
| 15. The sign | Eight strips, Terminal and Study, light and dark: `sign.png`. S5 and S7, with the first half's S6: `others.png`. What they show is below (F7) |
| 16. The tour's ring | **HELD.** Step 8 of 13 at Read's `edit · read` in the right pane. To the left pane: the card and the ring go to the left pane's switch. Straight back: the card is where it was, to the half point, the ring round the switch, and no pixel differs in either pane. Once more, quickly: the same. Ended by its own "End tour". My driver looked for the first card after 1.5 s, before it had come; the tour was not started a second time |
| Left as found, before 17 | The short, the takes and the unnamed note to the Trash; the voice, the appearance and the window's frame as they were |
| 17. "pages", one press | **HELD: back to idle.** Study, dark; `VX1397 walk box` at the left, the long note at the right, active, in Read. *At rest:* 0, 1, 0, 0, 1 % of a core. *The twenty seconds after the press:* 0 in eighteen readings, 0.9 % in two. The press's own work falls before the first reading. One page turned, eight seconds: 0, once 1 %. Back, and Write: 0, once 0.9 %. The reader does see work: 3 to 11 % a second when the page is wheeled and panes and modes are changed. The pane in "pages" is drawn wider than itself (F9) |
| Left as found | The last two notes to the Trash; the app quit by its own menu from Home's Bookcase, 19:09:21; 1524 preference keys then and now, 0 differ, read twice; the clipboard empty; the button up; the pointer at 900, 8. No crash, no system prompt, no question on the screen; no card pressed; no second copy of the library written |

**Found** (numbered on from the first half)

*F3 again, with the pointer. Inside "it holds still".* Write beside Write; both pages settled before each drag; the presses are on the panes' bars alone. "Own" says how much of it the app's own number for the first line moved too.

| After this drag | A press on the left's bar | Then on the right's | Then the left's again |
|---|---|---|---|
| the edge, 1270 to 1470 | left 16 pt down (own 0) · right 32 down (own 16) | still | still |
| the edge, 1470 to 1270 | left 24 down (own 24) · right 24 down (own 8) | still | still |
| the divider far right (right pane 260 pt) | left 16 down (own 0) · right 54 down (own 54) | the right page on OTHER WORDS: B14 at the top, then B19 | still |
| the divider far left | right: from its END to B19 (F5) | right 16 down (own 0) | still |
| the divider even | (the left was active already) nothing on the screen; own number of the right +8 | left 16 down (own 0) · right 24 down (own 0) | still |

- It is a change of pane that moves a page, not time: left alone for five and six seconds, no page moved.
- It does not follow every drag: of two more, the divider's gave 16 pt at the right at the first real change of pane, the edge's nothing.

*F5. New. After the divider is dragged from far right to far left, the right page stands at the note's END: its last two to five blocks at the top and nothing under them. Inside "it holds still"; the worst of what this half saw.* Three times of three in the same order of acts (both pages scrolled down some, the edge out and back, the divider far right, then far left, three changes of pane after each). It stays so for as long as nothing is pressed (six seconds watched). The next change of pane brings back words near the old place, not the old place. In three other, shorter orders of the same divider drags it did not come. Nothing in the texts changed. Not traced. Pictures: `s11-far.png`, `s11-end.png`.

*F6. New. Taking hold of the divider, or of the window's right edge, can change the active pane.* The strip that takes the pointer covers the line and some points on both sides. A press half a point inside the WAITING pane made that pane active, each time (eight of eight, seen in the Open list and the bars); on the line itself, or on the active pane's side, nothing changed. A press on the window's right edge, one point inside it, made a waiting right pane active, six of six. So resizing moves the keyboard to the other note, by which side of the line the pointer happened to touch; and it is why the drags above are not all drags with the same pane active. Whether the released app does it is not known.

*F7. New, for her look. The sign, in words.*

- *A named note active beside the unnamed one waiting:* the active pane is found at once, in all four looks: its name in full ink (12.6 to 15.4 to 1 against the ground).
- *The unnamed note active beside a named one waiting:* the active pane is NOT found by the names. An active note's day and a waiting note's name are the same ink, to the digit (3.1, 5.5, 3.7 and 5.3 to 1 in Terminal light, Terminal dark, Study light, Study dark). What still tells: the bottom bar's words, the sidebar's Open list, and the back arrow when it has somewhere to go.
- *Does the unnamed note's day still read while waiting?* Yes, but it is faint: 2.0, 2.8, 2.2 and 3.0 to 1 in the same order.
- *S5, the Library waiting beside a note:* the Library's header does not mute. "Home" stands in full ink and the "All" and "List" buttons in full colour, beside the active note's muted day: the waiting side looks like the active one.
- *S7, Compare at its narrowest:* the note beside it keeps its page, header and bar whole. In Compare's strip the note's name is one letter, "V"; the three switches are tall pills with two or three letters to a line; two rows of cards cut to a few letters ("VX1…", "m…"); then T1 set two or three letters to a line. Nothing there can be read or used.

*F8. A receipt goes with the active pane.* The commit was made in the right note; the left pane made active while the sentence stood, and the sentence left the right bar and stood in the LEFT one, under a note that was not committed. By the step's words (only the active pane's bar says it) this is right; it reads as if the left note had been saved. Hers or the architect's to judge.

*F9. Surfaces wider than their pane: VX-328's class, not U1b's. What stands where at 156 pt.*

- *Write:* the page is 257 pt wide in a pane of 156. At the left it covers 50 pt of the sidebar, the shortcuts and the ✕ of the Open list among them, and the ends of its lines are cut; at the right it covers 50 pt of the page beside it and runs past the window's edge.
- *Takes:* the same by 47 pt, and the "wash" switch is an empty pill, about 100 pt tall.
- *The Library* stays inside its pane but has room for nothing: no word "Library" in its header, the switches cut, and each row only a time, with no name.
- *"pages" in an even pane* (step 17): the pane begins 27 pt left of the divider, over the note beside it, and its last line, "pages 1–2 of ~4", ends 15 pt past the window's edge.
- *Compare at its narrowest* did not push the bar of the pane beside it below the window at this size.

*Outside U1b's work, seen and left alone.* (a) The tour's card lets a press through: a press on the card's title opened the book under it. (b) "in Home" beside the new-note button still slides without stop. (c) Over the five drags a page comes to stand some blocks earlier than it was (A13 to A9, B21 to B18).

*What this half did to the method.* The first wheel run of step 13 went the wrong way, to the board's top, and was made again. The walker's own guard stopped once, naming two running apps: it had counted its own second search; one app ran, throughout. The button read "down" straight after 8 of some 260 presses and drags; each was released once at its own point and read up after. The tour put its own book, "The Prince", back into this library, where it stays.

**What was ready before the start**

- *The launch* asks for five things and opens nothing if one is missing: the start message, the claim under `vx-1397`, the library's folder in its place with the number 265908281, no Variorum running, and the app's hash `d1e984888efc7eb1`. Then it exports the preferences, opens the app with the ruled line and its one argument, and keeps the app's process id for step 17's rule. Each refusal was tried on stand-ins.
- *The drags of step 11:* the window's right edge and the divider, by the pointer, each led there in small steps and ending `… w:400 du:<end>`, the button read after. After each drag: both pages before and after each pane is next made active, and once more at the following change.
- *How far a page's words moved* is read from two pictures, in points, in light and in dark, with the app's own first lines beside it. It was tried on pages of its own moved by known amounts, down to half a point, and on the first half's pictures: it gives the first half's F3 numbers again (24 and 16 pt; 32 and 28.5 pt).
- *Steps 13, 14, 10, 15, 16 and 17* have a driver each, and the first half's hands drive them. Step 17's press has a marker written before it, so it cannot be made twice; the rule for an app that does not come back was tried on a stand-in process.
- *The composites, the preferences* (export, comparison, restore) *and the order of acts*, with step 17 begun by the 35th minute; from the 30th minute the drivers refuse to begin a step of 11 to 16.
- All of it ran against a pretend app. *On the real one it runs for the first time in the walk.*

**What cannot be driven quite as the brief is written**

- *Step 10, the standing offer:* only the door for AI clients raises one (`StatusCenter.stand` has one caller, `MCPDoor`). It will be "not walked", for that reason.
- *Step 13:* the scroller hides at rest. One small turn of the wheel over it brings it up, then the pointer drags it. If the pointer cannot take it in two tries, its value is set through the accessibility tree, and the row says so.
- *Step 14:* a grip is there only while the pointer stands over its block. So the pointer rests on the block first, and the press comes after.
- *Step 15:* while Settings is the front window, the app does not draw the main window's panes as the active and the waiting one. So Settings is set aside, below the headers, and a pane's bar in the main window is pressed before each picture.
- *Step 16:* Read's switch is the ring of the tour's EIGHTH step. The road there goes through the walk's short note: a click in its third block, a new take, Takes, Read. The tour also puts the active pane on the Bookcase and puts its own book, "The Prince", back into the library, where it stays afterwards. No picture is taken while the Bookcase and its cards show.
- *Step 17:* the app is never quite at rest, because the words beside the new-note button slide without stop. So "idle" is read against its use in the seconds before the press: 10 points above that at most, or 15 % of a core if that is more, for the last three of the twenty readings. "Go back" is driven as one page back, then Write.

## THE ARCHITECT'S RULING on Batch 0's proposal (2026-12-24 — the gate closes; build shape B)

**Ruled: shape B, for the split, in the key window.** Each pane keeps the surface it holds; what moves when she changes panes is which one is live. Batch 0 is ACCEPTED: its pins state the wanted behaviour, its trace was confirmed by its own run except where it says otherwise, and it answered the objection on the record property by property.

**The demonstrated need** (the objection asked for one; this is it, and it rests on no time):

1. **The modes.** Her third complaint ("you can't have anything but write open but that's not clear") and the requirement she approved (a mode that works side by side looks the same when its pane is not the active one). Under the mount rule that is a read-only double per mode, written and kept in step for good: Takes has one today and it matches neither the board's page nor its column. That is a bespoke subsystem where the model wants a traversal (OverallModel §9). Under shape B every mode waits as itself.
2. **Text undo.** It is in the done line, and the mount rule cannot deliver it: the steps live in the editor that is destroyed, and keeping them past it is the crash VX-656 fixed. Measured: "back in A, ⌘Z had nothing to undo" on today's code, green with both panes mounted.
3. **Find, the side panel, and four modes' pages.** Find comes back only on return under the mount rule; a side panel closes; Read, Lenses, Compare and Blocks come back at the top of the note. All of it is one cause, a surface rebuilt.
4. **Measured, not argued:** with both panes mounted and nothing else changed (P-1), seven pins of seven are green at both sizes.

*Said plainly, against the ruling:* the first visible line is NOT part of the need — the mount rule could hold it, with a hand-over and a held outgoing view. If the done line asked only for the header, the place and the selection, and Write were the only mode wanted side by side, shape A would be enough and would be the ruling, because it leaves the liveness machinery alone.

**P3 (only the focused unit is a live editor; everything else is lightweight read-only text): KEPT, on two pinned conditions.** The reading: a waiting pane's editor is not live — it takes no edit by any road — and it is read-only text drawn by the same kind of view the read tier already uses (the read tier is itself a text view). What P3 protects is cost, and a waiting surface keeps its viewport's layout where the read tier lays its whole note out again on every switch. The conditions: (i) exactly one surface in the app accepts edits, and a waiting one refuses every road (keys, drops, Find's replace, routed acts), pinned; (ii) nothing a waiting pane does grows with its note, and typing in the active pane does not slow with the waiting note's length, MEASURED on a quiet machine before U1b closes. If (ii) fails, the build stops and this ruling reopens. The author is told this reading as a decision made for her; the invariant is hers, and if she reads it otherwise it is her call.

**Conditions of the build (binding on every batch):**

- **(a) One source of liveness.** `PaneMount.kind` is the one verdict and gains `.waiting`; a pane's verdict is delivered to its subtree once; nothing below re-derives it. `PaneTextAuthority` gains its held state ON the authority. No second liveness mechanism beside either. The existing pins — `PaneMountTests`, `PaneMountWindowTests`, `PaneSplitDoorTests.aSplitWindowMountsExactlyOneDetailAndOneCommandHandler` — pass UNEDITED: zero edits to an existing pin is the parity proof. A pin that must change is brought to the architect first, with the reason.
- **(b) The 13f precondition comes FIRST.** The structural flight's latch moves to the per-note object before any surface waits mounted: U1a's first commit, with its pin.
- **(c) Windows stay exactly as they are in this run** (a window that is not key shows the read tier), pinned as a characterization. The windows half of the fault (finding F-5) goes to the author as a scope call.
- **(d) Free tiling is not foreclosed:** nothing knows left, right, or two.
- **(e) The editor seam's fences:** `BlockRangeIndex`, `EditorEditRouting`, crystallization and `EditorDocument` are not touched. Every reviewer of this run reads `notes/TEXTKIT2_NOTES.md` in full first.
- **(f) Going into waiting lands her pending typing** and turns an open tail into its block, exactly as leaving does today. A pane that waits still SHOWS its note, so no leaving-savepoint is written by a change of pane (the occasion is "the note stops being shown anywhere", unchanged).
- **(g) A note that changes under a waiting pane** (an AI client, sync, another window) reaches it by the road an outside write has today. No new road.

**Ruled PROVISIONAL at this gate** (built as the most defensible reading of what is already settled; shown to her on the Debug app; logged in `notes/QUESTIONS.md` at the merge):

- **P-1397-1, the active pane's sign:** contrast. The waiting pane's header is drawn in the muted ink; the active one in full ink. No size changes and no border. (Requirement Q-3; the voices' existing tokens, no new colour.)
- **P-1397-2, a click on a word in the waiting pane** makes that pane active and puts the caret where she clicked. It is what the 13f gate described ("focuses-and-seeds-the-caret") and what the shell then dropped (`RootView.swift:1660`, measured: "clicked offset 4504 · now caret {0, 0}").
- **P-1397-3, the waiting pane's column:** in a split it is Write's own, because the surface is never swapped (requirement Q-1). QUESTIONS #117's other half — the note window's read face, and a window that is not key — stays open and goes with F-5.

**The units, as ruled:**

| Unit | What | Evidence |
|---|---|---|
| **U1a** | The plumbing, nothing visible: the latch per note (first); registration, the keyboard and the global slots follow the pane's liveness verdict instead of mounting. | Every existing pin unedited; the three invariants pinned (a surface is never rebuilt by a change of pane; a waiting surface takes no edit; the latch is per note), exercised with both panes mounted through a test seam; windows characterized. |
| **U1b** | Write waits: the split's other pane keeps its `PostDetailView`; the header is the same in both panes; P-1397-1 and -2. | Batch 0's seven pins green, revert-verified; the keyboard-follows pin; the typing-cost measurement in a quiet window; the orchestrator's walk at both widths. |
| **U2** | The boards wait as themselves; `ReadTakesView` and the name line are retired. | `SplitModeStabilityTests` green, the waiting-pane pin above all; a walk through every mode pair; her look. |
| **U3** | Nothing a pane holds draws outside it (the clip, laid from the leading edge), and what a surface does below its floor, as she answers. | `SplitPaneOverdrawTests` and `SplitBookTests` green; the walk in both voices with the divider dragged. |

U1 and U2 are the run's two phase-sized units; U3 is small. Windows would be a third phase-sized unit, so they are not in this run without the author's word (the sizing guidance).

**The second stage window** (the corrected mode pins, the new waiting-pane pin and a book's modes, on today's code and on P-1) is run by the orchestrator itself from the products already set aside — an environment act, no code — so batch 0 closes here and its implementer is released. Its results are recorded below against the predictions pushed before the run (`vx-1397-orchestrator-look.md`, section 6). If a mounted board does not hold still on P-1, U2 is re-sized before its brief is written.

**The objection on the record** (do not build a second mounted editor without a demonstrated need): ANSWERED here by the measured table and by part D, section 1. It is closed only by the reader who raised it or by a fresh reader; the wave's independent product read of this effort is asked to check this ruling against it.

**Findings and where each goes:**

| Finding | Goes to |
|---|---|
| F-1, a book's live note loses its selection and undo when its pane waits (read, to be measured in the second window) | decided at U2's brief, on the measurement |
| F-2, a book's modes overflow a narrow pane | U3 |
| F-3, Read, Lenses, Compare and Blocks forget their page whenever they are mounted again | in a split, cured by shape B if the second window confirms it; a mode switch inside one pane is a ticket |
| F-4, opening a side panel moves the page she is reading by about three lines (measured, not traced) | a ticket; told to the author as the answer on requirement Q-7 |
| F-5, another window or the quick note taking the keyboard takes the first window's note down (72 pt of header, the page to the top; the quick note itself read, not measured) | the author's scope call; a ticket either way |

## THE ARCHITECT'S RULING on what stands over a waiting page (2026-12-24; the table is at the end of batch U1a's record, 33 rows, read from the code)

The table is ACCEPTED, and it answers the fork U1b's brief reserved, so U1b's implementer does not return for it. Its four facts carry the ruling: every panel with a field that writes to the note is a window sheet or a popover, never part of a pane's layout; a left press anywhere in a waiting pane makes it the active one before the press does anything else; no key changes panes; and only what takes height or width moves the page by closing.

- **Rows 1 to 13 (what is in the pane's layout): STAYS**, shown and taking nothing, as the batch already has it — the side panel and its five occupants, Read's index, Blocks' panel, History & Lineage, both find bars, the picked-blocks banner. Closing any of them would move the page (requirement Q-1).
- **Rows 14 to 23 (fields in place, the overlay, popovers, menus): END AS THEY END TODAY** when her press goes elsewhere. The title and the commit name file by their own leave rules; an unsent filter or URL stays in its field.
- **Rows 24 to 28 (sheets and dialogs on the window): the close U1a made is KEPT**, as a belt: she cannot press in the other pane while one is up, so only the app itself could leave one standing.
- **Row 29, a right press in a waiting pane: it makes that pane the active one first, as a left press does** (P-1397-5, PROVISIONAL; the same reading as P-1397-2, and shown to her with it). Today a right press does not wake the pane, and every menu but Write's page's acts on the note she left.
- **Row 30, a block dropped on a waiting Compare board: a GAP in U1a against the ruling's P3 condition (i)** — a waiting surface takes no edit by any road, and only Write's drops were shut. It is reachable only with the flag on, which no build ships before U1b. It is U1b's FIRST item, with its pin red without the fix, and a sweep of every board's drop targets for the same shape. U1a's record carries it as a known remainder.
- **Row 31, the quiet receipt line: only the active pane's bar speaks.** A receipt is the app's sentence about one act; said under a note nothing happened to, it is false.
- **Row 32, the tour's rings: a waiting pane's controls do not light.**
- **Row 10, two of Write's find bars and the system's one set of search words:** MEASURED in U1b before anything is built for it. If each pane's bar can keep its own words, it does; if they cannot be kept apart, it goes to the author.
- **Row 33, a drag out of one pane into the note beside it: the author's.** It is refused today and stays refused in this run (a waiting page takes no drop). Allowing it means the drop itself wakes the pane it lands in; it is asked of her as a question that nothing waits on.
- **Comments, or a take panel, standing beside the page while she works in the other note** would be a new surface, not a ruling about this one. The open ticket VX-986 (comments in a side pane that keeps the text visible) is where it lives; the author is told that the split makes it more useful.

## THE ARCHITECT'S RULING at batch V1435's gate (2026-12-24, 17:00 — PROVISIONAL on the stage turn: it stands if the running shell agrees with the mechanism, and reopens if it does not)

The gate is brought early, by the architect's choice: the mechanism is read, worked out on paper and measured in an off-screen program of the same nesting; it agrees with every try on the released code and with a kept screenshot to the half point; and the stage turn that measures it in the shell is an hour off. So the fix is built during the wait, the products of today's code are set aside first, and ONE turn shows the pins red on today's code and green on the fix. The order the guard asks for is kept by the evidence: red on the old products, then green on the new.

- **The fix: number 2, as recommended.** `SideColumn`'s width is decided inside the row's own layout from the width the row is OFFERED; nothing is stored and read back while drawing; `SideColumnLayout.width` (the pure rule) is untouched; the stored width stays for the drag alone. It removes the cause, a part sized from the measured width of the row that holds it, for every host of the column at once. **Number 3 is not taken:** it leaves the feedback in place and only keeps the row from growing, one host at a time.
- **What it changes that she can see,** accepted with it: where a row is too wide for its room, the column is narrower than today and never wider (one note in pages at 700: a contents column of about 251 where it has 340). Where a row fits, nothing changes.
- **Conditions.** Every existing pin passes UNEDITED (the draft's table, item 6, read and not run: it is run in this batch's gate list). The drag road behaves as today and its pins hold. No other file's layout changes. Blocks' own copy of the width rule (`BlocksWorkbenchView`) is NOT touched here: it rests, and it is U3's (it feeds the overflow).
- **The pins: as drafted** — `SideColumnRestsTests` and `PagedReadBesideANoteTests`, with the DEBUG-only listener `SeamGeometry.onLine` (accepted: it sits inside `#if DEBUG`, is nil outside a pin and changes no behaviour); U1a's in-split pages case comes back enabled, with the flag off and on.
- **A book's Read ▸ Pages beside a note** (on paper the same loop once its navigator is dragged wider): covered by the same fix; MEASURED in the turn. If it is red on today's code, VX-1435 names both surfaces and the author is told.
- **The turn, as one claim in two legs:** (1) today's products, the two suites, EXPECTS A FREEZE, red by name; (2) the fix's products: the two suites and U1a's re-enabled case green, plus every suite whose code names `SideColumn`, its hosts' views or the files changed, and `TutorialWalkTests.swift`'s eleven types.

## THE ARCHITECT'S RULING on batch U1b's first report (2026-12-25, 00:01 — before any run; by the third orchestrator)

*Ruled on reading: the batch record whole, the batch's product diff (22 files, about 250 changed lines), the existing pin that cannot stay and its replacement, and the typing test of the measuring suite. Nothing has run. No fenced file is touched, no existing test file is edited, and neither `MCPNoteIndicator` nor `MCPSharedIcon` is in the diff.*

1. **The one existing pin that cannot stay** (`ShellLandingMountTests.aRemountAfterAFocusRoundTripLandsAtTheRememberedCaret`): **it is replaced, on two conditions, in this order.** Its claim stands (a surface made again is not a navigation); its road is the one the build ruling removed (a change of pane no longer unmounts a note's detail in the key window). (i) The replacement, `SplitWaitingPlaceTests.aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock`, is green on the clean products. (ii) The replacement is shown red on the mechanism the old pin guarded: **a ninth revert, `park-unspent`** (the landing's spend taken out where a note's detail appears), must turn it red. Only then is the old test deleted, and that deletion is the one edit to an existing test file this batch makes (condition (a) of the build ruling, the reason as above). The other choice, the old pin kept with the flag forced off in its rig, is not taken: it would pin a state the app cannot reach. Until then the old pin stays unedited and is the one predicted red of the clean run, by name and by its message.
2. **No name-line pin changes:** accepted as reported; the run reads it.
3. **The name line over a list or a book beside the active pane is gone: ACCEPTED as built.** The brief's "unchanged in this batch" is read as their surfaces. The line appearing and leaving above them at every change of pane was itself a change of height (requirement Q-1, the done line's first property), and one rule draws it (a split's pane that mounts no surface of its own), so nothing knows what kind of page a pane holds (condition (d)). What she can see: such a pane no longer wears "… — click to edit"; its bar's ink says that it waits. Told to her with the sign.
4. **The unnamed note's ink: (a) as built, PROVISIONAL** (a detail of P-1397-1), on one condition read at the walk: the day still reads in the waiting pane in both voices, light and dark. If it does not, (b). (c) is not taken: it would change every untitled note's look everywhere, outside this run.
5. **A press delivers the verdict before the event goes on** (`window.layoutIfNeeded()` inside the monitor): **ACCEPTED**, with what the runs and the walk must show: `whatAChangeOfPaneLaysOut` reads no paragraph laid out again in either pane (the forced pass is the hosting view's update and nothing more), and a right press both wakes the pane and opens the menu of the note under it. It is one pass per change of pane, never per press in the active pane (the monitor stands only on a pane that is not live). The cold reviewer is pointed at it: a layout forced inside the dispatch of an event.
6. **A checkbox in a waiting Write page ticks on the click that wakes it: ACCEPTED** under P-1397-2 as ruled ("does only what that click does there"). The pane is the live one before the click acts, so condition (i) holds. It is a write made by the first click in a pane she was not in, so it is shown to her with P-1397-2; the walk confirms that one ⌘Z in that pane takes it back.
7. **Write's right-click guard stays: ACCEPTED** (the table's proposal that it go is withdrawn): a menu asked for without a press still meets a waiting page, and U1a's pin holds it unedited.
8. **Rows 30, 31 and 32, the two guards of item 5a and the sweep of drop targets: accepted as recorded.** One look for the walk: a standing offer while the active pane hosts no receipt line.
9. **The two comments now untrue** in `PaneVerdictTests` and `PaneSplitTests`: corrected in place in the batch's second turn, in a commit of their own, shown comment-only by `Tools/comment-only` (its answer in the record), so the parity proof (no existing pin's code edited) stands.
10. **The suite list and the predictions: accepted as pushed** (292 types in six parts). They agree with batch 0's measured table and its second window: under `flip-off` the column pin is red at the large size only, and `aPaneComesBackInItsModeOnItsPage` is red for Read, Lenses, Compare and Blocks and green for Write and Takes. A green there is not a hollow pin.
11. **The measurement that reads the P3 condition (ii) is not yet enough, and gets two additions before the quiet window.** As built it reads the key, its display, and the MAIN thread's time for one key and the 1.5 s after it. (a) The cost a waiting note is most likely to add is not on the main thread: a read of its note again when the active note's save lands (the class VX-618 names for every observation). So the instrument also reads **the whole process's CPU time** over the same stretches, and a count of database reads where the DEBUG build already keeps one. (b) **The same suite runs on today's code as its control, straight after the run on the flip, in the same quiet window** (the `flip-off` app with the same tests): the read tier beside 120 and beside 1,200 blocks. A thing checked only against itself is not a reading.
    - **What stops the batch, written before the run.** On the flip: the middle of "whole" beside 1,200 blocks more than 15 % above the middle beside 120 blocks, in every one of the three rounds; judged on the main thread's time, and separately on the process's time net of the same stretch at rest. Either one stops the batch.
    - **What the control then decides.** If today's code shows the same growth by the same rule, the cost is today's and not the flip's: it is recorded against its ticket (VX-618's class, or a new one), told to the author, and the batch goes on at the architect's word. If today's code does not show it, the build ruling reopens. If the flip is under the line and today's code is over it, that is recorded as the flip's gain and nothing stops.
    - **What counts as a real difference between the flip and the control where nothing stops:** the same 15 % of the middle in every round, in the same direction; anything less is recorded as no difference.
12. **The second turn** (a fresh implementer; tests and comments only, no line of the app): the instrument's additions, the ninth revert, the two comments, and three products (`clean-2`, `flip-off-2`, `park-unspent`). Its brief is "Batch U1b, second turn" below the first brief. The old pin's deletion, and anything the runs bring, are a later turn's.
13. **The windows.** Parts 1, 3, 4, 5 and 6 and the eight reverts run from the products as set aside (their hashes are in the batch record). Part 2 runs from `clean-2` and then, for the cost suite alone, from `flip-off-2`; `park-unspent` runs with the reverts. `clean-2` holds the same app as `clean` (the second turn shows it by the linker's identity). The stage holder has granted a quiet stretch of 39 minutes at about 3:15 for parts 1, 2 (twice) and 3; parts 4, 5 and 6 fill gaps before or after it.

**Told to the author as calls made for her** (on her page with the three provisional answers; none holds the run): the name line gone from a list or a book beside the active pane; an unnamed note's day one step fainter while its pane waits; a checkbox ticked by the click that wakes its pane; a right press waking the pane (P-1397-5).

**Amended before any run (2026-12-25, 00:17), on the second turn's report** (`### Batch U1b`, "Second turn"; spot-checked from the repo: four commits, no line under the app's folder, the tree clean, the three products by their hashes).

- **Item 13: every part of the clean run runs from `clean-2`**, not from `clean`. `clean-2` (the app's code `1cc0db02b25d28df`, the tests `78ef4d9845c21be0`) is the tip's tree for everything under `App/`. The second turn found that its app is not byte for byte `clean`'s: the working folder had been rebuilt after the first turn's reverts; the sources are the same, and by the implementer's comparison five functions of 215,661 differ with addresses masked, in three view bodies. So one product serves the whole clean run, and its control (`flip-off-2`, `c7e61048b9e97a29` · `f28d11b80c23592e`) differs from it in one function. `clean` is read by no step any more. The eight first reverts run as built, each judged against its own named reds; `park-unspent` is `892fb83e3856cf64` · `143911a496300c94`.
- **Item 11, what "the same growth" means, tightened before the run.** The second turn expects, from reading the code and not from a measurement, that on BOTH apps the process's time grows with the note beside, perhaps past the line: each save has the other pane's whole note read again (VX-618's class). So the control clears the flip only when two things hold together: today's code is over the line by the same rule, AND the flip's reading beside 1,200 blocks is not more than 15 % above today's reading beside 1,200 blocks in every one of the three rounds (the process's time net of rest; and the main thread's time). If the flip is over the line and also above today's by that margin in every round, the flip has added a cost that grows with the note: the batch stays stopped and the build ruling reopens. If both are over the line and the flip is not above today's by that margin, the cost is today's: a ticket, the author told, and the batch goes on at the architect's word.
- **A limit of the instrument, named:** the tests' library is in memory and unencrypted, so a read costs less there than in her app. A growth read here is a floor, and the ticket says so.
- **Accepted from the turn:** the one premise it changed in the measuring suite (it asserts that what the pane beside holds could be read, so the suite runs on today's code); the extra printed number ("every thread, whole less rest"). No DEBUG counter counts these reads, so none is printed. **Left for the third turn or the closeout's comment pass:** the further comments it found untrue (the doc of `aDetailUnmountingUnderAFocusMigrationStillLandsItsText`; `ShellRouter`'s docs of `park` and `spendLanding`) and the replacement pin's failing message, which prints "nil" and not the caret it found. An existing test's name that says "mounts" stays: renaming an existing pin is an edit to it.

## THE ARCHITECT'S RULING on batch U1b's first runs (2026-12-25, 03:00; the readings are the look file's sections 22 and 23)

**Batch U1b is NOT accepted: five of its own pins are red on its own code** (part 1), and one reading in part 6 went the other way. Parts 3, 4 and 5 ran as predicted; batch 0's seven focus pins and the waiting-pane pin are green at both sizes. Nothing is fixed before it is traced: a third implementer turn traces each red first ("Batch U1b, third turn", below the second turn's brief). The nine reverts are not run: the fixes will change the app, and the reverts are rebuilt on the fixed tree.

- **The P3 condition (ii), read by the rule written before the run.** The key and its display do not slow beside a waiting note of any length. The main thread's whole for one key is under the line. The process's time net of rest is over the line in every round on the flip, and equally over it on today's code; the flip beside 1,200 blocks is not above today's by the margin in every round. **So by the rule the cost that grows with the note is today's and not the flip's, and the batch goes on.** It goes on VX-618 as a sighting with these numbers (each save has every other mounted note read again), with the instrument's limit said. **Beside the rule, and told to the author with it, because the invariant is hers:** in two rounds of three the flip costs about 10 ms more process time for one key and its save than today's read tier, beside a short note as beside a long one, so it is an added cost that does not grow with the note; and a change of pane costs the main thread less on the flip in every mode (139 to 179 ms against 168 to 659). The condition's first half as worded ("nothing a waiting pane does grows with its note") is met by neither app. If she reads P3 as forbidding either, it is her call and the build stops.
- **Row 10: the two find bars cannot be kept apart with Write's present bar**, which is AppKit's and reads the system's one set of search words. By the ruling on what stands over a waiting page it goes to the author, as a question that nothing waits on; PROVISIONALLY the Mac's own behaviour stands (one search word for both panes). What is this run's own to mend, in U2: a pane's count must not stand beside a field that no longer holds its words.
- **One press on a popover:** as predicted; nothing is built.
- **SwiftUI's five lines:** not reproduced by the instrument; nothing is built. The closeout says what was read.
- **The old pin's replacement:** condition (i) is met (green in part 1). Condition (ii), red under `park-unspent`, is read in the next window; the old test is deleted only after it.

## LIVE STATUS (the orchestrator's)

- 2026-12-23 kickoff: run ticket VX-1397 minted, members seated as sub-issues and moved to In Progress; branch and worktree made; the in-flight row is on main (`e5661b292`). Preflight read: the loaded canon, the wave's accepted lineup (this run's section and the rules for every tab), both tickets, the 13f split record's proposal and ruling, the resiliency protocol, the split's code (`PaneHost`, `PaneMount`, `RootView.paneDetail`), the board snapshot of 23:04.
- Next: B0's brief, the stage request, the implementer.
- 2026-12-23: also read `notes/TEXTKIT2_NOTES.md` in full and `notes/SurfaceContracts.md`'s section "The note". Finding for the closeout: `SurfaceContracts.md` holds no contract line for the split at all (two panes, the active pane's sign, what an inactive pane shows) — this run writes it. The stage holder queued one 15-minute look and three test windows. Batch 0's brief is written above. A base `build-for-testing` of the branch runs into `App/Variorum/DerivedData/vx1397`.
- 2026-12-23, late: the orchestrator's look at the Debug app is recorded in `vx-1397-orchestrator-look.md` (sections 1–4), with the results predicted before the run (section 5). Batch 0's instrument, pins, trace and proposal are written and compile; nothing has run. The implementer built two throwaway variants beyond the brief (P-1, both panes mounted; R-350, the Library's clip taken out), named in its record before starting and undone; the working tree was checked clean and no product file is in any commit. They are accepted as instruments: neither enters the PR. Noted for the gate: no pin yet says a WAITING pane shows its own mode's surface (requirement Q-5) — `SplitModeStabilityTests` asks only about the return; U2's pin plan owes it. The test window (three parts in one claim, 40 minutes) is queued with the stage holder behind two other efforts.
- 2026-12-24, 00:10: two notices taken in. Main moved to `6955d643c` (the 1.7 notes; no compiled code): merge it in before the merge request, and re-read the phase skill's "Reading a gate" then, since its whole-Mac rule changed (a whole run always takes the screen and goes in parts). And the wave added a rule after an incident in another tab: no debugger and no tool that raises a system prompt; it is in "Environment traps" above and goes to the implementer with its GO.
- 2026-12-24, about 01:00: batch 0's first window ran (three parts) and its record is filled; the build shape is RULED (the section above this one). One second window is queued with the stage holder (15 minutes, after her look at 1.7 and one other effort's turn); the orchestrator runs it itself. To the author: the ruling and its P3 reading, one question (what a surface too wide for its pane should do), and one scope call (windows and the quick note).
- 2026-12-24, 01:01 (from the clock): her question (what a surface too wide for its pane should do) and her scope call (windows and the quick note, VX-1401) are asked in the run's tab and on her one page of open questions; the wave coordinator is told. Work goes on without either. VX-1401 also carries the drags run's VX-1339 by agreement with that lead, who holds its two fixes until she answers. The drags run's walk (01:56 to 02:04, its branch at `4539799e3`, two windows, no drag) SAW the windows fault in the app: one click in the other window, and the first window's note was bare read text, its header and bottom bar gone, its mode row saying Takes; the mode row wears the key window's mode. Its captures are local to that run's worktree (`App/Variorum/DerivedData/vx1361-b1-screens/vx1339/`); its reading is "VX-1339's ROWS, READ" in its plan.
- 2026-12-24, 01:18 to 01:26: batch 0's second window, run by the orchestrator. Every result as predicted; a mounted board holds still in every mode; F-1 (a book's live note) measured. Batch 0 is closed.
- 2026-12-24, night: the stage holder's words taken in. The one Mac-only property under `Shared/` (approved for the per-note latch) puts the phone's suites on this run's MERGE gate, once, on the same tree as the whole-Mac run; batch windows need only the phone target to build. This is an editor-seam run for the review rules. `.gitignore` was also edited by another effort: whoever merges second keeps both lines. Main was merged in at `f36cc3cec` (`a5b970bd1` plus notes). For U1b's acceptance walk: the same three clicks a newcomer was given on main's build (the right note, the left note, the right note again, saying what changed) are run on this run's build as an after-check.
- 2026-12-24, 04:24: U1a's implementer ended its turn with the batch written and pushed and nothing run; builds are paused by the stage holder for another effort's timed tests. Spot-checked by the orchestrator: the tree is clean; no existing test file is edited (four test files added); the only change under `Shared/` is six lines in `AutosaveCoordinator.swift`; no fenced and no neighbour's file is touched; 42 files, +2499 −526 under `App/` since batch 0. The batch touches `EditorTextView`, `EditorView`, `EditorViewModel`, `EditorSurfaceController`, `PaneSurface` and `PaneTextAuthority`: the editor seam. NEXT: on "builds free", the clean build, then the stage window (about 32 minutes for 432 test types in three parts, the list `notes/plans/vx-1397/u1a-suites.txt`; about 18 more for the three reverts).
- 2026-12-24, 04:26: **the units amended, by the architect.** The ruling's table put "Write waits" in U1b and "the boards wait" in U2. The workspace's flag is not per mode, U1a moved every board's claims to the verdict, and the second window showed a mounted board holding still in every mode (12 of 12, twice). So the flip is one act: U1b turns it on for every mode and owes all nine of batch 0's pins; U2 is what the flip leaves (the ledger's row 5). The two are still the run's two phase-sized units. U1b's brief is drafted above; it is final when U1a's run is in. The results predicted for U1a's run are pushed (`vx-1397-orchestrator-look.md`, section 8).
- 2026-12-24, 07:05: 1.7 was released at 05:19 and the hold on merging app code is over ("The merge road" above). Batch 0's set-aside products are deleted (disk; that batch is closed). U1a: the clean products and the first revert (`v1`) are built and set aside; `v2` and `v3` wait for builds to be free again (a machine-wide pause from 07:45 to about 08:45, three builds at once outside it). The suite list is 431 types in three parts (17, 212, 202) after its mechanical check found two nested names. READY sent for the FIRST stage claim (the clean run, about 32 minutes); the second claim (the three reverts) is asked for when `v2` and `v3` exist. Still open with her, on her page since 01:01: the too-wide question and the VX-1401 scope call.
- 2026-12-24, 10:03: U1a's first stage window ran 08:34 to 09:03 (`vx-1397-orchestrator-look.md`, section 9): parts 2 and 3 green and in front; part 1 red by name (a new pin's own array read killed the host; a second new pin red). Both were traced to the pins with a measured mechanism and repaired (`00519f181`); their run is pending. The clean products with the repaired pins are set aside (09:57). Placed by the stage holder: part 1 again at about 11:05, quiet; the three reverts' builds when it names the place; then the reverts' quiet turn. Meanwhile the implementer wrote the table of what can stand over a note's page, and it is ruled (the section above): U1b's reserved fork is closed, and row 30 (a drop on a waiting Compare board) is U1b's first item.
- 2026-12-24, 11:23 to 11:57: a freeze of the RELEASED app, met by U1a's second attempt at part 1 and confirmed by hand by the orchestrator on a Debug build of the released 1.7 code — Read, then "read", then "pages" in a note beside a second note: 4 of 4 in a split, not with one note; typed words are kept; a short note freezes too. Ticket VX-1435 (Needs Lillian; where its fix goes is her call, asked on her page). The whole account: `vx-1397-orchestrator-look.md`, section 10. U1a's change to that view is cleared; its pages pin now proves its rule on the pages view alone, and the in-split case is disabled by name for VX-1435. All four products were rebuilt 11:38 to 11:44.
- 2026-12-24, 14:52: MACHINERY — every Claude tab of the wave stopped at a usage limit at about 12:10 and was woken at about 14:50 at the author's word, on another account. Checked from files after the wake: nothing of this run was running through the stop; the worktree was clean at `86e3e4603` and pushed; the four products (`vx1397-u1a-variants/clean`, `v1`, `v2`, `v3`) intact; the session scratchpad intact; the question commits on origin. LOST: only the stage turn placed for about 14:05 (part 1 again, then the three reverts), which never ran and is asked for again. The U1a implementer was idle at its READY; whether its session resumes after the account switch is found out at the GO, and the fallback is the orchestrator running the same commands (`Tools/hosted-run --targeted … -- Tools/active-host -- xcodebuild test-without-building -xctestrun …/vx1397-u1a-variants/<name>/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun … -only-testing:VariorumTests/<Type>`, the part's types from `notes/plans/vx-1397/u1a-suites.txt`). Also owed to the record from before the stop: the wave's rule that a question for her is asked in plain chat and in the wave's questions file, never in a dialog.
- 2026-12-24, 15:00: one more try on the released code, after the orchestrator's own reading of the code said the pane's width alone might cause VX-1435's freeze: one note in a window narrowed to 700 does NOT freeze, nor when "pages" is pressed again there. The reading was wrong; the freeze needs the split. (`vx-1397-orchestrator-look.md`, section 10, its last table.)
- 2026-12-24, 15:25: **her ruling R-1397-1** (Sitting records): VX-1435's fix is in this run, for 1.8. Placed by the architect as a batch of its own before the flip; its brief is above ("Batch V1435 brief"), and a fresh implementer reads from now. VX-1435 is a sub-issue of the run ticket. To keep one implementer live at a time, the orchestrator runs U1a's owed stage turn (about 16:20) itself from the set-aside products with U1a's own scripts, and writes its results into this record; U1a's implementer is resumed only if a red needs a repair. The other three questions to her stay open; none holds the run, and each goes ahead on the orchestrator's recommendation, PROVISIONAL (a surface too wide for its pane: cut and say so; windows and the quick note: not in this run; a drag across the divider: stays refused, to be ticketed).
- 2026-12-24, 16:16 to 16:36: U1a's last stage window, run by the orchestrator from the set-aside products: part 1 green and in front ("━ Test run with 271 tests in 39 suites passed after 458.626 seconds with 1 known issue."), the three reverts red by name with their deviations recorded. **U1a is ACCEPTED** (`vx-1397-orchestrator-look.md`, section 11). Its implementer is released; the set-aside products are no longer owed a turn and are deleted at the next tidy.
- 2026-12-24, 16:52: batch V1435 has a cause (the batch record: read, calculated, measured off screen) and is READY for one stage turn that EXPECTS A FREEZE; predictions are pushed (the look file, section 12). The gate follows it.
- 2026-12-24, 17:00: V1435's gate RULED early and provisionally (the section above): fix 2 (the side column's width from the width its row is OFFERED). The stage turn is placed for about 18:05 behind two other efforts; the implementer builds the fix during the wait, today's products set aside first, so the one turn shows red on today's code and green on the fix.
- 2026-12-24, 17:57 to 19:13: batch V1435's stage turns and the walk (the look file, sections 13 to 15): leg 1 confirmed the cause in the shell and hung the host in a pin's own clean-up; the pins were mended and ran to their close on today's code, every loop ended by the pin's own count, the five reds by name, a book's Read ▸ Pages beside a note shown to have the same fault; the twelve timed types green on the fix; the orchestrator's walk of the fix: no freeze in a note's pages in either pane, nor in a book's pages beside a note with its navigator remembered at 360.
- 2026-12-24, 20:41: THE ORCHESTRATOR HANDS OVER HERE, at a clean seam, to a successor session (the author's ruling for leads at their context limit; the wave coordinator starts it after a cold read of its kickoff). Nothing of this run is running; the tree is clean and pushed; the two legs still owed by V1435 are placed for about 22:20 and are the successor's first stage turn. The handoff: `notes/plans/fixes/vx-1397-orchestrator-handoff.md`.
- 2026-12-24, 21:10: **THE SECOND ORCHESTRATOR TOOK OVER** (a fresh session; its read-in, what it verified and its counts are in the handoff's last section). Verified from the repo and the Mac, not trusted: the tree clean and equal to origin at `64d669546`; no build, test, app or runner of this run alive; the stage not held by `vx-1397`; the fix's products in `vx1397-v1435-variants/new-2` with the recorded hashes (the app's code `a2b27c898da4a92c`, the tests `70a1a2412b7b5f1b`); the board's sub-issue listing of VX-1397: VX-328, VX-582, VX-1435, all In Progress. READY for legs 2b and 3 sent at 21:11; the stage holder placed them for about 22:05 (32 minutes), the GO to come with the claim line. The legs are typed from the runner's own head, whose labels are `new-2-rest` and `new-2-overdraw`. The stage holder's correction, for every brief from now: a hosted test run opens no library; it needs the stage because it shares the Debug app's preferences and the test host. U1b's brief now takes its builds line from V1435's brief. The stage holder was told that the whole-Mac gate is asked for by name when the ladder has closed, and that the next ask after the legs is the short look.
- 2026-12-24, 22:14: **batch V1435's legs 2b and 3 RAN** (21:40 to 22:09, one claim, renewed once at the stage holder's word; both closed "verdict: held the front"; the look file, section 16). Leg 2b as predicted, GREEN: `━ Test run with 978 tests in 162 suites passed after 1304.755 seconds with 4 known issues.` (968 executed, 0 failed; all 160 named types in the bundle; the batch's pins green by their own lines). Leg 3 as predicted, RED by name: `✘ Test run with 7 tests in 4 suites failed after 376.644 seconds with 6 issues.`, the same cases as on today's code. One thing went the other way and is not settled: nine counts of pixels drawn over the other pane are 87 to 191 higher than batch 0's, with every width and fault count the same; batch 0's run predates U1a's code, so a control run of the same two suites from `old-2` is asked of the stage holder, with the short look, as one turn. The batch is not accepted before both are read. Also in this commit, at the coordinating session's word: the run's record and handoff no longer name a session, and the handoff's two phrases that pointed at the planning side are reworded in place.
- 2026-12-24, 23:00: main is merged into the branch (`acee9f2e7`, 22:14; no file in common). **Batch U1b's implementer started at 22:19 and ended its turn at 22:59: BUILT and READY, nothing run** (its record is `### Batch U1b`; tip `4abf14185`). The orchestrator spot-checked the commits and the fences from the repo and has NOT read or ruled on the batch's record: with batch V1435's last turn still its own (placed for about 0:25 on 2026-12-25: the control twice, then the look) and its context near the mark, that ruling is the next orchestrator's first act (the handoff's top section). An early request for U1b's windows is with the stage holder; batch V1435's two fences in U1b's brief stand until that batch is accepted.
- 2026-12-24, 23:56: **batch V1435 is ACCEPTED** (the look file, sections 18 to 20). The control ran 23:38 to 23:51, both runs red by name with the front held: `✘ Test run with 7 tests in 4 suites failed after 378.746 seconds with 6 issues.` from `old-2` and `✘ Test run with 7 tests in 4 suites failed after 378.808 seconds with 6 issues.` from `new-2`; `old-2` gives the same nine pixel counts as `new-2` and `new-2` repeats itself, so by the rule written before the run the fix moved nothing (the difference from batch 0 came with U1a's code: owner U3 and the cold reviewer). The look, 23:51 to 23:55, on the fix's Debug app: both columns dragged to their limits and back, folded and opened, the processor idle after every act, nothing drawn over a column. Released 23:55:44. Remainders are in the ledger's row 4a. U1b's brief no longer fences the fix's file. NEXT, for the next orchestrator: rule on batch U1b's record; its windows are planned by the stage holder from about 3:15 on 2026-12-25.
- 2026-12-25, 00:01: **THE THIRD ORCHESTRATOR TOOK OVER at 23:58 on 2026-12-24** (a fresh session; its read-in and counts are in the handoff). Verified from the repo and the Mac, not trusted: the tree clean and equal to origin at `f29dfe0fd`, no revert in it; no line of the handoff's seam pending; no build, runner, test host or Debug app of this run alive; the stage not held by `vx-1397`. Batch V1435 stands accepted. **Batch U1b's first report is ruled on** (the section above this one), before any run: the one existing pin is replaced once its replacement is green and shown red under a ninth revert; the name line gone over lists and books, the unnamed note's fainter day, the checkbox and the right-click guard accepted as built; the measurement gets the process's CPU time and a control run on today's code, with what stops the batch written first. A second, narrow implementer turn (tests and comments only) is briefed above the sitting records. The stage holder's terms, for every brief from now: Debug `build-for-testing` at `nice -n 10 -jobs 4`, one of this run's at a time, at most three builds on the Mac (count first, start at two or fewer), into existing folders, no clone of a whole DerivedData folder, nothing starting from 2:55 until the quiet stretch ends. The quiet stretch is 39 minutes at about 3:15 (parts 1, 2 twice, 3); parts 4, 5 and 6 fill gaps from the products as set aside; the READY is owed by about 2:45. The set-aside folders of U1a and V1435 go by this orchestrator's hand at the stage holder's word, after a look inside. Her word of 2026-12-24 on the wave (Sitting records): the run finishes as scoped and opens nothing new.
- 2026-12-25, 00:17: **batch U1b's second implementer turn ended READY** (00:03 to 00:16; tip `573bbbb6a`; tests and comments only, no line of the app; nothing run). Spot-checked by the orchestrator from the repo. Three products set aside: `clean-2`, `flip-off-2`, `park-unspent`. The ruling on the first report is amended before any run (the paragraph above this section): every part of the clean run runs from `clean-2`; what "the same growth" means in the control is tightened. The three old set-aside folders were deleted at 00:03 at the stage holder's word. The stage holder's places: parts 4, 5 and 6 at about 2:40 (a GO may come from about 1:35), the quiet stretch of 39 minutes at about 3:15, the nine reverts after it in gaps. The predictions by part are in the look file, section 21. A fourth orchestrator is asked for at the seam after the runs are read and one more narrow implementer turn has ended (the handoff's top section).
- 2026-12-25, 03:00: **batch U1b's first windows RAN and are read** (01:49 to 02:15 and 02:25 to 02:56, two claims, every run with the front held; the look file, sections 22 and 23). As predicted: part 4 green (`✔ Test run with 780 tests in 129 suites passed after 591.984 seconds.`), part 5 red by the one predicted name, part 3 green, part 6 the same six issues. **Not as predicted: part 1, `✘ Test run with 74 tests in 17 suites failed after 959.466 seconds with 6 issues.`, five of the batch's own pins red** (a click on a word, at both sizes; Compare's page in two pins; a surface born waiting in Lenses; the tour's ring); and Compare's overflow reading in part 6. The typing measurement and its control on today's code are read by the rule written first: the batch stops on the process's time and the control puts that cost on today's code; the edge it stands on is said in the ruling above this section. **U1b is not accepted; a third implementer turn, trace first, is briefed and NOT started; the nine reverts are withdrawn until the fixed tree.** The seam for the fourth orchestrator is here: nothing of the run is running.
- 2026-12-25, 03:36: **THE FOURTH ORCHESTRATOR TOOK OVER at 03:33 on 2026-12-25** (a fresh session; its read-in and counts are in the handoff). Verified from the repo and the Mac, not trusted: the tree clean and equal to origin at `a9818c421`; no line of the handoff's seam pending; no build, runner, test host or Debug app of this run alive; the stage not held by `vx-1397`. FOR A LATER READER is brought level with batch U1b's first runs in this commit. **The sighting on VX-618 is DONE:** it was posted on that ticket on 2026-12-25 at 03:05 in the third orchestrator's own words; nothing more is posted there. **Before the third implementer turn, one small stage turn** at the stage holder's offer (about 3:58, the Mac kept as still as it can be): part 1's five red suites alone from `clean-2`, so that a red that repeats is known to be the app's or the pin's and one that does not is held against the indexing service's windows; its predictions are pushed (the look file, section 24) and its result is section 25; the third turn is briefed with it. **The stage holder's terms, for every brief from now:** a build of this run starts only when the count of running builds shows ONE or none (stricter than "two or fewer" in the briefs above), until about 5:45 on 2026-12-25; Debug, `nice -n 10`, `-jobs 4`; no new build folder while the disk has under 40 GB free; nothing of this run in front between about 4:20 and 5:40, when another run's whole Mac target holds the front. **Products:** at the stage holder's word, after a look inside each (every `BUILT.txt` matched the hashes recorded above), the first nine set-aside products of U1b are deleted (`clean` and the eight first reverts: read by no step since the ruling's amendment and the reverts' withdrawal; 38 GB free before, 43 after); `clean-2`, `flip-off-2` and `park-unspent` stay. **For the merge-in, from the neighbouring run's lead (2026-12-25):** its branch now also changes `Features/Library/OpenListDrag.swift`, `SidebarView.swift`, `Features/MCP/MCPTrailSection.swift`, `Features/Shelf/BookcaseStrip.swift`, `ShelfView.swift`, `ShelfViewModel.swift`, `NoteRowDrop.swift`, `Core/Views/NoteDragToken.swift`, one line each in `LibraryCatalogView.swift` and `PoolPostsView.swift`, and `Features/Pool/SnippetsSurface.swift` and `BlocksAreaView.swift`: read at the trial merge beside `ReorderDropRule`, the two Canvas files and `Features/BookView/MembershipChip.swift` (which both runs change); `Features/MCP/MCPTrailSection.swift` is not `MCPNoteIndicator` or `MCPSharedIcon`, and if the merge touches either, `notes/MCPSpec.md` is read in full first. And a fact for the owed check's "one drag repeated": SwiftUI makes no new `.draggable` payload when the same row is dragged again without having been redrawn, and a drag that LANDS redraws its row and hides this, so the repeated drag is driven after a CANCELLED one; the grips in Lenses and Compare still show no line on a repeat after a cancel on main (VX-1468, not this run's). After the lost-upload-reply fix (VX-1334) merges, main holds a local migration `v1_41` and this branch stops at `v1_40`: before any walk the stage holder says which library this run's products walk on.
- 2026-12-25, 04:40: **batch U1b's third implementer turn ended READY-3** (04:06 to 04:38; cut once at about 04:26 by an account switch, with the tree clean, and resumed from its own transcript; tip `3480ba71f`, its code `34b51f47e`; its record is "Third turn" under `### Batch U1b`). Before it started, the five red suites ran alone and every red repeated (the look file, sections 24 and 25). **THE ARCHITECT'S RULING on the third turn's traces is the look file's section 26** (written there because the turn was live): the click pin and the Lenses case are the pins' own faults; the tour's ring is the app's, mended in `Core/Views/TourSpotlight.swift`, the turn's one change to the app's behaviour; Compare's two reds are an older fault in how a pane first gets its height, ticket VX-1469, NOT fixed in this run: the two pins scroll as she scrolls, and one test beside each keeps the jump in view under a known-issue mark that admits only the traced state. Part 6's Compare reading is traced to Compare's floor (U3's); nothing is built for it. Batch 0's `SplitModeStabilityTests` has the one edit the architect gave the word for; no other pin of an earlier batch is edited; no fenced file is touched. Spot-checked from the repo and the Mac: the tree clean and level, no revert in it, no build alive, the four products' hashes read again (`clean-3`, `flip-off-3`, `park-unspent-2`, `ring-forgotten`; the look file, section 27, which also holds the predictions for every run of the fixed tree and how a second sample of the typing measurement is read). **Nothing of the fixed tree has run.** The stage holder has placed the quiet block at about 6:50 on 2026-12-25. **The run's stopping point for this wave** (the coordinating session's word, 2026-12-25): the seam after U1b's acceptance walk, unmerged; U2, U3, the merge-in with the neighbouring run's check, the review ladder, the closeout and the merge are owed after it and are not in this wave.
- 2026-12-25, 06:53: **the fixed tree's quiet block RAN and is read** (06:18 to 06:50, one claim, every run with the front held; the look file, section 28). As predicted: the measuring suites and their control passed and printed; part 3 green. **Part 1: `✘ Test run with 76 tests in 17 suites failed after 971.369 seconds with 3 issues (including 1 known issue).`**: the five former reds are green and everything that was green stayed green; ONE test is red, one of the two new known-issue tests (`SplitWaitingPlaceTests.aCompareSheJumpedFarIntoWhileItWaitedOpensAFewRowsEarlier`): its mark refused a reading taken while the pane waited. It is the app's until traced; the fourth turn's brief opens with that trace (item 0). **The typing measurement's second sample did not give the rule's same answer as the first** (neither app crossed the line in every round this time; neither sample stops the batch): by the reading written before the run, both tables go to the author, a THIRD quiet run with its control is owed, and U1b is not accepted before it; how three samples are read is written in section 28 before the third runs. Still to run on the stage: the first half of the reverts (from the products as built), the third sample, parts 4 to 6; then the fourth implementer turn, and from its final product part 1 again, the second half, and the walk. Nothing of the run is alive.
- 2026-12-25, 07:31: **the first half of the reverts RAN and is read** (07:19 to 07:30, one claim, every run with the front held; the look file, section 29): all three as predicted, red by name. The replacement pin is red under `park-unspent` and says where the caret went, so the old pin's deletion is due in the fourth implementer turn; the tour's pin is red alone without the ring's mend; under `flip-off` the flip's pins are red and the stepped mode pin is not hollow. VX-1472 is recorded among the run's tickets (filed by the neighbouring run's lead). **The seam for the fifth orchestrator is here:** nothing of the run is alive; the fourth implementer turn is briefed and NOT started; the handoff's first section has what is left, in order.
- 2026-12-25, 07:37: **THE FIFTH ORCHESTRATOR TOOK OVER at 07:34 on 2026-12-25** (a fresh session; its read-in and counts are in the handoff). Verified from the repo and the Mac, not trusted: the tree clean and equal to origin at `8f7f2a576`, no revert in it; no line of the handoff's seam pending; no build, runner, test host or Debug app of this run alive; the stage not held by `vx-1397`; `clean-3` and `flip-off-3` by their hashes (the look file, section 27); 45 GB free. FOR A LATER READER is brought level in this commit (the typing measurement's second sample; the five reds traced and mended; the fixed tree's runs; where the run stops in this wave). **The stage holder's terms, for every brief from now (its word of 07:37):** a build of this run starts from 7:40 on at a count of two or fewer on the Mac, one of this run's at a time, Debug `build-for-testing`, `nice -n 10`, `-jobs 4`, into existing folders; **a new folder or a clone only at 40 GB free or more (not 35), and below 35 everything stops**; no build in the ten minutes before a quiet stretch or during it; a whole core run is asked for first; never a plain Release build of the Mac app; `clean-3` and `flip-off-3` stay until the third sample is read; if the fourth turn's trace says PRODUCT code, the stage holder is told before anything builds. Its places: parts 4, 5 and 6 in the late morning (the READY says which product they run from); the third sample before noon, the quiet order sent ten minutes ahead; from the final product, in the afternoon and in pieces, part 1 whole, the small suites twice and the seven reverts; the acceptance walk last, on the copy of the test library kept for `v1_40` builds, put in place right before its GO. NEXT: the fourth implementer turn, started on this entry's terms.
- 2026-12-25, 08:09: **batch U1b's fourth implementer turn ended READY-4** (07:39 to 08:07; tip `63bfabb99`, its code `cbf885689`; its record is "Fourth turn" under `### Batch U1b`). Its trace of the one red was read and **RULED in the look file's section 30** before anything was mended: the fault is the pins' page reader, which counted text panes the lazy column had hidden; the third turn's reading of a jump in Compare is withdrawn with item 4 of section 26; the reader has its one line, the two known-issue marks are off, the jump is pinned plainly and each jump pin prints what the old rule would have named; the `flip-off` edit is built once more on the final tree. Spot-checked from the repo and the Mac: the tree clean and level, no revert in it, no build alive; the diff since `clean-3`'s tree is three test files, read line by line against the ruling; `clean-4` `0b786ffc750ecdae` · `fa2ccfa6beb1335a` and `flip-off-4` `65e3cf9229529fbc` · `c82480f87e17aa63` read again; 41 GB free. `clean-2` was deleted by the orchestrator after a look inside (read by no step). **Nothing of the final tree has run.** The author's list carries the withdrawn reading as a correction; VX-1469 is not touched on the board before the final tree's runs and the walk. The acceptance walk's brief is written above the sitting records. NEXT: READY to the stage holder for the final tree's runs and the third sample.
- 2026-12-25, 12:25: **the quiet block of the final tree RAN and is read** (11:54 to 12:24, one claim, every run with the front held; the look file, sections 32 and 33). **The typing measurement's third sample, by the rule written before it ran: a stop that its control clears; the batch goes on; there is no fourth sample** (the flip +18.1 · +20.5 · +19.5 per cent from 120 to 1,200 blocks beside, today's code +16.5 · +21.8 · +25.3, the flip against today's beside 1,200 blocks +6.2 · +0.4 · −1.3). What the nine rounds show beside the rule is in section 32 in numbers, and on the author's list; the reading is hers to overrule. **Part 1 from `clean-4`: `✔ Test run with 76 tests in 17 suites passed after 972.526 seconds.`, no known issue, as predicted;** each jump pin printed that the pane the old reading named is hidden and is not the pane drawn, so the trace of section 30 is shown in the app. Still to run from `clean-4` (the stage holder's second block, this afternoon): the two small runs, parts 4, 5 and 6, and the eight reverts; then U1b's tests are accepted or refused, then the walk. Nothing of the run is alive.
- 2026-12-25, 16:40: **the final tree's remaining runs RAN and are read** (15:19 to 15:35 and 16:04 to 16:37, two claims, thirteen runs, every one with the front held; the look file, sections 34 and 35). As predicted: the two small runs, part 5, part 6's six issues, and seven of eight reverts. **Not as predicted: part 4, `✘ Test run with 780 tests in 129 suites failed after 575.306 seconds with 1 issue.`** (the Library in the left pane of a laptop window: Write's block grip in the note BESIDE it, in four states of five; green in the first run of part 4) **and `place-blocks`, which stayed green** (its pin does not notice that guard). **U1b's tests are therefore NOT ACCEPTED, by what was written before the runs; nothing was repeated; the walk has not started.** A narrow fifth implementer turn is briefed ("Batch U1b, fifth turn") and NOT started: whether it runs in this wave is asked of the coordinating session. Nothing of the run is alive.
- 2026-12-25, 16:42: **the fifth implementer turn is GRANTED, to the NEXT orchestrator, as the last builder turn of this wave for U1b** (the coordinating session's word). What accepts U1b's tests after it is written in the look file's section 35 before it starts. Part 4's red is seen in the run's own pictures: a block grip, which Write lights under the pointer; the first guess, a caret, was wrong and is corrected in place. **The seam for the sixth orchestrator is here:** the handoff's section "FOR THE SIXTH ORCHESTRATOR" governs; the stop's texts stay drafts with their slots; nothing of the run is alive.
- 2026-12-25, 16:53: **THE SIXTH ORCHESTRATOR TOOK OVER** (a fresh session, Opus 5.6 at xhigh; its read-in and counts are in the handoff). Verified from the repo and the Mac: the tree clean and equal to origin at `af1bcc0b5`; no build, runner, test host or Debug app of this run alive; the stage not held by `vx-1397` (read from the claim file); `clean-4` `0b786ffc750ecdae` · `fa2ccfa6beb1335a` read again; 45 GB free. **The fifth turn's brief is sharpened before it starts:** it changes no line of the app; a trace that finds a fault in the app, or finds the Blocks guard not needed, ends in a STOP and not in a change; VX-1472 is read as a third piece and mended nowhere in this wave. The handoff and the tickets' list say the same. NEXT: the fifth implementer turn, once the stage holder has given its build terms.
- 2026-12-25, 17:12: **batch U1b's fifth implementer turn ended READY-5** (16:53 to 17:11; tip `454c1d2fe`, its code `3abcf2b28`; its record is "Fifth turn" under `### Batch U1b`). Both pieces traced to the TESTS, ruled in the look file's section 36 before they were mended, and mended as ruled. Spot-checked from the repo and the Mac: the tree clean and level, no revert in it, no build of this run alive; `git diff --stat cbf885689..HEAD -- App Sources` is three test files, read line by line against the ruling; `clean-5` `d1e984888efc7eb1` · `df56cf6bd29d2f2d` and `place-blocks-5` `0b975c2cec3439f3` · `7f588525c9e5774f` read again; the app's machine code in `clean-5` is `clean-4`'s to the byte (`otool -t`). VX-1472 is READ, not measured: the system alone gives the keyboard away when Find closes, on both builds; what it may do in the waiting note is added to the walk's step 9. **Nothing of the turn has run.** NEXT: four runs in front (`guards-five`, `red-place-blocks-5`, `part-6-five`, `part-4-five`), on the stage holder's GO.
- 2026-12-25, 17:31: **U1b's TESTS ARE ACCEPTED** on the fifth turn's four runs (the look file, section 37), each as written before it: "✔ Test run with 6 tests in 3 suites passed after 37.533 seconds." · "✘ Test run with 6 tests in 3 suites failed after 37.443 seconds with 1 issue." (the revert) · "✘ Test run with 7 tests in 4 suites failed after 377.120 seconds with 6 issues." (red by design, for U3) · "✔ Test run with 781 tests in 129 suites passed after 583.060 seconds." The batch itself is not accepted yet. The walk's brief names `clean-5` now. NEXT: the walk's first half, on the stage holder's GO.
- 2026-12-25, 17:33: the walk's brief completed with the stage holder's terms for its first half (at the brief's end). NEXT: a fresh walker reads and prepares, with nothing on the screen; it launches only on the GO.
- 2026-12-25, 18:24: **the acceptance walk's first half is READ and batch U1b is NOT ACCEPTED** (the look file, section 38). What it is for holds: the changes of pane move nothing at either size, in any of the six modes walked. What refuses it is F1: after Esc in Find the keyboard is in the waiting note, and a ⌘Z there spends that note's undo and can change its words, which the released app cannot do (this build WALKED; the released app READ, not walked). F3 (a page moves once after a change of the window's size) is open too. F2 (a note's name opens without the keyboard) is not this batch's, by reading: a ticket. The stage was released at 18:23:09; nothing of the run is alive. The flip stays on in the branch, unaccepted, nothing reverted. No further implementer turn starts in this wave.
- 2026-12-25, 18:25: the walk's second half is ordered all the same: whoever resumes mends from the whole list. The batch stays not accepted whatever it shows; the brief says so and carries what the first half taught. F2 is ticket VX-1489; F1 is written on VX-1472. NEXT: a fresh walker reads and prepares, with nothing on the screen.
- 2026-12-25, 19:15: **the walk's second half is READ (the look file, section 39); U1b stays NOT ACCEPTED, and the run STOPS FOR THIS WAVE, unmerged.** "pages" pressed once by hand: no freeze. VX-1469 closed, VX-1490 filed. The two old products (`clean-4`, `place-blocks-5`) deleted after a look inside; `clean-5` kept. No agent, build, runner, app or stage claim of this run is alive. NEXT, for whoever resumes: FOR A LATER READER, then "FOR WHOEVER RESUMES THE RUN" in the orchestrator's handoff.
