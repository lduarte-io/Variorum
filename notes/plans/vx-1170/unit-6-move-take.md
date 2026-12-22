# VX-1170 unit 6 — Move Take into a block: blank takes, and what ⌥⌘Z leaves (VX-1194 · VX-650 · VX-651)

**NOT DONE BY THIS UNIT: the walk rows (U6-W1…W4) were not walked — they wait for the run's acceptance walk; the proposed contract lines are not landed (the orchestrator's, at the closeout); C-U6-1 is held for her, not built.** Everything else is DONE ON ITS EVIDENCE (WINDOW RESULT below): VX-1194 FIXED (pins red on R1 by name); VX-650 FIXED by A-1170-25's option (b) (pin red on R2 by name); VX-651's count HOLLOW for this unit's code — fixed by VX-739, its guard pin green on FIX and red on R3 at the sighting's own 12 for 27 — and its receipt nit FIXED (pin red on R4 by name); both per-product core runs and the window green where predicted green and red by name where predicted red. The worktree is this unit's alone since unit 5 closed. The code blocks below are the drafts as applied; where the tree differs (the hosted pin's comment wording; the receipt's `receiptBlocksStood` arming, LIVE STATUS row 3) the tree is the truth. **RULED (A-1170-25):** VX-650 option (b); F-U6-1 the full version; C-U6-1 HELD for her bundle (not built); VX-651 closes on VX-739's fix with the Write pin as its guard, the receipt nit built. The drafts below are finished to that ruling; the apply order is "APPLY PLAN".

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Preflight read (CLAUDE.md + loaded canon; the plan whole; OperationContracts IN FULL; MCPSpec IN FULL; SessionResiliencyProtocol; VX-1166 ledger row 13 + BATCH 2 RECORD; VX-601 C-walk findings and dispositions; VX-770's VX-739 trace; the code below) | DONE (this commit) |
| 1 | VX-1194 — whitespace is blank: the pins, the rule's one home, its uses | A1 DONE (cb67135ed) — the four pins RED on the pre-fix tree by name (MEASURED: "✘ Test run with 17 tests in 2 suites failed after 0.622 seconds with 19 issues." core — `aTakeOfOnlySpacesOrLineBreaksRefusesAsAnEmptyOneDoes` ×3 cases 12 issues, `takesOfOnlySpaces…` 4, `aFanWhoseOtherTakesHoldOnlyWhitespaceRefuses` 3; "✘ Test run with 8 tests in 1 suite failed after 1.236 seconds with 6 issues." wire — `aWhitespaceTakeIsBlankOnBothForms`; every existing test green). A2 DONE (this commit) — `StoredText.isBlank`, the two operations, the three pointers; green: "✔ Test run with 26 tests in 3 suites passed after 2.950 seconds." + "✔ Test run with 63 tests in 9 suites passed after 1.048 seconds." (the take↔block, passage, edit-rung and StoredText suites), "✔ Test run with 21 tests in 4 suites passed after 2.411 seconds." + "✔ … 10 tests in 1 suite …" (the replace-form and null-only suites), "✔ Test run with 9 tests in 2 suites passed after 1.615 seconds." (the blank-take and lens doors); no skipped line. **R1 DONE and restored (its result in row 2):** the two `StoredText.isBlank` uses in `Operations+TakeStructure.swift` back to `.isEmpty`, a working-tree edit, restored with `git restore --staged --worktree`. C-U6-1 HELD for her bundle |
| 2 | VX-650 — the trace from code, the state-transition pin, the Trash arm's clause | R1 DONE and restored (VX-1194's revert: "✘ Test run with 17 tests in 2 suites failed after 0.678 seconds with 19 issues." + "✘ Test run with 8 tests in 1 suite failed after 1.913 seconds with 6 issues." — exactly A1's four pins by name; `git diff` empty after). RULED (b) (A-1170-25). A3 DONE (this commit) — `UnmadeBlockTrashTests` on the pre-fix arm, MEASURED: "✘ Test run with 4 tests in 1 suite failed after 0.148 seconds with 4 issues." — every ROW line held (the un-made block a tombstone with NULL `last_container_id`, its placement, take and lineage edge on its own stamp, the note live, the tray empty) and only the four "no Trash row" lines red (Move Take, Turn Takes, New Block, a divide); the guard green. A4 DONE (this commit) — the clause and its doc bullet in `Queries/Trash.swift`; the pin and 31 neighbour suites (every core suite that reads the Trash or the tray, the undo/redo families, the take↔block suites, `InvariantSweepTests`): "✔ Test run with 369 tests in 32 suites passed after 13.865 seconds." — skipped lines only the gated probes (the VX-647 trace probe suite, `directCost`, `plans`, `writeLatencyWithHeldObservations`). R2 DONE and restored: "✘ Test run with 4 tests in 1 suite failed after 0.238 seconds with 4 issues." — the four "no Trash row" lines by name, the guard green; `git diff` empty after |
| 3 | VX-651 — the trace; the guard pin; the panel receipt nit | A6 DONE (this commit, uncompiled until the hosted build): the receipt is tied to the blocks it names — `TakesViewModel.receiptBlockIDs` + `receiptBlocksStood`, `setReceipt(_:whileStanding:)`, every status writer resetting them, and `adopt` clearing the receipt once a projection that showed one of its blocks is followed by one without any (armed only after they stood, so an echo of the page read before the act cannot clear it early — a refinement of the draft, found while applying); `TakesStructureController`'s two receipts pass their minted blocks. R4 = that `adopt` block removed. A5 DONE (66112725c): `App/Variorum/VariorumTests/MoveTakeUndoCountTests.swift` — hosted, built and run in the window. RULED (A-1170-25): the premise correction stands; the Write pin lands as VX-739's GUARD (green on the tip, red on R3; **red on the tip is a STOP**); VX-651 closes as fixed by VX-739, pinned now. **MEASURED in the window:** the guard green on FIX (both cases); on R3 red by name in both cases at "27 at once", reading `postWordCount → 12` — the sighting's "12w in note" exactly (Premise check 3's traced 6 + 0 + 6) — with VX-739's own control red beside it (12 for 11, 9 for 8); the receipt pin green on FIX and red on R4 by its one line (`takes.status == nil`). So VX-651's count is HOLLOW for this unit's code (fixed by VX-739, guarded now) and the receipt nit is FIXED |
| 4 | Apply, headless loops, products, ONE window plan, walk rows | A1–A6 applied and pushed; every targeted headless loop green and R1/R2 red by name. **PAUSED at the coordinator's QUIET (01:40).** The whole width-capped core run (started 01:36:57, load 45–55) STALLED in its first product, `VariorumMCPTests`: 910 passed, 0 failed, then no output and 0% CPU from about 01:45 (MEASURED: the log unchanged over 60 s; a one-second `sample` of the test helper shows four threads — the main thread draining the async main queue, a `variorum.mcp.reader` thread blocked in `read` inside `MCPSocketTransport.readLines` (`MCPSocketTransport.swift:375`, under `connect()`), two idle workers; every task suspended). Unfinished at the stall: `MCPReaderAfterCloseTests.aReusedNumberKeepsItsBytesAfterTheSessionEnds(_:)` (its `.clientHangsUp` case), `MCPTwoStoreCatalogServerTests.everyArmOfEveryToolAnswersTheSameWhetherHiddenThingsExistOrNot()`, `lensPicksLineageAndCommitsAllCountTowardThePage()`, `theAmbiguityRefusalNamesTheFirstTwoHundredAndTheCountTheWhole()`, `noLiteralNamesAProviderOutsideTheSetupAndTheKeywords()`. This is **VX-1018**'s shape ("an MCP test run hung with the CPU idle: MCPReaderAfterCloseTests' reused-number test never finished") — a second sighting; nothing in this unit touches the transport (READING — the hang's cause is not traced here). Stopped by its own PIDs at 01:49 (`EXIT=143`); `VariorumCoreTests` never started in that run. **Owed after the lift:** the whole package again, the two products as separate width-capped runs (`--filter 'VariorumMCPTests\.'` first, then `--filter 'VariorumCoreTests\.'`) so a hang in one cannot hide the other's verdict; an MCP hang at the same place is stopped by its own PID, recorded as VX-1018's third sighting, and the core run goes on. **Since the pause (read, no compile):** unit 5 closed and its runner is done — this worktree is this unit's alone; the branch gained two forward reverts withdrawing VX-784 (`e0b2be390`: `TakesExpansionMemoryTests.swift`'s pin out; `297aa04bd`: `TakesArticleScroll.swift`'s one-line fix out). Neither file is this unit's, no file of this unit's moved (`git diff` of A1–A6's files since `76758e651` is empty), and no leg of the window plan runs either file's suites — the record's neighbour notes stay true. No hosted product built yet (they wait for the lift); the WINDOW PLAN is written; the walk rows are drafted. **THE LIFT CAME (02:48, relayed; start at 02:52 behind another effort's build):** next, in order — the MCP product's width-capped core run, then the core product's; then the products FIX → R3 → R4, one at a time, fresh folders, the lockfile checked after each; R3 and R4 are exactly the WINDOW PLAN's (1) reverts, each restored the moment its build ends. Unit 4's two leftover window folders (`DerivedData/vx1170-u4-window`, `vx1170-u4t-window`) deleted at the orchestrator's word. **THE TWO PER-PRODUCT CORE RUNS — DONE, both GREEN (MEASURED, tree `3d23c10db`, headless, other efforts building beside):** MCP, 02:52:06–02:52:45 (load 4.77 → 13.58): "✔ Test run with 927 tests in 160 suites passed after 34.659 seconds." — `Tools/assert-tests-ran` GREEN, 902 executed by distinct name, 0 skipped, 0 failed; NO hang (the transport's reader and `MCPReaderAfterCloseTests` finished; no third sighting of VX-1018). Core, 02:52:57–02:56:55 (load 15.85, peak 31.39, end 12.79): "━ Test run with 4743 tests in 665 suites passed after 233.717 seconds with 15 known issues." — `Tools/assert-tests-ran` GREEN, 4688 executed by distinct name, 0 failed, 21 skipped (the gated probes and measures only — the VX-497 apply profiles, the 13o measurements, the VX-670 roads, the VX-647 and VX-653/654 probes, the janitor's cost, the real-server convergence test); the 15 known issues are all outside this unit (five tests in the sync and Castle suites: the two lost-upload-reply survivals, the vault descriptor guard, the residual Castle ask, the prince-seed sign-in). **NEXT: the products, one at a time.** FIX = the tree as it stands. **R3, named before it starts:** `App/Variorum/Variorum/Features/Editor/EditorViewModel.swift`, `updateCaretContext`'s `if !suppressEditProcessing,` → `if` (VX-739's guard), a working-tree edit, restored with `git restore --staged --worktree` the moment its build ends. **R4, named before it starts:** `App/Variorum/Variorum/Features/Takes/TakesViewModel.swift`, `adopt`'s receipt block removed (the comment line "A take↔block receipt is true only while a block it names stands." and the `if !receiptBlockIDs.isEmpty { … }` block under it), same discipline. **THE THREE PRODUCTS — BUILT (MEASURED; `build-for-testing`, configuration Debug, `-disableAutomaticPackageResolution`, each a fresh folder, one at a time, two other efforts' builds running beside):** FIX `DerivedData/vx1170-u6` from `ffc1848ff`, 02:57:30–03:01:43, "** TEST BUILD SUCCEEDED **" (load 8.46 → 16.89); R3 `DerivedData/vx1170-u6-r3`, 03:01:56–03:06:30, "** TEST BUILD SUCCEEDED **" (load 14.75 → 20.53), the revert restored at once; R4 `DerivedData/vx1170-u6-r4`, 03:06:38–03:14:33, "** TEST BUILD SUCCEEDED **" (load 18.80 → 63.01), the revert restored at once. After each: `git status --porcelain` empty (the lockfile untouched); after each restore `git diff` empty. No revert is in flight. **THE WINDOW — DONE (03:24:30–03:27:21, the claim `vx-1170` at dec11's GO, released at the end; WINDOW RESULT below):** H1 green, H2 and H3 red by name exactly as predicted, no restart, zero instances, no new `.ips`, no Problem Reporter. The three products deleted after the release; the red logs (H2, H3) kept in the main checkout's `App/Variorum/DerivedData/vx1170-evidence/` as `u6-H2-r3.log` and `u6-H3-r4.log`. **DONE** — nothing of this unit is in flight |

Sessions: the apply session ended at the orchestrator's compaction (its last commit to this record `f3b333392`); the second-session runner adopted the tree at `79606a40e`, clean, nothing uncommitted and no revert in flight, and works from the plan's UNIT 6, SECOND SESSION BRIEF.

Holds in force at this commit: none of this unit's — no claim held (released 03:27:21), no revert in flight (`git diff` empty), no product folder left.

## Premise check — the brief against the code (TRACED unless marked)

1. **VX-651's bar is Write's, not the Takes board's.** The words "in note" exist only in Write's commit bar (`Features/Editor/CommitBar.swift`, `"\(…)w in note"`, from `EditorViewModel.postWordCount`); the Takes bar says "w note" (`TakesBottomBar.wordCounts(for:)`, from `TakesViewModel.postWordCount`). The sighting (`notes/plans/fixes/vx-601-run-takes-editor-quick-fixes.md`, THE WALK RECORD — batch C, F-CW-3) reads "the **Write bar** read '6w block · 12w in note'". So the cache that lagged is `EditorSurfaceLedger` (`Shared/EditorBrain/EditorProjectionEngine.swift`), not `TakesViewModel`'s.
2. **The deficit was a NEIGHBOUR's whole count, not the moved block's.** The walk's note was 6 + 15 + 6 = 27 words; after the panel's ⌥⌘Z the bar read 12 (27 − 15), and after the next Write move 25 against 40 (40 − 15) — both short by the MIDDLE block's 15 words ("We walked the long bank…"), which no act touched; the moved take held 13. The ticket's title ("short by the moved block's words") and the batch C disposition ("exactly the moved block's count") misread the walk's own numbers. READING from the record's numbers; the pin measures it.
3. **That shape is VX-739's mechanism, and VX-739 was fixed after the sighting.** VX-739 (`notes/plans/fixes/vx-770-takes-compare-window.md`, "B · VX-739 — THE TRACE"): AppKit moves the caret and posts the selection change INSIDE a programmatic storage write; `updateCaretContext` then resolves the caret against the tiling of the text BEFORE the write and stores a neighbour's live count over a misaligned range; `EditorSurfaceLedger.adopt` keeps a cached count while the neighbour's text is unchanged, so the wrong count rides every later adopt. The fix (`2b2606aa7`, 2026-11-04 — after the 2026-10-28 sighting): the live arm never writes while `suppressEditProcessing` is up. The undo's road here is `renderFull` → `setSurfaceContent` (raises `suppressEditProcessing`; "replacing the storage wholesale parks the insertion point at the document's END", `EditorSurfaceController.renderFull`'s own comment), so on pre-VX-739 code the caret parked at the new text's end (141 UTF-16 units for the pin's 27-word note) resolved against the OLD four-block tiling (block 1 0–30, the moved block 31–95, the middle block 96–176, the last 177–206) onto the middle block's entry, and counted that entry's range in the NEW text — a range past its end, which `EditorSurfaceStorage.text(of:in:)` answers with "" (`guard range.upperBound <= storage.length else { return "" }`) — so the middle block's cached count became 0: 6 + 0 + 6 = 12, the sighting's number exactly (TRACED; the walk's own take texts differ slightly, the shape does not). **Prediction: the Write pin is GREEN on today's tip and RED on the VX-739 revert** — VX-651 then closes as fixed by VX-739, with this unit's pin as its regression guard (HOLLOW for this unit's own fix).
4. **`Queries.isTrashRow` has no block form** (`Queries/Trash.swift`: note and book only — the wire's restore tools). A block's "is it a Trash row" is the block arm of `Queries.trash(_:now:kinds:…)`, which the Trash listing, its search (`trashSearch`), the empty-block sweep (`emptyTrashBlocks` — "the candidate set is EXACTLY the Trash's own block rows"), and Empty Trash (`RecoveryActs`) all read. The pins read that arm.
5. **No shared "blank" rule exists today.** "Blank as stored" is spelled inline three times: `edit_take`'s whole-form parse (`Sources/VariorumMCP/MCPWriteTools+Edit.swift`, `StoredText.stripped(text).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty`), its replace form inside the act (`Operations+MCPEdits.swift`, `wouldEmptyTake`), and the span move's remainder (`MCPWriteTools+Passages.swift`, `passageSpan`). The two take↔block operations test `workingText.isEmpty` (`Operations+TakeStructure.swift`). Sharing the rule needs ONE named predicate both modules import — VariorumCore's `Domain/StoredText` (F-U6-1).
6. **Her doors never pre-judge blankness.** The Mac's two doors (`TakesStructureController.moveTakeIntoBlockBelow` / `turnTakesIntoBlocks`, Write's `EditorSurfaceController`) and the phone's (`MobileTakesBrowser`) flush and let the operation decide; the phone's enablement hint is `cards().count > 1` with "the op still owns the verdict". So the operation change reaches every door and the wire (`takeToBlockForClient` / `takesToBlocksForClient` call the two operations) with no door edit.

## PIECE 1 — VX-1194: whitespace counts as blank (her ruling)

**Mechanism (TRACED).** `takeToBlockBelow` refuses only `take.workingText.isEmpty`; `takesToBlocks` converts every other active take with `!$0.workingText.isEmpty`. A take of "   " or "\n" passes both tests: the first mints a block of whitespace, the second mints one and does not count it in `skippedBlankTakes`. The wire inherits both through `takeToBlockForClient` / `takesToBlocksForClient`.

**The rule's one home (F-U6-1 — RULED the full version, A-1170-25: all four files below).** `StoredText.isBlank(_:)` in `Sources/VariorumCore/Domain/StoredText.swift` (the type already owns "as it would be stored"), used by the two operations AND pointed at by the three existing inline spellings, so there is one definition. That touches four files beyond the fence's named ones: `Domain/StoredText.swift` (new function), `Operations+MCPEdits.swift` (one line inside `editTakeUnderInsurance`, not `take_to_block`'s body), `Sources/VariorumMCP/MCPWriteTools+Edit.swift` and `MCPWriteTools+Passages.swift` (one line each). Each is behaviour-identical (the replace-form and remainder texts are stored text, which holds no U+0000, so `stripped` is the identity there; the parse already strips). None is another effort's file. **Default as drafted: all four** (the brief's "one rule … never a second definition"); the narrower alternative is the predicate plus the two operations only, leaving the three inline spellings as they are (a second and third definition stay).

**Draft — `Domain/StoredText.swift`, inside `enum StoredText` after `nullCount(_ text: String?)`:**

```swift
    /// **Blank as stored**: nothing but spaces and line breaks once every
    /// U+0000 is removed. The one rule for "this text holds no words" — the
    /// take `edit_take` would leave blank, a span move's remainder, a take
    /// that cannot become a block. Pure; ∝ the text.
    public static func isBlank(_ text: String) -> Bool {
        stripped(text).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
```

**Draft — `Operations+TakeStructure.swift`:**

```swift
// takeToBlockBelow, the guard (today `guard !take.workingText.isEmpty else {`):
                guard !StoredText.isBlank(take.workingText) else {
                    throw OperationError.emptyTakeCannotBecomeABlock(variantID: variantID)
                }
// takesToBlocks (today `others.filter { !$0.workingText.isEmpty }`):
                let convertible = others.filter { !StoredText.isBlank($0.workingText) }
```

Doc comments corrected in place, exactly:

```swift
// takeToBlockBelow's doc, lines "validation grammar), and it must carry TEXT: a blank take has nothing
// … to become, so it refuses rather than minting an empty block (AR-1(d) —" become:
    /// validation grammar), and it must carry TEXT: a blank take — empty, or
    /// only spaces and line breaks (`StoredText.isBlank`) — has nothing to
    /// become, so it refuses rather than minting a block of nothing (AR-1(d) —
    /// `takesToBlocks` skips blanks instead). A one-take fan refuses through
// takesToBlocks' doc, "Blank takes are SKIPPED, counted, and reported (AR-1(d)); archived
// takes ride nowhere and stay on the source block (AR-1(f) — the" become:
    /// Blank takes — empty, or only spaces and line breaks — are SKIPPED,
    /// counted, and reported (AR-1(d)); archived takes ride nowhere and stay
    /// on the source block (AR-1(f) — the
```

`OperationError.emptyTakeCannotBecomeABlock`'s and `noConvertibleTakes`' docs already say "blank" / "a fan of blanks" and stay. A repo-wide grep at apply time for comments saying a take↔block "blank" means "empty" (`TakesStructureController`, `MobileTakesBrowser`, `MCPWriteTools+TakeBlocks`) — corrected in place where false; the phone file only if a sentence there is false (then said, since it brings the phone suites).

**Draft — the three pointers (F-U6-1's default):**

```swift
// MCPWriteTools+Edit.swift, edit_take's whole form (the comment's last paragraph
// "VX-774: blank AS IT WOULD BE STORED — … (`wouldEmptyTake`)." becomes the line below):
            // Blank as it would be stored (`StoredText.isBlank`; VX-774) — refused
            // here exactly as the replace form's result is (`wouldEmptyTake`).
            guard !StoredText.isBlank(text) else {
                throw ArgumentFailure(message: Self.editTakeBlankRefusal)
            }
// Operations+MCPEdits.swift, editTakeUnderInsurance's replace form:
                    guard !StoredText.isBlank(text) else {
                        throw MCPTakeReplacementRefusal.wouldEmptyTake
                    }
// MCPWriteTools+Passages.swift, passageSpan:
            guard !StoredText.isBlank(remainder) else {
                throw ArgumentFailure(message: spanMoveBlankWords)
            }
```

**Draft pins — core, `Tests/VariorumCoreTests/TakeStructureTests.swift`** (RED on the pre-fix operations: the first mints a block where it must throw; the second counts 1 where it must count 2; the third converts where it must throw):

```swift
// in TakeToBlockBelowTests:
    /// Her ruling: a take holding only spaces or line breaks is blank, and
    /// refuses exactly as an empty take does — nothing written.
    @Test(arguments: ["   ", "\n", " \n\n\t "])
    func aTakeOfOnlySpacesOrLineBreaksRefusesAsAnEmptyOneDoes(blank: String) throws {
        try withOperations { ops, db in
            let world = try FanWorld(ops)
            try ops.autosave(world.v3.id, text: blank, charDelta: 0)
            let blocksBefore = try db.fetchInt("SELECT COUNT(*) FROM block")
            #expect(throws: OperationError.emptyTakeCannotBecomeABlock(variantID: world.v3.id)) {
                try ops.takeToBlockBelow(world.a.block.id, variantID: world.v3.id)
            }
            #expect(try blockOrder(db, world.post.id) == [world.a.block.id])
            #expect(try db.fetchInt("SELECT COUNT(*) FROM block") == blocksBefore)
            #expect(try status(db, world.v3.id) == "active")
        }
    }

// in TakesToBlocksTests:
    /// Her ruling: a take of only spaces or line breaks is skipped and counted
    /// with the empty ones; it stays active in the fan.
    @Test func takesOfOnlySpacesOrLineBreaksAreSkippedAndCountedWithTheEmptyOnes() throws {
        try withOperations { ops, db in
            let world = try FanWorld(ops)
            try ops.autosave(world.v3.id, text: " \n\n ", charDelta: 0)
            _ = try ops.newBlankVariant(world.a.block.id)
            let result = try ops.takesToBlocks(world.a.block.id)
            #expect(result.converted.map(\.sourceVariantID) == [world.v2.id])
            #expect(result.skippedBlankTakes == 2)
            #expect(try status(db, world.v3.id) == "active")
            #expect(try renderedTexts(db, world.post.id) == ["One.", "Two."])
        }
    }

    /// …and a fan whose other takes hold only whitespace has nothing to turn
    /// into blocks: `noConvertibleTakes`, nothing minted.
    @Test func aFanWhoseOtherTakesHoldOnlyWhitespaceRefuses() throws {
        try withOperations { ops, db in
            let post = try ops.createPost()
            let lone = try ops.seedBlock(in: post.id, text: "Just me.")
            let spaces = try ops.newBlankVariant(lone.block.id)
            try ops.autosave(spaces.id, text: "  \n ", charDelta: 0)
            #expect(throws: OperationError.noConvertibleTakes(blockID: lone.block.id)) {
                try ops.takesToBlocks(lone.block.id)
            }
            #expect(try blockOrder(db, post.id) == [lone.block.id])
            #expect(try status(db, spaces.id) == "active")
        }
    }
```

**Draft pin — the wire, `Tests/VariorumMCPTests/MCPTakeToBlockServerTests.swift`** (RED on the pre-fix operations: `take_id` lands instead of refusing; `skipped_blank_takes` reads 1):

```swift
    // MARK: - Blank as stored

    /// A take of only spaces or line breaks is blank on both forms: `take_id`
    /// refuses it as her door refuses an empty take, through the one chain;
    /// `block_id` skips it and counts it with the empty one. Nothing else moves.
    @Test func aWhitespaceTakeIsBlankOnBothForms() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let world = try fan(h)
            try h.operations.autosave(world.takes[2], text: " \n\n ", charDelta: 0)
            _ = try h.operations.newBlankVariant(world.block)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, world.note.id))
            let refused = try await call(connection, "take_to_block", ["take_id": .string(world.takes[2])])
            #expect(refused.isError == true
                    && text(refused) == "Refused: \(OperationError.emptyTakeCannotBecomeABlock(variantID: world.takes[2]))",
                    "\(text(refused))")
            #expect(try await blocks(h, world.note.id) == [world.block])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            let landed = try await call(connection, "take_to_block", ["block_id": .string(world.block)])
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try json(landed)
            #expect(answer["skipped_blank_takes"] as? Int == 2, "the whitespace take counts with the empty one")
            let made = try #require(answer["blocks"] as? [[String: Any]])
            #expect(made.compactMap { $0["source_take_id"] as? String } == [world.takes[1]])
            #expect(try await page(h, world.note.id) == ["One.", "Two."])
            #expect(try await status(h, take: world.takes[2]) == "active")
            await h.hangUp(connection)
        }
    }
```

Her words through the one chain on the wire: `MCPWireRefusalSweepTests` already walks `emptyTakeCannotBecomeABlock` and `noConvertibleTakes` (both worded by her table, absent from `unspokenOnTheWire`); no sweep row moves (it runs in the window as a must-pass).

**Red-on-old plan:** headless, no stage. Commit the pins first; then the fix; then the named revert R1 = the two `StoredText.isBlank` uses in `Operations+TakeStructure.swift` back to `isEmpty` (a working-tree edit, restored with `git restore --staged --worktree`, `git diff` empty after) — the four new pins red by name, everything else green; restored → green.

**C-U6-1 — HELD FOR HER BUNDLE (A-1170-25), not built — her doors' sentence (A-1170-6).** `emptyTakeCannotBecomeABlock` says, on the Mac (`App/Variorum/Shared/OpsRefusalTable.swift`) and the phone (`MobileTakesBrowser.refusalMessage`) alike: **"That take is empty — there's no text to become a block."** On a take of only spaces or line breaks "empty" is literally false. Proposal (one word): **"That take is blank — there's no text to become a block."** — true for both an empty and a whitespace take ("blank" is the app's own word: ＋ Blank take, `convertedNote`'s "blank takes were left alone"). Not built until ruled: the change touches `Shared/` (the phone suites join the gate) and the phone's twin, and any pin quoting the sentence. The other sentences stay true: `noConvertibleTakes` ("no other takes with text in them") and `convertedNote`'s "N blank takes were left alone (there was nothing to make blocks from)".

**The wire's description (no change drafted).** `MCPToolCatalog.takeToBlock` says "A take with no text never becomes a block: take_id refuses one, block_id skips them (skipped_blank_takes counts them)." Under her ruling a take of spaces holds no text, so the sentence stays true (A-1170-6: change only a false sentence). An optional precision for her bundle, not built: "A take that is empty or holds only spaces or line breaks never becomes a block: …".

## PIECE 2 — VX-650: what ⌥⌘Z leaves (trace; RETURN before any fix — A-1170-5)

**Mechanism (TRACED from code).**
1. Both take↔block operations register through `registerTakeConversions` → `registerStructuralEntry(minting:archivingTakes:)` (`Operations+UndoInverses.swift`), the ONE entry every block-minting structural act uses (`newBlock`, extract, divide in every form, both merges, `poolDragCopy`, `insert_blocks`, the take↔block pair — every caller of `registerStructuralEntry` with `minting:`).
2. The inverse is `revertStructural(tombstoningBlocks:)`: for each minted block still live it stamps `deletedAt = now` and, ONLY when the mint DIVERGED since (a take edited or added), `lastContainerId = its placement's container` "so the tray can reach it"; an untouched mint gets no home — "an *untouched* mint vanishes as if never made — no `lastContainerId`, so it never haunts the deleted-blocks tray". `mintBlock` never sets a home either.
3. The block's tombstone trigger (`cascade_block_tombstone`) stamps its variants, its placement row, its edges and its block tags with the block's own `deleted_at`. The note stays live.
4. The Trash's block arm (`Queries.trash`, `kinds.contains(.block)`) lists EVERY tombstoned block inside the 30-day window except (a) a cascade victim — its placement AND its container dead on the block's stamp — and (b) a block with a purge intent. It never asks for a home (`LEFT JOIN container c ON c.id = b.last_container_id`). An untouched un-made mint fits neither exception, so it lists — with no note name.
5. So **every** structural undo of an untouched mint leaves a "block" row — not only Move Take's (`newBlock`'s undo and a divide's leave one too). The note's tray (`trayBlocks`, `trayCounts`: `b.last_container_id = :post`) never lists it, as designed; only the Trash does.
6. **What her Put back does with such a row today:** `restoreBlock` revives the block and its stamp-matched children (variants, edges, tags — not the placement: `flipBlockCascadeTombstones` never touches `container_block`), finds no home and answers `.unplaced(home: nil)`; her face says "Put back — but it remembers no note to go back into, so it's set aside on its own for now." The block is then live, unplaced and homeless: no note, no tray, no Trash row. The row offers a door that cannot put anything back.

**The state-transition pin (drafted; RED predicted on today's tree on its "not a Trash row" lines; the guard green on both sides) — new file `Tests/VariorumCoreTests/UnmadeBlockTrashTests.swift`:**

```swift
import Foundation
import GRDB
import Testing
@testable import VariorumCore

// A block a structural act made, taken back by ⌥⌘Z while untouched, vanishes:
// no tray row and no Trash row (OperationContracts, "Structural undo and
// redo"). ORACLE: the Trash's own block arm (`Queries.trash`, kinds [.block]) —
// what the Trash listing, its search, the empty-block sweep and Empty Trash all
// read — and the note's tray (`Queries.trayBlocks`). A mint she changed since
// still goes to the tray, and so is a Trash row like any deleted block.

private func trashBlockIDs(_ db: AppDatabase) throws -> [String] {
    try db.read { try Queries.trash($0, now: harnessNow, kinds: [.block]).map(\.id) }
}

private func trayBlockIDs(_ db: AppDatabase, _ postID: String) throws -> [String] {
    try db.read { try Queries.trayBlocks($0, postID: postID, now: harnessNow).map(\.blockID) }
}

@Suite("An undone mint is not a Trash row")
struct UnmadeBlockTrashTests {
    /// The rows Move Take's undo leaves, and what the Trash says of them.
    @Test func undoingMoveTakeLeavesNoTrashRowForTheUntouchedBlockItMade() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let post = try ops.createPost()
            let a = try ops.seedBlock(in: post.id, text: "One.")
            let two = try ops.branchVariant(a.block.id, from: a.variant.id)
            try ops.autosave(two.id, text: "Two.", charDelta: 0)
            let moved = try ops.takeToBlockBelow(a.block.id, variantID: two.id)
            #expect(try stack.undo(with: ops) == "Move Take into a Block")

            // The rows: a tombstone that remembers no note, its placement,
            // take and lineage edge dead on its own stamp, the note live.
            let stamp = try #require(try db.deletedAt("block", moved.block.id))
            #expect(try db.fetchString(
                "SELECT last_container_id FROM block WHERE id = ?", [moved.block.id]) == nil)
            #expect(try db.deletedAt("container_block", moved.placement.id) == stamp)
            #expect(try db.deletedAt("variant", moved.variant.id) == stamp)
            #expect(try db.deletedAt("edge", moved.edge.id) == stamp)
            #expect(try db.deletedAt("container", post.id) == nil)
            // What the surfaces say of it.
            #expect(try trayBlockIDs(db, post.id).isEmpty)
            #expect(try !trashBlockIDs(db).contains(moved.block.id), "an untouched un-made block is no Trash row")
        }
    }

    /// The same for the whole-fan form, every block it made.
    @Test func undoingTurnTakesIntoBlocksLeavesNoTrashRows() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let post = try ops.createPost()
            let a = try ops.seedBlock(in: post.id, text: "One.")
            for text in ["Two.", "Three."] {
                let take = try ops.newBlankVariant(a.block.id)
                try ops.autosave(take.id, text: text, charDelta: 0)
            }
            let run = try ops.takesToBlocks(a.block.id)
            _ = try stack.undo(with: ops)
            let made = run.converted.map(\.block.id)
            #expect(try made.allSatisfy { try db.deletedAt("block", $0) != nil })
            #expect(try trashBlockIDs(db).filter(made.contains).isEmpty)
        }
    }

    /// Not Move Take's alone: New Block's and a divide's undo leave the same
    /// row today — the one inverse, `revertStructural`.
    @Test func everyStructuralUndoOfAnUntouchedMintLeavesNoTrashRow() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let post = try ops.createPost()
            let fresh = try ops.newBlock(in: post.id, text: "Fresh.")
            _ = try stack.undo(with: ops)
            let source = try ops.seedBlock(in: post.id, text: "First half. Second half.")
            let divided = try ops.divide(source.block.id, cut: ("First half. " as NSString).length)
            _ = try stack.undo(with: ops)
            #expect(try db.deletedAt("block", fresh.block.id) != nil)
            #expect(try db.deletedAt("block", divided.block.id) != nil)
            #expect(try !trashBlockIDs(db).contains(fresh.block.id), "New Block's undo")
            #expect(try !trashBlockIDs(db).contains(divided.block.id), "a divide's undo")
        }
    }

    /// The GUARD (green on both sides by design): a mint she changed since goes
    /// to the note's tray on the undo, and a block she deleted is a Trash row.
    @Test func aMintChangedSinceStillGoesToTheTrayAndADeletedBlockStillLists() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let post = try ops.createPost()
            let a = try ops.seedBlock(in: post.id, text: "One.")
            let two = try ops.branchVariant(a.block.id, from: a.variant.id)
            try ops.autosave(two.id, text: "Two.", charDelta: 0)
            let moved = try ops.takeToBlockBelow(a.block.id, variantID: two.id)
            try ops.autosave(moved.variant.id, text: "Two, rewritten.", charDelta: 0)
            _ = try stack.undo(with: ops)
            #expect(try db.fetchString(
                "SELECT last_container_id FROM block WHERE id = ?", [moved.block.id]) == post.id)
            #expect(try trayBlockIDs(db, post.id) == [moved.block.id])
            #expect(try trashBlockIDs(db).contains(moved.block.id))

            let doomed = try ops.seedBlock(in: post.id, text: "Doomed.")
            try ops.deleteBlock(doomed.block.id)
            #expect(try trashBlockIDs(db).contains(doomed.block.id))
        }
    }
}
```

(At apply time: confirm `Edge` and `ContainerBlock` carry `id`; confirm `divide`'s cut at 12 is legal for that text, else pick the snapped offset; the guard's `autosave` before the undo is not a structural act, so the move stays the stack's top.)

**RULED — A-1170-25: option (b).** The build, exactly (in `Sources/VariorumCore/Queries/Trash.swift`; `Queries.trash`'s block arm and its type-level doc):

```swift
// The doc list "What it deliberately does NOT list": the stranded-original
// bullet's closing "." becomes ";" and this bullet follows it:
    /// · a stranded original whose note is itself in the Trash — it rides the
    ///   note's ONE row (her round-8b letter, "never double-listed");
    /// · a block a STRUCTURAL UNDO took back untouched — the inverse
    ///   tombstones it while it is placed and records no note for it
    ///   (`revertStructural`), so it remembers no home and its placement died
    ///   on its own stamp: it vanishes with the undo (OperationContracts,
    ///   "Structural undo and redo"), and a Put back could set it nowhere.
    ///   Every delete road stamps a home, so this shape is the undo's alone.
```

```sql
-- the block arm's WHERE, between the cascade-victim NOT EXISTS and the
-- purge-intent NOT EXISTS:
                      AND NOT (b.last_container_id IS NULL AND EXISTS (
                        SELECT 1 FROM container_block ub
                        WHERE ub.block_id = b.id AND ub.deleted_at = b.deleted_at))
```

Commits: the pin file first (`Part of VX-650`, the trace and the pin named), then the clause + bullet (`Part of VX-650`), then R2 (the clause removed: the four "no Trash row" lines red by name; the guard green), restored, `git diff` empty.

### Q-U6-650 — THE RETURN QUESTION (as asked; ruled above)

The contract already says an untouched mint "vanishes with the undo" (OperationContracts, Structural undo and redo); today it vanishes from the note and its tray but lists in the Trash, where its Put back sets a homeless block aside on its own. The roads:

- **(b) — RECOMMENDED: the Trash's block arm does not list a block an undo un-made.** One clause in the arm's `WHERE`, in `Sources/VariorumCore/Queries/Trash.swift` (`Queries.trash`, the block arm only), plus its doc comment's "What it deliberately does NOT list" list:

  ```sql
                        AND NOT (b.last_container_id IS NULL AND EXISTS (
                          SELECT 1 FROM container_block ub
                          WHERE ub.block_id = b.id AND ub.deleted_at = b.deleted_at))
  ```

  ```swift
      /// · a block a STRUCTURAL UNDO took back untouched — the inverse
      ///   tombstones it while it is placed and records no note for it
      ///   (`revertStructural`), so it remembers no home and its placement
      ///   died on its own stamp: it vanishes with the undo (OperationContracts,
      ///   Structural undo and redo), and a Put back could set it nowhere;
  ```

  Why this discriminates exactly (TRACED): a block that died while placed and remembers no home is made only by `revertStructural`'s untouched branch among today's roads — `deleteBlockRows`, `revertImportedBlocks`, the block archive and the version restore all stamp a home when a live placement exists; a structural release stamps its source at release; a note's cascade victims are already excluded (placement AND container on the stamp) and fit the clause harmlessly; a block whose note was purged (`PurgeFamily` nulls `last_container_id`) has lost its placement rows with that note, so it keeps listing as today. Without the container-liveness test on purpose: the four VX-601 walk rows were still listed "after the walk note went to the Trash on its own stamp", and a liveness test would bring un-made rows BACK when their note is later deleted. **One home:** the listing, `trashSearch`, the empty-block sweep (`emptyTrashBlocks` reuses the arm — never a twin), Empty Trash and the Trash counts all read the arm, so one clause reaches every surface; the sweep's observed tables are unchanged (`container_block` is already named). **Cost:** the same per-candidate probe as the arm's cascade test, served by `idx_cblock_dead_block` (`deleted_at IS NOT NULL` partial) — P1 unchanged. **No row written, no sync line, no schema.** The expiry janitor (`Sync/PurgeJanitor.swift`) still purges the tombstone after the window — untouched (not this effort's file). **The fence:** `Queries/Trash.swift` is the Library's surface's read (Wings', VX-1086 — S-5; A-1170-5 asks me to name it): the file, the clause and the doc bullet above, and the new test file; no face file.
- **(a) — the inverse's own road: an untouched mint gets a purge intent at the undo (Delete Now's shape), so the arm's intent fence hides it. NOT recommended — a redo hazard (TRACED):** a purge intent lets the purge road remove the rows physically (a never-synced store at its next local sweep), while the redo stack lives for the session; `reapplyStructural` re-archives the source takes FIRST and then, finding the block's row gone, skips it quietly — a redo after the sweep would leave Move Take's words only in an archived take, and a divide's second half off the page. It also adds synced `purge_intent` rows to every structural undo.
- **(c) — leave it, and correct the contract** to say an untouched mint goes to the Trash. Against the contract's own word and the inverse's stated intent ("vanishes as if never made"), and it keeps a Put back that cannot put anything back.

**If (b) is ruled, the build:** the pin file above (red on today's tree by its four "no Trash row" lines; the guard green), then the clause and doc bullet, then the revert R2 = the clause removed (the four lines red by name, restored, `git diff` empty). The contract line (proposed below) gains "— no tray row and no Trash row". A walk row: ⌥⌘⏎, ⌥⌘Z, the Trash read.

## PIECE 3 — VX-651: Write's "in note" after the undo, and the panel's receipt

**Mechanism:** Premise check items 1–3 (TRACED from code, the misaligned range's empty answer included; MEASURED only once the window runs the pin on R3). Today's road: the panel's move and her ⌥⌘Z are store writes; Write hears each as a delivery → the fresh read → `.fullRender` (the block sequence changed) → `renderFull` → `setSurfaceContent` under `suppressEditProcessing` → `adoptRewrite` (`ledger.adopt` re-counts every changed text) → the caret restored by identity. Since VX-739 the live arm is silent inside the write, so the predicted reading on today's tip is the true 27.

**Draft pins — hosted, new file `App/Variorum/VariorumTests/MoveTakeUndoCountTests.swift`** (staged exactly as the sighting: 6 + 15 + 6, two more takes on block 1, the panel moves the third; RED predicted on the VX-739 revert at "27 at once", GREEN predicted on the tip; the bar twin and the receipt pin as marked):

```swift
//
//  MoveTakeUndoCountTests.swift
//  VariorumTests
//
//  After ⌥⌘Z of Move Take into a Block Below, Write's "in note" total is the
//  note's true words at once, and the take panel's receipt for the move goes.
//  The sighting's shape: three blocks of 6 + 15 + 6 words, block 1 carrying two
//  more takes; the panel moves its third take into a block below (40), and the
//  structural undo takes it back (27). The sighting read 12 — short by the
//  middle block's whole count: a caret count taken inside the undo's full
//  rewrite against the tiling before it, which the ledger's text-keyed cache
//  kept (the class `WriteWordCountFlipTests` pins for a take flip).
//
//  ORACLE: the store's shown texts, counted by `TextMetrics.wordCount`.
//

import AppKit
import Dependencies
import Foundation
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("Move Take's undo leaves Write's total and the panel true", .serialized, .leftWindowsLetGo)
struct MoveTakeUndoCountTests {
    static let note = [
        "The river was low that autumn.",
        "We walked the long bank at dusk and counted the herons standing in the shallows.",
        "Nobody spoke on the way home.",
    ]

    private func trueTotal(_ h: EditorHarness) throws -> Int {
        try h.storeSlots().reduce(0) { $0 + TextMetrics.wordCount($1.text ?? "") }
    }

    /// Async polling (TEXTKIT2_NOTES §3's harness fact — a nested run loop runs
    /// no main-queue hop; an `await` does). Bounded.
    private func pumpUntil(_ window: NSWindow?, _ condition: @MainActor () -> Bool) async {
        for _ in 0..<400 {
            if condition() { return }
            window?.displayIfNeeded()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    /// Write in a real window with the app's coordinator (the VX-739 pin's mount).
    private func mountWrite(
        _ h: EditorHarness
    ) throws -> (window: NSWindow, coordinator: EditorSurface.Coordinator) {
        let scrollView = try #require(h.textView.enclosingScrollView)
        let window = NSWindow(
            contentRect: NSRect(x: 80, y: 80, width: 700, height: 600),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = scrollView
        let coordinator = EditorSurface.Coordinator(model: h.model)
        coordinator.install(scrollView: scrollView, textView: h.textView)
        window.orderFrontRegardless()
        window.layoutIfNeeded()
        window.display()
        return (window, coordinator)
    }

    /// Block 1 gets a second and a third take (13 words); the chosen take stays
    /// the first. Returns block 1's id and the third take.
    private func fanBlockOne(_ h: EditorHarness) throws -> (blockID: String, third: String) {
        let ops = h.session.operations
        let blockID = try h.storeSlots()[0].blockID
        let original = try #require(try h.storeSlots()[0].variantID)
        let second = try ops.branchVariant(blockID, from: original)
        try ops.autosave(second.id, text: "The river was low that autumn and the water ran cold.", charDelta: 0)
        let third = try ops.branchVariant(blockID, from: second.id)
        try ops.autosave(
            third.id, text: "The river was low that autumn and the water ran cold by morning.", charDelta: 0)
        try h.reload()
        return (blockID, third.id)
    }

    private func panel(_ h: EditorHarness, _ blockID: String, _ suite: String) throws -> TakesViewModel {
        let defaults = try #require(UserDefaults(suiteName: suite))
        let model = TakesViewModel(session: h.session, postID: h.postID, defaults: defaults)
        model.writePanelBlockID = blockID
        return model
    }

    /// Write's total after the move and after its undo, each against the
    /// oracle. RED (predicted) on the tree without VX-739's guard: 12 for 27.
    @Test(arguments: [false, true])
    func undoingMoveTakeLeavesWritesTotalTrue(mounted: Bool) async throws {
        try await withEditor(seedBlocks: Self.note) { h in
            var mount: (window: NSWindow, coordinator: EditorSurface.Coordinator)?
            if mounted { mount = try mountWrite(h) }
            defer {
                if let mount {
                    mount.coordinator.uninstall()
                    mount.window.orderOut(nil)
                    mount.window.close()
                }
            }
            let window = mount?.window
            let (blockID, third) = try fanBlockOne(h)
            try #require(h.model.postWordCount == 27, "premise: 6 + 15 + 6")
            h.textView.setSelectedRange(NSRange(location: Self.note[0].utf16.count, length: 0))
            try #require(h.model.caretBlockWordCount == 6, "premise: the caret is in block 1")

            let suite = "u6-panel-\(UUID().uuidString)"
            defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
            let takes = try panel(h, blockID, suite)
            defer { takes.teardown() }
            @MainActor func deliver() throws {
                h.model.applyProjection(try h.storeSlots(), fromDelivery: true)
            }

            await takes.moveTakeIntoBlockBelow(blockID: blockID, variantID: third)
            try #require(try h.storeSlots().count == 4, "premise: the move made the block below")
            try deliver()
            await pumpUntil(window) { h.model.index.entries.count == 4 }
            try #require(h.model.index.entries.count == 4, "premise: Write shows the moved block")
            #expect(h.model.postWordCount == (try trueTotal(h)), "6 + 13 + 15 + 6 after the move")

            #expect(try h.session.undoStack.undo(with: h.session.operations) == "Move Take into a Block")
            try #require(try h.storeSlots().count == 3, "premise: the undo took the block back")
            try deliver()
            await pumpUntil(window) { h.model.index.entries.count == 3 }
            try #require(h.model.index.entries.count == 3, "premise: Write shows the undo")
            #expect(h.model.postWordCount == 27,
                    "6 + 15 + 6 at once — the sighting's \"12w in note\" is this line red")
            #expect(h.model.postWordCount == (try trueTotal(h)))
        }
    }

    /// The Takes bar's total, the brief's named bar: recounted per projection
    /// with no live arm, so GREEN on both sides by design (a guard, not a red).
    @Test func theTakesBarsNoteTotalIsTrueAfterTheUndo() async throws {
        try await withEditor(seedBlocks: Self.note) { h in
            let (blockID, third) = try fanBlockOne(h)
            let suite = "u6-bar-\(UUID().uuidString)"
            defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
            let takes = try panel(h, blockID, suite)
            defer { takes.teardown() }
            let fresh = { try h.database.read { try Queries.takesProjection($0, post: h.postID) } }
            takes.adopt(try fresh())
            await takes.moveTakeIntoBlockBelow(blockID: blockID, variantID: third)
            takes.adopt(try fresh())
            #expect(TakesBottomBar.wordCounts(for: takes).note == "40w note")
            _ = try h.session.undoStack.undo(with: h.session.operations)
            takes.adopt(try fresh())
            #expect(TakesBottomBar.wordCounts(for: takes).note == "27w note")
        }
    }

    /// The panel's receipt for the move stands while the moved block does and
    /// goes with the undo that takes it back. RED on the pre-fix tree: the
    /// receipt stays after the undo.
    @Test func thePanelsReceiptForTheMoveGoesWithItsUndo() async throws {
        try await withEditor(seedBlocks: Self.note) { h in
            let (blockID, third) = try fanBlockOne(h)
            let suite = "u6-receipt-\(UUID().uuidString)"
            defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
            let takes = try panel(h, blockID, suite)
            defer { takes.teardown() }
            let fresh = { try h.database.read { try Queries.takesProjection($0, post: h.postID) } }
            takes.adopt(try fresh())
            await takes.moveTakeIntoBlockBelow(blockID: blockID, variantID: third)
            takes.adopt(try fresh())
            try #require(takes.status?.isRefusal == false
                         && takes.status?.text == TakeStructureCopy.movedNote(takes.archivedRoad),
                         "premise: the move's receipt")
            takes.adopt(try fresh())
            #expect(takes.status != nil, "the receipt stands while the moved block does")
            _ = try h.session.undoStack.undo(with: h.session.operations)
            takes.adopt(try fresh())
            #expect(takes.status == nil, "the undo took the block back, so its receipt goes too")
        }
    }
}
```

**The nit's fix (drafted; `Features/Takes` only — the fence's).** The receipt is true only while a block it names stands; a projection without any of them clears it. State-derived (P-4: no broadcast), ∝ the slots `adopt` already walks (P1), and it also covers the moved block leaving by any other road (a client's `delete_block`, a sync apply).

```swift
// TakesViewModel.swift, beside statusSlot:
    /// The blocks a take↔block receipt says now stand (the move's one, the
    /// conversion's run): the receipt is true only while one of them is on the
    /// page, so a projection without any of them clears it (`adopt`).
    @ObservationIgnored private var receiptBlockIDs: Set<String> = []

    /// A receipt that stays true only while one of `blockIDs` stands.
    func setReceipt(_ message: String, whileStanding blockIDs: Set<String>) {
        statusSlot = .receipt(message)
        receiptBlockIDs = blockIDs
    }
// …and `setReceipt(_:)`, `setRefusal(_:)`, `clearStatus()` each also set
// `receiptBlockIDs = []` (every other status write ends the keyed receipt).
// In `adopt(_ new:)`, after the projection is stored:
        if !receiptBlockIDs.isEmpty,
           !new.slots.contains(where: { receiptBlockIDs.contains($0.blockID) }) {
            clearStatus()
        }

// TakesStructureController.swift:
//   moveTakeIntoBlockBelow:
            model.setReceipt(TakeStructureCopy.movedNote(model.archivedRoad),
                             whileStanding: [result.block.id])
//   turnTakesIntoBlocks:
            model.setReceipt(TakeStructureCopy.convertedNote(
                blocks: result.converted.count, skippedBlanks: result.skippedBlankTakes),
                whileStanding: Set(result.converted.map(\.block.id)))
```

(At apply time: confirm `statusSlot` has no other writer than the three doors; read `adopt(_:)` whole for where the clause sits; Write's own move receipt — `EditorSurfaceController`'s `showReceipt(TakeStructureCopy.movedNote(.write))` — rides the one status seam, which the undo's "Undid: …" receipt replaces (READING; the walk row checks it).)

**Red-on-old plan (hosted, the window):** the fix product; R3 = the VX-739 guard revert (`EditorViewModel.updateCaretContext`'s `if !suppressEditProcessing,` → `if`; a throwaway product, never committed) — `undoingMoveTakeLeavesWritesTotalTrue` predicted red by name at "27 at once" on both cases; R4 = the receipt clause in `adopt` removed — `thePanelsReceiptForTheMoveGoesWithItsUndo` red by name. If the Write pin is RED ON THE TIP (the prediction wrong), I stop and RETURN with the trace before building anything for it.

## APPLY PLAN — one motion at the holds' lift (A-1170-25; nothing here has run)

At "WORKTREE YOURS": `git pull`, `git status` clean (else STOP — another writer). Then, each commit pushed after `git pull --rebase`, each message `Part of VX-<member>` with the mechanism and the pin:
- **A1 (VX-1194) pins:** the three `TakeStructureTests` tests + `aWhitespaceTakeIsBlankOnBothForms`.
- **A2 (VX-1194) the rule:** `StoredText.isBlank`; the two operations and their doc lines; the three pointers.
- **A3 (VX-650) pin:** `Tests/VariorumCoreTests/UnmadeBlockTrashTests.swift`.
- **A4 (VX-650) the clause:** `Queries/Trash.swift`'s block arm + the doc bullet.
- **A5 (VX-651) the guard and the nit's pin:** `App/Variorum/VariorumTests/MoveTakeUndoCountTests.swift`.
- **A6 (VX-651) the nit:** `TakesViewModel` (`receiptBlockIDs`, `setReceipt(_:whileStanding:)`, the three status writers, the `adopt` clause) + `TakesStructureController`'s two receipts.
- Reverts, each NAMED in LIVE STATUS before it starts, a working-tree edit only, restored with `git restore --staged --worktree <file>`, `git diff` empty after: R1 (the two `isBlank` uses in `Operations+TakeStructure.swift` → `isEmpty`), R2 (the Trash clause removed) — headless; R3 (the VX-739 guard: `EditorViewModel.updateCaretContext`'s `if !suppressEditProcessing,` → `if`) and R4 (the `adopt` clause removed) — product folders only, built then restored at once.

At "COMPILES FREE":
1. **Headless core loops** (`swift test --filter`): `TakeToBlockBelowTests`, `TakesToBlocksTests`, `BlockTakesProjectionTests`, `MCPTakeToBlockActsTests`, `UnmadeBlockTrashTests` (if (b) is ruled), the Trash family (`TrashAndArchiveTests`, `EmptyBlockSweepTests`, `TrashSearchTests`, `TrashObservationP2Tests`, `TrashLineageP1Tests`, `TrashBulkTransitionTests`, `PurgeOpsTests`, `ReadLayerP1Tests`), the MCP family (`MCPTakeToBlockServerTests`, `MCPEditServerTests`, `MCPPassageActsServerTests`, `MCPHerEditorServerTests`, `MCPTwoStoreCatalogServerTests`); R1 and R2 red by name, restored green. Then the whole core package once, width-capped (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test`) — the unit's acceptance names it and A-1170-8 puts the core package on the gate.
2. **Hosted products, headless:** FIX (`DerivedData/vx1170-u6`), R3 (`vx1170-u6-r3`), R4 (`vx1170-u6-r4`), each a fresh folder; the lockfile checked after each.
3. **ONE window plan** (written into this record before READY): the new hosted suite on FIX (all green) and on R3 / R4 (red by name as above); `WriteWordCountFlipTests`, `TakesBarAndFacesTests`, `TakeStructureDoorTests`, `WriteTakesPanelRoutedTests`, `MCPWireRefusalSweepTests`, `MCPEditFacesTests`, `TutorialMCPChapterTests`, the Trash face suites (named at apply time), on FIX; no phone suite unless C-U6-1 changes `Shared/`. Not timing-sensitive (no QUIET asked).

## WINDOW PLAN (written before the hosted builds; nothing in it has run)

**(0) Before the products, headless (no stage):** the two per-product width-capped core runs (MCP, then core), their result lines quoted here.

**(1) Products** — each `xcodebuild -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/<folder> -disableAutomaticPackageResolution build-for-testing` from `App/Variorum/`, ONE at a time, a FRESH folder each (never a clone), `git status --porcelain` after each (the lockfile trap):
- `vx1170-u6` — FIX: the branch tip with A1–A6 (its SHA said at READY).
- `vx1170-u6-r3` — R3: FIX with `EditorViewModel.updateCaretContext`'s `if !suppressEditProcessing,` → `if` (VX-739's guard reverted; a working-tree edit, restored with `git restore --staged --worktree` the moment the build ends, `git diff` empty).
- `vx1170-u6-r4` — R4: FIX with `TakesViewModel.adopt`'s receipt block removed (same discipline).

**(2) Legs** (`test-without-building`, `-only-testing:VariorumTests/<Type>` per type, a zsh ARRAY with its count, a fresh result bundle each, every run through `Tools/assert-tests-ran`; the NORMAL host; no knob):
- **H1 — FIX, 22 types:** `(MoveTakeUndoCountTests WriteWordCountFlipTests TakesBarTakeCountTests TakesPanelBlockLabelTests TakeMovedReceiptWordingTests TakesProseFaceTests TakeToBlockDoorTests CopyAllTakesDoorTests WriteTakesPanelRoutedCommandTests MCPWireRefusalSweepTests MCPEditFacesTests TutorialMCPChapterTests IAAndTrashShapeTests LifecycleFacesTests TrashBookNotesTests TrashEmptyBlockSweepTests TrashMultiSelectTests RecoveryDoorsTests TrashFirstPaintTests TrashListingRestartTests TrashMessageBandTests SnippetGroupTrashTests)`. Predicted: all pass, no known issue. **A red `undoingMoveTakeLeavesWritesTotalTrue` here is a STOP (A-1170-25):** I return with the trace before anything is built for it.
- **H2 — R3, 2 types:** `(MoveTakeUndoCountTests WriteWordCountFlipTests)`. Predicted RED: `undoingMoveTakeLeavesWritesTotalTrue` both cases (12 for 27 after the undo) and VX-739's own `flippingATakeTwiceKeepsTheNotesWordCountTrue` (the control); green: the bar twin, the receipt pin, VX-739's typing guard. A green `undoingMoveTakeLeavesWritesTotalTrue` on R3 means the pin does not reach the class — said plainly, and VX-651's closing evidence is then the walk alone.
- **H3 — R4, 1 type:** `(MoveTakeUndoCountTests)`. Predicted RED: `thePanelsReceiptForTheMoveGoesWithItsUndo` only (its last line).

**(3) Forced/reverted:** R3 and R4 only, as above; nothing forced.

**(1′) As built (the second session):** FIX = `ffc1848ff` in `DerivedData/vx1170-u6`; R3 and R4 = that tree with their one named revert each, in `DerivedData/vx1170-u6-r3` and `vx1170-u6-r4` (LIVE STATUS row 4 has each build's line).

**(2′) Expected totals** (`--expect-at-least`, the `@Test` functions each named type holds, counted in the source — every type is top-level and has no extension elsewhere; a parameterized test runs more cases than this floor): H1 ≥ 171 (MoveTakeUndoCountTests 3 · WriteWordCountFlipTests 2 · TakesBarTakeCountTests 2 · TakesPanelBlockLabelTests 2 · TakeMovedReceiptWordingTests 5 · TakesProseFaceTests 2 · TakeToBlockDoorTests 9 · CopyAllTakesDoorTests 6 · WriteTakesPanelRoutedCommandTests 38 · MCPWireRefusalSweepTests 3 · MCPEditFacesTests 4 · TutorialMCPChapterTests 8 · IAAndTrashShapeTests 22 · LifecycleFacesTests 11 · TrashBookNotesTests 3 · TrashEmptyBlockSweepTests 7 · TrashMultiSelectTests 13 · RecoveryDoorsTests 18 · TrashFirstPaintTests 4 · TrashListingRestartTests 5 · TrashMessageBandTests 2 · SnippetGroupTrashTests 2); H2 ≥ 5; H3 ≥ 3.

**(2″) The invocation, per leg** (from `App/Variorum`, the claim held): `R=<fresh>.xcresult`; `only=(-only-testing:VariorumTests/<Type> …)` with `print ${#only}` stated; `xcodebuild test-without-building -scheme Variorum -destination 'platform=macOS' -derivedDataPath DerivedData/<product> -resultBundlePath "$R" "${only[@]}" 2>&1 | tee "$LOG"`; `print -r -- "xcodebuild exit: ${pipestatus[1]}"`; `../../Tools/assert-tests-ran "$R" "$LOG" --expect-at-least <N>`. Before and after each leg: `uptime`, zero instances by path, the count of new `~/Library/Logs/DiagnosticReports/Variorum-*.ips`, `pgrep -fl "Problem Reporter"`. A red leg's log goes to the main checkout's `App/Variorum/DerivedData/vx1170-evidence/`.

**(4) Minutes:** H1 about 6, H2 about 2, H3 about 1.5, plus launches — about 11 in all.

**(5) QUIET:** not asked — no leg reads a landing's pace (the counts and the receipt are settled reads behind bounded polls).

## WINDOW RESULT (MEASURED; the claim `vx-1170`, 03:24:30–03:27:21, dec11's GO; the normal host; no knob; each leg a fresh result bundle through `Tools/assert-tests-ran`)

Before the window (03:24:40): zero instances by path, 2 `Variorum-*.ips` already present (the newest 02:34, before the window), no Problem Reporter, load 5.08. Each leg's check after it read the same: zero instances, still 2 `.ips` (no new one), no Problem Reporter. No "Restarting after unexpected exit" in any leg.

- **H1 — FIX (`ffc1848ff`, `vx1170-u6`), 22 types**, 03:24:44–03:25:40 (load 4.83 → 3.79): "✔ Test run with 171 tests in 22 suites passed after 38.601 seconds." — `assert-tests-ran` GREEN, 171 executed of the 171 the named types hold (from the bundle), 0 skipped, 0 failed, no known issue. `undoingMoveTakeLeavesWritesTotalTrue(mounted:)` "with 2 test cases passed"; `theTakesBarsNoteTotalIsTrueAfterTheUndo` and `thePanelsReceiptForTheMoveGoesWithItsUndo` passed. As predicted; the A-1170-25 stop did not fire.
- **H2 — R3 (`vx1170-u6-r3`, VX-739's guard reverted), 2 types**, 03:25:52–03:26:21 (load 3.35 → 3.64): "✘ Test run with 5 tests in 2 suites failed after 0.568 seconds with 12 issues." — `assert-tests-ran` RED (1), 5 executed, 3 passed, 2 failed, 0 skipped. Failing, exactly the two predicted: `undoingMoveTakeLeavesWritesTotalTrue(mounted:)` both cases, 4 issues (`MoveTakeUndoCountTests.swift:130` "postWordCount == 27" read **12**, and `:132` against the oracle); the control `flippingATakeTwiceKeepsTheNotesWordCountTrue(mounted:)` both cases, 8 issues (`WriteWordCountFlipTests.swift:153/155` read 12 for 11, `:164/166` read 9 for 8). Green, as predicted: the bar twin, the receipt pin, VX-739's typing guard `aWordTypedIntoABlockMovesTheTotalAtOnce`. The pin reaches the class: the reading is the sighting's number.
- **H3 — R4 (`vx1170-u6-r4`, the receipt block removed), 1 type**, 03:26:35–03:27:15 (load 3.96 → 16.30, another effort's build starting): "✘ Test run with 3 tests in 1 suite failed after 0.476 seconds with 1 issue." — `assert-tests-ran` RED (1), 3 executed, 2 passed, 1 failed, 0 skipped. Failing, the one predicted: `thePanelsReceiptForTheMoveGoesWithItsUndo` at its last line (`MoveTakeUndoCountTests.swift:177`, `takes.status == nil`). Green: the Write total pin (both cases), the bar twin.

Not in the window, so not hosted-verified: the C-U6-1 sentence (not built), the phone (no `Shared/` file changed), and the walk rows (the acceptance walk's).

## Walk rows (for the acceptance walk; both voices where the surface has a face)

- **U6-W1 (VX-1194):** a block whose second take holds only spaces and a line break; ⌥⌘⏎ on that take from the Takes board's card and from Write's panel → the refusal in words, nothing minted.
- **U6-W2 (VX-1194):** a block with one worded take, one whitespace take and one empty take beside the shown take; ⇧⌥⌘⏎ → one block made; the receipt says 2 blank takes were left alone.
- **U6-W3 (VX-650):** ⌥⌘⏎ on a worded take, then ⌥⌘Z; open the Trash → no "block" row for the un-made block (and none newer from the walk); the note's tray empty.
- **U6-W4 (VX-651):** Write, the sighting's note (6 + 15 + 6, two more takes on block 1); the panel's Move Take on the third take → the bar reads 40w in note; ⌥⌘Z → 27w in note at once, and the panel's receipt line gone.

## Proposed contract lines (for the orchestrator to land; I edit no canon)

- **OperationContracts, "The split taxonomy", `takeToBlockBelow / takesToBlocks`:** "`takesToBlocks` does the same, in fan order, for every other active take that holds text, each new block below the one before: the take the slot shows stays, empty takes are skipped and counted, archived takes stay." → "`takesToBlocks` does the same, in fan order, for every other active take that holds text — a take of only spaces or line breaks holds none (VX-1194) —, each new block below the one before: the take the slot shows stays, blank takes are skipped and counted, archived takes stay." And in its refusals: "an empty one (`emptyTakeCannotBecomeABlock`)" → "a blank one — empty, or only spaces or line breaks (`emptyTakeCannotBecomeABlock`)".
- **OperationContracts, "Structural undo and redo"** (only if Q-U6-650 rules (b)): "A block the operation minted vanishes with the undo when untouched, and goes to the note's tray when a take of it was edited or added since." → "A block the operation minted vanishes with the undo when untouched — no tray row and no Trash row (VX-650) — and goes to the note's tray when a take of it was edited or added since."
- **MCPSpec, THE STRUCTURAL ACTS, `take_to_block`:** "`take_id` (that take becomes a block right below its block, the answer naming the take the block now shows, `shown_take_id`) · `block_id` (every other take holding text becomes a block below it in fan order, the shown take staying, `skipped_blank_takes` counting the empty ones)" → "`take_id` (that take becomes a block right below its block — a blank take, empty or only spaces or line breaks, refusing in her door's words —, the answer naming the take the block now shows, `shown_take_id`) · `block_id` (every other take holding text becomes a block below it in fan order, the shown take staying, `skipped_blank_takes` counting the blank ones — empty, or only spaces or line breaks (VX-1194))".
- AppSpec §9's one line for the pair ("each source take is archived there…") stays true; no change.

## FOR THE ORCHESTRATOR

**All four answered by A-1170-25** (F-U6-1 full; Q-U6-650 (b); C-U6-1 held for her; VX-651 closes on VX-739, guard pinned; the A21 edge to the closeout's triage). As asked:

1. **F-U6-1 (fence):** may the one blank rule live in `Domain/StoredText.swift`, with the three existing inline spellings (`MCPWriteTools+Edit.swift`, `Operations+MCPEdits.swift`'s replace form, `MCPWriteTools+Passages.swift`) pointed at it? Default drafted: yes, all four (behaviour-identical). The alternative: the predicate and the two operations only.
2. **Q-U6-650 (RETURN):** (b) as drafted, (a), or (c) — above. (b) writes `Queries/Trash.swift` (Wings' read surface, S-5).
3. **C-U6-1 (her bundle):** "That take is empty — …" → "That take is blank — …"? Built only on her word (it touches `Shared/` and the phone's twin).
4. **VX-651's premise:** the bar of the sighting is Write's and the deficit was the middle block's 15 words; the mechanism is VX-739's, fixed on main since the sighting. If the window reads the Write pin green on the tip and red on R3, VX-651 closes as fixed by VX-739 with this unit's pin as its guard — nothing of mine fixes it (the record says HOLLOW for this unit). The ticket's title words "the moved block's words" are the walk's misreading.
5. **Seen, not this unit's:** the clipboard door's count (`Queries.blockTakes` → `exportAlternates`, `!workingText.isEmpty`) still counts a whitespace take while the conversion now skips it — AR-1 kept the clipboard and the export as one rule, and the export format is not this ticket's; the two halves of her A21 then disagree on a whitespace take. And the empty-block sweep's R-828-1 reading counts a whitespace-only take as "worded" (by ruling). Neither is built here.

6. **VX-1018 sighted again** (01:45, the whole width-capped package run on this branch): the MCP test product hung idle with a reader blocked in `MCPSocketTransport.readLines` and `MCPReaderAfterCloseTests`' reused-number test unfinished — the ticket's own shape (CLAUDE.md: a sighting reopens the ticket or mints its successor the same day — yours to do on the board). The sample is in the session scratchpad (`u6-mcp-hang.sample`), not the repo.
7. **No third sighting.** The MCP product, run alone and width-capped at 02:52 on the same code, finished in 34.7 s with every test passed (row 4): the stall did not recur, so VX-1018 gains a clean run beside its second sighting, not a third.
8. **Closing dispositions, for the closeout:** VX-1194 FIXED (pins `cb67135ed`, fix `27b0101f7`, red on R1 by name); VX-650 FIXED (pin `732c7c0d4`, the clause `e9fd698c1`, red on R2 by name); VX-651 the count HOLLOW for this unit — FIXED BY VX-739 (`2b2606aa7`), guarded by `undoingMoveTakeLeavesWritesTotalTrue` (`66112725c`; red on R3 at 12 for 27) — and the receipt nit FIXED (`99b3e10d3`; red on R4 by name). The proposed contract lines above stand as written; C-U6-1 waits in her bundle; the A21 whitespace edge (item 5) waits for the closeout's triage.

## What I did not verify

The core side is MEASURED headless (LIVE STATUS rows 1–2: the pins red on the pre-fix tree by name and green on the fix, R1 and R2 red by name and restored); the whole core package is MEASURED green as its two products (row 4); the hosted side is MEASURED in the window (WINDOW RESULT). Not verified: the walk rows (not walked — the run's acceptance walk); a hosted read of the walk's own panel-in-Write receipt road beside Write's "Undid: …" (READING, piece 3's apply note); the phone's suites (no `Shared/` file changed, none run). The four VX-601 Trash rows aged out of the window on about 2026-11-27 and cannot be re-read; the phone's doors were read only where they call the operations.
