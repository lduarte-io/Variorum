model: claude-fable-5-2

# VX-1202 PR 1 — the Fable 5.2 cold review, round 1 (R-1202-4)

**Diff reviewed:** `origin/main...vx-1202-docs-pass` at `afea31648` (PR #68), 17 files: canon, two specs, three skills, CLAUDE.md, the walker README, the plan and its three records. `notes/REVIEW_PROMPT.md` verbatim. Read-only; no build and no test was run (the coordinator's quiet order) — every claim below rests on code and test source read in this session.

**Read in full before judging:** the plan (`notes/plans/vx-1202-docs-and-comment-pass.md`, whole, the closeout drafts included); the intake (`notes/plans/vx-1236-course-findings-intake.md`, whole); R-1233-24, -33, -40, -42 in the Dec 5 sitting record; `notes/SyncSpec.md` whole; `notes/MCPSpec.md` whole; the changed sections of the other canon files; the code side of every changed line (named per finding and in the clean bill). VX-1235's and VX-1268's ticket texts were read on the board (read only). The Opus round-1 file was read after my own findings were formed.

**Result: 0 BLOCKER · 0 MAJOR · 7 MINOR · 6 NIT.** No new round is earned by severity. Every finding is a sentence the code or another canon line disproves, a twin the pass missed, or a gap in a closeout draft; none is a code bug, so none takes a red-on-old pin. Where an existing test proves the code side, it is named.

---

## Findings (severity-ranked)

### F1 · MINOR · `App/Variorum/Variorum/Features/MCP/CLAUDE.md:1` · the "every AI write" sentence has a FOURTH home, and it still states the rule R-1236-8 retired

- **What is wrong.** The pass edited the sentence once in three places (AppSpec §12, SurfaceContracts' MCP door paragraph, MCPSpec — ledger row 26). The directory instruction file for the MCP feature folder, which every session working there loads, still ends: "Every AI write is one §9 operation with the grant check inside its transaction." That is the exact claim B-05 found false and her ruling replaced ("Describe it as built").
- **Evidence (traced).** `git grep -i "inside its transaction"` over the live docs finds two homes: AppSpec §12 (corrected) and this file (not). The code: only acts that pass a `WriteGuard` re-decide inside the transaction; `add_take`, `add_comment`, `save_lens`, `create_note`, `import_document`, `apply_tag`, `create_book`, `add_note_to_book` and `create_gathering` decide on a read and stamp after the act lands (`MCPWriteTools.onNote`'s `spendsAfter: true` default, `land`; the header of `MCPWriteTools.swift`: "The once grant is stamped AFTER the act lands"). The file is not in the diff (`git diff --name-only`), and the harness branch does not touch it.
- **Proposed fix.** In this PR, one commit, `Part of VX-1245`: "Every AI write is one §9 operation, decided and run in one uninterrupted turn; an edit-rung act re-checks the grant inside its transaction." Nothing else in the file changes. (The kickoff gives this run "CLAUDE.md"; if the orchestrator reads that as the root file only, the line goes on her list instead — it should not outlive PR 2 as it stands, since batch 2A's sessions work in the MCP sources beside it.)

### F2 · MINOR · `notes/MCPSpec.md:9` (the EDIT-rung undo sentence) and `notes/SurfaceContracts.md:71` (its twin) · "asking first" reads as unconditional; the ask fires only where her newer words are not in a commit yet

- **What is wrong.** Both sentences say an AI text edit's undo "restores the earlier text even when she has changed the take since, asking first and keeping her newer words as a commit where they are not one yet". Read naturally, the condition "where they are not one yet" belongs to the commit and the ask is unconditional. The door asks only in the same case in which it commits.
- **Evidence (traced).** `UndoStack.pendingUndoWarning` returns a warning only when `Operations.insuranceTargets` is non-empty; that uses `Operations.wouldInsure(currentText:preImage:dirty:)` = changed since AND `dirty` (unlike the take's last commit) — its doc: "so the dialog and the commit can never disagree about what the class IS". Both doors consult it (`ShellActions.swift`, `MobileUndoDoor.swift`). Existing pin: `UndoStackTests.theWarningFiresExactlyOnTheInsuranceClass` — "Committing it takes it OUT of the class", and the warning is nil. So: she rewrites the take after the AI's edit and presses ⌘S; ⌥⌘Z then restores the earlier text with no question. Her words are safe (they are in her commit); the sentence is what is off.
- **Proposed fix.** One clause in each file, the ruling pointer kept: "… restores the earlier text even when she has changed the take since; where her newer words are not in a commit yet it asks first and keeps them as one (R-1236-5)". The structural clause's "as a text edit's undo gives them" / "the same way" then stays true as written.

### F3 · MINOR · `notes/TEXTKIT2_NOTES.md:234–235` (§5's matrix) · the file now disagrees with itself about which OS the machine runs

- **What is wrong.** A-14 changed the opening to "the author's M3 on macOS 27.0.1" and "between macOS updates". §5's matrix — the section CLAUDE.md's Testing line sends every session to ("TEXTKIT2_NOTES §5") — still reads "Tahoe, current install (M3 — dev = acceptance)" and "Tahoe, after each point-release update". Before the pass both halves said Tahoe; now the opening says one OS and the matrix another.
- **Evidence.** The two rows as they stand; the same file's §3 and §5 tag table carry measured findings keyed "macOS 27.0" and "macOS 27.0.1", so the current install is not Tahoe by the file's own rows. No measured finding is involved: the matrix names where the checks run, which is dev context — ledger row 18's own scope.
- **Proposed fix.** The two row labels only: "The current macOS install (M3 — dev = acceptance)" and "After each macOS point-release update". Optional, same commit: make the opening version-free as AppSpec §1 is ("on current macOS 27 and Xcode 27; CLAUDE.md's Environment carries the exact builds"), so the numbers have one home and the next point update does not stale this file again.

### F4 · MINOR · `notes/AppSpec.md:45` (§6, the sentence A-06 edited) and `:620` (§15 item 5) · the edited sentence still carries a clause its own pointer disproves, and the absolute it corrected stands a second time

- **What is wrong.** (a) The sentence now reads "Every uniqueness rule on a synced table is a partial unique index …, never a bare `UNIQUE`, and every such index has a deterministic apply-time repair rule (SyncSpec §7)." SyncSpec §7's opening says the repairs are "all deterministic except the three seq-ranked arms", the first of them I2's — the repair of the live-unique `uq_cblock_ownership`. (b) §15 item 5 still says "live-row partial unique indexes (never bare UNIQUE)", the same absolute A-06 scoped to synced tables.
- **Evidence (traced).** SyncSpec §7's I2 bullet: "devices holding different seqs for the same rows can stand different winners until VX-969 closes that gap"; `Sync/Repairs.swift`'s I2 doc: "Seq-ranked, so NOT guaranteed to agree across devices"; VX-969 is open on the board. For (b): `uq_search_doc_src` (`Persistence/SearchIndex.swift`) and the MCP grant family's indexes (`Persistence/MCPGrantSchema.swift`) are bare, the same evidence the pass used for §6.
- **Proposed fix.** (a) drop one word — "every such index has an apply-time repair rule (SyncSpec §7)" — since §7 is where determinism is stated per arm. (b) "live-row partial unique indexes on synced tables (never bare UNIQUE)". Both as riders on VX-1238's A-06. If the orchestrator holds Focus 4 strictly for (b), list it for her beside the Opus round's F9.

### F5 · MINOR · `notes/SurfaceContracts.md:71` (rider 27a's clause) · the pointer names a home that does not hold the rule

- **What is wrong.** The clause says "undoing one of its structural acts is her structural inverse (`notes/OperationContracts.md`): … a block the act (or `insert_blocks`) made goes to the tray where she has changed it since". OperationContracts' "Structural undo and redo" entry states the buffer insurance ("A buffer edited since the operation is insured by a quiet auto commit before the inverse overwrites it") and nothing about a minted block. The tray-or-vanish rule of her own structural undo therefore has no contract home; it is written only in the two MCP paragraphs, as a description of something else's contract.
- **Evidence (traced).** `Operations.revertStructural` (`Operations+UndoInverses.swift`): a minted block whose live takes differ from their birth texts gets `lastContainerId` before its tombstone (the tray), an untouched one gets none (vanishes). `grep -i "vanish\|to the tray"` over OperationContracts and AppSpec §9 finds no such sentence. The same inverse runs for her own divide, extract and merge undone at the keyboard.
- **Proposed fix.** One sentence in OperationContracts' "Structural undo and redo" entry, after the buffer-insurance sentence: "A block the operation minted vanishes with the undo when untouched, and goes to the note's tray when a take of it changed since." A rider on VX-1244 (27a's own sentence points there). Architectural-clarity finding: one home per rule, and the pointer should lead to it.

### F6 · MINOR · the plan's LEDGER, PR 2 rows · code-comment twins of sentences PR 1 corrected are owned by no row

- **What is wrong.** Batches 1A and 1B routed four such twins to PR 2 as rows 55–58. A grep of the phrases PR 1 changed finds more, in non-test code, that no row carries.
- **Evidence (each read in place).**
  - `Sources/VariorumCore/Sync/SyncTransport.swift:80` — "The transport seam (SyncSpec §2): exactly two endpoints." (A-15: §2 no longer says so; the protocol under the comment declares push, pull and the schema version and inherits the challenge and the enroll.) A `Sync/` comment.
  - `Sources/VariorumCore/Sync/Repairs.swift:557` — "I2 move/move race: two live placements for one block." (A-18.) A `Sync/` comment.
  - `Sources/VariorumCore/Operations/Operations+Variant.swift:470` — "(the spec's "fan_position=next" …)". (VX-1243: the spec's words are now "right after its source in the fan".)
  - `Sources/VariorumCore/Operations/UndoStack.swift:4–10` — "undo for STRUCTURAL operations only … Excluded by design: text editing … and every MCP-door write registers one entry naming its client." (VX-1192: three buffer-writing operations register; A-10: `save_commit` registers none.)
  - `Sources/VariorumCore/Operations/Operations+MCPEdits.swift:210` and `Operations+MCPCommentAuthors.swift:27` — "EVERY MCP write registers one" (A-10's twin).
  - Test comments, for the list only: `Tests/VariorumCoreTests/SyncRepairTests.swift:42` ("I2: move/move (place/place) race") and `MultiTenantSyncTests.swift:838` ("the I2 move/move race"). The kickoff's allowance for test files names the MCP suites and A-24 only, so these two are listed for her, not edited.
- **Proposed fix.** No change in PR 1. Add PR 2 ledger rows (riders on VX-1239, VX-1243, VX-1192 and VX-1238, batch 2B; the two `Sync/` files under the slot), each traced before it is edited, comment-only under the no-behaviour rule.

### F7 · MINOR · `Sources/VariorumCore/Sync/CLAUDE.md` and `App/Variorum/Variorum/Features/Editor/CLAUDE.md` · two directory instruction files still state the review cast R-1233-30 retired (outside the ledger — to route)

- **What is wrong.** "Every diff here takes the Fable cold review unless the author sets another cast at kickoff." and "Fable cold-reviews editor-seam diffs." Root CLAUDE.md (Phase execution) says Opus cold-reviews every diff, `Sync/` and the editor seam included, and a Fable review runs at her word. The two files load into any session that works in those folders — PR 2's batch 2B edits comments in both.
- **Evidence.** The two files as they stand; root CLAUDE.md's standing-cast sentence; R-1233-30 in the Dec 5 sitting record. Neither file is in this diff or on the roster.
- **Proposed fix.** Not this PR's by the ledger. Either a rider at the orchestrator's call (each sentence replaced by a pointer: "Review cast: CLAUDE.md, Phase execution; this seam's spec is read in full first" — the `Sync/` file under the slot), or a line in the handoff for her. Said here so PR 2's sessions are not left reading two rules.

### F8 · NIT · `notes/OverallModel.md:35` (§3, this run's wording) · "Three acts" introduces a list a reader counts as four

- "Three acts that rewrite takes' text take one entry each too …: Delete and Replace All in Every Take (`editTakesAtomically`) and the MCP door's `edit_take` and `restore_commit`." Three operations, four named acts. AppSpec §9 and OperationContracts count operations and read cleanly. **Fix:** "Three operations that rewrite takes' text …" or drop the count ("Acts that rewrite takes' text take one entry each too …"). Her read is owed on this sentence anyway.

### F9 · NIT · `notes/SyncSpec.md:42` (§3's new bullet, A-17) · "the completeness walk subtracts both from the synced registry" has the direction backwards

- `SyncSchemaTests` pins `localOnlyTables ∪ derivedTables ∪ MCPGrantSchema.tables == allTables − synced`: the walk subtracts the synced registry from the schema and holds the three never-synced sets equal to what is left. **Fix:** "… is local-only too; the completeness walk pins both, with the derived search-index family, as exactly the schema's tables outside the synced registry." (That also closes the run's own leftover: §3 not naming the derived family.)

### F10 · NIT · the plan, closeout Draft B (`:482` and the VX-1238 paragraph) · a paraphrase in quotation marks, stated as fact; four landed lines missing from the entry

- "I5's sentence and Settings' help both read as "exactly ten remain after 90 days"" — neither sentence says that; the quotation marks sit on this run's paraphrase of her sentence, in the one file where her words are kept verbatim. HELD FOR HER and the drafts file say it rightly ("can be read as"). Under its plain reading her sentence agrees with `SavepointPruning.prunable`: a commit older than 90 days survives only inside the take's newest ten. **Fix:** "… can each be read as leaving exactly ten after 90 days; the code keeps the ten newest at any age and removes each other quiet commit as it passes 90 days, so a take holds more than ten only while some are younger than that." No quotation marks.
- The entry's VX-1238 paragraph leaves out A-11 (the Takes entry-landing clause, R-18l-13), A-14 (TEXTKIT2_NOTES), the §7 `setting` comment's `history_pruning`, and says "the colour pin's allow-list" where two pins are now named. Nothing rolls out of AppSpecRecord, so the entry should name every line that landed.

### F11 · NIT · the plan, `:5` and `:9`, against THE LADDER AND THE CLOSEOUT step 4 · the merge-moment list does not flip the record's own status

- At PR 1's merge the plan lands on main reading "STATUS: OPEN (2026-12-06). PR 1 building. Nothing merged." over a placeholder FOR A LATER READER. Step 4 names the AppSpecRecord entry, VX-1256's lines, the ledger line, canon-size and the handoff, and not these two. **Fix:** add to step 4 — the STATUS line says PR 1 merged (the SHA) and PR 2 open; FOR A LATER READER gets its PR 1 half (what landed, what is held, what PR 2 owes), kept current as CLAUDE.md asks.

### F12 · NIT · `notes/AppSpec.md:23` (§3) · A-07's sentence has a third twin, for her list beside the Opus round's F9

- "operations as the only API (never ad-hoc row edits)" sits beside §9's new carve-out for sync's own writes exactly as OverallModel §8's sentence does. Outside the ledger; same disposition as F9 of the Opus round (listed for her), so both go to her together.

### F13 · NIT · Focus 2, answered honestly · three changed parentheses carry two pointers

- OperationContracts' new wire clauses "(`notes/MCPSpec.md`, VX-159)" and "(`notes/MCPSpec.md`, VX-1049)", and the versions line's "(R-1236-6; PROVISIONAL #229)" in AppSpec §9. The first two are the file's house form (eighteen standing clauses on main read the same way, and the brief asked for `renameTag`'s form); the third adds a ruling beside a pointer that was already there. No change proposed; recorded so the focus is not answered with a flat "at most one".

---

## Seen beyond the diff (no severity; for the orchestrator to route)

- `notes/MCPSpec.md`: "3,061 of 3,100" for the instructions' length; `MCPSession.swift`'s own comment and the drafts-facts file say 3,098. A tally in a spec, stale since the two later sentences.
- `notes/AppSpec.md:260` (`reading.lanes`: "CAS metadata — the later edit wins whole") and SyncSpec §12's VX-1085 entry ("the later edit wins the set") against §6's row as this PR leaves it: under CAS the device whose push arrives second is the one whose change is dropped, whichever edit was later by the clock. For VX-1279's reader.
- The pruning batch (`PurgeJanitor.prunableSavepoints`: `ORDER BY v.id LIMIT 64`, no cursor) is VX-1118 on the board; the new OperationContracts entry describes it as built ("a bounded batch"), which is right.
- The both-halves concurrent divide in SyncSpec §7 (four paragraphs, the pairs interleaved) is true by reading (`divideW` places B at `between(prev, next)` and C at `between(B, next)`; four distinct placements violate no index) and has no pin — as the run already lists for VX-1281.

---

## Clean bill (load-bearing things checked and found solid)

**The REVIEW FOCI — PR 1, each answered:**

1. **Her six sentences, character for character.** I3, I4, I5 (whole lines), §7's clause, pillar 3's clause and pillar 7's whole line: byte-equal to the intake's SITTING RECORD (R-1236-26, -24, -25, -23, -18) by script; no pointer inside them; "appends — never truncates" stands in §3; the old "Enter inside it is pure content forever" is gone. Read against the code as well: I3 (`lens_choice` is the one per-place choice; `divergePostForReading`), I4 (AppSpec §7's Return paragraph, `TypedReturn.act`), I5 (`SavepointPruning.prunable` — consistent, see F10), pillar 3 (`QuickNoteView.landingWingID`), pillar 7 (`LibraryCatalogModel` falls back to `.lastTouched`; "Major revision" is a `TimelineView` option).
2. **Canon hygiene in the six files.** Every changed line read: no date, none of her speech, no cast, no ticket narrative; TEXTKIT2_NOTES lost a date and gained none. Pointers: see F13. `Tools/canon-size` run here: 129,370 of 150,000, as the fix record says.
3. **Each changed contract line against the code** — true except F2 and F4(a), each traced in this session:
   - AppSpec §4 (`autosave` writes the variant, `registerTextChange` the container) · §6 first half (every `CREATE UNIQUE INDEX` on a synced table in `Migrations.swift` is partial) · §7's `history_pruning` (`Queries.historyPruning`, absent ⇒ `.standard`, two enum tokens) · §9's opening (the apply, `Repairs.swift`, `PurgeFamily`) · the thinning line and OperationContracts' entry (`prunable`: quiet rows only, newest ten kept, the rest pruned past 90 days; `prunableSavepoints`' batch and intent skip; both sweeps mint at the sweep's END, so "at the next local sweep" is right; `requestPurge` refuses a manual row) · `branchVariant` at `between(source, next)`, `newBlankVariant` parentless at the fan's end.
   - The take→block entry, clause by clause against `Operations+TakeStructure.swift`: the eight refusals exist as named; label and text copied; `originOp: "manual"`; comments copied, presentation inherited; the default moves, the chosen pointer is left; touch without churn; one entry with minted blocks and archived takes; doors ⌥⌘⏎ / ⇧⌥⌘⏎ in `CapabilityRegistry`, the Block `CommandMenu`, the take card menu, `MobileTakesBrowser`.
   - The undo lines: every registration site under `Operations/` listed by grep; the three `restoringTexts` sites outside the structural ops are `editTakesAtomically`, `editTakeUnderInsurance`, `restoreCommitForClient`; no wire tool reaches `editTakesAtomically`; `saveNoteVersion` registers "Save a Version", restore clears the redo future and registers none, promote none; `reorderTake`, `archiveBlock`, `unarchiveBlock` register; `MCPWriteAct.isUndoable` is `self != .commit`.
   - The MCP sentences: `MCPWriteTools.call` is one `executor.run` body with her flush in its own turn before it; edit-rung decisions pass `spendsAfter: false` beside a guard; P-13nb-U2-8 is the right pointer for both the stamp-after and the sync-instant gap (read in the 13n-b plan); `revertStructural` restores under insurance, tombstones a mint with or without `lastContainerId`; `revertSpanToNewTake` tombstones the minted take and throws `variantIsChosen` (the whole transaction rolls back, the entry kept); the unknown-tool answer (`MCPReadTools.call`'s default; `MCPSession.waitingAnswer`).
   - SurfaceContracts: sixteen presets (`PalettePreset.all`: 4 + 6 + 5 + the sea-glass; the app's own "Seventeen palettes" counts Classic and agrees); both pins' allow-lists entry by entry (`NoLiteralColourTests`, `MobileLookSourceTests`); the Library's three modes and `showsCatalogControls`; the Takes clause (`resolveEntryLandingAgainstTheMemory`); the Delete / Replace in Every Take bullet against both door bodies, `TakesReplacePlan`, the registry rows (no shortcut; Block menu and context menu; Edit ▸ Find; `moveAndExecute` from Takes and Lenses), every skip and refusal reason.
   - SyncSpec: §2's nine function names against `SupabaseTransport` and the janitor's calls; §3 (the raw-key `PRAGMA key`; `localOnlyTables`); §6's row against `SyncEngine.merge` (server baseline; the tombstone overlay; the Journal mark, both arms); §7's I2 against `placementRaceConvergesToTheHigherSeq` (two `placeBlock`s) and `moveBlock` (one row, updated in place); §7's one-take divide against `concurrentDivideOfTheSameBlockConvergesToDocumentedDuplication` (three placements; "One." and "One. Two." on the original); §1 and §7 carry no phone premise.
4. **No sentence outside the ledger changed.** Per file, the diff's changed-line counts equal the ledger's rows and the nine round-1 fixes; a word-level diff shows no re-flow.
5. **Twins.** AppSpec §9 ↔ OperationContracts agree on the undo stack, versions, intake, the branch, the take→block acts and thinning; AppSpec §12 ↔ SurfaceContracts ↔ MCPSpec agree on the AI-write sentence (the fourth home is F1); SyncSpec §1 ↔ §7 and §2 ↔ §5 agree; the nine round-1 fixes are each in place as disposed.
6. **The gate rule.** "Reading a gate" is one byte-identical block in the three skills (script); its four lines equal R-1233-24's; VX-1268's three rules equal the ticket's bolded sentences; "Resolving the argument" and "Workspace setup" are unchanged against `origin/main` in both phase skills (their eight-byte difference predates this branch); no line names dec3's reading of VX-982's gate. The four Dec 3 lessons match the coordinator's handoff, number for number.
7. **Nothing of VX-1253 or VX-1254 landed; no code, test, script or site file changed; no harness file was edited.** The residuals note and every tool description are untouched; the PR's seventeen files and `origin/vx-1260-what-the-gate-sees`'s seven share none; no `vx-1261-*` branch exists.

**Also checked.** Closeout Draft A: the three records hold the quoted phrases at the places named; the lanes plan §9 shows reviewer rounds 1 (dual) to 4, round 4's one MAJOR, then "ROUND-5 FIXES (FINAL)" with "NO later round reads these fixes", and five findings files, none for a fifth round; the three lines say that and no more, as R-1233-42 rules. Draft B's quotes of her are verbatim where marked as hers ("Fix all three, OverallModel too" is in QUESTIONS #291's addendum); `65cf22003` is on main and is VX-1030's commit. Draft C's form matches the ledger's entries. The walker README's six facts match the VX-1166 walk record (passes 1–4) and the code (`MCPDoor.showLastChange`; `vis-ax.swift`'s exit 2). The drafts-facts file sampled against the code (`max_notes` in `MCPBookFacts`, `liveMemberCount`, the capacity words, the pruning copy) and found exact. Fifty-one commits, no attribution trailer; PR #68's title names no member.

---

## For the comparison (what this review found after the Opus ladder had closed)

New here: F1 (the fourth home of the sentence the pass exists to correct), F2 (a sentence this PR wrote that an existing pin disproves under its natural reading), F3, F4, F5, F6, F7, and the closeout drafts' two gaps (F10, F11), which were written after the Opus round. The Opus round's ten findings were re-checked as fixed or disposed; none reopened.
