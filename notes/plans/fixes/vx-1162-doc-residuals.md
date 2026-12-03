# VX-1162 — the doc session's residuals: run record

**Ticket: VX-1162 (Umbrella: VX-1141 residuals) · Branch: `vx-1162-doc-residuals` · Worktree: `~/dev/variorum-vx-1162` · PR: one, `VX-1162: …`**

**STATUS: OPEN — 2026-12-03: batch 1 built and her approvals in; ladder round 1 CLOSED (0 BLOCKER · 0 MAJOR · 4 MINOR · 2 NIT — no further round earned); dispositions below; her F2/F3/F4 calls RULED (F3 → VX-1176 relayed to dec3 at her word; F4 → VX-1177; F2 → VX-790 narrowed); F5 fixed and line-checked; THE GATE IS GREEN (core 4,401/611 with the 5 standing known issues at code tip 090f733dc; the Mac window under dec3's GO: one launch, 16 tests in 2 suites, no missing verdicts, no fresh .ips); canon-size 124,767/150,000; the merge waits on dec3's serialization check.**

## FOR A LATER READER

**The run as settled.** VX-1162 closed four of its five members in one small PR (merge commit PENDING-AT-MERGE): VX-1142 — Settings' savepoint-cadence insurance sentence now names every always-on occasion, her approved copy verbatim in "Batch 1 results"; VX-1159 — the dead `decodeSpec` and `smartMatchSQL` deleted from `Queries/ReadingAssembly.swift`, zero references proven by fresh greps before the delete; VX-1160 — the `archiveVariant` undo label is "Archive Take" (her ruled wording) and the vocabulary fence's allow-list is retired to zero; VX-1163 — `notes/README.md` counts ten canon documents, lists OperationContracts, and its reading-path and ladder lines are corrected, every line hers by word-by-word approval. **VX-1158 (the rotation era's custody-side remnants) is NOT in this PR** — her kickoff ruling deferred it to its own custody effort strictly after VX-1151 merges (its sequencing comment is on the ticket; SyncSpec + CastleRules in full at that effort's preflight; Fable cold review).

**Canon.** One ruled delta: AppSpec §9's insurance list gained the every-take edit occasion (`editTakesAtomically`; VX-1142) — the eighth occasion, surfaced by the batch and verified in code. The ninth (the wire's `restore_commit` bracket) is deliberately NOT here: her routing word sent it whole to VX-1176, seated with the vx-1166 MCP run. `Tools/canon-size` at close: 124,767 / 150,000 (headroom 25,233).

**Her rulings** are verbatim-faithful in "Her kickoff rulings", "Her approvals" and the ladder's F2/F3/F4 dispositions.

**Evidence.** Headless core on the final code tree (`090f733dc`): 4,401 tests in 611 suites passed, the 5 standing known issues (batch 1's first run hit VX-978's hang — third sighting, commented there, no new ticket). The Mac gate window under the dec3 stage coordinator's GO: one launch, 16 tests in 2 suites passed (SavepointOnLeaveTests + CommitVocabularyTests), no missing verdicts, no fresh .ips. The ladder: ONE opus-reviewer round, 0 BLOCKER · 0 MAJOR · 4 MINOR · 2 NIT, every finding dispositioned below; F5's fixes line-checked by the orchestrator. MOBILE PARITY: nothing mobile-visible (the label's only renderers are the Mac's undo doors; the Settings file is Mac-only; the deleted symbols reached no phone code).

**Open items.** VX-1158 (waits for the custody slot behind VX-1151) · VX-1176 (the ninth occasion — §9's phrase + MCPSpec's line, owned by the vx-1166 MCP run) · VX-1177 (`editTakesAtomically`'s missing contract line) · VX-790 (narrowed: the three odd-form labels, her wordings) · VX-978 (the hang, third sighting).

Everything below is the run's working record.

---

## KICKOFF (for a fresh session)

VX-1162 bundles the small items VX-1141 (the comment pass) and VX-1161 (the canon doc pass) found and deliberately kept out of their no-behavior PRs. Members are the umbrella's SUB-ISSUES; this PR carries FOUR of the five — **VX-1158 (the rotation era's custody-side remnants) is DEFERRED OUT of this PR at her kickoff ruling** (below) and runs as its own small custody effort right after VX-1151 merges, with its own Fable cold review, record file and SyncSpec/CastleRules preflight. `notes/SessionResiliencyProtocol.md` binds every session; the implementer keeps LIVE STATUS here, commits per piece, pushes after each, waits in the foreground, spawns nothing.

**Her kickoff rulings (2026-12-03, the question tool at the sitting; faithful to her selections):**
- **The custody slot:** "VX-1151 gets the slot" — this run does the four non-custody members now (one PR); VX-1158 runs right after VX-1151 merges, as its own small custody effort with its Fable review and record file. (VX-1151 runs in HER other session and holds the one `Sync/`-or-custody slot for VX-1156.)
- **Cast:** "Standing default" — Opus implements; one fresh cold reviewer over the run's whole diff; with the custody batch out, this diff has no custody, `Sync/`, editor-seam or default's-meaning content, so the reviewer is `opus-reviewer` per the standing rule.
- **VX-1163 (notes/README.md, her public copy):** "Draft for my approval" — the implementer drafts the minimal rewording; the orchestrator brings her the exact before/after lines for word-by-word approval BEFORE the merge. Nothing lands in main unapproved.
- **VX-1160's label:** **"Archive Take"**.
- Also hers, same sitting (chat): **the stage coordinator for this window is `dec3`** — every stage act (any `xcodebuild test` run) takes a GO from dec3 first.

## The members in this PR (descriptions inlined; the board is not needed)

1. **VX-1142 (Improvement/Wording, Settings & onboarding).** `App/Variorum/Variorum/Features/Settings/SavepointCadenceCopy.swift` — `insuranceNote`, the sentence under Settings' savepoint cadence, promises insurance on three occasions (sealing, locking with unsaved changes, structural undo over edits), and the file's header repeats "three others". AppSpec §9 lists SEVEN always-on insurance occasions: sealing a post; locking a dirty take; a structural undo about to overwrite an edited buffer; a cross-block compound about to overwrite the takes it edits; `moveSpanToNewTake`'s pre-move savepoint; an insured restore; the MCP door's `edit_take` bracket. The fix: the sentence and the header tell the truth. WORDING RULES that bind: the app says "commit" where a savepoint is named and "saved moment" only in sentences that define commit (SurfaceContracts, The app — the commit vocabulary); sentence case, no shouty caps; help copy stays exact but need not enumerate like a spec — accuracy over inventory, and underclaiming by vagueness ("and whenever a change would otherwise be lost" style) is acceptable if the enumeration reads badly. **The exact new copy lands in this record under batch 1's results for HER approval before the merge** — it is a draft until she says yes.
2. **VX-1159 (Debt, Books).** `Sources/VariorumCore/Queries/ReadingAssembly.swift` — `decodeSpec` (~:713) has no callers anywhere (the v1_18 migration decodes `SmartQuerySpec` directly at `Persistence/Migrations.swift:724`); `smartMatchSQL` (~:930) is the same class — definition only across Sources, App and Tests; `smartBookMembership` calls `ruleMatchSQL`. Delete both and their docs. **A FRESH zero-references grep per symbol BEFORE the delete** (Sources + App + VariorumMobile + Tests; the survey's claim is the map, never the proof).
3. **VX-1160 (Improvement/Wording, Takes & Lenses).** `Sources/VariorumCore/Operations/Operations+Deletion.swift:18` — the structural-undo registration for `archiveVariant` is labeled "Archive Variant"; it surfaces in undo wording and the ⌥⌘Z refusal that names the entry. **Her ruling: the label is "Archive Take".** Check the sibling registrations' labels for the same class while the file is open (report, don't fix beyond the member unless another "Variant" label is found — then fix it under this member and say so); update any test pinning the old string (a wording pin moving with a ruled wording change is a test fix, not a behavior change).
4. **VX-1163 (Improvement/Wording, her public copy).** `notes/README.md` still says "Nine documents carry the product's truth", credits AppSpec with "every operation's exact rules", and says "skim AppSpec §9" — all predating VX-1161's move of the operations' detail to `notes/OperationContracts.md`. Draft the MINIMAL rewording: the count corrected, OperationContracts listed beside its kin with a one-line description in the README's own register, the skim line pointed at the right reading. **The README is public copy in her voice: the exact before/after lines land in this record under batch 1's results for her word-by-word approval.** Change nothing else in the file.

**Deferred out of this PR:** VX-1158 — stays a sub-issue; its effort starts after VX-1151's merge frees the custody slot; that effort reads SyncSpec and CastleRules IN FULL at its own preflight and takes a Fable cold review. (Also noted by the umbrella, unticketed and NOT in this run's scope: SampleLibraryDedupe's remaining ladder ids and Operations+Variant:828's date-in-code — `Sync/` files this PR does not open; they ride whichever sweep next opens those files, likely VX-1158's.)

## Discipline (binding on the batch)

- **No behavior changes** beyond the one ruled label string. VX-1159's deletions must be proven dead by fresh greps; the suites stay green with test-count deltas only where a pinned string moved (each named in LIVE STATUS).
- The comment rule (CLAUDE.md, VX-1141) binds every touched file; the final pre-merge comment pass covers them.
- Red-on-old pins are N/A — nothing here is a bug-class fix. The hallucination guard still binds the greps: claims come from fresh commands, not the tickets.
- Commit per piece (`Part of VX-<member>` in the message), push after every commit, LIVE STATUS flipped in the same commit.
- Tests at the END of the batch: the headless core package suite (`swift test`, free, no stage) covers ReadingAssembly and Operations+Deletion; the Mac suites covering `SavepointCadenceCopy` and any undo-label pins run at the gate **after a GO from the dec3 stage coordinator** — the implementer does NOT run `xcodebuild test`; it builds headlessly and leaves the Mac leg to the orchestrator's gate.

## Environment traps (the invariant core)

Instance checks: `pgrep -fl 'Variorum.app/Contents/MacOS'`, discriminate by PATH; real-store instances are identified by STORE and never quit/killed. No Release builds, no `/Applications` installs. Mac tests run from `App/Variorum/` with suite-level `-only-testing` — but in THIS run only the orchestrator runs them, under dec3's GO. Never add a custom build configuration (anything not named exactly "Debug" builds the packages Release and strips the DEBUG oracles). zsh `pipestatus`. Never `git checkout` over uncommitted work. Push after every commit; never rewrite history.

## Batch 1 — the four members (ONE opus-implementer)

**Read first, in full:** this file; `notes/OperationContracts.md` (the Operations/ touch — VX-1160); `notes/SessionResiliencyProtocol.md`. CLAUDE.md's auto-loaded canon arrives with the session.

**The acceptance unit:** all four members landed as specified above, the core suite green headlessly, the two wording drafts (VX-1142's sentence, VX-1163's before/after) written into this record marked APPROVED 2026-12-03, every grep's command and result recorded.

### LIVE STATUS (the implementer flips these in the same commit as each piece)

| Piece | State |
|---|---|
| VX-1159 — fresh greps (decodeSpec, smartMatchSQL), then delete both + docs | DONE (`f0ac0c4de`) — zero references outside the definitions; both deleted with their docs; `ruleMatchSQL`'s doc pointer to the deleted predecessor dropped; `swift build` clean; the core suite green at the end (run 2) |
| VX-1160 — "Archive Take" + sibling-label check + pinned-string sweep | DONE (`6150d7a91`) — the label is "Archive Take"; siblings in the file are "Delete Take" and "Delete Block" (no other model word); four pins moved (`RedoStackTests` :350 :357, `UndoStackTests` :107 :291) and the fence's allow-list entry for the old label removed (`UndoLabelVocabularyTests`); the three suites green filtered (49 tests in 4 suites); the fence red-on-old check done (red on the old label, see results) |
| VX-1142 — the truthful insurance sentence + header; draft into this record | DONE (`96ad4c8b5`) — the draft landed and is in the results APPROVED 2026-12-03; it names one more occasion than the record's seven (`editTakesAtomically`, flagged for canon); the header names it too; the Mac pin extended (not run — the gate's) |
| VX-1163 — the README minimal rewording; before/after into this record | DONE (`6947c3f4d`) — count nine → ten, AppSpec's line no longer claims every operation's exact rules, OperationContracts.md listed as item 6 beside SurfaceContracts (four items renumbered), the product reading path updated; before/after in the results APPROVED 2026-12-03 |
| Headless core suite at the end | DONE — run 2 green: core `Test run with 4401 tests in 611 suites passed after 375.996 seconds with 5 known issues`, MCP `768 tests in 143 suites passed`, exit 0. Run 1 met one load-timing failure in `PurgeSweepTeardownTests` that then hung its teardown (green alone; see results). The Mac leg is the orchestrator's gate (dec3 GO) |
| Round 1 F5 — the three comment edits | DONE (this commit) — `SavepointOnLeaveTests` pin doc: "(this phase's own bar)" → "(QUESTIONS #70(c))"; `SavepointCadenceCopy` header: "(OverallModel §3; AppSpec §9)" → "(AppSpec §9)"; `ReadingAssembly` `ruleMatchSQL` doc re-wrapped (word-identical, checked by diff). Comment-only. `swift test --filter 'UndoLabelVocabularyTests|ReadingAssemblyQueryTests'` → `Test run with 24 tests in 2 suites passed`; the Mac pin's file is the gate's |

### Batch 1 results

*The implementer writes here: the drafts for her approval, the grep transcripts, the suite line, deviations.*

#### VX-1159 — the fresh greps (2026-12-03, worktree at `f91400032`, before the delete)

The worktree has no top-level `VariorumMobile/`; the phone's sources and tests live under `App/Variorum/` (`VariorumMobile/`, `VariorumMobileTests/`, `VariorumMobileUITests/`), so `App` covers them. `Tests` holds `VariorumCoreTests` and `VariorumMCPTests`.

```
$ grep -rn --include='*.swift' -w 'decodeSpec' Sources App Tests
Sources/VariorumCore/Queries/ReadingAssembly.swift:713:    static func decodeSpec(_ json: String?) -> SmartQuerySpec? {

$ grep -rn --include='*.swift' -w 'smartMatchSQL' Sources App Tests
Sources/VariorumCore/Queries/ReadingAssembly.swift:825:    /// implementation (13i-a; `smartMatchSQL`'s successor) shared by reading
Sources/VariorumCore/Queries/ReadingAssembly.swift:935:    static func smartMatchSQL(

$ grep -rn -E 'decodeSpec|smartMatchSQL' . --exclude-dir=.git --exclude-dir=.build --exclude-dir=DerivedData --exclude-dir=notes
Sources/VariorumCore/Queries/ReadingAssembly.swift:713:    static func decodeSpec(_ json: String?) -> SmartQuerySpec? {
Sources/VariorumCore/Queries/ReadingAssembly.swift:825:    /// implementation (13i-a; `smartMatchSQL`'s successor) shared by reading
Sources/VariorumCore/Queries/ReadingAssembly.swift:935:    static func smartMatchSQL(
```

Verdict: each symbol's only occurrence is its own definition (`:825` is a doc comment on `ruleMatchSQL` naming `smartMatchSQL` as its predecessor, not a call). Both are `static` (internal), so no other module can reach them. Deleted both functions with their docs; `ruleMatchSQL`'s doc lost the "`smartMatchSQL`'s successor" pointer (a pointer to deleted code is a tombstone under the comment rule) and was reflowed. After the delete the same whole-repo grep returns nothing (exit 1); `SmartQuerySpec` itself stays (the v1_18 migration, `normalizedRuleSpec` and the tests still read it). `swift build`: Build complete.

## Her approvals (2026-12-03, the question tool at the sitting; faithful to her selections)

1. **VX-1142's sentence: APPROVED AS DRAFTED** (the eight-occasion enumeration, quoted to her whole, the eighth-occasion finding stated).
2. **VX-1163's README lines: APPROVED AS DRAFTED**, the reading-path line in its new no-"skim" form.
3. **The §9 canon gap: "Add the phrase"** — AppSpec §9's insurance list gains "an every-take edit about to overwrite the takes it edits (`editTakesAtomically`; VX-1142)" in this PR, a ruled canon delta; the AppSpecRecord narrative lands at closeout. (The eighth occasion verified by the orchestrator's own read of `Operations+TakeEdits.swift`: dirty targets auto-committed first by the op's own `insertCommit(.auto)` loop.)
4. **The README's "Up to three rounds": "Fix to five"** — her standing 2026-11-19 rule, one word in a file this PR already edits.

Both post-approval edits (the §9 phrase, the README word) were typed by the orchestrator: doc lines fully specified by her rulings, no code. The batch-1 implementer's work was verified by the orchestrator's own greps and hunk reads before the approvals went to her (zero references to the deleted symbols repo-wide; zero "Archive Variant" anywhere; the hunks as reported).

**The test-hang finding:** today's full-run hang is VX-978's exact mechanism (third sighting; VX-1128 was duped into it) — recorded as a comment on VX-978, no new ticket.

## The ladder

One fresh `opus-reviewer` over the run's whole diff, `notes/REVIEW_PROMPT.md` verbatim, zero framing — after her wording approvals land. Findings and dispositions land here before any fix session sees them; cap five rounds.

**ROUND 1 (opus-reviewer, the whole diff; its record `notes/plans/fixes/vx-1162-review-round-1.md`): 0 BLOCKER · 0 MAJOR · 4 MINOR · 2 NIT — no further round earned.** The reviewer independently re-ran the touched core suites (70 tests in 5 suites green) and re-verified the greps, the label fence at a zero allow-list, the copy pins and the README lines. Dispositions (the orchestrator's, same-model arbitration):

- **F1 (MINOR, this record's stale lines) — FIXED by the orchestrator** (a record is the orchestrator's document): the STATUS banner updated; the closeout section's "canon deltas — none expected" corrected in place (a ruled §9 contract line landed at `096ff00a0` and is owed its AppSpecRecord narrative and run-finals mention at closeout).
- **F2 (MINOR, VX-790 overlap) — CONFIRMED; RULED 2026-12-03 "Narrow VX-790":** a linking comment landed on VX-790 (the Archive Variant and allow-list halves done here; the remainder is its three odd-form labels, her wordings needed). No further act in this run.
- **F3 (MINOR, the ninth occasion) — CONFIRMED BY THE ORCHESTRATOR'S OWN READ** (`Operations+MCPNoteEdits.swift` ~:428–439: the wire's `restore_commit` writes a before auto-commit when dirty and an after at +1 ms — the edit bracket's exact shape). §9's list and MCPSpec both omit it. **RULED 2026-12-03, her own road (verbatim): "message the coordinator dec3 to tell one of the MCP sessions about this ticket so they can add it / handle it."** → VX-1176 minted (Low, Debt, MCP, Todo, under VX-1162; the fixer reads MCPSpec in full) and relayed to dec3 at her word; dec3 seated it with the vx-1166 MCP structural-acts run (which already carries MCPSpec in its batches), relay 13:30. This run touches NO canon for F3; the ticket owns it whole.
- **F4 (MINOR, `editTakesAtomically` has no contract line in §9/OperationContracts) — CONFIRMED; RULED 2026-12-03 "Ticket it":** → VX-1177 (Low, Debt, Takes & Lenses, Backlog, under VX-1162): derive the full contract from `Operations+TakeEdits.swift` and its tests, land it in OperationContracts plus §9's one line.
- **F5 (NIT, three comment-rule items in rewritten lines) — FIXED by the resumed batch-1 implementer (`090f733dc`), orchestrator line-checked:** SavepointOnLeaveTests' "(this phase's own bar)" → the QUESTIONS #70(c) pointer; SavepointCadenceCopy's header keeps one pointer (AppSpec §9); ruleMatchSQL's doc re-wrapped word-identical. Filtered suites green (24 tests in 2 suites).
- **F6 (NIT, the record's draft-heading residue) — DEFERRED TO CLOSEOUT** (cleaned when FOR A LATER READER is written).

Also corrected from the round's report: the reviewer's "still unverified" line names `SavepointHistoryFaceTests`, which does not exist — the Mac gate set is `SavepointOnLeaveTests` + `CommitVocabularyTests` (the two suites that read the changed Settings file, by grep).

## The gate and closeout

Core package suite headless; the Mac suites exercising every changed source file (grep the tests for `SavepointCadenceCopy`, the undo-label strings) under a dec3 GO; VariorumMobile needs no leg unless a grep shows the deleted symbols or the label reach it (the phone has no structural-undo doors; verify by grep, record the verdict). Her wording approvals are part of the gate. Then the standing closeout ritual: FOR A LATER READER written last; members closed on the merge; VX-1158's deferral stated in the handoff; the in-flight row retired; the run-finals line; canon deltas — the ruled AppSpec §9 insurance-list additions (`editTakesAtomically` at `096ff00a0`, plus F3's outcome), each with its pointer, their narrative appended to `notes/AppSpecRecord.md` §9 at closeout; `Tools/canon-size` run and reported; branch and worktree deleted after the merge (remote delete may need her hands — the permission classifier has been refusing it today).

#### VX-1160 — "Archive Take"

- `Sources/VariorumCore/Operations/Operations+Deletion.swift:18` — `archiveVariant`'s registration label `"Archive Variant"` → `"Archive Take"` (her ruling). It matches the capability registry's own verb for the door (`App/Variorum/Variorum/Registry/CapabilityRegistry.swift:398`, `verb: "Archive Take"`).
- **Sibling labels in the file:** `"Delete Take"` (`deleteVariant`, already the app's word) and `"Delete Block"`. No other model word — nothing further fixed. A repo-wide check for any registered label carrying "Variant" (`grep -rn -E 'label: *"[^"]*Variant[^"]*"' --include='*.swift' Sources App`) found only this one.
- **Pins moved with the ruled wording** (the old string swept by `grep -rn 'Archive Variant' . --exclude-dir=.git --exclude-dir=.build --exclude-dir=notes`): `Tests/VariorumCoreTests/RedoStackTests.swift` :350 and :357, `Tests/VariorumCoreTests/UndoStackTests.swift` :107 and :291 — each `== "Archive Variant"` → `== "Archive Take"`. `Tests/VariorumCoreTests/UndoLabelVocabularyTests.swift` — the model-word fence's allow-list carried `"Archive Variant"` with the instruction "Remove this line when it says 'Archive Take'", and the fence asserts every allow-list entry still exists, so the entry and its numbered doc paragraph are removed; the allow-list is now `[:]` and the fence covers this label like every other. No App or phone test pinned the old string (the sweep's only hits were these four files plus the source line).
- Filtered run on the new tree: `swift test --filter 'UndoLabelVocabularyTests|UndoStackTests|RedoStackTests'` → `Test run with 49 tests in 4 suites passed`.
- **Fence red-on-old check** (after `6150d7a91`, the work committed first): the source label put back to `"Archive Variant"` with the allow-list now empty → `swift test --filter UndoLabelVocabularyTests` FAILS, `noUndoLabelSpeaksAModelWord` naming `Sources/VariorumCore/Operations/Operations+Deletion.swift:18 — "Archive Variant" says "variant"` (`Test run with 3 tests in 1 suite failed … with 1 issue`); restored with `git checkout --` on the committed file, tree clean, label `"Archive Take"`. The fence now holds the ruled wording.

#### VX-1142 — the insurance sentence (APPROVED 2026-12-03)

**The sentence as it stood** (`SavepointCadenceCopy.insuranceNote`, shown under Settings ▸ Writing ▸ Commits):

> Whichever you choose, Variorum still saves a take right before something could make your text unreachable — marking a note complete, locking a take with unsaved changes, and undoing a structural change over edits. Those aren't a schedule; they're insurance.

**The draft, landed on the branch (APPROVED 2026-12-03):**

> Whichever you choose, Variorum still saves a take right before something could make your text unreachable: marking a note complete, locking a take with unsaved changes, undoing a structural change over edits, editing across blocks or in every take at once, moving a selection into a new take, and restoring a commit. It also saves a take before and after an AI edits it. Those aren't a schedule; they're insurance.

How it was built:
- Her existing phrases are kept wherever they are still true ("saves a take", "marking a note complete" — the tutorial's own gloss for a sealed note, "locking a take with unsaved changes", "undoing a structural change over edits", the closing "Those aren't a schedule; they're insurance."). The added occasions use the app's own door words: "Move Selection into a New Take", "Restore" (its receipt: "the commit's text is back in the take's buffer"), "Delete in Every Take" / "Replace in Every Take", and "an AI" as the MCP pane and the ⌥⌘O door say it. No "savepoint" (the commit vocabulary; `CommitVocabularyTests` fences the word); sentence case.
- The dash became a colon because the list is now long; the AI's brackets are their own sentence because they are not only "right before" (the door commits after the AI's edit too). The preceding help sentence already says "A take you haven't changed is never saved twice", which carries the dedupe every insurance occasion runs (`isDirty`), so the note does not repeat it.
- **Fit:** the view draws it in `.caption` (10 pt) with `.lineLimit(6)` (`AppSettingsView.swift`, the Commits section). Measured with the same font in a throwaway AppKit layout: 5 lines at a 430–463 pt row (the pane's detail column is 523 pt), 6 lines at 400 pt; the old sentence was 3–4. 414 characters, the old one 257.
- **One deviation from the record's "seven":** the code has an eighth insurance road the record's list (and AppSpec §9's) does not name — `Operations.editTakesAtomically` (`Operations+TakeEdits.swift`) commits any dirty target take before it writes; the callers whose writes reach that insurance are the Mac's "Delete in Every Take" and "Replace in Every Take" doors (`EditorSurfaceController.swift`). (Make Block's call there is a no-op compare-and-set — new text equals expected text, so nothing writes and nothing is insured; the cross-block compound's writing call runs after `insureTakes` already committed the same takes, so its own insurance dedupes to nothing.) The draft covers it with "or in every take at once", because leaving it out would understate what the app does. **For the orchestrator, not fixed here:** AppSpec §9's quiet-auto-commit list and OverallModel §3 name seven insurance occasions and omit this one — a canon line for the closeout or a ticket, her call. Full inventory of `kind: .auto` writes read for this (all under `Sources/VariorumCore/Operations/`): `Operations+Locks` (lock a dirty take), `Operations+Variant` (restore insurance; `closeAutoCommit` and the idle backstop — the two cadence occasions; `insureTakes`; `autoCommitDirtyVariants` — idle and sealing), `Operations+TakeEdits` (`editTakesAtomically`), `Operations+UndoInverses` (structural undo and redo over an edited buffer), `Operations+SpanToTake` (the pre-move savepoint and its undo/redo), `Operations+MCPEdits` and `Operations+MCPNoteEdits` (the door's before/after brackets on `edit_take` and `restore_commit`).
- **The header:** VX-1141 (`36863b8bd`) had already rewritten it to list the seven, so its "three others" claim was gone before this run. It now also names `editTakesAtomically` and says the MCP brackets surround an AI's edit (both edit and restore), and its last sentence was reflowed. No other comment in the file changed.
- **The Mac pin** `SavepointOnLeaveTests.theCadenceSettingsHelpNamesTheInsuranceOccasions` pinned only the old three ("complete", "locking a take", "structural" — all still present). Its doc's "while three other occasions still do" now reads "while the insurance occasions still do", and it gains one `contains` per added occasion ("across blocks", "every take at once", "into a new take", "restoring a commit", "before and after an AI edits it"). **If her word changes the sentence, these five strings move with it.** I did not run the Mac suite (the orchestrator's gate, under a dec3 GO); every expected substring was checked against the literal by script (all present, no "savepoint", no "Fragments"), and `SavepointCadenceCopy.swift` typechecks with `swiftc -typecheck` against the built `VariorumCore` module. `CommitVocabularyTests.theSettingsPaneSaysCommit` reads the sentence for the word "savepoint" only — unaffected.

#### VX-1163 — `notes/README.md` (APPROVED 2026-12-03)

Landed on the branch; nothing else in the file changed (`diff` against the pre-edit copy shows exactly these lines). The new file sits right after SurfaceContracts, the order CLAUDE.md's explicitly-read list gives them; that shifts the four items below it by one.

**Line 20**
- Before: `Nine documents carry the product's truth, in authority order. Every working session was required to read the first four before touching anything.`
- After: `Ten documents carry the product's truth, in authority order. Every working session was required to read the first four before touching anything.`

**Line 24** (AppSpec now keeps one line per operation and points at OperationContracts for the rest — its §9 preamble says so)
- Before: `3. **AppSpec.md** — the contract: the schema, every operation's exact rules, the performance budget.`
- After: `3. **AppSpec.md** — the contract: the schema, every operation in one line, the performance budget.`

**New line 27** (the phrase that left AppSpec's line lands on the file that now holds the rules; same shape as SurfaceContracts' line above it)
- After: `6. **OperationContracts.md** — every operation's exact rules.`

**Lines 27–30 → 28–31** (renumbered only; the text is unchanged)
- `6. **SyncSpec.md**` → `7.`, `7. **CastleRules.md**` → `8.`, `8. **MCPSpec.md**` → `9.`, `9. **AppSpecRecord.md**` → `10.`

**Line 52 → 53** (the reading path: §9 is now the short version, so it is read rather than skimmed)
- Before: `- **The product**: CoreDescription → OverallModel → skim AppSpec §9.`
- After: `- **The product**: CoreDescription → OverallModel → AppSpec §9, every operation in one line.`
- An alternative if she would rather keep "skim": `- **The product**: CoreDescription → OverallModel → skim AppSpec §9 (OperationContracts.md has each operation in full).`

Seen while reading, NOT changed (outside the member; hers to call): the dialect entry for the ladder says "Up to three rounds", while her standing rule since 2026-11-19 is up to five.

#### The headless core suite (end of batch)

**Run 1** (`swift test` from the worktree root, head `6947c3f4d`): the MCP target passed — `Test run with 768 tests in 143 suites passed after 70.443 seconds`. The core target recorded ONE issue and then hung: `PurgeSweepTeardownTests.aLockLandingMidSweepClosesOnlyAfterTheHeldReadEnds()` — `Expectation failed: parked` ("the sweep's collectRoots read is parked mid-step on the pool's reader") at `PurgeSweepTeardownTests.swift:227`, about 270 s into the parallel run. The mechanism, read from the test: `hold.awaitEntered(seconds: 10)` timed out under the full suite's load, the `#require` threw, the armed hold was never released, and the test's `defer { world.cleanUp() }` closes a store whose close waits for in-flight reads — so a sweep that parked after the deadline blocks the teardown forever. The log stopped at 0% CPU for four minutes; I stopped my own `swift test` processes. Nothing in this batch touches the purge sweep, the store binding or the reader pool (the deleted functions had no callers; the other changes are a label string, Settings copy and the README). **Alone:** `swift test --filter PurgeSweepTeardownTests` → `Test run with 2 tests in 1 suite passed after 1.205 seconds` (the failing test in 0.605 s). The hang-on-failure shape is worth a ticket (a missed park leaves the teardown waiting forever instead of failing); reported, not fixed — outside this batch.

**Run 2** (same head plus this record): exit 0 — core `✔ Test run with 4401 tests in 611 suites passed after 375.996 seconds with 5 known issues`, MCP `✔ Test run with 768 tests in 143 suites passed after 72.006 seconds`, no `✘` line. The 5 known issues are the Protection pair suites' standing `withKnownIssue` blocks (`PairInvariantPinsTests.theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` ×4, `PairCatchUpTests.theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` ×1); the skipped suites are the gated measurement probes. Count deltas from this batch: none in the core target (the four moved pins and the emptied allow-list change strings, not test counts); the Mac target's `theCadenceSettingsHelpNamesTheInsuranceOccasions` gains five expectations in one existing test.

#### The phone (the gate's VariorumMobile question)

No leg needed by grep: the deleted symbols have no reference anywhere under `App/` (the VX-1159 transcript covers `App/Variorum/VariorumMobile*`), the old label string has none outside `Sources/VariorumCore` and `Tests/VariorumCoreTests`, and `SavepointCadenceCopy` is Mac-only (`App/Variorum/Variorum/Features/Settings/`). The phone's own copy already says "Archive Take" (`MobileTakesBrowser.archiveTitle`).

#### Deviations and findings (for the orchestrator)

1. **VX-1142 names eight occasions, not seven.** `editTakesAtomically` (Delete in Every Take / Replace in Every Take) insures dirty takes and is missing from AppSpec §9's and OverallModel §3's lists — a canon question, not touched here. The draft says "or in every take at once" for it; the header names it.
2. **VX-1142's header was already true** (VX-1141 `36863b8bd`); this run only added the eighth road and the brackets' reach and reflowed it.
3. **VX-1142's Mac pin was extended** (five new `contains`), not run by me — the gate's.
4. **VX-1160 also emptied the label fence's allow-list** (`UndoLabelVocabularyTests`) — required, since the fence asserts every allow-listed label still exists; red-on-old verified.
5. **VX-1159 also dropped one doc pointer** to the deleted `smartMatchSQL` from `ruleMatchSQL`'s doc (a tombstone otherwise).
6. **A test-infrastructure finding, not fixed:** `PurgeSweepTeardownTests.aLockLandingMidSweepClosesOnlyAfterTheHeldReadEnds` can miss its 10 s park deadline under the full parallel suite, and a miss then hangs the test process (the armed hold is never released and the deferred cleanup's close waits for the parked read). Worth a ticket: release the hold on every exit path.
7. **Seen in the README, not changed:** the ladder entry's "Up to three rounds" (her standing rule is five).
