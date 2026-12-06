# INV-746 — the Takes board soak (VX-746) against VX-982's diff

Part of VX-1233 (the Dec 5 sitting). The brief is `notes/plans/vx-1233-dec-5-sitting.md`, INV-746 BRIEF. An investigation: nothing here is a fix, and no tracked source or test file changes. Probes live only under the ignored `App/Variorum/VariorumTests/scratchpad/` of the investigator's own build trees and in their DerivedData.

**Not done (kept current):** nothing hosted has run — every MEASURED line below cites an earlier run's record or log, never a run of this unit. The window legs are PENDING the orchestrator's stage claim.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md + canon, the sitting record whole, the resiliency protocol, VX-736's gate, vm-260's whole-Mac line, VX-982's record: FOR A LATER READER + the merge gate + the TakesViewModel members, VX-984's FOR A LATER READER + R-984-6, `TakesBoardSoakTests.swift` whole, `TakesViewModel.swift` whole and VX-982's diff to it) | DONE |
| 2 | Step 1 — the static trace (below) | DONE (this commit) |
| 3 | Step 2 — the window plan and its probe design | IN-PROGRESS |
| 4 | Step 2 — the window products, built headless | NOT STARTED |
| 5 | The window (orchestrator's GO) | NOT STARTED |

**Evidence classes, as used throughout:** TRACED = read in code, hop by hop, with the file and line; MEASURED = read off a named run's log or record; READING = a hypothesis not yet proven. A reading is never a finding.

## STEP 1 — THE STATIC TRACE

All line numbers are at `origin/main` `fa358e3cf` (which contains VX-982's merge `12ab7cea2`), read in the detached tree `~/dev/variorum-vx-1233-soak`.

### 1.1 What `:168` asserts

`TakesBoardSoakTests.checkInvariants` invariant 5 (`TakesBoardSoakTests.swift:161-170`), run after EVERY action:
- `count` — for each block, the number of `PaneTextView`s in the hosting view's subtree whose identifier is `pane:mini|<variantID>` (`identifiedPanes`, `:72-80`; the identifier is stamped by `PaneSurfaceView.applyIdentity`, `PaneSurface.swift:1636-1639`), grouped by the block `blockID(of:)` finds for that variant in `model.projection` (`:93-99`). So `count` is what the board last RENDERED.
- `fanCount` — `model.projection.fans[block]?.count` at the instant of the check (`:167`). So `fanCount` is what the model HOLDS now.
- Both read the one `projection`, which changes only in `TakesViewModel.adopt` (`TakesViewModel.swift:523-550`). There is no await between the two reads: the check is synchronous. They disagree only when `adopt` has run since the hosting view last rendered — the render and the model are a step apart.
- Only blocks that render minis are checked: "mini" is the role of a fan card in the margin rail (`TakesBoardView.swift:1599`, inside `railCards`), the carousel and the slot split (`pagedTakesRow`, `:1664`), all via `miniPaneSurface` (`:1878-1886`). The stack style renders "card" panes and is not checked here. Each strip is an EAGER `HStack` inside a horizontal `ScrollView` (`:1583-1584`, `:1661-1662`) — every card of a bloomed block is built, none lazily.
- The fans in the soak only ever GROW (no archive or delete is driven; see 1.2), so a disagreement can only read `count < fanCount`. Every recorded message is exactly that: "block 0001 strips 4 cards for a fan of 5" (VX-282's record `notes/plans/fixes/vx-282-editor-notes-fixes.md:3213`, phase 18k's `notes/plans/phase-18k-runtime-hygiene.md:4148`, VX-601's `notes/plans/fixes/vx-601-run-takes-editor-quick-fixes.md:2033`).

### 1.2 Seed 21's sequence, replayed

The action script and `remountAt` are built BEFORE the loop from `SeededGenerator(seed: 21 &+ 99)` (`:247-324`), so they are fixed. Replayed headless by running the test's own script-building lines against the same SplitMix64 (`EditorTestSupport.swift:37-46`) and the standard library's `randomElement`: 24 steps, the remount before step 20. During the loop the same generator also draws for targets: `blocks.randomElement` (block picks — independent of the board) and, in `randomVariant()`, `fan.randomElement` over `model.projection.fans[block]` (`:251-260`) — every block has a fan entry (`Queries.activeFans`, `TakesQueries.swift:141`), so each draw consumes one value whatever the fan's size, but WHICH take it picks depends on the fan's size at that instant. Under load the projection can lag, so the variant targets after a lag can differ from the alone run; the action list and the block picks cannot (TRACED).

The alone timeline (projection current at every draw; m1 is the first block, three takes at the start; m2 two; m3 one):

| Step | Action | What it does (alone) | Style · open fans · fan sizes m1/m2/m3 |
|---|---|---|---|
| 0 | focus | ring → m2's second take | stack · — · 3/2/1 |
| 1 | type | into m2's take (500 ms debounce) | |
| 2 | choose | m3 | |
| 3 | expand | open m1 | stack · m1 |
| 4 | branch | m3 → 2 takes | 3/2/2 |
| 5 | style | → margin grid (the rail ENGAGES: the glide's one animation in steps 5–17) | grid · m1 |
| 6 | blank | m1 → 4 takes | 4/2/2 |
| 7 | blankChoose | m2 → 3 takes, chosen, bloomed; ring parks | grid · m1, m2 · 4/3/2 |
| 8 | adopt | save choices as a lens, adopt it | |
| 9 | page | m2's rail | |
| 10 | focus | ring → m1 | |
| 11 | focus | ring → m3's first take | |
| **12** | **type** | **into m3 — her words sit in the 500 ms debounce** | |
| **13** | **blank** | **m1 → 5 takes** | **grid · m1, m2 · 5/3/2** |
| **14** | **expand** | **close m2** | **grid · m1 · 5/3/2** |
| **15** | **focus** | **ring → m1's newest take (migrates off m3: a flush)** | |
| 16 | blank | m1 → 6 | 6/3/2 |
| 17 | branch | m1 → 7 | 7/3/2 |
| 18 | closeAll | rail disengages | grid · — |
| 19 | expand | open m3 | grid · m3 |
| 20 | (remount) expand | open m1 | grid · m1, m3 |
| 21 | type | no live pane — a no-op | |
| 22 | closeAll | | |
| 23 | style | → slot split | |

A fan of 5 exists only for m1 and only at steps 13–15 (TRACED by the replay: m2 never exceeds 3, m3 never 2). The recorded reds — VX-282's "[seed 21 step 14 expand] block 0001 strips 4 cards for a fan of 5" and phase 18k's "[seed 21 step 15 focus] …" — are the two checks right AFTER step 13's check. That block `0001` is m1 is TRACED by the fan size; that its id ends `0001` (the first block minted after the post) is a READING consistent with it. VX-982's own gate recorded only "Expectation failed: count == fanCount" at `:168` (`notes/plans/fixes/vx-982-editor-take-panel-fixes.md:1655`); its message text (step, counts) is in no record and its log is gone with its worktree — **NOT SHOWN** which step it red at.

### 1.3 The mechanism the messages point at

Hop by hop, on the alone timeline:
1. Step 12, `type`: `paneEdited` (`TakesViewModel.swift:1208-1226`) records m3's text into the post's one `AutosaveCoordinator`; the coordinator schedules a flush after a WALL-CLOCK `Task.sleep` of 500 ms (`AutosaveCoordinator.swift:127, 155-161`). From here `isDirty` is true (`:110`). TRACED.
2. Step 13, `blank`: `newBlankTake` → `session.runner.run { newBlankVariant }` with no flush (`TakesViewModel.swift:2052-2062`). The store now holds m1's fifth take. TRACED.
3. The observation delivers the new projection to `deliver` → `applyProjection` (`:441-476`), whose policy, once loaded, DEFERS while the coordinator is dirty — `if busy { return .deferUntilClean }` (`EditorProjectionEngine.swift:153-154`) — so `deferredProjection` holds it and `projection` still has m1 at 4. Step 13's check therefore reads 4 against 4: green. TRACED.
4. The adoption waits on the debounce: ~500 ms after step 12, `flushNow` writes m3's text, then `notifySettled` (`AutosaveCoordinator.swift:202-211`, observers at `:104-107`) → the model's `onSettled` (`TakesViewModel.swift:76-79`) → `applyPendingIfClean` → a fresh read in a new `Task` (`:499-519`) → back on the main actor, `applyProjection(fresh)` → `adopt` → `projection` now has m1 at 5. At step 15 the `focus` migrates the ring off m3, whose `.migrated` arm starts the same flush itself (`:772-774`) if the debounce has not fired. TRACED.
5. The soak's settle is TURN-counted: three turns of `layoutSubtreeIfNeeded` · `layoutIfNeeded` · `displayIfNeeded` · a 30 ms run-loop pump · `Task.yield` · a 15 ms `Task.sleep` (`TakesBoardSoakTests.swift:44-57`), then the synchronous check (`:349-350`). The adoption in hop 4 is paced by the wall clock and by off-main reads, and lands on the main actor whenever its turn comes. If it lands after the last moment the hosting view renders and before the check runs, the check reads m1's fan at 5 against the 4 cards rendered from the old projection — the recorded message, at step 14 or 15 exactly. The hops are TRACED; **which moments in a turn actually render the hosting view in the test host** (the explicit layout calls only, or also the run loop's own display pass during the pump and the sleep), and so how wide the losing window is, is a READING — the window plan measures it.
6. Why alone is green and the whole target is not: outside the whole target the adoption has always landed where it was rendered before the check (phase 18k: 22 executions alone, under 12 `yes` processes, after the widening leaker and after 49 preceding suites, 0 reds; every solo re-run at a gate since, green). Inside the whole target the steps run on a busier main actor (MEASURED in VX-1151's post-VX-982 whole-Mac log: the board soak's two cases 14.204 s, the suite 30.614 s; seed 21's case logged from 08:20:47.47 to 08:20:53.57; VX-736's gate recorded "both seeds green alone (9.6 s)" without saying whether that is the test or the suite, so no ratio is claimed), and the phase of the wall-clock adoption against the turn-counted checks moves with the step period. That the step period moves the phase is TRACED (the two clocks); that whole-target load opens the losing window is a READING.

This is the reading phase 18k recorded ("a realization-timing race, marked as reading"), now with its hops named: the delay is the deferral behind step 12's typing, not a lazy realization (the strip is eager — 1.1).

### 1.4 VX-982's diff against the soak's road, hunk by hunk

`git diff ea1651659 12ab7cea2 -- App/Variorum/Variorum/Features/Takes App/Variorum/Variorum/Surface`, plus the shared files the road passes through:

| Hunk | Verdict | Why (evidence class) |
|---|---|---|
| `TakesViewModel.paneEdited` — the snapshot from `shownTextIfKnown`, `basedOn: shown` | ON the road (step 12 types), **behaviour identical there** | `shownText(v, s)` is defined as `shownTextIfKnown(v, s) ?? s` (`PaneTextAuthority.swift:282-284`); the two forms differ only when the projection lacks the take AND the pane holds nothing for it. The soak types only into `focusedPane`, whose take came from the projection (`randomVariant`, `:251-260`) or a cell that rendered it (`paneRendered`, `TakesViewModel.swift:871-876`), and `focus` set `liveHeld` from the projection (`:758`); so `shown` = `liveHeld`, non-nil, the same value the old code passed. Same cost, same text, same snapshot, same debounce. TRACED |
| `archiveTake`, `setTakeLocked(locked: true)`, `deleteTake`, `toggleSeal` — the flush first (`landTypingBeforeFreezingATake`) and its refusal | OFF | The soak drives none of them: `perform`'s arms are focus, type, choose, expand, expandAll, closeAll, branch, blank, blankChoose, style, adopt, page (`TakesBoardSoakTests.swift:264-309`), and none of the model methods those call reaches the four doors (`choose` → `run`; `branchTake` → `runCopying`; `newBlankTake` and `newBlankTakeAsChosen` → `runner.run`; `setFanStyle`, `adoptLens` → `run`; `saveCurrentChoicesAsLens` → `runner.run`; the expansion and paging doors → the layout; `teardown` → a flush). The brief's premise that "the soak drives those doors" does not hold. TRACED |
| `flushPendingText`'s refusal sentence → `OpsRefusalCopy.unsavedChanges` | OFF | Wording; no soak action calls `flushPendingText`. TRACED |
| `presentBlockHistory` (three history doors routed through one helper) | OFF | No soak action requests history. TRACED |
| `writePanelBlockID`'s doc comment | OFF | Comment only. TRACED |
| `PaneTextAuthority.liveEdits` (bumped in `bufferEdited`) | ON the road (step 12), **no new effect** | `authority` is one observed stored property; `bufferEdited` already wrote `buffers` and `liveHeld` in the same mutation, so the observation it fires is the one it always fired. TRACED |
| `confirmsOutsideWrite(editsAtSuspicion:)` and `OutsideWriteConfirmation`'s capture | OFF in seed 21's steps 12–15 | Reached only from a suspicion (`adopt` → `endRingIfWrittenFromOutside`, `TakesViewModel.swift:569-572`), which needs a delivery carrying stored words for the ring's own take that differ from what the pane holds with nothing pending (`PaneTextAuthority.swift:225-236`). At steps 12–15 the ring's takes are m3's (its own typing lands as the words it holds) and then m1's newest (unchanged): no suspicion. TRACED for the alone timeline; under a lag that changes step 15's target take, still no outside write exists in the soak. TRACED |
| `TakesBoardView`: `.exportBlock, .adjacentBlock` → `return false` | OFF | Routed commands; the soak routes none. TRACED |
| `TakesBoardView` + `TakesRailGlide.swift`: the header's control line and the article column now lay out through `TakesRailGlideColumn` (two `.transaction` closures, a `GeometryEffect`, a DEBUG oracle note per draw) | ON the RENDER road at every step; **animating only when `railEngaged` flips** | `railEngaged` is margin grid with an open fan (`TakesBoardView.swift:1010-1019`; `followTheScroll` is false here — no `ThemeStore` in the soak's bare host, `AppearanceQueries.swift:30`). Per the replay it is true from step 5 through step 17, so the 0.2 s glide (`PostDetailView.swift:262`) last started at step 5 and cannot be running at steps 12–15. The rail's cards sit inside the column's content, which drops the glide's animation (`TakesRailGlide.swift:146-150`), so even a glide never animates a card's insertion. TRACED. Whether the at-rest wrapper changes WHEN the hosting view renders (an extra transform layer around platform views, the oracle's lock per draw) — the only route by which this hunk could move the losing window — is a READING |
| `TakesBottomBar` (help text constant), `LensesBoardView` (routed arm) | OFF | Wording; a sibling board. TRACED |
| `CanvasViewModel.paneEdited` | OFF | The canvas soak, a different test. TRACED |
| `AutosaveCoordinator`, `EditorProjectionEngine`, `applyProjection` / `applyPendingIfClean` / `adopt`, `focus`, `toggleExpanded`, `newBlankTake`, the strips | not in the diff | Every hop of 1.3 is unchanged by VX-982. TRACED (`git diff --stat ea1651659 12ab7cea2` lists none of them) |

**The whole-target ORDER** (the second route to the odds). Hosted runs are serial (R-984-6), and the order is by file name, then declaration order within a file (MEASURED against VX-1151's whole-Mac log: e.g. `TakeStructureDoorTests.swift` runs `TakeToBlockDoorTests` then `CopyAllTakesDoorTests`; `TakesBarAndFacesTests.swift` runs its four suites in file order; the soak follows `TakesBarAndFacesTests.swift`). VX-982 added nine suites that run BEFORE the soak — `BookDeleteWithNotesFlushFirstTests`, `BookOwnFlushFirstTests`, `BookSealFlushFirstTests`, `CopyInFlushFirstTests`, `OutsideWriteConfirmationRaceTests`, `PaneEditsSinceSuspicionTests`, `PaneSnapshotIfKnownTests`, `TakeDoorFlushFirstTests` (twelve suites before the soak), and changed `BlockHistoryPaneTests` by five lines. None of the eight new ones creates a window, a hosting view or an observation loop (a grep of each file: zero `NSWindow(`, zero `NSHostingView`, zero `.start()`); `BlockHistoryPaneTests` closes both its windows. That they leave nothing running into the soak is a READING (no run has looked). The rest of VX-982's changed suites (`TakesRailGlideTests`, `UndoDoorFlushFirstTests`, `WriteTakesPanelRoutedTests`, `TutorialCurrencyTests`) run AFTER it.

### 1.5 The sightings before VX-982 — the same mechanism?

| Date | Run | Tree | Message | Source |
|---|---|---|---|---|
| 2026-09-25 | phase 18k finals, whole Mac run 2 of 2 | the 18k tree | `[seed 21 step 15 focus] block 0001 strips 4 cards for a fan of 5` | `notes/plans/phase-18k-runtime-hygiene.md:4145-4160` |
| 2026-10-14 | VX-282 merged-tip whole Mac | the VX-282 tree | `[seed 21 step 14 expand] block 0001 strips 4 cards for a fan of 5` | `notes/plans/fixes/vx-282-editor-notes-fixes.md:3213` |
| ~2026-10-27 | VX-601's run (VX-337's ticket text) | — | `block 0001 strips 4 cards for a fan of 5` (step not quoted) | `notes/plans/fixes/vx-601-run-takes-editor-quick-fixes.md:2033` |
| 2026-11-02 | VX-736 merge gate, whole Mac | main + VX-736 (no Takes-board code) | `count == fanCount` (`:168`) | `notes/plans/fixes/vx-736-hotfix-101.md:634` |
| 2026-11-28 | vm-260 whole Mac | main + vm-260 (no Mac Takes code) | "×1", text not recorded | `notes/plans/fixes/vm-260-phone-look.md:29` |
| 2026-12-03 | VX-982 merge gate, whole Mac, QUIET | `6c29ab35f` (VX-982) | `count == fanCount` (`:168`), text not recorded | `notes/plans/fixes/vx-982-editor-take-panel-fixes.md:1655` |

After VX-982 merged, three whole-Mac gates whose trees contain its code ran the soak GREEN: VX-1168's (`78c34aace`, `notes/plans/vx-1168-execution-plan.md:941` — its two reds were `DeadVocabularyTests` and VX-701), VX-984's (`ddd7919cf`, one red, VX-701's) and VX-1151's (the suite passed after 30.614 s in its log). MEASURED: on trees with VX-982's code the soak red in 1 of 4 whole-Mac runs. The pre-VX-982 denominator (whole-Mac runs since 2026-09-25) is in the dozens and is not counted here: the records' result lines mix core and Mac runs, so a rate would be invented.

**Can they share the mechanism?** Every hop of 1.3 predates VX-982 and is untouched by it (1.4), and the three pre-VX-982 messages that were recorded are exactly the steps the trace predicts (14 and 15, block m1, 4 for 5). So the pre-VX-982 sightings and the VX-982 gate's red CAN share one mechanism, and nothing in VX-982's diff adds a second cause on the soak's road: the four doors it changed are never pressed, the snapshot change is value-identical where the soak types, and the glide is still during the steps that can red (all TRACED). What is NOT shown: that the VX-982 gate's red was at step 14 or 15 (its text is lost), and whether VX-982's at-rest render wrapper or its earlier suites moved the odds (READINGS).

### 1.6 What the static trace shows about her question, and what it cannot

- **Mechanism: VX-982 did not change it (TRACED).** The red the soak can produce at `:168` comes from a pre-existing race between a wall-clock debounce and a turn-counted check, through code VX-982 did not touch; the parts of VX-982 that touch `TakesViewModel` are either never reached by the soak or reached with identical values. The flake is a property of the TEST (its settle is turn-counted while the adoption it checks is paced by a 500 ms wall-clock debounce) — it does not show a product defect: the board renders the fifth card on its next pass.
- **Odds: not shown.** Two routes remain open as READINGS: (a) the glide wrapper now sits on every render of the article column and header, at rest included; (b) the whole-target order gained nine suites before the soak. One red in four post-VX-982 whole-Mac runs, against an uncounted pre-VX-982 base, cannot tell them apart from chance.
- **What would show the odds:** a measurement of the losing window's width on each tree under the same conditions — the window plan below.

## STEP 2 — THE WINDOW PLAN

IN-PROGRESS (next commit): the legs, their prebuilt products and SHAs, the predicted reading of each before it runs, and their lengths.

## WHAT THIS UNIT NEEDS LOGGED IN THE SHARED WHOLE-TARGET RUNS

IN-PROGRESS (next commit).

## TREES AND DERIVEDDATA THIS UNIT CREATED (for the cleanup)

- `~/dev/variorum-vx-1233-soak` — detached worktree at `origin/main` `fa358e3cf` (created at the start of this unit).
