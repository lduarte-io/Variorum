# VX-1323 — the stage windows, as run

Every hosted window and walk of this run, entered by the orchestrator the turn it ends: the claim, what ran, and the run's own result line. The plan's ledger (`notes/plans/vx-1323-execution-plan.md`, section 7) points here.

## Window 1 — batch 1's hosted Mac suites (2026-12-13, claim `vx-1323` 23:26:48 → released 23:27:41, at dec11's GO)

`xcodebuild test-without-building -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1323-b1`, from `App/Variorum/`, the product batch 1 built at its closing tree (`da6bac546`), 16 suite types by `-only-testing:VariorumTests/<type>`: TagSweepTests · SettingsTagsWingFollowTests · VX889GatheringMintWingTests · VX960CreateTagWingTests · TagsRefusalWordsTests · TagAndFolderTests · FreeTypedTagTests · VX1149RowSwatchTests · TagColorSelectorTests · TagColorDoorTests · CapabilityRegistryTests · VM56MacWingScopePinTests · DeadVocabularyTests · VocabularySweepTests · CommitVocabularyTests · Phase13pCopySweepTests.

- The run's own line: "✔ Test run with 111 tests in 16 suites passed after 12.894 seconds." and "** TEST EXECUTE SUCCEEDED **" (exit 0, 23:26:54 to 23:27:24).
- Suites started against the 16 asked: 16 of 16, each started suite matched to one asked type by its display name; none dropped.
- No failing test, no known issue in the line, no new `.ips`, no Variorum instance left running. The machine was not quiet (load about 22 from other efforts' builds); no test in this list is timing-sensitive, and none failed.
- 111 is the baseline count for this type list.

**Batch 1 is closed on its evidence:** the pure suite with its randomized oracle, the references' state-transition suite, the sweep's pins red on old, the whole core package, and this window. Its use-shaped walk (a tag named only by a lane is not offered by Delete Unused Tags) rides batch 3's walk, as the plan's section 3 says.
