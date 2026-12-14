# VX-1323 — the stage windows, as run

Every hosted window and walk of this run, entered by the orchestrator the turn it ends: the claim, what ran, and the run's own result line. The plan's ledger (`notes/plans/vx-1323-execution-plan.md`, section 7) points here.

## Window 1 — batch 1's hosted Mac suites (2026-12-13, claim `vx-1323` 23:26:48 → released 23:27:41, at dec11's GO)

`xcodebuild test-without-building -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1323-b1`, from `App/Variorum/`, the product batch 1 built at its closing tree (`da6bac546`), 16 suite types by `-only-testing:VariorumTests/<type>`: TagSweepTests · SettingsTagsWingFollowTests · VX889GatheringMintWingTests · VX960CreateTagWingTests · TagsRefusalWordsTests · TagAndFolderTests · FreeTypedTagTests · VX1149RowSwatchTests · TagColorSelectorTests · TagColorDoorTests · CapabilityRegistryTests · VM56MacWingScopePinTests · DeadVocabularyTests · VocabularySweepTests · CommitVocabularyTests · Phase13pCopySweepTests.

- The run's own line: "✔ Test run with 111 tests in 16 suites passed after 12.894 seconds." and "** TEST EXECUTE SUCCEEDED **" (exit 0, 23:26:54 to 23:27:24).
- Suites started against the 16 asked: 16 of 16, each started suite matched to one asked type by its display name; none dropped.
- No failing test, no known issue in the line, no new `.ips`, no Variorum instance left running. The machine was not quiet (load about 22 from other efforts' builds); no test in this list is timing-sensitive, and none failed.
- 111 is the baseline count for this type list.

**Batch 1 is closed on its evidence:** the pure suite with its randomized oracle, the references' state-transition suite, the sweep's pins red on old, the whole core package, and this window. Its use-shaped walk (a tag named only by a lane is not offered by Delete Unused Tags) rides batch 3's walk, as the plan's section 3 says.

## Window 2 — batch 3's hosted Mac suites and its red-on-old leg (2026-12-14, claim `vx-1323` 02:47:08 → released 02:49:13, at dec11's GO)

**Leg 1.** `xcodebuild test-without-building -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1323-b3-mac`, from `App/Variorum/`, the product batch 3 built at `c0aaa3bb6`'s code, 22 suite types by `-only-testing:VariorumTests/<type>` (the record's `owed_mac`): TagDeletionWordsTests · TagDeleteDoorTests · BindDoorTests · OutflowChooserTests · RuleEditorTests · SpawnAndBindLimbTests · TagAndFolderTests · TagColorFacesTests · VX889GatheringMintWingTests · WingSwitcherTests · TagSweepTests · CapabilityRegistryTests · SettingsTagsWingFollowTests · VX960CreateTagWingTests · TagsRefusalWordsTests · DeadVocabularyTests · VocabularySweepTests · CommitVocabularyTests · Phase13pCopySweepTests · StatusSeamVocabularyTests · AlertCancelSweepTests · CopyRegisterPinTests.

- The run's own line: "✔ Test run with 180 tests in 22 suites passed after 32.085 seconds." and "** TEST EXECUTE SUCCEEDED **" (exit 0, 02:47:13 to 02:48:16).
- Suites started against the 22 asked: 22 of 22, each started suite matched to one asked type by its display name; none dropped. The two new suites ran: "VX-1326 — the tag-delete confirm's words over the plan" and "VX-1326 — Settings ▸ Tags' delete doors read the plan, show it and pass it".
- No failing test, no known issue in the line, no new `.ips`, no Variorum instance left running.
- This covers batch 2's nine hosted types too (folded into this window by batch 2's dispositions).

**Leg 2, the red-on-old (R-B3-A).** The same command on `DerivedData/vx1323-b3-mac-revert` (the door handing the act a fresh read in place of the confirm's plan, and the pane's line worded from the confirm's plan in place of the act's answer), ONE type, `TagDeleteDoorTests` (02:48:32 to 02:49:09, exit 65, as wanted).

- The run's own line: "✘ Test run with 9 tests in 1 suite failed after 0.426 seconds with 4 issues."
- RED, as announced: `theConfirmHandsTheActThePlanItShowed` (3 issues: "Expectation failed: done.removed == ask.plan"; the late gathering's `deleted_at` no longer nil; the lanes value no longer the three lanes) and `thePaneNeverSaysWhatTheConfirmListedButTheActDidNotDo` (1 issue: the line is not the receipt the act's answer gives).
- GREEN, the other seven: `theAskReadsTheTagAndThePlanTogether`, `anAskThatIsNeverConfirmedWritesNothing`, `aTagGoneSinceItsRowDrewPresentsNothing`, `aTagNothingNamesReadsAndDeletesAsToday`, `thePaneSaysWhatTheActDid`, `aDeleteOfTheTagAloneSaysNothing`, `oneUndoPutsAllOfItBack`.
- The revert product was deleted once read.

Still owed for batch 3: the walk on the Debug app, and the phone window with its own red-on-old leg.

## Window 3 — batch 3's walk on the Debug app, first half (2026-12-14, claim `vx-1323` 02:59:49 → released 03:16:49 for a seam dec11 asked for)

The Debug app from `DerivedData/vx1323-b3-mac/Build/Products/Debug/Variorum.app` on the dev store, signed out, Resume Sync never pressed, no Castle or credential act. Voice as found and as left: Study, dark. **No picture was taken of anything:** `words-guard` withheld every capture ("withheld (the pid stopped answering mid-scan — AXError -25200)"), so every face below was read from accessibility (each control's and text's own value), never seen as an image. How the confirm's paragraphs look in the alert is therefore not judged; its text box measured 218 by 290 points, a tall narrow column.

**The world, made by the walk under its own prefix** (the dev store's Home wing already holds other walks' "walk" and "garden", so the script's names carry `vx1323-`): tags `vx1323-walk` with the sub-tag `fast`, `vx1323-garden`, `vx1323-idle`, `vx1323-idle2`, `vx1323-monday`; one note born in a gathering, wearing `vx1323-walk`; the gathering "vx1323-walks" (walk); "vx1323-walk book" (walk), bound into a book from its row's Bind into a Book… (the Bookcase's count went from 13 to 14 books, 1 to 2 living); the gathering "vx1323-outdoors" (garden OR walk) with three one-tag lanes, in order garden, walk, monday; the book "vx1323-notebook" with "Notes written here are tagged:" garden and walk. **Changed from the script:** every lane is a one-tag lane with no name of its own (no lane named "gardens", no "either" lane on walk OR garden), and the monday lane of step 13 was added at once.

| Step | What was done | What the app said or showed (read from accessibility) | Verdict |
|---|---|---|---|
| 6 | Settings ▸ Tags, the walk row's trash button | "Delete Tag?" and, as one text: "Deleting “vx1323-walk” also deletes its 1 sub-tag — every note wearing any of them loses those tags." / blank / "It also removes the lane “vx1323-walk” from “vx1323-outdoors”." / "The gathering “vx1323-walks” goes to the Trash for 30 days." / "Notes written in “vx1323-notebook” will no longer be tagged with them." / "The book “vx1323-walk book” keeps its notes and stops collecting new ones." / blank / "One Undo Delete Tag puts all of it back while the app stays open." | as designed (design section 11, rows 4 to 9), word for word |
| 7 | Cancel | the tag and its sub-tag still listed; all four readings on the Bookcase; no line under the buttons | nothing changed |
| 8 | the trash button again, Delete | the pane's line: "Deleted “vx1323-walk”, its 1 sub-tag and a lane. The gathering “vx1323-walks” is in the Trash. New notes in “vx1323-notebook” are no longer tagged with them. ⌥⌘Z puts it all back." The tag and its sub-tag left the list | as designed (row 16) |
| 9a | "vx1323-outdoors" ▸ Gathering Settings | "Gathers from: #vx1323-garden or (deleted tag)" (the rule is not edited); the lanes are garden and monday, in that order | the dead lane went, the others kept their order |
| 9b | Library ▸ Trash | "vx1323-walks", "30 days left", "Put back" with the hover "The gathering comes back with its rule" | in the Trash |
| 9c | "vx1323-notebook" ▸ Edit Rule… | "Notes written here are tagged:" #vx1323-garden alone | the entry went |
| 9d | "vx1323-walk book" ▸ Book Settings | "Gathers from: (deleted tag)", "New matches: join quietly at the end" | the rule is still there, unedited (its words are batch 4's) |
| 10 | Edit ▸ Undo Delete Tag (the menu named it so) | the Edit menu then offered "Redo Delete Tag"; the pane's line gone; the tag and its sub-tag back in the list; "vx1323-walks" out of the Trash and on the Bookcase; "vx1323-outdoors" reads "#vx1323-garden or #vx1323-walk" with its three lanes in the order garden, walk, monday; the notebook tags garden and walk; "vx1323-walk book" reads #vx1323-walk again | one undo put all of it back |
| 11 | the second door: the walk row's context menu ▸ Delete Tag… | the same confirm, byte for byte (compared with step 6's text); Delete: the same line, byte for byte; the same changes on the Bookcase; Undo Delete Tag: everything back | both doors are one confirm |

**Also seen, for batch 4's sweep table:** after the delete, the Bookcase row of "vx1323-outdoors" lists only "#vx1323-garden" and the row of "vx1323-walk book" lists no tag at all: the row's tag summary leaves a deleted tag out without a word.

**Not looked at:** the note count on the bound book's page after the delete (the confirm's "keeps its notes"); the pane's line and the confirm as pictures.

**One slip:** a right-click meant for the tag's row landed on a Bookcase row, because the main window stood in front of Settings; its menu was closed with Esc and nothing in it was pressed.

## Window 3, second half — the rest of the walk (2026-12-14, claim `vx-1323` 03:20:46 → released 03:23:40, at dec11's GO after the seam)

The same Debug app, relaunched; the same rules. Again no picture: `words-guard` withheld every capture, so every face was read from accessibility.

| Step | What was done | What the app said or showed (read from accessibility) | Verdict |
|---|---|---|---|
| 12 | a tag nothing names: `vx1323-idle`'s trash button | "Delete Tag?" and "Deleting “vx1323-idle” takes it off every note that wears it. You can undo this with Undo Delete Tag." Delete: the tag left the list and no line came under the buttons | today's words, byte for byte (design section 11, row 4's last sentence) |
| 6 in Terminal | Settings ▸ General ▸ Terminal (read back: Terminal 1), then the walk row's trash button | the same confirm as in Study, compared byte for byte | the same words in both voices |
| 8 in Terminal | Delete | the same line as in Study, compared byte for byte; the tag and its sub-tag left the list; the Bookcase lost "vx1323-walks" | as designed |
| 10 in Terminal | Edit ▸ Undo Delete Tag | the line gone; the tag and its sub-tag back; all four readings on the Bookcase with their tags | one undo put all of it back |
| 13 | batch 1's sweep: the Delete Unused Tags door | the sheet "Unused tags in Home" with the line "No note or block wears these and no book or gathering names them — not even in the Trash. Uncheck any you want to keep; ⌥⌘Z puts the rest back." and the button "Delete 4 Tags". Listed: two tags of other walks, `vx1323-idle2`, and the sub-tag `vx1323-walk/fast` (no note wears it and nothing names it). NOT listed: `vx1323-monday` (no note wears it; only a lane names it) and `vx1323-garden` (no note wears it; a rule, a lane and a tagging list name it). Cancel: nothing deleted | a tag that something names is never offered (VX-1277, R-1186-5) |

The door's own label with its count could not be read (its accessibility label is the act's verb); the count is the sheet's button's. The voice was put back to Study, dark, and read back from the radios (Study 1, Dark 1). The app was quit by its own instance; no Variorum instance left; no new `.ips`. The Debug defaults against dec11's export taken before this half: the same 1,395 keys, none added or removed, three changed, all the app's own launch bookkeeping (`IdleCommitSweepMark.Variorum-dev`, `variorum.backup.log`, one `variorum.calmAsks.passphrase.….launches` counter).

**Left in the dev store's Home wing, all the walk's own and all live:** the tags `vx1323-walk` (with `fast`), `vx1323-garden`, `vx1323-idle2`, `vx1323-monday`; one untitled note wearing `vx1323-walk`; the gatherings "vx1323-walks" and "vx1323-outdoors" (three lanes); the books "vx1323-walk book" (bound) and "vx1323-notebook". `vx1323-idle` was deleted in step 12 and left so.

**Not driven, said plainly:** a lane whose rule still works while naming the deleted tag (walk OR garden) and a lane with a name of its own (the walk's lanes were three one-tag lanes; the gathering's own rule shows the still-working case); the phone's confirm on a simulator (the phone suite pins its words); every face as a picture.

**The walk's verdict:** the delete does what its confirm says, from both Mac doors and in both voices; the line after names what went; one undo returns all of it; the sweep never offers a tag that something names. Batch 1's walk is this window's step 13.

## Window 4 — batch 3's phone suites and their red-on-old leg (2026-12-14, claim `vx-1323` 03:38:19 → released 03:39:30, at dec11's GO)

The iPhone 17 Pro simulator dec11 named, booted by id at 03:31, its `intelligencetasksd` disabled, settled five minutes (load 2.2 at the start), never erased, shut down before the release. (A first claim, 03:31:16 to 03:36:37, held only the boot and the settle: it was lent to another effort's short leg before any test started.)

**Leg 1.** `xcodebuild test-without-building -scheme VariorumMobile -destination 'platform=iOS Simulator,id=<the device>' -configuration Debug -derivedDataPath DerivedData/vx1323-b3-phone`, from `App/Variorum/`, the product batch 3 built, 7 suite types by `-only-testing:VariorumMobileTests/<type>` (the record's `owed_phone`): MobileTagDeleteDoorTests · MobileTagManagerTests · MobileNoteTagsTests · MobileWingTagManagerTests · MobileSettingsListTests · MobileStructuralTests · MobileNoRedirectSweepTests.

- The run's own line: "✔ Test run with 36 tests in 7 suites passed after 9.398 seconds." and "** TEST EXECUTE SUCCEEDED **" (exit 0, 03:38:19 to 03:38:47).
- Suites started against the 7 asked: 7 of 7, each matched to one asked type by its display name. The new suite ran: "VX-1326 — the phone's tag delete reads the plan, says it shorter and passes it".
- No failing test, no known issue in the line, no new `.ips`.

**Leg 2, the red-on-old (R-B3-B).** The same command on `DerivedData/vx1323-b3-phone-revert`, built by the orchestrator in a throwaway worktree at the batch's closing commit from the one-line revert the record announces (`MobileTagsModel.delete(_ ask:)` handing the act an empty plan in place of the confirm's; "** TEST BUILD SUCCEEDED **", 02:52 to 02:55), ONE type, `MobileTagDeleteDoorTests` (03:38:53 to 03:39:18, exit 65, as wanted).

- The run's own line: "✘ Test run with 4 tests in 1 suite failed after 0.198 seconds with 3 issues."
- RED, as announced: `theConfirmHandsTheActThePlanItShowed` (3 issues: the listed gathering's `deleted_at` stays nil; the lanes value keeps the lane; the tagging list keeps the entry).
- GREEN, the other three: `theAskReadsThePlanAndTheConfirmSaysItInShorterWords`, `aTagGoneSinceItsRowDrewPresentsNothing`, `aTagNothingNamesReadsAsToday`.
- The throwaway worktree was removed and the three product folders of batch 3 deleted once read.

**Batch 3 is closed on its evidence:** the pure words' pins and the two doors' pins green on the Mac and the phone (windows 2 and 4), each door's pin red on old, the whole core package, and the orchestrator's walk in the Debug app (window 3), which also walked batch 1's sweep. What no one has seen drawn is listed for her on VX-1286.

## Window 5 — batch 4's hosted Mac suites and their red-on-old leg (2026-12-14, claim `vx-1323` 05:25:04 → released 05:27:29, at dec11's GO)

**Leg M1 — RED.** `xcodebuild test-without-building -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1323-b4-mac`, from `App/Variorum/`, the product batch 4 built (code at `655dd684f`), the record's 29 must-run types (`owed_mac_core`).

- The run's own line: "✘ Test run with 296 tests in 29 suites failed after 64.572 seconds with 5 issues." and "** TEST EXECUTE FAILED **" (exit 65, 05:25:04 to 05:26:34).
- Suites started against the 29 asked: 29 of 29.
- Failing, by name, two tests and no other:
  - `theThreeFacesSpeakTheOneHome` (`BookFacesWordsTests.swift:379`, suite "VX-45 — the copy family: the book-only receipt and the empty state", 3 issues, one per face file): "Expectation failed: source.contains("Text(BookEmptyStateCopy.line(for: structure.reading))")".
  - `theRoundOneLaneFixesAreWiredAtTheirDoors` (`LaneEditFacesTests.swift:294` and `:295`, suite "Lanes — making and changing them (VX-1037, L-8)", 2 issues): the two add doors' exact call lines.
- **Traced, the run's own red:** both are source-text pins (they look for an exact line of code), and batch 4 changed those lines on purpose. The three faces now draw one shared view (`BookEmptyStateLine`), which makes the one call with the rule's standing; the two add doors now pass the fold map (VX-1335's fix). The behaviour each pin guards still holds, the expected strings are stale. Neither pin is this run's own: their history shows one born at VX-45 and one at VX-1037's ladder (an earlier line here called them VX-1232's; the implementer's `git log -L` corrected that). Batch 4 changed what both read, so batch 4 moves them. The fix: each pin moves to the new call shape, is shown red once when what it guards is taken away, the product is rebuilt and M1 runs again whole. Sent back to the batch's implementer, with a sweep for every other source-text pin over a line the batch changed.
- No new `.ips`, no Variorum instance left running.

**Leg M2, the red-on-old — as announced.** The same command on `DerivedData/vx1323-b4-mac-revert` (the implementer's five behavioural reverts, one per pin), 2 types: `LeftoverFacesTests`, `OutflowChooserTests` (05:26:50 to 05:27:21, exit 65, as wanted).

- The run's own line: "✘ Test run with 15 tests in 2 suites failed after 5.923 seconds with 17 issues."
- RED, exactly the five announced, each by its own revert: `theBindAndSpawnDoorsPromiseOnlyWhatIsTrue` (8 issues; VX-1295's confirm pin), `aDeletedEntryReadsByItsNameAndOnlyHerRemoveDropsIt` (2; P-1323-D3), `theLanesAddDoorsMatchARetiredCopyAsItsSurvivor` (3; VX-1335 a), `theLaneEditorNamesALaneThroughFolds` (2; VX-1335 b), `theCollectingSentencesNameADeletedTagAndColourARetiredOneAsItsSurvivor` (2; VX-1335 c).
- GREEN: the other ten tests of the two types.
- The revert product was deleted once read.

## Window 6 — batch 4's phone suites and their red-on-old leg (2026-12-14, claim `vx-1323` 05:28:12, renewed 05:51:35 → released 05:55:29, at dec11's GO)

The same iPhone 17 Pro simulator, booted by id at 05:28, its `intelligencetasksd` disabled, settled five minutes, never erased, shut down before the release. Leg P1 waited for the run's own headless build to end (the coordinator's word: some phone suites turn on pace); it started at load about 9.5, another effort's build still running.

**Leg P1.** `xcodebuild test-without-building -scheme VariorumMobile -destination 'platform=iOS Simulator,id=<the device>' -configuration Debug -derivedDataPath DerivedData/vx1323-b4-phone`, the record's 78 types (`owed_phone`: every phone suite that exercises a file batch 4 changed, with the new `MobileLeftoverTests`).

- The run's own line: "━ Test run with 420 tests in 78 suites passed after 465.904 seconds with 6 known issues." (started 05:36:22; the line printed at about 05:44:31).
- Suites started against the 78 asked: 78 of 78.
- No failing test. The six known issues are the suites' own standing declarations, in files this run does not touch: four in "Mobile filter row — width, measured on the real surface" (`noFilterDoorIsShrunkToFitEvenAtDisplayZoom` and `theRealLibrarysRowFitsWithoutShrinkingAtDisplayZoom`, two each; the code cites VM-93) and two in "Mobile Trash — PR2's recovery surface" (`anEmptyAccessibilityTreeIsDiagnosedRatherThanReadAsAnAbsentDoor`, the test's own wrapped control).
- **No "** TEST EXECUTE" line and no exit code:** after the result line printed, `xcodebuild` sat for ten minutes without exiting. The orchestrator stopped that one process, its own, by its PID at 05:54:32. The verdict above is the test run's own line and its suite count.

**Leg P2, the red-on-old.** The same command on `DerivedData/vx1323-b4-phone-revert` (the implementer's three behavioural reverts, one per pin), ONE type, `MobileLeftoverTests` (05:54:43 to 05:55:08, exit 65, as wanted).

- The run's own line: "✘ Test run with 3 tests in 1 suite failed after 0.247 seconds with 3 issues." and "** TEST EXECUTE FAILED **".
- RED, the three announced, which are the suite's three: `theRowNamesADeletedTermByTheNameItHad`, `theRowReadsTheStoresDeletedTermThroughTheOneRead`, `thePageSaysWhyAGatheringCanNeverShowANote`.
- No new `.ips`. The two phone products and the implementer's revert worktree were deleted once read.

## Window 7 — batch 4's hosted Mac leg again, and the two moved pins' teeth (2026-12-14, claim `vx-1323` 05:56:54 → released 05:58:51, at dec11's GO)

After window 5's red, the implementer moved the two stale source-text pins to the batch's call shapes (`bc7ccc22d`), swept every other source-text pin over a file the batch changed (none other was stale; the table is in BATCH 4 RECORD, "AFTER LEG M1"), and rebuilt the Mac product.

**Leg M1 again — GREEN.** The same 29 types on the rebuilt `DerivedData/vx1323-b4-mac` (05:56:55 to 05:58:20, exit 0).

- The run's own line: "✔ Test run with 296 tests in 29 suites passed after 63.698 seconds." and "** TEST EXECUTE SUCCEEDED **".
- Suites started against the 29 asked: 29 of 29. No failing test, no known issue, no new `.ips`.

**The moved pins' teeth.** `BookCopyFamilyTests` and `LaneEditFacesTests` on `DerivedData/vx1323-b4-mac-pins` (the implementer's two planted mutations: one face drawing its own literal empty line; the "+ add lane" door offering every wing tag again), 05:58:26 to 05:58:51, exit 65, as wanted.

- The run's own line: "✘ Test run with 19 tests in 2 suites failed after 0.447 seconds with 5 issues."
- RED, exactly the two: `theThreeFacesSpeakTheOneHome` (3 issues: the face no longer draws the shared line; it holds a copy of the literal; the literal is spelled in a second file) and `theRoundOneLaneFixesAreWiredAtTheirDoors` (2 issues: the offer no longer goes through the fold map; every wing tag is offered whole).
- GREEN: the other 17 tests of the two types. So neither pin went hollow in the move.
- The mutation product and its worktree were deleted once read.

Still owed for batch 4: the walk over real leftovers; and, at the coordinator's wish, the wide leg (the 289 types that exercise a file the batch changed) when the stage is next idle.

## Window 8 — batch 4's walk over real leftovers (2026-12-14, claim `vx-1323` 06:08:17 → released 06:27:34, at dec11's GO)

Two Debug products on the dev store, signed out, run strictly one at a time, each quit by its own instance with zero instances checked between: the batch's build (`DerivedData/vx1323-b4-mac`, code at `bc7ccc22d`) and, for one step only, the old-delete product (`DerivedData/vx1323-b4-leftover`: the same tree with ONE line reverted, the Mac's delete door handing the act an empty plan, so it deletes as an older build did). Resume Sync never pressed; no Castle or credential act. Voice found Study, dark; Terminal for three reads; restored to Study, dark, and read back from the radios. The Debug defaults against dec11's export: the same 1,395 keys, three changed, all the app's own launch bookkeeping.

**Pictures exist this time.** `words-guard` answered "ok" on book pages and on the sheets, so ten captures were taken (`notes/plans/vx-1323/walk-shots-b4/`, gitignored, local). Where a face is said "seen" below, the orchestrator read its picture; everything else was read from accessibility.

**The walk found two real faults, both invisible to every test (the fixes are in the plan's "THE LADDER", walk findings W-1 and W-2):**

- **W-1 — on the Outline face, in both voices, the dead gathering's sentence is cut off.** Accessibility holds the whole sentence, but it is drawn in one line about 108 points wide (148 in Terminal): the pictures show "This gathering c…" beside "Delete Gathering…". List, Read ▸ Pages and Book draw the sentence whole (473 to 611 points; List and Book seen).
- **W-2 — Delete Gathering… pressed from the page's own door leaves a husk.** The gathering goes to the Trash, but the page stays open, titled "book", saying "This book has no notes yet." with "book · 0 notes" at its foot (seen).

| Step | What was done | What the app said or showed | Verdict |
|---|---|---|---|
| W1 | On the batch's build: on "vx1323-outdoors" a lane on walk OR garden named "either" and a lane on walk AND walk/fast named "strolls" (the lane editor offers a name only for a rule of two terms or more, so the named dead lane is a two-term one); a new gathering "vx1323-bindme" on garden and walk with "a lane for each tag: on" | Lanes rows: garden · walk · monday · "either — #vx1323-walk or #vx1323-garden" · "strolls — #vx1323-walk and #vx1323-walk/fast". "+ add lane" offered, of the walk's tags, only those with no lane yet. The laned mint made the rule "garden or walk" | the world stands |
| W2 | The old-delete product: the walk tag's trash button, Delete | The confirm still listed the plan ("It also removes the lane “vx1323-walk” from “vx1323-bindme” and the lanes “vx1323-walk” and “strolls” from “vx1323-outdoors”." …). After Delete: no line under the buttons; the tag and its sub-tag left the list; all five readings still on the Bookcase | real leftovers made: only the tags went |
| W3 | The batch's build: "vx1323-walks", four faces | "This gathering can never show a note: a tag its rule needs, #vx1323-walk, was deleted." with a "Delete Gathering…" button beside it, on Outline, List, Read ▸ Pages and Book. The "+ new note" doors' hover: "Its rule needs #vx1323-walk, which no longer exists." | the words as designed (design section 11, rows 24 and 25); **W-1 on the Outline** |
| W4 | "vx1323-outdoors", Outline (seen) | Headings, page and navigator: "vx1323-garden", "vx1323-walk (deleted)", "vx1323-monday", "either", "strolls". Under the deleted lane: "This lane can never hold a note: a tag its rule needs, #vx1323-walk, was deleted." with "Remove Lane"; under "strolls": "…: tags its rule needs, #vx1323-walk and #vx1323-walk/fast, were deleted." with "Remove Lane"; "either" has no such line | as designed (rows 26 and 29); the lane on "walk OR garden" and the lane with its own name are now driven |
| W5 | Its Gathering Settings (seen) | "Gathers from: #vx1323-garden or #vx1323-walk (deleted)". Rows: "vx1323-walk (deleted) — #vx1323-walk (deleted)" with the lane's sentence under it, wrapped on two lines; "either — #vx1323-walk (deleted) or #vx1323-garden" with none; "strolls — #vx1323-walk (deleted) and #vx1323-walk/fast (deleted)" with its sentence. "+ add lane" offers, of the walk's tags, only `vx1323-idle2` | as designed (rows 26 and 28; VX-1335 a) |
| W6 | "vx1323-walk book" and its Book Settings (seen) | The page: "book · 1 note". Collecting: "This book has stopped collecting: a tag its rule needs, #vx1323-walk, was deleted. It keeps every note it has.", then "Gathers from: #vx1323-walk (deleted)", "New matches: join quietly at the end", Edit… present | as designed (row 27; R-1186-4) |
| W7 | "vx1323-notebook": the tagging list across two Saves | Book Settings: "Notes written here are tagged: #vx1323-garden #vx1323-walk (deleted)". The rule editor's rows: "#vx1323-garden" and "#vx1323-walk (deleted)", each with "remove". A Save that changed only the join dial: the deleted entry is still there. Its own remove, then Save: "#vx1323-garden" alone | P-1323-D3 as built: only her own remove drops the entry |
| W8a | Remove Lane under "vx1323-walk (deleted)" on the page | The receipt "Removed the lane “vx1323-walk (deleted)” — no note was untagged."; the other lanes kept their order | the way out works |
| W8b | The "strolls" row's remove in Gathering Settings | The lane left; rows: garden · monday · either | the way out works |
| W8c | "Delete Gathering…" on the dead gathering's page | The existing confirm: "Delete “vx1323-walks”?" / "It goes to the Trash — Put back returns it for 30 days." / "No note is touched: a gathering holds none." Delete Gathering: it left the Bookcase | the door works; **W-2: the page stays as a husk** |
| W8d | "vx1323-bindme" ▸ Bind into a Book… | Its settings first: "Gathers from: #vx1323-garden or #vx1323-walk (deleted)", the dead lane's sentence on its row. The sheet's last paragraph: "…and it keeps collecting after you bind it: new notes that match its rule join at the end." (true: garden still collects). The receipt: "“vx1323-bindme” is a book now — 0 notes bound in, in the order you had them. It keeps collecting." The book: "book · 2 chapters · 0 notes", chapters "vx1323-garden" and "vx1323-walk" | VX-1294 as built (P-1323-D4): the chapter takes the name the tag had, plain |
| W8e | The Bookcase rows | "vx1323-outdoors, #vx1323-garden #vx1323-walk (deleted)"; "vx1323-walks" gone to the Trash | row 28 on the Bookcase |
| W9 | Terminal voice: "vx1323-walks" put back from the Trash (Put back), its Outline and List; the stopped book's settings (both seen) | The same sentence; the Outline cut off again (W-1), List whole (611 points); the stopped book's sentence whole on two lines | the words hold in both voices |

**For her eye, not faults:** the dead lane's line sits at the foot of its lane's room, nearer the next lane's heading than its own; in a stopped book's settings "New matches: join quietly at the end" stands directly under "This book has stopped collecting".

**Not driven or not seen:** the bind and spawn sheets for a rule that can never match (the walk's bind gathering still collects through garden; the sentence is pinned in `LeftoverFacesTests`); a dead lane's line in Terminal (both dead lanes had been removed before the voice change); Read ▸ Pages as a picture; the phone.

**Left in the dev store's Home wing, all the walk's own:** tags `vx1323-garden`, `vx1323-idle2`, `vx1323-monday` (`vx1323-walk` and its sub-tag deleted the old way, on purpose, so that real leftovers remain for her look); the gathering "vx1323-outdoors" (lanes garden, monday, either); the dead gathering "vx1323-walks" (put back from the Trash); the books "vx1323-walk book" (stopped), "vx1323-bindme" (bound, two chapters) and "vx1323-notebook" (its join dial now "wait at Arrivals").

## Window 9 — after round 3: the hosted Mac legs, the re-walk of the fixed faces, and the phone (2026-12-14, claim `vx-1323` 07:46:12, at dec11's GO; one claim for all three)

**Hosted leg A — RED on four oracle pins.** The 34 types of `owed_mac_fix` on the rebuilt `DerivedData/vx1323-b4-mac` (code at `d1e4d5823`), 07:46:12 to 07:48:41, exit 65.

- The run's own line: "✘ Test run with 319 tests in 34 suites failed after 118.951 seconds with 4 issues." 34 suites started of 34.
- Failing, by name, four cases and no other: `theOutlineDrawsTheWholeSentence(voice:)` for study and terminal, `theOutlineDrawsTheArchivedGatheringsSentenceWhole(voice:)` for study and terminal, each "Expectation failed: drawn … drawn → nil": the test's DEBUG oracle held no record of the drawn line.
- GREEN among the new pins: `herTagDeleteLeavesTheOpenGatheringsPage`, `thePagesOwnDoorLeavesThePage`, `aDeleteFromAnyRoadLeavesThePage`, the control `aBookThatIsStillThereKeepsItsPage`, and `aRuleThatCanNeverMatchWithNoDeletedCauseNamesNoTag`.
- The orchestrator stopped before the walk and told the coordinator, who said to go on: the walk settles the face, and the oracle's fault stays a reading until an implementer shows it.

**Hosted leg B, the red-on-old.** `DeadGatheringFacesTests` and `LeftoverFacesTests` on the rebuilt `DerivedData/vx1323-b4-mac-fixrevert`, 07:49:05 to 07:49:52, exit 65, as wanted.

- The run's own line: "✘ Test run with 15 tests in 2 suites failed after 24.078 seconds with 17 issues."
- RED as announced: `herTagDeleteLeavesTheOpenGatheringsPage`, `thePagesOwnDoorLeavesThePage`, `aDeleteFromAnyRoadLeavesThePage` (the model no longer reports a reading that went), `aRuleThatCanNeverMatchWithNoDeletedCauseNamesNoTag` (the old leftover-only arm). Nine tests green, the control among them.
- The four sentence cases are red here too, but at their REAL expectations (the drawn line shorter than the whole; the width under 300 points): on the old layout the oracle does record, and it sees the cut-off. So the oracle works on the old layout and holds nothing on the new one. **The orchestrator's reading, not yet shown:** round 3's small fix R3-8 made the oracle release its record when a line leaves the screen, and the Outline now has two places that draw under one key (the in-flow line and the overlay); the overlay's line leaving releases what the in-flow line had written. A fault of the test's oracle, DEBUG only.

**The re-walk — the faces themselves (the batch's build, PID 67890; 07:52 to 07:59).** Voice found Terminal, dark (another effort's walk had left it so); Study for the second pass; restored to Terminal, dark, and read back from the radios. `words-guard` answered ok every time: ten pictures, `notes/plans/vx-1323/walk-shots-b4/rewalk-*.png` (local). Only the walk's own `vx1323-` content was touched. The Debug defaults against dec11's export: the same 1,405 keys, three changed, the app's own launch bookkeeping.

| What | Terminal | Study | Verdict |
|---|---|---|---|
| The dead gathering's sentence on the Outline, ordinary window (1270 wide) | drawn 525 by 16 points, whole, "delete gathering…" beside it (seen) | 525 by 16, whole, "Delete Gathering…" beside it | **W-1 is fixed on the face** (it was 148 and 108 points, cut off) |
| The same at 880 wide | 240 by 48: three lines, the door beside | 285 by 32: two lines, the door beside (seen) | it wraps; nothing is cut |
| The archived gathering's sentence on the Outline, ordinary window (the walk archived and then unarchived its own "vx1323-outdoors") | 412 by 16, whole | 412 by 16, whole (seen) | **VX-1375 is fixed on the face** |
| The same at 880 wide | 339 by 32: two lines | 339 by 32: two lines | it wraps |
| The ordinary line "This gathering shows no notes yet." (a live gathering matching nothing), ordinary window | not read | 211 by 16 | whole in Study at this width; Terminal not read this time (it read whole in window 3's Terminal pass) |

At the window's true minimum (it accepts 500 by 500) the page column itself is pushed almost wholly off the window by the sidebar and the navigator: the title wraps to two letters and nothing of the page can be read (seen). That is the window's layout at that size, older than this run, and no measure of the sentence; 880 wide is the narrowest width at which the page is usable.

**Three roads that delete an open gathering, each must send the window to the Bookcase (R3-1):**

1. *The page's own door.* "Delete Gathering…" on the dead gathering's page, its confirm, Delete Gathering: the window shows the Bookcase; the receipt "Deleted “vx1323-walks” — it's in the Trash."
2. *Her tag delete, the road round 3 found.* A new gathering "vx1323-idle2s" on the walk's unused tag, its page open in the main window; Settings ▸ Tags, the tag's trash: the confirm lists "The gathering “vx1323-idle2s” goes to the Trash for 30 days."; Delete: the main window shows the Bookcase; the pane's line "Deleted “vx1323-idle2”. The gathering “vx1323-idle2s” is in the Trash. ⌥⌘Z puts it all back." Undo Delete Tag: the tag and the gathering are back, and the window stays on the Bookcase (the page does not reopen by itself).
3. *The rule editor's door over the page.* On that gathering's page, Edit…, the one term removed ("A gathering needs a rule." with "Delete this gathering…"), its confirm, Delete Gathering: the window shows the Bookcase; the sheets are gone.

All three passed. Left as found otherwise: "vx1323-walks" put back from the Trash; "vx1323-outdoors" unarchived; "vx1323-idle2s" is the walk's own and stays in the Trash; the window back at 1270 by 840.

**For her eye:** in Terminal voice the empty-state sentences are drawn in the proportional face while the door beside them is in the mono face.

**The phone, in the same claim (released 08:06:19).** The same simulator, booted by id, its `intelligencetasksd` disabled, settled five minutes before each run, shut down before the release.

- Run 1, the four names the record gave (`owed_phone_fix`), on the rebuilt `DerivedData/vx1323-b4-phone`, 07:59:44: "✔ Test run with 14 tests in 2 suites passed after 0.400 seconds." **2 suites started of 4 names asked:** `MobileLeftoverTests` and `MobileShellTests` ran; `MobileBookFixesTests` and `MobileBooksTests` are FILE names, not types, and `-only-testing` dropped them without a word.
- Run 2, the eleven types those two files declare (MobileBookCreateTests · MobileBookDetailsTests · MobileBookNameGuardTests · MobileFinishConfirmTests · MobileBookStateRowTests · MobileArchivedStarredBookTests · MobileShelfOrderTests · MobileShelfRowActsTests · MobileGatheringWordTests · MobileCollectReceiptTests · MobileMembershipSheetFaceTests), after a fresh boot and settle, 08:05:36 (load 1.6): "✔ Test run with 40 tests in 11 suites passed after 11.282 seconds." and "** TEST EXECUTE SUCCEEDED **" (exit 0). 11 suites started of 11.
- No failing test, no known issue, no new `.ips`. Both runs' `xcodebuild` exited by themselves.

**Still owed after window 9:** the oracle's mend shown by an implementer (the four sentence cases green on the new layout, red on the old for the reasons above), then leg A again WHOLE with its red-on-old on a rebuilt revert product (the one used here is deleted); round 4; the wide Mac leg.

## Window 10 — after round 4: the hosted Mac legs and the phone (2026-12-14, claim `vx-1323` 09:09:35 → released 09:24:54, at dec11's GO)

**Hosted leg A — RED again on the sentence pins, twice.** The 34 types of `owed_mac_fix` on the rebuilt `DerivedData/vx1323-b4-mac` (code at `ce6bf80d1`), 09:09:35 to 09:12:47, exit 65, load about 18.

- The run's own line: "✘ Test run with 322 tests in 34 suites failed after 143.488 seconds with 6 issues." 34 suites started of 34.
- Failing, by name, and no other: `theOutlineDrawsTheWholeSentence(voice:)`, `theOutlineDrawsTheArchivedGatheringsSentenceWhole(voice:)` and `theOutlineDrawsTheLongestSentenceWholeAtTheNarrowestPage(voice:)`, each for study and terminal, each "Expectation failed: drawn … drawn → nil".
- **Run alone, at the coordinator's rule for a red under load** (`DeadGatheringFacesTests` only, 09:12:55 to 09:14:30, load 4): "✘ Test run with 9 tests in 1 suite failed after 67.815 seconds with 6 issues." The same six cases, the same way; the other six tests passed (the three leave-the-page pins, `thePagesLeavingNeverTakesHerFocus`, `aLineLeavingKeepsTheRecordAnotherLineWrote`, the control).
- **So the oracle's mend did not cure these pins, and it is not the load.** The fault the mend fixed is real (its own pure pin is green), but something else keeps the hosted record empty on the new layout. The orchestrator's earlier trace was incomplete. Known: on the old layout the oracle records the sentence; on the new one, hosted in the test's window, it holds nothing; on the real app the sentence is drawn whole (windows 8 and 9, pictures). **These three pins are hollow as they stand** (red on both layouts), so W-1, VX-1375 and round 4's line-limit finding rest on use evidence and have no working pin yet.

**Hosted leg B, the red-on-old.** `DeadGatheringFacesTests` and `LeftoverFacesTests` on `DerivedData/vx1323-b4-mac-fixrevert`, 09:15:32 to 09:16:35, exit 65, as wanted.

- The run's own line: "✘ Test run with 18 tests in 2 suites failed after 24.117 seconds with 21 issues."
- RED as announced, the six pins leg A shows green: `aLineLeavingKeepsTheRecordAnotherLineWrote`, `herTagDeleteLeavesTheOpenGatheringsPage`, `thePagesOwnDoorLeavesThePage`, `aDeleteFromAnyRoadLeavesThePage`, `thePagesLeavingNeverTakesHerFocus`, `aRuleThatCanNeverMatchWithNoDeletedCauseNamesNoTag`. Nine tests green, the control among them.
- The six sentence cases are red here at their real expectations ("line.shown.height >= line.whole - 0.5", "line.shown.width > 300"): the old layout's cut-off is seen by the oracle.
- Leg C (the old four-line limit alone) was skipped at the coordinator's word: its one pin is among the hollow three. The limit product is kept for a picture.

**The phone.** The same simulator, booted by id, `intelligencetasksd` disabled, settled five minutes, shut down before the release.

- P1, the 20 types of `owed_phone_r4` on `DerivedData/vx1323-b4-phone`, 09:20:35 (load about 35 at the start, other efforts' builds): "✔ Test run with 108 tests in 20 suites passed after 151.440 seconds." and "** TEST EXECUTE SUCCEEDED **". 20 suites started of 20. No failing test, no known issue.
- P2, the red-on-old: `MobileBookPageLeavesTests` on `DerivedData/vx1323-b4-phone-fixrevert`, 09:23:51, exit 65, as wanted: "✘ Test run with 3 tests in 1 suite failed after 20.954 seconds with 4 issues." RED: `herTagDeleteLeavesTheGatheringsPage`, `aDeleteFromAnyRoadLeavesTheBooksPage`. GREEN: the control `aBookStillThereKeepsItsPage`.
- No new `.ips`. The fixrevert product and both phone products were deleted once read.

**Still owed after window 10:** the three sentence pins made to work through the page's own layout (why the hosted record is empty, shown first), then leg A again whole and their red-on-old; a short look on the last build with the LONGEST sentence on screen at the narrowest usable page, both voices, all four faces, on the batch's build and on the old-limit product; the wide Mac leg.

## Window 11 — why the three sentence pins read nothing: a diagnostic that counts as nothing (2026-12-14, claim `vx-1323` 09:30:01 → released 09:32:00, at dec11's GO)

A throwaway diagnostic, never committed: the pins' helper printed what the page's model and the oracle held at each change and saved one bitmap of the hosted page per mount; the oracle printed every record and release with the line that made it. One suite, `DeadGatheringFacesTests`, on `DerivedData/vx1323-b4-mac` rebuilt with it ("** TEST BUILD SUCCEEDED **"), 09:30:01 to 09:31:34: "✘ Test run with 9 tests in 1 suite failed after 68.143 seconds with 6 issues." — the same six sentence cases, as predicted. The diagnostic was taken out of the tree afterwards (the tree is clean); the product is rebuilt before any leg that counts.

**The hosted page draws the sentence whole.** The bitmap of the page at a 760-point window shows the longest sentence on three lines in the page's column, Delete Gathering… beside it, nothing cut. So there is no fault in the page that only shows in some windows.

**The oracle loses the record, and this is the order it happens in** (the printed lines, the same in every mount):

1. The page mounts before its book has loaded, so the out-of-flow line draws "This book has no notes yet." and records it.
2. The book and its rule's standing land. The in-flow line mounts and records the sentence, right: at an 1100-point window 543 × 32 with a whole height of 32; at 760 points 351 × 48 with a whole of 48; the archived sentence 412.5 × 16 with a whole of 16.
3. **The out-of-flow line, on its way out, is laid out once more with the new sentence**, squeezed to 26.5 points wide (a whole height of 512 or 704), and records that under the same key. Being a different line from the record's owner, it starts the record afresh.
4. The out-of-flow line leaves and clears the record, which is now its own.
5. The in-flow line's geometry does not change again, so it never records again. The record stays empty. (In one mount of six it did record once more, without its whole height, so the helper still refused it.)

**So:** round 3's mend closed one order (a leaving line clearing a record another line wrote) and this is the other: a leaving line WRITING over it first. The orchestrator's reading after window 10 (the helper's clear after the mount) was wrong; the helper's clear plays no part. The fault is in the oracle (DEBUG-only code), not in the page and not in the pins' expectations: on the old layout one line draws the sentence throughout, which is why the old layout's cut-off was always seen.

**One number for round 4's line-limit finding:** in a 760-point window the longest sentence (147 characters) is laid out 351 to 380 points wide and takes three lines. Whether the real app's page can be made narrow enough for more than four lines is the next walk's question.

## Window 12 — the longest sentence on the real app: the two open line limits decided (2026-12-14, claim `vx-1323` 09:41:25 → released 09:55:56, at dec11's GO)

Taken BEFORE the last build, so that the last build is built once. Two Debug apps on the dev store, signed out, one at a time, each quit by its own door with zero instances between, both launched from copies so that no rebuild could change them under the walk: **the batch's app** (the in-flow limit is eight; the product as rebuilt for window 11, the code at `ce6bf80d1` plus the diagnostic's print statements in the DEBUG oracle, no layout line different from the committed tree) and **the old-limit app** (the implementer's revert product: the same commit with the in-flow limit four and nothing else). The old-limit app opened the store without a word.

**The content, the walk's own.** Four tags, `vx1323-novel-chapter-drafts-a`, `…-events-b`, `…-layout-c`, `…-themes-d` (Settings ▸ Tags ▸ New Tag…; a name there cannot hold a slash, so the paths of the pins' fixture were made as flat names of the same length), and the gathering "vx1323-longest" whose rule needs all four (Make a Gathering…, "all of these tags (AND)"). The four tags were then deleted by this build's own door. The first delete's line read: "Deleted “vx1323-novel-chapter-drafts-a”. The gathering “vx1323-longest” is in the Trash. ⌥⌘Z puts it all back." The gathering was put back from the Trash, so it stands as a leftover whose sentence is the longest the app can say, 147 characters: "This gathering can never show a note: tags its rule needs, #vx1323-novel-chapter-drafts-a, #vx1323-novel-chapter-events-b and 2 more, were deleted."

**Measured, the sentence's frame as accessibility reads it (width × height in points; the Outline's line is 16 points high), the window's width first:**

| App · voice · window | Outline | List | Read ▸ Pages | Book |
|---|---|---|---|---|
| limit eight · Study · 1270 | 556 × 32, whole on 2 lines | 676 × 28, whole on 2 | 704 × 32, whole on 2 | 704 × 32, whole on 2 |
| limit eight · Study · 880 | 281 × 64, whole on 4 | 292 × 28, CUT after 2 | 324 × 32, CUT after 2 | 324 × 32, CUT after 2 |
| limit eight · Study · 800 | 205 × 80, whole on 5 | 210 × 28, CUT | 240 × 32, CUT | 240 × 32, CUT |
| limit eight · Terminal · 880 | 234 × 80, whole on 5 | 242 × 28, CUT | 280 × 32, CUT | 280 × 32, CUT |
| limit eight · Terminal · 800 | 155 × 112, whole on 7 | 164 × 28, CUT | 199 × 32, CUT | 199 × 32, CUT |
| OLD LIMIT four · Study · 880 | 281 × 64, whole on 4 | | | |
| OLD LIMIT four · Study · 800 | 204 × 64, **CUT after 4** | | | |
| OLD LIMIT four · Terminal · 880 | 236 × 64, **CUT after 4** | | | |

(The three other faces are the same code in both apps, so they were read on one.) Narrower still, on the batch's app in Study: at a 720-point window the Outline's column for the sentence is 119 points and at 640 it is 45; the sentence then needs more than eight lines and the stated bound itself cuts it.

**Verdict 1 — round 4's line-limit finding (R4-4) is REAL, and the change stays.** Pictures: at an 800-point window in Study the old limit ends the sentence "#vx1323-novel-chapter-events-…" on its fourth line, where the batch's app draws all five; in Terminal the same happens already at 880 points. A window of 800 to 880 points with the sidebar and the book's panel showing is an ordinary window, not a contrived one.

**Verdict 2 — round 5's finding about the other three faces (R5-3) is REAL on all three, in both voices.** Pictures at an 880-point window: List, Read ▸ Pages and Book each end the sentence "#vx1323-n…" after two lines. At the ordinary 1270-point window all three draw it whole.

**Seen and not asked for:** on Read ▸ Pages and Book the sentence and its Delete Gathering… door run from the pane's left edge to its right edge with no margin. Ticketed for her eye; not built.

**As found, as left.** The voice was Study, dark; Terminal for the second pass; Study, dark restored and read back from the radios (Study 1, Dark 1) after each change. The Debug app's settings against the coordinator's export taken before the walk: 1408 keys both, three changed (the idle sweep mark, the backup log, one launches counter), appearance dark. No new `.ips`. Another effort's fixtures in the store were not touched. 23 pictures, local (`walk-shots-b4/long-…`).

**The dev store now also holds:** the leftover gathering "vx1323-longest" (Home wing) with its four deleted tags.

## Window 13 — THE GATE, part 1: the run's own legs on the gate's product (2026-12-14, claim `vx-1323` 10:27:05 → released 10:31:27, at dec11's GO)

**The gate's tip is `12f5c9e4076edee2758fd4043f56cd8ed5db7a27`**: `origin/main` (`0112928e0`) merged in, one file, `notes/TICKETS.md`, nothing outside `notes/`; its code is the code at `a4a4e8a60`. The branch's later commits are notes only. It runs before VX-1232's merge, at the coordinator's word: this branch carries VX-1232's frozen tip and code is being kept off main, so this tree is the tree that will merge.

**Built from the tip, from scratch:** the Mac product `DerivedData/vx1323-gate-mac` ("** TEST BUILD SUCCEEDED **", 10:14:49 to 10:18:47) and the phone product `DerivedData/vx1323-gate-phone` ("** TEST BUILD SUCCEEDED **", to 10:19:59). **The core, whole, at the tip** (10:19:59 to 10:22:42, exit 0): "✔ Test run with 944 tests in 164 suites passed after 28.568 seconds." and "━ Test run with 4807 tests in 674 suites passed after 126.511 seconds with 15 known issues." The fifteen are the standing set (VX-1334's eight, the Castle pair's five, VX-1187's two). **The main-code reference** for the find-bar test: `DerivedData/vx1323-mainref` in a worktree at main `0112928e0`, "** TEST BUILD SUCCEEDED **" at 10:12:52.

**Leg A — PASSED.** 40 types on the gate's Mac product, normal host (the 34 of the earlier legs and six suites that mount List, Read ▸ Pages and Book), 10:27:05 to 10:29:32, load 1.6.

- The run's own line: "✔ Test run with 362 tests in 40 suites passed after 115.442 seconds." and "** TEST EXECUTE SUCCEEDED **". 40 suites started of 40.
- `Tools/assert-tests-ran`: "executed 362 (passed 362, failed 0, expected failures 0) - skipped 0 - from the result bundle" · "VERDICT: GREEN (0) - 362 test(s) executed over 1 run(s)".
- The three Outline sentence tests (both voices), the six cases of `theOtherFacesDrawTheLongestSentenceWhole(voice:face:)` and both oracle pins passed. This is the first time the sentence pins are green on the in-flow layout.

**Leg B, the red-on-old.** `DeadGatheringFacesTests` and `LeftoverFacesTests` on the combined revert product (built at `a4a4e8a60`, the tip's code, with the reverts the implementer's record names), 10:29:38 to 10:30:36, exit 65, as wanted.

- The run's own line: "✘ Test run with 20 tests in 2 suites failed after 31.477 seconds with 29 issues."
- RED, every name announced and no other: `theOutlineDrawsTheWholeSentence(voice:)`, `theOutlineDrawsTheArchivedGatheringsSentenceWhole(voice:)`, `theOutlineDrawsTheLongestSentenceWholeAtTheNarrowestPage(voice:)` and `theOtherFacesDrawTheLongestSentenceWhole(voice:face:)` (six cases), every sentence case at "line.shown.height >= line.whole - 0.5" (and the first also at "line.shown.width > 300"), none at "the oracle held 0 line(s)"; `aLeavingLineNeverWritesOverTheRecordOfALineThatStays`; `aLineLeavingKeepsTheRecordAnotherLineWrote`; `herTagDeleteLeavesTheOpenGatheringsPage`, `thePagesOwnDoorLeavesThePage`, `aDeleteFromAnyRoadLeavesThePage`; `thePagesLeavingNeverTakesHerFocus`; `aRuleThatCanNeverMatchWithNoDeletedCauseNamesNoTag`.
- GREEN: nine tests, the control `aBookThatIsStillThereKeepsItsPage` among them.

**Leg C, the old limit alone.** `DeadGatheringFacesTests` on the old-limit product (the Outline's in-flow limit four, nothing else), 10:30:43 to 10:31:26, exit 65, as wanted.

- The run's own line: "✘ Test run with 11 tests in 1 suite failed after 16.521 seconds with 2 issues."
- RED: `theOutlineDrawsTheLongestSentenceWholeAtTheNarrowestPage(voice:)` in Study and in Terminal, each at "line.shown.height >= line.whole - 0.5". GREEN: the other ten tests.
- So the premise the sanity pass asked these pins to check (VX-1378) holds today in both voices and on all three other faces.

No instance after, no new `.ips`. Both revert products and the throwaway revert worktree were deleted once read. The short look at the three faces on the gate's own app is moved to the gate's end, after the phone, at the coordinator's order.

## Window 14 — THE GATE, the main claim: the whole Mac, the escape leg, the find-bar reference, the phone, the look (2026-12-14, claim `vx-1323` 10:32:55, at dec11's GO, QUIET for the other efforts)

The coordinator's checks before it: zero Variorum instances, her app not running, no simulators, no compiler or test process, load 2.5, the state that frees test pages read FREED at 10:32 by the harness effort's own read.

**THE WHOLE MAC, in front** — every hosted Mac suite on `DerivedData/vx1323-gate-mac` (the tip `12f5c9e40`) under `Tools/active-host`, one host from start to finish (pid 66971), 10:33:04 to 11:21:51.

- **The run's own line: "✘ Test run with 7150 tests in 1250 suites failed after 2908.399 seconds with 15 issues (including 14 known issues)."**
- `Tools/assert-tests-ran`: "executed 7116 (passed 7111, failed 1, expected failures 4) - skipped 34 - from the result bundle" · "VERDICT: RED (1) - 7116 test(s) executed over 1 run(s)".
- **THE ONE FAILURE: `TakesFindBoardTests.commandFRightAfterTheLandingsSecondCorrectionMisroutesTheFieldsFocus(_:)`** — "Known issue was not recorded" at `TakesFindBoardTests.swift:865:27` (rep 1). VX-1293's known-issue mark: inside a many-suite run the forced misroute does not always happen, and the test then fails for not having failed. No other test failed.
- Whole and uncrashed: no restart line, no new `.ips` (the newest is still 02:34's), zero instances after. The close suite passed; its line: "ACTIVE-HOST|CLOSE pid=66971 active since 10:33:07.301 (2907 s); 2 event(s): 0 resign(s), 0 other app(s) took the front, 2 posted resign(s) not counted; active now: true; frontmost: pid 66971".
- The table reads, on the process whose executable path ends `vx1323-gate-mac/Build/Products/Debug/Variorum.app/Contents/MacOS/Variorum`: MID at 10:42:24 (the suite line `◇ Suite "The comment writing area, mounted offscreen (VX-179 U3)" started`), the `AttributeGraph_0x…` row: virtual 64.0M, resident 48.3M, **bytes allocated 10.3M** (under the 50 MB line; no second read owed); footprint 1215 MB. END at 11:21:37: the host had already gone ("NO LIVE HOST"), recorded as missed.
- The fourteen known issues are the suites' own marks.

**The escape leg, beside it** — `TagColorEscapeTests` whole in the NORMAL host on the same product (the in-front road skips one of its tests), 11:22:40 to 11:22:54: "✔ Test escapeAddressedToThePopoversOwnWindowAbandonsTheDraft() passed after 0.828 seconds." · "✔ Test run with 4 tests in 1 suite passed after 3.504 seconds." · `assert-tests-ran`: "executed 4 (passed 4, failed 0, expected failures 0) - skipped 0" · "VERDICT: GREEN (0)". The named test executed, not skipped.

**The find-bar reference: main's own code fails the same test alone, three launches of three, right after.** `TakesFindBoardTests` alone, normal host, on `DerivedData/vx1323-mainref` (a worktree at main `0112928e0`, the main this branch merged in; "** TEST BUILD SUCCEEDED **" at 10:12:52):

- 11:23:02: "✘ Test run with 8 tests in 1 suite failed after 9.193 seconds with 2 issues (including 1 known issue)."
- 11:23:35: "✘ Test run with 8 tests in 1 suite failed after 9.331 seconds with 2 issues (including 1 known issue)."
- 11:23:58: "✘ Test run with 8 tests in 1 suite failed after 9.321 seconds with 2 issues (including 1 known issue)."
- Each: the same test, the same message at the same line ("Known issue was not recorded", `TakesFindBoardTests.swift:865:27`); `assert-tests-ran` each time "executed 8 (passed 6, failed 1, expected failures 1) - skipped 0" · "VERDICT: RED (1)". The failure is main's own, not this branch's: this run changes no line of Takes or of the find bar.

**THE PHONE, whole** — every hosted phone suite on `DerivedData/vx1323-gate-phone` (the tip), the simulator booted fresh by id, `intelligencetasksd` disabled, settled five minutes, 11:29:39 to 11:45:29, exit 0.

- **The run's own line: "━ Test run with 1346 tests in 243 suites passed after 939.200 seconds with 6 known issues."** and "** TEST EXECUTE SUCCEEDED **".
- `Tools/assert-tests-ran`: "executed 1333 (passed 1330, failed 0, expected failures 3) - skipped 13 - from the result bundle" · "VERDICT: GREEN (0) - 1333 test(s) executed over 1 run(s)".
- No failing test. The six known issues are the phone suites' standing six ("Mobile filter row — width, measured on the real surface", four; "Mobile Trash — PR2's recovery surface", two). 242 suite start lines were counted against the line's 243.
- The simulator was shut down after it, never erased.

**THE LOOK, last, on the gate product's own app** (the Debug app from `DerivedData/vx1323-gate-mac` on the dev store, signed out; 11:46 to 11:48). The leftover gathering "vx1323-longest", the longest sentence the app can say, at an 880-point window, the sentence's frame as accessibility reads it:

| Voice | Outline | List | Read ▸ Pages | Book |
|---|---|---|---|---|
| Study | 281 × 64, whole on 4 lines | 278 × 42, whole on 3 (window 12: cut after 2) | 308 × 48, whole on 3 (cut after 2) | 308 × 48, whole on 3 (cut after 2) |
| Terminal | 234 × 80, whole on 5 | 248 × 70, whole on 5 (cut after 2) | 280 × 64, whole on 4 (cut after 2) | 280 × 64, whole on 4 (cut after 2) |

Eight pictures, local; the List picture in Study shows the sentence ending "and 2 more, were deleted." The voice was found Study, dark, and left Study, dark, read back from the radios. The app was quit by its own door; zero instances after.

**Released 11:48:45.** No new `.ips` across the whole claim. The Debug app's settings against the coordinator's export taken before the claim: 1408 keys both, four changed (the two idle sweep marks, the backup log, one launches counter), appearance dark.

**THE GATE, read whole (it is not called green):** the whole Mac ran whole and uncrashed with ONE failure, `TakesFindBoardTests.commandFRightAfterTheLandingsSecondCorrectionMisroutesTheFieldsFocus(_:)`, which main's own code fails alone three launches of three the same morning; the escape leg, the phone and the look hold. Her word, relayed by the coordinator dec11 as given in chat that morning: "tag delete can merge if the find bar test is its only failure."
