# VX-1086 — ROUND-1 FIXES record (the ladder's round 1, with F-1)

**NOT DONE (first line, kept current):** a QUIET window holds every build and run (from the F-1 piece on): the app-side pieces since M-2 are written and NOT YET COMPILED (Mac `build-for-testing` PENDING). No hosted suite will run here (every hosted pin is compiled and OWED to the orchestrator's window, one revert each); no walk; no canon, QUESTIONS or plan-file line is touched.

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by `notes/plans/vx-1086-execution-plan.md` §10 "ROUND-1 FIXES — the brief" and the dispositions table above it. Worktree `~/dev/variorum-vx-1086`, branch `vx-1086-wings`, from `b19aac1ee`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon; the plan's §2, §3, §6, §7, §9 (batch 4's "THE ARCHITECT'S READ" — F-1 — and the four batch briefs with their adjudications), §10 (ROUND 1's dispositions, the fix brief); `notes/plans/vx-1086-ladder-r1-opus.md` whole; `notes/OperationContracts.md` in full; `notes/SyncSpec.md` §6 and §8; the four batch records; `notes/SessionResiliencyProtocol.md`'s implementer protocol.

## LIVE STATUS

| # | Row | Status |
|---|---|---|
| 0 | This record | DONE (this commit) |
| 1 | M-1 `createWing` reads Home's place | DONE (this commit) — pins `WingChoiceOperationsTests.aWingMadeAfterHomeWasPlacedLastLandsAfterHome` and `.eachWingMadeAfterHomeWasPutLastLandsLast` RED on the pre-fix tree ("✘ Test run with 13 tests in 1 suite failed after 0.080 seconds with 3 issues." — `:293`, `:310`, `:312`); after the fix GREEN with the wing neighbours ("✔ Test run with 60 tests in 12 suites passed after 0.449 seconds.") |
| 2 | M-2 the pane's "what it holds" keyed on the SET of wings | DONE (this commit) — `WingsPane.holdsKey` sorts the ids; the DEBUG oracle counts the reads (`WingsPaneGeometry.holdsReads`); hosted pin `WingsPaneHoldsReadTests.aReorderRedrawsTheCardsAndReadsNothingTheWingsHold` compiles (Mac `build-for-testing` "** TEST BUILD SUCCEEDED **"), OWED with its one revert |
| 3 | F-1 a star door reads the store-wide star set | DONE (this commit) — the core read `Queries.sidebarStars` (the shown rows beside every live star, one union read; `sidebarStarred` forwards) + its core pin `StarredAcrossWingsTests.theStoreWideStarSetHoldsEveryLiveStarWhateverTheListShows` GREEN ("✔ Test run with 25 tests in 12 suites passed after 1.010 seconds." with the star neighbours); `StarsModel.starredTargets` and `isStarred` reading it; hosted pin `StarDoorStoreWideTests` (two tests) written — the Mac compile **PENDING** (QUIET), then OWED with its one revert |
| 4 | m-1 one act generation for the session | NOT-STARTED |
| 5 | m-2 the switched-out set joins the All Wings re-ask key | DONE (this commit, with n-2) — `AllWingsLibraryKey.reask(outOfAll:)` keys the Library's re-ask (`LibraryCatalogView.listingKey`) and the Timeline's `.task(id:)` while All wings shows; the place memory keeps `wingKey`; hosted pins `AllWingsSwitchedOutTests` (Library, Timeline — one revert each) written; the Mac compile **PENDING** (QUIET) |
| 6 | m-3 the All Wings pick clears when the count falls to one | NOT-STARTED |
| 6a | H-3 (from batch 3's hosted window) `AllWingsLibraryTests.untagByPathTakesEachNotesOwnTagOff` red at `:262` | DONE (this commit) — the PIN was wrong, the product right (§H-3); the pin rewritten; the Mac compile **PENDING** (QUIET), then OWED |
| 7 | m-4 (a) — PROVISIONAL P-1086-R1-1: the pane's New Wing… does not switch; Delete… of the standing wing says "Now in “Home”." in the main window | NOT-STARTED |
| 8 | m-7 the span's tag vocabularies read once per span | NOT-STARTED |
| 9 | m-5 the sync wording in `WingChoices.swift` | NOT-STARTED |
| 10 | m-6 thirteen "Home first" comments in this run's files | NOT-STARTED |
| 11 | n-1 · n-2 · n-3 | n-2 DONE (with m-2: the All Wings key's one home is `Core/Views/AllWingsLibraryKey.swift`; the Timeline no longer reads the Library's model type; `LibraryCatalogModel.allWingsKey` forwards so its pins compile unmodified) · n-1, n-3 NOT-STARTED |
| 12 | Close: touched core suites, core whole, Mac `build-for-testing`, phone build, OWED list | NOT-STARTED |

## H-3 — the untag-by-path pin was the wrong side (traced; the product is right)

`untagByPathTakesEachNotesOwnTagOff` called `model.search()` and then `model.loadNearExtras(generation:replacing: true)` by hand. The listing's own read (`LibraryCatalogModel.read`) already empties `chipPages`, sets the near window and runs `loadNearExtras(replacing: true)`, which marks the near pages loaded and lands their worn tags in `postTags` — every listed row's, another wing's included. The pin's second call then found every near page already marked, wanted no id, still dispatched the read (the replacing arm is unguarded by design — it is the mode switch's clearing) and assigned its EMPTY answer over `postTags`; `tagsOn` held nothing, so `bulkWornOffers(…)` had no "essays" row (count 0 ≠ 1). The product never calls a replacing load with chips outside `read()` (the only other replacing caller, `refreshNoteCards`, is `cardsOnly`, which never touches `postTags`), so a mounted All Wings Library draws another wing's rows' pills. Fixed in the PIN: the hand call is gone, and the pin now proves the product's half itself — after the listing's own read, Home's row wears `essays` and Studio's row wears `drafts` and `essays` (`postTags`), `tagsOn` holds two tags of the one path, and Untag lists it once and takes each note's own tag off. Not bug-class in the product, so no revert of its own.
