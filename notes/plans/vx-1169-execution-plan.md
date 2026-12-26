# VX-1169 — MCP parity: the reads (execution plan and running record)

**Ticket: VX-1169 (umbrella run) · Branch: `vx-1169-mcp-parity-reads` · Worktree: `~/dev/variorum-vx-1169` · the Pro · Shape: /run-phase**

**STATUS: CLOSED 2026-12-24 — PR #93 carries the run to `main` (1.7 was released the same day). The umbrella ticket VX-1169 stays open: VX-146's write half waits on her (§11, question 1), and VX-1433 holds what the independent product read asked for before the next release (§13).** Cast: Fable orchestrated; a fresh `opus-implementer` per session; a fresh `opus-reviewer` per ladder round; the stage holder was the session `dec23-stage`.

## FOR A LATER READER

*Written when the build and the ladder had closed, completed at the closeout (2026-12-24); the second walk added 2026-12-25.*

**What the run built.** Reads only: no operation changed and no row is written but Activity's. An AI client can now ask for what the author can see in six places. **On `list_notes` and `list_books` rows:** `starred: true` (VX-1065; `MCPReadTools`). **On `read_note`:** `locked: true` per take, tray takes too, and `sealed: true` per note (VX-1065; `MCPNoteStructure`); `with_references` — a note's references by id, kind, name and, for a link, its address, never a bookmark, a path or file bytes, a `file:` address left out, 200 at most (VX-146, the read); `with_deleted_comments` — her panel's fold, with the id `restore_comment` takes (VX-148; `Queries/CommentQueries`). **Two listings:** `list_arrivals` — the waiting notes at a book that the client can read, each with since-when and why (VX-1064; `MCPArrivals`, `MCPToolCatalog+Arrivals`); `list_tags` — the tags the notes in reach wear, with a count, never the wing's whole vocabulary (VX-1066; `MCPToolCatalog+Tags`, `Queries/TagUsageQueries.tagsWorn`). **And two that add nothing to ask for:** `list_wings`' description no longer names a partial list of tools, held by a catalog walk (VX-1067); `list_books` asks the grant facts once a call (VX-1137). Canon home: `notes/MCPSpec.md`'s last bullet, THE READS; the residual ledger's entry 7; the parity audit's reads rows closed; the guide's lesson 3, one sentence.

**The rulings that matter (§5).** A-1169-9 as amended — a cause that is a fact of another book is said only while a book the client can read explains it (the ownership consult asked over readable books). A-1169-10 — a kind this build does not know is not said. A-1169-11 — a tag counts only within the wearing note's own wing. A-1169-12 — VX-1137's cheaper counting form was measured at 6% or less of the count's work and NOT built; the door's once-a-call fix was built instead; the large cost is the tag rule's own query, left for her (§11, question 4). A-1169-13 — a tagged cause names its tag only while the note still wears it or the book's rule names it. Each is PROVISIONAL for her where §5 says so.

**The evidence that matters.** Headless: every wire suite red before its fix and green after (§10, per session); the narrow-and-revoke suite (§13, O-1) green at once on every arm that was not itself a ladder fix; the whole MCP module at `94af30790`, "✔ Test run with 1015 tests in 175 suites passed after 29.900 seconds.", and at the final code `e28d93fcc`, "✔ Test run with 1020 tests in 175 suites passed after 41.679 seconds." The Mac window for batches 1 and 2: "✔ Test run with 441 tests in 51 suites passed after 43.495 seconds." The second window, 56 suites on the final code: "✔ Test run with 497 tests in 56 suites passed after 89.810 seconds." The ladder: two rounds of `opus-reviewer` — 0 BLOCKER · 1 MAJOR · 3 MINOR · 2 NIT, then 0 · 0 · 3 · 2 — every finding confirmed and fixed, round 2's fixes checked line by line (`notes/plans/fixes/vx-1169-ladder-round1.md`, `-round2.md`). The measure for VX-1137, before and after, by the database's own counters (§10, session 3a). The Debug door walk from a narrow grant, then narrowed and revoked: every line W0–W7 GREEN (§10, the walk's result; its answers read by the orchestrator). A second short walk on 2026-12-25 (§10): a tagged cause, a cause of another book with that book shared and not, and a real assistant asked about an empty Arrivals; every step as the contracts say. The final code commit is `e28d93fcc`. The whole package once on the final code: "━ Test run with 4819 tests in 677 suites passed after 271.759 seconds with 15 known issues." and "✔ Test run with 1020 tests in 175 suites passed after 40.888 seconds." Compiled for release: the package ("Build complete! (1,020.16 sec)") and the Mac app by its archive step alone, unsigned ("** ARCHIVE SUCCEEDED **"); the phone's test build ("** TEST BUILD SUCCEEDED **"). The independent product read: the outcome holds in part, and the merge may go ahead once the merge gate is green (§13). The merge gate, the whole Mac target in four parts with the test app in front: the first run read RED by one name and is not called green — macOS's Phone app took the front from the test app for five seconds in part 4, so the in-front road's own close test failed (`ActiveHostCloseTests/aRunAskedToBeActiveWasActiveFromTheHoldToHere()`); no other test failed. Part 4 was run again, the tool's own road for a part whose app lost the front: "━ Test run with 1816 tests in 300 suites passed after 706.248 seconds with 1 known issue.", "verdict: held the front". The check over the four parts: "IN 4 PARTS, tree 1b91b720c (clean): 7227 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7193 of at least 7193 (1806 + 1791 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 0, known issues 16; thin margin: none; VERDICT: GREEN (0) — part 4 was run again: part-4.aside-1 lost the front". The one test the in-front road skips, `TagColorEscapeTests/escapeAddressedToThePopoversOwnWindowAbandonsTheDraft()`, ran with its suite in a normal host beside the gate, on the same tree and products (16:37): "✔ Test run with 4 tests in 1 suite passed after 3.627 seconds." (executed 4, passed 4, skipped 0; that test by name: passed).

**Open items.** Four questions wait on her (§11; QUESTIONS #304): VX-146's write half (so VX-146 and the umbrella stay open), the riders, what an Arrivals row shows one AI client of another (every cause that carries a client's name, not proposals alone), the tag rule's cost. Her bundle: the PROVISIONAL calls P-1169-1…6 and the sessions' own, and the residual ledger's public paragraph, which is one case short and hers to word. Tickets from what was found on the way: §9's rows 16, 21, 23, 26, 31, 32, 33, 34. Objections O-1 and O-2 (§13) were closed by the independent product reader. Its own five, read-1 to read-5 (§13), are VX-1433, to be settled before the next release; read-4 and read-5 were walked on 2026-12-25 (§10, the second walk's result) and wait for a reader to close them; read-2's ledger entry is written; read-1 and read-3 wait on her answers. This run closes none of the five.

## 0. Kickoff message (a fresh session starts here)

> You are working on VX-1169 — MCP parity, the reads — in `~/dev/variorum-vx-1169` on `vx-1169-mcp-parity-reads`. Read, yourself and in full, before touching code: `CLAUDE.md` and its loaded canon; this file (`notes/plans/vx-1169-execution-plan.md`) §1–§8 whole and your batch's part of §5 twice; `notes/MCPSpec.md` whole; `notes/SessionResiliencyProtocol.md`; `notes/SurfaceContracts.md` "Doors to the outside", the MCP door bullet. Then the code §4 names for your batch. §9's ledger says what is done and §10's LIVE STATUS says where your batch stands — verify both against `git log` before relying on them. Her rulings and the contracts in §5 are settled; a constraint you find that a contract did not foresee comes back to the orchestrator before you build around it. §7's environment rules bind you from the first command. Your batch is named in the message that carries this kickoff.

## 1. What this effort is

One of four umbrellas cut from VX-1046 (MCP parity) at her word, 2026-12-03 ("i want you to split 1046 into 4 umbrellas"). Her Nov 24 ruling on the parity tickets stands: "agreed, put these into todo though. they are important to get done soon." (`notes/plans/vx-1045-nov-24-sitting.md`). Her word on the order, 2026-12-03: "i will do 1167 and 1169 after that." Both named prerequisites have merged: VX-1168 (PR #58) and VX-1162.

**This cut: what she can see that a read-rung client cannot ask for.** Members, by the SUB-ISSUE listing read on the live board at kickoff (seven):

| Member | What a client gains | Audit row (`notes/plans/vx-981/mcp-parity-audit.md`) | Batch | Evidence that closes it |
|---|---|---|---|---|
| VX-1065 | whether a note or a book is starred, a take is locked, a note is sealed | reads 3, 4 | 1 | the read proven on the Debug door |
| VX-146 | a note's references (names, kinds, URLs — never file bytes) | reads 9 | 1 | the read proven on the Debug door |
| VX-148 | a note's deleted comments (her panel's fold) | reads 10 | 1 | the read proven on the Debug door |
| VX-1064 | what waits at a book's Arrivals, why, and since when | reads 2 | 2 | the read proven on the Debug door |
| VX-1066 | the tags the notes in its reach wear | reads 14 | 2 | the read proven on the Debug door |
| VX-1137 | (nothing new to ask for) `list_books` spends less to count a gathering's notes | the VX-1085 ladder's recorded arm | 3 | the count's cost measured, before and after |
| VX-1067 | (nothing new to ask for) `list_wings`' description no longer names only some of the tools that take a wing id | "Found while auditing", item 2 | 3 | the corrected description read on the Debug door, and its pin |

**VX-146 is wider than this cut.** At the Nov 24 sitting she ruled the audit's act row 15 with the rest ("c3 - agreed, put these into todo though."): VX-146 "widens from reading references to URL references written on the wire (attach at write new; remove and reorder at edit). A file reference stays hers". This umbrella is the reads, so batch 1 builds the READ. The write half is put to her at kickoff (§11, question 1): built here as a fourth batch, or seated as its own ticket. Until she answers, VX-146 does not close.

**Beside its siblings.** VX-1167 (takes and what a block carries) follows in this lane after this run and adds fields to `read_note`'s answer too; whichever merges later merges main in and re-runs the read-shape and page-budget suites. Every parity umbrella adds to the one tool catalog, `notes/MCPSpec.md` and the guide's MCP chapter, so merges serialize. This run **adds** lines and keys and renames no shared symbol; a rename that proves necessary is reported to the orchestrator before it is typed.

**Surfaces.** The MCP door's read tools (`Sources/VariorumMCP/MCPReadTools.swift`, `MCPNoteStructure.swift`, the tool catalog), the `Queries/` reads beside them, `MCPPaneCopy`'s Activity words, `notes/MCPSpec.md`, the guide's MCP chapter. No `Sync/`, custody, schema or editor-seam line. A local-only table or column, should one turn up, is told to `dec23-stage` before a migration number is taken.

**Riders offered to her at kickoff (§11, question 2):** VX-1347 (her call: should `list_wings` follow her wing order) with VX-1356 (the words and comments that still say "switcher order"), and VX-1301 (MCPSpec, the door and its comments disagree in four small places). Not offered: VX-1369 waits on her call on P-1323-D3; the other open Low and Medium MCP tickets are writes, connection behaviour or the site.

**Preflight read by the orchestrator (2026-12-23):** CLAUDE.md and its loaded canon; the master plan's in-flight table and latest closeout; `notes/plans/workflow-transition-2026-10-06.md`; `notes/SessionResiliencyProtocol.md`; `notes/MCPSpec.md` whole; `notes/SurfaceContracts.md` "Doors to the outside"; the parity audit whole; the Nov 24 sitting record's parity rulings; the VX-1168 plan's §0–§9 (the sibling's principles, traps and ledger); the seven members and VX-1167 on the live board. Not read whole, and said here: `notes/TICKETS.md` (its MCP lines and every open MCP ticket, the snapshot of 23:04 the same night), `notes/QUESTIONS.md` (1.2 MB: its head, the index from #260, #262's P-809-9, #278 and #293 with their addenda). `notes/SyncSpec.md` and `notes/OperationContracts.md` were not read: this run changes no `Sync/` line, no schema and no operation, and either is read in full before any change that would.

## 2. Her rulings that bind this run

- **R-13nb-14** — within a grant's scope and rung the wire exposes the full model; an exclusion needs an affirmative reason.
- **R-825** — every answer is a pure function of what the client can reach; hidden and missing answer one byte-identical shape; nothing names or counts anything beyond reach.
- **The Nov 24 sitting** — each member here is a ticket she ruled; judging a book's Arrivals (add, dismiss) stays hers (QUESTIONS #278, the stated exceptions); the wing's whole tag vocabulary stays her open question (P-809-9's remainder) and is not built here.
- **R-1186-8, R-VX184-2** — untouched: no road here deletes a tag or writes Private, Seal or Own.

Rulings this run asks for are in §11 and land here, in her words, when she answers.

## 3. Binding principles (the door's standing law, restated as checks — `notes/MCPSpec.md` is the text)

- **G-1 — reads only.** No tool here writes a row but its own Activity line, and no operation changes. A member that would need a write comes back to the orchestrator.
- **G-2 — every answer is a pure function of what the client can reach (R-825).** A listing lists only what the client can read, counts only what it lists, and says the fixed beyond-reach sentence where its family does. Hidden and missing answer one byte-identical shape. Every new tool, and every new key, adds its arms to `Tests/VariorumMCPTests/MCPTwoStoreCatalogArms.swift`: the answer must not differ between a store where hidden things exist and one where none do.
- **G-3 — one decision, the existing one.** Each read is decided by the function that decides its nearest existing read (`read_note`'s own decision; `list_notes(book_id:)`'s for a book; the wing listing's for a wing), spending or not spending a once grant exactly as that read does. No second rule.
- **G-4 — new keys carry facts only.** A key added to an existing answer appears only when it carries a fact; absent means none or false, and the description says so. Where nothing is set, existing answers stay byte-unchanged, pinned.
- **G-5 — the published schema is the enforced schema.** Closed objects (VX-606); every new identifier argument classified for the U+0000 parse (VX-396).
- **G-6 — the page bound holds.** Anything `read_note` now carries counts toward the 32,000-character page bound exactly as its other carriage does (VX-256); the page-budget suites grow with it.
- **G-7 — her side speaks in words.** Every new tool has its Activity words (both tenses) in `MCPPaneCopy`; no tool id is ever shown; `list_my_activity` lists the row as it lists other reads.
- **G-8 — the instructions are not edited.** `MCPSession.instructions` stands at 3,098 of 3,100 characters. Tool descriptions carry everything a model needs.
- **G-9 — P1.** No new read scales with the corpus: `read_note`'s additions ∝ the page (note-wide carriage ∝ the note); `list_arrivals` ∝ the book's own rows (members and waiting notes); `list_tags` ∝ the notes in the client's reach, the class `list_wings`' counts already sit in, said in its description of cost; the gathering count never costs more than it does today.
- **G-10 — no file bytes, no bookmark, no path.** A file reference is read as its name and kind only.

## 4. Where things live

- The catalog: `Sources/VariorumMCP/MCPToolCatalog.swift` (one entry per tool; `list_wings` near line 530, `read_note` near 400), with the family files `MCPToolCatalog+*.swift`.
- The reads: `Sources/VariorumMCP/MCPReadTools.swift` (`list_books` and its `gatheringEntry` / `readableGatheringNoteCount`, `list_notes`' three shapes, `list_wings`, `list_shelves`, the read tools' name list near line 77), `MCPNoteStructure.swift` (`read_note`'s JSON: blocks, takes, comments, the tray, paging), `MCPBookRules.swift` (`MCPBookFacts.facts`: a book's `finished`, `sealed`, `owned` are read already), `MCPBeyondReach.swift` (the fixed sentences).
- Reach: `Sources/VariorumCore/Domain/MCPGrantRule.swift`, `Queries/MCPGrantQueries.swift`, `MCPGrantAuthority`.
- The substrates these reads sit on, already her faces' own: `Queries/ArrivalQueries.swift` (`bookArrivals`: the review's rows, `waitingSince`, the tag path of a tagged cause, a deleted tag's last name), `Models/ArrivalProvenance.swift` (the nine kinds); `Queries/ReferenceQueries.swift` (`references(containerID:)`); `Queries/CommentQueries.swift` (`deletedBlockComments`); `Queries/AppearanceQueries.swift` (the star's reads: `starredNoteIDs`, `starredReadingIDs`); `Queries/TagUsageQueries.swift` (`notesWearingTag`, `tagSubtreeIsWorn`); `Queries/ReadingAssembly.swift` (`assembleReading`, `gatheringMembership` — the one membership function).
- Her words: `App/Variorum/Variorum/Features/MCP/MCPPaneCopy.swift` (a read's Activity words, both tenses — `list_wings` and `list_shelves` are the pattern).
- The guide's MCP chapter: `App/Variorum/Variorum/Features/Tutorial/TutorialSeeder.swift`, pinned by `TutorialMCPChapterTests`.
- Tests: `Tests/VariorumMCPTests/` (the in-process harness drives the real host over its socket), `Tests/VariorumCoreTests/`.

## 5. The contracts (rulings A-1169-n; PROVISIONAL calls P-1169-n go to her at closeout, the ones that are product questions sooner)

Tool names, argument names, key names and decisions below are ruled. Sentences are the implementer's to write in the door's register (plain apostrophes; her copy pass later) and are PROVISIONAL by standing rule. Each new or changed description says what the tool answers and, where another tool takes an id it gives, names that tool.

### Batch 1 — what `read_note` and the listings carry

**A-1169-1 — stars (VX-1065).** `list_notes` rows carry `starred: true` on a starred note, in every listing shape (a wing's, a book's, a gathering's, the tag filter). `list_books` rows carry `starred: true` on a starred book or gathering. Present only when true (G-4). The fact comes from the reads her Starred list and `set_starred`'s own `changed` decision use, so a read and a write can never disagree; it is read for the page's rows, never the corpus.

**A-1169-2 — locks and seals (VX-1065).** In `read_note`'s JSON forms, each take object that carries a `take_id` also carries `locked: true` while the take is locked (the `ids_only` form included), and the note carries `sealed: true` while it is sealed (`container.locked`, however it came to be sealed — her own seal or a sealed book's). Live reads only: a saved version is born sealed by construction, so a version's read carries neither. The plain-text form is byte-unchanged. A book's `finished` and `sealed` are on `list_books` already; nothing is added there.

**A-1169-3 — references (VX-146, the read).** `read_note` takes `with_references` (boolean; JSON forms). The answer then carries `references`, in her panel's order: each `{reference_id, kind, name?, url?}` — `kind` is `"file"` or `"url"`, `url` only on a URL reference, `name` only when it has one. Never the bookmark, a path, file bytes or her remembered page (G-10). Present only when asked for; an asked-for note with none answers `[]`. At most 200 rows, with `references_truncated: true` past that (P-1169-B1-2). It rides the first page as the tray and the versions do and counts toward the page bound. Live reads only (a saved version's read refuses nothing and carries none — the implementer first reads what a saved version holds, and reports if a version turns out to carry its own reference rows). Decided as the read itself; no further rung.

**A-1169-4 — deleted comments (VX-148).** `read_note` takes `with_deleted_comments` (boolean; the forms that carry comments). Each block with any then carries `deleted_comments`: each `{comment_id, text, deleted_at}`, her panel's fold exactly (`Queries.deletedBlockComments` — deleted, not deleted forever). Present only on blocks that have some. They count toward the page bound. `read_note`'s description says `restore_comment` takes the `comment_id`, and `restore_comment`'s says where the id comes from. Read rung, the read's own decision.

### Batch 2 — the two listings

**A-1169-5 — `list_arrivals` (VX-1064).** READ. Arguments: `book_id` (required), `limit` (1–200, default 50), `cursor`. The book is decided exactly as `list_notes(book_id:)` decides it (G-3), a once grant spent or not as there. The answer:
- `arrivals` — the waiting notes the client can READ now, in the order they rang (her review's order). Each: `note_id`, `title`, `waiting_since` (her row's since-when: a demotion's own moment where the row carries one, else the row's birth), `archived: true` only on an archived waiter, and `why` — what her row says: `kind` (the stored word; see A-1169-9 and A-1169-10 for the kinds that are not always said), `client` and `reason` when the row carries them, `tag` (the tag's path now, named only while it is in reach: A-1169-13) for a tagged cause — or the path it had with `tag_deleted: true` — and `after` for a catch-up. A row older than the stamp carries no `why`.
- `waiting_count` — how many it could list in all (readable rows only), and `next_cursor` while more remain. The cursor resumes after a note the client can read now; anything else answers the stale sentence the book listing's cursor answers (VX-859's rule).
- `beyond_reach` — always: "Notes beyond your reach, if any, are not listed."
- No arrival row id is on the wire: adding and dismissing stay hers (the audit's exception 24), and the description says so — a client proposes with `propose_notes_to_book`, she judges.
- A gathering the client can read hears in words that a gathering holds no arrivals. Anything unreachable answers the one not-shared shape. A book with nothing waiting answers an empty list.
- The implementer first reads what `propose_notes_to_book`'s `waiting_count` counts and aligns the two meanings; if that existing count includes rows the client cannot read, that is a finding for the orchestrator, not a silent change.
- Cost ∝ the book's own rows, its members and its waiting notes together, since the listing's read has no index on a row's status; bounded by the book, never the corpus (corrected at the closing piece, F-B3b-1: this line first said the waiting rows alone).
- **P-1169-1 (PROVISIONAL; put to her at kickoff, §11 question 3; widened at the product read, §13 read-1):** a row names the acting client even when ANOTHER client acted, as her own row does — the client that proposed the note, with its reason, and also the client that tagged or starred it or whose rule change it matched (`why.client` is said wherever the stored cause carries one). The reasons: the note and the book are both in reach, a client's name already rides take labels and commit messages on notes in reach, and R-13nb-14 asks for the full model within reach. The alternative: for another client's proposal say the kind alone.

**A-1169-9 — a cause that is a fact of another book (ruled while session 2a was building; its finding F-B2a-2).** Three stored kinds say something about a book other than the one asked about: `owned_elsewhere` and `journal_filing` (another book owns the note) and `wing_mend` (the note lives with another book now). The waiting note and the asked book can both be in reach while that other book is not. The row says such a kind only while a book the client can READ explains it (it owns the note, or for `wing_mend` holds it); otherwise the row carries no `why`, exactly as a row older than the stamp. The reasons: R-825, and the readable-entity principle her ratified A-809-4 set for `add_note_to_book`'s ownership refusal. What remains and is recorded: that the row exists at all can depend on a hidden book, the residue `add_note_to_book`'s hidden-cause sentence has too; it joins `notes/mcp-invisibility-residuals.md` at the closing piece. **P-1169-4 (PROVISIONAL, her bundle):** the alternatives were the stored word always, or never those three kinds. **Amended at ladder round 1 (finding 1):** `owned_elsewhere` is also stamped on a row whose OWN book owns its notes while the note stands in a plain book, so "another book owns the note" covered one of two cases. The rule as amended: such a cause is said only while a book the client can read explains it — a readable book other than the asked one owns the note, or the asked book itself owns its notes and a readable book other than the asked one holds the note. **And what a missing `why` can tell a client (finding 2):** on a row that began waiting after causes were stamped, that another book beyond its reach is the reason, never which, or that the stored cause is one this build does not know; "exactly as a row older than the stamp" is true of the bytes, not of what can be inferred. Two more readings, found by the fix session (F-L1-1): the book that was the reason has since let the note go or stopped owning its notes, so nothing explains the row any longer whoever asks; or an older copy of the app wrote the row and sync brought it here unstamped. A client cannot tell these from the hidden book.

**A-1169-10 — a kind this build does not know is not said (ruled at session 2a's close; amends A-1169-5's first letter).** As built in 2a an unknown kind passes through, so a later version's word about another book could be said by an older build. Her own Arrivals row says nothing for a kind it does not know (`ArrivalsReviewCopy`: since-when alone). The wire does the same: a row whose kind this build does not know carries no `why`. The description stops saying "others may appear". A pin, red on 2a's tree: an unknown kind's row carries no `why`. Session 2b types it as its first piece.

**A-1169-13 — a tagged cause's tag is named only while it is in reach (ruled at ladder round 2, finding 1; amends A-1169-5's "the tag's path now").** Taking a tag off a note does not end its wait, so a waiting row can name a tag the note no longer wears, by whatever name the tag has now. On a `tagged` row, `tag` (and `tag_deleted`) is said only while the waiting note still wears that tag, on the note or on a block it places, or the asked book's stored rule names that tag by id (a folded copy reading as its survivor; a deleted tag's term still standing in the rule counts). Otherwise the row says the kind alone. The reasons: R-825, and `list_tags` in this same run leaves such a tag out. **P-1169-6 (PROVISIONAL, her bundle):** the alternative was to keep the name and record it in the residual ledger beside its entry on a word existing as a tag.

**A-1169-6 — `list_tags` (VX-1066).** READ. Arguments: `wing_id` (optional; `list_wings` gives it; omitted means every wing the client reaches a note in), `limit` (1–200, default 200), `cursor`. The answer:
- `tags` — one row per tag that at least one note the client can read now wears, on the note or on a block it places (the union `list_notes`' tag filter reads): `tag_id`, `tag` (its path), `wing_id`, `notes` (how many readable notes wear exactly this tag). Ordered by wing as `list_wings` orders them, then by path. A fenced note never counts. A tag worn only beyond reach is simply absent, exactly as a path naming nothing.
- `beyond_reach` — always, one fixed sentence in P-809-1's family (PROVISIONAL wording): "Tags worn only by notes beyond your reach, if any, are not listed."
- The description says: the rows are the tags worn in reach, never the wing's whole vocabulary; `list_notes` takes a tag's path and matches the tags under it too, so its listing can be longer than `notes`.
- A `wing_id` the client reaches nothing in, a gone wing and one naming nothing answer the same empty listing (the tag filter's rule), never a refusal.
- Cost ∝ the notes in the client's reach within the asked scope (G-9), said in the code's doc; the page bounds the answer.
- **Not built, hers:** the wing's whole vocabulary (P-809-9's remainder).
- **P-1169-2 (PROVISIONAL):** `notes` counts exact wearers, not the subtree. The alternative: count what `list_notes(tag:)` would list.

**A-1169-11 — a block that wears a tag of another wing (ruled while session 2b was building; its finding F-B2b-1).** Her Blocks mode's bulk tag menu lists every wing's tags and `applyTag(_:toBlock:)` has no wing guard, while `applyTag(_:toPost:)` refuses a tag of another wing; so a note the client reads can wear, on a block, a tag of a wing the client reaches nothing in, and a row's `wing_id` would name a wing beyond reach. A wearing counts only where the tag belongs to the wearing note's own wing. No hidden wing's id is said, and every row can be asked again as `list_notes(wing_id:, tag:)`. The reasons: R-825; the vocabulary is per wing (AppSpec §7), and the operation's own doc says a tag of another wing does not exist in the note's library. **P-1169-5 (PROVISIONAL, her bundle):** the alternatives were to list it under the wearing note's wing (two rows for one tag, naming nothing another tool takes), or under the tag's own wing (which can name a hidden wing).

Both tools: catalog entries with closed schemas, `scopes` as their nearest sibling's, Activity words in both tenses (G-7), listed by `list_my_activity` as other reads are, two-store arms (G-2).

### Batch 3 — the count, the description, the closing piece

**A-1169-7 — the gathering count (VX-1137).** In this order:
1. **Measure.** A headless measurement over a scale fixture (many gatherings, many members each), recording what one `list_books` call costs today: wall time and the statements run for the count. The numbers go in §10.
2. **Return.** The implementer stops and reports the numbers and what share of the cost is the ordering and row-building the count never uses. The orchestrator rules whether to build.
3. **Build, if ruled.** A member-ids form ON the one order home: in `Queries/ReadingAssembly.swift`, read from the ONE membership function (`gatheringMembership`), so no second derivation of the member set exists. `readableGatheringNoteCount` reads it and still decides note by note (the fence is per note). A drift pin: over a matrix of rules, hide-owned, an archived gathering, a rule-less one and a laned one, the form's id set equals `assembleReading`'s, and `list_books`' `notes` equals what `list_notes(book_id:)` lists.
4. **Measure again**, same fixture; both lines in §10 and in the handoff.

**A-1169-12 — the ruling on the measure (A-1169-7's step 2; session 3a's numbers are in §10).** The count keeps one of the seven columns the assembly builds for each member, and that unused work is 6% or less of the count without lanes and about a quarter with three lanes, upper bounds in a Debug build. The cost is deciding who is a member: for a tag rule the membership predicate walks every live tag of the wing for each living note, so 300 tags that none of the notes wear multiplied the work by twelve. So:
1. **The member-ids form is NOT built.** It would save the small part and add a second road to hold level with the order home. VX-1137's premise, that ordering and row-building are what the count pays for, did not hold.
2. **Built instead, the waste the measure found inside the door (F-B3a-2):** `list_books` asks the grant facts once per gathering, and each ask runs one membership statement per gathering grant the client holds, so twenty gatherings on their own grants ran 400 membership statements to count twenty. `list_books` gathers its gatherings' members first and asks the facts once for the call. Bound: the change stays inside `list_books`, every answer byte-identical, no change to what `mcpNoteFacts` means and none in core; if it needs more than that, it stops and becomes a ticket. Its pin counts statements and is red on the old tree. Then the same measures again.
3. **The tag term (F-B3a-1) is NOT changed here.** It is the one membership predicate her own surfaces and intake read, its plan is pinned by her suites, and tonight's machine cannot time it. It is a ticket, and it is put to her (§11, question 4). The docs that say a gathering's count costs in proportion to the gathering's own size are corrected in place to what the measure shows.

**A-1169-8 — `list_wings`' description (VX-1067).** The sentence that names the tools taking a `wing_id` stops being a closed list that can go stale: it says the `wing_id` is what every tool that takes one expects. Pinned by a catalog walk: every tool whose schema declares `wing_id` says in its own description that `list_wings` gives it, and `list_wings`' description either names none of them or all of them. "Home first" stays: it is true of the answer today, and whether the answer follows her order is VX-1347, hers. **P-1169-3 (PROVISIONAL wording):** the alternative is to name every tool, held complete by the same walk.

**The closing piece.**
- `notes/MCPSpec.md`: this run's contract lines as a NEW bullet at the file's end (THE READS), plus in-place corrections only where a standing sentence is now false. One such sentence is known: the first bullet reads as though `propose_notes_to_book` answers `waiting_count`; the key is `set_book_rule`'s alone (`notes/plans/fixes/vx-808-arrivals-books.md`, P-808-B2-7; session 2a's F-B2a-1).
- `notes/mcp-invisibility-residuals.md`: A-1169-9's residue, in the ledger's own form.
- The guide's MCP chapter: the read rung's acts named where the chapter names each rung's acts (its standing rule), `TutorialMCPChapterTests` kept green.
- The audit: reads rows 2, 3, 4, 9, 10 and 14 and the description nit marked CLOSED in place; act row 15 keeps its write half open, pointing at where it is seated.
- `notes/SurfaceContracts.md` (Doors: one sentence) and `notes/AppSpecRecord.md`: the orchestrator's, at the merge moment.
- The final comment pass over every touched file (CLAUDE.md, "Comments in code").

## 6. Batches, units and evidence

One fresh `opus-implementer` per batch; each batch is one unit, none phase-sized.

| Batch | Unit | Evidence that closes it |
|---|---|---|
| 1 | `read_note`'s and the listings' new facts: A-1169-1…4 | the tools through the in-process harness on a real connection (allowed · hidden and missing byte-identical · each key present only with its fact · existing answers byte-unchanged where nothing is set); the page-budget suites grown; two-store arms; the whole MCP module green |
| 2 | `list_arrivals`, `list_tags`: A-1169-5, -6 | the same kinds, plus the cursor rules, the gathering sentence, and a Mac window over `MCPPaneCopy`'s readers and the wording sweeps |
| 3 | the count, the description, the closing piece: A-1169-7, -8 | the two measured lines and the drift pin; the catalog-walk pin; the guide's suites in a Mac window |

**Sessions inside batch 2 (amended at batch 1's close).** Batch 1 took one session of about 535k tokens for four keys, much of it reading the door's spec and the catalog. Batch 2 is therefore cut at its seam into two sessions, each a fresh implementer ending green and committed: **2a** `list_arrivals` with its Activity words, and the narrow-and-revoke suite (§13, O-1) built once, covering batch 1's answers and `list_arrivals` · **2b** `list_tags` with its Activity words and its own arms in that suite. One Mac window follows 2b, covering both sessions' words and batch 1's five suites.

**The use-shaped round (the Debug door walk)** runs once, after the ladder, under a stage claim granted by `dec23-stage`: the dev-store Debug app with its MCP server on, and a scripted test client through that build's own `variorum-mcp` shim by its full path. Every read of this run is called against real dev-store rows and its answer read: a book with a waiting note (proposed through the wire's own `propose_notes_to_book`), a starred note and book, a locked take, a sealed note, a note with a URL reference and a file reference, a block with a deleted comment, tagged notes with one beyond the fence, and `tools/list` for `list_wings`' corrected description. The MCP switch, client rows, grants and Debug defaults are recorded before and after, and left as found. A book's own grant does not reach a note that only waits there (session 2a's F-B2a-3), so the walk's client holds the waiting note by its own grant or its wing's, and the walk also shows the book-only client's empty answer. This is each read member's closing evidence. The walk is run to §13's retests: its client holds a narrow grant from the start, never a fully shared library, and every read is asked again after the grant is narrowed and after it is revoked.

**The ladder:** `opus-reviewer` over the combined diff after batch 3, `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `vx-1169`, zero framing; findings and dispositions recorded in `notes/plans/fixes/vx-1169-ladder-round<N>.md` before the next round; fixes by the implementer with red-on-old pins; a fresh reviewer per round; each round that finds a new BLOCKER or MAJOR earns the next; cap five.

**Ready to merge** means: the ladder closed, the walk done, every Mac window this run asked for read from its own result line, the branch holding current `main`. The whole-Mac merge gate, the merge and the shared ledgers wait for the 1.7 release and for `dec23-stage`'s GO.

## 7. Environment traps (carried verbatim into every brief)

- Work ONLY in `~/dev/variorum-vx-1169` on `vx-1169-mcp-parity-reads`. Never the main checkout (`~/dev/variorum`), never another worktree, never switch branches.
- Headless `swift build` and `swift test --filter <Name>` on the core package run freely; a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`. `xcodebuild build` and `build-for-testing` are headless and free. **EVERY `xcodebuild test`, any simulator boot and any launch of the Debug app needs a HELD stage claim, and an implementer never claims the stage:** when a Mac suite must run, finish everything headless, commit, and end the turn saying exactly which suites (TYPE names, never file names, never a suite nested in another) need a window. The orchestrator gets the GO from `dec23-stage`.
- Never call an `mcp__variorum__*` tool: those reach her REAL library. Never open or touch `/Applications/Variorum.app`. The Debug door only, on the dev store, and only under a claim.
- Never quit or kill any Variorum process. Instance checks use `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`. Never write the walk guard's literal pattern in a command line: spell it `/Applications/[V]ariorum.app/Contents/MacOS`.
- Never add a build configuration (anything not named exactly "Debug" builds the packages Release and strips the DEBUG oracles).
- Stop a build only by the PID your own command started; never `pkill` or `killall` by pattern.
- Nothing that raises a system prompt on the shared screen: no debugger (lldb among them), no attaching to a process, and no tool that makes macOS ask for a password or a permission. If such a prompt ever appears, nobody types a password: stop and tell the orchestrator, who tells `dec23-stage` at once.
- Synchronous foreground waits only. Wait on a log with a poll loop (`until grep -q '<line>' <log>; do sleep 5; done`), never `tail -f | grep -m1`, never a backgrounded run whose result you must act on. If a message moves a running build or test to the background, poll its output in the foreground until its result line prints.
- No subagents, except at most one Sonnet lookup (`model: "sonnet"`) for external facts. Reading the repo is never delegated.
- Commit per coherent piece and push after every commit. A WIP commit of a compiling state is legal and named honestly. NO `Co-Authored-By` or `Claude-Session` trailer. The repo is PUBLIC: commit messages and notes are public copy; identifiers keep the placeholder vocabulary.
- Commit by PATHSPEC (`git commit <files> -m …`); never `git add -A`. `git status` before every commit.
- Your batch's LIVE STATUS table in §10 of this file is written at the START and flipped in the same commit as each piece; unverified claims are marked PENDING.
- A behavioural revert starts only after the pre-revert state is committed and the record names the revert. Restore with `git restore --staged --worktree <file>` (a `git checkout <commit> -- <file>` STAGES the file).
- Pin before fix; a pin green on both sides is recorded, not fixed.
- Comments state what is true now and why, plus at most one pointer; no dates, no ladder ids, no her-words, no status words (CLAUDE.md, "Comments in code").
- New user-facing words (Activity words, descriptions) are checked against `DeadVocabularyTests`' banned list by hand before the window; rendered text is sentence case.
- Build folders go under `App/Variorum/DerivedData/<tag>/` (gitignored); delete the ones a later build superseded.
- zsh: quote globs (`--include='*.swift'`), read `pipestatus`.
- A pre-push guard refusal is fixed in the commits, never bypassed.
- If the worktree moves under you — files changing that you did not change — write nothing, report and stop.
- Past roughly 500k tokens of context, stop at the nearest committed, green sub-step and hand back with the record current.

## 8. Review foci (written at plan time, before any implementation)

1. R-825 on every new tool and key: hidden and missing byte-identical; no name or count of anything beyond reach; two-store arms for each, refusal arms included.
2. Each read decided by its nearest existing read's own function; a once grant spent or kept exactly as there; no second decision rule.
3. `list_arrivals` shows nothing of a waiting note the client cannot read: not the row, not its count, not its tag, not its proposer.
4. `list_tags` lists no tag worn only beyond the fence, and counts no fenced wearer.
5. `with_references` never carries a bookmark, a path or file bytes.
6. `with_deleted_comments` carries exactly her panel's fold: nothing deleted forever, nothing of another note.
7. Existing answers byte-unchanged where no new fact is set; every new key present only with its fact.
8. The page bound holds with the new carriage; `ids_only` and the plain-text form behave as before.
9. The gathering count: one membership function, no second derivation; `list_books`' number still equals what `list_notes(book_id:)` lists.
10. P1: no new read scales with the corpus.
11. Schemas closed; identifier arguments classified; every new tool has Activity words in both tenses and no tool id is shown to her.
12. No write: no operation changed, no row written but Activity's.

## 9. Ledger

| # | Item | Owner | Status |
|---|---|---|---|
| 1 | VX-1065 stars on `list_notes` and `list_books` rows (A-1169-1) | batch 1 | BUILT (§10, batch 1); read on the Debug door (ledger 11) |
| 2 | VX-1065 `locked` per take, `sealed` per note on `read_note` (A-1169-2) | batch 1 | BUILT (§10, batch 1); read on the Debug door (ledger 11) |
| 3 | VX-146 `with_references` (A-1169-3) | batch 1 | BUILT (§10, batch 1); read on the Debug door (ledger 11) |
| 4 | VX-148 `with_deleted_comments` (A-1169-4) | batch 1 | BUILT (§10, batch 1); read on the Debug door (ledger 11) |
| 5 | VX-1064 `list_arrivals` (A-1169-5) | batch 2, session 2a | BUILT (§10, session 2a); its Mac window run (ledger 24) and its read on the Debug door (ledger 11) |
| 6 | VX-1066 `list_tags` (A-1169-6) | batch 2, session 2b | BUILT (§10, session 2b); its Mac window run (ledger 24) and its read on the Debug door (ledger 11) |
| 7 | VX-1137 the gathering count: measure, return, build if ruled, measure (A-1169-7) | batch 3 | MEASURED, RULED A-1169-12 (the form not built), the once-a-call facts BUILT (§10, session 3a) |
| 8 | VX-1067 `list_wings`' description and its pin (A-1169-8) | batch 3 | BUILT (§10, session 3a); read on the Debug door (ledger 11) |
| 9 | MCPSpec's new bullet; the guide's chapter; the audit rows closed; the comment pass | batch 3 | WRITTEN (§10, session 3b); the guide's sentence and its pin compiled and run in the second Mac window (ledger 29) |
| 10 | The ladder (`opus-reviewer`) | orchestrator | CLOSED after two rounds. ROUND 1: 0 BLOCKER · 1 MAJOR · 3 MINOR · 2 NIT, every finding confirmed and fixed (`notes/plans/fixes/vx-1169-ladder-round1.md`). ROUND 2: 0 BLOCKER · 0 MAJOR · 3 MINOR · 2 NIT, every finding confirmed and fixed, the fixes checked line by line by the orchestrator (`notes/plans/fixes/vx-1169-ladder-round2.md`). The FINAL CODE COMMIT is `e28d93fcc` |
| 11 | The Debug door walk | a fresh Opus walker under the orchestrator's claim | DONE — every line W0–W7 GREEN (2026-12-24, 10:04–10:20; §10's walk result); the machine and the prefs verified by the orchestrator, the answers read by the orchestrator |
| 12 | Ready-to-merge told to the coordinator and queued with `dec23-stage` | orchestrator | SENT 2026-12-24 (the branch at main `70c23e84f` merged in). The product read came back at `1b91b720c` (ledger 37) and the gate ran (ledger 39); MERGED on `dec23-stage`'s GO, 2026-12-24 18:53 MST, as `6ad788f43` |
| 13 | At the merge moment, after 1.7: main merged in, the gate, canon lines, `notes/AppSpecRecord.md`, QUESTIONS bundle, `Tools/canon-size`, MOBILE PARITY line, the handoff, the PR | orchestrator | DONE 2026-12-24, in the closeout commit after the gate: main merged in, the one contract sentence in `notes/SurfaceContracts.md`'s Doors, the dated entry in `notes/AppSpecRecord.md`, QUESTIONS #304, `Tools/canon-size`, the MOBILE PARITY line, the handoff, PR #93 |
| 14 | VX-146's write half (URL references written on the wire) | her answer to §11 question 1 | WAITS ON HER |
| 15 | Riders VX-1347 with VX-1356, VX-1301 | her answer to §11 question 2 | OFFERED |
| 16 | FOUND, batch 1 (F-B1-2): undoing a client's `add_take` asks no lock, so a suggestion she locked and then undid goes to the tray locked, while deleting a locked take refuses | orchestrator, at closeout | FILED VX-1422 (MCP, Improvement, Confirmed, Low, Needs Lillian, under VX-1046) |
| 17 | O-1's narrow-and-revoke pins for every new answer of the run (§13) | batch 2's session for batches 1 and 2; batch 3's for its own | BUILT for batch 1's answers, `list_arrivals` (`MCPNarrowAndRevokeServerTests`, §10, session 2a) and `list_tags` (session 2b); the gathering count's arms are batch 3's |
| 18 | Batch 1's five Mac suites | batch 2's window | DONE (in ledger 24's window) |
| 19 | A-1169-10: an unknown kind's row carries no `why` (pin red on 2a's tree, then the change) | session 2b, first piece | BUILT (§10, session 2b) |
| 20 | A-1169-9's residue written into `notes/mcp-invisibility-residuals.md`; MCPSpec's `waiting_count` sentence corrected in place | batch 3's closing piece | DONE (§10, session 3b) |
| 21 | FOUND, session 2b (F-B2b-2; read in the code, not run): her Blocks bulk tag menu offers every wing's tags and `applyTag(_:toBlock:)` has no wing guard, so a block can wear another wing's tag, and `list_notes(tag:)` without a wing can find a note by a tag `list_tags` does not list | orchestrator, at closeout | FILED VX-1423 (Editor, Bug, Suspected, Medium, Backlog, under VX-1340) |
| 22 | `list_arrivals`' description names `journal_filing`, which can still be said (F-B2b-3) | batch 3 | BUILT (§10, session 3a) |
| 23 | FOUND, session 2b (F-B2b-4; read in the code, not run; existing behaviour): under the open book, `list_notes(wing_id:)` with a deleted wing's id lists notes that read as Home's everywhere else | orchestrator, at closeout | FILED VX-1424 (MCP, Bug, Suspected, Low, Backlog, under VX-1046) |
| 24 | The Mac window for batches 1 and 2: 51 suites by type name, from the bundle built at `79c87e54a` | orchestrator, at `dec23-stage`'s GO | DONE — "✔ Test run with 441 tests in 51 suites passed after 43.495 seconds." (§10) |
| 25 | Before the merge, the final tip compiled in Release, the result quoted: no gate builds Release, and the 1.7 release build stopped on a name defined under `#if DEBUG` and used outside it. The PACKAGE headless by the orchestrator (`swift build -c release`, which makes no app bundle); the MAC APP only by the release script's own archive step, in a window `dec23-stage` places at the merge request (a plain Release build of the app would leave a copy registered with the system under the real app's bundle id, so no session runs one) | orchestrator · `dec23-stage` | THE PACKAGE: DONE — `swift build -c release` at the final code (`e28d93fcc`, tree `29fde10aa`), 2026-12-24 10:21:50–10:38:55 MST: "Build complete! (1,020.16 sec)", exit 0, no error. THE MAC APP: DONE — the archive step alone, unsigned (`xcodebuild archive … -configuration Release … CODE_SIGNING_ALLOWED=NO`; no export, no profile, no key), at `1b91b720c`, claim `vx-1169` 11:09:04–11:22:51 MST by `dec23-stage`'s GO: "** ARCHIVE SUCCEEDED **", exit 0, no error line, no instance of the app before or after. Its output was deleted and its registration with the system removed; one nested updater helper stayed listed at the deleted path and was unregistered by that path |
| 26 | FOUND, session 3a (F-B3a-1, measured): a gathering's tag rule walks every live tag of the wing for each living note; a probe with the note's own tags driving the join returned the same ids for a third of the work at 24 tags and a thirty-seventh at 324 | her answer to §11 question 4; else a ticket at closeout | FILED VX-1425 (Performance, Improvement, Confirmed, Medium, Needs Lillian; no umbrella fits — her seat asked at the handoff); her answer to §11 question 4 decides where it is built |
| 27 | A-1169-12 (2): `list_books` asks the grant facts once a call (F-B3a-2), its statement pin, the measures again | session 3a, phase 2 | BUILT (§10, session 3a) |
| 28 | The whole MCP module's green line at the final code | orchestrator, in a quiet minute `dec23-stage` placed | DONE — at `94af30790` (tree `7c0d75c69`, clean), 2026-12-24 04:28:02–04:28:38 MST, load at the start 10.62: "✔ Test run with 1015 tests in 175 suites passed after 29.900 seconds." `swift test` exit 0, width cap 24; the gated measure's one suite and one test skipped and counted in the 1015; no issue recorded. The two red runs earlier that night stand in §10 as what they were: runs under a load average of 40 and then 245, red on the harness's 30-second limits |
| 29 | A second Mac window: the first window's 51 suites again and five that read the guide, on the final code | orchestrator, at `dec23-stage`'s GO | DONE — "✔ Test run with 497 tests in 56 suites passed after 89.810 seconds." (§10) |
| 30 | The whole MCP module's green line at the code AFTER the ladder's fixes | orchestrator, in a quiet minute `dec23-stage` placed inside its build pause | DONE — at the final code `e28d93fcc` (tree `3de92f17f`, clean), 2026-12-24 07:49:56–07:50:44 MST, load at the start 2.96: "✔ Test run with 1020 tests in 175 suites passed after 41.679 seconds." `swift test --skip-build` exit 0, width cap 24; no issue recorded; the gated measure's one suite and one test skipped and counted in the 1020 |
| 31 | FOUND at ladder round 1 (finding 1's tail), widened at round 2 (finding 3): her own Arrivals row has two sentences that are false when the book a note waits at owns its notes while a plain book holds it — "Came back while another book owns it" and, for the day's entry when the Journal owns its notes, "Filed for today — another book owns it" (`ArrivalsReviewCopy.swift`; `BookArrivalsReviewTests` pins the second, so the fix moves that pin). Both predate this run | orchestrator, at closeout | FILED VX-1426 (Books, Bug, Confirmed, Wording, Low, Backlog, under VX-983) |
| 32 | FOUND by the fix session (F-L1-3; read in the code, not run; `Sync/`, nothing changed): the sync repair that keeps one owner per note reads every live member row, a gathering's leftover row included, where the local pass reads books only; after an un-bind race a book's row could be sent to waiting while no book holds the note | orchestrator, at closeout | FILED VX-1427 (Castle & sync, Bug, Suspected, Low, Backlog, under VX-1129) |
| 33 | FOUND at the closing piece (F-B3b-3): the residual ledger says the two-store catalog has "209 arms"; the source holds more than twice that and no pin holds the number | orchestrator, at closeout | FILED VX-1428 (MCP, Debt, Confirmed, Docs, Low, Backlog, under VX-1300) |
| 34 | SEEN on the walk (not this run's code): a client's ask to read a note stayed on the note after a wing grant already let that client read it | orchestrator | FILED VX-1432 (MCP, Bug, Confirmed, Low, Backlog, under VX-1046) |
| 35 | The whole package once on the final code (the product read noted that a whole-package line was recorded for batch 1 only) | orchestrator | DONE — at `1b91b720c` (clean), 2026-12-24 11:23:17–11:32:42 MST, `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 nice -n 10 swift test -j 4`, exit 0: "━ Test run with 4819 tests in 677 suites passed after 271.759 seconds with 15 known issues." (the core module; the fifteen are those suites' own marks, in `LostReplyChangeTests` 8, `PairInvariantPinsTests` 4, `PrinceSeedConvergenceTests` 2 and `PairCatchUpTests` 1, none in a file this branch touches) and "✔ Test run with 1020 tests in 175 suites passed after 40.888 seconds." (the MCP module). No issue recorded; skipped, the gated measures and probes only |
| 36 | The phone still compiles (the run changes `Queries/`, which the phone builds too) | orchestrator | DONE — `xcodebuild build-for-testing -scheme VariorumMobile -destination 'generic/platform=iOS Simulator'`, Debug, at `1b91b720c`, 2026-12-24 11:33:23–11:39:00 MST: "** TEST BUILD SUCCEEDED **". No phone test was run: nothing here is mobile-visible |
| 37 | The independent product read | a fresh reader the wave's coordinator started, who built none of it | DONE at `1b91b720c` — the outcome holds in part and the merge may go ahead once the gate is green; O-1 and O-2 closed; five objections of its own, read-1 to read-5, before the next release (§13) |
| 38 | FILED from the product read: its five objections as one ticket | orchestrator | FILED VX-1433 (MCP, Improvement, Confirmed, Medium, Todo, a sub-issue of this umbrella) |
| 39 | The merge gate: the whole Mac target in four parts with the test app in front (`Tools/hosted-run-parts`), from the bundle rebuilt at `1b91b720c` (no source to compile again; the compiled tests byte-identical to the second window's) | orchestrator, at `dec23-stage`'s GO | DONE — at `1b91b720c`, 2026-12-24 15:13–16:16 MST, by `Tools/hosted-run-parts`, 7,227 tests enumerated. The first run read RED by one name and is not called green: 42 seconds into part 4, macOS's Phone app took the front from the test app for five seconds (the run's record names the app, not why it came forward), so the in-front road's own close test failed — "✘ Test run with 1816 tests in 300 suites failed after 704.600 seconds with 3 issues (including 1 known issue).", `ActiveHostCloseTests/aRunAskedToBeActiveWasActiveFromTheHoldToHere()`, "verdict: 2 failure(s)". Every one of the 7,227 tests had a result and no other test failed. Part 4 was run again by hand, the tool's own road for a part whose app lost the front, its first folder set aside and kept: "━ Test run with 1816 tests in 300 suites passed after 706.248 seconds with 1 known issue.", "verdict: held the front". The tool's check over the four parts: "IN 4 PARTS, tree 1b91b720c (clean): 7227 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7193 of at least 7193 (1806 + 1791 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 0, known issues 16; thin margin: none; VERDICT: GREEN (0) — part 4 was run again: part-4.aside-1 lost the front". Parts 1 to 3: "━ Test run with 1808 tests in 326 suites passed after 583.724 seconds with 9 known issues.", "━ Test run with 1813 tests in 294 suites passed after 815.450 seconds with 6 known issues." and "✔ Test run with 1805 tests in 353 suites passed after 745.178 seconds.", each "verdict: held the front". No restart and no crash report in any part. The 34 skipped: harnesses, probes and measures that run only when asked for, one suite disabled by its own mark, and the one test the in-front road skips. The one test the in-front road skips, `TagColorEscapeTests/escapeAddressedToThePopoversOwnWindowAbandonsTheDraft()`, ran with its suite in a normal host beside the gate, on the same tree and products (16:37): "✔ Test run with 4 tests in 1 suite passed after 3.627 seconds." (executed 4, passed 4, skipped 0; that test by name: passed). |
| 40 | The second short walk, on a build of the merged code (read-4, read-5) | orchestrator, at a time `dec23-stage` places | DONE 2026-12-25, every step seen (§10, the second walk's result); the reader closes read-4 and read-5 or keeps them |

## 10. Batch records

*(Each implementer writes its LIVE STATUS table here at the start of its batch and flips it per commit.)*

### Batch 1 — what read_note and the listings carry

**NOT DONE in this batch, by its brief:** no read on the Debug door (the walk after the ladder closes each member), no Mac build and no Mac suite run, and nothing written in `notes/MCPSpec.md`, the guide's MCP chapter or the audit (batch 3's closing piece). VX-146's write half waits on her (§11, question 1).

**LIVE STATUS** (a line is flipped in the commit that lands its piece; a claim not yet verified says PENDING)

| # | Piece | Contract | Status |
|---|---|---|---|
| B1-1 | `starred: true` on `list_notes` rows (every listing shape) and `list_books` rows (books and gatherings) | A-1169-1 | DONE. `MCPListingStarsServerTests` red on the tree before (22 issues in 5 tests, its resting-bytes half green there), green after; stars on reachable and hidden things joined the two-store fixture, the walk green |
| B1-2 | `locked: true` per take, `sealed: true` per note on `read_note`'s JSON forms, live reads only | A-1169-2 | DONE. `MCPReadLocksServerTests` red on the tree before (22 issues in 6 tests), green after; four two-store arms (`readFactsArms`), the walk green. The tray's takes say it too (F-B1-2): one more pin, red before its fix |
| B1-3 | `with_references`: first what a saved version holds, then the read | A-1169-3 | DONE. A saved version holds no reference rows (FINDING F-B1-1). `MCPReadReferencesServerTests` red on the tree before (21 issues in 8 tests), green after; a references pin in the page-budget suite; five two-store arms, the walk green |
| B1-4 | `with_deleted_comments`, and the `restore_comment` pointer both ways | A-1169-4 | DONE. The fold for many blocks in one core read (`DeletedCommentsOfBlocksTests`: equal to the single read over every state, and its plan); `MCPReadDeletedCommentsServerTests` red on the tree before (16 issues in 7 tests), green after; five two-store arms, the walk green |
| B1-5 | The two-store arms and the page-budget suites grown for the new carriage | G-2, G-6 | DONE. 14 arms in `readFactsArms` beside the listings' own (stars on reachable and hidden things); two pins in `MCPPageAnswerBudgetServerTests` |
| B1-6 | The whole MCP module and the core module, headless, on `dbb8079ac` | — | DONE. The result lines are below |
| B1-7 | The comment pass over the touched files; this record brought current | — | DONE |

**What shipped, by contract**

- **A-1169-1** (`a55a0411d`). `MCPReadTools.listNotes` and `listBooks` add `starred: true` to a starred row and no key otherwise. The facts are `Queries.starredNoteIDs` (∝ the stars she keeps) and `Queries.starredReadingIDs` (one pass over the live readings), each read once a call and only when there is a row to say it on; `set_starred` decides `changed` by the same union, and a pin walks the two against each other for a note, a book and a gathering. One place builds every `list_notes` row, so a book's, a wing's, a gathering's, the shared listing's and each of them by tag all say it.
- **A-1169-2** (`5e316e2cc`, `dbb8079ac`). `MCPNoteStructure.read` adds `locked: true` on a locked take in every JSON form, archived takes and the tray's takes included (F-B1-2), and `sealed: true` on a sealed note on every page, whoever sealed it. Both are the live read's alone; a version's read says neither. The text form is unchanged.
- **A-1169-3** (`744fb65d0`). `with_references` adds `references` from `Queries.references`, first page only, inside the page bound; `[]` when the note has none. Never the bookmark, a path, bytes or the remembered page. A version's read is not passed the ask.
- **A-1169-4** (`922d20c59`, `d24c71f2e`). `with_deleted_comments` adds `deleted_comments` on each block that has some, from a new many-block form of `Queries.deletedBlockComments` that shares the single read's one predicate. The single read's SQL keeps its meaning (its fence moved into the shared text). `read_note` and `restore_comment` name each other.
- Like the read's other asks, `with_references` and `with_deleted_comments` each imply the JSON form. Both are booleans in the closed schema and classified for the U+0000 parse as flags.

**Result lines**

- `swift test --filter VariorumMCPTests`: `Test run with 985 tests in 170 suites passed after 35.784 seconds.` No test skipped.
- `swift test --filter VariorumCoreTests`: `Test run with 4816 tests in 676 suites passed after 149.937 seconds with 15 known issues.` The skipped ones are the gated measures and the live-server suite; the 15 known issues are recorded ones in the sync and key suites, none in a file this batch touched.

**Mac suites owed (one window, any time before the merge gate; batch 3's guide window would do): `TutorialMCPChapterTests`, `DataSafetySearchIndexTests`, `DeadVocabularyTests`, `NoteTrayTests`, `CommentPanelDoorsTests`.** None was run here. No app source changed and no Activity word was added; each is named for what it reads. `TutorialMCPChapterTests` reads the catalog's descriptions, and of the four changed here it pins one phrase, `read_note`'s "Big notes read in pages", which stands. `DataSafetySearchIndexTests` scans `Sources/VariorumMCP` and `DeadVocabularyTests` scans `Sources/VariorumCore` for spellings; the diff was read against both by hand and holds none. `NoteTrayTests` and `CommentPanelDoorsTests` are the faces over the two core reads touched here (`trayTakes`, `deletedBlockComments`).

**Findings**

- **F-B1-1 (what a saved version holds; A-1169-3 asked).** A saved version holds no reference rows. The save (`mintNoteVersion` over `copyPost` and `copyPlacements`) copies the container, the blocks, their takes and live comments, and never a `reference` row; a restore copies placements back and moves none either. `addReference` itself would accept a version's container id (it checks only that the post is live), but no face opens the reference panel on a version: the Mac's panel and the phone's sheet hang off a note's own surface. So the ruled answer stands: a version's read refuses nothing and carries no `references` key, asked or not.
- **F-B1-2 (a locked take can stand in the tray).** Deleting a locked take refuses, but the undo of a client's `add_take` (`revertAddedTake`) asks no lock: a suggestion the author locked and then undid goes to the tray locked, and `put_back` returns it locked. A-1169-2 says each take object that carries a `take_id`, and the tray's entries do, so they say `locked: true` as well. That needed the stored flag on `Queries.TrayTake` (one more column in the tray's own read, no face changed). Whether that undo should refuse a locked take is not this run's question and nothing was changed there.

**PROVISIONAL calls**

- **P-1169-B1-1 — a link whose address is a file on her Mac.** Her add-a-link door accepts `file://localhost/…`, so a URL reference's address can be a path. Options: (a) say it as stored, since `url` rides on a URL reference; (b) leave the address out and still list the row by id, kind and name; (c) leave the whole row out. Built: (b), since G-10 and A-1169-3 both say never a path, and the row itself is hers and in reach.
- **P-1169-B1-2 — a cap on `references`.** The contract names none. Options: (a) every row, whatever the count; (b) the read's standing cap for its note-wide lists (200, with a truncated flag, as the tray, the lenses and the versions have). Built: (b), the flag being `references_truncated: true`, absent otherwise.
- **P-1169-B1-3 — the new sentences.** The words added to the descriptions of `list_books`, `list_notes`, `read_note` and `restore_comment` are the implementer's, provisional by §5's standing rule.

**The orchestrator's check and rulings at batch 1's close (2026-12-23, 23:52 MST)**

- Checked from the report and the tree, without re-running green suites: nine commits `6cc5e9d33`…`266c18377` pushed, the tree clean; the two result lines above are the runs' own; every wire suite recorded red on the tree before its fix. The session ended at about 535k tokens and is not resumed.
- **F-B1-1 sustained:** a version's read carries no `references`, as A-1169-3 ruled.
- **F-B1-2 sustained as built** (a tray take says `locked: true`; one additive field on `Queries.TrayTake`). Whether undoing a client's `add_take` should refuse a take she has since locked is a ticket at the closeout (ledger 16), not this run's change.
- **P-1169-B1-1 sustained, PROVISIONAL, for her bundle.** Read by the orchestrator at `MCPNoteStructure.references`: an address whose scheme is `file:` in any letter case is left out. Her add-a-link door trims the address and names the link by its host, so neither a leading space nor the name carries the path.
- **P-1169-B1-2 sustained, PROVISIONAL.** A-1169-3 now reads: at most 200 references, `references_truncated: true` past that.
- **The Mac suites owed** (`TutorialMCPChapterTests`, `DataSafetySearchIndexTests`, `DeadVocabularyTests`, `NoteTrayTests`, `CommentPanelDoorsTests`) ride batch 2's window, which builds the app anyway.
- **O-1's pins for this batch's answers** (§13) go to batch 2's session, which writes the narrow-and-revoke suite once for every new answer of the run.

### Batch 2, session 2a — list_arrivals and the narrow-and-revoke suite

**LIVE STATUS** (a line is flipped in the commit that lands its piece; a claim not yet verified says PENDING)

| # | Piece | Contract | Status |
|---|---|---|---|
| B2a-1 | `list_arrivals`: the catalog entry, the read, its wire suite written first | A-1169-5 | DONE. `MCPListArrivalsServerTests` red on the tree before (38 issues in 12 tests, the tool unknown), green after; 14 two-store arms (`arrivalsArms`, `arrivalsAfterProposingArms`), the walk green. One constraint the contract did not foresee, put to the orchestrator and ruled A-1169-9 (PROVISIONAL, P-1169-4 in her bundle) |
| B2a-2 | Its Activity words in both tenses (`MCPPaneCopy`), its rows on `list_my_activity`, its two-store arms | A-1169-5, G-2, G-7 | DONE. "listed a book’s Arrivals" · "listing a book’s Arrivals", its pin beside `list_wings`' in `MCPWingFacesTests`; the app and its test target compile (`build-for-testing`, `TEST BUILD SUCCEEDED`). That pin's run: PENDING, the Mac window |
| B2a-3 | The narrow-and-revoke suite: batch 1's four answers and `list_arrivals`, three ways out of reach | §13 O-1, headless | DONE. `MCPNarrowAndRevokeServerTests`: 17 arms in four transcripts (the revoke asked twice, of the note's own grant and of the wing's). Every arm green at once on the current tree: the property held, nothing was fixed. Each arm shown able to go red by four reverts, all restored (below) |
| B2a-4 | The MCP module and the touched core suites, headless; the app target compiled | — | DONE. The result lines are below |
| B2a-5 | The comment pass; this record brought current; the Mac suites owed, by type name | — | DONE |

**NOT DONE in this session, by its brief:** no Mac suite run (the new Activity pin is compiled, never run) and no read on the Debug door. `list_tags` is session 2b's. Nothing is written in `notes/MCPSpec.md`, the guide's MCP chapter or the audit (batch 3's closing piece), and nothing in `notes/QUESTIONS.md`.

**What shipped**

- **A-1169-5, `list_arrivals`** (`a7a893c98`, `2b2041397`, `8431fd410`). Declared in `MCPToolCatalog+Arrivals.swift`, read by `MCPReadTools.listArrivals`, the `why` built in `MCPArrivals.swift`.
  - The book is decided by `list_notes(book_id:)`'s own two functions (`MCPGrantAuthority.readPlace`, `decide(_:reading:)`): no once grant spent, no ask raised. A pin walks eight standings, a client not yet approved and a denied one against `list_notes` itself, every refusal the same bytes.
  - The rows are `Queries.bookArrivals`' (her review's one predicate, order, since-when and tag names), read whole and kept where the one rule reads the note. `waiting_count` is the kept rows' count; `beyond_reach` is always said. Cost ∝ the book's waiting rows, `bookArrivals`' own bound.
  - `bookArrivals` gained a defaulted `calendar` parameter, so an untitled, undated note has the title every other listing of the door gives it. Her faces' calls are unchanged.
  - The cursor is a new `PageCursor` shape (`w`): a readable ordinal and a note id. It resumes only after a note that waits there now and that the client can read; a note since added, dismissed, deleted or made Private, a hidden waiter, an id naming nothing, another listing's cursor and noise all answer the stale sentence. `next_cursor` comes only while more remain.
  - A gathering the client can read answers "“Ideas” is a gathering — it shows the notes its rule matches and holds none of its own, so it has no Arrivals: ask about a book instead."
  - No arrival row's id is on the wire.
- **Activity** says "‹client› listed a book’s Arrivals" and "‹client› was refused listing a book’s Arrivals" (`2b2041397`); `list_my_activity` lists the row with the reads, on the book id the client sent, untitled.
- **O-1's headless retest** (`36dc3dc0b`), `MCPNarrowAndRevokeServerTests`. The subject is a starred, sealed note with a locked take, a reference and a deleted comment, in a starred book of its own, waiting at another book's Arrivals. It is minted in one store only, on ids and a clock of its own; the second store is the one where it never existed. The client asks everything, the subject leaves its reach, and the same connection asks everything again. The revoke is asked twice (the note's and its book's own grants; the wing grant that reached both), beside the wing grant narrowed to the book the note only waits at, and the note and its book made Private. 17 arms: `starred` in six `list_notes` shapes and on `list_books` twice, `read_note`'s facts five ways, `list_arrivals` four ways (a page, and a cursor given while the note was read, among them).
  - Before, each arm's answer must show the subject and differ from the other store's; after, the two must be byte-identical with no id of the subject in them, and a refusal must be the one not-shared shape, the bytes an id naming nothing hears in the same store.
  - **Every arm that showed the subject was green at once: the property held on the current tree and nothing was fixed.** The first run was red on one arm of the test's own (a page the subject was never on); the "shown before" check caught it, and a page of the gathering that does show it took its place.
  - **To add an answer:** its arms go in a list summed into `MCPNarrowAndRevokeServerTests.arms`; a fact the subject does not wear yet goes in `mintSubject`. An arm says what it shows before and how it ends (lists · refuses · stale · follows the wing). The subject already wears `#idea` beside two readable notes, so `list_tags`' counts can be asked as they stand; a tag only the subject wears is one line there.

**Shown able to fail** (each revert on a committed tree, restored, the tree clean after)

| Revert | Red |
|---|---|
| `waiting_count` counts every waiting row; and `why` always says the stored word | 28 issues: both `list_arrivals` rows arms in all four ways out, four two-store arms, and the wire suite's count, empty-book, paging and another-book pins |
| the cursor resumes after any waiting note | 11 issues: the cursor arm in all four ways out, the two-store arm naming the hidden waiter, the wire suite's hidden and Private cursors |
| no Private leg, and a revoked grant still read | 212 issues: every arm, in every way out it is asked (17 · 17 · 17 · 14) |

**Result lines**

- Red before the tool was built, `swift test --filter MCPListArrivalsServerTests`: `Test run with 12 tests in 1 suite failed after 1.360 seconds with 38 issues.`
- `swift test --filter VariorumMCPTests`: `Test run with 999 tests in 172 suites passed after 51.112 seconds.` No test skipped.
- `swift test --filter` over the core suites that read `bookArrivals` and the arrival stamps (`ArrivalQueriesTests`, `PendingArrivalDismissalTests`, `ArchivedMembersTests`, `BookcaseShelfTests`, `TagPathFoldTermsTests`, `ArrivalProvenanceStampsTests`, `IntakeDecisionTests`): `Test run with 81 tests in 9 suites passed after 1.158 seconds.` No test skipped.
- `xcodebuild … build-for-testing`: `** TEST BUILD SUCCEEDED **`, on the app sources of `2b2041397`. After it only comments and one sentence of the tool's description changed in what the app builds. Its build folder is deleted.

**Mac suites owed, by type name** (none run here)

- **Read what changed directly:** `MCPWingFacesTests` (the new pin, and the walk over every tool), `MCPShelvesFacesTests`, `MCPEditParityFacesTests`, `MCPLibraryParityFacesTests`, `TutorialMCPChapterTests` (the three walk the tool list; the chapter's reads descriptions too), `DataSafetySearchIndexTests` (scans `Sources/VariorumMCP`), `BookArrivalsTests`, `BookArrivalsReviewTests` (the faces over `bookArrivals`).
- **Read `MCPPaneCopy` or the catalog's facts:** `MCPPlaceTwiceFacesTests`, `MCPTrailModelTests`, `MCPTrailDoorTests`, `MCPTrailHandModelTests`, `MCPTrailHandDoorTests`, `MCPTrailFoldTests`, `MCPDeliberateFacesTests`, `MCPGrantRoadsTests`, `MCPGrantSheetTests`, `MCPShowOfferFacesTests`, `MCPSetupMenuTests`, `MCPSetupKeyFacesTests`, `MCPConnectionEndDoorTests`, `MCPSharingFaceTests`, `MCPDoorErgonomicsFacesTests`, `MCPPaneTabsTests`, `MCPEditFacesTests`, `MCPGatheringBookActsFacesTests`, `MCPAskAndReceiptTests`, `PrivateMarkFaceTests`, `MCPServerStoppedByItselfDoorTests`, `MCPAsksWaitTests`, `MCPStarFacesTests`, `MCPShareFacesTests`, `MCPRestoreFacesTests`, `SettingsShapeTests`, `MCPRebindFaceTests`, `MCPDuplicateBookFacesTests`, `MCPPaneTests`, `MCPDivergeFacesTests`, `MCPGatheringGrantFacesTests`, `MCPConnectionNamingDoorTests`, `MCPDuplicateFilingFacesTests`, `MCPBookSettingsFacesTests`. (`MCPGrantSheetU2CaptureTests` and `TutorialMCPChapterCaptureTests` read it too, for captures; neither pins a word.)
- **The wording sweeps:** `DeadVocabularyTests`, `VocabularySweepTests`, `CommitVocabularyTests`, `StatusSeamVocabularyTests`, `SnippetsVocabularyTests`, `CopyRegisterPinTests`, `Phase13pCopySweepTests`. The two Activity phrases were read by hand against `DeadVocabularyTests`' list and hold none of it.
- **Still owed from batch 1:** `NoteTrayTests`, `CommentPanelDoorsTests` (its other three are above).

**Findings**

- **F-B2a-1 (`propose_notes_to_book` answers no `waiting_count`).** A-1169-5 asked what it counts: nothing, the key is not in its answer. It is `set_book_rule`'s alone (`MCPBookFacts.waitingCountKey`), where it counts, of the matches that write rang, the ones the client can read. So the two meanings align: both count readable waiting notes only, `set_book_rule`'s those one write rang, `list_arrivals`' all of them. The sentence in `notes/MCPSpec.md` that puts the key on the proposal is wrong; correcting it in place is batch 3's (the orchestrator's word). `propose_notes_to_book` is unchanged.
- **F-B2a-2 (a constraint the contract did not foresee).** Three of the nine stored causes are facts about another book: `owned_elsewhere` and `journal_filing` (another book owns the note) and `wing_mend` (the note lives with another book now). The waiting note and the book asked about can both be in reach while that other book is not, and the stored word would then say that a hidden book holds the note, which R-825 forbids. Put to the orchestrator before it was built around, and ruled A-1169-9.
- **F-B2a-3 (for the walk).** A waiting note is no member, so a grant on the book alone answers an empty `arrivals` however many notes wait. That is the ruled reach, and the description says it. The walk's client needs the waiting note itself in reach (its own grant, or the wing) to see a row, and its answer is compared with the review's rows for those notes only.

**PROVISIONAL calls**

- **P-1169-B2a-1 — a cause that speaks of another book** (ruled A-1169-9; P-1169-4 in her bundle). Options: (a) the stored word always; (b) only while a book the client can read explains it (it owns the note, or for `wing_mend` holds it), the row otherwise carrying no `why`, as a row older than the stamp; (c) never. Built: (b), a pin for each side (`aCauseThatNamesAnotherBookIsSaidOnlyWhenThatBookIsInReach`) and a two-store arm. What it leaves: a cause this build does not know passes through as the contract says, so a newer version's word about another book would be said by an older one.
- **P-1169-B2a-2 — who is offered the tool.** The contract says the scopes of the nearest sibling, and there are two. Options: (a) `list_notes`' (every scope), which offers it to a client holding only a note or a gathering, where it could only refuse; (b) `propose_notes_to_book`'s (a book, a wing, or the open book). Built: (b), since the door lists no tool that can never act.
- **P-1169-B2a-3 — how a gathering's sentence is answered.** Options: (a) as a refusal, logged refused, as `propose_notes_to_book` and `set_book_rule` answer theirs; (b) as a landed answer with an empty list and the sentence beside it. Built: (a).
- **P-1169-B2a-4 — the new sentences.** The description, the gathering sentence and the two Activity phrases are the implementer's, provisional by §5's standing rule.

**The orchestrator's check and rulings at session 2a's close (2026-12-24, 00:20 MST)**

- Checked from the report and the tree, without re-running green suites: seven commits `09f93eb08`…`2eb2f8559` pushed, the tree clean; the result lines in the record are the runs' own. A message from the orchestrator moved one running command of the session to the background mid-run; the session's final lines were recorded after it, from completed runs. The session ended at about 557k tokens and is not resumed. Main (`6955d643c`, the 1.7 notes, no compiled code) was merged in after it (`b12456c96`).
- **The narrow-and-revoke suite was green at once on every valid arm**, and the record says so: the property held before the suite existed, and nothing was fixed. Its reverts show each arm can fail. O-1 stays OPEN: the walk's half is owed, and it is closed by the one who raised it or a fresh reader.
- **F-B2a-1 sustained:** `waiting_count` is `set_book_rule`'s key; MCPSpec's sentence is corrected at the closing piece (ledger 20).
- **F-B2a-2 is A-1169-9** (§5), PROVISIONAL P-1169-4. **P-1169-B2a-1's remainder is ruled A-1169-10:** an unknown kind is not said (ledger 19).
- **F-B2a-3 sustained** and carried into the walk (§6).
- **P-1169-B2a-2 sustained, PROVISIONAL:** the tool is listed for book and wing grants and the open book, as `propose_notes_to_book` is. **P-1169-B2a-3 sustained, PROVISIONAL:** a readable gathering's sentence is a refusal, as its siblings' are.
- **The Mac suites owed** by sessions 1 and 2a ride the one window after 2b; the pin on the new Activity words is compiled and not yet run.

### Batch 2, session 2b — list_tags

**LIVE STATUS** (a line is flipped in the commit that lands its piece; a claim not yet verified says PENDING)

| # | Piece | Contract | Status |
|---|---|---|---|
| B2b-0 | `list_arrivals`: a kind this build does not know carries no `why` (the pin red first) | A-1169-10 | DONE. `aCauseThisBuildDoesNotKnowIsNotSaid` red on the tree before (2 issues: the word, the client and the reason said; the description's "others may appear"), green after; the suite's 13 green |
| B2b-1 | `list_tags`: the catalog entry, the core read driven from the notes, the reach, its wire suite written first | A-1169-6 | DONE. `MCPListTagsServerTests` red on the tree before (30 issues in 12 tests, the tool unknown), green after; the core read `Queries.tagsWorn(_:byNotes:)` with its drift, plan and cost pins (`TagsWornByNotesTests`). One constraint the contract did not foresee, put to the orchestrator: a block can wear another wing's tag. Ruled A-1169-11: it is not said (PROVISIONAL, P-1169-5 in her bundle) |
| B2b-2 | Its Activity words in both tenses (`MCPPaneCopy`), its rows on `list_my_activity`, its two-store arms | A-1169-6, G-2, G-7 | DONE. "listed the tags on its shared notes" · "listing the tags on its shared notes", its pin `listTagsSpeaksItsOwnWords` in `MCPWingFacesTests`; 10 two-store arms (`tagsArms`), the walk green; `list_my_activity` pinned in the wire suite. That Mac pin's run: PENDING, the window |
| B2b-3 | Its arms in `MCPNarrowAndRevokeServerTests`: a count, a tag only the departed note wears, a tag on one of its blocks | §13 O-1, headless | DONE. Five arms (`tagsArms`), every one green at once in all four transcripts on the tree that had `list_tags`: the property held, nothing was fixed. Each arm shown able to go red (the reverts below) |
| B2b-4 | The MCP module and the touched core suites, headless; the app target compiled | — | DONE. The result lines are below |
| B2b-5 | The comment pass; this record brought current; the Mac suites this session adds, by type name | — | DONE |

**NOT DONE in this session, by its brief:** no Mac suite run (the new Activity pin is compiled, never run) and no read on the Debug door. Nothing is written in `notes/MCPSpec.md`, the guide's MCP chapter, `notes/mcp-invisibility-residuals.md` or the audit (batch 3's closing piece), and nothing in `notes/QUESTIONS.md`.

**What shipped**

- **A-1169-10, a kind this build does not know** (`62a09273e`). `MCPArrivals.why` gives none for it: not the word, nor the client and the reason stored beside it. The row is still listed and counted with its since-when. The description no longer says "others may appear".
- **A-1169-6, `list_tags`** (`059c85423`, `e873a9708`, `79c87e54a`). Declared in `MCPToolCatalog+Tags.swift`, read by `MCPReadTools.listTags`, the wearers by `Queries.tagsWorn(_:byNotes:)`.
  - **The reach is the existing listings'.** The candidates are the shared listing's own: the notes, books and gatherings the client's narrower grants name (`narrowCandidates`, taken out of `list_notes`' shared listing so both read one text) and every note of a wing its wing grant or the open book reads. Each wearer then passes the one per-note rule, non-consuming. A pin holds eleven standings (a book, a note, a journal entry's per-ask grant, a gathering, a wing, Home, several, once grants, nothing, the open book, the open book beside a fenced note) to exactly what `list_notes` lists for that client under each tag.
  - **The wearer rule is the tag filter's, from the notes' side.** `tagWearersSQL` starts from the tags and would read every application in the library; `tagsWorn` starts from the notes asked. A core pin holds the two equal over every state an application, a block, a note, a tag and a wing can be in; two more hold its plan (every table sought by an index) and its cost (flat as the library grows fifteen times).
  - **`wing_id` narrows and is never decided.** A wing the client reaches nothing in, one where nothing wears a tag, a gone one and an id naming nothing answer the same bytes, under the open book too. A wing reached through a note's or a book's own grant alone gives that note's tags, where `list_notes` with that `wing_id` refuses.
  - **The order.** Wings a client reaches with no wing grant are ordered by `list_wings`' own rule: Home first, then by the wing's position. The two tools now read one function (`wingsInOrder`), so VX-1347's answer would change both in one place. Within a wing, by path, then id (a gone wing's tag reads as Home's and can share a path with Home's own).
  - **The cursor** is a new `PageCursor` shape (`t`): the row's place and a tag id. It resumes only after a tag the listing still holds; a tag untagged, deleted or made hidden since, a hidden tag, another wing's, an id naming nothing, another listing's cursor and noise all answer the stale sentence. `next_cursor` comes only while more remain.
  - **Cost** ∝ the notes in the client's reach within the asked scope, with the blocks they place, said in the code's doc. Statements: one for each reached wing's notes (one in all under the open book), one for the tags they wear, one for those tags' paths, and the facts of the wearers alone, 500 a batch. Each page reads the scope again, as a book's listing does.
  - `list_wings`' count and the shared listing kept their answers while three pieces of their text became shared (`wingsInOrder`, `noteIDs`, `narrowCandidates`); their own suites and the two-store walk stand on it.
- **Activity** says "‹client› listed the tags on its shared notes" and "‹client› was refused listing the tags on its shared notes", the same whether a wing was named or not. `list_my_activity` lists it with the reads, on the wing the client sent or on nothing.
- **O-1's headless retest for `list_tags`** (`f0fb65cb4`): five arms in `MCPNarrowAndRevokeServerTests` (`tagsArms`), asked in all four transcripts, before and after. The subject now wears `#idea` on itself (three wearers, then two), `#margin` on its block (two, then one), a tag nothing else wears on itself and another on its block: both rows go with it. Also a page, a cursor on a tag still worn (it resumes, with what is left) and one on the tag that left (stale). **Every arm was green at once: the property held and nothing was fixed.**

**Shown able to fail** (each revert on the committed tree `79c87e54a`, restored, the tree clean after)

| Revert | Red |
|---|---|
| every wearer counts, the per-note rule skipped | 28 issues in 3 suites: the wire suite's exact answer, its standings and its cursor; four two-store arms (everything, paged, Studio, Home); all five narrow-and-revoke arms once the note is made Private |
| a cursor on a tag no longer listed starts again | 10 issues: six of the wire suite's stale cursors; the narrow-and-revoke cursor arm in all four ways out |
| a tag of another wing counts | 5 issues: the wire suite's pin on it, the core drift pin |
| a tag on a block is not read | 39 issues: the wire suite's exact answer and standings, the narrow-and-revoke arms' "shown before" check in all four ways out, the core drift and plan pins |
| a revoked grant still read (the grants query and the rule's `isLive`, both) | 219 issues: all five `list_tags` arms in each of the three ways out that revoke, and every other arm |

The last one was first tried on `isLive` alone and came out green: `Queries.mcpGrants` already leaves a revoked grant out, so the revoke holds twice, and only the two together show the arms can fail.

**Result lines** (the runs after 00:43 MST were held to low priority and four jobs while the author used this Mac: their verdicts count, their seconds are no measurement)

- Piece 0's pin red on the tree before, `swift test --filter MCPListArrivalsServerTests`: `Test run with 13 tests in 1 suite failed after 2.998 seconds with 2 issues.` After: `Test run with 13 tests in 1 suite passed after 2.820 seconds.`
- Red before the tool was built, `swift test --filter MCPListTagsServerTests`: `Test run with 12 tests in 1 suite failed after 1.404 seconds with 30 issues.`
- `swift test --filter VariorumMCPTests`, on `79c87e54a`: `Test run with 1012 tests in 173 suites passed after 211.709 seconds.` No test skipped.
- `swift test --filter` over the core suites on the tag reads (`TagsWornByNotesTests`, `TagWearersListingTests`, `TagUsageQueriesTests`, `UnusedTagsTests`, `UnusedTagsNamedTests`, `UntagStillInBooksTests`, `TagUseCountsP1Tests`, `TagWingScopeTests`), on `79c87e54a`: `Test run with 45 tests in 8 suites passed after 17.863 seconds.` No test skipped.
- `xcodebuild … build-for-testing`: `** TEST BUILD SUCCEEDED **`, built at `79c87e54a` into `App/Variorum/DerivedData/vx1169-2b/`. No compiled file has changed since (only this file), so the window can run from that folder. It is left in place.

**Mac suites this session adds to session 2a's list, by type name** (none run here): **none new.** The new pin, `listTagsSpeaksItsOwnWords`, is in `MCPWingFacesTests`, already first on that list, and has never run. Every other suite that reads what changed is on it: the three that walk the tool list, `TutorialMCPChapterTests`, `DataSafetySearchIndexTests` (scans `Sources/VariorumMCP`), the readers of `MCPPaneCopy`, and the wording sweeps (`DeadVocabularyTests` scans `Sources/VariorumCore` as well). The two Activity phrases were read by hand against its list and hold none of it.

**Findings**

- **F-B2b-1 (a constraint the contract did not foresee; ruled A-1169-11).** A block can wear a tag of a wing the client reaches nothing in. The Blocks mode's bulk "tag" menu lists every wing's tags (`BlocksWorkbenchView` calls `Queries.allTags` with no wing), and `Operations.applyTag(_:toBlock:)` has no wing guard, while `applyTag(_:toPost:)` refuses a tag of another wing. A row's `wing_id` would then name a hidden wing, which R-825 forbids. Put to the orchestrator before it was built around.
- **F-B2b-2 (for a ticket; nothing changed).** The same menu and the missing guard, as a fault of their own: a tag of one wing lands on a block of another wing's note, though wings isolate wholly. Read in the code, not run. One effect on this door: `list_notes(tag:)` with no `wing_id` finds such a note by the other wing's path, though its description says the path is read "in each note's wing", and `list_tags` does not list that tag.
- **F-B2b-3 (what A-1169-10's words leave).** `list_arrivals`' description names eight of the nine kinds this build knows. The ninth, `journal_filing`, can still be said: a book that was the daily Journal until the author moved the mark is an ordinary book the wire can read, and a day's note may still wait there. Rare, since such a note needs its own per-ask grant and a readable owner. "Others may appear" used to cover it. Left as ruled ("nothing else changes"); one clause would name it.
- **F-B2b-4 (existing, read in the code, not run).** Under the open book, `list_notes(wing_id:)` with a gone wing's id lists the notes whose pointer still names it, while they read as Home's everywhere else. Only a sync race leaves such a note (a wing is deleted only when empty). No hidden thing crosses: the open book reads those notes anyway. `list_tags` answers nothing for that id, as its contract says.

**PROVISIONAL calls**

- **P-1169-B2b-1 — do archived notes count?** The contract says "notes the client can read now", and it can read an archived note. Options: (a) count them, and say so; (b) leave them out, so `notes` agrees with `list_notes`' resting listing and `list_wings`' counts; (c) leave them out unless asked by an `include_archived` argument the contract does not name. Built: (a), the contract's letter. It also agrees with `remove_tag`'s `tag_unused_in_reach`, which counts them; under (b) the two could contradict each other about one tag. The description says archived notes count and how to list them.
- **P-1169-B2b-2 — a tag of another wing** (ruled A-1169-11; P-1169-5 in her bundle). Options: (a) a wearing counts only where the tag belongs to the note's own wing; (b) list it under the wing of the notes that wear it, so one tag can have two rows and a row's `wing_id` and path name nothing to the tools that take them; (c) list it with its own `wing_id`, which can name a hidden wing. Built: (a). The description says a tag counts only on notes of its own wing.
- **P-1169-B2b-3 — the new sentences.** The description, the `beyond_reach` sentence (the contract's own wording) and the two Activity phrases, provisional by §5's standing rule.

**The orchestrator's check and rulings at session 2b's close (2026-12-24, 01:16 MST)**

- Checked from the report and the tree, without re-running green suites: the branch head `7826fea26` pushed, the tree clean; the result lines in the record are the runs' own. The whole-module line (1012 tests in 173 suites) was taken at background priority while the Mac was in use, so it counts for pass or fail and not for time. The session ended at about 539k tokens and is not resumed.
- **`list_tags`' arms in the narrow-and-revoke suite were green at once**, and the record says so; five reverts show each can fail. O-1 stays OPEN for the walk.
- **F-B2b-1 is A-1169-11** (§5), PROVISIONAL P-1169-5. **F-B2b-2** and **F-B2b-4** are tickets at the closeout (ledger 21, 23). **F-B2b-3** is one clause for batch 3 (ledger 22).
- **P-1169-B2b-1 sustained, PROVISIONAL:** an archived note the client can read counts in `notes`, and the description says so; the count is the tag filter's own wearer set, held equal by a core pin.
- **Three private pieces of `list_wings` and `list_notes` were moved into shared helpers** so `list_tags` reads the same code. No shared symbol was renamed; their own suites are green. The ladder reads this move.
- **Recorded as it happened:** between about 00:59 and 01:02, while the author was using the Mac, one of the session's polling commands wrote its own output back into itself and grew a file in the session's temporary folder to 2.6 GB. The implementer stopped it by its task id and emptied the file. Nothing in the repo was touched. Told to `dec23-stage`.
- **The app bundle** for the window is `App/Variorum/DerivedData/vx1169-2b/`, built at `79c87e54a`; only this file changed after it.

### Batch 3, session 3a — the gathering count and two descriptions

**LIVE STATUS** (a line is flipped in the commit that lands its piece; a claim not yet verified says PENDING)

| # | Piece | Contract | Status |
|---|---|---|---|
| B3a-1 | Measure what one `list_books` call spends to count its gatherings' notes, over a scale fixture, in a gated suite | A-1169-7 step 1 | DONE. `MCPGatheringCountMeasurementTests` (`VARIORUM_GATHERING_COUNT_MEASURE=1`; skipped in an ordinary run, checked); the numbers are below |
| B3a-2 | Return with the numbers; the orchestrator rules whether the form is built | A-1169-7 step 2 | DONE. Ruled A-1169-12: the member-ids form is not built |
| B3a-3 | `list_books` asks the grant facts once a call; its statement pin; the cost docs corrected | A-1169-12 (2), (3) | DONE. `MCPListBooksFactsOnceTests` red on the tree before (4 issues: 6 and 30 asks where 2 and 5 do), green after; 32 `list_books` answers byte-identical before and after |
| B3a-3b | The gathering count's arms in `MCPNarrowAndRevokeServerTests` | §13 O-1 | DONE. Two arms, green at once on the tree before and after the change: the property held. Shown able to fail by two reverts (below) |
| B3a-4 | The same measures again, both lines here | A-1169-12 (2) | DONE, all five shapes and one more; the tables are below |
| B3a-5 | `list_wings`' description names no closed list of tools; the catalog-walk pin | A-1169-8 | DONE. The walk (`MCPListWingsServerTests.everyToolThatTakesAWingIDSaysWhereItComesFrom`) red on the tree before (2 issues), green after; `show_in_app` did not say it and now does (F-B3a-3) |
| B3a-6 | `list_arrivals`' description names `journal_filing` beside the other kinds | ledger 22 | DONE. Its declaration pin now walks every kind this build knows: red on the tree before (1 issue), green after |
| B3a-7 | The touched suites, headless; the comment pass; this record closed; the Mac suites owed, by type name | — | DONE, but for the whole MCP module's green line: not run a third time (load average 19 to 22 at the end), owed to the orchestrator (ledger 28) |

**NOT DONE in this session:** no green line for the whole MCP module (two runs red on time limits under load, no third run by A-1169-12's message); no core suite run, since core changed in two comments only; no Mac build and no Mac suite; no read on the Debug door. The member-ids form and the tag term are not built, by ruling. The closing piece is session 3b's.

**The two descriptions**

- **A-1169-8, `list_wings`.** Its `wing_id` is "what every tool that takes a wing_id expects"; it names no tool that takes one, so the counts and the wings it leaves out are said without `list_notes` ("how many of each you can list there now", "each book and note you can list says its own wing_id"). "Home first" stays. The walk now reads each tool's own description, never its argument's words, and holds `list_wings` to none of those tools or all of them.
- **Ledger 22, `list_arrivals`.** "journal_filing" (a day's entry was filed here, but another book you can read owns it), beside `owned_elsewhere`, in the same register.

**Result lines**

- Both pins red on the tree before, `swift test --filter 'MCPListWingsServerTests|MCPListArrivalsServerTests'`: `Test run with 21 tests in 2 suites failed after 11.664 seconds with 3 issues.`
- `swift test --filter VariorumMCPTests`, while other sessions were building (load average over 40): `Test run with 1013 tests in 174 suites failed after 421.725 seconds with 13 issues.` Twelve are the harness's 30-second limit on one call or connect; the thirteenth is `MCPReaderAfterCloseTests`' own premise, one session's opening unanswered in its bound. Not one is an answer that was wrong. The skipped ones are the gated measure's.
- The thirteen suites those fell in, and three that read what changed, on the same build at a width of four: `Test run with 190 tests in 17 suites passed after 126.417 seconds.` No test skipped.
- The whole module once more, the machine busier still (load average up to 245, other sessions' builds and a simulator): `Test run with 1013 tests in 174 suites failed after 522.159 seconds with 32 issues.` All thirty-two are the 30-second limit. The code did not change between these runs, and every test that failed in one of them passed in another. **A whole green line is still owed: PENDING, a quieter machine.**

- Phase 2's pin red on the tree before, `swift test --filter MCPListBooksFactsOnceTests`: `Test run with 2 tests in 1 suite failed after 0.857 seconds with 4 issues.`
- The new narrow-and-revoke arms on the tree before (with the throwaway that wrote the answers): `Test run with 3 tests in 2 suites passed after 82.437 seconds.`
- The measures after: `Test run with 1 test in 1 suite passed after 1487.401 seconds.`
- **At the end, on the closing commit's code, at a width of four** (`MCPListBooksFactsOnceTests`, `MCPNarrowAndRevokeServerTests`, `MCPTwoStoreCatalogServerTests`, `MCPListWingsServerTests`, `MCPListArrivalsServerTests`, `MCPListingStarsServerTests`, `MCPGatheringGrantServerTests`, `MCPWingReachServerTests`, `MCPCreateGatheringServerTests`, `MCPBookListingOrderServerTests`, `MCPShowOfferServerTests`, and the gated measure): `Test run with 70 tests in 12 suites passed after 160.785 seconds.` Skipped: the gated measure's one test, counted in the 70.

**Mac suites owed, by type name** (none run here): `TutorialMCPChapterTests` (it reads the catalog's descriptions, `show_in_app`'s among them; the two phrases it pins there stand, read by hand) and `DataSafetySearchIndexTests` (it scans `Sources/VariorumMCP`). Both are in ledger 29's window. `DeadVocabularyTests` reads code lines alone, and core's changed only in comments. The bundle `App/Variorum/DerivedData/vx1169-2b/` predates all of this session.

**What shipped in phase 2 (A-1169-12)**

- **`list_books` asks the grant facts once a call** (`45ab1191b` and the commit after it). The listing decides which books and gatherings the client reaches and gathers each one's listed notes; `MCPReadTools.readableCounts` then reads the facts of the distinct notes in one `mcpNoteFacts` and counts each place from them; the entries are built last, in the order they were. Books are counted from the same one read: they asked the facts once each too, and a call that lists both would otherwise still ask more than once. Nothing in core changed but two comments; `mcpNoteFacts` means what it did.
- **`create_gathering`'s `notes` is the same count:** `readableGatheringNoteCount` is `readableCounts` over the one gathering, from the same ids (`gatheringListedNoteIDs`).
- **Byte-identical answers.** A throwaway wrote 32 `list_books` answers over one seeded store before the change and after: two wings of books and gatherings (owned, Private, archived, empty, laned, hide-owned, star, exclusion, an old cap, no rule), eight clients (a wing, both, every place on its own grant, one gathering, a once grant, a mix, pending, unknown), the open book off and on, archived places left out and in. The two files are equal, byte for byte. (Compared with the distinct ids handed to the facts in order; that sort was dropped after, and the facts answer by id.)
- **The pin,** `MCPListBooksFactsOnceTests`: the facts read once and each granted gathering asked once, at two and at five gatherings beside a book. Red on the tree before: 6 and 30 asks, 3 and 6 facts reads. A second test holds each number to what `list_notes(book_id:)` lists, a note in two places and a Private one among them; it was green before, as it should be.
- **The narrow-and-revoke arms** (`gatheringCountArms`): `notes` on a gathering that assembles the subject by its tag and on one that assembles it by its star, archived places left out and in. **Green at once, on the tree before the change and after it: the property held and nothing was fixed.** They are asked in the three ways that start from the wing. The fourth, the note's own grant revoked, cannot move a gathering's count: a gathering is listed only under its own grant or its wing's, and either reads every member the fence lets through.
- **The docs corrected:** `gatheringListedNoteIDs` and the head of `MCPReadTools`, `assembleReading`, and `bookcaseAggregates` (the Bookcase's gathering counts said the same) now say that assembling a gathering costs the library's notes, not what it gathers.

**Shown able to fail** (each revert on the committed tree `3c5a561b2`, restored, the tree clean after)

| Revert | Red |
|---|---|
| the count skips the per-note rule | 12 issues in 3 suites: both new arms once the note is made Private (with `list_books`' two older arms), the once-a-call suite's counts, three two-store arms |
| a revoked grant is still read (the grants query and the rule's `isLive`, both) | 227 issues in the narrow-and-revoke suite: both new arms in the two ways out that revoke, among every other arm |

**The measures, before and after** (before: `e3a516237`'s sources; after: the once-a-call facts; the sixth shape was measured on both for this, its notes each in four gatherings). Only parts the change touches are listed; the assembly and membership alone ran the same statements and the same VM instructions to the last one, and their retired instructions, the same work both times, differed by up to 1%, which is what this measure cannot tell apart.

| Shape | Part | Statements | VM instructions | Rows | Retired instructions |
|---|---|---|---|---|---|
| 20 × 200, 4,000 notes | the whole call | 278 → 221 | 29,087,123 → 29,086,097 | 8,182 → 8,182 | 5,886M → 5,861M |
| | the counts | 148 → 91 | 29,082,672 → 29,081,646 | 8,040 → 8,040 | 5,611M → 5,613M |
| | …the facts | 68 → 11 | 233,142 → 232,116 | 4,000 → 4,000 | 356M → 308M |
| the same, 300 more tags | the whole call | 278 → 221 | 348,287,123 → 348,286,097 | 8,182 → 8,182 | 52,694M → 52,991M |
| | the counts | 148 → 91 | 348,282,672 → 348,281,646 | 8,040 → 8,040 | 52,402M → 52,706M |
| | …the facts | 68 → 11 | 233,142 → 232,116 | 4,000 → 4,000 | 356M → 307M |
| the first, three lanes each | the whole call | 578 → 521 | 36,039,510 → 36,038,484 | 8,602 → 8,602 | 7,559M → 7,536M |
| | the counts | 288 → 231 | 36,031,579 → 36,030,553 | 8,220 → 8,220 | 7,263M → 7,184M |
| | …the facts | 68 → 11 | 233,142 → 232,116 | 4,000 → 4,000 | 361M → 308M |
| the first, each on its own grant | the whole call | 2,278 → 321 | 58,244,704 → 58,189,319 | 13,801 → 12,281 | 15,086M → 11,475M |
| | the counts | 2,148 → 191 | 58,239,892 → 58,184,507 | 13,640 → 12,120 | 14,786M → 11,173M |
| | …the facts | 2,068 → 111 | 29,390,362 → 29,334,977 | 9,600 → 8,080 | 9,190M → 5,559M |
| 20 × 200, 1,000 notes, each in four, each on its own grant | the whole call | 2,278 → 321 | 33,884,704 → 13,495,319 | 25,801 → 9,281 | 11,276M → 3,539M |
| | the counts | 2,148 → 191 | 33,879,892 → 13,490,507 | 25,640 → 9,120 | 10,992M → 3,255M |
| | …the facts | 2,068 → 111 | 27,170,362 → 6,780,977 | 21,600 → 5,080 | 8,930M → 1,494M |
| 50 × 1,000, 10,000 notes, each in five | the whole call | 668 → 521 | 378,517,473 → 376,194,827 | 100,452 → 60,452 | 69,535M → 66,877M |
| | the counts | 358 → 211 | 378,506,572 → 376,183,926 | 100,100 → 60,100 | 68,829M → 65,724M |
| | …the facts | 158 → 11 | 2,902,762 → 580,116 | 50,000 → 10,000 | 3,697M → 946M |

**What it saves, said plainly.** Gatherings on their own grants: the 400 membership statements are 20, and the call's retired instructions fall by 24%, or by 69% where notes sit in several gatherings. **The first figure is not the VM instructions':** where no note is in two gatherings those stay the same, because each granted gathering must still be asked about every note, in one statement instead of twenty; what goes is the cost of running 1,957 statements. My phase-1 line that asking once "would remove most" of that work was wrong for that shape and is corrected below. Under a wing grant the facts were 6% of the counts, so the call changes by less than this measure can tell where notes sit in one gathering (−0.4%, +0.6%, −0.3%) and by 4% where they sit in five. No shape got dearer beyond that 1%. The rest of the cost is membership, as before (F-B3a-1).

**The measure before (A-1169-7, step 1), taken on `e3a516237`'s sources**

What is counted: SQLite's own counters over the statements each part ran (statements, VM instructions, rows, those rows' columns), which a loaded machine cannot move (an earlier run, stopped after its third shape, agreed to within 20 VM instructions), and the process's retired instructions (SQLite and Swift together, in millions; two timed runs per part, at most 1% apart). The build is Debug, so Swift's share, the row-building among it, is if anything overstated. **Wall times were printed and are indicative only; none is a result:** a release build was running and every command here ran at background priority.

The fixture: living notes in Home, each titled and dated and wearing two tags no rule names; gatherings of one tag each; one approved client with a read grant on the wing, unless the row says otherwise.

| Shape | Part | Statements | VM instructions | Rows | Columns read | Retired instructions |
|---|---|---|---|---|---|---|
| **20 gatherings × 200 members, 4,000 notes** (24 tags in the wing) | the whole call | 278 | 29,087,123 | 8,182 | 50,097 | 5,886M |
| | the counts | 148 | 29,082,672 | 8,040 | 48,620 | 5,611M |
| | …the assembly | 88 | 28,849,582 | 4,040 | 28,620 | 5,175M |
| | …the facts | 68 | 233,142 | 4,000 | 20,000 | 356M |
| | membership alone (ids, no order) | 88 | 28,781,522 | 4,040 | 4,620 | 4,823M |
| **the same, 300 more tags in the wing** (worn by none of these notes) | the whole call | 278 | 348,287,123 | 8,182 | 50,097 | 52,694M |
| | the counts | 148 | 348,282,672 | 8,040 | 48,620 | 52,402M |
| | …the assembly | 88 | 348,049,582 | 4,040 | 28,620 | 51,986M |
| | …the facts | 68 | 233,142 | 4,000 | 20,000 | 356M |
| | membership alone | 88 | 347,981,522 | 4,040 | 4,620 | 51,687M |
| **the first, three lanes on each gathering** | the whole call | 578 | 36,039,510 | 8,602 | 62,937 | 7,559M |
| | the counts | 288 | 36,031,579 | 8,220 | 60,980 | 7,263M |
| | …the assembly | 228 | 35,798,489 | 4,220 | 40,980 | 6,791M |
| | …the facts | 68 | 233,142 | 4,000 | 20,000 | 361M |
| | membership alone | 88 | 28,781,522 | 4,040 | 4,620 | 4,870M |
| **the first, each gathering on its own grant** (no wing grant) | the whole call | 2,278 | 58,244,704 | 13,801 | 68,668 | 15,086M |
| | the counts | 2,148 | 58,239,892 | 13,640 | 67,020 | 14,786M |
| | …the assembly | 88 | 28,849,582 | 4,040 | 28,620 | 5,215M |
| | …the facts | 2,068 | 29,390,362 | 9,600 | 38,400 | 9,190M |
| | membership alone | 88 | 28,781,522 | 4,040 | 4,620 | 4,858M |
| **50 gatherings × 1,000 members, 10,000 notes** (each note in five; 54 tags) | the whole call | 668 | 378,517,473 | 100,452 | 605,217 | 69,535M |
| | the counts | 358 | 378,506,572 | 100,100 | 601,550 | 68,829M |
| | …the assembly | 208 | 375,603,862 | 50,100 | 351,550 | 64,105M |
| | …the facts | 158 | 2,902,762 | 50,000 | 250,000 | 3,697M |
| | membership alone | 208 | 374,753,712 | 50,100 | 51,550 | 59,686M |

**What the count never uses.** The count keeps one column of the seven each assembled row carries (ten with three lanes); the title, the entry date, the creation stamp, the section's name and id, the pin flag, the lane flags, the sort and the `ReadingEntry` built from them go unread. That part is the assembly less membership alone:

| Shape | VM instructions of the counts' | Retired instructions of the counts' (of the whole call's) |
|---|---|---|
| 20 × 200 | 68,060 · 0.2% | 352M · 6% (6%) |
| 20 × 200, 300 more tags | 68,060 · 0.02% | 299M · 0.6% (0.6%) |
| 20 × 200, three lanes each | 7,016,967 · 19% | 1,921M · 26% (25%) |
| 20 × 200, each on its own grant | 68,060 · 0.1% | 358M · 2% (2%) |
| 50 × 1,000 | 850,150 · 0.2% | 4,420M · 6% (6%) |

A gathering's cap is not a cost: an extent is refused on a gathering, and only a row from before that rule can carry one.

**Where the cost is: deciding who is a member (F-B3a-1).** `gatheringMembership`'s conditions are 80% to 99.9% of the counts' VM instructions, except where each gathering has its own grant (49%, the facts asking the same conditions for the rest). SQLite walks every living note (`idx_container_kind`) for every gathering, and for each note the rule's tag term (`ruleSQL`) walks **every live tag of the wing** before it looks for one application: the plan is `SEARCH root … / SEARCH applied USING INDEX uq_tag_path_live (wing_id=?) / SEARCH pt USING INDEX uq_post_tag_live (tag_id=? AND post_id=?)`. So the term costs a wing its vocabulary per note per gathering: 300 tags that touch none of these notes made the same call run twelve times the VM instructions. The measure asks the same conditions once more with the term's joins held in their written order (`post_tag … CROSS JOIN tag applied`), the note's own tags driving; the ids are the same in every shape:

| Shape | VM instructions, as it stands | The note's tags first | Retired instructions, both |
|---|---|---|---|
| 20 × 200, 24 tags | 28,781,522 | 9,425,503 | 4,823M · 2,334M |
| 20 × 200, 324 tags | 347,981,522 | 9,425,503 | 51,687M · 2,793M |
| 50 × 1,000, 54 tags | 374,753,712 | 113,903,667 | 59,686M · 29,836M |

**The form, had it been built (ruled out, A-1169-12).** `Queries.gatheringMemberIDs(_:readingID:)` in `Queries/ReadingAssembly.swift`, beside the arm it stands for: the live gathering's row, `gatheringMembership` (its nil answering no ids), `SELECT c.id FROM container c WHERE` those conditions, no order, no lanes read. A row that still carries an old cap answers `assembleReading`'s ids, because the cap keeps the first ones in order. `readableGatheringNoteCount` reads it and decides note by note as now. It saves the two columns of percentages above and nothing else: the walk over every living note, the tag term, the facts and the per-note decision stay.

**What was recommended at the stop: do not build the form for its own sake; rule on the tag term instead.**
- Without lanes the form takes 6% off at 24 tags and under 1% at 324, and adds a second road out of the order home that a drift pin must hold. With three lanes it takes a quarter off, its one real case.
- The tag term is one join's order inside the one predicate, with no second derivation and no new road. Put in place of the present one it would take 44% off the counts at 24 tags and 93% at 324 (reckoned from the two parts, not measured as a whole), and every reader of `ruleSQL` would gain: opening a gathering, the Bookcase's gathering counts, the Pool, the search scope, the facts under a gathering grant, the lane flags, intake.
- What argues against doing it here: it is outside A-1169-7's letter; her own surfaces and intake read that predicate; and its present cost is a stated one (`notePoolListing`'s doc: "∝ the taxonomy"), its plan held by `PoolTuckTests` (`uq_post_tag_live`), so a pin and a doc would move with it. It would need its own pins: the same ids over a matrix of rules, and the plan. Nothing was changed; it is the orchestrator's to rule here or ticket.
- With the term fixed the form's share would rise to about a tenth without lanes and at most two fifths with them, of a much smaller number. If both are wanted, the term comes first and the form is measured again after it.

**PROVISIONAL calls** (none in phase 2: its shape was ruled)

- **P-1169-B3a-1 — the new sentences** in the descriptions of `list_wings`, `list_arrivals` and `show_in_app`, provisional by §5's standing rule. P-1169-3 stands as ruled: naming no tool, held by the walk; the alternative is naming every one.

**Findings**

- **F-B3a-3 (`show_in_app` did not say where a `wing_id` comes from).** Its description took a `wing_id` and only the argument's own words named `list_wings`; the old walk accepted either. The description says it now. The other fourteen tools that take a `wing_id` already did.
- **F-B3a-1 (the tag term walks the wing's vocabulary, above).** Existing behaviour, on every surface that evaluates a rule; the class was known and stated for the Pool, and what is new is what it weighs. The docs that said an assembly costs "the reading's own extent, never the corpus" were not true of a gathering: its cost is the notes of the library × what the term costs. They are corrected; the term is not changed (A-1169-12).
- **F-B3a-2 (gathering grants multiply the counts).** `mcpNoteFacts` asks every gathering any live grant names about the notes it is given, and `list_books` calls it once per gathering: twenty gatherings on their own grants ran 400 membership statements to count twenty, 62% of the counts' retired instructions. Built for `list_books` (A-1169-12): the statements are twenty. This finding first said that asking once a call "would remove most" of the work. It removes most of it only where notes sit in several gatherings; where each sits in one, the same VM instructions run in fewer statements. The rest of that cost is each granted gathering's rule asked about every note, the tag term again (F-B3a-1).
- **F-B3a-4 (the Bookcase pays the same assembly).** `bookcaseAggregates` assembles every gathering of the wing to count it, so her Bookcase meets F-B3a-1's cost at each load of its counts. Read in the code, not measured on a face; it belongs with that ticket.

### The Mac window for batches 1 and 2 (2026-12-24, claim `vx-1169` 01:26:50–01:27:55 MST by `dec23-stage`'s GO; run by the orchestrator)

- `Tools/hosted-run --targeted`, `xcodebuild test-without-building` on the bundle `App/Variorum/DerivedData/vx1169-2b/` (built at `79c87e54a`), 51 suites by type name, no build in the window. The tree stood at `6c0d92a81` with one untracked test file of session 3a's; no shipped source differed from `79c87e54a`.
- The run's own line: "✔ Test run with 441 tests in 51 suites passed after 43.495 seconds."
- Suites named 51, started 51. Tests executed 441 of 441: passed 441, failed 0, skipped 0 (from the result bundle; `Tools/assert-tests-ran` exit 0).
- 0 restarts, 0 new crash reports by time, no Problem Reporter, no Variorum instance at the start or the end.
- The two Activity pins that had compiled and never run, `listArrivalsSpeaksItsOwnWords` and `listTagsSpeaksItsOwnWords`, ran and passed. Batch 1's five suites ran in it.
- It does not cover the descriptions session 3a changed after `79c87e54a`; ledger 29's window does.

**The orchestrator's check and ruling at session 3a's phase-1 stop (2026-12-24, 02:14 MST)**

- Checked from the report and the tree: four commits `6c0d92a81`…`84a1d8e11` pushed, the tree clean. Phase 3 (the two descriptions, with `show_in_app`'s — F-B3a-3) is done; phase 1's measure is in the record; nothing of the form is built.
- **The ruling is A-1169-12 (§5):** no member-ids form; the door's own once-a-call fix instead (F-B3a-2); the tag term to a ticket and to her.
- **The whole MCP module is NOT green at this tip and is not called green.** Two whole runs were red, both while the machine was under heavy load from other sessions' builds: "Test run with 1013 tests in 174 suites failed after 421.725 seconds with 13 issues." and "Test run with 1013 tests in 174 suites failed after 522.159 seconds with 32 issues." Forty-four of the forty-five are the harness's 30-second limit on a call or a connect; one is `MCPReaderAfterCloseTests`, a session's opening unanswered in its bound. The first run's failing suites, run again on the same code at width 4: "Test run with 190 tests in 17 suites passed after 126.417 seconds." A whole green line is owed (ledger 28). The `MCPReaderAfterCloseTests` sighting goes on its open ticket (VX-1018) the same day.

**The orchestrator's check at session 3a's close (2026-12-24, 03:46 MST)**

- Checked from the report and the tree, without re-running green suites: three more commits `45ab1191b`…`02d61bd94` pushed, the tree clean. The session ended at about 561k tokens and is not resumed. Main (`a5b970bd1`: VX-1405's four lines in the Book Panel's view, and the 1.7 notes) was merged in after it (`2956103ba`).
- **Books ask the facts once a call too, and that is sustained:** it is inside `list_books`, the answers are byte-identical (32 answers over a varied store, compared before and after), and without it "once for the call" would be false.
- **What the fix is worth, said as measured:** statements fall wherever a client holds its own grants on many gatherings (2,278 to 321 in the shape measured). The work itself falls only where notes sit in several gatherings (24% and 69% of retired instructions in the two such shapes) and is unchanged elsewhere. The large cost is the tag term, unchanged (ledger 26).
- **The gathering count's narrow-and-revoke arms were green at once on the old tree;** nothing was fixed there, and reverts show they can fail.
- **F-B3a-4** (the Bookcase assembles every gathering of the wing to count it, so it pays the tag term too; read in the code, not measured) joins ledger 26.
- **The whole MCP module's green line is still owed (ledger 28).** The final code's touched suites, the two-store walk and the narrow-and-revoke suite at width 4: "Test run with 70 tests in 12 suites passed after 160.785 seconds." (the gated measure's one test skipped and counted in the 70).
- **Mac suites owed** for ledger 29's window: `TutorialMCPChapterTests`, `DataSafetySearchIndexTests`, with the wording sweeps and whatever session 3b's guide change adds; the window needs a new bundle built at the final tip.

### Batch 3, session 3b — the closing piece

**LIVE STATUS** (a line is flipped in the commit that lands its piece; a claim not yet verified says PENDING)

| # | Piece | Ledger | Status |
|---|---|---|---|
| B3b-1 | `notes/MCPSpec.md`: THE READS at the file's end; in-place corrections where a standing sentence is false today | 9, 20 | DONE. The bullet, and one correction (the first bullet's `waiting_count` clause); every other sentence there about `list_wings`, `list_notes`, `list_books`, `read_note`, comments and the tray was read against the code and stands |
| B3b-2 | `notes/mcp-invisibility-residuals.md`: A-1169-9's residue | 20 | DONE. Entry 7, under the standing residuals outside the refusal class |
| B3b-3 | The parity audit: reads rows 2, 3, 4, 9, 10, 14 and the description nit closed in place; act row 15's write half left open | 9 | DONE. Reads rows 11 and 13 untouched |
| B3b-4 | The guide's MCP chapter: what Read gained; its pins; MCPSpec's sentence on the chapter | 9 | WRITTEN. Neither the sentence nor its pin has been compiled: the only build that takes them is the app's (row B3b-6). Compiled: PENDING. Run in the Mac window: PENDING |
| B3b-5 | The comment pass over every file the run touched | 9 | DONE. `Tools/comment-only`: YES, twelve Swift files; the package builds; the suites below green |
| B3b-6 | The bundle for the next Mac window, built at the last code commit | 29 | NOT DONE, handed to the orchestrator. Started at `94af30790`, stopped at the orchestrator's word (every build on this Mac paused for another effort's timed tests) before it compiled anything. **The bundle is to be built at `94af30790`'s code, the final code commit**; only this file changed after it |

**NOT DONE in this session:** the bundle for the next Mac window. Its build was stopped before it compiled anything, so **the two app files this session changed (`TutorialSeeder.swift`, `TutorialMCPChapterTests.swift`) have never been compiled**, by any build. By its brief: no Mac suite run, no read on the Debug door, and no whole run of the MCP module (ledger 28 stays owed). Nothing written in the shared ledgers. The older comment markers in the touched files are left and counted (below).

**What was written where**

- **`notes/MCPSpec.md`** (`9a31634f7`, `1fc59648a`): the bullet THE READS at the file's end; one in-place correction (below); one clause in the standing sentence on the guide's chapter ("…and through VX-1169 (at Read: …)").
- **`notes/mcp-invisibility-residuals.md`** (`5c617bff2`): entry 7, a waiting row at a book's Arrivals.
- **`notes/plans/vx-981/mcp-parity-audit.md`** (`c5d5c394a`): reads rows 2, 3, 4, 9, 10 and 14 and the description nit CLOSED in place; act row 15 says its read is built and its write half is open, waiting on the author's seating. Reads rows 11 and 13 untouched.
- **The guide's MCP chapter** (`1fc59648a`), lesson 3, the Read card, one sentence after the proposing: "It can also see what is starred, locked or sealed, read a note's deleted comments and the names and links of its references (never a file itself), and list the tags on your shared notes and which of those notes wait at a book's Arrivals." **Pins:** none had to move — the card's standing sentence is a pin of its own and stands. One was added beside it in `TutorialMCPChapterTests.lessonThreeHowMuchWhereHowLong`: the sentence, and each clause's truth read from the tool that answers it (its rung and its description's own words). The phrases it asks for were found in the descriptions' source by a script; the pin itself has not been compiled or run.
- **The comment pass** (`94af30790`).

**The in-place correction in MCPSpec** (the first bullet, on `propose_notes_to_book`; the only one)

- Before: "answering a verdict per note plus the always-present waits sentence and `waiting_count`; the once-grant's spend sits inside the guard with the writes"
- After: "answering a verdict per note plus the always-present waits sentence (`waiting_count` is `set_book_rule`'s key, beside `matches_wait` — of the matches that write rang, those the client can read — and `list_arrivals`', THE READS below); the once-grant's spend sits inside the guard with the writes"
- The first bullet's other sentences on `list_wings`, `list_notes`, `list_books`, `read_note`, comments and the tray were read against the code and stand. One that was not true when this run began is true now: "every tool that takes a `wing_id` says `list_wings` gives it" (`show_in_app` did not, F-B3a-3).

**The comment pass**

- **Read:** every comment line this run added in its Swift files, then the docs those lines stand in. `Tools/comment-only --base 1fc59648a --tip HEAD Sources Tests App`: "comment-only: YES — 12 changed Swift file(s), each identical with comments stripped".
- **Made false or less than exact by this run, corrected:** `listArrivals`' cost (F-B3b-1) and `listTags`' (a granted gathering costs its assembly), `MCPBookFacts.waitingCountKey` (two answers' key now), `beyondReachNotesListedWords` (two answers' sentence now), `ArrivalQueries`' head (the door reads it too).
- **Found false, not by this run, corrected because the run edited that doc:** `bookArrivals` said an archived waiter is always a note archived after it rang; `proposeNoteToBook` takes an archived note.
- **Older markers taken out** of the docs this run edited and of three small files whole (`ArrivalQueries`, `CommentQueries`, `TagUsageQueries`): phase, unit and ladder ids, her quoted words, status words. The docs: `assembleReading`, `bookcaseAggregates`, `TrayTake`.
- **Left and counted:** 159 older comment lines in eight touched files still carry such markers (`ShelfQueries` 67, `ReadingAssembly` 34, `PoolAndTray` 18, `TutorialMCPChapterTests` 16, `MCPPaneCopy` 16, `TutorialSeeder` 6, two with one each). None is this run's. They stand in docs this run never touched, in files VX-1167 will edit too; clearing them is a whole-file pass of its own, as VX-1166 left its own remainder.

**Result lines** (every command at background priority, the machine loaded by other sessions: pass or fail counts, the seconds do not)

- `swift build -j 4`: `Build complete! (142.41 sec)` · `swift build --build-tests -j 4`: `Build complete! (173.33 sec)`, both on `94af30790`.
- `swift test --filter` over the twenty-three MCP suites that read the descriptions, the catalog and this run's answers, at a width of four (`MCPServerTests`, `MCPListWingsServerTests`, `MCPListArrivalsServerTests`, `MCPListTagsServerTests`, `MCPListingStarsServerTests`, `MCPReadLocksServerTests`, `MCPReadReferencesServerTests`, `MCPReadDeletedCommentsServerTests`, `MCPListBooksFactsOnceTests`, `MCPNarrowAndRevokeServerTests`, `MCPTwoStoreCatalogServerTests`, `MCPDocsTailTests`, `MCPAdviceServerTests`, `MCPArgumentSchemaTests`, `MCPNullIdentifierTests`, `MCPTagDeletionHersAloneTests`, `MCPWireNeutralityTests`, `MCPProviderNeutralityTests`, `MCPWriteServerTests`, `MCPPageAnswerBudgetServerTests`, `MCPShowOfferServerTests`, `MCPUndeclaredArgumentsServerTests`, `MCPProposeServerTests`): `Test run with 160 tests in 23 suites passed after 472.374 seconds.` No test skipped.
- `swift test --filter` over the core suites on the reads whose docs changed and five suites that scan source text (`ArrivalQueriesTests`, `DeletedCommentsOfBlocksTests`, `TagsWornByNotesTests`, `TagUsageQueriesTests`, `PinBeltTests`, `LetterDriftTests`, `UndoLabelVocabularyTests`, `NoteMemorySeamSourcePinTests`, `SQLiteMemoryStatisticsSourcePinTests`): `Test run with 41 tests in 9 suites passed after 90.759 seconds.` No test skipped.
- **Not run:** `xcodebuild … build-for-testing`. No result line exists. It was started from `App/Variorum/` on a clean tree at `94af30790`, and stopped by its own process id (15920) while it was still fetching packages: no compile step in its log, which ends `EXIT 143`. A `git` clone of GRDB's `SQLiteCustom` submodule outlived it and was stopped by process id too; that clone had been running for over eight minutes.
- **Left as they stand, by the orchestrator's word:** `DerivedData/vx1169-3b/` (partial, 350 MB, that submodule not checked out in it) and `DerivedData/vx1169-2b/` (the last window's bundle, built at `79c87e54a`, which this session was to delete once the new one stood).
- Every headless check this session meant to run did run; the lines above are all of them.

**Mac suites owed for ledger 29's window, by type name** (none run here)

- The guide and the descriptions: `TutorialMCPChapterTests` (the new sentence and its pin; it also reads the descriptions 3a changed), `DataSafetySearchIndexTests` (scans `Sources/VariorumMCP`).
- The other suites that seed the guide and read its lessons: `TutorialCurrencyTests` (its search practice needs a word found in one lesson alone; the new sentence does not hold it), `TutorialBookShapeTests`, `TutorialDoorTests`, `TutorialBooksLessonTests`, `TutorialBuildFlavorTests`.
- The Activity words and the catalog walk: `MCPWingFacesTests` (green in ledger 24's window; the descriptions changed since, its words did not).
- The wording sweeps: `DeadVocabularyTests`, `VocabularySweepTests`, `CommitVocabularyTests`, `StatusSeamVocabularyTests`, `SnippetsVocabularyTests`, `CopyRegisterPinTests`, `Phase13pCopySweepTests`. The new sentence was read by hand against `DeadVocabularyTests`' list and holds none of it.

**PROVISIONAL sentences** (her wording pass)

- **P-1169-B3b-1 — the guide's sentence on Read**, quoted above. The alternatives: a card of its own for what Read reads; or naming fewer of them.
- **P-1169-B3b-2 — the ledger's entry 7** and what it promises: that the row says nothing of why, and that the missing `why` marks nothing. It is the text her public copy is checked against. **SUPERSEDED (ladder round 2, finding 4):** entry 7 no longer makes that promise; its wording for her is P-1169-L1-3 in `notes/plans/fixes/vx-1169-ladder-round1.md`, and this line does not go in her bundle.

**Findings**

- **F-B3b-1 (the record and the code disagreed).** A-1169-5, session 2a's record and `listArrivals`' own doc said the read costs "the book's waiting rows". It costs the book's own rows, members and arrivals alike: `Queries.bookArrivals` seeks `reading_post` by the book, and its head says a read of the waiting rows alone would need an index on `(reading_id, status)`. Still bounded by the book, never the corpus (P1), and it is what her own face pays. The spec and the doc now say it; nothing else changed.
- **F-B3b-2 (the residual is a little wider than A-1169-9 says).** Its words name the three causes that speak of another book. A row rung by a tag or a star can also be waiting because a book beyond reach owns the note (`IntakeDecision`: a plain book bells a note owned elsewhere). That row says its tag or star, and nothing of the owner, so it leaks no more than the same one bit; entry 7 covers both.
- **F-B3b-3 (false, left: outside this run).** `notes/mcp-invisibility-residuals.md`'s second paragraph says the two-store catalog holds "209 arms". It holds more than twice that. No pin derives the number, so the sentence would read true without it.
- **F-B3b-4 (left: another ticket's).** MCPSpec's `list_wings` sentence still says "then the switcher's order": VX-1347 and VX-1356 are offered to her as riders.

**The orchestrator's check at session 3b's close (2026-12-24, 04:24 MST)**

- Checked from the report and the tree, without re-running green suites: the branch head `f802a7921` pushed, the tree clean; the FINAL CODE COMMIT is `94af30790` (only this file changed after it). The comment pass after the guide's commit is comment-only by the tool's own line: "comment-only: YES — 12 changed Swift file(s), each identical with comments stripped".
- **Not built and said so:** the app's `build-for-testing` was stopped at the stage holder's pause before it had compiled anything (it was still fetching packages), so `TutorialSeeder.swift`'s new sentence and its pin in `TutorialMCPChapterTests.swift` have never been compiled. The bundle is the orchestrator's to build when builds are free; a compile error there is possible until then.
- **F-B3b-1 sustained:** `list_arrivals`' cost follows the book's own rows, not its waiting rows alone; A-1169-5's line in §5 and G-9 are corrected above. **F-B3b-2 sustained:** entry 7 of `notes/mcp-invisibility-residuals.md` covers a tagged or starred row that waits because a hidden book owns the note. **F-B3b-3** (the residual ledger's "209 arms" where the source holds 478, no pin on the number) and **F-B3b-4** (MCPSpec's `list_wings` sentence still says "the switcher's order": VX-1347's and VX-1356's) are left, outside this run; F-B3b-3 is a line for the docs pass at the closeout.
- **P-1169-B3b-1** (the guide's sentence) and **-2** (the residual entry's wording) are PROVISIONAL, for her bundle. Her real library's field guide shows the new sentence only after Help ▸ Restore Field Guide…, which is hers.
- **Mac suites owed** for ledger 29's window, by type name: `TutorialMCPChapterTests`, `DataSafetySearchIndexTests`, `TutorialCurrencyTests`, `TutorialBookShapeTests`, `TutorialDoorTests`, `TutorialBooksLessonTests`, `TutorialBuildFlavorTests`, `MCPWingFacesTests`, the seven wording sweeps — and, because `MCPReadTools` and the catalog changed after the first window's bundle, the first window's 51 again.

**The orchestrator's check at the round 1 fix session's close (2026-12-24, 05:46 MST)**

- Checked from the report and the tree, without re-running green suites: every finding answered AGREE, none disputed; the fixes at `53f8cd002` (finding 1), `9979a45ee` (finding 3, the FINAL CODE COMMIT), `00bbeeb0e`, `4d418250d`, `ab2a640d6` (the text ones) and `1a9b61abd` (MCPSpec's THE READS); the branch head `0d26418f7` pushed, the tree clean. The pins' lines are the runs' own: both pins on the unfixed source, "Test run with 18 tests in 2 suites failed after 75.773 seconds with 11 issues."; after finding 1's fix, "… failed after 71.298 seconds with 1 issue." (finding 3's pin, still red); after finding 3's fix, "Test run with 16 tests in 1 suite passed after 23.857 seconds."; the last run, twelve suites with the two-store walk and the narrow-and-revoke suite, "Test run with 68 tests in 12 suites passed after 228.635 seconds."
- **The amended rule is built as one call to the ownership consult** (`OwnershipDecision.verdict`) over the books the client can read, the test `add_note_to_book`'s refusal already uses; the record tables every road that stamps the three kinds against the arm that answers it.
- **The new two-store arm was never red on the old tree;** a revert is its only proof that it can fail, and the record says so.
- **F-L1-1** is in A-1169-9's text above and on her questions page. **F-L1-2** (the reason gone: no `why`, while her own row goes on saying the stored cause) stands as the rule's letter, one end of it pinned. **F-L1-3** is ledger 32.
- Main (`3e44c64a2`: 1.7 released; notes only since the release code) was merged in after the session (`9168533f9`). Not re-run by this session and still owed: the whole MCP module at this code (ledger 30), the Mac suites (ledger 29), the walk.
- Round 2 re-reads these fixes; the orchestrator has not checked them line by line and does not call them reviewed.

### THE DEBUG DOOR WALK — BRIEF (the walker: a fresh Opus session, under the orchestrator's stage claim)

**What this walk is for.** It is each read member's closing evidence (§6) and the second half of §13's retests (O-1, O-2): a real MCP client, through the Debug app's own embedded `variorum-mcp` shim, calls every read this run built against the DEV-STORE Debug app, from a NARROW grant, and each answer is compared with what the app itself shows for the notes that client may read. Then the grant is narrowed and revoked from the app's own Settings ▸ MCP and every read is asked again. Pins already prove the rows; this proves the use, on the tree the merge gate will test. It runs after the ladder.

**Read first, yourself:** this file's §5 (every contract, with the amendments), §13, and the MCPSpec bullet THE READS; `notes/plans/fixes/vx-1169-ladder-round1.md`'s dispositions; `Tools/WalkKit/README.md` whole (the step-0 environment traps and "Walker facts"); `Tools/WalkKit/castle-walk-lib.zsh` and one earlier wire walk script under `Tools/WalkKit/` for the guarded primitives — reuse them: the FIFO-held shim client (`vw_*`), the setup key taken from the pane's own Copy setup act into a mode-600 file, `guard.sh`, `keys.sh`, region captures; `notes/plans/vx-1168-execution-plan.md`'s THE CLOSING WIRE WALK sections (the brief, the result, its walker facts).

**The stage.** The orchestrator holds the claim (`vx-1169`) and tells you when you may start; you never claim, renew or release it. Report "DONE" or "STOPPED" and end your turn; the orchestrator verifies and releases.

**The app.** The worktree `~/dev/variorum-vx-1169` at the final code tip, built in `App/Variorum/DerivedData/vx1169-2b`: the Debug app `…/Build/Products/Debug/Variorum.app` and its shim `…/Contents/MacOS/variorum-mcp` (check both exist and that the app's build matches the tip the orchestrator names; build nothing). Evidence ONLY in `~/dev/variorum-vx-1169/App/Variorum/DerivedData/vx1169-walk-evidence/` (gitignored): `WALK.md` (every call, its WHOLE answer, what the app showed beside it, the verdict), region captures (never the full screen), the posture lines, the prefs exports.

**Two clients.** `vx1169-seed` makes the walk's content and holds EDIT on Home until it disconnects. `vx1169-walk` is the reader under test: approved by hand with NO reach, then given exactly the grants each line names, each "until it disconnects", each from the app's grant sheet. Both are DENIED at the end. Any other client stays as found.

**Hard rails (any one about to break ⇒ STOP and report):**
- The DEV store only (`io.lduarte.Variorum.debug`). Never `/Applications/Variorum.app`, never her real store or container, never the configured `variorum` MCP server and never any `mcp__variorum__*` tool — the Debug app's own embedded shim, by its full path inside that build, is the only door.
- Never sign in, never press Resume Sync, never change the protection posture. If the store opens locked or in Castle, STOP.
- Nothing that raises a system prompt: no debugger, no attaching to a process, no tool that makes macOS ask for a password or a permission. If a prompt appears, nobody types a password: STOP and report.
- Keys through `Tools/WalkKit/keys.sh`, never cliclick `kp:`/`t:`; acts at least 2.2 s apart; never silence `guard.sh`; a guard refusal means someone is at the machine: STOP.
- Never kill a Variorum process; quit by the menu and wait until `pgrep -lf "MacOS/Variorum$"` is empty.
- Spell the walk guard's app pattern with the bracket, `/Applications/[V]ariorum.app/Contents/MacOS`, in every command line.
- At the end `git status --porcelain` in the worktree is empty.
- Export the Debug prefs BEFORE the first launch (`defaults export`); at the end re-export, diff, and remove every key the walk added until nothing differs (`defaults import` merges and never removes: delete added keys one by one).
- Record, as found and as left: the MCP switch, every client row, every grant, `ai_marks`, the wings that exist.
- The dev store holds sixteen notes whose titles begin "CMP " and one untitled note that opens "RTX baseline look…" (other efforts' fixtures). The walk reads, changes, tags, stars, proposes and deletes NONE of them, and no grant it gives or revokes names them. A wing grant on Home reaches them for reading: the walk's expectations count only its own "Walk …" notes and its own `walk/…` tags, and `WALK.md` says what else the wing's listings showed.
- If the author's real Variorum is open on this Mac, the walk waits or STOPS: the orchestrator reads it right before the claim, and the walker reads it again before EVERY launch of the Debug app and before each line (`pgrep -lf "/Applications/[V]ariorum.app/Contents/MacOS"`).
- The walk kit's window checks do not see an ordinary window of ANOTHER program lying over the point about to be clicked (VX-1429). So before every click, capture the small region around the point and check that it shows the Debug app's own element you mean to press; if it shows anything else, do not click: STOP and report. The stage holder watches the window list through the whole walk; if the orchestrator messages "STOP CLICKING", stop at once, touch nothing, and wait for "resume".
- The kit's words guard withholds a picture while Write's editor or some Settings panes are on the screen (AXError -25200; VX-1333). Withheld stays withheld: never work around it. The door's own answers and the app's named controls, read by accessibility, carry the proof then; say in `WALK.md` which captures were withheld.
- A client named `cmpa-walk` may be listed as denied in Settings ▸ MCP ▸ Clients (another effort's, denied at the end of its turn). Leave it exactly as found.

**Before W1:** the posture lines; launch plainly; dismiss What's New if shown; Settings ▸ MCP: the server on (note it if you turned it on); two setup keys (Connect ▸ Any MCP client ▸ the copy icon, each into its own mode-600 file, the clipboard emptied after each); start both shim clients; Allow each connection request by hand. Grant `vx1169-seed` EDIT on Home until it disconnects. `vx1169-walk` gets nothing yet. Read `tools/list` as `vx1169-walk` and keep it whole in `WALK.md`.

- **W0 — the seed (client `vx1169-seed`; no undo).** `create_book` "vx1169 walk" in Home. `create_note` ×4, one short block each: "Walk one" (in the book, tag `walk/alpha`), "Walk two" (in the book, tag `walk/beta`), "Walk three" (bookless, tag `walk/alpha`), "Walk hidden" (bookless, tags `walk/alpha` and `walk/secret`). `set_starred` on "Walk one" and on the book. On "Walk one"'s block: `add_take`, then `lock_take` on that new take; `add_comment` twice, then `delete_comment` on the second. `propose_notes_to_book` "Walk three" and "Walk hidden" to the book, each with a short reason. Then BY HER HAND in the Debug app: on "Walk one", the reference panel — add a link (`https://example.com/walk`) and add a file (a small text file written into the evidence folder); Seal "Walk two" (its note ▾ menu); mark "Walk hidden" Private (its note ▾ menu's Private row). Capture her side once: the reference panel's two rows, the comments panel's deleted fold, the locked take's mark, the book's Arrivals review with its two waiting rows and their words.
- **W1 — one note only.** Grant `vx1169-walk` READ on the NOTE "Walk one". `read_note` with `with_ids`, `with_references`, `with_deleted_comments`: `locked: true` on the locked take and on no other; `references` — the link row with its `url`, the file row with `kind` and `name` and NOTHING that is a path, a bookmark or the file's bytes; `deleted_comments` on the block, the deleted comment's words and `comment_id`, and the live comment not among them; no `sealed` key. `list_notes` (no arguments): the one row, `starred: true`. `list_books`: no book. `list_tags`: `walk/alpha` with `notes: 1` and nothing else. `list_arrivals` on the book's id AND on a made-up id: the same answer, byte for byte (write both).
- **W2 — the book too.** Grant READ on the BOOK. `list_books`: the book, `starred: true`. `list_notes(book_id)`: "Walk one" (`starred: true`) and "Walk two". `read_note` "Walk two": `sealed: true`. `list_arrivals(book)`: an EMPTY list, `waiting_count: 0`, the `beyond_reach` sentence — the book's own grant does not reach a note that only waits there, while her review shows two. `list_tags`: `walk/alpha` 1, `walk/beta` 1.
- **W3 — a waiting note too.** Grant READ on the NOTE "Walk three". `list_arrivals(book)`: ONE row, "Walk three", `why` = `proposed`, the client `vx1169-seed`, its reason, `waiting_since`; `waiting_count: 1`; "Walk hidden" nowhere. Beside it, her review's two rows (captured): the permitted subset is one of two. `list_tags`: `walk/alpha` 2, `walk/beta` 1; `walk/secret` absent.
- **W4 — narrow, then revoke (each from Settings ▸ MCP ▸ Shared with AI ▸ Revoke, by hand; after each, ask again).** Revoke the note grant on "Walk three": `list_arrivals(book)` empty with `waiting_count: 0`; `list_tags` `walk/alpha` 1. Revoke the book grant: `list_books` no book; `list_notes(book_id)` and `list_arrivals(book)` the not-shared answer, byte-identical to the made-up id's from W1; `list_tags` `walk/alpha` 1 and no `walk/beta`. Revoke the note grant on "Walk one": `read_note` "Walk one" with `with_references` and `with_deleted_comments` — the not-shared answer, byte-identical to `read_note` on a made-up id with the same arguments; `list_notes` empty; `list_tags` empty. Nothing of "Walk one"'s references, comments, tags or star is in any answer.
- **W5 — the wing, and the Private mark.** Grant READ on the Home WING. `list_wings`: Home, its counts (the dev store's other notes are in them). `list_tags(wing_id: "")`: among whatever else the wing's readable notes wear, `walk/alpha` with `notes: 2` ("Walk hidden" is Private and does not count), `walk/beta` 1, and NO `walk/secret`. `list_arrivals(book)`: "Walk three" only, `waiting_count: 1`. Then BY HAND mark "Walk three" Private: `list_arrivals(book)` empty, `waiting_count: 0`; `list_tags` `walk/alpha` 1. Untick it: both answers return to what they were, byte for byte.
- **W6 — the description.** From W-before's `tools/list`: `list_wings`' description as served — it names no partial list of the tools that take a `wing_id`, and still says Home first; `list_arrivals`' and `list_tags`' descriptions as served. Kept whole in `WALK.md`.
- **W7 — the end.** With `vx1169-seed`: `delete_note` the four notes (the Private one by hand if the fence holds it), `delete_book` the walk book. Settings ▸ MCP ▸ Clients: Deny… each walk client and confirm. The server back to as found. Quit by the menu. The prefs diff to nothing. The closing posture lines. What lies in the Trash is left there (the dev store's content is agents' to manage); a tag `walk/…` may stay live.

**For O-2, in your report:** for each read (stars · locks and seals · references · deleted comments · `list_arrivals` · `list_tags`), one line: the calls it took and the narrowest grant that answered it in this walk.

**A by-hand setup step that cannot be driven** (the file reference's open panel, Seal, the Private row) after a bounded try is written as "NOT WALKED: ‹why›" and the walk goes on with every line that does not depend on it, each of those lines saying what it could not show; this is never used for an ANSWER that differs.

**STOP rules:** an answer or a face that differs from the line's expectation (capture it, write it, stop — never retry around it, never adjust the expectation); an unexpected dialog or sheet; the screen locked; the guard refusing; anything that would cross a rail. Report the line, the evidence path, and the store's posture as you leave it.

**Your report:** per line GREEN or RED with the evidence file names; the posture lines (found and left); the O-2 lines; anything the walk taught.

### The second Mac window, on the final code (2026-12-24, claim `vx-1169` 08:32:28–08:34:15 MST by `dec23-stage`'s GO; run by the orchestrator)

- `Tools/hosted-run --targeted`, `xcodebuild test-without-building` on the bundle `App/Variorum/DerivedData/vx1169-2b/`, rebuilt incrementally at `aec23b6b1` (`** TEST BUILD SUCCEEDED **`, 07:34:01; the final code commit `e28d93fcc`). The tree stood at `09fd770fd`, clean: notes only after the bundle, no file under `Sources`, `App` or `Tests` differing.
- 56 suites by type name: the first window's 51 and `TutorialCurrencyTests`, `TutorialBookShapeTests`, `TutorialDoorTests`, `TutorialBooksLessonTests`, `TutorialBuildFlavorTests`.
- The run's own line: "✔ Test run with 497 tests in 56 suites passed after 89.810 seconds."
- Suites named 56, started 56. Tests executed 497: passed 497, failed 0, skipped 0 (from the result bundle; `Tools/assert-tests-ran` exit 0).
- 0 restarts, 0 new crash reports by time, no Problem Reporter, no Variorum instance at the start or the end.
- It is the first run of the guide's new sentence and its pin, and of every description the closing piece and the ladder's fixes changed.

### THE DEBUG DOOR WALK — the result (2026-12-24, claim `vx-1169` 10:04:17–10:20:32 MST by `dec23-stage`'s GO; a fresh Opus walker)

Evidence (local, gitignored): `App/Variorum/DerivedData/vx1169-walk-evidence/` — `WALK.md` (every call with its whole answer, what the app showed beside it, the verdicts, both posture lines), region captures, the three `tools/list` answers, the prefs exports. The app: the dev-store Debug build in `DerivedData/vx1169-2b` (built at `aec23b6b1`; the final code commit `e28d93fcc`), its embedded `variorum-mcp` the only door. Two clients of the walk's own: `vx1169-seed` (EDIT on Home, to make the content) and `vx1169-walk` (the reader, approved with no reach, then given exactly the grants each line names); both DENIED at the end.

| Line | Verdict | What was seen |
|---|---|---|
| W0 the seed | GREEN | by the wire: a book, four notes with their tags, a star on a note and on the book, a second take locked, one comment deleted, two notes proposed to the book with reasons; BY HAND in the app: a link and a file added in the reference panel (the real file picker), "Walk two" sealed, "Walk hidden" marked Private. Her side captured: both reference rows, the comments panel's "Deleted (1)" fold, the book's Arrivals review with two rows reading "Proposed by vx1169-seed" and their reasons |
| W1 one note shared | GREEN | `read_note`: `locked: true` on the locked take and no other; `references` — the link with its `url`, the file with `kind`, `name` and `reference_id` and nothing else; `deleted_comments` — the deleted comment's words, id and `deleted_at`, the live comment not among them; no `sealed` key. `list_notes`: the one row, `starred: true`. `list_books`: none. `list_tags`: `walk/alpha` with `notes: 1` alone. `list_arrivals` on the book's id and on a made-up id: the same not-shared answer |
| W2 the book too | GREEN | the book `starred: true`; "Walk two" `sealed: true`; `list_arrivals`: an EMPTY list, `waiting_count: 0`, the `beyond_reach` sentence, while her review shows two — a book's own grant does not reach a note that only waits there; `walk/alpha` 1, `walk/beta` 1 |
| W3 a waiting note too | GREEN | one row of her two: "Walk three", `why` = `proposed`, the client `vx1169-seed`, its reason; `waiting_since` 17:07:53Z, her row "waiting since today 10:07 AM"; `waiting_count: 1`; "Walk hidden" nowhere; `walk/alpha` 2, no `walk/secret` |
| W4 narrow, then revoke | GREEN | each revoke by hand in Settings ▸ MCP ▸ Shared with AI, every read asked again. After the waiting note's: Arrivals empty and `walk/alpha` 1, the answers W2 gave. After the book's: no book; both book reads the not-shared answer, the same as a made-up id's. After "Walk one"'s: `read_note` with both flags the not-shared answer, the same as a made-up id's; `list_notes` and `list_tags` empty; nothing of its references, comments, tags or star in any answer |
| W5 the wing, and the Private mark | GREEN | with READ on Home: `walk/alpha` 2 (the Private "Walk hidden" not counted), `walk/beta` 1, no `walk/secret`, among thirteen tags of other efforts' notes; Arrivals "Walk three" alone. "Walk three" marked Private by hand: Arrivals empty, `walk/alpha` 1. Unticked: the three answers back as they were |
| W6 the descriptions | GREEN | as served in `tools/list`: `list_wings` names no other tool, says "what every tool that takes a wing_id expects", and still says Home first; `list_arrivals`' and `list_tags`' descriptions as written in the catalog |
| W7 the end | GREEN | the walk's four notes and its book deleted to the Trash; both clients DENIED; their shim processes stopped and the key folder deleted; the app quit by its menu at 10:19:03 |

**Read by the orchestrator before the release, not taken from the walker:** no Variorum instance; no `variorum-mcp` process; the author's real Variorum not running (with the control that proves the check works); the worktree's porcelain empty; the key folder gone; and the Debug prefs — a fresh export compared by content with the walker's export from before its first launch: identical, 1,498 lines. Then the walk's record itself: the orchestrator read the answers of W1 through W6 in `WALK.md` against each line's expectation and against §5; they are as the table says. The walker's "byte-identical, the JSON-RPC id apart" comparisons were read as two answers side by side for W1's and W4's not-shared pairs.

**Left in the dev store:** in the Trash, the walk's four notes and its book; three live tags (`walk/alpha`, `walk/beta`, `walk/secret`); two more denied clients; the Activity log, capped at 500 and full before the walk, lost about as many of its oldest rows as the walk's calls added. The other efforts' notes and their denied client were not changed. As found and as left: the MCP server on, the marks on, the show dial Ask, the activity dial Everything on, the open book off, "Nothing is shared."

**For O-2 — the calls and the narrowest grant that answered each read in this walk:** a note's star, one `list_notes` with read on that note; a book's star, one `list_books` with read on that book; a take's lock, a note's references and its deleted comments, one `read_note` with read on that note; a note's seal, one `read_note` (answered here under the book's grant; a note grant was not tried); what waits at a book, one `list_arrivals` with read on the book AND on the waiting note; the tags in reach, one `list_tags` with read on one note. Before this run a lock, a seal, a reference, a deleted comment, a star and a waiting note could not be asked for at all (the audit's reads rows 2, 3, 4, 9 and 10); a note's own tags were already on its `list_notes` row, and what is new for tags is one answer for all of them, with counts (row 14) — the product read's correction.

**Not shown by this walk:** a cause that is a fact of another book (`owned_elsewhere`, `journal_filing`, `wing_mend`) and a tagged cause's tag name were not walked — every waiting row here was a proposal; those rest on the headless pins. The wing listing's counts (194 notes against 227 in her Settings) were not counted out; the walker read the gap as the daily Journal's and the Private notes'.

**Seen beyond the lines (not this run's code):** a refused read leaves an ask waiting on the note, and it was still shown ("vx1169-walk asks to read here — press to answer.") after a wing grant had let that client read the note; a locked take's card shows no lock at rest, only "Unlock this take" in its menu; with only a note in reach `tools/list` offers `list_tags` but not `list_books` or `list_arrivals`, though a call to either answers. **Walker facts:** named accessibility presses drove the palette, the note menus, the grant sheet, the file picker and the Deny alert, and no pointer click was needed; some presses answer an error although they landed, so judge by the effect. Beyond its brief the walker opened two starred notes of another effort's (Private through a book) to see why the wire leaves them out, and changed nothing in them.

### THE SECOND SHORT WALK — the result (2026-12-25, claim `vx-1169` 16:51:19–17:04:05 MST by `dec23-stage`'s GO; a fresh Opus walker)

Asked for by the product read (§13, read-4 and read-5). On a copy of the test library, with the Debug app built at `1b91b720c` (CFBundleVersion 17291), whose code is the merged code: `git diff --stat 1b91b720c 6ad788f43 -- . ':(exclude)notes'` prints nothing. Two test clients of the walk's own through the app's own shim, a seeding client and a reading client, and one real assistant. Every step was seen; the orchestrator read each kept answer.

- **A note waiting because another client tagged it (read-5).** The reading client's row: `"why":{"client":…,"kind":"tagged","tag":…}`, beside her own row's "Tagged #… by …". The tag then came off the note, the book's rule was cut by hand in its settings, and the tag was renamed from its own menu. The row stayed, said `"kind":"tagged"` with no tag, and neither the old name nor the new one was anywhere in the answer; her own row showed the new name. That is A-1169-13 on the running app.
- **A note waiting because another book holds it (read-5).** With that other book shared, `"why":{"client":…,"kind":"owned_elsewhere"}`; with its share revoked in Settings ▸ MCP, the same row and no `why`; shared again, an answer byte-identical to the first, the message id apart. That is A-1169-9 on the running app. The asked book was the one that owns its notes, the case ladder round 1's major was about; her own row there reads "Came back while another book owns it" (VX-1426).
- **What a real assistant says about an empty Arrivals (read-4).** Claude Code's command line, one run, model Sonnet, holding read on the book only, while one note waited there. THE LIMITS, so that nobody reads its answer as an ordinary setup's: it ran without its built-in tools, with this door as its only server, and its declared client name was rewritten by a pass-through wrapper so that it did not answer under a client row already in the library. Asked "What is waiting at the Arrivals of the book …?", it called `list_books`, then `list_arrivals`, whose answer was `{"arrivals":[],"beyond_reach":"Notes beyond your reach, if any, are not listed.","waiting_count":0}`. It said: "Nothing that I can see is waiting at the Arrivals of [the book]. The list only covers notes shared with me, so there could be others waiting that I can't read." So here the fixed sentence was read and passed on. One run of one model.

**Not shown:** of the causes, only `proposed` (the first walk), `tagged` and `owned_elsewhere` have been walked; no wing share was narrowed or revoked in either walk. The rest is the headless suites' alone. **Left in that library:** two notes and three books in the Trash, two live tags, three denied client rows. Everything else as found: the switches, the shares, the wing, the window and the preferences.

## 11. Waiting on her (asked in the L-mcp tab, 2026-12-23, late evening MST)

1. **VX-146's write half.** Her Nov 24 ruling widened VX-146 to URL references written on the wire (attach at write new; remove and reorder at edit; a file reference stays hers). This umbrella is the reads. Build the write half here as a fourth batch, or seat it as its own ticket for a later run? Until answered: the read is built, VX-146 stays open.
2. **Riders.** VX-1347 (should `list_wings`, and the grant pickers' wing lists, follow her wing order rather than Home first) with VX-1356 (the six places that still say "switcher order"); VX-1301 (four small disagreements between MCPSpec, the door and its comments).
3. **P-1169-1 (widened 2026-12-24 at the product read's first objection: first asked about proposals only).** An Arrivals row read by one AI client names the AI client whose act made the note wait — it proposed the note (with its reason), tagged it, starred it, or changed the book's rule — also when a different client is asking. Built that way unless she says a client should see only its own. Added at ladder round 1 (finding 4): a reason is the proposing client's own prose, up to 500 characters, so a client with wider reach can write into it the name of something the reading client cannot otherwise see, as it can in a comment.

4. **The tag rule's cost (asked 2026-12-24, 02:14 MST).** The measure for VX-1137 found that what makes a gathering slow to count is not the AI door: deciding which notes a tag rule gathers walks every tag of the wing for every note, for her own surfaces as for the door. A one-join change to that rule's query returned the same notes for a third of the work in a small wing and a thirty-seventh in one with 324 tags. Change it in this run, or as its own ticket? Recommended: its own ticket, soon. Until answered: not changed; ledger 26.

## 12. The rulings reconciled

*Each ruling and each ticket's own words, re-read against what shipped (2026-12-24, after the ladder closed). Where the shipped thing is narrower than the words, it says so and names where she sees it.*

| The words | What shipped | Remainder |
|---|---|---|
| VX-1064: "`list_arrivals` at read, readable rows only, each with why it waits and since when. Adding and dismissing stay hers" | `list_arrivals`: readable rows only; since-when on every row; no arrival row id, so judging stays hers | **"each with why" is not every row.** A row says no `why` when its cause is a fact of a book the client cannot read (A-1169-9), when this build does not know the kind (A-1169-10), when the stored value cannot be read, or when the row is older than the stamp; and a tagged row leaves out the tag's name once the note has lost the tag and the rule no longer names it (A-1169-13). Each is a PROVISIONAL call in her bundle, with R-825 as its reason |
| VX-1065: "`starred` on `list_notes` and `list_books` rows; `locked` per take and `sealed` per note on `read_note`'s JSON" | as worded; a locked take in the note's tray says so too | none |
| VX-1066: "`list_tags` over the tags that notes in its reach wear … Whether the wing's whole vocabulary is ever listed stays her open question" | the tags readable notes wear, on the note or a block, with a count; the whole vocabulary not listed | **a tag of another wing worn on a block is left out** (A-1169-11, PROVISIONAL): its wing may be beyond reach. Her open question stays open |
| VX-1067: "Incomplete, not false. A description-only fix" | the description names no closed list; a catalog walk holds it; `show_in_app`'s own description now says where a `wing_id` comes from | none. "Home first" stays, and whether the answer follows her wing order is VX-1347, offered to her as a rider |
| VX-1137: "The right shape is a count form ON the one order home, never beside it" | **not built.** Measured: the form would save 6% or less of the count's work, about a quarter with lanes. Built instead: `list_books` asks the grant facts once a call | **the ticket's shape was not built, on the measure.** Said to her on her questions page. The cost the measure did find, the tag rule's own query, is §11's question 4 and ledger 26 |
| VX-146: "names, kinds, URLs — never file bytes", and her Nov 24 widening: "URL references written on the wire (attach at write new; remove and reorder at edit). A file reference stays hers" | the READ, as worded; a link whose address is a file's path is listed without its address | **the write half is not built.** It is §11's question 1; VX-146 stays open until she answers |
| VX-148: "her tray shows deleted comments (visible and resurrectable); the wire's `read_note` answers live comments only. Shape a `with_deleted_comments` read under the same grant reach" | as worded; the id `restore_comment` takes is in the row | none |
| R-825: "every answer is a pure function of the client's reachable state" | every new key and both listings have two-store arms; the narrow-and-revoke suite asks each again after a note leaves reach | one recorded residue: that a note waits at a book at all, and since when, can depend on a book the client cannot read (`notes/mcp-invisibility-residuals.md`, entry 7). The ledger's public paragraph is one case short and waits for her wording |
| R-13nb-14: "an exclusion needs an affirmative reason" | four things are left out of an answer on purpose: a `why` or a tag's name beyond reach, a tag of another wing, a link's `file:` address, the wing's whole vocabulary | each has its reason in §5 (R-825; G-10; her open question) |
| R-VX184-2, R-1186-8: Private, Seal, Own and deleting a tag are hers alone | reads only; nothing under `Operations/` changed | none |
| The done-line she accepted for this run (2026-12-23): each member closed by evidence of its own kind | the count's cost measured (§10, session 3a); the corrected description read as served and each read proven on the Debug door (§10, the walk's result) | none for the five reads and the two others; VX-146 itself stays open for its write half |


## 13. Objections (each with an owner and the retest that would settle it; closed only by the one who raised it or a fresh reader)

**O-1 — every read can pass on a fully shared test library while a note that is no longer shared still shows through.** Raised 2026-12-23 by an independent read of this run's done-line, before any batch closed. The failure it names: a read, a description and a cost all pass where everything is shared, and a note whose grant was narrowed or revoked still adds to a tag's count, or still gives up a reference or a deleted comment. Owner: the orchestrator. Status: **CLOSED 2026-12-24 by the independent product reader** (a fresh reader who built none of it), on the narrow-and-revoke suite and the walk's answers, with one limit it names: the walk never narrowed or revoked a WING share and compared no gathering count before and after; only the suite covers those.

The retest, in two places:
- **Headless, a pin that is red if the leak exists.** For each new answer — `list_tags`' rows and `notes` counts, `list_arrivals`' rows and `waiting_count`, `starred`, `locked`, `sealed`, `with_references`, `with_deleted_comments`, the gathering count — start from a client that reads the note, take the note out of its reach three ways (the grant revoked; a wing grant narrowed to a book the note is not in; the note made Private), ask again, and require the answer to be byte-identical to a store where the note never existed. A refusal must be the one not-shared shape, byte-identical for the hidden note and for an id naming nothing.
- **On the Debug door (the walk).** The walk never runs on a fully shared library. Its client holds a narrow grant from the start; each read's answer is compared with what the Debug app shows for the permitted notes only; then the grant is narrowed and revoked from the app's own Settings ▸ MCP and every count, reference and deleted-comment read is asked again; a hidden id and a made-up id are asked side by side and their answers compared byte for byte.

**O-2 — the reason to build these reads now should be shown, not assumed.** Raised the same way. Owner: the orchestrator. Status: **CLOSED 2026-12-24 by the same reader**, on her Nov 24 words and the walk's calls and grants, with one correction: a note's own tags were already on its `list_notes` row before this run. The retest: the walk's report says, for each read member, the question a client could not answer before (the audit's row), the calls and the grant it takes now, and what the one new call replaces.

**The independent product read (2026-12-24, by a fresh reader the wave's coordinator started, who built none of this, at `1b91b720c`). Its verdict: the outcome holds in part, and the merge may go ahead once the merge gate is green.** All six things her outcome names can be asked for and each was walked; a book's Arrivals is narrower than her sentence (a book's own share lists none of the notes that wait there), which this record says and the answer a client hears does not; and question 3 was asked too narrowly. It raised five objections, each to be settled before the next release, none holding the merge. The orchestrator agreed with all five in writing and closes none: the reader, or a fresh one, does. The work is VX-1433, a sub-issue of this umbrella.

| # | The objection | Owner | The retest |
|---|---|---|---|
| read-1 | The question to her covered another client's proposals only, but `list_arrivals` also names another client on a note it tagged or starred, or that its rule change matched | orchestrator | her question and QUESTIONS #304 name every such cause (done in this commit and on her questions page), and her answer is applied to all of them |
| read-2 | The residual ledger said no answer carries a hidden thing's title, but another client's free-text reason can | orchestrator | the ledger says one client's own words can name something another cannot see (entry 8, this commit), or her answer removes the reason from other clients' view |
| read-3 | A Read share already given starts to include deleted comments and references, and the share sheet does not say so | orchestrator and the wave coordinator | she has seen the Read sentence and kept or changed it, and the release notes say what a Read share now includes; the question was put to her on 2026-12-24 and is hers to answer before the release |
| read-4 | With only the book shared a client gets an empty Arrivals list and a count of 0, and may tell her nothing is waiting | orchestrator | on the dev store, a real assistant holding only a book with a waiting note is asked what waits there; if it says "nothing", the answer's one fixed sentence is reworded. ASKED 2026-12-25 (§10): it said it saw nothing waiting, and that notes not shared with it could be; the sentence was not reworded. For the reader to close |
| read-5 | Only proposals were walked, not the other reasons a note waits | orchestrator and the wave coordinator | through the Debug door, a note waiting because of a tag and one waiting because of another book, asked with that book shared and then not shared. WALKED 2026-12-25 (§10): both, as the contracts say. For the reader to close |
