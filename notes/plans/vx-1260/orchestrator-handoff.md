# VX-1260 — the orchestrator's handoff (drafted early, kept current; for a successor if this session reaches its limit)

**Drafted 2026-12-06 ~13:00 by the orchestrator (Opus 5.5 since ~11:00, R-1260-2) while unit 4's second session builds.** Read this, then the plan file `notes/plans/vx-1260-what-the-gate-sees.md` WHOLE (its LIVE STATUS is the state of record; this file only says how to pick it up). Verify, never trust: `git log` on the branch, `ListAgents` for a live implementer (a live one gets a message, never a twin), `Tools/stage status`.

## PASTE-READY KICKOFF FOR A SUCCESSOR ORCHESTRATOR

> /architect-phase VX-1260
>
> You are the successor orchestrator of the overnight harness run VX-1260 ("what the gate sees"), picking up mid-run. Her standing words: run overnight, do not wait for her; Opus for everything — the orchestrator and every subagent (R-1260-2; spawn subagents with `model: "opus"`, never Fable). Read first: `notes/plans/vx-1260/orchestrator-handoff.md` (how to pick up), then `notes/plans/vx-1260-what-the-gate-sees.md` WHOLE (LIVE STATUS is the state). Worktree `~/dev/variorum-vx-1260`, branch `vx-1260-what-the-gate-sees`. The stage coordinator is the session `dec5`: announce yourself to it as vx-1260's successor and take every stage act through it.

## WHAT REMAINS (in order; flip LIVE STATUS as each lands)

1. **Unit 4's second session** (R1, R3, R4 — A-1260-11, A-1260-12): an Opus implementer may be live (`ListAgents`); its record is `notes/plans/vx-1260/unit-4-waits.md`, SECOND SESSION. Its window goes through dec5 (READY → GO → the implementer runs it on the claim line → RELEASE → the result line to dec5 quoting each run's own line).
2. **Unit 5** (VX-1265, the known-issue sweep) — its brief is in the plan, and it carries P-1260-1: the lane "+" flash guard (`LanePlusFlashTests.aLanesPlusDrawsNoBlankFrame`, F-1260-1, VX-1258) is pinned as an intermittent known issue ONLY after a named mechanism is traced in the record (dec5's condition for the merge gate); if it cannot be traced, the implementer stops before pinning and the merge waits for her.
3. **The final comment pass** over every file the run touched (CLAUDE.md's comment rule; the earlier units' comments carry some legacy ids) — an Opus implementer, one session.
4. **The ladder**: a fresh `opus-reviewer` per round running `notes/REVIEW_PROMPT.md` VERBATIM with `{PHASE}` = `vx-1260` (the plan file is `notes/plans/vx-1260-what-the-gate-sees.md`; its "Review foci" section is mandatory for the reviewer); findings repo-first in `notes/plans/vx-1260/ladder.md`; fixes by a fresh Opus implementer with red-on-old pins; a round that finds a new BLOCKER/MAJOR earns the next; cap five. **No Fable review** (R-1260-2 supersedes R-1260-1; it is in her bundle to call back).
5. **The merge gate** (A-1260-10): the Mac target ACTIVATED through `Tools/active-host` (the whole target, NO `-only-testing` — the script refuses a whole-target selector, F-1260-3) plus a short normal-host leg of `-only-testing:VariorumTests/TagColorEscapeTests` (the background pass, A-1260-8); the core package headless (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test`); the phone leg (dec5 names the simulator; iOS 27 needs `intelligencetasksd` disabled and a 5-min settle). Read by her gate rule (now in the skill's "Reading a gate"). The gate line names the run's own result line, and any known issue this run added, plainly: the forced Esc test (VX-1293); the Esc boundary pin's misroute branch (A-1260-9, VX-1293, intermittent, active host only); the flash guard (P-1260-1, VX-1258) only if unit 5 pinned it.
6. **Closeout** (the skill's ritual): FOR A LATER READER at the plan's top; the master plan's in-flight row retired and the closeout paragraph (the outgoing one is VX-1202's PR 2 as of 13:05 — pull first and check); `notes/AppSpecRecord.md`'s dated entry (this run changes no canon line — say so); QUESTIONS entries for the provisional calls (P-1260-1, A-1260-8's background pass, A-1260-10's gate proposal); `Tools/canon-size`; the members closed or re-owned (VX-1287 stays open — not proven; VX-701, VX-1262, VX-1263, VX-1264, VX-1227, VX-1265 per their evidence); every filed ticket triaged and listed (the plan's TICKETS FILED); the MOBILE PARITY line ("nothing mobile-visible"); the handoff `notes/handoffs/vx-1260-handoff.md` (her checklist at the top, her bundle first); then the PR (title `VX-1260: …`), dec5's merge GO, a merge commit, the branch and worktree removed, the evidence folder `App/Variorum/DerivedData/vx1260-evidence/` KEPT until VX-1258 and VX-701 close (VX-1268's rule, now in the skill). dec5 starts VX-1261 itself after the merge.

## STATE AT THIS DRAFT (verify)

- Units 1, 2, 3 CLOSED on their evidence (unit 3's whole run in the chosen shape is the merge gate). Unit 4's first session CLOSED; its second session started ~12:50.
- Whole-Mac runs this night: `whole-1` (normal host, units 1+2) RED by the flash guard only; `active-1` (activated, unit 3's measuring run) RED by eight, all now handled or ruled. Their logs are in `App/Variorum/DerivedData/vx1260-evidence/` (ignored, the Pro only).
- Tickets filed: VX-1296, VX-1297, VX-1298, VX-1299 (all Low, under VX-1216). Sightings put on VX-1258 and VX-1293.
- Main moved three times during the run; the last, PR #70 (VX-1202's comment pass, 277 files, comments only plus the Castle lifecycle fixture; zero overlap with this branch, dec5's trial merge clean), is NOT yet merged in — merge `origin/main` at the next seam when no implementer is live, and run the gate on the merged tree. VX-1202 is closed: this is the wave's only open effort.

## MACHINERY LESSONS (this run's)

- An implementer stops after its window and waits even when told to go on: resume it with "go, do not wait between steps".
- The orchestrator's own throwaway runners live in the session scratchpad and are not durable; re-write them from the plan's commands if lost.
- A wrapped activated run must not carry `-only-testing:VariorumTests`: it shrinks to the road's suites (F-1260-3; the script now refuses it).
- Renew a long claim before it lapses; if the session dies mid-claim, dec5 holds the stage until a RELEASE line arrives.
- Commit plan edits pathspec-limited (`git commit -m … -- <path>`): implementers share the worktree.
