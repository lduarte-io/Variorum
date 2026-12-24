# VX-24 — orchestrator handoff (the second cutover)

Written 2026-12-24 at about 10:50 by the run's second orchestrator, at a clean seam: batch 3 is closed, nothing of this run is building or running, no builder is live, and a pause on all builds lasts until the stage holder writes that it is over. **Everything under "State" is to be verified against the repo, never trusted.** The plan file (`notes/plans/vx-24-execution-plan.md`) is the one running record; this file is the map into it and the role. The first orchestrator's handoff is this file's earlier edition in git (`5330b3eb1`).

## 1. The role

You are the phase architect and orchestrator of VX-24 under `/architect-phase` (the skill's text and CLAUDE.md bind; where they differ CLAUDE.md wins). You never implement. Opus implements (`opus-implementer`) and cold-reviews (`opus-reviewer`), xhigh, one agent at a time, a fresh one per batch and per ladder round, each briefed ONLY from named sections of the plan file.

This effort is one tab in a wave of parallel efforts she accepted. What follows from that is stricter than the skill:

- **Your permission is the wave's accepted-lineup file: your tab's section, the reader's section and its rules for every tab.** Its path, the path of your questions page file and the path of the coordinator's binding points for this tab are in the memory note `vx-24-run-state`. That file is private: its text never enters this repo. Her product rulings do, in her words, with their date.
- **A question for her is asked in plain chat in your tab AND written to your tab's questions page file, committed by its path and pushed by you. Never a question dialog.** Keep working on whatever does not depend on the answer. Record her answers in the plan's §6 in her words the same turn.
- **The screen, every build and every test run are another session's to grant** (claim name `vx-24`). Nothing builds or tests, the headless core runs included, without a place from the stage holder, asked for by you; a builder's own count of running builds is an extra check, never the permission (the plan's §6b). Runs go as `nice -n 10 … -j 4`, one at a time, Debug only. A render of a page, even with no window, is asked of it first, and is made with the windowless browser shell Playwright has cached or with `qlmanage -t`, never with her installed browser.
- **Merging is never yours.** A ready line with the tip to the wave coordinator and the stage holder; then two independent reads the coordinator arranges (the format against the exchanged evidence; the Mac side's choices against her goal); then the stage holder's go. Report apart: the Mac side ready to merge, and the two sides proven together.

Tell the wave coordinator in one or two lines when: a question is waiting on her; you are blocked; you ask for a merge; you stop for any reason. At the close also send what you noticed that would make the app better for a writer (§6 below holds what to carry).

## 2. What the run is for, and what is settled

A note leaves Variorum whole, in two files of one family: a **working copy** someone else opens in their own library and goes on working with, and a **published file** for readers that holds only what the author left ticked. A second lead builds the browser reader in the site repo. Her words are the plan's §1 and §6: R-24-1 everything ticked unless unticked, nothing deleted; R-24-2 a working copy is the whole note with two switches; R-24-3 notes now, a book's working copy is the next run; R-24-4 a reader's mix lasts until the page closes; R-24-5 Publish hands her the data file, the web page is an option at that press; R-24-6 a published file opens in the reader and imports into Variorum, a working copy only in Variorum; R-24-7 VX-118 joins.

The format is PROVISIONAL (`notes/plans/vx-24/format-memo.md`, `agreed-with-the-reader.md`). It is frozen only after her conversation is complete, the two leads have exchanged the Mac's own files and the built page, and an independent reader has read it against that evidence.

## 3. State at the cutover (verify each line)

| Thing | State | Where |
|---|---|---|
| Batches 1a, 1b, 1c: the working copy in core; undoing an import does what deleting the note by hand does | closed | plan §6c to §6e |
| Batch 3: the published file in core, its import, the refusals' sentences, the exchange files | closed 2026-12-24; the whole core package and the MCP target green by the orchestrator's own run | plan §6f's record |
| The run's source files | eight, all ADDED, all under `Sources/VariorumCore/`; no existing source file edited | `git diff main...HEAD --name-status -- Sources App` |
| The MCP target's earlier red | re-run alone on a quiet machine and passed; not called a flake by this run; the flake list's keeper decided one provisional line under VX-1210 | plan §6e |
| Batch 2a: the working copy's sheet, its menu door, File ▸ Import… reading both new kinds | briefed in full and level with batch 3's record, NOT started | plan §6g |
| Batch 2b (the drops, with VX-118) · batch 4 (the publish sheet) · batch 5 (the two sides together) | not briefed | plan §6a |
| The Mac app compiled against the new core | NOT done | plan ledger row 9 |
| Her rounds 3 and 4 | six questions on her questions page, unanswered; none stops work; the publish sheet is not built before she has answered | plan §6; `notes/plans/vx-24/sitting-2-the-screens.html` |
| The reader's lead | has the Mac's own files (sent 10:42) and runs them as a second set; its page, version 0.1.0, was received and checked; version 0.1.1 is announced | `notes/plans/vx-24/from-the-reader.md`, `agreed-with-the-reader.md`, `proof-with-the-reader.md` |
| The belt's list in the Mac's check | still the first list; the corrected one (twenty names) is agreed and is batch 2a's first commit | `agreed-with-the-reader.md` §3; plan §6g item 0 |
| The drags run | told; it merges first and batch 2b builds on its merge | `notes/plans/vx-24/with-the-drags-run.md` |
| The review ladder | not started; one ladder over the run's whole diff | — |
| Kept logs | the red MCP run, its quiet re-run and batch 3's whole-package run | the main checkout's ignored `App/Variorum/DerivedData/vx-24-evidence/` |
| Local, ignored, on the Pro | the screens page with its screenshots inlined, the reader's page as handed over, the exchange files | `notes/plans/vx-24-screens/`, `App/Variorum/DerivedData/vx-24-examples/` in the worktree |

**Open with the stage holder at the cutover:** after it writes that the pause is over, it gives this run one app `build-for-testing` by name (behind two other efforts' runs) and one standing place for batch 2a's builder. Nothing is queued for the screen.

**On taking over:** `git -C ~/dev/variorum-vx-24 status -sb` and `log --oneline -12`; read the plan's FOR A LATER READER, §6, §6a, §6b, batch 3's record and §6g whole; the five files under `notes/plans/vx-24/` named in the table. No agent is live, so there is nothing to adopt.

## 4. What comes next, in order

1. **Announce yourself** to the stage holder (claim name `vx-24` and the two things it has promised this run), the wave coordinator, the reader's lead and the drags run's lead, each in one message, after the coordinator has told you the earlier tab is closed.
2. **Batch 2a, from the plan's §6g and §6b.** Its builder may read and write before a place exists; it builds nothing until you pass it the place. Two things to decide at the spawn:
   - *One session or two.* Batch 3's builder ended at about 570,000 tokens. §6g is as large. It divides cleanly, and each half has evidence of its own kind: **A**, items 0, 4 and 5, the import's words in 6 and the importer's tests; **B**, items 1, 2 and 3, the receipt of the export and the rest of the tests. Recommended: two sessions, A first.
   - *The app compile (ledger row 9).* Either run it yourself on the clean tree in the place the stage holder gives by name, before any builder writes, or let the first builder's first app `build-for-testing` stand for it, with each error said to be in its own edits or not. The first is cleaner; the second loses no time.
3. **After 2a's code:** the hosted suites it lists as OWED, under a stage claim; then the unit's hands-on evidence (§6g's last paragraph), which needs a separate, empty test library. Ask the stage holder how other efforts get a library of their own; never leave the shared dev library in another posture than you found it; leave the "CMP …", "MNU …" and "B1 …" notes alone.
4. **When she answers** (in the tab, or relayed by the coordinator in her words): record it in the plan's §6 the same turn, rewrite the questions page file and push it, tell the reader's lead the names (its page's download name and its one word for the published thing wait on her), and change whatever was built provisionally. Then brief batch 4, the publish sheet: batch 3's "What batch 4 needs to know", the page's drawing as she answered it, the reader's page as pinned, and the two things its web view must do (`from-the-reader.md`). It owes `proof-with-the-reader.md` §3 whole, the preview's check and the page road's half of the marked refusals. A remembered untick cannot be kept by the working copy's ids: the export read needs to give the sheet each take's library id beside it.
5. **Batch 2b** when the drags run has merged (or on a named tip of its branch, by agreement).
6. **Batch 5 with the reader's lead,** on the Mac's own files only: the plan's §4 with `proof-with-the-reader.md`, the edit after publishing through the app's own doors among it.
7. **The ladder** over the run's whole diff, then the closeout ritual; then the ready line.

## 5. Lessons of this session's machinery

- **Read your own size from your own log, and plan the seam by it.** The last `usage` entry of the session's transcript gives the context in tokens. This session reached about 630,000 before it looked.
- **A builder past about 500,000 tokens is not resumed for a last step the orchestrator can do.** Batch 3's builder ended with its two heavy runs owed; the orchestrator ran them itself in a place of their own and checked the result lines.
- **A message to a running builder reaches it at its next step, and moves a build it is waiting on to its background.** Pass places and pauses, and nothing else, while it builds.
- **Loading the tracker's tools costs context.** Retrieve one ticket with a narrow selection; load no tool that is not about to be used.
- **The stage holder answers within minutes and its word changes often** (a place, a priority, a pause). Pass each on at once, with the time read from `date`.
- **While a builder is live in the worktree, commit only by pathspec and do not edit the plan file.** New files under `notes/plans/vx-24/` are safe to add.
- **Before sending files to the other lead, recompute every hash and search the bytes yourself.** It took a minute and is the check that matters.
- **Her questions page file is committed by its path and pushed by this tab.** The planning checkout holds other sessions' uncommitted work.

## 6. To carry into the closing notes, for a writer

From the first orchestrator: set-aside paragraphs left behind a deleted note have no screen that lists them and still wear their tags (VX-1413); a damaged file's doubled field is read differently by the Mac and a browser (for the format's independent read); a published file cannot say its language, so a screen reader mispronounces a take in another language; "history" in a working copy still holds sentences and whole Versions she has deleted, which governs the export sheet's wording.

From the second: under "everything unless unticked", a line she set aside as a take is published unless she unticks it, and the sheet's only sign is "no reading picks it"; two readings can be published under one name and nothing says so; a published piece that is imported does not keep the name of the reading it opened on; a note with no words cannot be published and the reason needs a sentence; the import door's open panel does not let her pick a `.json` file today; a working copy named `.variorum` inside a folder would be read as plain text by today's folder rule (batch 2a refuses that folder, provisionally); opening a file in Variorum by double-clicking it is not in this run and was said to her as left out.

## 7. A paste-ready kickoff for the successor

```
/architect-phase vx-24

You are taking over the VX-24 effort (the tab that publishes and shares a note) from its second orchestrator, which is handing off past its context limit at a clean seam. Nothing about the effort's scope, cast or permission has changed.

First read, in this order: the memory note vx-24-run-state (it names the wave's accepted-lineup file, the coordinator's binding points for this tab and your questions page file: read "Rules for every tab" and the sections for this tab and for the browser reader there, they are your permission); then in ~/dev/variorum-vx-24 on branch vx-24-13m-variorum-edition: notes/plans/vx-24-orchestrator-handoff.md whole, then notes/plans/vx-24-execution-plan.md (FOR A LATER READER, section 6 with her rulings and the two open rounds, 6a, 6b, batch 3's record in 6f, and 6g whole), then under notes/plans/vx-24/: format-memo.md, agreed-with-the-reader.md, proof-with-the-reader.md, from-the-reader.md, with-the-drags-run.md and sitting-2-the-screens.html.

Verify the handoff's state table against the repo before relying on any line of it. Then continue from its "What comes next". Never a question dialog: ask her in plain chat and write the questions page file. Never the Variorum MCP tools. Nothing builds or tests without a place from the stage holder, the session named dec23-stage; the wave coordinator is the session named "Variorum 2.0 wave coordination"; the browser reader's lead is the session named L-reader; the drags run's lead is L-drags. Tell the coordinator in one line that you have taken over, with the branch tip you verified.
```
