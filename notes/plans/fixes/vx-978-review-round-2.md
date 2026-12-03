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

*(Written below, after the checks.)*
