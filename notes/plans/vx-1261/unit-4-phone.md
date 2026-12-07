# VX-1261 UNIT 4 — the phone's run, profiled (VX-1266; reduced to its account, A-1261-14)

**NOT DONE (first line, kept current):** pieces 1–3 not yet written (this commit opens the record). Nothing is built for the phone and nothing will be (A-1261-14: notes only — no build, no test run, no simulator, no stage). Piece 3 of the brief (building the ruled levers on a simulator) is NOT this session's.

The brief is `notes/plans/vx-1261-faster-test-runs.md`, UNIT 4 BRIEF, pieces 1 and 2 only, and its piece 3's levers table without the build, as reduced by **A-1261-14**. S-1…S-6, the ENVIRONMENT TRAPS and the FINDINGS F-1261-1, -6, -7 bind. Evidence classes on every claim: **MEASURED** (the kept phone log, or a record quoting a run's own line) · **TRACED** (code read by me) · **READING** (not shown) · **COUNTED** (a pattern count over the test sources by a script — what a script found by pattern, not a parse; its error is stated where it is used).

**Runs I started that are still alive:** none, and none will be (this unit runs no process but read-only scripts over a log and the sources). **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's A-1261-14, F-1261-1/-6/-7, LIVE STATUS rows 2, 2w, 3, ENVIRONMENT TRAPS, UNIT 4 BRIEF; unit 1's record, pieces 1–2; unit 2's record — the holder, the trigger, the teardown as built; `LeftWindowsLetGo.swift`; VX-1260 unit 4's phone rows R6, R7 and Table 3; the phone target's harness `MobileSurfaceDriver.swift`, `MobileRenderedPixels.swift`, `MobileEditorTestSupport.swift`, and the slow suites' files as cited below) | DONE |
| 1 | Piece 1 — the account (the phone run's 927 s, whole) | PENDING |
| 2 | Piece 2 — what carries over (the Mac's two shapes on the phone) | PENDING |
| 3 | The levers table (ranked by seconds; nothing built) | PENDING |
| 4 | The readers kept as text under `notes/plans/vx-1261/probes/`; `git status --porcelain` empty | PENDING |

## THE EVIDENCE READ (READ ONLY; nothing copied but numbers and short lines)

`~/dev/variorum/App/Variorum/DerivedData/vx1260-evidence/gate/phone/`: `phone.log` (765,629 bytes, 4,928 lines), `meta.txt`, `assert.txt`, `phone-xcodebuild-hang.sample`, `phone.xcresult` (incomplete — no `Info.plist`; xcodebuild was stopped before it wrote the bundle).

- `meta.txt`: START 2026-12-06 18:25:00, load 1.96 4.47 3.99; device `03115B27-…` (a fresh iPhone 17 Pro, iOS 26.2, booted 18:19, `intelligencetasksd` disabled, settled — VX-1260's gate row 8); products `vx1260-final-phone`, tree `4029b6e47`; xcodebuild exit 143 (stopped); END 18:46:55, load 1.75 1.77 2.30; assert exit 0.
- **The tree that ran is the tree I read:** `git diff 4029b6e47 HEAD -- App/Variorum/VariorumMobileTests App/Variorum/VariorumMobile App/Variorum/Shared Sources` is empty, so every TRACED line below is the code that produced the log.
- The run's own line: "━ Test run with 1335 tests in 239 suites passed after 926.653 seconds with 6 known issues."
- `assert-tests-ran` read the console log (the bundle could not be read): "executed 1320 (passed 1320, failed 0, expected failures 0) - skipped 0 - from the console log (distinct names; may undercount)", GREEN.
