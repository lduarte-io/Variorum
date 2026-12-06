# INV-746 — the Takes board soak (VX-746) against VX-982's diff

Part of VX-1233 (the Dec 5 sitting). The brief is `notes/plans/vx-1233-dec-5-sitting.md`, INV-746 BRIEF. An investigation: nothing here is a fix, and no tracked source or test file changes. Probes live only under the ignored `App/Variorum/VariorumTests/scratchpad/` of the investigator's own build trees and in their DerivedData.

**Not done (kept current):** nothing hosted has run — every MEASURED line below cites an earlier run's record or log, never a run of this unit. The window legs are PENDING the orchestrator's stage claim.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md + canon, the sitting record whole, the resiliency protocol, VX-736's gate, vm-260's whole-Mac line, VX-982's record: FOR A LATER READER + the merge gate + the TakesViewModel members, VX-984's FOR A LATER READER + R-984-6, `TakesBoardSoakTests.swift` whole, `TakesViewModel.swift` whole and VX-982's diff to it) | DONE |
| 2 | Step 1 — the static trace (below) | DONE (`da63e2a8a`; corrections `787e8c068`, `ec2b020cc`, `c63f18ed5`) |
| 3 | Step 2 — the window plan and its probe design | DONE (`80e521b7d`) |
| 4 | Step 2 — the window products, built headless | DONE (`99643dadb`) — both arms `TEST BUILD SUCCEEDED`, the probe linked into each |
| 5 | The window (orchestrator's GO) | NOT STARTED — waiting for the orchestrator's claim; nothing hosted has run |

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
| 7 | blankChoose | m2 → 3 takes, chosen, bloomed; the ring (on m2's fan card since step 0) moves straight onto the new card — `revealTake` → `focus`, the fan column having no stable cell (`TakesViewModel.swift:3345-3368`) — possibly before the projection carries it | grid · m1, m2 · 4/3/2 |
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
| 21 | type | into whatever ring the remount's entry landing set (not simulated by the replay) | |
| 22 | closeAll | | |
| 23 | style | → slot split | |

A fan of 5 exists only for m1 and only at steps 13–15 (TRACED by the replay: m2 never exceeds 3, m3 never 2). The recorded reds — VX-282's "[seed 21 step 14 expand] block 0001 strips 4 cards for a fan of 5" and phase 18k's "[seed 21 step 15 focus] …" — are the two checks right AFTER step 13's check. That block `0001` is m1 is TRACED by the fan size; that its id ends `0001` (the first block minted after the post) is a READING consistent with it. VX-982's own gate recorded only "Expectation failed: count == fanCount" at `:168` (`notes/plans/fixes/vx-982-editor-take-panel-fixes.md:1655`); its message text (step, counts) is in no record and its log is gone with its worktree — **NOT SHOWN** which step it red at.

### 1.3 The mechanism the messages point at

Hop by hop, on the alone timeline:
1. Step 12, `type`: `paneEdited` (`TakesViewModel.swift:1208-1226`) records m3's text into the post's one `AutosaveCoordinator`; the coordinator schedules a flush after a WALL-CLOCK `Task.sleep` of 500 ms (`AutosaveCoordinator.swift:127, 155-161`). From here `isDirty` is true (`:110`). TRACED.
2. Step 13, `blank`: `newBlankTake` → `session.runner.run { newBlankVariant }` with no flush (`TakesViewModel.swift:2052-2062`). The store now holds m1's fifth take. TRACED.
3. The observation delivers the new projection to `deliver` → `applyProjection` (`:441-476`), whose policy, once loaded, DEFERS while the coordinator is dirty — `if busy { return .deferUntilClean }` (`EditorProjectionEngine.swift:153-154`) — so `deferredProjection` holds it and `projection` still has m1 at 4. Step 13's check therefore reads 4 against 4: green. The branch is TRACED; that seed 21 TAKES it — step 13's delivery arriving inside the 500 ms that began at step 12's keystroke (step 12's settle is three turns of a 30 ms pump and a 15 ms sleep, plus step 13's one write) — is a READING; the window's first leg reads it (`DEFERRED` or `NO-DEFERRAL`).
4. The adoption waits on the debounce: ~500 ms after step 12, `flushNow` writes m3's text, then `notifySettled` (`AutosaveCoordinator.swift:202-211`, observers at `:104-107`) → the model's `onSettled` (`TakesViewModel.swift:76-79`) → `applyPendingIfClean` → a fresh read in a new `Task` (`:499-519`) → back on the main actor, `applyProjection(fresh)` → `adopt` → `projection` now has m1 at 5. At step 15 the `focus` migrates the ring off m3, whose `.migrated` arm starts the same flush itself (`:772-774`) if the debounce has not fired. TRACED.
5. The soak's settle is TURN-counted: three turns of `layoutSubtreeIfNeeded` · `layoutIfNeeded` · `displayIfNeeded` · a 30 ms run-loop pump · `Task.yield` · a 15 ms `Task.sleep` (`TakesBoardSoakTests.swift:44-57`), then the synchronous check (`:349-350`). The adoption in hop 4 is paced by the wall clock and by off-main reads, and lands on the main actor whenever its turn comes. If it lands after the last moment the hosting view renders and before the check runs, the check reads m1's fan at 5 against the 4 cards rendered from the old projection — the recorded message, at step 14 or 15 exactly. The hops are TRACED; **which moments in a turn actually render the hosting view in the test host** (the explicit layout calls only, or also the run loop's own display pass during the pump and the sleep), and so how wide the losing window is, is a READING — the window plan measures it.
6. Why alone is green and the whole target is not: outside the whole target the adoption has always landed where it was rendered before the check (phase 18k: 22 executions alone, under 12 `yes` processes, after the widening leaker and after 49 preceding suites, 0 reds; every solo re-run at a gate since, green). Inside the whole target the steps run on a busier main actor (MEASURED in VX-1151's post-VX-982 whole-Mac log: the board soak's two cases 14.204 s, the suite 30.614 s; seed 21's case logged from 08:20:47.47 to 08:20:53.57; VX-736's gate recorded "both seeds green alone (9.6 s)" without saying whether that is the test or the suite, so no ratio is claimed), and the phase of the wall-clock adoption against the turn-counted checks moves with the step period. That the step period moves the phase is TRACED (the two clocks); that whole-target load opens the losing window is a READING.

7. **Why only step 13's mint** (MEASURED from the records, not from a run): seed 21 mints on an OPEN block at steps 6 (m1 → 4), 7 (m2 → 3, bloomed by its own reveal), 13 (m1 → 5), 16 (m1 → 6) and 17 (m1 → 7), and any of those adoptions slipping past a render would red with its own counts. Every red whose text the records keep reads "block 0001 strips 4 cards for a fan of 5" — step 13's mint, three of three (18k, VX-282, VX-601). Step 13 is the one mint in the script that directly follows a keystroke (step 12; the other `type`s are steps 1 and 21), which is what makes its adoption wait on a wall-clock debounce instead of riding its own step's settle. Slow hops alone, without the deferral, would be expected to show the other counts too.

This is the reading phase 18k recorded ("a realization-timing race, marked as reading"), now with its hops named: the delay is the deferral behind step 12's typing, not a lazy realization (the strip is eager — 1.1).

### 1.4 VX-982's diff against the soak's road, hunk by hunk

`git diff ea1651659 12ab7cea2 -- App/Variorum/Variorum/Features/Takes App/Variorum/Variorum/Surface`, plus the shared files the road passes through:

| Hunk | Verdict | Why (evidence class) |
|---|---|---|
| `TakesViewModel.paneEdited` — the snapshot from `shownTextIfKnown`, `basedOn: shown` | ON the road (step 12 types), **behaviour identical there** | `shownText(v, s)` is defined as `shownTextIfKnown(v, s) ?? s` (`PaneTextAuthority.swift:282-284`); the two forms differ only when the projection lacks the take AND the pane holds nothing for it. Seed 21 types at steps 1, 12 and 21 only. At 1 and 12 the ring was set by the `focus` action on a take drawn from the projection (`randomVariant`, `:251-260`), so `focus` set `liveHeld` from it (`TakesViewModel.swift:758`); at 21 by the remount's entry landing, also from the projection (`landAuthorityFocus`, `:3088`). So `shown` = `liveHeld`, non-nil, the value the old code passed: same cost, text, snapshot and debounce. The one road where the change bites — a ring put by a reveal on a take the projection does not yet carry (step 7's `revealTake` → `focus`, `liveHeld` nil), then a keystroke there — is never followed by a `type` in seed 21 (steps 8–9 adopt and page; step 10 moves the ring). TRACED |
| `archiveTake`, `setTakeLocked(locked: true)`, `deleteTake`, `toggleSeal` — the flush first (`landTypingBeforeFreezingATake`) and its refusal | OFF | The soak drives none of them: `perform`'s arms are focus, type, choose, expand, expandAll, closeAll, branch, blank, blankChoose, style, adopt, page (`TakesBoardSoakTests.swift:264-309`), and none of the model methods those call reaches the four doors (`choose` → `run`; `branchTake` → `runCopying`; `newBlankTake` and `newBlankTakeAsChosen` → `runner.run`; `setFanStyle`, `adoptLens` → `run`; `saveCurrentChoicesAsLens` → `runner.run`; the expansion and paging doors → the layout; `teardown` → a flush). The brief's premise that "the soak drives those doors" does not hold. TRACED |
| `flushPendingText`'s refusal sentence → `OpsRefusalCopy.unsavedChanges` | OFF | Wording; no soak action calls `flushPendingText`. TRACED |
| `presentBlockHistory` (three history doors routed through one helper) | OFF | No soak action requests history. TRACED |
| `writePanelBlockID`'s doc comment | OFF | Comment only. TRACED |
| `PaneTextAuthority.liveEdits` (bumped in `bufferEdited`) | ON the road (step 12), **no new effect** | `authority` is one observed stored property; `bufferEdited` already wrote `buffers` and `liveHeld` in the same mutation, so the observation it fires is the one it always fired. TRACED |
| `confirmsOutsideWrite(editsAtSuspicion:)` and `OutsideWriteConfirmation`'s capture | OFF in seed 21's steps 12–15 | Reached only from a suspicion (`adopt` → `endRingIfWrittenFromOutside`, `TakesViewModel.swift:569-572`), which needs a delivery carrying stored words for the ring's own take that differ from what the pane holds with nothing pending (`PaneTextAuthority.swift:225-236`). At steps 12–15 the ring's takes are m3's (its own typing lands as the words it holds) and then m1's newest (unchanged): no suspicion. TRACED for the alone timeline; under a lag that changes step 15's target take, still no outside write exists in the soak. TRACED |
| `TakesBoardView`: `.exportBlock, .adjacentBlock` → `return false` | OFF | Routed commands; the soak routes none. TRACED |
| `TakesBoardView` + `TakesRailGlide.swift`: the header's control line and the article column now lay out through `TakesRailGlideColumn` (two `.transaction` closures, a `GeometryEffect`, a DEBUG oracle note per draw) | ON the RENDER road at every step; **animating only when `railEngaged` flips** | `railEngaged` is margin grid with an open fan (`TakesBoardView.swift:1010-1019`; `followTheScroll` is false here — no `ThemeStore` in the soak's bare host, `AppearanceQueries.swift:30`). Per the replay it is true from step 5 through step 17, so the 0.2 s glide (`PostDetailView.swift:262`) last started at step 5 and cannot be running at steps 12–15. The rail's cards sit inside the column's content, which drops the glide's animation (`TakesRailGlide.swift:124-134`: the contents' `.transaction` drops a glide-marked animation, the outer `.transaction(value: engaged)` puts it on), so even a glide never animates a card's insertion. TRACED. Whether the at-rest wrapper changes WHEN the hosting view renders (an extra transform layer around platform views, the oracle's lock per draw) — the only route by which this hunk could move the losing window — is a READING |
| `TakesBottomBar` (help text constant), `LensesBoardView` (routed arm) | OFF | Wording; a sibling board. TRACED |
| `CommandRouter` — the take panel's attachment and palette-over-panel API (`attachWriteTakesPanel(presentPalette:)`, `paletteOverWriteTakesPanel`, …), the `activeWindowID` hook | OFF | The soak reaches the router only through `focus` (`noteFocusedBlock`, `currentBlock(for:)`), whose bodies the diff does not touch; it attaches no panel. Nothing under `App/Variorum/Shared/` changed. TRACED |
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

### The two arms, and why not main

The A/B is `ea1651659` (main just before VX-982) against `12ab7cea2` (VX-982's merge commit, first parent `ea1651659`) — the diff between them is exactly VX-982. Main is NOT the "with" arm: after VX-982 it gained VX-984's VX-941 (SQLite memory statistics off in every process — whole-package system CPU fell from ~1,100–1,850 s to ~20–30 s), which speeds up exactly the off-main database hops in 1.3's race, and VX-1168's MCP work; between `12ab7cea2` and main the soak's road differs only in `TakesFindBar.swift`, which the soak does not mount (`git diff --stat 12ab7cea2 fa358e3cf` over the road's files). A pre-vs-main A/B would confound VX-982 with VX-941. Main can be a third arm at the orchestrator's word; it answers "is it still flaky now", not her question.

The two arms are built in this unit's OWN trees (`~/dev/variorum-vx-1233-soak`, re-pointed from main to `12ab7cea2`; `~/dev/variorum-vx-1233-soak-pre982` at `ea1651659`), not in the brief's shared `~/dev/variorum-vx-1233-pre982`: every file under a tree's `VariorumTests/` compiles into the hosted target (a file-system-synchronized group; `scratchpad/` is ignored by `.gitignore:33`), so a probe placed in a shared tree's scratchpad would ride into the other investigator's products and run inside its whole-target A/B. Separate trees keep each unit's products exactly what it says. The cited line numbers of step 1 are identical at `12ab7cea2` and `fa358e3cf` for every file cited.

### The probe (one file, identical bytes in both trees)

`App/Variorum/VariorumTests/scratchpad/ZZVX746SoakProbeTests.swift`, SHA-256 `be9d5773b12360c6a1350ca5566393468b323aca7c882a3e1840e33d2184a4cc` in both trees, never committed. (Two compile fixes after the first build, recorded so a later reader does not repeat them: in an async context a bare `db.read {}` resolves to the ASYNC overload — the forced read goes through a synchronous helper, because an await there would let the deferred pipeline settle first; and on Xcode 27 the `matching:` form of `Testing.withKnownIssue` is declared `rethrows`, so a throwing body needs `try`.) It reads which tree it is on at run time (`PaneTextAuthority` has `liveEdits` only with VX-982) and prints every line with the prefix `VX746[pre-982]` or `VX746[with-982]`. Its tests record the soak's reds as intermittent KNOWN issues and print them, so a leg's verdict line is green and its data is in the `VX746[` lines. Two suites, selected by TYPE name:
- **`ZZVX746ControlTests`** (1 test) — seed 21's own sequence, the soak's harness and actions copied, to step 13; then
  - **FORCED:** reads at step 13's check whether the mint is deferred (coordinator dirty, `projection` m1 = 4, the store's m1 = 5, rendered m1 cards = 4); adopts the stored projection synchronously (`model.adopt`, the test seam) and runs the soak's invariant 5 at once; then reads the rendered m1 cards after each moment of one settle turn — `Task.yield` (r1), a 15 ms `Task.sleep` (r2), a 30 ms run-loop pump (r3), an explicit `layoutSubtreeIfNeeded` (r4). The first moment that shows 5 is the moment that renders the hosting view in this host — the quantity 1.3 hop 5 leaves a READING.
  - **NATURAL:** steps 14 and 15 with the soak's own settle, every sub-step timestamped from step 12's type (rendered m1 cards, `projection` m1, the store's m1, dirty), plus the debounce's settle (an `observe(onSettled:)` witness) and every adoption (an observation witness on `projection`).
  - Knobs: `VX746_CONTROL_REPS` (default 3 — each rep is one forced and one natural run), `VX746_CONTROL_LOAD` (default 0).
- **`ZZVX746RealSoakTests`** (1 test) — calls the REAL `TakesBoardSoakTests().randomizedBoardSoakHoldsEveryInvariant(seed:)`, seeds 7 then 21 (the real test's order), repeated; every issue captured, counted and printed with its full text. Knobs: `VX746_REPS` (default 8), `VX746_LOADS` (default "0"; a list of milliseconds the main thread is held in every `VX746_PERIOD`, default 16 — `usleep`, no CPU, inside the test process only).
- Every knob is passed as `TEST_RUNNER_<NAME>=…` in front of `xcodebuild` (xcodebuild hands `TEST_RUNNER_`-prefixed variables to the test host with the prefix removed). `TEST_RUNNER_VX746_PROBE_OFF=1` skips both suites — it MUST be passed if these products ever run a whole target. **If a leg reads its suite as SKIPPED with no knob set, the variables did not reach the host — stop and tell me; the defaults alone still run every leg below except L3's load.**

### The products — BUILT (headless `xcodebuild build-for-testing`, configuration Debug, 2026-12-05 ~20:44)

| Arm | Tree (HEAD, porcelain empty) | Products, from the tree's `App/Variorum/` | Size |
|---|---|---|---|
| P (pre-982) | `~/dev/variorum-vx-1233-soak-pre982` @ `ea1651659` + probe `be9d5773…` | `DerivedData/vx1233-746-pre982` — `Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`; `VariorumTests.xctest` exports the probe's 12 `ZZVX746` symbols | 3.2 GB |
| W (with-982) | `~/dev/variorum-vx-1233-soak` @ `12ab7cea2` + probe `be9d5773…` | `DerivedData/vx1233-746-with982` — same | 3.2 GB |

**Each leg's command** (zsh, from the arm's `App/Variorum/`; `DD` is the arm's DerivedData; results and logs stay inside the ignored DerivedData so they survive a scratch wipe):

```
mkdir -p DerivedData/vx1233-746-runs
LEG=L1a; R=DerivedData/vx1233-746-runs/$LEG.xcresult; LOG=DerivedData/vx1233-746-runs/$LEG.log
only=(-only-testing:VariorumTests/ZZVX746ControlTests)      # or ZZVX746RealSoakTests
uptime > "$LOG"
<knobs> xcodebuild test-without-building -scheme Variorum -destination 'platform=macOS' \
  -derivedDataPath "$DD" -resultBundlePath "$R" "${only[@]}" 2>&1 | tee -a "$LOG"
print -r -- "xcodebuild exit: ${pipestatus[1]}"
uptime >> "$LOG"
../../Tools/assert-tests-ran "$R" "$LOG" --expect-at-least 1
grep 'VX746\[' "$LOG"
```

`<knobs>` is empty for L1 and L2's defaults, `TEST_RUNNER_VX746_REPS=8` for L2, `TEST_RUNNER_VX746_REPS=6 TEST_RUNNER_VX746_LOADS=8,12` for L3, `TEST_RUNNER_VX746_CONTROL_LOAD=8` for L4. A probe red is an intermittent KNOWN issue, so every leg's gate verdict is GREEN by construction; the reading is the `VX746[` lines, and a leg whose suite reads SKIPPED or executes 0 is no reading.

### The legs, in order, each with its prediction named before it runs

Every leg: from the arm's `App/Variorum/`, `R=<fresh>.xcresult`, `only=(-only-testing:VariorumTests/<Type>)`, `xcodebuild test-without-building -scheme Variorum -destination 'platform=macOS' -derivedDataPath DerivedData/<arm's> -resultBundlePath "$R" "${only[@]}" 2>&1 | tee "$LOG"`, `print -r -- "xcodebuild exit: ${pipestatus[1]}"`, `../../Tools/assert-tests-ran "$R" "$LOG" --expect-at-least 1`, then `grep 'VX746\[' "$LOG"`. `uptime` before and after each leg into the log. Zero Variorum instances before and after (by path).

| Leg | Arm · suite · knobs | Length (estimate) | Predicted reading (before it runs) | What it answers |
|---|---|---|---|---|
| L1a | P · `ZZVX746ControlTests` · defaults | ~1.5 min incl. launch | FORCED ×3: `DEFERRED … minis(m1)=4 proj(m1)=4 store(m1)=5 dirty=true` (a `NO-DEFERRAL` line instead means step 13's check came after the debounce landed — hop 3's timing READ the other way, recorded as such, and the forced reads are skipped for that rep); `r0.check RED [seed 21 step 13 forced-adopt] block 0001 strips 4 cards for a fan of 5`; r4 = 5. Which of r1–r3 first reads 5: NOT PREDICTED (that is the measurement). NATURAL ×3: `settle#0` near +500 ms after step 12's type, `adopt#0` with proj(m1)=5 a few ms after it, inside step 14's settle; step 14's and 15's checks GREEN | The deferral (1.3 hop 3) MEASURED; which moment of a turn renders the board (hop 5) MEASURED; the natural timeline on the old tree |
| L1b | W · same | ~1.5 min | **Identical to L1a** — the same deferral, the same red text, the same first rendering moment among r1–r4, the same natural timeline within run-to-run noise | If identical: VX-982's code did not move the render moment or the adoption's timing the race depends on (the code route to the odds, MEASURED closed). If the first rendering moment or the timeline differs: VX-982's at-rest render wrapper is the suspect, and the difference is its size |
| L1c, L1d | P then W again · same | ~3 min | As L1a/L1b | Interleaving: a drift in machine state shows as P≠P, not as P≠W |
| L2a, L2b | P then W · `ZZVX746RealSoakTests` · `VX746_REPS=8` | ~2.5 min each | 0 red cases of 16 on each arm (phase 18k's 22 alone, every solo gate re-run green) | The real soak alone, repeated; cannot discriminate the arms unless one reds (honest power: 0/16 against 0/16 says nothing about a rate of a few percent) |
| L3a (exploratory) | W · `ZZVX746RealSoakTests` · `VX746_REPS=6`, `VX746_LOADS=8,12` | ~5–7 min | Some red cases are POSSIBLE; if any is at seed 21 step 14 or 15 reading "block 0001 strips 4 cards for a fan of 5", in-process main-thread contention reproduces the whole-target red (1.3 hop 5 MEASURED as a mechanism). Reds at OTHER steps under load would be a different signature (non-deferred mints slipped past a check) and are reported separately | Whether contention reproduces the recorded signature at all |
| L3b (only if L3a reds at 14/15) | P · same knobs | ~5–7 min | Reds at 14/15 too | Both trees carry the reproduced mechanism; the two counts are reported, but at six reps each they cannot measure an odds difference below ~2–3× |
| L4 (optional) | P and W · `ZZVX746ControlTests` · `VX746_CONTROL_LOAD=8` | ~1.5 min each | NATURAL: the adoption lands later relative to step 14's turns; some runs may show it after a turn's last render | The race's window under contention, per arm |

**The order for the window:** L1a, L1b, L1c, L1d (≈6 min) — the discriminating legs for VX-982's code route; then L2a, L2b (≈5 min); then L3a (≈6 min) and, only if it reds at 14/15, L3b. Stop after L1 if the stage is short: L1 alone answers the code route.

**What the window cannot answer:** VX-982's second route to the odds — its nine suites earlier in the whole-target order leaving work in the host. That is the whole-target runs' to measure (below), and with a red rate of a few runs in dozens, a handful of A/B whole-target runs can show a mechanism but not a rate.

## WHAT THIS UNIT NEEDS LOGGED IN THE SHARED WHOLE-TARGET RUNS (INV-701's A/B)

Nothing of this unit's probe rides in those runs — they should run the products exactly as INV-701 built them. From each run:
1. **Keep the full xcodebuild log and the result bundle** until VX-1233 closes. (The VX-982 gate's red text — which step, which counts — was lost with its worktree; it is the one fact that would tie that red to steps 14/15.)
2. **The soak's lines:** `grep -nE 'board soak|randomizedBoardSoak|strips [0-9]+ cards' "$LOG"` — the suite's start and pass/fail line, both cases' durations, and on a red the issue's full text `[seed N step S action] block XXXX strips n cards for a fan of m`.
3. **The suite run immediately before the soak** (in VX-1151's log: "Takes' words wear the voice's type (VX-574)") and the soak's wall-clock start and end (the first and last timestamped lines between its `Suite … started` and its `passed`/`failed` line).
4. **`uptime` at each run's start and end**, and what else was running.
5. **On any soak red:** in the same claim, run this unit's L1 on the arm that red (≈1.5 min), so the render moment and the natural timeline are read under the same machine state.
6. **One look in Linear, which this unit does not touch:** VX-746's comment from the VX-982 run (2026-12-04) may carry the gate's message text; if it names step 14 or 15 and "4 cards for a fan of 5", the VX-982 gate's red is the traced mechanism by record.

## TREES AND DERIVEDDATA THIS UNIT CREATED (for the cleanup)

- `~/dev/variorum-vx-1233-soak` — detached worktree, created at `origin/main` `fa358e3cf`, re-pointed to `12ab7cea2` for the window; holds the ignored `App/Variorum/VariorumTests/scratchpad/ZZVX746SoakProbeTests.swift` and `App/Variorum/DerivedData/vx1233-746-with982` (3.2 GB; the window adds `DerivedData/vx1233-746-runs/`).
- `~/dev/variorum-vx-1233-soak-pre982` — detached worktree at `ea1651659`; holds the same probe and `App/Variorum/DerivedData/vx1233-746-pre982` (3.2 GB; the window adds `DerivedData/vx1233-746-runs/`).
- Remove both with `git -C ~/dev/variorum worktree remove --force <path>` after VX-1233 closes (the force covers the ignored probe and DerivedData; nothing in them is tracked or wanted).
