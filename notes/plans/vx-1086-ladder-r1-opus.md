# VX-1086 — ladder round 1: the cold review's findings (Opus)

**The review.** `notes/REVIEW_PROMPT.md` run as written, over `git diff origin/main...vx-1086-wings` at `da7715ec8` (96 files). The anchor was the plan `notes/plans/vx-1086-execution-plan.md` and the four batch records under `notes/plans/vx-1086/`. This is round 1, so there were no earlier findings to check against.

**The seams this diff touches.** Nothing under `Sources/VariorumCore/Sync/`. No custody or keychain code, no schema or migration, and no editor-seam file (`EditorTextView`, `BlockRangeIndex`, `PaneTextAuthority`, `PaneSurface`). The diff does add five synced `setting` keys and a new writer of `wing.position` (`placeWing`). It also changes the meaning of the order every wing reader follows: Home is no longer always first. So SyncSpec §6 (the merge matrix) and §8 (ordering) were read for those two writes; the rest of SyncSpec was not needed. The plan has no "Review foci" section.

**Runs.** `swift build --build-tests` passed. Then `swift test --skip-build --filter 'WingChoicesRulesTests|WingChoiceOperationsTests|AllWingsLibrary|StarredAcrossWingsTests|DanglingWing|TimelineWingScopeTests|VersionPeerWingOrderTests|WingOperationsTests'` gave "✔ Test run with 106 tests in 22 suites passed after 13.590 seconds." No hosted suite was run (the brief does not allow it).

**Already ruled before this round, so not raised again:** F-1 (the star door reads the list as shown); the hosted pins and walks still owed for batches 3 and 4; and the tickets owed at the closeout. Those tickets are: the Open list's one-shot note-wing read after a move made outside the window, the wire's `set_book_shelf` redo for a dangling book, the tag fold's dangling readers, and the All Wings listing not following moves in other wings.

Severity counts: **0 BLOCKER · 2 MAJOR · 7 MINOR · 3 NIT.**

---

## MAJOR

### [MAJOR] M-1 · `Sources/VariorumCore/Operations/Operations+Wing.swift:34-38` (`createWing`) · once Home is placed last, where a new wing lands in her order is a coin flip

**What is wrong.** `createWing` mints the new wing's position as `FractionalIndex.between(MAX(wing.position), nil)` and never reads Home's place. This run made Home's place a key in the same key space: the `wing_home_position` setting (P-1086-A-2). Moving Home to the end, `placeWing("", .after(lastWing))`, stores Home's key as `between(lastWing, nil)`. The next `createWing` mints from those same bounds, `between(lastWing, nil)`. `FractionalIndex.midpoint` picks the deciding digit at random in `(lo+1)...61` for both keys, so the new wing sorts before Home about half the time.

**What she sees.** She puts Home last, then makes a wing. About half the time the new wing lands just before Home instead of at the end. Every reader of `WingsModel.rows` follows that order: ⌘1–⌘9, both cycles, the ▾ list, ⌘L's sheet, Settings ▸ Wings and the phone's list. So Home's ⌘-number moves by one without her doing anything. The op's own doc promises "A new wing at the END of the switcher's order." The import road (`importPlaintextExport`, `Operations+PlaintextExportImport.swift:220`) mints wings through the same op.

**Evidence.** Traced through `WingOrder.ordered` (Home sorts by its stored key) and `FractionalIndex.midpoint` (the `hi - lo > 1` branch picks a random digit). No test creates a wing after Home has been placed: every `createWing` in `WingChoiceOperationsTests` runs before Home moves.

**Red-on-old pin (core).** Store Home's key last by hand, e.g. `upsertSetting("wing_home_position", "zz")` (a valid key). Then call `createWing(name:)` and assert that `WingOrder.orderedIDs(…)` ends with the new wing. On the old tree the new key's first digit is at most `z`, and its second digit is below `z` in 61 of 62 cases, so the new key sorts under `"zz"` and the pin goes red. A second pin should place Home last through `placeWing` and then create several wings, asserting each new one is last.

**Fix.** `createWing` bounds the new key from below by the larger of `MAX(position)` and Home's validated key (`WingChoices.homePosition(storedSetting(…))`), both read in the same transaction. Correct the doc line to match. This is in the fence: the op is core and the diff already touches this file.

### [MAJOR] M-2 · `App/Variorum/Variorum/Features/Settings/WingsPane.swift:82`, `:399-411` (`holdsKey` / `readHolds`) · the pane runs corpus-sized counts on every reorder (and on every appearance)

**What is wrong.** "What it holds" calls `Queries.wingContents` for every wing. On Home that is a `COUNT(*)` over all of Home's notes, with the correlated version-history predicate on each row. On any other wing it is a scan of `container`, because there is no `wing_id` index (`WingQueries.swift:207-210`). The read is keyed on `holdsKey = rows.map(\.id).joined(",") + "|actGeneration"`. That key includes her ORDER, so every drag, every Move Up and every Move Down changes the key. Each change re-runs N whole-wing counts, one per wing, all of which are unchanged.

**Why it matters.** Her reorder costs nothing in the operation itself (`placeWing` is ∝ wings). But the pane's reaction to it costs corpus × wings. P1 says no operation's cost may scale with corpus size, and REVIEW_PROMPT says to flag that at full severity. The reorder re-read is a plain defect with a one-line fix.

The read on each appearance is the other half. It is a recorded PROVISIONAL (P-1086-B2-5, alternative (a)), and it follows the delete confirm's precedent: "a deliberately-opened confirm's read". But B2-5's own wording names a P1 cost only for alternative (b), the held read. That is not fair: (a) is a corpus-sized count too, and the bundle should say so when it goes to her. Without a `container(wing_id)` index, even an emptiness test on an empty wing scans the whole store. That index is a migration, outside this run's fence.

**Red-on-old pin (hosted).** The pane already has a DEBUG oracle, `WingsPaneGeometry`. Give it a read counter, bumped once per `readHolds`. Mount the pane with three wings and wait for the first read. Then call `wings.place(x, .before(y))` and wait for the cards to redraw. Assert the counter is still 1. The old key makes it 2.

**Fix.** Key the read on the SET of wing ids (sorted) plus `actGeneration`, so a reorder re-reads nothing. Re-state P-1086-B2-5 for her with the appearance cost named. If a cheaper face is wanted, alternative (c) (no count on the card) or the index (her call: a schema event) remain.

---

## MINOR

### [MINOR] m-1 · `App/Variorum/Shared/WingBookMoveBrain.swift:125` with `App/Variorum/Variorum/Features/Settings/AppSettingsView.swift` (`paneWings`) and `App/Variorum/Variorum/Features/Library/SidebarView.swift:1222-1225`, `:1466-1469` · Move Everything… from a Settings card leaves the main window's one-shot wing reads stale

**What is wrong.** `moveContents` calls `wingActLanded()` on the brain that ran it. In Settings that brain is the Settings window's own `WingsModel` (P-1086-B2-11), so the counter it bumps is the Settings brain's `actGeneration`. The main window's two one-shot reads are keyed on its OWN brain's `actGeneration` (`openWingsKey`, `noteRowsWingKey`). The move changes no `wing` row, so the main brain's tracked read sees nothing either.

**What she sees.** After Move Everything… from a card, Open rows whose notes moved keep the old wing's indicator, or show none. Their Move/Copy to Wing ▸ offers the note's new wing, which the op then refuses as the same wing, and withholds the old one. This lasts until some other key changes. Before this run the act was only reachable from the main window's masthead, where the bump reached the reads. Batch 2's walk asked for exactly this ("must be seen landing in the MAIN window") but did not walk Move Everything….

This is a sibling of the already-owed ticket (a move made "outside this window's model"). The difference is that here the stale road is her own new door in the same app.

**Red-on-old pin (hosted).** Use a main-window sidebar mount with an Open row for a note in wing X, while she stands in Home. A second `WingsModel` on the same session (the Settings brain) runs `moveContents` X→Home. Assert the row's drawn indicator (`SidebarGeometry.openRowWingNames`) no longer names X. On the old tree it still does.

**Fix.** Make the act generation session-wide, on `WingState` (shared), so a wing act from any window's brain re-asks every window's one-shot reads. Alternatively, have the Settings brain bump the session's counter as well.

### [MINOR] m-2 · `App/Variorum/Variorum/Features/Library/LibraryCatalogView.swift:357`, `App/Variorum/Variorum/Features/Timeline/TimelineView.swift:319` · a wing switched out of (or back into) all wings while the All Wings Library shows stays listed (or stays missing)

**What is wrong.** The span is read inside the listing's own read (`Queries.allWingsSpan`). But the Library's re-ask and the Timeline's are keyed on `wingKey`, which is constant ("all wings") for as long as the All Wings Library shows. Nothing observes the `setting` row. The main window's `WingsModel` does track `choices`, but nothing keys on them.

**What she sees.** She flips "Take part in all-wings search" off in Settings ▸ Wings, comes back to the main window, and that wing's notes are still listed (with dots) until her next question or act. P-1086-A-6 and W-3′ say a switched-out wing "is simply absent". Batch 3b's walk row 4 will meet this.

**Red-on-old pin (hosted).** Mount the catalog view in All wings (or the Timeline, the H-1 pin's shape) and wait for the first listing. Call `ops.setWingTakesPartInAll(X, false)`, let the window's `WingsModel` adopt it, and assert X's notes leave the listing. On the old tree they stay.

**Fix.** Add the switched-out set to the re-ask key while the All Wings Library shows, e.g. `wingKey + sorted(wings.choices.outOfAll)` as the `.task(id:)` key, keeping `wingKey` itself as the place-memory key. Do the same for the Timeline's key.

### [MINOR] m-3 · `App/Variorum/Variorum/Features/Library/LibraryCatalogModel.swift:72`, `:862` · the All Wings pick comes back when a wing is made after the last other one went while the Library was not mounted

**What is wrong.** `showsAllWings` is `allWingsPicked && wingCount > 1`. The pick is cleared only inside `read()` (`:862`) or by a deliberate switch. Suppose the count drops to one while the Library is not mounted: the main window is on the Bookcase, and the wing is deleted from a Settings card or by sync. Then no read runs and `allWingsPicked` stays true. New Wing… from Settings, or from the Bookcase masthead, is not on the deliberate road (`mint` → `switchTo`), so it raises the count back to two and `showsAllWings` is true again. Opening the Library then lands in All wings, which she never picked again.

P-1086-A-6 says "once the last other wing is gone, the scope falls back to her wing". The hosted pin's own words, "a wing made later does not bring the old pick back" (`AllWingsLibraryTests.swift:176-179`), hold only because the pin calls `await model.search()` between the delete and the new wing.

**Red-on-old pin (hosted).** Take `oneWingFallsBackToTheStandingWing` with the `await model.search()` line removed. It is red on the current tree.

**Fix.** Clear the pick when the count falls to one, not only when a read happens to run. For example, the window's wiring (`RootView.wireAllWings`) can hand `WingsModel.adopt` a hook, or the catalog can observe `session.wing.wingCount`.

### [MINOR] m-4 · `App/Variorum/Shared/WingsModel.swift:312`, `:355` through the Settings brain · New Wing… and Delete… from Settings ▸ Wings move the main window's standing wing without a word there

**What is wrong.** `mint` ends with `switchTo(newWing)`, and `delete` of the wing she stands in ends with `switchTo("")`. Both write the session's `WingState`, so the MAIN window re-scopes: the Bookcase, the sidebar's "in ‹wing›", quick entry's landing wing. The receipt goes into the Settings window's own status centre (P-1086-B4-2), so the main window says nothing. From the masthead the same act is said where she is looking.

**What she sees.** She makes a wing in Settings to organise, goes back to her window, and finds she is standing in an empty new wing. Nothing said so; only the small "in ‹wing›" label changed. Batch 2's walk did not walk New Wing… from the pane.

**This is product silence, not a ruling.** No ruling says whether a door in Settings may move the window she writes in. It goes to `notes/QUESTIONS.md` with options:
- (a) the pane's New Wing… mints without switching (the pane is where she arranges, not where she goes);
- (b) the switch stays, and the main window says "Now in …" for a switch born in Settings;
- (c) as built.

Until she rules, the walk should cover New Wing… and Delete… (of the standing wing) from a card.

### [MINOR] m-5 · `Sources/VariorumCore/Domain/WingChoices.swift:21` (and the plan's P-1086-A-1, `notes/plans/vx-1086-execution-plan.md:84`) · the stated sync outcome is not SyncSpec's

**What is wrong.** The doc comment says "Under sync each key is one whole value, compare-and-set: the later write wins whole". The plan says "two devices changing the same key offline keep the later one whole". SyncSpec §6's metadata row says something else: "Server-version-wins on reject (CAS rebase): the server's row wins whole and the device's change is dropped". For two OFFLINE edits, the one that reaches the server FIRST wins, and the later-pushed change is dropped (the matrix row also names VX-1279).

**Why it matters.** The whole-value keys put every wing's switch in one row. So two devices that each flip a DIFFERENT wing's switch offline keep only one of the two flips, and which one is decided by push order, not by the clock. P-1086-A-1 goes to her in the QUESTIONS bundle with this premise in it.

**This is not bug-class**, so there is no pin. **Fix:** correct the comment and the PROVISIONAL's wording ("the first change the server takes wins whole; the other device's change is dropped"). AppSpec's `reading.lanes` line uses the same "the later edit wins whole" wording. Raise that with the orchestrator as a canon line to check, not one to edit here.

### [MINOR] m-6 · comments falsified by her order (CLAUDE.md comment rule; REVIEW_PROMPT) · "Home first" now describes nothing true

`WingsModel.rows` follows `WingOrder` now, and so does every reader of it: `switcherRows`, `destinations(from:)`, the quick note's landing list, ⌘L's brain, ⌘1–⌘9, the phone's list, the book Move to Wing lists and `BookSettingsSheet`'s. These comments still say "Home first":
- `App/Variorum/Shared/WingsModel.swift:204`
- `App/Variorum/Shared/WingSwitcherBrain.swift:64`
- `App/Variorum/Shared/WingDestinationModel.swift:8`
- `App/Variorum/Variorum/Workspace/WingNumberKeys.swift:12`, `:76`
- `App/Variorum/Variorum/Core/Views/WingSwitcherMenu.swift:10`, `:262`
- `App/Variorum/Variorum/Core/Views/WingDestinationSheet.swift:17`
- `App/Variorum/Variorum/Core/Views/WingBookMoves.swift:11`
- `App/Variorum/Variorum/Core/Views/BookRowMenu.swift:591`
- `App/Variorum/Variorum/Features/QuickNote/QuickNoteView.swift:507`
- `App/Variorum/Variorum/Features/BookView/BookSettingsSheet.swift:1079`
- `App/Variorum/Variorum/Registry/Capability.swift:1067`
- `App/Variorum/Variorum/Registry/CapabilityRegistry.swift:3001`
- `App/Variorum/VariorumMobile/Features/Shell/MobileWingDoor.swift:17`, `:220`

No rendered string says it (checked). The MCP door's `list_wings` and the grant pickers really are still Home first; their comments are right and stay.

**Fix:** "in her order (`WingOrder` — Home first until she places it)". `BookRowMenu.swift:591` and `BookSettingsSheet.swift:1079` are VX-1232's files this wave, so go through the orchestrator before touching them. CLAUDE.md's closeout grep of a retired vocabulary covers this.

### [MINOR] m-7 · `App/Variorum/Variorum/Features/Library/LibraryCatalogModel.swift:980-984` · each All Wings listing read re-reads every wing's whole tag vocabulary

**What is wrong.** `listing(…wings:)` runs `Queries.allTags(db, wingID:)` for every wing in the span on EVERY read. That includes every keystroke of a search, every sort or scope pick and every refresh after a row act. It does this whether or not any row's "+" is open, and the vocabularies rarely change between reads.

**Why it matters.** The cost is ∝ the store's whole tag vocabulary, per keystroke. That is not the corpus of notes, and the search offers' vocabulary read is a per-keystroke precedent (`wingTagVocabulary`). But it is P1-adjacent and avoidable: the standing wing's vocabulary is already HELD (`TagsViewModel`).

**This is not bug-class**, so there is no pin. **Fix:** read the span's vocabularies once per span change (cache keyed on `listedSpan`, refreshed after a tag-minting act), or read a row's wing vocabulary when its "+" opens.

---

## NIT

### [NIT] n-1 · `App/Variorum/Variorum/Features/Library/LibraryCatalogModel.swift:106`; `App/Variorum/Variorum/Features/Library/LibraryCatalogView.swift:1434`, `:1486`, `:1581` · production comments cite batch 3's inventory row ids ("R7", "R12", "the inventory's R7")

CLAUDE.md (VX-1141) bars batch ids in code. The comment should state the rule ("a row's '+' suggests its own wing's tags") with the ticket id as its one pointer. The tests' WK-1, WK-2, H-1 and "batch 1" headers are oracle explanations and may stay, though "VX-1086 batch 1, the sweep's O1 and O2" in the core pins' file headers could equally point at the record.

### [NIT] n-2 · `App/Variorum/Variorum/Features/Timeline/TimelineView.swift:319` · the Timeline feature reaches into the Library feature's view-model type for a constant

`LibraryCatalogModel.allWingsKey` is a static on a sibling feature's model. CLAUDE.md's rule binds state and ownership, so this is not a violation, but it is coupling in the wrong direction. The key belongs with the span vocabulary, e.g. a static on `WingSpan` in core or on `WingCopy`. Then both features read one shared name.

### [NIT] n-3 · `App/Variorum/Variorum/Features/Library/LibraryCatalogTagActs.swift:183` with `BulkTagPlan.read` · the bulk Tag line counts a note gone since the pick in "of N" and gives no reason for it

`of: postIDs.count` counts every picked id, but a note that vanished takes no turn (`guard let wing … else { continue }`) and is not named. So "Tagged 2 of 3 notes." can stand with no reason. Count only the notes still live, or name the vanished one. This is the P-1086-B3-3 wording's own edge.

---

## Clean bill — checked and found solid

- **The fence.** The diff's file list touches nothing under `Sources/VariorumCore/Sync/`, `Sources/VariorumMCP/`, `Domain/RuleGrammar*`, `Queries/TagQueries.swift` or `Features/BookView/`, and adds no migration. `TagColorSelector.swift` is unedited.
- **The five keys keep `setting.value`'s PLAIN promise:** ids, enum words, canonical hex and fractional keys, and no name. Reading never rewrites. Every writer goes through `upsertSetting`, no-op guarded on the canonical string, with an absent key comparing as its default. The outbox gets exactly the one row (`WingChoiceOperationsTests`, green). `deleteWing` prunes the three id-holding keys in its own transaction, after the tombstone.
- **`WingOrder.plan`:** before or after, a Home with no key minted in the same plan, ties bounded past the tie, unusable neighbour keys never reaching `between`'s precondition. Traced through Home-first moves, Home-last moves, Move Up and Move Down at both ends. A store with no choices reads exactly as before (the parity cells).
- **`wingScope(column:span:)`** is byte-identical to the one-wing form for a one-wing span, and an empty span is `0`. The composer's injected closure binds the additional wings' ids in the fragment's own order, so the existing one-wing statements, frozen-builder pins and MCP searches are unchanged. The wing column is selected only on the All Wings span, so shipped statement text is untouched.
- **`#tag` across wings (R-1036-13):** only the wing predicate's ARGUMENT widened (`root.wing_id`). The `.tag(id)` arm, `tagSubtree` and the stored-id lookups are untouched, which honours the tag fold's border. A tag offer becomes a typed `#path`, so it stays path-based across wings. Row pills of another wing wear their own tag's colour (`TagColorBook` falls back to the row's own choice for an unknown id).
- **The dangling-wing sweep (VX-1021, VX-1133, C1–C7, C9, O1, O2).** Each hunk was traced as the minimal effective-wing swap. `ruleMatchSQL`'s three positional placeholders keep every later argument in its order. `boundWingScopeSQL` binds one `:wing` positionally. The core suites are green. The reconciliation of "everywhere" against C8 (P-1086-B1-1) and the write-side stamps is owed at the close, and is listed there.
- **The deliberate-switch roads.** The ▾ list, ⌘L's commit, ⌘1–⌘9 (`answer(.goTo)`) and the Bookcase's cycle all pass `goTo` → `deliberateSwitchMade`. The Library word's `cycleInPlace` asks `libraryWordLeavesAllWings` first. The follow, `mint`, `delete` and the phone's door never end All wings. The wiring is composition, not a broadcast (P-4).
- **Starred across wings:** `Queries.sidebarStarred` keeps her one star order, uses one statement per kind for the rows' effective wings (∝ stars) and holds the choices in the same observation. The phone's `starred(_:wingID:)` is untouched. "Hide starred notes from Open" follows the list as shown.
- **The colour door's extraction:** `TagColorDoor` keeps its name, init, `rows`, `choices` and `rowFace`, and the probe keys stay the tag's id. The "none" face, the well's start and the `onChange` behave as before for a tag.
- **VX-1331's sentence** has one home (`WingCopy.deleteMessage`) presented through one `WingActAlerts` by both doors. Its claim (put back re-homes to Home) matches `deleteWing`'s and `restoreContainer`'s behaviour.
- **H-1's trace:** the Library keeps the mounted Timeline's identity across an in-place switch, so the keyed `.task(id:)` is what reloads it. The rewritten pin hands the model over unread.
- **No copy of text across entities, no word-level tracking, no new trigger.** The All Wings listing page and search stay flat or ∝ matches (the P1 pins, green). The new reads (`allWingsSpan`, the palette's gate) are ∝ wings.
