# VX-984 — Umbrella: test hygiene & flakes (the run record)

Ticket: VX-984 (umbrella; the members are its sub-issues) · Branch: `vx-984-test-hygiene-flakes` · Worktree: `~/dev/variorum-vx-984` (the Pro) · One PR, titled `VX-984: …` — plus VX-978's own early PR (R-984-1) · Shape: `/architect-phase` · Stage coordinator: dec3 (claim name `vx-984`)

**STATUS: OPEN — kicked off 2026-12-03. Read LIVE STATUS, then the unit whose row is open.**

## FOR A LATER READER

*(Written at the closeout from the settled facts. Until then this record is live.)*

## KICKOFF (2026-12-03, author-attended)

Her kickoff line: `/architect-phase VX-984 the stage coordinator is dec3`. Her rulings came as dialog picks, no prose; each is recorded as the option she chose, in the words she was shown.

- **R-984-1 — VX-978 first: "Early, its own PR (Recommended)"** — "VX-978 goes first on its own branch and PR: one test file, headless evidence (its pin plus whole-core runs), an Opus cold review, merged through dec3's merge slot with no stage window. The other efforts merge main in and stop meeting the hang. The other five members follow in VX-984's one PR." (The option not picked: keep one PR.) The question put to her: VX-984 is the lowest-priority effort and merges last, so the six live efforts would run their gates before the fix reached main.
- **R-984-2 — the cast: "Opus builds, Opus reviews (Recommended)"** — "A fresh opus-implementer per batch and a fresh opus-reviewer per ladder round; I orchestrate and never implement. Any batch whose fix would reach Sync/, custody or the editor seam stops and comes back to you first, because that class needs a Fable review." (The option not picked: Opus builds, Fable reviews.)
- **R-984-3 — riders: "VX-726 only (Recommended)"** — "VX-726 is the same defect class as member VX-945: a DEBUG oracle with an unconditional forgetOutlinePins and a shared oracle key. The sweep reads that code anyway, so it is cheapest now." (Offered and not picked: VX-1018, VX-1023. They stay where they are.)
- **R-984-4 — the width cap: "Adopt it in this run (Recommended)"** — "The trace is batch 1's first step either way. If it confirms the runner-queue class, this run carries the adoption as its own unit: the setting in the run convention, measured on whole-core and whole-Mac runs, numbers in your handoff. If the trace says plain machine load, nothing is adopted and I tell you." The ruling this rests on is hers, QUESTIONS #272's addendum (2026-11-10): the width cap (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`) "is ADOPTED AT THE NEXT RECURRENCE of the interleaving class". The question put to her: VX-978's wait has missed three times since that ruling, and the 2026-11-29 sample looks like that class but is not traced. (The options not picked: trace and report only · not this class.)

- **R-984-5 — VX-941, after unit 2's measurement (2026-12-03, a dialog pick): "Off in the store's init (Recommended)"** — "A small C target VariorumCore links turns statistics off when the library loads, before any database opens, with its return code checked. Tests and the app then run the same allocator path, so the tests stay honest, and every core and MCP test run gets the speed. The phone inherits it. Built as one more unit in this run, after the width cap, with pins (the counters read zero, the call took)." The question carried the numbers (statistics 97–99% of the database threads' lock waiting in whole runs; system CPU 1,100–1,850 s → 24–34 s; core 522–549 s → 168–302 s; MCP 96 s → 36 s; the app not measurably affected) and the caveat (VX-1199's exit-time crash, once in 15 runs, in an off run, nothing in its path reading statistics). (Not picked: off for test processes only · leave it on · decide later.)

Preflight, done by the orchestrator before the first spawn: CLAUDE.md and the loaded canon · the master plan's In flight section and latest closeout · the workflow-transition record whole · the board snapshot (regenerated at this bout's start) and Linear's live listing for Tests & tooling · `notes/SessionResiliencyProtocol.md` whole · `notes/PhaseSizingGuidance.md` whole · `notes/REVIEW_PROMPT.md` · the stage-coordinator skill's protocol · the parent record `notes/plans/fixes/vx-926-test-flakes.md` (FOR A LATER READER, §1–§7, the U3 findings and P-926-U3-1) · QUESTIONS #272 and its addendum (`notes/QUESTIONS.md` read by section for this run's subject, not whole) · every member's ticket and comments · the members' code (`PurgeSweepTeardownTests` whole, `Support/ObservationLane.swift`, `PerfBenchmarkTests`' shape, `TakesFindBoardTests`' Esc pin, the app's `forget` enumeration). NOT read, each with its guard: `notes/SurfaceContracts.md` and `notes/OperationContracts.md` (no user-facing surface and no operation changes; a unit that would change one stops and returns, and the contract is read before that ruling) · `notes/SyncSpec.md`, `notes/MCPSpec.md`, `notes/CastleRules.md` (no seam; the STOP rule in ENVIRONMENT TRAPS guards it) · `notes/TEXTKIT2_NOTES.md` — owed BEFORE unit 4's brief is written (its test mounts the pane surface).

Overlap, declared: the oracle sweep (unit 3) edits DEBUG blocks inside feature files other efforts are editing (the book family with VX-1151, the Takes family with VX-982). This run merges last, merges main in before its gate, and re-runs the swept oracles' suites then. VX-1124's sentence sits in `App/Variorum/Shared/SyncSession.swift`; dec3's calls on it are under STAGE & COORDINATION.

## THE ROSTER (the sub-issue listing, read 2026-12-03 at kickoff; re-listed before the ladder)

| Member | Kind · evidence · priority | What | Unit |
|---|---|---|---|
| VX-978 | Bug · Confirmed · Low | `PurgeSweepTeardownTests` deadlocks the whole run when its park wait misses under load: the failure path never releases the reader hold the teardown waits on. Four sightings | 0 (its own PR) |
| VX-942 | Bug · Test-only · Low | `PerfBenchmarkTests.timelinePageIsFlatOrUnderBudgetInCorpusSize` trips its 3.0× ratio bound on an oversubscribed machine (3.33× in a loaded whole run; 1.71× alone under the same load) | 1 |
| VX-1124 | Debt · Confirmed · Low | VX-1110's sync tests carry three private copies of one statement log and private seed helpers beside the shared ones; nothing at `SyncSession.configure` says the round's signer and the cleanup share one transport | 1 |
| VX-941 | Improvement · Suspected · Low (Performance) | About 55% of pool-thread samples in a whole-core run wait on a mutex under `sqlite3Malloc`/`sqlite3_free` — the shape of SQLite's memory-statistics mutex. Inferred from one sample; the build's setting was never read | 2 (measured) → S (built, R-984-5) |
| VX-945 | Debt · Suspected · Low | DEBUG geometry oracles with an owner-blind forget: a closed mount's late `onDisappear` can erase a live twin's record. `SidebarGeometry` named; a sweep | 3 |
| VX-726 (rider, R-984-3) | Debt · Suspected · Low | A book Outline pin reads an oracle keyed by a reading id that `.incrementing` UUIDs repeat across suites, and opens with an unconditional `forgetOutlinePins()` | 3 |
| VX-701 | Bug · Test-only · Low | `TakesFindBoardTests.escWithNoBuiltPaneForTheRingIsANamedBoundary` flakes both ways under whole-target load: its keyboard precondition starves, or its known issue is not recorded | 4 |
| VX-1182 (born at VX-978's round 1, R1-MINOR-2) | Debt · Confirmed · Low | Give the held-observation lane's bound a non-generic home and fold the two forced-backlog helpers into `Support/` — folded into unit 1 beside VX-1124's fold unless she says otherwise | 1 |
| VX-1180 (born at unit 0's verdict, R-984-4) | Improvement · Confirmed · Low | Adopt the test runner's width cap (24) in the run convention: VX-978's trace returned `RUNNER-QUEUE CLASS: YES`, the recurrence her #272 ruling names | W |

Not in the run: VX-953 and VX-964 (sub-issues, Parked, out by the umbrella's own text). VX-608 left this umbrella for VX-982 before kickoff. VX-965 stays Parked by her ruling and is not seated here.

## THE CAST

**The orchestrator's seat moved from Fable to Opus at her word on 2026-12-03, on the Fable usage limit ("Opus only reviews are fine").** Nothing else in the cast changes: it was already Opus builds, Opus reviews. The seam check below still sends any `Sync/`, custody or editor-seam line to her first.

R-984-2. The orchestrator (Fable) briefs, verifies, adjudicates and records, and never implements. One fresh `opus-implementer` per unit, strictly sequential, briefed by this file's named sections (unit 0 by its own record). The ladder: a fresh `opus-reviewer` per round over the run's whole diff, `notes/REVIEW_PROMPT.md` verbatim with zero framing; same-model flow (the orchestrator arbitrates against the spec; the implementer applies confirmed fixes with red-on-old pins; the next fresh reviewer re-checks; a final round's fixes get the orchestrator's line-by-line check); hard cap five rounds. Implementer and reviewer may each run at most one Sonnet subagent, read-only, for external facts only. **The seam check stands over every unit:** a diff line under `Sources/VariorumCore/Sync/`, in custody or keychain code, or on the editor seam makes this cast illegal — the unit stops and the question goes to her before that line is written.

## THE UNITS (strictly sequential; one acceptance unit per implementer session)

| # | The unit | Members | Where | Evidence of its kind |
|---|---|---|---|---|
| 0 | **The purge teardown tests cannot hang a run.** Every exit frees the parked reader before the teardown; the park is an event wait the runner's queue cannot outlast | VX-978 | Its own branch and PR — `notes/plans/fixes/vx-978-purge-teardown-hold.md` is the record and the brief | The trace's verdict line (it decides unit W) · pins red on old by behavioral revert, each a RED and never a hang · the suite alone ×5 · two whole-package runs on the final tree, load recorded |
| 1 | **The perf pin measures the query, not the machine; the test helpers are one copy.** | VX-942 → VX-1124 → VX-1182 | `Tests/VariorumCoreTests`; one comment sentence at `SyncSession.configure` | VX-942 in BOTH directions: an injected contention arm forces the old red deterministically and is green on the new measure, AND a deliberately corpus-proportional probe still reds on the new measure (the pin keeps its teeth). VX-1124: the folded suites pass with every expectation untouched; the comment-stripped diff of `Shared/` is empty |
| 2 | **SQLite's memory-statistics mutex, measured.** | VX-941 | Throwaway instruments only | The build's compile options read from the linked library · the mutex's share of samples and the suite's CPU and wall, with and without statistics, load beside every number · the options written for her. Nothing lands (A-984-1) |
| W | **The runner's width, adopted** — unit 0's verdict was the runner-queue class, so it runs (R-984-4) | VX-1180 (minted 2026-12-03 under VX-984) | The run convention: the gate's invocation lines, the Tools scripts, the Mac scheme's test environment; CLAUDE.md's Commands line at the closeout | Whole-package counts and walls at default width and at 24, load recorded · the whole Mac target's count and wall at the gate against the last gates' recorded walls |
| S | **SQLite's memory statistics off at library load (R-984-5).** | VX-941 | A new small C target VariorumCore links; `Package.swift` | Pins: the call's return code is `SQLITE_OK` and the statistics counters read zero after real opens and queries · whole-package counts and walls against unit 2's on-arm numbers · the phone target builds (headless) and its suites run at the gate |
| 3 | **A DEBUG oracle's forget is its owner's.** | VX-945 → VX-726 | DEBUG oracle blocks in the Mac app's feature views; `App/Variorum/VariorumTests` | The sweep table — every DEBUG oracle with a forget × how pins mount it, each cell FIXED with its named pure pin or SAFE with the mechanism stated · the pins red on old by revert, in one short hosted window |
| 4 | **The Esc-boundary pin holds under whole-target interleaving.** | VX-701 | `TakesFindBoardTests` (test side only — A-984-4) | Trace first, both directions · the class made deterministic (a forced starvation that reds the old pin) · hosted window(s) shaped by the trace |
| L · G · C | The ladder · the merge gate · the closeout | — | — | — |

Order: 0 → 1 → 2 → W (if adopted) → S (R-984-5) → 3 → 4. W sits before 3 and 4 because both hosted units read their flakes through the runner's width (the VX-926 record's F-U3-2 lens), and unit 4's trace wants to know which convention it is tracing under.

Sizing: seven small units under one theme, none phase-sized; within `notes/PhaseSizingGuidance.md`. Unit 0 ships alone at her ruling.

Architect rulings made at planning (each built as stated; the product-flavoured ones are PROVISIONAL and in HER BUNDLE):
- **A-984-1 (VX-941): measure only.** The ticket's own words bind: the lever "lives in `Sources/` configuration (the store's own init), so it needs its own traced effort with the perf suites as the evidence, never a test-run tweak." This run reads the setting, measures, and writes her the options (leave it · turn statistics off for test processes only · turn them off in the store's init). No product line and no test-process tweak lands without her word.
- **A-984-2 (load): no machine-wide load generator without dec3's GO.** VX-926's loaded legs ran 36 × `yes`; six efforts share this Mac today. A backlog or a contention forced INSIDE one test process is the instrument. Every timing in this record carries the load beside it (the umbrella's own instruction: "Numbers taken today are taken under load").
- **A-984-3 (VX-942): the fix must keep the pin's teeth.** A ratio pin made deaf to contention can also be made deaf to a real P1 regression. The unit closes only on the two-direction proof in the table.
- **A-984-4 (VX-701): test side only.** If the trace shows the PRODUCT's Esc landing depends on timing (the boundary itself behaving differently under load, not the test's staging of it), the unit stops: that is an editor-seam finding beside the open fork QUESTIONS #157 (7), it is hers, and it would owe a Fable review.
- **A-984-5 (unit W's scope): the three places her ruling's text names** — "the gate's invocations, `Tools/` scripts, the Mac scheme's test environment" (P-926-U3-1 (b)). The phone scheme is not named there and is not touched; whether it should be is in HER BUNDLE. A verdict of MIXED comes back to the orchestrator, who records which share decides it before unit W opens.

## THE CONSTITUTION (the 13b P-1…P-9 and their application notes, carried byte-verbatim from the `/architect-phase` skill; binding on every unit)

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

## ENVIRONMENT TRAPS (binding; every unit brief carries this section verbatim)

- Work ONLY in `~/dev/variorum-vx-984` on branch `vx-984-test-hygiene-flakes`. Never touch `~/dev/variorum` (main's checkout) or another effort's worktree. Six other sessions are building on this Mac at the same time.
- Instance checks: `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`, discriminated by PATH (the test host matches mid-run). Never quit or kill a real-store instance. No Release build, nothing into `/Applications`. Never put the literal path of the installed app's executable folder in any command line — write it with a bracket, `/Applications/[V]ariorum.app/Contents/MacOS`, so a walk guard's `pgrep -f` cannot read your own command as the installed app.
- Headless work needs no stage and runs freely: `swift build` / `swift test` on the package, and `xcodebuild build` / `build-for-testing` from `App/Variorum/` (scheme `Variorum`, destination `platform=macOS`, configuration exactly `Debug`; `-derivedDataPath DerivedData/vx984-u<N>` — gitignored, per unit). NEVER add a custom build configuration.
- **EVERY `xcodebuild test` run and anything on screen needs a HELD stage claim, and the claim comes only through the orchestrator** (dec3 coordinates; claim name `vx-984`). An implementer never claims, never asks dec3, and never runs `xcodebuild test` until the orchestrator's message carries the GO. It prepares a WINDOW PLAN instead (below) and ends its turn; the orchestrator resumes it inside the window. This run is the lowest priority on the Pro: a window may be a long time coming, so a unit leaves its plan and its record complete enough for a fresh session to run the window.
- **No machine-wide load generator** (`yes` or the like) without the stage coordinator's GO, asked through the orchestrator. A backlog or contention forced inside one test process is the instrument (A-984-2). Every timing recorded carries `uptime`'s load and what else was running beside it.
- Hosted tests: suite-level `-only-testing` with TYPE names (never file names — a wrong name runs 0 tests silently), the list a zsh ARRAY; every run through `Tools/assert-tests-ran` with its result bundle; read the `skipped:` lines; "Executed 0" is no verdict; "Restarting after unexpected exit" means a missing verdict. zsh `pipestatus` for piped exits.
- Waiting: synchronous foreground waits only. Poll a log with a loop (`grep -q '<EXIT LINE>' <log> && break; sleep 5`), repeated past the Bash timeout; never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on. A build or test is stopped only by the PID your own command started — never `pkill` or `killall` by pattern (every worktree on this Mac runs binaries with the same names).
- **Start a long run in its own session and poll it in separate short calls** (VX-978's fix pass, measured): a run launched with `nohup … &` in the same shell call as its poller was moved to the background by the harness at 180 s, and stopping that call took its whole process group — the run included. Use `setsid` (or an equivalent new session) for the run, then poll its log with calls that each finish well under that limit.
- Whole-suite runs get a watchdog you own: a run at 0% CPU for three minutes is `sample`d into `scratchpad/` (gitignored), the stack's two sides go in the record, and ONLY your own PID is stopped. (Until VX-978's fix is on this branch, the purge teardown suite can still hang a whole-package run.)
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commit, never bypassed); the unit record's LIVE STATUS lines from the FIRST commit, flipped in the same commit as each piece; every unverified claim marked PENDING; commit BEFORE any behavioral revert, name the revert in the record before it starts, restore with `git restore --staged --worktree <file>` and verify with `git diff` empty. Never `git checkout <commit> -- <file>` (it stages). Never `git add -A`; add by path. Never rewrite pushed history. No attribution trailer on any commit.
- Commit messages say `Part of VX-<member>` and state the traced mechanism and the pin. The repo is PUBLIC: every commit message and note is public copy — no personal identifiers, no absolute home paths (write `~/…`), no session scratch paths in tracked files.
- **STOP-AND-RETURN (say what and why in the record, end your turn, before writing the line):** anything under `Sources/VariorumCore/Sync/`, custody or keychain code, the editor seam (`EditorTextView`, `BlockRangeIndex`, `PaneSurface`, `PaneTextAuthority`), `Sources/VariorumCore/Operations/`, a schema, `Package.swift` or a dependency; any NON-COMMENT line under `App/Variorum/Shared/` (it compiles into the phone target and adds the phone suites to the gate); any change to what the app does outside `#if DEBUG`.
- Decisions the brief does not make come back to the orchestrator in the unit's record under FOR THE ORCHESTRATOR. Do NOT write to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md` or `notes/AppSpecRecord.md` — the shared ledgers are touched only at the merge moment, on main, by the merging session.
- Comments in code follow CLAUDE.md's comment rule: what is true now and why, at most one pointer; no dates, no ladder, round or unit ids, no "VX-984 unit 1" narration. Test oracle explanations and measured TextKit/AppKit mechanism notes are kept.
- No subagents, except at most one Sonnet subagent (`model: "sonnet"`), read-only, for an EXTERNAL fact. Repo reading is never delegated.

**The WINDOW PLAN an implementer leaves in its unit record:** (1) the built tree's SHA and the DerivedData path; (2) the green pass — the TYPE-name array covering the new pins and every suite that exercises a changed SOURCE file (grep the tests for the changed types), with the expected totals; (3) each revert cycle — the member, the exact lines reverted, the pins predicted RED and the ones predicted to stay green, named before it runs; (4) minutes, honestly, per leg.

## STAGE & COORDINATION

dec3 holds the Pro's stage. The protocol: REQUEST early (what, minutes, claim name) · READY separately, only when able to start now · GO only from dec3 with the exact claim line · RELEASE, then one result line naming every failing test, zero instances, Problem Reporter, new `.ips` count. This run yields to every other effort's window and takes one only when the queue is otherwise empty. Forecast logged with dec3 at the announce: one short hosted pin window for the oracle sweep (~10 min) · one or two trace windows for VX-701 (~20 min each, shaped by its trace) · the merge gate (the whole Mac target; the package headless beside it). Merges serialize through dec3.

dec3's calls, 2026-12-03, as given:
- **VX-1124's comment sentence is not held behind VX-1151's merge.** "The Sync/-custody slot binds Sources/VariorumCore/Sync/ and custody/keychain lines; a comment outside that tree isn't slot traffic. Standard second-merger duty applies if vx-1151's diff meets the same file."
- **The phone leg for a comment-only `Shared/` change: conditionally waived.** "At your gate, if the ENTIRE App/Variorum/Shared/ delta between the last whole-target tree and your tip is comment-only, prove it with the comment-stripped empty diff, put that proof line in your gate READY, and I'll accept the gate without the phone suites — I verify the strip myself before the GO. The moment any non-comment Shared/ line lands, the leg is owed in full." It will be named in her coordinator handoff.
- **A deliberate load generator runs only by dec3's GO, like any window.**
- **VX-978's merge:** no stage window and no whole-Mac re-run owed for a test-only file under `Tests/VariorumCoreTests`. The merge ask carries the tip SHA, `--is-ancestor origin/main` true, the Opus review closed, and the whole-package counts on the final tree; dec3 trial-merges against the open branches, gives the GO and broadcasts main moved. If another effort merges first, VX-978 merges main in and re-runs the final-tree counts.
- **Unit W, if adopted:** dec3 is told BEFORE any convention line lands. "It changes how every later merge gate is invoked, so if it lands while other efforts' gates are pending I'll version the gate convention in my broadcasts (gates already READY run on the convention they were briefed with; new gates take the new one)."

## LIVE STATUS (the orchestrator flips rows; an implementer flips its own unit's lines in its own commits)

| # | Item | Status |
|---|---|---|
| 1 | Kickoff: preflight, both worktrees and branches, the in-flight row on main (`530ad416d`, amended with her rulings at `d02626ee0`), dec3 announced and acknowledged, her four rulings, VX-726 seated, eight tickets In Progress | DONE 2026-12-03. Main `0b46e4c0e` (VX-1162's merge) merged into this branch the same day, before any unit's code |
| 2 | Unit 0 — VX-978 on its own PR | READY TO MERGE — PR #55, tip `4172e8c94`, ladder closed at two rounds (round 2: 0 BLOCKER · 0 MAJOR); merge ask sent to dec3. Earlier:  built, evidence taken on the merged tree (`3a029b93b`); the orchestrator's adjudication recorded (A-978-1…4); round 1 DONE (1 MAJOR · 2 MINOR · 4 NIT — the teardown did not open the late-arrival park its own exit pin adds); dispositions recorded in its record; the fix pass is live; round 2 follows. Status lives in its own record. Main moved while it worked (VX-1162: merge `e5d77d30f`, ledger `0b46e4c0e`; dec3's broadcast): the implementer was told to merge main in at its next clean seam, before its final whole-package runs, so the merge ask's counts are on the merged tree. The orchestrator verifies `--is-ancestor origin/main` before the ask |
| 3 | Unit 1 — the perf pin and the folded helpers (VX-942 · VX-1124 · VX-1182) | **UNIT CLOSED pending the ladder** (its two owed final-tree runs DONE after QUIET OFF — owed-1 and owed-2 green, row 942-4) — built at `218782c96` (main with VX-978 merged in at `6ec46c840`); VX-942 trace: the scheduler moves the thread between core classes across the two consecutive halves; the paired sampler keeps the bounds (two-direction proof R-942 red 5/5, M-942 red 3/3); VX-1124 folded with zero expectation edits (33/6 before and after) and the comment-only `Shared/` sentence; VX-1182 folded (R-1182 red 2/2). The orchestrator's adjudication A-984-6/-7. The two owed runs, taken by the orchestrator after QUIET OFF: both green (core 4,406 / 612, MCP 768 / 143) |
| 4 | Unit 2 — the memory-statistics mutex, measured (VX-941) | **DONE — nothing landed** (`18096277e`): statistics are ON as compiled and at runtime; nobody reads them; in the whole package they are 97–99% of the database threads' mutex waits (system CPU 1,100–1,853 s → 24–34 s per run; core bundle 522–549 s → 168–302 s; MCP 96–98 s → 35–37 s); the product cannot feel it. The options page is THE OPTIONS; her pick is owed (HER BUNDLE). Adjudication A-984-8/-9; F-941-1 → VX-1199 |
| 5 | Unit W — the runner's width (VX-1180) | **UNIT CLOSED pending the ladder and its hosted proof** — built at `dc0816737`: the Mac scheme's test action carries `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24` (`shouldUseLaunchSchemeArgsEnv` → NO; the launch action had nothing to lose), `Tools/assert-tests-ran` documents the convention, the pin `RunnerWidthSchemeTests` red on four named reverts; the scratch measurement 400 → 24 bodies at once. The hosted proof rides unit 3's window (A-984-10); the canon lines land at the closeout. dec3 reminded at the merge ask |
| 5b | Unit S — SQLite's memory statistics off at library load (VX-941, R-984-5) | **UNIT CLOSED pending the ladder and the gate's hosted and phone legs** — built at `4335d920f`: the `CSQLiteMemoryStatistics` target (one load-time constructor, `sqlite3_config` resolving to SQLCipher in both test bundles and both apps), the once-per-process check at the first `AppDatabase` (A-984-13: one line ahead of the key, a log line plus a DEBUG assertion), three pins (R-S1 red on both runtime pins; R-S2 a recorded trap naming −1, not a hang); the Mac `build-for-testing` and the phone `build` headless, both succeeded; two whole-package runs at the default width green (MCP 815 / 150, core 4,436 / 618) with system CPU 20–31 s against unit 2's on-arm 1,100–1,853 s; lockfiles unchanged; nothing under `Sync/` or `Protection/`. The orchestrator verified the `AppDatabase` diff (one line) and the lockfiles |
| 6 | Unit 3 — the oracle sweep (VX-945 · VX-726) | IN PROGRESS — the brief is written (UNIT 3 BRIEF); a fresh opus-implementer; one short hosted window (the pins plus unit W's width probe, A-984-10) through dec3 |
| 7 | Unit 4 — the Esc-boundary pin (VX-701) | NOT STARTED — TEXTKIT2_NOTES read first |
| 8 | The ladder (Opus) | NOT STARTED |
| 9 | The merge gate | NOT STARTED |
| 10 | Closeout | NOT STARTED |

## HER BUNDLE (held for her; each built to the stated default and flipped at her word)

- **VX-941 — RULED (R-984-5): off in the store's init.** Built as unit S.
- **Unit W, if adopted — the phone scheme:** her ruling's text names the Mac scheme's test environment. Default: the phone scheme is not touched (A-984-5). The alternative: set it there too.
- **VX-1182 (born at VX-978's round 1):** the test harness's bound and backlog tidy, folded into unit 1 beside VX-1124's helper fold unless she says otherwise.
- **To know:** dec3's conditional waiver of the phone suites no longer applies once unit S lands (its VariorumCore change compiles into the phone); the gate runs the phone leg.

## UNIT RECORDS

*(Each unit's brief is written here before its spawn; its implementer opens its record beneath the brief.)*

### UNIT 1 BRIEF — the perf pin measures the query, not the machine (VX-942), then VX-1110's helpers are one copy (VX-1124)

**The unit.** Two members of the core test target, in this order, one session. Entirely headless: `swift build` / `swift test` only. No stage, no `xcodebuild`.

**Required reading, yourself, before any code:** CLAUDE.md and the canon it loads · this record's KICKOFF, THE CAST, THE UNITS (rulings A-984-2 and A-984-3), THE CONSTITUTION, ENVIRONMENT TRAPS and this brief · `notes/SessionResiliencyProtocol.md` · `Tests/VariorumCoreTests/PerfBenchmarkTests.swift` whole, with its doc comments (they record why the budget is 1 ms and why the names say flat-OR-under-budget) · `Tests/VariorumCoreTests/Support/CorpusFactory.swift` · in `notes/plans/fixes/vx-926-test-flakes.md`: F-U3-1 and F-U3-3 and the loaded-run table above them · for VX-1124: `notes/plans/fixes/vx-1110-ladder-round1.md`'s two NITs (the one-transport assumption; the three private copies), the six `Tests/VariorumCoreTests/VX1110*Tests.swift` files, `Sources/VariorumCore/Sync/SyncRoundContext.swift`'s doc (READ ONLY), and `App/Variorum/Shared/SyncSession.swift`'s `configure`.

**Member 1 — VX-942.** `timelinePageIsFlatOrUnderBudgetInCorpusSize` read 3.33× against its 3.0× ratio bound in one loaded whole-core run; alone under the same load it read 1.71×. All six pins share one sampler (`median`) and one assertion (`expectFlat`): each half is measured as twenty consecutive samples, the small corpus first, then the large.

*Trace first.* Say, with numbers, what stretches the large half relative to the small one in a whole run and not alone: a contention shift between the two consecutive halves · descheduling under oversubscription · waits on a lock other suites hold (SQLite's allocator mutex is unit 2's subject — if your trace sees it, name its share and leave it). The instrument is yours; a contention forced INSIDE the test process is legal, a machine-wide load generator is not (A-984-2). Every number carries the load beside it.

*The bounds do not move.* The 3.0 factor and the 1 ms budget are P1's budget; relaxing a budget is the author's call alone. This member changes HOW the two halves are sampled, never what they are held to. If your trace says the bound itself is wrong, STOP and return.

*Candidate shapes, for your trace to choose among — say why for the one taken and a sentence for each not taken:* interleave the two halves sample by sample, so both see the same weather · a contention-robust estimator (the minimum or a low quantile of N; noise here is one-sided) · thread CPU time in place of wall time (these corpora are in memory) · the ticket's own two: the ratio read on quiesced sub-runs, or the benchmark marked load-sensitive for triage. A retry-until-green is not a fix.

*Pins — the two-direction proof (A-984-3); the unit does not close without both.* Lift the sampling policy into something a pin can drive with synthetic bodies, then:
- **Direction 1, the old red made deterministic:** contention injected only while the large half is measured turns the OLD sampler red, reliably, and leaves the NEW one green. Red on old by behavioral revert.
- **Direction 2, the teeth:** a body whose cost really is proportional to the corpus (ten times the work on the large side) is RED under the new sampler — with the injected contention and without it. A pin that cannot see a real regression has been fixed by being blinded.
- The printed line each pin leaves in the run log (the medians and which term bound) stays comparable with earlier runs: keep printing what it printed; add, do not replace.

*Evidence:* the suite alone ×5 with the six printed lines kept in the record, load beside them · each pin's revert result · two whole-package runs on the unit's final tree, load recorded, the suite green in both.

**Member 2 — VX-1124.** Two small things from VX-1110's cold review.
- *The fold.* Three private copies of one statement-log instrument (`VX1110SweepSkipTests`, `VX1110LedgerGroupTests`, `VX1110FamilyScanTests`) and `VX1110SweepSkipTests`' private backdate and seq-laying helpers beside the shared `vx1110Backdate` / `vx1110LaySeqs`. One internal copy in `Tests/VariorumCoreTests/Support/`. First confirm the copies really are identical in what they capture; where one differs, say how and keep that suite's meaning. **The parity proof is zero edits to any expectation:** the diff of those suites shows helpers leaving and call sites renamed, never a changed `#expect` or `#require`, and the six suites' "Test run with N tests in M suites" lines are identical before and after (both in the record).
- *The sentence.* At the janitor's wiring in `SyncSession.configure`: the engine and the janitor are composed on ONE transport object, because a round's challenge signer is built on the engine's transport and its nonces are spent on the janitor's calls. What is true now and why it must stay so, one pointer (`SyncRoundContext.swift`), per CLAUDE.md's comment rule. **Whole-line `//` comment lines only — no block comment, no code token, no reflow of a neighbouring code line.** This file is under `App/Variorum/Shared/`; the stage coordinator waives the phone suites at this run's gate only if the whole `Shared/` delta is comments. Put the proof in the record, command and output: `diff <(git show origin/main:App/Variorum/Shared/SyncSession.swift | grep -v '^[[:space:]]*//') <(grep -v '^[[:space:]]*//' App/Variorum/Shared/SyncSession.swift)` prints nothing.
- Nothing under `Sources/` changes for this member. A line in `Sources/VariorumCore/Sync/` is a STOP.

**Member 3 — VX-1182 (born at VX-978's round 1, folded here). ORDER GATE: this member starts ONLY after the orchestrator has said VX-978 is merged to main AND main has been merged into this branch — it edits the two files VX-978 changes. If that word has not come when VX-942 and VX-1124 are done, write the record, push, and end your turn with VX-1182 NOT STARTED.** `Tests/VariorumCoreTests/PurgeSweepTeardownTests.swift` borrows `HeldValues<Bool>.defaultBound` at several sites for a wait that is not an observation, and carries a private `RefillingBacklog` beside the forced backlog `ObservationLaneTests` uses. One non-generic home for the bound in `Support/` (the observation lane's own type keeps reading it, so both say the same number), and one forced-backlog helper in `Support/` both suites use. The parity proof is the same as VX-1124's: no `#expect` or `#require` changes, the two suites' count lines identical before and after. **Read VX-978's merged record first** (`notes/plans/fixes/vx-978-purge-teardown-hold.md`, THE UNIT RECORD and its round-1 sections) — that suite's timing semantics are its pins' whole point: a helper that changes WHEN a backlog refills or WHO waits on the pool changes what P-B proves. If the two backlogs differ in a way that matters, say how and keep each suite's meaning.

**What you return:** VX-942's trace in a paragraph and a table · the shape taken and why · both directions' pins with their revert results · the six printed lines before and after · VX-1124's identical-or-not finding, the before/after count lines, the comment-only proof · the tip SHA · anything under FOR THE ORCHESTRATOR.

### UNIT 1 RECORD

**(The two owed runs below were taken by the orchestrator after QUIET OFF — row 942-4; both green.)** **NOT DONE BY THIS IMPLEMENTER (first line, kept current):** the TWO whole-package runs on the unit's final tree are OWED — the stage coordinator's QUIET (from 17:12, ~70 minutes, another effort's merge gate) began while the first of them (whole-2) was nine minutes in; I stopped it by its own PIDs as instructed (owed, not a failure — partial results below), and none may start until QUIET OFF. Everything else in the unit is built, pinned and recorded. No stage, no `xcodebuild`, no machine-wide load generator at any point.

**QUIET: held** (from the coordinator's "QUIET NOW", 17:12): I stopped my whole-2 run (`swift-test` and its `swiftpm-testing-helper`, my own two PIDs, at 17:12:09; both gone at 17:12:13) and start no build or test until "QUIET OFF". **Runs I started that are still alive: none.** **Revert state: no revert in flight** (R-942, M-942 and R-1182 all ran and were restored; `git diff` empty after each). Local, uncommitted instruments: none — VX-942's trace probe (`Tests/VariorumCoreTests/ZZVX942TraceProbe.swift`, env-gated, never committed) was deleted after the trace and before the final runs; `git status --porcelain` empty.

| Step | What | Status |
|---|---|---|
| M0 | Main merged in at the orchestrator's word (VX-978's merge `472e2bab5`; main `1667c1ec3`) | DONE — merge commit `6ec46c840`, pushed, no conflict. Every whole-package run below is post-merge unless it says otherwise |
| 942-1 | VX-942's trace: what stretches the large half in a whole run and not alone | DONE — "VX-942 — THE TRACE" below: the core placement changes between the two consecutive windows; the large window lands on the efficiency cores |
| 942-2 | The shape chosen; the sampling policy lifted where a pin can drive it | DONE (`9a12fc95e`) — `Support/P1Sampler.swift` (the sampler and the verdict), `PerfBenchmarkTests` on it, the bounds' values untouched ("VX-942 — THE SHAPE" below) |
| 942-3 | The two-direction pins and their revert | DONE (pins `9a12fc95e`; the reverts recorded `68a889ba1`) — R-942 (the old sampler restored): direction 1 RED 5/5, direction 2 green 5/5 on old as predicted; M-942 (the ratio clause blinded): both direction-2 pins RED 3/3, direction 1 green 3/3; both restored, `git diff` empty ("VX-942 — THE PINS" below) |
| 942-4 | Evidence: the suite alone ×5 (the six printed lines) · two whole-package runs on the final tree | DONE — the perf suite alone ×5 green; whole-1 on `c1a8c234c` (before VX-1182) green; the two FINAL-tree runs (`swift test --skip-build` on the `.build` built at 17:01 from `99f12e0e4`'s code — no source newer than the binary) taken by the orchestrator after QUIET OFF: **owed-1** 18:10→18:22, load 30.0 → 71.2 (1 swift-build, 2 xcodebuild of other sessions at the start): MCP 768 / 143 passed · core **4,406 / 612 passed, 5 known issues, 0 ✘**; **owed-2** 18:22→18:34, load 84.3 → 51.1 (36 swift-frontend, 4 xcodebuild at the start): MCP 768 / 143 · core **4,406 / 612, 5 known issues, 0 ✘**. The watchdog never fired in either. Under that load the six probes' paired readings held (timeline ×1.54 / ×1.71, autosave ×1.00 / ×1.00) while autosave's plain medians drifted to 0.42× in owed-1 |
| 1124-1 | The three statement logs and SweepSkip's helpers compared; the six suites' BEFORE count line | DONE — "VX-1124 — THE FOLD" below |
| 1124-2 | The fold into `Support/` | DONE (`fac1d319b`) — `Support/StatementLog.swift`, `Support/PurgeSweepFixtures.swift`; zero expectation lines changed; AFTER count line identical (below) |
| 1124-3 | The sentence at `SyncSession.configure` and the comment-only proof | DONE (`46f4cf408`) — four whole-line `//` lines above the janitor's wiring; the proof below |
| 1124-4 | The six suites' AFTER count line | DONE — identical to BEFORE (33 tests in 6 suites), "VX-1124 — THE FOLD" |
| 1182 | VX-1182 — its order gate OPENED (the orchestrator's word: VX-978 merged; main merged in at M0); after VX-942 and VX-1124 | DONE (`99f12e0e4`) — `harnessEventBound` in `Support/ObservationLane.swift`, `Support/ForcedBacklog.swift` (both shapes + `awaitSignal`); zero expectation lines changed; the count lines identical; R-1182 red exactly the two backlog pins 2/2, restored ("VX-1182 — THE FOLD" below). The two whole-package runs on the final tree: OWED (942-4) |

#### VX-942 — THE TRACE

**The instrument (local, never committed):** a probe test in the core target, env-gated, that builds its own three corpora (so it never shares a `DatabaseQueue` with the real suite) and runs the six pins' exact bodies round after round, each round two ways — the OLD arrangement (one warm-up, 20 small samples, one warm-up, 20 large samples; 30 for autosave) and a PAIRED one (one warm-up each, then 20 back-to-back pairs, the order alternating small-large / large-small). Every sample records its wall time (`CLOCK_MONOTONIC_RAW`), the thread's CPU time (`CLOCK_THREAD_CPUTIME_ID` — the in-memory queue runs the read on the calling thread: CPU ≈ wall when nothing intervenes, checked) and the CPU number at its start and end (`pthread_cpu_number_np`; on this M3 Pro CPUs 0–5 are the efficiency cores and 6–11 the performance cores — checked with a background-QoS spinner, which only ever ran on 0–5). An analysis script computes, per round, the verdict each candidate estimator would give with the unchanged bounds (×3.0, 1 ms).

**Two conditions, both post-merge (`6ec46c840` + the probe):**
- ALONE — `swift test --filter` the probe, 120 s (41 s of corpus building, 147 rounds); load 6.6 → 8.7, no other build or test process of this worktree, other sessions' work on the Mac.
- WHOLE — one whole-package `swift test` with the probe enabled (420 s budget; it started late in the run — Swift Testing reached it about 4.5 minutes in — so 80 rounds, the first ~50 inside the run's busiest stretch); load 8.3 at the start, a peak of 46 while other sessions compiled beside it (several `swift-frontend` and a release `After` binary at 40% each), 19.3 at the end. The run itself: **4,404 tests / 612 suites passed in 679.9 s, 5 known issues** (the Castle pins), plus the other target's 768 / 143; the real suite's six lines all passed in it.

| Estimator (bounds unchanged: large ≤ small × 3.0, or large ≤ 1 ms) | timeline, ALONE (147 rounds) | timeline, WHOLE (80 rounds) | worst ratio, any other probe, WHOLE |
|---|---|---|---|
| **OLD** — consecutive halves, median each (today's sampler) | med 1.69×, max 4.14×, **1 fail** | med 1.71×, p90 3.60×, max 4.65×, **10 fails** | autosave 3.30× (**1 fail**), tags 2.95×, reading 2.77× |
| Thread CPU time instead of wall (consecutive) | max 2.86× | max **4.07×** | — |
| Interleaved pairs, median of each half | max 1.82×, 0 fails | max 3.30×, **3 fails** | render 2.27× |
| **Interleaved pairs, median of the pairs' own ratios (TAKEN)** | max **1.77×**, 0 fails | max **2.03×**, 0 fails | autosave 1.34× |
| Interleaved pairs, minimum of each half | max 1.72×, 0 fails | max 1.78×, 0 fails | render 1.31× |

**What stretches the large half (the ten failing WHOLE rounds, timeline):** the small window ran 20% of its samples on efficiency cores on average, the large window **66%** (in the passing rounds: 27% and 27%). On an efficiency core this query takes **2.35×** the CPU time it takes on a performance core (median per large sample 2.296 ms on E against 0.975 ms on P, 595 and 2,166 samples). The two windows are 12–46 ms apart; the scheduler's placement of the test thread changed between them. Descheduling added on top in some rounds (the large samples' median off-CPU time 0.09–0.43 ms in four of the ten), not in others (0.000–0.02 ms) — so the stretch is mostly ON the CPU, which is why thread CPU time does not cure it (the CPU-time ratio itself reached 4.07×). **Why timeline and not the others:** its true ratio is 1.7× (the large corpus's keyset page really is ~1.7× the small one's on any core); 1.7 × 2.35 ≈ 4.0 crosses 3.0, while the flat probes (true ratio ~1.0) reach ~2.35× and need descheduling on top to cross (autosave's one fail, 3.30×: efficiency-core share 63% against 20%, off-CPU 0.93 ms). Alone the Mac is quieter, the placement changes less often: one fail in 147. **The bound is not wrong**: every paired estimator reads timeline at 1.70× median in both conditions, the same as the old sampler's median — the old sampler's tail is the windowing. Not seen: waits on another suite's lock (the off-CPU share is small and uncorrelated with the fails); SQLite's allocator mutex (unit 2's subject) would show as off-CPU time and is not what moved these rounds.

#### VX-942 — THE SHAPE

**Taken: interleaved pairs, the ratio term read as the median of the pairs' own ratios.** `P1Sampler.measure` warms each body once, then takes N back-to-back pairs, the order alternating (small-large, large-small, …). `P1Measurement.verdict` keeps both bounds and both values — `PerfBenchmarkTests.ratioFactor` (3.0) and `.queryBudget` (1 ms), each the same number as before, now named so the policy pins hold the production values — and decides `pairedRatio ≤ 3.0 OR largeMedian ≤ 1 ms`. That is the old `large ≤ max(small × 3, 1 ms)` (≡ `large/small ≤ 3 OR large ≤ 1 ms`) with ONE change: the ratio clause reads the pairs. The budget clause still reads the large half's median of N, so the absolute budget's meaning does not move. Why this one: a pair is ~2 ms long, so both of its samples share the core placement and the load; the median of N pair ratios cannot be moved by a placement change between pairs (WHOLE: 0 fails in 80 rounds, max 2.03×, against 10 fails), keeps the median-of-N spike absorption the budget's doc relies on, and a cost that really grows with the corpus is in every pair's ratio (direction 2 below).

**Not taken, one sentence each:**
- *Medians of the interleaved halves* (interleaving alone): better than today and still failed 3 of 80 WHOLE rounds (max 3.30×) — a placement run that covers more of one half's samples than the other's still moves one median.
- *The minimum (or a low quantile) of N*: as robust in the trace (max 1.78×), but it moves the BUDGET clause too — a minimum is below the median, so the 1 ms budget would quietly read a cheaper number than it was derived from (the budget's doc derives 1 ms from medians), and one lucky sample decides.
- *Thread CPU time*: the stretch is mostly on the CPU (an efficiency core is slower, not idle), so the CPU-time ratio itself reached 4.07× WHOLE.
- *The ratio read on quiesced sub-runs* (the ticket's): needs a run convention outside the test (no in-process seam quiesces the machine); the pairs give the same weather to both halves without one.
- *Marked load-sensitive for triage* (the ticket's): a label is triage, not a fix — the pin would keep failing for the same reason.

**The printed line** keeps every field it printed, in the same order and format (`small`, `big`, their ratio, the binding term and the bound, all from the two halves' medians), and ADDS ` · paired ×R over N pairs` at its end — the reading the ratio clause now decides on.

**The revert cycle R-942 (named before it starts; the tree is committed first):** `Support/P1Sampler.swift` only — (a) `P1Sampler.measure`'s body back to the old arrangement: one warm-up of small, N small samples, one warm-up of large, N large samples; (b) `P1Measurement.verdict`'s `passes` back to the old decision `l <= bound` (the two medians against `max(small × factor, budget)`). Predicted RED: `P1SamplerTests.contentionArrivingHalfwayNeverReadsAsCorpusCost` (the large half's median is all contended). Predicted GREEN on the reverted tree too: the two direction-2 pins (a ten-fold cost reads as one on either sampler — they are teeth pins, not red-on-old pins). Run ×5. Restore with `git restore --staged --worktree Tests/VariorumCoreTests/Support/P1Sampler.swift`, `git diff` empty said here. A second, mutation cycle M-942 follows the same way: the ratio clause blinded (`paired <= factor * 10`) — predicted RED: both direction-2 pins; GREEN: direction 1.

#### VX-942 — THE PINS

`Tests/VariorumCoreTests/P1SamplerTests.swift` (`.serialized`, tagged `.perf`) drives `P1Sampler` with synthetic bodies under the production bounds (`PerfBenchmarkTests.ratioFactor`, `.queryBudget`). **The instrument:** a body is N equal units of plain CPU work (calibrated once to ~1 ms on the host, so the ratio term is the larger allowance and a ten-fold body is over the budget too), each unit behind a mutex; the CONTENTION is a thread that holds that mutex 1 ms at a time and reopens it for a spun 150 µs — the body then runs only in the gaps, so every sample it meets stretches by about the same factor (~×11.6 measured) whatever its size: the test thread given a fraction of the machine, the trace's shape, forced inside the process and costing no CPU while it holds. **The weather:** the contention arrives at the 21st of the 40 MEASURED samples (each body's first call is its warm-up and is never counted) and stays — on consecutive halves that is exactly "contention only while the large half is measured"; on interleaved pairs it falls on the later ten pairs, both samples alike. It is a function of time, not of which corpus is being read, because a contention that strikes only the large corpus's samples, every time, is indistinguishable from the large corpus costing more — no sampler could tell them apart without going blind to real cost.

| Pin | What it asserts | New sampler | R-942 (old sampler restored) | M-942 (ratio clause blinded to ×30) |
|---|---|---|---|---|
| `contentionArrivingHalfwayNeverReadsAsCorpusCost` (direction 1) | flat bodies; the premise `stretch > 3` (median contended sample over median clean one); the verdict PASSES | green (stretch ×11.6, paired ×1.00) | **RED 5/5** — "Expectation failed: verdict.passes" (the old sampler read the flat probe at 15.07×–28.77×) | green 3/3 |
| `aCorpusProportionalCostIsCaughtOnAQuietMachine` (direction 2) | small N units, large 10N, no contention; the verdict FAILS | green (paired ×10.0) | green 5/5 (×7.6–×10.0 — the old sampler sees a real cost too) | **RED 3/3** — "Expectation failed: !verdict.passes" |
| `aCorpusProportionalCostIsCaughtUnderTheSameContention` (direction 2) | the same, under direction 1's contention (the premise: it met 20 samples); the verdict FAILS | green (paired ×10.0) | green 5/5 | **RED 3/3** |

Load beside the cycles: R-942 7.3–8.9, M-942 5.5–5.9 (1-minute averages; other sessions' builds on the Mac). The logs are kept locally, outside the repo. On the final tree the three pins ran green 3 more times (load 11.8–12.5; stretch ×10.4–×19.7).

#### VX-942 — THE EVIDENCE

**The six printed lines BEFORE** (the old sampler, `6ec46c840`'s tests, the suite alone, load 14.7 → 10.0; a second run at 10.0 → 7.1 read the same within 0.1 ms):

```
P1 renderPost(50 blocks), 1k vs 10k corpus — small: 0.606ms, big: 0.635ms (1.05×) — bound by RATIO ×3.0 at 1.817ms
P1 assembleReading(50 posts), 1k vs 10k corpus — small: 0.841ms, big: 0.749ms (0.89×) — bound by RATIO ×3.0 at 2.524ms
P1 timelinePage(50, keyset), 1k vs 10k corpus — small: 0.550ms, big: 0.926ms (1.68×) — bound by RATIO ×3.0 at 1.650ms
P1 library(limit 50), 100 posts at 1k vs 10k blocks — small: 0.291ms, big: 0.289ms (0.99×) — bound by BUDGET 1.0ms at 1.000ms
P1 tagSubtree(6 tags), 1k vs 10k corpus — small: 1.079ms, big: 1.054ms (0.98×) — bound by RATIO ×3.0 at 3.237ms
P1 autosave(5-block vs 50-block post) — small: 1.782ms, big: 1.781ms (1.00×) — bound by RATIO ×3.0 at 5.347ms
```

**The suite alone ×5 on the final tree** (`68a889ba1`; `swift test --skip-build --filter PerfBenchmarkTests`) — **GREEN 5/5**, `✔ Test run with 6 tests in 1 suite passed` each. Another session's heavy build drove the Mac's load to 121 during run 1; every run's load is beside it.

| Run | Load (1-min, start → end) | Wall | render | reading | timeline | library | tags | autosave |
|---|---|---|---|---|---|---|---|---|
| 1 | 25.1 → **121.5** | 225.6 s | 0.984 / 0.685 ms (0.70×) · paired ×1.01 | 0.98× · ×0.98 | 0.609 / 1.006 ms (1.65×) · ×1.67 | 0.96× · ×1.00 (BUDGET) | 0.99× · ×0.99 | 4.197 / 6.341 ms (**1.51×**) · ×1.03 |
| 2 | 121.5 → 69.9 | 75.1 s | 1.01× · ×1.01 | 1.03× · ×1.03 | 0.582 / 0.978 ms (1.68×) · ×1.68 | 1.00× · ×1.00 (BUDGET) | 0.99× · ×0.99 | 1.00× · ×1.00 |
| 3 | 69.9 → 37.3 | 77.6 s | 0.96× · ×1.01 | 0.96× · ×0.97 | 0.576 / 0.967 ms (1.68×) · ×1.68 | 0.318 / 0.448 ms (**1.41×**) · ×1.00 (BUDGET) | 0.99× · ×1.00 | 1.00× · ×1.00 |
| 4 | 39.0 → 22.6 | 64.3 s | 1.02× · ×1.02 | 1.00× · ×0.99 | 0.575 / 0.965 ms (1.68×) · ×1.68 | 0.99× · ×0.99 (BUDGET) | 0.98× · ×0.99 | 1.00× · ×1.00 |
| 5 | 23.9 → 13.5 | 39.8 s | 1.02× · ×1.02 | 0.99× · ×0.99 | 0.546 / 0.905 ms (1.66×) · ×1.66 | 0.99× · ×1.00 (BUDGET) | 1.00× · ×1.00 | 1.00× · ×1.00 |

(Each cell: the medians' ratio as the line has always printed it · the paired reading the ratio clause now decides on; the binding term is RATIO ×3.0 everywhere except library, BUDGET 1.0 ms, as before.) Run 1 shows the class live under the heaviest load of the day: the medians of the two halves drifted apart (render 0.70×, autosave 1.51×) while the paired readings stayed at ×1.01 and ×1.03. Run 5's six lines, verbatim:

```
P1 renderPost(50 blocks), 1k vs 10k corpus — small: 0.571ms, big: 0.580ms (1.02×) — bound by RATIO ×3.0 at 1.712ms · paired ×1.02 over 20 pairs
P1 assembleReading(50 posts), 1k vs 10k corpus — small: 0.741ms, big: 0.731ms (0.99×) — bound by RATIO ×3.0 at 2.222ms · paired ×0.99 over 20 pairs
P1 timelinePage(50, keyset), 1k vs 10k corpus — small: 0.546ms, big: 0.905ms (1.66×) — bound by RATIO ×3.0 at 1.637ms · paired ×1.66 over 20 pairs
P1 library(limit 50), 100 posts at 1k vs 10k blocks — small: 0.286ms, big: 0.285ms (0.99×) — bound by BUDGET 1.0ms at 1.000ms · paired ×1.00 over 20 pairs
P1 tagSubtree(6 tags), 1k vs 10k corpus — small: 1.017ms, big: 1.018ms (1.00×) — bound by RATIO ×3.0 at 3.050ms · paired ×1.00 over 20 pairs
P1 autosave(5-block vs 50-block post) — small: 1.669ms, big: 1.670ms (1.00×) — bound by RATIO ×3.0 at 5.008ms · paired ×1.00 over 30 pairs
```

**Whole-package runs.** *whole-1* — on `c1a8c234c` (VX-942 and VX-1124 built, VX-1182 not yet; post-merge; default width), load 15.7 → 67.8 (other sessions' builds: 23 `swift-frontend` at the start), wall ~10.5 min: the MCP target **768 tests in 143 suites passed after 95.5 s**; the core target **4,406 tests in 612 suites passed after 547.3 s with 5 known issues** (the Castle `withKnownIssue` pins; 4,406 / 612 = the merged tree's 4,403 / 611 plus `P1SamplerTests`' 3 tests in 1 suite); no `✘` line; 31 `skipped` lines, the env-gated measurement set plus the one `SweepReport(skippedNoHorizon: …)` print; the watchdog never fired. Inside it the perf suite passed under the run's load (every reading paired ×0.95–×2.02; timeline 1.66× by the medians, ×2.02 paired, at 2.7 / 4.5 ms per sample — the run's load), the sampler pins passed (stretch ×12.8), the six VX1110 suites passed. The two whole-package runs on the unit's FINAL tree (VX-1182 included) are OWED (QUIET), below when taken.

*whole-2* — on the final tree (`75882fdfb`, the code of `99f12e0e4`), started 17:01, load 23.8 at the start (12 `swift-frontend`, 1 `xcodebuild` of other sessions) → 48.8 at the stop: **STOPPED BY ME at 17:12:09 for the coordinator's QUIET — OWED, not a failure.** Before the stop: the MCP target **768 tests in 143 suites passed after 96.3 s**; the core target ~8.8 minutes in, **no `✘` line** in 5,872 lines; finished green inside it: `P1SamplerTests` (stretch ×17.5), `postRender…` / `readingAssembly…` / `timelinePage…` (paired ×1.00 / ×1.02 / ×1.59 — timeline's medians 1.83× at 3.7 / 6.8 ms per sample under the run's load), the VX-1110 A1/A2/A3 suites, `ObservationLaneTests`; the rest of the perf suite and the purge suite had not reported. (The launcher's `EXIT 0` line is the wrapper's reading of a signalled child, not a verdict.)

*owed-1 and owed-2* (the orchestrator, after dec3's QUIET OFF at 18:10; `swift test --skip-build` on the final tree's `.build`, each under its own stall watchdog, neither fired): owed-1 18:10:42 → 18:22:24, load 29.97 → 71.23 — MCP 768 / 143 in 95.6 s; core 4,406 / 612 in 600.1 s, 5 known issues, 0 ✘, 31 skipped lines (the env-gated set). owed-2 18:22:35 → 18:34:38, load 84.34 → 51.06 — MCP 768 / 143 in 107.8 s; core 4,406 / 612 in 611.2 s, 5 known issues, 0 ✘. The printed P1 lines, owed-2: render ×0.93 paired (medians 0.67×) · reading ×0.78 (0.81×) · timeline ×1.71 (1.76×) · library ×1.00 (budget-bound) · tags ×0.99 · autosave ×1.00 (1.01×); owed-1's autosave medians read 0.42× while its pairs read ×1.00.

#### VX-1124 — THE FOLD

**Identical or not, read line by line:**
- *The three statement logs* (`VX1110SweepSkipTests.StatementLog`, `VX1110LedgerGroupTests.StatementLog`, `VX1110FamilyScanTests.StatementCapture`): the same class — a lock, an array, `append`, `all` — fed by the same trace closure (every `.statement` event's `expandedSQL`). They differ only in WHERE the trace is registered: SweepSkip and LedgerGroup register it on the store's one connection through a write and leave it for the store's life (SweepSkip through a sync `write`, LedgerGroup through the async one); FamilyScan registers it inside one read and removes it (`db.trace(options: [], nil)`) before reading the plans. The in-memory store is one `DatabaseQueue` connection, so all three see the same statements. **Folded:** `Support/StatementLog.swift` — the class with `record(_:)` (the one trace closure) and `traceStatements(_:)` (register through a write, as SweepSkip did). LedgerGroup now registers through `traceStatements` — the sync write in place of the async one, the same connection at the same moment (before the reconciliation runs); FamilyScan keeps its scoped registration and removal, through `record(_:)`.
- *SweepSkip's `backdateEveryDeletion`* and the shared `vx1110Backdate`: identical, statement for statement (line wrapping only). **Folded** onto `vx1110Backdate`.
- *SweepSkip's `laySeqs(_:horizon:dead:)`* and the shared `vx1110LaySeqs(_:horizon:)`: NOT identical — SweepSkip's is a superset. Given `dead`, its tombstoned rows carry `dead`'s seq expression (`CASE WHEN deleted_at IS NOT NULL THEN dead ELSE live END`) and the rest `1 + (rowid % horizon)`; given `nil` it lays NO seq rows at all (the never-synced store); the shared one is the case where tombstones carry the live expression. Both then set `last_server_seq` to `horizon × 10` and empty the outbox. **Folded, each meaning kept:** `vx1110LaySeqs(_:horizon:publication:)` with `VX1110Publication` — `.everyRow` (the default: the shared helper's SQL text byte for byte, so DrainBound, LedgerGroup and RoundCadence run the same statements), `.tombstonesAt(expr)` (SweepSkip's `CASE` text byte for byte), `.nothing` (SweepSkip's `nil`).
- Both shared helpers moved from `VX1110DrainBoundTests.swift` to `Support/PurgeSweepFixtures.swift` (one internal copy in `Support/`); their callers in DrainBound, LedgerGroup and RoundCadence are unchanged.
- **Not folded, because they differ in meaning (and are not the brief's named copies):** SweepSkip's private `storeDump` compares the outbox WITH its `queued_at` (its pin (a) compares a dump taken after `laySeqs` emptied the outbox), while the shared `vx1110StoreDump` compares the outbox by membership because the trigger's clock is not held; SweepSkip's `FixedHorizonTransport` grants seq 0 and answers the ledger unfiltered, while the shared `VX1110RecordingPurgeTransport` grants increasing seqs, filters by `since` and counts calls. The shared transport and dump stay in DrainBound (they are not copies). Seen and left: other suites collect statements with their own inline `db.trace` closures (`VersionsInCompareTests`, `SearchGatheringScopeTests`, `MCPRowReachTests`, `JournalPrivateFacesTests`, `PrivateMarkFactsTests`, `LeavingSavepointTests`) — outside the three named here.

**The parity proof.** `git diff -U0` of the four touched suites: **0** added or removed lines carrying `#expect`, `#require` or `Issue.record`; the only added lines are the ten call sites (`StatementLog()` + `record`, `traceStatements`, `vx1110Backdate`, `vx1110LaySeqs(…, publication: …)`). The six suites (`swift test --skip-build --filter 'VX1110(DrainBound|FamilyScan|LedgerGroup|RoundCadence|RoundCalls|SweepSkip)Tests'`), both post-merge:
- BEFORE (`6ec46c840`'s test files; load 17.2): `✔ Test run with 33 tests in 6 suites passed after 5.066 seconds.`
- AFTER (the fold; load 13.9): `✔ Test run with 33 tests in 6 suites passed after 6.004 seconds.`

**The sentence** (`App/Variorum/Shared/SyncSession.swift`, `configure`, between the engine's construction and the janitor's), four whole-line `//` comments, no code token touched:

```
// The engine and the janitor are composed on this ONE transport object, and must stay so: a
// round's challenge signer is built on the engine's transport and its nonces are spent on the
// janitor's calls, so a second transport would present one server's nonces to another
// (SyncRoundContext.swift).
```

**The comment-only proof**, command and output (run on the commit that lands it, `origin/main` fetched first): `diff <(git show origin/main:App/Variorum/Shared/SyncSession.swift | grep -v '^[[:space:]]*//') <(grep -v '^[[:space:]]*//' App/Variorum/Shared/SyncSession.swift)` prints nothing, exit 0. The whole `App/Variorum/Shared/` delta against `origin/main` is this one file, 4 insertions, 0 deletions.

#### VX-1182 — THE FOLD

**Read first:** VX-978's merged record (FOR A LATER READER, THE UNIT RECORD, ROUND 1 — THE DISPOSITIONS, ROUND 1 FIX PASS) — the purge suite's queue pin (P-B) proves ORDER under a REFILLING default-priority backlog, and its exit pin's witness and waits are event waits off the pool under the harness's one bound.

**The bound.** `HeldValues<Bool>.defaultBound` was read at five sites of `PurgeSweepTeardownTests` for waits that are not observations (the park, the late arrival, the witness's watch and its verdict ×2, the probe). **Now:** `harnessEventBound` (30 s, a top-level `let` in `Support/ObservationLane.swift` beside `observationLanePriority`, its doc the old one widened to every event wait) — the purge suite reads it at those sites, and `HeldValues.defaultBound` reads it too, so both say the same number.

**The two backlogs — NOT identical, and the difference matters (each meaning kept):**
- `ObservationLaneTests.Backlog(seconds:)` — ONE-SHOT: `ceil(seconds / 0.05) × cores` blocking 50 ms slices, then one probe that records its wait; read by `probeHasStarted` and the POLLED `probeWait()` (10 ms sleeps on the caller's task — the lane).
- `PurgeSweepTeardownTests.RefillingBacklog(hopSeconds:)` — REFILLING: `cores × (1 + ceil(hop / 0.05))` slices, each re-posting itself until `stop()` or four hops; one probe that records its start instant and signals a semaphore; read by `probe()`, an EVENT wait off the pool. VX-978's step 1.4 is why the shapes differ: a one-shot backlog drains before the sweep's SECOND hop is enqueued and cannot model it.
- **Folded:** `Support/ForcedBacklog.swift` — `ForcedBacklog(.oneShot(seconds:))` and `ForcedBacklog(.refilling(hopSeconds:))`, each case building exactly its original's slices, cap and order (the slices, then `posted`, then the probe); one probe job for both (it stores its start instant and signals — the one-shot's wait is computed from that instant, the same quantity); both readers kept (`probeHasStarted` / polled `probeWait()` for the lane pin, the event-wait `probe()` for P-B), so WHEN the backlog refills and WHO waits on the pool are unchanged for each suite. `awaitSignal(_:within:)` (the event wait off the pool) moved with it from the purge suite, unchanged in text — the backlog's `probe()` needs it.

**The parity proof.** `git diff -U0` of the two suites: **0** added or removed lines carrying `#expect`, `#require` or `Issue.record`; the added lines are the two constructions (`ForcedBacklog(.oneShot …)`, `ForcedBacklog(.refilling …)`) and the five bound sites (`harnessEventBound`). The count lines, BEFORE on `c1a8c234c`'s binary and AFTER on the fold (load 72.4 → 27.0 across the six runs, another session's build beside them):
- together (`--filter 'ObservationLaneTests|PurgeSweepTeardownTests'`): BEFORE `✔ Test run with 5 tests in 2 suites passed after 6.143 seconds.` · AFTER `✔ Test run with 5 tests in 2 suites passed after 5.894 seconds.`
- `ObservationLaneTests` alone: BEFORE `✔ Test run with 1 test in 1 suite passed after 2.188 seconds.` · AFTER `✔ Test run with 1 test in 1 suite passed after 2.196 seconds.`
- `PurgeSweepTeardownTests` alone: BEFORE `✔ Test run with 4 tests in 1 suite passed after 3.741 seconds.` · AFTER `✔ Test run with 4 tests in 1 suite passed after 3.696 seconds.`

**The teeth check R-1182 (named before it starts; the fold is committed first).** A fold of a timing helper can keep the count and lose the teeth, so the two pins that depend on the backlog are re-run red on the folded tree: `Support/ObservationLane.swift`'s `observationLanePriority` set to `.medium` (the tests' own priority — VX-926's R-L, which VX-978's R-B also reduces to for the sweep's start). Predicted RED: `ObservationLaneTests.aHeldObservationOnTheLaneIsHeardWhileThePoolsQueueHoldsABacklog` (the values arrive after the probe) and `PurgeSweepTeardownTests.theSweepsReadParksAheadOfTheRunsQueue` (the read parks after the probe); GREEN: the purge suite's other three tests. Restore with `git restore --staged --worktree Tests/VariorumCoreTests/Support/ObservationLane.swift`, `git diff` empty said here.

**R-1182's result (on `99f12e0e4`'s fold; load 20.8 and 17.1):** **RED exactly the two predicted pins, 2 of 2** — `aHeldObservationOnTheLaneIsHeardWhileThePoolsQueueHoldsABacklog`: "Expectation failed: !probeBeforeInitial" and "!probeBeforeUnstar" (the values arrived after the probe the shared one-shot backlog posted); `theSweepsReadParksAheadOfTheRunsQueue`: "Expectation failed: parkedAt != nil && probe != nil && parkedAt! < probe!.startedAt" (the read parked after the probe the shared refilling backlog posted; the case took 10.2 s, the backlog's four-hop cap); the purge suite's other three tests GREEN (`aLockLanding…`, `theLockRoads…`, the exit pin's 5 cases); `✘ Test run with 5 tests in 2 suites failed … with 3 issues` both times — red, not hung. Restored: `git diff` EMPTY, `git status --porcelain` empty; rebuilt, `✔ Test run with 5 tests in 2 suites passed after 5.830 seconds.`

#### UNIT 1 — THE DISPOSITIONS

| Member | Disposition |
|---|---|
| **VX-942** | **FIXED** (`9a12fc95e`) — the mechanism: the two halves were sampled in consecutive windows and a loaded run moved the test thread onto the efficiency cores for one window only (THE TRACE). The fix: interleaved pairs, the ratio clause read as the median of the pairs' own ratios; the bounds' values unchanged. Pins: `P1SamplerTests` — direction 1 red on old by R-942 5/5; direction 2 (×10 cost, with and without the same contention) red under M-942 3/3. Evidence: the trace (WHOLE: old 10 fails in 80 rounds → paired 0, max 2.03×) · the suite alone ×5 green · whole-1 green; the two final-tree whole runs OWED (QUIET) |
| **VX-1124** | **FIXED** (`fac1d319b`, `46f4cf408`) — debt, no bug class: the three statement logs and SweepSkip's two private helpers folded into `Support/` (the seq-laying helper a superset — its meaning kept by `VX1110Publication`); zero expectation lines changed; 33 tests in 6 suites before and after. The sentence at `SyncSession.configure`: four `//` lines, the comment-stripped diff empty |
| **VX-1182** | **FIXED** (`99f12e0e4`) — debt: `harnessEventBound` is the one name for the harness's event bound, `HeldValues.defaultBound` reads it; the one-shot and refilling backlogs are one helper with both shapes kept; zero expectation lines changed; 5 tests in 2 suites before and after; R-1182 reds both backlog pins 2/2 on the folded tree |

#### UNIT 1 — FOR THE ORCHESTRATOR

- **No STOP was hit.** Nothing under `Sources/` (`git diff --stat origin/main...HEAD -- Sources Package.swift` empty); the whole `App/Variorum/Shared/` delta is the four `//` lines (the proof in THE FOLD); no bound's value moved — 3.0 and 1 ms are the same numbers, now NAMED (`PerfBenchmarkTests.ratioFactor`, and `queryBudget` widened from `private` to internal) so the policy pins hold the production values instead of copies. Nothing written to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md` or `notes/AppSpecRecord.md`.
- **One reading of the brief I made, for you and the reviewer to check — the injected contention is a function of TIME, not of which corpus is read.** The brief's direction 1 says "contention injected only while the large half is measured". Read per sample (every large sample contended, every small one clean), no sampler can pass it without going blind: that weather is indistinguishable from the large corpus costing more, which is exactly what direction 2 must catch. So the pin's contention arrives at the 21st of 40 measured samples and stays — on the old sampler that IS the whole large half; on pairs it falls on the later ten pairs, both samples alike. The trace says this is the real shape (the placement changed between the two windows, not per corpus). If you read the brief the other way, this is the line to rule on.
- **The decision's one change, stated for the reviewer:** the old `large ≤ max(small × 3, 1 ms)` is `large/small ≤ 3 OR large ≤ 1 ms`; the new decision is `pairedRatio ≤ 3 OR largeMedian ≤ 1 ms`. Only the ratio clause's estimator changed; the budget clause reads the same median it always did. A budget-bound probe (library) can now pass with its large median over 1 ms when its pairs read ≤ 3× — the ratio clause, read on the pairs, deciding as it always could.
- **`origin/main` moved after M0** to `304faf74a` (one notes-only commit, the VX-1162 handoff file). Not merged — no instruction; the gate's merge-in takes it.
- **Seen, not acted on (outside the brief's named copies):** six other core suites collect statements with their own inline `db.trace` closures (listed in THE FOLD); SweepSkip's private `storeDump` and `FixedHorizonTransport` differ in meaning from the shared ones and stay.
- **For unit 2 (VX-941):** the perf flake's trace saw little off-CPU time and no correlation with the fails, so SQLite's allocator mutex is not what moved the P1 pins; the trace's per-sample CPU-time and core-number instrument (described in THE TRACE) is reusable if unit 2 wants a per-query reading.
- **For unit W (VX-1180):** the trace ran at the default width; the pairing does not depend on the width (it gives both halves the same weather whatever the weather is).

#### UNIT 1 — SELF-ASSESSMENT (how I would attack this diff)

- *The sampler pins are timing pins.* Their contention is a sleeping holder and a SPUN 150 µs gap; if the holder is descheduled during its gap, the gap lengthens and the stretch weakens. Measured: ×10.4–×27.6 alone, ×12.8 inside a loaded whole run (load ~60); the premise asserts > 3 so a weak contention fails loudly as a premise, never as a false verdict.
- *Calibration under load.* The body's unit count is calibrated from the quickest of five runs; a calibration that lands on an efficiency core gives a smaller body on a performance core (~0.4 ms) — still ratio-bound for direction 1 under contention (the contended medians are far over 1 ms) and still over the budget ten-fold for direction 2.
- *The paired reading under heavy additive waits.* If EVERY sample of both halves waited the same long additive stretch, a ten-fold cost would compress toward 1×; the trace's weather is mostly multiplicative (an efficiency core is slower, not idle), and the injected contention is multiplicative by construction (the holder's duty cycle), so direction 2 holds — but the pin does not prove the additive case, and no wall-clock estimator could.
- *The printed line grew.* Every old field is still printed in its old order and format; the paired reading is appended. No tool parses the line (`grep` of `Tools/`, `.claude/`, `notes/`).
- *VX-1182's backlog.* One probe implementation now serves both shapes; the one-shot's wait is computed from the probe's start instant instead of inside the probe — the same quantity; R-1182 shows both pins still red when the lane is taken away.

#### UNIT 1 — THE ORCHESTRATOR'S ADJUDICATION (2026-12-03, repo-first)

Verified by spot-check, not trusted: the tip `218782c96` is pushed and clean; `git diff --stat origin/main...HEAD -- Sources Package.swift App` names only `App/Variorum/Shared/SyncSession.swift` (+4), and its comment-stripped diff against `origin/main` is EMPTY; `ratioFactor = 3.0` and `queryBudget = 1 ms` keep their values (autosave's `.milliseconds(1)` floor as before); the only removed expectation line in a pre-existing test is `PerfBenchmarkTests`' one `#expect(`, which moved into `expectFlat`'s verdict (`#expect(verdict.passes, …)`) — every other suite's expectation text is unchanged.

- **A-984-6 — the direction-1 contention is a function of TIME, not of which corpus is read: ACCEPTED as the faithful model.** The traced mechanism is the scheduler moving the thread between core classes over time (the large window 66% on efficiency cores in the failing rounds), which is a condition of WHEN a sample runs. A contention keyed on the corpus itself is indistinguishable from real corpus cost, so no sampler could pass it without going blind (direction 2's very point). The brief's "only while the large half is measured" was written against the old sampler's consecutive halves, and the pin honours it there (R-942 red 5/5 with the contention covering the whole large half).
- **A-984-7 — a budget-bound probe can now pass with its large median over 1 ms when its pairs read ≤ 3×: ACCEPTED, and it is not a loosened budget.** Old: `large ≤ max(small × 3, 1 ms)`. New: `pairedRatio ≤ 3 OR largeMedian ≤ 1 ms`. When the large median is over 1 ms, both forms are decided by the ratio clause; the change is only that the ratio is read on interleaved pairs. Neither bound's value moved; direction 2's pins (a ×10 body caught with and without contention, M-942 red 3/3) are the teeth A-984-3 required. Named here so the ladder reads it as a decision.
- **The owed evidence:** the two final-tree whole-package runs (`swift test --skip-build` on the built final tree) were stopped by the machine-wide quiet (dec3's QUIET NOW, 17:12) and are OWED; the orchestrator runs them after "QUIET OFF" and fills row 942-4 and the whole-runs paragraph. Main has since moved one notes-only commit (`304faf74a`); the gate's merge-in takes it.
- **Unit 1 is CLOSED pending those two runs and the ladder.**

### UNIT 2 BRIEF — SQLite's memory-statistics mutex, measured (VX-941)

**The unit.** A measurement and a page of options for the author. NOTHING lands: no product line, no `Package.swift` line, no test-process tweak (A-984-1). The deliverable is this unit's record. Entirely headless.

**The claim to test.** In one idle whole-core run's stack sample (VX-926, F-U3-1), about 55% of the cooperative-pool threads' samples sat in `__psynch_mutexwait`, nearly all under `sqlite3Malloc` / `sqlite3_free` — the shape of SQLite's global memory-statistics mutex, which serializes every allocation across connections while statistics are on. Inferred from the stack; the build's setting was never read.

**Required reading, yourself:** CLAUDE.md and the canon it loads · this record's KICKOFF, THE UNITS (A-984-1, A-984-2), ENVIRONMENT TRAPS and this brief · `notes/SessionResiliencyProtocol.md` · in `notes/plans/fixes/vx-926-test-flakes.md`: the U3 record's measurements table and F-U3-1 · `Sources/VariorumCore/Persistence/AppDatabase.swift` (how the store opens its pool and its queue; READ ONLY) · `Package.swift` and the SQLCipher and GRDB checkouts' own manifests under `.build/checkouts/` (how the library is compiled).

**The build gate (added at the spawn, 2026-12-03):** this unit opens during a machine-wide quiet the stage coordinator holds for another effort's merge gate, and the orchestrator then owes unit 1's two whole-package runs on this worktree's `.build`. So: **read and plan first; no build, no run, no edit to any tracked file until the orchestrator's message says "BUILD GO".** After BUILD GO, every build and run of yours uses its own scratch path — `swift test --scratch-path scratchpad/build-941 …` (gitignored) — never the worktree's `.build`, so unit 1's built products stay as tested.

**Steps.**
1. *Read the setting, do not infer it.* `PRAGMA compile_options` from a connection the test target opens (does it list `DEFAULT_MEMSTATUS=0`?), and the SQLCipher package's compile flags. Say what the linked library actually does at the first open.
2. *Who else reads the statistics.* Grep `Sources/`, GRDB's checkout and the app for `sqlite3_memory_used`, `sqlite3_status`, `sqlite3_soft_heap_limit`, `sqlite3_memory_highwater`, `releaseMemory` and SQLCipher's own memory-security wrapper. Turning statistics off makes those read zero or do nothing; list every reader and what it would lose.
3. *The instrument.* `sqlite3_config` is C-variadic and must run before the process's first `sqlite3_initialize`, so the off arm needs a small C shim that runs at load. It is a LOCAL, UNCOMMITTED instrument (a scratch C file and, if a target is needed, a local edit of `Package.swift`): name it in LIVE STATUS before making it; it is gone before the unit closes, with `git status --porcelain` clean and `git diff origin/main...HEAD -- Sources Package.swift Tests App` empty, both said in the record.
4. *Measure, statistics on against off, interleaved (on, off, on, off) so the machine's load is comparable.* For each whole-package run: the wall · user and system CPU (`/usr/bin/time -l`) · a three-second `sample` at about +45 s with the share of pool-thread samples in `__psynch_mutexwait` under SQLite's allocator · `uptime` at start and end and the count of other build and test processes. **This Mac is shared and loaded; every number carries its load, and a wall time alone proves nothing today — the sample share and the CPU seconds are the sturdier readings.**
5. *The product's shape, separately.* The app holds one writer and a small reader pool, not twelve test connections. Measure one probe shaped like it: the perf suite alone (one connection), and the same bounded queries from three or four concurrent readers on one on-disk keyed store, statistics on against off. Say plainly whether the app would feel anything.
6. *Write her the options, each with its number and its cost:* leave it · off for test processes only (where would that line live, and is it honest to test a build the app does not run?) · off in the store's init (the first open's ordering constraint, what step 2's readers lose, the phone). No recommendation is built; the orchestrator carries the page to her.

**An honest "there is no lever here" is a complete outcome** — if the setting is already off, or off changes nothing measurable, say so with the numbers and stop.

**What you return:** the setting as read · the readers list · the table (four runs, plus the product-shaped probe) · the options page · the clean-tree lines · the tip SHA (the record's commits only).

### UNIT 2 RECORD

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** the product probe's four-reader THROUGHPUT on/off is not settled — today's load swamps it in both arms; its self-samples bound it instead, and about 10 minutes of quiet would settle it (FOR THE ORCHESTRATOR). The scratch build, the probe store and the runs' logs are KEPT under the ignored `scratchpad/` pending that decision (not deleted). F-941-1 (an exit-time crash, seen once) is recorded and not traced further. Nothing landed (A-984-1); everything else in the brief is done.

**HOLD (18:13) — RELEASED 18:42** (the orchestrator's 18:43 message: BUILD GO, and unit 1's owed runs on `.build` finished at 18:34). The machine is not quiet (another effort's hosted window, other headless builds): ordinary background load, recorded beside every run.

**Instrument state: out of the tracked tree; its copies under the ignored `scratchpad/`** — I-1 (`scratchpad/vx941-shim/`), I-3 (`scratchpad/vx941/drafts/ZZVX941MemstatProbe.swift`), I-4 (`scratchpad/vx941/share.py`), I-5 (`scratchpad/vx941/run.sh` + `launch.sh`). **Runs of mine alive: none** (the last, R12, ended 19:36). **Window state: CLOSED at 18:52** (open 18:44–18:52 for my build only): `Package.swift` restored (`git diff --quiet Package.swift`), the probe file removed from `Tests/` (its byte-identical copy is the draft), `git status --porcelain` empty. Every run from here is `--skip-build` on `scratchpad/build-941`. No revert (this unit has none — it lands nothing).

**The build (941-3):** `swift build --build-tests --scratch-path scratchpad/build-941 --jobs 6` — **Build complete! (113.84 s)**, 18:49:59 → 18:51:56, load 88.4 → 36.0. This toolchain's SwiftPM uses the Swift Build backend: each test target is its own bundle (`VariorumCoreTests.xctest`, `VariorumMCPTests.xctest`), so the shim is linked into both, as I-2 planned. Three failed attempts before it, each recorded: (1) and (2) the shim's `#include <SQLCipher/sqlite3.h>` pulled in the framework's umbrella header, which imports Foundation, and a plain C file cannot build that, so the shim now declares `sqlite3_config` and `SQLITE_CONFIG_MEMSTATUS` (9) itself (the second attempt re-ran the unedited file); (3) the probe's ids struct was `private` (now internal) and its `Tag` ambiguous with Testing's (now `VariorumCore.Tag`). **The binding check, `nm -m` on both bundles:** `_sqlite3_config (from SQLCipher)` — the same image `_sqlite3_open_v2` binds to — and `_vx941_memstatus_ctor` present in each.

**Environment facts read during the hold (they shape I-4 and I-5):** this Mac has no `setsid(1)`, so `launch.sh` starts the run through `perl -MPOSIX -e 'POSIX::setsid(); exec …'` — a new session the caller's shell cannot take down; `/usr/bin/time -l -o FILE` works, so the rusage report stays out of the test log; the shipped SQLCipher binary keeps its local symbols (`sqlite3Malloc`, `pcache1Fetch`, `pthreadMutexEnter` are in its own symbol table), so `sample` names those frames without the dSYM.

**The orchestrator's answers at BUILD GO (18:12), as given:** split the waits by caller and report "the lever removes X of Y"; the windows accepted as planned, no `swift build` on `.build` while one is open (LIVE STATUS is the contract); the build's weight fine at `--jobs 6`; option 3's constraint stated exactly that plainly — it is her decision what to build.

| Step | What | Status |
|---|---|---|
| 941-0 | Read the brief's sections, the VX-926 U3 record (its measurements and F-U3-1), `AppDatabase.swift`, `Package.swift`, the GRDB and SQLCipher manifests; plan | DONE (this commit) |
| 941-1a | The setting AS COMPILED, read from the linked binary (both platform slices) | DONE — "THE SETTING" below: statistics ON (`bMemstat` = 1) |
| 941-1b | The setting AT RUNTIME, from connections the test target opens (`PRAGMA compile_options`, the readers' values) | DONE — R0 (18:52): ON by default (2,905,456 bytes, 12,823 allocations counted); the off arm took (`sqlite3_config` → 0; both read 0); "THE RUNTIME READ" below |
| 941-2 | Every reader of the statistics, and what off would cost each | DONE by grep and by cross-reference in the binary — "THE READERS"; `sqlite3_db_status` checked in R0: identical counters with statistics off; the two ungated suites that read it (`SearchP1Tests`, `SearchTagListingTests`) green in both off whole runs |
| 941-3 | The instrument (named in THE PLAN before it exists) | DONE — built 18:51 on `scratchpad/build-941`; the window open 18:44–18:52 and CLOSED; the binding checked with `nm -m` (above) |
| 941-4 | Whole package, statistics on / off / on / off | DONE — R1–R4, 18:54–19:25, all green; on: 57–76% of the database threads' samples wait, 97–99% of it the statistics mutex, sys CPU 1,100–1,853 s; off: 0–10% residual (mostly page-cache), sys CPU 24–34 s (the table below) |
| 941-5 | Product shape: the perf suite alone on / off / on / off · the four-reader keyed on-disk probe on / off / on / off | DONE — R5–R8 (one connection): read probes unchanged, autosave about 4% faster off; R9–R12 (keyed pool): one reader unchanged; four-reader throughput follows the load in both arms (NOT readable today), the self-samples bound the lever at 4.8–7.5% of reader time; F-941-1 seen once (R10) |
| 941-6 | The options page, with the numbers | DONE — "THE OPTIONS" below; no recommendation built |
| 941-7 | Teardown: instrument gone, `git status --porcelain` empty, `git diff 10527f37e..HEAD -- Sources Package.swift Tests App` empty | DONE (checked 19:38, on the tree this commit records): `git status --porcelain` shows only this record (empty once committed); `git diff 10527f37e..HEAD -- Sources Package.swift Tests App` EMPTY, with no commit since `10527f37e` touching those paths; `git diff origin/main...HEAD` over them names only unit 1's 14 files; no `ZZVX941` file in `Tests/`; `Package.swift` byte-identical to HEAD. The ignored scratch copies are KEPT pending the quiet-window decision (FOR THE ORCHESTRATOR) |

#### VX-941 — THE SETTING (step 1; the compiled half and the runtime half both read)

- **What links, and where its flags live.** `SQLCipher.swift` 4.18.0 is a BINARY target: its manifest is one `binaryTarget` pointing at Zetetic's prebuilt `SQLCipher.xcframework` (checksum-pinned). No manifest in the graph compiles SQLite — the GRDB fork's defines (`SQLITE_HAS_CODEC`, `SQLCipher`, `SQLITE_ENABLE_FTS5`, `SQLITE_ENABLE_SNAPSHOT`) govern GRDB's own Swift compile only, and the root `Package.swift` says nothing about SQLite's compile. So "the SQLCipher package's flags" are whatever Zetetic compiled in, readable only from the binary. Inside: SQLite **3.53.4** (the version string in the binary).
- **The compile-option table** (the binary's strings): `THREADSAFE=1` · `MUTEX_PTHREADS` · `SYSTEM_MALLOC` · `ENABLE_MEMORY_MANAGEMENT` · `HAS_CODEC` · `TEMP_STORE=2` · `DEFAULT_CACHE_SIZE=-2000` · `DEFAULT_WAL_SYNCHRONOUS=1` · `MAX_WORKER_THREADS=8` and the rest; **no `DEFAULT_MEMSTATUS` entry**, so upstream's default (1) stands. Both slices the apps use (macOS arm64/x86_64, iOS arm64) carry the same list for the entries checked.
- **The compiled initial value, read from the data section, not inferred.** `_sqlite3Config` (macOS arm64 slice `0x1182c0`; iOS arm64 slice `0x11f7a8`) begins `00000001 01010101 00000100 7ffffffe 00000000 000004b0 00000028` on both: `bMemstat` 1 · `bCoreMutex` 1 · `bFullMutex` 1 · `bOpenUri` 1 · `bUseCis` 1 · `bSmallMalloc` 0 · `bExtraSchemaChecks` 1 · `mxStrlen` 0x7ffffffe · `neverCorrupt` 0 · `szLookaside` 1200 · `nLookaside` 40 — upstream's `Sqlite3Config` field order with every field at its known default, so the first word is `bMemstat`. **Statistics are ON at the first open, on the Mac and on the phone.**
- **Nobody changes it before the first open.** SQLCipher has no load-time initializer (no `__mod_init_func` / `__init_offsets` section). Inside `sqlite3_initialize` the library calls `sqlite3_config` only to install the default allocator, SQLCipher's allocator wrapper (`sqlcipher_init_memmethods`) and the default page cache — never `SQLITE_CONFIG_MEMSTATUS`. `sqlite3_config` appears nowhere in `Sources/`, `App/`, `Tests/` or GRDB's checkout.
- **The mechanism, read in the arm64 disassembly.** `sqlite3Malloc`: when `bMemstat` is set it enters `mem0.mutex`, rounds the size, updates the high-water mark, checks the soft limit, calls `xMalloc` (SQLCipher's wrapper, then the system `malloc`) INSIDE the mutex, reads `xSize`, bumps the counters and leaves; when clear it tail-calls `xMalloc` with no lock. `sqlite3_free`: when set it enters `mem0.mutex`, reads `xSize`, lowers the counters and calls `xFree` (the system `free`) INSIDE the mutex; when clear it calls `xFree` directly. **So with statistics on, every SQLite allocation and free in the process, from every connection, runs the system allocator inside one global mutex** — F-U3-1's shape, now read rather than inferred from a stack. GRDB opens every connection in multi-thread mode (`SQLITE_OPEN_NOMUTEX`, `SerializedDatabase`), so no per-connection mutex sits in these paths to be confused with it.
- **SQLCipher's allocator wrapper** (`sqlcipher_mem_malloc` / `_free` / `_realloc`) takes no lock and reads no statistics; it mlocks, wipes and munlocks only while `sqlcipher_mem_security_on` is set (zero-initialized; Zetetic's API page: `cipher_memory_security` "Due to performance impact, this feature is disabled by default"; nothing in the repo issues it).
- **A second global mutex in the same build, which this lever does NOT remove.** `ENABLE_MEMORY_MANAGEMENT` puts every connection's page cache into ONE group under one global mutex (upstream `pcache1.c`, `pcache1Init`: "Always use a unified cache (mode-2) if ENABLE_MEMORY_MANAGEMENT"; "Mode 2 requires a mutex in order to be threadsafe … its mutex is SQLITE_MUTEX_STATIC_LRU"). Page fetches and unpins take it. So the measurement attributes each mutex wait by the CALLER of `sqlite3_mutex_enter` — `mem0` (under `sqlite3Malloc` / `sqlite3_free`) versus the page-cache group (under `pcache1*`) — never just "under SQLite".
- **THE RUNTIME READ (R0, 18:52; `swift test --skip-build --scratch-path scratchpad/build-941 --filter theSettingAtRuntime`, `VX941_PROBE=1`; load 21.5 / 19.1, one other `xcodebuild` at the first):** after an in-memory open and a keyed on-disk open, in one process each —

  | Arm | `sqlite3_config` rc | `sqlite_version()` · `cipher_version` | `sqlite3_memory_used()` · high-water | MALLOC_COUNT | `compileoption_used("DEFAULT_MEMSTATUS")` | `sqlite3_db_status` CACHE_HIT / MISS (memory · disk) |
  |---|---|---|---|---|---|---|
  | on (default) | not asked | 3.53.4 · 4.18.0 community | 2,905,456 · 2,905,456 | 12,823 | 0 | 4539 / 0 · 5 / 20 |
  | off (`VX941_MEMSTATUS=0`) | **0** (`SQLITE_OK`) | the same | **0 · 0** | **0** | 0 | 4539 / 0 · 5 / 20 — identical |

  `PRAGMA compile_options` (byte-identical in both arms): `ATOMIC_INTRINSICS=1, COMPILER=clang-17.0.0, DEFAULT_AUTOVACUUM, DEFAULT_CACHE_SIZE=-2000, DEFAULT_FILE_FORMAT=4, DEFAULT_JOURNAL_SIZE_LIMIT=1048576, DEFAULT_MMAP_SIZE=0, DEFAULT_PAGE_SIZE=4096, DEFAULT_PCACHE_INITSZ=20, DEFAULT_RECURSIVE_TRIGGERS, DEFAULT_SECTOR_SIZE=4096, DEFAULT_SYNCHRONOUS=2, DEFAULT_WAL_AUTOCHECKPOINT=1000, DEFAULT_WAL_SYNCHRONOUS=1, DEFAULT_WORKER_THREADS=0, DIRECT_OVERFLOW_READ, ENABLE_COLUMN_METADATA, ENABLE_DBSTAT_VTAB, ENABLE_EXPLAIN_COMMENTS, ENABLE_FTS3, ENABLE_FTS3_PARENTHESIS, ENABLE_FTS4, ENABLE_FTS5, ENABLE_LOAD_EXTENSION, ENABLE_MEMORY_MANAGEMENT, ENABLE_PREUPDATE_HOOK, ENABLE_RTREE, ENABLE_SESSION, ENABLE_SNAPSHOT, ENABLE_STAT4, ENABLE_UNLOCK_NOTIFY, EXTRA_INIT=sqlcipher_extra_init, EXTRA_SHUTDOWN=sqlcipher_extra_shutdown, HAS_CODEC, MALLOC_SOFT_LIMIT=1024, MAX_ATTACHED=10, MAX_COLUMN=2000, MAX_COMPOUND_SELECT=500, MAX_DEFAULT_PAGE_SIZE=8192, MAX_EXPR_DEPTH=1000, MAX_FUNCTION_ARG=1000, MAX_LENGTH=1000000000, MAX_LIKE_PATTERN_LENGTH=50000, MAX_MMAP_SIZE=0x7fff0000, MAX_PAGE_COUNT=0xfffffffe, MAX_PAGE_SIZE=65536, MAX_SQL_LENGTH=1000000000, MAX_TRIGGER_DEPTH=1000, MAX_VARIABLE_NUMBER=99999, MAX_VDBE_OP=250000000, MAX_WORKER_THREADS=8, MUTEX_PTHREADS, SOUNDEX, SYSTEM_MALLOC, TEMP_STORE=2, THREADSAFE=1, USE_URI` — no `DEFAULT_MEMSTATUS`. **What the linked library does at the first open: counts every allocation under `mem0.mutex`.** The instrument's off arm takes (rc 0, both counters 0), and the per-connection pager counters four suites read do not depend on the statistics.

**External facts (the unit's one Sonnet lookup, read-only; verbatim, source named):**
- sqlite.org, `c3ref/c_config_covering_index_scan.html`, SQLITE_CONFIG_MEMSTATUS: "When memory allocation statistics are disabled, the following SQLite interfaces become non-operational: sqlite3_hard_heap_limit64(), sqlite3_memory_used(), sqlite3_memory_highwater(), sqlite3_soft_heap_limit64(), sqlite3_status64(). Memory allocation statistics are enabled by default unless SQLite is compiled with SQLITE_DEFAULT_MEMSTATUS=0 in which case memory allocation statistics are disabled by default."
- sqlite.org, `compile.html`, Recommended Compile-time Options: "SQLITE_DEFAULT_MEMSTATUS=0. This setting causes the sqlite3_status() interfaces that track memory usage to be disabled. This helps the sqlite3_malloc() routines run much faster, and since SQLite uses sqlite3_malloc() internally, this helps to make the entire library faster." And under SQLITE_DEFAULT_MEMSTATUS: "The default value is 1 … the SQLITE_MAX_MEMORY compile-time option [is] non-functional when memory usage tracking is disabled."
- sqlite.org, `c3ref/db_status.html`: does not mention memory statistics — so `sqlite3_db_status` is checked empirically in the off arm (THE READERS).

#### VX-941 — THE READERS (step 2)

Searched for `sqlite3_memory_used`, `sqlite3_status`, `sqlite3_soft_heap_limit`, `sqlite3_hard_heap_limit`, `sqlite3_memory_highwater`, `releaseMemory`, `release_memory`, the `soft_heap_limit` / `hard_heap_limit` pragmas, `cipher_memory_security`, `cipher_status`, `sqlite3_config`, `MEMSTATUS`, `sqlite3_db_status`.

| Reader | Where | What statistics OFF would cost it |
|---|---|---|
| Variorum's own code | `Sources/` (Core, MCP, MCPSocket), `App/` (Mac, `Shared/`, the phone), `Tools/`, `Server/` | none found — nothing to lose |
| Four measurement suites | `sqlite3_db_status(… CACHE_HIT / CACHE_MISS …)` in `SearchP1Tests`, `SearchForkMeasurementTests`, `SearchTagListingTests`, `SearchGatheringScopeMeasurementTests` | nothing: per-connection pager counters, not among the five interfaces SQLite names — R0 read them IDENTICAL with statistics off (4539 / 0 in memory, 5 / 20 on disk, both arms). In the off whole runs (R2, R4), `SearchP1Tests` and `SearchTagListingTests` pass; the other two are env-gated measurement suites, skipped in every ordinary run in both arms |
| GRDB 7.11.1+sqlcipher.1 | none of the statistics interfaces; `releaseMemory()` / `releaseMemoryEventually()` call `sqlite3_db_release_memory` per connection (on iOS also at memory warnings and backgrounding) | nothing — a per-connection cache shrink, not a statistics read |
| SQLCipher 4.18.0 itself (callers found by cross-reference in the arm64 disassembly) | `sqlite3_soft_heap_limit64` / `_hard_heap_limit64` only from `sqlite3Pragma` (the two heap-limit pragmas, which nothing issues); `sqlite3_release_memory` only from `sqlite3MallocAlarm` (which fires only under a soft limit) and the soft-limit setter; `sqlite3_status64` only from the `sqlite3_status` wrapper; the allocator wrapper reads no statistics | nothing today |

**So what off loses:** the five interfaces read zero or stop enforcing, and `SQLITE_MAX_MEMORY` stops working. Nothing in the graph reads or sets any of them today. The cost is a future one: a memory readout or a heap cap would need statistics back.

#### VX-941 — THE PLAN (written during the quiet; every step below waits for BUILD GO)

**The instrument, named before it exists (all local, all uncommitted; gone at 941-7):**
- **I-1** `scratchpad/vx941-shim/vx941_memstatus.c` + `scratchpad/vx941-shim/include/vx941_memstatus.h` (gitignored): one `__attribute__((constructor))` that, ONLY when the environment carries `VX941_MEMSTATUS=0`, calls `sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0)` against SQLCipher's own header and records the return code (an exported `vx941_memstatus_config_rc()`, and `setenv("VX941_CONFIG_RC", …)`). Without the variable it does nothing, so ONE build serves both arms and the arm is chosen per process.
- **I-2** a LOCAL, UNCOMMITTED `Package.swift` edit, live ONLY while I build: `.target(name: "VX941MemstatShim", dependencies: [.product(name: "SQLCipher", package: "SQLCipher.swift")], path: "scratchpad/vx941-shim")`, its name added to both test targets' dependencies. Restored (`git restore Package.swift`, `git diff --quiet Package.swift`) the moment the build ends; every run is `--skip-build` on my scratch path. If SwiftPM refuses `--skip-build` under the restored manifest, the edit stays for the run window and this record says so with its start and end.
- **I-3** `Tests/VariorumCoreTests/ZZVX941MemstatProbe.swift` (untracked; `.enabled(if:)` on `VX941_PROBE=1`, so a whole run counts it skipped in both arms): (a) the runtime read — compile options, versions, the readers' values, the instrument's return code, `sqlite3_db_status` CACHE_HIT / CACHE_MISS after a read; (b) the product shape — a keyed on-disk `AppDatabase.onDisk` store under `scratchpad/vx941-store/` (a fixed throwaway key, never committed), seeded once with `CorpusFactory`'s 1,000 × 10 shape through Operations and reused by later processes; per round, one reader alone for 15 s, then four concurrent readers (`await db.read`, GRDB's reader queues — the app's road) plus one light writer (an autosave every 100 ms) for 15 s, the perf suite's four bounded reads (renderPost 50, assembleReading 50, the keyset timeline page, library limit 50) in rotation; per-query latency (median, p90, p99), queries per second, the process's user and system CPU; three rounds per process; at the first four-reader phase it runs `/usr/bin/sample` on its own pid for 3 s into `scratchpad/vx941/`. It imports nothing of the shim (the return code rides the environment), so it compiles in any tree; it sits in `Tests/` ONLY while I build and is moved to `scratchpad/vx941/instrument-copies/` after, so no other build of this worktree compiles it.
- **I-4** `scratchpad/vx941/share.py`: reads a `sample` call tree and gives, per thread class (cooperative pool · GRDB queues · other), the total samples, the samples whose leaf is `__psynch_mutexwait`, and those split by the caller of `sqlite3_mutex_enter` — MEM (`sqlite3Malloc`, `sqlite3_free`, `sqlite3Realloc` and their callers' inlined forms) · PCACHE (`pcache1*`) · OTHER.
- **I-5** `scratchpad/vx941/run.sh`: one run, started with `setsid` and polled in short calls — `/usr/bin/time -l swift test --skip-build --scratch-path scratchpad/build-941 [--filter …]` under the arm's environment; `uptime` and the counts of other build and test processes (`swift-frontend`, `swift-build`, `xcodebuild`, other `swiftpm-testing-helper`s) at start and end; the test process found as a CHILD of my own pid, never by pattern; `sample` 3 s at +45 s (the brief's) and at +150 s (a second reading, since one sample is what the ticket faults); the watchdog (0% CPU for 3 min → `sample` into `scratchpad/`, stop only my pid).

**The build:** `swift build --build-tests --scratch-path scratchpad/build-941 --jobs 6` (a fresh scratch path is a full build, swift-syntax included; `--jobs 6` to be a lighter neighbour on the shared Mac), polled in short calls; then `nm -m` on the test bundle to confirm `_sqlite3_config` binds to SQLCipher and not to a system `libsqlite3`; `git status --porcelain` showing exactly `Package.swift` and the probe file, then both put back.

**The runs, in order; every number with `uptime` and the other processes beside it:**
- R0 — the runtime read, probe (a): on, then off. Confirms the setting and that the instrument took.
- R1–R4 — the whole package: on, off, on, off. Per run: wall, user and system CPU (`/usr/bin/time -l`), the count lines, the two samples' MEM / PCACHE / OTHER shares.
- R5–R8 — the perf suite alone (one connection): on, off, on, off. The six printed lines, wall, CPU.
- R9–R12 — the product probe (b): on, off, on, off. Latency and throughput at one reader and at four, CPU, the self-sample's shares.

**The tables (each row filled as its run landed):**

*How a whole run reads.* This toolchain's `swift test` runs one helper per bundle, in sequence: the MCP bundle (~96 s), then the core bundle. The run script samples each helper 3 s at +45 s and +150 s of its own life (the MCP helper ends before +150 s). **The sample share is read over the threads doing SQLite work:** in the core helper the test tasks' database calls run on threads whose `sample` header is a `GRDB.DatabaseQueue` (the in-memory store's serial queue the tasks call into; 18 such threads in R1's core sample), and nearly every SQLite frame in the process is on them. Each cell: samples on those threads · samples whose leaf is `__psynch_mutexwait` (share) · of those, under the memory-statistics mutex (MEM: `sqlite3Malloc` / `sqlite3_free` / `sqlite3Realloc`) · under the page-cache group mutex (PCACHE: `pcache1*`). "Others" = other sessions' processes, this run's own `swift-test` and helper subtracted. Load = the 1-minute average. CPU = `/usr/bin/time -l` over `swift test` and its children.

| Run | Arm | Load start → end · others | Wall (total · MCP · core) | User · sys CPU · involuntary ctx switches | Count lines | Core +45 s sample | Core +150 s sample |
|---|---|---|---|---|---|---|---|
| R1 | on | 17.7 → 25.3 (36.2 at core +45 s, 34.4 at +150 s) · start 12 `swift-frontend`, 1 `swift-build`, 2 `xcodebuild`; core +45 s 23 · 1 · 2; core +150 s 12 · 0 · 2 and one other session's `swift test`; end 13 · 1 · 2 | 621.8 s · 96.1 s · 521.6 s | 1,213.5 s · **1,853.1 s** · 118.5 M | MCP ✔ 768 / 143 · core ✔ 4,409 / 613, 5 known issues (4,406 + the probe's 3, skipped), 0 failed | 7,344 · **4,191 (57.1%)** · MEM **4,120** · PCACHE 69 | 6,674 · **5,086 (76.2%)** · MEM **5,042** · PCACHE 43 |
| R2 | off | 24.8 → 24.1 (31.2 at core +45 s, 28.6 at +150 s) · start 13 `swift-frontend`, 2 `swift-build`, 2 `xcodebuild`; core +45 s 15 · 2 · 2; core +150 s 13 · 1 · 2 and one other session's `swift test`; end 1 · 1 · 2 and one other `swift test` | **343.4 s** · **36.9 s** · **302.2 s** | 929.0 s · **34.2 s** · **2.6 M** | MCP ✔ 768 / 143 · core ✔ 4,409 / 613, 5 known issues, 0 failed | 8,068 · **776 (9.6%)** · MEM **0** · PCACHE 591 (and 185 outside SQLite: `NSRecursiveLock`, `std::mutex`) | 7,615 · **3 (0.0%)** · MEM **0** · PCACHE 2 |
| R3 | on | 22.7 → 23.0 (31.6 at core +45 s, 37.8 at +150 s; 41.9 at its peak) · start 1 `swift-frontend`, 1 `swift-build`, 3 `xcodebuild`; core +45 s 25 · 1 · 4 and one `clang`; core +150 s 14 · 1 · 3; end 3 · 1 · 2 and one other `swift test` | 650.1 s · 98.2 s · 548.8 s | 1,212.2 s · **1,100.5 s** · 106.6 M | MCP ✔ 768 / 143 · core ✔ 4,409 / 613, 5 known issues, 0 failed | 5,917 · **4,104 (69.4%)** · MEM **3,984** · PCACHE 37 | 7,652 · **5,307 (69.4%)** · MEM **5,218** · PCACHE 58 |
| R4 | off | 21.5 → 14.8 (28.3 at core +45 s, 19.2 at +150 s) · start 4 `swift-frontend`, 1 `swift-build`, 2 `xcodebuild` and one other `swift test`; core +45 s 13 · 0 · 2 and two other `swift test`s; core +150 s 0 · 0 · 1; end 1 · 0 · 1 | **204.9 s** · **34.9 s** · **168.2 s** | 752.8 s · **23.8 s** · **2.6 M** | MCP ✔ 768 / 143 · core ✔ 4,409 / 613, 5 known issues, 0 failed; `SearchP1Tests` ✔, `SearchTagListingTests` ✔ | 8,308 · **89 (1.1%)** · MEM **0** · PCACHE 73 | 1,889 · **0 (0.0%)** · MEM **0** · PCACHE 0 |

**The whole package, read across the four runs.** The load was not even — the two off runs met somewhat less of it (R4 especially, 15–28 against the on runs' 18–42) — so the WALL numbers carry load and are not the proof; the sample shares and the system CPU are, and they do not overlap at all:

| Reading | on (R1 · R3) | off (R2 · R4) |
|---|---|---|
| Database threads' samples waiting on a mutex (+45 s / +150 s) | 57.1% / 76.2% · 69.4% / 69.4% | 9.6% / 0.0% · 1.1% / 0.0% |
| …of those waits, under the memory-statistics mutex | 98.3% / 99.1% · 97.1% / 98.3% | none — the mutex is not taken |
| …under the page-cache group mutex | 1.6% / 0.8% · 0.9% / 1.1% of the waits | 591 and 73 samples at +45 s (most of the residual), 0–2 at +150 s |
| System CPU | 1,853.1 s · 1,100.5 s | 34.2 s · 23.8 s |
| User CPU | 1,213.5 s · 1,212.2 s | 929.0 s · 752.8 s |
| Involuntary context switches | 118.5 M · 106.6 M | 2.6 M · 2.6 M |
| MCP bundle | 96.1 s · 98.2 s | 36.9 s · 34.9 s |
| Core bundle | 521.6 s · 548.8 s | 302.2 s · 168.2 s |
| Whole `swift test` wall | 621.8 s · 650.1 s | 343.4 s · 204.9 s |
| Result | green · green (5 known issues each) | green · green (5 known issues each) |

**The lever removes about 98% of the database threads' mutex waits** — the memory-statistics mutex is 97–99% of them in every on-arm sample, and absent in every off-arm sample — leaving a residual of 0–10%, most of it the page-cache group mutex, which this lever does not touch. With it go ~1,000–1,800 s of system CPU per whole run and ~100 M involuntary context switches. The MCP bundle, whose load barely varied between its windows, runs in about 36% of its on-arm time (35–37 s against 96–98 s); the core bundle in 31–58% (the spread is the load).

The MCP helper's +45 s sample, for the record: R1 3,796 GRDB-queue samples · 2,881 (75.9%) · MEM 2,860 · PCACHE 10; R3 6,639 · 4,926 (74.2%) · MEM 4,918 · PCACHE 7 (R2's MCP helper ended at 36.9 s, before its +45 s sample). The mutex's callers in R1's core samples: `sqlite3Malloc` 2,672 + 3,240, `sqlite3_free` 1,337 + 1,610, `sqlite3Realloc` 112 + 202; page-cache `pcache1Fetch` 58 + 38. In R2 the memory-statistics mutex is absent from both samples — the off arm took in the whole-run helpers too — and the page-cache group mutex becomes the larger residual at +45 s (`pcache1Fetch` 542 of 591), the next lock in line once the first is gone. A sample at "+150 s" is not at the same place in the suite in both arms (the off arm runs ahead), so the two samples per run are read as two readings of the run's weather, not as paired moments. **The four `sqlite3_db_status` suites in R2 (off):** `SearchP1Tests` ✔, `SearchTagListingTests` ✔; `SearchForkMeasurementTests` and `SearchGatheringScopeMeasurementTests` are env-gated measurement suites, skipped in every ordinary run in both arms (their counters are R0's, unchanged).

**R5–R8 — the perf suite alone, ONE connection per probe** (`--filter PerfBenchmarkTests`; each process builds its three in-memory corpora, then the six paired probes). The large-corpus medians each line prints, and the run:

| Run | Arm | Load start → end · others | renderPost | assembleReading | timelinePage | library | tagSubtree | autosave | Suite (wall · user · sys) |
|---|---|---|---|---|---|---|---|---|---|
| R5 | on | 13.7 → 10.3 · 1 `swift-frontend`, ≤ 1 `swift-build`, ≤ 1 `xcodebuild` | 0.589 ms | 0.728 ms | 0.919 ms | 0.294 ms | 1.039 ms | 1.812 ms | ✔ 6 / 1 · 42.2 s · 41.3 s · 0.55 s |
| R6 | off | 10.3 → 6.7 · 1 · 1 · 0 | 0.580 ms | 0.722 ms | 0.898 ms | 0.284 ms | 1.082 ms | 1.711 ms | ✔ 6 / 1 · 40.1 s · 39.6 s · 0.44 s |
| R7 | on | 6.3 → 5.3 · 1 · 1 · 0, then none | 0.578 ms | 0.720 ms | 0.892 ms | 0.287 ms | 1.038 ms | 1.761 ms | ✔ 6 / 1 · 42.7 s · 41.2 s · 0.50 s |
| R8 | off | 5.1 → 4.6 · none | 0.583 ms | 0.706 ms | 0.922 ms | 0.291 ms | 1.043 ms | 1.695 ms | ✔ 6 / 1 · 39.6 s · 39.2 s · 0.42 s |

Every pin's verdict and paired ratio is unchanged between the arms (timeline ×1.67–×1.70 in all four; the rest ×0.99–×1.03). **With one connection the mutex is uncontended, and the read probes do not move** — every on/off difference is inside the on/off/on/off spread (render 0.578–0.589 against 0.580–0.583; timeline 0.892–0.919 against 0.898–0.922; tagSubtree slightly SLOWER off). The write probe moves a little: autosave 1.76–1.81 ms on, 1.70–1.71 ms off (about −4%). The whole process, mostly corpus building through Operations, takes 39.2–39.6 s of user CPU off against 41.2–41.3 s on (about −4%).

**R9–R12 — the product shape** (`--filter theProductShape`, `VX941_PROBE=1`; the keyed on-disk store seeded once, 10,095 blocks, 21.6 MB; per process a 2 s warm-up, then three rounds of one reader alone for 15 s and four readers + one autosave-every-100-ms writer for 15 s, the four bounded reads in rotation through `await db.read`; per-query latency over every query of the phase):

| Run | Arm | Load start → end · others | 1 reader, rounds 1 / 2 / 3: q/s · p50 · p99 | 4 readers + writer, rounds 1 / 2 / 3: q/s · p50 · p99 | Process CPU over ~95 s (user · sys) | Self-sample, round 1's four-reader phase: reader-thread samples · mutexwait · MEM · PCACHE |
|---|---|---|---|---|---|---|
| R9 | on | 4.5 → 7.2 · 1 `xcodebuild` | 1,312 / 1,232 / 1,098 · 0.73 / 0.72 / 0.76 ms · 1.0 / 2.2 / 2.3 ms | 3,458 / 4,052 / 3,741 · 0.91 / 0.84 / 0.89 ms · 3.9 / 2.1 / 2.5 ms | 208.8 s · 19.3 s | 5,461 · 693 (12.7%) · 264 (4.8%) · 429 (7.9%) |
| R10 | off | 6.6 → 11.4 · 1 `swift-frontend`, 1 `xcodebuild`; another session's `swift test` by the end | 1,365 / 1,103 / 1,376 · 0.71 / 0.82 / 0.70 ms · 1.0 / 2.5 / 1.0 ms | 2,045 / 1,802 / 3,438 · 1.76 / 1.85 / 1.02 ms · 6.3 / 10.8 / 2.7 ms | 194.1 s · 14.6 s | 5,486 · 415 (7.6%) · 0 · 415 (7.6%). The helper then exited on SIGSEGV after the test passed — F-941-1 below |
| R11 | on | 18.9 → 17.9 · 12 `swift-frontend`, 1 `xcodebuild`, two other sessions' `swift test` | 982 / 877 / 930 · 0.82 / 0.85 / 0.84 ms · 2.4 / 3.3 / 5.3 ms | 1,641 / 1,611 / 3,053 · 1.91 / 1.96 / 0.93 ms · 12.0 / 12.1 / 4.7 ms | 164.0 s · 17.6 s | 5,283 · 959 (18.2%) · 394 (7.5%) · 565 (10.7%) |
| R12 | off | 16.8 → 23.0 · 3 → 13 `swift-frontend`, 1–2 `xcodebuild`, another session's `swift test` | 899 / 924 / 1,182 · 0.79 / 0.79 / 0.73 ms · 5.9 / 4.4 / 2.2 ms | 1,231 / 1,659 / 1,517 · 1.80 / 1.79 / 2.18 ms · 41.1 / 16.3 / 12.7 ms | 146.9 s · 10.7 s | 5,066 · 842 (16.6%) · 0 · 841 (16.6%) |

**How R9–R12 read.**
- **One reader — the app's everyday shape: the arms cannot be told apart.** p50 0.70–0.85 ms in both, and the spread follows the load, not the arm (load 5–11: 0.70–0.82 ms; load 17–23: 0.73–0.85 ms).
- **Four saturating readers plus a writer: the throughput follows the machine's weather and does not separate the arms today.** On 1,611–4,052 q/s, off 1,231–3,438 q/s; the low rounds in BOTH arms are the ones other sessions' compiles shared the cores with (R10's first two rounds, all of R11 and R12). Per query those rounds also took more CPU (1.35–1.42 ms of user CPU per query against 0.85–0.92 ms in the fast rounds, both arms), which is consistent with the efficiency-core placement unit 1's trace measured, though this probe did not record core numbers. R10's slow round locked less than R9's fast one (7.6% against 12.7% of reader samples), so it was not slowed by locking.
- **The self-samples bound what the lever can buy there.** With statistics on, the memory-statistics mutex holds 4.8–7.5% of the readers' samples. With them off it is gone, and the page-cache group mutex takes up most of the waiting: total waits fall from 12.7% to 7.6% (R9 → R10) and from 18.2% to 16.6% (R11 → R12). On a keyed on-disk pool the page-cache mutex is the larger lock even with statistics on (7.9% and 10.7%). **So the lever removes 38–41% of the readers' mutex waits in the product shape, against 97–99% in the test process.**
- System CPU per 95 s process: 10.7–14.6 s off against 17.6–19.3 s on — a few seconds.
- **Would the app feel anything: no.** The app's reads come a few per gesture with one or two at once; at one reader the arms read the same within the load's spread. Even a continuous four-reader load, which the app never produces, could gain at most the 5–8% of reader time that mutex holds, and much of that would move to the page-cache mutex.

**F-941-1 — an exit-time crash, seen once (R10, the off arm), mechanism independent of the statistics.** `swiftpm-testing-helper` exited on SIGSEGV after the probe test had passed (the run's "✔" lines are all there; `swift test` then reported "exited with unexpected signal code 11"). Its crash report (`swiftpm-testing-helper-2026-12-03-193134.ips`): the crashing thread is `GRDB.DatabasePool.reader.1`, closing a keyed reader connection from `SerializedDatabase.deinit` (`Database.close_v2` → `sqlite3Close` → `sqlite3PagerClose` → `sqlite3FreeCodecArg`), faulting on a random-looking pointer ("possible pointer authentication failure"); at the same moment another thread is inside `exit()` running the process's finalizers. SQLCipher carries a destructor (`__mod_term_func` → `sqlcipher_fini` → `sqlcipher_extra_shutdown`), which tears down SQLCipher's global crypto state at exit; a keyed pool still closing on GRDB's reader queue when that runs dereferences the freed state. This is the inferred mechanism, from the stack and the disassembly; I did not force it. Nothing in it reads the statistics, and it needs only a keyed pool to deinit concurrently with `exit()`, which the probe's async readers made possible. 1 abnormal exit in the 15 runs of this unit (R0–R12 and the seed; every other EXIT 0). Whether the app can reach it at quit is not traced.

#### VX-941 — THE OPTIONS (step 6, for her; no recommendation is built)

1. **Leave it.**
   - *Cost in the tests:* in the whole package, the database threads spend 57–76% of their samples waiting on this one mutex.
   - A whole run spends about 1,100–1,850 s more system CPU and about 105–115 million more involuntary context switches than with statistics off.
   - The MCP bundle takes 96–98 s instead of 35–37 s. The core bundle takes 522–549 s instead of 168–302 s (that spread is the load).
   - *Cost in the product:* nothing measurable. One connection: the read probes unchanged, autosave about 4% slower. One reader on the keyed pool: unchanged. Four saturating readers: at most the 5–8% of reader time the mutex holds, partly re-spent on the page-cache mutex.
   - Statistics stay available to any future reader, but nobody reads them today.
2. **Off for test processes only.** R2 and R4 ARE this option, measured: every test-side number above, with both runs green and every count unchanged.
   - *Where the line would live:* `swift test` has no package-level environment seam, so it would be a small C target with a load-time constructor that the test targets link. On this toolchain each test target is its own bundle, so BOTH must link it — exactly this unit's instrument, minus the environment switch. That is a `Package.swift` line.
   - *The hosted Mac target:* its bundle loads into the running app, so whether a test-side constructor can run before the app's first open is unverified and doubtful. It would likely need the app's own line.
   - *Is it honest?* The tests would run an allocator path the app does not ship. Only locking and accounting differ, no SQL behaviour: R0's counters and the four `sqlite3_db_status` suites read the same.
   - The perf suite's single-connection probes move by at most about 4% (autosave), so its timings stay comparable with the product's. A contention-sensitive pin, though, would read a quieter allocator than the product has under load.
3. **Off in the store's init.** It buys the same test-side numbers plus the product's, and the product's are not measurable today.
   - *Where:* the call must precede the process's FIRST SQLite open, and several product opens bypass `AppDatabase.configuration` (`LibraryClassifier`, `StoreEncryptionMigration`'s source queue, `ProtectionCopyPeek`'s own configuration). So a once-gate inside `configuration()` is not early enough by construction. **It means a load-time constructor in a small C target that VariorumCore links, its return code checked** — a late call returns `SQLITE_MISUSE` and changes nothing.
   - *What it is:* a `Package.swift` line and a new C target, not a new dependency.
   - *The phone* inherits it through `VariorumCore`; its slice has the same default.
   - *What it loses:* nothing read today (THE READERS).
- *Not offered:* compiling SQLCipher ourselves with `DEFAULT_MEMSTATUS=0`. It replaces a pinned prebuilt binary dependency, which is author-only, and the runtime call reaches the same state.

#### UNIT 2 — FOR THE ORCHESTRATOR

*(The four gate-time points were answered at 18:12; your answers are recorded above the LIVE STATUS table.)*

- **Readable or not, per your 18:43 instruction.** The whole package is READABLE through today's load: the system CPU (1,100–1,853 s on, 24–34 s off) and the sample shares (57–76% on, 0–10% off) do not overlap, and the MCP bundle's wall (96–98 s on, 35–37 s off) held across load swings. The product probe's FOUR-READER THROUGHPUT is NOT readable today: it follows other sessions' compiles in both arms. Its self-samples already bound the lever there at 4.8–7.5% of reader time, with the waiting moving to the page-cache mutex. About **10 minutes of quiet** would settle the four-reader throughput: four probe processes of ~95 s, interleaved on / off / on / off, plus margin, on the existing build with no rebuild. My reading is that it would not change any option, because the samples already bound the gain. Whether to ask is your call.
- **F-941-1, a born-ticket candidate:** the exit-time SIGSEGV in `sqlite3FreeCodecArg`. SQLCipher's destructor (`sqlcipher_fini` → `sqlcipher_extra_shutdown`) appears to race a keyed GRDB pool still closing during `exit()`. Seen once in 15 runs; mechanism inferred, not forced; not traced to the app's quit. Suggested labels: Bug · Suspected (the product reach) · Low, Area your call (Tests & tooling unless the app's quit is shown to reach it). I filed nothing.
- **My mistake, repaired:** my first unit 2 record edit (`26295bc38`) swallowed the `### UNIT W BRIEF` heading — the anchor ended at the heading and my replacement did not re-add it. It was restored at `a3c8dda44`, and that section now matches its text at `10527f37e` byte for byte. Unit W's implementer will find the heading where it was.
- **The scratch footprint, kept pending your quiet-window decision** (all under the ignored `scratchpad/`, none in the tracked tree): `build-941` (2.0 GB, the instrumented build), `vx941-store` (40 MB, the throwaway keyed probe store), `vx941` (163 MB, the runs' logs and samples), `vx941-shim` (8 KB). If no re-run is wanted they go with `rm -rf scratchpad/build-941 scratchpad/vx941-store scratchpad/vx941 scratchpad/vx941-shim`; say the word, or remove them at the closeout.


#### UNIT 2 — THE ORCHESTRATOR'S ADJUDICATION (2026-12-03, repo-first)

Verified by spot-check: the tip `18096277e` is clean and pushed; `git diff --name-only 10527f37e HEAD` outside `notes/` is EMPTY (nothing of the instrument landed); no unit-2 process is alive; the UNIT W BRIEF section is line-identical to its text at `10527f37e` (the heading the first record edit swallowed is restored).

- **A-984-8 — no quiet window for the four-reader throughput.** The samples already bound the product-side gain (the statistics mutex holds 4.8–7.5% of reader time under four saturating readers, and the lever removes 38–41% of the readers' waits), so a quieter throughput number would not change which option is which. This run is the lowest priority on the stage; a quiet costs every other effort.
- **A-984-9 — F-941-1 is VX-1199** (minted 2026-12-03, Castle & sync · Bug · Suspected · Low, related to VX-855, VX-657 and VX-941; Backlog, seated at the closeout's triage). Not traced, not this run's.
- **The options go to her as they stand** (HER BUNDLE). The run builds nothing for VX-941 before her pick.
- **The scratch build (2.0 GB) and the probe store are removed now; the logs and samples stay until the merge** (her ruling: run evidence is deleted once the PR has merged).

### UNIT W BRIEF — the test runner's width cap, adopted (VX-1180)

**The unit.** Her ruling, carried out: QUESTIONS #272's addendum (2026-11-10) — the width cap `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24` "is ADOPTED AT THE NEXT RECURRENCE of the interleaving class" — and R-984-4. The recurrence is VX-978's trace (`RUNNER-QUEUE CLASS: YES`; its record, Step 1 — THE VERDICT). Scope is the three places her ruling's text names (P-926-U3-1 (b), A-984-5): **the gate's invocation lines, the `Tools/` scripts, the Mac scheme's test environment.** The phone scheme is NOT touched.

**Required reading, yourself, before any change:** CLAUDE.md and the canon it loads · this record's KICKOFF (R-984-4), THE UNITS (A-984-2, A-984-5), ENVIRONMENT TRAPS, STAGE & COORDINATION and this brief · `notes/QUESTIONS.md` #272 and its addendum (search for `#272`) · in `notes/plans/fixes/vx-926-test-flakes.md`: the U3 record (what starves, the measurements, "The runner's width, measured once", P-926-U3-1, A-926-3, F-U3-2, F-R1-2) and the M1–M3 soak lines (their walls are a baseline) · `notes/plans/fixes/vx-978-purge-teardown-hold.md` Step 1 · `Tools/assert-tests-ran` whole (its THE INVOCATION CONVENTION block) · `App/Variorum/Variorum.xcodeproj/xcshareddata/xcschemes/Variorum.xcscheme` · CLAUDE.md's Commands section and the three phase skills' lines that tell a session how to run tests (`grep -n "swift test\|xcodebuild" .claude/skills/*/SKILL.md`).

**Step 1 — confirm the knob, by reading and by one cheap measurement, before changing anything.**
- The variable's name and meaning on THIS toolchain (Xcode 27.1, Swift 6.4): where swift-testing reads it, what width it bounds, what happens at a malformed value. If it needs an external fact (the swift-testing source for this toolchain), one Sonnet lookup is allowed.
- Whether it reaches the HOSTED run: under `xcodebuild test`, Swift Testing runs inside the Mac test host. Does an environment variable set in the scheme's test action reach that process? The scheme today has `shouldUseLaunchSchemeArgsEnv = "YES"` and no variables of its own: say what that means for where the variable must go, so it is set for TEST runs only and never for the Debug app's own launch.
- A cheap headless proof the cap takes: a scratch Swift Testing package (in `scratchpad/`, never committed) with a few hundred trivially slow tests that record their concurrent in-flight count — max in flight at the default, and at 24. The core target's whole run at 24 is VX-978's measurement already; do not repeat it.

**Step 2 — the change (small; each line in the record).**
- *The Mac scheme's test environment:* the variable set for the test action only. Say whether `shouldUseLaunchSchemeArgsEnv` must change to do it, and what else that flip would carry (if it would drop anything the test action inherits from the launch action today, stop and return).
- *The `Tools/` scripts:* the documented invocation convention in `Tools/assert-tests-ran`. A new wrapper script is NOT in scope; if you believe one is needed (for `swift test`, which has no package-level seam), say so under FOR THE ORCHESTRATOR and do not build it.
- *The gate's invocation lines:* CLAUDE.md's Commands line and the skills' test-run lines carry the convention in one short clause each — the core loop's `swift test` prefixed with the variable for whole-package runs; filtered single-suite runs need nothing. **CLAUDE.md is loaded canon: draft the exact replacement text in the record FIRST, under FOR THE ORCHESTRATOR, and do not edit CLAUDE.md or any skill.** The orchestrator lands those lines at the closeout, where canon changes land.
- A pin, if one is honest: a test that reads the shared scheme file and asserts the variable is present in the test action with the value 24 (a pure file read, in the core target, beside the existing scheme or source-walk pins if any exist — find them). If no honest pin exists, say why.
- **STOP-AND-RETURN:** any change to the phone scheme; any `Package.swift` change; any product line; the knob proving absent or ignored on this toolchain.

**Step 3 — the evidence.**
- Headless: the scratch proof (Step 1) · the pin red on the scheme without the variable, green with it.
- **The hosted half rides this run's merge gate, not a window of its own** (this run is the lowest priority on the stage). Leave a WINDOW PLAN line for it: the gate's whole-Mac run under the new scheme records its wall and its maximum in-flight test count read from the log (the VX-926 method: tests started and not yet finished), against the recent recorded gate walls you find in the records (name each one, its tree and its load). Only if the orchestrator asks: a short hosted check that the variable reached the test process (one suite, the in-flight count).
- The dec3 notice: the orchestrator tells the stage coordinator BEFORE the scheme line lands on any branch that will merge. You do not message dec3.

**What you return:** the knob as read (name, meaning, where read, malformed value) · where the scheme line went and why · the scratch measurement · the pin and its two-way result · the drafted canon lines · the WINDOW PLAN line · the tip SHA.

### UNIT W RECORD

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** no `xcodebuild test` and nothing on screen — the hosted half rides the merge gate (THE WINDOW PLAN below), and the cap's in-process proof is NOT taken (the brief's log read cannot show it — FOR THE ORCHESTRATOR (1)); CLAUDE.md and the skills NOT edited (the drafts are under FOR THE ORCHESTRATOR); the phone scheme NOT touched; no wrapper script built; dec3 not messaged (the coordinator's own log already holds the notice: the scheme line is committed on this branch only and governs no gate until the merge); nothing written to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md` or `notes/AppSpecRecord.md`.

**Runs I started that are still alive:** none. **Reverts in flight:** none (B1, B2 and R-W1 … R-W4 each restored, `git diff` empty after each). **Uncommitted instruments in the tree:** none (the scratch package lives in the ignored `scratchpad/vx984-uW/`). **The touched files' suites at the end** (`swift test --filter 'TestRunGateTests|RunnerWidthSchemeTests|PinBeltTests'`, on `821b1bdf2`): 11 tests in 3 suites passed. No whole-package run (the brief names none; VX-978's trace holds the core target's run at 24).

| # | Step | Status |
|---|---|---|
| W1 | Step 1 — the knob as read on this toolchain: name, meaning, where read, a malformed value | **DONE** — W1 below; the hosted run's in-process proof PENDING (the gate) |
| W2 | Step 1 — does the scheme's test environment reach the hosted run; what `shouldUseLaunchSchemeArgsEnv = "YES"` means | **DONE** — W2 below: with `YES` the test action's own variable is dropped (B2); the flip alone changes nothing the run is handed (B1); the flip plus the variable adds exactly that one entry to the test host's environment (B3). The process-level proof is the gate's (PENDING) |
| W3 | Step 1 — the scratch proof: max tests in flight at the default width and at 24 | **DONE** — W3 below: bodies in flight 400 unbounded, 24 at 24; the console's started-and-not-finished count does NOT see the cap (a finding for the gate's read) |
| W4 | Step 2 — the scheme line, test action only | **DONE** (this commit) — W4 below |
| W5 | Step 2 — `Tools/assert-tests-ran`'s invocation convention | **DONE** (this commit) — a THE WIDTH CAP block after THE INVOCATION CONVENTION: the Mac scheme carries it (nothing on the command line), a whole-package or whole-target core run prefixes `swift test` with it, a run of named suites needs nothing, the phone scheme does not carry it, a malformed value is silent. `--help` prints it (checked); `TestRunGateTests` reads no docstring text. No wrapper script (FOR THE ORCHESTRATOR) |
| W6 | Step 2 — the pin, red on the scheme without the variable and green with it | **DONE** — `RunnerWidthSchemeTests` (committed with the scheme line, `a4399c140`): GREEN on it; RED on the scheme before it (3 issues); the four named revert arms each RED exactly as predicted, restored green, `git diff` empty after each (W6 below) |
| W7 | Step 2 — the canon lines drafted (CLAUDE.md, the skills) | **DONE** — drafted under UNIT W — FOR THE ORCHESTRATOR; nothing edited |
| W8 | Step 3 — the WINDOW PLAN line for the gate | **DONE** — THE WINDOW PLAN below; the brief's started-and-not-finished read cannot show the cap (W3), so the in-process proof is an option for the orchestrator |

#### W1 — THE KNOB AS READ

This toolchain: Xcode 27.1 (27A9275), Swift 6.4 (`swiftlang-6.4.0.34.1`); the Testing framework is the MacOSX platform's (module version 2084 — the runner prints "Testing Library Version: 2084" under `swift test` and under `xcrun xctest` alike). The source lines below are swift-testing `swift-6.4.0-RELEASE`, read by the one Sonnet lookup (quoted there, not re-read line by line here; the files that matter are byte-identical through 6.4.3); what this binary does is measured in W3.

- **The name:** `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH` — in the toolchain's Testing binary (`strings`), beside the argument `--experimental-maximum-parallelization-width` and the public interface's `__CommandLineArguments_v0.experimentalMaximumParallelizationWidth`.
- **Where it is read:** once per process, on first use — the global `defaultParallelizationWidth` (`Sources/Testing/Support/Serializer.swift`): the value parsed with `Int.init` and taken when it is > 0, otherwise `.max` (the `cpuCount × 2` default is commented out). `Configuration.maximumParallelizationWidth` starts at it (`Sources/Testing/Running/Configuration.swift`). Setting `isParallelizationEnabled = true` makes the width `max(width, default)` — the variable's value; `= false` makes it 1, which beats the variable. An explicit width ARGUMENT (consulted only when the `parallel` field is absent) wins over the variable.
- **What it bounds:** the test CASES whose bodies run at once — one run-wide `Serializer` around each case body (`Sources/Testing/Running/Runner.swift`, `_runTestCases`), installed only for widths 2 … `Int.max − 1`. Every suite's and test's TASK is still created at once; a `.serialized` scope serializes its own subtree and still shares the run-wide limiter.
- **A malformed value is silently ignored:** a non-integer, an empty string, a trailing space, 0 or a negative falls back to unbounded with no message and exit 0 (measured, W3); `+24` reads as 24. (Only the argument form refuses: `Invalid value "0" for argument --experimental-maximum-parallelization-width`, exit failure.) A typo in the scheme would quietly restore today's unbounded run — the reason the pin (W6) reads the exact value.
- **The hosted road:** under Xcode the test host runs Swift Testing through XCTest's Swift support (`usr/lib/libXCTestSwiftSupport.dylib` in the platform), which builds a `Testing.Configuration()` itself and drives `Runner.init(configuration:)` / `run()`; among the configuration members it imports are `isParallelizationEnabled`'s getter and setter and no width setter (`nm -m -u`, demangled). So the hosted width is 1 with parallelization off, and the variable's value (unbounded without it) with it on. Today's hosted Mac runs have it ON: the 11-06 gate log held 331 tests started and not yet finished at once (the vx-926 record, STAGE-READY (2)), where a run with parallelization off holds 1 (W3, XCTest's own road). The variable must be in the test host's environment when it launches (the global is read once). **PENDING:** the in-process proof on the hosted run — THE WINDOW PLAN.
- *(An aside from the lookup, unverified here: in 6.4.0–6.4.2 the environment lookup on Apple platforms also matches a variable whose name is a PREFIX of the one asked for — fixed in 6.4.3. No variable in our runs is such a prefix.)*

#### W3 — THE SCRATCH PROOF (`scratchpad/vx984-uW/probe`, never committed)

A Swift Testing package: 400 tests (20 suites × 20), each body raising an in-flight counter, sleeping 100 ms (`Task.sleep`), lowering it; every start and end appended to a file with the counter. `swift test --skip-build` per arm; load average 16–30 (six efforts building beside). "Bodies" = the counter's maximum; "console" = the most tests started and not yet finished in the console log, counted as a multiset.

| Arm | The variable | Bodies in flight (max) | Console: started, not finished (max) | Run | Exit |
|---|---|---|---|---|---|
| d1 · d2 | unset | 400 · 400 | 400 · 400 | 0.130 s · 0.131 s | 0 |
| w24a · w24b | `24` | **24 · 24** | 400 · 400 | 1.829 s · 1.840 s | 0 |
| w12 | `12` | 12 | 400 | 3.644 s | 0 |
| w1 | `1` | 1 | 1 | 42.685 s | 0 |
| malformed | `abc` · `0` · `-1` · `24 ` · empty | 400 each | 400 each | 0.119–0.127 s | 0, no message |
| plus sign | `+24` | 24 | 400 | 1.831 s | 0 |
| XCTest's own road (`xcrun xctest` on the built bundle, no Xcode test configuration) | unset · `24` | 1 · 1 | 1 · 1 | 42.529 s · 42.640 s | 0 |

What it shows: the cap takes on this binary and bounds bodies exactly; a malformed value is silent; XCTest's road without Xcode's configuration runs Swift Testing with parallelization OFF (so the variable cannot matter there), which is what makes the 11-06 log's 331 the proof that Xcode's hosted runs have it ON.

**A finding the gate's read depends on: the console's started-and-not-finished count does NOT see the cap.** Swift Testing prints "Test … started" when the test's task starts, and every test's task is created at once at any width of 2 or more; the cap holds back only the case BODIES, after that line. At 24 the console reads 400, the same as unbounded, while the bodies read 24; only width 1 (parallelization off) moves it. So that count tells parallelization on from off and never the cap's value — the brief's read for the hosted gate cannot show the cap (FOR THE ORCHESTRATOR). A second trap in the same count: a console line names a function, not its suite (here `t05()` comes from 20 suites), so counting names as a SET saturates at the number of distinct names — my first read said 20 for every arm; the multiset count above is exact.

#### W2 — THE SCHEME ARMS (named before they run)

Each arm edits ONLY the tracked `Variorum.xcscheme`, runs `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx984-uW` (headless), and reads the `.xctestrun` it writes under `Build/Products/` — the run description `xcodebuild test` hands the test host — for the environment the hosted run would get. After each variant arm the scheme is restored with `git restore --staged --worktree` and `git diff` is checked empty.
- **B0** — the scheme as committed (`shouldUseLaunchSchemeArgsEnv = "YES"`, no variables): the baseline `.xctestrun`.
- **B1** — the flip alone (`"NO"`, no variables). Predicted: the `.xctestrun` identical to B0 (the launch action has no arguments and no variables, so the flip carries nothing today).
- **B2** — `"YES"` kept, the variable in the TEST action's own `<EnvironmentVariables>`. Predicted: the variable ABSENT (with `YES` the test action takes the launch action's arguments and variables and ignores its own).
- **B3** — `"NO"`, the variable in the test action's `<EnvironmentVariables>` (the intended change). Predicted: the variable PRESENT, value `24`.

**The results** (each `build-for-testing` ended `** TEST BUILD SUCCEEDED **`; the first, B0, was a full build — 11 min under load 14–67, six efforts building beside; the rest were incremental, 1–2 min each). Compared section by section on the sorted JSON of each `.xctestrun`:

| Arm | The test target's `EnvironmentVariables` (what xcodebuild gives the test host process) | Against the baseline |
|---|---|---|
| B0 — as committed | 10 Xcode-supplied entries (`TERM`, `SQLITE_ENABLE_THREAD_ASSERTIONS`, `OS_ACTIVITY_DT_MODE`, …); the variable ABSENT | — |
| B1 — the flip alone | the same 10; ABSENT | `TestConfigurations` and `TestPlan` **identical** |
| B2 — `YES` + the variable in the test action | the same 10; **ABSENT** — dropped | `TestConfigurations` and `TestPlan` identical |
| B0r — B0 again (the noise check) | the same 10; ABSENT | `TestConfigurations` and `TestPlan` identical |
| **B3 — `NO` + the variable in the test action** | **11: the 10 plus `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH = 24`** | the ONE added entry is the whole difference (nothing removed, nothing changed; `TestingEnvironmentVariables` and `CommandLineArguments` unchanged) |

The only other difference in any pair is `CodeCoverageBuildableInfos`' fourth entry (`VariorumMCP` · `VariorumMCPSocket` · `VariorumCore`), which differs between B0 and B0r on the SAME scheme: build-system noise, not the scheme (coverage is not enabled in this scheme). `man xcodebuild.xctestrun`: `EnvironmentVariables` are "the environment variables from the scheme test action that xcodebuild will provide to the test host process".

**What `shouldUseLaunchSchemeArgsEnv = "YES"` means, and what the flip carries:** with `YES` the test action takes the RUN (launch) action's arguments and variables and its own are left out of the run (B2). So the variable can go in only two places: the launch action (with `YES`), which would also set it on every launch of the Debug app — refused by the brief — or the test action with the flip to `NO`. The flip carries nothing today: the launch action has no `<CommandLineArguments>` and no `<EnvironmentVariables>`, and B1's run description equals B0's. If a later session adds a launch-action variable meant for tests too, it must add it to the test action as well (the pin's doc says why the flip is there). Nothing was dropped, so the brief's stop does not apply.

#### W4 — THE SCHEME LINE

`App/Variorum/Variorum.xcodeproj/xcshareddata/xcschemes/Variorum.xcscheme`, the TEST action only: `shouldUseLaunchSchemeArgsEnv` `"YES"` → `"NO"`, and one `<EnvironmentVariables>` block after `<Testables>` holding `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH = "24"`, `isEnabled = "YES"` (B3's exact text). The launch, profile, analyze and archive actions are untouched; `VariorumMobile.xcscheme` and `TK2SpikeUITests.xcscheme` are untouched. The scheme still autocreates its test plan (`shouldAutocreateTestPlan = "YES"`); B3 shows the autocreated plan carries the variable.

#### W6 — THE PIN (`Tests/VariorumCoreTests/RunnerWidthSchemeTests.swift`)

`theTestActionAloneSetsTheCap` reads the shared scheme (a pure file read, `XMLDocument`, beside the repo-file pins `PinBeltTests` and `TestRunGateTests`) and expects: the test action's `shouldUseLaunchSchemeArgsEnv` is `"NO"`; exactly one `EnvironmentVariable` with the key in the test action, value exactly `24`, enabled; and the key nowhere else in the scheme (the launch action's environment is the Debug app's own).
- **Before the commit, on the scheme as it stood (`HEAD` before this commit):** RED, 3 issues — the flip, the count, the `#require` on the element (`swift test --filter RunnerWidthSchemeTests`).
- **On this commit's scheme:** GREEN, 1 test in 1 suite.
- **The revert arms, named before they run** (each a hand edit of the scheme only; the pin reads the file at run time, so no rebuild; restored with `git restore --staged --worktree`, `git diff` checked empty):
  - **R-W1 — the old scheme** (the flip back to `YES`, the block removed). Predicted RED: the flip, the count, the element.
  - **R-W2 — the silent-drop trap** (`YES` kept with the variable in the test action — B2's shape). Predicted RED on the flip alone.
  - **R-W3 — a malformed value** (`"24 "`, which Swift Testing ignores silently). Predicted RED on the value alone.
  - **R-W4 — the variable also in the launch action** (the Debug app's own launch would carry it). Predicted RED on "nowhere else" alone.
- **The results** (`swift test --filter RunnerWidthSchemeTests`, each run 0.008–0.009 s inside the test; every prediction met, no pin hollow, none adjusted):

| Arm | The scheme's diff | Result | The issues |
|---|---|---|---|
| R-W1 — the old scheme | +1 −8 | **RED**, 3 issues | the flip (`:29`), the count (`:34`), the element's `#require` (`:35`) |
| R-W2 — `YES` with the variable in the test action | +1 −1 | **RED**, 1 issue | the flip alone (`:29`) |
| R-W3 — `value = "24 "` | +1 −1 | **RED**, 1 issue | the value alone (`:36`) |
| R-W4 — the variable also in the launch action | +7 | **RED**, 1 issue | "nowhere else" alone (`:40`) |
| restored after the four | — | **GREEN**, 1 test in 1 suite | — |

#### THE WINDOW PLAN (the hosted half rides the merge gate; no window of its own)

1. **The tree and products:** the gate's own — the run's final tip, built by the gate session. This unit's headless build (`App/Variorum/DerivedData/vx984-uW`, 3.1 GB, at `a4399c140`'s scheme) is NOT meant for it.
2. **The read, on the gate's whole-Mac run (nothing to add on its command line — the scheme carries the variable):**
   - Swift Testing's run line ("Test run with N tests in M suites … after X seconds") and xcodebuild's start → end, beside the recent whole-Mac gates, all at the default width: VX-1166 at `1cc125b3f` (2026-12-03, 17:13–18:42, "one quiet claim"): 6,748 tests / 1,182 suites, **3,234.698 s** · VX-1085 at `def30c7c1` (2026-11-29, ~21:44–23:10, load not recorded): 6,748 / 1,182, **3,215 s** · VX-1110 leg 1 at `f714009c3` (2026-11-29, 03:10:50 → 04:09:08, load not recorded): 6,699 / 1,172, **3,337.056 s** · VX-1101 at `a10675de7` (2026-11-29, 00:38–02:09, the machine asked quiet): 6,697 / 1,171, **3,380 s** · VX-1082 at `d65254b80` (2026-11-25, 06:08 → 07:04, load not recorded): 6,532 / 1,132, **3,208.818 s**. The gate records `uptime` at its start and end and what else ran beside it.
   - The most tests started and not yet finished, counted from the log as a MULTISET (`◇ Test X started.` raises it, `✔`/`✘ Test X passed/failed/skipped` lowers it, by name with repeats — a SET saturates at the distinct names): expected far above 24 AT ANY WIDTH — it reads parallelization ON, not the cap (W3). A reading of 1 would mean parallelization went off and is read before the gate is accepted.
   - Every red named and read against the class (the reds of the last gates: the spelling arm, the masthead pair, the sidebar window mount — VX-1082's three).
3. **No revert cycle at the gate.** The pin's reverts ran headless (W6); the scheme's effect on the run description ran headless (W2).
4. **OPTIONAL — the in-process proof of the cap (only at the orchestrator's word; see FOR THE ORCHESTRATOR (1)):** a throwaway suite, never committed — `App/Variorum/VariorumTests/ZZWidthProbeTests.swift`, 60 `@Test` functions in one suite, each body raising an in-flight counter, printing it, sleeping 100 ms (`Task.sleep`), lowering it; one `-only-testing:VariorumTests/ZZWidthProbeTests` run on the committed scheme (predicted: the printed maximum is **24**) and one with R-W1 applied (predicted: **60**), then the file deleted and `git restore --staged --worktree` on the scheme, `git diff` empty. Minutes, honestly: about 2 per `build-for-testing` (incremental) and about 1–2 per run with the host's launch — **about 8 in all**, short enough to ride unit 3's pin window.

#### UNIT W — FOR THE ORCHESTRATOR

1. **The brief's hosted read cannot show the cap (measured, W3).** Swift Testing prints "Test … started" when a test's TASK starts, and creates every test's task at once at any width of 2 or more; the cap holds back only the case BODIES, after that line. So the VX-926 method (tests started and not yet finished) reads parallelization on or off and never the cap's value. The gate's log will show the wall and the counts; nothing in it shows 24. Three roads, yours:
   - **(a) the throwaway probe in a short hosted window** (THE WINDOW PLAN (4), about 8 minutes; it could ride unit 3's pin window): the decisive proof — the cap's EFFECT in the hosted process, through XCTest's own road. **My recommendation.**
   - (b) a committed hosted pin in `App/Variorum/VariorumTests` reading `ProcessInfo.processInfo.environment` for the variable (`== "24"`): proves REACH at every later run, not effect; its red-on-old is a hosted run on R-W1 (a window too). Not built.
   - (c) accept what is already measured: B3 (the `.xctestrun` hands the test host exactly this variable), the source and symbol reading (XCTest's road keeps the width the variable sets whenever parallelization is on, and the 11-06 log proves it on), and the gate's wall. Nothing then shows the value inside the process.
2. **Unit S's comparison and the convention.** Unit S's brief sets its two whole-package runs "beside unit 2's on-arm numbers (R1, R3)", which were taken at the DEFAULT width. If unit S follows the new convention (the prefix), its walls are not like-for-like with unit 2's; if it runs at the default, it is not on the convention. Which one is your call; a third option is one run each.
3. **No wrapper script for `swift test`** — I do not think one is needed: the convention is one prefix, written where gates are invoked (`Tools/assert-tests-ran`, and CLAUDE.md and the skills at the closeout). A wrapper would be one more home for the value. Not built.
4. **dec3:** its own log of the 19:30 notice says the scheme line is committed on this branch only and governs no gate until the merge, and that it versions the gate convention at the merge ask — the reminder at the merge ask is yours.
5. **The phone scheme is untouched** (A-984-5; HER BUNDLE carries the alternative). The new `Tools/` text says so in one clause.
6. **The canon lines, drafted (nothing edited; each carries the one pointer QUESTIONS #272):**
   - **CLAUDE.md, Commands** — replace
     `` `swift build` · `swift test [--filter Name]` is the fast core loop. Mac app from `App/Variorum/`: ``
     with
     `` `swift build` · `swift test [--filter Name]` is the fast core loop; a whole-package or whole-target run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24` (the width cap, QUESTIONS #272; the Mac scheme's test action carries it for `xcodebuild`). Mac app from `App/Variorum/`: ``
     (the rest of the line unchanged).
   - **`.claude/skills/architect-phase/SKILL.md`, the Environment section** — replace
     `` line; zsh `pipestatus`; NEVER add a custom build configuration (Xcode ``
     with
     `` line; a whole-package `swift test` is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24` (the Mac scheme carries it); zsh `pipestatus`; NEVER add a custom build configuration (Xcode ``
     (re-wrapped to the paragraph's width).
   - **`.claude/skills/run-phase/SKILL.md`, the implementer brief's stage line** — replace
     `` headless `swift build`/`swift test` on the core package never does and runs freely. ``
     with
     `` headless `swift build`/`swift test` on the core package never does and runs freely (a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24` — the width cap, `Tools/assert-tests-ran`). ``
   - **`.claude/skills/stage-coordinator/SKILL.md`, the protocol's stage bullet** — after `` never need the stage; EVERY `xcodebuild test` does. `` add
     `` A gate's whole-package `swift test` runs under the width cap (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`); the Mac scheme carries it for `xcodebuild`, the phone scheme does not. ``
7. **The scratch footprint** (all ignored, none tracked): `scratchpad/vx984-uW/` (86 MB — the probe package, its logs, the six `.xctestrun` copies and their JSON, the reader scripts) and `App/Variorum/DerivedData/vx984-uW/` (3.1 GB). Kept for the ladder's reviewer; they go at the merge with the run's other evidence, or sooner at your word.
8. **For any later record reading a "started and not finished" count as width evidence** (the vx-926 record's 331, VX-978's trace used body-side stamps and is not affected): that count says parallelization is on; it says nothing about the width.


#### UNIT W — THE ORCHESTRATOR'S ADJUDICATION (2026-12-03, repo-first)

Verified by spot-check: the tip `dc0816737` is clean and pushed; unit W's non-notes files are exactly the Mac scheme, `Tests/VariorumCoreTests/RunnerWidthSchemeTests.swift` and `Tools/assert-tests-ran`; the scheme diff is the test action's `shouldUseLaunchSchemeArgsEnv` YES → NO plus one `EnvironmentVariables` block (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH` = `24`, enabled); the phone and TK2 schemes are untouched.

- **A-984-10 — the in-process proof of the cap: road (a).** The throwaway width probe (THE WINDOW PLAN (4): 60 tests, one run on the scheme predicted 24, one on R-W1 predicted 60, never committed) rides unit 3's hosted pin window, which becomes about 18 minutes; dec3 is told the new length at the REQUEST. (b) and (c) not taken: (c) leaves the hosted value unshown, (b) proves reach, not effect.
- **A-984-11 — unit S's two whole-package runs run at the DEFAULT width** (no prefix), so their numbers sit like-for-like beside unit 2's on-arm R1 and R3. The new convention's own numbers come from the gate. Unit S says in its record which width each run used.
- **A-984-12 — no wrapper script** (one home fewer for the value). Accepted.
- **The drafted canon and skill lines (6) are accepted** for the closeout, landed there in the two-file shape with QUESTIONS #272 as the pointer; the dated narrative goes to `notes/AppSpecRecord.md` then.
- **Finding (8) stands as a record rule for this run:** a started-and-not-finished count reads parallelization on or off, never the width. The gate's WINDOW PLAN line reads its wall and that count with this meaning only.
- `App/Variorum/DerivedData/vx984-uW/` (3.1 GB) is removed now — the probe builds in unit 3's own DerivedData; `scratchpad/vx984-uW/` (86 MB) stays until the merge.

### UNIT 3 BRIEF — a DEBUG oracle's forget is its owner's (VX-945, then the rider VX-726)

**The unit.** A sweep of the Mac app's DEBUG geometry oracles for the owner-blind class, fixed to the owner-aware rule that already exists, one pure pin per fixed instance; then VX-726, the same class in one book Outline pin. Test-side and DEBUG-only: nothing outside `#if DEBUG` changes in the app.

**Required reading, yourself, before any change:** CLAUDE.md and the canon it loads · this record's KICKOFF, THE CAST, THE CONSTITUTION (its "overlay/sink delivery law" and the sweep-table form), ENVIRONMENT TRAPS (binding), STAGE & COORDINATION, A-984-10 (the width probe rides your window) and this brief · `App/Variorum/Variorum/Core/Views/DebugOracleOwnership.swift` whole (THE RULE: the registrant names itself, a teardown clears only what it still owns; `forget`/`forgetAll` are a pin's doors and stay unconditional) · `notes/plans/phase-18k-runtime-hygiene.md`, UNIT C4 RECORD (which oracles moved onto that type, and the twelve measured reds) · `notes/plans/fixes/vx-915-recents-sweep.md`, BATCH 1 — FOLLOW-UP (the MCP pane's owner-blind `forget` and its fix) · the compare-before-clear posture in `PrivateMarkProbe` and `OwnershipBadgeProbe` · the tickets VX-945 and VX-726 on Linear (VX-726's origin: `notes/plans/fixes/vx-724-book-position-bottom-bar.md`, ladder round 2, F-1) · `OutlineRoomTests`' live-UUID precedent.

**Member 1 — VX-945, the sweep.**
- Enumerate every DEBUG oracle in `App/Variorum/Variorum/` whose clear is called from a view's teardown (`onDisappear`, `dismantle…`, a deinit) — not a pin's own `forget`/`forgetAll`, which stays unconditional by the rule. For each: does the teardown clear only what its own mount wrote (owner-aware: on `DebugOracleRegistrations`, or a compare-before-clear), or anything at its key (owner-blind)?
- **The sweep table, in your record, every row verdicted:** oracle × the teardown site (file:line) × how pins mount it (once per scope, or twice — two windows or two mounts of the same surface in one test) → **FIXED** (with its pin's name) or **SAFE** (the mechanism in a clause: owner-aware already, never mounted twice, keyed per mount, …). `SidebarGeometry` (`Features/Library/SidebarView.swift`) is the named suspect; the table decides the rest.
- **The fix:** onto the existing ownership type, never a new hand-rolled copy. Each fixed oracle keeps every reader's answer while its mounts are on screen — the newest writer answers, as the type already says.
- **The pins: pure first.** Where the oracle's store can be driven without mounting a view (register as owner A, register as owner B, A's teardown releases, B's record still answers), the pin is a plain test in `App/Variorum/VariorumTests` that needs no window and no host UI. Red on old by behavioral revert of the fix lines. Where only a mount can show it, name the hosted pin and put it in the WINDOW PLAN.
- If the table finds an instance whose fix would change what a reader sees while BOTH mounts are live, stop and return.

**Member 2 — VX-726 (rider, R-984-3).** `outlinesOnlyBottomChromeIsThePositionBar` reads `BookOutlineGeometry.outlinePinFrames[readingID]` with a reading id that `.incrementing` UUIDs repeat across the Outline-mounting suites, and opens with an unconditional `forgetOutlinePins()` that clears three stores. The ticket's fix shape: a `uuid:` parameter on this pin's world (live UUIDs, the `OutlineRoomTests` precedent) and a key-scoped forget in place of the store-wide one.
- The ticket said no red was possible under a serial scheme. Re-read that against today: Swift Testing interleaves suites inside one hosted process (the record's unit W finding; the cap now bounds the in-flight bodies at 24, it does not serialize them). If a deterministic red-on-old exists (two worlds with the same reading id mounted, one pin's `forgetOutlinePins()` landing mid-way through the other's read), build it; if it does not, say why, and the fix lands as hygiene with the reason recorded, never as a bug fix with a hollow pin.

**The hosted window (one, short, through the orchestrator — the stage is dec3's; this run is the lowest priority):** your WINDOW PLAN covers (1) the green pass — every changed or new pin's suite plus every suite that mounts a swept oracle's surface (grep the tests for the oracle types), TYPE names in a zsh array; (2) each revert cycle, its predicted reds named before it runs; (3) **unit W's width probe (A-984-10):** the throwaway `ZZWidthProbeTests` exactly as UNIT W RECORD's THE WINDOW PLAN (4) describes — one run on the committed scheme (predicted max 24), one with R-W1 applied (predicted 60), never committed, the file deleted and the scheme restored after, `git diff` empty; (4) minutes, honestly, per leg. Build everything headless first (`build-for-testing`, `-derivedDataPath DerivedData/vx984-uS` — unit S's Mac products, so the build is incremental), then end your turn with the plan; I get the GO and resume you inside the window.

**What you return:** the sweep table · each fix with its pin and revert result (pure ones run headless already) · VX-726's verdict (a real red, or hygiene with the reason) · the WINDOW PLAN · the tip SHA.

### UNIT 3 RECORD

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** no `xcodebuild test` and nothing on screen — every pin of this unit lives in `App/Variorum/VariorumTests` (the oracles are app-module types), so every green and every red-on-old is the WINDOW's (THE WINDOW PLAN, below); the stage not claimed, dec3 not messaged; canon, skills, `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md` and `notes/AppSpecRecord.md` not edited.

**Runs of mine alive:** none. **Reverts in flight:** none. **Uncommitted instruments in the tree:** none (the sweep's scripts live in the session scratchpad, never tracked).

| # | Step | Status |
|---|---|---|
| U3-0 | Reading: KICKOFF, THE CAST, THE CONSTITUTION (the delivery law, the sweep-table form), ENVIRONMENT TRAPS, STAGE & COORDINATION, UNIT W's WINDOW PLAN (4) and A-984-10, this brief; `Core/Views/DebugOracleOwnership.swift` whole; the 18k UNIT C4 RECORD whole; the VX-915 BATCH 1 FOLLOW-UP; `PrivateMarkProbe` / `OwnershipBadgeProbe`; VX-945 and VX-726 on Linear (no comments on either); the VX-724 record's R2-F-1; `OutlineRoomTests`' live-UUID precedent | DONE (this commit) |
| U3-1 | The population: every teardown site in `App/Variorum/Variorum/` (`onDisappear`, `dismantle…`, `deinit`, `viewDidMoveToWindow`/`viewWillMove(toWindow:)`), each body and each helper it calls read for a DEBUG oracle write | IN PROGRESS |
| U3-2 | The sweep table, every row verdicted | PENDING |
| U3-3 | The fixes (onto `OwnedRegistrations` / `OwnedSlot`), one pure pin each | PENDING |
| U3-4 | VX-726 | PENDING |
| U3-5 | `build-for-testing` headless (`DerivedData/vx984-uS`) | PENDING |
| U3-6 | THE WINDOW PLAN | PENDING |

### UNIT S BRIEF — SQLite's memory statistics off at library load (VX-941, R-984-5)

**The unit.** Her ruling R-984-5, built: SQLite's memory statistics are turned off when VariorumCore's image loads, before any database in the process opens, with the call's return code recorded and checked. Everything unit 2 measured stands as the reason; nothing in the code base, GRDB or SQLCipher reads the statistics (unit 2's THE READERS).

**Required reading, yourself, before any change:** CLAUDE.md and the canon it loads (AppSpec §4 — performance architecture; OverallModel P1–P3) · this record's KICKOFF (R-984-5), THE CAST, ENVIRONMENT TRAPS, and the whole UNIT 2 RECORD including THE OPTIONS (option 3 is what you build) and the instrument it describes (I-1, the constructor it proved) · `Package.swift` and how the CArgon2 target is declared (the in-repo precedent for a vendored C target) · `Sources/VariorumCore/Persistence/AppDatabase.swift` and every other place a database opens (unit 2 named three that bypass `AppDatabase.configuration`: `LibraryClassifier`, `StoreEncryptionMigration`'s source queue, `ProtectionCopyPeek`) · `notes/SyncSpec.md` §12's opening (to confirm this is not a lockstep event: no schema, no synced column, no wire change) · `notes/CastleRules.md` only far enough to confirm the change is not custody (no key, no keychain, no protection posture is touched — the constructor calls `sqlite3_config` and nothing else).

**The design, settled by her pick and unit 2's measurement (build it; the open forks come back first):**
- A new C target beside the Swift targets (its name, its folder and its one public header are yours; follow CArgon2's shape). It depends on the SQLCipher product so `sqlite3_config` resolves to SQLCipher's copy (verify with `nm -m` on a built binary, as unit 2 did). VariorumCore depends on it. **It is not a third-party dependency and does not move a pinned version** (CLAUDE.md's author-only line) — say so in the record with the `Package.resolved` diff empty.
- One load-time constructor calls `sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0)` and records the return code in a process-global the header exposes (read-only to Swift).
- **"Its return code checked"** — the fork reserved for the orchestrator: propose, in the record, BEFORE building that half, where and how the code is checked. The orchestrator's expectation: a check at the store's first open in `AppDatabase` (DEBUG: an assertion failure naming the code; every build: a single log line on a non-OK code, never a refusal to open — a failed call only means statistics stay on, which is today's state). If your reading of the code says otherwise, say why.
- No environment switch, no runtime toggle, no setting. The phone inherits it through VariorumCore.

**Pins (in `Tests/VariorumCoreTests`):**
- The recorded return code is `SQLITE_OK` in the test process.
- After a real keyed on-disk store opens and runs reads and a write, SQLite's memory-used counter (`sqlite3_status64(SQLITE_STATUS_MEMORY_USED, …)`) reads 0 — the statistics are off for real, not just "the call returned OK".
- Red on old by behavioral revert: with the constructor's call removed, both pins red (the counter is non-zero; the code is whatever "never called" records — make that state distinguishable).
- The four suites that read `sqlite3_db_status` cache counters stay green (unit 2 found they read the same with statistics off); name them in the record with their counts.

**Evidence:**
- Headless: the pins and their revert · two whole-package runs on the final tree **at the DEFAULT width — no width prefix (A-984-11)**, interleaved with load recorded, their walls and `/usr/bin/time -l` system CPU set beside unit 2's on-arm numbers (R1, R3) — not a new comparison campaign, two runs.
- The phone target BUILDS: `xcodebuild build` (headless — no `test`) of the `VariorumMobile` scheme for a simulator destination, from `App/Variorum/`, `-derivedDataPath DerivedData/vx984-uS-phone`. The phone's suites run at the merge gate, on the stage.
- The Mac app target builds: `xcodebuild build-for-testing` of the `Variorum` scheme (headless), `-derivedDataPath DerivedData/vx984-uS`. Its hosted suites run at the merge gate.

**Canon:** if a contract line belongs in AppSpec §4 (the storage bullet) or elsewhere, DRAFT it in the record under FOR THE ORCHESTRATOR; do not edit canon. The orchestrator lands it at the closeout.

**STOP-AND-RETURN, beyond ENVIRONMENT TRAPS':** this unit is EXPECTED to touch `Package.swift` and add a target under `Sources/` (her ruling) — those two are allowed here and nowhere else. Still a STOP: any line under `Sources/VariorumCore/Sync/`, custody or keychain code, the editor seam; any change to a pinned dependency or `Package.resolved`; any reader of the statistics you find that unit 2 missed; a constructor-ordering doubt (an open that could precede VariorumCore's load).

**What you return:** the target as built (name, files, the `nm -m` line) · the return-code check's place (the fork's answer, recorded first) · the pins with their revert results · the two whole-package runs beside unit 2's numbers · the two `xcodebuild` builds' results · any drafted canon line · the tip SHA.

### UNIT S RECORD

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** no `xcodebuild test` and nothing on screen — the Mac target's hosted suites and the phone's suites run at the merge gate, on the stage; the AppSpec §4 line is drafted, not landed (accepted for the closeout); canon, skills, `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md` and `notes/AppSpecRecord.md` not edited. The scratch footprint is KEPT for the ladder (UNIT S — FOR THE ORCHESTRATOR (5)). Everything else in the brief is done.

**Runs of mine alive:** none (the last, S8's filtered run, ended 21:09). **Reverts in flight:** none (R-S1, R-S1b, R-S2 each restored, `git diff` empty after each). **Uncommitted instruments in the tree:** none (`scratchpad/uS/` is ignored).

| # | Step | Status |
|---|---|---|
| S0 | Read: KICKOFF (R-984-5), THE CAST, ENVIRONMENT TRAPS, the whole UNIT 2 RECORD (THE SETTING, THE READERS, I-1, THE OPTIONS) and its adjudication, UNIT W's adjudication (A-984-11), this brief; `Package.swift` and CArgon2's declaration; `AppDatabase.swift` and every other open site; SyncSpec §12's opening; CastleRules through rule 24. The readers re-grepped | DONE (this commit) — S0 below |
| S1 | The C target, its `Package.swift` lines, the load-time constructor | **DONE** (this commit) — S1 below |
| S2 | The two pins (the recorded code is `SQLITE_OK`; the counters read 0 after a real keyed on-disk store's reads and write), green | **DONE** (this commit) — `SQLiteMemoryStatisticsTests`: 2 tests in 1 suite passed (20:38, load 8.9) |
| S3 | The revert R-S1, named before it runs: the constructor's call removed, both pins red | **DONE** — R-S1 and R-S1b both RED as predicted (−1 recorded; 2,671,840 bytes, high-water 2,676,976, 16,596 allocations counted), each restored, `git diff` empty, green (S3 below) |
| S4 | `nm -m` on both test bundles (`_sqlite3_config` from SQLCipher, the constructor present); `Package.resolved` (both lockfiles) diff empty | **DONE for the test bundles** (S1 below); the lockfiles' diff EMPTY after the build. The apps' binaries are S6's |
| S5 | The check's placement: the proposal under FOR THE ORCHESTRATOR, built only after the answer | **BUILT** (`3c91ed21d`) as ruled (A-984-13) — S5 below; **R-S2 DONE**: the predicted TRAP naming −1, restored, green |
| S6 | Headless builds: the Mac `build-for-testing` and the phone `build` (simulator); `nm -m` on both apps' binaries | **DONE** (S6 below): both SUCCEEDED; in each app's own image the constructor is present, `sqlite3_config` binds to SQLCipher, and the only other load-time initializer is the coverage runtime |
| S7 | Two whole-package runs at the DEFAULT width (A-984-11), beside unit 2's R1 and R3 | **DONE** — both green; S7a 159.4 s / sys 20.3 s, S7b 306.5 s / sys 30.8 s, against R1 / R3's 621.8 / 650.1 s and sys 1,853.1 / 1,100.5 s; the statistics mutex absent from every sample (the table below) |
| S8 | The four `sqlite3_db_status` suites, named with their counts | **DONE** — the two ungated suites green in S7a, S7b and a filtered run; the two gated ones skipped as in every ordinary run (S8 below) |
| S9 | Any canon line, drafted | **DONE** — the AppSpec §4 line (FOR THE ORCHESTRATOR (3)), unchanged by the check as built; accepted for the closeout (A-984-13) |

#### S0 — WHAT THE READING SETTLED

- **Every open in the product is VariorumCore code.** The open sites (`DatabasePool(` / `DatabaseQueue(`) are all under `Sources/VariorumCore/Persistence/` (`AppDatabase` — `onDisk`, `inMemory`, `backup`'s destination, the locked-observation stand-in; `LibraryClassifier`; `LocalMachineryRecreation`; `StoreEncryptionMigration` — the bare plaintext source, the verify queue, the post-swap check) and `Sources/VariorumCore/Protection/Files/` (`ProtectionLibraryFiles` twice, `ProtectionCopyPeek`). `App/` opens nothing outside its tests; `VariorumMCP` opens nothing directly.
- **Where VariorumCore's image is, per process** (the project file's `packageProductDependencies`): the Mac app links `VariorumCore`, `VariorumMCP` and Sparkle; the phone app links `VariorumCore`; the hosted test bundles (`VariorumTests`, `VariorumMobileTests`) and the UI-test bundles link no package product, so they run against the host app's one copy; `variorum-mcp` links only `VariorumMCPSocket` (no SQLite). Under `swift test` each test target is its own bundle in its own helper process (unit 2, 941-3). SQLCipher is a dynamic framework with no load-time initializer (unit 2, THE SETTING). So in every process the constructor runs when the image holding VariorumCore loads — before `main` in the apps, before any test in a test bundle — and every open is Swift code that runs after it. To be confirmed on the built binaries at S4 and S6.
- **The readers, re-grepped on this tree** (`sqlite3_memory_used`, `sqlite3_status`, the heap-limit calls and pragmas, `sqlite3_memory_highwater`, `releaseMemory`, `cipher_memory_security`, `cipher_status`, `sqlite3_config`, `MEMSTATUS`, `sqlite3_initialize`, `sqlite3_shutdown`) over `Sources`, `App`, `Tests`, `Tools`, `Server` and GRDB's checkout: none. The only statistics-adjacent readers are the four `sqlite3_db_status` suites unit 2 named (per-connection pager counters). Nothing unit 2 missed.
- **Not a lockstep event** (SyncSpec §12): no table, column, synced value or wire change. **Not custody:** no key, keychain or protection posture is touched; the constructor calls `sqlite3_config` and nothing else.
- **The C file cannot include SQLCipher's header** (unit 2, 941-3: the framework's umbrella header imports Foundation, which a C file cannot build), so it declares `sqlite3_config` and `SQLITE_CONFIG_MEMSTATUS` (9) exactly as SQLCipher's `sqlite3.h` does (its lines `SQLITE_API int sqlite3_config(int, ...);` and `#define SQLITE_CONFIG_MEMSTATUS 9`, read in the 4.18.0 macOS slice's header). The counters pin is what proves the constant right.

#### S1 — THE TARGET AS BUILT

- **`CSQLiteMemoryStatistics`** (`Sources/CSQLiteMemoryStatistics/`): `MemoryStatisticsOff.c` (one `__attribute__((constructor))` calling `sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0)` and keeping the code in a file-static, initialised to the sentinel) and one public header, `include/CSQLiteMemoryStatistics.h`: `int variorum_sqlite_memstatus_config_rc(void)` (read-only to Swift by construction — a function, no writable global) and `VARIORUM_SQLITE_MEMSTATUS_NOT_ASKED (-1)`, the "never asked" state, which no SQLite code can equal. No cSettings.
- **`Package.swift`:** the target, depending on `.product(name: "SQLCipher", package: "SQLCipher.swift")`; `VariorumCore` depends on it. The pin belt's comment said no target links the belt's packages; corrected in place (this target names SQLCipher's product, the copy GRDB already links). No new package, no version moved: `git diff -- Package.resolved App/Variorum/Variorum.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved` EMPTY after the build. The test target needs no new dependency (`import CSQLiteMemoryStatistics` resolves through VariorumCore).
- **The build:** `swift build --build-tests --jobs 6` on the worktree's `.build`, Build complete (96.13 s), 20:36, load 18.6 at its start; no warning in the new files.
- **The binding (`nm -m`), both test bundles:** `(undefined) external _sqlite3_config (from SQLCipher)` — the same image as `_sqlite3_open_v2 (from SQLCipher)`; `external _variorum_sqlite_memstatus_config_rc` and `non-external _variorum_sqlite_memstatus_off` present; `__init_offsets` size 4, so exactly one initializer, this one. `VariorumMCPTests` references nothing of the target and still carries the constructor (SwiftPM links the target's object whole).
- **The pins** (`Tests/VariorumCoreTests/SQLiteMemoryStatisticsTests.swift`): `theLoadTimeCallTook` expects the recorded code `== SQLITE_OK`, its message naming what any other code means (21 = initialized first; −1 = never asked). `theCountersReadZero` opens a keyed on-disk pool with the store's own configuration and migrations, writes a 4 KB row, runs three reads concurrently on the readers, and with every connection still open expects `SQLITE_STATUS_MEMORY_USED` (current and high-water) and `SQLITE_STATUS_MALLOC_COUNT` at 0. It opens through GRDB rather than `AppDatabase.onDisk` so that whatever the store's open road checks (the fork, S5) cannot stand between the connections and the reading. Green: 2 tests in 1 suite (`swift test --skip-build --filter SQLiteMemoryStatisticsTests`, 20:38, load 8.9).

#### S3 — THE REVERT R-S1 (named before it runs)

- **The edit:** in `Sources/CSQLiteMemoryStatistics/MemoryStatisticsOff.c`, the constructor's one line `memstatus_config_rc = sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0);` deleted (the constructor stays, empty). Rebuild, `swift test --skip-build --filter SQLiteMemoryStatisticsTests`.
- **Predicted:** `theLoadTimeCallTook` RED, recording −1 ("never made the call"); `theCountersReadZero` RED on all three counters (non-zero: statistics on, the library default). Nothing else in the filter.
- **Restore:** `git restore --staged --worktree Sources/CSQLiteMemoryStatistics/MemoryStatisticsOff.c`, `git diff` empty, rebuild, the two pins green again.
- **The result (20:39, load 5.6; the rebuild 1.56 s, the bundle relinked at 20:39 with the constructor body empty — its symbol 4 bytes before the accessor's):** `theLoadTimeCallTook` RED — "sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0) recorded -1: the load-time constructor never made the call, so statistics stay on"; `theCountersReadZero` RED on all three expectations (`used`, `usedHighWater`, `allocations`), 2 tests, 4 issues. Exactly the prediction; no pin hollow. **Restored** with `git restore --staged --worktree`, `git diff` empty; rebuilt (45.71 s); GREEN, 2 tests in 1 suite (20:40, load 14.0).
- **Then:** the counters' expectations did not print their values (Swift Testing shows `→ false` for a captured local), so their messages now carry the value. **R-S1b, named:** the same one-line revert, rebuild, the same filtered run; predicted the same two REDs with each counter's non-zero value printed; restored the same way.

**A correction to unit 2's THE SETTING, found here (not a statistics reader, not a STOP):** `sqlite3_config` DOES appear in GRDB's checkout — the inline wrapper `_registerErrorLogCallback` in `Sources/GRDBSQLCipher/include/SQLCipher_config.h` calls `sqlite3_config(SQLITE_CONFIG_LOG, callback, 0)`, reached only from the setter of `Database.logError`, which nothing in `Sources`, `App` or `Tests` sets (grep). It is why `_sqlite3_config` stays an undefined symbol in the bundles with the constructor's call removed. It reads no statistics and opens nothing. GRDB's own warning on it ("must be set before any database connection is opened … Setting it after a connection has been opened is an SQLite misuse, and has no effect") is the same ordering rule this target meets by loading first.
- **R-S1b's result (20:40, load 15.1; the rebuild 2.13 s):** the same two REDs, now with the values — "recorded -1: the load-time constructor never made the call"; "bytes SQLite counts as in use: 2671840"; "the high-water mark of those bytes: 2676976"; "allocations SQLite counts as outstanding: 16596". **Restored** (`git restore --staged --worktree`, `git diff` empty), rebuilt (2.84 s), the constructor back in the bundle (`nm -m`), GREEN, 2 tests in 1 suite (20:41, load 19.6).

#### UNIT S — FOR THE ORCHESTRATOR

**(1) THE FORK — where and how the recorded code is checked. My proposal (NOT built):**

- **Where: once per process, at the first `AppDatabase` the process makes.** One line in `AppDatabase`'s private `init(_:key:)` — the one init `onDisk` and `inMemory` both pass through, nowhere near the keying — touching a `static let` whose initializer runs the check exactly once (Swift's lazy global initialization: once per process, thread-safe). The rest in a new file, `Sources/VariorumCore/Persistence/SQLiteMemoryStatistics.swift`:
  - `configCode` — `variorum_sqlite_memstatus_config_rc()`;
  - a pure `problem(forConfigCode:) -> String?` — nil for `SQLITE_OK`; otherwise one sentence naming the code and its meaning (21: the library initialized before VariorumCore loaded, statistics stay on · −1: the constructor never made the call · anything else: unexpected, statistics stay on). The pin `theLoadTimeCallTook` then uses this mapping instead of its own copy (one home), and a small pure pin covers the three classes;
  - `checkedOnce` — reads the code; on a problem, ONE `Logger(subsystem: "io.lduarte.Variorum", category: "database").error` line in every build (the code marked public), then `assertionFailure` with the same sentence (compiled out of optimized builds by the language — no `#if DEBUG`). Never throws, never refuses the open: a failed call only leaves statistics on, which is the library's default and today's state.
- **Why there rather than "the store's first open":** the process's first SQLite open is not always a store open — `LibraryClassifier`, `StoreEncryptionMigration`'s bare source, `ProtectionCopyPeek`, `ProtectionLibraryFiles` and `LocalMachineryRecreation` open their own queues, and the classifier runs before the store opens. But the code was fixed when the image loaded and nothing afterwards can change it, so the check is a REPORT, not a gate, and can sit at any point every product process passes once. `AppDatabase.init` is that point for the Mac app, the phone and the MCP door (all reach the store through it), and for every test that makes a store.
- **Not chosen:** (b) the two composition roots — two homes, the phone's a non-comment line in its app code or `Shared/`, and no test passes through them; (c) inside the C constructor — only a C log line before `main` is possible there, and an abort before `main` is a launch crash with nothing shown; (d) inside `configuration(key:)` — it would see more of the opens, but it puts a side effect into a builder many call sites use, for nothing more learned.
- **Consequences to weigh:**
  - **The DEBUG assertion and the revert proof.** With the call removed (R-S1), every `AppDatabase` in a DEBUG process would trap at its first construction. That is why `theCountersReadZero` already opens through GRDB with the store's own configuration and migrations rather than through `AppDatabase.onDisk`: both pins red cleanly under R-S1 whichever way you answer. With the check built I would add **R-S2**, named before it runs: the same revert, one filtered run of a suite that makes an `AppDatabase`; predicted: the process traps at the assertion, its message naming −1 — the check's own evidence (a recorded trap, never a hang).
  - **The hosted gate.** The Debug app opens the dev store through `AppDatabase.onDisk` at launch, so if Xcode's link of an app ever lost the constructor, the test host would trap at launch and the gate would read a crash rather than a named red. That is loud and early, which is the point: the SwiftPM pins cannot see the apps' own link, and this assertion would be the only standing guard on it (S6's `nm -m` proves it once, at this unit).
  - **Linkage.** The check's call to the accessor also anchors the C object in any link model. SwiftPM's bundles carry the constructor even unreferenced (`VariorumMCPTests`); Xcode's link of a package target is not measured yet (S6).
  - **The log line** would be the core's second (`PullStage.log`, category `sync`, is the first); `database` is a new category.
- **If you prefer no assertion** (log only, the pins as the guard): the same placement and the same revert proof; an Xcode-side loss of the constructor would then show only in a unified-log line.

**(2) A correction to unit 2, for the closeout's reading of it:** unit 2's THE SETTING says `sqlite3_config` appears nowhere in GRDB's checkout. It does: `SQLITE_CONFIG_LOG`, behind `Database.logError`, which nothing sets (S3). It reads no statistics and opens nothing, so it is not a STOP.

**(3) The canon line, drafted (nothing edited):** AppSpec §4, at the end of the Storage bullet ("…all database I/O off the main thread (P2).") add: "SQLite's memory statistics are off in every process, turned off as the core library loads and before any connection opens; nothing reads them, and with them on every SQLite allocation in the process runs inside one global mutex (VX-941)." The dated narrative and her R-984-5 go to `notes/AppSpecRecord.md` at the closeout.

**(4) Built so far** (each commit pushed): the target, its `Package.swift` lines and the two pins (`c94e8f2cc`); the revert evidence (`be9b1f001` and this commit). The lockfiles unchanged. The scratch logs are under the ignored `scratchpad/uS/`.

#### UNIT S — THE ORCHESTRATOR'S RULING ON THE FORK (2026-12-03, repo-first, before the half is built)

- **A-984-13 — the return code is checked as proposed (FOR THE ORCHESTRATOR (1)):** once per process at the first `AppDatabase` (one line in its private init touching a `static let` whose initializer runs the check; everything else in `Persistence/SQLiteMemoryStatistics.swift`); the pure `problem(forConfigCode:)` mapping shared with `theLoadTimeCallTook`; on a non-OK code one `.error` log line in every build, then `assertionFailure` with the same sentence; never a throw, never a refused open. The reason it sits at `AppDatabase` and not "the store's first open": the code is fixed at image load, so the check is a report, not a gate, and every product process and every store-making test passes `AppDatabase` once. **The assertion stays:** it is the only standing guard that the apps' own Xcode link carries the constructor (the SwiftPM pins cannot see that link), and its cost lands only in DEBUG processes on a real fault. R-S2 (the revert plus one filtered suite that makes an `AppDatabase`, predicted a recorded trap naming −1) is owed with the build.
- **The one line in `AppDatabase`'s init must stay outside everything that handles the key** — the ladder's seam check reads it; a line that touches the key's handling stops the unit (custody class, her R-984-2).
- **The correction to unit 2 is accepted:** GRDB's `SQLCipher_config.h` calls `sqlite3_config(SQLITE_CONFIG_LOG, …)`, reachable only through `Database.logError`'s setter, which nothing sets; it reads no statistics. Recorded under S3.
- **The drafted AppSpec §4 line (FOR THE ORCHESTRATOR (3)) is accepted for the closeout**, landed there with VX-941 as its pointer.

#### S5 — THE CHECK AS BUILT (A-984-13)

- **`Sources/VariorumCore/Persistence/SQLiteMemoryStatistics.swift`** (new): `enum SQLiteMemoryStatistics` — `configCode` (the C accessor); the pure `problem(forConfigCode:) -> String?` (nil for `SQLITE_OK`; one sentence otherwise, every one beginning "SQLite's memory statistics stay on:" and naming the code: 21 "(SQLITE_MISUSE) — the library had initialized before the core library loaded", −1 "the load-time constructor never made the call", anything else "an unexpected code"); `checkedOnce`, a `static let` whose initializer runs once per process and, on a problem, writes one `Logger(subsystem: "io.lduarte.Variorum", category: "database").error` line (the sentence `.public`) and then `assertionFailure`s with it. No throw, no refusal, no `#if DEBUG`. The constants come from GRDB's `ResultCode` (VariorumCore imports no SQLCipher module) and the sentinel from the C header.
- **`AppDatabase.swift`: one line**, `_ = SQLiteMemoryStatistics.checkedOnce`, the FIRST statement of the private `init(_:key:)`, before `storage = .direct(writer, key)`. It reads nothing of the key and sits outside everything that handles it (the keying lives in `configuration(key:)`, untouched); it runs before the migrator, so a failing migration still passes the check.
- **The pins, updated:** `theLoadTimeCallTook` still compares the C accessor's code with SQLCipher's own `SQLITE_OK` and takes only its failure sentence from the mapping (the test's private copy is gone — one home); new `theCheckNamesEachCode` pins the mapping (silent on `SQLITE_OK`; 21, −1 and `SQLITE_ERROR` each named, every sentence with the shared opening); `theCountersReadZero`'s doc now says why it opens through GRDB (the check would stop a DEBUG process before the counters are read).
- **Built and green:** `swift build --build-tests --jobs 6` complete (146.20 s, 20:44, load 20.5); `swift test --skip-build --filter "SQLiteMemoryStatisticsTests|StoreBindingTests"` — 13 tests in 2 suites passed (the 3 pins and `StoreBindingTests`' 10, which make keyed on-disk `AppDatabase`s through the checked init), 20:47, load 20.6.

#### R-S2 (named before it runs)

- **The edit:** the same one-line revert as R-S1 (the constructor's `sqlite3_config` line deleted in `MemoryStatisticsOff.c`); rebuild; `swift test --skip-build --filter StoreBindingTests` alone (a suite whose every test makes an `AppDatabase`; the pins left out so nothing else can report first).
- **Predicted:** a TRAP, not a red and not a hang — the test helper stops at the first `AppDatabase` with the assertion's sentence "SQLite's memory statistics stay on: sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0) recorded -1 — the load-time constructor never made the call", and `swift test` reports the helper's unexpected signal. One new crash report for the helper is expected. Watchdog: the poller gives up at 150 s and the run is stopped by its own PID only.
- **Restore:** `git restore --staged --worktree Sources/CSQLiteMemoryStatistics/MemoryStatisticsOff.c`, `git diff` empty, rebuild, the same filter green.
- **The result (20:47–20:48, load 18.5; the rebuild 2.51 s): a TRAP, as predicted, not a hang.** The helper started `StoreBindingTests`' tests and stopped at the first `AppDatabase` with `VariorumCore/SQLiteMemoryStatistics.swift:39: Fatal error: SQLite's memory statistics stay on: sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0) recorded -1 — the load-time constructor never made the call`; `swift test` reported the helper "exited with unexpected signal code 5" (SIGTRAP), EXIT 1, within seconds. One new crash report, `swiftpm-testing-helper-2026-12-03-204808.ips` (the only other helper report is unit 2's F-941-1, `…-193134.ips`). **Restored** (`git restore --staged --worktree`, `git diff` empty), rebuilt (3.81 s), the same filter plus the pins GREEN — 13 tests in 2 suites (20:48, load 22.5).

#### S6 — THE TWO HEADLESS XCODE BUILDS

- **The Mac app, on `69d20bf07`:** `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx984-uS` (from `App/Variorum/`) — **`** TEST BUILD SUCCEEDED **`**, a full build, 20:48:58 → 20:57:11 (load 22.5 at the start, 46.5 at the end; 12 other `swift-frontend`s and 2 other `xcodebuild`s at the start). No warning in the new files. `git status --porcelain` clean after it: neither lockfile moved, nothing in the project file changed.
- **The app's own link (`Variorum.app/Contents/MacOS/Variorum.debug.dylib`, where a Debug app's code lives; the `Variorum` stub carries no SQLite):** `(undefined) external _sqlite3_config (from SQLCipher)` beside `_sqlite3_open_v2 (from SQLCipher)`; `_variorum_sqlite_memstatus_off` and the accessor present; `SQLiteMemoryStatistics.checkedOnce` present. `__init_offsets` holds TWO initializers, mapped by address: `_variorum_sqlite_memstatus_off` and `__GLOBAL__sub_I_InstrProfilingRuntime.cpp` (LLVM's coverage runtime in the test build) — nothing else in the image runs at load, and that one touches no SQLite. So the Xcode link carries the constructor, and no other initializer of the image could open SQLCipher before it.
- **The phone, on `ec6ac3b01`:** `xcodebuild build -scheme VariorumMobile -destination 'generic/platform=iOS Simulator' -configuration Debug -derivedDataPath DerivedData/vx984-uS-phone` — **`** BUILD SUCCEEDED **`**, 20:57:35 → 20:59:21 (load 35.5 at the start, 28.6 at the end; one other `xcodebuild`); `MemoryStatisticsOff.c` compiled for both simulator slices (x86_64, arm64); no warning in the new files; `git status --porcelain` clean after it. In `VariorumMobile.app/VariorumMobile.debug.dylib` (arm64): `(undefined) external _sqlite3_config (from SQLCipher)` beside `_sqlite3_open_v2 (from SQLCipher)`; `_variorum_sqlite_memstatus_off`, the accessor and `checkedOnce` present; `__init_offsets` holds the same two initializers as the Mac's — `_variorum_sqlite_memstatus_off` and the coverage runtime's. The phone's suites run at the merge gate, on the stage (the brief).

#### S7 — THE TWO WHOLE-PACKAGE RUNS (the method, written before they run)

`scratchpad/uS/run.sh` (ignored; unit 2's I-5 with the arms removed): `/usr/bin/time -l swift test --skip-build` on the worktree's `.build` (current — `swift build --build-tests` a no-op at 21:00), **no width prefix** (the environment carries no `SWT_` variable; the script writes that into each run's meta), started in its own session; `uptime` and the other build and test processes at the start and end; each test helper sampled 3 s at +45 s and +150 s of its life and read with unit 2's `share.py` (the database threads' samples, the mutex waits, split MEM / PCACHE); the watchdog stops only this run's own processes after 3 min at 0% CPU. Each run's wall, user and system CPU, involuntary context switches, count lines and the per-bundle walls (from the helpers' start and end) set beside unit 2's R1 and R3 (statistics on, the default width) and R2 and R4 (its instrument's off arm). The two runs go back to back; "interleaved" here can only mean each carries its own load, since both are the same arm.

**The results.** Both runs on the code of `3c91ed21d` (the record's later commits change no code; `HEAD 418a5687d` in each meta), **at the default width** (no `SWT_` variable in the environment, written into each meta). One tree difference from unit 2's runs: main (VX-1166) was merged into this branch at 19:40, after unit 2's R1–R4, so the package now holds more tests (MCP 815 / 150 against 768 / 143; core 4,436 / 618 against 4,409 / 613 with unit 2's 3 probe tests). The walls are therefore not exactly like-for-like with unit 2's; the system CPU, the context switches and the samples carry the comparison. "Core" and "MCP" are Swift Testing's own run lines; the helper lifetimes agree within a second.

| Run | Statistics | Load start → end (at the samples) · others | Wall: total · MCP · core | User · sys CPU · involuntary ctx switches | Count lines | Core +45 s sample: database-thread samples · mutexwait · MEM · PCACHE | Core +150 s sample |
|---|---|---|---|---|---|---|---|
| unit 2 R1 | on (as shipped before this unit) | 17.7 → 25.3 (36.2, 34.4) | 621.8 · 96.1 · 521.6 s | 1,213.5 · 1,853.1 s · 118.5 M | MCP 768 / 143 · core 4,409 / 613 | 7,344 · 4,191 (57.1%) · 4,120 · 69 | 6,674 · 5,086 (76.2%) · 5,042 · 43 |
| unit 2 R3 | on | 22.7 → 23.0 (31.6, 37.8) | 650.1 · 98.2 · 548.8 s | 1,212.2 · 1,100.5 s · 106.6 M | the same | 5,917 · 4,104 (69.4%) · 3,984 · 37 | 7,652 · 5,307 (69.4%) · 5,218 · 58 |
| unit 2 R2 | off (its instrument) | 24.8 → 24.1 (31.2, 28.6) | 343.4 · 36.9 · 302.2 s | 929.0 · 34.2 s · 2.6 M | the same | 8,068 · 776 (9.6%) · 0 · 591 | 7,615 · 3 (0.0%) · 0 · 2 |
| unit 2 R4 | off (its instrument) | 21.5 → 14.8 (28.3, 19.2) | 204.9 · 34.9 · 168.2 s | 752.8 · 23.8 s · 2.6 M | the same | 8,308 · 89 (1.1%) · 0 · 73 | 1,889 · 0 · 0 · 0 |
| **S7a** | **off (this unit, as built)** | 15.1 → 7.1 (11.9 at +45 s) · start: no other compiler, one other session's `swift test`; at +45 s none; end: 1 `swift-frontend`, 1 `swift-build`, 1 `xcodebuild` | **159.4 · 30.6 · 124.4 s** | 663.3 · **20.3 s** · **2.3 M** | ✔ MCP 815 / 150 · ✔ core 4,436 / 618, 5 known issues, 0 failed | 2,231 · 104 (4.7%) · **0** · 10 (the rest `NSRecursiveLock`, outside SQLite) | — (the core helper ended at +124 s) |
| **S7b** | **off (this unit, as built)** | 6.1 → 22.4 (16.8 at +45 s, 22.7 at +150 s) · start: 1 `swift-frontend`, 1 `swift-build`, 1 `xcodebuild`; +45 s: 5 · 1 · 2 and one other `swift test`; +150 s: 13 · 1 · 1 and one other `swift test`; end: none | **306.5 · 25.0 · 279.8 s** | 931.8 · **30.8 s** · **2.1 M** | ✔ MCP 815 / 150 · ✔ core 4,436 / 618, 5 known issues, 0 failed | 7,203 · 701 (9.7%) · **0** · 500 (the rest outside SQLite: `NSRecursiveLock`, a test's `CatalogNames.stamp`, `std::mutex`) | 10,590 · 12 (0.1%) · **0** · 8 |

**How they read.** The built road reaches the state unit 2's instrument measured: the memory-statistics mutex is absent from every sample (MEM 0), the residual waits are the page-cache group mutex and locks outside SQLite (0.1–9.7%, unit 2's off arm 0–9.6%), the system CPU is 20–31 s against R1 / R3's 1,100–1,853 s, and the involuntary context switches 2.1–2.3 M against 106–119 M. The MCP bundle runs in 25–31 s against 96–98 s, with 47 more tests. The core bundle's wall follows the load as unit 2's off arm did: 124 s in the quieter S7a (load 7–15), 280 s in S7b, whose core run met up to 13 other compiles (unit 2's R2, at load 24–31, took 302 s). Both runs green, every count line as above; no crash, no watchdog.

#### S8 — THE FOUR `sqlite3_db_status` SUITES

- `SearchP1Tests` ("13o — P1: the search family's cost shape") — ✔ in S7a (90.0 s inside the whole run) and S7b (244.8 s).
- `SearchTagListingTests` and its seam suite `SearchTagListingSeamTests` (same file; the helper both use reads the counters) — ✔ in S7a and S7b.
- `SearchForkMeasurementTests` ("13o fork measurements (gated)") and `SearchGatheringScopeMeasurementTests` ("13o U3 — the gathering-scope measurement (gated)") — skipped in both runs, as in every ordinary run at either setting (their gate is an environment switch; unit 2 read their counters unchanged with statistics off, R0).
- **Filtered, on the final code** (`swift test --skip-build --filter "SearchP1Tests|SearchTagListingTests|…|SearchForkMeasurementTests|SearchGatheringScopeMeasurementTests"`, 21:09, load 15.1): **19 tests in 5 suites passed**, 16 test lines passed and the gated suites' 4 skipped (`bench(notes:)`, `probeTheLinkedSQLite()`, `prefixSizing(prefix:)`, `memberIDPredicateVersusTheJoin()`), 6.84 s.

**The touched files' suites at the end** (the code is final at `3c91ed21d`): `SQLiteMemoryStatisticsTests` (3) and `StoreBindingTests` (10, through the checked `AppDatabase` init) — 13 tests in 2 suites passed after R-S2's restore (20:48); the whole package green twice (S7). `PinBeltTests` ran green inside both whole runs (the `Package.swift` change).

#### UNIT S — FOR THE ORCHESTRATOR (after the build)

5. **The scratch footprint, kept for the ladder** (all ignored, none tracked): `App/Variorum/DerivedData/vx984-uS` (3.1 GB, the Mac `build-for-testing`), `App/Variorum/DerivedData/vx984-uS-phone` (2.3 GB, the phone build), `scratchpad/uS/` (48 MB: the build and pin logs, R-S2's log, the two whole runs with their samples, `run.sh`, `share.py`, `launch.sh`). The crash report R-S2 made is `~/Library/Logs/DiagnosticReports/swiftpm-testing-helper-2026-12-03-204808.ips` (expected — the predicted trap). Removal is your call: they can go now with `rm -rf` on the three paths, or at the merge with the run's other evidence.
6. **For the gate:** the Debug app's first store open now runs the check, so a Mac or phone hosted run whose app lost the constructor would stop at launch with the sentence naming the code (R-S2's shape, signal 5) — read such a stop as this unit's guard firing, not a flake. `nm -m` on both apps today shows the constructor in place (S6).
7. **Unit 2's off-arm comparison holds for the product road:** the numbers above sit inside unit 2's off-arm envelope on every reading, so nothing in the shipped road differs from what her R-984-5 pick was shown.
