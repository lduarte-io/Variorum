# VX-1086 — BATCH 1 record: the four fixes (VX-1021 · VX-1133 · VX-1188 · VX-1222)

**NOT DONE (first line, kept current):** everything below is in progress; nothing is closed yet.

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by `notes/plans/vx-1086-execution-plan.md` §2, §3, §6, §7 and §9 BATCH 1. Worktree `~/dev/variorum-vx-1086`, branch `vx-1086-wings`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon; the plan's §2, §3, §6, §7, §9 BATCH 1; `notes/OperationContracts.md` in full; `notes/MCPSpec.md` in full; SurfaceContracts — The app's Open list and Starred bullet, and The Bookcase and books' wing-switcher line; `notes/SessionResiliencyProtocol.md`.

## LIVE STATUS

| # | Piece | Status |
|---|---|---|
| 0 | This record | DONE (this commit) |
| 1 | VX-1021 — a dangling-wing book on no Bookcase: trace, pin red-on-old, fix, pin green | DONE (this commit) — FIXED, pin `DanglingWingBookcaseTests` |
| 2 | VX-1133 — a dangling-wing book's bulk tagging and outflow: trace, pins red-on-old, fix, pins green | DONE (this commit) — FIXED, pin `DanglingWingBulkTaggingTests` |
| 3 | The dangling-wing class sweep table (committed seam; the orchestrator adjudicates further FIXED rows) | NOT-STARTED |
| 4 | VX-1188 — the Timeline's three non-library views list every wing | NOT-STARTED |
| 5 | VX-1222 — the Open list keeps a renamed wing's old name | NOT-STARTED |
| 6 | Close: `swift build`, touched suites, the core package whole, `build-for-testing` (Mac), the phone scheme if a shared file changed | NOT-STARTED |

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
