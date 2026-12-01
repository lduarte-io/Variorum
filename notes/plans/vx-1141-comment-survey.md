# VX-1141 — The comment pass: the survey record, the synthesis and the proposed practice

**What this is.** The read-only survey behind the comment-pass umbrella (VX-1141), run 2026-12-01 at the author's ask. Five Opus agents, one per slice, each with the auto-loaded canon, each hunting for *confirmed* stale-or-wrong comments (every finding verified against the code before reporting), pointer rot, noise, and canon duplication. No file was edited. The orchestrator spot-verified four headline findings by hand (all four held) before minting the tickets.

**Her ask (verbatim, the kickoff):** *"if it's time / if you think it's important for us to do a 'comment pass' through the code and fix it for cleanness and correctness. I'm not sure which of the comments are valuable, if they're outdated, if we should pursue different practices there, etc. I know it does contribute to the overall token budget when sessions read a lot of comments and I'm sure that sometimes they're valuable and sometimes they're not. what would you recommend? you can use 5 opus agents to look through the codebase if it's helpful. normal /architect-phase discipline - you can make a ticket for this work."*

**The slices:** (1) `Sources/VariorumCore/Operations` + `Domain` · (2) `Sync` + `Protection` + `Persistence` + `Queries` + `Models` · (3) the Mac app's editor seam and heavy surfaces (Editor, ReadTier, ReadMode, Takes, BookView, Library, TOC, Timeline, History, Core/Views) · (4) the rest of the Mac app (chrome, sheets, Settings, MCP and Protection faces, Registry, Workspace, root) · (5) `Shared` + `VariorumMobile` + `Tests` (sampled) + `Tools`.

**Method caveat.** The five agents shared one scratchpad and two of them used generic file names (`files.txt`, `syms.txt`); agent 4's counts were contaminated mid-run and redone in its own subdirectory. Every *confirmed-stale* finding is file-verified and unaffected; treat the broad *percentage* estimates as ±5 points. Lesson for future fan-outs: give each agent its own scratch subdirectory.

---

## THE SYNTHESIS

### The headline numbers

- The repo carries ~174k full-line comment lines (~38–41% of lines in every area; **~53% of bytes** in `Shared/` and `VariorumMobile/`, because comment lines run long). Most are `///` doc comments.
- **The discipline that works:** zero TODO/FIXME/HACK and zero commented-out code across ~470k Swift lines — deferral genuinely lives in tickets, PROVISIONAL marks and QUESTIONS. Explicit `notes/` file paths in comments resolve at **100%** (204/204 distinct across the five slices); ruling ids resolve at 100% by grep; backticked symbols at ~95–100%.
- **The rot:** about **80 confirmed stale-or-wrong comment sites** (~0.5–1% of comment lines — but every one was individually verified, and they concentrate where trust is highest). By slice: Sync + substrate 20 · Operations/Domain 19 · the editor slice 17 · the chrome slice 16 (+3 softer) · Shared/Mobile/Tests/Tools ~10.
- **Class split (convergent across all five agents):** A contract/why ~40–50% (keep — this is what makes the code reviewable) · D history-in-code ~22–45% (ladder rounds, her verbatim quotes, "used to read" paragraphs, changelog headers, tombstones — the strip target; sampling verified these already live in the plan/fix files, so removal loses nothing) · C narration ~5–8% · B pure pointers small.

### The diagnosis — one mechanism, two laws

**The staleness mechanism is append-only commenting.** Corrections are added *under* superseded sentences instead of rewriting them; headers are changelogs of the file's eras; amendment stacks contradict themselves inside one block (`VariorumApp.swift:296-302`, `TakesStructureController` doc vs inline, `TrayPanel`'s header vs its body). The self-correction habit even goes stale itself: `AppSession`'s `undoStack` doc is a paragraph about correcting earlier wrong claims — and is wrong again.

**What rots:** prose claims nothing checks — counts and inventories ("three doors", "nine panes", caller lists), absence claims ("the phone has no redo"), other-platform claims, status words (six of six checked PROVISIONAL labels tied to QUESTIONS numbers pointed at long-ANSWERED questions), future tense ("until Phase 13j", "a later batch's"), temporal deictics ("today's road", which now means two different things in `Sync/`).

**What doesn't rot:** pointers (paths, ruling ids, symbols) and **measured TextKit 2 / AppKit facts** — the editor agent found *zero* confirmed errors in the measured-mechanism class, the most safety-critical comments in the repo.

### The dangerous cluster: `Sync/`

14 of the 20 substrate findings are in `Sync/`, and they are not cosmetic:

- **The retired rotation era is documented in present tense over dead code.** The only live key provider passes `rotation: nil` (verified); server artifact 17 dropped the rotation arms — yet `SyncEncryption`, `SyncTransport`, `SupabaseTransport` and `SyncSchema` document the rotation as live, including a "SEQ RULE" and a completion guard. Dead client code with live-looking docs: `RotationInProgress`, `SyncEncryptionKeys.rotation`, `keyMaterial(forServerSeq:)`, `SyncRotationTransport.reencrypt` (+ the Supabase impl), the two rotation refusal markers, `SyncError.outboxNotEmpty`, `tablesCarryingCiphertext`/`rowCarriesCiphertext`. Someone could wire `reencrypt` into a missing RPC or reason from the seq rule.
- **"Deterministic on every device" masks a Confirmed gap.** `Repairs.swift` claims global-seq determinism; seq has been per-tenant since marker 9 and VX-969 (Todo, Confirmed Debt) records the determinism gap. The comment copies SyncSpec §7, which makes the same stale claim — duplication doubled the error.
- **False reasons for true invariants.** "An outbox entry with no row cannot arise (rows are never physically deleted)" — the purge deletes rows physically; the invariant survives only because the purge clears the outbox in the same transaction. `Triggers.swift` still says triggers own *two* duties; canon says three.

### The recommendation

**Yes — it is time, and the frame is correctness, not tidying.** Comments here are *trusted*: they cite rulings, so a fresh implementer believes "the phone calls divideDuplicating" or "a forward parent is impossible". About 80 of those trusted sentences are now false, and the worst sit in `Sync/`. The proposed shape, for her approval:

- **Unit S — the `Sync/` sweep (holds the Sync slot; Fable cold review; an implementer builds it).** Correct the 14 `Sync/` + 3 `Persistence/` sites; delete the rotation-era dead code listed above (suites stay green — deletions of never-called code, each confirmed call-less first); re-word `Repairs`' determinism claims to cite VX-969; trim `SyncSchema`'s 125-line `lockstepVersion` changelog to one line + a SyncSpec §12 pointer.
- **Unit F — the fix pass (the rest of the repo).** The remaining ~60 confirmed sites: one-sentence, in-place corrections, each re-verified against the code at edit time; the two detached doc comments and the orphaned one; every PROVISIONAL label re-checked against QUESTIONS. Riders: VX-1029, VX-744, VX-1142 (the user-facing savepoint copy). VM-224 is the mobile sibling.
- **Tier 2 — the history strip (her option; can be the same run's third unit or its own later run).** Strip D-class from the heaviest-read files — `EditorViewModel`, `EditorTextView`, `EditorSurfaceController`, `BookView`, `Capability.swift`, `TakesArticleScroll`, `AppSession`, `StatusCenter`, `MobileEditorViewModel`, `SidebarLayout`, `MCPPaneCopy` — collapsing every "used to read" passage into the corrected sentence plus one pointer, and rewriting headers as present purpose in ≤10 lines. Yield: ~25–35% of those files' comment bytes (~13–18% of their total read cost) with no information loss (the quotes and narratives all live in plan files — sampled and verified). One guard: a D-passage sometimes carries an exception canon dropped (newBlock churns; reorder doesn't touch); each such exception is confirmed in canon, or promoted into it, before its narrative goes.
- **Explicitly not proposed:** a blanket whole-repo rewrite (it risks the A layer, which is what makes the editor seam and the repairs reviewable); any general pass over `Tests/` (test comments are the oracles' explanations — ~65% A-class; targeted fixes only); touching the measured TK2 comments beyond indexing them.

### The proposed practice (hers to ratify — the process-canon edits are author-only)

The comment rule — the two-file rule applied to code:

1. **A comment states what is true NOW and why it must stay so, plus at most one pointer** (a ruling id and/or a `notes/` path). Her verbatim words, dates, ladder/round/batch ids, "used to read", tombstones for deleted code, diff statistics and deploy logistics live in the record and fix files, never in code. Git holds the old text.
2. **Correct in place; never append.** A ruling that falsifies a sentence rewrites that sentence. No amendment paragraphs under superseded ones; no comments about earlier comments.
3. **Ban the rot-prone forms:** future tense about plans; counts/inventories of other code unless a pin derives them; other-platform absence claims (name the pin that holds the fact instead); status words in code (cite the QUESTIONS number — status lives in QUESTIONS); line-number pointers (name the symbol); "today's/the old road" deictics.
4. **One home per rule.** Canon or the pure rule's doc states it; every other site points. Never restate AppSpec/SyncSpec/SurfaceContracts text — restated copies demonstrably rot in lockstep or drift apart.
5. **Retiring a mechanism includes a comment sweep.** At the retirement's closeout, grep the retired vocabulary repo-wide (VX-378/VX-329 swept `Protection/` and missed `Sync/` — that one miss produced the worst cluster this survey found).
6. **Review and closeout hooks (one line each, at her word):** REVIEW_PROMPT gains "flag comments the diff falsifies"; the closeout ritual gains the comment twin of rulings-reconciled — grep the touched surfaces' comments for claims the effort invalidated.
7. **TK2 measurements get indexed.** Each version-keyed measured fact in the editor seam gets a greppable tag (e.g. `TK(macOS 27.0.1; pin: …)`) and a row in TEXTKIT2_NOTES §5, so every macOS point release has a re-check list. Today several 26.5.2-era measurements live only in code and nothing schedules their re-check.
8. **Tests:** when a defect-shaped test becomes the fix's red-on-old pin, rename it and rewrite its doc in the same commit.

### Canon the survey found stale (the two-file work rides the run's closeout; the genuine calls go to QUESTIONS)

1. AppSpec §9, `shelveInDailyJournalBook`: "creates and stars one (curated, `profile: 'journal'`, `entry_date` ascending)" — the code mints `profile: 'daily'`, `sort_dir: desc` (her "journals read newest first" ruling, commit c42294028). The comment on the op is stale the same way — the two copies went stale *together*.
2. AppSpec §9's convention "Structural operations stamp `last_touched_at` but never churn" — plain `divide` demonstrably churns (`registerTextChange` with a delta; `StructuralDivideTests.divideFeedsChurn` pins it), `newBlock` churns, while `reorder`/`moveBlock`/`reorderTake` don't touch. **Which is intended is a her-call** — the convention line or the code.
3. A comment cites "AppSpec §9's touch-list (divide-W, merge, poolDragCopy)" — no such list exists in AppSpec any more.
4. AppSpec §12 + SurfaceContracts: "nine searchable panes" — `SettingsPane` has eleven cases.
5. SyncSpec §3: "EIGHTEEN text-bearing columns" — the registry classifies 23 encrypted.
6. SyncSpec §7 (13i-e): "both delete ops refuse the daily Journal" — superseded by VX-436 (her delete lands).
7. SyncSpec §7's "deterministic on every device" for the seq-ranked repairs — contradicted by VX-969.
8. `Domain/DuplicateDay` includes journal-profile notes since VX-826; AppSpec §9 still says "non-journal".
9. **A cross-cutting product rule lives only in a code comment:** the confirmation-consistency principle ("RECOVERABILITY × SCALE, not destructiveness", `CapabilityRegistry.swift:1089-1114`) appears in no live canon file and has drifted (Delete Now and Empty Trash are no longer the only unrecoverable acts). Candidate for promotion into AppSpec §12 or SurfaceContracts.

### For her eyes (found by the way, not comment work)

- **`Tools/StringsWorkbook` sits on `main` while ten of its headers and its own record say "BRANCH-ONLY … never merges"** (added by 8f22d6f4a, 2026-10-05). Either the header is false or the branch merged against its own rule — which rule gave way is hers to say.
- **The gated probe suites** (~2.9k lines across 9 files, env-gated, assert nothing) belong to closed tickets (VX-647/653/654/670/1110). Keeping measurement instruments is a retention call, not rot.
- **Her verbatim quotes in code** (~1,200 comment lines in the editor slice alone): `notes/` is public too, so they add no new exposure — the issue is duplication only; Tier 2 removes most.
- `SyncReconciliationProbeTests` still carries a defect-era name and a "DESIRED CONTRACT" doc for a heal that shipped — the test now proves the opposite of its name.

### The token-budget answer

Tier 1 buys almost no tokens — it buys **correctness** (a wrong trusted comment costs a whole investigation, or a convergence bug). Tier 2 buys real tokens where they are spent: the heaviest files are ~50–65% comment, and sessions re-read them constantly; stripping D-class cuts their read cost ~13–18% with nothing lost. The practice stops the accrual. None of this touches canon size — the loaded set is untouched, and no canon is ever removed to fit a change (CLAUDE.md, canon hygiene).

---

## THE FIVE REPORTS, VERBATIM

The night's working record. The confirmed-stale ledgers below are the run's work orders; every item was verified by its finder against the code, and the orchestrator re-verified four by hand (the savepoint copy, the live provider's `rotation: nil`, the divideDuplicating "ruled DEFAULT" doc, RootView's sidebar header).

### Report 1 — Operations/ and Domain/

# Comment survey: `Operations/` and `Domain/` (read-only)

**Paths.** `O/` = Sources/VariorumCore/Operations/ · `D/` = Sources/VariorumCore/Domain/

## Slice and sample

- **Size.** `Operations` has 74 files, 25,322 lines and 9,670 `//` lines (38%). `Domain` has 76 files, 15,763 lines and 6,395 `//` lines (41%).
- **Doc comments.** Across the slice there are 12,525 `///` lines. In the sampled files, 4,576 of the 5,906 comment lines are doc comments.
- **Read in full (23 files).**
  - Largest: `O/Operations+Structural` (1372), `+Reading` (1232), `+MCPWrites` (1148), `+Versions` (1034), `+Container` (931), `+Variant` (874) and `D/SearchComposer` (1410).
  - Densest: `O/OperationError` (65%), `+NoteVersions` (61%), `UndoStack` (50%), `+ReadingConversion` (50%), and in `D/`: `KeepOnTopDivide` (61%), `DisplayTitle` (67%), `BookNaming` (78%), `DuplicateDay` (73%).
  - Mid-size spread: `O/+Deletion`, `+Lanes`, `+SpanToTake`, `+Comments`, `+Block`, `+Locks`, and in `D/`: `IntakeDecision`, `MergeJoin`, `BoundarySnapping`.
- **Read in part (2 files).** `D/Tour` (about 470 of 1,387 lines, plus targeted checks) and `O/+Intake` (300 of 587).
- **Spot-reads for verification.** `+Placement`, `+Pool`, `+Purge`, `+UndoInverses`, `JournalDay`, `Migrations`.
- **Sample totals** (26 files): 14,275 lines, of which 5,906 are comment lines (41%).

Marker counts across the whole slice:

| Marker | Occurrences |
|---|---|
| `VX-` ticket ids | 938 |
| `13x` phase tags | 636 |
| `R-…` ruling ids | 368 |
| "PROVISIONAL" | 200 |
| "ladder" | 154 |
| "her words / her ruling / verbatim" | 136 |
| "batch N" | 110 |
| "round N" | 99 |
| "retired / superseded / used to / until" | 85 |
| "byte-for-byte / byte-identical" | 69 |
| `VX-357` (the null-character rule) | 60 |
| "extracted byte-for-byte … runs the SAME body" boilerplate | 43 |
| **TODO / FIXME / XXX / HACK** | **0** |
| Commented-out code | **0** |

## Class distribution (judgment estimate over the files read)

| Class | Share of comment lines | Notes |
|---|---|---|
| A — contract | about 45% | Refusal sets, guard order, exact-row undo, I10, P1 query-planner hints, the seam-ownership rule (ruling A11) |
| B — pure pointer lines | about 3% | Pointers are mostly inline: about 18% of comment lines carry an id or pointer token |
| C — narration | about 8% | "B then C stand exactly where A stood", repeated VX-357 lines, "byte-identical behaviour: the whole body moved" |
| D — history in code | about 28% | Her quotes, ladder findings, "used to", eulogies for deleted functions, run/batch provenance on every enum case |
| E — stale or wrong | about 1% of lines (about 20 sites) | High consequence |
| F — commented-out code and TODO | 0% | No TODOs to check against `TICKETS.md` |
| G — file headers | about 6% | Up to 41 lines (`KeepOnTopDivide`), typically phase and memo history |
| MARK lines | about 1% | 78 lines |

**Fractions, files read:**
- (a) Load-bearing for a fresh implementer: about 35–40%.
- (b) Replaceable by one short pointer: about 30% (rulings narrated in full, near-copies of AppSpec §9).
- (c) Droppable outright: about 25–30% (narration, provenance, eulogies, ordinals, repeated boilerplate).

## Stale or wrong comments I confirmed

Each was checked against the code, and against canon where noted.

1. **`O/Operations+Structural.swift:485, 497–509`**
   - Comment: divideDuplicating is "the ruled DEFAULT for dividing a fanned block … The phone's fanned divide door calls this; the Mac's door keeps opening the W ceremony until Phase 13j … DORMANT for the Mac".
   - Reality: `D/KeepOnTopDivide.swift:10` says U-2 "SUPERSEDES the 13j J4 duplicate default (Q-M2) on BOTH platforms". The phone calls `KeepOnTopDivide` (`MobileStructural.swift`). The only callers of `divideDuplicating(` are Mac code (`EditorSurfaceController.swift:3312`, labelled "U-5's third preset", and `TakesViewModel.swift:3747`). AppSpec §9 says the default is keep-on-top. All three claims are false.
2. **`O/Operations+Structural.swift:1291–1294`** (`mintFanBlock`)
   - Comment: "A parent at a LATER index is impossible through today's ops … but reachable the day reorder-takes makes `fan_position` mutable."
   - Reality: `reorderTake` ships (`O/Operations+Variant.swift:605`, writes `fanPosition`). `O/Operations+Pool.swift:66` and `O/Operations+Variant.swift:707` say "E4's reorder-takes falsifies that premise".
3. **`O/Operations+Structural.swift:11–14` and `D/BoundarySnapping.swift:57–61`**
   - Comment: seam whitespace is trimmed; "separators are re-created by the rendering join, never stored".
   - Reality: `seamTrimmedHalves` (`D/BoundarySnapping.swift:259–267`) stores k−1 newlines on the first half (ruling A11). The same files document A11 further down, so each file's header contradicts its own body.
4. **`O/Operations+Container.swift:394–397`** (`insertDailyJournalBook`)
   - Comment: "Same reading (curated, `profile: "journal"`, sorted by `entry_date` ascending) … same shelf pin."
   - Code (lines 411–416): `profile: Queries.dailyJournalBookProfile` (= "daily") and `sortDir: .desc`. Her 2026-10-01 "journals read newest first" ruling is commit c42294028. The pin has been retired into the star.
   - **AppSpec §9 carries the identical stale phrase** ("creates and stars one (curated, `profile: 'journal'`, `entry_date` ascending)"). The two copies went stale together, which is the double-maintenance failure in action.
5. **`O/Operations+Container.swift:219–222` (and :267)**
   - Comment: "Callers: the phone's capture door (`EntryListViewModel.open(on:)`) and ⌘J"; line 267 then says "all four doors".
   - Reality: `EntryListViewModel` exists in no Swift file outside this comment and one test comment. The real callers are `BookStructureModel.swift:1266`, `MobileStarterJournal.swift:301`, `MobileTodayDoor.swift:52` and `newJournalEntry` (Container:171).
6. **`O/Operations+Variant.swift:265`**
   - Comment: "Idle *detection* (the 24h clock) is the caller's job."
   - Reality: `idle_commit_hours` seeds at 2, and a migration moves 24 to 2 (`Persistence/Migrations.swift:410–422, 1644`).
7. **`O/Operations+Variant.swift:274–276`**
   - Comment: "the insurance occasions (`lockPost`, `lockVariant`, structural-undo divergence) share `autoCommitDirtyVariants`".
   - Reality: only `sealPost` (`O/Operations+Locks.swift:67`) and `mintNoteVersion` call it. `lockVariant` uses `isDirty`+`insertCommit` (Locks:104). Structural undo uses `insertCommit` directly (`O/Operations+UndoInverses.swift:335, 504`).
8. **Quiet-occasion ordinals contradict each other.**
   - `O/Operations+Variant.swift:379` calls `insureTakes` "THE SEVENTH"; line 406 then says "Same body as the five before it".
   - `O/Operations+NoteVersions.swift:82` says "Not a seventh quiet occasion".
   - `O/Operations+MCPEdits.swift:63` says "EIGHTH".
   - `O/Operations+SpanToTake.swift:28` says "the five quiet occasions before this one".
9. **`O/Operations+Reading.swift:1034–1036`**
   - Comment: "WHAT COUNTS AS 'LIVE' — `deleted_at IS NULL`, and nothing narrower."
   - Code (line 1108): `deleted_at IS NULL AND archived_at IS NULL AND <wing scope>`. The later paragraphs amend the sentence but never fix it.
10. **`O/Operations+ReadingConversion.swift:234–236`**
    - Comment: the conversion "may mint a whole second book".
    - Reality: the same file (lines 79–83) says the sibling-minting parameters are RETIRED. The code mints no second book.
11. **`O/Operations+ReadingConversion.swift:108–110`**
    - Comment: "`query_spec` stays on the row as provenance. Curated assembly ignores it."
    - Reality: the rule stays so the bound book keeps collecting (lines 75–77; AppSpec §9). `intakeSweep` reads it on a book, so the "provenance" rationale is superseded.
12. **`O/Operations+NoteVersions.swift:41–46`**
    - Comment: dropping the date matters because a saved version "would silently stop that day pushing … the notebook rule allows exactly one entry per day".
    - Reality: the Fragments bridge was retired 2026-09-04 (the comment admits it one line earlier), and VX-797 made several entries a day legal (`O/Operations+Container.swift:45`; AppSpec §9 `newJournalEntry`).
13. **`D/IntakeDecision.swift:22–24`**
    - Comment: "no door can mint an owned book until 13i-c, so nothing user-visible reaches them yet."
    - Reality: 13i-c shipped and `setReadingOwned` exists.
14. **`D/Tour.swift` step numbers left over from before the VX-292 renumbering.**
    - Lines 202, 338 and 951 put the note of her own at "step 11"; the code makes `.ownNote` `.main(number: 13)` (line 104).
    - Lines 364 and 576 call the box-went-live edge "step 10"; in the code it is `.downAndUp`, step 11 beat 3 (lines 102 and 675–684).
15. **`D/SearchComposer.swift:1368–1373`** (`firstMatchedSpan`)
    - Comment: "a gap holding anything else — punctuation … — ends the span".
    - Code: `isSpanGap` (1406–1408) accepts any non-newline gap of 2 characters or fewer (", ", "-"). Its own doc records that widening, but the caller's doc was never edited.
16. **`O/UndoStack.swift:4–10`**
    - Comment: "Registered this phase … Phase 3 registers … Excluded by design: … locks and tags."
    - Reality: `deleteTag`/`deleteUnusedTags` register (AppSpec §9), `moveNoteToLane` registers over tag applications (`O/Operations+Lanes.swift:106–110`, "the stated exception"), and every MCP tag act registers.
17. **`O/OperationError.swift:369–371`**
    - Comment: purge roots are "container / reading / block / variant, plus commit_point".
    - Reality: `O/Operations+Purge.swift:20–21` also includes `block_comment` (VX-179).
18. **Detached doc comments.** A struct was inserted between a doc and its function (the VX-246 U2 pattern), so Quick Help attaches the inverse's contract to a struct and leaves the function bare.
    - `O/Operations+SpanToTake.swift:169–187`: the doc for `revertSpanToNewTake` lands on `struct SpanParts`.
    - `O/Operations+ReadingConversion.swift:275–317`: the doc for `revertSmartConversion` lands on `struct SmartConversionUndone`.
    - Related: `O/Operations+MCPWrites.swift:1086` and `:1111` open with an empty `///`, the remnant of a deleted first line.
19. **Stale vocabulary (minor).**
    - "her Duplicate as Version" appears at `O/Operations+MCPWrites.swift:72` and `O/Operations+MCPDuplicate.swift:9, 19`, though `O/Operations+Versions.swift:212` says the label is retired.
    - "create-and-pin" appears at `O/Operations+Reading.swift:1027` and `O/Operations+Container.swift:228–230`, though the pin was retired into the star.
    - `D/BoundarySnapping.swift:116` says the removed `snap` "outlived it by two years' worth of phases"; the project is months old.

**The canon was wrong while the comment was right** (route these to a canon ticket, not a comment pass):
- `D/DuplicateDay.swift:20` says journal-profile notes are included since VX-826, and the code ignores `profile`. AppSpec §9 still says "non-journal".
- `O/Operations+Block.swift:18–25`: `newBlock` churns. `O/Operations+Placement.swift:231` / `O/Operations+Variant.swift:587`: `reorder`, `moveBlock` and `reorderTake` don't touch. AppSpec §9's blanket "Structural operations stamp `last_touched_at` but never churn" contradicts all of these.
- `O/Operations+Variant.swift:588` cites "AppSpec §9's touch-list names divide-W, merge and poolDragCopy". That list no longer exists in AppSpec.

## Pointer rot

- **Explicit `notes/…` file paths.** I extracted all 34 distinct paths in the slice and all 34 resolve.
- **Symbols named in comments.** I tested 37 backticked symbols, functions and test suites; 35 resolve (95%).
  - `EntryListViewModel` (`O/Operations+Container.swift:220`) exists nowhere.
  - `MCPSuggestProofTests` (`O/Operations+MCPWrites.swift:23`, also named in a test comment) exists nowhere.
  - `JournalBooks.openToday`, `editTakesAtomically`, `revertStructural`, `wouldInsure`, `firstLivePlacedBlock`, `tocHandle` and the named test functions all resolve.
- **Prose pointers are where the rot is.**
  - **`AppSpec §14 …`, 6 sites:** `O/Operations+Deletion.swift:91` ("§14 item 4"), `O/Operations+Comments.swift:6`, `O/Operations+Block.swift:19, 89`, `O/UndoStack.swift:283`, `D/JournalDay.swift:3`. §14 is now "How a change lands"; those deltas live in AppSpecRecord §14 and the delta archive.
  - **No file named:** "the sitting record §N" (37 occurrences), "the … plan §N" (39) and "memo §N" (7) name no file, so they cannot be resolved mechanically.
  - **Redirects:** "KnownIssues row N" (11 occurrences) now points at a frozen archive.

## Near-verbatim copies of AppSpec §9 (double maintenance)

1. **The merge join.** The door list ("the block menu and ⌘⇧M, the context menu, the palette, the N-way chain, the bulk bars …") and "rendering join, byte-exact, no trimming" appear in AppSpec §9, OverallModel §7, `D/MergeJoin.swift:44–52` and `O/Operations+Structural.swift:828–842`. That is four copies.
2. **`divideDuplicating`.** `O/Operations+Structural.swift:511–531` restates AppSpec's bullet clause for clause ("labels riding, parent trees remapped per copy set, never born locked, commits never copied … archived takes stay on A"), and adds a stale lead paragraph (finding 1).
3. **`moveSpanToNewTake`.** `O/Operations+SpanToTake.swift:38–66` lists the same steps and refusal set as AppSpec ("exactly as selected … PROVISIONAL #128 … at the fan's end, label NULL, never chosen …").
4. **`shelveInDailyJournalBook`.** `O/Operations+Container.swift:237–257` duplicates "never throws / any row live or tombstoned means decided / never replaces a book she designated", and the copies already diverged in lockstep (finding 4).
5. **`renameCommitPoint` and `autosave`.** Their docs (`O/Operations+Variant.swift:21–53, 119–164`) restate the AppSpec bullets, including PROVISIONAL #121 and R-683.

## Ten worst noise examples

1. `O/Operations+MCPWrites.swift:52–176`: about 100 comment lines of per-case provenance on an enum of undo labels. Example (line 129): "VX-596 — her star on the wire (her ruling 2026-10-27: 'let's add the star over the wire'): ONE entry per landed act … PROVISIONAL words, her copy pass."
2. `D/BoundarySnapping.swift:114–121`: a eulogy for a deleted function. "(17f/P45: a plain nearest-boundary `snap(_:in:granularity:)` lived here until … outlived it by two years' worth of phases …)"
3. `O/Operations+Versions.swift:144–152`: "**MEASURED at the round-2 pin** (17o c/d/e, MINOR-2) … the retired inline copy did not anchor a live edge on the dead block — it handed the dead id …"
4. `O/Operations+NoteVersions.swift:346–350`: "**And now actually consumed there** (17o c/d/e ladder round 1, NIT-2): … `firstBlock` until 17o batch d renamed it `anchorBlock` …"
5. `O/Operations+Structural.swift:176–177`: "*(17f/P45: this line used to name a `snap` function with no production callers …)*"
6. `O/Operations+Reading.swift:184–186`, on the setter itself: "`max_posts` has had NO setter since v1 (the brief's 'no UI face at all' finding starts here)."
7. `O/Operations+Container.swift:361–371`: eleven lines of her lowercase-naming quotes above `defaultDailyJournalBookName = "journal"`.
8. The "extracted byte-for-byte (VX-184 U4) so the MCP door's `X` runs the SAME body" boilerplate, 43 times (for example `O/Operations+Deletion.swift:39–41`, `O/Operations+Variant.swift:170–173`).
9. `O/Operations+Container.swift:208–222`: the retired Fragments bridge's origin story, including her verbatim report, naming a class that no longer exists.
10. "VX-357 — the row-level guarantee: no mint road stores a U+0000" (`O/Operations+Structural.swift:1249`), with 60 variants across the slice.

## Five comments that earn their weight

1. **`D/IntakeDecision.swift:159–181`.** A numbered verdict table that matches the code's guard order line for line, so a reviewer can diff intent against code.
2. **`O/Operations+Deletion.swift:204–207`.** "A precondition evaluated in the same transaction as the tombstone cannot be read stale." This is the reason a guard lives inside the transaction, stated once, and it prevents a class of bug.
3. **`D/SearchComposer.swift:964–969, 983–987, 728–730`.** Query-planner facts: why `+c.kind`, why DISTINCT is not flattened, why MATERIALIZED is needed for `bm25`. These are non-obvious, P1-critical, and exactly what a tidy-minded edit would "simplify" away.
4. **`O/Operations+NoteVersions.swift:69–72`.** "ONE clock read decides both stamps … Reading `date.now` again here would be a second tick and the classifier would be a coin-flip." Short, mechanical, load-bearing.
5. **`O/UndoStack.swift:35–52` (with 110–123).** The "a half only runs after its partner changed something" contract, plus the deliberate no-cap retention rationale (a product decision, flagged as such).

## Verdict for this slice

**A cleanup pass would pay for itself if it is scoped in two tiers, not as a rewrite.**

- **Tier 1: correctness, cheap and high value.**
  - Fix the ~20 confirmed stale sites, the two detached docs and the six "AppSpec §14" pointers.
  - Open a canon ticket for the three places canon is wrong while the comment is right.
  - Most are one-sentence edits. They matter because these comments are *trusted*: they cite rulings, so a fresh implementer will believe "the phone calls divideDuplicating" or "a forward parent is impossible".
- **Tier 2: removing history, about 25–30% of comment lines.**
  - Strip dated narrative, her quotes, ladder/round/batch provenance, eulogies and repeated boilerplate from op docs, keeping the contract and one pointer.
  - Risk: the comments sometimes hold exceptions that canon compression dropped (newBlock churns; reorder doesn't touch; journal notes keep the day). Each such exception must be confirmed in canon, or promoted into it, before its narrative goes.

**Recommended comment practice:**
1. **Present tense only.** Mirror the two-file rule into code: a comment states what is true and why, plus one pointer (a file path and/or ruling id). No dates, no verbatim quotes, no "used to", no "until Phase X / not yet / this phase", and no eulogies for deleted code (git holds those).
2. **Edit in place; never amend by appending.** The dominant staleness mechanism is a new paragraph overriding an old sentence that nobody edited (findings 3, 9, 11, 15). A ruling that falsifies a sentence rewrites that sentence.
3. **No enumerated caller lists, no ordinals** ("the seventh occasion", "Callers: …"). Name the predicate or the helper instead.
4. **Don't restate AppSpec §9.** Docs carry code-local facts: guard order, which helper enforces what, why a statement is shaped as it is, plus "AppSpec §9 `opName`". Where code deliberately diverges from a canon convention, either canon says so or the comment marks it "EXCEPTION to AppSpec §9 conventions".
5. **Pointers must be mechanically resolvable.** Name the file for every "§N". Add a cheap check script: backticked symbols resolve, `AppSpec §N` exists. Add SwiftLint's `orphaned_doc_comment` rule (or an equivalent) to catch detached docs.
6. **Review.** Add "comments this diff falsifies" to `REVIEW_PROMPT.md`'s checklist.

## Surprising

- The comments are append-only, like the domain's own commits. Old sentences survive beside their corrections, which is exactly how the stale claims got in.
- The comments are sometimes more current than AppSpec, and once both went stale together (the daily Journal's mint shape).
- File-path discipline is perfect (34 of 34 resolve) and there are zero TODOs and zero commented-out code lines. The rot lives entirely in prose pointers and in claims about the future or about counts.
- The `archiveVariant` undo label is still "Archive Variant" (`O/Operations+Deletion.swift:18`), although the comment at :144–145 states the rule that the app's word is "take", never the model's.

### Report 2 — Sync/, Protection/, Persistence/, Queries/, Models/

# Comment survey: Sync / Protection / Persistence / Queries / Models

## Summary

The slice is 42,272 lines, of which 15,466 are comment lines (36.6%). Per directory: Sync 3,862 · Protection 3,316 · Persistence 2,006 · Queries 5,705 · Models 577.

I found **20 confirmed stale or wrong comments**. 14 are in `Sync/` and 3 in `Persistence/`. The biggest cluster is one cause: the **rotation era**, retired by VX-378 U2, VX-329 and server artifact 17. Protection's comments were updated when it retired. Sync's comments were not, and neither was the dead code under them. The two trees now contradict each other.

A cleanup pass would pay in Sync/ and Persistence/. For Protection, Queries and Models a lighter pass is enough.

## Sample

I read 17 files fully or nearly fully, and spot-read about 10 more around specific claims.

- **Sync**
  - Read fully: SyncEncryption, Merge, SyncTransport.
  - Mostly read: Repairs (about 85%) and SyncSchema (about 80%).
  - SyncEngine: lines 1–355 and 560–680.
  - Heads only: PullStage, BookWingMend, SyncScheduler and RekeyRecencyProbe.
  - Spot reads: PurgeJanitor, SupabaseTransport, SampleLibraryDedupe and PurgeFamily.
- **Persistence**
  - Read fully: Triggers and StoreKey.
  - Migrations: v1_core through v1_25 (about 55%).
  - Heads only: AppDatabase and StoreEncryptionMigration.
  - Spot read: AppDatabase+Dependency.
- **Protection**
  - Read fully: ProtectionGuards, ReplaceAllKeys and DeviceSection.
  - Head only: Assessment.
- **Queries**
  - Head plus spot reads: ReadingAssembly.
  - Head only: ShelfQueries.
  - Spot read: AppearanceQueries.
- **Models**
  - Read fully: Enums and Reading.

I checked claims against SyncSpec §3/§5/§6/§7/§12, AppSpec §6/§7/§12, CastleRules' rule list, `Server/supabase/17_phase_vx307_vault.sql`, and the code each comment sits on.

## Class distribution (files read, by line-weighted estimate)

| Class | Share | Notes |
|---|---|---|
| **A** contract | ~48% | Mostly genuine "why": ordering couplings, P1 reasons, determinism arguments |
| **B** pure pointers | ~10% | Run-together ruling and ticket ids: R-…, VX-…, "§3.10", "decision 31" |
| **C** narration | ~5% | Low. This codebase rarely restates code line by line |
| **D** history in code | ~27% | Ladder ids, "batch 2", "U1/ACT 0", her verbatim words, deploy logistics, "(X left with VX-378 U1…)" obituaries |
| **E** stale or wrong | ~3% of the slice; ~7% of Sync/ | 20 confirmed below |
| **F** TODO / commented-out code | ~0% | Zero TODO, FIXME or HACK; one commented-out fragment. Deferral is spelled PROVISIONAL (71), QUESTIONS # (19) or "KnownIssues row N" (18) |
| **G** file headers | ~4% | Usually an A-quality paragraph led by a phase or ticket tag |

What share of the comment lines could change:
- **Load-bearing as written:** about 50%.
- **Could become a one-line pointer:** about 30%. That is most of D, plus the restated canon.
- **Could be dropped outright:** about 15%. That covers the obituaries, docs on dead code, inline ladder coordinates and C.
- **Must be fixed:** the E lines, about 3–7%.

Migrations.swift runs about 55% D. That is more defensible there, since migrations are history by nature, but the deploy-logistics prose still belongs in the record files, not the schema code.

## Confirmed stale or wrong (each checked against the code and the spec)

### The rotation era, documented as live in Sync/

**E1. `Sync/SyncEncryption.swift:38-44, 63-77, 199-210`**
- **Comment says:** the rotation is live. "while a rotation is finishing… Batch 2's driver fills it from the vault", and "THE SEQ RULE" opens a row below `startedSeq` under the previous key.
- **Reality:** the only production provider, `App/Variorum/Shared/Protection/NewRoadSyncKeyProvider.swift:55`, passes `rotation: nil`. Artifact 17 §5 says "GONE: every rotation arm". `Protection/Assess/Assessment.swift:79-81` says "no rotation is ever in progress".
- The struct, its field and `keyMaterial(forServerSeq:)` are now test-only.

**E2. `Sync/SyncEncryption.swift:89-97` and `SyncEngine.swift:633-636`**
- **Comment says:** "the device identity rides the sync-key custody item… never the store file."
- **Reality:** the provider returns `session.library.section.deviceID`. That is the protection record's DeviceSection, which `DeviceSection.swift:3-5` describes as "in the protection record (inside the encrypted library)", matched through DeviceMemory (rules 21 and 23).
- The sync custody record was deleted at VX-329 U1 (`KeychainSyncKeysLeaf.swift:13`). The conclusion, that a copy is not a device, still holds, but by a different mechanism.

**E3. `Sync/SyncEncryption.swift:45-48, 253-257`**
- **Comment says:** `earlierKeys` is "Empty everywhere but the new road's provider, so today's call sites are byte-unchanged", and the fallback arm "is dead while `earlierKeys` is empty (today's road…)".
- **Reality:** the new road's provider is the only provider since VX-329, and it passes `keys.earlierRowKeys`. The arm is live; "today's road" no longer exists.

**E4. `Sync/SyncTransport.swift:237-264`, `SupabaseTransport.swift:198-217`**
- **Comment says:** `SyncRotationTransport.reencrypt` has "the rotation driver (batch 2)" as its only caller.
- **Reality:** artifact 17 line 156 runs `drop function if exists sync_reencrypt(...)`. Nothing in Sources/ or App/ calls `.reencrypt(`.
- The two files also contradict each other on `visibilityHorizonMillis`:
  - `SupabaseTransport.swift:216` says "the walk derives its production wait from the answer".
  - `SyncTransport.swift:269-271` says that consumer "left with today's road (VX-329 L1)".

**E5. `Sync/SyncSchema.swift:456-486, 637-652`**
- **Comment says:** two server behaviours are live:
  - `tablesCarryingCiphertext` and `rowCarriesCiphertext` feed `key_vault_update`'s completion guard.
  - The `rotationInProgress` and `rotationRowsRemain` refusal markers are present-tense server refusals.
- **Reality:** artifact 17 redefines `key_vault_update` with "GONE: every rotation arm (… `VARIORUM_ROTATION_*`)". The helpers are referenced only from tests. The same file says otherwise at `:315-316` and `:347-348`: "born after the rotation era retired (17)".

**E6. `Sync/SyncSchema.swift:752-763`, `SyncEngine.swift:181-183`**
- **Comment says:** `outboxNotEmpty` exists because "the outbox still holds rows — a rotation… refuses". `pullStalled` exists because "A rotation must not begin over an incomplete picture". `outboxCount` is "the fact a rotation gates on".
- **Reality:**
  - `outboxNotEmpty` is never thrown anywhere in Sources/ or App/.
  - `pullStalled` is still thrown, but its stated rationale is gone.

**E7. `Sync/SyncSchema.swift:150-165`, the 125-line `lockstepVersion` doc**
- **Comment says:**
  - v15 (VX-808) is "HELD for HER window".
  - v14 "deploys in VX-329's release window".
  - It also skips version 11 entirely (the 13i-c outflow, v1_20).
- **Reality:** SyncSpec §12 records VX-808 as "deployed 2026-11-07" and VX-329 as "DEPLOYED 2026-10-22".

### Repairs vs SyncSpec §7 and the tickets

**E8. `Sync/Repairs.swift:557-560, 579-582, 770-774`**
- **Comment says:** "Deterministic on every device because seq is global" and "Global seq never ties".
- **Reality:**
  - `server_seq` has been per-tenant since marker 9 (SyncSpec §12, 13y: the global sequence was "DROPPED").
  - **VX-969 [Todo, Confirmed Debt]** says "the remaining seq-ranked §7 repairs (I2 move/move; the two I10 arms) carry VX-921's determinism gap". Each device's `sync_row_seq` knowledge can rank the same rows differently. The OWNED doc in the same file (`:985-989`) describes exactly this mechanism.
- The comment faithfully copies SyncSpec §7, which makes the same claim. So the duplication preserved the error in two places.

**E9. `Sync/Repairs.swift:1143-1149`**
- **Comment says:** the Journal keeper's predicate is "curated + the journal profile + the daily mint's default NAME under BookNaming's key (narrowed at the ladder's F6)".
- **Reality:** `Queries/AppearanceQueries.swift:497-498` is `kind == .book && profile == "daily"`, and that function's own doc says the name leg was "DROPPED" at 13i-a. SyncSpec §7 agrees.

**E10. `Sync/Repairs.swift:817-821`**
- **Comment says:** "PROVISIONAL… SyncSpec §7 defines only the tombstone variant… Logged in notes/QUESTIONS.md."
- **Reality:** SyncSpec §7 has its own bullet, "I10 archive/archive race (author-ratified 2026-07-06, Phase 5)", defining exactly this arm.

**E11. `Sync/Repairs.swift:23-26, 917-920`**
- **Comment says:** the furniture repairs "each [fire] only when the batch touched a book".
- **Reality:** `SampleLibraryDedupe.swift:231-246` also fires on the pending one-shot marker, and on a reserved-path `post_tag` with no reading touched. The same file says so at `:942-946`. The keeper also fires on the designation setting.

### Other Sync and Persistence

**E12. `Sync/SyncEngine.swift:23-24`**
- **Comment says:** "today's road never wires this — Release behavior byte-unchanged until VX-329."
- **Reality:** `AppServices.swift:545` passes `accountBinding: binding`.

**E13. `Sync/SyncEngine.swift:149` and `PurgeJanitor.swift:923-926`**
- **Comment says:**
  - The account check sits "after the re-key check".
  - A stall "under a set rotation marker" is impossible because "the round's own pull refuses on the marker".
- **Reality:** `SyncEngine.swift:620-622` says the marker guard "left with today's road — VX-329 L1, nothing writes the marker any more".

**E14. `Sync/SyncEngine.swift:345-347`**
- **Comment says:** "An outbox entry with no row cannot arise in production (rows are never physically deleted)."
- **Reality:** since 13j, `PurgeFamily.swift:491` runs `DELETE FROM \(table)`.
- The conclusion survives only because `:499` deletes the outbox entry in the same transaction. Someone who trusts the stated reason could add a physical delete without clearing the outbox.

**E15. `Persistence/Triggers.swift:3-8, 33-34`**
- **Comment says:**
  - "Triggers own downward tombstone propagation and sync-outbox capture" (two duties).
  - Physical cleanup is "Phase 12 GC".
- **Reality:**
  - AppSpec §6 and OverallModel §9 give triggers exactly **three** duties. The third is derived-search-index capture (R-13o-4, v1_22, `SearchIndex.swift`).
  - Physical cleanup is the 13j purge design.

**E16. `Persistence/AppDatabase+Dependency.swift:97-99`**
- **Comment says:** the `\.storeKeyCustody` dependency is "the real device Keychain in the app".
- **Reality:** `StoreKey.swift:84-88, 141-145` says the Keychain custody was deleted at VX-329 U1, `liveValue` holds nothing, and the app opens stores with `.inMemory(initial:)`.

### Models and Queries vs AppSpec

**E17. `Models/Enums.swift:92-93, 126-128`**
- **Comment says:** the voice and palette sync so that "the same store looks the same on every device".
- **Reality:** AppSpec §12 (VM-247) says the phone's voice, palette and appearance are "never read from or written to the library's synced settings".

**E18. `Models/Reading.swift:14-15, 21`**
- **Comment says:**
  - The profile vocabulary is "'journal' | 'book' | 'collection'".
  - `querySpec` is the "JSON predicate for smart readings".
- **Reality:** AppSpec §7 adds `'daily'` (the keeper's key) and `'daily_deleted'`. The rule is v2 and serves gatherings and living books' intake.

**E19. `Queries/ReadingAssembly.swift:87-101`**
- **Comment says:** SmartQuerySpec is "Stored as JSON in `reading.query_spec`… A NULL/absent spec matches all posts".
- **Reality:**
  - Storage has been v2 since 13i-a; the same file's `:709-714` labels this type LEGACY.
  - R-13ic-4 says a NULL rule on a gathering shows nothing; the same file implements that at `:798-801`.

### Dangling reference

**E20. `Sync/SyncScheduler.swift:43-46`**
- **Comment says:** "the `BridgeScheduler.status.stalled` precedent".
- **Reality:** `BridgeScheduler` was retired with the bridge and is defined nowhere. Only comments mention it.

**How dangerous these are.** E1/E4/E5/E6 present a removed protocol as supported: someone could wire `reencrypt` and hit a missing RPC, or reason from the seq rule. E8 hides a Confirmed determinism gap behind the word "deterministic". E14 and E15 give a false reason for an invariant. Those are the ones that could mislead an implementer into a convergence or data-loss bug.

## Pointer rot

- **Explicit `notes/` paths:** 84 occurrences, 48 distinct, **100% resolve**. Four looked broken but were only split across a line wrap, e.g. `vx-912-` + `open-source-gating.md`.
- **Symbols named in comments:** I checked 25, including `Queries.dailyJournalBookCandidates`, `SyncEngine.precedesInDrain`, `TheDrainOrderTests`, `Operations.relocateNote`, `PurgeJanitor.reconcileLedger`, `OutflowRetirementTests`, `AssessRules.preDesignStore`, two long test-method names, `Queries.ThemeSettings.unsetStorePalette` and `BridgeHash`.
  - 24 resolve. The one miss is `BridgeScheduler` (E20).
  - The more serious rot is a correct *name* attached to a retired *mechanism*: the "sync-key custody item", the "rotation driver" and the "Keychain-backed provider".
- **Unanchored coordinates far outnumber resolvable paths.** Against the 84 explicit paths, the slice has:

  | Coordinate | Count |
  |---|---|
  | "ladder" | 182 |
  | "Phase N" | 239 |
  | "batch N" | 71 |
  | "design §" | 47 |
  | "sitting record" | 40 |
  | "the memo" | 35 |
  | "decision N" | 26 |
  | "THE DESIGN" | 15 |

  None of these says which file it means.
- **Retired ledger:** 18 pointers go into the frozen KnownIssues ledger, e.g. "KnownIssues, owner 12" and "its KnownIssues row, owner 13y".
- **"today's road" is now ambiguous.** It appears 14 times with two meanings:
  - At `SyncEngine.swift:620` it means the pre-VX-329 road, which was deleted.
  - At `:232`, `:566` and `:591` it means the current non-scheduler path.

## Duplicated canon, and where it drifted

1. **The `lockstepVersion` doc duplicates SyncSpec §12 and has drifted.** At SyncSchema.swift:53-179 it says "HELD" for events that are deployed, and it drops v11 (E7). A reader would conclude marker 15 is not live.
2. **The placement and I10 docs copy SyncSpec §7's "deterministic on every device".** Both copies are now contradicted by VX-969 (E8). Duplication doubled the wrong claim rather than catching it.
3. **The Journal keeper doc (Repairs:1143) copies the pre-13i-a predicate.** SyncSpec moved on to the marker; the copy did not (E9). The meaning changed.
4. **The archive/archive PROVISIONAL note (Repairs:817) predates the ratification** now in SyncSpec §7 (E10).
5. **The trigger-ownership doctrine (Triggers.swift:3) predates R-13o-4** and still lists two duties instead of three (E15).

Two more points on duplication:
- **Merge.swift:12-16** gives metadata as "server-version-wins (local intent dropped)", while SyncSpec §6 says "re-apply local intent on top if still meaningful". The comment matches the code; it is the spec wording that is broader.
- **SyncSpec itself has stale layers.**
  - §3 says "EIGHTEEN text-bearing columns". The registry now classifies **23** as encrypted.
  - §7's 13i-e text still says "both delete ops refuse the daily Journal", which VX-436 superseded.
  - Comments that copy the spec inherit these.

## The 10 worst noise examples

1. **SyncSchema.swift:53-179:** a 125-line doc on `lockstepVersion = 16`. It is deploy logistics ("deploy is the architect's gate act, Rounds 4/5", PAT windows), duplicates SyncSpec §12, and has drifted.
2. **Migrations.swift:71-110:** 40 lines of column-by-column design rationale for the Fragments bridge tables, which `v1_16` dropped.
3. **Merge.swift:61-120:** 60 lines wrapping a 6-line `if`. It is ladder narrative ("RUN B B2 row 15 Part 1 (F-1's bytes…)", "LADDER R1 F-R1", "ladder R2 MINOR, disposition sustained"). About a third is the load-bearing discriminator argument.
4. **Repairs.swift:227-232:** an obituary for code that no longer exists ("The RUN B row-15 defense leg's kill-time evidence hook stood here until VX-669 removed…").
5. **ProtectionGuards.swift:10-14, 74:** a list of guards that "left with VX-378 U1 — rules 4, 21, 23; U2's `rekeyAtEveryCrossing` left with rule 16". This pattern recurs across Protection.
6. **Enums.swift:101-119, 147-176:** ThemePalette cases annotated with her verbatim chat lines ("yeah those look good, I like those. I want them included.").
7. **SyncScheduler.swift:43-53:** "RUN B B2 row 12 (17d P31): … the `BridgeScheduler.status.stalled` precedent, applied here at last". That is ledger coordinates plus a dangling symbol.
8. **Migrations.swift:385-398 (v1_12):** "deploy PRE-AUTHORIZED by the author, the 13b EOL addendum; the ORCHESTRATOR executes it at the consolidated window…". This is process history inside schema code.
9. **SyncEngine.swift:83-95:** the doc on `pullWindowSize` logs her library's measurements ("~550 calls (11 min 36 s, her production server)…"). The rule ("window size never affects convergence") is one line.
10. **ShelfQueries.swift:17-28:** "13i-d U1", "13i-d U2 ACT 0", "(F-U1-2 (A), ruled)". Unit and finding ids prefix every field doc.

## Five comments that earn their weight

1. **Repairs.swift:217-224.** "THIS LEG RELIES ON THE DRAIN ORDER… Stated here and at the comparator, and pinned by `TheDrainOrderTests`." It names a cross-file coupling a refactor could silently break, and names the test that guards it.
2. **SyncSchema.swift:564-566 with PullStage.swift:52-56.** "Persisted on disk by the pull stage — any change to this type's Codable shape or meaning must bump `PullStage.format`." The invariant is placed on the type that would change.
3. **Repairs.swift:1070-1082 (`ownedClaimOutranks`).** It says why `created_at` is safe here: it ranks converged bytes, it is never used for ordering, and clock skew changes *which* row wins, never *whether* devices agree.
4. **Triggers.swift:17-25.** The cascade's transition guard, the exact-stamp contract `restoreBlock` depends on, and why `recursive_triggers` stays off.
5. **Migrations.swift:440-442.** "Deliberately NO foreign key on (table_name, row_id): the row it names is precisely the row the janitor will physically DELETE."
   - StoreEncryptionMigration's "Do not 'improve' this into a transaction" is in the same class.

## Verdict for this slice

**A cleanup pass would pay in Sync/ and Persistence/, and should be framed as a correctness fix, not tidying.**
- 14 of the 20 E findings are in Sync/, the class of comment the CLAUDE.md rules treat as highest-stakes.
- The rotation-era cluster is an island of **dead code with present-tense docs**. That cleanup is partly a code deletion, so under CLAUDE.md it is a `Sync/` change requiring a Fable review, not a comment-only edit:
  - `RotationInProgress`
  - `SyncEncryptionKeys.rotation`
  - `keyMaterial(forServerSeq:)`
  - `SyncRotationTransport.reencrypt` and its Supabase implementation
  - the two rotation refusal markers
  - `SyncError.outboxNotEmpty`
  - `tablesCarryingCiphertext` and `rowCarriesCiphertext`
- Protection is in good shape. Its only debt is the "left with VX-…" obituaries, which can be deleted wholesale since CastleRules' "considered-and-not-pursued" ledger and the records carry them.

**Proposed practice for Sync/ and Protection/ comments:**
1. **Contract in the present tense, one pointer, no story.** A comment states what must hold and why, then cites one resolvable file path or one ruling id. Ladder ids, batch, U or ACT numbers, her verbatim words, and deploy or window logistics go to the record or fix file, never the code. This is the same two-file rule as canon hygiene.
2. **Never restate a SyncSpec §7 rule; point to it** (e.g. "SyncSpec §7, I2 repair"). Where code deliberately differs from the spec, or carries a known gap, say so with a ticket id. Repairs:557 should read "seq-ranked; NOT yet deterministic across devices — VX-969", not "deterministic".
3. **Retiring a mechanism includes a comment sweep.** Make it a closeout checklist item: grep the retired vocabulary (here: rotation, previous corpus key, `reencrypt`, custody item, re-key check, "today's road"), delete the obituaries, and fix any doc that names the mechanism. VX-378 swept Protection/ and skipped Sync/ and Crypto/.
4. **Ban temporal phrasing** that flips meaning over time: "today's road", "until VX-NNN", "this phase", "batch 2's driver will".
5. **Version-history lists stay out of code.** `lockstepVersion` keeps one line plus a pointer to SyncSpec §12.
6. **Cross-file invariants are the comments worth having.** Keep them, and name the pin test. Exemplars 1 and 2 above are the model.

## Surprises

- **Protection and Sync now contradict each other** about whether rotation exists. Within SyncSchema.swift, `:315` says the rotation era retired while `:456` documents its completion guard as live.
- **Zero TODO or FIXME** across 15k comment lines. Deferral lives in PROVISIONAL markers, and one of those (E10) was ratified long ago without the comment being updated.
- **Explicit `notes/` paths never rot, but they are rare.** There are about seven unanchored "ladder / batch / memo §" coordinates for every resolvable path.
- **Copying spec text into comments did not keep them accurate; it carried errors.** The canonical SyncSpec bullets are themselves layered with superseded text (§3's "eighteen", §7's 13i-e delete refusal), and copies propagate those layers.

### Report 3 — the editor seam and the heavy Mac surfaces

## Code-comment survey: the editor seam and the Mac app's main reading and writing surfaces

My slice was the Mac app's editor seam and its main reading and writing surfaces under `App/Variorum/Variorum/`. A cleanup pass would pay here, but it should be targeted rather than a blanket rewrite. The comments that explain measured TextKit 2 and AppKit behaviour held up best: I found no confirmed error in any of them. Every confirmed error sits in prose nothing checks. That means file inventories, "PROVISIONAL" labels, restated rulings that were later superseded, and symbol names that have since changed. The bigger problem is volume: dated history makes up roughly 45% of comment lines and buries the load-bearing explanations.

### Slice numbers

- **Size:** 252 files, 115,786 lines.
- **Comment lines:** 44,007 (38.0%), of which 25,546 are `///` doc lines.
- **TODO / FIXME / HACK:** 0.
- **Commented-out code:** 0. All 20 heuristic hits were prose starting with words like "let" or "if".
- **Densest files:**

| File | Comment lines / total | Share |
|---|---|---|
| `Features/Takes/TakesArticleScroll.swift` | 1,080 / 1,667 | 65% |
| `Core/Views/SidebarLayout.swift` | 518 / 793 | 65% |
| `Features/BookView/BookOutlineHeights.swift` | 155 / 259 | 60% |
| `Features/Editor/EditorViewModel.swift` | 2,370 / 4,967 | 48% |
| `Features/BookView/BookView.swift` | 2,432 / 5,512 | 44% |

- **Marker counts across the 44,007 comment lines:**

| Marker | Lines |
|---|---|
| A VX or VM ticket | 2,401 |
| A ruling id (R-…, P-…, U-…, S4-…, A-…) | 2,823 |
| Phase / batch / round / ladder / unit codes | 2,245 |
| "her ruling / report / ask" or verbatim quotes | 1,213 |
| "measur…" | 840 |
| Review jargon (MAJOR, MINOR, NIT, F-n, Rn-n, pin) | 2,033 |
| "used to / retired / no longer / first cut / replaced" | 686 |
| PROVISIONAL | 303 |
| "KnownIssues row N" | 82 |
| A `notes/` path | 34 |
| Any provenance marker at all | 6,771 (15.4%) |
| File-header lines (above the first `import`) | 7,272 (16.5%) |

### Sample

**Read in full (10 files, about 3,750 lines):**
- `Features/Editor/EditorTextView.swift`
- `Features/Editor/JumpPrimitive.swift`
- `Features/Editor/LongBlockLayout.swift`
- `Features/Editor/FallbackCanary.swift`
- `Features/Editor/EditorDocument.swift`
- `Features/ReadTier/ReadPostViewModel.swift`
- `Features/ReadMode/ReadEditPane.swift`
- `Features/Library/LibraryViewModel.swift`
- `Features/Takes/TakesOpenFanRule.swift`
- `Features/History/HistoryRequests.swift`

**Read in part (header plus 100–400 lines, or targeted regions, 14 files):**
- `EditorSurfaceController.swift` and `EditorViewModel.swift` (five regions)
- `BookViewModel.swift`, `BookView.swift`, `BookStructureModel.swift`
- `TakesArticleScroll.swift`, `TakesStructureController.swift`
- `SidebarLayout.swift`, `QuietReceiptLine.swift`
- `TimelineView.swift`, `StructuralSeamEdit.swift`, `EditorFind.swift`
- `ArrivalsReviewRules.swift`, `LibraryCatalogModel.swift`

**Consulted to verify claims:** `Surface/PaneTextAuthority.swift`, `Surface/PaneSurface.swift`, `Sources/VariorumCore/Operations/Operations+Container.swift`, `notes/QUESTIONS.md`, `notes/KnownIssues*`, `notes/TEXTKIT2_NOTES.md`, and `git log -S`.

### Class distribution

These are estimates. They come from hand-classifying about 1,650 lines in the fully read files, extrapolated using the marker counts above.

| Class | Share of comment lines | Notes |
|---|---|---|
| A — contract and rationale | ~40% | Why the code is this way: invariants, P1 cost arguments, measured mechanisms. About 3–5% are measured TextKit 2 / AppKit facts, the most valuable lines in the repo. |
| B — pure pointers | ~7% | |
| C — narration of the adjacent code | ~5% | Rare. The house style over-explains *why*, not *what*. |
| D — history in code | ~45% | Ladder rounds, "the first cut…", her quotes, batch statistics, and tombstones like "X died at 13o U2 / it was minted as X". |
| E — stale or wrong | ~0.5% of lines | Dense where checked: 17 confirmed findings in roughly 5,000 comment lines read. |
| F — commented-out code, TODO | 0% | |
| G — file headers | 16.5% | Overlaps the others; content is about 45% A, 50% D, 5% B. |

**What a pass could do with them:**
- **(a) Load-bearing, keep (often trimmed):** about 40%.
- **(b) Replaceable by one pointer line:** about 35–40%. This is the D narratives.
- **(c) Droppable:** about 15–20%. Narration, duplicated restatements of rulings, commit-message-style headers, and comments about earlier comments.

### Confirmed stale or wrong (every one verified against the code)

1. **`Features/Editor/JumpPrimitive.swift:7-8`**
   - Claim: `.ensuresLayout` on a single enumeration is "the only ensureLayout this target ever performs, per P1".
   - Reality: the Mac target also forces layout at `LongBlockLayout.swift:390`, `EditorTextView.swift:1186`, `JumpPrimitive.swift:243` (the same file's `lineSpan`), `Surface/PaneSurface.swift:135`, and `Surface/ReadTierClickPlace.swift:188` and `:217`.

2. **`Features/Editor/LongBlockLayout.swift:61-63`, `:46-47`, `:301-302`**
   - Claim: "PROVISIONAL in full: QUESTIONS #39 … exists so she rules having felt it"; "default ON — she must be able to feel it before ruling on Q3."
   - Reality: QUESTIONS #39 reads "Status: ANSWERED (2026-07-27, the ratify walk): KEEP AS SHIPPED".

3. **`LongBlockLayout.swift:310`**
   - Claim: the width tracks "the dynamic gutter (`updateGutters`)".
   - Reality: `updateGutters` no longer exists. `EditorTextView.swift:426-431` says ProseGutter replaced it.

4. **`EditorTextView.swift:25-29`**
   - Claim: `isSoftNewline` is "TRUE only while a SHIFT-Return keystroke's own text insertion is running, and while the model deliberately re-plays one."
   - Reality: a third raiser exists at `:218`, the list door's continuation newline at the end of the document (18c R1-1).

5. **`EditorSurfaceController.swift:29-32` (and `:19-21`)**
   - Claim: "every body below is the EditorViewModel original verbatim"; the controller reaches storage "ONLY through the model's narrow seam primitives".
   - Reality: this was the 13b-3C move contract (commit 59f12e2ab, about 1,090 lines at the time). The file is now 3,342 lines after 72 commits. `applyDifferential` also calls `model.programmaticReplace`, which is not in the listed set.

6. **`EditorSurfaceController.swift:290`**
   - Claim: "(`surfaceMatches` skips it)".
   - Reality: no such symbol exists. The echo check is `EditorProjectionPolicy`'s `matchesSurface:` / `ledger.matches` (`EditorViewModel.swift:945`).

7. **`EditorSurfaceController.swift:2652`**
   - Claim: "the same accessor-in-a-loop class as `planVisibleTakeEdit` above".
   - Reality: no such function exists anywhere.

8. **`Features/Takes/TakesStructureController.swift:344-345` and `:375-377`**
   - Claim: "the duplicating default"; "⌘⇧D on a fanned block now runs the DUPLICATING divide (her Q-M2 shape)".
   - Reality: the same function at `:411-419` runs `runKeepOnTopDivide` ("KEEP ON TOP (her ruling U-2), superseding 13j J4"), and AppSpec §9 makes keep-on-top the default. The doc comment and the inline comment of one function contradict each other.

9. **`TakesStructureController.swift:373`**
   - Claim: "pinned as such: `theTakesPlanAndWritesPlanAgree`".
   - Reality: that test was removed in ddf86b706 (13e ladder round A).

10. **`Features/BookView/ArrivalsReviewRules.swift:21-23`**
    - Claim: the header's type inventory lists `ArrivalsReviewExit`.
    - Reality: that type has never existed. `git log -S` finds only the commit that wrote this comment. The file's real fourth type, `ArrivalRowFit` (`:284`), is not listed.

11. **`Features/Library/LibraryViewModel.swift:124-128`**
    - Claim: today's entry "creates OR opens (the operations layer decides — one entry per calendar day)"; the Journal is "created + pinned + designated".
    - Reality: VX-797 made several entries a day legal (`Operations+Container.swift:45-50`; AppSpec §9 `newJournalEntry`). The Journal is born *starred*, and "Pin to Top" now means `setMembershipPinned`, a different act. `BookStructureModel.swift:1254` repeats "CREATE-AND-PIN".

12. **`Features/ReadTier/ReadPostViewModel.swift:445-450`**
    - Claim: the prose-column derivation is "the only correct answer once this surface reserves one" (a decoration lane).
    - Reality: the same file says at `:328-332` that "The lane is retired", and `DecorLaneReservation` no longer exists.

13. **`ReadPostViewModel.swift:5-7`**
    - Claim: "every unfocused post renders through this".
    - Reality: this is overbroad now. Compare's columns, which are other posts, render through `PaneSurfaceView` read panes (`CompareBoardView`). Read's edit face renders through SwiftUI `FlowParagraph`.

14. **`Core/Views/SidebarLayout.swift:15-18`**
    - Claim: consumers are SidebarNoteBox, SidebarView and three test files, "plus one doc reference in BookView".
    - Reality: it is also used in code by `MCPTrailSection`, `RootView`, `AppSettingsView`, `SidebarSectionWindow`, `SidebarSearchField`, `OpenListDrag`, `BookNavigatorFollow`, and at least six more test files.

15. **`SidebarLayout.swift:59-64`, `:121`**
    - Claim: "the three headed groups (starred · the note's rail · the Open strip)".
    - Reality: `SidebarView.swift:362-365` counts four, adding the footer/AI section.

16. **`Features/Editor/EditorFind.swift:9-10`**
    - Claim: "whole-library body search are recorded future scope (owner 13e)".
    - Reality: it shipped at 13o (AppSpec §12, "Search is the one finder").

17. **Systematic PROVISIONAL rot:**
    - `BookStructureModel.swift:68` (#45(e)), `PagedReadModel.swift:21` (#45(b)), `SpreadBookView.swift:218` (#44(a)), `ReadModeView.swift:193` and `BookIndexView.swift:1062` (#110) all still say PROVISIONAL.
    - QUESTIONS records #44 and #45 as ANSWERED or RATIFIED at the 13d sitting (2026-07-28), and #110 as RATIFIED.
    - With finding 2, every PROVISIONAL label tied to a QUESTIONS number that I checked (six of six sites) points at a question that has since been answered.

**Soft finding, not counted.** `EditorViewModel.swift:1485-1488` states the macOS 26 widening (`{2,5}`) unconditionally. TEXTKIT2_NOTES' 18k C8 entry later showed that it depends on object identity. The clamp built on it is correct either way.

**Checks that held.** The header's claim that nothing touches `.layoutManager` is true for the whole Mac target. The FallbackCanary banner and its disarm path match the code. ReadEditPane's "the ONE `PaneTextAuthority` the `BlockTOCViewModel` owns" matches `BlockTOCView.swift:94`. The "no business rules here" claims in LibraryViewModel, BookViewModel and EditorViewModel hold in substance: rules are delegated to ops or the shared brains. The P3 / PaneTextAuthority descriptions match today's single-live-pane shape.

### Pointer rot

- **`notes/` file paths:** 29 of 29 distinct paths resolve (three were split across a line wrap). But only 34 of 44,007 comment lines carry a path at all.
- **Bare ruling ids** (R-13u-9, P-1076-1, A47c, U-B5, J30, R-VX170-1 and so on): 15 of 15 resolve to at least one notes file, but only by grep — no path is given.
- **QUESTIONS #N:** the numbers resolve, but the status words around them rot (finding 17).
- **"KnownIssues row N" (82 lines):** effectively 0% directly resolvable. `notes/KnownIssuesAndTechDebt.md` is now a 703-byte redirect, and the frozen archive's table rows carry no numbers. Resolving one means grepping plan files or git history.
- **Symbols, random hand-check:** 21 of 21 resolve.
- **Symbols, targeted hand-check:** 5 dangling — `updateGutters`, `surfaceMatches`, `planVisibleTakeEdit`, `theTakesPlanAndWritesPlanAgree`, `ArrivalsReviewExit`.
- **Symbols, automated scan:** 3,419 distinct backticked identifiers appear in comments.
  - 446 (13%) have no definition by that name, and 100 appear nowhere in code.
  - Of about 45 of those 100 that I inspected, roughly three-quarters are deliberate tombstones ("`fanAction` + `enum FanAction` lived here…", "It was minted as `showsSortDoor`…") or Apple/private API names. About a quarter are dangling.

### Duplication of canon and of rulings

Verbatim copies of canon phrases are rare (each appears at most twice). The duplication is paraphrase and restated rulings:

1. **The U-2 keep-on-top ruling** ("2026-09-06, SUPERSEDES 13j J4") is restated six times: `FannedDefaults.swift:9` and `:69`, `EditorSurfaceController.swift:310` and `:574`, `TakesStructureController.swift:412` and `:551`. A seventh site (`:375`) was never updated — that is finding 8, and it shows how restatement rots.
2. **`EditorTextView.swift:190-197`** restates AppSpec §7's Return-key paragraph (the chip, ⇧⏎, a selection, an all-tail note).
3. **`QuietReceiptLine.swift:12-19`** restates AppSpec §12's message rule: receipts only on the quiet line, refusals and offers always toast, and VX-676's standing-offer exception.
4. **The M1b Replace All measurement** is carried twice: `EditorFind.swift:15-33` and `EditorTextView.swift:345-350`.
5. **`TimelineView.swift:5-12`** restates the strict-stamp semantics, and **`LongBlockLayout.swift:8-18`** restates TEXTKIT2 §2 and AppSpec §15 risk 2.

### Ten worst noise examples

1. **`TakesArticleScroll.swift:5-29`** — the header is a commit message: "THE SPLIT IS A MOVE, NOT A CHANGE… not one test was edited… It grew to 876 of `TakesBoardLayout`'s 1,302 lines across three rounds".
2. **`SidebarLayout.swift:5-18`** — the story of the file's hoist ("The file's address is the whole fix; not a line of it changed"), with a stale consumer list attached (finding 14).
3. **`SidebarLayout.swift:70-79`** — a comment about an earlier comment: "this paragraph used to spell the sum out — 'each a 22-pt header … = 233'".
4. **`LibraryCatalogModel.swift:1013-1018`** — a tombstone for deleted code: "`blockCap`, `truncatedKinds`, `listingIsTruncated` … are gone".
5. **`EditorViewModel.swift:87-94`** — a diff statistic: "the ~25 bare `statusMessage = …` assignments … keep behaving exactly as they did without a single edit".
6. **`QuietReceiptLine.swift:28-30`** — review bookkeeping: "round 1's J31, RE-TAKEN at round 2's J39 … corrected at round 3's N1".
7. **`EditorTextView.swift:117-130`** — the ladder history of a Bool's drain rule: "Round 1 drained at the end of the NEWEST arming… how this seam earned its second finding".
8. **`EditorViewModel.swift:4138-4162`** — "U4's first cut here, CORRECTED by measurement … Both were wrong". The useful rule is in there, wrapped in the narrative of how it was found.
9. **`TimelineView.swift:14-21`** — the story of a restyle (KnownIssues row 54, "found by 18j's dark sweep").
10. **`EditorSurfaceController.swift:104-117`** — a cost note that keeps "the ladder's round 1 caught an interim pair here citing that table for values it does not hold".

### Five exemplary comments (mostly TextKit 2 workarounds)

1. **`JumpPrimitive.swift:366-383`** — on macOS 27, `layoutViewport()` moves the clip (+29 / −23.23 pt measured). It explains why the correction loop would wrongly report convergence, what the fix does ("re-assert once, a clamp at a shrunken max is not a displacement"), and when none of it runs. It matches TEXTKIT2 §3's 27.0 entry.
2. **`EditorTextView.swift:331-355`** — the finder's replace callback always answers NO. It quotes `NSTextFinder.h`, cites the measured coalesced `{4,48}` transaction, and says why the block-routed pipeline can't accept it.
3. **`EditorTextView.swift:646-668`** — AppKit's four-step drag sequence, with the measurement that `prepare` returns false for a custom pasteboard type, and why the test suite was green over the bug.
4. **`LongBlockLayout.swift:393-422`** — the "refresh nudge": a display pass measurably does nothing and `needsLayout` re-frames. The comment then proves the trigger cannot loop.
5. **`StructuralSeamEdit.swift:14-42`** — the three guard layers, an honestly documented residual, and "never from diffing", with the reason each one exists.

Also good: `JumpPrimitive.swift:228-237` (enumerating from the end-of-document location yields no fragment) and `EditorTextView.swift:1177-1184` (why `.ensuresLayout` and not `options: []`, measured).

**A gap in the TextKit 2 comments.** Several version-keyed measurements live only in code: `EditorTextView.swift:345` and `:656` and `EditorFind.swift:15` (all macOS 26.5.2), `JumpPrimitive.swift:267-274` (27.0), the SwiftUI orphan surface at `EditorTextView.swift:377-385`, and the needsDisplay/needsLayout fact in LongBlockLayout. None is indexed in TEXTKIT2_NOTES, and only one carries "Re-measure at the next point release". The 26.5.2 facts have not been re-checked on 27.0.1. The code paths are defensive, so they are still correct, but nothing schedules the re-check at 27.1.

### Verdict and the practice I'd propose for editor-seam comments

**Would a pass pay?** Yes, targeted. Start with the seam files, which hold both the most valuable explanations and the most sediment: EditorTextView, EditorSurfaceController, EditorViewModel, JumpPrimitive and LongBlockLayout. Then the 60–65%-density files: TakesArticleScroll, SidebarLayout and BookOutlineHeights. A blanket rewrite would risk the measured mechanisms. The 17 findings above can be fixed mechanically now.

**Practice:**
1. **Measured TextKit 2 / AppKit facts:** keep the mechanism, the measurement, the consequence and the rule. Tag each greppably, for example `// TK(macOS 27.0.1; pin: FooTests.bar): …`, and list every tag in TEXTKIT2_NOTES §5 so each point release has a checklist.
2. **Provenance:** one line — `// VX-NNN · R-… — record: notes/plans/fixes/….md`. No ladder rounds, "first cut", diff statistics or her verbatim words in code; those belong in AppSpecRecord or the fix record.
3. **No status words in code.** Cite the QUESTIONS number alone; whether it is still PROVISIONAL lives in QUESTIONS.
4. **No inventories** ("its consumers are…", "the three X", "the only Y") unless a test pins them. Point to where the thing lives instead.
5. **One home per ruling.** State it once in the pure rule's doc, and point to it from other sites.
6. **Tombstones go in commit messages.** The exception is a deliberate negative-results ledger that prevents regression, like TypewriterScrollView's "mechanism history, kept because each choice failed differently".
7. **File headers:** what the file is and its invariants — no hoist or split story.

### Surprises

- There is no TODO/FIXME and no commented-out code anywhere in 116k lines.
- The measured TextKit 2 comments were the most accurate class I checked. All 17 confirmed errors are in things nothing tests: inventories, statuses, superseded rulings, renamed symbols.
- Comments cite almost no file paths (34 lines). Citations are unit codes like "13c 1A (A4)", "18k C6b" or "U-B5", which resolve only by grepping notes/. The 82 "KnownIssues row N" citations point at a ledger whose rows are now unnumbered.
- I found comments about earlier comments, and doc-vs-inline contradictions inside one function (`TakesStructureController` `:375` vs `:412`).
- About 1,200 comment lines carry her verbatim words or "her ruling" phrasing. The two-file rule keeps those out of canon but not out of code — and the repo is public.

### Report 4 — the rest of the Mac app (chrome, sheets, Settings, MCP and Protection faces)

# Comment survey: the rest of the Mac app (chrome, sheets, settings, MCP and Protection faces)

**Paths:** `ROOT` = `App/Variorum/Variorum/`. I made no edits.

**Operational warning:** the survey agents share one scratchpad, and its generic file names collided. My `files.txt`, `syms.txt` and `symsample.txt` were overwritten mid-run by another agent. I redid every count in a `macchrome/` subdirectory. Any agent that used those generic names may have contaminated numbers.

## Slice and sample

**Slice:** 181 files and 71,011 lines.
- ROOT's top-level files (RootView, VariorumApp, EditorCommands, ShellRouter, …).
- `Registry/`, `Surface/`, `Theme/`, `Workspace/`.
- Features: About, CalmAsks, Canvas, CommandPalette, Diagnostics, Export, Folder, Formatting, Help, Import, MCP, Onboarding, Pool, Protection, QuickNote, Readings, References, Settings, Shelf, Stars, Tags.
- Also the unassigned Tray, Tutorial, Updates, Versions and WhatsNew.

**Comment volume:**
- **Total:** 26,977 comment lines, 38% of the slice. 13,572 of them are `///` doc comments.
- **File headers:** 4,841 lines (18% of all comments), about 27 lines per file.
- **Structure:** 448 `MARK` lines and 1,433 empty `//` lines.
- **TODO/FIXME:** zero. There is effectively no commented-out code; the one hit is a quoted snippet inside a diagnosis log.

**Read in full:**
- `VariorumApp.swift`
- `Registry/Capability.swift` (1,311 lines, 77% comment)
- `Features/Stars/StarsModel.swift`
- `Features/Readings/MintGatheringSheet.swift`
- Settings copy files: `SavepointCadenceCopy`, `OwnershipSettingsCopy`, `ReceiptStyleCopy`, `ArrivalFlashCopy`

**Read substantially** (header plus 130–750 lines):
- `RootView.swift`
- `MCP/MCPDoor.swift`, `MCPPaneCopy.swift`, and `MCPPane`'s header
- `Settings/AppSettingsView.swift`, `SettingsShape.swift`
- `Shelf/ShelfViewModel.swift`, `QuickEntryBar.swift`
- `Readings/BookStateDoors.swift`
- `Onboarding/TourScript.swift`
- `CalmAsks.swift`
- `Tags/MastheadTagCluster.swift`
- `Formatting/MarkdownActs.swift`
- `Workspace/WorkspaceNavigation.swift`
- `Theme/EditorTypography.swift`
- `Protection/WordsBandCard.swift`
- `QuickNote/GlobalHotKey.swift`

**Headers or all comments only:** `Tray/TrayPanel`, `ShellRouter`, `ICloudDriveOffer`, `UpdateChannel`, `FolderView`, `ExportModel`, `CommandPalette`.

**Spread sample:** 53 comment blocks taken systematically (every 97th of the 5,788 blocks outside headers), each read with the code line after it.

## Class distribution (share of comment lines, my estimate, about ±5 points)

| Class | Share | Notes |
|---|---|---|
| A — contract, why, invariant | ~38% | Real and often excellent: pure-rule tables, P1/P3 reasoning, race orderings, "never re-add X — pinned by test Y" guards. |
| B — standalone pointers | ~6% | Separately, ~19% of all comment lines (5,118) *carry* a provenance token (VX-, R-…, phase-unit id, ladder round, a date, "her words"). Most B lives as a prefix on A or D lines. |
| C — narration of adjacent code | ~8% | |
| D — history in code | ~22% | Her verbatim quotes (454 lines), ladder findings (471), "declared at last", rewording changelogs on copy strings, rejected-attempt stories, bug-diagnosis logs, tombstones for removed state. |
| E — stale or wrong | ~1% of lines | 16 confirmed below, plus 3 minor ones, from about 25 files read closely. Roughly 1 per 1,000 comment lines, concentrated in headers and in counts ("three doors", "nine panes", "two sections"). |
| F — TODO/FIXME, commented-out code | ~0% | The ticket discipline works. |
| G — file headers | 18% | About half is a purpose map (A-like), half is phase or sitting history (D-like). |
| MARK and empty `//` lines | ~7% | |

**Disposition:**
- **(a) Load-bearing:** ~45% (A plus the purpose-map half of headers).
- **(b) Replaceable by one pointer:** ~30% (D plus header history). I checked 8 of her verbatim quotes found in code: all 8 also live in plan files, and several are repeated in 2–3 code files.
- **(c) Droppable:** ~25% (C, tombstones, the orphaned doc comment, 20 "13s re-voices" deferrals, repeated rationale boilerplate, and the stale lines themselves).

**How chrome skews against core:**
- D runs higher in chrome than I'd expect in core. Copy constants carry a changelog of every rewording, view geometry carries walk findings and pixel measurements, and seeders and tours carry sentence-by-sentence revision history.
- There is an era effect. Files whose header opens with a VX ticket run at **25%** comment density (42 files). Files whose header opens with a phase id run at **40%** (130 files). The newer Protection faces, such as `WordsBandCard`, are lean: a header that maps the file's pieces, pointers to the Castle rules, light inline comments.

## Confirmed stale or wrong (each verified against the code)

| # | Where | Comment claims | Reality |
|---|---|---|---|
| 1 | `ROOT/Registry/Capability.swift:85-88` | "Whole-library body search remains future scope" (owner: the master plan row) | Shipped at 13o (FTS5, `Queries/SearchQueries.swift`); the master plan row is struck "ELEVATED to 13o". |
| 2 | `ROOT/Registry/Capability.swift:83-84`; `ROOT/Registry/CapabilityRegistry.swift:1416-1417` | ⌘K "searches the library's titles and names and never body text" | `CommandPalette.swift:25-27`: `case passage` is "a body hit — a passage of a note or a scrap" (13o U2). |
| 3 | `ROOT/Registry/CapabilityRegistry.swift:1413-1415` (also :124-125) | "the takes-aware act does not exist yet anywhere (13e's recorded future scope)" | `.replaceAllInEveryTake` exists; `Capability.swift:95-101` says "13e E9 — the takes-aware half … built". |
| 4 | `ROOT/Registry/Capability.swift:783-787` | Quick note is "ONE declaration behind three doors … The TRUE system-wide hotkey is out of v1" | It has four doors including `.systemHotKey` ⌃⌥⌘N (`CapabilityRegistry.swift:1842,1862`; `GlobalHotKey.swift`). The same file contradicts itself at :382-392. |
| 5 | `ROOT/VariorumApp.swift:488-491` | Same "system-wide hotkey is out of v1" | Contradicted by :33-38 of the same file and by `RootView.swift:661-667`. |
| 6 | `ROOT/RootView.swift:5-6` | "the FINAL sidebar (Shelf · Library · Pool · Blocks — R44)" | `SidebarView.swift:178-184`: Bookcase · Library · Pool · Snippets (+ Archived), as AppSpec §12 says. |
| 7 | `ROOT/RootView.swift:354-355` | "`.ignoresSafeArea` above takes the band itself. A TRY … one modifier to put back" | There is no `.ignoresSafeArea` in RootView. `VariorumApp.swift:124-126` records that modifier as measured and **rejected**. |
| 8 | `ROOT/RootView.swift:109-110` | `/// 13f W10b: the released original the lineage door asked to see…` | An orphaned doc comment: its property is gone, and it sits between two "(… LEFT this view …)" tombstones. |
| 9 | `ROOT/Features/MCP/MCPDoor.swift:5-7` and `:444`; `ROOT/VariorumApp.swift:207-208`, `:296-300` | The door is "detached at lock and quit"; "a locked library serves no one" | Since VX-818 a lock *suspends* the host and connections live on (`MCPDoor.swift:471-512` `suspendForLock`/`detachForLock`; `MacWillLock.swift` `mcpServerSurvives`; AppSpec §12). `VariorumApp.swift:301-302` contradicts the lines just above it. |
| 10 | `ROOT/Features/MCP/MCPPane.swift:7-8` | 'SHARED PLACES ("Shared with AI" until 13n-c U2's VX-272)' | The live title is "Shared with AI"; she reversed it inside the pane (`MCPPaneCopy.swift:307-313`). |
| 11 | `ROOT/Features/Readings/MintGatheringSheet.swift:7,15-16` | Opened by "Create Smart Book"; the "smart book" wording "stays until 13i-d's sweep" | `RuleEditor.swift:110` `mintTitle = "Create Gathering"`; `NewBookSheet.swift:37`. |
| 12 | `ROOT/Features/Readings/BookStateDoors.swift:83-84` | Whether the operations refuse a gathering's Finish is "proposed … and stopped for the architect" | `Operations+Reading.swift:364-365`: `lockReading` throws `wrongReadingKind` for any non-book (AppSpec §9). |
| 13 | `ROOT/Features/Settings/SavepointCadenceCopy.swift:8-12` | "three others" insure text and stay on in every mode | Canon (OverallModel §3, AppSpec §9) adds `insureTakes`, `restoreCommit(insuringBuffer:)`, `moveSpanToNewTake`'s pre-move savepoint and the MCP `edit_take` bracket; all exist in Operations. **The user-facing `insuranceNote` (~:44-49) still names only three.** |
| 14 | `ROOT/Features/Tray/TrayPanel.swift:21-31` and `:52-55` | "THE TWO SECTIONS: Deleted / Preserved originals"; "NO COUNTDOWN HERE … before the clock exists" | `TrayFilter.swift:42-47`: views are leaving/archived. `TrayPanel.swift:137-142`: `daysLeftLabel`, "The countdown (13j J1 — 30 days)". `:249` itself says Preserved originals left. |
| 15 | `ROOT/Workspace/WorkspaceNavigation.swift:17` | "Today exactly one pane exists" | `WorkspaceModel.swift:223-248`: `openBeside`/`closeSplit` mint `pane-N`. |
| 16 | `ROOT/Features/Settings/AppSettingsView.swift:27,32` | "nine panes"; "General stays SHORT (six catalog rows …)" | `SettingsPane` has 11 cases; General renders 7 rows (`:145-146`); the pin allows ≤7 (`SettingsShapeTests.swift:246`). |

**Three softer drifts, also verified:**
- **Tag delete:** `Capability.swift:1171-1172` says the tag delete "is unrecoverable". Since VX-247 it has a ⌥⌘Z entry (`Operations+Tag.swift:126-149`); only the Trash road is missing.
- **Unrecoverable acts:** `CapabilityRegistry.swift:1108-1112` says Delete Now and Empty Trash "are the only unrecoverable acts in the app". `.deleteEmptyBlocks` and `.deleteCommentForever` have since joined them.
- **Stars storage:** `StarsModel.swift:13-14` says the model observes "the core's one `setting` row". Stars are now a union of that list and `reading.starred` (`AppearanceQueries.swift:291-305`).

## Pointer rot (low; the real problem is live links beside dead prose)

**Direct pointers:**

| Pointer type | Tested | Result |
|---|---|---|
| `notes/` file paths in comments | All 37 distinct paths | 37/37 resolve. 4 only look broken because they wrap across comment lines. These paths appear on just 55 lines in 71k. |
| Ruling and finding ids (R-13ic-4, P-13nb-U1-9, A-809-21, W-UX-18, F-BSEED-4, …) | 20 sampled | 20/20 found in notes. |
| QUESTIONS numbers | 9 | 9/9 present. |
| Symbols | 86 (39 type names, 47 member references) | ~100% resolve. Every grep miss was an AppKit type or a symbol that does exist (`BookView.init`, a typealias). |

**Indirect pointers (soft rot):**
- **"KnownIssues row N" (46 lines):** these point into a ledger that is frozen and unnumbered (`notes/KnownIssuesArchive-2026-10-06.md` has no row numbers). They resolve only by searching plan files.
- **"ledger row N" (73 lines), "the sitting record §N" (57), "the plan's U3 RECORD" (~32):** each resolves only if you know which plan file the phase id maps to.
- **`RootView.swift:120`, "CLAUDE.md's P39 refinement":** P39 is no longer in CLAUDE.md; it lives in `notes/ProcessHistory.md`.

## Duplication of canon

Literal copying of SurfaceContracts is rare: of 14 distinctive contract phrases, each appears in code 0–1 times. The duplication is paraphrased contract plus verbatim record quotes.

1. **`MCPDoor.swift:282-290` (`ShowOffer` doc)** restates SurfaceContracts' standing-offer sentence: replaced by a newer ask, ends when its client disconnects, ⌥⌘O takes it first.
2. **`MCPTrail.swift:113-124` (`groups(showing:)`)** restates SurfaceContracts' AI-section line: "Navigation asks float to the top — each client's asks above its notices, ask-holding groups leading the section".
3. **`CalmAsks.swift:5-37`** restates SurfaceContracts §The app: "No popup greets a first open … wait for days of use and calm moments and are always answerable in Settings". Keeping the numbers in code is right; restating the rule is not.
4. **`OwnershipSettingsCopy.swift:11-14`** restates AppSpec §7's `hide_owned_default` note: "Library EXEMPT".
5. **Her quotes repeated across code files.** "history is quite similar to commit" appears in 3 files, "i don't even konw if we need…" in 2 (`VariorumApp.swift:99`, `RootView.swift:348`), "rule-less gathering" in 3. All of them are already in plan files.

## The 10 worst noise examples

1. **`Tutorial/TutorialSeeder.swift:867-880`** stacks five revision layers on one tutorial sentence (VR-122 → 13g R1-2 → 13u3 UNIT C → 13i-d U7 → 13s-b U1b). `:845-851` does the same.
2. **`Registry/Capability.swift`** repeats "on the `.moveTakeEarlier`/`.moveTakeLater` grounds … one declaration could not say that" 17 times. Most enum cases also carry an origin story ("declared at last", "Her report at 13j's close…"). Roughly 70% of its 1,020 comment lines are case provenance.
3. **`VariorumApp.swift:98-134`** is 37 lines on a window-title experiment, including two rejected attempts and "recorded because the wrong conclusion was one screenshot away". `RootView.swift:348-356` partly repeats it.
4. **`VariorumApp.swift:284-302`** stacks six tickets' amendments on one call (13p, pre-13u, VX-394, 13n-b, VX-548, VX-818), and the later ones contradict the earlier.
5. **`RootView.swift:101-113`** has three "(… LEFT this view at …)" tombstones plus the orphaned doc comment (#8 above).
6. **`MCP/MCPPaneCopy.swift:26-40`** is a 15-line rewording history above one copy string; the pattern repeats across the file's 816 comment lines.
7. **`Workspace/NoteWindowView.swift:~214-290`** is a 76-line bug-diagnosis log ("the trace kept below") with quoted 13g-era code.
8. **`Readings/ReadingsViewModel.swift:174-178`** records an error message's earlier wording.
9. **`Settings/AppSettingsView.swift:993`** reads "13j batch 6b: and for the pruning setting, the same shape." `Onboarding/TourEngine.swift:423` reads "The on-screen fanned blocks' take counts (the badges)." Both are pure narration.
10. **"13s re-voices" appears 20 times** (for example `CalmAsks.swift:405`, `BookStateDoors.swift:170`, `OwnershipSettingsCopy.swift:9`, `WhatsNew/ReleaseNotes.swift:106`). It defers to 13s-a, whose master-plan row still says "remains" after the launch.

## Five exemplary comments

1. **`Theme/EditorTypography.swift:122-136`** measures the ink provider's per-draw cost and states the rule it implies: "the provider must stay a table lookup". This is a constraint a future change would otherwise break.
2. **`Formatting/MarkdownActs.swift:8-43`** makes one architectural claim, shows why cross-block restructuring is unreachable *by construction*, explains why the target is the first responder, and says why the target must be "OURS".
3. **`Registry/CommandRouter.swift:512-520`** gives the aborted-round window's ordering argument: a non-obvious race, and why the code is safe.
4. **`Shelf/QuickEntryBar.swift:24-36`** states "THE BOX ONLY CLEARS WHEN THE NOTE ACTUALLY EXISTS", with the reason, and why the quick-note pad deliberately differs.
5. **`Registry/CapabilityRegistry.swift:1089-1114`** states the confirmation-consistency principle ("RECOVERABILITY × SCALE, not destructiveness"). Its shape is exemplary, but see the surprises below.

Runners-up:
- `CanvasViewModel.swift:488-492`: "a true statement about rows and a lie about what she did".
- `WorkspaceNavigation.swift:96-100`: "If this ever answers more than one, the flight latch must move … BEFORE that ships".

Every exemplary comment states something true now plus its reason, and carries few ids.

## Verdict: would a cleanup pass pay?

**Yes, if it is targeted rather than a sweep.** In priority order:

1. **Fix the confirmed stale claims.** They are concrete, and #13 has already let a user-facing string drift.
2. **Rewrite the biggest headers** (about 30 files over 30 lines) into: purpose, the file's pieces, its invariants, one record pointer.
3. **Collapse amendment stacks** to the current statement plus one pointer.
4. **Delete** tombstones, the orphaned doc comment and narration.
5. **Strip copy-constant changelogs** down to a one-line truth constraint plus a pointer.

The likely yield is cutting 25–30% of this slice's comment lines (about 7–8k) with no information loss: I sampled 8 of her quotes and all live in plan files, and all 37 cited paths resolve. Leave the A layer alone.

**A practice for view and chrome comments:**
- Apply the two-file rule to code. A comment says what is true now and why the code must stay that way. History, her quotes, ladder findings and dates go to the plan or fix record.
- Amend in place. When a ticket changes what a comment describes, rewrite the sentence; never append a "VX-NNN:" paragraph under the superseded one.
- Put at most one pointer per block, at its end, as ids rather than narrative.
- For copy constants, write a single "must say / must never imply" line, with no rewording history.
- Don't write counts or enumerations of other code ("three doors", "nine panes") unless a pin derives them.
- Add no tombstones for removed state, except a guard line that names its pin.
- Add a closeout step: grep the comments on the surfaces a run touched for claims the run invalidated. This is the comment twin of the existing "rulings reconciled" step.

## Surprises

1. **The failure mode is live pointers beside dead prose.** Almost every stale claim sat next to a valid ticket id.
2. **Comment stacks contradict themselves inside one block or file:** `VariorumApp.swift:296-302`, `MCPDoor`'s header against its body, `TrayPanel`'s header against its body, `Capability.swift:382` against `:786`. The append-only habit is being applied to comments, where it doesn't belong.
3. **A stale comment hid stale copy.** `SavepointCadenceCopy`'s own doctrine ("the help copy must not overclaim") is now violated by its user-facing `insuranceNote`, which leaves out four insurance occasions.
4. **Canon is stale too.** AppSpec §12 and SurfaceContracts both say Settings has "nine searchable panes"; the code has eleven.
5. **A cross-cutting product rule lives only in a code comment.** The confirmation-consistency principle (`CapabilityRegistry.swift:1089-1114`) appears in no live canon file (only archives and plans), and it has drifted.

### Report 5 — Shared/, VariorumMobile/, Tests/, Tools/

# Comment survey: Shared/, VariorumMobile/, Tests/, Tools/

I only read files. Nothing was edited, no git state was touched, and no subagents were spawned.

## Sample

I read these files in full or in large parts and verified their claims against the code:

- **Shared:** `EditorBrain/EditorEditRouting.swift` (full), `AppSession.swift` (full, 1,121 lines), `EditorBrain/TypedReturn.swift` (full), `StatusCenter.swift` (full), `CaptureMicrosyntax.swift` (full), and the headers of `Theme/ThemeStore.swift`, `AuthSession.swift`, `BlockHistoryFace.swift`, `LibrarySortWords.swift` and `Protection/ProtectionWords.swift` (around line 1200).
- **Mobile:** `Shell/MobileShellRouter.swift` (lines 1–220), `Shell/MobileQuickNote.swift` (1–330), `Write/MobileKeyboardBar.swift` (1–260 plus spot reads), `Shell/MobileMessageLine.swift` (1–200), `Write/MobileStructural.swift` (1–150), `Write/MobileEditorViewModel.swift` (1–140 and 2250–2360), `Write/MobileUndoDoor.swift` (header and redo), `Shell/MobileSettingsView.swift` (header).
- **Tests** (all in the core package; the app's walk and UI suites are outside this slice):
  - Operations: `StructuralDivideTests` (1–260)
  - Sync: `SyncConvergenceTests` (1–170), `SyncReconciliationProbeTests` (header, 480–580, 910–930)
  - Domain rules: `BoundarySnappingTests` (1–170), `GatheringLaneMoveTests` (1–110)
  - Tour: `TourWalkTests` (header)
  - Harness: `Support/OperationsHarness` (full)
  - Protection: `PairInvariantPinsTests` and `PairCatchUpTests` (the known-issue sites)
  - Probes: headers of `VX647…`, `VX670…`, `PurgeSweepCostProbe`
  - MCP: `MCPLibraryOnceServerTests` (one excerpt)
- **Tools:** `WalkKit/words-guard.swift` (full), `Release/verify-appcast.swift` (header), the `stage` script header, `StringsWorkbook/Sources/StringsInventory.swift` (header).
- **Mechanical sweeps across the whole slice:** pointer rot, ruling ids, symbols, TODO/FIXME, commented-out code, duplicated lines, and recurring idioms.

## How much comment there is

| Area | Lines | Comment lines | Comment share by **bytes** |
|---|---|---|---|
| Shared (159 files) | 44.7k | 17.4k (39%) | **53%** (1.24 MB) |
| Mobile (101 files) | 40.5k | 15.9k (39%) | **53%** (1.03 MB) |
| Tests (668 files) | 183k | 31.6k (17%) | **22%** (2.18 MB) |
| Tools (24 .swift files) | 2.3k | 0.4k | small |

Line counts understate the weight. App comment lines are long, so **more than half of every byte a session reads from Shared or Mobile is comment**. That is about 550k tokens across the two areas.

## Class distribution (estimates)

These are judgment estimates from the files above, cross-checked against a stride sample of comment lines and marker counts (ladder, round, batch, "used to", quotes, pointers).

| Class | Shared | Mobile | Tests |
|---|---|---|---|
| **A** contract or rationale (what is true and why) | ~45% | ~50% | ~65% |
| **B** pure pointers (`(13l L-d)`, `VX-657:`, `R-…`, `notes/…`) | ~8% | ~7% | ~10% |
| **C** narration of what the next line does | ~4% | ~5% | ~5% |
| **D** history in code (ladder rounds, "used to read", her quotes, phase/batch provenance) | **~30%** | **~25%** | ~12% |
| **E** stale or wrong | <1% (but see below) | ~1% | <0.5% |
| **F** commented-out code, TODO/FIXME | **0** | **0** | **0** |
| **G** file headers | ~12% | ~12% | ~8% |

- **F is literally zero.** There are no TODO, FIXME, XXX or HACK markers in any of the 952 files. All 78 hits from a commented-out-code regex were prose.
- **D is the bulk of the noise.** Its signature forms:
  - **Correction in place.** A doc keeps a wrong old sentence plus a note about its correction. I counted 15 "used to read/say/claim/name" passages in Shared and Mobile.
  - **Doubly-cited rulings.** Her verbatim words appear in code and also in `notes/`.
  - **Headers that are changelogs.** For example: "Stage 3 batch 1 … Parity round Stage B … VM-53 + VM-27 …".
- **G headers often drift.** They were written at a file's first batch and appended to rather than rewritten, so the header describes the file's birth rather than its present (findings 3–5 below).

## Confirmed stale or wrong comments (each verified against the code)

1. **`Shared/AppSession.swift:216-220`** (the `undoStack` doc).
   - Claim: "what the phone has no door for is REDO, and that is a mobile batch's".
   - Reality: the phone has a redo door. See `VariorumMobile/Features/Write/MobileUndoDoor.swift:266` (`func redo()`, whose header reads "THE STRUCTURAL UNDO/REDO DOOR") and `MobileNoteActions.swift:373` (`redoRow`).
   - This comment is itself a self-correction paragraph ("13l L-d corrects 'with no undo UI yet' …"), and it went stale anyway.
2. **`Shared/Theme/ThemeStore.swift:11-14`**.
   - Claim: "MOVED here … so the phone wears the library's voice and palette through the same store (her LK-1/LK-2: voice and palette follow the synced library…)".
   - Reality: since VM-247 the phone lays its own look over the library's settings. See `MobileShellRouter.swift:120-122` (`look.choice.over(theme?.settings …)`) and `:183-189` (the library's `theme_voice` is never written from the phone). AppSpec §12 says the phone's look is "never read from or written to the library's synced settings".
3. **`VariorumMobile/Features/Write/MobileStructural.swift:52-54`**.
   - Claim: "Structural UNDO stays Mac-side in v1 (recorded deliberate absence): divide and merge are reversible pointer moves the Mac's ⌥⌘Z … recover."
   - Reality: the same file's doors offer Undo — `:346` and `:869` call `model.report(nil, action: .undo, line: .removal(.structural))`, and `:617`, `:673`, `:768` do the same with words. `MobileUndoDoor` is the M20 door.
4. **`VariorumMobile/Features/Write/MobileKeyboardBar.swift:5-9`** (file header).
   - Claim: the bar's acts are "B · I · # · • · ☑ · ⇥ · ⑂ (LK8's ruled eight MINUS ⋯ … a door that can never act … isn't rendered)".
   - Reality: ⋯ is rendered (`:737` `blockMenuItem`, `kbar.block`, labelled "S4 batch 1"). The resting bar is Aa · ⑂ · ⋯ (the same file at `:72`), and the formatting strip has eleven acts (`:473-477`). The header contradicts the file's own property docs.
5. **`VariorumMobile/Features/Write/MobileEditorViewModel.swift:10-11`** (header).
   - Claim: "Structural gestures, takes UI, markdown, and find are LATER batches."
   - Reality: the class composes `takes`, `takesBrowser`, `structural`, `blockMenu` and `undoDoor` at `:66-84`.
6. **`Tests/VariorumCoreTests/SyncReconciliationProbeTests.swift:492-494`**.
   - Claim: "THE DESIRED CONTRACT (`withKnownIssue`-wrapped, citing RUN B ledger row 9 — B2 unwraps this…)".
   - Reality: the file has no `withKnownIssue` call. The body's own "THE HEAL … UNWRAPPED at B2 Phase 2" note (around `:550`) asserts the heal.
   - The test is still named `p8AHeldPushAcrossThePurgeWindowJamsThePullForever`, which is now the opposite of what it proves.
7. **`Shared/Protection/ProtectionWords.swift:1205`**.
   - Claim: it cites `` `confirmLeavesCastle` `` as the shipped idiom.
   - Reality: the symbol has no declaration anywhere. It went with VX-329's deletion of the old road (commits `67ff62719` and `cf6022ca6`).
8. **`Tools/WalkKit/words-guard.swift:12-13`**.
   - Claim: the marker strings live at ProtectionWords `:694`, `:696` and `:679`.
   - Reality: they are at `:708` (`wordsLookWrittenDown`), `:710` (`wordsLookWarning`) and `:693` (`wordsLookShow`). The strings still match, so it is harmless today, but all three line pointers are wrong.
9. **`Tools/StringsWorkbook/Sources/StringsInventory.swift:1`**, plus 9 sibling files that say "BRANCH-ONLY".
   - Claim: "BRANCH-ONLY tool code (`tools/strings-workbook`; never merges)". The record `notes/plans/strings-workbook-record.md:1` and `:11` says the same.
   - Reality: the code is on `main`, added by `8f22d6f4a` (2026-10-05). Either the header is false or the branch merged against its own rule. **She may want to know which.**
10. **Softer (a stale deferral pointer).**
    - `Shared/SyncStatusViews.swift:10` and `VariorumMobile/MobileStoreFailureView.swift:7` say "Functional and unstyled (Phase 13 owns beauty)". The Phase 13 design passes closed long ago, and `SyncStatusViews` already reads `tokens.`.
    - The Mac's `ReferencePanel.swift:13`, outside this slice, carries the same line.

Near-misses I checked and found accurate:

- the `exactCost` claim ("BOTH `recordAutosave`s now read it");
- the four `StatusForwarder` users;
- the phone's wordless-Undo claim;
- `onFirstWrite` being wired only on the phone;
- "the phone has no direction control";
- the restore-predates-split warning ("the editor warns").

**Pattern:** 5 of the 6 content-stale app findings are claims about **the other platform** or about **absences** ("the phone has no…", "stays Mac-side", "LATER batches"). Parity work keeps falsifying them, and nothing pins the sentence.

## Pointer-rot spot check

- **`notes/` file paths:** 104 of 104 unique full paths resolve (100%).
  - Basename-only `.md` tokens: 153. Every unresolved token turned out to be a test fixture name (`a.md`, `untitled.md`), a runtime file (`RESTORE.md`), or a fragment of a path split across lines.
  - I checked the split-path cases directly (for example `vx-912-open-source-gating.md`, `vx-266/second-opinion-apple-facts.md`, `notes/author-reports/2026-08-23-device-walk-and-product-asks.md`) and all resolve.
- **Ruling ids:** there are 348 unique R-/P- ids in the slice. A sample of 16 all resolved in `notes/` (1 to 15 files each), so 100%.
- **Symbols:** I checked about 37 backticked symbols named in comments, including `MultiBookEditNote`, `BranchDoorFlushTests`, `VM61MacStatusSeamPinTests`, `KeepOnTopDivide`, `snapToInteriorBoundary`, `caretLandingAfterRemoving`, `StructuralFlightFence`, `MobileChangedCharactersCapture`, `MobileFallbackCanary` and `reapplyStructural`. **36 of 37 resolve.**
  - The one miss is `confirmLeavesCastle` (finding 7).
  - Retired names such as `starLimitReached`, `noDailyBook` and `readingArchived` appear only in comments that correctly call them retired.
- **Line-number pointers:** 3 of 3 wrong (finding 8).

**Conclusion: addresses almost never rot; content does.** The house's pointer discipline works. What rots is prose describing behaviour (findings 1–6), because a pointer marks a file or symbol, while the prose restates behaviour that keeps changing.

## Tests: is ruling-pinning accurate and useful?

- **Accurate, mostly.**
  - 464 of 751 `@Suite` names cite a ticket or ruling, and 295 cite a phase, batch or run.
  - Sampled ruling ids resolve.
  - Recent suites are excellent: `GatheringLaneMoveTests` ties each test to R-1036-31, R-1036-32 or L-6 and states "pinned on the pure layer".
  - Older suite names carry phase labels that no longer mean anything to a reader ("Divide, single-variant (Phase 3, Step 3)", "Two-client convergence (Phase 5, Step 7)"). They are harmless but are pure D-class.
- **Where it rots:** a test name or doc that described a *defect* is not renamed when the fix lands and the same test becomes its red-on-old pin (finding 6). That is the main test-side risk.
- **Known-issue and disabled tests:** there are 20 sites.
  - **`withKnownIssue` in Protection** (`PairInvariantPinsTests:217,222`; `PairCatchUpTests:408`): deliberate negative controls ("THE GUARD BITES … the pins above are green on both sides by nature") and a stated residual (R-arch-3). The reasons hold and the comments are exemplary.
  - **Gated probes** (`.enabled(if:)`, env-gated): 9 files, about 2.9k lines, including `VX647DeletedHistoryProbeTests`, `VX670TrashRoadsProbeTests`, `VX653LineageProbeTests` and `PurgeSweepCostProbe` (VX-1110).
    - Their headers say they "assert nothing" and are measurement instruments. The gate's reason ("the ordinary suite never pays") holds.
    - Their tickets are no longer open: VX-647, VX-653, VX-654, VX-670 and VX-1110 are absent from `notes/TICKETS.md`. VX-497, the apply-profile probe's ticket, is still listed.
    - So these are kept instruments for closed work, a retention call rather than rot.
- **Boilerplate share:** small.
  - Exact duplicate comment lines across Tests are only about 1.5% (461 of 31.6k).
  - Recurring forms: the Xcode template header (`//  VariorumCoreTests`, 72 files), `// MARK: -` (1,305 lines), and the "A JUSTIFIED EDIT, the ritual" note on a changed assertion (135 lines in 60 files).
  - The JUSTIFIED-EDIT notes are half history and half load-bearing; they usually explain why a fixture grants what it grants.
  - Most test comment weight is scenario and oracle explanation: worked offsets in `BoundarySnappingTests`, the staged race in `SyncConvergenceTests`, the "REPRODUCTION FACTS" in probes. That is the highest-value comment class in the repo.

## The 10 worst noise examples

1. `AppSession.swift:212-221`: a 10-line correction history on a one-line `let undoStack` ("13l L-d corrects … C2 ladder R1-4/R2-N1 had already corrected the older … claim"), and it is still wrong.
2. `AppSession.swift:676-682`: "(13l L-d — the line that used to follow claimed … That is INVERTED … the example was simply wrong.)" It preserves the wrong example in order to retract it.
3. `AppSession.swift:579-590` (`runCopying`): "The line here used to read *…* — true of the FLUSH and false of everything around it, which is exactly the falsehood LR-MINOR-2 corrected…"
4. `AppSession.swift:528-536` (`divergeForBook`): a doc that keeps a sentence and then a second paragraph announcing "that last sentence is RETIRED", plus "(until 2026-09-04, the retired bridge's landing)".
5. `EditorEditRouting.swift:65-73`: "**This sentence used to read '…', and it was written before 13l measured the macOS widening** …" This is on an otherwise excellent doc.
6. `MobileKeyboardBar.swift:157-164`: "(This paragraph read 'would allow 31 … to buy 3 pt' until 4.5d's cold review recomputed it … A file whose thesis is that duplicated derivations drift had one of its own.)"
7. `CaptureMicrosyntax.swift:73-131`: a 58-line rule doc on a two-line function that delegates to `CaptureTokens.parse`. The comment itself says the rule "stays recorded here and on `CaptureTokens`", so the same doc lives in two places on purpose.
8. `TypedReturn.swift:5-22` and `:152-164`: her R-13u4-2 quote, reproduced twice in one file. It is also in `notes/plans/phase-13u4-restyle.md`.
9. `MobileQuickNote.swift:131-146`: two nested italic history parentheticals ("4.5a fix round, NIT 13 — this used to say EVERY sentence…"; "The seal arm JOINED it at the VM-5 whole-round pass, MINOR 3…") inside a copy function's doc.
10. Changelog headers: `AuthSession.swift:5-18` ("Phase 9c Step 1 built… 14a RE-AIMS… returned at 14d … left again…"), `MobileSettingsView.swift:5-27`, and `StatusCenter.swift:5-62`, which carries three eras of the seam before the type begins.

## Five exemplary comments

1. **`EditorEditRouting.swift:88-155`** (`ArmedEdit.describes`): three numbered conditions, why the bound is asymmetric, what is deliberately *not* policed, and the stated residual risk. It is a contract a reviewer can check line by line.
2. **`EditorEditRouting.swift:233-243`**: why the assertion handler is `@TaskLocal` and not a `static var`. Swift Testing runs suites in parallel, so a process-global mute would switch the oracle off nondeterministically in other tests. This is pure mechanism.
3. **`AppSession.swift:274-279`**: "Over-counting is safe and under-counting is not, which is why this counts every call rather than trying to be clever." It states the invariant and why the code takes the shape it does.
4. **`StatusCenter.swift:191-197`**: "THE TRAP, named for the next author": `spoken` means what is *on screen*, not what was *said*, so a silence pin under `.off` is hollow. It prevents a specific future bug.
5. **`Tools/WalkKit/words-guard.swift:15-26`**: the fail-closed contract. Every AX answer is PRESENT, ABSENT or UNREADABLE, and anything unreadable is withheld at once. A security-relevant contract in 12 lines. In tests, `PairInvariantPinsTests`' "THE GUARD BITES (a negative control…)" and `BoundarySnappingTests:139-153` (the settle-pull arithmetic worked out) are of the same quality.

## Verdicts

**Shared: a pass would pay, if it is targeted.**
- Removing D-class and changelog headers would cut roughly 25–35% of comment bytes, which is about 13–18% of each file's tokens. These files (AppSession, StatusCenter, the EditorBrain) are read in many sessions.
- Two kinds of work:
  - Collapse every "used to read" passage into the corrected sentence plus one pointer.
  - Rewrite headers as present tense, 10 lines or fewer, with one pointer.
- Then audit every cross-platform or absence claim ("the phone has no…", "Mac-only", "LATER") against the code. Those are where the confirmed staleness lives.
- Do not touch the A-class mechanism docs on the editor seam. They are what makes that code reviewable.

**Mobile: the same verdict, slightly higher payoff per file.**
- Headers are Stage-N snapshots that later work contradicted (findings 3–5).
- `MobileEditorViewModel.swift` is 2,985 lines at 49% comment lines; a read of it is a large token bill.

**Tests: exclude them from a general pass.**
- Test comments are 22% of bytes and mostly A. Sessions read tests narrowly, one suite while writing or debugging, so the budget effect is small.
- Their comments are the oracles' explanations; deleting them costs more than it saves.
- Do only targeted fixes:
  - the probe doc and name in finding 6;
  - optionally, normalize phase-labelled suite names to behaviour names and keep the ticket in the doc;
  - a separate retention decision on the roughly 2.9k lines of gated probes for closed tickets. That is a code decision, not comment cleanup.

**Tools: no pass is needed.** Comments there are usage and contract. Fix findings 8 and 9.

## Practice to govern comments going forward

1. **A comment says what is true now and why, plus at most one pointer for provenance** (a ruling id, ticket or plan file). This is the canon two-file rule applied to code: her words, ladder rounds, dates and "this used to say" go to `notes/AppSpecRecord.md` or the fix record, and git keeps the old text.
2. **Correct in place.** Never keep a wrong sentence in order to retract it.
3. **A file header is the file's present purpose in 10 lines or fewer**, rewritten rather than appended when the file's role changes.
4. **Don't assert the other platform's behaviour or absences in prose.** If one is needed, name the pin that holds it. These are the claims that go stale (findings 1–5).
5. **No line-number pointers.** Name the symbol instead.
6. **A rule is documented in exactly one home**; other sites point to it (the CaptureMicrosyntax/CaptureTokens case).
7. **Review rule:** a diff that changes behaviour re-reads the comments within the changed type's scope, and the cold reviewer flags a stale neighbouring comment as a finding. This could be a one-line addition to `notes/REVIEW_PROMPT.md`, at her word. Today's process demonstrably corrects comments, as the many "used to read" notes show, but it does so by *appending*.
8. **Tests:** when a defect test becomes the fix's red-on-old pin, rename it and rewrite its doc in the same commit.

## Anything surprising

- **No TODO, FIXME or commented-out code in about 270k lines.** The ticket discipline really holds in code.
- **The self-correction pattern is itself a source of staleness.** The `undoStack` doc in `AppSession` is a paragraph about correcting earlier wrong claims, and it is wrong again.
- **`StringsWorkbook` is on `main` although its headers and record say it never merges** (finding 9). That may be a process slip, not just a comment slip.
- **Canon and code may disagree on churn.** `StructuralDivideTests.divideFeedsChurn` asserts `churn_accumulator == 10` after a single-take `divide`, and `Operations+Structural.swift:242` calls `registerTextChange(… charDelta:)`. AppSpec §9's conventions say "Structural operations stamp `last_touched_at` but never churn". §9's own per-op lines say "touch without churn" only for `divideDuplicating`, which implies plain divide is meant to churn. The test comment is accurate to the code; the convention line looks like the stale party. Worth a one-line ask to her.
- **Comment bytes in app code are 53%, not the 35–40% that line counts suggest.** The token cost of the house style is larger than it appears.
