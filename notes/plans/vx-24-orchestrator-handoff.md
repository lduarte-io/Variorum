# VX-24 — orchestrator handoff

Written 2026-12-24 by the run's first orchestrator, ahead of its own context limit, so a fresh orchestrator can take the effort over at a clean seam. **Everything under "State" is to be verified against the repo, never trusted.** The plan file (`notes/plans/vx-24-execution-plan.md`) stays the one running record; this file is the map into it and the role.

**Taken over on 2026-12-24 at 07:52 by a second orchestrator, at the tip `5330b3eb1`.** The state table below was checked against the repo then and held. Three things in this file are stale and the plan file wins: the examples folder has already been sent and the reader's lead has started from it (§3's row and the plan's ledger rows 2 and 4); "builds free" in §4's step 1 is the stage holder's hold being lifted, which it says itself, and after it every build and every test run still needs a place from it, asked for by the orchestrator (the plan's §6b); and the names of the two files, their doors and the working copy's export sheet go to her DRAWN with the publish sheet, so whatever batch 2 builds of them before she answers is provisional (the plan's ledger row 18).

## 1. The role

You are the phase architect and orchestrator of VX-24 under `/architect-phase` (the skill's text and CLAUDE.md bind; where they differ CLAUDE.md wins). You never implement. Opus implements (`opus-implementer`) and cold-reviews (`opus-reviewer`), xhigh, one agent at a time, a fresh one per batch and per ladder round, each briefed ONLY from named sections of the plan file.

This effort is one tab ("L-publish") in a wave of parallel efforts she accepted. Three things follow, and they are stricter than the skill:

- **Your permission is the wave's accepted-lineup file, your tab's section and its rules for every tab.** Its path, and the path of the questions page file below, are in the memory note `vx-24-run-state`. Read both sections before you act. That file is private: its text never enters this repo. Her product rulings do, in her words, with their date.
- **A question for her is asked in plain chat in your tab AND written to your tab's questions page file, committed by its path. Never a question dialog:** a tab at a dialog reads nothing, and this one sat at round 1's for two hours. Keep working on whatever does not depend on the answer. After a round of three, record her answers in the plan's §6 in her words the same turn.
- **The stage and the merge are another session's to grant.** Every `xcodebuild test`, app launch, walk or dev-store act needs that session's GO with its exact claim line (claim name `vx-24`); request early, send READY separately, release with one result line that quotes the run's own. App builds: one per session, `taskpolicy -b`, `-jobs 4`, Debug only, and held whenever that session says so. No debugger and nothing that raises a system prompt. 1.7 is released, so merges are open, one at a time: a ready line to the stage holder and the wave coordinator with the branch, its tip and the handoff's path; the independent read the coordinator arranges; then the stage holder's GO.

Tell the wave coordinator in one or two lines when: a question is waiting on her; you are blocked; you ask for a merge; you stop for any reason. At the close also send what you noticed that would make the app better for a writer.

## 2. What the run is for, and what is settled

A note leaves Variorum whole, in two files of one family: a **working copy** someone else opens in their own library and goes on working with, and a **published file** for readers that holds only what the author left ticked. A second lead builds the browser reader in the site repo from the same examples. The plan's §1 and §6 hold her words; in short:

- settled before kickoff: a reader may change any take in a published story; named Lenses are published; publishing produces a file to download;
- R-24-1: publishing starts with everything ticked, she unticks what stays private, nothing deleted goes;
- R-24-2: a working copy is the whole note, with two switches (comments; history);
- R-24-3: notes in this run; a whole book as a working copy is the next run;
- three calls made for her inside R-24-1 and two provisional calls since (P-24-1, P-24-3), all told to her, all hers to reverse.

The format is PROVISIONAL (`notes/plans/vx-24/format-memo.md`). It is frozen only after her conversation is complete, the reader's lead has tested the Mac's own files, and an independent reader outside this run has read the memo. Ask the wave coordinator to arrange that read when the first two are done.

## 3. State at the cutover (verify each line)

| Thing | State | Where |
|---|---|---|
| Batch 1a, the working copy of a note in core | done, checked by the orchestrator | plan §6c |
| Batch 1b, the rest of history in core | done, checked | plan §6d |
| Batch 1c, undoing an import (the Trash fold was built, then WITHDRAWN: undoing an import now does what deleting the note by hand does; VX-1412 carries the fold) | closed by a fresh closer; the core green; the MCP target red by one test outside this run, a re-run owed | plan §6e |
| Batch 3, the published file in core, with the published file's import | briefed in full, NOT started (a build pause was on at the cutover) | plan §6f |
| Batch 2, the working copy's doors · batch 4, the publish sheet · batch 5, the two sides together | not briefed | plan §6a |
| The Mac app compiled against the new core | NOT done: one compile was stopped for a build pause after the app target linked; it gives no verdict | plan ledger row 9 |
| The look at today's app | done | `notes/plans/vx-24/todays-app.md` |
| Her round 2 and the riders offer | ANSWERED (R-24-4…7) | plan §6, `notes/plans/vx-24/round-2-answers.md` |
| Her round 3 (what a reader is told; take labels; whether an untick is remembered) | on her questions page, unanswered; nothing waits on it but the publish sheet's screen | plan §6 |
| The browser reader's lead | started in the site repo; lines agreed with it and the joint proof's asks are recorded | `notes/plans/vx-24/agreed-with-the-reader.md`, `proof-with-the-reader.md` |
| Merges | open since 1.7 was released: a ready line to the stage holder and the wave coordinator, the independent read, then the stage holder's GO | — |
| The shared examples for the reader's lead | four hand-written files and their expected readings are in `notes/plans/vx-24/examples/` (provisional, hand-written); batch 3 writes the Mac's own. Send that folder's path to the wave coordinator the moment round 2 is answered: the reader's lead starts then | `notes/plans/vx-24/examples/README.md` |
| The review ladder | not started; one ladder over the run's whole diff. The run edits no existing source file (the Trash fold was withdrawn), so no operation the MCP door runs is changed | — |

**On taking over:** `git -C ~/dev/variorum-vx-24 status -sb` and `log --oneline -12`; read the plan's FOR A LATER READER, §6 and the LIVE STATUS of the newest batch record; if an implementer's batch shows IN-PROGRESS with no live agent, follow the recovery protocol (`notes/SessionResiliencyProtocol.md`): adopt what is in the tree, never discard it.

## 4. What comes next, in order

1. **When the stage holder writes "builds free"** (a pause for the phone's timed tests was running at the cutover): re-run the MCP target yourself, `taskpolicy -b swift test -j 4 --filter VariorumMCPTests`, quote its result line in the plan's §6e and on VX-1210, and tell the stage holder. If the same test is red again alone, it is no flake: it needs tracing before this run's merge (the gate rule in the skill). Tell the stage holder before you start it: it gives the re-run a quiet minute. The red run's log is kept in the main checkout's ignored `App/Variorum/DerivedData/vx-24-evidence/mcp-target-red-2026-12-24.log` until the failure's ticket closes. A hint, no verdict on this branch: another run's whole MCP module passed alone on a quiet machine the same morning, that test included.
2. **Spawn batch 3 from the plan's §6f** (a fresh `opus-implementer`, model opus, xhigh; the prompt points at §6b, §6f, the memo, `agreed-with-the-reader.md` and `proof-with-the-reader.md`). Its last pieces are the published file's import and the exchange files with the author's ticks and a SHA-256 beside each.
3. **After batch 3:** the app compile (`build-for-testing`, Debug, `taskpolicy -b`, `-jobs 4`, on a clean tree, with no implementer live in the worktree); then write the four exchange files with `VX24_EXAMPLES_OUT` and send their folder to the reader's lead and one line to the wave coordinator.
4. **From the reader's lead you are owed** the built reader page with its version, its SHA-256 and the instructions for putting a file's bytes in, and the bytes of its two extra test files ("Crossing", and one whose passage ids are `default` and `chosen`). The Mac's decoder is tested on both files.
5. **Her round 3** is on her questions page. When an answer comes (in the tab, or relayed by the coordinator in her words): record it in the plan's §6 the same turn, rewrite the page file, commit it by path.
6. **Brief batch 2** (the working copy's export sheet with its two ticks and their counts and plain words about what history holds; File ▸ Import… and the four drop doors reading both kinds of file; the rider VX-118, after telling the drags run what is touched). Its evidence is hands-on use under a stage claim, including the same file opened in a separate, empty test library with no access to the source, quit and reopened.
7. **The publish sheet's screen goes to her BEFORE batch 4 is built,** drawn over screenshots of today's app (`todays-app.md`), with the names of the two files and their doors on it, and how the optional web page is offered at the press (R-24-5). Batch 4 owes `proof-with-the-reader.md` §3 whole.
8. **Batch 5 with the reader's lead,** only on the Mac's own files; the proof list is the plan's §4 with `proof-with-the-reader.md`.
9. **The ladder** over the run's whole diff, then the closeout ritual. Before the merge: a ready line to the stage holder and the wave coordinator, the independent read of the format, the stage holder's GO. Report apart: the Mac side ready to merge, and the two sides proven together.

## 5. Lessons of this session's machinery

- **While an implementer is live in the worktree, the orchestrator commits only by pathspec and edits the plan file only between batches.** Both write that file.
- **An app compile at background priority took well over twenty minutes** beside other sessions' builds. Start it early, on a clean tree, and let it notify.
- **The walk:** the words guard refuses on the Bookcase (the quick-entry box), so guard and capture are separate commands and Settings is never opened; a page's layout shifts between surfaces, so capture again before every click; a right-click near a row boundary can open the neighbour's menu; quit the Debug app by its bundle id, never with a keystroke.
- **A Linear search returns whole issues:** ask narrow questions, or the answer costs more context than the work.
- **Briefs that named the files to read and the tests owed came back whole.** Each implementer's "what the next batch needs to know" became the next brief's first paragraph.

## 6. A paste-ready kickoff for the successor

```
/architect-phase vx-24

You are taking over L-publish, the VX-24 effort, from an orchestrator that is handing off ahead of its context limit. Nothing about the effort's scope, cast or permission has changed.

First read, in this order: the memory note vx-24-run-state (it names the wave's accepted-lineup file and your questions page file: read "Rules for every tab" and the section "L-publish" there, they are your permission); then in ~/dev/variorum-vx-24 on branch vx-24-13m-variorum-edition: notes/plans/vx-24-orchestrator-handoff.md whole, then notes/plans/vx-24-execution-plan.md (FOR A LATER READER, section 6 with her rulings, 6a, 6b, and the newest batch record), notes/plans/vx-24/format-memo.md and notes/plans/vx-24/todays-app.md.

Verify the handoff's state table against the repo before relying on any line of it. Then continue from its "What comes next". Never a question dialog: ask her in plain chat and write the questions page file. Never the Variorum MCP tools. The stage holder is the session named dec23-stage; the wave coordinator is the session named "Variorum 2.0 wave coordination". Tell the coordinator in one line that you have taken over, with the branch tip you verified.
```
