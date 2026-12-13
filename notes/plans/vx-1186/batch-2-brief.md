# VX-1186 — BATCH 2: the read side — a folded tag is read as the tag it became

*The brief for one fresh implementer. Written by the orchestrator while batch 1b was building; the plan `notes/plans/vx-1186-execution-plan.md` points here from its section 8, and this batch's record is written THERE, under the heading `#### BATCH 2 RECORD`.*

**The product frame first.** Variorum is a writing app. Tags are the author's; she builds gatherings, lanes and books from them. A gathering's rule, a lane, a book's collecting rule, the tags a book puts on notes written in it, a group-by, an Arrivals row's reason and the Index's remembered grouping each remember WHICH tag by its identity, never its name. When sync folds two same-named tags into one, the copy folded away is retired, and today everything that remembered it goes dead although a tag of that name still stands. Batches 1a and 1b made the retired copy record what it became (`tag.folded_into`) and moved every note's wearing onto the survivor. This batch makes everything that remembers a tag READ a retired copy as its survivor, so that after a fold nothing she built changes what it shows or does (her ruling R-1186-2).

**Required reading, in full, before any code:** `CLAUDE.md` and its loaded canon · `notes/OperationContracts.md` (whole) · `notes/MCPSpec.md` (whole — before any line the AI door reads or any tool input is touched) · `notes/SurfaceContracts.md`, the section on the Bookcase and books · `notes/SessionResiliencyProtocol.md` · `notes/plans/vx-1186-execution-plan.md` sections 2 (the fence and its agreements — read every word), 5, 6, the "BATCH 0" dispositions and batch 1b's record · `notes/plans/vx-1186/design.md` whole (section 7 is this batch; sections 2 and 10's E30 with it) · `notes/plans/vx-1186/design-read-opus.md` (its first MAJOR and items 8, 9 and 12 of its last list are yours) · `notes/plans/vx-1186/design-sitting.md` (R-1186-2 as she read it) · `notes/plans/vx-1278/memo-tag-delete.md` sections 3, 4 and 7 (everything that can name a tag, and what each does today under a fold — this is your list of behaviours to pin). Code: `Sources/VariorumCore/Queries/TagFoldResolution.swift` (the resolver, built) · `Domain/RuleGrammar.swift` · every file in the inventory below.

## The rule of the batch

One resolver exists: `Queries.resolveTag` / `Queries.resolveTags` → LIVE(root), DELETED(root) or UNRESOLVED. **Every place that takes a STORED tag id and looks it up resolves it first, in Swift, and then runs the statement it ran before with the resolved id.** No statement's shape changes, no wing predicate changes, nothing stored is rewritten. A term whose class is DELETED or UNRESOLVED reads exactly as a deleted term reads today.

Three rules for sites that do more than read (design §7):
- A site that ACTS with a stored id acts with the root (a lane's move applies the root to the note; a book's tagging list applies the root; the collect door and the new-note planner plan with roots).
- A site that VALIDATES ids being written accepts a retired id whose root is live and stores it AS GIVEN; a deleted class is refused as a deleted tag is today. Nothing is normalized at write.
- The wing move's existing re-point (`adoptReadingTags`) resolves a retired id first and adopts its ROOT's path into the destination wing, exactly as it adopts a live id's.

An id handed in by an AI client where a tool takes an id is resolved the same way (PROVISIONAL `P-1186-B2-1`; if MCPSpec's letter forbids it, do not build it — record why and stop that item).

## Deliverables, in this order

Each its own commit, pushed; open `#### BATCH 2 RECORD` in the plan file FIRST with a LIVE STATUS table and flip it in the same commit as each piece.

1. **THE SWEEP TABLE, before any code.** Every site in `Sources/` and `App/` that looks a stored tag id up — found by grepping SQL over `tag` that binds an id (`t.id = ?`, `root.id = ?`, `id IN (…)`, `json_each(?) … tag`), record fetches by key (`Tag.fetchOne(db, key:`, `liveTag(db,`, `Queries.tagIsLive`), and every caller of `RuleGrammar.read`/`decode`, of the lanes' decode, and of `autoTagIds` / `groupingTagId`. One row per site: file and function · what stored thing supplies the id · its class (READ, LABEL, ACT, VALIDATE, MOVE) · the verdict — **FIXED with its named pin, or SAFE with the mechanism stated** (for example: "reads which tags a note WEARS, which the fold moves physically", or "receives ids already resolved by its one caller"). Commit the table with every verdict PENDING, then flip rows as you build. The starting inventory, which the sweep must cover and extend:

   | What stores the id | Where it is looked up |
   |---|---|
   | a gathering's rule, a book's collecting rule | `Queries/ReadingAssembly.swift` (`ruleMatchSQL` and the rule's compile; the group-by), `Queries/CollectingQueries.swift`, `Operations/Operations+Intake.swift` (does this tagging reach this rule), `Domain/SearchComposer.swift`, `Domain/SearchTagAssociation.swift`, `Queries/ShelfQueries.swift`, `Queries/GatheringMintQueries.swift`, `Queries/MCPGrantQueries.swift`, `Operations/Operations+ReadingFilter.swift` |
   | a lane's rule | `Queries/LaneQueries.swift`, `Queries/ReadingAssembly.swift`, `Operations/Operations+Lanes.swift` (`moveNoteToLane`), `Domain/RuleEditing.swift` |
   | a book's tagging list (`auto_tag_ids`) | `Operations/Operations+Intake.swift` (`applyAutoTag`, `tagAllMembers`), `Operations/Operations+Reading.swift` (`setReadingOutflow`'s liveness check) |
   | a stored group-by (`grouping_tag_id`) | `Queries/ReadingAssembly.swift` |
   | the label of a term or a list entry | `Queries/TagQueries.swift` (ids → paths), the AI door's rule read (`Sources/VariorumMCP/MCPBookRules.swift`, `MCPWriteTools.swift`) |
   | an Arrivals row's "tagged …" | `Queries/ArrivalQueries.swift` |
   | every id a book or gathering stores, at a wing move | `Operations/Operations+WingBookMove.swift` (`adoptReadingTags`; reached by a book's move, a wing's whole move and the AI door's book move) |
   | the collect door's plan, the new-note planner | `Operations/Operations+SmartCollect.swift`, `Queries/GatheringMintQueries.swift` |
   | a wearing in the Trash, at a put-back | `Operations/Operations+Container.swift` (`restoreContainer`) and `Operations/Operations+Placement.swift` (the block put-back): each revives only wearings whose tag is live (`tag_id IN (SELECT id FROM tag WHERE deleted_at IS NULL)`), so a note or block put back after a fold loses the tag. A wearing whose tag resolves LIVE is revived FILED UNDER THE ROOT, unless the root already has a live wearing on that target (then it stays dead). Found by batch 1b; E31 gains its put-back arm here |
   | the Index's group choice (one Mac, never synced) | `App/Variorum/Variorum/Features/BookView/BookIndexGrouping.swift` (`BookIndexGroupingBrain.resolve`, and the stored-grouping read beside the `groupingTagId` use) |

2. **The core entry points** the sites call, beside the resolver: at least a rule mapped through the resolver in one call (every tag id of a `RuleTerm`, resolved as a batch — cost ∝ the ids in the rule, never a scan), and a batch of stored ids → live roots. Pure `RuleGrammar` stays pure; its doc gains the one sentence that a retired tag's term is read as its survivor's.
3. **The sites, class by class**, each landing with its pins: rules (assembly, lanes, intake's hearing, search, shelf rows, the planners, the AI door's reach through a shared gathering) · the tagging list and the stored group-by · labels (every face's lookup and the wire's rule read) · the Arrivals label · the acting sites · the validating sites · the wing move (E30).
4. **The Index's hunk** — granted to this run by the file's owner through the coordinator, and bounded: `Snapshot` gains a map from a stored id to its survivor's id; `fetch` fills it by ONE core call; the two matches of a stored id against the live tags look it up through the map first. No other change to that file. Its pin goes in that file's own hosted suite and is OWED to a stage window (you build it with `xcodebuild build-for-testing`; you never run a hosted test).
5. **The pins.** `TagPathFoldTermsTests` un-armed (its six known issues gone) and widened, on the two-client fake server after a real fold, every outcome asserted on BOTH devices:
   - a rule naming the retired copy shows the notes it showed; "garden and not walk" naming the retired `walk` shows no more than before (it does not widen);
   - a lane naming it keeps its notes, and a move into that lane applies the survivor;
   - a book whose rule names it hears a tagging made with the survivor (seats or bells as its dial says);
   - a book whose tagging list names it tags a note written in it with the survivor;
   - a stored group-by naming it keeps its headings; an Arrivals row tagged with it reads "Tagged #‹name›";
   - what an AI client reaches through a shared gathering whose rule names it is the same set of notes as before the fold, a rule with "not" included; the rule as the wire reads it names the survivor;
   - a write that passes a retired id back is accepted and stored as given; a deleted class is refused as today;
   - E30: a book and a gathering whose rule, lane, tagging list and group-by each name a retired copy, moved to another wing — the same notes shown after the move, by all three roads that reach `adoptReadingTags`;
   - a DELETED class and an UNRESOLVED id read exactly as a deleted tag reads today (regression pins, so the dead-term behaviour the tag-delete build inherits is unchanged);
   - cost: a pin that resolving a rule's ids issues statements ∝ the ids, with no scan of `tag`.
6. Red-on-old by behavioural revert, one representative site per class (commit first; announce each revert in the record before it starts; restore with `git restore --staged --worktree`; verify by `git diff`).
7. The whole core package (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`, the earlier closes' shape): counts and every known issue by test name (expected: the two Castle tests only).
8. `xcodebuild build-for-testing` for `Variorum` and `VariorumMobile`; the hosted suites that exercise what you changed, OWED by exact TYPE name (the Index's suite; the suites that construct the queries and operations you touched).
9. **Canon DRAFTS in the record — never applied by you:** AppSpec §7's note under `reading` on the rule grammar (dead terms, and a retired tag's term); OperationContracts' `setReadingOutflow` and Lanes sentences where "live" now includes a retired id with a live survivor; SurfaceContracts only if a contract line there is falsified; one MCPSpec sentence if `P-1186-B2-1` was built.

## The fence — read it as binding

- You change no face but the one bounded hunk above. A fix that seems to need a line in a view, a view model or a sheet is reported, not made.
- **The Wings effort (VX-1086) edits beside you.** If its work has been merged into this branch by the time you start (the orchestrator merges `main` in at the seam and says so in the plan's section 7), `Queries.ruleMatchSQL` keeps its signature but its bound arguments BEGIN with three copies of `wingID`, every later argument in its old order, and `livingBooks` in `Operations+Intake.swift` compares the effective wing. Add your resolve call beside those lines; never restructure those functions, never touch a wing comparison.
- Not yours, STOP if reached: `deleteTag`, the unused-tag sweep (`Queries/UnusedTagQueries.swift` included), their words and undo (VX-1323) · anything under `Sources/VariorumCore/Sync/` (if you find a defect there, record it and end your turn) · the heal and the loop repair (batch 3) · the seeders · a migration · anything under `Server/`.

**Where the design is silent,** propose in the record, build the most spec-defensible reading, mark it PROVISIONAL (`P-1186-B2-<k>`) with the alternative beside it. A fork that changes what she would see comes back to the architect before you build it.

**The coordinator may call a QUIET window.** When the orchestrator messages you QUIET, finish the run in flight, start no `swift build`, `swift test` or `xcodebuild` until it is lifted, and keep reading and typing.

**The record:** LIVE STATUS first; the sweep table; per class the pins with their red-on-old evidence; every PROVISIONAL; the whole-core counts; the hosted suites OWED; the canon drafts; anything found outside the batch (reported, never fixed). Your final message is a short summary pointing at the record.

**The environment traps: the plan's section 5, binding verbatim.**
