# VX-1161 — The canon doc pass: execution plan and run record

**STATUS: OPEN (2026-12-02, the overnight kickoff at her word; the PR is HELD for her morning §9 read — her ruling, never permissions).**

**KICKOFF (for a fresh session).** VX-1161 (Umbrella, High) moves AppSpec §9's per-operation detail into a new explicitly-read canon file, `notes/OperationContracts.md`, so the auto-loaded set shrinks (the §12/SurfaceContracts precedent). Branch `vx-1161-canon-doc-pass`, worktree `~/dev/variorum-vx-1161`, off main at 1fde016ec (VX-1141's merge — this pass REQUIRES the comment rule and the reconciled canon, both in). One PR, HELD for her. `notes/SessionResiliencyProtocol.md` binds every session; the implementer keeps LIVE STATUS here, commits per piece, pushes after each.

**Her rulings (verbatim).** 2026-12-01: "I agree with everything you proposed for the doc updates. let's do that and make sure there's a cold review after of the changed claude.md and all of that, making sure the operationcontracts has all the needed information." 2026-12-02 (the overnight mandate): "i want this to finish overnight, ruling provisionally, docs pass done as discussed." Her §9 read gates the merge: she reads the new AppSpec §9 before this PR merges.

**The context.** `Tools/canon-size` after VX-1141: 150,538 / 150,000 (headroom −538) — the crossing this pass resolves. The pre-pass editions are ARCHIVED VERBATIM first (done, commit 055578359): AppSpec.md → `notes/AppSpecRulingsArchive.md`, CLAUDE.md → `notes/ProcessHistory.md`, each under a dated heading. The archived AppSpec edition is the completeness oracle: nothing §9 says today may be absent from the moved text.

## The work (one implementer; one acceptance unit — the doc move)

1. **Mint `notes/OperationContracts.md`:** ALL of AppSpec §9's per-operation detail, organized by §9's own subsection names (Blocks/variants/savepoints · The split taxonomy · Deletion/restoration/the tray · Posts/seals/extents/versions · Readings/intake/ownership · Tags/comments/presentation/references), NOTHING dropped, nothing reworded except connective tissue. A header states what the file is (the operations' full contract, the two-file rule's detail home; AppSpec §9 carries the conventions and one line per operation) and when it is read IN FULL (before touching `Operations/`, or any operation a surface calls).
2. **Slim AppSpec §9 in place:** KEEP the conventions block whole (including the churn/touch line VX-991 closed on, byte-identical) and the section preamble; each operation keeps ONE contract line (what it is, its one load-bearing rule) plus the pointer to OperationContracts; the quiet-auto-commit occasions list stays in §9 (OverallModel §3 points at it).
3. **Slim §7's column essays** to contract + pointer where an essay repeats what the DDL or OperationContracts now carries — the DDL itself UNTOUCHED, every `>` block kept where it states a rule found nowhere else; when in doubt a line STAYS.
4. **CLAUDE.md's source-of-truth list** gains `notes/OperationContracts.md` — "read in full before touching `Operations/` or the operations a surface calls" — in the explicitly-read list beside its kin.
5. **Both skills' preflight lists** (`.claude/skills/run-phase/SKILL.md`, `.claude/skills/architect-phase/SKILL.md`) name OperationContracts in the preflight reading where the phase touches operations.
6. **The ledgers on this branch:** the master plan IN-FLIGHT row for VX-1161 (added), the AppSpecRecord dated entry, `Tools/canon-size` run (the whole point: the loaded set ends UNDER 150,000 with real headroom — record the line).

**Discipline.** Two-file rule throughout; no dates or her-words enter loaded canon; the comment rule (CLAUDE.md, VX-1141) binds any code comment touched (none expected). This pass changes no code and no behavior: docs only.

**The ladder.** ONE fresh fable-reviewer (canon is default's-meaning content): verify the changed CLAUDE.md + AppSpec against her rulings, and the LINE-LEVEL COMPLETENESS of OperationContracts against the ARCHIVED pre-pass §9 (`notes/AppSpecRulingsArchive.md`, the 2026-12-02 edition) — nothing dropped in the move; plus the orchestrator's own full read of all three documents. Findings and dispositions land here before any further round (cap five).

## LIVE STATUS

| Piece | State |
|---|---|
| Worktree + archives (first act) | DONE (orchestrator) — 055578359 |
| OperationContracts mint + §9 slim + §7 essays + CLAUDE.md + skills | IN-PROGRESS (the implementer, Opus, 2026-12-02) — broken into the pieces below |
| ↳ 1. Mint `notes/OperationContracts.md` (§9's detail verbatim, §9's own subsections) | DONE (this commit) — generated from the archived edition's §9 lines 484–557 byte-for-byte (a throwaway scratchpad script, never in the PR); the two connective edits listed under "The implementer's record" |
| ↳ 2. Slim AppSpec §9 in place (preamble + conventions byte-identical, the occasions list whole, one line per operation, the detail home named once at the top) | DONE (this commit) — §9 43,856 → ~18,000 bytes; preamble, all seven conventions lines and the occasions bullet asserted byte-identical to the archive; every operation the archived §9 names in bold is named again (the two absences: `allowRemoving`, a parameter, and the retired `applyBridgeLanding`, kept in OperationContracts only) |
| ↳ 3. Slim §7's essays where they repeat the DDL or OperationContracts (DDL statements untouched) | DONE (this commit) — four essays slimmed (listed below); every other `>` block and inline comment kept, each carrying a rule found nowhere else |
| ↳ 4. CLAUDE.md's explicitly-read list + both skills' preflight lists | NOT-STARTED |
| ↳ 5. The master plan IN-FLIGHT row; the completeness self-check; `Tools/canon-size` | NOT-STARTED |
| The Fable completeness round | NOT-STARTED |
| The orchestrator's full read | NOT-STARTED |
| Canon-size + ledgers + PR (HELD) | NOT-STARTED |

## The implementer's record (Opus, 2026-12-02)

**How the move was made.** `notes/OperationContracts.md` is generated, not retyped: the archived pre-pass edition (`notes/AppSpecRulingsArchive.md`, the heading "THE PRE-VX-1161 EDITION OF AppSpec.md", byte-identical to main's AppSpec at 1fde016ec — checked by `diff`) supplies §9's lines 484–557 (the six subsections, every bullet, the split taxonomy's snapping paragraph) verbatim, under a header written for the file. Every other line of the archived §9 (the preamble, the conventions block, the quiet-auto-commit occasions) stays in AppSpec §9 byte-identical.

**Lines reworded rather than moved (connective tissue only).**
1. **Quiet auto-commits** (archived §9 line 488 — the occasions list). It STAYS WHOLE in AppSpec §9, byte-identical (OverallModel §3 points at it); its slot in OperationContracts carries a pointer line instead of a second copy (one home per rule): "every occasion, cadence and insurance alike, is listed whole in AppSpec §9, their one home (OverallModel §3 points there)."
2. **lockPost / unlockPost** (archived line 521): "The seal's reach is the convention above." → "The seal's reach is AppSpec §9's convention." (the conventions stay in AppSpec, so "above" no longer resolves inside OperationContracts).

Nothing else in the moved text changed: "(above)" in the deleteTag bullet and "the composites below" in the structural-undo bullet still resolve inside OperationContracts (the subsection order is §9's); the bare § numbers (§10, §12) are AppSpec's, which the header states once.

**AppSpec §9 as slimmed (piece 2).** Kept byte-identical: the heading, the preamble paragraph, the whole conventions block (the churn/touch line VX-991 closed on included) and the **Quiet auto-commits** occasions bullet (OverallModel §3 points at it). Added once, after the preamble: the detail-home paragraph naming `notes/OperationContracts.md` (read in full before touching `Operations/` or any operation a surface calls). Then one contract line per operation (or per family the archived §9 already grouped in one bullet — e.g. `lockVariant / unlockVariant`), under the same subsection names, each the operation's name and signature, what it is, and its one load-bearing rule, with at most one pointer. The split taxonomy's snapping paragraph became one sentence (the full paragraph is in OperationContracts). Deliberately NOT given a line: `applyBridgeLanding` (retired — no operation to contract; its tombstone sentence lives in OperationContracts). Kept in §9 beyond the one-line rule: the occasions list (whole, per the brief) and the conventions (whole). The conventions' internal pointers still resolve inside §9: "its own entry below" → the autosave line (which carries the RESCUE rule), "see 'Travel' below" → the Travel line, "see 'Structural undo and redo'" → that line.

**§7's essays (piece 3) — what was cut and where each cut sentence still lives.** No SQL statement changed; only prose.
1. `commit_point`'s `>` essay: cut "Restoring loads `text` into `working_text`; committing again inserts." (OperationContracts restoreCommit + commit; §9's two lines) and "No `deleted_at`: commits are unreachable once their variant is tombstoned; physical cleanup is the purge design." (the DDL itself — no `deleted_at` column, the FK comment "no cascade: unreachable once the variant is tombstoned (§6)" — and §6's commit_point convention). Kept: the `(created_at, id)` ordering rule.
2. `reading_section`'s `>` essay: cut "Smart readings refuse sections (their sectioning is `grouping_tag_id`)." (OperationContracts' section operations, "gatherings refuse", and §9's line "curated readings only"; the DDL comment on `grouping_tag_id`, "section a SMART book by a tag root").
3. `block_comment`'s `>` essay: cut "Deleted comments stay visible and resurrectable — until deleted forever:" and the parenthetical's "tombstoned rows only; … a sealed post refuses" (OperationContracts' comment operations and purgeBlockComment — "tombstoned comments only", "All comment writes refuse under a seal"; §9's comments line). Kept: no uniqueness, the CAS-not-S5 class, the SIXTH purgeable kind with the cascade-victim refusal (found nowhere else), travel is the operations layer's and never a trigger's.
4. `reading.archived_at`'s inline essay: cut "books AND gatherings; auto-ingestion pauses while set, explicit adds stay open" (OperationContracts' Book archive — "archives a book or a gathering", "auto-ingestion paused …; explicit adds land"; §9's Book archive line), replaced by the pointer "§9's Book archive". Kept: kept-but-out-of-view forever, never a step toward deletion, PLAIN.

Considered and KEPT (each states something the DDL and OperationContracts do not): `arrival_provenance`'s comment ("nine open kinds" — the openness is stated nowhere else), `reading_post.status` (the re-pose rule — a FRESH applying act re-poses a DISMISSED pair; §9 says only "tombstone means decided"), `pinned_at`, `lanes`, the `shelf` essay ("never touches a book"), `container_block`'s render rule, the `reading` essays (gatherings require a rule; the v2 grammar), `setting` and the Return-key essay, the wing/edge/variant/container/reference essays, the later-synced and local-only paragraphs.
