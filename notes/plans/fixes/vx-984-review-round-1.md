# VX-984 — ladder round 1 (opus-reviewer, cold)

The diff: `git diff 657462c9e...b4f2ae3bd` in `~/dev/variorum-vx-984` (47 files). `notes/REVIEW_PROMPT.md` run as given; the anchor is `notes/plans/fixes/vx-984-test-hygiene-flakes.md`.

**Seam check (first, as the brief asks): nothing in this diff is Fable-class.** No line under `Sources/VariorumCore/Sync/`. `App/Variorum/Shared/SyncSession.swift` changes by four whole-line `//` comments, and the comment-stripped diff against `657462c9e` is EMPTY (checked). No custody or keychain code: the one line in `Persistence/AppDatabase.swift` (`_ = SQLiteMemoryStatistics.checkedOnce`, the first statement of the private `init(_:key:)`) reads nothing of the key and touches nothing that handles it. No editor seam: `Features/Takes/TakesFindBar.swift` changes only its DEBUG find-face oracle, not `EditorTextView`, `BlockRangeIndex`, `PaneSurface` or `PaneTextAuthority`. The one "default" that moves is SQLite's library-level memory-statistics default (R-984-5, her pick). It carries no product setting, no stored value and nothing the user sees; the orchestrator may still weigh it against the "default's meaning" clause.

**Runs:** none. dec3's machine-wide QUIET was in force for this whole session and no QUIET OFF reached me, so every claim below was checked by reading code, records and build products. **One Sonnet lookup**, read-only, external facts only: whether Xcode's per-testable parallelization setting governs Swift Testing's in-process parallelism (quoted under finding 1).

---

## Findings (severity-ranked)

### 1 · [MAJOR] · `Variorum.xcscheme:29,34,46` · `Tools/assert-tests-ran:30–43` · `RunnerWidthSchemeTests.swift:4–13` · the record's W1 and A-984-19 — the Mac scheme's width cap governs nothing: the hosted Mac run has Swift Testing's in-process parallelism OFF

**What's wrong.** Unit W adopts the cap in the Mac scheme: the test action's `shouldUseLaunchSchemeArgsEnv` YES→NO and `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`. That rests on W1's premise: "Today's hosted Mac runs have it ON" (record, UNIT W RECORD, W1 "The hosted road", line 686). The run's own build products say the opposite.

**Evidence (traced).**
- The scheme's testable carries `parallelizable = "NO"` (`Variorum.xcscheme:34`), and has since `b18ce7fcd` (2026-07-06).
- Every `.xctestrun` this run built carries `InProcessParallelizationEnabled = False` for `VariorumTests`, beside the new `SWT_…=24` entry. That is `xcodebuild`'s run description for the test host. Read with `plutil` on `App/Variorum/DerivedData/{vx984-uS, vx984-u3rev, vx984-u3w, vx984-u4}/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`, and on both `nocap.xctestrun` files, which read `False` with no width entry.
- W1 itself found that the hosted bridge (`libXCTestSwiftSupport`) sets `Configuration.isParallelizationEnabled`, and that `false` makes the width 1 "which beats the variable".
- The window measured exactly that. In THE COMBINED HOSTED WINDOW, legs C1 and C2 both read "max in flight 1", with the entry and without it (record lines 1110–1111).
- The repo has a precedent: `notes/plans/fixes/vm-64-ladder-round2.md:470–476` confirmed the same mapping on the phone ("the scheme's `parallelizable = "NO"` … is written into the built xctestrun as `InProcessParallelizationEnabled = false` … that flag is what keeps this host serial").
- External, from the lookup: Jonathan Grynspan (swift-testing maintainer), answering a serial Swift Testing run under Xcode, said "Xcode's test plans have the option to globally enable or disable parallelization. You might have it disabled." (forums.swift.org/t/running-tests-serially-or-in-parallel/72935). `man xcodebuild`: "`-parallel-testing-enabled` … Overrides the per-target setting in the scheme for running tests in parallel." No gate convention passes that flag (grep of `Tools/`, `.claude/skills/`, CLAUDE.md).

So A-984-19's open question ("which road is serial") can be answered now, without the gate. Every `xcodebuild` run of this scheme, whole-target or filtered, `test` or `test-without-building`, hands the host `InProcessParallelizationEnabled = false`. Swift Testing therefore runs one case body at a time, and a cap of 24 cannot act. The 11-06 log's "331 started and not finished" (vx-926 F-U3-2) stays unexplained. The gate's multiset count (expected 1) is the confirmation, not the decider.

**What it degrades.**
- (a) The shared scheme carries a flip and a variable that change nothing on the road they were built for. `RunnerWidthSchemeTests` pins that inert setting as "The Mac app's test runs cap Swift Testing's width".
- (b) `Tools/assert-tests-ran`'s WIDTH CAP block tells every gate that whole-target Mac runs "cap Swift Testing at 24 case bodies in flight". They run 1.
- (c) The canon lines drafted for the closeout (UNIT W — FOR THE ORCHESTRATOR (6): CLAUDE.md Commands "the Mac scheme's test action carries it for `xcodebuild`", and the stage-coordinator skill's line) would put the same no-op into loaded canon.
- (d) Later hosted-flake triage would read "capped at 24" where the run is serial. Unit 4's leg C ("AT THE WIDTH CAP") and A-984-20's "Every one of the seven sightings predates the width cap" already do this. The cap never governed the hosted road, so it explains nothing about VX-701.

**Proposed fix (hers to rule, per the record's own A-984-19 rule: "a serial answer goes to her before the merge"). Bring it to her now, with the run-description reading as the evidence. Options:**
- (i) Back out the Mac half: the scheme hunk, `RunnerWidthSchemeTests`, and the Mac bullet of the WIDTH CAP block. The cap stays a core `swift test` convention, which VX-978's trace actually measured. Record that the hosted Mac road is serial by `parallelizable = "NO"`.
- (ii) Keep the scheme line as dormant, and say so in the Tools text and the pin's doc ("takes effect only if the testable is made parallelizable").
- (iii) Make the hosted road parallel. That is a large behavioural change for every hosted suite, her call, and not this run's.

Whatever she picks, correct the record's W1 premise sentence, the U4 leg-C label and A-984-20's width-cap clause, and redraft the canon lines before the closeout lands them. This is not a bug-class finding, so no red-on-old pin applies. The evidence is the build artifact and the window's own two readings.

### 2 · [MINOR] · record U3 "VX-726 (the rider)" (line 899ff) · `DebugOracleTeardownTests.swift:8` · `BookViewTests.swift:636–640` · `PoolPostsView.swift:686–689` — the sweep's "parallel suite" premise falls with finding 1, so VX-726's disposition is hygiene and not a bug fix

**What's wrong.** The VX-726 trace reverses the ticket's premise: "The ticket said no red was possible under a serial scheme; that premise is gone — the hosted run interleaves suites in one process (unit W: parallelization ON…)". It then classes arm (2) as "the harm the pin does to OTHER suites". Under finding 1 the hosted run is serial (`InProcessParallelizationEnabled = false`), so the ticket's premise holds. Another suite's Outline is not on screen while this pin runs, so the store-wide wipe harmed nothing in a real run. The drill `thePositionBarPinLeavesEveryOtherBooksRecordsStanding` is deterministic, and its red-on-old (leg A) is real as a drill. What it proves is a property of the pin, not a reachable cross-suite harm.

Several code docs this run added state the same premise:
- `DebugOracleTeardownTests`' header: "in another window, in a parallel suite's world on the same `.incrementing` ids".
- The position-bar pin's doc: "no parallel suite's (every `.incrementing` world mints the same id)".
- `PoolTuckProbe`'s doc: "pages in other windows and in parallel suites write the same unkeyed slot".
- `RuleEditorProbe`, `OwnershipBadgeProbe`, `PrivateMarkProbe`, `BookListProbe` and `TakesFindFaces`, the same way ("ids the `.incrementing` generator repeats across suites").

**Evidence.** Finding 1's run-description reading and the window's C1/C2. The VX-945 fixes themselves still hold. Two windows in one test, a second mount in one scope (`BlockHistoryHostTests`' Blocks → face → Blocks) and a late `onDisappear` spilling past its own test all stay reachable serially, and each pin's red-on-old is genuine. I traced `BookListProbe`, the workbench, `RuleEditorProbe`, `PoolTuckProbe`, `TakesFindFaces`, the four value-compare probes and `TourOracle` against the pre-diff bodies, and each reds there.

**Proposed fix.** Dispose VX-726 as hygiene, as its ticket expected, with the drill kept as the regression pin. Reword the "parallel suite" clauses to the twins a serial host can actually produce (another window, a second mount, a late teardown), or to the conditional form ("if the hosted run is ever parallel…"), in step with her finding-1 ruling. Comment-only.

### 3 · [MINOR] · `Tests/VariorumCoreTests/PerfBenchmarkTests.swift:12–17` (with `Support/P1Sampler.swift:33–48`) — the suite doc still states the old assertion, and the run-log line prints a threshold no clause compares against

**What's wrong.** The suite doc opens: "the large-corpus median must stay `≤ max(small × factor, budget)`". The decision is now `pairedRatio ≤ factor || largeMedian ≤ budget` (`P1Measurement.verdict`, `let passes = …`). The appended sentence "the ratio is read on the pairs" qualifies the opening sentence but does not unsay it. The printed line likewise still says "bound by RATIO ×3.0 at X ms", with X = `max(smallMedian × 3, budget)`. Since the change, no clause compares anything against X.

**Mechanism.** Take small median 0.5 ms, large median 1.8 ms, pairs ×2.9. The verdict PASSES (the paired clause). The doc's stated condition (1.8 ≤ max(1.5, 1.0)) fails, and the line reads "big: 1.800ms … bound by RATIO ×3.0 at 1.500ms" beside a green pin. Medians and pairs do diverge in practice: the record's owed-1 has autosave's medians at 0.42× while its pairs read ×1.00, and whole-1 has timeline at 1.66× by medians against ×2.02 paired.

**Proposed fix.** Comments only. State the decision as built in the suite doc ("the large probe must stay within `factor` of the small one, read as the median of interleaved pairs' ratios, or under the absolute budget"). In `verdict`'s doc, say the line's "bound by … at …" is the medians' larger allowance, printed for comparability with older runs, and not the deciding threshold. The line's format stays as the brief required.

### 4 · [NIT] · `Sources/VariorumCore/Persistence/SQLiteMemoryStatistics.swift:31–35` — "never a gate … every open proceeds" is false in DEBUG

The doc says the check "is a report and never a gate: a failed call leaves the statistics on and every open proceeds". In a DEBUG process the next statement, `assertionFailure(problem)`, traps at the first `AppDatabase`. R-S2 recorded exactly that: signal 5, "SQLiteMemoryStatistics.swift:39: Fatal error". The doc's last sentence names the assertion, so the two sentences contradict each other within a few lines. Proposed: "In optimized builds it is a report and never a gate … in DEBUG the assertion stops the process at the first store, the standing guard that …". Comment-only.

### 5 · [NIT] · `App/Variorum/Variorum/Features/Readings/RuleEditor.swift` (`RuleEditorProbe.release(owner:)`) — two of its three calls are dead, and the per-row tokens depart from the ownership type's documented rule

The sheet's teardown calls `release(owner: oracleOwner)`. That runs `settingsStore.release`, `rowStore.release` and `adderStore.release` with the SHEET's token. Rows and add doors never publish under that token: each publishes under its own modifier `@State owner` (`RuleEditorRowRecord`, `RuleEditorAdderRecord`). So `keysByOwner[sheet]` holds only the settings key, and the other two calls return at their guard every time.

`Core/Views/DebugOracleOwnership.swift`'s header (WHO THE OWNER IS) says row and probe-modifier writes take the SURFACE's token by environment, "so a row's registration lives exactly as long as the surface that drew it". The run's per-row tokens instead live as long as each row's own `onDisappear`. Other places do the same: Pool cards, `BookListProbe.appeared`, the find markers, the private and ownership marks. `BookListProbe`'s other stores already use the List's environment token, so one probe now mixes both. The old `forget(readingID)` also swept rows at sheet teardown.

This is harmless while rows reliably get `onDisappear` (leg B green), so it is filed as a NIT. Proposed: either drop the two dead calls and say rows withdraw themselves, or hand the sheet's token down by `debugOracleOwner`, C4's road.

### 6 · [NIT · SPECULATIVE] · `App/Variorum/VariorumTests/TourTests.swift:2594–2600` (`endAnyStaleTour`) — ends only the newest stale tour; under the owned slot an older one now surfaces

`TourOracle.overlay` is now the newest standing registrant, with survivors answering again. `endAnyStaleTour` ends one tour and settles on `overlay == nil`. If two leaked live overlays stood, ending the newest would surface the other (the old single slot had forgotten it). The settle would run out its budget, and the same pin's closing `#expect(TourOracle.overlay == nil)` (`:1505`, `:1614`, `:1701`, `:1788`) would red.

Two leaked live overlays at once is not shown to occur, hence SPECULATIVE. Proposed: loop (`while let stale = TourOracle.overlay { stale.endTour(); await settle … }`). No pin is offered, because I cannot produce the precondition honestly.

---

## Clean bill (checked specifically, and found solid)

- **The C target (VX-941, R-984-5).**
  - `sqlite3_config` is declared variadic exactly as SQLCipher's header declares it, which is correct for the arm64 variadic ABI, and `SQLITE_CONFIG_MEMSTATUS` is 9.
  - The constructor records the code once, and the `-1` sentinel cannot collide with an SQLite code.
  - The object is anchored in every link model by the accessor reference in `checkedOnce`, and `-dead_strip` keeps initializers.
  - The record's `nm -m` reads show the binding goes to SQLCipher in both test bundles and in both apps' debug dylibs, with no other image initializer that could open SQLCipher first.
  - The Xcode project confirms the hosted test bundles link no package product (`packageProductDependencies = ()` for `VariorumTests`), so the app has one copy and no second constructor runs after the store opens.
  - The `variorum-mcp` shim links only `VariorumMCPSocket`.
  - Nothing reads the statistics: the record's grep, my reading, and GRDB's `SQLITE_CONFIG_LOG` wrapper (unset) all agree.
  - The pins (`theLoadTimeCallTook`, `theCountersReadZero`, `theCheckNamesEachCode`) are red-on-old by R-S1/R-S1b. R-S2's trap is recorded.
  - `Package.resolved`: no lockfile in the diff. The pin-belt comment's correction is accurate. Not a new third-party dependency.
- **VX-942's sampler.**
  - The bounds keep their values (`ratioFactor` 3.0, `queryBudget` 1 ms, autosave's 1 ms floor).
  - The pair order alternates, both halves are warmed once, and the decision differs from the old one only in the ratio estimator (A-984-7, traced).
  - Direction 1 genuinely exercises the ratio clause: the contended large median is far over 1 ms, so the budget clause cannot pass it.
  - Direction 2 fails on both clauses (×10 cost, large > 1 ms).
  - The `Contention` thread exits on `stop()`, which `measure`'s `defer` calls.
- **The folds (VX-1124 · VX-1182).**
  - Zero `#expect`/`#require`/`Issue.record` lines were added or removed in the folded VX1110, purge and observation-lane suites, and no expectation was removed from the app test files (grep over the diff).
  - `VX1110Publication.nothing` reproduces `laySeqs(dead: nil)`: no seq rows, while the cursor and outbox steps still run.
  - `.tombstonesAt` and `.everyRow` are byte-identical SQL.
  - `ForcedBacklog`'s two shapes match their originals slice for slice, with the same `posted` instant and the same reader roads.
  - `harnessEventBound` stays 30 s, and `HeldValues.defaultBound` reads it.
  - The `SyncSession` sentence is accurate against `SyncRoundContext.swift`'s doc.
- **The oracle sweep (VX-945).**
  - Every app hunk sits inside `#if DEBUG`, including the new modifier types and `.environment(\.debugOracleOwner, …)`.
  - `TourOverlay`'s owner reaches `MeasuredCard` and `TourEndCard` only inside the overlay's own subtree. The panel copy of the coach card carries no `MeasuredCard`, so it writes no frame under a foreign token.
  - The `ArrivalsReviewProbe.forget` change clears only the caller's own pending geometry.
  - The `BlocksWorkbenchOracle.Reader.reset()` door forgets the scope's panels too.
  - Each `DebugOracleTeardownTests` scenario is red on the real pre-diff bodies (traced per oracle, beyond leg A's central revert), and each body runs in one main-actor turn.
- **VX-726.** `forgetOutlinePins(_:)` leaves no store-wide door anywhere (the three stores' only `forgetAll` was that function). The eight callers pass their own `readingID`. The live-UUID world keeps ordering deterministic (seeded RNG, distinct fractional positions). The classification point is finding 2.
- **Comment rule.** No dates, ladder ids or tombstones in the run's code comments, and one pointer each. The 13 comment-pass edits are comment-only. The three falsified claims it corrected now read true, apart from findings 3 and 4.
- **Not taken into this run, correctly.** VX-701 is record-only, with no code (A-984-20). VX-953, VX-964 and VX-1210 are out.
