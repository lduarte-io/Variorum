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
