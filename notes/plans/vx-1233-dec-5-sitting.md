# VX-1233 — the Dec 5 sitting: her handoffs, the Takes test-flake investigation, the docs pass plan

**STATUS: OPEN (2026-12-05, the Pro, /architect-phase).** A sitting, not a build: tickets and run organization only. No product change lands from this branch. Worktree `~/dev/variorum-vx-1233`, branch `vx-1233-dec-5-sitting`.

## FOR A LATER READER

*(Written at the closeout from the settled facts.)*

## KICKOFF — her words (2026-12-05, verbatim)

> "I'd like for us to work on getting through all of the handoffs that I had from a previous session. I'm not sure if handoff handling is a skill yet, but if not it should be, because we have to go through all of the open items. Right now my plan is for us to handle these handoffs (including getting the debug app dressed for me to look through included). we'll only file tickets / organize runs based on what's found, we're not going to change anything directly right now. once the handoffs are handled, my plan is to do a round of docs reconcillation because there are a lot of docs out of date, the MCP area never got its comments removed, etc. I will start that in a fresh session but plan the work for it with you. I will say that this is an /architect-phase effort and as one element of handling the handoffs, I do want you to use opus subagents to investigate the failing test right now. there's no stage-coordinator right now so you can claim it. i'm worried that 982 merged when it shouldn't have, from the description of tests failing and the coordinator handoff. so you can start investigating that even while we handle the rest of the handoff. I also don't know why the test app can't be brought to the front - maybe we should fix that. I will probably just do the rest of the ambient work on a different day honestly, but we'll still handle the handoff now."

The handoffs she pasted: VX-1151's (PR #60 held), the dec3 coordinator's, VX-1152's (Ambient), the docs-pass note from VX-1166's session (VX-1202), VX-984's.

**What this sitting is, read from her words:**
- Handle every open item in those handoffs with her; the outcome of each is a ruling recorded, a ticket filed or moved, or a run organized. "we're not going to change anything directly right now."
- Dress the dev-store Debug app for her look.
- Investigate the failing tests with Opus subagents, starting now; the question behind it is hers: "i'm worried that 982 merged when it shouldn't have".
- Find out why the test app can't be brought to the front ("maybe we should fix that") — an investigation here, a ticket for any fix.
- Handoff handling becomes a skill ("if not it should be") — a ticket, and the procedure this sitting follows written down for it.
- Plan the docs reconciliation round she starts in a fresh session.
- The Ambient work itself (VX-1213) is another day's; its handoff's items are still handled here.

## THE CAST

The orchestrator is Fable (this session). Investigators are Opus (`opus-implementer`, xhigh), **two at once at her word** ("use opus subagents"), one per flaky test, in separate build trees. They investigate and write findings; nothing they build enters the PR. No stage coordinator runs this bout: the orchestrator holds the stage claims itself (claim name `vx-1233`), at her word ("there's no stage-coordinator right now so you can claim it").

## THE INVESTIGATION — did VX-982 change the two Takes test flakes?

### What is on record before any new work (pointers, not conclusions)

Two different tests, two tickets:

- **VX-746 — `TakesBoardSoakTests.randomizedBoardSoakHoldsEveryInvariant(seed: 21)`, "Expectation failed: count == fanCount" (`TakesBoardSoakTests.swift:168`).** Sightings the records hold: VX-736's merge gate on main (2026-11-02; that diff touched no Takes-board code), vm-260's whole-Mac run (2026-11-28), and **VX-982's own merge gate (2026-12-03 23:13, whole Mac, 6,801 tests)**. Green alone twice in the same claim each time. dec3 read VX-982's gate GREEN on the precedent, with the caveat that VX-982's diff touches `TakesViewModel`, the soak's subject (the take doors' flush-first, `paneEdited`'s snapshot). The ticket sits in Linear state **Duplicate** (since 2026-11-09) and still took the recurrence comment.
- **VX-701 — `TakesFindBoardTests.escWithNoBuiltPaneForTheRingIsANamedBoundary`, the `:400` precondition (`model.find.fieldHoldsKeyboard` false) with `:428` ("Known issue was not recorded").** Seven whole-target sightings from 2026-10-15 to 2026-11-20 (the table in `notes/plans/fixes/vx-984-test-hygiene-flakes.md`, UNIT 4 RECORD, "THE SIGHTINGS, RE-READ"). VX-984's unit 4 traced it and forced it without a red (thirteen probe cases, five forcings, a 94-suite slice). Then it failed in **two of the three whole-Mac runs made after VX-982 merged** — VX-1168's gate (02:01) and VX-984's gate (04:05) — and not in VX-1151's gate (07:36–09:03, green; its tree contains VX-982's merge). In the two whole-Mac runs before the merge that night (VX-1166's at 17:13, VX-982's own at 23:13) it recorded as its usual known issue. VX-701's Linear comments carry each sighting and the two open readings (state an earlier suite left in the host, or focus arriving late under load).

**VX-982's merge:** `12ab7cea2` (PR #57), first parent `ea1651659` (main just before it). Non-test files it changed on or near the Takes board: `Features/Takes/TakesViewModel.swift` (81 lines), `TakesBoardView.swift` (30), `TakesRailGlide.swift` (new, 184 — the margin rail's 0.2 s glide), `TakesBottomBar.swift`, `LensesBoardView.swift`, `Surface/PaneTextAuthority.swift` (34), `WriteTakesPanel.swift` (moved to `Core/Views/`), `Registry/PaletteOverPanel.swift` (new). Test files: 13 changed, 2,718 lines added.

**Facts every reader needs (settled by VX-984):** hosted Mac test runs are SERIAL (the scheme's `parallelizable = "NO"`), so a hosted flake is state an earlier suite left in the one host process, or machine load — never two tests at once. The test host runs inactive with no key window (`WindowsTests.swift`'s measured host facts; VX-1151's process note: the test host "cannot be activated").

### The question, as she asked it

"i'm worried that 982 merged when it shouldn't have." Each unit answers, for its test: **did VX-982's diff change this failure's mechanism or its odds — yes (traced), no (traced), or not shown — and what evidence class is each claim** (TRACED in code, MEASURED in a run, or a READING not yet proven). A reading is never written as a finding.

### The units

| Unit | Ticket | Investigator's tree | Findings file |
|---|---|---|---|
| INV-701 | VX-701 | `~/dev/variorum-vx-1233` (this branch; probes only under the ignored `App/Variorum/VariorumTests/scratchpad/`) | `notes/plans/vx-1233/inv-vx-701.md` |
| INV-746 | VX-746 | a detached build tree `~/dev/variorum-vx-1233-soak` at `origin/main` (never committed to) | `notes/plans/vx-1233/inv-vx-746.md` (committed from `~/dev/variorum-vx-1233`, by path) |
| INV-FRONT | — | queued after the two above | why the hosted test app cannot become active or key, and what would make it so |

### INV-701 BRIEF — the Esc pin (VX-701) against VX-982's diff, and the instrumented whole-target run

**You investigate; you build no fix.** Nothing you write to source or tests is committed — instruments live under ignored paths and in DerivedData. Your one committed artifact is `notes/plans/vx-1233/inv-vx-701.md`.

**Required reading, yourself:** CLAUDE.md and the canon it loads · this record whole · `notes/SessionResiliencyProtocol.md` · `notes/TEXTKIT2_NOTES.md` §0, §3's macOS 27.0 findings, §4 · in `notes/plans/fixes/vx-984-test-hygiene-flakes.md`: FOR A LATER READER, then UNIT 4 RECORD whole (the sightings, the focus road, who else moves the keyboard, the turn arithmetic and its R-984-6 corrections, the hypotheses H1–H4, the instrument, the window plan, the combined hosted window, A-984-20/-23/-24) · `notes/plans/fixes/vx-984-probes/ZZVX701ProbeTests.swift.txt` · VX-701's Linear comments are summarized above (the two sightings of 2026-12-04 and dec3's observation) · `notes/plans/fixes/vx-982-editor-take-panel-fixes.md`'s FOR A LATER READER and its merge-gate section · `App/Variorum/VariorumTests/TakesFindBoardTests.swift` whole · `Features/Takes/TakesFindController.swift`, `TakesFindBar.swift`, and `PaneSurface.swift`'s keyboard claims (READ ONLY — the editor seam).

**Step 1 — the static trace (headless, start now):**
1. Read VX-982's whole diff (`git diff ea1651659 12ab7cea2 -- App/Variorum`) against this pin's road: `find.open()` → the bar's `.onAppear` focus request → the field editor as first responder → `fieldHoldsKeyboard`; `noteLiveness`'s keyboard claim; `PaneTextView`'s re-attach claim; anything that re-renders, re-creates or re-attaches a pane on the Takes board, makes a pane go live, or adds wall-clock-paced work there (the glide's animation, timers, `asyncAfter`, debounces). A verdict per changed hunk on or near the board: ON THE ROAD (the mechanism, hop by hop) or OFF (why).
2. The serial host's leftovers: which suites run BEFORE `TakesFindBoardTests` in a whole-target run, and what can each leave in the process — a window still open or ordered front, a first responder, an `NSEvent` monitor, a sheet, an animation or timer still running, `NSApp` state, a registry or DEBUG-oracle slot. Start with the suites VX-982 added or changed (they are new to the sequence since the two pre-merge runs). Establish the run order from evidence, not assumption: VX-1151's gate is unmerged, so its logs and result bundles may still be on disk under `~/dev/variorum-vx-1151` (READ ONLY — never write, build or run there) and in that session's scratch; a run's log gives the order and each suite's timing.
3. State plainly what the static trace shows about her question and what it cannot show.

**Step 2 — the window plan (written into your findings file; you run nothing hosted until the orchestrator's GO):**
- **The instrumented whole-target run** VX-701's ticket asks for: the probe rebuilt on this tree, plus a logging form of the REAL pin in its real place in the sequence (a throwaway copy of the test file under the ignored scratchpad path, or the probe placed to run immediately after the real pin — your design; say why), so a red names what held the keyboard, who asked for it and what the window's key and active state was. Every leg runs prebuilt products (`build-for-testing` headless, then `test-without-building` in the window).
- **The A/B design for her question:** the same instrumented whole-target run on the tree just before VX-982 (`ea1651659`) and on a tree with it (`12ab7cea2`, or main), interleaved, enough runs each to say something — and say honestly how many that is given the sighting rates above. Build each tree's products in its own detached worktree (`git worktree add --detach ~/dev/variorum-vx-1233-<tag> <sha>`), list every worktree and DerivedData folder you create in your findings file for the cleanup.
- Anything cheaper that discriminates first (a slice ordered as the whole-target run orders it, a forcing the static trace suggests) goes ahead of the long runs.

**Return** when step 1 is written and the products for step 2's first legs are built — with the plan, the predicted reading of each leg named before it runs, and what you need from the orchestrator. The orchestrator claims the stage and resumes you inside the window.

### INV-746 BRIEF — the Takes board soak (VX-746) against VX-982's diff

**You investigate; you build no fix.** Nothing you write to source or tests is committed — instruments live under ignored paths and in DerivedData. Your one committed artifact is `notes/plans/vx-1233/inv-vx-746.md`, committed by path from `~/dev/variorum-vx-1233`. Your build tree is the detached worktree `~/dev/variorum-vx-1233-soak` (create it: `git -C ~/dev/variorum worktree add --detach ~/dev/variorum-vx-1233-soak origin/main`); the other investigator builds in `~/dev/variorum-vx-1233` — never build there.

**Required reading, yourself:** CLAUDE.md and the canon it loads · this record whole · `notes/SessionResiliencyProtocol.md` · VX-746's ticket text and comment are summarized above · `notes/plans/fixes/vx-736-hotfix-101.md`'s merge-gate section (the first sighting) · the vm-260 record's whole-Mac run (find it: `grep -rn "TakesBoardSoak" notes/plans`) · `notes/plans/fixes/vx-982-editor-take-panel-fixes.md`'s FOR A LATER READER, its merge-gate section, and the sections for the members that changed `TakesViewModel` (the take doors' flush-first — Lock, Archive, Delete; `paneEdited`'s snapshot; the outside-write confirmation) · in `notes/plans/fixes/vx-984-test-hygiene-flakes.md`: FOR A LATER READER and R-984-6's finding (hosted runs are serial) · `App/Variorum/VariorumTests/TakesBoardSoakTests.swift` whole · `Features/Takes/TakesViewModel.swift` whole, as it stands and as VX-982 changed it (`git diff ea1651659 12ab7cea2 -- App/Variorum/Variorum/Features/Takes App/Variorum/Variorum/Surface`).

**Step 1 — the static trace (headless, start now):**
1. What `:168` asserts: how `count` and `fanCount` are each read, through which awaits, and what must have landed for them to agree. Seed 21's own operation sequence up to the failing check (replay the generator headless if the soak's seed logic allows; say which operation precedes the red).
2. The road each soak operation takes through `TakesViewModel` BEFORE VX-982 and AFTER it. VX-982 put a flush of pending typing in front of a take's Lock, Archive and Delete and gave those doors a refusal when a save is stuck; the soak drives those doors and `fanCount` is what they change. Trace whether a door that was synchronous is now awaited, can now refuse or no-op, or now reads a snapshot that can be stale — and whether the soak's check can run before the door's write lands. A verdict per changed hunk: ON THE ROAD (the mechanism, hop by hop) or OFF (why).
3. The two sightings before VX-982 had no flush-first. Say whether the mechanism you trace for the VX-982 gate's red can be the same one as theirs, or whether the same signature now has a second cause. State what the static trace shows about her question and what it cannot show.

**Step 2 — the cheap measurements you may prepare (headless builds only; nothing hosted until the orchestrator's GO):**
- The soak alone, many times, on the tree before VX-982 (`ea1651659`, its own detached worktree `~/dev/variorum-vx-1233-pre982` — the other investigator may create and build it too; agree by checking whether it exists, and never build the same DerivedData path twice at once) and on main: products built with `build-for-testing`, the loop planned for the window.
- A forcing inside the test process that your trace says should red it (a held database queue, a delayed flush, main-actor load) as a throwaway probe under the ignored `App/Variorum/VariorumTests/scratchpad/` path of YOUR build tree.
- The whole-target A/B runs are shared with INV-701's plan; do not plan a second set — name what your test needs logged in those runs (the soak's count read, the door's result) and hand that to the orchestrator.

**Return** when step 1 is written and the products for your window legs are built — with the plan, the predicted reading of each leg named before it runs, and what you need from the orchestrator.

### ENVIRONMENT TRAPS (binding; both briefs carry this section)

- Work only in the trees your brief names. Never touch `~/dev/variorum` (main's checkout) or `~/dev/variorum-vm-271`. `~/dev/variorum-vx-1151` is READ ONLY (its gate evidence); never build, run or write there.
- Instance checks: `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`, discriminated by PATH (the test host matches mid-run). Never quit or kill a real-store instance. No Release build, nothing into `/Applications`. Never put the literal path of the installed app's executable folder in a command line — write it with a bracket, `/Applications/[V]ariorum.app/Contents/MacOS`.
- Headless work needs no stage and runs freely: `swift build` / `swift test` on the package (a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`), and `xcodebuild build` / `build-for-testing` from `App/Variorum/` (scheme `Variorum`, destination `platform=macOS`, configuration exactly `Debug`; `-derivedDataPath DerivedData/vx1233-<tag>` — gitignored). NEVER add a custom build configuration.
- **EVERY `xcodebuild test` / `test-without-building` run and anything on screen needs a HELD stage claim, and the claim comes only through the orchestrator** (claim name `vx-1233`; no coordinator runs this bout). An investigator never claims and never runs a hosted test until the orchestrator's message carries the GO. It prepares a WINDOW PLAN and ends its turn; the orchestrator resumes it inside the window.
- No machine-wide load generator (`yes` or the like). A backlog or contention forced inside one test process is the instrument. Every timing recorded carries `uptime`'s load and what else was running.
- Hosted tests: suite-level `-only-testing` with TYPE names (never file names — a wrong name runs 0 tests silently; a nested suite is named by its PARENT), the list a zsh ARRAY; every run through `Tools/assert-tests-ran` with its result bundle; read the `skipped:` lines; "Executed 0" is no verdict; "Restarting after unexpected exit" means a missing verdict; count the names against the suites executed. zsh `pipestatus` for piped exits.
- Waiting: synchronous foreground waits only. Start a long run in its own session (perl `POSIX::setsid`) and poll its log in separate short calls, each well under three minutes; never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on. A build or test is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- A whole-suite run gets a watchdog you own: a run at 0% CPU for three minutes is `sample`d into your scratchpad, the stack goes in the findings file, and ONLY your own PID is stopped.
- The resiliency protocol binds: commit your findings file per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commit, never bypassed); LIVE STATUS lines at the top of the findings file from its FIRST commit; every unverified claim marked PENDING. Never `git add -A`; add by path. Never rewrite pushed history. No attribution trailer on any commit. Commit messages say `Part of VX-1233` and what the piece found.
- The repo is PUBLIC: every commit message and note is public copy — no personal identifiers, no absolute home paths (write `~/…`), no session scratch paths in tracked files.
- **You change no tracked source or test file.** A probe is a throwaway file under an ignored path, in the build tree only; `git status --porcelain` stays empty except for your findings file. STOP-AND-RETURN before anything else.
- Do NOT write to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md` or Linear — findings come back in your file; the orchestrator files tickets.
- No subagents, except at most one Sonnet subagent (`model: "sonnet"`), read-only, for an EXTERNAL fact. Repo reading is never delegated.

## LIVE STATUS

| # | Item | State |
|---|---|---|
| 1 | Bout start: both repos pulled, the board snapshot committed and pushed | DONE |
| 2 | VX-1233 minted; worktree, branch and in-flight row | DONE |
| 3 | INV-701 (static trace, then its window plan) | SPAWNING |
| 4 | INV-746 (static trace, then its window plan) | SPAWNING |
| 5 | INV-FRONT (the test app's activation) | QUEUED |
| 6 | The handoffs' ledger — every open item, owned | NOT STARTED |
| 7 | The Debug app dressed for her look (PR #60's branch on the dev store) | NOT STARTED |
| 8 | The docs reconciliation plan | NOT STARTED |
| 9 | Handoff handling as a skill — the ticket, the procedure | NOT STARTED |
