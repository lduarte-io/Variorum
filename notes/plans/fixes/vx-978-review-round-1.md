# VX-978 — cold review, round 1 (opus-reviewer)

Diff reviewed: `git diff origin/main...HEAD` on `vx-978-purge-teardown-hold` at `bc7ba0ae6` — `Tests/VariorumCoreTests/PurgeSweepTeardownTests.swift` and `notes/plans/fixes/vx-978-purge-teardown-hold.md`. Anchor: the fix record. Scope check first: the diff touches no `Sources/` line (no `Sync/`, no custody or keychain code, no editor seam, no default's meaning) — it reads `LocalPurge` (in `Sync/`) only as a caller. The round is in the Opus reviewer's scope.

## Findings (severity-ranked)

**[MAJOR] · `Tests/VariorumCoreTests/PurgeSweepTeardownTests.swift:90–96` (`ReaderHold.release()`), `:109–131` (`arriveLate` / `step()`), `:195–199` (`World.cleanUp()`), `:415–421` (`leave(by: .parkRequire)`) · The world's teardown lets go of the hold's GATE but not of the second park the exit pin adds (the late arrival). So the pin's own failure exit can still hang the run, which is the class this unit closes.**

- **The mechanism, traced.** GRDB's async read takes its pool item in G1 (`Pool.get() async` → `semaphoreWaitingActor.execute { try self.get() }`; the sync `get()` calls `itemsGroup.enter()`, `.build/checkouts/GRDB.swift/GRDB/Utils/Pool.swift`). That happens BEFORE the H1 return hop and before G2 reaches `sqlite3_step`. `DatabasePool.close()` runs inside `readerPool.barrier { … }`, and the barrier calls `itemsGroup.wait()` (`DatabasePool.swift:268–288`). In the `parkRequire` case, `hold.arriveLate()` makes `step()` do `arrived.signal(); late.wait()` (`:128–131`). Only `letArrive()` frees that wait, and only the witness calls `letArrive()`: at the lock, or at its bound. The witness starts only at `witness.bodyLeaves()` (`:419`), which comes AFTER `try #require(inFlight && !parked)` (`:418`).
- **The failing sequence.** Say `awaitArrival()` (`:416`, 30 s bound) misses while the read is past G1 but has not reached `step()` (it is in H1 or G2). Then `#require` throws and the witness never starts. `cleanUp()` runs `hold.release()`, which signals the gate only, and then `binding.lock()`. The close's barrier waits for the read. The read reaches `step()` and blocks on `late.wait()`, and no one will ever signal it. Nothing bounds this wait: the whole run sits at 0 % CPU.
- **Reachability.** On today's lane this needs the road from G1 to the step to take longer than the rest of a 30 s bound, so in practice it is negligible. But it is exactly the state that a regression of the lane produces. R-B's revert shape (`Task {` at the test task's priority) measured an H1 of 4–7 s in whole runs, and the sightings saw H1 above 10 s. Under the very regression the pins exist to catch, this case would hang the run instead of going red.
- **What it falsifies.** It contradicts the brief's "The pin must NEVER hang the run it is in". It also falsifies two claims in the code: the header's "lets the read go before it locks, on every exit" (`:31–35`) and `cleanUp()`'s "the order lives here" (`:190–194`). Any future test that uses `arriveLate` inherits the hole, so the scaffold's structural promise does not hold for the hold's second park.
- **Red-on-old pin (deterministic).** Add an exit case to `everyExitLetsTheHeldReadGoBeforeTheTeardown` in which the late read is in flight and the witness does NOT open its arrival: `arriveLate()`, then `witness.watch(…, opensTheLateArrival: false)`, start the sweep, `awaitArrival()`, `bodyLeaves()`, throw. On the current tree, `cleanUp()` frees the gate and locks. The close then waits on the late read until the witness's 30 s bound: verdict `.hung`, so the case goes red without hanging (at its bound the witness frees `letArrive` and `release`). On the fixed tree the case is `.letGo`.
- **Proposed fix.** `ReaderHold.release()` lets go of every park the hold can hold: it signals `lateArrival` as well as the gate (equivalently, `cleanUp()` calls `hold.letArrive()` beside `release()`). The existing `parkRequire` case keeps its red on R-A, because the old teardown has no release and the witness still opens the arrival at the lock. Its doc (`:389–391`, `:449–450`, "lands only once the lock has begun") then becomes "lands after the body has left".

**[MINOR] · `Tests/VariorumCoreTests/PurgeSweepTeardownTests.swift:445–454` (the exit pin's doc), with `:393–401` (the `Exit` cases) · The doc gives one mechanism for all four exits, and for two of them the trace says otherwise.**

- **What the doc says.** Under the old teardown, a body that leaves with the read parked "never returns, and the whole run sits at 0 % CPU".
- **Where that is wrong.** `closeWindowCancelled` leaves after `startLock` has seen the swap, and `lockRequire` / `lockPollCancelled` leave once the launched lock road has swapped. In those cases the old teardown's `binding.lock()` finds `writer == nil` and returns at once: it is idempotent (`Sources/VariorumCore/Persistence/StoreBinding.swift:89–95`).
- **What actually happens there.** The harm is different: the orphaned lock road (`launchLock`'s detached task) blocks a cooperative-pool thread in `close()` forever, with the reader parked under it, and the run goes on one pool thread narrower.
- **Why the pin is still sound.** The witness's verdict requires both `hasLetGo` and the return, so the pin goes red either way. Only the stated mechanism is wrong.
- **Fix.** One clause: "…never returns — or, where the lock road has already swapped, returns at once and leaves that road's close blocked on a pool thread forever; the verdict needs both the let-go and the return". This is a comment fix, with no pin (hollow as a bug).

**[MINOR] · `Tests/VariorumCoreTests/Support/ObservationLane.swift:33–35` and `:50–54` · The lane's own doc now under-describes how it is used, and the harness's one bound sits on a generic observation type.**

- **The doc.** It still scopes the lane to "HELD OBSERVATIONS whose waits carry a bound". This diff adds a second consumer that is not an observation: the purge sweep's park rides `observationLanePriority` (`PurgeSweepTeardownTests.swift:228`).
- **The bound.** `HeldValues<Value>.defaultBound` is borrowed as `HeldValues<Bool>.defaultBound` at five sites (`:102`, `:117`, `:564`, `:592`, `:635`).
- **The backlog helper.** A second private backlog helper (`RefillingBacklog`, `:604–639`) now sits beside `ObservationLaneTests`' `Backlog`.
- **Why it is not fixed here.** The brief bounded this PR to the one test file, so none of these could move in it. This is the comment rule's "one home per rule".
- **Fix (a rider for VX-984's unit, which touches this harness).** Widen the lane's third rule to bounded waits on any chain the run's queue would delay, naming this suite. Give the bound a non-generic home. Fold the two backlogs into `Support/`.

**[NIT] · `notes/plans/fixes/vx-978-purge-teardown-hold.md:203` (Step 4's class table) · The line pointers come from the file before the fix.**

- The table cites ":227 / :285", ":201–204" and ":234 / :289".
- On the final tree those lines are `:304 / :360` (the park `#require`), `:280–283` (`startLock`'s poll and `#require`) and `:311 / :364` (the 500 ms sleep).

**[NIT] · `Tests/VariorumCoreTests/PurgeSweepTeardownTests.swift:274–276` · `startLock(_:_:)` no longer uses its `hold` parameter.**

- The lock road reads `world.hold` through `launchLock`, so the parameter does nothing.
- A reader could take the passed hold for the one that answers `returnedAfterRelease`. Today they are the same object, so nothing behaves differently.
- Fix: drop the parameter at the next touch.

**[NIT] · `Tests/VariorumCoreTests/PurgeSweepTeardownTests.swift:425–426` · `case .parkRequire: break` is unreachable.**

- That exit always leaves by throwing at `:420`.
- Clarity only.

**[NIT] · `Tests/VariorumCoreTests/PurgeSweepTeardownTests.swift:505–511` (P-B), `:414` / `:428` / `:432` (P-A) · The pins discard the sweep and lock-road tasks they start, so those tasks outlive their test cases.**

- **In P-B.** After `hold.release()`, the released sweep runs a real purge on the still-open store at the same time as the case's own teardown.
- **In a whole run.** A discarded `launchLock` task can start long after its case has ended. It finds the binding locked and returns.
- **Effect.** No verdict reads any of this, so it is harmless, but the cases are not self-contained.
- **Optional fix.** In P-B, after the release and on the lane, `_ = await sweep.value`. No queue applies there.

## Clean bill (load-bearing things checked and found solid)

**Scope and hygiene**
- **Scope.** `git diff --stat origin/main...HEAD -- Sources App Package.swift Tools` is empty. `git log --all -- '*ZZVX978*'` is empty, so no instrument was ever committed. `origin/main` is an ancestor. The test file has not changed since `e9d6e1fe1` (only main's merge followed).
- **Comment rule on the touched file.** No dates, round or batch ids, or status words. Each comment carries one pointer, and the header's `notes/plans/fixes/vx-849-typed-over-rescue.md` resolves to the VX-855 trace. The oracle explanations are kept. No retired vocabulary survives in code: `git grep` for `awaitEntered(seconds` and `plant(hold` finds records only.
- **Public copy.** No absolute paths or identifiers appear in the record or the commits, and no commit carries a trailer.
- **No canon impact.** The diff is test-only: no product behaviour, no invariant and no schema are touched, so no QUESTIONS entry is owed.

**The traced mechanism**
- **Verified in GRDB 7.11.1's source:** the item is taken in G1, before the H1 return hop; `DatabasePool.close()` is a barrier on `itemsGroup`; and `Pool.get(block:)` releases the item in its `defer`, after `block` returns. So the close also waits for the post-read hop.
- **The sightings' 0 %-CPU hang** is therefore exactly the recorded mechanism: a missed park, then `#require`, then `lock()` waiting in `close()` on a read that parks afterwards.

**The fix's core**
- **The teardown.** `World.cleanUp()` releases before it locks.
- **The release.** `release()` is idempotent, and the gate is a semaphore, so a release that lands before the park is remembered.
- **The two original tests.** Their `#expect` and `#require` text is byte-identical; only the setup lines and `awaitEntered()`'s argument changed.
- **The success path.** It still reads `returnedAfterRelease` before the teardown, because the bodies await `locking.value` first.

**The pins**
- **A-978-4 (3), the fork: agreed.** Lane priority weakens nothing the tests pin. Priority only reorders when H0, H1 and the post-read hop are dequeued, and the pinned facts come from GRDB's barrier and `StoreBinding`'s swap. The app's held sweep (`AppSession.sweepLocalPurge`, `Task { await body() }`) inherits its creator's priority, so the test task's `.medium` was never the app's priority either. The members themselves carry the MAJOR above.
- **`awaitSignal`.** The deadline is computed at the call. The wait blocks a GCD thread, never a pool thread. The nanosecond conversion is correct, and a `.zero` bound answers at once.
- **P-A on the fixed tree.** There is no default-priority hop between `bodyLeaves()` and `teardownReturned()`: the `defer` and the `catch` run synchronously on the same task, the cancelled `Task.sleep` resumes its continuation before it suspends, and the read's post-read hop rides the lane. So the witness's 30 s bound cannot measure the run's queue, and the pin has no false red under load.
- **P-A's red on old.** `revert-RA-1.log`: four issues, 120.3 s, and the run ENDED.
- **The cancellation in P-A.** `withUnsafeCurrentTask { $0?.cancel() }` cancels only the case's own unstructured Task, never the Swift Testing test task.
- **`.serialized` and the parameterized cases.** The suite's `.serialized` covers the four cases: R-A's 120.3 s is four 30 s bounds run in sequence.
- **P-B's verdict.** It is ORDER, not a wall bound. Red on old is verified in `revert-RB-1.log` and `revert-RB-2.log` (`parkedAt < probe.startedAt` false, 2 of 2), and the premise is asserted.
- **P-B's backlog.** It stops itself at an 8 s cap and is also stopped by the `defer`. About 2.3 s green, and a roughly 2 s pool-wide stall in a whole run, both the same as the `ObservationLaneTests` precedent.
- **A-978-2, `startLock`'s 5 s poll: agreed.** The lock road is enqueued, at the same priority (21), before the poll's first sleep resumption. So FIFO starts it first, and with the fix a miss there goes red without hanging. A pin would be green on both sides, so the finding is hollow.

**Counts and the class table**
- **Counts verified from the run logs:**
  - The suite alone: ten runs of "4 tests in 1 suite passed", with no `skipped` lines.
  - Whole runs final-1 and post-final-1, -2 and -3: the core target at 4,403 / 611, with the four tests green in each.
  - My own run of the suite alone on `bc7ba0ae6`: "4 tests in 1 suite passed after 3.754 seconds".
- **Class table, spot-checked.** I read `OwnerAdoptionTests:408–434` and `ResumableCatchUpTests:764–769`. A `git grep` for `sqlite3_progress_handler` and for `.wait()` across the target found no other test that parks something under a teardown that waits on it. The table holds.
