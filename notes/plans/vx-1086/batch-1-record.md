# VX-1086 — BATCH 1 record: the four fixes (VX-1021 · VX-1133 · VX-1188 · VX-1222)

**NOT DONE (first line, kept current):** the three HOSTED pins are written and compile (`build-for-testing` succeeded) but are OWED to the orchestrator's stage window, unrun (the list in §9). The neighbouring note-row read after a move made outside this window, and the wire's `set_book_shelf` redo, are tickets owed at the closeout (the plan's §9, "AT THE QUIET SEAM"), not this batch's. Everything else in the brief is done and verified.

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by `notes/plans/vx-1086-execution-plan.md` §2, §3, §6, §7 and §9 BATCH 1. Worktree `~/dev/variorum-vx-1086`, branch `vx-1086-wings`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon; the plan's §2, §3, §6, §7, §9 BATCH 1; `notes/OperationContracts.md` in full; `notes/MCPSpec.md` in full; SurfaceContracts — The app's Open list and Starred bullet, and The Bookcase and books' wing-switcher line; `notes/SessionResiliencyProtocol.md`.

## LIVE STATUS

| # | Piece | Status |
|---|---|---|
| 0 | This record | DONE (this commit) |
| 1 | VX-1021 — a dangling-wing book on no Bookcase: trace, pin red-on-old, fix, pin green | DONE (this commit) — FIXED, pin `DanglingWingBookcaseTests` |
| 2 | VX-1133 — a dangling-wing book's bulk tagging and outflow: trace, pins red-on-old, fix, pins green | DONE (this commit) — FIXED, pin `DanglingWingBulkTaggingTests` |
| 3 | The dangling-wing class sweep table | TABLE DONE (`6c53a3ceb`); ADJUDICATED (the plan's §9, `abcc1ec42`): TAKE C1–C7, C9 (the name guard), O1 (`ruleMatchSQL`'s wing predicate and its bound argument only), O2 (`livingBooks`); C8 NOT built (P-1086-B1-1) but owes one visibility pin; the write-side stamps not taken |
| 3a | C8 — the visibility pin (P-1086-B1-1) | PIN WRITTEN, GREEN on the current tree (`DanglingWingShelfVisibilityTests`) — as the ruling requires |
| 3b | C1 · C2 — the shelf doors (`writeReadingShelf`, `shelfMates`; with C1, its wire read-back `Queries.resolvedShelf`, ACCEPTED at the quiet seam) | FIXED — `DanglingWingShelfDoorsTests`, reverts red (§8) |
| 3c | C3 — `filterAssociation` | FIXED — `DanglingWingFilterAssociationTests` |
| 3d | C4 · C5 — the copies' tags (`liveTagIDs(of:inWing:)`, `copyLiveTags`) | FIXED — `DanglingWingCopyTagsTests` |
| 3e | C6 · C7 — the starred gathering's seed, the tour's landmarks | FIXED — `DanglingWingSeedLookupTests` |
| 3f | C9 — the book name guard reads its wing as the effective wing | FIXED — `DanglingWingNameGuardTests` |
| 3g | O1 · O2 — the rule read's wing predicate, the living books by the note's effective wing | FIXED — `DanglingWingRuleReadTests`; `ruleMatchSQL`'s signature UNCHANGED (two lines) |
| 4 | VX-1188 — the Timeline's three non-library views list every wing | FIXED — core pin `TimelineWingScopeTests` (revert red, §8); benchmark green with numbers (§8); hosted pin `TimelineWingScopeHostedTests` OWED |
| 5 | VX-1222 — the Open list keeps a renamed wing's old name | FIXED — the draw reads the tracked model; compiles (`build-for-testing`); hosted pin `OpenListWingRenameTests` OWED; the neighbouring note-row read RETURNED and ruled a ticket |
| 6 | Close: `swift build`, touched suites, the core package whole, `build-for-testing` (Mac), the phone scheme if a shared file changed | DONE — §8 and §9 (core whole green; Mac `build-for-testing` SUCCEEDED; phone `build` SUCCEEDED) |

**THE QUEUE (held under QUIET; run in this order at QUIET OFF):**
1. `swift build --build-tests` — fix any compile error the WIP commits carry.
2. The new core suites: `DanglingWingShelfVisibilityTests`, `DanglingWingShelfDoorsTests`, `DanglingWingFilterAssociationTests`, `DanglingWingCopyTagsTests`, `DanglingWingSeedLookupTests`, `DanglingWingNameGuardTests`, `DanglingWingRuleReadTests`, `TimelineWingScopeTests` — all green.
3. One behavioural revert per row, each announced here first, each pin seen red, each restored with `git restore` and checked by `git diff`: C1 (`writeReadingShelf`) · C1's read-back (`Queries.resolvedShelf`) · C2 · C3 · C4 · C5 · C6 · C7 · C9 · O1 · O2 · VX-1188's core scope.
4. The neighbour suites (§5's list) and `PerfBenchmarkTests.timelinePageIsFlatOrUnderBudgetInCorpusSize` (numbers recorded, VX-942).
5. The core package whole: `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test`, its result line quoted.
6. `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS'` from `App/Variorum/`, plus the phone scheme's build (the core package changed, and the phone compiles it).
7. Flip every open status here, then the pointer report. — ALL RUN (§8, §9).

## 1. VX-1021 — a book whose wing was deleted shows on no Bookcase — FIXED

**Mechanism (traced).** The Bookcase lists through `Queries.bookcaseReadings(db, wingID:)` (`Sources/VariorumCore/Queries/ShelfQueries.swift`), whose wing form read `WHERE wing_id = ?` — literal equality. A book whose `wing_id` names a dead wing row (another device deleted the wing while this one filled it) or an id no wing row carries (the book's row landed ahead of its wing's) matches neither Home's `''` nor any live wing's id, so no Bookcase lists it. The same literal predicate sat in the three held count statements (`bookcaseMemberCountsSQL` · `bookcaseSectionCountsSQL` · `bookcaseArrivalCountsSQL`, wing-scoped arms), in the aggregates' member-stamp statement (`wingMemberStampsSQL`) and in the archived-member counts (`wingArchivedCountsSQL`, `ArchivedMemberQueries.swift`), so even a listed book would have counted zero there. `Queries.wingScope` already stated the dangling rule; these statements never composed it.

**Fix.** One new fragment in the rule's SQL home, `Queries.boundWingScopeSQL(column:)` (`WingQueries.swift`): `wingScope`'s answer with the wing as ONE bound parameter `:wing`, so the shipped statements stay fixed text a pin can read and every caller still binds `[wingID]` positionally. The subquery it shares with `wingScope` and `effectiveWingSQL` is now one constant, `liveWingIDsSQL` (both outputs byte-identical). All six statements use it. The store-wide arm (`wingID: nil`) is untouched. `CROSS JOIN` keeps the reading table driving, so `BookcaseReadTests.theWingScopedStatementsDriveFromTheWingNeverTheStore` (EXPLAIN QUERY PLAN, bound `[""]`) passes unmodified, and the held statements still name no `container`.

**Pin.** `Tests/VariorumCoreTests/DanglingWingBookcaseTests.swift` (suite "VX-1021 — a dangling-wing book is on Home's Bookcase"): a Studio book with two members (one archived), one chapter and two arrivals; its wing made to dangle both ways (a tombstoned wing row · an absent id). Home's `bookshelf`, `bookcase` and `bookcaseAggregates` list it with the store-wide arm's counts (the oracle), its last edit from its shown member and its archived count; a live wing (Attic) does not list it, and its own book is unchanged; the store-wide arm's order is unchanged. **Red on old, verified on the pre-fix tree:** `aDeadWingsBookIsOnHomesBookcase` and `anAbsentWingsBookIsOnHomesBookcase` failed at "Home's Bookcase lists the dangling-wing book"; the premise and store-wide tests passed both sides. **Green after the fix**, with `BookcaseShelfTests`, `BookcaseReadTests`, `ArchivedMembersTests`, `BookArchiveTests`, `DailyJournalRulingsTests`, `UnionStarTests`, `MCPGatheringReachTests`, `MCPGrantPlacesTests` and every `DanglingWing*` suite: 120 tests in 23 suites passed.

**Phone-visible.** The phone's Bookcase and its Library's Books filter read the same query (`MobileShelfViewModel.start` → `Queries.bookshelf(db, wingID: wing)`), so a dangling-wing book now shows in the phone's Home too.

## 2. VX-1133 — a dangling-wing book's bulk tagging refuses and its outflow skips — FIXED

**Mechanism (traced).** A book whose wing is gone reads as Home's, so its outflow chooser offers Home's tags and `writeReadingOutflow` stores them (VX-364 already compares through `sameEffectiveWing`). Three places still compared the STORED wing ids (`Operations+Intake.swift`, `Queries/CollectingQueries.swift`):
- `tagAllMembers` guarded `tag.wingId == reading.wingId` — a Home tag's `''` against the book's dead Studio id — and threw `tagNotFound` on the first outflow tag; past that guard it would have tagged only members stored `c.wing_id = tag.wingId`, missing every member written in the gone wing.
- Its door is the rule editor's offer "Also tag the N current members now", shown only while N > 0. N is `membersMissingAnyOutflowTag`, which matched `c.wing_id = reading.wingId` and `t.wing_id = c.wing_id` literally: 0 for a dangling book, so the door never showed. `membersMissingTag`, its single-tag sibling (contracted to equal `tagAllMembers(tagID:)`), matched `c.wing_id = t.wing_id` and counted only the members stored in the tag's own literal wing.
- `applyAutoTag` (a mint inside and a hand-add) skipped an outflow tag unless `post.wingId == tag.wingId`. A note minted inside stores the book's dead wing id (`newPostInReading` passes `reading.wingId`), and a note written in the gone wing keeps it, so the Home outflow was skipped on both doors.

**Fix — one minimal hunk per function, nothing restructured** (the orchestrator's merge constraint, relayed from the stage coordinator for VX-1186's later survivor-resolve call: no guard reordered, the outflow id's fetch and skip untouched). `applyAutoTag`: the literal comparison becomes `try sameEffectiveWing(db, post.wingId, tag.wingId)`. `tagAllMembers`: the guard becomes `sameEffectiveWing(db, tag.wingId, reading.wingId)`; the note predicate becomes `Queries.effectiveWingSQL("c.wing_id") = ?`, bound to the tag's effective wing. The two offer counts read the same effective-wing projection on both sides, so the offer's N is still the act's own number.

**Pins.** `Tests/VariorumCoreTests/DanglingWingBulkTaggingTests.swift` (suite "VX-1133 — a dangling-wing book's bulk tagging and outflow"). The world: a Studio book whose wing row is tombstoned, holding a member written in Studio and a Home member added after, with a Home `essays` outflow.
- RED ON OLD, verified on the pre-fix tree:
  - `everyOutflowTagReachesEveryMember`: the offer's N was 0 (and 1 for the single-tag count); the act threw `tagNotFound`.
  - `aNamedHomeTagReachesEveryMember`: threw `tagNotFound`.
  - `anAbsentWingsBookTagsEveryMemberToo`: the same over an id no wing row carries.
  - `aNoteMintedInsideWearsTheOutflow`: the minted note did not wear `essays`.
  - `aNoteAddedByHandWearsTheOutflow`: the hand-added gone-wing note did not wear it.
  - `aLivingHomeBookHearsTheBulkTagging`: red on old only because the act refused.
- Held, green on both sides:
  - `aTagOfAnotherLiveWingStillRefuses`: `tagNotFound`, and the offer counts 0.
  - `anotherLiveWingsOutflowTagIsStillSkipped`: a raw outflow naming a Kitchen tag is never applied on a mint inside or a hand-add, while the Home tag lands.
  - `aWireClientsOutflowStillBellsAtAPrivateBook`: a hand-add heard as a wire client applies the outflow through the one road, and a Private Home book that would seat it bells instead (A-809-11).
- Green after the fix, with every suite touching the outflow and intake doors: `SearchTagAssociationTests`, `MCPDuplicateBookActsTests`, `IntakeOperationsTests`, every `DanglingWing*` suite, `OwnershipOperationsTests`, `Phase13icOutflowTests`, `BookWingMoveTests`, `OwnershipBookDoorsTests`, `MCPDuplicateFilingActsTests`, `MCPCreateNoteTagsActsTests`, `StarredNotesGatheringTests`, `TagPathFoldTermsTests`, `RuleEditingTests`, `WireIntakeNeverFencesTests`, `IntakeSoakTests`, `MCPBookWingMoveActsTests`, `FilterBarCoreTests`, `ReadingFilterTests`, plus `Collecting*`, `MCPAddNoteToBook*` and `MCPCreateNote*`. Result: "213 tests in 28 suites passed … with 6 known issues". The six are `TagPathFoldTermsTests`' own `withKnownIssue` marks (the tag fold's, VX-1186), not from this change.

**The wire (MCPSpec).** `add_note_to_book`, `create_note` with a book and `duplicate_note` with a book reach `applyAutoTag`. Nothing a client is answered changes except on a dangling-wing book, where the outflow now lands as on any Home book. The answers' `tag_ids` + `tags` list it, since they are read from what the note wears. The wire never calls `tagAllMembers`, which is her door alone.

**Seen while tracing, left for the sweep (§3).** A note tagged while it stores a gone wing's id is heard only by living books stored in that same literal wing: `intakeAfterTagging` and `intakeAfterStarring` read `livingBooks(db, wingID: post.wingId)`, a literal `wing_id = ?`. So the Home living book in `aLivingHomeBookHearsTheBulkTagging` hears the Home member and not the gone-wing member. The pin asserts only the Home member, so it does not pin that gap.

## 3. The dangling-wing class sweep (her ruling's word: "everywhere")

**Scope, as the brief draws it.** Every place under `Sources/VariorumCore/Queries/` and `Sources/VariorumCore/Operations/` that compares a READING's, a NOTE's or a SHELF's stored `wing_id` by literal equality, where a dangling id (a dead wing row, or an id no wing row carries) gives a different answer than Home's. Found by grepping every `wing_id` / `wingId` / `wingID` site in both directories (207 non-MCP lines), every `wingID:` argument fed a stored `.wingId`, and every Swift `==` on a wing. Tag-to-tag wing comparisons (the vocabulary: `Operations+Tag.swift`'s subtree and path checks, `UnusedTagQueries`, the tag lookups by path) are outside this class — a tag's own dangling rule is VX-892's (`Queries.liveTagIDs`) and the tag queries are VX-1186's. Sites under `App/` are outside the brief's directories; the ones met in passing are listed at the end.

**Verdicts.** FIXED (with its pin) · CANDIDATE (in fence and reachable — the orchestrator adjudicates; NOT fixed) · SAFE (mechanism stated) · OUT OF FENCE (what a dangling-wing book or note does there today; a ticket, never an edit).

### FIXED in this batch (the two ticketed doors)

| # | Instance | Door / reader | Verdict |
|---|---|---|---|
| F1 | `Queries.bookcaseReadings` wing arm (`ShelfQueries.swift`) | the Bookcase's listing (Mac `ShelfViewModel` via `Queries.bookcase`; the phone's `MobileShelfViewModel` via `bookshelf`) | FIXED — `DanglingWingBookcaseTests` (VX-1021) |
| F2 | `bookcaseMemberCountsSQL` / `bookcaseSectionCountsSQL` / `bookcaseArrivalCountsSQL` (wing arms) | the Bookcase row's "N notes", chapters, Arrivals count | FIXED — same pin |
| F3 | `wingMemberStampsSQL` | the Bookcase's "last edited" sort (`bookcaseAggregates`) | FIXED — same pin |
| F4 | `wingArchivedCountsSQL` (`ArchivedMemberQueries.swift`) | the Bookcase's archived-member count (`bookcaseAggregates`) | FIXED — same pin |
| F5 | `tagAllMembers` — the tag/book guard and the members' `c.wing_id = ?` (`Operations+Intake.swift`) | the rule editor's "Also tag the N current members now" | FIXED — `DanglingWingBulkTaggingTests` (VX-1133) |
| F6 | `membersMissingTag` / `membersMissingAnyOutflowTag` (`CollectingQueries.swift`) | that offer's N (the door shows only while N > 0) | FIXED — same pin |
| F7 | `applyAutoTag` — `post.wingId == tag.wingId` | the outflow on a mint inside (`newPostInReading`) and a hand-add (`addPostToReading`; the wire's `add_note_to_book`, `create_note` and `duplicate_note` with a book) | FIXED — same pin |

### CANDIDATES — ADJUDICATED (the plan's §9): C1–C7 FIXED, each with its pin (named in each row); C8 NOT built (PROVISIONAL P-1086-B1-1; its visibility pin `DanglingWingShelfVisibilityTests` is green); C9 (the book name guard) FIXED — `DanglingWingNameGuardTests`; the write-side stamps NOT taken

| # | Instance | Door / reader | What a dangling-wing book or note does today | The fix it would take |
|---|---|---|---|---|
| C1 — **FIXED** `DanglingWingShelfDoorsTests` (with the read-back `Queries.resolvedShelf`, ACCEPTED) | `writeReadingShelf` — `shelf.wingId == reading.wingId` (`Operations+Shelf.swift`) | her Bookcase drag onto a shelf, Move to Shelf; the wire's `set_book_shelf` | Now that F1 lists the book on Home's Bookcase, putting it on any Home shelf refuses `shelfNotFound`. **Wire-visible:** `set_book_shelf` would land instead of refusing. | `sameEffectiveWing(db, shelf.wingId, reading.wingId)` |
| C2 — **FIXED** `DanglingWingShelfDoorsTests` | `shelfMates` — live shelves and mates both by `reading.wingId` literally (`Operations+Shelf.swift`) | "my order": Send to Top / Send to Bottom / the drag before another book (`placeReading`) | The book's mates are only the books stored in the gone wing. Its order is computed among the wrong set, and a drop before a Home book refuses `placementAnchorNotOnShelf`. | Mates through `wingScope` over the reading's effective wing; shelves of the effective wing |
| C3 — **FIXED** `DanglingWingFilterAssociationTests` | `Queries.filterAssociation` — `tag.wingId == source.wingId` on the outflow (`Operations+ReadingFilter.swift`) | the book filter bar's "Save as gathering" (`saveFilterAsGathering`), and the face that says the association first | The book's Home outflow is dropped. The saved gathering gathers by the filter alone (wider than shown on the book), and the face says it has no association. | `sameEffectiveWing(db, tag.wingId, source.wingId)` |
| C4 — **FIXED** `DanglingWingCopyTagsTests` | `Operations.liveTagIDs(of:inWing:)` — `t.wing_id = ?` with the target's stored wing (`Operations+Versions.swift`) | Duplicate with Tags (`applyLiveTags`), Promote a saved version, and the wire's `duplicate_note` (its applied-tags list reads the same statement) | A note stored in a gone wing that wears Home tags (legal: `applyTag` compares effectively) duplicates WITHOUT them. **Wire-visible:** `duplicate_note`'s `tag_ids`/`tags` would list them. | `effectiveWingSQL("t.wing_id") = ?`, bound to the target's effective wing |
| C5 — **FIXED** `DanglingWingCopyTagsTests` | `copyLiveTags(wingID: source.wingId)` — `t.wing_id = ?` (`Operations+Ownership.swift`; the one caller is `ceremonyCopy`) | the forks: Own Its Notes… and Seal… (`forkInPlace`), Copy into an owned book (`copyPostIntoReading`), Duplicate Book with copies, the bind's copy-in | The same note's copy is born without its Home tags. | The same projection |
| C6 — **FIXED** `DanglingWingSeedLookupTests` | `starredGatheringRow` — `wing_id = ''` literal (`Operations+StarredGathering.swift`) | the silent seed `ensureStarredNotesGathering` | A "Starred notes" gathering whose wing is gone is not found, so the next seed occasion mints a second one in Home. Low reach (it must have been moved to a wing that another device then deleted). | `wingScope(column: "wing_id", wingID: "")` |
| C7 — **FIXED** `DanglingWingSeedLookupTests` | `tourLandmarks` — `wing_id = ?` for the seeded book and the readme (`TourQueries.swift`) | the tour's landmarks in the wing she stands in | A seeded book or readme whose wing is gone lists under Home but the tour does not find it. Low reach. | `wingScope` over the given wing |
| C8 — **NOT BUILT** (P-1086-B1-1); visibility pin `DanglingWingShelfVisibilityTests` green | `Queries.shelves(db, wingID:)` — `shelf WHERE wing_id = ?` (`ShelfQueries.swift`); with it `shelfPosition`, `ensureWelcomeShelf`'s role lookup, `Queries.resolvedShelf`'s `shelf.wingId == reading.wingId` | the Bookcase's shelf strip | **A design question more than a defect.** A LIVE shelf whose wing is gone exists only when another device made it while this one deleted the wing (`deleteWing` tombstones the wing's shelves). Today it is on no strip, and its books read as unshelved on Home's Bookcase. "Reads as Home's" would put a gone wing's shelf on Home's strip. `deleteWing`'s own design says a wing's shelves go with it. | `boundWingScopeSQL` in `shelves`, plus the effective wing in the three neighbours — or leave it SAFE as "a gone wing's furniture" |

**Write-side, noted for the adjudication — not comparisons, so not in the class.** Several roads stamp a fresh row with the source's STORED wing id, so a dangling id is copied into new rows:
- `newPostInReading` (the note minted inside a book);
- `writeDuplicateReading` (the duplicate book);
- `saveFilterAsGathering` (the saved gathering);
- the gathering collect door's mint (`Operations+SmartCollect.swift`);
- `copyPost`, `mintOutlinePost` and the bare ceremony copy (the copies).

Each new row reads as Home's wherever the rule is composed, so each is SAFE as read. But every remaining literal reader (O1 above all) misses these rows exactly as it misses the original. The alternative is re-home on write (stamp `''` where the source's wing is gone, as a Put back already does): a product choice, not taken here.

### SAFE (mechanism stated)

| Instance | Why it is safe |
|---|---|
| `Queries.wingScope`, `effectiveWingSQL`, `effectiveWingID`, `effectiveWing(ofPost:/ofReading:)`, `wingIsLive` (`WingQueries.swift`) | the rule's own homes |
| `Queries.wingContents` — `wingScope` with a live id | the wing delete's emptiness guard: a live wing's own stored rows, deliberately raw; Home's arm takes the dangling rows (Home is never deleted) |
| `deleteWing` — `UPDATE shelf … WHERE wing_id = ?` (`Operations+Wing.swift`) | the wing being deleted, by its own id — deliberately raw |
| `moveWingContents` and its helpers — `wing_id = ?` over the SOURCE (`Operations+WingBookMove.swift`: `wingMoveNoteIDs`, the tag and reading scans, `tag.wingId == sourceID`) | the source is a live ADDITIONAL wing (Move Everything is offered on additional wings only); its own stored rows are exactly what moves, and a dangling row is Home's, never that wing's |
| `moveReadingToWing` / `moveNoteToWing` / `copyNoteToWing` — `sameEffectiveWing` (`Operations+WingBookMove.swift`, `Operations+WingMove.swift`); `adoptReadingTags` — `sameEffectiveWing` | already effective |
| `restoreContainer` / `restoreReading` re-home, then `revivalWingScope` (`Operations+Container.swift`, `Operations+Reading.swift`); `membershipRevivalStaysInOneWing` | re-homed before the comparison; effective after |
| `requireSameWing` (`addPostToReading`), `applyTag`, `writeReadingOutflow`, the lineage fence (`lineageCrossesWing` over `LineageHome.wingID`), `versionPeerSplit` | already effective (VX-364, VX-892, F-U5-2) |
| `createReading` / `insertReading`, `createPost`, `importDocument` / `importBook`, `importText` — `tag.wingId == wingId`, `shelf.wingId == wingId` against the target wing | the target wing is checked live first (`requireLiveWing`), so a dead id cannot arrive |
| `writeShelfMove` — `other.wingId == shelf.wingId` | shelf against shelf, both stored by the strip they sit in (C8's question decides whether that strip is ever Home's) |
| `requireBookNameFree(inWing:)` | composes `wingScope`; the rename form passes `effectiveWing(ofReading:)` (the mint forms' callers are noted at the end) |
| `Queries.readings(db, wingID:)`, `archivedReadings`, `notePoolListingSQL`, `searchCatalog` / `catalogBooks` / `catalogBlocks` / `catalogPostsSQL`, `libraryPage` (`LibraryPaging.swift`), `UnusedTagQueries`' listing, the Trash's fences (`Trash.swift`), `notePickerNotes` (`:wing` with Home's dangling arm) | compose `wingScope` or state the Home arm with a wing the caller stands in |
| `Queries.starred(db, wingID:)` (`AppearanceQueries.swift`) | compares `wingIsLive ? stored : ""` — effective |
| `LineageTree` (`effectiveWingSQL("home.wing_id")`), `GatheringMintQueries.RuleTagFacts` and `LaneQueries` (`effectiveWingID`) | effective |
| `LineagePeers` — `peer.wing_id` projected raw into `LineagePeer.wingID` | no comparison; its one consumer (the wire's `list_note_lineage`) answers `mcpNoteFacts`' effective `wingID` |
| the daily Journal's wing (`Operations+Container.swift`, `wingIsLive ? … : ""`), the quick note's wing (`Queries.effectiveWing(ofPost:)`), `Operations+PlaintextExportImport` (a wing the export no longer has reads as Home) | effective |

### OUT OF FENCE (tickets, never edits here)

| # | Instance | What a dangling-wing book or note does there today |
|---|---|---|
| O1 — **FIXED** (taken on the tag fold's yes; two lines, signature unchanged) `DanglingWingRuleReadTests` | **`Queries.ruleMatchSQL` — `c.wing_id = ?` bound to the reading's STORED wing** (`ReadingAssembly.swift`), the one wing predicate of every rule match. Its readers: `gatheringMembership` → `assembleReading` (a gathering's page, the Book Panel, the Bookcase's gathering counts in `bookcaseAggregates`); a book's filter (`assembleReading`'s filter arm, `filteredIDs`); the Pool's gathering exclusion (`poolShownByGathering`); `readingsContaining` and `smartBookMembership` / `smartMembershipSQL`; `bookWordCounts`' smart arm; `postMatchesRule` → `matchesRule` (intake events, the gathering collect door, lane filing, the wire's gathering mint check at `Operations+MCPWrites.swift`); `intakeSweep` (backfill and catch-up); `GatheringMintQueries`. | A gathering or living book whose wing is gone assembles and collects ONLY the notes stored in that gone wing, never Home's. A Home gathering or book never assembles or collects a note stored in a gone wing — yet both list under Home. **Raised by F1:** a dangling GATHERING is now on Home's Bookcase, and its count there is that partial set. The rule's reads are VX-1186's (the plan's fence). The fix is mechanical (`wingScope` over the reading's effective wing). |
| O2 — **FIXED** `DanglingWingRuleReadTests` | `livingBooks(db, wingID: post.wingId)` — `wing_id = ?` (`Operations+Intake.swift`, behind `intakeAfterTagging` / `intakeAfterStarring`) | A note stored in a gone wing that is tagged or starred is heard only by living books stored in that same gone wing; Home's living books never hear it (seen in `aLivingHomeBookHearsTheBulkTagging`'s world). In-fence by file, but **inert alone**: a Home book that heard it would then fail the note through O1's literal predicate. Recommend one ticket with O1. |
| O3 | `appliedTag(_:fallsUnderAnyOf:)` — `applied.wing_id = root.wing_id` (`Operations+Intake.swift`) | the rule's tag subtree check — tag against tag (the coordinator names it for VX-1186's survivor call). Not this class. |
| O4 | `normalizedRuleSpec` — legacy v1 path resolution in `wing_id = reading.wingId` (`Operations+Reading.swift`) | A v1 DRAFT rule saved on a book whose wing is gone resolves its paths among the gone wing's tags only, so Home paths store as dead terms. Reached only by a v1 draft; a rule's tag read. |
| O5 — **HEALED by C9** in the guard's home (no edit in the MCP file) | `Operations+MCPDuplicateBook.swift` — `requireBookNameFree(inWing: source.wingId)` | the wire's `duplicate_book` of a dangling book checks the name only among the gone wing's literal books, so it can take a name a Home book already has (the op stays permissive). Her door's twin is App-side (listed below). |
| O6 | `Operations+MCPShelves.swift` (`replayReadingShelf`'s `reading.wingId == from.wingID` and its shelf probe; `deleteShelfForClient`'s count) · `Operations+MCPBookWingMove.swift` (`requireMemberReads`' `note.wingId == wing`) | exact-value compare-and-set of the act's own rows (an undo writes only while a row reads what the act left) — deliberately raw. Nothing differs for a dangling book. |
| O7 | `Queries/MCPGrantPlaces.swift` — `shelves(inWing:)` | the grant sheet's place labels read a dangling book's shelf as no shelf, consistent with the Bookcase (C8). |
| O8 | `Sources/VariorumMCP/` — `MCPWriteTools+Shelves` (`decideWing(shelf.wingId)`), the tag path lookups (`+TagReplace`, `+TagRename`; `Operations+MCPLanes`, `Operations+MCPTagRename`, `Operations+MCPWrites` over a wing already computed effectively) | A shelf of a gone wing is decided against that wing, so a Home grant never reaches it (C8's question); the tag lookups are already effective. The door's reach facts read `effectiveWingSQL` (VX-922). |

### Outside `Queries/` and `Operations/`, seen in passing (no verdict — the brief's scope)

- `App/Variorum/Variorum/Features/Readings/DuplicateBook.swift` — `assertBookNameIsFree(named, inWing: source.wingId)`: O5's twin at her door.
- `Features/Readings/BookRowActs.swift` — `assertBookNameIsFree(name, inWing: gathering.wingId)` and `Queries.tagIsLive(…, wingID: gathering.wingId)`; `Features/Shelf/ShelfViewModel.swift` — `tagIsLive(…, wingID: gathering.wingId)`: the stored id handed to a wing-scoped check. `tagIsLive` is `TagQueries.swift`, VX-1186's.
- `Features/BookView/BookIndexView.swift` — `wingID: reading.wingId`: VX-1232's fence.

## 4. The adjudicated sweep rows — red-on-old evidence (pre-fix tree, `abcc1ec42` + the pins, run before QUIET began)

`swift test --filter 'DanglingWingSweep|…|DanglingWingRuleRead'`: "Test run with 23 tests in 7 suites failed … with 22 issues". Per pin:
- RED, each for its row's reason:
  - C1: `herDoorPutsItOnAHomeShelf` and `theWiresActLandsReadsBackAndUndoes` both threw `.shelfNotFound`.
  - C2: `aDropBeforeAHomeBookLandsThere` threw `.placementAnchorNotOnShelf`; `sendToTopPutsItFirstAmongHomesBooks` left the order unchanged.
  - C3: `theOutflowIsTheAssociation` — the association was not the outflow, and the saved rule lacked `essays`.
  - C4: `duplicateWithTagsKeepsThem` and `aPromotedVersionWearsThem` did not wear `essays`; `theWiresDuplicateListsThem` answered `tagIDs` without it and its copy did not wear it.
  - C5: `theOwnForkKeepsThem` and `aCopyIntoABookKeepsThem` — the copy did not wear it.
  - C6: `theStarredGatheringIsFoundNotMintedTwice` — a second gathering was minted.
  - C7: `theToursLandmarksAreFoundInHome` — nil and false.
  - C9: `herGuardCountsHomesNames` — no throw; `theWiresDuplicateBookCountsHomesNames` — no throw, the duplicate landed.
  - O1: `aGoneWingsGatheringAssemblesHomesMatchingNotes` and `aHomeGatheringAssemblesAGoneWingsNote` — partial assemblies.
  - O1 + O2: `aHomeLivingBookCollectsAGoneWingsNote` and `aGoneWingsLivingBookCollectsAHomeNote` — no member row.
- GREEN, as they must be: C8's visibility pin `theBookIsListedUnshelvedAndTheShelfIsOnNoStrip`, and the holds `anotherLiveWingsShelfStillRefuses`, `aLiveWingsNamesStayItsOwn` and `liveWingsAreUnchanged`.
- The hold `aLiveWingsNoteIsUnchanged` errored `.postHasNoBlocks`. That is a fixture bug in the pin (a duplicate needs a block), now fixed by seeding one. Its run is QUEUED under QUIET.

## 5. The adjudicated rows' fixes (written under QUIET; compile and runs QUEUED)

Each is a minimal hunk: the comparison and its bound argument, nothing restructured, no tag-id handling touched.
- **The rule's one home grows one function:** `Queries.sameEffectiveWing(_:_:_:)` (`WingQueries.swift`). The Operations twin `sameEffectiveWing` (`Operations+Tag.swift`) now forwards to it, so the comparison has ONE home; behaviour is byte-identical.
- **C1** `writeReadingShelf` (`Operations+Shelf.swift`): `shelf.wingId == reading.wingId` becomes `sameEffectiveWing`. With it, the wire's read-back `Queries.resolvedShelf` (`ShelfQueries+Resolved.swift`) compares the same way. Without that, a dangling book put on a Home shelf reads as unshelved on the wire: `list_books` would carry no shelf, and `set_book_shelf(null)` would treat it as already off and write nothing. Pinned by `theWiresActLandsReadsBackAndUndoes`' read-back and take-off assertions.
  - This does NOT build C8 (P-1086-B1-1). For a gone wing's own shelf holding a gone wing's book, the literal comparison and the effective one both answer "the same wing", so `resolvedShelf`'s answer there is unchanged.
  - Found, out of fence: the wire's REDO of `set_book_shelf` (`replayReadingShelf(…, ontoLiveShelfOnly: true)`, `Operations+MCPShelves.swift`) probes `shelf WHERE id = ? AND wing_id = reading.wingId` — the STORED ids. For a dangling book on a Home shelf, the redo therefore goes quiet: nothing written, the entry retired. The undo works (exact-value compare-and-set). A ticket, not an edit (`Operations+MCP*` is fenced). The pin exercises the undo only.
- **C2** `shelfMates`: the book's effective wing, computed once; its shelves by that wing (literal — `Queries.shelves`' own reading, C8 unbuilt); its mates through `wingScope`.
- **C3** `filterAssociation` (`Operations+ReadingFilter.swift`): `Queries.sameEffectiveWing` in the outflow filter.
- **C4** `liveTagIDs(of:inWing:)` (`Operations+Versions.swift`) and **C5** `copyLiveTags` (`Operations+Ownership.swift`): `effectiveWingSQL("t.wing_id") = ?`, bound to the handed wing's effective id.
- **C6** `starredGatheringRow` (`Operations+StarredGathering.swift`): `wingScope(…, "")` for `wing_id = ''`.
- **C7** `tourLandmarks` (`TourQueries.swift`): `wingScope` over the given wing, for the seeded book and the readme.
- **C9** `requireBookNameFree` (`Operations+Reading.swift`): the handed wing is read as its effective wing before `wingScope`. That heals O5 (the wire's `duplicate_book`) and the app-side twins (`DuplicateBook.swift`, `BookRowActs.swift`) with no edit under `Sources/VariorumMCP/`, `Operations+MCP*` or `Features/`.
- **O1** `Queries.ruleMatchSQL` (`ReadingAssembly.swift`), the tag fold's terms honoured:
  - the predicate `c.wing_id = ?` becomes `effectiveWingSQL("c.wing_id") = effectiveWingSQL("?")`;
  - the bound argument `[wingID]` becomes `[wingID, wingID, wingID]` (the projection's three placeholders), still first, so every other bound argument keeps its order;
  - signature unchanged; nothing else in the function. Positional placeholders, not a named one, because one statement can compose several rule matches (the Pool's gathering exclusion ORs every gathering's), and a repeated named parameter would bind once.
- **O2** `livingBooks` (`Operations+Intake.swift`): `effectiveWingSQL("wing_id") = ?`, bound to the note's effective wing; the doc line says so. `appliedTag` (the coordinator's line ~232) is untouched.

**QUEUED under QUIET, in order:**
1. `swift build --build-tests`.
2. The new suites: `DanglingWingShelfVisibilityTests`, `DanglingWingShelfDoorsTests`, `DanglingWingFilterAssociationTests`, `DanglingWingCopyTagsTests`, `DanglingWingSeedLookupTests`, `DanglingWingNameGuardTests`, `DanglingWingRuleReadTests`.
3. One behavioural revert per row, each pin seen red again: C1 · C1's read-back · C2 · C3 · C4 · C5 · C6 · C7 · C9 · O1 · O2.
4. The neighbour suites:
   - shelves: `BookcaseShelfTests`, `MCPShelvesActsTests`;
   - the filter and the copies: `ReadingFilterTests`, `FilterBarCoreTests`, `OwnershipOperationsTests`, `OwnershipBookDoorsTests`, `MCPDuplicate*`, `NoteVersions*`, `Duplicate*`;
   - the starred gathering and the tour: `StarredNotesGatheringTests`, `TourQueries*`, `Tutorial*`;
   - the name guard: `BookNam*`;
   - the rule read: `Intake*`, `Gathering*`, `Lane*`, `SearchGatheringScopeMeasurementTests`, `LibraryPoolPagingTests`, `StarContextTests`, `WireIntakeNeverFencesTests`, `ReadingAssembly*`, `SmartCollect*`;
   - the wing rule: `DanglingWing*`.
5. The close.

## 6. VX-1188 — the Timeline's Entry date, Last touched and Major revision views list notes from every wing — FIX WRITTEN (runs QUEUED)

**Reach (what the ticket could not establish).** `TimelineViewModel` is mounted by the Library's Timeline mode (`LibraryCatalogView`, `case .timeline:` → `TimelineView(session:)`), one of the Library's List · Cards · Timeline modes on every Mac build. So the finding is live wherever she opens the Library in Timeline mode and picks a stamp lens.

**Mechanism (traced).**
- `TimelineViewModel.loadMore` (`Features/Timeline/TimelineView.swift`) passes the standing wing only on its `.library` lens (`Queries.library(…, wingID: session.wing.currentID)`).
- The three stamp lenses call `Queries.timelinePage` (`Queries/Timeline.swift`), which took no wing, so they list every wing's notes.
- Seen while tracing, the same view: its load `.task { await model.reload() }` is keyed on nothing. The view keeps its identity across the Library's in-place wing switch (the masthead's word — "switches IN PLACE … the Library re-scoping under her"), so after a switch EVERY lens, the total one included, kept the old wing's rows until a lens change.

**Fix.**
- `timelinePage` gains `wingID: String? = nil`, composed through `wingScope` (Home also lists a dangling wing's); nil is the shipped store-wide answer, so every existing caller and pin compiles unmodified.
- The stamp branch passes `session.wing.currentID`.
- The view's load task is keyed on `session.wing.currentID`, so a switch in place reloads on every lens.

**How batch 3 widens it.** The wing enters the statement at ONE point: `timelinePage`'s `if let wingID { wingScope(…) }`, which is `library`'s and `archivedPosts`' own shape. Batch 3 passes a set of wings by widening that point to a set-of-wings fragment (each wing's `wingScope` ORed; Home's arm keeping the dangling rule) and the parameter to the set's type, with a `String?` spelling kept as a forward so these callers stay byte-identical. That is a widening of the one composition point, not a rewrite of the query.

**P1, said exactly.** The keyset seek is unchanged: `(stamp, id)` against the stamp's partial index. The wing is a RESIDUAL filter, since `container` has no wing index and adding one is a schema change outside this batch. A wing-scoped page therefore walks the other wings' rows interleaved between its own: about `limit / f` rows for a wing holding a fraction `f` of the stamped notes. That is flat in the corpus's size for a fixed mix, but grows as her wing's share shrinks. The store-wide form (no wing) is unchanged. `PerfBenchmarkTests.timelinePageIsFlatOrUnderBudgetInCorpusSize` measures that store-wide form; its re-run and numbers are QUEUED.

**Pins.**
- Core: `Tests/VariorumCoreTests/TimelineWingScopeTests.swift` (suite "VX-1188 — the Timeline's stamp lenses page one wing"), run on all three orders:
  - `eachStampLensPagesOneWing`: Home's pages hold Home's notes and the gone wing's (read as Home's), never Studio's; Studio's pages hold Studio's alone; no wing means every wing.
  - `theKeysetSeekPagesAcrossOtherWingsRows`: paging Home two at a time across Studio's interleaved rows returns every Home row once, in order.
  - The pre-fix tree has no such parameter, so the suite's red is the behavioural revert: drop the `if let wingID` scope from `timelinePage`. QUEUED.
- Hosted, OWED: `App/Variorum/VariorumTests/TimelineWingScopeHostedTests.swift`, type `TimelineWingScopeHostedTests`.
  - `everyStampLensListsTheStandingWing` — the model leg. Revert: drop `wingID: wing` from `loadMore`'s stamp branch.
  - `aSwitchInPlaceReloadsTheMountedTimeline` — the view leg, a window ordered front. Revert: `.task(id: session.wing.currentID)` → `.task`.

## 7. VX-1222 — after a wing is renamed, the sidebar's Open list keeps the old name — FIX WRITTEN (compile QUEUED, hosted pin OWED)

**Mechanism (traced; the lead held).**
- `SidebarView`'s Open-list wing indicator reads `openRowWings` (note → wing NAME) from a ONE-SHOT read (`WingFollow.crossWingNames`) under `.task(id: openWingsKey)`. The key is the shown rows, the wing she stands in, the column's after-act generation and `WingsModel.actGeneration`.
- A rename changes none of them: `WingsModel.rename` reloads the wings but bumps no generation; a sync apply and the wire's `rename_wing` (the sighting) write the `wing` row and nothing the key reads.
- So the row keeps drawing the name the read found.

**Fix — read the name at draw, from the observable model, so it holds on EVERY rename road.**
- The one-shot read now also returns each row's wing ID (`WingFollow.crossWingIDs`, the doors' own read, in the same read transaction).
- The row draws `openRowWingName(noteID)`: the name `WingsModel.wings` holds for that id NOW. That model tracks the `wing` table (`track()`), so any rename redraws the row.
- The read's own name stands for Home (never renamed) and for a mount with no wings model.
- The DEBUG oracle (`SidebarGeometry.openRowWingNames`) now records the DRAWN names: once after each read, as before (so the existing pins' readiness polls keep their meaning), and on every change of the drawn map.
- The keys, the re-ask wiring and `theColumnsWingDoorsHandTheReaskAndBothReadsAreKeyedOnIt`'s source pin are unchanged.

**Pin — hosted, OWED:** `App/Variorum/VariorumTests/OpenListWingRenameTests.swift`, type `OpenListWingRenameTests`, `aRenameFromAnyRoadRedrawsTheRowsWingName`.
- The world: a note in Work, open while she stands in Home; the window's `WingsModel` tracking, as the app root's does.
- Premise: the row names Work. Then the wing is renamed by a write that never passes through the window's model, `ops.renameWing` (the sync and wire road). The row names "Atelier".
- Revert: make `openRowWingName` return the read's name (`return read`, dropping the model lookup). The row keeps "Work".

**The neighbouring read — RETURNED to the orchestrator, not pinned (same shape, different trigger).**
- `noteRowWingIDs` (the note rows' Move/Copy to Wing ▸ `fromWing`) and the indicator's own read are one-shot under keys that carry the window's wing ACTS (`wingActGeneration`, `WingsModel.actGeneration`).
- A note moved to another wing by a road that is not this window's model never bumps them: the wire's `move_note_to_wing`, a sync apply, or another window's door (each window has its own model).
- After such a move, the row's Move/Copy ▸ lists the wrong wings (the note's new wing offered, its old one withheld), and its indicator shows the old wing or none.
- Two roads, each a choice for the orchestrator:
  - (a) hold the read (`observe` instead of a one-shot): ∝ the Open rows, but it re-runs whenever `container` is written, i.e. at autosave rate;
  - (b) key the reads on a store-level wing-move signal.
- Neither is this ticket's rename, and the brief's fence keeps this batch to the sighting. Recommend a ticket.

## 8. After QUIET OFF — the runs

- `swift build --build-tests`: "Build complete! (48.82 sec)". The WIP commits compiled clean, with no hunk changed.
- The new core suites: "Test run with 25 tests in 8 suites passed after 0.161 seconds".

**The behavioural reverts, ANNOUNCED before they run.** Each row's fix is undone by one exact string swap in its file. Then the pins are run, the file is restored (`git restore --staged --worktree <file>`) and checked by `git diff`:

| Row | The revert | The pins that must turn red |
|---|---|---|
| C1 | `writeReadingShelf`: `sameEffectiveWing(db, shelf.wingId, reading.wingId)` → `shelf.wingId == reading.wingId` | `herDoorPutsItOnAHomeShelf`, `theWiresActLandsReadsBackAndUndoes` |
| C1 read-back | `Queries.resolvedShelf`: the same swap | `theWiresActLandsReadsBackAndUndoes` |
| C2 | `shelfMates`: `let wing = reading.wingId` | `aDropBeforeAHomeBookLandsThere`, `sendToTopPutsItFirstAmongHomesBooks` |
| C3 | `filterAssociation`: `tag.wingId == source.wingId` | `theOutflowIsTheAssociation` |
| C4 | `liveTagIDs`: argument `wingID` (stored) | `duplicateWithTagsKeepsThem`, `theWiresDuplicateListsThem`, `aPromotedVersionWearsThem` |
| C5 | `copyLiveTags`: argument `wingID` (stored) | `theOwnForkKeepsThem`, `aCopyIntoABookKeepsThem` |
| C6 | `starredGatheringRow`: `wing_id = ''` | `theStarredGatheringIsFoundNotMintedTwice` |
| C7 | `tourLandmarks`: `wing_id = ?` with the given id | `theToursLandmarksAreFoundInHome` |
| C9 | `requireBookNameFree`: `wingScope` over the handed id | `herGuardCountsHomesNames`, `theWiresDuplicateBookCountsHomesNames` |
| O1 | `ruleMatchSQL`: `c.wing_id = ?` with `[wingID]` | the four `DanglingWingRuleReadTests` collect/assemble pins |
| O2 | `livingBooks`: `wing_id = ?` with `[wingID]` | `aHomeLivingBookCollectsAGoneWingsNote`, `aGoneWingsLivingBookCollectsAHomeNote` |
| VX-1188 | `timelinePage`: `if let wingID, false {` | `eachStampLensPagesOneWing`, `theKeysetSeekPagesAcrossOtherWingsRows` |

**The reverts' results (every one run; every file restored, `git diff` clean after each):**
- C1 → `herDoorPutsItOnAHomeShelf` and `theWiresActLandsReadsBackAndUndoes` RED.
- C1 read-back → `theWiresActLandsReadsBackAndUndoes` RED (2 issues: the read-back and the take-off), `herDoorPutsItOnAHomeShelf` green.
- C2 → `aDropBeforeAHomeBookLandsThere` and `sendToTopPutsItFirstAmongHomesBooks` RED.
- C3 → `theOutflowIsTheAssociation` RED.
- C4 → `duplicateWithTagsKeepsThem`, `theWiresDuplicateListsThem` and `aPromotedVersionWearsThem` RED; the C5 pins green.
- C5 → `theOwnForkKeepsThem` and `aCopyIntoABookKeepsThem` RED; the C4 pins green.
- C6 → `theStarredGatheringIsFoundNotMintedTwice` RED.
- C7 → `theToursLandmarksAreFoundInHome` RED.
- C9 → `herGuardCountsHomesNames` and `theWiresDuplicateBookCountsHomesNames` RED.
- O1 → all four collect/assemble pins RED.
- O2 → the two living-book pins RED, the two gathering pins green (each row pinned on its own).
- VX-1188 → both `TimelineWingScopeTests` pins RED.
- The holds stayed green throughout: `anotherLiveWingsShelfStillRefuses`, `aLiveWingsNoteIsUnchanged`, `aLiveWingsNamesStayItsOwn`, `liveWingsAreUnchanged`.

Every adjudicated row is **FIXED**, its pin verified red-on-old by behavioural revert.

**The neighbour suites and the benchmark.** One run of every suite §5 names plus `TagTimelineQueryTests`, `TimelineWingScopeTests` and `PerfBenchmarkTests`. The first filter group: "Test run with 123 tests in 34 suites passed after 6.219 seconds". The second: "Test run with 720 tests in 143 suites failed after 249.524 seconds with 8 issues (including 6 known issues)". The six known issues are `TagPathFoldTermsTests`' own; the two reds are below.
- **Two pins turned red, both by O1 and both pinning the very state the ruling now reads as Home's.** Each used an id with no wing row (`'other-wing'`) to stand for "another wing":
  - `StarContextTests.theStarTermStaysInsideTheGatheringsWingAndOutOfTheArchive` — a starred note "moved to another wing" by a raw write was expected to leave a Home gathering.
  - `PoolTuckTests.eachGatheringsLetterHolds` — a gathering "in another wing" was expected to tuck nothing in Home.
  - A pointer naming no wing row is the dangling state. It now reads as Home's (her ruling, "It reads as Home's, everywhere"), so the note stays and the gathering tucks.
- **JUSTIFIED EDITS (two pins, intent kept):** each now points at a LIVE wing it creates (`ops.createWing(name: "Other")`), with a comment saying why. The boundaries they guard — another live wing's note leaves a Home gathering; another live wing's gathering tucks nothing in Home — are unchanged and green. Run with `RuleWingScopingTests`: "Test run with 21 tests in 3 suites passed after 0.266 seconds".

- **`PerfBenchmarkTests.timelinePageIsFlatOrUnderBudgetInCorpusSize`** (VX-942's numbers; the store-wide form, which is unchanged): "P1 timelinePage(50, keyset), 1k vs 10k corpus — small: 0.543ms, big: 0.916ms (1.69×) — larger allowance RATIO ×3.0 at 1.630ms · paired ×1.70 over 20 pairs" — PASSED.
- **The core package whole** (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test`, after the justified edits): "Test run with 4605 tests in 643 suites passed after 131.608 seconds with 15 known issues." Beside it: "Test run with 925 tests in 159 suites passed after 25.192 seconds." Exit 0.

## 9. The close

- Mac `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS'`: "** TEST BUILD SUCCEEDED **". Its first attempt failed on one line of my hosted pin (`RunLoop.run(until:)` called from an async context), fixed by the precedent's synchronous `pump()`.
- Phone `xcodebuild build -scheme VariorumMobile -destination 'generic/platform=iOS Simulator'` (the core package changed and the phone compiles it): "** BUILD SUCCEEDED **". Build only, nothing booted.

**OWED — the hosted runs for the orchestrator's stage window.** Exact `-only-testing` types, each pin's one-line behavioural revert:
- `VariorumTests/TimelineWingScopeHostedTests` (VX-1188)
  - `everyStampLensListsTheStandingWing` — revert: drop `wingID: wing` from `TimelineViewModel.loadMore`'s stamp branch.
  - `aSwitchInPlaceReloadsTheMountedTimeline` — revert: `.task(id: session.wing.currentID) { await model.reload() }` → `.task { await model.reload() }`.
- `VariorumTests/OpenListWingRenameTests` (VX-1222)
  - `aRenameFromAnyRoadRedrawsTheRowsWingName` — revert: make `SidebarView.openRowWingName` `return read` unconditionally.
- Regression neighbours (the debug oracle's recording and the Timeline's load task changed): `VariorumTests/SidebarNoteRowMenuTests`, `VariorumTests/WingPaletteDoorsTests`, `VariorumTests/TimelineAndReadingsTests`, `VariorumTests/TimelineReachWindowTests`. No rendered words changed, so no wording sweep is owed.

**PROVISIONALs:** P-1086-B1-1 (C8 — the architect's). A live shelf whose wing is gone shows on no strip, and its books read as unshelved on Home's Bookcase. The alternative, for her: such a shelf joins Home's strip. This batch made no other PROVISIONAL.

**For later batches:**
- The dangling rule's homes are now `Queries.wingScope`, `boundWingScopeSQL` (fixed text, one `:wing`), `effectiveWingSQL`, `effectiveWingID` and `sameEffectiveWing` (Operations forwards to it).
- Batch 3 widens `timelinePage`'s one `if let wingID` composition point to a set of wings (§6).
- `Operations+Intake.swift` carries three minimal hunks (`applyAutoTag`, `tagAllMembers`, `livingBooks`); `ReadingAssembly.ruleMatchSQL` carries two lines.
