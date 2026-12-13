# VX-1086 — BATCH 3 record: the All Wings Library (VX-1041), with H-1 (VX-1188)

**NOT DONE (first line, kept current):** the core reads are built and green; the app side (the scope, the faces, ⌘K, H-1) and the inventory seam are in progress; no hosted run, no walk.

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by `notes/plans/vx-1086-execution-plan.md` §2, §3, §6, §7 and §9 BATCH 3 (with §9's "BATCH 1's HOSTED WINDOW" for H-1). Worktree `~/dev/variorum-vx-1086`, branch `vx-1086-wings`, from `1e8032413`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon; the plan's §2, §3, §6, §7, §9 BATCH 3 and the batch 1 hosted window; batch 1's and batch 2's records whole; SurfaceContracts — The app (the sidebar bullet and its search field, the keyboard family), The Library (all of it), the wing switcher's line of The Bookcase and books; the design record `notes/plans/vx-1036-organizing-inside-a-book.md` §4b W-1…W-9, §4d's "Wings, as she amended them", §4f's wings bullet; mockup frame 5 (5a · 5b · 5c, its HTML read as text); `notes/plans/fixes/vx-819-search.md`'s FOR A LATER READER.

## LIVE STATUS

| # | Piece | Status |
|---|---|---|
| 0 | This record | DONE (this commit) |
| 1 | Core: the span of wings — `WingSpan`, `wingScope(column:span:)`; the wings taking part (`WingSpan.takingPart`) | DONE (`a401ec687`) — §1 |
| 2 | Core: every Library read takes the span (listing, pages, catalog, search family, `timelinePage`, `library`); rows say their wing on the span; `#tag` across wings; P1 pins | DONE (`a401ec687` + the pins' commit) — §1; `AllWingsLibraryReadsTests` + `AllWingsLibraryP1Tests` GREEN (10 tests); the neighbours green (309 tests in 72 suites) |
| 3 | The scope's state (per window, in memory) | — |
| 4 | The faces: the dropdown's entry, the masthead word, the removed line, the rows' dots, the chip, the sidebar field | — |
| 5 | THE INVENTORY SEAM: every Library row act and bulk act, the wing it reads today | — |
| 6 | ⌘K's row (P-1086-A-8) | — |
| 7 | H-1 — the Timeline's load task keyed on the wing | — |
| 8 | Close: core suites, core whole, Mac `build-for-testing`, phone build, OWED list, walk rows | — |

## 1. The core: the reads over a span of wings (headless; GREEN)

**The span** (`Sources/VariorumCore/Domain/WingSpan.swift`): one wing (`.one` — every shipped scope) or the All Wings Library's (`.allWings` — the wings taking part, sorted and deduped; it stays the All Wings Library's even when one wing or none takes part). `WingSpan.takingPart(orderedWingIDs:choices:)` is her order less the wings switched out (R-1036-36).

**The one fragment** (`Queries.wingScope(column:span:)`, `WingQueries.swift`): each wing's arm, ORed — `column IN (…)` for the additional wings, and Home's arm with the dangling rule (`column = '' OR column NOT IN (live wings)`) exactly when Home is in the span; a one-wing span is `wingScope(column:wingID:)` byte for byte; an empty span is `0`.

**NOT widened: the bound twin `boundWingScopeSQL`** (the brief named it). No Library read composes it — its consumers are the Bookcase's held statements, which stay one wing (the Bookcase never spans wings). A set form with no caller would be dead code; recorded, not built.

**Every Library read takes the span** — each as a new `wings:` parameter (or a `wings:` overload) beside the one-wing form, which forwards and answers unchanged (zero edits to existing tests): `catalogNotesPage`, `searchCatalog` (its book, note and block arms), `catalogBooks`, `catalogBlocks`, `catalogBookHits(saysWing:)`, `catalogTaggedBlocks`, `timelinePage`, `library`; the search family through `SearchScope(wings:)` (`searchPassages`, `searchGroups`, `searchCounts`, `searchTagAssociations`, `searchTagOffers`, `searchChapterHits(saysWing:)`).

**The composer** (`Domain/SearchComposer.swift`, the tag fold's border honoured): the injected `Environment.wingScope` takes a `WingSpan` where it took a wing id; every call site hands it `scope.wings` (or the function's `wings`); `listingNarrowing`, `listingCounts`, `wingTagVocabulary`, `typedTagPaths`, `tagPaths` and `composeFilter` take `wings:`, each keeping its `wingID:` form as a one-line forward. In the `.tagPath` arm only the wing predicate's ARGUMENT changed (`root.path = ? … AND <wing on root.wing_id>`); the `.tag(id)` arm, `tagSubtree`, `appliedTags` and every stored-tag-id lookup are untouched. No new tag-reading SQL.

**Each row says its wing on the All Wings Library's span** — `CatalogHit.wingID`, `TimelineItem.wingID`, `SearchChapterHit.wingID` (nil-defaulted; nil on every one-wing read, and on a scrap): selected IN the page's own statement as `Queries.effectiveWingSQL(…) AS wing`, only on the span (so every one-wing statement's text — and the frozen-builder pins over it — is unchanged). A search group's note head says it through `searchGroupHomes`' bounded read of the page's homes.

**`#tag` (R-1036-13):** a typed `#path` over the span names that path's tag in every wing taking part — the listing's narrowing (the driver's root lookup reads the span), the typed search's filter, the association's books; a wing switched out is absent. A tag offered as a chip is offered once per path: `SearchTagOffer.offers` already dedupes by the folded path, so no code was needed (pinned).

**Pins** (`Tests/VariorumCoreTests/AllWingsLibraryReadsTests.swift`, FEATURE pins — a new scope): the fragment's text (one-wing byte-identity, the OR, the empty span); the taking-part rule; the listing's pages over the span = the catalog's uncapped order, every wing taking part once, the gone wing's note as Home's, Attic's never, each hit's wing; the books and the palette's catalog; the Timeline and `library`; the search's groups, heads, counts and passages; `#tag` across wings (the narrowing, the typed search, the associated books, the counts, one offer per path; the one-wing narrowing unchanged); the tagged blocks. "Test run with 10 tests in 2 suites passed after 2.521 seconds."

**P1** (`AllWingsLibraryP1Tests`, numbers from the run):
- An all-wings listing page (the edited sort, 80 rows, one wing of three switched out — the residual filter's worst honest mix), VM steps: "6589 steps at 300 notes · 6573 at 1,200" — flat (the paging pin's own shape).
- An all-wings search, fixed probe (four notes in the wings taking part), page requests: "2k notes groups 131 · counts 74 pages · 10k notes groups 143 · counts 82 pages" — tracks its matches × log, never the corpus (`SearchP1Tests`' shape).

**The neighbours:** `swift test --filter 'Search|LibraryPaging|LibraryPoolPaging|Timeline|Catalog|LibraryDay|DanglingWing|WingScoped|TagTimeline|MCPSearch|MCPRead'` → "Test run with 309 tests in 72 suites passed after 12.111 seconds." The MCP door's search builds one `SearchScope(wingID:)` per wing as before (no file under `Sources/VariorumMCP/` changed).
