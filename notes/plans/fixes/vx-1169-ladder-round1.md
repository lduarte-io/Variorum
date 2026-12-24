# VX-1169 — ladder round 1 (findings and dispositions)

**Round 1 of the review ladder for VX-1169 (MCP parity, the reads).** A fresh `opus-reviewer`, `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `vx-1169` and an environment block (the worktree, the machine's rules that night); no account of what was built. It read the worktree at `7c0d75c69` against `origin/main` on 2026-12-24 and ran nothing: builds and tests were paused on the machine for another effort's timed tests while it read. The plan and record it reviewed against is `notes/plans/vx-1169-execution-plan.md`.

**Tally: 0 BLOCKER · 1 MAJOR · 3 MINOR · 2 NIT.** A MAJOR was found, so the fixes earn round 2, with a fresh reviewer.

## FOR A LATER READER

**The mechanism as settled.** One finding was a bug: `list_arrivals` left out an ownership cause in a case where the client could read every book involved. `owned_elsewhere` is stamped on a waiting row whenever that row's own book owns its notes and the note stands in an earlier book, owned or plain; the first rule looked only for another book that OWNS the note. **The fix as built:** the cause is said while the ownership consult (`OwnershipDecision.verdict`), asked over the books the client can read, explains it — `Sources/VariorumMCP/MCPArrivals.swift` (`53f8cd002`); an unknown `after` is no longer passed through (`9979a45ee`); the residual ledger's entry 7 and the code's doc say what a missing `why` can tell a client (`00bbeeb0e`); two comments and one description clause. **The ruling:** A-1169-9 as amended, in the plan's §5. **The evidence:** both pins red on the unfixed source ("… failed after 75.773 seconds with 11 issues."), green after ("Test run with 68 tests in 12 suites passed after 228.635 seconds."); two reverts show the new arms can fail. **Open:** round 2 re-reads these fixes; finding 4 is a sentence added to a question that waits on the author; three things found on the way are tickets at the run's closeout (the plan's ledger 31–33).

## The findings, as the reviewer gave them

**1. `[MAJOR]` · `Sources/VariorumMCP/MCPArrivals.swift:50-57` (with A-1169-9 in plan §5) · an `owned_elsewhere` row loses its `why` even when the client can read every book involved.**

Mechanism:
- `anotherBook(.ownedElsewhere)` is `.owns`, so the cause is said only when a readable book other than the asked one has `owned = 1`.
- Both roads that write this stamp demote only a row whose own book is owned: `Operations+Ownership.swift:503-507` and `Repairs.swift:1035-1055`.
- They do it in two cases. In one, the standing book is another owned book. In the other, the standing book is a **plain** one ("If the standing row is PLAIN, every owned-side row bells instead").
- In the plain case nothing else owns the note, so `why` is always nil, whatever the client can read.
- A-1169-9's premise ("`owned_elsewhere` … another book owns the note") is therefore wrong for that case. A-1169-5 says `why` is what her row says, and her row does say a cause there.

This is a real state, not a contrived one. `Phase13iRepairTests.aLaterOwnedClaimOverAMemberedNoteDemotesToAnArrival` pins it in core.

Why the suite missed it:
- `whySaysTheStoredCause` rings `.ownedElsewhere` at a plain asked book, which no road produces.
- `aCauseThatNamesAnotherBookIsSaidOnlyWhenThatBookIsInReach` builds only the owned-beside-owned case.

Impact: an answer with a fact missing. Nothing leaks and nothing false is said.

Red-on-old pin, expected from reading and not run:
1. Add note N to a plain book P, then delete P.
2. Make book C owned and add N to it.
3. `restoreReading(P)`. C's row is now an arrival stamped `owned_elsewhere`.
4. A client with the wing grant calls `list_arrivals(C)` and expects `why.kind == "owned_elsewhere"`. Today the key is absent.
5. The other half: with P out of reach, there is still no `why`.

Proposed fix:
- Treat the cause as explained when a readable book owns the note, **or** when the asked book is itself owned and a readable book holds the note.
- `journal_filing` can meet the same case if the former daily Journal is owned, so give it the same rule.
- The description's gloss "(another book you can read owns it)" then needs rewording, for example "it also lives in another book you can read, and one of the two owns its notes". MCPSpec's THE READS and A-1169-9 need the same change.
- Her own row's words, "Came back while another book owns it" (`ArrivalsReviewCopy.swift:95`), are false in the plain case. That predates this run, so it is a ticket.

**2. `[MINOR]` · `notes/mcp-invisibility-residuals.md` entry 7, and `MCPArrivals.swift:20-23` · "so the missing key marks nothing" and "so the absence says nothing" are not true.**

Mechanism:
- Every road that writes an arrival now stamps a cause: intake, proposal, daily door, revival pass, both sync repairs and the wing mend.
- So a row whose `waiting_since` is later than that build, and which has no `why`, cannot be "a row from before causes were stamped".
- Its cause is one of the three about another book, and no book the client can read explains it. (An unknown kind or a malformed value would also do it.)

The bit revealed is the class already accepted in entry 2, so I do not ask for a wire change. But this ledger is the text her public copy is checked against, and P-1169-4 is about to be put to her on this wording.

Proposed fix: say what the absence can tell a client, in entry 7, in the code doc and in P-1169-4's text. For example: "on a row that began waiting recently, a missing `why` can tell the client that another book, beyond its reach, is the reason; never which." No pin applies; this is a documentation truth finding.

**3. `[MINOR]` · `MCPArrivals.swift:43` · an unknown `after` on a `catchup` row is passed through raw.**

- `after` is an open string, exactly as `kind` is, and `decode` accepts any value.
- Her row says only "Caught up when the book resumed collecting" for a value it does not know (`ArrivalsReviewCopy.swift:77-83`).
- The wire sends the stored word, although the description lists a closed set of four. A-1169-10's reasoning (a later version's word may speak of a book beyond reach) applies unchanged.
- Red-on-old pin: a `catchup` row whose `after` is `"moved_in"` should answer `{"kind":"catchup"}`. Today it answers the word too.
- Proposed fix: say `after` only when `CatchUpCause(rawValue:)` knows it.

**4. `[MINOR]` · plan §11, question 3 (P-1169-1) · the question to her leaves out the consequence that matters.**

- A `reason` is up to 500 characters of another client's own prose, delivered verbatim.
- Client A, with a wing grant, can propose a note with the reason "pairs with ‹a note client B cannot read›". Client B, holding only the book and the proposed note, then reads that title.
- The residual ledger says a hidden thing's name never crosses "in any answer".
- Comments already carry the same risk, so I do not call the build wrong.
- Proposed fix: put this in the question before she answers it. If (a) stands, record it in the ledger. This is a product call, so no pin.

**5. `[NIT]` · comments this run's own measurement or code leaves false.**

- `MCPReadTools.swift:1246`: "The ORDER is ∝ the book (the gathering listing's own class)". A-1169-12 (3) established that a gathering's listing costs the library's notes.
- `MCPGrantAuthority.swift:87-93`: `ReadPlace` names the tools that read a place by its book id as `list_notes`, `search` and `show_in_app`. `list_arrivals` now does too, and it refuses a gathering in words. Drop the caller list.

**6. `[NIT]` · `MCPToolCatalog+Arrivals.swift` · "in the order they arrived".**

Rows sort by `reading_post.created_at`, while a demoted row's `waiting_since` is the later moment of its demotion. A demoted note can therefore lead the list with a newer `waiting_since` than the rows after it. It is her review's order, so only the sentence needs a clause.

## The reviewer's clean bill, by the plan's review foci

1. **R-825.** The unreachable refusals reuse the existing shape. The new keys and both listings have two-store arms, and unreachable targets have refusal arms. Findings 1 and 2 aside, I found nothing else hidden that shows.
2. **One decision each.** `list_arrivals` uses `readPlace` and `decide(_:reading:)`, as `list_notes(book_id:)` does. Both listings are non-consuming and raise no ask. `read_note`'s decision and once spend are unchanged.
3. **`list_arrivals` and unreadable waiters.** The row, the count, the tag and the proposer all drop. The cursor resumes only over readable rows.
4. **`list_tags`.** Each wearer passes the per-note rule. A tag of another wing is left out, a gone wing reads as Home's, and `tagsWorn` is pinned equal to the tag filter's rule over a matrix of states.
5. **References.** No bookmark, path, bytes or page memory is sent. Her Mac add door trims the address and names the link by its host, so the `file:` check holds there.
6. **Deleted comments.** The many-block read and the panel's read share one predicate, with purge intents fenced.
7. **Existing answers.** The new keys are present only with their fact. I compared the old and new `list_books` line by line and found them equivalent. The implementer's two 32-answer files are byte-identical (`cmp`).
8. **Page bound.** `references` and `deleted_comments` are both weighed by `fitPage`. The text form's path is untouched.
9. **Gathering count.** One membership function, no second derivation. `create_gathering` uses the same count.
10. **P1.** `tagsWorn` and the comment fold are driven by the ids asked, with plan pins. `list_arrivals`' cost is now stated correctly.
11. **Schemas and words.** Both schemas are closed, the flags are classified for U+0000, and both Activity tenses exist with no tool id shown.
12. **No writes.** No operation changed, and only the Activity line is written.

I also checked the shared-helper moves (`wingsInOrder`, `noteIDs`, `archiveFence`, `forEachReadable`, `narrowCandidates`): each keeps its old SQL and order. New cursors handed to `list_notes` answer stale. No commit carries a trailer.

**Not verified by the reviewer:** every "red before, green after" claim and every result line in the record (read, not re-run); the whole `VariorumMCPTests` module had no green line at the tip it read (it has one since: see the plan's ledger 28); `TutorialSeeder.swift`'s new sentence and its pin had never been compiled (the pin's phrases match the descriptions by eye); the Debug door walk is still owed.

## Dispositions (the orchestrator's, arbitrated against the spec; same-model round)

| # | Severity | Disposition | What changes |
|---|---|---|---|
| 1 | MAJOR | **CONFIRMED.** The orchestrator read `Operations+Ownership.swift`'s revival pass: a later row whose own book is owned is demoted and stamped `owned_elsewhere` whether the standing row's book is owned or plain. A-1169-9's premise covered only the first case. | **A-1169-9 is amended:** a cause about another book is said only while a book the client can READ explains it — (i) a readable book other than the asked one owns the note, or (ii) the asked book itself owns its notes and a readable book other than the asked one holds the note; the same rule for `journal_filing`; `wing_mend` unchanged (a readable book holds it). Otherwise no `why`. The pin first, red on the current tree, by the reviewer's five steps (both halves: the standing plain book readable → the kind is said; out of reach → no `why`). The description's gloss, MCPSpec's THE READS and the plan's A-1169-9 reworded to the amended rule. Her own row's sentence for the plain case is a ticket at the closeout, not this run's change. |
| 2 | MINOR | **CONFIRMED** (a truth finding; no pin applies). | Entry 7 of `notes/mcp-invisibility-residuals.md`, the doc in `MCPArrivals.swift` and P-1169-4's text say what a missing `why` can tell a client: on a row that began waiting after causes were stamped, that another book beyond its reach is the reason, never which; or that the stored cause is one this build does not know. No wire change. The line for her on the questions page is corrected the same way. |
| 3 | MINOR | **CONFIRMED** (A-1169-10's reasoning applies unchanged). | `after` is said only when this build knows the word. Pin first, red on the current tree (`after: "moved_in"` answers `{"kind":"catchup"}`). MCPSpec's THE READS says so. |
| 4 | MINOR | **CONFIRMED.** | The question to her (plan §11 question 3; her questions page) now says that a reason is the proposing client's own prose, up to 500 characters, and can name something the reading client cannot otherwise see, as a comment can. If she keeps (a), the residual ledger records it. The orchestrator's edit; no code. |
| 5 | NIT | **CONFIRMED**, both. | The cost comment at `MCPReadTools` corrected to what the measure shows; `ReadPlace`'s doc drops its list of callers (CLAUDE.md's comment rule: no caller inventories). |
| 6 | NIT | **CONFIRMED.** | The description says the rows come in the order they first arrived at the book, and that a row sent back to waiting later keeps its place while `waiting_since` says when it was sent back. The order itself stays her review's. |

**Fix protocol.** A fresh implementer (every session of the run ended past 500k tokens) reads the findings above, writes agree or dispute per finding under this table, and applies the confirmed ones: finding 1 and finding 3 each with a pin red on the current tree, the others as text. A dispute comes back to the orchestrator before that finding is touched. Then round 2, a fresh reviewer.

## The implementer's agree or dispute, and what landed

**LIVE STATUS** (a line is flipped in the commit that lands its piece; a claim not yet verified says PENDING). Builds and tests were paused on this Mac until 05:05 MST; the text fixes landed before that, the code after.

| # | Finding | Agree or dispute | The pin red on the tree before | The fix | Green after |
|---|---|---|---|---|---|
| 1 | MAJOR: an `owned_elsewhere` row beside a plain book says no `why` | AGREE | RED (below) | DONE (`53f8cd002`) | GREEN (below) |
| 3 | MINOR: an unknown `after` passed through | AGREE | RED (below) | DONE (`9979a45ee`) | GREEN (below) |
| 2 | MINOR: what a missing `why` can tell a client (text) | AGREE, and the disposition's list is two readings short (F-L1-1) | none applies | DONE (`00bbeeb0e`) | none applies |
| 5 | NIT: two comments | AGREE | none applies | DONE (`4d418250d`; with finding 2's doc, `Tools/comment-only`: YES, 3 files) | none applies |
| 6 | NIT: the description's order clause | AGREE | none applies | DONE (`ab2a640d6`), compiled and read by the suites | GREEN, with finding 1's run |
| — | `notes/MCPSpec.md`'s THE READS brought level; the audit and the guide checked | — | — | DONE (`1a9b61abd`), level with the code since findings 1 and 3 landed. The audit and the guide were read: no sentence there is made false, and the guide's pin on this description's words is untouched by the new clause (read by hand) | — |
| 4 | MINOR: the question to the author | AGREE | none applies | the orchestrator's | — |
| — | The comment pass; the touched suites with the two-store walk and the narrow-and-revoke suite, last | — | — | DONE | GREEN (below) |

### Step 1 — agree or dispute (each traced in the code, before anything was run)

**Finding 1 — AGREE.** The mechanism, traced:

- `MCPArrivals.why` asks `anotherBook(.ownedElsewhere)`, gets `.owns`, and keeps the cause only where `Queries.noteMemberships(…, excluding: the asked book)` holds a row with `owned = 1` in a book the client reads.
- `enforceOwnershipAfterRevival` ranks the note's live member rows by `created_at, id`, and demotes and stamps every LATER row whose own book is owned, whatever the first row's book is: the plain case is its own `else` arm ("a plain row beside a plain standing row" is what it skips), so the owned row beside a plain standing one is stamped too. `Repairs.repairOwnedExclusivity` has the two cases as two branches and stamps both.
- In the plain case nothing but the asked book owns the note, so the filter is empty whatever the client reads, and `why` is always absent.

*Every road that stamps the three kinds, and the arm of the amended rule that answers the state it leaves* (arm i: a readable book other than the asked one owns the note; arm ii: the asked book owns its notes and a readable other book holds the note):

| Road | The state it leaves | Arm |
|---|---|---|
| `enforceOwnershipAfterRevival` → `owned_elsewhere`; its thirteen call sites (the restores, the undos and the redos) all end on it or write nothing after it that moves a membership or an owned flag | the asked book owned; the standing book owned | i, and ii |
| the same | the asked book owned; the standing book plain | ii alone (the finding) |
| `Repairs.repairOwnedExclusivity` → `owned_elsewhere` (read, not changed) | the same two | the same |
| `bellAtDailyDoor` → `journal_filing`, reached only on the ownership consult's refusal | the Journal plain, another book owns the note (`noteOwnedElsewhere`) | i |
| the same | the Journal itself owned, the note in any other book (`noteMemberedElsewhere`) | ii (with a plain holder, ii alone) |
| `BookWingMend` → `wing_mend` | the note a member of the anchor book | unchanged: a readable other book holds it |

The three rows of `owned_elsewhere` and `journal_filing` are the ownership consult's own table, `OwnershipDecision.verdict(targetOwned:note:)`: a plain target refuses a note owned elsewhere, an owned target a note membered elsewhere. So the amended rule is that one verdict, decided over only the books this client reads — which is what `add_note_to_book`'s refusal already does (`MCPHiddenCause`, A-809-4) — and it is built as that call, not as a second spelling of the two arms.

*States neither arm explains with everything readable:* two, both reported to the orchestrator and neither built around — what stands after the reason has gone (F-L1-2), and one the sync repair can stamp beside a gathering's leftover row (F-L1-3, read in the code, not run).

**Finding 2 — AGREE.** Every writer of a live arrival row stamps a cause today: `materializeIntake` (tagged, starred, rule_edit, backfill, catchup), `proposeNoteToBook`, `bellAtDailyDoor`, `enforceOwnershipAfterRevival`, the two repairs and the wing mend; the un-bind's flip and the frozen loser's are tombstones, never listed. So on a recent row the missing key is not "a row from before causes were stamped", and both sentences are false as they stand. The disposition's list of what it can mean is two readings short (F-L1-1).

**Finding 3 — AGREE.** `ArrivalProvenance.after` is an open `String?`, `decode` takes any value, and `why` copies it. Her row reads it through `CatchUpCause(rawValue:)` and says "Caught up when the book resumed collecting" for a word it does not know.

**Finding 4 — AGREE.** `propose_notes_to_book` takes a reason of up to 500 characters (`ArrivalProvenance.reasonCap`), stored as sent, and `why` answers it whatever client asks. Nothing on this door reads the words, so they can hold a title the reading client cannot see, as a comment's can. The orchestrator's edit; nothing changed here.

**Finding 5 — AGREE, both.** `bookListing`'s doc puts a book's order in "the gathering listing's own class"; the measure (A-1169-12) showed a gathering's listing costs its assembly, the library's notes and not its own size, so the two are not one class. `ReadPlace`'s doc lists three callers; the code has eight call sites, `list_arrivals` among them, which refuses a gathering in words.

**Finding 6 — AGREE.** `bookArrivalRowsSQL` orders by `rp.created_at, rp.id`; `waitingSince` reads a demotion's `at`. A demoted row's `created_at` is the day the note was filed in the book, so it stands among the arrivals of that day with a later since-when.

### Findings of this session

- **F-L1-1 (what a missing `why` can also mean; for finding 2's text).** Besides the two the disposition names: (a) the book that was the reason has let the note go since, or stopped owning its notes (F-L1-2), so nothing explains the row any longer whoever asks; (b) a row an older copy of the app wrote and sync brought here, unstamped. Neither can be told from the hidden book by the client. And one thing makes the inference stronger, not weaker: a row sent back to waiting keeps its old place in the list while its `waiting_since` is the later moment, so a client that compares neighbours can tell a sent-back row from a fresh one even where `why` is missing. It is the same one bit (something keeps this note waiting), never which book. The text says all of it.
- **F-L1-2 (the reason gone; reported, not built around).** The stamp is a fact of a moment. Afterwards the standing book can let the note go, go to the Trash, or stop owning, and the asked book can stop owning; the row still waits with its stored word, and neither arm explains it even with everything readable. The rule as amended says the cause "only while" a readable book explains it, so the row then carries no `why`, while her own row goes on saying the stored cause. That is A-1169-9's letter and it was so before the amendment; it is recorded because nothing said it. One such end is pinned: the asked book stops owning, and the row says no cause to a client that reads both books.
- **F-L1-3 (a stamped state no book explains; read in the code, NOT run; `Sync/`, so nothing is changed here).** The local pass reads members of BOOKS only (`r.kind = 'book'`), and `repairOwnedExclusivity`'s query has no such clause. If one device un-binds a book into a gathering while another files a note into it, the merge leaves a live member row on a gathering, which holds nothing on every surface; a later claim by an owned book would then be demoted beside it, and the note would wait at that book's Arrivals as `owned_elsewhere` while no book holds it. For the orchestrator: a ticket, its first step a two-client test.

### The pins, before and after

- **Red on the unfixed source** (the pins of findings 1 and 3 in the worktree, `Sources/` as committed at `517456de6`), `swift test --filter 'MCPListArrivalsServerTests|MCPNarrowAndRevokeServerTests'`: `Test run with 18 tests in 2 suites failed after 75.773 seconds with 11 issues.`

  - Finding 1: `aNoteThatStandsInAPlainBookSaysWhyItWaitsAtABookThatOwnsItsNotes` (one issue: no `why` with the plain book readable), `aDaysEntryTheJournalCouldNotTakeSaysWhyByTheSameRule` for a Journal that owns its notes (one issue; its other half, a plain Journal beside an owned book, was green, as arm i always was), and the new arm of the narrow-and-revoke suite in all four ways out of reach (eight issues, all of them the "shown before" half).
  - Finding 3: `aResumeThisBuildDoesNotKnowIsNotSaid` (one issue).
- **After finding 1's fix**, the same command: `Test run with 18 tests in 2 suites failed after 71.298 seconds with 1 issue.` The one issue is finding 3's pin, still red. (Two long lines were re-wrapped after this run, with no word changed.)
- **After finding 3's fix**, `swift test --filter MCPListArrivalsServerTests`: `Test run with 16 tests in 1 suite passed after 23.857 seconds.`
- The two-store walk's new arm (an owned book whose waiter a hidden plain book holds) is no red-on-old pin: the old rule said nothing there either. The reverts below show it can fail.

### Shown able to fail

Two behavioural reverts of `Sources/VariorumMCP/MCPArrivals.swift` on the committed tree `a06ac029b`, one after the other, each restored with `git restore`; the tree clean after. No revert is in flight.

| Revert | Red | The run's own line |
|---|---|---|
| any other book explains the cause, read or not | 11 issues: the "beyond reach" halves of the wire suite's three pins on such causes (5); the narrow-and-revoke suite's comparison after, once in each of the four ways out (4); two arms of the two-store walk, the hidden owned book's and the new one, a hidden plain book's (2) | `Test run with 20 tests in 3 suites failed after 269.713 seconds with 11 issues.` |
| the asked book is always taken to own its notes | 1 issue: the plain-book pin's last half, once the asked book has stopped owning | `Test run with 16 tests in 1 suite failed after 59.987 seconds with 1 issue.` |

### The last run

`swift test --filter` over twelve suites on `a06ac029b` (`MCPListArrivalsServerTests`, `MCPNarrowAndRevokeServerTests`, `MCPTwoStoreCatalogServerTests`, `MCPHiddenCauseServerTests`, `MCPServerTests`, `MCPDocsTailTests`, `MCPListWingsServerTests`, `MCPTagDeletionHersAloneTests`, `MCPWireNeutralityTests`, `MCPProviderNeutralityTests`, `MCPArgumentSchemaTests`, `MCPNullIdentifierTests`): `Test run with 68 tests in 12 suites passed after 228.635 seconds.` No test skipped. Every run of this session was at background priority with four jobs, so its verdict counts and its seconds do not.

**FINAL CODE COMMIT: `9979a45ee`** (finding 3). Only this file changed after it.

### What was built, and what the arms can and cannot hold

- **The rule** is one call, `OwnershipDecision.verdict` over the readable memberships alone, in `MCPArrivals.isExplained`. The whole of the amended A-1169-9 is that call; `wing_mend` keeps its own line.
- **`whySaysTheStoredCause`** rang `owned_elsewhere` at a plain book, which no road stamps. Its asked book now owns its notes, as its owner does, so every kind it rings stands in a state a road leaves. The plain asked book beside an owned one, which the daily door does leave, is the `journal_filing` pin's second half.
- **The narrow-and-revoke arm** (`explainingBookArms`): the explaining book leaves by its own grant revoked, by the wing grant revoked, by the wing grant narrowed, and by the Private mark. The waiting note is read by a per-ask grant, because a Private holder fences the note as well: with no such grant the note leaves with the book, which the suite's note arms already hold.
- **What CAN differ, plainly.** Byte-identity holds against a store where the book never existed and the same row waits. It cannot hold against that store's natural history: had the book never been, the note would be IN the owned book and nothing would wait. So that the row stands there, and its since-when, do depend on the hidden book. That is entry 7's one bit; what the pin holds is that nothing more is left, no cause and no name.

### PROVISIONAL wording (her wording pass)

- **P-1169-L1-1**, the description's two ownership causes: `"owned_elsewhere" (it is in another book you can read, and one of the two books owns its notes, so it can't be in both); "journal_filing" (a day's entry filed here that waits for that same reason)`.
- **P-1169-L1-2**, the description's order clause: "in the order they came to the book", and on `waiting_since`, "a note that was in the book and was sent back to waiting keeps its place, and this says when it was sent back". The disposition said "first arrived"; a note dismissed and rung again stands on a new row, so "first" would be false for it.
- **P-1169-L1-3**, the residual ledger's entry 7: what a missing `why` can tell a client, and why the client can't be certain.

### Mac suites

None newly owed. The description changed, and the two suites that read it, `TutorialMCPChapterTests` and `DataSafetySearchIndexTests`, are on ledger 29's list already. That window's bundle is to be built at `9979a45ee`'s code or later, not at `94af30790`.

### NOT DONE

No whole run of the MCP module, no Mac build or suite, no read on the Debug door. F-L1-3 was read and not run. The plan's A-1169-9 text and the questions page are the orchestrator's.
