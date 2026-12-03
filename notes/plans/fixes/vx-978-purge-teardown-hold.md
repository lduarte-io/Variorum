# VX-978 — the purge teardown tests release their hold on every exit (the fix record)

Ticket: VX-978 (a member of the umbrella VX-984, test hygiene & flakes) · Branch: `vx-978-purge-teardown-hold` · Worktree: `~/dev/variorum-vx-978` (the Pro) · Its own PR, titled `VX-978: …`, merge commit · Shape: one small fix under VX-984's `/architect-phase` orchestrator · Stage: none (headless only); merges serialize through the stage coordinator dec3.

**STATUS: OPEN — kicked off 2026-12-03. Read LIVE STATUS, then THE BRIEF.**

## FOR A LATER READER

*(Written at the close from the settled facts. Until then this record is live.)*

## WHY THIS IS ITS OWN PR

Her kickoff ruling on VX-984 (2026-12-03, a dialog pick, recorded as the option she chose in the words she was shown) — **R-984-1: "Early, its own PR (Recommended)"** — "VX-978 goes first on its own branch and PR: one test file, headless evidence (its pin plus whole-core runs), an Opus cold review, merged through dec3's merge slot with no stage window. The other efforts merge main in and stop meeting the hang. The other five members follow in VX-984's one PR."

The reason, as put to her: VX-984 is the lowest-priority effort on the Pro and merges last, so the six efforts in flight would run their gates before the fix reached main. dec3's read from the queue's side, the same hour: "six efforts meeting a known core-suite hang at their gates is the most expensive flake on the board."

The cast is **R-984-2: "Opus builds, Opus reviews (Recommended)"** — one fresh `opus-implementer`; one fresh `opus-reviewer` running `notes/REVIEW_PROMPT.md` verbatim with zero framing; the orchestrator never implements. A fix that would reach `Sources/VariorumCore/Sync/`, custody or keychain code, or the editor seam STOPS and returns first.

This fix also carries the first step of **R-984-4** ("Adopt it in this run (Recommended)"): the trace below decides whether VX-978's missed wait is the interleaving class of QUESTIONS #272, whose ruling is that the test runner's width cap is adopted at that class's next recurrence. **The adoption itself is NOT this PR's** — it is a unit of VX-984. This PR delivers the verdict and the numbers.

## THE SIGHTINGS (from the ticket)

| When | Where | What was seen |
|---|---|---|
| 2026-11-10 | VX-956's gate, the first headless `swift test` | Hung, not failed; killed. `hold.awaitEntered(seconds: 10)` timed out under full-suite load (load ~5.3), `try #require(parked)` threw, and `defer { world.cleanUp() }` called `binding.lock()`, which closes the database and waits on its reader — parked in `ReaderHold.step()` on `gate.wait()`, which only `hold.release()` frees |
| 2026-11-29 | VX-1110's merge gate | The whole core suite at 0% CPU for half an hour in `aLockLandingMidSweepClosesOnlyAfterTheHeldReadEnds`. A sample showed the test's task in its `defer` → `StoreBinding.lock()` → `DatabasePool.close()`, and the reader thread in `LocalPurge.sweep`'s first read parked on the hold's semaphore. The sweep's first read had started more than 10 seconds after the sweep was launched, inside the parallel run |
| 2026-12-02 | the VX-1141 run | The `#require(parked)` failed while three worktrees ran core suites in parallel (load average 22–27); the run stalled. Green alone (0.7 s) on the same build, twice |
| 2026-12-03 | VX-1162's batch-1 core run | The 10-second park wait missed about 270 s into the run; the teardown deadlocked at 0% CPU until the run was killed. The identical re-run passed whole |

Two things to fix, in the ticket's words: "release the hold on every exit before the cleanup, and do not rest the park on a 10-second scheduling deadline."

## THE BRIEF (the implementer's whole instruction; self-contained)

**The unit.** `PurgeSweepTeardownTests` can never hang a run: every exit from either test frees the parked reader before the store's teardown, and the wait for the park is an event wait the runner's queue cannot outlast. What the two tests pin about the product — the close waits for the in-flight read, new accesses refuse typed, nothing of the family is half-done — stays exactly as it is.

**Required reading, yourself, before any code:** CLAUDE.md and the canon it loads · this record whole · `notes/SessionResiliencyProtocol.md` · `Tests/VariorumCoreTests/PurgeSweepTeardownTests.swift` whole · `Tests/VariorumCoreTests/Support/ObservationLane.swift` and `Tests/VariorumCoreTests/ObservationLaneTests.swift` whole (the in-repo precedent for this class: its trace, its lane, and how its pin forces a backlog) · in `notes/plans/fixes/vx-926-test-flakes.md`, FOR A LATER READER and the "U3 record" section (what starves, the measurements table, P-926-U3-1, F-R1-2) · the sweep's road from `LocalPurge.sweep()` to its first read (`Sources/VariorumCore/Sync/PurgeJanitor.swift` and what it calls — READ ONLY; see the boundaries).

**Boundaries.**
- Files this PR may change: `Tests/VariorumCoreTests/PurgeSweepTeardownTests.swift`, at most one new file beside it for pins, and this record. Nothing under `Sources/`, nothing under `App/`, no other test file, no `Package.swift`, no Tools script, no canon file.
- `git diff --stat origin/main...HEAD -- Sources App Package.swift` is EMPTY at every commit. If a stamp inside `Sources/` is truly needed to place a delay, it is a LOCAL, UNCOMMITTED instrument: name it in LIVE STATUS before adding it, remove it before the first fix commit, and write "`git diff -- Sources` empty" in the record when it is gone.
- The width cap (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH`) is used here ONLY as a measuring instrument on your own command lines. It is not adopted, not written into any file.
- STOP-AND-RETURN (write what and why in the record, end your turn): anything that would need a product line; a finding that the product's teardown is itself wrong (the tests' pinned facts failing on an honest run); a same-class hang found in another file (report it in the class table — do not fix it here); a design fork named below.
- Decisions the brief does not make come back to the orchestrator in this record under "FOR THE ORCHESTRATOR". Do NOT write to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md` or `notes/AppSpecRecord.md` — those are touched only at merge moments on main.

**Step 1 — THE TRACE (before any fix; its verdict is a deliverable in its own right).**
The question: where do the seconds between `startSweep()` and the reader's park go, and is that the runner's queue?
1. Make the trace safe first: the trace build releases the hold on every exit so a trace run cannot hang. That is an instrument; its pin comes in step 2.
2. Stamp, on a monotonic clock, from the test side: the sweep `Task`'s creation · its body's first line · the progress handler's first fire (the park) · `awaitEntered`'s detached body starting · its return. Count the suspension points on the sweep's road to its first read by reading the code, and name them.
3. Measure on the same tree, whole-package `swift test`, interleaved so the machine's load is comparable: default width, then `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`, then default, then 24 (two of each). For every run record: launch→park for both tests · the suite's start offset into the run · `uptime` at start and end · a count of the other build and test processes on the machine at start. **This Mac is shared today — six other efforts are building — so every number is a number under load; write the load beside it, never a bare timing.**
4. The class made deterministic, independent of today's load: inside ONE test process, force a cooperative-pool backlog at default priority (the `ObservationLaneTests` shape) and launch the sweep behind it. Does launch→park stretch with the backlog, and by how many backlog-lengths (the hops)? Launched on the lane's priority, does it not?
5. Write the verdict as one line the orchestrator can lift: **`RUNNER-QUEUE CLASS: YES | NO | MIXED`**, then the table. YES means the delay is Swift Testing's unbounded width queueing the sweep's hops behind the run (width 24 collapses it at comparable load; the forced backlog reproduces it). NO means it is the machine's load alone (width 24 changes nothing). MIXED says which share is which.

**Step 2 — pins first (red on the old code, verified by behavioral revert, before the fix is called done).**
- **P-A — the hang, made a red.** The failure exit: the park wait reports a miss, the read parks afterwards, the test leaves. On the fixed code the teardown returns. On the old exit order it never does. The pin must NEVER hang the run it is in: it watches the teardown from off the pool with its own bound, records the red, and then frees the hold itself so the process is left clean. Cover every exit between `hold.arm()` and `hold.release()`: the park `#require` · `startLock`'s `#require(binding.isLocked)` and its sleep's cancellation throw · the 500 ms sleep's cancellation throw. One pin per distinct exit or one parameterized pin; name each exit in the record.
- **P-B — the deadline.** Under step 1.4's forced backlog the park still arrives and the test's wait still sees it. Red on the old `awaitEntered(seconds: 10)` shape. Prefer a pin on ORDER or priority (the `ObservationLaneTests` precedent — the bound cannot cover the backlog, and it is jumped) over one that sleeps past a wall bound; a pin that is slow only on its revert run is acceptable, a pin that is slow when green is not.
- If step 1's verdict is NO, P-B's shape follows the trace: write the proposal under "FOR THE ORCHESTRATOR" and end your turn before building that half.
- Revert discipline: commit before any revert · name the revert in LIVE STATUS before it starts · revert ONLY the fix's lines · the predicted reds named BEFORE the run · restore with `git restore --staged --worktree <file>` · `git diff` empty, said in the record. A pin green on both sides is hollow: record that, do not fix around it.

**Step 3 — the fix (the shape is bounded; the lines are yours).**
- Every exit releases the hold before the store's teardown STRUCTURALLY — one scaffold both tests use, so a future third test cannot forget — never by remembered `defer` order in each test body. `release()` before the read has parked must also be safe (a read that parks after the release must not wait).
- The park does not rest on a scheduling deadline. If the class is the runner's queue: run the sweep's chain on the existing lane (`onTheObservationLane` / `observationLanePriority` — reuse it, do not mint a second lane or a second bound), and keep ONE generous event bound for the wait (the `HeldValues.defaultBound` precedent), said in the code as an event wait.
- **A fork reserved for the orchestrator — say your answer, with its reason, in the record BEFORE building it:** `startSweep`'s doc says the sweep is "started as a task the way the app's held sweep starts". Does starting it at the lane's priority weaken anything the two tests pin? (The orchestrator's expectation: no — the pinned facts are about the close and the read, not the task's priority — but it is your trace that knows.) If your answer is "it weakens X", stop and return.
- The two tests' expectations stay byte-identical: the diff shows the scaffold and the exits, not a changed `#expect`. If one must change, say which and why before changing it.

**Step 4 — the class table (bounded; a table, not a campaign).** In `Tests/VariorumCoreTests` only: every test that parks something its success path alone releases (a semaphore, a gate, a continuation, a held reader or writer) while a `defer` or cleanup can wait on it. Verdict each row SAFE (mechanism stated in a clause) or SAME CLASS (file:line, the exit that strands it). Fix nothing outside this suite's file.

**Step 5 — the evidence (headless, all of it; counts, never adjectives).**
- The suite alone, five times: `swift test --filter PurgeSweepTeardownTests` — the "Test run with N tests in M suites" line each time, and the `skipped:` lines read.
- Each pin's revert run: red exactly its pin, and RED not hung; restored; green.
- Two whole-package `swift test` runs on the final tree at default width, with the load recorded beside each. The suite green in both. ANY other red: name the test, re-run it alone, report it — do not chase it (the perf ratio pin `PerfBenchmarkTests.timelinePageIsFlatOrUnderBudgetInCorpusSize` is a known load flake, VX-942).
- Every whole run under a watchdog you own: if your run sits at 0% CPU for three minutes, `sample` its process into `scratchpad/` (gitignored), write the stack's two sides into the record, then stop ONLY the PID your own command started.
- The final comment pass on the touched file (CLAUDE.md's comment rule): claims this fix falsifies are corrected in place; what is true now and why; no dates, no batch or round ids; the suite's oracle explanation is kept.

**What you return (your final message, and the same facts in THE UNIT RECORD):** the verdict line and its table · each pin with its revert result · the fork's answer · the class table · the counts · the tip SHA · anything under FOR THE ORCHESTRATOR.

## ENVIRONMENT TRAPS (binding)

- Work ONLY in `~/dev/variorum-vx-978` on branch `vx-978-purge-teardown-hold`. Never touch `~/dev/variorum` (main's checkout) or another effort's worktree. Six other sessions are building on this Mac at the same time; you are the only writer in this worktree while you are live.
- **Entirely headless.** `swift build` and `swift test` on the package, nothing else. No `xcodebuild` of any kind, no app launch, nothing on screen, no stage claim.
- **No load generator.** Never start `yes` or any other machine-wide load: that needs the stage coordinator's word, through the orchestrator. A backlog forced INSIDE one test process is the instrument here.
- Waiting: synchronous foreground waits only. Poll a log with a loop (`grep -q '<EXIT LINE>' <log> && break; sleep 5`), repeated past the Bash timeout; never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on; never end your turn to wait. A run is stopped only by the PID your own command started — never `pkill` or `killall` by pattern (every worktree on this Mac runs binaries with the same names).
- Logs and instruments live in `scratchpad/` inside the worktree (gitignored) or under `.build/`. No instrument is ever committed.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (no rebase is needed: nobody else writes this branch); LIVE STATUS lines from the FIRST commit, flipped in the same commit as each piece; every unverified claim marked PENDING; never `git checkout <commit> -- <file>` (it stages); never `git add -A` — add by path; never rewrite pushed history; no attribution trailer on any commit.
- The pre-push guard runs on every push. A refusal is fixed in the commit, never bypassed. The repo is PUBLIC: every commit message and every line of this record is public copy — no personal identifiers, no absolute home paths (write `~/…`), no session scratch paths.
- Commit messages say `Part of VX-978` and state the traced mechanism and the pin.
- No subagents, except at most one Sonnet subagent (`model: "sonnet"`), read-only, for an EXTERNAL fact. Repo reading is never delegated.

## LIVE STATUS (the implementer flips its lines in its own commits; the orchestrator flips the rest)

| # | Item | Status |
|---|---|---|
| 1 | Kickoff: her ruling R-984-1, the worktree and branch, this brief | DONE 2026-12-03 |
| 2 | Step 1 — the trace and the verdict line | DONE (this commit) — **RUNNER-QUEUE CLASS: YES** (§ Step 1 — THE VERDICT); step 1.4 `a8d13ffdd`; step 1.3's four runs recorded; the trace instrument is removed next, never committed |
| 3 | Step 2 — pins P-A and P-B, red on old by revert | DONE — R-A red exactly P-A × 4 (red, not hung) · R-B red exactly P-B 2 of 2 · restored green; `git diff` empty after each |
| 4 | Step 3 — the fix (the fork's answer recorded first) | DONE (this commit) — the fork: NO, nothing weakened (`9cf733c6a`); the World's teardown releases first, the sweep on the lane, the event wait |
| 5 | Step 4 — the class table | DONE (this commit) — 1 SAME CLASS (this suite), 0 elsewhere in the core target |
| 6 | Step 5 — the evidence and the comment pass | IN-PROGRESS — the comment pass DONE (`e9d6e1fe1`); PRE-MERGE: the suite alone × 5 GREEN and whole run final-1 GREEN (4,403 / 611). **MERGED origin/main (VX-1162: `e5d77d30f` + `0b46e4c0e`) as merge commit `efaaf47bd`** — no conflict, pushed; the branch's diff against main is still only the test file and this record. POST-MERGE: the suite alone × 5 and two whole runs PENDING |
| 7 | The cold review (opus-reviewer) and its dispositions | NOT STARTED |
| 8 | The PR, dec3's merge slot, the merge, the broadcast | NOT STARTED |

## THE UNIT RECORD (the implementer's)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** the pins' reverts and Step 5 are PENDING; nothing under `Sources/`, `App/`, `Package.swift`, `Tools/` or canon is touched (`git diff --stat origin/main...HEAD -- Sources App Package.swift` empty); nothing written to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md` or `notes/AppSpecRecord.md`.

**Reverts in flight:** none — R-A and R-B each applied, run and restored (`git diff` empty after each). **Uncommitted instruments in the tree:** none — a throwaway probe (`ZZVX978SleepProbe.swift`, env-gated, run once, deleted, never committed) answered whether a cancelled task's `Task.sleep` throws without a pool hop under a forced ~2 s refilling default-priority backlog: YES — cancel → catch 0.39 ms / 0.15 ms at priority 21 (2 ms and 500 ms sleeps), 0.03 ms at 25 — so after a body leaves, the exit pin's witness bound meets no queued default-priority hop (the teardown's only hops are the sweep's, on the lane). Earlier: the trace instrument (the test file's stamps + release-on-exit, and the untracked `ZZVX978TraceInstrument.swift`) was removed before the fix commit, never committed; `git restore --staged --worktree` on the test file, the new file deleted, `git diff` empty after (copies kept in the gitignored scratchpad). `git diff -- Sources` empty throughout (no Sources instrument was ever needed). **Runs I started that are still alive:** none.

### Step 1 — the trace

**The sweep's road from `startSweep()` to the park, read in the code (GRDB 7.11.1+sqlcipher.1 as resolved; Swift 6 language mode in both packages, no `NonisolatedNonsendingByDefault`, so a nonisolated `async` function runs on the generic executor — the cooperative pool):**

| # | Step | Where it runs | A pool hop? |
|---|---|---|---|
| H0 | `startSweep()`'s `Task { … }` starts its body | cooperative pool, enqueued at creation at the creator's priority (the test task's) | **YES** — enqueued before `awaitEntered`'s detached waiter |
| — | `LocalPurge.sweep()` → `sweep(afterFamily:)` → `AppDatabase.read` (async) → `DatabasePool.read` (async) → `Pool.get(block:)` → `Pool.get()` | same thread, synchronous calls between nonisolated async functions | no |
| G1 | `Pool.get()` → `await semaphoreWaitingActor.execute { try self.get() }` (`GRDB/Utils/Pool.swift`) | the pool's `GRDB.Pool.wait` serial `DispatchQueue` (a `DispatchQueueActor`'s executor) | no — GCD |
| **H1** | the return from that actor method to `Pool.get(block:)`, a nonisolated async function | the task switches back to the generic executor: **enqueued on the cooperative pool at the task's priority, AFTER the waiter's start was enqueued** | **YES — the one hop that lands after the 10-second window has opened** |
| G2 | `try await block(element)` → `SerializedDatabase.execute` → `await actor.execute { … }` (`GRDB/Core/SerializedDatabase.swift`) | the reader connection's serial `DispatchQueue` | no — GCD |
| park | `BEGIN DEFERRED` / the schema check / `collectRoots`' first `sqlite3_step` → the progress handler (N = 1) → `ReaderHold.step()` | the reader queue's thread | — |

The test's side: `awaitEntered(seconds:)` is `Task.detached { entered.wait(timeout: .now() + seconds) }.value` — its 10 s deadline starts when the DETACHED BODY starts (W0, a pool hop of its own, enqueued right behind H0), not when the test asked. So under a FIFO backlog H0 and W0 start close together; H1 is then enqueued at the back of the queue and the deadline is already running — the window measures H1's wait in the runner's queue. (Confirmed by the measured runs below — § THE VERDICT.)

**Step 1.4 — the class made deterministic, inside ONE test process** (the instrument suite run alone, `--filter`, so the forced backlog is the process's only load; machine load avg 18–60 at the time, recorded per run below; the backlog is 50 ms `usleep` slices — pool threads held, CPU idle). Each arm: one keyed on-disk store with the eligible family, the hold planted and armed, the backlog posted, then — with no hop in between — the sweep launched exactly as `startSweep()` launches it (`Task { }` at the test task's own priority, measured 21) or at the lane's priority, and the old `awaitEntered(seconds: 10)` wait. Times are seconds from the launch on `CLOCK_UPTIME_RAW`; "hop" is the backlog's measured length (the median wait of a default-priority probe posted every 250 ms from a plain thread).

| Arm | Backlog | Probe median (one hop) | Launch → H0 | Launch → park | W0 → park (what the 10 s deadline measures) | The wait answered |
|---|---|---|---|---|---|---|
| A0 | none | 0.000 | 0.000 | 0.000 | 0.000 | parked |
| A1 | one-shot, 2 s | (drains) | 2.225 | 2.228 | **0.003** | parked |
| A1b | one-shot, 4 s | (drains) | 4.459 | 4.460 | **0.001** | parked |
| A2 | REFILLING, ~2 s per hop | 2.244 | 2.305 | **4.759** | **2.453** | parked |
| A3 | REFILLING, ~4 s per hop | 4.481 | 4.509 | **9.396** | **4.887** | parked |
| A5 | REFILLING, ~13.6 s per hop | 13.648 | 13.571 | **28.001** | **14.430** | **MISSED** — the wait returned false at W0 + 10.01 s (23.581), the read parked 4.4 s later: the sightings' exact shape, reproduced; the trace build's release-on-exit let the arm finish |
| A4 | REFILLING, ~4.5 s, sweep at `.high` | 4.503 | 0.000 | **0.000** | (the park came before W0 started) | parked |
| A6 | REFILLING, ~13.8 s, sweep at `.high` | 13.755 | 0.000 | **0.000** | (the park came before W0 started) | parked |

What the arms show: **launch → park is TWO backlog-lengths (H0 + H1) and the 10-second window is exactly ONE (H1)** — H0 and W0 are enqueued back to back and start together, so the deadline starts when H0 does, and H1, enqueued after, waits a full hop at the back of the queue. A one-shot backlog cannot produce the miss (it has drained by the time H1 is enqueued); a queue that REFILLS — every running test's next hop joining the back, which is what Swift Testing's unbounded width makes of a whole-package run — produces it as soon as a hop outlasts 10 s. On the lane's priority both hops are jumped (park at 0.000 under a 13.8 s hop). W0 itself (the detached waiter, priority 21) and the test task's own resumption also wait a hop each (A4/A6: W0 at 4.5 s / 13.8 s, after the park) — harmless without a deadline on them.

**Step 1.3 — whole-package `swift test`, the same tree (the trace build), interleaved default / width 24.** SwiftPM runs the two test targets as two processes (the MCP target first, then the core target); offsets are seconds from the CORE process's start (`kinfo_proc.p_starttime`), intervals on `CLOCK_UPTIME_RAW`. "Twin H1" is the instrument's twin of GRDB's `Pool.wait` hop (an actor on a serial `DispatchQueue` executor, called from a nonisolated async function, launched with the sweep): its return is H1, measured directly. "Others" = other worktrees' build/test processes alive at the launch (`pgrep`, mine excluded).

| Run | Width | Load avg at start → end (1/5/15 min) | Others at start | Core run | T1: suite start offset · launch→H0 · H0→park (twin H1) · **W0→park** | T2: launch→H0 · H0→park (twin H1) · **W0→park** |
|---|---|---|---|---|---|---|
| d1 | default (unbounded) | 18.32 62.76 63.46 → 28.45 30.92 43.42 | 0 | 4,409 / 612 passed, 522.5 s, 5 known issues | 228.7 s · **170.317** · 4.075 (4.070) · **4.075** | 0.865 · 0.260 (0.260) · **0.260** |
| w1 | 24 | 28.09 30.81 43.31 → 43.77 34.91 36.75 | 6 swift-frontend, 3 swift-test, 1 swiftpm-testing-helper | 4,409 / 612 passed, 628.9 s, 5 known issues | 242.0 s · **1.215** · 1.250 (1.250) · **1.250** | 0.000 · 0.009 (0.000) · **0.009** |
| d2 | default (unbounded) | 70.48 42.54 39.46 → 33.11 33.01 35.36 | 12 swift-frontend, 1 swift-test, 1 swiftpm-testing-helper, 1 xcodebuild | 4,409 / 612 passed, 563.7 s, 5 known issues | 267.1 s · **178.761** · 7.093 (7.093) · **7.093** | 1.211 · 0.534 (0.534) · **0.534** |
| w2 | 24 | 31.66 32.71 35.24 → 39.98 40.45 37.49 | 12 swift-frontend, 1 swift-test, 1 xcodebuild | 4,409 / 612 passed, 553.9 s, 5 known issues | 433.9 s · **0.494** · 0.612 (0.612) · **0.612** | 0.000 · 0.000 (0.000) · **0.000** |

(In every run the twin's H1 return and the sweep's park landed within 5 ms of each other — the H0→park interval IS the H1 hop; the two GCD hops cost nothing measurable. The MCP target's process ran first each time: 768 / 143 passed in 83.5 s · 76.2 s · 98.9 s. The `zsh` lines the process count also matched are other sessions' shells, not counted above.)

### Step 1 — THE VERDICT

**`RUNNER-QUEUE CLASS: YES`**

| Evidence | Default width (unbounded) | Width 24 | What it says |
|---|---|---|---|
| T1's H0 (the sweep task's start), whole run | 170.317 s · 178.761 s | 1.215 s · 0.494 s | the start queues behind the whole target; width 24 collapses it (≥ 99 %) |
| T1's H1 (= what the old 10 s deadline measured), whole run | 4.075 s · 7.093 s | 1.250 s · 0.612 s | the second hop queues behind the refilled queue; width 24 removes 69–91 % (pairing each default run with the width-24 run after it) |
| T2's H0 · H1, whole run | 0.865 · 0.260 s / 1.211 · 0.534 s | 0.000 · 0.009 s / 0.000 · 0.000 s | later in the run the queue is shorter; the same shape |
| Load beside them (1-min avg, start → end) | 18 → 28 · 70 → 33 | 28 → 44 · 32 → 40 | comparable — the widths alternated in one hour on the same machine |
| The forced backlog, ONE process, CPU idle (step 1.4) | launch → park = 2 hops; W0 → park = 1 hop (2.45 s, 4.89 s, 14.43 s for hops of 2.2, 4.5, 13.6 s); at 13.6 s the 10 s wait MISSED | — | the miss is reproduced by the queue alone, with no machine load at all |
| The lane (`.high`) under the same forced backlog | park at 0.000 s under a 4.5 s and a 13.8 s hop | — | the class's removal for this suite |

**The mechanism, settled:** the sweep's road to its park crosses the cooperative pool twice — its `Task`'s start (H0) and the return from GRDB's `Pool.wait` actor to the nonisolated `Pool.get(block:)` (H1); the syntactic `await`s on the road are six, the executor switches four (H0, G1, H1, G2), the pool hops two. `awaitEntered`'s detached waiter is enqueued right behind H0 and starts with it, so the 10 s deadline opens as H0 runs and then measures H1 — a job enqueued at the back of a queue that Swift Testing's unbounded width keeps REFILLED (every running test's next hop joins the back). When H1 outlasts 10 s, the wait misses, `#require(parked)` throws, the `defer`'s `lock()` waits in `DatabasePool.close()` for the read, and the read parks moments later on a hold no one will release: the 0 %-CPU hang of every sighting. **The shares:** the queue is the hang's whole cause (the forced backlog reproduces the miss with the CPU idle; width 24 takes T1's hops from 170–179 s and 4–7 s to 0.5–1.25 s); the machine's load is the residue — about 0.5–1.25 s per hop at width 24 with 24 cases in flight on 12 cores beside six other efforts' builds — which no 10 s bound meets. (In these four runs T1's H1 stayed under 10 s, so none of them hung; the sightings were the runs where it did not.)

### Step 3 — the fork's answer (recorded BEFORE the fix is built)

**Q: does starting the sweep at the lane's priority weaken anything the two tests pin? A: NO.** The reasons, from the trace and the code: (1) every pinned fact is about the STORE, not the task — the close waiting for the in-flight read is GRDB's reader-pool barrier (`DatabasePool.close()` inside `Pool.barrier`, which waits on the pool's dispatch group whatever the reading task's priority), the typed refusal is `StoreBinding`'s swap, and the family standing whole is the read never reaching a write; a task's priority changes only WHEN its cooperative-pool hops are dequeued (H0, H1 and the post-read resumption), never what they do; (2) test 2's cancel reaches the parked read through GRDB's `withTaskCancellationHandler` → `db.cancel()`, which is priority-independent; (3) the app's held sweep is itself an unstructured `Task { await body() }` that INHERITS its creator's priority (`AppSession.sweepLocalPurge`, from the hourly cadence task or a purge door), so the test task's `.medium` (21) was never the app's priority either — what the doc's "the way the app's held sweep starts" carries, an unstructured task the caller holds and may cancel without awaiting, is kept exactly; (4) the order the tests assert is between the store's events (the lock begins after the park; the lock returns after the release), each of which is driven by the test explicitly, never by which task runs first. So the fix proceeds.

### Step 3 — the fix as built (one file: `Tests/VariorumCoreTests/PurgeSweepTeardownTests.swift`)

- **The scaffold is the World.** The hold is the world's (`World.hold`, installed and armed by `World.plantHold()`), and the world's one teardown, `World.cleanUp()` — every test's single `defer` — releases the hold FIRST, then locks the store. The order lives in that one function, never in a test body; a third test that takes its hold from the world gets it for free. (Chosen over a closure scaffold because a closure would re-indent both test bodies, so every `#expect` line would show as changed; the bodies' diff here is three setup lines → one, and the wait's argument.)
- **A release before the park is safe.** `ReaderHold.release()` is idempotent (the gate is signalled once, however many releases), and the gate is a semaphore, so a release that lands before the read reaches its park is remembered: that read passes at once.
- **The park rides the lane.** `World.startSweep()` starts the sweep as `Task(priority: observationLanePriority)` — the existing lane's priority, no second lane — so H0 and H1 (and the post-read hop the close waits for) are dequeued ahead of the default-priority backlog.
- **The wait is an event wait.** `ReaderHold.awaitEntered(within:)` blocks a GCD thread, never a pool thread, under `HeldValues.defaultBound` (the harness's one bound, 30 s — no second bound minted); its deadline starts at the call, and only the caller's own resumption afterwards queues, with nothing measured across it.
- **The two tests' expectations are byte-identical** (`git diff` shows the setup lines, `awaitEntered()`'s argument, and the scaffold; no `#expect` / `#require` text changed). `startLock` is split into `launchLock` + the wait, unchanged in behaviour, so P-A can leave from inside it.
- **Considered, NOT changed (for the orchestrator):** `startLock`'s own 5 s poll on `binding.isLocked` is a wall-clock bound on a detached task's start — the same class in principle. It is safe by ORDER: the lock's job is enqueued before the poll's first sleep resumption, so FIFO starts it first and the first check after a hop sees the swap; only a microsecond window (the lock job started, its first act not yet run) remains, and only after a > 5 s hop. A one-line removal (the lock road at the lane's priority) is available; not taken here — see FOR THE ORCHESTRATOR.

### Step 2 — the pins (in the same file, the same `.serialized` suite)

- **P-A — `everyExitLetsTheHeldReadGoBeforeTheTeardown(_:)`, parameterized over the four exits between arming and releasing:** `parkRequire` (the park `#require` — the miss: the read is in flight, holding the pool's reader, and its park is forced to land only after the body has left, once the lock begins), `lockRequire` (`startLock`'s `#require(binding.isLocked)` — read parked, the lock road launched, unseen), `lockPollCancelled` (`startLock`'s poll sleep's cancellation throw — read parked, lock road launched; a real `Task.sleep` on a cancelled task), `closeWindowCancelled` (the 500 ms sleep's cancellation throw — read parked, the lock swapped and waiting in its close). A witness on a THREAD of its own waits, under the harness's one bound, for the held read to be let go and the teardown to return; at the bound it calls the hang, frees the hold itself, and the pin reds — never hangs. The two require exits throw the exit itself (a failing `#require` would fail the pin on the fixed code too); the teardown treats every error alike.
- **P-B — `theSweepsReadParksAheadOfTheRunsQueue()`:** a DEFAULT-priority backlog that REFILLS (step 1.4's shape, ~2 s per hop) with a probe posted behind it, then the sweep started from the test task as the two tests start it; verdict on the lane: the wait sees the park, the read parked BEFORE the probe started (ORDER — no wall clock in the verdict), and the premise (the probe waited > 750 ms). ~2.3 s when green.
- **Suite alone on the fixed tree (before the reverts):** 4 tests in 1 suite passed, 3.8 s (`aLockLanding…` 0.62 s · `theLockRoads…` 0.60 s · P-A 4 cases 0.25 s · P-B 2.31 s).
- **R-A — the old exit order** (`World.cleanUp()` without `hold.release()`; one line deleted on `f391a77ea`), predicted RED exactly P-A's four cases: **RED exactly P-A's four cases, 4 issues** — each `verdict == .letGo` failed with the witness's verdict `.hung` after its 30 s bound (`parkRequire`, `lockRequire`, `lockPollCancelled`, `closeWindowCancelled`; the parameterized test failed after 120.3 s), the hold freed by the witness each time; `aLockLanding…`, `theLockRoads…` and P-B GREEN; the run ENDED (124.0 s) — red, not hung. Restored by `git restore --staged --worktree`; `git diff` empty; the suite alone GREEN again (4 tests in 1 suite, 3.96 s).
- **R-B — the old deadline shape** (`World.startSweep()` back to `Task {` — the creator's priority — and `awaitEntered(within:)` back to `Task.detached { blocking wait }.value` with the 10 s default; the signature kept), predicted RED exactly P-B on its ORDER expectation: **RED exactly P-B, 1 issue, 2 of 2** — `parkedAt! < probe!.startedAt → false` (the read parked AFTER the probe posted ahead of the sweep); P-B's `parked` and premise expectations GREEN; both tests and P-A's four cases GREEN; the runs ended in 8.2 s and 8.4 s (P-B 6.7 s — slow only on its revert run). Restored by `git restore --staged --worktree`; `git diff` empty.
- **The comment pass** (the touched file only): the header's batch and status words removed and its one pointer named (`notes/plans/fixes/vx-849-typed-over-rescue.md`, the VX-855 trace); the falsified claims corrected in place (`startSweep`'s "the way the app's held sweep starts", `awaitEntered`'s "off the cooperative pool"); no pin ids, dates or round ids in code (the pins are named by their functions); the suite's oracle explanation kept whole.
### Step 5 — the evidence (the final tree `e9d6e1fe1`; headless `swift test` only)

- **The suite alone, five times** (`swift test --filter PurgeSweepTeardownTests`; with the filter SwiftPM runs only the core target's process): "Test run with 4 tests in 1 suite passed" × 5 — 3.816 s · 3.796 s · 3.797 s · 3.787 s · 3.754 s; no `skipped:` line in any (4 tests = the two tests, the parameterized exit pin with its 4 cases, the queue pin).
- **Each pin's revert run:** R-A red exactly P-A's 4 cases, red not hung (124.0 s run) · R-B red exactly P-B, 2 of 2 (8.2 s · 8.4 s) · restored green each time (Step 2 above).
- **PRE-MERGE whole run final-1** (the final tree `e9d6e1fe1`, default width; load avg 23.97 54.23 51.61 → 33.95 35.40 40.72; others at start: 1 swift-test, 1 swiftpm-testing-helper): MCP target 768 / 143 passed (85.0 s); core target **4,403 tests in 611 suites passed after 576.1 s with 5 known issues** (the Castle `withKnownIssue` pins); the suite green inside it (`aLockLanding…` 442.2 s — the queue's time before and after its body, nothing measured across it — `theLockRoads…` 1.2 s, the exit pin's 4 cases 1.6 s, the queue pin 3.2 s); 31 `skipped` lines read — every one an env-gated measurement suite or test (13o, VX-497, VX-647, VX-653, VX-670, the purge-janitor cost, …), none of this suite's; watchdog never fired. (4,403 / 611 = the trace runs' 4,409 / 612 less the 8-test instrument suite, plus the two new pins.)
- **POST-MERGE (the orchestrator's instruction: the evidence on a tree containing VX-1162's merge; the merged tree `efaaf47bd`):**
  - **The suite alone, five times:** "Test run with 4 tests in 1 suite passed" × 5 — 3.864 s · 3.879 s · 3.915 s · 3.768 s · 3.771 s; no `skipped:` line in any.
  - **Two whole-package runs at default width:** PENDING.
- **Watchdog:** every whole run polled for EXIT with a 0 %-CPU watchdog over the run's own process tree (three idle minutes ⇒ `sample` + stop by my own PID); it never fired in any of the eight whole runs. PENDING for the two final runs.

### Step 4 — the class table (`Tests/VariorumCoreTests` only; read, not run)

The class: a test parks something its success path alone releases — a semaphore, a gate, a continuation, a held reader or writer — while a `defer` or cleanup can WAIT on it. The search: every file in the target using `DispatchSemaphore`, `DispatchGroup`, a checked/unsafe continuation, `NSCondition`, `AsyncStream`, or `sqlite3_progress_handler`, plus every `binding.lock()` / `close()` in a test (the two waits a teardown makes). Nothing outside this suite's file is changed.

| File · test(s) | What parks, and what releases it | Verdict |
|---|---|---|
| `PurgeSweepTeardownTests` · both tests | the sweep's pool READ, parked in `sqlite3_step` by the hold; `hold.release()` on the success path only, while `defer { world.cleanUp() }` → `StoreBinding.lock()` → `DatabasePool.close()` waits on it (exits: the park `#require` :227 / :285, `startLock`'s `#require` and poll sleep :201–204, the 500 ms sleep :234 / :289) | **SAME CLASS — FIXED here** (Step 3) |
| `OwnerAdoptionTests` · `aRowFromAWriteAlreadyQueuedIsAdoptedByThatPass` (:408–434) | a WRITE transaction parked on `release.wait()` | SAFE — no throwing statement lies between the park and `release.signal()` (`try?` and synchronous waits only), and the only `defer` removes the folder, never waiting on the writer |
| `ResumableCatchUpTests` · `aRetireDuringTheSaveLetsTheSaveCommit` (:764–769) | the save's write, blocked on `delivered.wait()` inside a SQL function | SAFE — released by its own detached task after `retire()` returns, unconditionally (never the test's success path); no cleanup waits on it. (It waits on a default-priority pool hop with no bound: slower under the run's queue, never a red) |
| `AccountVaultWireTests` · `aPiggybackedFetchForAnotherAccountRefusesNotSignedIn` (:367–391, `WireFetchGate`) | the first fetch, suspended at `gate.waitOpen()` until `gate.open()`; the 200 ms sleep's cancellation would strand it | SAFE — a stranded continuation suspends a TASK, never a thread, and no `defer` or cleanup awaits the parked fetch |
| `SyncSchedulerTests` (`simultaneousTriggers…` :37–45, `aTriggerStorm…` :61–70, `retirementCancelsTheCoalescedFollowUp` :240–248) and `ResumableCatchUpTests.retiringASchedulerStopsItsInFlightDownload` (:236–243), via `Support/GatedSpyTransport` | the round's transport call, suspended at the spy's gate until `openGate()`; a throw from `withAsync` would strand it | SAFE — the same: continuations, no thread held; no `defer`, and `awaitIdle()` runs only on the success path after `openGate()` |
| `VX1110RoundCadenceTests` (`aCleanRoundReadsOver…` :205–216, `retireDuringASweep…` :292–305, `aTriggerDuringTheSweep…` :352–364, `aCancelledPrePass…` :408–414) | the round's RPC, suspended at the log's gate until `openGate(_:)`; `try await` / the 100 ms sleep between would strand it | SAFE — the same: continuations, no thread held, nothing awaits them on an exit (the `waiter` task in `retireDuringASweep…` is abandoned suspended, not awaited) |
| `StoreBindingTests` (`lockLeavesNoHotWal…`, `inFlightObservationTaskEndsUnderCancellationAfterLock`, the plain locks) | nothing parks: `binding.lock()` lands under a LIVE observation | SAFE — an observation holds no reader between fetches, so the close waits only for a fetch that finishes on its own |
| progress-handler counters: `DanglingWingRuleTests`, `LineagePeersTests`, `LineageReadP1Tests`, `LineageTreeTests`, `TagWearersListingTests`, `TrashLineageP1Tests`, `TrashObservationP2Tests`, `TrayBadgeP1Tests`, `VX653LineageProbeTests` | nothing parks: the handler counts instructions and returns 0 | SAFE — out of class |
| the remaining store closes and locks: `LibraryHotCopyAdoptionTests`, `KeyedStoreConvergenceTests`, `MCPGrantSchemaTests`, `LocalMachineryRecreationTests`, `LibraryClassifierTests`, `SearchForkMeasurementTests`, `PlaintextExportImportTests`, `StorePlaintextExportTests`, `SearchIndexRestoreRoadsTests` | nothing parks on a gate | SAFE — the close waits only for accesses that end by themselves |

**Count:** 1 SAME CLASS (this suite, fixed here) · 0 elsewhere · the rest SAFE.

## FOR THE ORCHESTRATOR

*(The implementer's forks, findings and stops.)*
