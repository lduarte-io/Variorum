# VX-1387 — Run: closing wave 2 for 1.7 (Codex's handshake, the board snapshot, the whole Mac run in separate processes)

**STATUS: OPEN — kicked off 2026-12-22 (an overnight /architect-phase run at her word; she may be asleep).**
Run ticket: VX-1387 · Members (its sub-issues): VX-1385, VX-1386, VX-1363 · Branch: `vx-1387-closing-wave-2` · Worktree: `~/dev/variorum-vx-1387` (the Pro) · PR: one, titled `VX-1387: …` · No stage coordinator: this session holds `Tools/stage` itself (claim name `vx-1387`).

## FOR A LATER READER

*(Written at the closeout from the settled facts. Until then: read LIVE STATUS, then the ARCHITECT'S RULINGS.)*

## Kickoff message (pasted 2026-12-22 into the `close-1-7` window; written for her by her planning session and started at her word)

> /architect-phase vx-1363 vx-1385 vx-1386
>
> You are closing wave 2 on the Pro, alone, and getting main ready for 1.7. I restarted the Mac on 2026-12-21; the coordinator (dec11) and every wave-2 session are gone, and nobody has read the Mac's state since. One session does all of it: the tests, the fixes, the merges, dec11's notes and cleanup, a full closeout. This kickoff was written for Lillian by her planning session and started at her word on 2026-12-22: "go ahead and start a new session with that prompt you sent me earlier to run overnight - that prompt is fine and you can launch it, fable 5.2 orchestrator, opus subagents, to get to the point where 1.7 is ready". She may be asleep; work through the night.
>
> The three tickets above are ONE run (one run ticket, one branch, one PR). The two stranded efforts keep their own branches and PRs: Takes & Compare (vx-1170-takes-compare-follow-ups, no PR yet) and PR #83 (vx-1324-what-ran-green).
>
> READ FIRST, in full: CLAUDE.md and its canon; notes/SessionResiliencyProtocol.md; notes/MCPSpec.md; the memory notes [eight named: the reorientation, the test machine, dec11's state, its exceptions ledger, the coordinator's timeline (its last screen), the two stranded runs' states, the board-snapshot note]; ~/dev/variorum-vx-1170/notes/plans/vx-1170-takes-compare-follow-ups.md with notes/plans/vx-1170/gate.md and closeout-drafts.md; ~/dev/variorum-vx-1324/notes/plans/vx-1324-test-harness-part-three.md with notes/plans/vx-1324/orchestrator-handoff.md; the three tickets; .claude/skills/stage-coordinator/SKILL.md (cleanup duty, the handoff). Verify every SHA and claim against the repo and the machine before relying on it.
>
> MY RULINGS, 2026-12-21:
> - "I think it's fine for the whole mac suite to run as separate processes from now on." Standing, for every whole-Mac gate.
> - "I want you to add the codex fix + board sync fix to that run. It would be ideal for it to go out as soon as possible."
> - The board snapshot is fixed going forward (VX-1386). Do not rewrite history.
> - One whole-Mac run covers Takes & Compare, PR #83 and this run. It stands only if main's code afterwards equals the tested tree file for file.
> - The 1.7 label came off VX-1270, VX-1187, VX-789, VX-787, VX-1329 and VX-949; none of them holds the release. VX-787 closes with the Takes & Compare merge. Read the live board through Linear, not the old snapshot.
>
> FENCES:
> - Do not use the variorum MCP tools: that is my real library. VX-1385's use test runs against the Debug door on the dev store only.
> - If my real Variorum app is open on the Pro, ask me to quit it. Never quit or kill it yourself. While you wait for my answer, do everything that needs no screen.
>
> THE WORK, IN ORDER:
> 1. VX-1385, Codex cannot connect. The trace on the ticket is Codex's own: reproduce it with the real handshake before any fix, pin before fix, an Opus cold review. Do not move the MCP library's pinned version; that is mine. Close it on use: the real Codex client finishing its handshake against the Debug door, or tell me plainly if that cannot be driven.
> 2. VX-1386, the board snapshot keeps only the VX and VM teams, with a pin. It rides this run's PR.
> 3. VX-1363, the whole-Mac run in separate processes. Design it first: how many parts, the boundary, how the parts' result lines make one gate line, how Tools/assert-tests-ran counts across parts. The run driver lives on PR #83's branch, so say in the record where the split is built and why. An Opus implementer builds it with pins; the cold review reads it. It must hold in both states of the Mac. Do NOT reopen the hunt for what flips the state. One rig read after the restart is welcome as a data point (the vx-1324 plan's THE READ BEFORE A WHOLE MAC RUN; never build into pin4).
> 4. The shared whole run, in parts, app in front, on one tree holding vx-1170's final tip, the green branch, this run's branch and current main. With it, everything vx-1170's gate.md and PR #83's legs still list. There is no coordinator: you hold Tools/stage yourself. The Pro is the test machine, so take the screen whenever you hold the claim. Nothing is waived. My earlier yeses on the find-bar test covered PRs #80, #81 and #84 only. A red is traced before anything merges.
> 5. The merges, one after the other, merge commits only: vx-1170's PR, then #83, then this run's PR. Each with its full closeout as CLAUDE.md and its own plan require. Once VX-1386 is on main, the snapshot commits again.
> 6. VX-1259: refresh the 1.7 release notes draft and bring it to me in chat. Do not release.
> 7. dec11's close, yours now: notes/handoffs/coordinator-2026-12-13-handoff.md with the exceptions ledger near the top, brought up to today; the cleanup duty for every closed effort (worktrees, branches, DerivedData, evidence by its keep rules, ~/.variorum/dec11-*). Do not touch ~/dev/variorum-vm-271. Say what you kept and why. Mark the wave-2 memory notes CLOSED.
>
> TIGHTENED AFTER A SECOND READ ([a second reader] reviewed this prompt at my ask; these narrow the work, they add none):
> a. Do not run Tools/vx sync at all until VX-1386 is merged: it rewrites notes/TICKETS.md even for a read. Skip the bout-start snapshot. Test the fix with made-up data or a separate output file.
> b. VX-1386 and VX-1385 are built, pinned and reviewed BEFORE the shared tree is frozen, because this run's branch is part of that tree.
> c. The split must run every enabled test exactly once across its parts. vx-1170's gate.md enumerated 7,225 tests and prepared a partition: check it against a fresh enumeration, do not trust it. One build, the same products for every part, built fresh after the restart; never December's products.
> d. After VX-1385 is in, repeat the two per-product core runs (MCP first, then core) on the shared tree.
> e. The vx-1324 orchestrator handoff opens with work that was later cut. Read its later sections, the run-state note and the green branch; the parked work stays parked (VX-1365). PR #83's branch stays frozen until the shared run has passed, apart from taking main in.
> f. For the real Codex test: Codex on this Mac is set up globally with my real library's door. Start the test client with a separate config that names only the Debug door. Never read, use or change my global Codex config.
> g. Cleanup: write an inventory first. Other work is live on this Mac tonight and is not yours [named in the kickoff; kept out of this public record]. Remove only what the closed wave-2 efforts own, after checking nothing live uses it.
> h. Before each merge, check main and the PR tips again; stop on anything unexpected rather than merging around it.
>
> FOR ME: "this pattern of always accumulating handoffs to deal with has become very taxing." Write the records the rules require, but give me ONE page on top of the coordinator's handoff: what changed for a writer, at most five decisions (each with its context and your recommendation), what I must try with my hands (on VX-1286), and exactly what still stands between main and releasing 1.7, read from the live board. Start nothing else: no riders, no harness speed work (VX-1365 stays parked), nothing for 2.0.
>
> Cast: Fable orchestrates and never implements; one Opus implementer and one Opus cold reviewer at a time. Hard stop at the end; the last message lists the tickets filed.

## THE ROSTER (the sub-issue listing, read 2026-12-22 at kickoff; re-listed before the ladder)

VX-1387's sub-issues, as seated at the mint: **VX-1385** (Bug · Confirmed · MCP · High) · **VX-1386** (Bug · Confirmed · Tests & tooling · High) · **VX-1363** (Bug · Test-only · Tests & tooling · High; re-seated here from VX-1324, which closes at PR #83's merge). All three In Progress.

## WHAT WAS FOUND AT KICKOFF (2026-12-22 03:33, read from the machine and the repo — verified, not trusted)

- The Mac was up 8 h 54 min. `Tools/stage`: FREE (the last line of its log is the expiry, at the restart, of a bridge claim from 2026-12-15). No build or test running.
- **Her real Variorum app is OPEN on the Pro** (the installed app and its MCP helper). Asked in chat to quit it; never touched. Everything headless goes ahead; every hosted run, the Debug door and the whole run wait for it (`Tools/active-host` refuses by its own rule while her app runs).
- `main` at `c6818f982`, clean, equal to origin. Open PR: #83 only (`vx-1324-what-ran-green` at `78c121df6`, mergeable). `vx-1170-takes-compare-follow-ups` at `1a5fc22b6`, pushed, no PR; its tip is notes-only past `f56b1daa1` (`git diff --stat f56b1daa1 HEAD -- . ':!notes'` is empty). Both branches contain `c6818f982`.
- Worktrees: `-vx-1170`, `-vx-1170-gate` (the December union tree `d3dc6d248`, detached, never pushed), `-vx-1324` (the parked branch, notes at `7d62406a2`), `-vx-1324-green`, `-vx-1324-pin4` (the rig's old set), and `-vm-271` (not this run's; untouched).
- 99 GiB free.

## THE UNITS (one acceptance unit per implementer session; strictly sequential)

| # | Unit | Member | Acceptance evidence (named before the first spawn) |
|---|---|---|---|
| 1 | Codex's handshake at the AI door | VX-1385 | Codex's real `initialize` request captured from the real client (a separate config, a logging stand-in, never the real library's door) — or, if the client cannot be driven that far, said plainly with the request read from Codex's own source at the installed version; that request replayed against the door's session reproduces the refusal and is traced to its line; a pin that replays it, red on old by behavioural revert; `VariorumMCPTests` whole; then USE: the real Codex client finishes its handshake against the Debug door on the dev store (under a held claim), or it is said plainly why that could not be driven |
| 2 | The board snapshot keeps the two Variorum boards | VX-1386 | A pin over made-up data that is red on the old query and filter; the tool run against the live board into a separate output file, read for any line that is not VX or VM; `notes/TICKETS.md` never written before the merge |
| 3 | The whole Mac run in separate processes | VX-1363 | The design ruled first (A-1387-3); the driver's headless pins and mutants; the partition proven against a fresh enumeration on the shared tree's own products; then the shared run itself, each part's own result line and graph-table line quoted |
| L | The ladder | the run's whole diff | A fresh Opus cold reviewer per round, `notes/REVIEW_PROMPT.md` verbatim, `notes/MCPSpec.md` read in full first; fixes by the implementer; cap five rounds |
| S | The shared tree and the shared whole run | VX-1170 · PR #83 · this run | One tree, one fresh build, the two per-product core runs, the whole Mac in parts with the app in front, and every leg `notes/plans/vx-1170/gate.md` and PR #83 still list; read by her gate rule |
| M | The three merges and their closeouts | — | vx-1170's PR, then #83, then this run's; main's code equal to the tested tree file for file |
| R | The 1.7 release notes draft | VX-1259 | Brought to her in chat; nothing released |
| C | The coordinator's close | — | `notes/handoffs/coordinator-2026-12-13-handoff.md` with her one page on top; the inventory, then the cleanup |

**Sizing, said plainly:** three small members under one theme is inside the guidance; the session also carries two other efforts' gates, merges and closeouts and a coordinator's close, which is outside it and is what her kickoff asks for in so many words.

## THE CAST

Fable orchestrates (this session). One `opus-implementer` at a time (Opus, xhigh), fresh per unit; one `opus-reviewer` at a time (Opus, xhigh), fresh per ladder round. No Fable review was called. Implementer and reviewer may each run at most one Sonnet subagent, read-only, for an external fact. The orchestrator never implements (CLAUDE.md's cast rule, verbatim).

## PREFLIGHT (2026-12-22; said plainly where it was partial)

Read by the orchestrator, itself: CLAUDE.md and its loaded canon; `notes/SessionResiliencyProtocol.md` in full; the stage-coordinator skill in full; `notes/KnownFlakes.md`; the eight memory notes (the coordinator's timeline at its last screen, as the kickoff says); the three tickets in full; Takes & Compare's plan — its top through PREFLIGHT, STAGE & COORDINATION, LIVE STATUS, the wrongs, the tickets filed, HER BUNDLE, FOR VX-1286 and the CLOSEOUT DELTA — with `gate.md` and `closeout-drafts.md` in full; the harness plan — FOR A LATER READER, her words, the roster and its closing table, STAGE & COORDINATION, LIVE STATUS, the wrongs, the tickets, YIELDED, HER BUNDLE, both ladders, THE READ BEFORE A WHOLE MAC RUN, and rulings A-1324-37 to -43 — with its orchestrator handoff in full; the headers of `Tools/hosted-run`, `Tools/assert-tests-ran`, `Tools/active-host` and `Tools/stage`; the master plan's In flight section.
**Partial, said plainly:** the two stranded plans' earlier rulings, findings and closed units' briefs were not read (they are those nights' working record; each is read where a closeout act rules on it). `notes/MCPSpec.md` is read in full by the orchestrator while unit 1's implementer reproduces, before its proposal is ruled. `notes/QUESTIONS.md` is searched, not read whole. `notes/TICKETS.md` is stale by rule (no snapshot before VX-1386 merges): the live board is read through Linear.

## BINDING PRINCIPLES

The 13b constitution (P-1…P-9) and its application notes bind as the architect-phase skill carries them, byte-verbatim there (`.claude/skills/architect-phase/SKILL.md`); this run touches no user-facing surface, so what bears on it is P-7 (red-on-old is absolute; find it before she does) and the hallucination guard. Deviation recorded: the constitution is bound by reference here, not copied — the run's diff is a handshake line, a tool and a run driver.

## ARCHITECT'S RULINGS (repo-first; A-1387-n)

- **A-1387-1 — where this run's branch stands.** The branch is cut from main and has PR #83's branch merged into it at `78c121df6` (`37710eb0c`). Why: the split (unit 3) is built beside the run driver — `Tools/hosted-run`, the conventions of `Tools/assert-tests-ran`, the pins' harness — and that driver exists only on PR #83's branch, which stays frozen until the shared run has passed. Building the split there would move the frozen branch; building it on main's tree would build against a tool that is not there. So this run's PR shows PR #83's diff until #83 has merged, and it merges third, after it. The cold review reads this run's own diff: `git diff origin/vx-1324-what-ran-green...vx-1387-closing-wave-2`.
- **A-1387-2 — the order of the first two units.** Her order stands (VX-1385, then VX-1386). The orchestrator's own full read of `notes/MCPSpec.md` runs beside unit 1's reproduction and is finished before its proposal is ruled; no fix line is written before that.
- **A-1387-3 — the whole Mac run in separate processes: THE DESIGN** (her ruling of 2026-12-21, standing; it supersedes "the Mac run is not split into two processes for 1.7", QUESTIONS #296's addendum). An implementer returns a PROPOSAL against this before building; what it finds in the tools may amend it, by a ruling here.
  1. **A part** is one `xcodebuild test-without-building` command of its own on the ONE built product set (the same `.xctestrun`), run through `Tools/hosted-run --targeted --gate` (its suites named; no `-collect-test-diagnostics` at all — her call for a merge gate, VX-1315) with `Tools/active-host` after the `--`. Each part is therefore its own host process, with its own graph table, brought to the front by the road's own hold and checked by its close.
  2. **How many: FOUR by default, a stated parameter.** In the page-keeping state one host filled the 1 GiB table about 85% of the way through a whole run, so the whole run would have wanted about 1.2 GiB. Nobody has a per-suite profile of that fill. A half that happened to hold 80% of it would end near 0.94 GiB — under the ceiling by luck. A quarter that held twice its even share would end near 600 MiB. The margin is bought with parts, and each part's own `graph table:` line then says what it really used. The cost is three more host launches and three more hold-and-close pairs.
  3. **The boundary:** contiguous cuts in the run's own order (source file names in byte order, suites in line order within a file — the order a whole run takes them), at TOP-LEVEL suite types (a nested suite rides its parent; `-only-testing` drops a nested name silently), balanced by enumerated test count. A contiguous cut keeps each test behind the same in-part predecessors a whole run gives it, less the earlier parts. Deterministic: the same enumeration gives the same parts.
  4. **The truth for membership** is a FRESH `xcodebuild -enumerate-tests` on the same products, taken under the claim as the run's first act (it launches the host). The December partition in `notes/plans/vx-1170/gate.md` is checked against it, never trusted. An enumeration with an `errors` entry or no tests refuses the run.
  5. **The per-host instruments** run once in EVERY part, by design, and are the one named exception to "exactly once": the in-front road's two suites (`ActiveHostHoldTests`, `ActiveHostCloseTests`, which `Tools/active-host` adds to any named selection) and the table alarm (`GraphTableAlarmTests`, named in every part, so each host prints its own line).
  6. **The proof before anything runs:** the part lists are pairwise disjoint apart from the instruments; their union is the enumeration's set of types, type for type; the tests add up (the parts' sum less the instruments' repeats equals the enumerated total).
  7. **The count across parts (the check after):** `Tools/assert-tests-ran` stays what it is — the authority on ONE run's bundle — and `Tools/hosted-run` reads each part with it. Across the parts the driver reads every part's result bundle by test identifier: every enumerated test has exactly one result (passed, failed, expected failure or skipped) in exactly one part; each instrument test has one in every part; nothing ran that the enumeration does not list. A test missing or doubled is INCOMPLETE — no verdict, the gate void until found — which is stronger than any count floor. The caller's `--expect-at-least` is checked against the executed total with the repeats taken out.
  8. **One gate line.** The driver writes, last and whole, one result file: every part's own Swift Testing line quoted as printed, its executed and skipped counts, its `graph table:` line, its verdict; then ONE summary line it computes (the parts, the product's tree, tests enumerated, executed, skipped, expected failures, failed, known issues, and the verdict word). A gate line quotes the parts' own lines and that summary; it never paraphrases them.
  9. **Every part runs** even when an earlier part failed or its host died, so one red never hides another. The verdict is the worst of the parts: HOST CRASH over RED over ZERO over GREEN, and INCOMPLETE over all of them. Told to stop, the driver stops its running part through `Tools/hosted-run`'s own road and starts no other.
  10. **Both states of the Mac.** Nothing in the driver reads the state. In the keeping state a part ends on a larger table and its alarm line says so; a part whose line reads more than half the ceiling in use is named in the summary ("thin margin: part k") so the next run takes more parts. With the run in parts, a KEPT rig read no longer holds a whole run; it is a data point quoted beside the gate line.
  11. **Pins, headless,** in the driver's own pins file with stand-ins for `hosted-run`, the enumeration and the bundles' readings: the partition's determinism, balance and proof; the refusals; the after-check catching a dropped type, a doubled test, a test the enumeration does not list, a part that executed nothing, a crashed part, a red part with the later parts still run; the summary's arithmetic; each with a mutant that goes red.

## FINDINGS (what the run found; each owned)

*(none yet)*

## Review foci (written at plan time; each is a mandatory check for the cold reviewer)

1. VX-1385: the fix tolerates what it must and nothing more — a malformed `initialize` that the door refused before for a different reason is still refused; nothing else in the request is rewritten; the pinned SDK's version is unmoved (`Package.swift`, `Package.resolved`, the project's package reference).
2. VX-1385: the pin replays Codex's REAL request, byte-faithful where bytes matter, and is red on the old code for the reason the ticket names (not for a bystander reason).
3. VX-1385 against MCPSpec: the handshake's other rules stand — the pre-initialize probe's answer (VX-180), the connection request and approval road, the flat sentence while locked, the client name's binding to its setup key.
4. VX-1386: the filter is on the TEAM (key), never on a title or an identifier prefix alone; an unknown team's issue cannot reach the file by any road (the project grouping, "No project"); the pin fails on the old tool.
5. VX-1363: the after-check cannot pass with a suite silently dropped, a test run twice, or a part that never started; the instruments are the only repeats; the summary line's arithmetic is the parts' own numbers.
6. VX-1363: the driver stops only processes of its own run, touches the stage only as `Tools/hosted-run` does, and never posts an event.
7. Comments follow CLAUDE.md's comment rule; no canon, skill or CLAUDE.md line is changed by an implementer.

## ENVIRONMENT TRAPS (binding; every unit brief carries this section — an implementer reads it here)

- Work ONLY in `~/dev/variorum-vx-1387` on branch `vx-1387-closing-wave-2`. Never write in `~/dev/variorum` (main's checkout) or in any other worktree (`-vx-1170`, `-vx-1170-gate`, `-vx-1324`, `-vx-1324-green`, `-vx-1324-pin4`, `-vm-271`). Other work is live on this Mac tonight in other folders and tmux windows and is not this run's: touch nothing outside this worktree and your own scratch folder.
- **Her real Variorum app is running on this Mac.** Never quit, kill, signal or script it. Never an `mcp__variorum__*` call: that is her real library's door. Never put the literal path of the installed app's executable folder in a command line — write it with a bracket, `/Applications/[V]ariorum.app/Contents/MacOS`. No Release build, nothing into `/Applications`.
- **`Tools/vx sync` is NEVER run** in this run before VX-1386 has merged (it rewrites `notes/TICKETS.md`). Unit 2 tests the tool with made-up data, and against the live board only into a separate output file outside the repo.
- **Her global Codex configuration is never read, used or changed** (`~/.codex` and anything under it — no `cat`, no `ls`, no copy, and no `codex` command run without a separate home). Unit 1's client runs with its own separate configuration folder that names only a stand-in or the Debug door.
- Headless work needs no stage and runs freely: `swift build` / `swift test` on the package (a whole-package or whole-product run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`; the MCP product and the core product are run SEPARATELY — `--filter 'VariorumMCPTests\.'`, then `--filter 'VariorumCoreTests\.'` — never one whole-package run: VX-1018), and `xcodebuild build` / `build-for-testing` from `App/Variorum/` (scheme `Variorum`, destination `platform=macOS`, configuration exactly `Debug`, `-derivedDataPath DerivedData/vx1387-<tag>`, `-disableAutomaticPackageResolution`). NEVER add a custom build configuration. After every build, `git status --porcelain`: a rewritten `Package.resolved` is restored (VX-781).
- **EVERY `xcodebuild test` / `test-without-building` run, every Debug-app launch and anything on screen needs a HELD stage claim, and the claim comes only from the orchestrator.** An implementer never claims on its own and never runs a hosted test or launches an app until the orchestrator's message carries the GO with the exact claim line. It prepares a WINDOW PLAN in its unit record, commits, pushes, and ends its turn with the word READY.
- **The result line of every hosted run quotes the run's own line** and gives the executed and skipped counts against the suites named, names EVERY failing test, and adds restarts, instances by path, new `~/Library/Logs/DiagnosticReports/Variorum-*.ips`, and `pgrep -fl "Problem Reporter"`. Hosted runs go through `Tools/hosted-run` (`--help` prints the convention): suite-level `-only-testing` with TYPE names as a zsh ARRAY with its count stated; "Executed 0" is no verdict.
- Waiting: synchronous foreground waits only. Start a long build or run in its own session (perl `POSIX::setsid`; this Mac has no `setsid(1)`) and poll its log in separate short calls (`grep -q '<EXIT LINE>' <log> && break; sleep 5`); never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on. A build or test is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commit, never bypassed); the unit record's LIVE STATUS from the FIRST commit, flipped in the same commit as each piece; every unverified claim marked PENDING; commit BEFORE any behavioural revert, name the revert in the record before it starts, restore with `git restore --staged --worktree <file>` and verify with `git diff` empty. Never `git checkout <commit> -- <file>`. Never `git add -A`; add by path. Never rewrite pushed history. No attribution trailer on any commit.
- Commit messages say `Part of VX-<member>` and state the traced mechanism and the pin. The repo is PUBLIC: every commit message and note is public copy — no personal identifiers, no absolute home paths (write `~/…`), no session scratch paths in tracked files, no secret or key value, nothing from her Codex or Linear configuration.
- **STOP-AND-RETURN (say what and why in the unit record, commit, push, end your turn, before writing the line):** `Package.swift`, `Package.resolved`, the project's package references or any dependency's version; any file under `Sources/VariorumCore/`; any schema or migration; a scheme, test plan or project file; a canon or skill file, CLAUDE.md; any file PR #83's branch added or changed that the brief does not name; a design fork the brief reserves for the architect; an invented product behaviour the spec does not state.
- Decisions the brief does not make come back to the orchestrator in the unit's record under FOR THE ORCHESTRATOR. Do NOT write to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md`, the canon contract files, this plan file or Linear — the orchestrator owns them.
- Comments in code follow CLAUDE.md's comment rule: what is true now and why, at most one pointer; no dates, no ladder, round or unit ids, no status words.
- No subagents, except at most one Sonnet subagent (`model: "sonnet"`), read-only, for an EXTERNAL fact (Codex's source or documentation is one). Repo reading is never delegated.
- Watch your context: past about 400k tokens, commit, write what remains in the record's LIVE STATUS, and return.

## LIVE STATUS (the orchestrator flips rows; an implementer flips its own unit record's lines in its own commits)

| # | Piece | State |
|---|---|---|
| 0 | Kickoff: the run ticket and its three sub-issues, the branch and worktree, the in-flight row (`014f1678f` on main), preflight, this plan | DONE 2026-12-22 |
| 1 | Unit 1 — VX-1385 (record `notes/plans/vx-1387/unit-1-codex-handshake.md`) | NOT STARTED |
| 2 | Unit 2 — VX-1386 (record `notes/plans/vx-1387/unit-2-board-snapshot.md`) | NOT STARTED |
| 3 | Unit 3 — VX-1363 (record `notes/plans/vx-1387/unit-3-run-in-parts.md`) | NOT STARTED |
| L | The ladder (`notes/plans/vx-1387/ladder.md`) | NOT STARTED |
| S | The shared tree and the shared whole run (`notes/plans/vx-1387/shared-run.md`) | NOT STARTED — waits on her real app being quit |
| M | The three merges and their closeouts | NOT STARTED |
| R | The 1.7 release notes draft (VX-1259) | NOT STARTED |
| C | The coordinator's close | NOT STARTED |

## WHERE THE ORCHESTRATOR GOT THINGS WRONG (kept for the handoff)

*(none yet)*

## TICKETS FILED BY THIS RUN (triaged at the closeout; listed in the handoff)

- **VX-1387** (Umbrella · Tests & tooling · High · In Progress) — the run ticket.

## HER BUNDLE (held for her; each built to the stated default and flipped at her word)

- **Her real app is open on the Pro** (asked in chat at kickoff). Until it is quit nothing hosted runs.

## UNIT BRIEFS

### UNIT 1 BRIEF — Codex's handshake at the AI door (VX-1385)

**Read first, yourself, in full:** this plan's ENVIRONMENT TRAPS and Review foci; the ticket's text (below); `notes/MCPSpec.md` IN FULL; `Sources/VariorumMCP/MCPSession.swift`, `MCPHandshake.swift`, `MCPServerHost.swift`, `MCPSocketTransport.swift` and the helper that carries a client's stdio to the app (`Sources/VariorumMCPSocket/`); the tests of the earlier handshake refusal (`Tests/VariorumMCPTests/MCPDiscoverProbeServerTests.swift`, VX-180) and their harness (`MCPHarnessClient.swift`, `MCPAnnounceRawClient.swift`); the pinned SDK's own decoder for `initialize` in the package checkout under `.build/checkouts/` (read, never edited).

**The ticket, as filed (Codex's own trace, not re-traced by a Variorum session):** Codex 0.179.0 set up against Variorum 1.6 gets no tools; its startup fails with error -32603. Its `initialize` request carries `"experimental": {"codex/auth-change": {}}`. The pinned MCP Swift SDK (0.12.1) decodes experimental capability values as strings, so the object throws in the decoder. The same request without that field initializes. Codex's separate status check connects, which is why setup looks correct. Direction proposed there: drop or tolerate unsupported experimental capabilities before the SDK decodes the request, with a pin that replays Codex's real handshake. **Moving the SDK's pinned version is not this run's to do** (the author's alone; QUESTIONS #260).

**Piece 0 — the real request (headless; no door, no app).** Get the bytes the real Codex client sends. Write a small logging stand-in MCP server (a script in your scratch folder that reads stdin, writes every line it receives to a file, and answers nothing or a minimal `initialize` result) and start the installed `codex` client against it with a SEPARATE configuration folder of its own (a fresh folder given as the client's home; it names only your stand-in). Her global Codex configuration is never read, used, copied or changed, and that includes its sign-in: if the client will not reach its MCP startup without a sign-in, STOP that road there, say so plainly in the record, and take the request from Codex's own published source at the version `codex --version` prints (the one Sonnet subagent may fetch that external fact), marking it as read from source and not captured. Keep the captured or reconstructed request as text under `notes/plans/vx-1387/probes/` (it holds no secret; check that before committing).

**Piece 1 — reproduce, then trace.** Replay that request against the door's session through the existing server-test harness. Show the refusal the ticket names (the error code and where it is raised), and trace it to the exact line: which type the SDK decodes `experimental` into, and where the door's own code hands it the request. Say whether anything else in Codex's request would also be refused once this is past (read the whole request, not only the one field). Then check the same request with the field removed.

**Piece 2 — PROPOSAL, then stop.** Write the proposal in the unit record: the smallest change that lets a client's unsupported experimental capability pass without the door mis-answering anything else — where it sits (before the SDK's decoder, in the door's own code), exactly what it tolerates (name the shapes), what it still refuses, what the door answers such a client about its own capabilities, and what MCPSpec says or is silent on. Name the pins: the replay of the real request (red on old), a request whose experimental entry is a string (still accepted, as today), and the nearest malformed neighbours that must stay refused. Commit, push, and END YOUR TURN with the word PROPOSAL. The orchestrator rules it here before any fix line is written.

**Piece 3 — at the ruling: pins first, then the fix.** Each pin red on the old code by a behavioural revert named in the record first; then `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test --filter 'VariorumMCPTests\.'` whole, its own line quoted. No hosted run.

**Piece 4 — the USE leg's window plan (it runs only at the orchestrator's GO, after her real app has been quit).** Plan, do not run: the Debug app built from this branch and launched on the dev store; how a client reaches the Debug door (the helper's path inside the Debug product, never the installed app's); the separate Codex configuration that names only that door; what approval the door asks of the author's side in Settings ▸ MCP and how the walk gives it on the DEV store (the walk kit; `Tools/WalkKit/README.md`); what counts as the handshake finished (the client lists the door's tools, or its own log shows `initialize` answered and `tools/list` returned); what is restored after (the dev store's client row and grants, the Debug app quit by its own PID). If the real client cannot be driven without her sign-in, say so plainly and plan the nearest honest leg: the captured request sent byte for byte through the real helper to the running Debug door. End with READY.

### UNIT 2 BRIEF — the board snapshot keeps only the two Variorum boards (VX-1386)

**Read first, yourself:** this plan's ENVIRONMENT TRAPS; `Tools/vx` whole (158 lines); the ticket (below); how the pre-push guard reads a push (`Tools/githooks/`), for context only.

**The ticket:** `Tools/vx sync` asks Linear for every open issue with no team filter (its only filter is state), so `notes/TICKETS.md` has carried another team's ticket titles since the snapshot of 2026-12-03. The repo is public. Fix: keep only the VX and VM teams, with a pin. Not part of it: the titles already in earlier commits (a history rewrite, the author's alone).

**Build:** the query asks only for the two teams (by team key), AND the rendering refuses any issue whose team is not one of the two, so a query that came back wider could still not reach the file (two belts, each pinned). A pin file beside the tool, run headless with made-up issue data and no network: an issue of a third team reaches no line of the output by any road (its project's heading, "No project", a parent's row); the two teams' issues render as before, byte for byte against the old renderer on the same made-up data; the query text names the two teams. Show the pin red on the old tool (commit the pin first, name the revert, run it, restore). The tool gains a way to write its snapshot to a path other than `notes/TICKETS.md` (an option), used for the one live check: run it into a file in your scratch folder, read that file for any identifier that is not `VX-` or `VM-` and any heading that belongs to another team, say the counts in the record, and delete the file. `notes/TICKETS.md` is never written and `Tools/vx sync` is never run plain.

**Stop-and-return** if the fix seems to need anything but `Tools/vx` and its new pin file. End with DONE and the pin's own output lines.

### UNIT 3 BRIEF — the whole Mac run in separate processes (VX-1363)

*(Written after units 1 and 2, from A-1387-3 and what the tools' reading adds.)*
