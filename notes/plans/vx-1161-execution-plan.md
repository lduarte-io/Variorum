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
| ↳ 1. Mint `notes/OperationContracts.md` (§9's detail verbatim, §9's own subsections) | NOT-STARTED — generated from the archived edition's §9 lines byte-for-byte; connective edits listed under "The implementer's record" |
| ↳ 2. Slim AppSpec §9 in place (preamble + conventions byte-identical, the occasions list whole, one line per operation, the detail home named once at the top) | NOT-STARTED |
| ↳ 3. Slim §7's essays where they repeat the DDL or OperationContracts (DDL statements untouched) | NOT-STARTED |
| ↳ 4. CLAUDE.md's explicitly-read list + both skills' preflight lists | NOT-STARTED |
| ↳ 5. The master plan IN-FLIGHT row; the completeness self-check; `Tools/canon-size` | NOT-STARTED |
| The Fable completeness round | NOT-STARTED |
| The orchestrator's full read | NOT-STARTED |
| Canon-size + ledgers + PR (HELD) | NOT-STARTED |
