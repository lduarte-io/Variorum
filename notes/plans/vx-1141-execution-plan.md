# VX-1141 — The comment pass: execution plan and run record

**KICKOFF (for a fresh session).** This is the run record for VX-1141 (Umbrella, the comment pass). The work orders are the verified stale-comment ledgers in `notes/plans/vx-1141-comment-survey.md` (the five reports; every site carries file:line, the comment's claim and the code's reality). This run changes **no user-visible behavior**: comments corrected in place, dead code deleted, tests renamed, process docs amended. Branch `vx-1141-comment-pass`, worktree `~/dev/variorum-vx-1141`, one PR. Orchestrator: Fable (the survey session). `notes/SessionResiliencyProtocol.md` binds every session; implementers keep LIVE STATUS in this file, commit per piece, push after every commit.

**Her rulings (2026-12-01, this session, verbatim where quoted):**
- Sequencing: *"I want to just do the comment changes now"* — runs on quiet main; her VX-1085 deploy window is independent (marker 16 is merged-but-held; this run touches no schema, no RPC, no marker).
- Tier 2 is IN: *"yes, tier 2 in this run, you can use several opus agents if needed. I really want to simplify comments."*
- Parallelism: *"we can have multiple subagents working per round though since this is a more expansive project"* — several implementers may run in parallel on DISJOINT file sets, each on its own sub-branch off this branch; the orchestrator merges mechanically; one cold review per round over the combined diff.
- No riders, no behavior: *"it would be easier if this PR was NOT supposed to change any behavior at all and instead just change comments. that feels like the cleaner approach."* Interpretation on record: VX-1029 and VX-744 are comment-only, so their sites fold into Unit F's ledger (they close with this run); VX-1142 changes a user-facing string, so it is OUT — it stays on the board.
- Unit S review cast: *"we don't need to do both an opus + fable review side by side - and honestly, I'm open to doing just an Opus cold review on there. perhaps 2 opus cold reviewers is better than 1 fable reviewer."* — THIS RUN's Sync diff takes TWO independent Opus cold reviewers per round instead of the standing Fable review (a run-scoped bend of CLAUDE.md's Fable-reviews-Sync rule, her word above; the standing rule's fate stays with the dual-review comparison, undecided).
- The rotation-era dead code: *"yes, delete whole."*
- StringsWorkbook: *"fix the headers i suppose. or can we just delete this? it's outdated at this point, so maybe it's just better to delete it."* — DELETE (the two Package.swift targets + `Tools/StringsWorkbook/`); `notes/plans/strings-workbook-record.md` stays as history. If an implementer finds a live reference the survey missed, stop and fix headers instead, and say so.
- The skills: *"we will also change both of the skill rules to correct comments & reduce them only to what is necessary in the final pass before merging, to prevent reccurence of the issue."* — both `.claude/skills/run-phase/SKILL.md` and `.claude/skills/architect-phase/SKILL.md` gain a final pre-merge comment pass; the wording must count TEST ORACLE EXPLANATIONS as necessary.
- REVIEW_PROMPT keeps the belt line ("flag comments the diff falsifies") — her "yes, keep this."
- Tests: excluded from the bulk strip; the confirmed test fixes and defect-named-pin renames are in (her "agreed with your suggestions").
- TK2 index: her "yes" — greppable tags + the TEXTKIT2_NOTES §5 re-check list.
- Churn (VX-991): RULING PENDING — she asked for pros/cons before deciding reconciliation; the closeout carries whichever she rules. Nothing in Units S/F/H depends on it.

**The no-behavior invariant (binding on every batch):** the PR changes comments, deletes dead code (the rotation era; StringsWorkbook), renames tests, and amends docs/skills. Zero user-visible behavior, zero schema, zero wire change. Evidence of the kind: the whole suites green and UNCHANGED in behavior (test-count deltas only from deleted/renamed tests, each named in the record); for every dead-code deletion, a fresh grep proving zero remaining references BEFORE the delete (the survey's claim is the map, never the proof). Red-on-old pins are N/A — there is no bug-class behavior fix here.

**Comment-edit discipline (every unit):** correct IN PLACE (never append an amendment); each ledger site re-verified against the code and canon at edit time — a site the implementer cannot re-confirm is SKIPPED and flagged in LIVE STATUS, never "fixed" on the survey's word alone; the survey is a map, not an oracle. New wording follows the practice: present tense, what is true now and why it must stay so, at most one pointer. Her verbatim quotes, ladder/round/batch ids, dates, "used to read", tombstones and diff statistics come OUT wherever a site is touched.

---

## Unit S — Sync/ and Persistence/: corrections + the rotation-era deletion

One opus-implementer. **Read first, in full:** this file; the survey record's Report 2; `notes/SyncSpec.md` (mandatory — CLAUDE.md); `notes/SessionResiliencyProtocol.md`.

1. **Delete the rotation era, whole** (each symbol: grep-prove zero non-test references, delete it and its tests, suite green): `RotationInProgress`, `SyncEncryptionKeys.rotation`, `keyMaterial(forServerSeq:)`, `SyncRotationTransport` / `.reencrypt` and its Supabase implementation, the `rotationInProgress` / `rotationRowsRemain` refusal markers, `SyncError.outboxNotEmpty`, `tablesCarryingCiphertext` / `rowCarriesCiphertext`. Where a deleted piece leaves a comment naming it, the comment is corrected in the same commit.
2. **Fix Report 2's confirmed sites E1–E16** (Sync/ + Persistence/): the present-tense rotation docs, "the device identity rides the sync-key custody item" (the mechanism is the protection record's DeviceSection now), `earlierKeys` "empty everywhere" (it is live), the two `visibilityHorizonMillis` contradictions, the Journal-keeper predicate doc (the name leg was dropped — marker is `kind='book' AND profile='daily'`), the archive/archive "PROVISIONAL" (ratified — SyncSpec §7 carries it), the furniture-repair occasions doc, "today's road never wires this" (it is wired), the two stale guard-order notes, "rows are never physically deleted" (the purge deletes; the invariant holds because the purge clears the outbox in the same transaction — say THAT), `Triggers.swift`'s two-duties header (three duties — the third is derived-search-index capture, R-13o-4; and "Phase 12 GC" is the 13j purge), the `\.storeKeyCustody` "real device Keychain" doc (deleted at VX-329 U1).
3. **`Repairs.swift` determinism wording:** the seq-ranked repairs (I2 move/move; the two I10 arms) are NOT deterministic across devices — per-device `sync_row_seq` knowledge can rank differently; cite VX-969. Never the word "deterministic" on those three arms.
4. **Trim the `lockstepVersion` doc** (SyncSchema.swift:53–179) to the current marker, the one rule (a marker moves when an old client's whole-row CAS could null a new column), and one pointer: SyncSpec §12. The version history lives there, nowhere else.
5. **"today's road" disambiguated everywhere in Sync/** — the retired pre-VX-329 meaning is deleted with its sentences; the current-path meaning is reworded to name the path.

Out of scope for S: Models/, Queries/ (E17–E19 are Unit F's), SyncSpec's own stale lines (closeout canon work).

## Unit F — the fix pass (everything else confirmed stale)

Up to three opus-implementers IN PARALLEL on disjoint slices, each on a sub-branch (`vx-1141-f1` …), each reading this file + its report(s) + SessionResiliencyProtocol first:
- **F1 — core:** Report 1's sites 1–19 (Operations/, Domain/) + Report 2's E17–E19 (Models/, Queries/) + the two detached doc comments + the six "AppSpec §14" pointers (point at AppSpecRecord §14 / the delta archive by file path).
- **F2 — the Mac app:** Report 3's sites 1–17 and Report 4's sites 1–16 + the three softer drifts (Capability/CapabilityRegistry/StarsModel). The PROVISIONAL labels: re-check each QUESTIONS number and update the status word or drop the label. F2 reads `notes/MCPSpec.md` in full before touching the MCP feature files' comments (comment-only, but the door's files are the door's).
- **F3 — Shared/Mobile/Tests/Tools:** Report 5's sites 1–10 + the defect-named-pin renames (e.g. `SyncReconciliationProbeTests`' `p8AHeldPushAcrossThePurgeWindowJamsThePullForever` renamed to what it now proves, its "DESIRED CONTRACT" doc rewritten; same-commit rule) + the StringsWorkbook deletion (Package.swift targets + the folder) + VX-1029's sites (the bookshelf query doc; the five insured-restore "provisional" comments) + VX-744's sites (the two test suites' stale 1240-pt docs).

A cross-platform or absence claim ("the phone has no…") is either corrected AND anchored to a pin, or deleted.

## Unit H — the history strip (Tier 2)

Up to three opus-implementers IN PARALLEL on disjoint file groups, sub-branches as above. **Scope: these files only** — `EditorViewModel`, `EditorTextView`, `EditorSurfaceController`, `JumpPrimitive`, `LongBlockLayout`, `TakesArticleScroll`, `SidebarLayout`, `BookView`, `BookViewModel`, `Capability.swift`, `CapabilityRegistry.swift`, `MCPPaneCopy`, `TutorialSeeder`, `VariorumApp`, `RootView`, `AppSession`, `StatusCenter`, `EditorEditRouting`, `TypedReturn`, `CaptureMicrosyntax`, `MobileEditorViewModel`, `MobileKeyboardBar`, `MobileQuickNote`, `MobileSettingsView`, `AuthSession`, `NoteWindowView` (the diagnosis log), `ReadingsViewModel`, `QuietReceiptLine`, `TimelineView`, `LibraryCatalogModel`, `BookOutlineHeights`.
- Collapse every "used to read / first cut / corrected at round N" passage into the corrected present-tense sentence + at most one pointer; delete tombstones for removed code, comments about comments, diff statistics, rewording changelogs on copy constants (keep a one-line "must say / must never imply" where one exists), her verbatim quotes (all verified to live in plan files).
- Rewrite file headers as present purpose: what the file is, its pieces, its invariants, one pointer — ten lines or fewer.
- **NEVER touch the A layer:** measured TK2/AppKit mechanism docs, invariant and cost arguments, cross-file coupling warnings naming pin tests, refusal/guard-order contracts. When in doubt a line STAYS. A D-passage that carries an exception canon dropped (e.g. newBlock churns) is NOT deleted until the exception is confirmed present in canon or flagged to the orchestrator for the closeout's canon work.
- **TK2 tagging (the editor files):** each measured version-keyed fact gains a greppable `TK(macOS <version>; pin: <test>)` tag; the implementer appends the index list to `notes/TEXTKIT2_NOTES.md` §5 so each point release has a re-check checklist.

## The ladder

Per unit: implementer self-assessment → cold review → fixes → re-review per CLAUDE.md, cap five rounds.
- **Unit S:** TWO fresh opus-reviewers per round, independent, `notes/REVIEW_PROMPT.md` verbatim with the target "the VX-1141 Unit S diff (Sync/, Persistence/, the deletions)". The orchestrator merges/arbitrates their findings against the spec (same-model arbitration).
- **Units F and H:** one fresh opus-reviewer per round over the unit's combined diff. Review foci (plan-time, no implementation context): (1) any edit that changed BEHAVIOR rather than comments; (2) any deleted comment that was load-bearing (an A-class mechanism, a pin-naming coupling); (3) any "corrected" sentence that is still wrong against the code; (4) the renamed tests still pin what they pinned.

## Closeout (the orchestrator's, in order)

1. Canon reconciliation, two-file shape: AppSpec §9 `shelveInDailyJournalBook` mint shape (profile `'daily'`, `entry_date` desc, starred); §12 + SurfaceContracts "nine searchable panes" → eleven; SyncSpec §3's "EIGHTEEN text-bearing columns" reworded so no current count is claimed (the registry is authoritative; 18 was 14b's set); SyncSpec §7's 13i-e line ("both delete ops refuse the daily Journal" — superseded by VX-436) and its "deterministic on every device" on the three seq-ranked arms (cite VX-969); AppSpec §9 DuplicateDay (journal-profile notes included since VX-826); the dangling "touch-list" citation. The confirmation-consistency principle promoted into SurfaceContracts (drift corrected: Delete Now, Empty Trash, deleteEmptyBlocks, deleteCommentForever), wording hers to strike at the PR. CHURN (VX-991): as she rules.
2. The practice lands: the comment rule into CLAUDE.md (short — the two-file rule applied to code); the final pre-merge comment pass into both SKILL.md files (with the test-oracle carve-out); the one belt line into REVIEW_PROMPT's standing context; thin pointer cards (≤10 lines, pointers only, no content) in `Sources/VariorumCore/Sync/`, `Protection/`, the editor seam folder, `Features/MCP/`, `Server/` — each naming the spec to read in full and the review rule. Canon-size runs; its line goes in the handoff (the comment rule must fit the headroom — if it cannot, it goes in the handoff as a crossing for her triage, never by removing canon).
3. AppSpecRecord dated entry; the master plan's in-flight row retired + closeout paragraph; VX-1029, VX-744, VX-991 (per her rule), VX-1141 closed; tickets the run files triaged; the handoff `notes/handoffs/vx-1141-handoff.md`; PR merged by her (the session's classifier denies `gh pr merge`); push.

## LIVE STATUS

| Piece | State |
|---|---|
| Plan + in-flight row | DONE (this commit) |
| Unit S | IN-PROGRESS — see "Unit S — LIVE STATUS" below |
| Unit F (F1 · F2 · F3) | NOT-STARTED |
| Unit H | NOT-STARTED |
| Ladders | NOT-STARTED |
| Closeout | NOT-STARTED — churn ruling PENDING (VX-991) |

### Unit S — LIVE STATUS (the implementer's; kept current per commit)

**The deletion gate, run at kickoff (grep over `Sources/` + `App/`, non-test references outside the symbol's own definition):**
- PASS (deletable): `SyncError.outboxNotEmpty` (definition + its description arm only) · `SyncRotationTransport.reencrypt` + `SyncReencryptOutcome` + the Supabase implementation and its DTOs (definitions/conformances only) · `SyncSchema.tablesCarryingCiphertext` / `rowCarriesCiphertext` (definitions only).
- FAIL — STOPPED, not deleted, reported: `RotationInProgress` (constructed by `Crypto/VaultEnrollment.swift`'s `DeviceKeyMaterial.rotation` / `.syncKeys`) · `SyncEncryptionKeys.rotation` (passed by `App/Variorum/Shared/Protection/NewRoadSyncKeyProvider.swift:55`, `rotation: nil`, and by `DeviceKeyMaterial.syncKeys`) · `keyMaterial(forServerSeq:)` (called on every pulled row by `SyncPayloadCrypto.decryptFromWire(_: SyncPulledRow)`; dead only because the field above is nil in production) · `SyncServerRefusalMarker.rotationInProgress` / `.rotationRowsRemain` (classified by `Crypto/KeyVaultClient.swift:389-390`). Every one of these reaches custody-class code outside Unit S's directories (`Crypto/`, an App protection file the headless build cannot compile); their deletion belongs to a Crypto/+App rotation sweep under the custody review rule. Their docs are corrected here to the present truth instead.
- KEPT by record: `visibilityHorizonMillis()` (the protocol's other member) — VX-329's record keeps it "on the transport protocol as the served A5 value's one client-visible authority" (`notes/plans/vx-329-release-switch.md:1895`); with `reencrypt` gone the protocol is renamed for what it carries (a pure rename, its own commit, flagged for the reviewers).

| Piece | State |
|---|---|
| S0 baseline test listing (`swift test list`, pre-change) | DONE — VariorumCoreTests 4403 · VariorumMCPTests 768 · StringsWorkbookTests 32 (listed, not run) |
| S1 delete `SyncError.outboxNotEmpty` + E6 | DONE (this commit) — the case and its description arm gone (grep: zero references in Sources/App/Tests); `pullStalled`, `pullToHead`, `outboxCount` docs say what is true now. Found by the way: `pullToHead` has no production caller (tests only) — not on the list, kept, flagged for the Crypto/+App sweep's owner. Verified: AccountBindingGate/SyncSchema/SyncScheduler/SyncOfflinePresentation 31/31 green |
| S2a delete `reencrypt` + DTOs + tests; E4 | DONE (this commit) — gone: the protocol requirement, `SyncReencryptOutcome`, `SupabaseTransport.reencrypt` + `ReencryptItem`/`ReencryptRequest`/`ReencryptResult`, the fake's twins, `RotationDrill`'s walk (`pullBelow`/`send`/`reencryptCorpus`/`complete`/`completedKeys`). Tests DELETED (2): `MultiTenantSyncTests.theTenthArmSyncReencryptUnderAnOldProofRefusesAtTheGate`, `KeyProofGateTests.reencryptionIsVersionNeutralAndADeviceWithOfflineEditsConvergesWithZeroConflicts`. Tests TRIMMED (count unchanged): the no-proof sweep's re-encrypt arm; the body-only proof test's sixth call; `aKeyProofRefusalClassifiesTyped`'s DTO decode block; arm 9's two name sets. The historical SQL-text pins on `sync_reencrypt` (AuthRLSDDL, VX307Vault) stay — they pin artifacts still in the repo. Verified: KeyProofGate/MultiTenantSync/SupabaseTransport/AuthRLSDDL/SyncEncryption/EarlierRowKeysOpen 143/143 green |
| S2b rename `SyncRotationTransport` for the horizon read it now carries | DONE (this commit) — `SyncRotationTransport` → `SyncVisibilityHorizonTransport` (a pure rename, zero App references; the protocol carries only `visibilityHorizonMillis()`, KEPT by VX-329's record); the fake's `setServedVisibilityHorizonMillis` deleted (zero callers — the walk's derivation pin was its one user), its served value a `let`. FOR THE REVIEWERS: the rename is a judgment call (the brief names `SyncRotationTransport` for deletion; VX-329 keeps the read on a transport protocol) — revertible as one commit. Verified: KeyProofGate/MultiTenantSync/SupabaseTransport/SyncEngine/PurgeConvergence 70/70 green |
| S3 delete `tablesCarryingCiphertext` / `rowCarriesCiphertext` (+ test-side twin); E5 | DONE (this commit) — both helpers gone from `SyncSchema` (zero production references); `AuthRLSDDLTests`' era registry filters `SyncSchema.tables` inline (identical set), and its client-predicate block — which pinned the deleted helper — is dropped (the test stays; count unchanged); the fake's completion-guard twin keeps its predicate as a private test helper (the STOPPED rotation pins still reach it), its uncalled `ciphertextRowsBelow` deleted. E5: the two STOPPED markers' docs now say the pre-17 refusal, never raised by the deployed body (artifact 17: "GONE: every rotation arm … `VARIORUM_ROTATION_*`"), still classified by `KeyVaultClient`. Verified: AuthRLSDDL/KeyProofGate/SyncSchema/VX307VaultArtifact/KeyVaultClient 135/135 green |
| S4 SyncEncryption.swift E1–E3 (the STOPPED cluster's docs told true) | NOT-STARTED |
| S5 Repairs.swift E8–E11 (seq-ranked arms: VX-969, never "deterministic") | NOT-STARTED |
| S6 SyncEngine / PurgeJanitor E12–E14 | NOT-STARTED |
| S7 SyncSchema `lockstepVersion` doc trim (E7) | NOT-STARTED |
| S8 Persistence E15–E16 | NOT-STARTED |
| S9 "today's road" sweep across Sync/ | NOT-STARTED |
| S10 whole core suite + record close | NOT-STARTED |
