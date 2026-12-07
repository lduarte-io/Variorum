# VX-1261 — Faster test runs: the slow tenth of the Mac tests, and whether more than one process can run them

**STATUS: OPEN 2026-12-06 — kickoff done; unit 1 (the profile) is first.** Worktree `~/dev/variorum-vx-1261`, branch `vx-1261-faster-test-runs`, the Pro. /architect-phase, an overnight run at her word; the stage coordinator is dec5.

## FOR A LATER READER

*(Written at the closeout. Until then: read LIVE STATUS, then the unit records under `notes/plans/vx-1261/`.)*

## Kickoff message (pasted 2026-12-06 into the `vx-1261` window by the wave's coordinator, at her standing instruction)

> /architect-phase VX-1261
>
> The test harness, part two: faster test runs. Read first: `notes/plans/vx-1233-dec-5-sitting.md` — THE TEST HARNESS and THE WINDOW's readings (where the hosted hour goes; the 1,150 unreleased windows) — and VX-1260's record, which changed how the slow tests wait. The members are VX-1261's sub-issues. An overnight run under my defaults in `notes/handoffs/vx-1233-handoff.md`: tests and test helpers may change freely; a change to how the test targets are split or run in parallel comes back to me as a report first. Measure before and after with one whole-Mac run each and put both result lines in the handoff. The fence with the docs and comment pass (VX-1202), if it is still open: you own the hosted test targets' code, the scripts in `Tools/` and the schemes; it makes comment-only edits in test files, edits the Castle lifecycle fixture, and in `Tools/` touches only `WalkKit/README.md`. Where the two meet in one file, its edit yields.
>
> This is an overnight run and I am away: do not wait for me. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. The stage coordinator is dec5, a session on this Mac: announce yourself to it and take every stage act through it. What needs me is held and bundled for the morning while the rest continues.

## Her words that bind this run

- "it would be great if we could also speed up the tests … it's a big part of why making any change at all has become so slow and if I want to speed up the number of features I'm adding, the polish, etc. fixing these test runs is very important." (R-1233-9)
- Her kickoff default 4 (R-1233-38, `notes/handoffs/vx-1233-handoff.md`): "**Faster test runs (VX-1261):** it may change tests and test helpers freely; any change to how the test targets are split or run in parallel comes back to you as a report first."
- "Measure before and after with one whole-Mac run each and put both result lines in the handoff." (the kickoff)
- "we should address the test app not bringing up issues that the real app is showing." (R-1233-7) — a faster test that stops seeing what the app does is a loss, not a gain.
- The gate rule (R-1233-24; the skills carry its four lines): read, never written, by this run.

## THE ROSTER (the sub-issue listing, read 2026-12-06 at kickoff; re-listed before the ladder)

- **VX-1266** (High, Improvement, Confirmed) — the whole-Mac run's slow tenth: "read the slowest hundred for what they actually wait on (fixed sleeps, turn budgets, real animations, repeated mounts at many widths), shorten what can be shortened without loosening what the test holds, and re-measure the run … The phone leg's length is not measured yet and belongs here too."
- **VX-1267** (Medium, Exploration) — can the Mac app's tests run in more than one process at once: "An exploration: measure and report with options; no scheme change lands without her word."

Two members, both Todo at the listing. The docs and comment pass (VX-1202) has merged both its PRs and holds no branch, so the kickoff's fence has nothing left to meet; it is kept below as written.

**Riders (CLAUDE.md's rule): offered in HER BUNDLE, none taken.** She is away, so the default is "not taken". The open Low and Medium tickets beside this run: VX-333 (the `pump()` sweep), VX-964 (the per-test defaults files piling up in the Debug container), VX-965 and VX-1023 (tests writing the shared Debug defaults), VX-780 and VX-1015 (test hosts opening the shared dev store), VX-1215 (comments that assume parallel hosted suites), VX-1296–VX-1299 and VX-1312 (the waits VX-1260 ticketed), VX-1313, VM-241. Unit 1 and unit 5 READ the sharers among them as context (they are what VX-1267 asks about) and change nothing for them unless a ruling here says so.

## WHAT IS MEASURED GOING IN

- **The BEFORE line (A-1261-3):** "━ Test run with 6952 tests in 1216 suites passed after 3265.475 seconds with 15 known issues." — VX-1260's merge gate, the whole Mac target in the normal host, QUIET, 2026-12-06 17:17:44–18:15:07, load 1.2 at its start and 1.5 at its end, prebuilt products. Its code is this run's starting code (`git diff bfc79e377 origin/main -- . ':!notes'` is empty; checked by the orchestrator and by dec5). The log and the result bundle are kept on the Pro: `~/dev/variorum/App/Variorum/DerivedData/vx1260-evidence/gate/normal/` (READ ONLY).
- **Five whole-Mac runs on record within a day agree to about one percent:** 3,281.6 s (VX-1151's gate, 6,939 tests), 3,260.6 s (VX-1233's leg E), 3,305.1 s and 3,265.5 s (VX-1260, normal host), and 3,409.8 s and 3,370.9 s with the test app in front.
- **The phone:** "━ Test run with 1335 tests in 239 suites passed after 926.653 seconds with 6 known issues." (VX-1260's gate, a fresh iPhone 17 Pro iOS 26.2). Its log: `…/vx1260-evidence/gate/phone/phone.log`.
- **The orchestrator's first reading of the before-run's log (a throwaway script, one run; unit 1 re-derives it — a READING until then):**
  - **CORRECTED by unit 1 (2026-12-06, MEASURED): there is no missing quarter.** The orchestrator's script read "about 2,407 s of test time, so about 860 s inside no test" — wrong: it missed the 174 parameterized tests (856.9 s), whose end lines say "with N test cases" and begin with a zero-width space. The tests' own durations sum to 3,264.0 s of the run's 3,265.5 s, and the wall clock never runs more than 1.72 s ahead of the running sum. What IS outside the run line: xcodebuild's own 178 s (3,443 s of wall time against the 3,265 s line) — about 144 s of it after the session's system log archive ends (a 331 MB archive in the result bundle; that the archive's collection is the cause is a READING until unit 1's leg L).
  - The same script's size and suite sums below leave out those 174 tests, so they understate; unit 1's record (`notes/plans/vx-1261/unit-1-profile.md`, pieces 1 and 2) is the account to read.
  - By size (understated): 89 tests of 5 s or more take 655 s; 547 tests of 1–5 s take 1,179 s; 1,784 tests of 0.05–1 s take 519 s; 4,323 tests under 0.05 s take 55 s.
  - By suite: the ten slowest suites take 545 s, the fifty slowest 1,313 s (55% of the tests' time), the two hundred slowest 2,080 s (86%). The slowest: the Welcome arrangement (85 s, 16 tests), the Outline's landing (68 s), the takes article's scroll memory (59 s), the sample library (58 s), the tour's start (51 s), the mode switch's comfort band (50 s), Write's take panel (47 s), Read ▸ Scroll's chapter landing (45 s). The slowest single test: `theEstimateIsWithinTheStatedBoundOfEverySherlockStory` (29 s).
  - By run order, the tests' time per quarter of the run: 438 s, 580 s, 693 s, 696 s. Whether that is the tests themselves or the run slowing as it goes is not known.
- **From VX-1233 (THE WINDOW):** the host holds 21 windows at a solo leg's start, 146 after 35 suites and 1,150 by suite 992 of a whole run; a test's turns ran about 1.7 times slower in two whole runs than alone (the Esc pin's ⌘F at about 1,010 ms against 531–631 ms). That the windows are why is a READING.
- **From VX-1260's unit 4:** Table 1 of `notes/plans/vx-1260/unit-4-waits.md` lists every wall-clock-paced thing in the product (C1–C31) and which of them a test can set or inject today; Table 3 counts the wait helpers by shape; `HostedEventWait.swift` is the shared event wait.

## THE UNITS

One acceptance unit per implementer session, strictly sequential, one PR. The evidence of this kind of work is the measured run: a unit closes on its own before-and-after numbers and its suites green, and the run closes on the whole-Mac AFTER line.

| # | Unit | Member | Evidence that closes it | Record |
|---|---|---|---|---|
| 1 | The profile: where the hour goes, measured | VX-1266 | The run's time accounted whole (the 860 s located); the slowest hundred tests and the fifty slowest suites each classed by what they wait on; a test's cost late in a run against alone, measured; the levers table with each lever's seconds | `notes/plans/vx-1261/unit-1-profile.md` |
| 2 | The run's own overhead, removed | VX-1266 | Each lever the architect rules from unit 1 that is not a property of one test (what the run adds around and between tests, what piles up): built test-side, its saving measured like for like | `notes/plans/vx-1261/unit-2-overhead.md` |
| 3 | The slow classes, shortened | VX-1266 | Each ruled class of slow tests shortened by one shared mechanism; per-suite seconds before and after; the old-to-new table showing nothing pins less; the changed suites green in three launches | `notes/plans/vx-1261/unit-3-slow-classes.md` |
| 4 | The phone's run, profiled | VX-1266 | The phone run's profile from its kept log; what the Mac's levers carry over; the ruled changes measured on a simulator | `notes/plans/vx-1261/unit-4-phone.md` |
| 5 | More than one process: what collides, measured, and her report | VX-1267 | The inventory of what two hosts share; the measuring legs under dec5's shape; the report in plain words with options and her questions — nothing else lands | `notes/plans/vx-1261/unit-5-processes.md` · the report `notes/plans/vx-1261/report-more-than-one-process.md` |

Units 2 and 3 are shaped by unit 1's findings: the architect rules the levers after it returns (A-1261-4) and writes their briefs then. A unit that turns out to hold more than one session's work returns at a clean seam with its remainder listed; the architect decides between another session and a ticket.

**The sizing rule, said plainly (PhaseSizingGuidance — guidance to raise):** this run holds five small units under one theme, none of them phase-sized, for two members; VX-1260 ran five the same way at her word. It is in HER BUNDLE as a line, not a question.

## THE CAST

Fable orchestrates (this session, the architect). `opus-implementer` (xhigh), a fresh one per unit, one at a time. `opus-reviewer` (xhigh), fresh per ladder round, running `notes/REVIEW_PROMPT.md` verbatim. No Fable subagent. Implementer and reviewer may each run at most one Sonnet subagent, read-only, for an EXTERNAL fact (what Xcode 27.1 does with a flag, say).

## PREFLIGHT (2026-12-06; said plainly where it was partial)

Read whole by the orchestrator: CLAUDE.md and its loaded canon; `notes/handoffs/vx-1233-handoff.md`; in `notes/plans/vx-1233-dec-5-sitting.md` its FOR A LATER READER, the SITTING RECORD, THE TEST HARNESS and "THE INVESTIGATION — the orchestrator's readings" through INV-746's return; VX-1260's record whole, its handoff, and unit 4's record through Table 1; `notes/SessionResiliencyProtocol.md`; `notes/REVIEW_PROMPT.md`; `notes/PhaseSizingGuidance.md`; the `opus-implementer` and `opus-reviewer` definitions; the member tickets; dec5's coordinator memory for the window. Read in part: the master plan (the in-flight table and the latest closeout); `notes/TICKETS.md` (this run's Area); `notes/QUESTIONS.md` (#272 with its addenda, #295's pointers — not read whole: this run touches no product behaviour); the stage-coordinator skill (the protocol, the merge rules, the gate rule); `notes/plans/workflow-transition-2026-10-06.md` not re-read (CLAUDE.md carries its rules). Not owed: SurfaceContracts, OperationContracts, SyncSpec, MCPSpec, CastleRules — no surface, operation or seam of theirs changes. `notes/TEXTKIT2_NOTES.md` §0, §3's macOS 27.0 findings and §4 are required reading for an implementer whose changed tests sit on the pane surface or the editor.

## BINDING PRINCIPLES

The 13b constitution P-1…P-9 and its application notes bind every unit, byte-verbatim from the `/architect-phase` skill (read them there; carried by reference, as VX-1260's plan and `notes/plans/vx-1085-execution-plan.md` §6 did, to keep this file readable whole). VX-1260's H-1…H-5 bind every wait and known issue this run touches (`notes/plans/vx-1260-what-the-gate-sees.md`, BINDING PRINCIPLES): a wait is for the event; a forcing is by construction; a known issue admits one state; nothing weakens a pin; the gate rule is read. This run adds:

- **S-1 — a faster test holds what it held.** Every expectation a changed test made, it still makes, against a state reached the same way or a provably equivalent one; the unit's record maps old to new for every test whose structure changed. A wait gets shorter only by waiting for the event itself (H-1) — never by a shorter sleep or fewer turns against the same clock, which is a flake being made.
- **S-2 — measured before, measured after.** No lever is built without its cost measured first (the seconds of a whole run it removes). Each built lever's saving is measured like for like — the same products but for the change, the same host shape, the same suites, three launches — and written beside its prediction. A lever whose saving does not show is taken back out, not kept on faith.
- **S-3 — the product's clocks are the product's.** No product file changes (A-1261-5). A test may set a clock the product already lets a test set ONLY where the test's claim does not rest on that clock's real value; a test that pins what a landing, a flash or a debounce does at its real pace keeps the real pace. A lever that needs a new seam in the app is not built: it returns as a proposal with its measured saving, for her.
- **S-4 — her fence.** Nothing changes how the test targets are split or run in parallel: no scheme, test plan, target membership, parallelization setting or trait, run order, or gate line. VX-1267's legs measure; what they suggest goes to her as a report. A `Tools/` script that only reads a run's log or result bundle is not such a change.
- **S-5 — a number carries its conditions.** Every timing is written with the tree, the products, the host shape, `uptime`'s load and what else ran; a comparison is between like and like or says what differs.
- **S-6 — a leak is named before it is swept.** If the run piles something up (windows, models, observers, timers), the record says who holds it: a test that never lets go is test-side and fixed here; the APP holding what it should release is a product finding — ticketed, its test keeps saying so, and nothing in a test helper is allowed to hide it.

## ARCHITECT'S RULINGS (repo-first; A-1261-n)

- **A-1261-1 — records.** This file is the run's one plan; each unit's working record is its own file under `notes/plans/vx-1261/`, opened by the implementer's NOT DONE line and LIVE STATUS from its first commit. Probe sources that produced evidence are kept as text under `notes/plans/vx-1261/probes/` (`*.swift.txt`), never compiled into a committed tree.
- **A-1261-2 — who runs what on the stage.** An implementer runs its own targeted windows (prebuilt products, `test-without-building`) on a GO the orchestrator relays from dec5. The whole-target runs are the orchestrator's hands. Every whole-target run is started by a runner that writes the run's own result line, the `assert-tests-ran` verdict and its start and end `uptime` into the run's evidence folder, and RELEASES THE CLAIM ITSELF when the run ends — so a session that dies mid-run leaves a released stage and a result on disk (VX-1260's claim lapsed unreleased when its orchestrator hit a limit).
- **A-1261-3 — the BEFORE line is VX-1260's gate run in the normal host; no second before-run.** Her words ask for one whole-Mac run before and one after. That run measured this run's starting code an hour before the kickoff, quiet, and its log and result bundle are kept; a fresh one would spend an hour of the stage on the same number (five runs agree to a percent). dec5 accepted it and set the AFTER's shape to match: the normal host, quiet, prebuilt `test-without-building`, the whole `VariorumTests` target, any machine difference named beside it. PROVISIONAL, hers to overrule (HER BUNDLE): one word and a fresh before-run is measured on `origin/main`'s products.
- **A-1261-4 — the levers are ruled after the profile.** Unit 1 measures and proposes; the architect rules which levers are built, in which unit and order, and writes units 2 and 3's briefs from that ruling. The order's default: what the run adds around every test first (it multiplies), single slow classes after.
- **A-1261-5 — no product file, no canon, no split.** The run owns the hosted test targets' code and helpers and the scripts in `Tools/`. The schemes are read and not changed (S-4). A unit that believes it needs a line in the app, in `App/Variorum/Shared/`, in `Sources/`, in a scheme or the project file stops and returns with the proposal. Never the editor seam, `Sync/`, custody, an operation or a schema.
- **A-1261-6 — unit 5 measures under dec5's shape and lands only words.** Two test hosts may run at once under one claim, as a measurement: (a) both halves hold only suites that post no real pointer events and need no key window, and the READY says how they were chosen; (b) the Debug defaults domain is exported before and after (`defaults export io.lduarte.Variorum.debug`, into `~/.variorum/`) and the key delta reported; (c) whatever touches the dev store is named, and a change left in it is reported, never silently restored; (d) the normal host only, nothing activated; (e) a collision found is a finding for her report, not something fixed under the claim. From unit 5 the PR carries the report and the unit's record, and a read-only measuring script only if one is worth keeping.
- **A-1261-7 — the merge gate's shape (dec5 noted it).** The core package headless under the width cap; then under one claim: the whole Mac target in the normal host (that run IS the AFTER line), the whole Mac target ACTIVATED through `Tools/active-host` (evidence that the shape VX-1260 built still holds after this run's helper changes — her call on activated gates, QUESTIONS #295, is untouched and this run words no gate line), and the whole phone target on a fresh iPhone 17 Pro iOS 26.2 created and deleted under the claim. The prediction is written before any leg runs.
- **A-1261-8 — a `Tools/` script from this run only reads.** A profile reader over a run's log or result bundle may land with its usage header as its documentation. Nothing this run adds to `Tools/` acts on the screen, an app, the stage or a store.

## FINDINGS (what the run found; each owned)

*(None yet.)*

## Review foci (written at plan time, before any implementation; each is a mandatory check for the cold reviewer)

1. Every wait this run shortened waits for the event it names, under a bound whose expiry fails by name; none became a shorter sleep or a smaller turn count against a clock (S-1, H-1).
2. No test pins less than before: for each test whose structure changed (a shared mount, merged cases, a moved setup), every original expectation still runs against a state reached the same way or shown equivalent, and the record's old-to-new table is complete (S-1, H-4).
3. A changed shared helper or teardown cannot hide an app leak, an app crash at close, or a state the next test should have been protected from; the tests that pin "lets go" behaviour still pin it, red where they were red (S-6).
4. Nothing changed how the test targets are split or run in parallel: the schemes, the project file's test-target membership and any test plan are byte-identical to main's; no parallelization trait, setting or environment knob was added; the run order is unchanged except where a file was not renamed (S-4).
5. Nothing outside the hosted test targets, the core package's tests, `Tools/` and this run's records under `notes/plans/` changed; no product file, canon line or skill (A-1261-5).
6. Every saving the record claims is a measured number with its conditions, found in a kept log or a quoted result line; a prediction is marked as one (S-2, S-5).
7. Comments in the touched files follow CLAUDE.md's comment rule; test oracle explanations and measured AppKit/TextKit mechanism notes are kept.
8. Any script added to `Tools/` only reads; it cannot act on the screen, an installed app, the stage or a store (A-1261-8).
9. The report for her (unit 5) states what was measured as measured and what is a reading as a reading, presents options without choosing among them, and asks her questions she can answer one at a time.

## The fence with the docs and comment pass (VX-1202)

As her kickoff states it. That pass merged both its PRs on 2026-12-06 and holds no open branch; if it reopens, where its edit meets a file this run changed, its edit yields.

## Kept for this run (READ ONLY)

- VX-1260's whole-run evidence in the main checkout's ignored build folder on the Pro: `~/dev/variorum/App/Variorum/DerivedData/vx1260-evidence/` — `gate/normal/` (the BEFORE run: `normal.log`, about 150 MB, and `normal.xcresult`), `gate/active/`, `gate/phone/`, `gate/core.log`, `whole-1/`, `active-1/`. Kept until VX-1258 and VX-1293 close; nothing in it is moved, edited or deleted by this run.
- VX-1233's window logs: `~/dev/variorum/App/Variorum/DerivedData/vx1233-evidence/`.

## ENVIRONMENT TRAPS (binding; every unit brief carries this section — an implementer reads it here)

- Work ONLY in `~/dev/variorum-vx-1261` on branch `vx-1261-faster-test-runs`. Never touch `~/dev/variorum` (main's checkout — READ `notes/TICKETS.md` and the kept evidence folders there, nothing else) or `~/dev/variorum-vm-271`.
- Instance checks: `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`, discriminated by PATH (the test host matches mid-run). Never quit or kill a real-store instance. No Release build, nothing into `/Applications`. Never put the literal path of the installed app's executable folder in a command line — write it with a bracket, `/Applications/[V]ariorum.app/Contents/MacOS`.
- Headless work needs no stage and runs freely: `swift build` / `swift test` on the package (a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`), and `xcodebuild build` / `build-for-testing` from `App/Variorum/` (scheme `Variorum`, destination `platform=macOS`, configuration exactly `Debug`; `-derivedDataPath DerivedData/vx1261-u<N>` — gitignored, one per unit, about 3 GB each; delete a set when its unit closes). NEVER add a custom build configuration.
- **EVERY `xcodebuild test` / `test-without-building` run and anything on screen needs a HELD stage claim, and the claim comes only through the orchestrator** (dec5 coordinates; claim name `vx-1261`). An implementer never claims on its own, never messages dec5, and never runs a hosted test until the orchestrator's message carries the GO with the exact claim line. It prepares a WINDOW PLAN (below), commits and pushes, and ends its turn with the word READY; the orchestrator resumes it inside the window. After the window: `Tools/stage release --who vx-1261`, then the result line. A pre-approved renew is spent only at the minute the GO names, never early (`Tools/stage renew` resets the claim to now plus N).
- **The result line of every hosted run quotes the run's own line** ("Test run with N tests in M suites passed|failed after … with K issues (including J known issues)"), gives the executed and skipped counts, names EVERY failing test, and adds: restarts ("Restarting after unexpected exit" means a missing verdict), zero instances by path, the count of new `~/Library/Logs/DiagnosticReports/Variorum-*.ips` since the leg began, and `pgrep -fl "Problem Reporter"`.
- **Every timing carries its conditions (S-5):** `uptime` at the leg's start and end, the tree's SHA, the products folder, and what else was running. No machine-wide load generator (`yes` or the like): contention forced inside one test process is the instrument. A timing leg asks for a QUIET machine in its READY.
- Hosted tests: suite-level `-only-testing` with TYPE names (never file names — a wrong name runs 0 tests silently; a nested suite is named by its PARENT), the list a zsh ARRAY with its count stated; every run through `Tools/assert-tests-ran` with a fresh result bundle (`Tools/assert-tests-ran --help` prints the invocation convention); read the `skipped:` lines; "Executed 0" is no verdict; Swift Testing's count includes skipped tests. zsh `pipestatus` for piped exits. A knob reaches the test host as `TEST_RUNNER_<NAME>=…` in front of `xcodebuild` (the prefix is removed in the host).
- The kept logs are large (the BEFORE run's is about 150 MB): read them with `LC_ALL=C grep -a` or a script, never whole. They are READ ONLY: copy nothing into the repo but numbers and short quoted lines.
- Waiting: synchronous foreground waits only. Start a long run in its own session (perl `POSIX::setsid`; this Mac has no `setsid(1)`) and poll its log in separate short calls, each well under three minutes (`grep -q '<EXIT LINE>' <log> && break; sleep 5`); never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on. A build or test is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- Throwaway probes live ONLY under the ignored `App/Variorum/VariorumTests/scratchpad/` (every file under `VariorumTests/` compiles into the hosted target), are named `ZZ…` so they sort last (or `AAA…` when a probe must run first — say so in the record), are deleted before the unit's final build, and their source is kept as text under `notes/plans/vx-1261/probes/` when they produced evidence.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commit, never bypassed); the unit record's LIVE STATUS from the FIRST commit, flipped in the same commit as each piece; every unverified claim marked PENDING; commit BEFORE any behavioural revert, name the revert in the record before it starts, restore with `git restore --staged --worktree <file>` and verify with `git diff` empty. Never `git checkout <commit> -- <file>`. Never `git add -A`; add by path. Never rewrite pushed history. No attribution trailer on any commit.
- Commit messages say `Part of VX-<member>` and state the measured cost and the change. The repo is PUBLIC: every commit message and note is public copy — no personal identifiers, no absolute home paths (write `~/…`), no session scratch paths in tracked files.
- **STOP-AND-RETURN (say what and why in the unit record, commit, push, end your turn, before writing the line):** any file outside `App/Variorum/VariorumTests/`, `App/Variorum/VariorumMobileTests/`, `App/Variorum/VariorumUITests/`, `App/Variorum/VariorumMobileUITests/`, `Tests/`, `Tools/` (never `Tools/WalkKit/README.md`), and your unit's record and probe files under `notes/plans/vx-1261/`. That means: no product source (`App/Variorum/Variorum/`, `App/Variorum/Shared/`, `Sources/`), no `Package.swift`, no dependency, **no scheme, test plan or project file** (S-4), no canon or skill file, no CLAUDE.md.
- Decisions the brief does not make come back to the orchestrator in the unit's record under FOR THE ORCHESTRATOR. Do NOT write to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md`, this plan file or Linear — the orchestrator owns them.
- Comments in code follow CLAUDE.md's comment rule: what is true now and why, at most one pointer; no dates, no ladder, round or unit ids, no status words. Test oracle explanations and measured TextKit/AppKit mechanism notes are kept.
- No subagents, except at most one Sonnet subagent (`model: "sonnet"`), read-only, for an EXTERNAL fact. Repo reading is never delegated.
- Watch your context: past about 400k tokens, commit, write what remains in the record's LIVE STATUS, and return.

**The WINDOW PLAN an implementer leaves in its unit record before READY:** (1) the built tree's SHA and the DerivedData path; (2) each leg — the TYPE-name array with its count, the knobs, the expected totals, and the predicted reading named before it runs; (3) each forced or reverted leg — exactly what is forced or reverted, what is predicted RED and what stays green; (4) minutes per leg, honestly; (5) whether the leg wants a QUIET machine.

## STAGE & COORDINATION

dec5 holds the Pro's stage (announced and logged at the kickoff, 2026-12-06; this run is the only open effort). The protocol, as dec5 gave it: REQUEST early (done at the announce) · READY separately, only when built and able to start NOW, with the tested SHA, the products folder, the TYPE-name array and its count, minutes, and QUIET yes or no · GO only from dec5 with the exact claim line — a free stage is never an invitation · RELEASE, then one line per leg quoting the run's own line, the executed and skipped counts, every failing test by name, restarts, new `.ips`, zero instances by the strict forms. Renews are pre-approved per GO and spent only at the named minute. dec5 reads every gate by her gate rule. Merges serialize through dec5. Its four rulings on this run's plan are A-1261-3, A-1261-6 and A-1261-7 above, and: disk is 72 GiB free at the kickoff, product sets are pruned as units close, dec5 asks if it nears 40.

## LIVE STATUS (the orchestrator flips rows; an implementer flips its own unit record's lines in its own commits)

| # | Item | State |
|---|---|---|
| 0 | Kickoff: preflight, the worktree and branch, the in-flight row (`fcaac2623` on main), the announce to dec5, the roster, the tickets In Progress | DONE 2026-12-06 |
| 1 | Unit 1 — the profile (VX-1266) | **HEADLESS PIECES DONE, THE WINDOW ASKED (19:30).** Piece 1: the run's time accounted whole — the tests sum to 3,264.0 of 3,265.5 s (the orchestrator's 860-s reading was a counting error, corrected above); xcodebuild's 178 s tail named. Piece 2: the fifty slowest suites and the hundred slowest tests classed (of the hundred's 1,158 s: fixed wall-clock settles 415, fixed turn counts 168, per-test sample-library seeds 166, product clocks the tests pin 149, sweeps 76, real services 58, real work 48, VX-229's never-arriving release wait 40, scans 22, mounts 16). Piece 3's kept-logs half: the same tests cost 1.27–1.85 times more inside a whole run than alone. Built at `4edc1938d` (code = the BEFORE run's), products `DerivedData/vx1261-u1`, the probe ignored and kept as text. Spot-checked by the orchestrator (commits, the clean tree, the empty code diff). Owed: the window (legs P1 · H · B · K · E · P2 · A1–A3 · L), the levers table, the cleanup |
| 2 | Unit 2 — the run's own overhead (VX-1266) | NOT STARTED — its brief is written after A-1261-4's ruling |
| 3 | Unit 3 — the slow classes (VX-1266) | NOT STARTED — its brief is written after A-1261-4's ruling |
| 4 | Unit 4 — the phone's run (VX-1266) | NOT STARTED |
| 5 | Unit 5 — more than one process, and her report (VX-1267) | NOT STARTED |
| 6 | The final comment pass over every touched file | NOT STARTED |
| 7 | The ladder (one, over the whole diff) | NOT STARTED |
| 8 | The merge gate (A-1261-7) — its normal-host Mac leg is the AFTER line | NOT STARTED |
| 9 | Closeout | NOT STARTED |

## WHERE THE ORCHESTRATOR GOT THINGS WRONG (kept for the handoff)

- The first reading of the BEFORE run's log said a quarter of the run (about 860 s) was inside no test's time, and that line went to her in the kickoff report. It was a counting error in a throwaway script (the parameterized tests' lines were missed); unit 1 corrected it within the hour. The tests account for the whole run.

## TICKETS FILED BY THIS RUN (triaged at the closeout; listed in the handoff)

*(None yet.)*

## HER BUNDLE (held for her; each built to the stated default and flipped at her word)

- **The BEFORE line is VX-1260's gate run, not a fresh run (A-1261-3).** Same code, an hour earlier, quiet, its log kept. Say the word and a fresh before-run is measured on main's own products.
- **The sizing:** five small units under one theme, one PR, as VX-1260 ran.
- **Riders not taken:** the list under THE ROSTER.

## UNIT BRIEFS

### UNIT 1 BRIEF — the profile: where the hour goes, measured (VX-1266)

**You measure and read; you change no test.** The one thing you may add to the tree is a read-only profile script under `Tools/` (A-1261-8), if it is worth keeping for the next person who asks where a run's time went. Your record is `notes/plans/vx-1261/unit-1-profile.md`: its first line a NOT DONE line kept current, then LIVE STATUS, from your first commit. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code, read by you) · **READING** (not yet shown).

**Required reading, yourself, before anything else:** CLAUDE.md and the canon it loads · this plan whole · `notes/SessionResiliencyProtocol.md` · VX-1266's text (quoted under THE ROSTER) · in `notes/plans/vx-1233-dec-5-sitting.md`: THE TEST HARNESS, and under THE WINDOW the 701-D and 701-E rows with "What the whole-target leg adds" and INV-701-READ's "Why the real pin passes alone and fails in a whole run" · `notes/plans/vx-1260/unit-4-waits.md`: Tables 1 and 3 and what the second session wrote about Write's settle hop · `App/Variorum/VariorumTests/HostedEventWait.swift` · `Tools/assert-tests-ran` (`--help`, and how it reads a result bundle) · the BEFORE run, READ ONLY: `~/dev/variorum/App/Variorum/DerivedData/vx1260-evidence/gate/normal/` (`normal.log`, `normal.xcresult`, `meta.txt`).

**The four pieces.**

1. **The run's time, accounted whole.** From the BEFORE run's result bundle and log: every test's and every suite's duration and its place in the run. Then the question the orchestrator's first reading opens (WHAT IS MEASURED GOING IN): the tests' own durations sum to about 2,407 s of 3,265 s. Find the other 860 s — where in the run it falls (before the first test, at suite boundaries, after the last test, somewhere a suite's or a test's reported time does not cover), whether it is spread evenly or grows as the run goes, and what the host is doing there. Use the result bundle's own times where it has them and the log's timestamped lines where it does not; say which. If the kept run cannot answer it, say what measurement would (a probe that stamps a clock at each suite's first and last test, say) and put it in your window. Also account xcodebuild's 178 s outside the run line (launch, the result bundle's writing).
2. **What the slow tests wait on.** For the hundred slowest tests and for every suite among the fifty slowest (they overlap heavily): read the test and what it calls, and class what its seconds are spent on — a fixed sleep; a turn budget; a wait for a product clock (name it by Table 1's C-number and say whether the test PINS that clock's behaviour or merely sits through it); mounts repeated across widths, voices or cases; a large fixture built per test (the sample library, a seeded store, real services booted); a scan over the source tree; real work that is the test's point. One row per test, or one per suite where its tests share a shape. For each class: how many tests, how many seconds of the run.
3. **Does a test cost more late in a run than alone?** Two measurements, in one stage window:
   - **Alone against in-run.** A dozen or so suites chosen across the run's order (early, middle, late) and across classes, each run ALONE in a fresh host three times, set beside its duration in the BEFORE run. The orchestrator's quarter sums (438, 580, 693, 696 s) and VX-1233's 1.7 times are the leads; this is the measurement.
   - **What piles up, by construction.** In a probe: leave N windows of the kind the tests leave (read how the common mounts make and drop their windows first, and say what holds a dropped window alive — `NSApp.windows`, a retained hosting view, a model, an observer) for N at several steps up to the 1,150 VX-1233 photographed, and at each step time one standard mounted test and one settle turn. Then the same with the windows closed and released. If cost follows N, say what in a leftover window costs (layout, display cycles, observation, defaults notifications) as far as a `sample` of the host shows. Count what else grows through a run where it is cheap to count (live models, observers, timers, the per-test defaults files VX-964 names) — only what a number can be put on.
4. **The levers table — then RETURN.** Every way the run could be made shorter that pieces 1–3 show, one row each: the mechanism; the seconds of a whole run it would remove (MEASURED, or estimated with its arithmetic shown); what it risks for what the tests hold (S-1) and for what the gate sees (her words: the test app must show what the real app shows); and its kind — **test-side** (this run may build it), **needs a seam in the app** (not built: a proposal for her, S-3), **a split or parallel change** (not built: it goes to unit 5's report, S-4), or **an app finding** (the app holds or does something it should not: a ticket, S-6). Rank by seconds. Recommend an order and a cut for units 2 and 3. You build none of it: the architect rules the levers (A-1261-4).

**Your window (through the orchestrator; say QUIET — these are timings):** the alone legs, the pile-up probe, and whatever piece 1 needs. Prebuilt products at `origin/main`'s code plus your probe, in `DerivedData/vx1261-u1`.

**The evidence that closes your part:** piece 1's account adding up to the run's 3,265 s within what you can state · piece 2's table with every one of the hundred classed · piece 3's two measurements with their result lines and conditions · the levers table · the probe deleted, its source kept as text, `git status --porcelain` empty.

**What you return:** the account in a paragraph · the classes with their counts and seconds · the two measurements · the levers table with your recommended order and cut · anything under FOR THE ORCHESTRATOR · what you did not verify · your context size.
