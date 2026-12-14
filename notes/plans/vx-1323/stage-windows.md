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
