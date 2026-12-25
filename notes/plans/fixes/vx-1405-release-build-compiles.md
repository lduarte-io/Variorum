# VX-1405 — the Release build compiles again: the Book Panel's drop-line marker named a Debug-only type

**STATUS: CLOSED 2026-12-24 (PR #89, merge `2b5fe4221`).** `/run-phase`, inside the 1.7 release (the run VX-1259, whose record is `notes/plans/fixes/vx-1259-release-17-ready.md`). Branch `vx-1405-release-build-compiles`, worktree `~/dev/variorum-vx-1405`, the Pro. It is the one app-code change between the tree the wave's gate ran on and the 1.7 that ships.

## FOR A LATER READER

**What it was.** The 1.7 release build stopped at its archive step: main did not compile in the Release configuration. Two lines of the Book Panel built the argument of a Debug-only recorder from a Debug-only type, outside any `#if DEBUG`. Debug builds compiled, every test ran, and no gate builds Release, so the release script was the first to see it, ten days after it merged.

**The fix as built.** One file, `App/Variorum/Variorum/Features/BookView/BookPanelView.swift`, four added lines: each of the two `.panelDropLineProbe(…)` calls stands inside a postfix `#if DEBUG … #endif`. Nothing was changed or removed (`008147ae4`; THE FIX).

**Why the wave's gate still speaks for 1.7.** A Debug build compiles the same statements as before. Shown two ways (THE PROOF THAT DEBUG IS UNCHANGED): by construction, and by compiling the one file before and after with the app's Debug flags, 19,632 lines of the compiler's intermediate output, none different once line numbers are matched. The stage holder read that proof and ruled that the whole-Mac gate on the tree `13220346c` stands for this merge; the author was told she could ask for the whole run regardless.

**The evidence lines.** The pin, red on main `952e8b6a0`: "** ARCHIVE FAILED **", "BookPanelView.swift:618:45: error: cannot find 'BookPanelDropProbe' in scope". Green on the fix, the same archive step run alone: "VERDICT: PASS — 57 of 57 checks". The hosted leg, forty suites: "✔ Test run with 258 tests in 40 suites passed after 98.230 seconds." (258 of 258, none skipped). The phone app in Release: "** BUILD SUCCEEDED **". The core package in Release: "Build complete!".

**The search for the same shape elsewhere** found none, by a text sweep (THE SWEEP) and, in the cold review, by a type-check of the whole Mac app module without `DEBUG`: red on the old tree with exactly the two known errors, green on the fix.

**The review.** One round, Opus, cold: no blocker, no major, three minor and three nits, all about the record; no code change asked (THE LADDER).

**Open.** Nothing of the fix's own. `OneSyncKeysLeafCompositionTests`, the one source-walking suite the hosted leg missed (THE LADDER, finding 2), ran with the release's first-run tests on the merged tree `a5b970bd1`: "✔ Test run with 12 tests in 2 suites passed after 42.051 seconds." The Release compile of the merged tree is the release build itself, which passed: 1.7 (17175), "VERDICT: PASS — 58 of 58 checks". The gap that let this through is VX-1406 (no gate builds Release). The tidy-up of the marker's two guards is VX-1408. Both are recorded in `notes/plans/fixes/vx-1259-release-17-ready.md`, THE RELEASE.

## LIVE STATUS

**Not done by the implementer:** no Release compile of the Mac app's own sources, in any form (the brief leaves it to the release script); no hosted test; nothing walked, since the fix changes nothing a person can see.

| Piece | State |
|---|---|
| The mechanism, traced | DONE (below) |
| The fix: the two call sites | DONE (`008147ae4`); the Debug app and its tests compile on it |
| The proof that the Debug build's code is unchanged | DONE — by construction and by measurement (below) |
| The sweep for the same shape elsewhere | DONE by text: no other break found; the compilers' half is the next rows |
| A Release compile of the phone app (headless) | DONE — succeeded |
| A Release compile of the core package for the Mac (headless) | DONE — succeeded |
| The list of suites for the hosted leg | DONE (below): 40 named and run; one more walker found by the review and not yet run (THE LADDER, finding 2) |
| The full Release compile of the Mac app: the release script's own archive step | DONE on `ca872d653` — "VERDICT: PASS — 57 of 57 checks", exit 0 (EVIDENCE) |
| `BookPanelDropLineTests` and the suites that read the changed file, hosted on the tip | DONE — "✔ Test run with 258 tests in 40 suites passed after 98.230 seconds." (executed 258, skipped 0) |
| The cold review (Opus, `notes/REVIEW_PROMPT.md` verbatim) | DONE — one round: 0 blocker, 0 major, 3 minor, 3 nit; the ladder closes at round 1 (THE LADDER) |
| The PR and the merge | DONE — PR #89, merged `2b5fe4221` on the stage holder's GO |

## THE MECHANISM

Found by the 1.7 release build on 2026-12-24. `Tools/Release/release.sh --version 1.7` on main `952e8b6a0` stopped at its archive step. Its own lines:

- "** ARCHIVE FAILED **"
- "BookPanelView.swift:618:45: error: cannot find 'BookPanelDropProbe' in scope"
- "BookPanelView.swift:624:45: error: cannot find 'BookPanelDropProbe' in scope"

Read in `App/Variorum/Variorum/Features/BookView/BookPanelView.swift`: `panelDropLineProbe(_:)` is a private view modifier that applies a recorder under `#if DEBUG` and returns `self` otherwise. Its two call sites, in the row's two insertion-line overlays, build their argument with `BookPanelDropProbe.lineName(above:)` and `BookPanelDropProbe.lineName(below:)`. The enum `BookPanelDropProbe` is declared inside `#if DEBUG`. So the argument expression does not compile in a Release build, though the modifier it feeds does nothing there.

It came in with the Book Panel's drop lines (`28fab62e9`, VX-1232's batch 4). The Debug build compiles it, so every hosted test ran. No gate builds the Release configuration: the release script was the first Release compile of the Mac app since 1.6. That gap is VX-1406.

The pin is the release script's archive step: red on `952e8b6a0` as quoted, green on the fix.

## Review foci

Written before any fix existed.

1. **The Debug build's code is the same as before the fix.** The tests that ran on the wave's gate tree speak for 1.7 only if this holds. Check the proof, and check the diff for anything a Debug build would compile differently.
2. **The Release build compiles whole,** not only past these two lines: the archive stopped at its first errors.
3. **The same shape nowhere else:** a name declared only under `#if DEBUG` and used outside it, in the Mac app, the shared code, the phone app and the core package. Say what was searched and how, and what no compile covered.
4. **Nothing else changed.** No behaviour, no test, no pin, no comment that the fix does not make false.

## THE FIX

One file, `App/Variorum/Variorum/Features/BookView/BookPanelView.swift`, four added lines and no removed or altered one. Each of the two `.panelDropLineProbe(…)` calls in `PanelDropSite.body` now stands inside a conditional block of its own modifier chain (SE-0308):

```swift
Rectangle().fill(tokens.ring).frame(height: 2)
    #if DEBUG
    .panelDropLineProbe(BookPanelDropProbe.lineName(above: lineID))
    #endif
```

The lower line's chain keeps its two further members (`.frame(height: 0, alignment: .top)` and `.allowsHitTesting(false)`) after the `#endif`. In Release each line is drawn as before without the recorder, which is what the modifier's own `self` branch gave. The file already uses this form four lines at a time for its grip and mark probes (`chapterRow`).

The modifier `panelDropLineProbe` itself is untouched, its `#else` branch included; Release now has no caller for it, which Swift does not warn about. No comment became false: "The DEBUG recorder of where a panel row's LIT line draws." still says what it is.

The shape was first checked on a standalone snippet of the same two chains, `swiftc -typecheck` with and without `-D DEBUG`: the old form fails without DEBUG with the release script's own error ("cannot find 'Probe' in scope", twice) and compiles with it; the new form compiles both ways.

## THE PROOF THAT DEBUG IS UNCHANGED

**By construction.** `git diff 952e8b6a0 008147ae4 -- App` is four added lines in one file, each of them `#if DEBUG` or `#endif`; no other line is added, removed or changed. The Debug configuration defines `DEBUG` for every target: the project-level Debug settings carry `SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)"` (`App/Variorum/Variorum.xcodeproj/project.pbxproj`, the one place that setting appears; the project-level Release settings have none), and the build log's own compile of the app module carries `-DDEBUG`. With it defined, the compiler sees the same tokens in the same order as before.

**By measurement.** This one file was compiled before (`952e8b6a0`) and after (`008147ae4`) with the app module's own flags, read from the Debug build's log, to SIL and to an object. Left out were `-g` and the coverage flags, which only record source positions. The script and its method are `notes/plans/vx-1405/probes/debug-code-before-and-after.py.txt`. Its lines (Swift 6.4, Xcode 27.1):

- "padded vs new: SIL 19632 and 19632 lines, 0 differ". "Padded" is the old file with a blank line where each new condition line stands, so the two files' line numbers agree. The compiler's random per-run ids are numbered in order before the compare.
- The objects of those two are the same size (1,392,232 bytes) and differ in one 16-byte block, the same block in which two compiles of the SAME file differ.
- "old vs new: … 5 differ": without the padding, five integer literals move: 621 → 623, 674 → 678, 678 → 682, 687 → 691, 690 → 694. They are source line numbers, passed with the file's name to the compiler's own main-actor check, for calls that stand below the added lines.
- The control, the old file without its first marker call, is seen: the SIL is 15 lines shorter and the object's size changes.

So a Debug build runs the same code; the one trace of the fix is the line number a failed main-actor check would print for five closures in this file.

**The Debug compile of the whole Mac app with its tests**, headless, on `008147ae4`: `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/variorum-vx1405" -disableAutomaticPackageResolution`, exit 0, its own last line "** TEST BUILD SUCCEEDED **". The product, for the hosted leg:

- The app: `~/Library/Developer/Xcode/DerivedData/variorum-vx1405/Build/Products/Debug/Variorum.app`, version 1.7, build 17135 (the commit count at `008147ae4`), bundle id `io.lduarte.Variorum.debug`.
- The test-run file: `Variorum_Variorum_macosx27.0-arm64.xctestrun`, in the `Products` folder above it.

## THE SWEEP

**No other break of this shape was found.** The script is `notes/plans/vx-1405/probes/debug-only-names.py.txt` (run it from the repo root; `--members` adds the last group below, `--selftest` its own check).

**It is red on the old tree.** On `952e8b6a0` it names exactly the two known sites, `BookPanelDropProbe` and its `lineName`, at `BookPanelView.swift:618,624`. On the fix those are gone and nothing else moved.

**What it can see.** It reads the text of every Swift file in the Mac app, the shared code, the phone app, the command-line shim and `Sources/`, one module at a time, so a name the phone declares never hides one the Mac app lacks. It leaves out comments and string text but keeps code inside an interpolation, and follows the conditions' nesting. It reports a word used by Release code when the module declares it only under `#if DEBUG`: types, members, functions, cases, locals, argument labels, imports.

**What it cannot see.** Types. A DEBUG-only member read off a value (`model.thing`) is not a hit when another type declares the same word for Release; the last group lists every such word for a reader instead. An overload picked by type, a conformance needed by inference and a macro's expansion are outside it altogether. The compiler is the authority.

**Every hit, judged.** All are fine: each word is declared by the system, by the package, or by the Release code that uses it, and only happens to share its spelling with something a probe declares.

| Word | Where Release uses it | Why it is fine |
|---|---|---|
| `Reader` | `Shared/Protection/LookInsideModel.swift:87,171`, `ProtectionCopyDoors.swift:88` | the package's `ProtectionCopyPeek.Reader` |
| `Shown` | `BookView.swift:1886` | the package's `BookMintPlacement.Shown` |
| `negations` | `RuleEditor.swift:916,925,1044` | the package's `RuleEditing.Row.negations` |
| `hideOwned`, `gatheringName` | `MCPPaneCopy.swift:2043,2100,2249`, `BookSettingsSheet.swift:793,873`; `MembershipChip.swift:475`, `CollectReceiptCopy.swift:95` | the package's `Reading.hideOwned` and cases in `Operations+MCPWrites.swift`; the last two are one shared function's own argument |
| `noteIDs` | 18 lines in 12 Mac files | an argument label of the package's queries and of `SidebarRowLeads` / `WingFollow` |
| `Settings`, `identifier`, `flipped`, `toScreen` | `VariorumApp.swift:458`; 18 lines in 11 files; `WingDot.swift:42`, `CalloutMenu.swift:131`; `CaretPress.swift:102` | SwiftUI, Foundation, AppKit and UniformTypeIdentifiers names |
| `until` | `TakesViewModel.swift:1404,1443`, `EditorViewModel.swift:2667,2703` | a tuple's own label, declared on the first line of each pair |
| `anchors` | `ReadTierClickPlace.swift:206` | an AppKit layout call's argument |
| `real:` | `StoreLocation.swift:38` | the `.real : .dev` of a conditional expression, misread as a label |
| `starred`, `open`, `hit`, `layout` | `SidebarView.swift:1295`, `BookFoldDisclosure.swift:147` | the enum's own cases, declared for both builds on that line |
| `import Synchronization`, `import OSLog` (DEBUG-only imports) | `TakesRailGlide.swift`, `PaneSurface.swift` | their one use each (`Mutex`, `Logger`) is itself under `#if DEBUG` |
| `max`, `Result`, `Run`, `lo`, `runs` (the phone's spike files) | the phone app and the shared code | the standard library's names, `MarkdownRendering.Run` and its `runs`, and a local declared on its own line |
| `anchors`, `noteIDs`, `journalTrait`, `regions`, `rng`, `hasher`, `c`, `frag`, `confirmReplace` | listed apart by the script | a parameter or closure argument of the Release code that uses it |

The last group is 135 DEBUG-only members in the Mac app and 1 in the phone app that share a word with a Release declaration; 72 of them have no Release use that could be them. The rest were read by receiver, and each reads off another value. The three nearest misses, opened: `BookFoldDisclosure.probeKey` (the bare uses are an initialiser's parameter and the style's own field), `PaneTextView.notePublishedHeight` (the caller is the coordinator's own function of that name, whose body is under `#if DEBUG`), and `AppServices.allowsSync` (a value of the sync session's; the one call of the function stands under `#if DEBUG`).

**Which compiler covers what.** The Mac app's own sources (`App/Variorum/Variorum`), the shared code as the Mac app builds it and the command-line shim got their Release compile from the release script's archive step, run alone by the orchestrator (EVIDENCE): the implementer made none, by its brief. The phone's Release compile covers the phone app, the shared code as the phone builds it and `VariorumCore`. A Release compile of the whole core package for the Mac, `VariorumMCP` and `VariorumMCPSocket` included, was made headless with `swift build -c release --only-use-versions-from-resolved-file`: exit 0, "Build complete! (144.63 sec)".

## THE PHONE'S RELEASE COMPILE

From `App/Variorum`, on `990e93c6d` (its app code is the fix's): `xcodebuild build -scheme VariorumMobile -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/variorum-vx1405-phone-release" -disableAutomaticPackageResolution CODE_SIGNING_ALLOWED=NO`. Exit 0, its own last line "** BUILD SUCCEEDED **", no error line. It was a true Release compile: the module was built with `-O` and its flags carry no `-DDEBUG`. The folder is deleted.

## THE HOSTED LEG: WHAT TO RUN

By type name, all in the target `VariorumTests`. None was run by the implementer: hosted tests need the stage. Found by search: every test that names the panel's view, its probes or its file, and every test that walks a folder holding the file (each walker's root was read).

**Mounts the Book Panel (5):** `BookPanelDropLineTests`, `BookPanelDragGateTests`, `BookPanelMCPMarksTests`, `BookPanelOpenNoteMarkTests`, `MCPSharedIconClickTests`. Only the first reads the drop-line marker. The note page also hosts the panel, but its open panel is private state that starts empty, and no suite opens this one there.

**Reads the panel's declared acts (5):** `BookPanelDeclarationTests`, `BookPinRegistryTests`, `CapabilityRegistryTests`, `MCPSharedRowsRulesTests`, `TutorialMCPChapterTests`.

**Reads the file's text by name (2):** `BookDragPayloadTests`, `PrivateMarkFaceTests`.

**Walks the Mac app's sources, this file among them (28 named here; the review found a 29th, `OneSyncKeysLeafCompositionTests`, which borrows another suite's walker through a typealias and so was missed by the search; THE LADDER, finding 2):** `AlertCancelSweepTests`, `BadgeFamilySplitTests`, `BecameActiveOneRoundTests`, `BookCopyFamilyTests`, `ChromeLineLimitTests`, `ChromeMenuRowSizeTests`, `DataSafetySearchIndexTests`, `DeadVocabularyTests`, `DragTypeDeclarationTests`, `DuplicateDoorsTests`, `FollowDoneNoticeTests`, `GlyphRainTests`, `MarkdownPaletteWritersTests`, `MCPAsksWaitTests`, `MCPIconTwinsTests`, `NoLiteralColourTests`, `OneInputPathTests`, `OneRefreshAuthorityCompositionTests`, `OneTimeCodeAutoFillTests`, `PaletteDerivationTests`, `PaneFindFaceTests`, `PaneLineMetricsScopeTests`, `StatusSeamVocabularyTests`, `TourScriptTests`, `UnfiledWordTests`, `VM61MacStatusSeamPinTests`, `VM62MacRefusalWordsPinTests`, `WordsFieldsConcealTests`.

**Core suites that walk the same sources (5), run headless on the fix:** `MCPProviderNeutralityTests`, `OutflowRetirementTests`, `UndoLabelVocabularyTests`, `SQLiteMemoryStatisticsSourcePinTests`, `NoteMemorySeamSourcePinTests`. The implementer quoted "Test run with 22 tests in 5 suites passed after 3.840 seconds.", which is not those five suites' own result: they hold 13 tests in two test bundles and print two lines. The cold reviewer ran the five on the fix and read "2 tests in 1 suite passed" and "11 tests in 4 suites passed" (THE LADDER, finding 3).

## THE LADDER

### Round 1 — Opus, cold, `notes/REVIEW_PROMPT.md` verbatim, on tip `ca872d653` (it also read the two record-only commits that landed while it worked)

0 blocker · 0 major · 3 minor · 3 nit. None asks for a change to the fix or a rebuild. With no blocker or major, **the ladder closes at round 1.** Every fix below is to this record, made by the orchestrator, and changes no code.

| # | Severity | Finding | Disposition |
|---|---|---|---|
| 1 | MINOR | The gap that let this through had no owner: the record said no gate builds Release and stopped there. The reviewer showed a cheap check: a type-check of the whole Mac app module without `DEBUG`, no product made, red on the old tree with exactly the two known errors and green on the fix. | AGREED. The gap is VX-1406 (filed during this run, before the review); its comment carries the reviewer's check and readings; the script is kept as text under `notes/plans/vx-1405/probes/`. Not built on this branch. |
| 2 | MINOR | The list of source-walking suites missed one, `OneSyncKeysLeafCompositionTests`, so the hosted leg did not run it. The fix cannot turn it red: it counts constructions of two protection types and checks a few wiring lines in other files. | AGREED. The list says 29. The suite runs with the release's next hosted leg, on the merged tree; the merge does not wait for it, for the reason the reviewer traced. |
| 3 | MINOR | The quoted line for the five core suites was not their own result. | AGREED. The record now says so and gives the reviewer's own two lines. All five pass on the fix. |
| 4 | NIT | The marker's Release half is now dead, and its Debug guard stands in two places; a caller copying the lane's marker would repeat the break. | AGREED, NOT NOW: it would change code a Debug build compiles and void the proof and the leg. VX-1408. |
| 5 | NIT | Two small flaws in the kept sweep script: a dead assignment in `scan()`, and a self-test that compares line numbers only (7 hits against 6 expected still prints OK). | RECORDED, not changed: the script is a kept probe, its hits were each judged by hand in THE SWEEP, and the reviewer's compiler check now stands beside it. |
| 6 | NIT | Two sentences of this record were out of date after the archive and the leg. | AGREED, corrected. |

Its clean bill, kept short: the four foci each solid. Debug unchanged: the kept probe re-run, every number the same. Release compiles whole: the app module compiled to optimised intermediate output without `DEBUG`, 612 files, 0 errors, no probe or recorder type in the output; the archive's kept files read (57 PASS, 0 FAIL). The same shape nowhere else, by text and now by compiler. Nothing else changed: no test, pin or other source in the diff, no comment made false. `BookPanelDropLineTests` does read the marker, so it was the right suite.

## FOR THE ORCHESTRATOR

- No product question came up, and nothing was marked PROVISIONAL.
- If the archive stops again on another DEBUG-only name, a compile check of the Mac app's sources without `DEBUG` that makes no app would list every such error at once. It was not done because the brief forbids any Release build of the Mac app; whether a check with no product counts is the orchestrator's call. **Answered:** the archive passed, and the cold reviewer made exactly that check (it makes no product, so the fence did not cover it): 612 files, 0 errors on the fix, the two known errors on the old tree. Its script is kept at `notes/plans/vx-1405/probes/release-typecheck.py.txt`, and a standing check of that kind is VX-1406.
- The Debug product was built at `008147ae4`, so its build number is 17135. The later commits change only this record and the probes, but they raise the commit count, so a build made at the tip would carry a higher number.

## EVIDENCE

- The red, on main `952e8b6a0`: quoted under THE MECHANISM; the console log is kept at `~/dev/variorum-builds/1.7-release-console.log` on the Pro until this ticket closes.
- The Debug compile of the Mac app with its tests, the phone's Release compile, the core package's Release compile and the core suites that read the app's sources: each quoted in its own section above.
- **The Release compile of the Mac app on the tip** (`ca872d653`, 2026-12-24 02:06 to 02:17, the release script's archive step run alone: `Tools/Release/archive-and-export.sh --out … --version 1.7 --build 17137`, at a zero-instance window given by the stage holder): "VERDICT: PASS — 57 of 57 checks" and "archive-and-export.sh exit 0". The archive and the Developer ID export both built; the export read 1.7 (17137). This is the pin, green: on `952e8b6a0` the same step ended "** ARCHIVE FAILED **". The script warned that one registration of an archive-intermediates copy was left with the system; every app bundle it made was unregistered and its whole output folder deleted, and none whose path still exists was listed afterwards. Nothing was launched. Its `verify.txt` and `BUILD-INFO.txt` are kept beside the console logs in `~/dev/variorum-builds/` on the Pro.
- **Read on that export, before anything is notarized:** the app's binary and its embedded `variorum-mcp` carry no coverage sections (`otool -l`: no `__llvm_prf` or `__llvm_cov` section). The phone's plain builds do carry them; that is another effort's finding and not this fix's.
- **The hosted leg** (`Tools/hosted-run --targeted`, tree `4fd39cb26`, the Debug product built at `008147ae4`, which the tip differs from only under `notes/`; 2026-12-24 02:19 to 02:21, the stage holder's claim): the forty suites that mount the Book Panel, read its declared acts, read the changed file by name or walk the Mac sources. "✔ Test run with 258 tests in 40 suites passed after 98.230 seconds." Executed 258 (passed 258, failed 0), skipped 0, from the result bundle; 40 suites named, 40 started; "VERDICT: GREEN (0) - 258 test(s) executed over 1 run(s)"; the driver released the claim. The floor of 258 is the wave gate's own enumeration of those suites (the same test code), none disabled. No crash report was filed in the run's minutes.
