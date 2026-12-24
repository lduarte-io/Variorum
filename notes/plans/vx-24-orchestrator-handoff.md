# VX-24 — orchestrator handoff (the third cutover)

Written 2026-12-24 at about 12:05 by the run's third orchestrator, at a clean seam: batch 2a's first session is closed and checked, no builder is live, nothing of this run is building or running. **Everything under "State" is to be verified against the repo, never trusted.** The plan file (`notes/plans/vx-24-execution-plan.md`) is the one running record; this file is the map into it and the role. The earlier handoffs are this file's earlier editions in git (`5330b3eb1`, `50394df3f`).

**Why so soon.** Reading in cost this session 413,200 tokens before any work, so it did one piece of work and stops. §5 says what that reading was and gives a shorter list.

## 1. The role

You are the phase architect and orchestrator of VX-24 under `/architect-phase` (the skill's text and CLAUDE.md bind; where they differ CLAUDE.md wins). You never implement. Opus implements (`opus-implementer`) and cold-reviews (`opus-reviewer`), xhigh, one agent at a time, a fresh one per batch and per ladder round, each briefed ONLY from named sections of the plan file.

This effort runs beside other efforts on one machine. What follows from that is stricter than the skill, and its private particulars (who grants what, the file that is your permission, your questions page file) are named in the memory note `vx-24-run-state`, never in this repo:

- **A question for her is asked in plain chat in your tab AND written to your questions page file. Never a question dialog.** Keep working on whatever does not depend on the answer. Record her answers in the plan's §6 in her words the same turn.
- **The screen, every build and every test run are another session's to grant** (claim name `vx-24`). Nothing builds or tests, the headless core runs included, without a place from the stage holder; a builder's own count is an extra check, never the permission (the plan's §6b). Runs go as `nice -n 10 … -j 4`, one at a time from this effort, Debug only, into the two build folders that exist.
- **The merge is yours to make, and only on the stage holder's go:** a pull request, a merge commit. Before it: the ladder, the closeout's records, a ready line naming one whole commit, then two independent reads of that commit (the format against the exchanged evidence; the Mac side's choices against her goal), with no commit added in between. Report apart: the Mac side ready to merge, and the two sides proven together.
- **This repository is public.** Her rulings go in as she said them, with their date. Nothing committed names a session, a tab or any planning material kept outside this repo.

## 2. What the run is for, and what is settled

A note leaves Variorum whole, in two files of one family: a **working copy** someone else opens in their own library and goes on working with, and a **published file** for readers that holds only what the author left ticked. A second lead builds the browser reader in the site repo. Her rulings are the plan's §1 and §6 (R-24-1 to R-24-7). The format is PROVISIONAL until her conversation is complete, the two leads have exchanged the Mac's own files and the built page, and an independent reader has read it against that evidence.

## 3. State at the cutover (verify each line)

| Thing | State | Where |
|---|---|---|
| Batches 1a, 1b, 1c and 3 (the working copy and the published file in core) | closed | plan §6c to §6f |
| Batch 2a, session A: File ▸ Import… reads both new kinds, told by their bytes; the belt's corrected list in core | closed and checked 2026-12-24. Built and compiled; tested in core and in a headless rehearsal; NOT run in the app's test host; nothing walked | plan §6g's record, to its last block |
| Batch 2a, session B: the working copy's sheet, its act, its menu door | briefed, NOT started | plan §6g |
| Two small code items the architect ruled after session A | not built: the undo hint on the two new receipts (P-24-B2a-1); a file cut short refused as damaged (P-24-B2a-9) | the end of §6g's record |
| The hosted suites of session A's half | OWED, ten suites, the exact line is in the record ("OWED, hosted") | plan §6g's record |
| The app targets compiled against the new core | done on the tree as it stood before batch 2a, and again by session A | ledger row 9 |
| The run's source files | eight added under `Sources/VariorumCore/`; two existing app files edited (`Features/Import/DocumentImporter.swift`, `DocumentImportCopy.swift`); one app suite added | `git diff main...HEAD --name-status -- Sources App` |
| Her rounds 3 and 4 | six questions, unanswered; none stops work but the publish sheet's | plan §6 |
| With the reader's lead | the belt's corrected list is in the Mac's check; one more difference shown by a run (a passage picked twice: the Mac opens it, the reader refuses); its page 0.1.1 and its run on the Mac's files are owed by it; its folder gained two files whose rows the Mac's folder test lacks | `notes/plans/vx-24/agreed-with-the-reader.md` §3, §3a; plan §6g's rulings |
| Batches 2b, 4, 5 | not briefed | plan §6a |
| The review ladder | not started | — |
| Kept logs | the clean-tree app compile beside the earlier three | the main checkout's ignored `App/Variorum/DerivedData/vx-24-evidence/` |

**On taking over:** `git -C ~/dev/variorum-vx-24 status -sb` and `log --oneline -8`; no agent is live, so there is nothing to adopt.

## 4. What comes next, in order

1. **Announce yourself** to the sessions the memory note names, once you are told the earlier tab is closed.
2. **The two carried code items,** by a fresh builder of their own before session B (recommended: a short closer, so session B starts on a settled importer) or as session B's first two commits. Both are in the importer's two files; the second may not change core without coming back first.
3. **The hosted suites of the import side,** under a stage claim, after item 2: the ten suites the record lists.
4. **Session B** from §6g and §6b. It reads `Registry/CapabilityRegistry.swift` and `CapabilityRegistryTests.swift` whole. Its sheet counts comments with the same one function the receipt uses (the ruling on P-24-B2a-2).
5. **The unit's hands-on evidence** (§6g's last brief paragraph): a note of this run's own, the sheet in both voices, the file imported, undone and redone, then opened in a separate, empty library. Ask the stage holder for that library. A process listing counts only if the same command first finds `pgrep -x WindowServer`; the walk kit's window checks do not see another program's window over a click point; the capture guard withholds screenshots while Write's editor is on screen and nobody goes round it; other efforts' notes in the shared test library stay untouched.
6. **When she answers:** the plan's §6 the same turn, the questions page file, the reader's lead told the names, whatever was built provisionally changed. Then brief batch 4 (the publish sheet): batch 3's "What batch 4 needs to know", `from-the-reader.md`, `proof-with-the-reader.md` §3.
7. **Batch 2b** on the drags run's merge (`with-the-drags-run.md`); unruled there: whether a working copy dropped on Snippets may become a note in the Pool.
8. **Batch 5** with the reader's lead, on the Mac's own files.
9. **The ladder** over the run's whole diff (list the flagship's sub-issues first: ledger row 25), the closeout ritual (ledger rows 11, 24), the ready line.

## 5. What this session's reading cost, and a shorter list

Its own context, read from its log: **413,200 tokens after the read-in** (11:05) · **445,115 when the builder closed** (11:57) · **475,784 at the hand-over** (12:03, before this file).

What the read-in's files returned, in characters (roughly three to a token): the permission file read whole 218,000 · this plan read whole 155,000 · `SurfaceContracts.md`, three sections 79,000 · `OperationContracts.md` whole 56,000 · `SessionResiliencyProtocol.md` 39,000 · the workflow-transition record 38,000 · `format-memo.md` 35,000 · the questions page file 32,000 · the drawn screens 27,000 · the kickoff file 25,000 · the three files agreed with the reader 49,000 · the memory note and the old handoff 30,000. All files together: 820,000.

**For the piece in front of you (items 2 to 5 above), read this and no more:**

- The memory note, whole: every private file, the sessions, the builds rule, the merge rule.
- Your kickoff file, whole; your permission file ONLY by the line ranges the kickoff gives.
- This file, whole.
- The plan by section, never whole (line numbers as of this commit; check with `grep -n '^## \|^### '`): lines 1 to 20 (status, FOR A LATER READER) · 162 to 172 (what is built from round 1: the sheet rests on R-24-2) · 205 to 237 (rounds 3 and 4, the open questions) · 239 to 271 (§6a what closes the unit; §6b, which goes into every brief word for word) · 439 to 446 and 775 to 782 (two short blocks §6g cites) · 798 to 962 (§6g: the brief, session A's record, the rulings) · 963 to 1014 (the ledger, LIVE STATUS). Left out because no step of this piece opens them: §1 to §5 and the closed batches' briefs and records.
- `notes/plans/vx-24/sitting-2-the-screens.html` lines 99 to 163 and 335 to 343 (the doors and the export sheet as drawn: session B's design and words) and 261 to 273 (what Import says). NOT the copy with its pictures inlined in the ignored screens folder, which is about 1.9 MB.
- `notes/plans/vx-24/with-the-drags-run.md`, whole: the files this batch must not touch.
- Only when the reader's lead sends something: `agreed-with-the-reader.md`, `proof-with-the-reader.md`, `from-the-reader.md`. Not `format-memo.md`: nothing in this piece changes the file.
- Canon beyond what loads by itself: `notes/SessionResiliencyProtocol.md` (recovering a builder); `notes/KnownFlakes.md` (reading the hosted suites' gate); `notes/SurfaceContracts.md`, in full, the three sections this piece's surfaces sit in: "The app" (lines 10 to 30), "The note" (56 to 71), "Doors to the outside" (72 to 77); left out by name: "The Library" and "The Bookcase and books", which this piece does not touch. `notes/OperationContracts.md`: two entries (line 37, `importDocument`; line 48, structural undo and redo), because session B calls no operation and the hands-on check undoes an import; the file is read in full the moment a step touches an operation.
- **Seams.** This piece touches no `Sync/`, no custody or keychain, no schema, no protection, no editor seam, and changes no operation the MCP door calls: `SyncSpec`, `CastleRules`, `TEXTKIT2_NOTES` and `MCPSpec` are left out for that reason. If any of that turns out false, the spec is read in full first.

## 6. Lessons of this session's machinery

- **Read your own size from your own log before the first builder,** and tell whoever arranges successors what the read-in cost.
- **A place can reach a builder as a file.** Session A waited for one ignored file whose single line said how the clean-tree compile ended and what its place covered; no message had to interrupt it.
- **A builder that may write tests but no source lets a compile of the clean tree run beside its reading.** Check afterwards that its commits in that window touched only `Tests/` and notes.
- **While a builder is live, commit only by pathspec and do not edit the plan file.**
- **Keep tool output small:** outline a record by its bold lines, read a change as a diff, never re-read a file whole to edit it.

## 7. To carry into the closing notes, for a writer

From the first orchestrator: set-aside paragraphs left behind a deleted note have no screen that lists them and still wear their tags (VX-1413); a damaged file's doubled field is read differently by the Mac and a browser; a published file cannot say its language, so a screen reader mispronounces a take in another language; "history" in a working copy still holds sentences and whole Versions she has deleted.

From the second: a line set aside as a take is published unless unticked, and the sheet's only sign is "no reading picks it"; two readings can be published under one name and nothing says so; an imported published piece does not keep the name of the reading it opened on; a note with no words cannot be published and the reason needs a sentence; opening a file by double-clicking it is not in this run.

From the third, with session A's builder: a working copy cut short by a download lands as a note full of its own code unless it is refused (ruled refused, provisionally); a note that arrives sealed, or with locked takes, is not said to be so in the receipt; an edition named `.json` inside a folder is passed over and nothing says so; the import's open panel now offers every file, so a file the door cannot read is only refused after the pick.
