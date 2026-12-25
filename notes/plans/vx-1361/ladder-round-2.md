# VX-1361 — the ladder, round 2

**Reviewer:** a FRESH `opus-reviewer`, `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `VX-1361`, one environment line (the worktree, the branch, the record's and round 1's paths, CLAUDE.md's rule that the editor notes and the MCP spec are read in full before judging those files, the machine's rules), zero framing. Spawned 2026-12-24 19:46. Tree reviewed: `68d0ae630`, the code of the built `1e3f35094` (main at `6ad788f43` merged in), against `origin/main`.

**Result: no BLOCKER, no MAJOR, 2 MINOR, 2 NIT.** By CLAUDE.md's ladder, a round that finds no new BLOCKER or MAJOR earns no further round, so **this is the ladder's FINAL round**: its fixes are read by no later reviewer and get the orchestrator's line-by-line check against each finding, recorded at the end of this file.

**Said plainly about this round.** The reviewer ran no test and no build; it checked the hosted claims against the kept logs. It read `notes/TEXTKIT2_NOTES.md` and `notes/MCPSpec.md` in full before judging the two files they govern. Batches 2 to 5 and round 1's fixes were still unwalked.

## THE FINDINGS, VERBATIM

(The reviewer's text as received. One change: the absolute path of the worktree is written `~/dev/variorum-vx-1361`, since this file is public.)

**Result: no BLOCKER, no MAJOR, 2 MINOR, 2 NIT.** Round 1's fixes hold. One of them left a small regression against main (finding 1).

**Reviewed:** worktree `~/dev/variorum-vx-1361`, tip `68d0ae630`, against `origin/main` (merge-base `6ad788f43`). Its code is identical to the built `1e3f35094`.

**Specs:**
- The diff touches one file beside the editor seam (`Features/Editor/BlockDecor.swift`) and one under `Features/MCP/` (`MCPTrailSection.swift`).
- I read `notes/TEXTKIT2_NOTES.md` and `notes/MCPSpec.md` in full before judging either.
- Nothing in the diff is under `Sources/`, `Tests/`, `App/Variorum/Shared/`, sync, custody or a schema.

**Limits:** I ran no test and no build. I checked the hosted claims against the kept logs. Batches 2 to 5 and round 1's fixes are still unwalked, as the record says.

Paths are under `App/Variorum/Variorum/` unless they start with `notes/`.

### Findings

**1. [MINOR] · `Features/Import/ImportModel.swift:107`, `:143-153`, `:163-166` · A drop that lands can be reported as refused, with the previous drop's words.**
- **What changed:** the gesture's error lives in the shared `lastError`. It is now cleared only before the operation runs, not after the operation succeeds. `outcome` reads `lastError` before the report.
- **How it goes wrong** (one `ImportModel`, two drops in flight, such as while the store is busy with a long write):
  1. Drop A (blank words, or words for a Snippets group that has gone) clears `lastError` and waits on the runner.
  2. Drop B (good words) clears it too, and waits behind A.
  3. A finishes and sets `lastError = "nothing to import"`. Its own line is right.
  4. B finishes with `imported == 1` and nothing resets `lastError`. B's outcome is "nothing to import", refusing, although its note landed.
- **This is new against main:** there, both `importFiles` and the text road set `lastError = nil` after success. Batch 2 dropped that for files. Round 1's finding 5 fix (`f770f32d7`) dropped it for words.
- **Reach:** rare. It needs two overlapping drops, the first refused as a whole line.
- **Fix:** keep the gesture's error in a local, build the `Outcome` from locals, and write the observable properties once at the end.
- **Pin:** in `ImportFacesTests`, hold `session.runner` with a gated body, call `handleDrop` with blank words and then with good words, and release. Expect the second outcome to be "Imported 1 note.", not refusing. By reading, it is red on this tip and green on `d0116a962`'s text road.

**2. [MINOR] · `notes/plans/fixes/vx-1361-drags-and-doors.md:186`, `:202`, `:233`, `:246`, `:254`, `:256`, `:258-261` · The closeout was not fully corrected after round 1, and its list of false lights is incomplete.**
- **Missing false lights.** Line 233 says the places where a drag still lights falsely are listed under "Known and left". Two known ones are absent there:
  - A source file or an empty text file lights the sidebar and Snippets, then is refused (`Features/Import/PlainImportDrop.swift:10-13`; P-1361-B2-2).
  - A gathering whose rule this note cannot meet lights, then refuses (`Features/Shelf/NoteRowDrop.swift:77-79`; P-1361-B3-2).
- **One half-listed.** An owned note that lacks a hiding gathering's tag lights that gathering and is tagged, though the gathering will not show it. The list names only the untrue words.
- **Stale facts:**
  - Line 246 says 257 sites remain, 219 citing VX-1434. The sweep's list now adds up to 256 and 218, as O-1361-12 says.
  - Line 254 stops at O-1361-11 (there are 13), omits P-1361-L1-1 and -2, and says four open questions (there are five).
  - Line 186 says the ladder is NOT STARTED.
  - Line 202 says no ticket is filed, but VX-1434 is this run's.
- **Owed work not listed.** Line 256 names no contract line for round 1's own changes: one drop is one import and one undo for text too, and the Open list and AI rows give way to the import at rest. The copy list also still lacks "dropped text", and its `ImportModel.swift` line numbers moved again.
- **Fix:** correct in place. No pin applies.

**3. [NIT] · `Features/Library/OpenListDrag.swift:34`, `:183`; `Features/MCP/MCPTrailSection.swift:369`; `Core/Views/ReorderLineList.swift:16` · Comments say a drop that moves nothing makes the drag image slide back. This run measured that it does not.**
- Batch 3's probe (`notes/plans/vx-1361/probes/drop-answers.swift.txt`) found that AppKit has its answer before SwiftUI runs a `dropDestination`'s action, so the returned `false` goes nowhere.
- The run corrected its own three texts, and `ShelfViewModel.drop` now says so. These older ones still state the opposite, and round 1 edited two of the three files.
- `OpenListDragTests.swift:512`, `:625` and `LaneReorderTests.swift:231` repeat it.
- **Fix:** correct the comments, at the latest in the closeout's comment pass. No pin.

**4. [NIT] · `Features/Import/ImportModel.swift:68-78` · `importFiles` and `importText` now have no product caller.**
- `handleDrop` calls `importGesture` directly, so only tests use the two.
- **Fix:** say they are the pins' entries, or point the pins at `handleDrop`.

### Review foci

1. **Raw ids:** the only drags still carrying text are the Lenses and Compare grips (`LensesBoardView.swift:642`, `CompareBoardView.swift:2196`; VX-1354).
   - The closeout names three roads. The ticket's own title is wider ("any text target"). I did not trace other text fields one by one.
2. **Red on old:** clean for round 1. The old-code log shows exactly the 7 named tests failing with 40 issues, each at the assertion the trace predicts. None is a compile error or a failed premise.
3. **Lights:** no new false light in the code. The remaining ones are in finding 2.
4. **What a drop does:** every change I found is recorded as ruled or PROVISIONAL. One undo for a whole text drop is P-1361-L1-2.
5. **Raw errors:** clean on the roads claimed closed. `message(for:)` is untouched, and the phone has no diff.
6. **Editor seam:** clean. Round 1 changed only a comment in `BlockDecor.swift`, and that comment is now true. The run's code there adds no TextKit 1 call, forced layout or storage write.
7. **Types:** clean. All eight exported identifiers match between the sources and `VariorumInfo.plist`. `NoteDragToken` is in `DragTypeDeclarationTests`.
8. **Comments:** finding 3. The added product comments carry no dates and no round or batch narration.
9. **DEBUG-only names:** clean by reading. Round 1 adds none. A Release build is still owed, as the record says.

### Clean bill

- **The Open list's fix:**
  - All three kinds of drop stand only while a drawn row of that list is in flight.
  - The row's own drop moved behind it, so the row's view is not re-made mid-drag.
  - Clicks at rest are unchanged.
  - The remaining risk is a real drag, which HER QUESTIONS 5 covers.
- **The AI section's fix:** the condition that used to govern hit-testing now governs whether the halves are drawn. Row order, listing and the wire are untouched, and it agrees with `MCPSpec.md` and SurfaceContracts.
- **Nothing else swallows a file:** I listed every drop target in the Mac app. None other stands at rest in front of the sidebar's, Snippets' or the Bookcase's import.
- **The hiding gathering (finding 6):**
  - The light uses the core's pure evaluator, reads the rule through folds, and handles deleted tags.
  - The pin compares the light with what the drop's own operation writes, over seven gatherings.
- **The Bookcase helper (finding 3):** its five callers now end in the plain sentence. `ReadingsViewModel.message` gives the same answers as before the split.
- **The single import batch (finding 5):** files and words share one transaction body, one report and one undo entry. A refused piece never unwinds the others. Finding 1 is its only flaw.
- **`ReorderDropRule`:** both spellings match the old rule in every case, including the end slot.
- **Write's grip:** the bar and the release ask one function. A sealed note stays dark and still speaks its refusal.
- **Tokens-only capture:** both doors keep the text, name choice and picked tags. An empty box still clears.
- **The Canvas bank:** the light and the release share `dropTarget`, and a card already in the bank lights nothing.
- **Run claims checked:**
  - Round 1's four result lines match their logs (61, 218, 702 with 700 executed, and the red 61 with 40 issues).
  - Every `console.log` present for batches 1 to 5 carries its run's own line, and those I compared match the record.
  - The diff counts match: 35 product files (+1,247 −446) and 22 test files (+4,024).
  - No home path in the added lines, and no attribution trailer in the commits.

## THE ORCHESTRATOR'S BOUNDS, GIVEN BEFORE THE TRACE (scope only)

- **1 (a landed drop reported as refused):** in scope. It is a regression against main that this run made, in a file this run owns; fix it with its pin, in the shape the finding names unless the trace shows a better one.
- **2 (the closeout):** the orchestrator's own, in the plan file. Not the implementer's, except the copy list, which is: add "dropped text" and bring the import file's line numbers level.
- **3 (comments that say the image slides back):** in scope, comment only, in the files this run touched (`OpenListDrag.swift`, `MCPTrailSection.swift`, `OpenListDragTests.swift`). `Core/Views/ReorderLineList.swift` and `LaneReorderTests.swift` are not this run's files: correct the one sentence in each, comment only, since leaving a measured falsehood beside a corrected one helps nobody; say so in the record.
- **4 (two entries with no product caller):** in scope: say in their doc that they are the pins' entries, or point the pins at `handleDrop`; the implementer's choice, with its reason.

## THE IMPLEMENTER'S TRACE AND ITS AGREE OR DISPUTE

(Written by the round's implementer, per finding, before any fix.)

### LIVE STATUS

| # | Piece | State |
|---|---|---|
| L0 | The reading; the trace of findings 1, 3 and 4 | DONE, **by reading** (this commit) |
| L1 | Finding 1: the pin (`ImportFacesTests.aDropThatLandsIsNotToldAnEarlierDropsRefusal`), before the fix | DONE (`3fbb5c4e9`). Compiled as written; its body read OFF SCREEN on the built app of `1e3f35094` (this finding's old code), 19:59: **RED ten times of ten, 2 issues each**, the machine's load over 300; every other body of the suite green |
| L2 | Finding 1: the fix (`ImportModel.swift`) · finding 4 (its doc) | DONE (`a326fa1cb` · this commit). **Not compiled yet**: the round's one build comes after the comment pass |
| L3 | Finding 3: the comments, in the five files the bounds name | DONE (`e32b13ddc`), comments only |
| L4 | The copy list (finding 2's part) | DONE (this commit): two sentences the list lacked, one that had moved, and every line number it quotes for the run's files. The numbers are taken again after the comment pass, which moves lines |
| L5 | The final comment pass: the sidebar and import · the Bookcase and Snippets · Write and the Canvas · the words and capture doors · the tests | NOT STARTED |
| L6 | The checks before the build; the build into `App/Variorum/DerivedData/vx1361-b3`; the four core suites | NOT STARTED |
| L7 | THE WINDOW PLAN | NOT STARTED |

### THE TRACES

**1. AGREE.** `importGesture` (`Features/Import/ImportModel.swift`) keeps the gesture's refusal in the model's own `lastError`: it clears it just before it asks the runner (`:107`), sets it after the runner answers and only when the gesture was refused (`:148`, `:155`), and `outcome` (`:163`) reads it back first. Between the clear and the read stands one suspension, `session.runner.run` (`:114`), and the runner takes its bodies one at a time in the order they came. Two drops in flight on one model therefore go: A clears and waits; B clears and waits behind A; A's body throws `emptyImport` inside the compound, A comes back, sets "nothing to import" and answers with it, rightly; B's body lands its note, B comes back with `imported == 1`, sets nothing, and `outcome` answers with A's words, refusing. The store holds B's note, and the seam says it was refused. The sidebar and the Snippets page each keep ONE model for the page's life (`importer`), so the two drops do share it.
- **New against main**, as the finding says: there each of the two roads set `lastError = nil` after its own success, in the same turn as its report.
- **The other two observable properties do not share the fault for the door's words:** `report` writes `lastReport` and `lastReportIsRefusal` for every gesture and the outcome is read in the same turn.
- **The fix, as the finding names it.** The refusal and the report are locals; the outcome is built from them; the three observable properties are written together, once, after the runner has answered. Nothing better was found: running one drop at a time would hold a second drop's words back behind the first's, and a second clear after a success (main's shape) would still leave the outcome read from what two gestures share.
- **Who reads `lastError`.** No product code: the sidebar and Snippets both take the outcome through `saying` (the page's own `SnippetsAreaModel.lastError` is another property, set from that outcome). Its readers are the pins, each after its gesture has ended, where it reads what it read. While a gesture runs it now keeps the gesture's before it, where it stood nil for that moment.

**3. AGREE.** `drop-answers.swift.txt`, its second question, measured it: SwiftUI runs a `dropDestination`'s action after AppKit has had its answer, so the `false` the action returns reaches nobody. Seven comments say a drop that moves nothing makes the image slide back: `OpenListDrag.swift` (two), `MCPTrailSection.swift`, `ReorderLineList.swift`, `OpenListDragTests.swift` (two) and `LaneReorderTests.swift`. An eighth, `OpenListDragTests.swift:133`, tells it of the old rule ("so the chip slid back"). What is true and stays: nothing is written, and the act answers false.

**4. AGREE.** `handleDrop` calls `importGesture` itself; `importFiles` and `importText` are called by four test files and no product one. **Their doc will say so, and the pins stay where they are:** those pins ask about what one gesture does with its files or its words (segmenting, the name for a title, the file left as it was, the undo entry, a refusal's words), awaited to its end, and driving each through `handleDrop` would put an item provider and a wait in front of every one of them without asking anything new; the door itself has its own pins (`aMultiProviderDropRegistersOneCompoundAndOneReport` and the ones after it, `SidebarImportDropTests`, `SnippetsDropTests`).

## THE FIXES AS APPLIED

(Per finding: the pin, its red on the old code, the fix, the commits.)

## THE ORCHESTRATOR'S LINE-BY-LINE CHECK OF THE FINAL ROUND'S FIXES

(Written after the fixes are built and run: each finding against the diff that answers it.)
