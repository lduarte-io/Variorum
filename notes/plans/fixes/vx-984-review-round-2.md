# VX-984 — ladder round 2 (opus-reviewer, cold)

The diff: `git diff 80755536e...369fc0372` in `~/dev/variorum-vx-984` (46 files; the merge-base already holds VX-982's merge, so none of VX-982's files are in it). `notes/REVIEW_PROMPT.md` run as given. The anchor is `notes/plans/fixes/vx-984-test-hygiene-flakes.md`; round 1 is `notes/plans/fixes/vx-984-review-round-1.md` with its dispositions, R-984-6, the fix pass (FP-1…FP-7) and the orchestrator's check (A-984-22, A-984-23). Each round-1 fix was checked again here.

**Seam check (first): nothing in this diff is Fable-class.** No line under `Sources/VariorumCore/Sync/`. `App/Variorum/Shared/SyncSession.swift` changes by four whole-line `//` comments and nothing else (its comment-stripped diff against the merge-base is empty, and the sentence matches `SyncRoundContext.swift`'s doc, lines 4–15). No custody or keychain code: the one line in `Persistence/AppDatabase.swift:32` (`_ = SQLiteMemoryStatistics.checkedOnce`) sits before `storage = .direct(writer, key)` and reads nothing of the key. No editor seam: `Features/Takes/TakesFindBar.swift` changes only its DEBUG find-face oracle. VX-982's editor-seam files (`PaneTextAuthority.swift` and others) came in with the main merge at `269a019d4`; they are main's and outside this diff. The one library default that moves is SQLite's memory-statistics default (R-984-5, her pick). It carries no product setting, no stored value and nothing the user sees.

**Runs (headless, my own PIDs, each in its own session; nothing left running):**
- `swift build --build-tests --jobs 6` on the tip: complete, 22.3 s, incremental.
- `swift test --skip-build --filter "SQLiteMemoryStatisticsTests|P1SamplerTests|PerfBenchmarkTests|VX1110|ObservationLaneTests|PurgeSweepTeardownTests|StoreBindingTests|PinBeltTests|TestRunGateTests"` (00:47, load 3.2): **70 tests in 14 suites passed**. Sampler stretch ×19.1. The ×10 probes read paired ×10.36 and ×10.48 (red inside their pins, as designed). The six real probes read paired ×1.00–×1.69.
- `nm -m` on the built `VariorumCoreTests` bundle: `(undefined) external _sqlite3_config (from SQLCipher)` beside `_sqlite3_open_v2 (from SQLCipher)`, both constructor symbols present, and `__init_offsets` size 4 (one initializer).
- Two whole-package `swift test --skip-build` runs on the tip, back to back (see clean bill, the cap):
  - **d1, the default width** (no `SWT_` variable; 00:49:37 → 00:53:06; load 2.5 → 30.8; no other build or test process at the start): MCP 815 / 150 passed in 21.3 s. Core **4,436 / 617 passed, 5 known issues**, 184.9 s. Wall 208.6 s, sys 21.9 s, 2.53 M involuntary context switches. `aLockLandingMidSweepClosesOnlyAfterTheHeldReadEnds` passed after **86.6 s**.
  - **w24, the cap** (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`; 00:53:14 → 00:56:34; load 30.8 → 16.0; 6 `swift-frontend` and 2 `xcodebuild` of other sessions at the start): MCP 815 / 150 in 23.0 s. Core 4,436 / 617, 5 known issues, 173.2 s. Wall 199.9 s, sys 24.0 s, 2.15 M involuntary context switches.
- Core is +1 test over FP-7's 4,435: main's `RedoStackTests` addition, which came in with the merge.
- `python3 -I Tools/assert-tests-ran --help` parses and prints the rewritten WIDTH CAP block. Exit 0.

No subagent was used.

---

## Findings (severity-ranked)

### 1 · [MINOR] · `App/Variorum/Variorum/Core/Views/DebugOracleOwnership.swift:46–53` (WHO THE OWNER IS), against `TakesFindBar.swift:221` · `RuleEditor.swift:1081` · `PoolPostsView.swift:787` · `PrivateMarkView.swift:446` · `BookListView.swift:405` · `OwnershipBadge.swift:244, 292` — the rule's one home prescribes the surface's token for rows and probe modifiers; nine of this run's row and modifier registrants mint their own, and half of round 1's NIT-2 has no disposition

**What's wrong.** The header says that when writes come "from ROW views or probe modifiers under a surface", the owner is "the surface's token, handed down by environment (`debugOracleOwner`…)". This diff adds the first type-based registrants that do the opposite. Each one mints a per-view `@State` token:
- `TakesFindBarRecorder` and `TakesFindMarkerRecorder`
- `RuleEditorRowRecord` and `RuleEditorAdderRecord`
- `PoolTuckRowRecord`
- `BookListNoteRow.probeOwner` (while `BookListProbe`'s other stores still take the List's environment token)
- `PrivateMarkProbeRecord`
- `OwnershipBadgeView.probeOwner` and `SharedMarkDoor.probeOwner`

Only `RuleEditorProbe`'s doc says why it departs ("the ownership type's header hands rows their surface's…"). FP-5 traced the reason: under one surface token, a key drawn in turn by two views of one surface loses the arriving view's record to the leaving view's late withdraw.

**The undispositioned half.** Round 1's NIT-2 named the general departure ("Other places do the same: Pool cards, `BookListProbe.appeared`, the find markers, the private and ownership marks"). The disposition table's R1-NIT-2 row, FP-5 and A-984-22 cover `RuleEditorProbe` only. CLAUDE.md: "Every finding gets a written disposition". The orchestrator's check tickets the header's *parallel-suite* wording for the closeout, which is a different sentence.

**Degradation (traced).** The header is where a later session learns the rule, so it will read these nine as deviations and "align" them to the environment road. Each of the nine withdraws by key on its own `onDisappear`. Where a surface never draws one key from two of its views in turn, the change is harmless. For `RuleEditorProbe` it re-opens exactly the erase FP-5 traced. In every case the codebase's one statement of the rule stays out of step with its users. This is not a bug class, so no pin applies.

**Proposed fix (comment only).** One paragraph in WHO THE OWNER IS, giving the second road and its condition:
- A view whose record must leave with that VIEW (a realized row, a per-row mark) can take its own `@State` token. Its record then lives as long as the view.
- Where one surface draws one key from two views in turn, it must take its own token (FP-5's root add door).
- The surface's token stays the road for records that should live as long as the surface.

Then dispose of NIT-2's second half in the record. This could ride the closeout's header ticket if the orchestrator prefers, but then that ticket must carry this sentence too.

### 2 · [NIT] · `Tests/VariorumCoreTests/PerfBenchmarkTests.swift:56–61` (`queryBudget`'s doc, "Why tightening it does not flake") — the paragraph still reasons from consecutive halves

**What's wrong.** "The dangerous case (a load spike inside one half only) is what the median of 20 iterations absorbs." After this diff no "half" is a time window: the halves are interleaved pairs (`P1Sampler.measure`). The decision is `pairedRatio ≤ factor || largeMedian ≤ budget` (`P1Measurement.verdict`, `let passes = …`). So a load shift covering the large samples while they are taken is absorbed by the PAIRS: the paired ratio stays near ×1 and passes.

The median of 20 did not absorb that case. That is VX-942's own trace in this run's record: 10 fails in 80 WHOLE rounds with the old sampler. A short spike is still absorbed by any median, so the sentence is not strictly false. It now credits the wrong mechanism.

Round 1's MINOR-2 fix rewrote the suite doc and `expectFlat`'s doc, but not this paragraph.

**Proposed fix (comment only).** "A load shift while the large probe is being sampled falls on both samples of each pair, so the paired ratio — not the large median — absorbs it; the budget clause decides alone only when the pairs read past `factor`."

### 3 · [NIT] · `Sources/CSQLiteMemoryStatistics/MemoryStatisticsOff.c:4–6` (and the drafted AppSpec §4 line, record :1441) — "Nothing in the app, GRDB or SQLCipher reads them" is a cross-platform absence claim no pin guards

**What's wrong.** CLAUDE.md's comment rule bars "cross-platform absence claims without a named pin" in code. This claim covers the Mac and the phone. It is load-bearing for the change's safety: with statistics off, SQLite's documentation (quoted in unit 2) says `sqlite3_memory_used`, `sqlite3_memory_highwater`, `sqlite3_status64`, and the soft and hard heap limits all "become non-operational".

**Mechanism of the hazard.** Suppose a later change on either platform adds a memory readout, or `sqlite3_soft_heap_limit64` / `PRAGMA soft_heap_limit` to bound memory under iOS pressure. It would compile and run silently: zeros, or no enforcement. Nothing reds. `SQLiteMemoryStatisticsTests` pins only that the statistics are off, never that nobody relies on them. This is SPECULATIVE as a defect (no such reader exists today), so it is a NIT.

**Proposed fix.** Choose one:
- (a) Add a pure file-walk pin beside `PinBeltTests`: no file under `Sources/` or `App/` names the five interfaces or the two heap-limit pragmas. The comment then cites it.
- (b) Reword the claim as the rule it is: "a reader of SQLite's memory statistics or a heap limit must turn them back on first; with them off they read zero and limit nothing".

Carry the same wording into the drafted AppSpec §4 line at the closeout.

### 4 · [NIT] · the record — three places still read as before the fix pass and the merge

- **LIVE STATUS row 8** (`vx-984-test-hygiene-flakes.md:211`) still reads "dispositions recorded; the fix pass next, then round 2". The fix pass is done (FP-1…FP-7), and it was checked and ruled at `369fc0372` (A-984-22, A-984-23). The resiliency protocol flips the row in the commit that lands the piece.
- **FP-1 says every record claim of the cap reaching hosted runs was corrected in place.** UNIT 4's WINDOW PLAN still reads "(the scheme's width cap, 24)" at :1071, and "Leg C — the slice at the scheme's width" and "the rate at 24 unknown" at :1083. The window's results table (:1122) carries the correction, but those two plan lines do not point to it.
- **THE SECOND MERGER (:1344)** calls "the merged tree's headless `build-for-testing`" "the compile proof", but no such build of `269a019d4` is recorded. My own check: a grep of the whole `App/` tree finds no remaining writer to any oracle property this run made read-only (`MembershipChoiceProbe.shown`, `BookStateProbe.shown`, `TakesFindFaces.bar`, `TourOracle.*`, `PrivateMarkProbe`/`OwnershipBadgeProbe` subscripts, `BookListProbe.appeared`, the old `forgetOutlinePins()`, the old `recordPanel(_:in:)`), so the risk is low. The proof is still owed, and the gate's build is where it lands. The record should say so, rather than read as if it was taken.

Proposed fix: flip row 8; add the R-984-6 pointer to :1071 and :1083; reword :1344 as owed at the gate.

---

## Clean bill (checked specifically, and found solid)

- **Round 1's fixes, each re-checked.**
  - **R1-MAJOR (R-984-6).**
    - `git diff origin/main -- …/Variorum.xcscheme` is empty. Both the Mac and phone schemes carry `parallelizable = "NO"` (`Variorum.xcscheme:34`, `VariorumMobile.xcscheme:34`).
    - `RunnerWidthSchemeTests.swift` is gone, and nothing in `Tests`, `Sources`, `App`, `Tools` or `.claude` names it.
    - The `Tools/assert-tests-ran` block is core-only, parses, and its `--filter VariorumCoreTests` form works: Swift Testing ids carry the module prefix (`swift test list` reads `VariorumMCPTests.MCPServerTests/…`).
    - The drafted CLAUDE.md and skill lines (ROUND 1 FIX PASS — FOR THE ORCHESTRATOR (1)) say core runs only.
  - **R1-MINOR-1.** No added code line in the diff mentions parallel or other suites (grep of the `+` lines). VX-726 is dispositioned as hygiene, and its drill stays.
  - **R1-MINOR-2.** The suite doc and `expectFlat`'s doc state `pairedRatio ≤ factor` or `largeMedian ≤ budget`. The printed line says "larger allowance" with every old field in the old order; my run's nine `P1` lines show it. `let passes = paired <= factor || l <= budgetSeconds` is unchanged. Finding 2 is the one paragraph left.
  - **R1-NIT-1.** `checkedOnce`'s doc now says it never refuses an open and that the DEBUG assertion stops the process at the first store. That matches the code (`log.error`, then `assertionFailure`).
  - **R1-NIT-2 / A-984-22.** The two removed calls could never act. Rows and add doors publish only under their own tokens (`RuleEditorRowRecord` and `RuleEditorAdderRecord`, plus the pin's own row and adder tokens), so `rowStore` and `adderStore` hold no key under a sheet token, and `release(owner:)` returned at its guard for both. `drawn` answers identically. FP-5's root-door trace is right: `publish`'s in-place branch on the same owner and key, followed by a late `withdraw` on that pair, erases the live entry. Finding 1 covers the other half of NIT-2.
  - **R1-NIT-3.** Record-only, correctly: no pin can produce two leaked live tours.
- **The C target (VX-941, R-984-5), re-read.**
  - `sqlite3_config` is declared variadic, and `SQLITE_CONFIG_MEMSTATUS` is 9.
  - The `-1` sentinel imports to Swift as `Int32` and is matched in the `switch`.
  - `checkedOnce` is a `static let Void`, so it runs once and is thread-safe. It is the first statement of the only init that opens a store. `init(bound:)` wraps a store that already passed through it.
  - The accessor reference anchors the object in Release, where `assertionFailure` compiles out but `problem`/`log` keep the call.
  - Only the two app targets link `VariorumCore`; no extension does (`project.pbxproj`).
  - Both lockfiles are unchanged in the diff.
  - The pin-belt comment's correction is still true: the Xcode bullet's "these lines alone do not hold the app's graph" holds.
- **VX-942's sampler.**
  - The bounds keep their values (3.0, 1 ms, autosave's 1 ms floor).
  - The pairs alternate, both bodies are warmed, and `pairedRatio` handles a zero small sample (`.infinity`).
  - Direction 1's premise and verdict, and direction 2's ×10 reds, hold on this tree (my run: stretch ×19.1; ×10.36 and ×10.48).
  - The `Contention` thread exits on `stop()` from `measure`'s `defer`.
  - The in-memory corpora are separate `DatabaseQueue`s, so interleaving cannot make one probe evict the other's pages.
- **The folds (VX-1124 · VX-1182).**
  - `vx1110LaySeqs`' `.everyRow` and `.tombstonesAt` produce the SQL text of the moved and private originals byte for byte.
  - `.nothing` still sets the cursor and empties the outbox.
  - `vx1110Backdate` is the moved function unchanged.
  - `StatementLog.record` is the three copies' trace closure.
  - `ForcedBacklog`'s two shapes keep their slice counts, cap, order and readers, and the one-shot's wait is the same quantity (`startedAt − posted`).
  - `harnessEventBound` is 30 s, and `HeldValues.defaultBound` reads it.
  - All six VX1110 suites, the lane suite and the purge suite are green in my filtered and whole runs.
- **The oracle sweep (VX-945), every app hunk re-read.**
  - Every new store reads through `OwnedRegistrations` or `OwnedSlot`.
  - Every teardown takes only its caller's own entries: `release`/`withdraw` by owner. `ArrivalsReviewProbe.forget` clears `pendingGeometry` only when the caller owns it.
  - Every pin door (`reset`, `forget…`) is unconditional, as the type's rule requires.
  - `BlocksWorkbenchOracle.Reader.reset()` also forgets the scope's panels, and only that scope's.
  - `TourOverlay`'s environment token reaches only the overlay's own subtree; it is mounted in `tourLayer`'s `.overlay`, `RootView.swift:1829`.
  - `DebugOracleTeardownTests` runs each scenario in one main-actor turn on fresh UUIDs, and each test cleans up after itself.
  - No stale writer remains anywhere in `App/` (finding 4's grep).
- **The width cap's premise, read on the final tree after unit S (A-984-11's pair is still owed at the gate; mine is a reviewer's reading under shared load, one run each).**
  - At the default width the runner-queue class persists after unit S. `aLockLanding…`'s ~1 s body read 86.6 s in d1, against VX-978's 442–489 s with statistics on.
  - At 24 the whole package costs no wall time: 199.9 s against 208.6 s, under heavier neighbour load.
  - So R-984-6's "the cap stays the convention … where it was measured" is not undercut by unit S. Under the cap a test's "passed after" includes its wait for a width slot, so w24's 119.9 s for the same test is not a queue reading and is not compared.
- **VX-726 and VX-701 dispositions.** Hygiene with the drill kept, and record-only with no code, are the honest readings under the hallucination guard. Nothing in either needs a red-on-old pin.
- **Scope.** VX-953, VX-964 and VX-1210 are correctly left out. No canon, skill, QUESTIONS, master-plan or TICKETS edit is in the diff. No dates, ladder ids or tombstones appear in this run's code comments.
