# VX-978 — cold review, round 2 (opus-reviewer)

Diff reviewed: `git diff origin/main...HEAD` on `vx-978-purge-teardown-hold` at `85801e3e0` (`origin/main` = `0b46e4c0e`, an ancestor). Four files: `Tests/VariorumCoreTests/PurgeSweepTeardownTests.swift`, `Tests/VariorumCoreTests/Support/ObservationLane.swift` (comment lines only), the fix record, and round 1's findings file. Anchor: the fix record's ROUND 1 — THE DISPOSITIONS and ROUND 1 FIX PASS, read against `vx-978-review-round-1.md`.

**Scope check first:** the diff touches no `Sources/` line — no `Sync/`, no custody or keychain code, no editor seam, no default's meaning. It reads `LocalPurge` (in `Sync/`) and GRDB only as a caller. The round stays in the Opus reviewer's scope.

**Result: 0 BLOCKER · 0 MAJOR · 0 MINOR · 1 NIT.** Round 1's MAJOR is fixed, and its pin goes red on the old code without hanging. Every MINOR and NIT disposition was applied as ruled. The fix pass introduces no new defect. The NIT below is in the record, not the code. Under the ladder rule, this round found no new BLOCKER or MAJOR, so it earns no round 3.

## Findings (severity-ranked)

**[NIT] · `notes/plans/fixes/vx-978-purge-teardown-hold.md` — LIVE STATUS row 7, and the unit record's Step 2 and Step 3 · The record's live line is behind the tree, and the working sections describe the pre-fix-pass shape.**

- **Row 7 is stale.** It still reads "the fix pass next (a fresh opus-implementer), then round 2". The ROUND 1 FIX PASS section records F1–F13 as DONE at `3d221dbcb` / `c9f355ced` / `85801e3e0`. The protocol keeps the LIVE STATUS table current, and this row is the orchestrator's to flip.
- **Step 2 and Step 3 describe the earlier shape.** They say P-A is "parameterized over the four exits", and Step 3 says `release()` signals "the gate … once". The final tree has five exits (`arrivalRequire` added), and `release()` opens the late arrival as well as the gate. These sections are the working record and stay verbatim, so they are not wrong as history. But FOR A LATER READER is still unwritten, and it is the only part a later session reads.
- **Fix (record only, at the closeout).**
  - Flip row 7: the fix pass is DONE, and round 2 (this file) is DONE.
  - In FOR A LATER READER, give the final shape:
    - the teardown's `release()` frees both parks;
    - the exit pin has five cases;
    - R-M is red on exactly `arrivalRequire`;
    - R-A is red on all five.
  - No pin; this is not a bug.

## Clean bill (load-bearing things checked and found solid)

**Round 1's MAJOR: fixed and pinned**

- **The fix.** `ReaderHold.release()` (`PurgeSweepTeardownTests.swift:94–102`) now opens both parks, once: the late arrival (`letArrive()`) and the gate.
  - `arriveLate()` mints `lateArrival` before the sweep starts. `step()` (`:128–143`) reads it under the same lock when the handler fires.
  - So the release frees the read wherever it is. If the read is already waiting at `late.wait()`, the signal wakes it. If the read has not reached that wait yet, the signal is counted and the read passes at once (`DispatchSemaphore`).
  - `World.cleanUp()` (`:203–207`) calls it before `binding.lock()`. Every park `step()` can make is now opened by the one teardown.
- **The scenario round 1 traced.** The arrival wait misses, and the read is still on its way past G1. With the fix, the release lands first and is counted, so no park waits. I checked this by reading. A pin for it would be green on both sides of any revert of this fix (hollow), so none is owed.
- **The pin.** The new case is `arrivalRequire`. The read is held at `late.wait()`, and the witness is told not to open it (`:427`, `:595–601`).
  - **R-M** (`letArrive()` deleted from `release()`): red on exactly that case. The witness returned `.hung` at its bound, and the run ended in 33.8 s (`r1fix-revert-RM.log`). The issue is at `:491`, which is `:492` less the one deleted line.
  - **R-A re-run** (`hold.release()` deleted from `cleanUp()`): red on all five cases. The run ended in 150.3 s (`r1fix-revert-RA.log`).
  - **Neither revert hangs.** At its bound the witness calls `letArrive()` and then `release()` (`:608–611`). That frees the late wait under R-M and both parks under R-A.

**Round 1's MINORs and NITs: applied as ruled**

- **MINOR-1 (the exit pin's doc, `:464–477`).**
  - Checked against `StoreBinding.lock()` (`Sources/VariorumCore/Persistence/StoreBinding.swift:89–95`): a second lock finds `writer == nil` and returns `(true, nil)` at once.
  - "Either harm reds" is true, because `.letGo` needs both `hasLetGo` and `returned` (`:602`).
- **MINOR-2 (the lane's doc).**
  - Comment-only, confirmed by my own `diff` of `ObservationLane.swift` with its `//` lines stripped, `origin/main` against the tree: EMPTY.
  - The new third rule is true of both uses: a held observation, and the sweep's road to its park.
  - The deferred half exists on the board: VX-1182 (Debt, Tests & tooling, parent VX-984). It names the bound's home and the backlog fold.
- **NIT-1 (the class table's pointers).** `:312 / :368`, `:288–291` and `:319 / :372` match the file at HEAD. The test file has not changed since `3d221dbcb`: `git diff 3d221dbcb HEAD -- Tests/` is empty.
- **NIT-2.** `startLock(_ world:)` (`:282–293`) takes no hold. Its call sites are `:314`, `:371` and `:456`.
- **NIT-3.**
  - `leave(by:)` is now one switch with four branches over the five cases, and none is unreachable.
  - `readParks()` holds the two tests' park wait, with its `#require` text unchanged.
  - Read against `0b2b9d461`: each exit makes the same waits in the same order as before.
- **NIT-4.** P-B awaits `sweep.value` last in its lane body (`:545`), after every verdict read.
  - So R-B did not need a re-run after F7. The new line cannot change the order verdict.
  - Under R-B the awaited sweep still ends: the backlog is stopped before the await, and awaiting from the lane raises the sweep's priority.

**No hang is left in the suite**

- Every wait has the one bound or comes after a release:
  - The two tests' `await sweep.value` and `await locking.value` come after `hold.release()`.
  - The exit pin's `await Task { }.value` returns when the teardown does. At its bound, the witness frees the hold.
  - In P-B's lane body, the one wait before the release is the bounded park wait. Its later awaits (the probe, the sweep) come after the release.
- **GRDB 7.11.1, read myself.**
  - The async `DatabasePool.read` takes its pool item in `Pool.get() async` (G1).
  - It releases the item in `Pool.get(block:)`'s `defer`, after the post-read hop, and that hop runs at the sweep's lane priority.
  - `close()` is `readerPool.barrier`, which waits on `itemsGroup` (`DatabasePool.swift:268–289`, `Pool.swift:159–163` and `:201–205`).
  - So once the read is released, the teardown's close waits only for a lane-priority hop, never for the run's queue.
- **The hold's lifetime.**
  - The hold now lives on the World (`:168`), and the progress handler's context is unretained (`:214`).
  - Every road that can still call `step()` after a body leaves keeps the hold alive:
    - the teardown's close waits for the read while the world is still in scope;
    - a discarded lock road captures `hold` (`:273`) and returns only after its close.
  - So the context never dangles.

**Unchanged and still solid**

- **The two original tests.** Their `#expect` and `#require` text is byte-identical. Across the whole branch the only changed lines in them are the setup, `awaitEntered()`'s argument and `startLock(world)`.
- **The fork and A-978-2.** Neither is touched by the fix pass. Round 1's agreement stands.

**Evidence, verified from the logs and my own run**

- **The suite alone, five times.** `r1fix-alone-1` to `-5` each read "4 tests in 1 suite passed".
- **The one whole run, `r1fix-whole-2`.**
  - MCP target: 768 / 143 passed in 71.280 s.
  - Core target: 4,403 / 611 passed in 462.919 s, with 5 known issues.
  - No `✘` line. 31 lines match `skipped`: 30 are env-gated `➜ … skipped` lines, and one is a `SweepReport` print.
  - The suite's four tests are green inside it.
- **My own run on `85801e3e0`** (load 3.14 → 3.37): "4 tests in 1 suite passed after 3.859 seconds". The exit pin's 5 cases took 0.265 s, and there was no `skipped` line.
- **No compiler warning in the file.** The fix pass's logs carry only the package-level unused-dependency warnings.

**Scope and hygiene**

- **Scope.**
  - `git diff --stat origin/main...HEAD -- Sources App Package.swift Tools` is empty.
  - `origin/main` (`0b46e4c0e`) is an ancestor.
  - No other Swift file references the suite's helpers; the only mention elsewhere is the lane doc's new pointer.
- **The class table.** A grep for parking primitives across `Tests/VariorumCoreTests` finds 15 files, and every one is in the table.
- **The comment rule, on the touched code.** No dates, no ladder or round ids, no status words, and one pointer per comment.
- **Public copy.** No absolute paths or names appear in the records, and no commit carries a trailer.
- **No canon impact.** The diff changes no product behaviour, invariant or schema, so no `notes/QUESTIONS.md` entry is owed.
