# VX-1169 — MCP parity: the reads (execution plan and running record)

**Ticket: VX-1169 (umbrella run) · Branch: `vx-1169-mcp-parity-reads` · Worktree: `~/dev/variorum-vx-1169` · the Pro · Shape: /run-phase**

**STATUS: OPEN (kicked off 2026-12-23).** Cast: Fable orchestrates; a fresh `opus-implementer` per batch; `opus-reviewer` on the ladder; the stage holder is the session `dec23-stage`. This run builds to ready-to-merge and stops there: no app code merges into `main` until 1.7 is released (her acceptance of the wave, 2026-12-23).

## FOR A LATER READER

*Written at the closeout from the settled facts. Until then: §9's ledger says what is done, §10's LIVE STATUS tables say where each batch stands, §11 holds what waits on her.*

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
- **G-9 — P1.** No new read scales with the corpus: `read_note`'s additions ∝ the page (note-wide carriage ∝ the note); `list_arrivals` ∝ the book's waiting rows; `list_tags` ∝ the notes in the client's reach, the class `list_wings`' counts already sit in, said in its description of cost; the gathering count never costs more than it does today.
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
- `arrivals` — the waiting notes the client can READ now, in the order they rang (her review's order). Each: `note_id`, `title`, `waiting_since` (her row's since-when: a demotion's own moment where the row carries one, else the row's birth), `archived: true` only on an archived waiter, and `why` — what her row says: `kind` (the stored word, open: a kind this build does not know passes through), `client` and `reason` when the row carries them, `tag` (the tag's path now) for a tagged cause — or the path it had with `tag_deleted: true` — and `after` for a catch-up. A row older than the stamp carries no `why`.
- `waiting_count` — how many it could list in all (readable rows only), and `next_cursor` while more remain. The cursor resumes after a note the client can read now; anything else answers the stale sentence the book listing's cursor answers (VX-859's rule).
- `beyond_reach` — always: "Notes beyond your reach, if any, are not listed."
- No arrival row id is on the wire: adding and dismissing stay hers (the audit's exception 24), and the description says so — a client proposes with `propose_notes_to_book`, she judges.
- A gathering the client can read hears in words that a gathering holds no arrivals. Anything unreachable answers the one not-shared shape. A book with nothing waiting answers an empty list.
- The implementer first reads what `propose_notes_to_book`'s `waiting_count` counts and aligns the two meanings; if that existing count includes rows the client cannot read, that is a finding for the orchestrator, not a silent change.
- Cost ∝ the book's waiting rows.
- **P-1169-1 (PROVISIONAL; put to her at kickoff, §11 question 3):** a row names the proposing client and gives its reason even when ANOTHER client proposed it, as her own row does. The reasons: the note and the book are both in reach, a client's name already rides take labels and commit messages on notes in reach, and R-13nb-14 asks for the full model within reach. The alternative: for another client's proposal say the kind alone.

**A-1169-6 — `list_tags` (VX-1066).** READ. Arguments: `wing_id` (optional; `list_wings` gives it; omitted means every wing the client reaches a note in), `limit` (1–200, default 200), `cursor`. The answer:
- `tags` — one row per tag that at least one note the client can read now wears, on the note or on a block it places (the union `list_notes`' tag filter reads): `tag_id`, `tag` (its path), `wing_id`, `notes` (how many readable notes wear exactly this tag). Ordered by wing as `list_wings` orders them, then by path. A fenced note never counts. A tag worn only beyond reach is simply absent, exactly as a path naming nothing.
- `beyond_reach` — always, one fixed sentence in P-809-1's family (PROVISIONAL wording): "Tags worn only by notes beyond your reach, if any, are not listed."
- The description says: the rows are the tags worn in reach, never the wing's whole vocabulary; `list_notes` takes a tag's path and matches the tags under it too, so its listing can be longer than `notes`.
- A `wing_id` the client reaches nothing in, a gone wing and one naming nothing answer the same empty listing (the tag filter's rule), never a refusal.
- Cost ∝ the notes in the client's reach within the asked scope (G-9), said in the code's doc; the page bounds the answer.
- **Not built, hers:** the wing's whole vocabulary (P-809-9's remainder).
- **P-1169-2 (PROVISIONAL):** `notes` counts exact wearers, not the subtree. The alternative: count what `list_notes(tag:)` would list.

Both tools: catalog entries with closed schemas, `scopes` as their nearest sibling's, Activity words in both tenses (G-7), listed by `list_my_activity` as other reads are, two-store arms (G-2).

### Batch 3 — the count, the description, the closing piece

**A-1169-7 — the gathering count (VX-1137).** In this order:
1. **Measure.** A headless measurement over a scale fixture (many gatherings, many members each), recording what one `list_books` call costs today: wall time and the statements run for the count. The numbers go in §10.
2. **Return.** The implementer stops and reports the numbers and what share of the cost is the ordering and row-building the count never uses. The orchestrator rules whether to build.
3. **Build, if ruled.** A member-ids form ON the one order home: in `Queries/ReadingAssembly.swift`, read from the ONE membership function (`gatheringMembership`), so no second derivation of the member set exists. `readableGatheringNoteCount` reads it and still decides note by note (the fence is per note). A drift pin: over a matrix of rules, hide-owned, an archived gathering, a rule-less one and a laned one, the form's id set equals `assembleReading`'s, and `list_books`' `notes` equals what `list_notes(book_id:)` lists.
4. **Measure again**, same fixture; both lines in §10 and in the handoff.

**A-1169-8 — `list_wings`' description (VX-1067).** The sentence that names the tools taking a `wing_id` stops being a closed list that can go stale: it says the `wing_id` is what every tool that takes one expects. Pinned by a catalog walk: every tool whose schema declares `wing_id` says in its own description that `list_wings` gives it, and `list_wings`' description either names none of them or all of them. "Home first" stays: it is true of the answer today, and whether the answer follows her order is VX-1347, hers. **P-1169-3 (PROVISIONAL wording):** the alternative is to name every tool, held complete by the same walk.

**The closing piece.**
- `notes/MCPSpec.md`: this run's contract lines as a NEW bullet at the file's end (THE READS), plus in-place corrections only where a standing sentence is now false.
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

**The use-shaped round (the Debug door walk)** runs once, after the ladder, under a stage claim granted by `dec23-stage`: the dev-store Debug app with its MCP server on, and a scripted test client through that build's own `variorum-mcp` shim by its full path. Every read of this run is called against real dev-store rows and its answer read: a book with a waiting note (proposed through the wire's own `propose_notes_to_book`), a starred note and book, a locked take, a sealed note, a note with a URL reference and a file reference, a block with a deleted comment, tagged notes with one beyond the fence, and `tools/list` for `list_wings`' corrected description. The MCP switch, client rows, grants and Debug defaults are recorded before and after, and left as found. This is each read member's closing evidence. The walk is run to §13's retests: its client holds a narrow grant from the start, never a fully shared library, and every read is asked again after the grant is narrowed and after it is revoked.

**The ladder:** `opus-reviewer` over the combined diff after batch 3, `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `vx-1169`, zero framing; findings and dispositions recorded in `notes/plans/fixes/vx-1169-ladder-round<N>.md` before the next round; fixes by the implementer with red-on-old pins; a fresh reviewer per round; each round that finds a new BLOCKER or MAJOR earns the next; cap five.

**Ready to merge** means: the ladder closed, the walk done, every Mac window this run asked for read from its own result line, the branch holding current `main`. The whole-Mac merge gate, the merge and the shared ledgers wait for the 1.7 release and for `dec23-stage`'s GO.

## 7. Environment traps (carried verbatim into every brief)

- Work ONLY in `~/dev/variorum-vx-1169` on `vx-1169-mcp-parity-reads`. Never the main checkout (`~/dev/variorum`), never another worktree, never switch branches.
- Headless `swift build` and `swift test --filter <Name>` on the core package run freely; a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`. `xcodebuild build` and `build-for-testing` are headless and free. **EVERY `xcodebuild test`, any simulator boot and any launch of the Debug app needs a HELD stage claim, and an implementer never claims the stage:** when a Mac suite must run, finish everything headless, commit, and end the turn saying exactly which suites (TYPE names, never file names, never a suite nested in another) need a window. The orchestrator gets the GO from `dec23-stage`.
- Never call an `mcp__variorum__*` tool: those reach her REAL library. Never open or touch `/Applications/Variorum.app`. The Debug door only, on the dev store, and only under a claim.
- Never quit or kill any Variorum process. Instance checks use `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`. Never write the walk guard's literal pattern in a command line: spell it `/Applications/[V]ariorum.app/Contents/MacOS`.
- Never add a build configuration (anything not named exactly "Debug" builds the packages Release and strips the DEBUG oracles).
- Stop a build only by the PID your own command started; never `pkill` or `killall` by pattern.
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
| 1 | VX-1065 stars on `list_notes` and `list_books` rows (A-1169-1) | batch 1 | BUILT (§10, batch 1); its read on the Debug door is owed |
| 2 | VX-1065 `locked` per take, `sealed` per note on `read_note` (A-1169-2) | batch 1 | BUILT (§10, batch 1); its read on the Debug door is owed |
| 3 | VX-146 `with_references` (A-1169-3) | batch 1 | BUILT (§10, batch 1); its read on the Debug door is owed |
| 4 | VX-148 `with_deleted_comments` (A-1169-4) | batch 1 | BUILT (§10, batch 1); its read on the Debug door is owed |
| 5 | VX-1064 `list_arrivals` (A-1169-5) | batch 2 | NOT STARTED |
| 6 | VX-1066 `list_tags` (A-1169-6) | batch 2 | NOT STARTED |
| 7 | VX-1137 the gathering count: measure, return, build if ruled, measure (A-1169-7) | batch 3 | NOT STARTED |
| 8 | VX-1067 `list_wings`' description and its pin (A-1169-8) | batch 3 | NOT STARTED |
| 9 | MCPSpec's new bullet; the guide's chapter; the audit rows closed; the comment pass | batch 3 | NOT STARTED |
| 10 | The ladder (`opus-reviewer`) | orchestrator | NOT STARTED |
| 11 | The Debug door walk | a fresh Opus walker under the orchestrator's claim | NOT STARTED |
| 12 | Ready-to-merge told to the coordinator and queued with `dec23-stage` | orchestrator | NOT STARTED |
| 13 | At the merge moment, after 1.7: main merged in, the gate, canon lines, `notes/AppSpecRecord.md`, QUESTIONS bundle, `Tools/canon-size`, MOBILE PARITY line, the handoff, the PR | orchestrator | WAITS for the 1.7 release |
| 14 | VX-146's write half (URL references written on the wire) | her answer to §11 question 1 | WAITS ON HER |
| 15 | Riders VX-1347 with VX-1356, VX-1301 | her answer to §11 question 2 | OFFERED |
| 16 | FOUND, batch 1 (F-B1-2): undoing a client's `add_take` asks no lock, so a suggestion she locked and then undid goes to the tray locked, while deleting a locked take refuses | orchestrator, at closeout | TO TICKET |
| 17 | O-1's narrow-and-revoke pins for every new answer of the run (§13) | batch 2's session for batches 1 and 2; batch 3's for its own | NOT STARTED |
| 18 | Batch 1's five Mac suites | batch 2's window | OWED |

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
| B2a-3 | The narrow-and-revoke suite: batch 1's four answers and `list_arrivals`, three ways out of reach | §13 O-1, headless | DONE. `MCPNarrowAndRevokeServerTests`: 17 arms in four transcripts (the revoke asked twice, of the note's own grant and of the wing's). Every arm green at once on the current tree: the property held, nothing was fixed. That each arm can go red: PENDING — REVERTS STARTING on `MCPReadTools.swift`, `MCPGrantQueries.swift` (nothing else is changed while they run; restore with `git restore`) |
| B2a-4 | The MCP module and the touched core suites, headless; the app target compiled | — | PENDING |
| B2a-5 | The comment pass; this record brought current; the Mac suites owed, by type name | — | PENDING |

## 11. Waiting on her (asked in the L-mcp tab, 2026-12-23, late evening MST)

1. **VX-146's write half.** Her Nov 24 ruling widened VX-146 to URL references written on the wire (attach at write new; remove and reorder at edit; a file reference stays hers). This umbrella is the reads. Build the write half here as a fourth batch, or seat it as its own ticket for a later run? Until answered: the read is built, VX-146 stays open.
2. **Riders.** VX-1347 (should `list_wings`, and the grant pickers' wing lists, follow her wing order rather than Home first) with VX-1356 (the six places that still say "switcher order"); VX-1301 (four small disagreements between MCPSpec, the door and its comments).
3. **P-1169-1.** An Arrivals row read by one AI client names the AI client that proposed the note and gives its reason, also when a different client proposed it. Built that way unless she says a client should see only its own.

## 12. The rulings reconciled

*(Written at the closeout: each ruling this run built, re-read against what shipped.)*

## 13. Objections (each with an owner and the retest that would settle it; closed only by the one who raised it or a fresh reader)

**O-1 — every read can pass on a fully shared test library while a note that is no longer shared still shows through.** Raised 2026-12-23 by an independent read of this run's done-line, before any batch closed. The failure it names: a read, a description and a cost all pass where everything is shared, and a note whose grant was narrowed or revoked still adds to a tag's count, or still gives up a reference or a deleted comment. Owner: the orchestrator. Status: OPEN.

The retest, in two places:
- **Headless, a pin that is red if the leak exists.** For each new answer — `list_tags`' rows and `notes` counts, `list_arrivals`' rows and `waiting_count`, `starred`, `locked`, `sealed`, `with_references`, `with_deleted_comments`, the gathering count — start from a client that reads the note, take the note out of its reach three ways (the grant revoked; a wing grant narrowed to a book the note is not in; the note made Private), ask again, and require the answer to be byte-identical to a store where the note never existed. A refusal must be the one not-shared shape, byte-identical for the hidden note and for an id naming nothing.
- **On the Debug door (the walk).** The walk never runs on a fully shared library. Its client holds a narrow grant from the start; each read's answer is compared with what the Debug app shows for the permitted notes only; then the grant is narrowed and revoked from the app's own Settings ▸ MCP and every count, reference and deleted-comment read is asked again; a hidden id and a made-up id are asked side by side and their answers compared byte for byte.

**O-2 — the reason to build these reads now should be shown, not assumed.** Raised the same way. Owner: the orchestrator. Status: OPEN. The retest: the walk's report says, for each read member, the question a client could not answer before (the audit's row), the calls and the grant it takes now, and what the one new call replaces.
