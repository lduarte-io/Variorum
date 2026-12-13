# VX-1086 — ladder round 2: the cold review's findings (Opus)

**The review.** `notes/REVIEW_PROMPT.md` run as written, over `git diff origin/main...vx-1086-wings` at `3639e1f77`. That tip is the round-1 fixes `e8667802b..fdb6b4d47` plus one plan commit. The anchor was the plan `notes/plans/vx-1086-execution-plan.md` (§10: round 1's dispositions and the fix session's close), round 1's findings `notes/plans/vx-1086-ladder-r1-opus.md`, and the fix record `notes/plans/vx-1086/round-1-fixes-record.md`. Each round-1 fix was re-checked against its finding, and then the whole diff was reviewed again.

**The seams this diff touches.** Nothing under `Sources/VariorumCore/Sync/`. No custody or keychain code, no schema or migration, and no editor-seam file. The diff does three things sync must hold for: it adds five synced `setting` keys, it writes `wing.position` through `placeWing` and `createWing`, and it changes what a default means, because Home is no longer always first. For those, `notes/SyncSpec.md` was read in full. Its §6 and §8 bear on these writes: whole-value CAS on a metadata row, and fractional keys under `(position, id)`.

**Runs.** `swift build --build-tests` passed. Then `swift test --skip-build --filter 'WingChoicesRulesTests|WingChoiceOperationsTests|AllWingsLibraryReadsTests|StarredAcrossWingsTests|DanglingWing|TimelineWingScopeTests|VersionPeerWingOrderTests|WingOperationsTests|StarsP1Tests'` gave "✔ Test run with 111 tests in 23 suites passed after 7.388 seconds." That includes M-1's two pins and F-1's core pin. No hosted suite was run; the brief does not allow it. The round's hosted pins are still owed at the orchestrator's window.

Severity counts: **0 BLOCKER · 0 MAJOR · 2 MINOR · 2 NIT.**

---

## Round 1's fixes, re-checked against their findings

| Finding | As built | Verdict |
|---|---|---|
| M-1 `createWing` ignores Home's place | `Operations+Wing.swift:36-44` mints `between(max(MAX(position), validated wing_home_position), nil)`, with both values read in the one transaction. `createWing` is the only wing mint; the import road (`Operations+PlaintextExportImport.swift:220`) goes through it. The two core pins are green; the red-on-old run is recorded. | **Closed.** |
| M-2 the pane's holds read keyed on her order | `WingsPane.swift:402-404` keys on the sorted set plus `actGeneration`. The cards read `holds[row.id]` by id, so a reorder needs nothing more. The hosted pin's revert (drop `.sorted()`) turns a reorder into a second read. | **Closed** (hosted pin owed). |
| F-1 a star door reads the list as shown | `Queries.sidebarStars` returns the shown rows and `Set(starred(db).map(\.target))` from one read. `StarsModel.isStarred` reads `starredTargets`, so `toggle` decides from the store. "Hide starred notes from Open" still reads the shown set (`shownNoteIDs`). | **Closed.** |
| H-3 the bulk Untag pin | The trace holds. `read()` runs `loadNearExtras(replacing: true)`. The only other replacing caller is `cardsOnly`, which never touches `postTags`. The pin's second hand-made call was what wiped `postTags`. | **Closed: the pin was wrong.** |
| m-1 Settings' act count never reached the main window | `WingState.actGeneration` is session-wide, and `WingsModel.actGeneration` forwards to it. Every reader picks this up: `openWingsKey`, `noteRowsWingKey`, `NoteMenuWingContext.LoadKey` and the pane's `holdsKey`. The revert (`{ 0 }`) leaves `openWingsKey` with nothing to change. | **Closed.** |
| m-2 a switch flipped while All wings shows | `LibraryCatalogView.listingKey` and the Timeline's `.task(id:)` now key on `AllWingsLibraryKey.reask(outOfAll:)`. The main window's `WingsModel` reaches the Timeline through the environment injected at `RootView.swift:346`, so the Timeline's key is live in the shipped tree as well as in the pin. On the re-ask, `listingAppeared` either re-reads in place or starts over. It never scrolls her: the landing is decided once per mount and `relisted` acts only while a hold or a landing is owed (`LibraryPlaceScroll.swift:184-191`). | **Closed.** |
| m-3 the pick came back | `WingsModel.adopt` calls `onlyHomeLeft()` on every read that finds Home alone. The main window's brain tracks continuously (`RootView.swift:615`), and `RootView.wireAllWings` wires the call to `leaveAllWings()`. The read's own belt (`LibraryCatalogModel.swift:871`) stays. | **Closed.** |
| m-4 Settings moved her standing wing silently | Built as P-1086-R1-1 (a). `arrangesOnly` stops the pane's mint from switching. Deleting the standing wing from the pane says `WingFollow.nowIn(Home)` on the session's seam. Nothing else in the Settings brain switches. | **As ruled** (provisional). |
| m-5 the sync wording | `WingChoices.swift:20-23` and plan §3 now say what SyncSpec §6 says: the server's row wins whole and the later-pushed change is dropped. | **Closed.** |
| m-6 "Home first" comments | None of the run's own files still says it; the rest were checked by grep. The two left in VX-1232's files are left as ruled. The MCP door's and `MCPGrantPlaces`' "Home first" lines are still true. | **Closed.** |
| m-7 the vocabularies were re-read on every read | Read once per span (`vocabulariesHeldFor`) and again in `refresh()`. One edge of the accepted residual is cheap to close: see m2-2. | **Closed** (residual accepted at §10). |
| n-1 · n-2 · n-3 | No production comment cites the inventory's row ids. The key's one home is `Core/Views/AllWingsLibraryKey.swift`. `BulkTagPlan.notes` counts the notes still live. | **Closed.** |

---

## MINOR

### [MINOR] m2-1 · `notes/AppSpec.md` §7 (the `wing` table's note: "Wings isolate totally … the only crossings are the explicit move/copy doors"), §8 (`wing ──< …` "total isolation between wings"), and `notes/SurfaceContracts.md` The Library ("Wings isolate totally, with scraps the one shared room") · three canon sentences this run makes false are missing from the plan's owed-delta list

**What is wrong.** At the merge this run ships three deliberate crossings, each ruled: the All Wings Library and its search (R-1036-22), ⌘K's widening row (R-1036-27), and Starred across wings (R-1036-25). After that, AppSpec §7's "the only crossings are the explicit move/copy doors" and §8's "total isolation between wings" are no longer true. SurfaceContracts' "Wings isolate totally" is also false, at least for search and listings. The plan's §5 list of owed canon changes names AppSpec §7 only for "the `setting` comment's key list". For SurfaceContracts it names "The Library — All wings, the search's chip, ⌘K's row", not the isolation sentence. The closeout's "rulings reconciled" pass could easily miss these, and the auto-loaded AppSpec would then tell every later session that no crossing exists.

**Evidence.** `Queries.allWingsSpan` and every Library read's `wings:` form (`Queries.wingScope(column:span:)`) answer across wings. So do `PaletteModel.widenToAllWings` and `Queries.sidebarStars` (scope `all`).

**Not bug-class.** This is canon bookkeeping, so there is no pin. **Fix:** add these three sentences to plan §5's owed deltas. Each line changes in place at the closeout: wings isolate except by her deliberate all-wings choices (the All Wings Library and its search, ⌘K's widening, all-wings Starred), plus the move and copy doors.

### [MINOR] m2-2 · `App/Variorum/Variorum/Features/Library/LibraryCatalogModel.swift:114-116` (`suggestedTags(for:standing:)`) · in All wings, the STANDING wing's rows suggest a snapshot vocabulary although the window holds a live one, so a tag deleted or renamed in Settings ▸ Tags is offered again and re-minted on a pick

**What is wrong.** `suggestedTags` returns `wingVocabularies[hit.wingID]` for every All Wings row, including rows of the wing she stands in. Since m-7, that dictionary is read once per span and again only after an act on the listing's rows (`refresh()`). The standing wing's vocabulary is already held live by the window (`tags.tags`, the `TagsViewModel` restarted on `currentID`), and the one-wing Library hands that live list to exactly the same rows. So the standing wing's rows go stale only in All wings. That is a step back from the one-wing Library on the same notes, and it costs nothing to avoid.

**Mechanism.** She stands in Home with the All Wings Library showing. In Settings ▸ Tags she renames Home's tag `essays` to `essay`, or deletes an unused tag. Neither is a listing row act, so `wingVocabularies[""]` keeps the old row. A Home row's "+" still suggests `essays`. Picking it runs `applyTypedPath("essays", to: [id])` → `TagAssignmentViewModel.applyTypedPath`, which mints `essays` again in Home beside `essay`. The same row in the one-wing Library suggests `tags.tags` and never offers the old name.

**This sits inside the residual §10 accepted** ("a tag made or deleted elsewhere reaches a row's '+' at the next row act"). That residual names other wings' vocabularies, which nothing else holds. The standing wing's half can be closed at no cost, so it is raised separately for the orchestrator to rule on.

**Red-on-old pin (hosted, a model-level call).** Use the `AllWingsLibraryTests` world: `model.showAllWings()`, then `await model.search()`. Next, run `ops.renameTag(essaysID, newName: "essay")`, which is not a row act. Assert that `model.suggestedTags(for: homeRow, standing: <Home's vocabulary read now>)` holds no `essays`. On the current tree it returns the held snapshot, which still holds `essays`.

**Fix.** In `suggestedTags`, return `standing` when `hit.wingID == session.wing.currentID`; other wings keep their held vocabularies. The bulk Tag menu (`bulkTagOffers`) can take the same branch for the standing wing. Its act already reads the truth at press time (`BulkTagPlan.read`) and never mints, so there it is cosmetic.

---

## NIT

### [NIT] n2-1 · `App/Variorum/Shared/WingsModel.swift:298-299`; `App/Variorum/Variorum/Features/Library/LibraryCatalogModel.swift:77-79`, `:83-84` · three comments still say the Library's re-ask is keyed on `wingKey`

`fa437498e` (m-2) moved the view's re-ask to `LibraryCatalogView.listingKey`. That key is `wingKey` outside All wings and `AllWingsLibraryKey.reask(outOfAll:)` inside it. Three comments were not updated:
- `cycleInPlace`'s doc still names "`LibraryCatalogView`'s `.task(id: model.wingKey)`", an expression that no longer exists.
- `wingKey`'s doc says "The view's re-ask and the remembered place read it".
- `showAllWings()`'s doc says "the view's re-ask, keyed on `wingKey`".

CLAUDE.md's comment rule: correct in place. Name `listingKey` as the re-ask's key and leave `wingKey` as the place key and the one-wing re-ask.

### [NIT] n2-2 · `notes/plans/vx-1086/round-1-fixes-record.md:3` · the record's first line repeats itself

"NOT DONE (first line, kept current)" holds three versions of the same sentence one after another ("No hosted suite runs here … No hosted suite will run here …"). Rows 9–12 of LIVE STATUS say "(this commit)" where every other row cites a SHA. A later session that reopens the fix reads this line first. Keep the last version, and put the SHAs in (`21a39f9b1`, `9b893f876`, `bcfc7d1cc`, `fdb6b4d47`).

---

## Clean bill — checked and found solid

- **The fence.** Nothing under `Sources/VariorumCore/Sync/`, `Sources/VariorumMCP/`, `Domain/RuleGrammar*`, `Queries/TagQueries.swift` or `Features/BookView/`. No migration. `TagColorSelector.swift` is untouched. `BookRowMenu.swift` is untouched by the round-1 fixes.
- **Sync shape (SyncSpec read in full).** Each of the five keys is one `setting` row written through `upsertSetting`, so the trigger captures the outbox. Each write is no-op guarded on the canonical string, with an absent key comparing as its default. The values are ids, enum words, canonical hex and fractional keys only, so the PLAIN promise holds. No key creates a new live-unique index, so no §7 repair class is needed. `placeWing` writes the existing synced `wing.position` (CAS metadata, §6's Positions row) with `FractionalIndex.between`. Neighbour keys are validated first (`FractionalIndex.isValidKey`), so a malformed synced key never reaches `between`'s precondition. Home's key is read through the same validation in `createWing`, `placeWing`, `WingsModel.rows` and `versionPeerSplit`.
- **`WingOrder.plan`.** Traced for: Home with no key (it sorts first, and a wing placed before it mints Home a key first); moving Home itself; a tie on one key (bounded by the first key past it); Move Up and Move Down at both ends; and a no-op (`nil`). The order everywhere is `(position, id)`.
- **The dangling-wing sweep is unchanged since round 1.** `ruleMatchSQL` binds three leading copies of the wing and keeps every later argument in place. `boundWingScopeSQL` binds `:wing` once, by position. `Queries.sameEffectiveWing` is the one comparison, and `Operations.sameEffectiveWing` forwards to it.
- **Reads over a span.** A one-wing span is `wingScope(column:wingID:)` byte for byte. The search environment's closure binds the span's additional wings in the fragment's own sorted order (Home binds nothing), so every one-wing statement and every MCP search keeps the text it shipped with. The wing column is selected only on the All Wings span. Each row's wing comes from the same statement (`effectiveWingSQL`), never from a read per row. Group pages and note pages keep the span they were listed under (`searchState.wings`, `listedSpan`), so the cross-wing follow cannot change their scope.
- **Starred across wings.** `sidebarStars` keeps her one star order. It reads each row's effective wing with one statement per kind, sought by id, never a read per row. The phone's `starred(_:wingID:)` is untouched. A standing id naming no live wing stands for Home.
- **The ▾ list and the deliberate road.** `goTo` calls `deliberateSwitchMade()` first. "All wings" is a separate picker tag (`Pick.allWings`), drawn only while a second wing exists and a window's door is in the environment. The Library word's cycle asks `libraryWordLeavesAllWings` first. The follow, `mint` and `delete` never end All wings. All of this is wiring done by composition in `RootView`, never by a broadcast (P-4).
- **⌘K's widening.** `prepare()` resets `widened` on every open. The widening row is drawn only while more than one wing takes part, and leaves once pressed. The one palette host routes ⏎ and a click through `pick`, which re-asks in place and keeps the palette open. After widening, "All matches" carries `allWings` into `searchLibrary(_:allWings:)`.
- **The colour door's extraction.** `TagColorDoor`'s row face, "none" face, well start, `onChange` and probe key behave as they did for a tag. The `stored` comparison is now on the parsed choice, which is equivalent.
- **The pane's message line and Settings' own status centre.** A refusal from a card is said on the pane's line only (WK-2). `spokenAtAppear` hides anything said before the pane opened. The one exception is P-1086-R1-1's "Now in Home.", which goes to the main window as ruled.
- **VX-1331's sentence** has one home (`WingCopy.deleteMessage`) and is presented through the one `WingActAlerts` by both doors. Its claim matches `deleteWing`, which leaves Trash rows dangling, and the dangling rule, which reads them as Home's on put back.
- **No word-level tracking, no copy of text across entities, no new trigger.** The new reads are ∝ wings, ∝ stars, or ∝ the page and its matches. The pane's holds count is the restated P-1086-B2-5, which goes to her.
