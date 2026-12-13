# VX-1086 — BATCH 1 record: the four fixes (VX-1021 · VX-1133 · VX-1188 · VX-1222)

**NOT DONE (first line, kept current):** everything below is in progress; nothing is closed yet.

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by `notes/plans/vx-1086-execution-plan.md` §2, §3, §6, §7 and §9 BATCH 1. Worktree `~/dev/variorum-vx-1086`, branch `vx-1086-wings`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon; the plan's §2, §3, §6, §7, §9 BATCH 1; `notes/OperationContracts.md` in full; `notes/MCPSpec.md` in full; SurfaceContracts — The app's Open list and Starred bullet, and The Bookcase and books' wing-switcher line; `notes/SessionResiliencyProtocol.md`.

## LIVE STATUS

| # | Piece | Status |
|---|---|---|
| 0 | This record | DONE (this commit) |
| 1 | VX-1021 — a dangling-wing book on no Bookcase: trace, pin red-on-old, fix, pin green | DONE (this commit) — FIXED, pin `DanglingWingBookcaseTests` |
| 2 | VX-1133 — a dangling-wing book's bulk tagging and outflow: trace, pins red-on-old, fix, pins green | NOT-STARTED |
| 3 | The dangling-wing class sweep table (committed seam; the orchestrator adjudicates further FIXED rows) | NOT-STARTED |
| 4 | VX-1188 — the Timeline's three non-library views list every wing | NOT-STARTED |
| 5 | VX-1222 — the Open list keeps a renamed wing's old name | NOT-STARTED |
| 6 | Close: `swift build`, touched suites, the core package whole, `build-for-testing` (Mac), the phone scheme if a shared file changed | NOT-STARTED |

## 1. VX-1021 — a book whose wing was deleted shows on no Bookcase — FIXED

**Mechanism (traced).** The Bookcase lists through `Queries.bookcaseReadings(db, wingID:)` (`Sources/VariorumCore/Queries/ShelfQueries.swift`), whose wing form read `WHERE wing_id = ?` — literal equality. A book whose `wing_id` names a dead wing row (another device deleted the wing while this one filled it) or an id no wing row carries (the book's row landed ahead of its wing's) matches neither Home's `''` nor any live wing's id, so no Bookcase lists it. The same literal predicate sat in the three held count statements (`bookcaseMemberCountsSQL` · `bookcaseSectionCountsSQL` · `bookcaseArrivalCountsSQL`, wing-scoped arms), in the aggregates' member-stamp statement (`wingMemberStampsSQL`) and in the archived-member counts (`wingArchivedCountsSQL`, `ArchivedMemberQueries.swift`), so even a listed book would have counted zero there. `Queries.wingScope` already stated the dangling rule; these statements never composed it.

**Fix.** One new fragment in the rule's SQL home, `Queries.boundWingScopeSQL(column:)` (`WingQueries.swift`): `wingScope`'s answer with the wing as ONE bound parameter `:wing`, so the shipped statements stay fixed text a pin can read and every caller still binds `[wingID]` positionally. The subquery it shares with `wingScope` and `effectiveWingSQL` is now one constant, `liveWingIDsSQL` (both outputs byte-identical). All six statements use it. The store-wide arm (`wingID: nil`) is untouched. `CROSS JOIN` keeps the reading table driving, so `BookcaseReadTests.theWingScopedStatementsDriveFromTheWingNeverTheStore` (EXPLAIN QUERY PLAN, bound `[""]`) passes unmodified, and the held statements still name no `container`.

**Pin.** `Tests/VariorumCoreTests/DanglingWingBookcaseTests.swift` (suite "VX-1021 — a dangling-wing book is on Home's Bookcase"): a Studio book with two members (one archived), one chapter and two arrivals; its wing made to dangle both ways (a tombstoned wing row · an absent id). Home's `bookshelf`, `bookcase` and `bookcaseAggregates` list it with the store-wide arm's counts (the oracle), its last edit from its shown member and its archived count; a live wing (Attic) does not list it, and its own book is unchanged; the store-wide arm's order is unchanged. **Red on old, verified on the pre-fix tree:** `aDeadWingsBookIsOnHomesBookcase` and `anAbsentWingsBookIsOnHomesBookcase` failed at "Home's Bookcase lists the dangling-wing book"; the premise and store-wide tests passed both sides. **Green after the fix**, with `BookcaseShelfTests`, `BookcaseReadTests`, `ArchivedMembersTests`, `BookArchiveTests`, `DailyJournalRulingsTests`, `UnionStarTests`, `MCPGatheringReachTests`, `MCPGrantPlacesTests` and every `DanglingWing*` suite: 120 tests in 23 suites passed.

**Phone-visible.** The phone's Bookcase and its Library's Books filter read the same query (`MobileShelfViewModel.start` → `Queries.bookshelf(db, wingID: wing)`), so a dangling-wing book now shows in the phone's Home too.
