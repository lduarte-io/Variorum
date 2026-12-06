# VX-1236 — the docs pass intake: the course's canon-against-code findings, re-checked and seated

**Ticket** VX-1236 · **Umbrella** VX-1202 (the docs pass) · **Branch** `vx-1236-course-findings-intake` · the Air's clone

**STATUS: complete. The list is seated and her sitting on it is closed (2026-12-06, R-1236-1 to R-1236-33). Records only: no canon line, comment or code changed on this branch. PR 62 merged at her word on 2026-12-06 (`94bb68d66`).**

## FOR A LATER READER

**What this is.** The Making of Variorum course (a private repo; the Pro has a read clone at `~/dev/makingofvariorum`) had every page checked against this repo's canon and code. Its reviewers listed the places where canon, comments, public copy and code disagree. This file brings all of them here, each re-checked on `main` at `83e793193`, and then records her ruling on every one that needed her (the SITTING RECORD, R-1236-1 to R-1236-33, her words quoted).

**How to use it.** Each item has an id (A-05, B-02, …), the sentence as it stands, what the build does, where both live, its ticket, and its ruling where there is one. Quoted sentences are exact and searchable; no line numbers are given. Where she ruled a wording, the sentence to land is quoted in the sitting record and on the ticket: land it exactly.

**What the docs pass takes. Nothing in it waits on her.**

| Ticket | What lands | Her rulings |
|---|---|---|
| VX-1237 | OverallModel's I3, I4, I5 and CoreDescription's pillars 3 and 7: five sentences, each in her wording | R-1236-2, -18, -23, -24, -25, -26 |
| VX-1238 | AppSpec, SurfaceContracts, OperationContracts and the TextKit notes: eleven lines (A-05 to A-14, A-34) | A-34 is R-1236-27 |
| VX-1239 | SyncSpec: five sentences (A-15 to A-19) | none needed |
| VX-1240 | Thirteen stale comments (A-20 to A-31, A-33) | none needed |
| VX-1241 to VX-1248 | The canon line each ruling settled: Save a Version's undo, the snippet's name, a branched take's place, undoing an AI's text edit, the grant check, SyncSpec §6's metadata row, SyncSpec's phone premise, the unknown-tool answer | R-1236-5 to -11; VX-1242 by S4-27e |
| VX-1251 | Castle wording: rule 8, the ledger line, the walk's stages 1 and 11, each in her wording; the walk page regenerated from its fixture | R-1236-16, -17, -19, -21, -22 |
| VX-1253 | An AI edit's commits named as quiet commits; where people learn the 90-day tidying. Drafts come to her; only strings she approves land, with the tests that pin them. A site sentence goes onto VX-1201; a field-guide sentence onto VX-1284 | R-1236-4 |
| VX-1254 | `notes/mcp-invisibility-residuals.md` narrowed (a draft comes to her). The two sentences on the site's MCP guide page are NOT this pass: they are written onto VX-1201 | R-1236-3 |
| VX-1256 | A one-line dated correction in the three lanes-run records that say "round 5 clean" (E-01); the other ten records left as they are | R-1233-42, in her other session |

**What the planning session's check added (2026-12-06; its record is `notes/plans/vx-1233-dec-5-sitting.md`).**

- **The site is out of this pass** (her word to that sitting, R-1233-40: "make a ticket for the copy but it doesn't have to be in this run"). The copy umbrella is VX-1288. The site sentences that VX-1244, VX-1253 and VX-1254 settle are written onto VX-1201, so the site's MCP guide page is edited once, later. Nothing in the site's repo is touched here.
- **One sentence is edited once, in one commit naming every ticket it serves.** VX-1192 with VX-1241 (the ⌥⌘Z lines; VX-1192 leads). VX-1245 with A-10 of VX-1238 and VX-1244's SurfaceContracts clause (the "every AI write" sentence in AppSpec §12 and its SurfaceContracts twin; VX-1245 leads). VX-1247 with A-19 of VX-1239 (one SyncSpec §7 paragraph; VX-1247 leads). VX-1184 takes the twin of A-22 in `VariorumMCP/MCPSession.swift`.
- **VX-1242's stale sentence stands twice** in OperationContracts ("never `name`": the `poolDragCopy` entry and the presentation entry). Both change.
- **VX-1251 and VX-485 land whole, with the tests** (rule 8, the ledger line, the fixture, the regenerated page). Rule 8's old words stand in three more places that follow it: the walk's own roads table (`LifecycleProse.swift`: "This Mac's login keychain: your login password or Touch ID [8]"), a comment in `LifecycleFixture.swift`, and a comment in `Assess.swift`.
- **E-01 is traced and holds:** the lanes plan shows four reviewer rounds, then "ROUND-5 FIXES (FINAL)" with "NO later round reads these fixes"; the handoff, the run-finals ledger and AppSpecRecord say "round 5 clean".

**Closed:** VX-1250 (the Library's sort was never a disagreement), VX-1252 (the letter stays as written, all three sentences), VX-1257 (every question answered).

**Moved out of the docs pass, each its own work:** VX-1249 (a small code tidy, never her call) · VX-1279 (sync: keep a detail change the other device did not touch) · VX-1280 (the sync analysis before the phone's public release) · VX-1281 (two devices dividing one block, after VM-271) · VX-1284 (a field-guide chapter on undoing) · VX-1285 ("quiet roads" named plainly wherever a person reads it; Needs Lillian) · VX-1289 (the unbuilt September memo for Lenses and Compare; its button words come back to her at kickoff) · VX-1290 (word marks in Compare) · VX-1291 (shortcut letters stay capital in the Terminal voice) · VX-1292 (a look at the newer MCP revision). VX-1255 (the sealed-column count) went to the copy umbrella VX-1288 in her other session. VX-1289 and VX-1290 are Standalone, outside the Takes and Compare umbrella VX-1170, and wait for a seat at her roadmap session (her answer in her other session, R-1233-41).

**Not hers to answer again, and the one thing asked after the sitting.** QUESTIONS 289 and 290 were ruled on 2026-12-03 (keep as built); a planning note that listed them as open was stale. **VX-1256 is ruled** (2026-12-06, in her other session, R-1233-42: "Correct one, leave ten"): a one-line dated correction goes into each of the three lanes-run records that say "round 5 clean" (E-01); the other ten records of section E stay as they are. The docs pass lands it.

**Standing words of hers from this sitting that outlive it.** A take choice per book is not being added (R-1236-26). A draft for her names what happens plainly, never a coined term or a vague filler: "quiet roads" was "too vague", "there when wanted" was "too vague". Her letter keeps its sentences where the spirit is right.

**What the re-check and the sitting corrected in the course's own list.** Four items were dropped or already closed (the last section). The course's claim that Canvas cards keep their own take choice did not hold: only a lens stores one. Two of the "her call" items were not hers to make: VX-1242 was already ruled, and VX-1249 was a code tidy. This file's own first framing of the Library's sort was wrong and is corrected under B-10.

**Marks.** "Holds" means both sides were found on `main` as reported. "As reported" means the canon side was found and the code side rests on the course's read: a fix still owes its own trace.

**Not done here.** No in-flight row was added for this effort (the push to `main` was refused by the session's permission layer); it touched one new file and Linear only.

## Her words (2026-12-05, the kickoff)

> "there's already an umbrella in linear for fixing docs / comments, etc. but it doesn't have any of the stale items that the making of variorum found. … I want you to ticket / share the information from the making of variorum appropriately, so that when I start a new session on handling all of these docs / comments / issues / etc. pass, all of them are included. I'm not sure what method of doing that would be best - let me know. … you're on the air, so I want everything to be accessible to / runnable from the pro, for when I start that umbrella run off."

## How the list was made

- **The source.** The course repo's status file ("Found in Variorum along the way", sorted by its orchestrator on 2026-12-03) and, for the detail, each of its seventeen packages' own records: the "Disagreements found" sections and the accuracy read's judgment tables. The course read this repo at about `0b46e4c0e`.
- **The re-check.** For each item, the canon sentence and the code site were found again on `main` at `83e793193` by exact text. Six efforts merged between the course's read and this one.
- **The marks.** **Holds**: both sides found here as the course reported. **As reported**: the canon side was found; the code side, or an outside fact, rests on the course's read and was not re-traced. A fix still owes its own trace.
- **The method chosen** (her question). One record in the repo, plus tickets cut by what gates the work, not one ticket per finding. Doc lines that land in the same file are one batch for one implementer, so they are one ticket. Each behaviour disagreement is its own ticket, because each ends differently: a code fix that leaves the docs pass, or a canon line that stays in it.

## A — stale canon or comment

### Hers to word: OverallModel and CoreDescription (VX-1237; all five settled at the sitting)

| Id | The sentence as it stands | What the build does | Mark |
|---|---|---|---|
| A-01 | OverallModel §4, I4: "Pressing return edits a block's text; it is not a split." | Since U-1, with the segmentation chip on, the Return key divides or makes a block (`TypedReturn.act`). AppSpec §7's segmentation paragraph already reconciles it: a newline inside a block is content; the Return key is a structural gesture. | Holds. **Ruled R-1236-24: her yes to the draft (the sitting record)** |
| A-02 | OverallModel §4, I3: "The same block can show version A in one reading and version B in another." | A block lives in one note (I2), and `reading_post` has no take-choice column, so a book always shows the note's choices. A per-place choice exists today through lenses only (`lens_choice`); the canvas stores only where each card sits, so the course's mention of Canvas cards did not hold. | Holds. **Ruled R-1236-26: the line becomes about lenses (the sitting record); a take choice per book is not being added** |
| A-03 | CoreDescription, pillar 3: Home "holds quick notes, the daily Journal book, and the tutorial". | Since VX-435 the daily Journal moves like any book (OperationContracts, the Bookcase operations; `BookWingMoveTests.theDailyJournalMovesWithItsEntries`). | Holds. **Ruled R-1236-23: her yes to the draft (the sitting record)** |
| A-04 | OverallModel §3 and I5: a commit "appends — never truncates"; "Commits are append-only per variant." | Quiet commits older than 90 days are thinned to a take's newest ten by default (`Domain/SavepointPruning.swift`; off under "keep every one"). No act rewrites or truncates a commit, so this is a caveat. Pairs with A-13. | Holds. **Ruled R-1236-25: her yes to the draft (the sitting record)** |
| A-32 | CoreDescription, pillar 7: "Sort by when 80%+ of something was edited. Fixing one typo must never reshuffle the library." | The Library has both sorts, as she intends (her words under B-10): "edited", the last-touched stamp, is List and Cards' default, and Major revision is a view in the Library's Timeline mode. Read literally the sentence rules out the default sort. **Ruled: reword it** (below); **the wording is R-1236-18.** | Holds |

**A-32, her ruling (2026-12-05):** "ok we should fix that coredescription i suppose. i like the default sort being last edited." Pillar 7's sentence is to be reworded, and the Library's default sort stays last edited. The new sentence is hers: a draft is on VX-1237 waiting for her yes or her own words, and the edit lands in the docs pass with the other sentences in these two files. Nothing else in canon moves with it: SurfaceContracts already describes the Library's sort as built.

### AppSpec, SurfaceContracts and the TextKit notes (VX-1238)

| Id | The sentence as it stands | What the build does | Mark |
|---|---|---|---|
| A-05 | AppSpec §4: "tiny writes (an edit writes one `variant` row)". | `autosave` also stamps the note's `container` row on every write (§9's own conventions say text-changing operations update `last_touched_at`). Two rows. | Holds |
| A-06 | AppSpec §6: "Every uniqueness rule is a partial unique index `… WHERE deleted_at IS NULL`, never a bare `UNIQUE`". | `search_doc` has `CREATE UNIQUE INDEX uq_search_doc_src` with no predicate (`Persistence/SearchIndex.swift`). The table is local-only, derived and has no tombstones, so no repair is at stake; the sentence wants "on a synced table" or the like. | Holds |
| A-07 | AppSpec §9: "Every mutation is one of these operations, one transaction each, through the operations layer." | Rows arriving by sync are applied as rows, and the apply-time repairs and the purge write SQL themselves, by design (SyncSpec §5, §7). | Holds |
| A-08 | AppSpec §12, The Library: "Everything, as List or Cards"; its last paragraph lists "timeline as a Library view mode" among capabilities beyond today's surface. SurfaceContracts, The Library: "List and Cards". | `LibraryCatalogModel.Mode` is list, notes (the Cards face) and timeline. The Timeline is built. | Holds |
| A-09 | AppSpec §12 and SurfaceContracts, The app: "No literal colour exists outside the token layer (pinned)." | The pin (`NoLiteralColourTests`) has a named allow-list: five files (the three TextKit 2 canary hosts, `VoiceControls`, `DataSafetyPane`) and three forms allowed in one file each (the two hashed identity hues, and the callout washes' table in `BlockDecor.swift`). | Holds |
| A-10 | AppSpec §12, the MCP door: "every AI write is one of §9's operations with the grant check inside its transaction and one ⌥⌘Z entry naming the client". | `save_commit` registers no undo entry (MCPSpec says so; `MCPWriteAct.isUndoable`). The grant-check half of the same sentence is B-05. | Holds |
| A-11 | SurfaceContracts, Takes: "an entry landing outranks the memory when the note's current block changed". | True, and R-18l-13's other half is missing: on a mode switch the remembered page comes back and the caret's block is revealed only if the page does not show it (`TakesArticleScroll.resolveEntryLandingAgainstTheMemory`). | Holds |
| A-12 | SurfaceContracts, The app: "seventeen presets plus custom hex". | The count includes Classic, which in the code is the default with no preset behind it. Sixteen presets and Classic, or "seventeen palettes". | As reported |
| A-13 | AppSpec §6: commits "are cleaned up only by the purge design". No line in AppSpec or OperationContracts names the thinning of old quiet commits. | `SavepointPruning`: quiet commits older than 90 days, beyond a take's newest ten, are removed by default. The behaviour has no contract line. | Holds |
| A-14 | TEXTKIT2_NOTES, opening: "this app's architecture (per-block editor, …)"; its dev context names the earlier macOS and Xcode. | The editor is one text view per note. The machine is on macOS 27 and Xcode 27 (CLAUDE.md, Environment). The second half was seen here, not by the course. | Holds |
| A-34 | OperationContracts' intake entry and AppSpec §9's intake line say a living book hears the applying act only, and that un-tag is a non-event. Neither says what that means for a rule that excludes a tag. | A book collecting "this tag and not that one" does not take a note in when the excluded tag comes off. Her ruling R-1236-27: the behaviour stands and the contract says so in one line. | Holds (added at the sitting) |

### SyncSpec (VX-1239)

| Id | The sentence as it stands | What the build does | Mark |
|---|---|---|---|
| A-15 | §2: "Two endpoints (Supabase RPC / edge functions): push(batch) and pull(sinceSeq)." | §5: a quiet round is "four server calls when there is nothing to exchange" (the schema-version check, the challenge, the purge ledger, the pull). | Holds |
| A-16 | §3, the wire-is-ciphertext paragraph: "the local store stays plaintext (FileVault/iOS file protection carry at-rest)". | The file on disk is encrypted with SQLCipher (AppSpec's stack line). Rows inside the open database are plain until the wire seam seals them. Both are true of different layers; the sentence reads as if the file were plain. | Holds |
| A-17 | §3's list of local-only machinery: the outbox, the apply flag, `sync_state`, `sync_row_seq`, `sync_pull_stage`. | `SyncSchema.localOnlyTables` also has `protection_record`, and the MCP grants family is local-only too (AppSpec §7 names both). | Holds |
| A-18 | §7: "I2's move/move race"; "`container_block.block_id` (I2, move/move race)". | `moveBlock` updates the block's one placement row, so two moves collide on that row and never make two placements. The repair's own test (`placementRaceConvergesToTheHigherSeq`) builds the race with two `placeBlock` calls on a released block. | Holds; the test as reported |
| A-19 | §7: two devices dividing the same block "both tombstone A's placement; both insert their own fresh-UUID successors; … the post reads B₁C₁B₂C₂". | That fits a divide that mints both halves. For an everyday one-take divide, each device keeps the original as its first half and mints only a second: three paragraphs, and the two first halves meet as a text race, one becoming a conflict take (`SyncConvergenceTests.concurrentDivideOfTheSameBlockConvergesToDocumentedDuplication`). | Holds; the test as reported |

### Comments (VX-1240)

| Id | Where | What it says | What is true | Mark |
|---|---|---|---|---|
| A-20 | `Operations/Operations.swift`, the type's header | The triggers own "(tombstone cascades, outbox capture)"; the operations are "the ONLY way anything mutates the store". | Three trigger duties since the search index (OverallModel §9). The second phrase is A-07's twin. | Holds |
| A-21 | `Domain/RuleGrammar.swift`, three comments | "a gathering with no rule assembles every post — the standing NULL-spec rule". | A gathering with no rule assembles empty (AppSpec §7, R-13ic-4). | Holds |
| A-22 | `Domain/MCPConnectionEnd.swift`, `libraryClosed` | "the server stops with it and starts again at the next unlock … while the client stays disconnected". | Since VX-818 a lock ends no connection; the door answers while locked and resumes at the unlock. | Holds |
| A-23 | `Shared/Theme/VoiceTokens.swift`, `commentPrefix` | `("# " vs "")`. | The Terminal sets hold `"// "`. | Holds |
| A-24 | `VariorumTests/NoLiteralColourTests.swift` | A line-number pointer into `BlockDecor.swift` for the callout table. | `CalloutPalette` sits far below that line now. The comment rule forbids line pointers. | Holds |
| A-25 | `Shared/EditorBrain/BlockRangeIndex.swift`, `Refusal.crossesBlockBoundary` | "Cross-block destructive edits refuse in editor v1 (… structural gestures arrive Phase 9)." | The refusal feeds the edit route today; cross-block edits are built. Editor seam. | Holds |
| A-26 | `Shared/EditorBrain/CrossBlockCompound.swift`, the file header | "the canon merge puts a SPACE at the join". | Merge doors join with a newline since R-13u4-3; the compound keeps its own delete join. | Holds |
| A-27 | `Persistence/AppDatabase.swift`, `observe` | "Fetches run on GRDB's reader queues". | The VX-647 trace found GRDB re-running a tracked fetch on the writer after each commit. | As reported |
| A-28 | `Protection/Executor/VaultModel.swift` (the header, and `rowKey`'s doc); `Protection/Executor/Leaves.swift` (seen here) | A row is read with "the key its own key-id label names"; "picked by the row's own label". | Nothing stored with a row names its key. `SyncEncryption.decryptFromWire` tries the current sync key, then each earlier one in sorted order; only the right one authenticates. Custody files. | Holds |
| A-29 | `Sync/SyncEncryption.swift` | "local SQLite IS plaintext — FileVault guards the …". | A-16's twin in code. `Sync/`. | Holds |
| A-30 | `Package.swift` | The MCP SDK as "the app's second third-party dependency after GRDB". | `swift-dependencies` has been there since Phase 0. | Holds |
| A-31 | `Shared/LibrarySortWords.swift` | She "names these four herself". | The use-report record shows the four sort words as the round's proposal, which she accepted. The comment rule keeps attributions out of code. | Holds; the record as reported |
| A-33 | `Shared/Protection/ProtectionCopy.swift`, the file header (seen at the sitting) | Flags the phone's privacy lesson for a truth check: "Their rewrite is hers/VM-8's". | VM-8 is Done; the rewrite is VM-213. The comment rule keeps status and plans out of code. | Holds |

## B — canon and code disagree on behaviour (her call first)

For each: the canon wins (a code fix, and the ticket leaves the docs pass) or the code wins (the line is corrected in the docs pass).

| Id | Ticket | Canon says | The code does | Mark |
|---|---|---|---|---|
| B-01 | VX-1241 | OperationContracts and AppSpec §9: the whole-note version operations register "no undo entry". | `saveNoteVersion` registers one, labelled "Save a Version" (`Operations+NoteVersions.swift`). `restoreNoteVersion` registers none. | Holds. **Ruled R-1236-6: the build wins** |
| B-02 | VX-1242 | OperationContracts, `poolDragCopy`: "copies comments and presentation but never `name`". | The name is copied, citing S4-27e: "the NAME rides too" (`Operations+Pool.swift`). | Holds. **Already ruled (S4-27e): the code wins**; a stale line, no call needed |
| B-03 | VX-1243 | AppSpec §9: `branchVariant` mints a take "at the next fan position". | The new take is placed between its source and the take after it (`Operations+Variant.swift`). | Holds. **Ruled R-1236-7: the build wins** |
| B-04 | VX-1244 | MCPSpec: "an MCP undo writes back only while the row still reads the act's value; otherwise it is quiet and retires its entry". | True of the metadata acts. For `edit_take` the entry is a text restore: if she typed since, the app asks, commits her newer words, then restores the earlier text. | Holds (code re-read at the sitting). **Ruled R-1236-5: the build wins** |
| B-05 | VX-1245 | AppSpec §12, SurfaceContracts and MCPSpec: every AI write runs "with the grant check inside the operation's own transaction". | Edit-rung acts re-decide inside the transaction. The first suggest and write-new tools decide on a read just before the act, in the same serial turn. The 13n-b record accepts the window as P-13nb-U2-8. | Holds (code re-read at the sitting). **Ruled R-1236-8: the build wins** |
| B-06 | VX-1246 | SyncSpec §6, the metadata row: "re-apply local intent on top if still meaningful, else accept". | `Sync/Merge.swift`: "server-version-wins (CAS rebase; local intent dropped)", except a local delete mark and the daily Journal's delete mark. | Holds. **Ruled R-1236-9: describe it; the fix is VX-1279, the sync analysis VX-1280** |
| B-07 | VX-1247 | SyncSpec §1: "mobile's surface is deliberately narrow"; §7: "structural editing is desktop-only by product design". | CoreDescription pillar 8: the phone is "a complete, comprehensive app"; it divides and merges. §7's acceptance of duplicated text leans on the old premise. | Holds. **Ruled R-1236-10: fix the premise; the question itself is VX-1281, after VM-271** |
| B-08 | VX-1248 | The MCP specification's tools page lists an unknown tool among protocol errors. | The door answers with a tool result, `isError: true`, "Unknown tool: X." (`MCPReadTools.call`). | Code holds; the specification as reported. **Ruled R-1236-11: leave it, one line in MCPSpec** |
| B-09 | VX-1249 | AppSpec §12: each voice has "tokens and idioms". | Four views switch on the voice themselves: `SidebarSearchField`, `LibraryCardFace`, `MobileEditorStyle`, `MobileCommentsSheetView`. | The first holds; three as reported. **Not a call for her: a small code tidy, moved out of the docs pass (the sitting record)** |
| B-10 | VX-1250, closed | CoreDescription pillar 7: "Fixing one typo must never reshuffle the library." | The Mac Library's `sort ▾` in List and Cards offers edited (last touched, the default), created, date and title. Major revision is a view in the Library's Timeline mode, a sort in books, and "last meaningful edit" on the phone. | **Ruled, not a disagreement** (below) |

**B-10, her words (2026-12-05):** "doesn't the library have both last edited and major revision? last edited can show what was most recently changed, even if not a typo. major revision is a setting that is optionally there for if it improves things." It does have both, so the build is as she intends. The intake had framed this as the build against the vision; that framing was wrong, and it had described the Timeline as if it sat outside the Library. VX-1250 is closed. What is left is pillar 7's own sentence, which is hers: A-32, in VX-1237.

## C — Castle wording (VX-1251; all four ruled at the sitting)

The rules and the walk are frozen. These are sentences that describe protection, not how it works.

| Id | Where | The sentence | The build | Mark |
|---|---|---|---|---|
| C-01 | CastleRules, rule 8 | "an on-device road (this Mac's login keychain: your login password or Touch ID)" | The code uses the data-protection keychain. | Holds. **Ruled R-1236-21: "this Mac's own keychain"** |
| C-02 | CastleRules, the considered-and-not-pursued ledger | "the app detects and refuses, never repairs" | Rule 21, amended later, and the code open such a copy and say so once. A mismatch inside the rules' own file. | Holds. **Ruled R-1236-17: the ledger line is brought into step with rule 21** |
| C-03 | The lifecycle walk, stage 1 | The key file is written "with the key locked under its twelve words and under this Mac's quiet roads". | The on-device road is a keychain item holding the key itself, not an entry in the key file. | Sentence holds; code as reported. **Ruled R-1236-22: the sentence names both (the sitting record)** |
| C-04 | The lifecycle walk, stage 11 | "Castle re-arms Touch ID on the new hardware the same way." | No Touch ID item moves to a new Mac. The Mac quietly records Always ask, and she turns Touch ID on again in Settings with her passphrase. | Sentence holds; code as reported. **Ruled R-1236-16 and R-1236-19: the sentence is corrected, in her wording (the sitting record)** |

C-03 and C-04 are prose in the walk's fixture (`Tests/VariorumCoreTests/Protection/Scenario/Lifecycle/LifecycleFixture.swift`); the page is regenerated from it. VX-485 edits the same fixture.

## D — public copy that says more than the build

| Id | Ticket | Where | The sentence | The build | Mark |
|---|---|---|---|---|---|
| D-01 | VX-1252 | `LETTER.md` | Takes allow control "by enabling a "write new" tier of AI permissions". | Adding a take beside hers is the suggest rung (`MCPToolCatalog`, `add_take`). | Holds. **Ruled R-1236-15: the letter stays** |
| D-02 | VX-1252 | `LETTER.md` | "AI access is visible always". | Since VX-934 the `ai_marks` switch hides the shared icon and the Private eye. | Holds. **Ruled R-1236-14: the letter stays** |
| D-03 | VX-1252 | `LETTER.md` | "⌥⌘Z can always undo the latest AI change". | Structural undo is one history per session; ⌥⌘Z undoes the AI's change only while it is the newest entry. | Sentence holds; behaviour as reported. **Ruled R-1236-13: the letter stays; a field-guide chapter on undoing is VX-1284** |
| D-04 | VX-1253 | `MCPSession.instructions`; two tool descriptions | "commits stay"; "these commits stay even if the edit is undone". | True of undo. The AI edit's before and after commits are quiet commits, thinned after 90 days beyond a take's newest ten (A-13). | Holds. **Ruled R-1236-4** (her words in the sitting record) |
| D-05 | VX-1254 | `notes/mcp-invisibility-residuals.md`; the site's MCP guide | An AI "can't read an unshared note, search it, list it, or count it". | QUESTIONS 218 accepts one case: a capped book's note limit crosses the wire, so a client can bound how many members it cannot see. | Holds. **Ruled R-1236-3: narrow the guide** |
| D-06 | VX-1255 | `notes/brand/LAUNCH-CONTENT-NOTES.md` | "18 sealed text-bearing columns". | The registry in `Sync/SyncSchema.swift` seals 23 (counted here). | Holds |

The letter is seeded into the app as the note titled "readme", so a change to it touches the seed as well as the file. The site is its own repo.

## E — records that tell history differently (VX-1256)

Dated records, plans and source notes. Nothing is rewritten; at most a dated correction is appended. As the course reported; the files were confirmed present.

| Id | The record | What it says | What happened or is built |
|---|---|---|---|
| E-01 | The VX-1085 handoff, the run-finals ledger, AppSpecRecord | The lanes ladder: "round 5 clean". | The plan shows four reviewer rounds and a final fix pass that only the orchestrator read. |
| E-02 | `notes/plans/phase-13j-purge-memo.md`, the body | A refused purged push drops the outbox entry. | The build also drops the local copy; the memo's own addendum 6b says so. |
| E-03 | `notes/source/HANDOFF(1).md` §5 | A one-take divide cuts into two new blocks with edges to both. | The source keeps its identity as the first half; only the second is minted. |
| E-04 | The 13i sitting record, tutorial lesson 9 | The daily Journal "can be archived, never deleted". | VX-436 made it deletable. |
| E-05 | `notes/plans/pre-13x-postures-design.md` §2 | A new device in Standard gets everything, "nothing typed". | Rule 14: joining always types a secret. |
| E-06 | The 13i-c plan §3 | The revival pass ranks as the sync repair does, "by `server_seq`". | Since VX-921 that repair ranks by `created_at`. |
| E-07 | The merge memo's body | The single-space join. | R-13u4-3: the newline join on every merge door. |
| E-08 | The phase-13 B1 closeout | The comment prefix as `#`. | `//` (A-23). |
| E-09 | AppSpecRecord §12, the "current surface" bullet | "sixteen presets"; `default` as each voice's shipped colours. | Before VX-710. SurfaceContracts carries the live line (A-12). |
| E-10 | R-13n-2 | The MCP SDK as the second third-party dependency. | The third at least (A-30). |
| E-11 | The August encryption design (14b) | The local store is plaintext. | SQLCipher (A-16). |

## F — questions about built behaviour, not doc fixes yet (VX-1257, Needs Lillian)

Each answer becomes a canon line, a ticket of its own, or nothing.

| Id | The question | What is known |
|---|---|---|
| F-01 | Are "Use this lens" still the wanted words for the Lenses adopt door? | The door reads "✓ Make this the note" (`LensesBoardView`; the tutorial and MCPSpec use the same words). The September memo's ruling (R-cor-16) reads "Use this lens" and is recorded as pending. No ticket carries it. **Ruled R-1236-29: ticketed as VX-1289; the words come back to her at its kickoff.** |
| F-02 | Where should the caret rest inside a block after a take switch in Write? | No ruling. The code leaves it where AppKit puts it. **Ruled R-1236-32: leave it; no rule.** |
| F-03 | Should Compare mark changed words between its columns? | Word-level marking (`Domain/TextCompare`) is used by a block's History, as SurfaceContracts says. Compare ties paragraphs by lineage, and its diff door is a line diff. **Ruled R-1236-28: ticketed as VX-1290.** |
| F-04 | Is "commit ⌘s" intended in the Terminal voice? | `chromeLabel` lowercases the whole label, the shortcut letter with it. **Ruled R-1236-30: shortcut letters stay capital; ticketed as VX-1291.** |
| F-05 | Is moving the door to the 2026-07-28 MCP revision on the map? | The pinned SDK speaks up to 2025-11-25; the newer revision drops the handshake and says tool lists must not vary per connection. A pinned version moves only at her word (QUESTIONS 260). As the course read the specification. **Ruled R-1236-33: a look is ticketed as VX-1292.** |
| F-06 | Does the 1.7 draft's line about the List-view scroll say what happened? | `ReleaseNotes-1.7.md` says changing which tags a book shows "could scroll the page in a book's List … Fixed". The course read the run record as saying that ticket needed no fix. Not re-checked here. Belongs to VX-1151's look before 1.7. **Covered: she had already ticketed it as VX-1259 (R-1236-12).** |
| F-07 | The phone's privacy lesson paragraphs. | `ProtectionCopy.swift`'s own header flags them as owing a truth check. In-app wording. **Covered: the rewrite is VM-213.** |
| F-08 | A book collecting "this tag and not that one" does not take a note in when the excluded tag comes off. Known and intended? | Taking a tag off is never an event a book hears (AppSpec §9). No ruling names this case. **Ruled R-1236-27: the behaviour stands; the contract says so (A-34).** |
| F-09 | The 80% threshold has no Settings pane, and a replacement counts both the characters removed and those typed. The behaviour she wants? | Both match canon (AppSpec §10). The record gives no reason for 0.8. **Ruled R-1236-31: fine as it is.** |

## SITTING RECORD — her calls on the items that waited for her (2026-12-05, by the question tool, three at a time)

Her words: "use the question tool to bring me the other issues that need me in batches of 3 at a time. make sure the question has context written in it".

Each ruling's work stays in its ticket under VX-1202. An option's label is quoted as she picked it; her own typed answers are quoted whole.

**Before the batches (chat):**

- **R-1236-1 — B-10, the Library's sort: not a disagreement.** Her words are under section B. VX-1250 closed.
- **R-1236-2 — A-32, pillar 7: reword it; the default sort stays last edited.** Her words are under section A. The new sentence waits for her yes on VX-1237.

**Batch 1:**

- **R-1236-3 — D-05 (VX-1254), a hidden note's count: "Narrow the guide (Recommended)".** The site's MCP guide (its "count it" sentence and "Not what fills it, not how many") and `notes/mcp-invisibility-residuals.md` are reworded to say that a full capped book lets an AI work out how many notes it cannot see, never which or what they say. No code change. The words come to her as a draft; the site is its own repo, deployed at her word.
- **R-1236-4 — D-04 (VX-1253), "commits stay": her own answer,** "I don't know if adding a line in the AI door's instructions is the right place for the communication but I feel like on some level the issue should just be that people understand that automatic commits are kept for 90 days by default. and then this can just make it clear it's a quiet commit". My reading, labelled mine: no retention sentence is added to the door's instructions; the commits an AI's edit leaves are named as quiet commits where they are described, so the general rule covers them; and the general rule (quiet commits are tidied after 90 days by default) is made easy to learn where people learn about commits. Where that is, she left open. What exists today: Settings says it ("Old quiet commits: Tidy them after 90 days (recommended)", with its help line); the site's guide and the field guide do not. Seen while recording this: the guide's "Commits it saves stay, as yours do" is about `save_commit`, whose commits are hers exactly and are never tidied, so that line is true as written; the quiet ones are the before and after pair around `edit_take` and `restore_commit`.
- **R-1236-5 — B-04 (VX-1244), undoing an AI's text edit: "The build wins (Recommended)".** MCPSpec's sentence, its twin in SurfaceContracts' MCP door paragraph, and the site guide's "If you've changed the same thing since, the undo leaves your change alone" are reworded: undoing an AI's text edit asks first, keeps her newer words as a commit, then restores the earlier text. The code path was re-read here (`revertStructural` insures the diverged buffer with a quiet commit, then restores; `StructuralUndoCopy` holds the "Undo …?" ask). No code change.

**Reclassified while preparing batch 2 (no call needed):**

- **B-02 (VX-1242), the snippet's name: already ruled.** The 13b record's S4-27, part (e): "RULED — poolDragCopy COPIES THE NAME TOO. The pre-13 asymmetry dies: a named scrap dragged into a draft keeps its name". The code is the ruled behaviour and OperationContracts' "but never `name`" is stale. It is a class A line now; VX-1242 moved to Todo.

**Batch 2:**

- **R-1236-6 — B-01 (VX-1241), Save a Version: "Keep it undoable (Recommended)".** The build stands. The contract line is corrected in OperationContracts and AppSpec §9: Save a Version is one ⌥⌘Z entry; Restore and Promote register none. Traced here: the registration has been there since the versions family was built (`c40f4c2b1`), and `promoteNoteVersion` registers none.
- **R-1236-7 — B-03 (VX-1243), a branched take: "Right after its source (Recommended)".** The build stands. AppSpec §9's "at the next fan position" is reworded to say a branch lands right after its source. A blank take and a take brought back from a commit go to the fan's end, as built.
- **R-1236-8 — B-05 (VX-1245), the grant check: "Describe it as built (Recommended)".** The three sentences (AppSpec §12, SurfaceContracts' MCP door paragraph, MCPSpec) are reworded: an AI write is decided and run in one uninterrupted turn, and edit-rung acts re-check inside the transaction. The sync-instant gap stays as the 13n-b record accepted it. No code change. Traced here: `MCPWriteTools`' header (the one serial body) and `onNote`'s `spendsAfter`; the U3 ladder's line "U2's eight ops still decide-then-act".

**Batch 3:**

- **Her word on the sitting's pace:** "ok from now on i want you to pause and i'll tell you i'm ready before the next round of questions. like i'll answer a round, you'll record it, i'll say ready." Each round after this one is asked only after she says she is ready.
- **R-1236-9 — B-06 (VX-1246), a refused metadata push: her own answer,** "for this particular question, we should describe it and ticket fixing it. i think that I will want to take a better look at all of the sync calls before mobile is released to the public, so also ticket a sync analysis ticket". Three pieces: SyncSpec §6's metadata row is reworded to what is built (VX-1246, the docs pass); the fix is **VX-1279** (a change to a field the other device did not touch survives; `Sync/` work, under the sync residuals umbrella VX-1129); the analysis is **VX-1280** (Standalone, before the phone app's public release). My reading of "the sync calls", labelled mine in the ticket: the decisions sync makes when two devices meet and the behaviours accepted along the way. Traced here: `Sync/Merge.swift` starts the merge from the server's row and overlays only a local delete mark and the daily Journal's delete mark.
- **R-1236-10 — B-07 (VX-1247), SyncSpec's phone premise: her own answer,** "fix the premise, i would make a ticket for dealing with this though, once the phone editor design is settled (as mentioned in the previous question)." SyncSpec §1 and §7 stop saying the phone is narrow and non-structural (VX-1247, the docs pass). What to do about two devices dividing the same block is **VX-1281**, blocked by VM-271 and named in the sync analysis. Checked here: the phone has its own divide and merge doors (`MobileStructural.swift`).
- **R-1236-11 — B-08 (VX-1248), an unknown tool name: "Leave it, say so in MCPSpec (Recommended)".** MCPSpec gains one line. No code change.

**Batch 4** (her word before it: "ok can you prioritize these? show me the highest priority ones first." The order from here: claims the app or its public words make to people first, anything time-bound first among those; then the loaded canon's sentences; then the small product questions):

- **R-1236-12 — F-06, the 1.7 release notes' List line: her answer,** "i made a ticket for this in a different session - thanks for pointing it out". The ticket is **VX-1259**. Traced here before asking: the lanes run's batch 1 record says "VX-1111 is expected RECORD-ONLY … no List fix is built", and its handoff says "VX-1111 proved already-right and recorded"; only the outline's one-frame flash (VX-1126) was fixed. 1.7 was not published when this was asked. F-06 leaves VX-1257.
- **R-1236-13 — D-03, the letter's "⌥⌘Z can always undo the latest AI change": her own answer,** "other places describe the limitations more (or they should, if they don't, add a ticket for a chapter in the field guide about undoing, what can be undone, when, for how long). the letter has the spirit right". The letter is not changed. Checked here: the field guide says the limit only in part ("for as long as this session is open" in the lesson on removing a block and in the AI chapter's promise; "the two undos" itself says nothing of the session, of newest-first, or of which acts are and are not on ⌥⌘Z). So the chapter is ticketed: **VX-1284**, under the wording umbrella VX-983 (it is in-app wording, not the docs pass).
- **R-1236-14 — D-02, the letter's "visible always": "Leave it (Recommended)".** The letter is not changed.

**Batch 5:**

- **Found while preparing it (no call needed): F-07, the phone's privacy lesson, is already owned.** The phone's pocket guide still seeds the chapter from before Protection was rebuilt (`ProtectionCopy.privacyLessonOneParagraphs` / `…TwoParagraphs`, seeded by `MobileTutorialSeeder`), and its rewrite is **VM-213** ("The pocket guide's protection chapter, said for an iPhone", under VM-210). F-07 leaves VX-1257. The file's own flag names VM-8, which is Done, as the owner: that comment is **A-33**, added to VX-1240.
- **R-1236-15 — D-01, the letter's "write new" tier: her own answer,** "write new is still a layer, so I think this is fine. it's explained clearly elsewhere". The letter is not changed. With R-1236-13 and R-1236-14 that settles all three of the letter's sentences; VX-1252 is closed.
- **R-1236-16 — C-04, the walk's stage 11: "Correct the sentence (Recommended)".** The fixture's sentence is changed to say what happens and the page regenerated. No rule and nothing stored changes. Traced here: `Assess.swift` — a Castle library whose choice is Touch ID with no item behind it records Always ask quietly, "NEVER a repair that makes an item (only a press does)". A draft for her yes is on VX-1251: "If the quiet roads didn't survive the move, the first open asks for your passphrase or words and re-makes them [8]. In Castle, Touch ID does not come across: the new Mac asks every time until you turn Touch ID on again in Settings [9]." The fixture also carries the old sentence as a pinned quote. Checked too: the walk page is linked from nowhere in the app or the site.
- **R-1236-17 — C-02, the rules' ledger line: "Bring it into step (Recommended)".** "the app detects and refuses, never repairs" becomes "the app detects and says so, never repairs", matching rule 21. No rule changes.

**After batch 5 (chat), on the draft for R-1236-16:**

- **Her words:** "I think "quiet roads" is too vague and would be confusing to someone. it should name precisely what is happening explicitly."
- **What the phrase stands for, read from the code** (`Protection/Model/KeyFile.swift`, `Names.swift`): two things that let the app open a library without typing. Through Apple: a key Variorum keeps in her iCloud Keychain, with a copy of the library's key locked under it in the key file (a Standard key only). On the Mac: a copy of the library's key in that Mac's own keychain, readable only on that Mac (in Castle it sits behind Touch ID, or is not kept at all under Always ask).
- **The stage 11 draft, rewritten to name them** (for her yes; it replaces the draft under R-1236-16): "The library and its key file move with you. What may not move is what lets Variorum open the library without typing: the key it keeps in your iCloud Keychain, and the copy of the library's key it keeps in the old Mac's own keychain. Whether either arrives is Apple's behaviour, which the app doesn't answer for [25]. In Standard, if either one is there, the first open uses it and saves the other again; if neither is, it asks for your passphrase or your twelve words first [8]. In Castle nothing is kept in iCloud Keychain, and Variorum never saves a Touch ID copy by itself: the new Mac asks for your passphrase or words at every open until you turn Touch ID on again in Settings [9]."
- **How far her remark reaches is not ruled.** Counted on main: the phrase is the rules' own defined term (rule 8) and appears 13 times in `notes/CastleRules.md`, 11 times in the walk page (20 in its fixture), 3 times in SurfaceContracts, and in about eight sentences the app shows people (`ProtectionWords.swift`: the Castle promise line, which is rule 9's sentence; the guide's Standard and Castle lesson; the Previous Libraries and backup sentences; `TutorialStartHerePassages.swift`). Asked of her in chat: this one sentence, the walk, or everywhere people read it.

**Her answers to those two drafts (chat, the same sitting):**

- **R-1236-18 — A-32, pillar 7's wording: her words,** "I would change this to something similar but say: "Sorting by last major edit is an option available in the library view". there when wanted is too vague - there's a named setting for this already." The sentence the docs pass lands, the draft's first sentence with her second: "**Sane sorting.** The Library sorts by last edited by default, so it shows what changed most recently. Sorting by last major edit is an option available in the library view." For whoever lands it: the option's name in the app is "Major revision" (a view in the Mac Library's Timeline mode, and a book's sort) and "last meaningful edit" on the phone; the 80% rule itself stays in AppSpec §10.
- **R-1236-19 — C-04, the walk's stage 11: her wording, final.** She returned the rewritten draft with one clause changed ("so Variorum cannot guarantee an outcome" for "which the app doesn't answer for"): "The library and its key file move with you. What may not move is what lets Variorum open the library without typing: the key it keeps in your iCloud Keychain, and the copy of the library's key it keeps in the old Mac's own keychain. Whether either arrives is Apple's behaviour, so Variorum cannot guarantee an outcome [25]. In Standard, if either one is there, the first open uses it and saves the other again; if neither is, it asks for your passphrase or your twelve words first [8]. In Castle nothing is kept in iCloud Keychain, and Variorum never saves a Touch ID copy by itself: the new Mac asks for your passphrase or words at every open until you turn Touch ID on again in Settings [9]." This replaces the stage's "What happens" sentences from "This Mac's keychain items may or may not arrive" through "the same way"; the stage's last sentence (nothing is taken over; the device ID) stays. The Standard half follows rule 8's wording and was not traced in code here; the implementer checks it against the fixture's own scenario before it lands.
- **R-1236-20 — "quiet roads" everywhere a person reads it: her words,** "I would make a ticket for changing it everywhere that a person would read it, and you can mark that ticket as needslillian. more broadly i still need to go through and rewrite the app's settings at some point and start chipping away at that, so just make a ticket for this." The ticket is **VX-1285** (Needs Lillian, under the wording umbrella VX-983, beside her Settings wording pass VX-234). It is not part of the docs pass. Whether the rules' own file keeps the term as its defined name is left to her there.

**Batch 6:**

- **R-1236-21 — C-01, rule 8's keychain: "Say "this Mac's own keychain" (Recommended)".** Rule 8 reads "(this Mac's own keychain: your login password or Touch ID)". No rule and nothing stored changes. Checked here: the on-device copy is saved with `kSecUseDataProtectionKeychain` (`Shared/KeychainCustody.swift`), not in the login keychain. For whoever lands it: `Assess.swift` quotes rule 8's old words in a comment, and the field guide says "this Mac's login", which is VX-1285's ground.
- **R-1236-22 — C-03, the walk's stage 1: "Use this draft (Recommended)".** The fixture's sentence becomes: "A random key is made. The key file is written beside the library, with the key locked under its twelve words and under a key Variorum keeps in your iCloud Keychain. A copy of the library's key is also saved in this Mac's own keychain, so most days the library opens without typing." The page is regenerated. Checked here: the key file's own header lists its locks as the passphrase, the twelve words, the account's master and, for a Standard key only, an Apple key (`Protection/Model/KeyFile.swift`); the on-device copy is a keychain item of its own (`Names.swift`, the custody items).
- **R-1236-23 — A-03, CoreDescription's pillar 3: "Use this draft (Recommended)".** The sentence becomes: "the default wing **Home** is undeletable and is where quick notes, the daily Journal book, and the tutorial start; the Journal can be moved to another wing, and a quick note can be sent to one." Checked here: `QuickNoteView.landingWingID` is Home by default and one capture can name another wing (VX-841); the Journal's move is VX-435.

With this batch all four Castle sentences are ruled; VX-1251 is ready for the docs pass.

**Batch 7:**

- **R-1236-24 — A-01, OverallModel's I4: "Use this draft (Recommended)".** I4 becomes: "**I4 — A newline inside a block is content, not structure.** A newline in a block's text never turns into a block boundary; boundaries change only through the explicit structural operations. On the Mac the Return key is one of those while the segmentation chip is on (it divides the block at the caret, or makes a new block), and ⇧⏎ types the newline that stays inside the block. Different variants of one block may have different internal paragraph structure." §7's last sentence says "a newline inside it is content forever" in place of "Enter inside it is pure content forever".
- **R-1236-25 — A-04, OverallModel's I5: "Use this draft (Recommended)".** I5 becomes: "**I5 — Commits are append-only per variant.** Nothing edits a commit's text, and going back to an earlier commit never drops the later ones. Old quiet commits are tidied: by default, once a take's quiet commits are older than 90 days, only its newest ten are kept. A commit made with ⌘S is never tidied."
- **A-02, OverallModel's I3: not ruled.** Her answer: "i'm confused by this. what is changing ? what's happening here? what does "the course" mean here?" The question was badly put (it leaned on this record's shorthand and on the model's own vocabulary); it is explained to her in chat and asked again plainly. Corrected while preparing it: the intake had repeated the course's claim that Canvas cards keep their own take choice. They do not: `canvas_layout` stores only where each card sits. The one place that stores its own choice for a block is a lens (`lens_choice`: one row per lens and block).

**After batch 7 (chat), once the question was put plainly:**

- **R-1236-26 — A-02, OverallModel's I3: her words,** "oh i see. that is a capability that the app doesn't have that I originally envisioned it having, but that's too confusing and defintiely isn't being added. scine a reading is a book, it makes sense to change this line to be about lenses. you can change it to be what's true." I3 becomes: "**I3 — The chosen variant lives on the pointer, not the block** (`container_block.chosen_variant_id`). The note's choice is stored on its pointer to the block, so another place can keep a different choice for the same block without changing the note: a lens does. A book always shows the note's own choice; a book that needs different words gets its own copy of the note." Her answer also settles a product point for any later session: a take choice per book is not being added.

With this, all five sentences in VX-1237 are settled; it is ready for the docs pass.

**Batch 8:**

- **R-1236-27 — F-08, a book whose rule excludes a tag: "Yes, and say so (Recommended)".** The behaviour stands: a book hears a tag only when it is put on a note, so taking the excluded tag off does not bring the note in. The contract gains one line saying so (a new item, **A-34**, in VX-1238): a rule's "not" is checked when a tag is put on, never when one comes off; a gathering is the tool for a list that should change as tags come off. Traced here: `intakeAfterTagging` consults a living book only when the applied tag falls under a tag its rule names, and un-tagging is a non-event (`Operations+Intake.swift`, `Operations+Tag.swift`); the rule grammar has `not` (`RuleGrammar.swift`). The note joins later only if a tag the rule names is put on it, if the rule is saved again (through Arrivals), or by hand.
- **R-1236-28 — F-03, word marks in Compare: "Ticket word marks in Compare (Recommended)".** Ticketed as **VX-1290** (Feature, under the Takes and Compare follow-ups umbrella VX-1170), design first. Traced here: `CompareBoardView` shows editable columns, lineage rails and a "diff" button (a line diff sheet); `Domain/TextCompare` is called only from the History face.
- **R-1236-29 — F-01, the Lenses button words: her own answer,** "ticket it but make sure it brings the wording back as a design issue when i start the run. i don't really remember what i chose and why". Ticketed as **VX-1289** (Needs Lillian, under VX-1170): it carries the whole unbuilt September memo (`notes/plans/act10-correction-memo-lenses-compare.md`), and its kickoff brings the button words back to her as a design question, each September name beside today's with the memo's reasoning, before anything is built.

**After batch 8 (chat, 2026-12-06):**

- **The cast rule changed in her other session** (CLAUDE.md, R-1233-30): Opus implements and cold-reviews every diff, `Sync/`, custody and the editor seam included; a Fable review runs only at her word; whichever model reviews reads the seam's spec in full first. This record and the tickets it filed said "the Fable review" in five places (VX-1240, VX-1246, VX-1279, VX-1281, VX-1290); each now says which spec is read in full.
- **Her question: are the nine canon-against-code tickets (VX-1241 to VX-1249) handled?** Eight are ruled, each with its R-number above: VX-1241 (R-1236-6), VX-1243 (-7), VX-1244 (-5), VX-1245 (-8), VX-1246 (-9), VX-1247 (-10), VX-1248 (-11), and VX-1242, which was already ruled in the 13b record (S4-27e). The ninth, **VX-1249 (B-09), was never a call for her**: nothing a person sees changes and no canon line is wrong. Read here: two of its four sites repeat a rule a token already holds (the phone comments sheet's lowercasing, the sidebar search field's font); the other two are a per-voice face in one place and the phone's own resolver, and can stay. It is now a small debt ticket under VX-983, out of the docs pass.
- **Her ask: QUESTIONS #289 and #290 as the next round. Not asked: both are already ruled, by her, on 2026-12-03** (the question tool at the VX-1161 merge sitting; commit `cfb18d942`, in `notes/QUESTIONS.md` under each number). #289: "keep (b) as built — OverallModel §3 stays the home, §9 unchanged." #290: "keep (a) as built — the pbxproj membership exception stands, the cards stay at their ruled in-place paths." The other session's plan listed them as open from a stale memory line, corrected the same day.

**Batch 9** (her word before it: "go ahead and ask those remaining items"):

- **R-1236-30 — F-04, shortcut letters in the Terminal voice: "Keep shortcut letters capital (Recommended)".** Ticketed as **VX-1291** (a small wording ticket under VX-983): in Terminal the words stay lowercase and a shortcut's letter stays capital. Read here: `VoiceTokens.chromeLabel` lowercases the whole label, and the labels that carry a shortcut are the commit button in Write's bar and the Takes bar and the two Bookcase hint lines.
- **R-1236-31 — F-09, how a major edit is measured: "Fine as it is (Recommended)".** The threshold stays fixed at 80% with no Settings control, and a replacement goes on counting both the characters removed and those typed. Nothing is ticketed.
- **R-1236-32 — F-02, the caret after a take switch in Write: "Leave it (Recommended)".** No rule is made. Nothing is ticketed.

**Batch 10 (the last question):**

- **R-1236-33 — F-05, the newer MCP revision: "Ticket a look (Recommended)".** Ticketed as **VX-1292** (Exploration, under the MCP parity umbrella VX-1046): read the 2026-07-28 revision at its source, say what the door and its pinned toolkit would need and when it could start to matter, bring her a memo. Checked here: the toolkit is pinned at exactly 0.12.1 (`Package.swift`). The revision's contents are as the course's reviewers reported them and were not read here.

**THE SITTING IS CLOSED (2026-12-06).** Every item that waited on her is ruled, already owned, or closed. One choice was never put to her and is named in FOR A LATER READER: whether VX-1256's eleven history records get a dated correction each or are left.

**After the close (2026-12-06, in her other session, by the question tool; recorded there as R-1233-41 and R-1233-42 in `notes/plans/vx-1233-dec-5-sitting.md`):**

- **VX-1256: "Correct one, leave ten (Recommended)".** E-01 gets a one-line dated correction in each of the three lanes-run records that say "round 5 clean"; E-02 to E-11 are left as they are.
- **VX-1289 and VX-1290: "Out, for the roadmap session (Recommended)".** Both left VX-1170, which runs before 1.7, and are Standalone until she seats them. R-1236-28 and R-1236-29 above say "under VX-1170": that was their seat when written.
- PR #62 merged the same day at her word (`94bb68d66`).

## Closed or dropped on the re-check

- **A ninth insurance commit** (the AI door's restore bracket). Already fixed: AppSpec §9 names both brackets, and VX-1176 is Done. OverallModel §3 names one and points to AppSpec §9 for the full list.
- **The Timeline crossing wings.** Already ticketed: VX-1188.
- **Compare's word marking as a canon defect.** Not one. SurfaceContracts places the word-level compare in a block's History, where the code uses it. The mismatch was in the course's own brief. The product question remains as F-03.
- **"Commits stay" in the letter.** The letter does not say it. It says commits are made before and after an AI's change, which is true. The sentence lives in the door's instructions (D-04).

## What stays in the course repo

The course's own open questions (what may be said in public, her reasons behind a ruling, which quotes a page may carry) are about the course's pages, not about this repo. They stay in that repo's status file. The ones that are really about Variorum are sections B, D and F here.
