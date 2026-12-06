# VX-1233 — standing by for the double check (written 2026-12-06, before a context compaction)

**DONE 2026-12-06 — the double check ran and its corrections are made: read RESULT at the foot of this page.** What stands above RESULT is the page as written before the check.

The sitting is CLOSED and merged (PRs #65, #66). This page is what the same session needs after its context is compacted: what it did, where each piece is recorded, and the one job still open — a double check against the Air session's work (VX-1236), with nothing corrected until that session has answered.

## What the session did, and where it is recorded

Everything is in `notes/plans/vx-1233-dec-5-sitting.md` (FOR A LATER READER first) and `notes/handoffs/vx-1233-handoff.md`. In order:

1. **Her handoffs handled** — the ledger of every open item (THE LEDGER), her rulings R-1233-1 … R-1233-40 in her words (SITTING RECORD), her look at PR #60's Debug build step by step (THE LOOK).
2. **PR #60 merged at her word** (`5570e4c0e`), its ledgers pasted on main, QUESTIONS #294 with her rulings as addenda; QUESTIONS #293's addenda for VX-1168.
3. **The test investigation** (THE INVESTIGATION, THE WINDOW's table and readings; findings files `inv-vx-701.md`, `inv-vx-746.md`, `inv-front.md`, `inv-vx-1225.md`; probe sources under `probes/`): VX-982 caused neither Takes test failure; the Esc pin's race and the soak's race are named and forced; the test app can be brought forward; VX-1225 is Debug-only, not a regression.
4. **The cast rule relaxed** at her word (VX-1283, PRs #63, #64): Opus implements and cold-reviews every diff, Fable orchestrates, every reviewer reads the seam's spec in full; the phone editor keeps Fable.
5. **The board put in order:** the harness effort VX-1216 (VX-1260, then VX-1261); the polish round VX-1232; the look checklist VX-1286; the copy umbrella VX-1288; the `1.7` label; the wave labels (wave 1: VX-1260, VX-1261, VX-1202, VX-1278 · wave 2: VX-1186, VX-1170 · wave 3: VX-1086, VX-1232).
6. **Wave 1's kickoff messages** in the handoff (the coordinator's, harness part one's in `notes/plans/vx-1260-what-the-gate-sees.md`, faster runs', the docs pass's) and the overnight defaults she approved.
7. **The close:** ledgers on main, the stage released, every investigation worktree and both merged branches removed, the logs kept in the main checkout's ignored `App/Variorum/DerivedData/vx1233-evidence/`.

## The one job still open

Her words: "I want you to standby to make sure everything is correct once my other session and I are done handling things. a sort of double check on that" and "before you correct things, I'll want you to prepare a message for my other session, to give them a chance to respond to anything you find." She will not launch the wave's stage coordinator until this session says everything is clear.

**State when this was written:** a read-only Opus cross-checker was running (compare the Air session's record `notes/plans/vx-1236-course-findings-intake.md` on branch `origin/vx-1236-course-findings-intake`, PR #62 unmerged, with this sitting's record, handoff and the board; trial-merge PR #62 into main; check the board). Its report comes back to this session.

**The steps, in order:**
1. Read the cross-checker's report; verify anything surprising with one small read of my own.
2. Write ONE message for her to paste to the Air session: what I found, each proposed correction, and the questions below. Change nothing.
3. When she brings back the Air session's reply: apply the agreed corrections — the docs kickoff message in the handoff (a notes-only commit on main) and the board moves (through a Sonnet helper with an exact list; `save_issue` echoes whole descriptions).
4. Tell her plainly that everything is clear, so she can launch the coordinator.

## What the Air session told this session (relayed by her), to be answered in that message

- QUESTIONS #289 and #290 were ruled on 2026-12-03 (keep as built): they are not open. My docs kickoff message still names them.
- Of the canon-against-code tickets eight are ruled (VX-1241 … VX-1248; the build stands, the document changes); VX-1249 is a small code tidy under VX-983, out of the docs pass. My kickoff message names "VX-1241 … VX-1249".
- VX-1250 and VX-1252 are closed; her letter stays as written. The copy umbrella VX-1288 still lists the letter.
- VX-1237 (five sentences) and VX-1251 (four Castle sentences; two live in the walk's fixture, which VX-485 also edits) are in her wording, to land exactly as quoted. VX-1253 and VX-1254: direction ruled, a draft still goes to her. VX-1256 was never asked of her.
- It asked me to check four things: (1) VX-1289 and VX-1290 now sit under VX-1170, which runs in wave 2 — they should not ride a pre-1.7 run unless she says, and a run's roster is its sub-issue listing, so they need another home; (2) three overlaps needing one owner each — VX-1192 with VX-1241 and item A-10 of VX-1238 (the undo lines); VX-1184 with VX-1240 (comment passes); VX-1201 with VX-1244 and VX-1254 (the site's MCP guide page); (3) whether VX-1253 and VX-1254 belong under VX-1288; (4) items marked "as reported" owe a code trace by whoever lands them.
- It wants back: any conflict between my plan and a ruling in its sitting record (R-1236-1 … R-1236-33); any ticket to re-seat; whether PR #62 should merge before the docs pass starts. It has no in-flight row to retire.

## Rules to keep after the compaction

- No correction before the Air session has answered. Records and tickets only; nothing in the product changes from this session.
- A PR's title names its own ticket only (a title naming VX-1225 closed it at the merge).
- Read a gate's own log before repeating "green"; a Release build against a Debug build is not a before-and-after.
- Reply to her point by point in her words; plain sentences; no time estimates; a ticket list in her checkbox format.
- Shared memory holds the same state: `vx-1233-sitting-state.md`, `opus-reviews-everywhere.md`, `no-bad-drag-mechanics.md`.

## The kickoff prompt she pastes after the compaction

> You are the session that ran the VX-1233 sitting, now compacted. Read `notes/plans/vx-1233/standby-double-check.md` on main first, then the FOR A LATER READER of `notes/plans/vx-1233-dec-5-sitting.md` and `notes/handoffs/vx-1233-handoff.md`. Your one open job is the double check against my Air session (VX-1236): take the cross-checker's report if it has arrived (if it has not, run that read-only check again as the page describes), write me ONE message to paste to the Air session with everything you found and every correction you propose, and change nothing until I bring back its reply. Then apply what we agree, and tell me when everything is clear so I can launch the wave's stage coordinator.

## RESULT (2026-12-06) — the double check is done

**How it ran.** A read-only Opus reader cross-read the Air session's record (R-1236-1 … R-1236-33), PR #62 and the board against this sitting's record and handoff; the orchestrator read that record's FOR A LATER READER and SITTING RECORD itself and re-checked the board facts it acted on. One message went to the Air session before anything changed. Its reply agreed every item and added four facts (below). Her two answers came by the question tool.

**Found correct.** Every claim in the Air session's message. No ruling of one sitting contradicts a ruling of the other. PR #62 merges clean into main (one new file; branch tip `77f5abfd4`; its title names only VX-1236). QUESTIONS is untouched by that branch. CLAUDE.md's cast lines, the wave labels, the `1.7` labels and this sitting's memory files were intact.

**Her answers.** R-1233-41: VX-1289 and VX-1290 out of VX-1170, Standalone, for her roadmap session. R-1233-42: VX-1256 — one record corrected (the lanes run's "round 5 clean"), ten left.

**Corrected by this session (after the reply):**
- The docs kickoff in the handoff, rewritten: reads the VX-1236 record first; names what is ruled and what comes to her as a draft; VX-1249, #289 and #290 no longer listed as waiting; the pairing rule (one sentence edited once); the site's copy out, its sentences gathered on VX-1201; the "as reported" trace; VX-1251 and VX-485 whole in the second PR with rule 8's three other sites; the warning that the first PR's merge marks VX-1202 Done.
- The fence between the docs pass and the harness runs, restated by file kind and written into the harness plan and the VX-1261 kickoff, which had not carried it. Four docs members edit test-side files (the lifecycle fixture, the MCP suites' comments, `NoLiteralColourTests`' comment, `Tools/WalkKit/README.md`).
- The harness plan's three kickoff decisions marked answered by her defaults (R-1233-38); its kickoff message had still asked for them.
- The Esc race's app-side fix given its ticket, VX-1293, under VX-1170: her default sent the fix there and no ticket carried it.
- The board: VX-1170's review line follows R-1233-30; VX-1201 lists the site sentences; VX-1192 and VX-1184 name what they land with; VX-1288 no longer names the letter; VX-1278 points at R-1236-27; VX-1286, VX-1289 and VX-1290 carry Standalone; VX-1256 carries her ruling.
- Shared memory's stale line (the docs pass "waits on" VX-1249, #289, #290).

**Corrected by the Air session:** VX-1202's title and its pointer to VX-1288; the pairing lines on VX-1238 to VX-1247; VX-1242's two sentences; VX-1253's and VX-1254's site sentences; its record's FOR A LATER READER.

**What the Air session added.** A field-guide sentence about the 90 days goes onto VX-1284. Her uncertainty on VX-1253 is kept: the draft offers places. Rule 8's old words stand in three more places (`LifecycleProse.swift`, a comment in `LifecycleFixture.swift`, a comment in `Assess.swift`). VX-1237 carries a sixth edit (OverallModel §7's last sentence).

**Left for her:** PR #62's merge, before the docs pass starts. Then the wave: the coordinator's and the three kickoff messages are in the handoff.
