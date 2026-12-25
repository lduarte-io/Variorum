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
| L1 | Finding 1: the pin (`ImportFacesTests.aDropThatLandsIsNotToldAnEarlierDropsRefusal`), before the fix | DONE (`3fbb5c4e9`). Its body read OFF SCREEN on the built app of `1e3f35094` (this finding's old code), 19:59: **RED ten times of ten, 2 issues each**, the machine's load over 300; every other body of the suite green |
| L2 | Finding 1: the fix (`ImportModel.swift`) · finding 4 (its doc) | DONE (`a326fa1cb` · `7950cb864`). On the fixed build, off screen: **the pin green ten times of ten**, the rest of the suite green |
| L3 | Finding 3: the comments, in the five files the bounds name | DONE (`e32b13ddc`), comments only |
| L4 | The copy list (finding 2's part) | DONE (`3d0b0ac2d`; the numbers again after the comment pass, `4eb75e436`) |
| L5 | The final comment pass | DONE by area: `e94a262b5` · `9d82b4878` · `5dc9f2b06` · `e2b9e2c7a` (THE FINAL COMMENT PASS, below). `Tools/comment-only`: YES |
| L6 | The checks before the build; the build into `App/Variorum/DerivedData/vx1361-b3`; the four core suites | DONE. **"\*\* TEST BUILD SUCCEEDED \*\*", exit 0, ended 2026-12-24 20:11:23** (begun 20:09:56), from `4eb75e436`, no error line; log `bft-r2-fixed-1.log` |
| L7 | THE WINDOW PLAN | DONE (this commit) |
| L8 | The window; red on old in place; the way back; the walk | PENDING the orchestrator. **No hosted leg has run on any of this** |

**What a fresh session does next:** nothing under `App/` before the orchestrator's word; then L8.

### THE TRACES

**1. AGREE.** `importGesture` (`Features/Import/ImportModel.swift`) keeps the gesture's refusal in the model's own `lastError`: it clears it just before it asks the runner (`:107`), sets it after the runner answers and only when the gesture was refused (`:148`, `:155`), and `outcome` (`:163`) reads it back first. Between the clear and the read stands one suspension, `session.runner.run` (`:114`), and the runner takes its bodies one at a time in the order they came. Two drops in flight on one model therefore go: A clears and waits; B clears and waits behind A; A's body throws `emptyImport` inside the compound, A comes back, sets "nothing to import" and answers with it, rightly; B's body lands its note, B comes back with `imported == 1`, sets nothing, and `outcome` answers with A's words, refusing. The store holds B's note, and the seam says it was refused. The sidebar and the Snippets page each keep ONE model for the page's life (`importer`), so the two drops do share it.
- **New against main**, as the finding says: there each of the two roads set `lastError = nil` after its own success, in the same turn as its report.
- **The other two observable properties do not share the fault for the door's words:** `report` writes `lastReport` and `lastReportIsRefusal` for every gesture and the outcome is read in the same turn.
- **The fix, as the finding names it.** The refusal and the report are locals; the outcome is built from them; the three observable properties are written together, once, after the runner has answered. Nothing better was found: running one drop at a time would hold a second drop's words back behind the first's, and a second clear after a success (main's shape) would still leave the outcome read from what two gestures share.
- **Who reads `lastError`.** No product code: the sidebar and Snippets both take the outcome through `saying` (the page's own `SnippetsAreaModel.lastError` is another property, set from that outcome). Its readers are the pins, each after its gesture has ended, where it reads what it read. While a gesture runs it now keeps the gesture's before it, where it stood nil for that moment.

**3. AGREE.** `drop-answers.swift.txt`, its second question, measured it: SwiftUI runs a `dropDestination`'s action after AppKit has had its answer, so the `false` the action returns reaches nobody. Seven comments say a drop that moves nothing makes the image slide back: `OpenListDrag.swift` (two), `MCPTrailSection.swift`, `ReorderLineList.swift`, `OpenListDragTests.swift` (two) and `LaneReorderTests.swift`. An eighth, `OpenListDragTests.swift:133`, tells it of the old rule ("so the chip slid back"). What is true and stays: nothing is written, and the act answers false.

**4. AGREE.** `handleDrop` calls `importGesture` itself; `importFiles` and `importText` are called by four test files and no product one. **Their doc will say so, and the pins stay where they are:** those pins ask about what one gesture does with its files or its words (segmenting, the name for a title, the file left as it was, the undo entry, a refusal's words), awaited to its end, and driving each through `handleDrop` would put an item provider and a wait in front of every one of them without asking anything new; the door itself has its own pins (`aMultiProviderDropRegistersOneCompoundAndOneReport` and the ones after it, `SidebarImportDropTests`, `SnippetsDropTests`).

## THE FIXES AS APPLIED

**Not done (said first).** No hosted test has run and nothing was on screen: every red and green here was read OFF SCREEN or headless, by print-only programs (`probes/two-drops-offscreen.txt`). They are readings, not the gate. Nothing of this round is walked.

| # | The pin | On the code before the fix | The fix |
|---|---|---|---|
| **1** | `ImportFacesTests.aDropThatLandsIsNotToldAnEarlierDropsRefusal` (`3fbb5c4e9`): blank words dropped, then good words, both on one door while the store's runner is held; each is told what it came to, nothing of the first stands on the model, one note stands | RED, 2 issues: the second drop is told "nothing to import", refusing, and those words are still the model's `lastError`. Ten times of ten | `a326fa1cb`: the refusal and the report are the gesture's own (`importGesture`'s locals), the outcome is built from them, and `lastError`, `lastReport` and `lastReportIsRefusal` are written together at the end. The computed `outcome` that read them back is gone. What each gesture says is unchanged |
| **2**, the copy list | none (a note) | | `3d0b0ac2d`: "dropped text" and "There is no group to add it to yet — make one first." (batch 3's; the list lacked it) added; "Added to “X”." moved to its one home, and said for a dropped row too; 353 lines whose numbers had moved, found by a program over the tree, for every file of this run the list names. 82 bullets quote words that left those files before this run: the list says so, and they keep their old place |
| **3** | none (comments) | | `e32b13ddc`: eight comments in five files. `Core/Views/ReorderLineList.swift` and `LaneReorderTests.swift` are not otherwise this run's; one sentence in each |
| **4** | none (a comment) | | `7950cb864`: `importFiles` and `importText` say that they are the pins' entries and that a drop comes through `handleDrop` |

**How finding 1's pin holds the first drop open.** A turn of the test's own on the store's one runner waits at a gate, so both drops come to the runner and wait there in the order they were made; no sleep holds them. **Everything runs in the test's dependency scope:** `handleDrop` makes its task from the caller's, and the note is minted in it, so no random source is missing (O-1361-5). Nothing outside the runner can say that a drop is waiting there, so after each drop a blank one is dropped on a second door over a runner of its own and heard to its end: it goes the same way, later and further, and lands nothing. If that ever answered too soon, the pin would be green on the old code; on the fixed code it cannot be red for it.

## THE FINAL COMMENT PASS

**What was read, plainly.** Every comment line this run added or changed, one by one, in all 35 product files and 22 test files; and in the rest of those files every comment a search finds that names a drag, a drop, a light, an outline, the import, a receipt, a raw error or a capture of tokens. The rest of the big files (`BookView.swift`, `SidebarView.swift`, `BlockDecor.swift`, the Canvas) was not read line by line; the message of `5dc9f2b06` says "read whole" of Write and the Canvas, and that is more than was done.

| Area | Commit | What changed |
|---|---|---|
| The sidebar and the import | `e94a262b5` | The import's door says why BOTH reorder lists stand their drops down at rest (it named the Open list alone), in eight lines for eleven, and no longer says that every row dragged in the app is refused (the two grips are not). `NoteDragToken` names no rule that holds everywhere. The import's head said "one transaction per gesture": it is one undo entry |
| The Bookcase and Snippets | `9d82b4878` | `NoteRowDrop`'s head said that a row is dark wherever the drop would only refuse; it is where the hold can tell, and it lights for a gathering it will tag. `ImportDropOutline` names its third surface. Two layout notes said what had stood; one doc had two pointers |
| Write and the Canvas | none | Nothing needed changing in `BlockDecor.swift`, `CanvasView.swift`, `CanvasViewModel.swift` or `ReorderDropRule.swift`. So `notes/TEXTKIT2_NOTES.md` was not read in this session. `notes/MCPSpec.md` was, in full, before finding 3's line in `MCPTrailSection.swift` |
| The words and the capture doors | `5dc9f2b06` | `macPlainFailure` said it is for failures that are no refusal: it is said for a refusal nothing words too. `CaptureUndoAndFocusTests.swift` (not this run's file) said that a capture of tokens alone clears the box: this run ended that |
| The tests | `e2b9e2c7a` | The drop-door pin's comment named the File menu as a caller of `importFiles` and two ladder rounds; one doc was wrapped |

**The verdict of `Tools/comment-only --base 3d0b0ac2d -- App/Variorum`:** "comment-only: YES — 12 changed Swift file(s), each identical with comments stripped". From the fix's commit (`--base a326fa1cb`), so with findings 3 and 4 in it: "comment-only: YES — 16 changed Swift file(s), each identical with comments stripped". `VariorumInfo.plist` was not changed.

## THE CHECKS

- **The left-windows scan**, its own code in a print-only program over this tree, 20:12: 925 files, 346 make a window, **0 tests uncovered**, nothing unparsed. `ImportFacesTests.swift` makes none.
- **The standing source pins, headless over this tree, all as they ask** (twenty pins): `DeadVocabularyTests` (4), `StatusSeamVocabularyTests` (2), `RawErrorSweepTests` (2), `CopyRegisterPinTests`' source walk, `NoLiteralColourTests` (2), `ChromeLineLimitTests` (1), `AlertCancelSweepTests` (2), `DragPayloadTests`' three walks, `OpenListDragFaceTests`' three that read the sources.
- **The pins that ask a named file for words.** A program took every string and pattern in the 273 test files that read a file and counted each in every Swift file changed since round 1's green build (`1e3f35094`), before and after. No phrase or scan pattern that a pin asks of one of those files moved; what moved is common words of the comments, and strings that only look like patterns. `VocabularySweepTests`, `Phase13pCopySweepTests` and `CommitVocabularyTests` read values, or files this round did not touch.
- **The four core suites that read the app's sources**, by filter, ended 20:13:16: "✔ Test run with 6 tests in 2 suites passed after 15.254 seconds." and "✔ Test run with 5 tests in 2 suites passed after 1.537 seconds." (log `core-r2-pins.log`).
- **No DEBUG name was added or used.** Nothing under `App/Variorum/Shared/`, `Sources/` or `Tests/`; `DocumentImporter.swift` untouched.
- **Machinery.** One build of the app (none running at its start), five small compiles of print-only programs at `nice -n 10` (one of them failed), one core run, one at a time. No debugger, sampler or tracer; no stage claim; no app started; no preference file left.

## FOR THE ORCHESTRATOR (none built)

1. **Nine files still say that a SwiftUI `dropDestination` "cannot be driven by a synthetic drag" in the test host**, which this run's `SwiftUIDropDrive` does through AppKit's own destination steps (what cannot be done is to START a drag): `BookPanelView.swift`, `BookLanes.swift`, `ReorderLineList.swift`, `LaneDropLineTests`, `BookDropFaceTests`, `LaneReorderTests`, `ListLaneRowDropTests`, `EmptyLaneDropTests`, `ChapterDropLineTests`. Seven are not this run's files and the bounds allow one sentence in the other two. A line for a residual ticket.
2. **`ChipRefusals.message`'s comment** (`Features/BookView/MembershipChip.swift`) says "never a raw dump" of a table whose last resort is one. Older than the run, and VX-1434 closes the line itself.

No PROVISIONAL call was made in this round.

## THE WINDOW PLAN (every leg `test-without-building` through `Tools/hosted-run --targeted`; normal host, no knobs)

**1. The product.** `App/Variorum/DerivedData/vx1361-b3`, built from `4eb75e436` (20:11:23); every commit after it is `notes/` only (`git diff --stat 4eb75e436 HEAD -- App Sources Tests Package.swift` prints nothing). The app's and the test bundle's signatures verify. Main is the round's merge-base still, but for the board snapshot.

**2. The commands** are round 1's (`ladder-round-1.md`, THE WINDOW PLAN, the zsh lists as they stand: `X`, `pins`, `reg`), from `~/dev/variorum-vx-1361/App/Variorum`, with one list for P0:

```zsh
p0=(-only-testing:VariorumTests/ImportFacesTests)
# ../../Tools/hosted-run --targeted --evidence DerivedData/vx1361-r2-w/<leg> --expect-at-least <N> \
#   -- xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' "${sel[@]}"
```

`ImportFacesTests` is the one suite whose compiled code changed. `pins` already holds every wording and vocabulary sweep (`DeadVocabularyTests`, `VocabularySweepTests`, `CommitVocabularyTests`, `StatusSeamVocabularyTests`, `SnippetsVocabularyTests`, `CopyRegisterPinTests`, `Phase13pCopySweepTests`) and every suite that asks the import what it says (`RefusalFaceWordsTests`, `SnippetsDropTests`, `SidebarImportDropTests`, `ConfirmationsSettingTests`, `CRLFImportDoorTests`, `DragPayloadTests`). The counts are from the declarations, a parameterized test counted once; the same count gives round 1's three totals exactly on `1e3f35094` (61, 218, 702), and of all suites only `ImportFacesTests` has moved since, 8 to 9. Every name is a declared type, none is named twice, and the two lists share none.

**3. The legs, in this order. P0 first and alone: if it is not green, stop there.**

| Leg | Selection · `--expect-at-least` | Predicted, before it runs |
|---|---|---|
| **P0** | `p0` · 9 | "✔ Test run with 9 tests in 1 suite passed", no issue, no restart, no warning of a missing random source |
| **F1** | `pins` · 219 | "✔ Test run with 219 tests in 35 suites passed" |
| **F2** | `reg` · 700 | "✔ Test run with 702 tests in 115 suites passed", two of them skipped by their own knob (`SidebarSectionWindowMountTests`' two trace legs), so 700 execute |

**4. RED ON OLD, in place (O-1361-6's road), at the orchestrator's word, after P0, F1 and F2.** With everything committed, and named in the plan first. **One** product file goes back to the pin's own commit, uncommitted, and no test file:

```zsh
cd ~/dev/variorum-vx-1361; F=App/Variorum/Variorum/Features/Import/ImportModel.swift
git show 3fbb5c4e9:$F > $F
```

That content is round 1's fixed state of the file (`1e3f35094`'s, byte for byte): the fix, finding 4's doc and one corrected comment go, and nothing else. The other files changed since then changed by comments alone and stay. No test names a symbol the fix added or removed. The way back: `git restore --worktree` of the one file, an empty `git diff`, a clean `git status`, one more incremental build.

| Leg | Selection · `--expect-at-least` | Predicted, before it runs |
|---|---|---|
| **O1** | `p0` · 9 | 9 tests in 1 suite. **Exactly 1 fails, by 2 issues**: `ImportFacesTests.aDropThatLandsIsNotToldAnEarlierDropsRefusal`; 8 pass |

| The red's issues | What they print |
|---|---|
| `ImportFacesTests.swift:323` | "the second drop's own words: [Variorum.ImportModel.Outcome(words: "nothing to import", refusing: true)]" |
| `ImportFacesTests.swift:324` | "and nothing of the first stands on the model" (`importer.lastError` is "nothing to import") |

A red that says "premise: the store's runner is held" or "premise: neither drop is over while the runner is held" is the rig's and not red on old. The pin green in the leg would mean that the second drop came to the runner only after the first was over, which it has not done in ten readings: run it once more before calling it hollow.

**For the walk:** nothing new to see. Two drops in flight need the store busy; the rows of the third walk's kit that drop a file or words on the sidebar and on Snippets cover what each says.

## THE ORCHESTRATOR'S LINE-BY-LINE CHECK OF THE FINAL ROUND'S FIXES (read from the diffs by the orchestrator, 2026-12-24 20:17; the hosted readings are added below when the window has run)

No later round reads these fixes, so each is read here against the finding it answers.

**Finding 1 (a landed drop told an earlier drop's refusal) — the fix `a326fa1cb`, one file, `Features/Import/ImportModel.swift`, 15 lines added and 18 removed.**
- *What the finding asked:* the gesture's error in a local, the outcome built from locals, the observable properties written once at the end.
- *What the diff does, line by line:* `importGesture` declares `var refusal: String?` beside its other locals; the two places that used to write `lastError` (the whole-line refusal of dropped text, and the catch around the store's turn) now write `refusal`; the opening `lastError = nil` is gone with its comment; `report(…)` became a `static` function that RETURNS the line and writes nothing; after it the function sets `lastError = refusal`, `lastReport = report` and `lastReportIsRefusal = (imported == 0)` in three adjacent lines with no suspension between them, and returns an `Outcome` built from the locals (the refusal first, else the report), where it used to return a computed `outcome` that read the shared properties. The computed `outcome` is deleted.
- *Read whole:* the function has ONE exit, so no early return skips the final writes; nothing between the store's answer and the writes awaits, so the three properties are written together; a gesture that ends without a refusal now leaves `lastError` nil, which is what main did after a success.
- *Does it answer the finding:* yes. What a gesture returns can no longer be another gesture's words, because it never reads the shared properties. The order of the answer (a refusal before a report) is unchanged.
- *The pin `3fbb5c4e9`* (`ImportFacesTests.aDropThatLandsIsNotToldAnEarlierDropsRefusal`): the store's one runner is held by a turn of the test's own; a blank drop and then a good drop are made on one door, each followed by a drop on a second door that is heard to its end, so that both are known to be waiting; a premise requires that neither has answered; the turn is let go; then it asks that the first was told "nothing to import", refusing, the second "Imported 1 note.", not refusing, that `lastError` is nil, and that one note stands. That is the finding's scenario and nothing else. By the implementer's off-screen runs it is red ten times of ten on the code before the fix (2 issues) and green ten of ten after.
- *One thing noted and left:* the pin waits for the second drop's answer in a bounded poll (2,000 turns of 2 ms). On a Mac under very heavy load a slow answer would read as a failure of the last expectations, not of a premise. It is the target's standing poll shape; if it ever goes red on a loaded run it is read by the gate rule (a second run at low load) and its bound is raised then.

**Finding 4 (two entries with no product caller) — `7950cb864`, comments only.** The docs of `importFiles` and `importText` now say they are the pins' entries and that a drop comes through `handleDrop`. Read in the file: both still call `importGesture` and nothing else. Answered.

**Finding 3 (comments that said the drag image slides back) — `e32b13ddc`, comments only, eight comments in five files** (`OpenListDrag.swift`, `MCPTrailSection.swift`, `ReorderLineList.swift`, `OpenListDragTests.swift`, `LaneReorderTests.swift`), two of them outside this run's files by the bounds above. Answered.

**Finding 2's copy list — `3d0b0ac2d` · `4eb75e436`.** "dropped text" and "There is no group to add it to yet — make one first." are added; 353 entries' line numbers are level with the tree; 82 entries quote words that left their files before this run, and the list says so. The rest of finding 2 is the plan file's and was corrected there in place.

**The comment pass — `e94a262b5` · `9d82b4878` · `5dc9f2b06` · `e2b9e2c7a`.** Run by the orchestrator over everything after the fix's commit: `Tools/comment-only --base a326fa1cb --tip HEAD -- App/Variorum` answers "comment-only: YES — 16 changed Swift file(s), each identical with comments stripped". **Its reach, said as the implementer said it:** every comment line the run added or changed was read; in the rest of each touched file only the comments a search finds that name a drag, a drop, a light, an import, a receipt, a raw error or a capture of tokens. Write's and the Canvas's files needed no change. One file outside the run was corrected by one comment (`CaptureUndoAndFocusTests.swift` said a capture of nothing but tokens clears the box).

**Left by the round, for tickets:** nine files still say a SwiftUI drop target cannot be driven in the test host, which this run's drop rig does (what cannot be done is to START a drag); `ChipRefusals.message`'s comment says "never a raw dump" of a table whose last resort is one (VX-1434's line).
