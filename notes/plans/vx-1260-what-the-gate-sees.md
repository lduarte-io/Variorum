# VX-1260 — What the gate sees: the two failing Takes tests, an active test app, the waits and known-issue sweeps

**STATUS: OPEN — RUNNING since 2026-12-06 (overnight, the author away; /architect-phase). LIVE STATUS below says where it stands.** Worktree `~/dev/variorum-vx-1260`, branch `vx-1260-what-the-gate-sees`, the Pro. One PR for the five units (R-1233-43).

## FOR A LATER READER

*(Written at the closeout from the settled facts. Until then: LIVE STATUS, then the unit records under `notes/plans/vx-1260/`.)*

## Kickoff message (pasted 2026-12-06 into the `vx-1260` window)

> /architect-phase VX-1260
>
> The test harness, part one: what the gate sees. Read first: `notes/plans/vx-1260-what-the-gate-sees.md`; `notes/plans/vx-1233-dec-5-sitting.md` — its FOR A LATER READER, THE TEST HARNESS, and "THE INVESTIGATION — the orchestrator's readings" with THE WINDOW's table; then the three findings files under `notes/plans/vx-1233/` (`inv-vx-701.md` §9 first, `inv-vx-746.md`, `inv-front.md`). The members are VX-1260's sub-issues (list them; the listing is the roster). The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews.
>
> This is an overnight run and I am away: do not wait for me. My answers are in already. The units: all five in the plan's table, in order, each closed on its own evidence, one PR (R-1233-43). The three decisions: my kickoff defaults in `notes/handoffs/vx-1233-handoff.md` (R-1233-38). Anything else that needs me is held and bundled for the morning while the rest continues.
>
> The stage coordinator is dec5, a session on this Mac: announce yourself to it and take every stage act through it. The docs and comment pass (VX-1202) runs beside you: the fence is in the plan file. The faster-test-runs umbrella VX-1261 runs after this one; the coordinator starts it when your PR has merged.

Her word in the session, after the preflight (2026-12-06): "ok I want you to run overnight, as stated. let me know now if there's any issue you need help with, before I'm away". Answered: no blocker; the two defaults named to her are the riders line below and A-1260-4.

## Her words that bind this run

- "we should address the test app not bringing up issues that the real app is showing."
- "we should definitely try bringing it forward from outside." (Tried at VX-1233: it works.)
- "yeah ok we should definitely improve the testing process … fixing these test runs is very important. I'm happy to make this harness effort now."
- The gate rule she agreed to (four lines; VX-1235 lands them in the skills — this run reads them, it does not write them): a failure is a known flake only if the test is on a short written list with an open ticket and passes alone right after; it is never called green — the gate line quotes the run's own result; no pass when the run's own changes touch the code that test covers; twice in a row and it stops being a flake.
- Her kickoff defaults (R-1233-38, `notes/handoffs/vx-1233-handoff.md`, which governs): **1** — "aim for the whole-Mac gate running with the test app brought forward from outside, so every test runs where the real app runs. The run first measures one whole activated run and reports what breaks; it adopts that shape only if the breakage is a small named set it can fix … Otherwise it stops at a helper for the focus-dependent tests and brings you the list." **2** — the Esc race's app-side fix is not in this run: it is VX-1293, under Takes & Compare; "The harness run does the test side and adds a test that deliberately hits the race, marked as a known issue against the fix's ticket". **3** — "The gate's shape follows from 1; nothing else about gates changes in this run."

## What is settled going in (each with its evidence in the sitting's record)

- **The Esc pin (VX-701).** When the find bar's one focus request lands after the Takes article's second entry-landing correction has re-laid out the column, SwiftUI's focus bridge makes a read pane first responder in place of the field (25 of 25 starved forced cases; the same call picks the field in all 56 held ones). The pin presses ⌘F after a fixed number of turns while the corrections run on the wall clock; alone ⌘F comes first, in a whole run it comes after. The same on four trees from before VX-982 to main. A forcing that reproduces it exists (`notes/plans/vx-1233/probes/ZZVX701ProbeTests.swift.txt`, the `hop2` moment).
- **The soak's seed 21 (VX-1262).** A mint behind a dirty autosave is adopted late; a check that runs between the adoption and the next draw reads four cards for a fan of five. Forced on both trees, the same timeline (`ZZVX746SoakProbeTests.swift.txt`).
- **The test app can be brought forward (VX-1263):** from outside by System Events (the walk kit's own line), by LaunchServices, and from inside by an activation-policy flip; plain `activate` calls are refused. In an active host nine of the ten most at-risk suites pass; `LibraryWhenGridKeys…`' two premise-guarded tests fail. A SwiftUI focus request lands in the inactive host without a key window, so an inactive app is not the Esc pin's cause.
- **The host keeps its windows:** 21 at a solo leg's start, 146 after 35 suites, 1,150 by suite 992 of a whole run. Whether that is what slows each turn is a READING; it belongs to VX-1266 unless this run needs it.
- **A second focus-arrival red in a whole run:** VX-1287 (`BookMintLandingTests`, seen once).

## THE ROSTER (the sub-issue listing, read 2026-12-06 at kickoff; re-listed before the ladder)

VX-701 (High, Bug) · VX-1262 (Medium, Bug) · VX-1263 (High, Improvement) · VX-1264 (Medium, Debt) · VX-1227 (Low, Bug) · VX-1287 (Medium, Bug) · VX-1265 (Low, Debt). Seven members, all Todo at the listing. Related, not a member: VX-1293 (the Esc race's app-side fix, under VX-1170).

**Riders (CLAUDE.md's rule): offered, not taken.** The one adjacent open ticket in this run's Area is VX-333 ("pump() runs no main-queue hop inside a main-actor test — sweep pins that rely on it"). It was named to her before she left, with "not taken" as the default, and she let the default stand ("I think your defaults can stand and that's fine"); unit 4's implementer reads it as context for its inventory and changes nothing for it; it is in HER BUNDLE.

## THE UNITS

**Her answer before the kickoff (R-1233-43, by the question tool): "All five, in order (Recommended)"** — one run, one PR, each unit closed on its own evidence. The sizing rule's two-unit ceiling was put to her in that question.

| # | Unit | Members | Evidence that closes it | Record |
|---|---|---|---|---|
| 1 | The Esc pin tells the truth | VX-701 | A forced pin red on today's code; the pin's own wait made to wait for the landing; the oracle narrowed to the ring's take; a whole-target run | `notes/plans/vx-1260/unit-1-esc-pin.md` |
| 2 | The soak waits for the thing | VX-1262 | The forced probe as a pin, red on old; the soak's settle waiting for the adoption and the draw | `notes/plans/vx-1260/unit-2-soak.md` |
| 3 | An active test app, as she chooses it | VX-1263 | The road as a tool; the suites that assume the inactive host named and handled; one whole-target run in the chosen shape | `notes/plans/vx-1260/unit-3-active-host.md` |
| 4 | Waits that count turns, swept | VX-1264 · VX-1227 · VX-1287 | The inventory; each changed wait with its forcing or its reason | `notes/plans/vx-1260/unit-4-waits.md` |
| 5 | Known-issue checks a broken setup can satisfy, swept | VX-1265 | The inventory; each narrowed check red on a forced bad setup | `notes/plans/vx-1260/unit-5-known-issues.md` |

One acceptance unit per implementer session, strictly sequential. Unit 3 is two sessions around the orchestrator's measuring run (the tool; then the named set's handling). A unit's record lives in its own file so this plan stays short enough to read whole; this file carries the briefs, the rulings, LIVE STATUS and the closes.

## Three decisions for her at the kickoff

**Answered before the kickoff (R-1233-38; the defaults quoted under "Her words that bind this run" govern):** 1 — the active test app's shape; 2 — the Esc race's app-side fix goes to VX-1293; 3 — follows from 1.

## THE CAST

Fable orchestrates (this session, the architect). `opus-implementer` (xhigh), a fresh one per unit, one at a time. `opus-reviewer` (xhigh), fresh per ladder round, running `notes/REVIEW_PROMPT.md` verbatim. No Fable review was asked for. Implementer and reviewer may each run at most one Sonnet subagent, read-only, for an EXTERNAL fact.

## PREFLIGHT (2026-12-06; said plainly where it was partial)

Read whole by the orchestrator: CLAUDE.md and its loaded canon; this plan; the VX-1233 sitting record; `inv-vx-701.md`, `inv-vx-746.md`, `inv-front.md`; `notes/handoffs/vx-1233-handoff.md`; `notes/SessionResiliencyProtocol.md`; `notes/REVIEW_PROMPT.md`; `notes/PhaseSizingGuidance.md`; the seven member tickets and VX-1293. Read in part: the master plan (the in-flight table and the latest closeout); `notes/TICKETS.md` (this run's Area); `notes/QUESTIONS.md` (searched for the harness's terms, not read whole — it is 4,400 lines and this run touches no product behaviour). Not owed: SurfaceContracts, OperationContracts, SyncSpec, MCPSpec, CastleRules — no surface, operation or seam of theirs is changed. `notes/TEXTKIT2_NOTES.md` §0, §3's 27.0 findings and §4 are required reading for the implementers of units 1 and 2, whose tests sit on the pane surface.

## BINDING PRINCIPLES

The 13b constitution P-1…P-9 and its application notes bind every unit, byte-verbatim from the `/architect-phase` skill (read them there; carried by reference, as `notes/plans/vx-1085-execution-plan.md` §6 did, to keep this file readable whole). The principle this run is about is **P-7 — find bugs before she does**; the rest bind unchanged, and no unit touches a rendered door. This run adds:

- **H-1 — a wait is for the event.** A test waits for the thing itself, under one generous wall-clock bound, and a bound that expires fails BY NAME ("the landing never ended in 10 s"), apart from the claim the test pins. A count of turns or a fixed sleep stands only where nothing paced by a clock or another queue can outrun it, with that reason written beside it.
- **H-2 — a forcing is by construction.** A test that hits a race on purpose reaches the losing order by waiting for each step's own signal and then acting with no await between; it never relies on a delay being long or short enough. Its premises are plain expectations that fail by name; a rep whose premise did not hold is a red, never a pass.
- **H-3 — a known issue admits one state.** A `withKnownIssue` wraps only the one expectation the traced defect or ruled boundary fails, and the state beside it is pinned plainly, so a broken setup fails by name instead of being recorded as the known issue or surfacing as "Known issue was not recorded". Each carries the ticket or QUESTIONS number it waits on.
- **H-4 — nothing here weakens a pin.** A changed wait or a narrowed check pins at least what it pinned before. Where a test stops pinning something (the Esc pin's ⌘F inside a pending landing), the record names the test that now carries it.
- **H-5 — the gate rule is read, not written.** Her four lines bind every result line this run reads; a rule this run wants worded goes to the docs pass or to her.

## ARCHITECT'S RULINGS (repo-first; A-1260-n)

- **A-1260-1 — records.** This file is the run's one plan; each unit's working record is its own file under `notes/plans/vx-1260/`, opened by the implementer's NOT DONE line and LIVE STATUS from its first commit. Probe sources that produced evidence are kept there as text (`notes/plans/vx-1260/probes/*.swift.txt`), never compiled into a committed tree.
- **A-1260-2 — who runs what on the stage.** An implementer runs its own targeted windows (prebuilt products, `test-without-building`) on a GO the orchestrator relays from dec5. The whole-target runs are the orchestrator's hands: they are the unit's acceptance evidence, read against the unit's claims and the gate rule.
- **A-1260-3 — unit 1's whole-target run comes after unit 2 is built.** One whole-Mac run on the tree holding units 1 and 2 serves as unit 1's closing evidence and reads the soak in a whole run for unit 2 at no further cost. Unit 1's record stays open until that run is read; unit 2's implementer starts on unit 1's committed tree meanwhile. Each unit still closes on its own evidence.
- **A-1260-4 — "a small named set it can fix" (her default 1), fixed before the measuring run; re-read at her word so it cannot cut off a good fix.** Her words on it (2026-12-06, before she left): "I think your defaults can stand and that's fine, but I'd like to know." and, once it was explained, "ok, makes sense. make sure that the small named set definition wouldn't cut off a fix that would be good to run, but I like setting it now". So the test gates only the GATE'S SHAPE; it never gates a fix:
  - **Every traced fix lands either way.** A test that fails in an active app for a traced, named cause is made right in both shapes whether or not the shape is adopted. Not adopting never throws a fix away.
  - **The shape is adopted** when every red of the measuring run is traced to a named cause and handled so that no test pins less. Size is counted in CAUSES, not suites: one shared premise across forty suites is one fix. A set that needs a second or third implementer session gets it; the count of suites alone never stops adoption.
  - **A red that shows the PRODUCT behaving differently when the app is active** is the find this run exists for: it gets its own ticket, its test keeps asserting the right behaviour, and the failing expectation is pinned as a known issue against that ticket (H-3) so the gate stays readable. It counts as handled. A serious one (her words lost, typing going nowhere) leads HER BUNDLE.
  - **A test whose premise cannot exist in an active app** (it pins what happens while nothing has ever been key, say) does not veto the shape. It goes on a short named list that runs as a brief second leg in the normal host, PROVISIONAL and hers to confirm, because her default 3 says nothing else about gates changes in this run.
  - **The run stops short of adopting, builds the helper for the focus-dependent tests and brings her the list** only when reds remain untraced after a real attempt, or when handling them would need a change to what the app does, or when the distinct causes are so many that an activated gate could not be trusted on this run's evidence. The traced part is still fixed first.
  - **Her words on the list and on what may be left (2026-12-06, in the session):** "this is just saying we'll keep some non focused tests? we shouldn't leave with any tests broken, because the app needs to still be able to run, but I guess if some tests need to happen while not focused we can make that happen." Read as binding: no test is left failing, skipped or switched off by this run; a test that needs the app in the background runs in a pass of its own. Said back to her: the switch's cost is the screen and keyboard held for the whole gate, and a measuring run that finds no real difference argues for keeping the gate as it is and the tool for named runs — that result comes to her, it is not decided silently.
- **A-1260-5 — no product file changes without a ruling here.** The run owns test targets, `Tools/` and the schemes. A unit that believes it needs a line in the app (a DEBUG-gated signal a wait can read, for example) stops and returns with the proposal; the architect rules it before it is written. Never the editor seam, `Sync/`, custody, an operation, a schema or `App/Variorum/Shared/`.
- **A-1260-6 — the soak's settle waits for an adoption that is landing, never for the debounce to run out.** The plan's starting words were "the soak's settle waiting for the adoption and the draw". Read exactly: a settle ends only on a turn in which the model's projection did not move, so an adoption that lands during a turn earns another turn, and the draw the check reads is one that followed it. The settle does NOT wait until the autosave is clean or the model has caught up with the store: that would put half a second of quiet after every keystroke, and the soak would stop pressing doors while typing is still pending — the order in which seed 21's step 13 mints behind step 12's keystroke, and the class VX-982's flush-first doors were built for (H-4). The deferral itself gets its own deterministic pin, so its coverage no longer rests on one seed's luck.

## Review foci (written at plan time, before any implementation; each is a mandatory check for the cold reviewer)

1. Every wait this run changed waits for the event it names, under a bound whose expiry fails by name; none became a longer sleep or a larger turn count (H-1).
2. Every forced test reaches its order by construction and fails by name when a premise does not hold; none can pass by missing its moment (H-2).
3. Every `withKnownIssue` this run added or narrowed can be satisfied by exactly one state, and the record shows the forced bad setup that proves it (H-3).
4. No test pins less than before; where a claim moved from one test to another the record says where (H-4).
5. The tool that brings the test host forward can act only on the hosted test process it started watching (matched by path and pid), runs the author guard first, and fails closed: a run asked to be active that is not active, or that lost the front, says so and is not a pass. It can never touch an installed app or the dev-store Debug app.
6. Nothing outside the hosted test targets, `Tools/` and the schemes changed, except this run's records under `notes/plans/`; no canon line, no skill, no product behaviour.
7. Comments in the touched test files follow CLAUDE.md's comment rule; test oracle explanations and measured AppKit/TextKit mechanism notes are kept.

## The fence with the docs and comment pass (VX-1202), which runs beside this run

This run owns the hosted test targets' code, the scripts in `Tools/` and the schemes. The docs pass owns canon, specs, runbooks, the skills, CLAUDE.md and comments in non-test code. In test files it makes comment-only edits (the MCP suites for VX-1184; `NoLiteralColourTests` for VX-1240's A-24) and edits the Castle lifecycle fixture under `Tests/VariorumCoreTests` (VX-1251, VX-485); in `Tools/` it touches only `WalkKit/README.md` (VX-1193). Where the two meet in one file, the docs pass's edit yields. This run changes no canon line: a rule it wants worded goes to the docs pass or to her. An implementer here that must change an MCP test suite, `NoLiteralColourTests` or the Castle fixture names the file in its record first, so the orchestrator can tell the docs pass.

## Kept for this run

- The VX-1233 probe sources: `notes/plans/vx-1233/probes/` (six files, as text).
- The VX-1233 window's logs and the one surviving red gate log: in the main checkout's ignored build folder, `App/Variorum/DerivedData/vx1233-evidence/` (local to the Pro; kept until VX-701 closes — VX-1268 carries the rule). READ ONLY from this run.

## ENVIRONMENT TRAPS (binding; every unit brief carries this section — an implementer reads it here)

- Work ONLY in `~/dev/variorum-vx-1260` on branch `vx-1260-what-the-gate-sees`. Never touch `~/dev/variorum` (main's checkout, except to READ `notes/TICKETS.md` and the kept evidence folder), `~/dev/variorum-vx-1202` or `~/dev/variorum-vm-271`. Other sessions build on this Mac at the same time.
- Instance checks: `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`, discriminated by PATH (the test host matches mid-run). Never quit or kill a real-store instance. No Release build, nothing into `/Applications`. Never put the literal path of the installed app's executable folder in a command line — write it with a bracket, `/Applications/[V]ariorum.app/Contents/MacOS`.
- Headless work needs no stage and runs freely: `swift build` / `swift test` on the package (a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`), and `xcodebuild build` / `build-for-testing` from `App/Variorum/` (scheme `Variorum`, destination `platform=macOS`, configuration exactly `Debug`; `-derivedDataPath DerivedData/vx1260-u<N>` — gitignored, one per unit). NEVER add a custom build configuration.
- **EVERY `xcodebuild test` / `test-without-building` run and anything on screen needs a HELD stage claim, and the claim comes only through the orchestrator** (dec5 coordinates; claim name `vx-1260`). An implementer never claims on its own, never messages dec5, and never runs a hosted test until the orchestrator's message carries the GO with the exact claim line. It prepares a WINDOW PLAN (below), commits and pushes, and ends its turn with the word READY; the orchestrator resumes it inside the window. After the window: `Tools/stage release --who vx-1260`, then the result line.
- **The result line of every hosted run quotes the run's own line** ("Test run with N tests in M suites passed|failed after … with K issues (including J known issues)"), names EVERY failing test, and adds: zero instances by path, the count of new `~/Library/Logs/DiagnosticReports/Variorum-*.ips`, and `pgrep -fl "Problem Reporter"`.
- No machine-wide load generator (`yes` or the like). Contention forced inside one test process is the instrument. Every timing recorded carries `uptime`'s load and what else was running.
- Hosted tests: suite-level `-only-testing` with TYPE names (never file names — a wrong name runs 0 tests silently; a nested suite is named by its PARENT), the list a zsh ARRAY; every run through `Tools/assert-tests-ran` with a fresh result bundle (`Tools/assert-tests-ran --help` prints the invocation convention); read the `skipped:` lines; "Executed 0" is no verdict; "Restarting after unexpected exit" means a missing verdict; Swift Testing's count includes skipped tests. zsh `pipestatus` for piped exits. A knob reaches the test host as `TEST_RUNNER_<NAME>=…` in front of `xcodebuild` (the prefix is removed in the host).
- Waiting: synchronous foreground waits only. Start a long run in its own session (perl `POSIX::setsid`) and poll its log in separate short calls, each well under three minutes (`grep -q '<EXIT LINE>' <log> && break; sleep 5`); never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on. A build or test is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- A whole-suite run gets a watchdog you own: a run at 0% CPU for three minutes is `sample`d into the ignored `scratchpad/`, the stack goes in the record, and ONLY your own PID is stopped.
- Throwaway probes live ONLY under the ignored `App/Variorum/VariorumTests/scratchpad/` (every file under `VariorumTests/` compiles into the hosted target), are named `ZZ…` so they sort last, are deleted before the unit's final build, and their source is kept as text under `notes/plans/vx-1260/probes/` when they produced evidence.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commit, never bypassed); the unit record's LIVE STATUS from the FIRST commit, flipped in the same commit as each piece; every unverified claim marked PENDING; commit BEFORE any behavioural revert, name the revert in the record before it starts, restore with `git restore --staged --worktree <file>` and verify with `git diff` empty. Never `git checkout <commit> -- <file>`. Never `git add -A`; add by path. Never rewrite pushed history. No attribution trailer on any commit.
- Commit messages say `Part of VX-<member>` and state the traced mechanism and the pin. The repo is PUBLIC: every commit message and note is public copy — no personal identifiers, no absolute home paths (write `~/…`), no session scratch paths in tracked files.
- **STOP-AND-RETURN (say what and why in the unit record, commit, push, end your turn, before writing the line):** any file outside `App/Variorum/VariorumTests/`, `App/Variorum/VariorumMobileTests/`, `App/Variorum/VariorumUITests/`, `App/Variorum/VariorumMobileUITests/`, `Tests/`, `Tools/` (never `Tools/WalkKit/README.md`), the schemes under `App/Variorum/Variorum.xcodeproj/xcshareddata/`, and your unit's record and probe files under `notes/plans/vx-1260/`. That means: no product source (`App/Variorum/Variorum/`, `App/Variorum/Shared/`, `Sources/`), no `Package.swift`, no dependency, no canon or skill file, no CLAUDE.md (A-1260-5).
- Decisions the brief does not make come back to the orchestrator in the unit's record under FOR THE ORCHESTRATOR. Do NOT write to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md`, this plan file or Linear — the orchestrator owns them.
- Comments in code follow CLAUDE.md's comment rule: what is true now and why, at most one pointer; no dates, no ladder, round or unit ids, no status words. Test oracle explanations and measured TextKit/AppKit mechanism notes are kept.
- No subagents, except at most one Sonnet subagent (`model: "sonnet"`), read-only, for an EXTERNAL fact. Repo reading is never delegated.
- Watch your context: past about 400k tokens, commit, write what remains in the record's LIVE STATUS, and return.

**The WINDOW PLAN an implementer leaves in its unit record before READY:** (1) the built tree's SHA and the DerivedData path; (2) each leg — the TYPE-name array, the knobs, the expected totals, and the predicted reading named before it runs; (3) each forced or reverted leg — exactly what is forced or reverted, what is predicted RED and what stays green; (4) minutes per leg, honestly; (5) whether the leg wants a QUIET machine.

## STAGE & COORDINATION

dec5 holds the Pro's stage (announced and logged 2026-12-06 04:50). The protocol, as dec5 gave it: REQUEST early (done at the announce) · READY separately, only when built and able to start NOW, with the tested SHA, the TYPE-name array, minutes, and whether it wants QUIET · GO only from dec5 with the exact claim line · RELEASE, then one result line quoting the run's own line, the executed count and every failing test by name, the new `.ips` count and Problem Reporter. dec5 pre-approves one renew at T−10 in each GO and spells the N. Strict instance checks. For the activated whole-Mac run dec5 confirms Ambient off before the GO; if the author guard does not pass, stop and tell dec5 — never override. The phone leg at the gate: name the simulator; an iOS 27 simulator needs `intelligencetasksd` disabled in the device and a five-minute settle; a zero-executed simulator launch is one fresh boot and a retry, never a verdict. dec5 reads every gate by her gate rule. Merges serialize through dec5.

## LIVE STATUS (the orchestrator flips rows; an implementer flips its own unit record's lines in its own commits)

| # | Item | State |
|---|---|---|
| 0 | Kickoff: preflight, the worktree and branch, the in-flight row, the announce to dec5, the roster | DONE 2026-12-06 |
| 1 | Unit 1 — the Esc pin tells the truth (VX-701) | IN PROGRESS — **window 1 read (05:12–05:14, `9348ee28b`, not quiet): the forced test reds first, 15 of 15 reps in three fresh launches** — each launch "Test run with 8 tests in 1 suite passed … with 6 known issues", every premise holding, ⌘F 23–59 ms after the second correction, the keyboard in block 30's read pane every time (the unit record's rep table; spot-checked by the orchestrator against the record and the commits). The implementer is on pieces 2 and 3 |
| 2 | Unit 2 — the soak waits for the thing (VX-1262) | BRIEFED (A-1260-6); starts when unit 1's implementer returns |
| 3 | Unit 3 — an active test app (VX-1263) | FIRST SESSION BRIEFED (the tool); A-1260-4 fixes the adoption test |
| 4 | Unit 4 — waits that count turns (VX-1264 · VX-1227 · VX-1287) | NOT STARTED |
| 5 | Unit 5 — known-issue checks (VX-1265) | NOT STARTED |
| 6 | The final comment pass over every touched file | NOT STARTED |
| 7 | The ladder (one, over the whole diff) | NOT STARTED |
| 8 | The merge gate (core package · whole Mac · the phone leg) and the merge ask | NOT STARTED |
| 9 | Closeout | NOT STARTED |

## HER BUNDLE (held for her; each built to the stated default and flipped at her word)

- **Riders not taken:** VX-333 sits beside unit 4's sweep; say the word and it joins the next harness run.
- **App bugs the active test app finds — her follow-up pass.** Her words (2026-12-06, in the session): "I guess if a real bug is found and there's a test that's always failing for it now, I'll do an urgent pass on those known issues as a follow up to this." So each one is filed as its own Bug (Confirmed, its Area, a priority by what it does to her), its test pinned as a known issue naming that ticket, and all of them are listed together at the top of the handoff and seated under one residual umbrella at the closeout, so the pass can run as it stands. None so far.

## UNIT BRIEFS

### UNIT 1 BRIEF — the Esc pin tells the truth (VX-701)

**You build test code only.** The app-side fix of this race is VX-1293 and is not yours; you change no product file (A-1260-5). Your record is `notes/plans/vx-1260/unit-1-esc-pin.md`: its first line a NOT DONE line kept current, then LIVE STATUS, from your first commit.

**Required reading, yourself, before any code:** CLAUDE.md and the canon it loads · this plan whole · `notes/SessionResiliencyProtocol.md` · `notes/plans/vx-1233/inv-vx-701.md` — §9 whole first, then §4 and §6 · in `notes/plans/vx-1233-dec-5-sitting.md`: THE WINDOW's table and "INV-701-READ's return" · `notes/TEXTKIT2_NOTES.md` §0, §3's macOS 27.0 findings, §4 · in `notes/plans/fixes/vx-984-test-hygiene-flakes.md`: UNIT 4 RECORD's focus road and "who else moves the keyboard" (C1–C5), and the adjudication lines A-984-18 and A-984-20 · `notes/QUESTIONS.md` #157, item (7) · `notes/plans/vx-1233/probes/ZZVX701ProbeTests.swift.txt` (the `hop2` moment and how it reads the landing's story) · `App/Variorum/VariorumTests/TakesFindBoardTests.swift` whole · READ ONLY, the product files the trace names: `TakesFindController`, `TakesFindBar`, `TakesArticleScroll`'s landing and `LandingAuthority`'s watch, `PaneSurface`'s keyboard claims · `Tools/assert-tests-ran --help`.

**The three pieces.**

1. **The forced pin — a test that hits the race on purpose (H-2), a known issue against VX-1293 (H-3).** A new test beside the Esc pin, on its showing 2. In place of the reveal loop it reaches the order every starved case had, by construction: the entry landing's second correction is DECIDED (`articleLandingCorrections == 2`) while the landing is still pending; the column's re-estimate pass that follows that correction has RUN (force one layout pass if the landing's story does not yet show it; the story's last line a `content=` after `HOP 2`, or the equivalent signal you find); then `find.open()` with NO await between that check and the call. Poll for the second correction at the finest grain the harness gives (the probe's one-millisecond poll), not in whole settle turns: the starved window's far edge is unmeasured between 66 and 118 ms after the correction, so ⌘F must follow the pass at once.
   - Premises, each a plain expectation that fails by name: two corrections counted; the landing pending at ⌘F; the re-estimate seen after the second correction; block 40's pane live and holding the keyboard at ⌘F.
   - Pinned plainly, outside the known issue: `open()` ended the landing (the viewport arm — the claim the boundary pin stops carrying, H-4); the bar is on screen with its field attached.
   - The known issue wraps only "the field took the keyboard" (the model's `fieldHoldsKeyboard` and the first responder being the field's editor). Not intermittent: when VX-1293 lands the known issue stops being recorded, the test fails, and its fixer unwraps it as that fix's red-on-old.
   - Beside it, plainly: the state is the traced misroute and nothing else — a READ pane (not live) holds the keyboard, and no pane claim moved it. Any third state fails by name.
   - Each rep's failure text carries what the next reader needs: the milliseconds from the correction to ⌘F on the landing's own clock, which pane holds the keyboard, and `NSApp.isActive` with the window's key state (unit 3 will run this in an active host, where the misroute is not yet shown).
   - A repetition knob (`TEST_RUNNER_…`, default one rep) so a window can run it many times in one host; the committed default stays one.
   - **Red first.** This construction is untested. Before the other two pieces are trusted to it, a window runs it: at least three fresh host launches, at least five reps each, and EVERY rep must record the known issue with every premise holding. If any rep holds the field, or a premise fails, STOP AND RETURN with the reps' lines — the architect rules before anything else is built on it.
   - If you find that ⌘F inside a pending landing BEFORE any late correction can also be reached by construction (the order all 54 held cases had), propose it under FOR THE ORCHESTRATOR as a plain pin; do not build it unasked.
2. **The boundary pin's own wait (H-1).** `escWithNoBuiltPaneForTheRingIsANamedBoundary` lets the entry landing END before ⌘F: it waits for `model.articleLanding == nil` under one generous wall-clock bound and fails that premise by name when the bound expires. Then `open()`, and the wait for the field to take the keyboard becomes a wait for that event under a wall-clock bound, not twenty turns. Re-read every other wait in this one test the same way and change those a product clock can outrun; leave the suite's other tests to unit 4's sweep, and say in your record which waits you left and why. The pin's comment about pressing ⌘F inside the landing is corrected in place.
3. **The boundary's oracle, narrowed (A-984-18, now earned — H-3).** The pin's doc and QUESTIONS #157 (7) say the ruled boundary is that the WINDOW keeps the keyboard. So: pinned plainly, the window (or nothing) holds the keyboard after Esc — never a pane, never the field's editor; and the known issue narrows to the RING's take receiving the keyboard. **Each narrowed check red on a forced bad setup:** with a throwaway probe (ignored scratchpad, source kept as text under `notes/plans/vx-1260/probes/`) stage at least these two and show the narrowed pin fails BY NAME where the old oracle did not name it: a READ pane holding the keyboard at Esc (the starved signature); the field's editor still holding it (Esc's hand-back never ran). Share the check between the pin and the probe through a small helper in the test file, so the probe exercises the very lines the pin runs.

**The evidence that closes your part (the whole-target run is the orchestrator's, A-1260-3):**
- The forced pin: the red-first window above, its lines in the record.
- `TakesFindBoardTests` whole, three fresh launches: every test green, the boundary's known issue and the forced pin's known issue both recorded in each; the run's own result lines quoted.
- The two forced bad setups, each naming its failure.
- The suites that exercise what you touched beyond this file (grep the tests for any shared helper you changed): green once.
- The final tree: probes deleted, `git status --porcelain` empty, one last `build-for-testing` at the final SHA in `DerivedData/vx1260-u1` (the orchestrator's whole-target run uses those products), the SHA in your record.

**What you return:** the forced pin's construction in a paragraph and its rep table (launch × rep: premises, ms from the correction to ⌘F, who held the keyboard, known issue recorded) · the waits you changed and the ones you left, each with its reason · the two forced bad setups and what each read before and after · the result lines · the final SHA and DerivedData path · anything under FOR THE ORCHESTRATOR · what you did not verify.

### UNIT 2 BRIEF — the soak waits for the thing (VX-1262)

**You build test code only**, in `App/Variorum/VariorumTests/TakesBoardSoakTests.swift` (and a sibling test file if the new pins read better there). You change no product file (A-1260-5); `model.adopt` and whatever else the VX-1233 probe reached are the seams you have. Your record is `notes/plans/vx-1260/unit-2-soak.md`: a NOT DONE first line kept current, then LIVE STATUS, from your first commit. Unit 1's commits are on this branch before you start; `TakesFindBoardTests.swift` is not yours.

**Required reading, yourself, before any code:** CLAUDE.md and the canon it loads · this plan whole (A-1260-6 is your design ruling) · `notes/SessionResiliencyProtocol.md` · `notes/plans/vx-1233/inv-vx-746.md` whole · in `notes/plans/vx-1233-dec-5-sitting.md`: THE WINDOW's table (the 746-L1 row and "What the soak's legs show") · `notes/plans/vx-1233/probes/ZZVX746SoakProbeTests.swift.txt` whole · `notes/TEXTKIT2_NOTES.md` §0, §3's macOS 27.0 findings, §4 · `TakesBoardSoakTests.swift` whole (it holds three soaks sharing one `settle`) · READ ONLY: `TakesViewModel`'s `deliver` / `applyProjection` / `applyPendingIfClean` / `adopt`, `EditorProjectionEngine.decide`, `AutosaveCoordinator`'s debounce and `notifySettled` · `Tools/assert-tests-ran --help`.

**The mechanism, as measured at VX-1233 (12 forced and 12 natural reps, the same on two trees):** a mint behind a dirty autosave is deferred and adopted about 620–670 ms after the keystroke; the settle counts three turns and ends on a sleep; an adoption that lands in a turn's awaits after that turn's draw leaves the board showing four cards while the model holds five, and the check that follows reads it.

**The three pieces.**

1. **The settle ends on a quiet turn (H-1, A-1260-6).** A turn is the draw followed by its awaits, as today. The settle returns only after a turn during which the model's projection did not move (compare a value taken before the turn's draw with the value after its awaits; the soaks of the other two models take the same rule through whatever their check reads). A minimum of today's three turns stands, so nothing that settled before settles less. One generous wall-clock bound; when the projection is still moving at the bound the settle fails BY NAME ("the projection was still moving after N s"), apart from the invariants. There is no await between the settle's return and the synchronous check: keep it so, and say so in a comment where the next editor would add one.
   - It does not wait for the autosave to be clean and does not flush (A-1260-6).
   - The mount's own wait (`for _ in 0..<40 where model.projection.slots.isEmpty`) becomes a wait for that event under a wall-clock bound that fails by name; the same for the remount's and for the other two soaks' copies.
2. **The losing order as a pin, red on old (H-2) — the forced probe made a test.** Seed-free and deterministic: a block with an open fan in the margin grid; type into another take (the autosave is dirty); mint a blank take with no flush. Premises, each plain and named: the delivery is DEFERRED (dirty; the model's fan one short of the store's; the board drawing the model's count). Then the settle runs with the adoption forced to land inside a turn's awaits after that turn's draw — a hook the settle offers its caller for exactly this (a test-file seam, default nil), in which the pin calls `model.adopt` with the stored projection on what would have been the old settle's last turn. After the settle: the board draws the store's count and invariant 5 holds. **Red on old by behavioural revert:** with the fixed three-turn loop restored (the hook kept), the same pin reads "strips 4 cards for a fan of 5". Commit before the revert, name it in the record before it starts, restore and verify `git diff` empty.
3. **The deferral's own pin (H-4).** The same staging, left to run naturally: the deferral holds while the autosave is dirty (the board and the model agree at the old count, checked after a settle); then the adoption arrives through the debounce's own flush — wait for THAT event (the model's fan equals the store's) under a wall-clock bound that fails by name — and after one more settle the board draws it. This is the test that carries "a door pressed while typing is pending is adopted late and drawn" from now on; the record says so.

**Measure once, for the record (no design rests on it):** after a forced adoption, does one explicit `layoutSubtreeIfNeeded` + `displayIfNeeded` with no await draw the new card, over at least ten reps? The VX-1233 legs never read that moment alone. If it always does, say so; if not, say how often. Either way the quiet-turn rule stands.

**The evidence that closes your part:**
- Piece 2's pin: green on the new settle, RED on the reverted one, with the message quoted; then restored.
- In the same reverted build, the REAL soak under contention inside the test process (the probe's `VX746_LOADS` shape: the main thread held some milliseconds of every period, no machine-wide load): six reps each at two loads. Predicted, not assured: some reps red at seed 21, step 14 or 15, "block 0001 strips 4 cards for a fan of 5". Then the same legs on the new settle: predicted green. If the reverted soak does not red under contention, record that plainly — piece 2's revert is then the red-on-old, and the contention leg is a reading.
- `TakesBoardSoakTests` whole, three fresh launches: every test green; the run's own result lines quoted.
- Any suite sharing a helper you changed: green once.
- The final tree: probes deleted, `git status --porcelain` empty, one last `build-for-testing` at the final SHA in `DerivedData/vx1260-u2` (the orchestrator's whole-target run uses those products), the SHA in your record.

**What you return:** the settle's rule in a paragraph and what each of the three soaks compares · piece 2's pin with its revert result · the contention legs' table (load × rep: red or green, the message) on old and new · the explicit-draw measurement · the result lines · the final SHA and DerivedData path · anything under FOR THE ORCHESTRATOR · what you did not verify.

### UNIT 3 BRIEF, FIRST SESSION — the road as a tool (VX-1263)

Her words: "we should definitely try bringing it forward from outside." Her default 1 is quoted at the top of this plan; A-1260-4 fixes when the shape is adopted. This session builds the road and proves it on short runs. The whole activated run that measures what breaks is the orchestrator's, after you return; the handling of what it finds is a second session's.

**You build** a script under `Tools/`, two small suites in `App/Variorum/VariorumTests/`, and the script's own pins. No product file (A-1260-5), no scheme change unless you return first and say why one is needed. Your record is `notes/plans/vx-1260/unit-3-active-host.md` (NOT DONE first line, LIVE STATUS, from the first commit).

**Required reading, yourself, before any code:** CLAUDE.md and the canon it loads · this plan whole · `notes/SessionResiliencyProtocol.md` · `notes/plans/vx-1233/inv-front.md` whole · in `notes/plans/vx-1233-dec-5-sitting.md`: THE WINDOW's `front-` rows and "What the activation legs show" / "What the activated slice shows" · `notes/plans/vx-1233/probes/AAAZZFrontHold.swift.txt` and `ZZFrontProbeTests.swift.txt` · `Tools/WalkKit/guard.sh`, `keys.sh`, `click.sh` and the pins under `Tools/WalkKit/pins/` (their shape is your pins' shape) · `Tools/assert-tests-ran --help` · `Tools/stage` (the header) · READ ONLY: `AppBootstrap`'s `hostingTests` launch and the app delegate's became-active hook.

**The road, in three parts.**

1. **The hold: the first suite of a run.** A suite whose FILE NAME sorts before every other file of the target in byte order (hosted runs order suites by source file name — measured at VX-1233; check the listing, and pin the fact with a test that fails if a file ever sorts before it). With no request in the environment it does nothing but pass. With the request (`TEST_RUNNER_VARIORUM_ACTIVE_HOST=1` in front of `xcodebuild`), it prints one READY line carrying its pid, waits for `NSApp.isActive` under a wall-clock bound, and FAILS BY NAME when the host never becomes active ("this run was asked to run in an active app and the app never became active"). It asks nothing from inside the app: no `activate`, no policy change. From the moment the host is active it records every resign-active and become-active with its time.
2. **The close: the last suite of a run.** A suite whose file name sorts after every other. With no request it passes. With the request it fails by name unless the host is active now and never resigned between the hold and here; it prints the record (how long active, every resign with its time and the frontmost app at that moment). A run asked to be active that was not active throughout is never a pass (review focus 5).
3. **The outside act: one script under `Tools/`.** Given where the hosted app lives (the `.app` under a DerivedData `Build/Products/Debug`), it waits for the hosted test process, checks it, and brings it forward with the walk kit's own System Events line. Before it acts, ALL of these hold or it refuses by name with its own exit code, and nothing is brought forward:
   - exactly ONE process runs that exact executable path, and the path is not under `/Applications` (written bracketed in the script, per the traps);
   - that process is a hosted test run (its environment carries XCTest's configuration variable — the fact the app's own `hostingTests` launch reads);
   - the screen is not locked;
   - `Tools/WalkKit/guard.sh --author` exits 0 (her app absent, nobody at the machine). A non-zero guard is final: the script never retries past it.
   After the act it reads back that the frontmost pid is the host's and says so in one line. It never quits, hides or signals any process, and it never acts on any pid other than the one it checked.
   - One command for a gate: the script can WRAP the test command (it sets the request variable, starts the command, performs the act when the host appears, passes the command's exit status through, and adds the hold and the close suites to a selection that names suites) — so a gate line changes by one word and cannot forget half of the road. The usage text in the script's header is the documentation; you change no skill, runbook or canon line (the fence).
   - **Pins for the script**, headless, in the walk kit's pin style: each refusal (no process; two processes; a path under the installed app's folder; a process without the XCTest variable; a locked screen; a non-zero guard) reached through a seam that feeds the script its facts, each asserting the exit code and that the act line never ran.

**What you measure in your window (short legs; QUIET not needed; the stage GO through the orchestrator):**
- The hold and the close alone, no request: pass, and the host stays inactive (the normal shape is untouched).
- The wrapped road on `TakesFindBoardTests` and `LibraryWhenGridKeysPopoverTests` (the suite VX-1233 saw red in an active host): the host active within the bound, the close's record clean; the suites' own verdicts READ AND RECORDED, not fixed — and for unit 1's forced Esc test, record whether the misroute happens in the active host (its failure text carries the host's state). That one line answers a question VX-1293's ticket leaves open.
- The fail-closed legs: the request set and the act withheld — the hold fails by name and the run is red; the request set, the act done, then the front taken back from outside mid-run (the same System Events line on the terminal's pid, after the author guard) — the close fails by name.
- Every activated leg ends with zero instances and the terminal frontmost again; say so in the result line.

**What you return:** the road in a paragraph · the script's usage text · the refusal table with its pins · the legs' result lines and the hold's and close's printed records · what the two suites and the forced Esc test did in the active host · the exact command the orchestrator runs for the whole activated run (a zsh block, from `App/Variorum/`, on your prebuilt products in `DerivedData/vx1260-u3`), with the expected count floor · anything under FOR THE ORCHESTRATOR · what you did not verify.

### UNIT 3'S SECOND SESSION

Briefed just in time, from the measuring run's list and A-1260-4.

### UNIT 4 BRIEF — waits that count turns, swept (VX-1264 · VX-1227 · VX-1287)

**The size, counted at kickoff (so nobody plans a rewrite):** the Mac test target holds 267 `settle` helpers in 231 files, 577 turn caps and 641 sleeps; the product holds about forty wall-clock timers (five `asyncAfter`, thirty-seven `Task.sleep`). The sweep therefore starts from the TIMERS, not from the helpers: a wait matters here only where a product clock can outrun it or be outrun by it.

**You build test code only** (A-1260-5). Your record is `notes/plans/vx-1260/unit-4-waits.md`. Read units 1 and 2's records first: they changed the first two known cases and each left a wait helper; where one shared helper in the test support serves them all, make it the one and move their sites onto it.

**Required reading, yourself:** CLAUDE.md and the canon it loads · this plan whole · `notes/SessionResiliencyProtocol.md` · units 1 and 2's records · the three tickets' texts, quoted under THE ROSTER's members in Linear and summarized here: VX-1264 (the sweep), VX-1227 (`OutlineLandingTeardownTests.aModeSwitchMidLandingLeavesTheOutlinesLandingNoDoneToWrite`: under load its landing settled at 1,173 ms, past its one-second hold, before the test's mode switch arrived — a legitimate DONE, a false red at `:178`), VX-1287 (`BookMintLandingTests.aMintPressedInTheIndexTurnsToTheOutlineAndArrivesLive`, `:344`, red once in a whole-Mac run, not yet run alone) · VX-333's one line as context only ("pump() runs no main-queue hop inside a main-actor test") · `notes/plans/vx-1233/inv-vx-701.md` §9.3 (the two clocks) · for VX-1287, the whole run's log, READ ONLY: `~/dev/variorum/App/Variorum/DerivedData/vx1233-evidence/` (the 701-E leg).

**The three hazards a wait is read against** (name the hazard in every row):
- **A — acts too late.** The test acts after N turns on the premise that a product clock has NOT yet fired (the Esc pin's ⌘F; VX-1227's switch). Slow turns break the premise.
- **B — checks too early.** The test checks after N turns or a fixed sleep on the premise that a product clock HAS fired. A slow clock or a busy queue breaks it.
- **C — reads between.** A transition paced by a product clock can land between the test's last draw and its check (the soak).

**The pieces.**
1. **The inventory (the deliverable that closes the unit, with what follows from it).** Table 1: every wall-clock-paced thing in the product (`App/Variorum/Variorum`, `App/Variorum/Shared`, `Sources/`, the phone app) — where, its period, what it decides. Table 2: for each, the test waits that race it in the Mac and phone test targets, one row per wait: the hazard, and SAFE (the mechanism that makes it safe: it waits for the event, the test flushes, the clock is injected) or RACE. Table 3: the helper shapes in use (by shape, with a count — not 267 rows) and which shapes can carry a RACE.
2. **The two named members.** VX-1227: by construction where the landing offers the signal (H-2: wait for the landing to be pending, switch with no await between), else the premise asserted by name as its ticket says. VX-1287: trace it first — its test, the kept log, which wait counts turns against which clock; a solo run in your window (the gate rule's line 1 wants it); then the wait changed. No fix without the traced mechanism.
3. **Every RACE row changed (H-1), each with its forcing or its reason.** A forcing is a way to make the OLD wait fail on purpose inside one test process — the order built by construction, or the main thread held some milliseconds of every period — verified by behavioural revert; where no forcing is practical, the two-clock reason is written out and marked as a reason, not a pin. Nothing changed pins less (H-4).
4. **If the RACE rows are more than one session holds:** change the named members and the rows on today's flaky tests first, then stop at a clean seam and return the remaining rows as a list, each with its mechanism. The orchestrator decides between a second session and a ticket; do not thin the changes to fit.

**Not this unit's:** a wait that is merely slow (VX-1266, the next run), a helper's shape where no product clock races it, comments about parallel suites (VX-1215).

**The evidence that closes your part:** the three tables · each changed wait's forcing result or reason · the changed suites green in three fresh launches (the phone's changed suites once on the simulator the orchestrator names) · VX-1287's solo result line · the final tree built in `DerivedData/vx1260-u4`, its SHA.

### UNIT 5 BRIEF — known-issue checks a broken setup can satisfy, swept (VX-1265)

**The size, counted at kickoff:** thirty `withKnownIssue` sites — eleven in five files of the Mac test target, seven in the phone's, twelve in the core package's tests. The ticket names the Mac and phone targets; the core package's twelve are read too and narrowed where the same fault shows.

**You build test code only** (A-1260-5). Your record is `notes/plans/vx-1260/unit-5-known-issues.md`. Read unit 1's record first: its two narrowed checks (the Esc boundary; the forced race) are the worked examples, and they are already done.

**Required reading, yourself:** CLAUDE.md and the canon it loads · this plan whole (H-3) · `notes/SessionResiliencyProtocol.md` · unit 1's record · VX-1265's text (the sweep: read every site against the state its doc says it pins, and narrow the ones a failed setup can satisfy) · in `notes/plans/fixes/vx-984-test-hygiene-flakes.md`: UNIT 4 RECORD's reading of the Esc pin's oracle and A-984-18 · every site and the ticket or QUESTIONS number its message cites.

**The pieces.**
1. **The inventory:** one row per site — the file and test; the state its doc says it pins and the number it waits on; exactly which states make the wrapped expectation fail (so the issue is recorded); which states make it pass (so "Known issue was not recorded" fires); whether a FAILED SETUP falls in either set; whether it is intermittent and why. Verdict per row: NARROW (H-3) or HOLDS (with the reason a broken setup cannot satisfy it).
2. **Each NARROW row narrowed (H-3):** the known issue wraps only the one expectation the defect or boundary fails; the state beside it is pinned plainly; the setup's own premises fail by name. Nothing pins less (H-4), and no known issue is added or removed — a boundary's ruled state is hers.
3. **Each narrowed check red on a forced bad setup:** a throwaway probe or a temporary edit (committed first, named in the record, reverted, `git diff` empty) that breaks the setup the way the row says it can break, showing the narrowed test fails BY NAME where the old one recorded the known issue or said only "Known issue was not recorded".
4. A site in an MCP test suite is named in your record before you touch it (the fence: the docs pass makes comment-only edits there).

**The evidence that closes your part:** the inventory · each narrowed row's before and after on its forced bad setup · the touched suites green (hosted ones in your window, three fresh launches; the core package's headless; the phone's once on the simulator the orchestrator names) · the whole-Mac known-issue count predicted for the gate (how many, which) · the final tree built in `DerivedData/vx1260-u5`, its SHA.

