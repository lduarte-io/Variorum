# VX-1110 — orchestrator handoff (drafted 2026-11-28 while ladder round 1 ran; PENDING slots are filled at the seam)

**What this is.** The role handoff for a successor orchestrator, should the first one cut over.
The first session opened the ticket, ran the investigation, held sitting 1, ran three
implementer sessions and opened the ladder; it is deep into its context. Everything a successor
needs is in the repo and in memory; this file says where, what to verify before trusting it,
and what is left. If the first session finishes the run itself, this file is deleted at closeout.

## The paste-ready kickoff (for a fresh session, in `~/dev/variorum`)

> /architect-phase vx-1110 — you are the SUCCESSOR orchestrator for VX-1110 (the Mac's
> near-constant "Syncing"). Do not restart it. Read `notes/plans/vx-1110/orchestrator-handoff.md`
> on the branch `vx-1110-mac-always-syncing` (worktree `~/dev/variorum-vx-1110`) first, then the
> record it names, then the memory file `vx-1110-run-state.md`. The effort holds the one
> `Sync/` slot and works the stage through coordinator nov28. Her rulings R-1110-1 … -5 are
> settled; build to them. Continue from "What is left", verifying the state first.

## The role, as it stands

- /architect-phase, CLAUDE.md's cast as she ruled it (R-1110-3): Fable orchestrates and
  cold-reviews (`fable-reviewer`, a FRESH one per ladder round), Opus implements
  (`opus-implementer`, one at a time, a fresh session per unit of work). The orchestrator never
  implements; never its own hands on `Sync/`.
- The record is `notes/plans/fixes/vx-1110-mac-always-syncing.md` (read it WHOLE: this effort is
  open). Batch records: `notes/plans/vx-1110/batch-a.md`, `batch-a3.md`, `batch-b.md`. The
  investigation's findings: `trace-1…3`, `measure-1` in the same folder.
- Coordinator: session `nov28`. Protocol: REQUEST early → READY when able to start now → GO only
  from it → RELEASE with one result line. An early REQUEST is already with it (the whole Mac
  target about 75 min; the phone suites about 35 min on a fresh simulator addressed by id, shut
  down before release; perhaps one live round on the prod test road, driven by an Opus walker).
  It says "quiet" / "clear" for machine load: create `.build/vx1110-stage-hold` in the worktree
  at "quiet", remove it at "clear"; briefs tell agents to check that file before every `swift` or
  `xcodebuild` command, and every such command is `nice -n 10`.
- Never commit in the worktree while an implementer is live, except the record file,
  pathspec-limited. Repo-relative paths in every record (the push guard refuses a home path).
  No trailer on commits.

## State at cutover — VERIFY, never trust

| Claim | How to verify |
|---|---|
| Branch tip PENDING(hash), tree clean, pushed, main merged in at `07cc70996` | `git -C ~/dev/variorum-vx-1110 status -sb`; `git merge-base origin/main HEAD` |
| Unit A closed: A1 `d1ab4ca95`, A2 `886422c24`, A3 `438600ad3` + `10a17bdbd` + `bd05c9d45` | the record's "Unit A, first half" and "second half"; `git log` |
| Unit B built: B1 `f0fe33888`, B2 `4458097c8`, B3 `b3961a342` | the record's "Unit B as built" |
| No existing test file edited by the whole run | `git diff --diff-filter=M --stat origin/main...HEAD -- Tests App/Variorum/VariorumTests App/Variorum/VariorumMobileTests` is empty |
| Ladder round 1: PENDING(verdict) — findings `notes/plans/fixes/vx-1110-ladder-round1.md` | read the file; the record's ledger row 11 |
| The whole core suite is owed once on a QUIET machine (one wall-clock benchmark failed under load at A3, passed alone; green at Unit B's end under load) | run it at the gates |
| B3's pins (`BecameActiveOneRoundTests`) are built, never run | they run in the Mac stage window |
| Linear: VX-1110 In Progress; VM-182 · VM-183 · VM-262 reworded verification-only; VX-1115 filed (High, Needs Lillian) | the Linear MCP |

## What is left, in order

1. **The ladder.** Round 1's findings land repo-first; cross-model flow: findings go to the
   implementer verbatim (a FRESH Opus briefed from the findings file and the record — Unit B's
   session ended at 631k tokens and must not be resumed), its agree/dispute returns to the
   reviewer, which makes the final call; the implementer applies the confirmed fixes with
   red-on-old pins; `Sync/` lines and FINDER-FIXES findings are the reviewer's own to write. A
   fresh `fable-reviewer` per round; each round with a new BLOCKER or MAJOR earns the next; hard
   cap five. A final round's fixes get the orchestrator's line-by-line check.
2. **Merge order (nov28's plan, her ruling R-1110-5).** VX-1101 merges FIRST. This branch then
   merges main in again and its gates run on a tree containing VX-1101's merge. Re-check the
   trial merge: VX-1101 touches Mac app files; this run touches `VariorumApp.swift`,
   `VariorumAppDelegate.swift` and `Shared/SyncSession.swift`.
3. **The gates**, each in a stage window from nov28: the whole core suite on a quiet machine;
   the whole Mac app target (B3's pins inside it — confirm their own "Test run with N tests"
   line); the phone target's suites; then decide the live round (the use-shaped evidence for a
   sync change: a Debug app on the prod test road with an allowlisted vxtest account, the round
   timed from the server's own stamps as E-9 was; an Opus walker drives it, the Fable
   orchestrator does not — live Castle walks trip its safeguards).
4. **Closeout** (CLAUDE.md's ritual, the two-file canon rule): the record's FOR A LATER READER
   written last; `notes/QUESTIONS.md` gains P-1110-1 … -5; canon: SyncSpec (§4/§5 round shape
   and call count; the sweep's cadence and bound; the reconciliation family by family) and the
   purge memo's cadence line as contract lines with one pointer each, the narrative into
   `notes/AppSpecRecord.md`; `Tools/canon-size` run and its line in the handoff; the MOBILE
   PARITY line (the engine is shared: a `notes/MobileSoul.md` row); the in-flight row retired;
   the handoff `notes/handoffs/vx-1110-handoff.md` with her checklist at the top; tickets FILED
   by this run triaged and listed twice (in the handoff, and again as the very last chat
   message): VX-1115 exists; still to file — the stranded original's live comment that keeps a
   family from ever purging (M1, E-10); the pruning pass that starves and reads every quiet
   savepoint (T1, E-6); the seeded-furniture fold's marker that can stay set (T3);
   `reference.view_state` rewritten on every PDF page turn and the order dial re-picked (T2
   §12); no request timeout anywhere in the transport (T3; beside VM-264); the pull's second
   call when a row arrives and the device's own rows coming back (T3); `Queries.setAsideOriginals`
   scanning the block table (batch-a); E1's needless push when a note's purge re-dirties a block
   deleted earlier from it (batch-a3); a device retiring its own old identity so abandoned
   cursors never freeze the horizon (T1 Q5; the VX-919 cap is authored and undeployed); and
   nothing on the Mac measures a round (VM-232 is the phone's).
5. **The merge** to `main` by PR titled `VX-1110: …`, a merge commit; the worktree and branch
   removed after; the Sync slot released to nov28 with "nothing further owed" at the hard stop.
6. **The 1.6 release (R-1110-5: "let's include the syncing fix in 1.6. if 1101 is done first,
   1110 can do the release.")** — after this merge: add this run's plain lines to
   `App/Variorum/Variorum/Features/WhatsNew/ReleaseNotes-1.6.md` (the bug, and that it is fixed;
   no ticket ids, no process lines); put the WHOLE 1.6 notes to her in chat for approval;
   REQUEST the release window from nov28 (`release.sh --stop-before-appcast`, on main, every
   Variorum quit, main frozen from GO to RELEASE); publishing and the `/Applications` install
   each wait for HER word, the install under the A1 rule card nov28 gives. VX-1101's session
   sends, at its merge, the notes file's state, what it learned of the release road and the
   dev-store put-back status. Read the release memories first (`variorum-release-publishing`,
   `release-notes-plain-style`, `release-notes-are-public-copy`, `release-step0-walk-traps`).
7. **Held for her, never improvised:** R-1110-2 (the five abandoned cursor rows) stays HELD
   behind VX-1115; any change to production runs only at her explicit word. VX-1115 needs her
   design call and a decision on timing against 2026-12-06, when the frozen horizon first moves
   by itself. The three mobile tickets close on the phone's own numbers at its next install.

## Machinery lessons from this session

- Before ruling a change in the ORDER or GROUPING of a destructive pass, have independence
  checked on twin worlds: the first A3 ruling assumed purge families were independent and was
  wrong; the implementer's premise check caught it before any code.
- Production metadata reads through `Tools/prod-read.sh` settled this investigation in an hour
  (the frozen horizon, the round's real length from push stamps). Keep reads light: one
  correlated-subquery read over the block table cost 28 s of server time.
- Implementer sessions reached 500–630k tokens on a unit each; give each unit a fresh session
  and make every piece land pushed before the next begins.
- Read the prior trace before briefing tracers (`notes/plans/vx-1033/phone-sync-lag-report.md`
  had named the mechanism as an inference).
