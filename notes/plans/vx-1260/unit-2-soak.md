# VX-1260 UNIT 2 — the soak waits for the thing (VX-1262)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** built and read in its windows; open only for the orchestrator's whole-target read (A-1260-3). Final code `87561213c`, the final products in `DerivedData/vx1260-u2` (no probe). Not done: the whole-target run, any run in an active app, seed 7 under contention (WHAT THIS UNIT DID NOT VERIFY). No product file, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, UNIT 2 BRIEF; the design ruling is A-1260-6. Test code only (A-1260-5). Evidence classes on every claim: **TRACED** (code, hop by hop) · **MEASURED** (a named run) · **READING** (not yet proven) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Probes in the tree:** none — `ZZVX1262SoakProbeTests.swift` was deleted after the window (`cmp` identical to its kept text first), and the ignored scratchpad folder with it; its source is kept as text, byte-identical (sha256 `2249a81c…c1be6a`): `notes/plans/vx-1260/probes/ZZVX1262SoakProbeTests.swift.txt`.

**Reverts in flight:** none. The SECOND behavioural revert (the same settle body, the fixed loop with the hook kept, on top of the committed fix `87561213c`) was applied only to rebuild `DerivedData/vx1260-u2-old` (`** TEST BUILD SUCCEEDED **` 06:10, no probe), then restored with `git restore --staged --worktree App/Variorum/VariorumTests/TakesBoardSoakTests.swift`; `git diff` and `git status --porcelain` empty at 06:11. MEASURED by `strings` of each built `VariorumTests`: the new settle's failure text in `vx1260-u2` (1) and not in `vx1260-u2-old` (0); both carry the two pins; neither carries a probe string.

The FIRST behavioural revert (the generic `settle`'s body put back to the fixed loop with the hook kept — `for t in 0..<minTurns { await turn(window, hosting); endOfTurn?(t) }` — on top of the committed `6029d96c3`) was applied only to build `DerivedData/vx1260-u2-old` (`** TEST BUILD SUCCEEDED **` 05:51), then restored with `git restore --staged --worktree App/Variorum/VariorumTests/TakesBoardSoakTests.swift`; `git diff` empty and `git status --porcelain` empty at 05:52. Proof the two product sets differ exactly there (MEASURED, `strings` of each built `VariorumTests`): the new settle's failure text "the projection was still moving" is in `vx1260-u2` (1) and absent from `vx1260-u2-old` (0); both carry the two pins and the probe.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; `inv-vx-746.md` whole; the sitting record's THE WINDOW table, the 746-L1 row and "What the soak's legs show"; the VX-746 probe source whole; TEXTKIT2 §0, §3's 27.0 findings, §4; `TakesBoardSoakTests.swift` whole; `TakesViewModel`'s `deliver` / `applyProjection` / `applyPendingIfClean` / `adopt`, `EditorProjectionPolicy.decide`, `AutosaveCoordinator`'s debounce and `notifySettled`, `AppSession.autosave(forPost:debounce:sleep:)`, the compare and canvas models' adoption roads, read only; `Tools/assert-tests-ran --help`; the architect skill's P-1…P-9; unit 1's record) | DONE |
| 2 | Piece 1 — the settle ends on a quiet turn; the mount and remount waits wait for their event (all three soaks) | WRITTEN, COMPILES (this commit; `** TEST BUILD SUCCEEDED **` ≈05:45 in `DerivedData/vx1260-u2`, no warning in the file) — hosted behaviour PENDING the window |
| 3 | Piece 2 — the losing order as a pin (the settle's end-of-turn hook) | WRITTEN, COMPILES (this commit) — its green on the new settle and its red on the reverted one PENDING the window |
| 4 | Piece 3 — the deferral's own pin (the debounce's own flush) | WRITTEN, COMPILES (this commit) — PENDING the window |
| 5 | The probe (contention legs + the explicit-draw measurement), ignored scratchpad | BUILT into `DerivedData/vx1260-u2` (`** TEST BUILD SUCCEEDED **` 05:47; its suite names and the two pins' names in the built `VariorumTests` binary) |
| 6 | The products: new (`DerivedData/vx1260-u2`) and the behavioural revert (`DerivedData/vx1260-u2-old`) | DONE — NEW at `6029d96c3` + the probe (05:47); OLD at `6029d96c3` + the revert + the probe (05:51), the revert restored, `git diff` empty |
| 7 | The WINDOW PLAN, then READY | DONE (this commit) — below |
| 8 | The window, read | DONE (this commit) — WINDOW, READ below: O1's red-on-old exactly as predicted; O2 reproduced the gate's red under contention (1 of 12) and N2 held 12 of 12; N3 10 of 10; BUT both new pins failed on a setup defect in every NEW launch (one issue each, the unset random-number dependency) |
| 9 | The pins' staging fixed (FOR THE ORCHESTRATOR 6, approved): `withADeferredMint` sets the soak's seeded `withRandomNumberGenerator` | DONE in the tree (this commit) — built and run PENDING |
| 10 | The products rebuilt: the fixed tree WITHOUT the probe into `DerivedData/vx1260-u2` (the final products); the fixed tree with the settle revert into `DerivedData/vx1260-u2-old` | NEW DONE — `87561213c`, `** TEST BUILD SUCCEEDED **` 06:08, no warning in the file; in the built `VariorumTests` binary 0 probe strings and 0 `ZZVX1262` symbols (`strings`, `nm`), both pins and the new settle's failure text present. OLD DONE — `87561213c` + the settle revert, 06:10, no probe; the revert restored, `git diff` empty |
| 11 | The follow-up WINDOW PLAN, then READY | DONE (this commit) — below |
| 12 | The follow-up window, read; then `-old` deleted, the final SHA here, `git status --porcelain` empty | DONE (this commit) — FOLLOW-UP WINDOW, READ below: as predicted in every leg; `DerivedData/vx1260-u2-old` deleted 06:15; final code `87561213c`, products `DerivedData/vx1260-u2` |

## PIECE 1 — THE SETTLE'S RULE (green in the windows: the three soaks ×6 launches across both)

**The rule.** A turn is what it was: the draw (`layoutSubtreeIfNeeded` · `layoutIfNeeded` · `displayIfNeeded`) followed by its awaits (a 30-ms run-loop pump · `Task.yield` · a 15-ms sleep). The settle takes a READING of the model before each turn's draw and again after its awaits, and returns only after a turn across which the reading did not move — at least three turns in all (today's three stand, so nothing settles less). An adoption that lands inside a turn's awaits, after that turn's draw, makes that turn non-quiet, so another turn runs: its draw follows the adoption, and so does the check. It does NOT wait for the autosave to be clean and does not flush (A-1260-6): at seed 21's step 13 the reading does not move while the mint is deferred, so the settle ends after three turns exactly as before and the soak goes on pressing doors with typing pending. A reading still moving at a 10-s wall-clock bound fails by name — "[seed … step …] the projection was still moving after 10 s (N turns)" — apart from the invariants, which still run. There is no await between the settle's return and the synchronous check; a comment at each of the three call sites says so (the canvas check's board reads run before its first await).

**What each soak compares** — what its check reads off its model: the Takes soak `(projection, authority)` of the `TakesViewModel`; the compare soak `(projection, authority)` of the `CompareViewModel` (`CompareProjection` holds both posts' faces); the canvas soak `(projection, authority)` of the `CanvasViewModel`. The authority is in the reading beside the projection because invariant 2 (every read pane mirrors the authority's text) reads it, and an adoption moves it (`authority.settle` clears landed buffers). The canvas's `realizedCards` is deliberately NOT in it: it is moved by the board's own culling of what is on screen, not by an adoption, and including view-fed state would let a draw keep a turn from ever being quiet.

**The mount waits:** the three soaks' mounts and remounts (`for _ in 0..<40|60 where …` loops of one turn, silent on expiry) are now waits for the event under the 10-s bound — the first projection (Takes), both posts' faces (compare), all 100 cards (canvas) — each failing by name (`#require`). The compare mount now requires both posts, the loop's own condition (the old expectation checked only the anchor's slots); the remounts had no expectation at all before.

**One helper extracted, verbatim in its message:** invariant 5 moved into `expectStripsDrawTheirFans` (its doc says the count is what the board last DREW and the fan what the model holds now) so the two new pins run the very lines the soak runs. Its message text is unchanged.

## PIECE 2 — THE LOSING ORDER AS A PIN (`anAdoptionAtTheEndOfASettleTurnIsDrawnBeforeTheCheck`)

**Staging (`withADeferredMint`, shared with piece 3):** three blocks — m1 with four takes, m2 plain, m3 with two; the post's autosave coordinator minted FIRST through `AppSession.autosave(forPost:sleep:)` with the pin's debounce sleep (the model's own acquisition then returns that coordinator); the board mounted (an event wait); the margin grid set (an event wait for the style to reach the model through the observation — it is written to the store and arrives by delivery, so a turn count could read before it); m1 opened and an event wait for its strip to draw four minis; the ring put on m3's first take; typing recorded there (premise: dirty); a blank take minted on m1 with no flush (premise: minted). Each premise is a `#require` that fails by name.

**The pin (by construction, H-2):** the debounce sleep throws at once, so the coordinator's own flush never runs — nothing can adopt the mint during the pin. After a settle, the stored projection is read synchronously and handed to `model.deliver` while the typing is pending; premises: still dirty; the model holds 4 for m1 and the store 5 (the delivery was DEFERRED — handed over and not adopted); the board draws the model's 4. Then the settle runs with `endOfTurn` adopting that stored projection at the end of the third turn's awaits (turn index 2 — the old settle's last turn, after which it returned straight into the check). Premise read at that moment: the model still held 4. After the settle, with no await: the board draws the stored 5 (plain) and invariant 5 holds (the shared helper).

**Predicted:** NEW settle GREEN — the forced adoption makes turn 2 non-quiet, turn 3 draws five. OLD (the fixed loop, hook kept) RED with two issues: "the board draws the stored fan of 5 — it drew 4" and "[an adoption at the end of the third turn] block 0001 strips 4 cards for a fan of 5" (m1's id ends 0001 under the incrementing ids, as in the soak — a READING until it runs). PENDING the window.

## PIECE 3 — THE DEFERRAL'S OWN PIN (`aMintBehindPendingTypingIsAdoptedWhenTheTypingLandsAndDrawn`)

The same staging with a `DebounceGate` as the debounce sleep: the coordinator's own scheduled flush waits on the gate until the test opens it. After a settle, plain claims: still dirty; the model holds 4 and the store 5; the board draws the model's 4 — the deferral holds while the autosave is dirty. Then the gate opens: the debounce's own task runs `flushNow` → `notifySettled` → the model's `applyPendingIfClean` → a fresh read → `adopt`. An event wait under the 10-s bound for the model's fan to equal the store's, failing by name with both counts and the dirty flag; then plain: the autosave clean and m3's take holds the typed words in the store; then one more settle, and the board draws five and invariant 5 holds.

**Why the gate and not the real 500 ms (FOR THE ORCHESTRATOR 1):** with the real clock the claim "the deferral holds, checked after a settle" is true only while the staging and that settle finish inside 500 ms of the keystroke — in a host whose turns run slow it would red by timing, the class this run removes. The gate keeps every hop of the road natural (the observation's delivery, the policy's deferral, the debounce's own task, the settle notification, the fresh read, the adoption, the draw) and takes only WHEN the debounce fires out of the clock's hands. The real clock's own debounce still runs in the soak (seed 21's steps 12–15).

**H-4 — what carries what from now on:** this pin carries "a door pressed while typing is pending is adopted late and drawn" (the deferral and its late adoption, deterministically, every run). Piece 2 carries "an adoption landing in a turn's awaits after its draw is drawn before the check". The soak keeps everything it pinned: its invariants, its message texts, its three turns at minimum; the waits it changed wait for their events and now fail by name where they were silent.

## WINDOW PLAN (every leg RUNS prebuilt products: `test-without-building -xctestrun`, no build, no source or scheme edit inside the window)

1. **The products.** Code `6029d96c3` (every later commit is `notes/` only — check `git diff --stat 6029d96c3 HEAD -- ':!notes'`, expected empty) plus the ignored probe `App/Variorum/VariorumTests/scratchpad/ZZVX1262SoakProbeTests.swift` (sha256 `2249a81c…c1be6a`):
   - **NEW** — `App/Variorum/DerivedData/vx1260-u2`, `** TEST BUILD SUCCEEDED **` 05:47.
   - **OLD** — `App/Variorum/DerivedData/vx1260-u2-old`, the same tree with the settle's body reverted to the fixed three-turn loop (hook kept), `** TEST BUILD SUCCEEDED **` 05:51, the revert restored after.
   Run description in each: `Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun` (the scheme's tests serial).
2. **Preconditions at the GO:** zero Variorum instances by path (`pgrep -lx Variorum`, `pgrep -lf "MacOS/Variorum$"`, the installed app's folder written bracketed); `git status --porcelain` empty; the code unchanged since the build; `uptime` and any other `xcodebuild`/`swift-build`/`swift-frontend` recorded; the `Variorum-*.ips` count; Problem Reporter not up.
3. **The command, each leg** (from `App/Variorum/`, started in its own session with perl `POSIX::setsid`, polled in calls under three minutes; a run at 0 % CPU for three minutes is `sample`d and only my own PID stopped): a leg script in my session scratchpad does exactly `env TEST_RUNNER_<knob>… xcodebuild test-without-building -xctestrun DerivedData/vx1260-<products>/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun -destination 'platform=macOS' -resultBundlePath <fresh>.xcresult -only-testing:VariorumTests/<Type>` into a log, then `../../Tools/assert-tests-ran <bundle> <log> --expect-at-least <n>`, with `uptime`, the instances by path, the `.ips` count and Problem Reporter before and after.
4. **The legs, in this order, each with its prediction named before it runs:**

| Leg | Products · TYPE · knobs | `--expect-at-least` | Predicted | Minutes |
|---|---|---|---|---|
| N1a | NEW · `TakesBoardSoakTests` · none | 8 | "Test run with 8 tests in 1 suite passed after … seconds." — no issue (the six soaks and both pins green); no "premise:", "still moving", "had not arrived" line; `assert-tests-ran` GREEN, executed 8 | ≈ 1–1.5 |
| O1 | OLD · `TakesBoardSoakTests` · none | 8 | "Test run with 8 tests in 1 suite failed after … with 2 issues." — both in `anAdoptionAtTheEndOfASettleTurnIsDrawnBeforeTheCheck()`: "the board draws the stored fan of 5 — it drew 4" and "[an adoption at the end of the third turn] block 0001 strips 4 cards for a fan of 5"; its premises hold (no "premise:" line); the other seven pass (the deferral pin green on old too — it is not the red-on-old pin); `assert-tests-ran` RED on purpose (executed 8, failed 1) | ≈ 1–1.5 |
| O2 | OLD · `ZZVX1262RealSoakTests` · `VX1262_REPS=6 VX1262_LOADS=8,12` (seed 21 only, the probe's default) | 1 | "Test run with 1 test in 1 suite passed … (with K known issues)" — every soak red is captured as an intermittent known issue, so the reading is `grep -a 'VX1262\[' <log>`. Predicted, NOT assured: some of the 12 reps RED at seed 21 step 14 or 15, "block 0001 strips 4 cards for a fan of 5". If none reds, that is recorded plainly: piece 2's revert is then the red-on-old and this leg a reading | ≈ 3–6 |
| N2 | NEW · same | 1 | Every rep GREEN; both `SUMMARY` lines `red-cases=0 strip-reds=0`; no "still moving" | ≈ 3–6 |
| N1b, N1c | NEW · `TakesBoardSoakTests` · none | 8 | As N1a, each | ≈ 2–3 |
| N3 | NEW · `ZZVX1262DrawTests` · `VX1262_DRAW_REPS=10` | 1 | The measurement (no design rests on it): per rep `r0.noDraw` predicted 4 (VX-1233's r0 read 4 for 5, 12 of 12); `r1.explicitDraw` — NOT PREDICTED, the reading itself (one explicit forced layout + display, no await); `r2.yield` / `r3.sleep15` predicted 5 (VX-1233: drawn by the next yield in 9 of 12, one sleep later in 3); the `DRAW SUMMARY` counts how many reps the explicit draw alone drew | ≈ 1 |

5. **Minutes, honestly:** ≈ 12–20 in all (the contention legs are the unknown — the VX-1233 contention legs were planned, never run). Checks between legs ≈ 1–2.
6. **QUIET:** preferred for O2 and N2 (their reds and timings are the reading); not required — the contention is held inside the test process, and every leg logs `uptime` and what else ran.
7. **At the end:** zero instances by path; `git status --porcelain` empty; the new `.ips` count; Problem Reporter not up; `Tools/stage release --who vx-1260`; the result line quoting each leg's own line and naming every failing test.
8. **After the window (no stage):** the probe's source kept as text (`notes/plans/vx-1260/probes/ZZVX1262SoakProbeTests.swift.txt`), the probe deleted, `DerivedData/vx1260-u2-old` deleted, one last `build-for-testing` into `DerivedData/vx1260-u2` at the final SHA, its SHA here, `git status --porcelain` empty.

## FOR THE ORCHESTRATOR (open choices this unit made; each is yours to overrule)

1. **Piece 3 holds the debounce on a gate** instead of the real 500 ms clock — the reason is under PIECE 3. Every hop of the road stays natural; only the moment the debounce fires is the test's.
2. **The settle's reading is `(projection, authority)`**, one step beyond the brief's "the model's projection": invariant 2 reads the authority, and an adoption moves it. The canvas's on-screen culling is deliberately left out (PIECE 1).
3. **Piece 2 hands the stored projection to `model.deliver` itself** before the forced moment, so "the delivery is deferred" is a fact the pin made (a delivery offered and not adopted), not an absence inferred from the counts. The natural delivery arrives too and is deferred the same way.
4. **The contention legs run seed 21 only by default** (`TEST_RUNNER_VX1262_SEEDS=7,21` runs the real test's order and doubles the time).
5. **The mounts now stop the test (`#require`)** when the first projection never arrives, where the Takes soak used to expect and run on against an empty board.

(Choices 1–5 were accepted as built in the GO.)

6. **THE WINDOW'S SURPRISE — a setup defect of mine, the fix proposed and NOT written (the GO's rule: do not adjust a test inside a surprise; return with it).** `withADeferredMint`'s `withDependencies` leaves `withRandomNumberGenerator` unset, so every mint's fractional-index jitter (`VariorumCore/FractionalIndex.swift:46`) records "has no test implementation" once per test: both pins fail on that one issue in every run, on every tree, with all their own expectations holding (WINDOW, READ). **The proposed fix, one line**, beside `$0.date` in `withADeferredMint` — the soak's own setting: `$0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 21))`. It changes what the staging hands the store (seeded jitter instead of the system generator the unimplemented dependency falls back to), nothing any pin checks.
   **The follow-up this needs (my proposal):** apply the line, commit, build the fixed tree WITHOUT the probe into `DerivedData/vx1260-u2` (those become the final products), and the fixed tree with the same settle revert into `DerivedData/vx1260-u2-old`; then ONE short window — `TakesBoardSoakTests` ×3 fresh launches on NEW (predicted "Test run with 5 tests in 1 suite passed", no issue; `--expect-at-least 5`; ≈ 40 s a launch) and once on OLD (predicted "… failed … with 2 issues", exactly O1's two lines without the dependency report). ≈ 3–4 minutes, QUIET not needed. The contention legs and the draw measurement need no re-run: the fix touches only the pins' staging, not the settle or the soak. Then the probe and `-old` are deleted and the final SHA recorded.
7. **My window plan miscounted the suite** (8 for 5 — the bundle counts a parameterized test once). The legs after N1a used `--expect-at-least 5`; the follow-up's numbers above are the corrected ones.

## WINDOW, READ (claim `vx-1260`, 05:54:38 → 06:02:00 on 2026-12-06; the coordinator's GO for 25 minutes; effectively quiet)

**Machine (MEASURED):** the coordinator's pre-checks at 05:54 read Ambient off, zero instances, zero simulators, no Problem Reporter, load 2.7, the one other open effort doing docs only. Mine at 05:54:42: zero instances by path, `git status --porcelain` empty, `git diff --stat 6029d96c3 HEAD -- ':!notes'` empty, zero `Variorum-*.ips`, no Problem Reporter, no other `xcodebuild`/`swift-build`/`swift-frontend`, load 2.69 / 5.50 / 5.33, the probe's sha256 `2249a81c…` as built. After every leg: zero instances by path, zero new `.ips`, no Problem Reporter. At the release: the same, the tree clean.

| Leg | Products · TYPE · knobs | Start → end (load at each) | The run's own line | `assert-tests-ran` |
|---|---|---|---|---|
| N1a | NEW · `TakesBoardSoakTests` | 05:54:46 (2.56) → 05:55:29 (2.39) | "Test run with 5 tests in 1 suite failed after 24.621 seconds with 2 issues." | ZERO (2) — executed 5 (passed 3, failed 2); the ZERO is my plan's `--expect-at-least 8`, a miscount (below) |
| O1 | OLD · `TakesBoardSoakTests` | 05:56:00 (2.35) → 05:56:41 (2.39) | "Test run with 5 tests in 1 suite failed after 23.791 seconds with 4 issues." | RED (1) — executed 5 (passed 3, failed 2); RED on purpose |
| O2 | OLD · `ZZVX1262RealSoakTests` · `VX1262_REPS=6 VX1262_LOADS=8,12` | 05:56:50 (2.55) → 05:58:16 (2.85) | "Test run with 1 test in 1 suite passed after 74.782 seconds with 1 known issue." | GREEN (0) — executed 1 (expected failures 1) |
| N2 | NEW · same | 05:58:28 (3.10) → 05:59:58 (2.10) | "Test run with 1 test in 1 suite passed after 76.100 seconds." | GREEN (0) — executed 1 (passed 1) |
| N1b | NEW · `TakesBoardSoakTests` | 06:00:04 (2.01) → 06:00:41 (1.94) | "Test run with 5 tests in 1 suite failed after 24.876 seconds with 2 issues." | RED (1) — executed 5 (passed 3, failed 2) |
| N1c | NEW · `TakesBoardSoakTests` | 06:00:41 (1.94) → 06:01:16 (1.69) | "Test run with 5 tests in 1 suite failed after 24.545 seconds with 2 issues." | RED (1) — executed 5 (passed 3, failed 2) |
| N3 | NEW · `ZZVX1262DrawTests` · `VX1262_DRAW_REPS=10` | 06:01:28 (1.90) → 06:01:52 (1.91) | "Test run with 1 test in 1 suite failed after 7.414 seconds with 1 issue." | RED (1) — executed 1 (failed 1) |

**The surprise — NOT as predicted (MEASURED, every NEW launch):** `anAdoptionAtTheEndOfASettleTurnIsDrawnBeforeTheCheck()` and `aMintBehindPendingTypingIsAdoptedWhenTheTypingLandsAndDrawn()` each FAILED with exactly ONE issue: "Issue recorded" at `WithRandomNumberGenerator.swift:59:15` — "↳ @Dependency(\.withRandomNumberGenerator) has no test implementation, but was accessed from a test context: Location: VariorumCore/FractionalIndex.swift:46". The fractional-index jitter reads that dependency on every mint (`newBlock`, `branchVariant`, `newBlankVariant`), and the pins' staging `withADeferredMint` sets `database`, `uuid` and `date` but not `withRandomNumberGenerator`, which the soak sets. In N1a, N1b and N1c no other issue line appears (counted: zero issue lines not at `WithRandomNumberGenerator`): no premise, no claim and no invariant of either pin failed. So on the NEW settle, three launches, both pins' own expectations held — the forced adoption at the end of turn 2 was drawn before the check, and the deferred mint was adopted at the debounce's own flush and drawn — but neither pin PASSED, and the suite is not green on this tree. The probe's copy of the staging has the same omission (N3's one issue is the same report).

**The count was my miscount, not a missing verdict:** the result bundle counts a parameterized test once (the three soaks run two cases each), so the suite holds 5 tests — 3 soaks + 2 pins — not 8. N1a's ZERO verdict is that alone (`executed 5 … from the result bundle`, every test of the suite ran); the later suite legs used `--expect-at-least 5`.

**The three soaks on the NEW settle (MEASURED, three launches):** green every time — the Takes soak (both seeds) 9.654 / 9.791 / 9.571 s, the compare soak 7.386 / 7.408 / 7.353 s, the canvas soak 5.770 / 5.851 / 5.778 s; no "still moving" and no "had not arrived" line anywhere. On the OLD settle (O1): 9.211, 7.176, 5.705 s. The quiet-turn rule costs about 0.4 s on the Takes soak's two seeds and nothing measurable on the other two (one launch against three — a READING).

**O1 — the red-on-old, AS PREDICTED (MEASURED):** `anAdoptionAtTheEndOfASettleTurnIsDrawnBeforeTheCheck()` "failed after 0.801 seconds with 3 issues": the dependency report, then "Expectation failed: drawnAfter == storedCount ↳ the board draws the stored fan of 5 — it drew 4" (`TakesBoardSoakTests.swift:659`) and "Expectation failed: count == fanCount ↳ [an adoption at the end of the third turn] block 0001 strips 4 cards for a fan of 5" (`:236`, the shared invariant-5 helper) — the two predicted lines word for word, m1's id ending 0001 as read. No premise line: the deferral held to the forced moment (the model held 4). `aMintBehindPendingTypingIsAdoptedWhenTheTypingLandsAndDrawn()` failed only by the dependency report (its claims held on old too, as predicted — it is not the red-on-old pin). The three soaks passed.

**O2 and N2 — the real soak (seed 21) under contention held inside the test process (MEASURED, each rep's own `VX1262[` line):**

| Load (ms held of every 16) | Rep | OLD settle (O2) | NEW settle (N2) |
|---|---|---|---|
| 8 | 0 | GREEN 6127.7 ms | GREEN 6350.5 ms |
| 8 | 1 | **RED 6004.0 ms — "[seed 21 step 14 expand] block 0001 strips 4 cards for a fan of 5"** | GREEN 6140.0 ms |
| 8 | 2 | GREEN 5966.9 ms | GREEN 6182.7 ms |
| 8 | 3 | GREEN 6117.5 ms | GREEN 6191.3 ms |
| 8 | 4 | GREEN 5998.9 ms | GREEN 6233.5 ms |
| 8 | 5 | GREEN 6008.1 ms | GREEN 6249.3 ms |
| 12 | 0 | GREEN 6371.4 ms | GREEN 6454.7 ms |
| 12 | 1 | GREEN 6440.1 ms | GREEN 6409.2 ms |
| 12 | 2 | GREEN 6429.0 ms | GREEN 6462.2 ms |
| 12 | 3 | GREEN 6401.8 ms | GREEN 6438.7 ms |
| 12 | 4 | GREEN 6454.5 ms | GREEN 6503.7 ms |
| 12 | 5 | GREEN 6457.8 ms | GREEN 6480.9 ms |
| | **Summary** | load 8: `red-cases=1 strip-reds=1`; load 12: `0 0` | load 8: `0 0`; load 12: `0 0` |

**What O2/N2 show (MEASURED, 12 reps each):** on the old settle, in-process contention reproduced the gate's own red — seed 21, step 14, the exact text the VX-282 and phase 18k gates recorded — once in twelve, inside a single host and with no machine-wide load; on the new settle, none in twelve. One red in twelve cannot carry a rate, and zero in twelve cannot prove the red gone; that is what piece 2 is for, and O1 is its red-on-old. The new settle cost ≈ 2 % per rep at load 8 and ≈ 0.5 % at load 12.

**N3 — the explicit draw, measured once (MEASURED, 10 reps, one host):** in every rep the forced adoption read `r0.noDraw=4` (the board undrawn, as VX-1233's r0 read), and ONE explicit forced draw with no await — `layoutSubtreeIfNeeded` · `layoutIfNeeded` · `displayIfNeeded` — drew the fifth card: `r1.explicitDraw=5` at +25.9 to +33.3 ms after the adoption (the draw itself), then 5 at the yield, the 15-ms sleep and the 30-ms pump. `DRAW SUMMARY reps=10 drawn-by-the-explicit-draw=10`. `appActive=false` throughout. So in this host the adoption's update is drawn by the next forced draw — the quiet-turn rule's "another turn" is enough, and (a READING) a settle whose last act before the check were a forced draw would also have closed this race; the rule stands as ruled either way.

**Why the window's readings stand as measured, the dependency issue beside them (TRACED, swift-dependencies 1.14.1 as checked out in the build, `Sources/Dependencies/DependencyKey.swift` and `DependencyValues/WithRandomNumberGenerator.swift`):** the key defines only `liveValue = WithRandomNumberGenerator(SystemRandomNumberGenerator())`; the library's default `testValue` runs `reportIssue("… has no test implementation …")` under `#if DEBUG` and then `return Self.previewValue`, whose default is `Self.liveValue`. So with the dependency unset, `FractionalIndex.between` (`:46`) drew its jitter digits from the SYSTEM generator instead of a seeded one — every key still minted strictly between its neighbours, only the jitter unseeded — and the issue was a report beside the run, not a change to what the board, the model or the store did. N3's ten reps, O1's two red lines and the pins' held expectations in N1a–c were measured under that issue and stand as measured; O2 and N2 ran the real soak, which sets the dependency itself, so no issue touched them.

**Is any other dependency unset the same way? (MEASURED and grepped):** the three soaks' `withDependencies` set exactly four — `database`, `uuid`, `date`, `withRandomNumberGenerator`; `withADeferredMint` set the first three. Across all seven legs' logs every "has no test implementation" report (9, one per pin per launch and N3's one) names `withRandomNumberGenerator` at `VariorumCore/FractionalIndex.swift:46` and nothing else — the library reports every unset dependency it is asked for, so no other one is reached on the pins' road.

## THE GATE'S SEAM (the coordinator's owed check — no product file changed to make it)

`DebounceGate.sleep` (and piece 2's `{ _ in throw CancellationError() }`) reach the autosave through ONE existing seam: `AppSession.autosave(forPost:debounce:sleep:)`'s `sleep` parameter (`App/Variorum/Shared/AppSession.swift`, the `sleep: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) }` default), which hands it to `AutosaveCoordinator.init(runner:debounce:sleep:)` ("Injectable for deterministic tests (the default is the real clock)", `App/Variorum/Shared/AutosaveCoordinator.swift`). The session mints a post's coordinator on its FIRST acquisition and returns that same coordinator to every later one, so the pins acquire it first, before the `TakesViewModel`, whose `init` then receives the gated coordinator; the coordinator's own `schedule()` task calls the injected sleep and then `flushNow()`. The same seam with the same throwing sleep is already used by `SyncBeforeRoundTests` and `MCPHerEditorDoorTests`. Proof nothing in the product moved (MEASURED): `git diff --stat d797d42ff HEAD -- App/Variorum/Variorum App/Variorum/Shared Sources Package.swift App/Variorum/Variorum.xcodeproj` is EMPTY; this unit's whole diff is `TakesBoardSoakTests.swift` and this record (and the probe's text).

## FOLLOW-UP WINDOW PLAN (the fix approved; every leg RUNS prebuilt products: `test-without-building -xctestrun`, no build, no source or scheme edit inside the window)

1. **The products.** Code `87561213c` (the fix; every later commit is `notes/` only — check `git diff --stat 87561213c HEAD -- ':!notes'`, expected empty). No probe in either set.
   - **NEW (the final products)** — `App/Variorum/DerivedData/vx1260-u2`, `** TEST BUILD SUCCEEDED **` 06:08; zero `VX1262` strings and zero `ZZVX1262` symbols in the built `VariorumTests`.
   - **OLD** — `App/Variorum/DerivedData/vx1260-u2-old`, the same tree with the settle's body reverted to the fixed three-turn loop (hook kept), 06:10, restored after.
2. **Preconditions at the GO:** as before — zero instances by path, `git status --porcelain` empty, the code unchanged since the build, `uptime`, other builds, the `.ips` count, Problem Reporter.
3. **The command, each leg:** the same leg script as the first window (from `App/Variorum/`, its own session, polled): `xcodebuild test-without-building -xctestrun DerivedData/vx1260-<products>/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun -destination 'platform=macOS' -resultBundlePath <fresh>.xcresult -only-testing:VariorumTests/TakesBoardSoakTests`, then `../../Tools/assert-tests-ran <bundle> <log> --expect-at-least 5` (the suite holds 5 tests — the bundle counts each parameterized soak once), with `uptime`, instances by path, the `.ips` count and Problem Reporter before and after.
4. **The legs, in this order:**

| Leg | Products · TYPE | `--expect-at-least` | Predicted | Minutes |
|---|---|---|---|---|
| F1a | NEW · `TakesBoardSoakTests` | 5 | "Test run with 5 tests in 1 suite passed after ≈ 25 seconds." — no issue at all (no "has no test implementation", no "premise:", no "still moving", no "had not arrived"); `assert-tests-ran` GREEN, executed 5 (passed 5) | ≈ 0.75 |
| FO | OLD · `TakesBoardSoakTests` | 5 | "Test run with 5 tests in 1 suite failed after ≈ 24 seconds with 2 issues." — both in `anAdoptionAtTheEndOfASettleTurnIsDrawnBeforeTheCheck()`, exactly O1's two lines and nothing else: "the board draws the stored fan of 5 — it drew 4" and "[an adoption at the end of the third turn] block 0001 strips 4 cards for a fan of 5"; the other four tests pass (the deferral pin green on old, as before); `assert-tests-ran` RED on purpose, executed 5 (passed 4, failed 1) | ≈ 0.75 |
| F1b, F1c | NEW · `TakesBoardSoakTests` | 5 | As F1a, each | ≈ 1.5 |

5. **Minutes, honestly:** ≈ 3–4 in all, checks included. **QUIET:** not needed.
6. **At the end:** zero instances by path; `git status --porcelain` empty; the new `.ips` count; Problem Reporter not up; `Tools/stage release --who vx-1260`; the result line quoting each leg's own line.
7. **After the window (no stage):** `DerivedData/vx1260-u2-old` deleted; the final SHA (`87561213c` for the code, the products in `DerivedData/vx1260-u2`) recorded here; `git status --porcelain` empty; the unit's full report.

## FOLLOW-UP WINDOW, READ (claim `vx-1260`, 06:12:36 → 06:15:20 on 2026-12-06; the coordinator's GO for 6 minutes)

**Machine (MEASURED):** the coordinator's pre-checks at 06:12 read Ambient off, zero instances, zero simulators, no Problem Reporter, load 3.8. Mine at 06:12:36: zero instances by path, `git status --porcelain` empty, `git diff --stat 87561213c HEAD -- ':!notes'` empty, zero `Variorum-*.ips`, no Problem Reporter, no other build. After every leg and at the release: zero instances by path, zero new `.ips` (still 0), no Problem Reporter, the tree clean.

| Leg | Products | Start → end (load at each) | The run's own line | `assert-tests-ran` |
|---|---|---|---|---|
| F1a | NEW | 06:12:41 (3.54) → 06:13:24 (3.74) | "Test run with 5 tests in 1 suite passed after 24.515 seconds." | GREEN (0) — executed 5 (passed 5) |
| FO | OLD | 06:13:25 (3.74) → 06:14:05 (3.47) | "Test run with 5 tests in 1 suite failed after 24.520 seconds with 2 issues." | RED (1) on purpose — executed 5 (passed 4, failed 1) |
| F1b | NEW | 06:14:05 (3.47) → 06:14:42 (4.02) | "Test run with 5 tests in 1 suite passed after 24.576 seconds." | GREEN (0) — executed 5 (passed 5) |
| F1c | NEW | 06:14:42 (4.02) → 06:15:16 (3.99) | "Test run with 5 tests in 1 suite passed after 24.938 seconds." | GREEN (0) — executed 5 (passed 5) |

**Every leg as predicted (MEASURED):**
- **F1a, F1b, F1c (the final products):** all five tests passed, no issue of any kind — no "has no test implementation", "premise:", "still moving" or "had not arrived" line. The Takes soak (both seeds) 9.608 / 9.663 / 10.069 s; the forced pin 0.882 / 0.865 / 0.850 s; the deferral pin 0.952 / 0.887 / 0.903 s; the compare soak 7.292 / 7.330 / 7.300 s; the canvas soak 5.775 / 5.828 / 5.813 s.
- **FO — the red-on-old, exactly O1's two lines and nothing else:** `anAdoptionAtTheEndOfASettleTurnIsDrawnBeforeTheCheck()` "failed after 0.802 seconds with 2 issues": "Expectation failed: drawnAfter == storedCount ↳ the board draws the stored fan of 5 — it drew 4" (`TakesBoardSoakTests.swift:660`) and "Expectation failed: count == fanCount ↳ [an adoption at the end of the third turn] block 0001 strips 4 cards for a fan of 5" (`:236`); no dependency report, no premise line. The other four tests passed, the deferral pin among them (it is not the red-on-old pin).

**What the unit's evidence now stands on (MEASURED):** the forced pin GREEN on the new settle in three fresh launches and RED on the fixed three-turn loop with the gates' own message (FO; O1 before the fix, the same two lines); the real soak's seed 21 red once in twelve under in-process contention on the old settle at step 14 with the gates' text, never in twelve on the new (O2/N2); the deferral pin green in three fresh launches; the three soaks green in every launch of both windows (six on the new settle, two on the old); one explicit draw draws an adopted card in ten of ten (N3).

## THE FINAL TREE

Code at `87561213c` — the settle, the waits, the two pins, and the pins' staging setting the soak's seeded random-number generator; every later commit is `notes/` only. Products: `App/Variorum/DerivedData/vx1260-u2`, `build-for-testing` at `87561213c`, `** TEST BUILD SUCCEEDED **` 06:08 — the products the orchestrator's whole-target run uses; in the built `VariorumTests` binary zero probe strings and zero `ZZVX1262` symbols (`strings`, `nm`), both pins present. The probe is deleted (its source kept: `notes/plans/vx-1260/probes/ZZVX1262SoakProbeTests.swift.txt`); the ignored scratchpad folder is removed; `DerivedData/vx1260-u2-old` deleted at 06:15; `git status --porcelain` empty. The only tracked code file this unit changed: `App/Variorum/VariorumTests/TakesBoardSoakTests.swift`. Whole-Mac expectation: the suite reads 5 tests, and this unit adds no known issue.

## WHAT THIS UNIT DID NOT VERIFY

- The pins and the soaks inside a whole-target run (the orchestrator's run on `DerivedData/vx1260-u2`, A-1260-3).
- Any run in an ACTIVE host (every leg read `appActive=false` where it printed it).
- Seed 7 under contention (the contention probe ran seed 21 only, FOR THE ORCHESTRATOR 4).
- The settle's "the projection was still moving after 10 s" and the mounts' "had not arrived" failure texts: compiled, never reached in any run.
- A rate: one red in twelve on the old settle and none in twelve on the new are a reproduction and a reading, not a measured difference; the forced pin and its red-on-old are the proof.
- Why one explicit forced draw suffices in this host (N3 measured that it does, ten of ten), and whether it holds in an active host or a whole-target run.
