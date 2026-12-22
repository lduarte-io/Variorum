# VX-1170 unit 8 — the three source pins the whole run reads (F-1170-18, A-1170-36)

**NOT DONE, and why:** the publish-door pin stays RED after the fix A-1170-36 names. The branch has TWO local constants named `height` that the pin's walk counts, and the ruling names one. The second (`PaneSurface.swift:2151`) is outside what this unit may edit; it goes back to the orchestrator (FOR THE ORCHESTRATOR, 1). The build and the hosted leg wait for that answer.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | The three reds traced again; fix 1's condition | DONE (below) — the condition HOLDS; A-1170-36's reading holds for reds 2 and 3, and is INCOMPLETE for red 1 |
| 2a | Fix 1 — the local in `Coordinator.publishRememberedHeight(for:)` | THE RULED RENAME DONE (this row's commit): it is `remembered` now. With it alone the pin's helper read 2 writes, 1 inside the door (red on `:2151`). |
| 2a-2 | Fix 1, the second local — the `measure:` closure in `Coordinator.install` (A-1170-37) | DONE (this row's commit): it is `measured` now, with its two uses. The pin's own helper, headless: `height` 1 write, 1 inside the door; `canaryMessage` 1 write, 1 inside. The hosted green PENDING |
| 2b | Fix 2 — the status line's fourth door in the pin; the comment in `TakesViewModel.swift` | DONE (this row's commit): the count is 4 and its sentence names the four; `TakesViewModel.swift`'s comment says "the doors below" (the number lives in the pin, which counts it). Headless read: RED before (4 found against 3), GREEN after. The comment above the walk says four doors (A-1170-37). The hosted green PENDING |
| 2c | Fix 3 — the header's spelling in the tutorial pin | DONE (this row's commit): the one source string is the header's as built; nothing else in the test moved. Headless read: RED before, GREEN after. The hosted green PENDING |
| 3 | Mutants M1, M2 | DONE — both RED by name in the headless read, each restored, `git diff` empty after each; no mutant is in the tree |
| 4 | The build (`DerivedData/vx1170-u8`) | NOT STARTED — HELD for FOR THE ORCHESTRATOR, 1 (the product must be the final tree's) |
| 5 | The window plan | written below; the leg PENDING (no GO, and not READY while pin 1 is red) |

## THE TRACES (at `cdeaecc56`; line numbers of that tree)

### Red 1 — `PanePublishDoorTests.everyPaneStateWriteLeavesThroughThePublishDoor()`

**The condition of fix 1 HOLDS.** `PanePublisher.publishRemembered` (`PaneSurface.swift:231-233`) is one statement, `writeHeight?(height)`. `writeHeight` (`:191`, private) is set only in the publisher's `init` (`:213`) and dropped in `invalidate()` (`:248`). The app builds a publisher in one place, `Coordinator.install(…)` (`:2130`), whose `writeHeight:` closure (`:2165-2168`) feeds the DEBUG observation seam and calls the `publishHeight` closure `install` was handed; the only `install(…)` call (`:1497`) hands it the closure that writes the binding, `height = resolved` (`:1501`). `publishRememberedHeight` reaches the publisher and nothing else (`:2263`). No other road to the binding.

**The reading of the red is incomplete.** The rehearsal's own line: "every write to `height` must be a PanePublisher write closure passed to install(…) — found 3 write(s), 1 inside the door". Three, so one rename cannot bring it to one. The pin's own helper code, run headless over this tree's source, names them:

| Line | Text | What it is |
|---|---|---|
| 1501 | `height = resolved` | the binding's write, inside the door |
| 2151 | `let height = max(PaneMeasurement.height(of: view), 24)` | a LOCAL, in the `measure:` closure of the `install` definition — **not named by A-1170-36** |
| 2260 | `let height = PaneHeightMemory.recall(identity, text: text)?.height` | a LOCAL, in `publishRememberedHeight(for:)` — the one A-1170-36 names |

Main has one (`height = resolved`): its `measure:` closure was `return max(PaneMeasurement.height(of: view), 24)`. Unit 4 (`44d313e57`) introduced both locals; the one at 2151 exists because the closure now hands the value to `noteRealMeasure` before it returns it. It writes no binding either.

The same helper over copies of the file outside the tree: with only the ruled rename, 2 writes and 1 inside (RED); with both locals renamed, 1 and 1 (GREEN). `canaryMessage` reads 1 and 1 throughout.

### Red 2 — `StatusSeamVocabularyTests.theBoardsStatusLineIsWrittenOnlyThroughItsClassedDoors()`

A-1170-36's reading holds. `statusSlot` is `private` (`TakesViewModel.swift:177`), so no other file can write it, and every mention of the name in the app's sources is in that file: the declaration, the computed `status` (`:206`), and four writes — `setReceipt(_:)` (`:2605`), `setReceipt(_:whileStanding:)` (`:2613`), `setRefusal(_:)` (`:2622`), `clearStatus()` (`:2629`). No other site writes it. Main has three (the second is unit 6's).

### Red 3 — `TutorialCurrencyTests.theStartHereLessonsChromeWordsAreTheBuildsOwn()`

A-1170-36's reading holds. `TakesBoardView.swift:611` spells the menu `VoicedMenu(tokens: tokens, label: "style: \(Self.styleName(headerFanStyle))")`; main's is `"style: \(styleName)"`, the string the pin holds. Both go through the one `styleName(_:)` table (`:1942`), so the words on screen are the same.

## THE MUTANTS (named before they start; working tree only; restored with `git restore --staged --worktree <file>`, `git diff` empty after)

- **M1 — a fifth slot write.** `TakesViewModel.swift`, `setPostWordTarget(_:)`: its `setReceipt(…)` becomes a bare `statusSlot = .receipt(…)`, a write past the doors. Predicted: the amended pin's count reads 5 against 4.
- **M2 — the menu's label renamed.** `TakesBoardView.swift`, `headerControls`: `"style: …"` becomes `"look: …"`. Predicted: the amended pin's source string is not found.

Results (2026-12-22, over `1d784e2e6`, headless):

- M1: "RED pin 2: slotWrites.count == 4 -> found 5 [2574, 2605, 2613, 2622, 2629]"; pin 3 stayed green.
- M2: "RED pin 3: board contains VoicedMenu(tokens: tokens, label: "style: \(Self.styleName(headerFanStyle))")" (not found); pin 2 stayed green.
- Restored: both pins GREEN again.

Read headless: a throwaway script applies each pin's own rule to the same source text, taking the expected count and the expected string from the pin's own lines.

## THE WINDOW PLAN (one leg; not READY until FOR THE ORCHESTRATOR, 1 is answered and the product is built)

- Product: `App/Variorum/DerivedData/vx1170-u8`, built from the final tree (SHA PENDING).
- Host normal; no knobs; nothing forced or reverted; no QUIET asked. The eight suites took about 103 s in the rehearsal; a claim of 10 minutes covers the leg.
- The tool is the copy in `~/dev/variorum-vx-1387/Tools/`, by path, read-only (its verdict comes from the `assert-tests-ran` beside it).
- Tests per suite TYPE, counted from the sources (every name also appears in the rehearsal's logs):

| Type | Tests |
|---|---|
| `PaneSurfaceTests` | 15 |
| `PanePublishDoorTests` | 8 |
| `StatusSeamVocabularyTests` | 2 |
| `TutorialCurrencyTests` | 18 |
| `PaneFirstWidthTests` | 6 |
| `TakesArticleScrollTests` | 42 |
| `TakesFindBoardTests` | 21 |
| `MoveTakeUndoCountTests` | 3 |
| **8 types** | **115** |

- `PaneSurfaceTests.swift` declares two suite types, both in the list. None of the 115 is gated, so none is skipped.
- Predicted, once both locals are renamed: "━ Test run with 115 tests in 8 suites passed after … seconds with 1 known issue." The known issue is `escWithNoBuiltPaneForTheRingIsANamedBoundary()`'s `ringHoldsIt` (QUESTIONS #157 (7)). With only the ruled rename the same leg would read failed, by `everyPaneStateWriteLeavesThroughThePublishDoor()` alone.

```zsh
# from ~/dev/variorum-vx-1170/App/Variorum
types=(PaneSurfaceTests PanePublishDoorTests StatusSeamVocabularyTests TutorialCurrencyTests PaneFirstWidthTests TakesArticleScrollTests TakesFindBoardTests MoveTakeUndoCountTests)   # 8
only=(-only-testing:VariorumTests/${^types})
~/dev/variorum-vx-1387/Tools/hosted-run --targeted --claim vx-1387 --evidence DerivedData/vx1170-u8-w/U8 --expect-at-least 115 \
  -- xcodebuild test-without-building -scheme Variorum -destination 'platform=macOS' -configuration Debug \
     -derivedDataPath DerivedData/vx1170-u8 -disableAutomaticPackageResolution "${only[@]}"
```

## FOR THE ORCHESTRATOR

1. **The second local (gates the build and the leg).** Proposed: at `PaneSurface.swift:2151-2153` the local takes the name `measured`, the word `reconvergeIfDiverged` already uses for the same expression, with its two uses in the next two lines. No behaviour changes, the pin and its helpers stay as they are, and the count reads 1 and 1. It needs your word because the unit's fence is one constant.
2. **A comment that will say three.** `StatusSeamVocabularyTests.swift:132-133` reads "(`statusSlot` itself is written by exactly the three doors, which this walk counts.)" — the sentence A-1170-36 describes, but it stands in the TEST file, where this unit may change only the count and the assertion's sentence. `TakesViewModel.swift`'s own comment is a different one (`:195`, "the three doors below were a convention"). Proposed: "the three doors" becomes "the four doors" in the test's comment. Left as it stands until you say.
