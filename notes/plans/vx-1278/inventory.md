# VX-1278 — inventory: everything that names a tag, and what a dead tag does to it

Read-only inventory for the tag-delete design memo. Every pointer is `path:line` on branch
`vx-1278-tag-delete-memo` (worktree base `8ce29ba06`). Quotes are short and verbatim. "Dead" =
`tag.deleted_at IS NOT NULL` (tombstoned; the row stays — tags are never purged, see G).
Where I could not determine something it says NOT FOUND / NOT DETERMINED.

---

## A. Everything that STORES a tag id or a tag path outside `tag`, `post_tag`, `block_tag`

### A.1 Synced columns (the `reading` row) — all hold tag IDS

| Store | ID or path | Syncs | Writers (file:line) |
|---|---|---|---|
| `reading.query_spec` — the v2 rule, JSON tree of `{"tag":"<id>"}` terms (`Sources/VariorumCore/Domain/RuleGrammar.swift:56` decodes `.tag(try c.decode(String.self, forKey: .tag))`) | ID (a v1 draft holds PATHS until the write choke point converts — see A.4) | yes (`Sources/VariorumCore/Sync/SyncSchema.swift:160` column list) | the ONE rule write `setReadingQuerySpec` / `writeReadingQuerySpec` `Sources/VariorumCore/Operations/Operations+Reading.swift:274,297-315` (`reading.querySpec = normalized`, :312); `createReading` `Operations+Reading.swift:104` (`querySpec: spec`); quicknotes mint `Operations+Quicknote.swift:186` (`querySpec: try RuleGrammar.encode(.tag(tagID))`); `saveFilterAsGathering` `Operations+ReadingFilter.swift:64`; `duplicateReading` copies verbatim `Operations+Reading.swift:631` (`groupingTagId: source.groupingTagId, querySpec: source.querySpec`); cross-wing re-point `Operations+WingBookMove.swift:248`; MCP book-rule/create-gathering `Operations+MCPCarriage.swift:348,459,528`; MCP book wing-move undo/redo `Operations+MCPBookWingMove.swift:372,462`; starred gathering (star only, no tag) `Operations+StarredGathering.swift:73`; seeded-furniture fold re-point `Sources/VariorumCore/Sync/SeededFurnitureDedupe.swift:417`; v1→v2 migration `Sources/VariorumCore/Persistence/Migrations.swift:743`; app-side mints: classics restore `App/Variorum/Shared/SampleLibrary/SampleLibraryWelcome.swift:319`, tag manager "Promote to Book/Gathering" `App/Variorum/Variorum/Features/Settings/AppSettingsView.swift:1435-1442` (v1 PATH draft), rule editor mint/save `App/Variorum/Variorum/Features/Readings/RuleEditor.swift:476,542`, bind/duplicate row act `App/Variorum/Variorum/Features/Readings/BookRowActs.swift:67`, diagnostics fixture `App/Variorum/Variorum/Features/Diagnostics/ScaleFixture.swift:208,240,253` |
| `reading.lanes` — `[{name?, rule}]`, each `rule` a v2 term (`Persistence/Migrations.swift:1285-1287` "`rule` the gathering grammar's own one-key JSON term (`{"tag":"<id>"}`") | ID | yes, ENCRYPTED (v1_39, `Migrations.swift:1326`) | `setGatheringLanes` / `writeGatheringLanes` `Sources/VariorumCore/Operations/Operations+Lanes.swift:27,37-55` (`reading.lanes = encoded`, :52) — **no tag-liveness check on write**; mint with lanes via `createReading` (rule editor quick path `RuleEditor.swift:472-476`); cross-wing re-point `Operations+WingBookMove.swift:255-256`; MCP lanes tool `Operations+MCPLanes.swift` (see E) |
| `reading.auto_tag_ids` — the OUTFLOW, JSON array of ids (`Models/Reading.swift:68-73` "a JSON array of tag ids") | ID | yes (`SyncSchema.swift:172`) | `setReadingOutflow` / `writeReadingOutflow` `Operations+Intake.swift:467,475-497` (refuses a dead id via `liveTag`, :482); `createReading` `Operations+Reading.swift:30,108` (`autoTagIds: Reading.encodeOutflow(outflow)`); `duplicateReading` `Operations+Reading.swift:634` (`autoTagIds: source.autoTagIds`); `saveFilterAsGathering` path `Operations+ReadingFilter.swift:105` (filters live — see B); wing re-point `Operations+WingBookMove.swift:260-261`; MCP `Operations+MCPCarriage.swift:330,518,528`; MCP wing-move undo/redo `Operations+MCPBookWingMove.swift:373,463`; v1_20 migration copy from `auto_tag_id` `Migrations.swift:812` |
| `reading.auto_tag_id` — RETIRED-AS-READ single outflow (`Models/Reading.swift:62-67` "NO production code reads it any more") | ID | yes, still classified (`SyncSchema.swift:166`) | only `createReading(autoTagId:)` folds it into the set `Operations+Reading.swift:21,30` (`let outflow = (autoTagId.map { [$0] } ?? []) + autoTagIDs`) — writes `auto_tag_ids`, never `auto_tag_id`. FK `REFERENCES tag(id) ON DELETE SET NULL` (`Migrations.swift:669`) never fires under soft delete. |
| `reading.grouping_tag_id` | ID | yes (`SyncSchema.swift:160`) | `createReading(groupingTagId:)` `Operations+Reading.swift:15,34,54,103`; `duplicateReading` `Operations+Reading.swift:631`; wing re-point `Operations+WingBookMove.swift:263-265`; MCP wing-move undo/redo `Operations+MCPBookWingMove.swift:374,464`. **NOT FOUND: any app door that sets it today** (grep of `groupingTagId:` in `App/` finds only readers). FK `ON DELETE SET NULL` (`Migrations.swift:670`) never fires under soft delete — `ReadingAssembly.swift:385-387` says so. |
| `reading_post.arrival_provenance` → its `tag` field (`Models/ArrivalProvenance.swift:67-68` "`tagged`: the applied tag's id.") | ID | yes, ENCRYPTED | intake event `Operations+Intake.swift:63` (`cause: arrivalCause(.tagged, tag: appliedTagID)`); builder `Operations/Operations.swift:71`; materialised `Operations+Intake.swift:186`. Carried onto a member row on seat. |

### A.2 Synced `setting` keys
- NONE holds a tag id or path. Every `upsertSetting(db, key:)` in `Sources/` (Appearance keys, `starred`, `daily_journal_book`, `quicknote_book`) was checked; `quicknote_book` (`Operations+Quicknote.swift:189`) holds a READING id, and `starred` holds note/reading targets (`Models/StarTarget.swift:26,28`).
- The Quicknotes designation is indirect: setting → gathering → `query_spec` naming the `quicknote` tag's id (`Operations+Quicknote.swift:186`).

### A.3 Reserved / seeded tag PATHS (constants in code, resolved by path at run time)
| Constant | Value / where | Used by |
|---|---|---|
| `Operations.quicknoteTagPath` | `"quicknote"` `Operations+Quicknote.swift:19` | `ensureQuicknoteTag` adopt-or-mint by path `:122-138`; Quicknotes gathering rule (by id) `:169-186`; furniture fold signature `App/Variorum/Shared/SampleLibrary/SampleLibrarySeeder.swift:773,782` |
| `SampleLibrarySeeder.classicsTagPath` | `SampleLibrarySeeder.swift:726-765` | `SampleLibraryWelcome.arrange` re-mints it if absent `SampleLibraryWelcome.swift:217-227`; classics restore `:302-321`; fold `SampleLibrarySeeder.swift:765` (`rule: .tagPath(classicsTagPath)`) |
| each sample book's `tagName` (`SampleLibrarySeeder.swift:194,241`) | reserved per-book path | `SampleLibraryDedupeFacts.tagPath` `Sources/VariorumCore/Sync/SampleLibraryDedupe.swift:33-35,74`; arrange's `reservedTagID` lookup `SampleLibraryWelcome.swift:222` |
| `TutorialSeeder.tagName` (guide tag) | `App/Variorum/Variorum/Features/Tutorial/TutorialSeeder.swift:42-47` | `SeededFurnitureDedupeFacts.guideTagPath` / `seedTagPaths` `Sync/SeededFurnitureDedupe.swift:80-97`; wired `App/Variorum/Variorum/Features/Onboarding/BirthFurnitureSeeders.swift:71` |
| `OwnWriting.seedTagPaths` (union of the above) | `App/Variorum/Variorum/Features/CalmAsks/CalmAsks.swift:351-354` | the backup-folder calm ask's "she has her own writing" read (`exists`, :359+) |
| phone tutorial seed | `App/Variorum/VariorumMobile/Features/Tutorial/MobileTutorialSeeder.swift:110-111` | NOT DETERMINED in detail (mints a tag + applications at seed time) |

### A.4 Paths carried by FORMATS and TRANSIENT drafts (paths, never ids)
| Store | Where | Note |
|---|---|---|
| Capture microsyntax `{#tag/path}` | `Sources/VariorumCore/Domain/CaptureTokens.swift:17,36,93,114` (`tagPaths: [String]`); applied by `App/Variorum/Shared/CaptureMicrosyntax.swift:30` → `TypedTagPath.apply` (adopt-or-mint by path) | a dead path is "missing" → MINTED fresh |
| Quick-entry tag picks | `App/Variorum/Shared/CaptureTagPicks.swift:11-15,31-93` ("They are PATHS") | adopt-or-mint at filing |
| A parked (refused) quick capture | `App/Variorum/Shared/AppSession.swift:966-969` (`var tagPaths: [String] = []` on `Held`) | in-memory, survives the pad closing; re-filed by path |
| Variorum document format | `Sources/VariorumCore/Domain/VariorumDocument.swift:141,457` (`tagPaths`); import resolves via `adoptPath` `Operations+WingMove.swift:290-298` ("the document format's `{#a/b}` tokens name tags by path, never by id") | import re-mints a deleted path |
| v1 rule DRAFT (`Queries.SmartQuerySpec`) | `Sources/VariorumCore/Queries/ReadingAssembly.swift:87-131` (`public var tags: [String]?`, `tagsAll`) — "two doors still build one (the tag manager's Promote to Book, the phone's create-book)" | converted at `normalizedRuleSpec` `Operations+Reading.swift:127-150`: **path → id prefers LIVE but FALLS BACK TO A DEAD same-path tag** (`ORDER BY (deleted_at IS NOT NULL), id LIMIT 1`, :144-147) |
| Phone create-book picks | `App/Variorum/VariorumMobile/Features/Shell/MobileCreateBook.swift:50` (`var selectedTagPaths: Set<String>`) | paths, through the v1 draft above |
| Library / sidebar search text `#path` | parsed to `.tagPath` `Sources/VariorumCore/Domain/SearchQueryParser.swift:73`; `SearchQuery.swift:99-102` (`.tagPath(String)`, `.tag(id:)` "saved searches and programmatic callers") | no saved searches exist: `.tag(id:)` has NO producer outside the enum (grep `\.tag(id:` → only doc comments). Resolved per query against LIVE rows by path (`SearchComposer.swift:1193-1200`) |
| Snippets tag filter | `App/Variorum/Variorum/Features/Pool/BlocksAreaView.swift:76` (`@State private var tagFilter: String?` — a PATH) | view lifetime |

### A.5 In-memory / view-lifetime ids that outlive a single read
| Store | Where | ID/path |
|---|---|---|
| Canvas filter | `App/Variorum/Variorum/Features/Canvas/CanvasViewModel.swift:127,239` (`private(set) var filterTagID: String?`) | ID |
| Folder ("Tagged X (and below)") | `App/Variorum/Variorum/Features/Folder/FolderView.swift:30-41` (`tagID` held, `tagPath` read once from LIVE `allTags`) | ID |
| Book filter bar draft (view-local rule) | `App/Variorum/Variorum/Features/BookView/BookFilterBar.swift:31-48` (`case tag(String)`), held as `@State private var filterDraft` `BookIndexView.swift:528` | ID |
| Rule editor model draft + `referencedPaths` | `RuleEditor.swift:401-451` | IDs, live paths |
| Outflow chooser draft | `App/Variorum/Variorum/Features/Readings/OutflowChooser.swift:26-52` (`OutflowDraft.ids`) | IDs |
| Tag manager's applied set | `App/Variorum/Variorum/Features/Tags/TagsViewModel.swift:270` (`appliedTagIDs: Set<String>`) | IDs |
| Structural-undo closures | `Operations+Tag.swift:251-266` (`TagDeletionPass.tagIDs`), `Operations+Lanes.swift:128-134` (`LaneMoveRows` application ids) | IDs, session-scoped |
| Phone book details | `App/Variorum/VariorumMobile/Features/Shell/MobileBookDetails.swift:52` (`tagPaths: [String]`) | paths (display) |

### A.6 Checked and holding NO tag reference
- `lens` / `lens_choice` (`Migrations.swift:204-232`): container/block/variant ids only.
- `canvas_layout` (`Migrations.swift:136-153`): container/block.
- `purge_intent` targets (`Operations+Purge.swift:20-22` purgeable tables exclude `tag`).
- MCP grants family: scope kinds note · book · wing · gathering (`Sources/VariorumCore/Domain/MCPGrantRule.swift:55-60`) — a gathering grant stores the READING id; its reach is DERIVED from the gathering's rule (B.10).
- Per-book "tags inside a book" switch: `App/Variorum/Variorum/Features/BookView/BookCardTags.swift:42-58` stores a POSITION raw value per reading id in `UserDefaults`, no tag.
- Search index (`Persistence/SearchIndex.swift`): grep for `tag` finds nothing — tags are not indexed text.
- `setting` (A.2).
- NOT DETERMINED: MCP activity-log rows (`mcp_activity…`, v1_24+) may carry a tag PATH inside a human-readable description string; I did not open the activity writer.

### A.7 Per-device stores (UserDefaults / @AppStorage / @SceneStorage) — the sweep the coordinator asked for
Swept every `@AppStorage(`, `@SceneStorage(`, `forKey:` and `…Key = "…"` in `App/Variorum/Variorum`, `App/Variorum/Shared`, `App/Variorum/VariorumMobile` (tests excluded). **Exactly ONE per-device store holds a tag reference:**

| Key | Where | Holds | Dead-tag reader behaviour |
|---|---|---|---|
| `bookIndex.grouping.<readingID>` (in `NoteMemoryDefaults.store`, local, unsynced) | `App/Variorum/Variorum/Features/BookView/BookIndexGrouping.swift:46-88` — `case .tagFamily(let id): "tag:" + id` (:59), `defaults.set(choice.stored, forKey: Self.key(readingID))` (:86), key `"bookIndex.grouping." + readingID` (:79) | tag ID (`"tag:<id>"`) | `BookIndexGroupingBrain.resolve` `BookIndexGrouping.swift:151-154`: `guard let root = live.first(where: { $0.id == id && $0.wingId == wingID }) else { return .shipped }` — a dead family falls back to the shipped look; the stored key is NOT rewritten, so an undo of the delete (same id) brings the choice back, a re-made tag (new id) does not. |

Checked and holding NO tag (key → what it holds): `book.tagsShown.<readingID>` `BookCardTags.swift:48-58` (a position raw value); `book.noteTitlesShown.` `BookReadTitles.swift:104`; `canvasViewMemory.<containerID>` / `canvasSizeMemory.` / `canvasBankOpen.` `Canvas/CanvasViewModel.swift:406,518,554` (block→pick / sizes / bool — the Canvas TAG filter `filterTagID` at :127 is in-memory only, never written); `takesViewMemory.<postID>` `Takes/TakesModels.swift:63` (columns: id, kind, picks, name — no tag); `postMode.<postID>` `PostDetailView.swift:142`; `libraryCatalogSort` / `libraryCatalogSortDirection` `Library/LibraryCatalogModel.swift:111-112` (sort only — no Library facet or filter is persisted); `bookcase.order` / `.details` / `.censusOpen` / `.collapsed` / `.defaultShelf.<wing>` `Shelf/BookcasePrefs.swift:33-38` (shelf ids, not tags); `openNotes.remembered.ids` / `.recency` / `keepOpenNotes` `Workspace/WorkspaceModel.swift:814-816` (note ids); `wing.current` `Shared/WingState.swift:43`; `openListHidesStarred` `Core/Views/SidebarLayout.swift:537`; №-strip keys `Shelf/ShelfView.swift:1107-1117`; CalmAsks counters `CalmAsks/CalmAsks.swift:203-297`; seeder marks `SampleLibrarySeeder.swift:914,940,1117`, `SampleLibraryWelcome.swift:351,397`, `StarredGatheringSeeder.swift:67`, `MobileStarterJournal.swift:217`, `JournalSegmentationClearing.swift:88`, `IdleCommitScheduler.swift:63`; `CurrentBlockMemory` `Registry/CurrentBlockMemory.swift:55` (block id); `SurfaceSizeMemory` `Core/Views/SurfaceSizeMemory.swift:225`; phone look `VariorumMobile/Features/Shell/MobileLook.swift:135-157`; layout widths/booleans (`blocksWorkbenchPanelWidth`, `bookIndexColumnWidth`, `bookNavigatorWidth`, `scrapsSideColumnWidth`, `readModeIndexColumnWidth`, `noteSideColumnWidth`, `takesSlotHeights.`, `takes*`, `readMode*`, `writeHoverHandles`, `longBlockLayout`, `editor*`, `barCountsFace`, `mastheadStampFace`, `appearanceChoice`, backup/protection/crash/update/whats-new keys). `BookLanes.keyPrefix = "lane-"` (`BookLanes.swift:29`) is an anchor-id namespace, not a defaults key. **No `@SceneStorage` exists anywhere in `App/`.**

Not persisted at all (session/in-memory only — listed in A.4/A.5): Snippets filter (`BlocksAreaView.swift:76`, a PATH), Canvas filter (ID), Book filter bar draft (IDs), Library/sidebar search text (`#path` typed; no search history store found), the quick-capture parked picks (`AppSession.swift:966-969`, PATHS, in memory), workspace back/forward history entries `SidebarSelection.tag(String)` (`Features/Library/SidebarView.swift:70`; keyed `"tag:\(id)"` only for `.task(id:)` at `WorkspaceModel.swift:647-659`, never written to defaults) — a `.tag` history entry re-opens `FolderView`, whose header reads the path from LIVE tags (`Folder/FolderView.swift:41`) and falls back to "Folder" (`:87`).
No recent-tags / most-used-tags STORE exists: "most used" ordering is derived at read time (`Queries.tagUseCounts` `Sources/VariorumCore/Queries/TagQueries.swift:262`, consumers `Core/Views/CaptureTagVocabulary.swift:33`, `Features/Tags/MastheadTagCluster.swift:170`, `BookView/BookCardTags.swift:232`).

---

## B. Every READER of those stores, and what it does when the tag row is tombstoned

### B.1 The rule's ONE SQL predicate (gatherings, filters, lanes, intake sweeps, MCP gathering grants, search `.book` scope)
- `Queries.ruleSQL` `Sources/VariorumCore/Queries/ReadingAssembly.swift:872-919`; the `.tag` arm :889-907: `JOIN tag root ON root.id = ? AND root.deleted_at IS NULL` — comment :892 "a dead or missing tag matches NOTHING — the root join fails". **Dead term → `EXISTS` is false.**
- `.not` arm :886-888: `return ("NOT (" + part.condition + ")", …)` — **`NOT <dead>` is TRUE for every note**: a dead tag under a `not` widens the rule to everything the other conjuncts admit (it does not "match nothing").
- `.or([])` → `"0"`, `.and([])` → `"1"` (:877,:882).
- Wrapped by `ruleMatchSQL` :830-841 (adds `c.wing_id = ?`).
- `gatheringMembership` :769-813 — the ONE gathering predicate (assembly, search `.book(id)`, MCP gathering grants).
- RuleGrammar's own statement of the letter: `Sources/VariorumCore/Domain/RuleGrammar.swift:10-11` ("a term whose tag is dead or missing matches NOTHING and displays \"(deleted tag)\""); `""` is "the deliberate dead term … matches nothing, forever" (:28-30).

### B.2 Gathering ASSEMBLY
- `Queries.assembleReading` `ReadingAssembly.swift:317-536`, gathering arm through `gatheringMembership` (B.1). Dead positive term → note set shrinks; dead `not` term → widens.
- View-local filter (book filter bar) goes through the same `ruleMatchSQL` (:336-344) — a dead id in the draft matches nothing / `without` a dead tag matches everything.

### B.3 A LIVING BOOK's intake (the applying act)
- Event: `intakeAfterTagging` `Sources/VariorumCore/Operations/Operations+Intake.swift:51-65` — `appliedTag(…fallsUnderAnyOf: RuleGrammar.tagIDs(of: term))`; `appliedTag` :221-240 joins `root.deleted_at IS NULL` **and** `applied.deleted_at IS NULL` — a dead rule root is never heard; applying a NEW same-path tag (fresh id) is not heard by a rule naming the dead id.
- Then the decision probe `matchesRule` `Operations+SmartCollect.swift:293+` → `ruleMatchSQL` (B.1).
- Sweeps (backfill / catch-up / rule edit / un-finish / unarchive): `intakeSweep` `Operations+Intake.swift:128-163` → `ruleMatchSQL` — `NOT <dead>` here would SEAT/BELL every wing note the other conjuncts admit at the next sweep.
- `RuleGrammar.hearsApplyingActs` `RuleGrammar.swift:189-191`: `!tagIDs(of: term).isEmpty || referencesStar(term)`; `tagIDs` drops only `""` (:161 `case .tag(let id): return id.isEmpty ? [] : [id]`). **No liveness check**: a rule naming only TOMBSTONED ids answers TRUE, though its doc (:185-188) says "or of dead tag terms only — hears neither". Consumer: the bind's "keeps collecting" promise `App/Variorum/Variorum/Features/Readings/BookOrderAndConversion.swift:259-266,352,398`.
- Un-tag report `livingBooksHolding` `Operations+Intake.swift:268-276` → `appliedTag` (dead root never counts).

### B.4 Lanes
- Resolved in the one order home: `assembleReading` `ReadingAssembly.swift:474-534` (`flags = lanes.map { ruleSQL($0.rule, …) }`, :486) — same B.1 letter: dead positive lane matches nothing; a lane with `not <dead>` matches every gathering note (first-lane-wins would file everything there).
- Names: `gatheringLaneNames` `ReadingAssembly.swift:574-586` (live leaf names only) → `GatheringLanes.displayName` `Sources/VariorumCore/Domain/GatheringLanes.swift:80-91`: `if case .tag(let id) = lane.rule { return tagName(id) ?? "(deleted tag)" }` (:86); multi-term lane → first LIVE positive tag's leaf, else `"Lane \(index + 1)"` (:87-90).
- Headings list `Queries.gatheringLanes` `ReadingAssembly.swift:562-570` (Mac Book view, Read, List, Index; phone groups by `sectionPath` `App/Variorum/VariorumMobile/Features/Shell/MobileBookViewModel.swift:215-218`).
- **Bind persists the fallback**: `convertSmartReadingToCurated` mints one chapter per lane named `heading.name` `Sources/VariorumCore/Operations/Operations+ReadingConversion.swift:167-180` (`ReadingSection(… name: heading.name …)`) — an unnamed one-tag lane on a dead tag becomes a STORED chapter literally named "(deleted tag)".
- Lane move planner `GatheringLanes.planMove` `Sources/VariorumCore/Domain/GatheringLaneMove.swift:150-248`, fed by `Queries.laneMoveOutcome` `Sources/VariorumCore/Queries/LaneQueries.swift:27-52` (`laneNoteFacts` :68-88 loads rule tags "live or dead, as stored", :82). Dead destination tag → `tagIsLive` false (:185-187) → mint planner blocks `.deadTag(path)` → refusal `"\(lane) needs #\(path), which no longer exists."` / `"\(lane) needs a tag that no longer exists."` (`GatheringLaneMove.swift:116-119`). Op: `moveNoteToLaneRows` `Operations+Lanes.swift:140-210` (adds via `liveTag` :174; removed paths read from the row even if dead :189).
- `setGatheringLanes` / `writeGatheringLanes` `Operations+Lanes.swift:27-56` — **no tag-liveness check**: a lane naming a dead id is written as given.
- Sweep sheet's lane read `Queries.laneTagUses` `Sources/VariorumCore/Queries/UnusedTagQueries.swift:106-134` (see D).

### B.5 The OUTFLOW (`auto_tag_ids`)
- Mint-inside / hand-add: `applyAutoTag` `Operations+Intake.swift:367-380` — `guard let tag = try Tag.fetchOne(db, key: tagID), tag.deletedAt == nil, post.wingId == tag.wingId, … else { continue }`: **dead id silently skipped**; a re-made same-path tag is NOT applied (it is a different id). Callers: `Operations+Reading.swift:935,1011`, `Operations+Ownership.swift:342,452`.
- `tagAllMembers(readingID, tagID: nil)` `Operations+Intake.swift:392-429`: `let tag = try liveTag(db, tagID)` (:405) inside ONE write — **one dead id in the outflow REFUSES the whole act (`tagNotFound`)**, nothing tagged. Its count twin `membersMissingAnyOutflowTag` `Sources/VariorumCore/Queries/CollectingQueries.swift:38-62` filters `t.deleted_at IS NULL` (:55) — the offer's N and the act disagree while a dead id is stored. Door: `RuleEditor.swift:614-630` (after a save that already dropped dead ids — see next).
- `setReadingOutflow` / `writeReadingOutflow` `Operations+Intake.swift:467-498`: `liveTag` (:482) → a set containing a dead id refuses `tagNotFound`. The Mac editor pre-drops dead ids: `OutflowDraft.written(live:)` `App/Variorum/Variorum/Features/Readings/OutflowChooser.swift:46-51` ("a \"(deleted tag)\" row drops on the next save"); `RuleEditor.swift:315-317,526-529` (`let writeOutflow = outflowChanged || (isBook && storedOutflowHasDead)`) — any save of the sheet rewrites the outflow without the dead id.
- `Reading.decodeOutflow` `Sources/VariorumCore/Models/Reading.swift:159-169` ("dead ids are the READER's to skip … never rewritten here").
- `saveFilterAsGathering` association: `Queries.filterAssociation` `Sources/VariorumCore/Operations/Operations+ReadingFilter.swift:105-111` — outflow ids filtered to live, same wing.
- MCP book facts `Sources/VariorumMCP/MCPBookRules.swift:22` (`reading.autoTagIDs.compactMap { paths[$0] }`) — dead ids silently vanish from `"outflow"`.
- MCP create_note / add_note_to_book answers read the outflow order `Operations+MCPWrites.swift:671,756-770,1074` (`mintedNoteTags` lists only live applications).
- Search association `Sources/VariorumCore/Domain/SearchTagAssociation.swift:95-110` ("a dead or missing id is absent — it associates nothing"), fed by `SearchComposer.associationCandidates` `Sources/VariorumCore/Domain/SearchComposer.swift:1130-1158` and `SearchQueries.swift:711`.

### B.6 `grouping_tag_id`
- Assembly: `ReadingAssembly.swift:385-394` — `SELECT id FROM tag WHERE id = ? AND deleted_at IS NULL`; dead → `groupingRootID` nil → **ungrouped** (no sections). Lanes and chapters win first (:389).
- Mac Index's "stored grouping" label: `App/Variorum/Variorum/Features/BookView/BookIndexGrouping.swift:356-358` (`grouping.live.first { $0.id == id … }`) — dead → not named.
- Bind keeps it (`Operations+ReadingConversion.swift:105-109` doc). No app door writes it (A.1).

### B.7 Display of a rule / lane / outflow term's tag name — every fallback found
| Face | file:line | Dead tag shows |
|---|---|---|
| Rule editor term | `App/Variorum/Variorum/Features/Readings/RuleEditor.swift:72,75,326-330` (`static let deadTag = "(deleted tag)"`, `tag(path:)`) | "(deleted tag)", faint ink (`namedTag` nil, :335-339); the term STAYS in the draft and a Save re-writes it (no liveness check on the rule write, B.9) |
| Outflow chooser row | `OutflowChooser.swift:55-63,80-84`; `RuleEditor.swift:341-345` | "(deleted tag)", dropped at next save |
| Book settings "Gathers from…" sentence | `App/Variorum/Variorum/Features/BookView/BookSettingsSheet.swift:128-160` (`let words = RuleEditorCopy.tag(path: path)`) | "(deleted tag)" inside the sentence (e.g. "#a and not (deleted tag)") |
| Book settings "Notes written here are tagged:" | `BookSettingsSheet.swift:207-219` | "(deleted tag)" |
| Book filter bar term | `BookFilterBar.swift:118-130` | "(deleted tag)" |
| Lane heading / navigator / chapter made by bind | `GatheringLanes.swift:86`, `ReadingAssembly.swift:573` | "(deleted tag)" (persisted by a bind — B.4) |
| Bookcase gathering chips (Mac + phone) | `Queries.ruleTagPaths` `ReadingAssembly.swift:715-746` ("Dead terms simply don't list"); phone `VariorumMobile/Features/Shell/MobileShelfViewModel.swift:103`, `MobileBookDetails.swift:143-149`, `MobileShelfFaces.swift:44-52,84-85`, `Shared/ShelfOrder.swift:55-60` | **nothing** — silently omitted; a gathering whose only tag died shows no chip |
| Arrivals "why it waits" | `ArrivalQueries.swift:61-65,145-172` (live paths only); `App/Variorum/Variorum/Features/BookView/ArrivalsReviewCopy.swift:85` (`arrival.tagPath.map { "Tagged #\($0)" } ?? "Tagged"`) | bare "Tagged" |
| MCP book facts / lanes | `MCPBookRules.swift:12-13,101-106` (`case .tag(let id): return ["tag": paths[id].map { $0 as Any } ?? NSNull()]`) | `{"tag": null}`; lanes' `heading` "(deleted tag)" via `gatheringLanes` (:70) |
| Gathering mint / collect refusals | `Sources/VariorumCore/Domain/GatheringMint.swift:54-56,104-107` (`"Its rule needs #\(path), which no longer exists."` / `"Its rule needs a tag that no longer exists."`) | names the dead PATH (tombstones keep it readable — `GatheringMintQueries.swift:218-246`) |
| Collect door refusal | `Sources/VariorumCore/Operations/Operations+SmartCollect.swift:136-145` | `"its filter needs the tag #X, which doesn't exist right now — recreate it (Settings → Tags) first"` — **misleading: re-creating the tag mints a NEW id the rule does not name**; only Undo Delete Tag (same id) revives the term |
| "Keeps collecting" on bind | `BookOrderAndConversion.swift:259-266` | says it keeps collecting even for a dead-only rule (B.3) |
| Tag-chip "remove #tag" doors on a gathering row | `App/Variorum/Variorum/Core/Views/RemoveFromBook.swift:205-218` (positive rule ids filtered to live) | no door for a dead term; a note gathered ONLY via `not <dead>` has no tag door out |
| Book "tags inside a book" switch | `NotePlacingTags.rulePlacesNotes(querySpec:)` `Sources/VariorumCore/Domain/NotePlacingTags.swift:46-49` (`!RuleGrammar.tagIDs(of: term).isEmpty` — no liveness) | still offers the 3-position switch for a dead-only rule; the placing walk itself skips dead roots (`NotePlacingTags.swift` ~:140, `root.deletedAt == nil`) |

### B.8 Gathering MINT planner (`GatheringMint`) and `newPostInGathering`
- Facts: `RuleTagFacts` `Sources/VariorumCore/Queries/GatheringMintQueries.swift:216-260` — `isLive = deleted_at IS NULL && effective wing == gathering's`, dead path kept for the refusal (:218-220, :242-246).
- Planner `GatheringMint.outcome` / `walk` `GatheringMint.swift:259-299` (`outcome`) and `:304`+ (`walk`) — `satisfiable(.tag(id))` = `tagIsLive(id)` (:345-348); `freshNoteMatches(.tag)` = `tagIsLive(id) && …` (:366-367) so `not <dead>` is satisfied (:359-360 comment "a dead or foreign tag matches nothing, so its NOT …").
- `newPostInGathering` `Operations+SmartCollect.swift:232-286`: a positive dead term in the needed branch → `.blocked(.deadTag)` → refuses BEFORE minting with the B.7 sentence; lane "+" composes the lane rule (`gatheringMintOutcome(lane:)` `GatheringMintQueries.swift:49-120`).
- MCP `create_note` into a gathering: `gatheringWireMintOutcome` `GatheringMintQueries.swift:141` → same planner (`Operations+MCPWrites.swift:677-697`).
- Collect door `collectPostIntoSmartReading` `Operations+SmartCollect.swift:45-196`.

### B.9 Rule WRITES and copies (do they validate liveness?)
- `setReadingQuerySpec` → `normalizedRuleSpec` `Operations+Reading.swift:127-150,297-323`: a v2 JSON is stored AS GIVEN (`if RuleGrammar.decode(json) != nil { return json }`, :131) — **no liveness check; dead ids are re-written verbatim**. A v1 PATH draft resolves `ORDER BY (deleted_at IS NOT NULL), id LIMIT 1` (:144-147) — **prefers live but falls back to a DEAD same-path tag**, else `""` (`RuleGrammar.fromLegacy` :134-153).
- `saveFilterAsGathering` `Operations+ReadingFilter.swift:49-68`: `RuleGrammar.conjoin(association, filter)` — the source's rule is copied WITH its dead terms; the filter's dead ids too.
- `convertSmartReadingToCurated` (bind) `Operations+ReadingConversion.swift:100-200`: `query_spec`, `grouping_tag_id` and `lanes` stay on the row (dead ids ride); materialises today's assembly (so a `not <dead>` wide set is frozen into membership).
- `duplicateReading` / `writeDuplicateReading` `Operations+Reading.swift:614-640`: copies `groupingTagId`, `querySpec`, `autoTagIds`, `lanes` verbatim — dead ids ride. MCP twin `Operations+MCPDuplicateBook.swift` (same body).
- Quicknotes `ensureQuicknotesBook` `Operations+Quicknote.swift:155-193`: an EXISTING designated gathering is returned as-is (:156-158) — its rule is never re-pointed; `ensureQuicknoteTag` (:122-138) adopt-or-mints `quicknote` BY PATH. **After she deletes `#quicknote`, the next quick note mints a fresh `quicknote` tag the Quicknotes gathering does not name → quick notes stop appearing there.**
- Classics restore `SampleLibraryWelcome.restoreClassicsGathering` `App/Variorum/Shared/SampleLibrary/SampleLibraryWelcome.swift:302-321`: mints `#classics` by path if absent, then ADOPTS a live gathering "wearing the rule OR the reserved name" (:309-313) — a classics gathering whose rule names the dead id is returned unchanged by name. `arrange` re-mints `#classics` by path and re-tags shipped notes (`:217-251`).

### B.10 MCP gathering-grant reach
- `mcpGatheringMemberships` `Sources/VariorumCore/Queries/MCPGrantQueries.swift:584-607` → `gatheringMembership` (B.1). Dead positive term → the grant reaches fewer notes; **a dead tag under `not` widens the grant's reach to every note of the wing the other conjuncts admit** (security-relevant).
- Grant rule statement `Sources/VariorumCore/Domain/MCPGrantRule.swift:13-17` ("its reach moves with her tagging").

### B.11 Cross-wing moves and adoption
- `adoptReadingTags` `Sources/VariorumCore/Operations/Operations+WingBookMove.swift:229-267`: re-points rule terms, every lane rule, outflow ids and grouping BY PATH — "only where they name a LIVE tag of `sourceWing` … a dead or foreign id stays exactly as it was" (:223-226; resolver :234-245). Dead ids ride into the new wing still dead.
- `adoptPath` `Sources/VariorumCore/Operations/Operations+WingMove.swift:298-326` — resolves by path among LIVE tags of the target wing (`liveTag(path:wing:)` :328-333), else MINTS the chain. Never resolves to a dead row.
- Callers: `moveReadingToWing` `Operations+WingBookMove.swift:68-121`, `moveWingContents` :161-219, `relocateNote` (`Operations+WingMove.swift:113`), the note copy `copyNoteToWing` (:180-199), import (`DocumentImport`), MCP `applyTagPath` `Operations+MCPWrites.swift:824-853`, `resolveTagPath` `Operations+MCPCarriage.swift:403-410`, Quicknote (`:130-133`).
- The wing-contents preview counts a tag NAMED by a moving reading's rule / lanes / outflow / grouping as CARRIED (kept) — `Queries.wingContentsMovePreview` `Operations+WingBookMove.swift:435-482` (:469-476). This is the ONLY "is this tag used?" read in the code that counts naming by a rule/lane/outflow/grouping (contrast D).

### B.12 Seeded-furniture fold's rule re-point
- `repointKeeperRule` `Sources/VariorumCore/Sync/SeededFurnitureDedupe.swift:387-421`: when the keeper's rule is a single `.tag(id)` whose row is DEAD with the declared path and a LIVE same-path tag exists in the keeper's wing → `UPDATE reading SET query_spec = ?` to `.tag(liveID)` (:416-419) + explicit outbox. Called only from `foldGatheringCopies` (:278), i.e. **only when ≥ 2 unengaged seed-own copies of that gathering fold** (`guard seedOwn.count > 1 else { continue }`, :249). A single Quicknotes/classics gathering whose tag she deleted is never re-pointed.
- Signature reads the tag row WITHOUT a liveness filter (`ruleReading` :315-330, "dead tag rows readable — the whole point", :284).

### B.13 Search and listings that take a tag PATH
- `#path` filter: `SearchComposer.composeFilter` `.tagPath` `SearchComposer.swift:1193-1200` → `tagSubtree` :1294+, root `root.deleted_at IS NULL` (:1301), applied tags `applied.deleted_at IS NULL` (:1281). A dead path matches nothing; a re-made path matches its new applications.
- Text-less tag road `SearchComposer.swift:908-1070`; MCP `list_notes` `tag` → `Queries.notesWearingTag` `Sources/VariorumCore/Queries/TagUsageQueries.swift:133-150` ("A path no live tag holds lists nothing").
- Folder view `App/Variorum/Variorum/Features/Folder/FolderView.swift:34-50` (holds ID; observation `observeTaggedPosts`).

---

## C. Every DOOR that makes a tag go away, and its words

Every write that sets `tag.deleted_at` (grep `UPDATE tag SET` across `Sources/` + `App/`, tests excluded): `Operations+Tag.swift:240` (deleteTag / sweep / redo), `Operations+WingBookMove.swift:211` (moveWingContents), `Sync/Repairs.swift:658` and the incoming-row arm :662-664 (the `tag.path` fold). The trigger `cascade_tag_tombstone` then tombstones applications (G). Nothing else tombstones a tag; `tag` is not purgeable (G).

| Door | Code | Words shown | Mentions rules / lanes / gatherings / books / outflow? |
|---|---|---|---|
| **Mac Settings ▸ Tags — trash button** | button `App/Variorum/Variorum/Features/Settings/AppSettingsView.swift:1139-1147` (`.help("Delete \u{201C}\(tag.name)\u{201D}\u{2026}")`); confirm `:1275-1293`; act `App/Variorum/Variorum/Features/Tags/TagsViewModel.swift:134-135` → `Operations.deleteTag` `Operations+Tag.swift:138-145` | title `"Delete Tag?"`, button `"Delete"` (`App/Variorum/Shared/TagDeletionCopy.swift:33-36`); message `"Deleting “\(name)” takes it off every note that wears it. "` + undo line, or with a subtree `"Deleting “\(name)” also deletes its \(n) sub-tag(s) — every note wearing any of them loses those tags. "` (`:46-53`); undo line `"You can undo this with \(StructuralUndoCopy.undoDoorTitle(Operations.deleteTagUndoLabel))."` → "…Undo Delete Tag." (`:58-59`) | **No** — notes only |
| **Mac Settings ▸ Tags — context row "Delete Tag…"** | `AppSettingsView.swift:1159-1164` → same confirm | same | No |
| **Mac Settings ▸ Tags — "Delete N unused tags…" sweep** | door `AppSettingsView.swift:1183-1190` (opens sheet; `sweepLanes = await tags.laneTagUses(wingID:)` :1186); sheet `:1224-1247`, sheet view `:1311-1345` (`TagManagerCopy.laneLines(laneUses, checked:)` :1343); act `TagsViewModel.swift:214-221` → `Operations.deleteUnusedTags` `Operations+Tag.swift:179-207` | door `"Delete \(count) unused tag(s)…"`; help `"Tags no note, snippet or thing in the Trash wears — you choose which go"`; sheet title `"Unused tags in \(wingName)"`; line `"No note or block wears these — nothing in the Trash does either. Uncheck any you want to keep; ⌥⌘Z puts the rest back."`; button `"Delete \(n) Tag(s)"`; receipt `"Deleted \(n) unused tag(s) — ⌥⌘Z puts it/them back."`; race refusal `"None of those tags are unused any more — nothing was deleted."` (`App/Variorum/Variorum/Features/Settings/TagManagerCopy.swift:99-134`) | **Lanes only (VX-1157)**: `"Also named by the lane “monday” in “week” — the lane will stay, empty."` / `"Also named by lanes in N more gatherings."` (`TagManagerCopy.swift:141-177`). **Not** rules, outflow, grouping, books |
| **Phone tag manager — "Delete…"** | row button `App/Variorum/VariorumMobile/Features/Shell/MobileTagManager.swift:436-437`; alert `:382-401`; act `:263-267` (`await run { ops in try ops.deleteTag(id) }`) | same shared `TagDeletion` words (`MobileTagManager.swift:129-142` forward to `TagDeletionCopy.swift`) | No |
| **Phone unused sweep** | NOT FOUND (no `deleteUnusedTags` / `unusedTags` in `VariorumMobile/`) | — | — |
| **Capability registry** | `.deleteTag` `App/Variorum/Variorum/Registry/CapabilityRegistry.swift:2655-2660` (`verb: "Delete Tag\u{2026}"`, doors `[.contextMenu, .surface]`, `unavailableNote: "Tags are deleted from Settings \u{25B8} Tags."`); `.deleteUnusedTags` `:2665-2670` (`verb: TagManagerCopy.sweepVerb` = "Delete Unused Tags"); enum cases `Registry/Capability.swift:976,982`; declared on the pane `AppSettingsView.swift:1058-1059` | — | — |
| **MCP** | **NONE deletes a tag.** Tool list (every `name:` in `Sources/VariorumMCP/MCPToolCatalog*.swift`) has no tag-delete tool; `Operations+Tag.swift:136` "the MCP door has no tag-delete tool". `remove_tag` answers `tag_unused_in_reach` so a client can PROPOSE deletion (`Sources/VariorumMCP/MCPWriteTools+RemoveTag.swift:89-114`, "whose act it stays (Settings ▸ Tags)") | — | — |
| **Move Everything to another wing** (`moveWingContents`) | `Sources/VariorumCore/Operations/Operations+WingBookMove.swift:161-219`; the bulk tombstone `:204-214` (`UPDATE tag SET deleted_at = ?, updated_at = ? WHERE wing_id = ? AND deleted_at IS NULL`) after rules/lanes/outflow/grouping re-point by path (:194-202) and stray applications re-point (:205); door `App/Variorum/Variorum/Core/Views/WingSwitcherMenu.swift:245-252`; confirm `App/Variorum/Variorum/Core/Views/WingBookMoves.swift:134-191` | `"Tags travel by name: N joins a tag “W” already has, N are made there, N nothing uses is/are let go — #a, #b."` and `"“Source” keeps none of its tags, so it ends empty — then Delete Wing… can take it."` (`WingBookMoves.swift:161-188`) | Implicitly: "nothing uses" here DOES count naming by a moving reading's rule/lanes/outflow/grouping (B.11). No undo entry (AppSpec §9: wing moves register no undo) |
| **Move one book to a wing** (`moveReadingToWing`) | `Operations+WingBookMove.swift:68-121` | — | **Does NOT tombstone any tag** (only adopts by path; source tags stay live). Same for `moveNoteToWing` / `copyNoteToWing` (`Operations+WingMove.swift:63,180`). |
| **Sync `tag.path` fold** | `Sources/VariorumCore/Sync/Repairs.swift:603-668` (G) | silent (no copy) | No |
| **Redo of Delete Tag / Delete Unused Tags** | `reapplyTagDeletion` `Operations+Tag.swift:369-379` (subtree re-deleted on a fresh stamp — a child made under a revived tag since goes too) | Edit menu "Redo Delete Tag" / "Redo Delete Unused Tags" (`:149,:211`) | — |
| Delete Wing | `Operations+Wing.swift:68-80` — refuses while the wing holds any live tag ("Delete Wing refuses while the wing holds any live note, book or tag") | — | not a tag-deleting door; it is gated on tags |

Undo: Mac ⌥⌘Z "Undo Delete Tag" — `registerTagDeletionEntry` `Operations+Tag.swift:251-267`; inverse `revertTagDeletion` `:296-327` revives only rows dead on the pass's EXACT stamp, REBUILDS the path from the live parent (:307-312), skips a tag whose parent is not live or whose wing is gone (:309-314), refuses `duplicateTagPath` if a live tag now holds the path (:315 → `ensureNoLiveTagPath` :454-467). Rules/lanes/outflow/grouping need no revival (they still hold the same id). Phone: the session stack's undo door `App/Variorum/VariorumMobile/Features/Write/MobileNoteActions.swift:362` (`StructuralUndoCopy.undoDoorTitle(label)`) — NOT DETERMINED whether it is reachable from the tag manager screen itself (it lives on the note's ⋯ sheet per `TagDeletionCopy.swift:22-23`).

---

## D. The unused sweep's definition of "unused"

- The ONE brain: `Queries.tagSubtreeIsWorn` `Sources/VariorumCore/Queries/TagUsageQueries.swift:46-95`. Wearers counted (`.library`): a live `post_tag` on a live `container` (:54-58) or a live `block_tag` on a live `block` (:59-63); with `countingTrashRevivable: true` also a tombstoned application dead on the EXACT stamp of its tombstoned wearer (:65-76). `.reach` (MCP) :77-94 via `tagWearersSQL` :108-116. Subtree via `tagSubtree` (live only) `TagQueries.swift:13-24`. "A missing or tombstoned tag is worn by nothing (false)" (:45).
- `Queries.unusedTags` `Sources/VariorumCore/Queries/UnusedTagQueries.swift:28-46` — `!tagSubtreeIsWorn(…, .library(countingTrashRevivable: true))` per maximal subtree; observed regions `:56-63` are `tag`, `post_tag`, `block_tag`, `container(id, deleted_at)`, `block(id, deleted_at)`, `wing(id, deleted_at)` — **no `reading` table**, so a rule/lane edit never changes the list.
- `deleteUnusedTags` re-checks inside the write `Operations+Tag.swift:192-197`.
- **Confirmed: being named by a rule (`query_spec`), a lane (`lanes`), an outflow set (`auto_tag_ids`), the retired `auto_tag_id`, `grouping_tag_id`, an arrival's provenance, or the Index's grouping memory does NOT count as use.** None of those columns/stores is read by `TagUsageQueries.swift` or `UnusedTagQueries.swift:1-64`.
- Consequences visible in code: the sweep can take `#quicknote` once no note wears it (Quicknotes gathering then names a dead id forever — B.9), `#classics`, an outflow tag not yet worn by any member, a grouping tag, a lane's tag. The VX-1157 comment `UnusedTagQueries.swift:66-69` argues no lane's notes move (true for the assembly at that moment: an unworn tag already matched nothing, and `not <unworn>` already matched everything).
- The "Also named by the lane …" line: data `Queries.laneTagUses` `UnusedTagQueries.swift:106-134` reads **lanes only** (`SELECT id, name, lanes FROM reading WHERE deleted_at IS NULL AND kind = 'gathering' AND lanes IS NOT NULL`, :111-113; counts ids under a `not` too, :77,124); words `TagManagerCopy.laneLines` `TagManagerCopy.swift:150-167`; loaded once when the sheet opens `AppSettingsView.swift:1186`. It does **not** look at `query_spec`, `auto_tag_ids` or `grouping_tag_id`, nor at books' (kept-as-dead) lanes.
- Contrast: the wing-contents move preview DOES count rule/lane/outflow/grouping naming as carrying a tag (`Operations+WingBookMove.swift:466-482`).
- MCP `remove_tag`'s `tag_unused_in_reach` uses the same brain at `.reach` (`MCPWriteTools+RemoveTag.swift:105-114`) — also blind to rules.

---

## E. MCP (the AI door)

Tools name tags to a client **by PATH only** (`MCPBookRules.swift:11-12` "the store holds ids; the wire never does"); some answers also carry a `tag_id`. Every write that takes a path resolves it among LIVE tags of the wing; a path whose only row is dead is "missing" → **minted fresh** (adopt-or-mint, `adoptPath` `Operations+WingMove.swift:298-326`) by the writing tools, or **refused as not worn / not found** by the removing tools. No tool accepts a tag id as input. Rule/lane terms read back as `{"tag": null}` for a dead term; writing `null` back refuses (`decodeRule` `MCPBookRules.swift:137-141`: `"\(path).tag must be a tag's path, e.g. \"percy/pt-en\"."`), so a client cannot round-trip a rule or lane set holding a dead term.

| Tool | Handler (parse → perform → op) | Dead id / gone path |
|---|---|---|
| `apply_tag` | `Sources/VariorumMCP/MCPWriteTools.swift:441-442,756-769` → `Operations.applyTagPath` `Operations+MCPWrites.swift:824-853` | path resolved by `adoptPath` (:831) — a deleted path is MINTED as a new tag (new id), applied through `insertPostTag` (intake hears it; rules naming the old id do not) |
| `remove_tag` | `MCPWriteTools+RemoveTag.swift:28-60` → `removeTagForClient` `Operations+MCPWrites.swift:883-904` | live path only (:893-896); gone → `tagNotApplied` → "That note doesn't wear the tag “x” — read_note's header lists the tags it wears." (`MCPWriteTools+RemoveTag.swift:19-20,50-51`). Answers `still_in_books` + `tag_unused_in_reach` (:53-55) |
| `replace_tag` | `MCPWriteTools.swift:479` → `MCPWriteTools+TagReplace.swift:38,59-90` (source path resolved `deleted_at IS NULL`, :65) → `replaceTagForClient` `Operations+MCPTagReplace.swift:49-100` (`liveTag(db, fromTagID)` :56; `with` via `adoptPath` :64 — mints) | source gone → refused "doesn't wear"; target gone → minted. Never deletes the source tag |
| `rename_tag` | `MCPWriteTools.swift:468` → `MCPWriteTools+TagRename.swift:31,63` → `renameTagForClient` `Operations+MCPTagRename.swift:75-90` | live path only; gone → `MCPTagPathMissing` (:85) |
| `set_book_rule` (rule, outflow, dial) | `MCPWriteTools+Carriage.swift:71,116` → `setBookRule` `Operations+MCPCarriage.swift:304-370`; paths → `resolveTagPath` `:403-410` (adoptPath) | gone path minted ("a missing tag is created in the book's wing", `MCPToolCatalog.swift:2674`); the rule write then goes through `writeReadingQuerySpec(…, sweepOccasion: .catchUp)` (:348) so it BELLS; outflow via `writeReadingOutflow` (:330, ids now live). Undo restores columns by CAS `restoreCollectingColumns` :498-535 — "a minted tag stays as vocabulary" (:302) |
| `create_gathering` | `MCPWriteTools.swift:448` → `MCPWriteTools+CreateGathering.swift:46,61` → `createGatheringForClient` `Operations+MCPCarriage.swift:447-477` (`rule.mappingTags { try resolveTagPath(…) }` :457; lanes :462) | gone paths minted (`MCPToolCatalog.swift:1003` "A missing tag is created in the wing") |
| `set_gathering_lanes` | `MCPWriteTools.swift:464` → `MCPWriteTools+Lanes.swift:92,97` → `setGatheringLanesForClient` `Operations+MCPLanes.swift:66-90` (`resolveLaneTagPaths` :98-104) | gone paths minted (`MCPToolCatalog.swift:2468`) |
| `move_note_to_lane` | `MCPWriteTools+Lanes.swift:122,160` → `moveNoteToLaneForClient` `Operations+MCPLanes.swift:146-160` (`allow_removing` paths resolved live, :158) → `moveNoteToLaneRows` | dead destination tag → the planner's "needs #x, which no longer exists." (B.4) |
| `create_note` (`tags`, `book_id` / gathering place) | parse `MCPWriteTools.swift:419-438` (`birthTags` :535) → `Operations.createNote` `Operations+MCPWrites.swift:528` (destination switch :655-697, tags :702-754); header tags `applyDocumentTags` `Operations+DocumentImport.swift:361-375` (adoptPath :369); book outflow via `addPostToReading` → `applyAutoTag` (dead skipped); gathering plan via `gatheringWireMintOutcome` (dead positive term refuses) | birth-tag paths minted; dead outflow id silently skipped |
| `import_document` | `MCPWriteTools.swift:439` → document import, `{#a/b}` tokens via `adoptPath` (`Operations+DocumentImport.swift:369`) | minted |
| `add_note_to_book` | `MCPWriteTools.swift:450` → `addNoteToBookForClient` `Operations+MCPWrites.swift:1047-1080` | outflow dead id skipped (`applyAutoTag`); answer lists live applications only |
| `duplicate_note` (with tags) | `MCPWriteTools.swift:456` → `Operations+MCPDuplicate.swift` (outflow read :110) | copies the source's LIVE applications; NOT DETERMINED beyond that |
| `duplicate_book` | `MCPToolCatalog+DuplicateBook.swift:13` → `Operations+MCPDuplicateBook.swift:50` → `writeDuplicateReading` | rule/outflow/lanes/grouping copied verbatim, dead ids ride (B.9) |
| `move_book_to_wing`, `move_note_to_wing`, `copy_note_to_wing` | `MCPWriteTools+LibraryEdits.swift:203`, `MCPWriteTools+Edit.swift:216`, `MCPWriteTools.swift:458` → B.11 | dead ids stay dead; live ones adopt by path |
| `list_books` | `Sources/VariorumMCP/MCPReadTools.swift:378` → `MCPBookFacts.facts` / `.lanes` `MCPBookRules.swift:15-91` | rule term `{"tag": null}`; outflow dead id omitted; lane `heading` "(deleted tag)" |
| `list_notes` (`tag`) | `MCPReadTools.swift:693,717-719` → `Queries.notesWearingTag` `TagUsageQueries.swift:133-150` | gone path lists none |
| `read_note` | `Sources/VariorumMCP/MCPReadTools.swift:86` (`readNote`; catalog `MCPToolCatalog.swift:375`) — header tags | live applications only (dead tag's applications are tombstoned by the cascade) — NOT DETERMINED line-exact |
| `search` (`#path`) | `MCPReadTools.swift:1273` (catalog `MCPToolCatalog.swift:455`) → `SearchQueryParser.swift:73` → B.13 | matches nothing |
| `list_my_activity` | `MCPReadTools.swift:1242` (catalog `MCPToolCatalog.swift:507`) | NOT DETERMINED whether activity rows keep a tag path string |

Grant reach derived from tags: a **gathering** grant (`MCPGrantRule.ScopeKind.gathering`, `MCPGrantRule.swift:55-60`) reaches `gatheringMembership` at read time (`MCPGrantQueries.swift:584-618`). A dead positive term removes reach; **a dead term under `not` adds reach** (B.1, B.10). No grant row stores a tag.

---

## F. The phone (`App/Variorum/VariorumMobile/`)

- **Delete door:** tag manager row "Delete…" `Features/Shell/MobileTagManager.swift:436-437` → alert `:382-401` (`"Delete Tag?"`, `"Delete"`, message `MobileTagsModel.deleteConsequence` :140-142 → shared `TagDeletion.consequence` `App/Variorum/Shared/TagDeletionCopy.swift:46-59`) → `MobileTagsModel.delete` `:263-267` (`await run { ops in try ops.deleteTag(id) }`). Same op, same subtree, same single undo entry. Words mention notes only.
- **Unused sweep:** NOT FOUND on the phone.
- **Undo:** the shared session stack — the phone's structural-undo door `Features/Write/MobileNoteActions.swift:362` (`title: StructuralUndoCopy.undoDoorTitle(label)`); the confirm promises "You can undo this with Undo Delete Tag." NOT DETERMINED whether that door is reachable without opening a note (`TagDeletionCopy.swift:22-23` says "the note ⋯ sheet's undo on the phone").
- **Faces that show rules / lanes / outflow:**
  - Bookcase & book details tag chips: `Queries.ruleTagPaths` (dead terms silently omitted) via `Features/Shell/MobileShelfViewModel.swift:103`, `MobileBookDetails.swift:143-149`, `MobileShelfFaces.swift:44-52,84-85`, `Shared/ShelfOrder.swift:55-60`. A gathering whose only rule tag died shows NO tag at all.
  - Lanes: the phone has no lane UI (grep "lane" in `VariorumMobile/` non-test files → no file), but the book view groups entries by `sectionPath` (`Features/Shell/MobileBookViewModel.swift:215-218`), which for a laned gathering carries the lane name (`ReadingAssembly.swift:529`) — so a lane named by a dead tag would read "(deleted tag)" if a note filed under it (only possible via a `not <dead>` lane).
  - Outflow / rule editor / arrivals provenance: NOT FOUND on the phone (no `outflow`, `autoTag`, `RuleGrammar`, `provenance` reader in `VariorumMobile/` beyond the perf fixture).
  - Collect into a gathering: `Features/Write/MobileMembership.swift:220-240` → `collectPostIntoSmartReading`; a dead rule tag speaks `"“Book” can't take this note: its filter needs the tag #x, which doesn't exist right now — recreate it (Settings → Tags) first"` (:233-234 + `Operations+SmartCollect.swift:141-145`) — Mac-shaped advice, and re-creating does not revive the term (B.7).
- **Rule authoring on the phone:** create-book builds a v1 PATH draft `Features/Shell/MobileCreateBook.swift:147-150,206-212` (`Queries.SmartQuerySpec(tags: paths)` / `(tagsAll: paths)`) → `normalizedRuleSpec` (B.9: live first, else a DEAD same-path tag, else `""`). Picks come from the live list (`:335-340`).
- **Phone-only stores of a tag id/path:** none persisted (A.7: `MobileLook` keys are look prefs). In memory: `MobileCreateBook.selectedTagPaths` (:50), `MobileBookDetails.tagPaths` (:52). Note tags sheet applies by typed path, adopt-or-mint (`Features/Write/MobileNoteTags.swift:13-16,140-146`). Dev-only seeders mint rules by id (`Features/Perf/MobilePerfFixtureSeeder.swift:504`, `Features/Tutorial/MobileTutorialSeeder.swift:110-113`).

---

## G. Sync (`Sources/VariorumCore/Sync/`)

- **Tag cascade trigger** `Sources/VariorumCore/Persistence/Triggers.swift:89-101` (`cascade_tag_tombstone`): on `deleted_at` NULL→value, `UPDATE post_tag SET deleted_at = NEW.deleted_at WHERE tag_id = NEW.id AND deleted_at IS NULL` and the same for `block_tag` — the tag's EXACT stamp, live rows only. Not recursive (subtree is the ops loop, `Triggers.swift:27-28`). Triggers fire in apply mode too; only outbox capture is muted (`Triggers.swift:104-108,135-147`). Never redefined by a later migration (grep).
- **`tag.path` duplicate repair** `Sources/VariorumCore/Sync/Repairs.swift:603-668`, dispatched per applied `tag` row `:111-112`:
  - collision key `(wing_id, path)` among LIVE rows (:615-623);
  - **keeper = lexically smaller id** (:627 `row.rowID < rivalID ? (row.rowID, rivalID) : (rivalID, row.rowID)`);
  - re-points the duplicate's LIVE `post_tag`/`block_tag` rows to the keeper, or tombstones one where the keeper is already applied (:629-655), each enqueued explicitly;
  - tombstones the duplicate (:656-665).
  - **Does not touch `tag.parent_id`** of the loser's live children (grep `parent_id` in `Sync/` → only `SyncSchema.swift:108`): a child left under a folded loser keeps `parent_id` → the dead loser (its `path` is still right). Observation from code only: `revertTagDeletion` rebuilds a revived tag's path from `parent_id` and skips it when that parent is not live (`Operations+Tag.swift:308-310`), so such a child could not be revived by Undo Delete Tag.
  - A loser's colour is lost with its row (`SyncSchema.swift:116-117` comment).
- **`repointApplicationUnderDeadDuplicateTag`** `Repairs.swift:370-425`, called `:158-175` before the orphan check: a live application arriving under a DEAD tag while a LIVE tag holds the same `(wing, path)` is re-pointed to it (or tombstoned as a duplicate). Its doc (:382-388): "a deliberate tombstone-then-recreate now also catches a stale offline application onto the recreation" — i.e. after she deletes `#x` and re-makes `#x`, an offline device's late application of the OLD `#x` lands on the NEW `#x` — while every rule/lane/outflow naming the old id stays dead.
- **Orphan repair** direction 2 `Repairs.swift:176-185` + `deadParentStamp` `:490-523` — `post_tag` parents `[("tag_id", "tag"), ("post_id", "container")]` (:496), `block_tag` (:497): a live application arriving under a locally-dead tag (no live same-path keeper) takes the tag's `deleted_at`. Direction 1 (detection) `:186-199`, victims enqueued post-batch by `enqueueSuppressedCascadeVictims` `:1246-1316`, `case "tag"` `:1307-1309`.
- **Does any sync repair touch `query_spec`, `lanes`, `auto_tag_ids`, `grouping_tag_id` when a tag is tombstoned or folded?** Only ONE, and only `query_spec`: the seeded-furniture fold's `repointKeeperRule` `SeededFurnitureDedupe.swift:387-421` (B.12) — single-tag seed rule, ≥ 2 seed-own copies, keeper only. Every other mention in `Sync/` READS these columns as engagement signals: `SeededFurnitureDedupe.swift:226-229,357-366,545-573`; `SampleLibraryDedupe.swift:515-535`. `BookWingMend.swift` / `JournalWingMend.swift` relocate notes (applications) via `relocateNote` but never call `adoptReadingTags` (grep). Rule/lane/outflow/grouping columns otherwise converge by plain server-wins CAS (no repair class; AppSpec §11).
- **Purge road:** `tag` is NOT a purgeable kind — `Operations+Purge.swift:20-22` (`"container", "reading", "block", "variant", "commit_point", "block_comment"`); `PurgeFamily.deleteOrder` `Sources/VariorumCore/Sync/PurgeFamily.swift:33-37` has `post_tag`, `block_tag` but no `tag`; janitor `PurgeJanitor.swift:668-675`. Applications are physically removed only as family members of a purged note (`PurgeFamily.swift:103-104`) or block (`:169-170`). **Tag tombstones are kept forever**, so a dead term's path stays readable (the refusals' "#path" relies on it — `GatheringMintQueries.swift:218-220`), unless the row never arrived on this device.
- Classification: `tag` `SyncSchema.swift:105-118` (`parent_id`, `wing_id`, `deleted_at` plain); `reading` `query_spec` and `lanes` ENCRYPTED, `auto_tag_ids`, `grouping_tag_id`, `auto_tag_id` PLAIN (`SyncSchema.swift:160-199`).

---

## H. Tests that PIN today's dead-tag behaviour

Core = `Tests/VariorumCoreTests/`, App = `App/Variorum/VariorumTests/`, Phone = `App/Variorum/VariorumMobileTests/`, MCP = `Tests/VariorumMCPTests/`.

**A dead term matches nothing**
- Core `GatheringLanesTests.swift:86` `aDeadOrMissingTermMatchesNothingAndItsNotHolds` — pure evaluator: dead, missing and `""` terms false; **`.not(.tag(dead))` TRUE** (`#expect(GatheringLanes.matches(.not(.tag("a")), note: note))`).
- Core `TagPathFoldTermsTests.swift:19` `termsNamingTheRetiredDuplicateReachNothingAfterTheFold` — after a `tag.path` fold, a gathering rule, a lane rule and a book outflow naming the retired id reach nothing (gathering empty, lane files nothing, minted note wears no outflow).
- Core `RuleOutflowTests.swift:50` `noRuleStarOnlyAndTheDeadTermAnswerEmpty` — `""` never nominates an outflow.
- Core `CatalogDetailWordsTests.swift:44` `onlyTagAndStarTermsHearAnAct` — `hearsApplyingActs(RuleTerm.tag(""))` is false ("a dead term hears nothing"); pins only the `""` term, NOT a tombstoned id.
- Core `TagTimelineQueryTests.swift:61` `tagPathsReadsOnlyTheNamedTagsAndSkipsTheDead`; `:147` `subtreeOfMissingOrDeadRootIsEmpty`; `:186` `everythingTaggedFiltersDeadTargetsAndApplications`.
- Core `SearchTagListingTests.swift:97` `tombstonesNeverList` (typed `#path` of a deleted tag lists nothing); `SearchTagOfferTests.swift:64` `theReadOffersOnlyTheWingsLiveTags`; `TagWearersListingTests.swift:110,171`; `PoolTrayQueryTests.swift:41` `poolListingIgnoresTombstonedTagsAndApplications`.
- Core `NotePlacingTagsTests.swift:282` `theRulesTagsAreReadLiveByID`; `:260` `theCardsReadEachNotesOwnLiveTagsAsRows`.

**NOT over a dead tag**
- Only the pure evaluator pin above (`GatheringLanesTests.swift:86`, last expectation). Core `BookWingMoveTests.swift:186` `theRuleOutflowAndGroupingAdoptByPathAndAGatheringShowsTheDestination` builds `.not(.tag(gone.id))` with `gone` deleted and pins that the dead id rides the move unchanged. NOT FOUND: a SQL-level (assembly / intake sweep / MCP gathering-grant reach) pin that `NOT <dead>` matches everything.

**"(deleted tag)" and other display fallbacks**
- Core `GatheringLanesTests.swift:48` `aLaneIsCalledItsNameElseItsTagElseItsFirstAskedTagElseItsNumber` (:56 "(deleted tag)").
- App `RuleEditorTests.swift:123` `itDrawsEveryShapeWithItsDoorsAndTheLegacyTermReadOnly` (:151 `RuleEditorCopy.deadTag`).
- App `OutflowChooserTests.swift:135` `aDeadTagReadsAsDeletedAndDropsOnTheNextSave`; `:108` `theChooserDrawsTheSetAndASaveRoundTripsOrderAndRemoval` (:133).
- App `BookStateDoorsTests.swift:394` `theRuleIsReadAloudAsASentence` (:403); `VX1134TagNameInkTests.swift:256` `theRuleReadAloudMarksItsLiveTerms` (:262-270).
- App `BookArrivalsReviewTests.swift:157` — `Copy.why(arrival(…, kind: .tagged)) == "Tagged"` ("a dead tag falls back to the kind word"); Core `ArrivalQueriesTests.swift:269` `everyListedRowSaysWhyItWaits` (:295-298 — after `deleteTag`, kind kept, `tagPath == nil`).
- Refusals naming the dead path: Core `GatheringMintTests.swift:227` `theUnsatisfiableClassBlocks` (`.deadTag(path:)`), `:574` `aDeadTagRefusesByName` (`newPostInGathering` refusal contains "#ghost"), `:316` `herShorterHoversLandVerbatim`, `:330` `everyReasonIsATerseSentenceInHerRegister`; `GatheringLaneMoveTests.swift:195` `theRefusalsSayTheirOwnThing` (:210); `SmartCollectAndOutlineTests.swift:145` `missingFilterTagRefusesByName` (asserts only `reason.contains("ghost/tag")` — the "recreate it (Settings → Tags) first" clause is NOT pinned anywhere: grep "recreate it" in tests → none); `GatheringTagsSatisfyTests.swift:73` (:84); `DanglingWingLaneTests.swift:101` `aLaneOnAnotherLiveWingsTagStaysUnmeetable` (:115).
- App `BindDoorTests.swift:250` `theSpawnPrefillsEveryPositiveTagAndDropsADeadOne`; `SpawnAndBindLimbTests.swift:81` `theSpawnOfferPrefillsThePositiveLiveTags`.

**Outflow with a dead tag**
- Core `Phase13icOutflowTests.swift:176` `everyOutflowTagRidesAMintAndAHandAddAndADeadOneIsSkipped`.
- Core `IntakeOperationsTests.swift:768` `noOutflowWithoutALiveAutoTagAndClearingItNeverUntags` (:780-783 — "a dangling outflow: silent").
- Core `RuleEditingTests.swift:247` `theOffersCountIsExactlyWhatTagAllMembersTags` (:279-283 — `membersMissingTag` for a dead tag is 0).
- Core `ReadingFilterTests.swift:161` `aRulelessBooksAutoTagIsTheAssociationElseTheFilterAlone` (:177 deletes the outflow tag → filter alone).
- App `OutflowChooserTests.swift:135` (above).
- NOT FOUND: a pin of `tagAllMembers(_, tagID: nil)` REFUSING (`tagNotFound`) when the stored outflow holds a dead id, or of `setReadingOutflow` refusing a dead id (grep `tagAllMembers` near dead/gone in tests → none).

**Grouping by a dead tag**
- Core `ReadingAssemblyQueryTests.swift:409` `danglingGroupingTagMeansUngrouped` (deleted grouping root → one entry, `sectionPath == nil`); `:427` `groupingIgnoresTombstonedApplicationsAndSections`; `TagFamilySectionsTests.swift:81` `theWornTagsAreTheLiveOnesTheNotesCarry`.
- NOT FOUND: a pin of the Index's remembered `"tag:<id>"` choice falling back to `.shipped` for a dead family (`BookIndexGrouping.swift:151-154`).

**Undo of tag delete**
- Core `TagDeleteUndoTests.swift`: `:81` `undoRevivesTheSubtreeAndItsApplications`, `:121` `redoReturnsToTheExactPostDeleteRows`, `:149` `undoingALeafDeleteTouchesOnlyTheLeaf`, `:167` `anUndoFindingTheTagsBackIsQuietAndRetires`, `:184` `aRedoFindingTheTagsGoneIsQuietAndRetires`, `:205` `aLiveTagHoldingThePathRefusesAndKeepsTheEntry`, `:229` `anApplicationRevivesOnlyOntoALiveNote`, `:261` `aTagRevivedUnderARenamedParentTakesTheParentsNewPath`, `:294` `aRevivedChainRebuildsEveryPathParentsFirst`, `:321` `theCollisionCheckReadsTheRebuiltPath`, `:367` `theApplicationRevivalsSeekTheirTargetsAndNeverScanACorpusTable`, `:389` `aChildMadeSinceTheUndoRidesTheRedoAndComesBackWithTheNextUndo`.
- Core `UnusedTagsTests.swift:245` `oneActOneStampOneEntryThatUndoesAndRedoesWhole`; `:295` `theActTakesOnlyWhatTheSheetShowedThatIsStillUnused`; `:321` `nothingLeftWritesNothing`; listing `:58` `whatIsWornOrRevivableNeverLists`, `:108` `theSubtreeDecides`, `:138` `eachWingListsItsOwn`, `:162` `theRegionHoldsEverythingTheReadTouchesAndNoKeystroke` (pins the region set — no `reading`).
- App `TagAndFolderTests.swift:79` `theDeleteDoorIsUndoableThroughTheSessionsStack` ("Undo Delete Tag"); `:126` `theUndoDoorSaysTheCollidingTagAndTheRoadNeverTheRawCase`; `:44` `tagCRUDThroughTheUIPathEmitsExactlyThePhase2Ops`.
- Phone `MobileTagsTests.swift:126` `deleteWithSubtreeNamesTheConsequenceAndLandsExactly`.
- Core `LockPlacementDeletionTests.swift:428` `restoreBlockLeavesTagApplicationsOfDeadTagsDead`; `ContainerOperationsTests.swift:156` `restoreContainerSkipsPointersWhoseParentsDiedMeanwhile`.
- Core `TagReferenceOperationsTests.swift:94` `deleteTagTombstonesSubtreeAndApplications`; `TagWingScopeTests.swift:60` `deletingHomesTagTombstonesOnlyHomesSubtree`.

**The fold (sync)**
- Core `TagPathFoldTermsTests.swift:19` (above — terms stay dead).
- Core `SeededFurnitureDedupeTests.swift:284` `theKeeperRuleRepointsAndTheDesignationFollows` (the one rule re-point; :290-307); `:846` `aRuleNamingANeverArrivedTagDefersThenFolds`.
- Core `TagPathDrainConvergenceTests.swift:53` `aStrandedApplicationReachesTheKeeperWhenTheRetirementArrivesThroughTheFeed`; `TagPathFoldSoakTests.swift:75` `randomWeavesLoseNoTagNoWearingAndNoColour` (deletes inside the weave, :439); `SyncConvergenceTests.swift:293` (random, :459); `InvariantSweepTests.swift:19` (random, :314).
- Lane-mint random sweep with deletes: Core `LaneMintSweepTests.swift:40` (:78).

**Re-making a tag under a deleted name**
- Core `TagReferenceOperationsTests.swift:26` `duplicateLivePathRefusedButTombstonedPathIsReusable` — re-made `ideas` gets a NEW id (`recreated.id != tag.id`).
- Core `TagPathDrainConvergenceTests.swift:109` `aDeleteThenRecreateInOnePushLeavesTheRecreationLiveAndWornEverywhere` (both id orders); `:152` `aRejectedDeleteHoldsTheRecreationBehindIt`.
- Core `TagDeleteUndoTests.swift:205` (a live re-made path blocks the undo with `duplicateTagPath`).
- NOT FOUND: a pin that a rule / lane / outflow / grouping / Index-memory naming the OLD id stays dead after the path is re-made (the Quicknotes and "recreate it (Settings → Tags)" consequences in B.7/B.9 are unpinned).

**Wing moves**
- Core `BookWingMoveTests.swift:186` (dead term rides); `LaneCarriedContractsTests.swift:44` `aMovedGatheringsLaneRulesAdoptTheDestinationsTagsByPath`, `:79` `theBulkPreviewCountsALanesTagsAsCarried`; App `WingSwitcherTests.swift:84` `deleteNamesWhatRemainsThenAnEmptyWingGoesAndHomeReturns`.

**Sweep lane lines**
- Core `LaneTagUsesTests.swift:22` `everyLiveGatheringsTagNamingLanesInLaneOrder`, `:72` `eachWingReadsItsOwnAndABookNever`; App `VX1157UnusedTagLanesTests.swift:57,77,93,127`.

**MCP**
- NOT FOUND: an MCP test reading a dead rule term as `{"tag": null}` or a dead outflow id omitted (grep `deleteTag(` in `Tests/VariorumMCPTests` → none). `MCPReplaceTagServerTests.swift:178` (`with_tag_id` NSNull) is a refusal shape, not a dead tag.

---

## NOT FOUND / NOT DETERMINED

1. NOT DETERMINED: whether MCP activity-log rows (`list_my_activity`, `MCPReadTools.swift:1242`) store a tag PATH string that would outlive the tag.
2. NOT DETERMINED: the phone tutorial seeder's tag minting in detail (`MobileTutorialSeeder.swift:110-113`).
3. NOT DETERMINED: whether the phone's structural-undo door (`MobileNoteActions.swift:362`) is reachable from the tag manager without opening a note.
4. NOT DETERMINED (line-exact): `read_note`'s header tag read (`MCPReadTools.swift:86` onward) and `duplicate_note`'s with-tags copy (`Operations+MCPDuplicate.swift`) — both are expected to read live applications only; not traced.
5. NOT FOUND: any app door that WRITES `reading.grouping_tag_id` (only `createReading(groupingTagId:)`, duplicate, wing moves and MCP undo/redo write it).
6. NOT FOUND: an unused-tag sweep on the phone.
7. NOT FOUND: any MCP tool that deletes a tag.
8. NOT FOUND: any sync repair touching `lanes`, `auto_tag_ids`, `grouping_tag_id`; the only `query_spec` repair is the seeded-furniture keeper re-point (G).
9. NOT FOUND: any code that re-points `tag.parent_id` after a fold.
10. NOT FOUND: a persisted Library facet/filter, Snippets filter, Canvas filter, search history, recent-tags or most-used-tags store (A.7).
11. NOT FOUND (tests): SQL-level `NOT <dead>` pins; `tagAllMembers(nil)` refusing on a dead stored outflow id; `setReadingOutflow` refusing a dead id; `hearsApplyingActs` on a tombstoned (non-`""`) id; the bind persisting a chapter named "(deleted tag)"; the Index's remembered dead family falling back; any MCP dead-tag answer; the "recreate it (Settings → Tags)" clause; the Quicknotes gathering after `#quicknote` is deleted and re-minted.
