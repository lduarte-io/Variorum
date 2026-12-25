# VX-1169 — ladder round 2 (findings and dispositions)

**Round 2 of the review ladder for VX-1169 (MCP parity, the reads).** A fresh `opus-reviewer`, `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `vx-1169` and an environment block that named the round and where round 1's findings and dispositions are; no account of what was built or fixed. It read the worktree at `b6c93c038` on 2026-12-24 (no code change after `9979a45ee`) and ran nothing: an app build of the orchestrator's was still running in the worktree while it read, and the word that builds were free had not reached it when it finished.

**Tally: 0 BLOCKER · 0 MAJOR · 3 MINOR · 2 NIT.** No new BLOCKER or MAJOR, so no further round is earned: this is the ladder's final round. Its fixes get the orchestrator's line-by-line check against each finding (below), since no later round reads them.

## FOR A LATER READER

**The mechanism as settled.** One finding was a behaviour: a waiting row at a book's Arrivals could name, by its present name, a tag the note no longer wears and the book's rule no longer names — taking a tag off a note does not end its wait. **The fix as built:** on a tagged row the tag is named only while the note still wears it or the asked book's stored rule names it, decided once a page from existing reads (`MCPArrivals.notesNamingTheirTag`, `e28d93fcc`). The rest is text: the residual ledger's entry 7 and its opening sentence on dates (`4be40171c`), one count in MCPSpec's THE READS (`7da3ea50f`), two lines of the plan. **The ruling:** A-1169-13, in the plan's §5; PROVISIONAL P-1169-6 for her. **The evidence:** the pin red on the unfixed source ("… failed after 138.820 seconds with 5 issues."), green after ("Test run with 70 tests in 12 suites passed after 122.010 seconds."), a revert for the arm that was green on both trees. **The ladder closed here:** round 2 found no blocker and no major, so no third round was earned; its fixes were checked line by line by the orchestrator (the last section). **Open:** the public paragraph in the residual ledger is one case short and waits for the author's wording.

## The findings, as the reviewer gave them

Round 1's six findings are fixed as disposed. Findings 2, 4 and 5 below are text round 1's fixes left behind. Finding 3 is round 1's ticketed remainder, one sentence short. Finding 1 is new.

**1. `[MINOR]` · `Sources/VariorumMCP/MCPArrivals.swift:33-40`, `Sources/VariorumCore/Queries/ArrivalQueries.swift:152, 178-200`, and A-1169-5 · `why.tag` gives the present name of a tag the waiting note no longer wears.**

Mechanism:
- A `tagged` row stores the tag's id.
- Taking the tag off the note only tombstones the application, and intake does not hear it (`Operations+Tag.swift:506`). The row keeps waiting with its stamp.
- `arrivalTagPaths` then resolves the id to the tag's current path. It never checks that the note, or anything else in reach, still wears the tag.

What goes wrong:
- She tags N, and it rings at book B. She takes the tag off N, takes it out of B's rule, and renames it.
- A client holding only B and N now reads the new name in `why.tag`.
- `list_tags`, built in this same run, leaves that tag out as one nothing in reach wears (A-1169-6). The two listings disagree about whether the tag may be named.
- A deleted tag is named the same way, with `tag_deleted: true`.

A-1169-5 rules "the tag's path now", so the build follows its contract. I found nothing in the plan or the residual ledger that considers this case. The class is close to the ledger's entry 5 (that a word exists as a tag).

Proposed fix, the orchestrator's or hers to choose:
- (a) say `tag` only while the waiting note still wears it or the book's current rule names it, and otherwise the kind alone; or
- (b) keep it and record it in the residual ledger beside entry 5.

If (a), the pin is the sequence above, expecting the new name nowhere in the answer. I expect it red today from reading; I have not run it. If (b), no pin applies.

**2. `[MINOR]` · `notes/mcp-invisibility-residuals.md:22` (entry 7) against lines 7 and 30 · the ledger contradicts itself.** This is a documentation truth finding, so no pin applies.

- **Line 30, the paste-ready public paragraph:** it says hiding fails "in only one kind of moment: when something hidden is in the way of what the AI asked to do". Entry 7 is a plain listing, where the AI asked for nothing that was blocked.
- **Line 7:** it says a hidden thing's "dates" never cross. When she restores a hidden book and that sends a note back to waiting, the row's `waiting_since` is the moment of that restore (`Operations+Reading.swift:844` into `Operations+Ownership.swift:503-507`). Entry 7 mentions the later moment, but only as a sign that the note was once in the book.

Proposed fix:
- Have entry 7 say that `waiting_since` can be the moment something happened to the hidden book.
- Qualify line 7 to match.
- Reword the public paragraph, or flag it for her wording pass. It is hers to place.

**3. `[MINOR]` · `notes/plans/vx-1169-execution-plan.md:230` (ledger 31) · the ticket names one of two false sentences.**

- Ledger 31 covers "Came back while another book owns it".
- `ArrivalsReviewCopy.swift:93` also says "Filed for today — another book owns it". That is false in the same way when the Journal owns its notes and a plain book holds the entry.
- The new pin `aDaysEntryTheJournalCouldNotTakeSaysWhyByTheSameRule`, with `journalOwns: true`, builds exactly that state.
- `BookArrivalsReviewTests.swift:160` pins the sentence, so the fix must move that pin.

Proposed fix: widen ledger 31 to both sentences. The sentence predates this run, so no code change here.

**4. `[NIT]` · `notes/plans/vx-1169-execution-plan.md:669` (P-1169-B3b-2) · a line for her bundle still makes the claim round 1 disproved.** It says entry 7 promises "that the missing `why` marks nothing". Entry 7 no longer says so. Mark the line superseded by P-1169-L1-3 in the ladder record, so her bundle does not carry it.

**5. `[NIT]` · `notes/MCPSpec.md`, THE READS · "A row says no `why` in three cases".** A malformed stored cause is a fourth. The code's own doc says so (`MCPArrivals.swift:7`), and `whySaysTheStoredCause` tests it.

## The reviewer's clean bill

**Round 1's fixes**
- **Finding 1 (the MAJOR).**
  - `isExplained` asks `OwnershipDecision.verdict` over readable memberships only, as `add_note_to_book`'s refusal does.
  - I traced every road that stamps `owned_elsewhere`, `journal_filing` or `wing_mend`: the revival pass and its thirteen call sites, the sync repair, the daily door and the wing mend. Except in the two states the record already lists (F-L1-2, F-L1-3), the amended rule answers what each leaves.
  - The description's wording is true whenever the cause is said. A hidden book cannot cause it to be said.
- **Finding 2.** Every current writer of a live arrival row stamps a cause, so entry 7's new inference is right.
- **Finding 3.** An unknown `after` is dropped and the kind stays.
- **Finding 4.** The question to her now carries the consequence.
- **Finding 5.** Both comments are true, and the caller list is gone.
- **Finding 6.** The order clause matches `ORDER BY rp.created_at, rp.id` and `waitingSince`.
- **The new tests** build real states by the real roads. The narrow-and-revoke arm requires the cause to be shown before it leaves. The record says plainly that the two-store arm was never red on the old tree.
- **The merge of main** brought notes only and needed no conflict resolution.

**The plan's review foci**
1. **R-825:** the new keys and both listings have two-store arms, refusals included. Findings 1 and 2 are the exceptions I found.
2. **One decision each:** `readPlace` and `decide(_:reading:)` are shared with `list_notes`. Listings spend nothing and raise no ask.
3. **Unreadable waiters:** the row, count, tag and proposer all drop, and the cursor resumes only over readable rows.
4. **`list_tags`:** each wearer passes the per-note rule. Another wing's tag is absent, and a gone wing reads as Home's.
5. **References:** no bookmark, path, bytes or page memory is sent, and a `file:` address is withheld.
6. **Deleted comments:** both reads share one predicate, with purge intents fenced.
7. **Existing answers:** each new key appears only with its fact.
8. **Page bound:** I read the first-page placement of `references` and the per-block `deleted_comments`. I did not re-trace `fitPage`; round 1 did.
9. **Gathering count:** one membership function, with the facts read once a call and pinned on statements.
10. **P1:** the tag read is driven by the ids asked, with plan and work pins. `why` costs the note's memberships, and only for the three causes about another book.
11. **Schemas and words:** both schemas are closed, the flags are classified, and both Activity tenses exist.
12. **No writes:** the diff touches nothing under `Operations/`, `Sync/`, `Persistence/`, `Protection/` or `Server/`.

No commit carries a trailer, and the worktree is clean.

**Not verified by the reviewer:** every red, green and revert line in the round 1 record; the whole MCP module at the post-fix code (the plan's ledger 30); the Mac suites (ledger 29), including `TutorialSeeder.swift`'s sentence and its pin, which no finished build had compiled when it read; the Debug door walk.

## Dispositions (the orchestrator's, arbitrated against the spec; same-model round)

| # | Severity | Disposition | What changes |
|---|---|---|---|
| 1 | MINOR | **CONFIRMED, option (a), as A-1169-13.** R-825 decides it: a tag's present name, when the waiting note no longer wears the tag and the asked book's rule no longer names it, is something the client cannot reach, and `list_tags` in this same run already treats it so. A-1169-5's "the tag's path now" did not foresee a tag that has left the note. | **A-1169-13:** on a `tagged` row, `tag` (and `tag_deleted`) is said only while the fact is in the client's reach by another road too — the waiting note still wears that tag, on the note or on a block it places, or the asked book's stored rule names that tag by id (a folded copy reading as its survivor; a deleted tag's term still standing in the rule counts, since `list_books` reads that term's last name). Otherwise the row says the kind alone. The pin first, red on the current tree, by the reviewer's sequence: tag N, it rings at B, the tag comes off N and out of B's rule and is renamed; a client holding B and N finds the new name nowhere in the answer; and the two halves that keep the name (the note still wears it; the rule still names it). The description, MCPSpec's THE READS and the plan's A-1169-5 say so. PROVISIONAL **P-1169-6** for her bundle: the alternative was to keep the name and record it in the residual ledger beside entry 5. |
| 2 | MINOR | **CONFIRMED** for the ledger's own text; the public paragraph is hers. | Entry 7 says that `waiting_since` can be the moment something happened to a hidden book; line 7's sentence about dates is qualified to match. The paste-ready public paragraph is NOT reworded by this run: a line under it says it is one case short since entry 7 and waits for her wording, and the orchestrator puts that to her (her bundle and her questions page). |
| 3 | MINOR | **CONFIRMED.** | Ledger 31 names both sentences ("Came back while another book owns it" and "Filed for today — another book owns it") and the pin the fix must move. The orchestrator's edit in the plan; no code here. |
| 4 | NIT | **CONFIRMED.** | P-1169-B3b-2's line in the plan is marked superseded by P-1169-L1-3. The orchestrator's edit. |
| 5 | NIT | **CONFIRMED.** | THE READS counts the cases as the code's doc does: a malformed stored cause is one of them. |

**Fix protocol.** The round 1 fix implementer, resumed in its own session (it holds this code's context), writes agree or dispute per finding under this table and applies findings 1, 2 and 5: finding 1 with its pin red on the current tree, the others as text. A dispute comes back to the orchestrator before that finding is touched. Findings 3 and 4 are the orchestrator's edits. Then the orchestrator's line-by-line check, written below.

## The implementer's agree or dispute, and what landed

**LIVE STATUS** (a line is flipped in the commit that lands its piece; a claim not yet verified says PENDING)

| # | Finding | Agree or dispute | The pin red on the tree before | The fix | Green after |
|---|---|---|---|---|---|
| 1 | MINOR: a tagged cause names a tag the note has lost (A-1169-13) | AGREE | RED (below) | DONE (`e28d93fcc`) | GREEN (below) |
| 2 | MINOR: the residual ledger against itself (text) | AGREE | none applies | DONE (`4be40171c`) | none applies |
| 5 | NIT: THE READS counts the cases (text) | AGREE | none applies | DONE (`7da3ea50f`) | none applies |
| 3 | MINOR: ledger 31's second sentence | AGREE | none applies | the orchestrator's, in the plan | — |
| 4 | NIT: P-1169-B3b-2's line | AGREE | none applies | the orchestrator's, in the plan | — |

### Step 1 — agree or dispute (each traced in the code, before anything was run)

**Finding 1 — AGREE.** `materializeIntake` stamps the applied tag's id. `removePostTagApplication` tombstones the one `post_tag` row and touches no `reading_post` row. `bookArrivals` then resolves every tagged row's id through `arrivalTagPaths` (a live class, by its path now) or `storedTagNames` (a deleted one, by the path it had) and asks neither the note nor the rule, so `why` says whatever the tag is called today. Under the amended rule the name has two roads, and each has a read already: what the note wears is `Queries.tagsWorn(_:byNotes:)`, the read `list_tags` counts by; what the asked book's rule names is `RuleGrammar.tagIDs(of:)` over its stored rule, the set `list_books` names by path (`MCPBookFacts.facts`), each id read through its fold class by `Queries.resolveTags`. No second spelling of either is needed.

**Finding 2 — AGREE.** `restoreReadingRows` runs `enforceOwnershipAfterRevival` on its own `now`; the pass stamps that moment as `at`; `waitingSince` answers `at` whether or not `why` is said. So where the restored book is beyond reach, `waiting_since` is the moment that book came back from the Trash. A mend's `at` is a sync's moment in the same way. Line 7's "dates" is false for that one case.

**Finding 3 — AGREE.** `ArrivalsReviewCopy.why` says "Filed for today — another book owns it" for every `journal_filing`, and `bellAtDailyDoor` is reached on `noteMemberedElsewhere` too, where the Journal is the one that owns. `BookArrivalsReviewTests` pins the sentence. The plan's ledger 31 names both now; nothing changed here.

**Finding 4 — AGREE.** Entry 7 no longer says that a missing `why` marks nothing. The plan's line is marked superseded; nothing changed here.

**Finding 5 — AGREE.** `ArrivalProvenance.decode` answers nil for a value it can't read, `why`'s first guard then gives none, and `whySaysTheStoredCause` rings such a row ("not json"). THE READS counted three cases and left it out.

### Finding 1: the pin, before and after

- **Red on the unfixed source** (the pins and the arm in the worktree, `Sources/` as committed at `9979a45ee`), `swift test --filter 'MCPListArrivalsServerTests|MCPTwoStoreCatalogServerTests'`: `Test run with 20 tests in 2 suites failed after 138.820 seconds with 5 issues.`
  - `aTagTheNoteHasLostAndTheRuleHasDroppedIsNotNamed`, four issues: the new name in the answer, and the same tag named as deleted once it was.
  - The two-store walk, one issue: a tag renamed beyond reach read by its new name in the store with hidden things and by its old one in the store without.
- **After the fix**, `swift test --filter` over the same twelve suites as round 1's last run (`MCPListArrivalsServerTests`, `MCPNarrowAndRevokeServerTests`, `MCPTwoStoreCatalogServerTests`, `MCPHiddenCauseServerTests`, `MCPServerTests`, `MCPDocsTailTests`, `MCPListWingsServerTests`, `MCPTagDeletionHersAloneTests`, `MCPWireNeutralityTests`, `MCPProviderNeutralityTests`, `MCPArgumentSchemaTests`, `MCPNullIdentifierTests`): `Test run with 70 tests in 12 suites passed after 122.010 seconds.` No test skipped. (One doc comment's cost clause was made exact after this run, before the commit.)
- `aTagTheNoteWearsOrTheRuleNamesIsNamedAsItIsNow` holds the halves that keep the name, so it was green on both trees; the revert below shows it can fail.

### Shown able to fail

One behavioural revert on the committed tree `9a274f48e`, restored with `git restore`, the tree clean after. No revert is in flight.

- **No tag is ever named** (`notesNamingTheirTag` answers nothing): `Test run with 18 tests in 1 suite failed after 20.253 seconds with 7 issues.` Five are the halves that keep the name, each road alone in its own expectation: the note wears it; only a block of it does; only the rule names it; the rule names the survivor of a fold; the rule still names it once deleted. The other two are the suite's standing pins on a tagged row. The other direction, always naming it, is the old tree: the red run above.

### The last run

On the committed code, `swift test --filter 'MCPListArrivalsServerTests|MCPNarrowAndRevokeServerTests|MCPTwoStoreCatalogServerTests'`: `Test run with 22 tests in 3 suites passed after 152.894 seconds.` No test skipped. It ended at 07:08:28 MST. Every run was at background priority with four jobs, so its verdict counts and its seconds do not.

**FINAL CODE COMMIT: `e28d93fcc`** (finding 1). Only this file changed after it.

### What was built, and what is said about it

- **The rule** is `MCPArrivals.notesNamingTheirTag`, asked once a page. The note's half is `Queries.tagsWorn(_:byNotes:)`; the rule's half is `RuleGrammar.tagIDs(of:)` over the asked book's stored rule; both sides are compared through `Queries.resolveTags`. No core file changed. It costs the page's tagged rows, with the tags their notes wear and the blocks they place, and the rule's tag ids.
- **A tag the stored rule only covers is not named by it.** A rule naming `walk` rings a note tagged `walk/alps`; once that tag leaves the note, the rule names `walk` and not it, so the row says the kind alone. That is the ruling's letter ("names that tag by id").
- **The narrow-and-revoke suite gains no arm.** None of its ways out of reach changes this answer: what the note wears and what the asked book's rule names are both in reach whenever the row is listed at all, and the row goes whole when the note or the book does. The property belongs to the two-store walk, whose arm was red on the old tree.
- **`whySaysTheStoredCause`** rang a tagged cause on a note that did not wear the tag, at a book with no rule. The note wears it now, so the row keeps its name by a road.

### Findings of this session

- **F-L2-1 (two further roads the ruling does not name; nothing built).** A client can also read a tag's name from the asked book's `outflow` on `list_books`, or because another note in its reach wears it. A row whose tag is in reach by one of those alone says the kind alone. It leaves a fact out and lets nothing through; A-1169-13 names two roads and those two are built.

### PROVISIONAL wording (her wording pass)

- **P-1169-L2-1**, the description's clause on `tag`: "the tag's path, given while the note still wears the tag or the book's rule names it; with tag_deleted: true, the path it had before the author deleted it".
- **P-1169-L2-2**, the residual ledger's new sentences: line 7's qualification on dates, entry 7's on a hidden book's moment, and the line under the public paragraph, which is itself untouched.

### Mac suites, and what is NOT done

No Mac suite is newly owed; the description changed again, so ledger 29's bundle is to be built at `e28d93fcc`'s code or later. No whole run of the MCP module (ledger 30), no Mac build or suite, no read on the Debug door.

## The orchestrator's line-by-line check of this round's fixes

*Read by the orchestrator on 2026-12-24, 07:10 MST, from the commits' own diffs; nothing was re-run.*

- **Finding 1 (`e28d93fcc`), against A-1169-13.** `MCPArrivals.why` takes `namesTag` and says `tag`, and `tag` with `tag_deleted`, only when it is true; nothing else in the row changed. `MCPArrivals.notesNamingTheirTag` decides it for a page's rows at once (`MCPReadTools`: computed over the page before the row loop, so once a page): the stamped tag id and the ids the asked book's stored rule names (`RuleGrammar.tagIDs(of:)`) are both read through `Queries.resolveTags`, a live or a deleted tag reading as its root and an id that resolves to nothing never naming a tag; a note keeps the name when that root is among the rule's, or among the tags it wears now by `Queries.tagsWorn(_:byNotes:)`, the read `list_tags` counts by, on the note or on a block it places. No second spelling of either read; no core file changed. The worn side compares the worn tag's own id with the stamped id's root: `tagsWorn` returns live tags only (its doc: a retired or deleted tag is worn by nothing), so where a note's application still stands on a retired copy the name is left out — a fact omitted, nothing shown; recorded here, not built around. The description says the rule. The pins: the reviewer's sequence and the deleted form red on the unfixed source ("Test run with 20 tests in 2 suites failed after 138.820 seconds with 5 issues.", the fifth a new two-store arm), green after ("Test run with 70 tests in 12 suites passed after 122.010 seconds."); the pin for the ways that keep the name was green on both trees and its proof is the revert ("… failed after 20.253 seconds with 7 issues."). **As disposed.**
- **Finding 2 (`4be40171c`).** Entry 7 says that the later moment can be a hidden book's; the ledger's opening sentence is qualified for dates and for "one bit"; the public paragraph is untouched and one line under it says it is one case short and waits for the author's wording. **As disposed.**
- **Finding 5 (`7da3ea50f`).** THE READS says four cases, a malformed stored cause among them. **As disposed.**
- **Findings 3 and 4** are in the plan (ledger 31 names both sentences and the pin the fix moves; P-1169-B3b-2 is marked superseded).
- **F-L2-1 (the fix session's own):** a tag's name can also be in a client's reach through the asked book's outflow on `list_books`, or through another readable note that wears the tag; A-1169-13 names neither road, so such a row says the kind alone. Left as ruled: it omits a fact and shows nothing. It rides P-1169-6 to her.
- **Not checked here and still owed:** the whole MCP module at this code, the Mac suites, the walk.

