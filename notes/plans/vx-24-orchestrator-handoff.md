# VX-24 — orchestrator handoff (the fourth cutover)

Written 2026-12-24 by the run's fourth orchestrator, which took the run over at 14:55 and does one piece of work before it stops: its read-in, done to the rules, brought it to 438,007 tokens. **Everything under "State" is to be verified against the repo, never trusted.** The plan file (`notes/plans/vx-24-execution-plan.md`) is the one running record; this file is the map into it and the role. The earlier handoffs are this file's earlier editions in git (`5330b3eb1`, `50394df3f`, `49e1caff9`).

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
| Batch 2a, session A: File ▸ Import… reads both new kinds, told by their bytes | closed and checked. Built and compiled; tested in core and in a headless rehearsal; NOT run in the app's test host; nothing walked | plan §6g's record |
| Batch 2a, the closer between its two sessions: the undo hint on the two new receipts (P-24-B2a-1), a file cut short refused as damaged (P-24-B2a-9), the folder test's two rows | closed and checked 2026-12-24 at 15:13 (`79a243078`). Built and compiled; tested in core and in a headless rehearsal; NOT run in the app's test host; nothing walked. No builder is live | plan §6h's record, to the architect's rulings at its end |
| Batch 2a, session B: the working copy's sheet, its act, its menu door | briefed, NOT started | plan §6g |
| The hosted suites of the import side | OWED, ten suites, the exact line is in §6g's record ("OWED, hosted"); the stage holder has the turn on its list and waits for the word that they are ready | plan §6g's record |
| The run's source files | eight added under `Sources/VariorumCore/`; two existing app files edited (`Features/Import/DocumentImporter.swift`, `DocumentImportCopy.swift`); one app suite added | `git diff main...HEAD --name-status -- Sources App` |
| Her questions | SEVEN, unanswered: rounds 3 and 4 (six), and Q13, whether a callout's frame is published (put 2026-12-24 at 14:58; it is in the file today, PROVISIONAL). None stops work but the publish sheet's | plan §6 |
| With the reader's lead | its page 0.1.1 is the pinned page, checked on receipt by its bytes; its gate run and its run on the Mac's own five files are recorded as its evidence; its lead announced at 15:05 that a 0.1.2 follows its own review (how the view follows the page's address in a blog post; no line of the file's check, no refusal and nothing about the slot changes): 0.1.1 stays pinned until it names 0.1.2 current after its own gate run, and then the new page is checked on receipt by its bytes and pinned; it has sent its list of paths for the format's independent read, with `49e1caff9` as the Mac-side commit. Owed to it: each ticks file of the exchange names the callout frame | `notes/plans/vx-24/from-the-reader.md`; `agreed-with-the-reader.md` §3, §3a |
| With the drags run | it merges first; its third batch has its hosted evidence and is not closed, its walks were set for the evening of 2026-12-24; it tells this run when that batch closes and at its ready line | `notes/plans/vx-24/with-the-drags-run.md` |
| Batches 2b, 4, 5 | not briefed | plan §6a |
| The review ladder | not started | — |
| Kept logs | the clean-tree app compile beside the earlier three | the main checkout's ignored `App/Variorum/DerivedData/vx-24-evidence/` |

**On taking over:** `git -C ~/dev/variorum-vx-24 status -sb` and `log --oneline -8`; then whether a builder of this run is live (the session roster first, then the tree: a live agent gets a message, never a twin).

## 4. What comes next, in order

1. **Announce yourself** to the sessions the memory note names, once you are told the earlier tab is closed.
2. **Nothing is left of the closer (§6h):** it is closed and checked, and its place file (`App/Variorum/DerivedData/vx-24.closer-place`, ignored) is spent. A place for the next builder is asked afresh. A quiet stretch for other efforts' gates was in force from 15:20 on 2026-12-24 until the stage holder writes it lifted: nothing of this run builds or tests in it.
3. **The hosted suites of the import side,** under a stage turn: say they are ready, then the ten suites the record lists, read by the gate rule and `notes/KnownFlakes.md`.
4. **Session B** from §6g and §6b. It reads `Registry/CapabilityRegistry.swift` and `CapabilityRegistryTests.swift` whole. Its sheet counts comments with the same one function the receipt uses (the ruling on P-24-B2a-2).
5. **The unit's hands-on evidence** (§6g's last brief paragraph): a note of this run's own, the sheet in both voices, the file imported, undone and redone, then opened in a separate, empty library. Ask the stage holder for that library. A process listing counts only if the same command first finds `pgrep -x WindowServer`; the walk kit's window checks do not see another program's window over a click point; the capture guard withholds screenshots while Write's editor is on screen and nobody goes round it; other efforts' notes in the shared test library stay untouched.
6. **When she answers:** the plan's §6 the same turn, the questions page file, the reader's lead told the names, whatever was built provisionally changed. Then brief batch 4 (the publish sheet): batch 3's "What batch 4 needs to know", `from-the-reader.md`, `proof-with-the-reader.md` §3. The sheet's list of what is in the file names the callout frame, whichever way Q13 falls.
7. **Batch 2b** on the drags run's merge (`with-the-drags-run.md`); unruled there: whether a working copy dropped on Snippets may become a note in the Pool.
8. **Batch 5** with the reader's lead, on the Mac's own files; the exchange files' ticks name the callout frame there or in batch 4, whichever touches them first.
9. **The ladder** over the run's whole diff (list the flagship's sub-issues first: ledger row 25), the closeout ritual (ledger rows 11, 24), the ready line.

## 5. What reading in costs, and the list for the next lead

**The counts, each read from the lead's own session log** (the newest `.jsonl` of the project under `~/.claude/projects/`, the last `usage` entry: input + cache creation + cache read). The third lead: 413,200 after its read-in · 445,115 when its builder closed · 475,784 at its hand-over. The fourth: **438,007 after its read-in** (14:55) · 522,297 when its builder closed and was checked (15:13) · about 535,000 at its hand-over (15:17). Its 84,000 tokens of work were one short builder, three sessions answered and this file. The fifth, reading by the list below with the master plan and the board whole: **409,681 after its read-in** (15:27). It searched `notes/QUESTIONS.md` for this effort's ids and for the import and export doors, the document format, the export door's registry entry, sheets and the save panel: entry #208 is the only one on these surfaces, and none of this run's calls is there yet.

The fourth lead read the plan whole (180,000 characters), `SurfaceContracts.md` whole (132,000), the master plan whole (158,000), the board snapshot whole (109,000), `OperationContracts.md` whole (57,000) and the rest of the list below. Reading everything whole leaves room for one piece of work.

**Her ruling of 2026-12-24 for a successor inside a running effort:** "when a successor is taking over the same effort, it should read first the "read for a later reader" section"; and she agreed that such a successor may read the plan by the sections its handoff names, that list read cold by a fresh reader each time, and the questions ledger by search. Everything else the preflight asks stays as the rules have it. So, for the piece in front of you (items 2 to 5 above):

- The memory note, whole; your kickoff file, whole; your permission ONLY by the line ranges the kickoff gives. This file, whole.
- **The plan: FOR A LATER READER first (lines 1 to 20), then by section, never whole.** Line numbers as of this file's commit; check them with `grep -n '^## \|^### ' notes/plans/vx-24-execution-plan.md`: 162 to 174 (what is built from round 1: the sheet rests on R-24-2) · 205 to 239 (rounds 3 and 4 and Q13, the open questions) · 241 to 272 (§6a what closes the unit; §6b, which goes into every brief) · 441 to 448 and 777 to 784 (two short blocks §6g cites) · 800 to 963 (§6g: the brief, session A's record, the rulings) · 965 to 1061 (§6h: the closer's brief, its record, the check and the rulings) · 1062 to the end, 1118 (the ledger, LIVE STATUS). Left out because no step of this piece opens them: §1 to §5 and the closed batches' briefs and records.
- `notes/plans/vx-24/sitting-2-the-screens.html` lines 99 to 163 and 335 to 343 (the doors and the export sheet as drawn: session B's design and words) and 261 to 273 (what Import says); strip the tags when you print them. NOT the copy with its pictures inlined in the ignored screens folder.
- `notes/plans/vx-24/with-the-drags-run.md` and `from-the-reader.md`, whole (both short). `agreed-with-the-reader.md` and `proof-with-the-reader.md` only when the reader's lead sends something that touches them. Not `format-memo.md`: nothing in this piece changes the file.
- Canon beyond what loads by itself, as the preflight asks: the master plan's in-flight table (its lines 9 to 24) and latest closeout; the board snapshot (`notes/TICKETS.md` of the main checkout; this run's rows are under "13m — The variorum edition", VX-118 and VX-120 under "13n", and the import and export area by search); `notes/plans/workflow-transition-2026-10-06.md`; `notes/SessionResiliencyProtocol.md`; `notes/KnownFlakes.md`; **`notes/OperationContracts.md` whole** (the importer calls operations); in `notes/SurfaceContracts.md`, in full: "The app", "The note", "Doors to the outside", **and "The Library" and "The Bookcase and books"** (the working copy's new door sits in a book's note menu and in the sidebar's note rows); `notes/QUESTIONS.md` by search (its one entry on the import door is #208; it holds none of this run's calls yet: ledger row 24).
- **Seams.** This piece touches no `Sync/`, no custody or keychain, no schema, no protection, no editor seam, and changes no operation the MCP door calls: `SyncSpec`, `CastleRules`, `TEXTKIT2_NOTES` and `MCPSpec` are left out for that reason. If any of that turns out false, the spec is read in full first.

## 6. Lessons of this run's machinery

- **Read your own size from your own log before the first builder,** and tell whoever arranges successors what the read-in cost.
- **A place can reach a builder as a file,** and a place with a gap in it too: the builder reads the file's one line and the clock before every run, and waits in the foreground for the line to change. Write the file before the builder starts.
- **A message to a live builder interrupts its foreground wait:** the run it was waiting on goes on in the background. Send one only when the builder must act on it, and say what to do about a run in flight.
- **A builder that may write tests but no source lets a compile of the clean tree run beside its reading.** Check afterwards that its commits in that window touched only `Tests/` and notes.
- **While a builder is live, commit only by pathspec and do not edit the plan file.** Files the builder only reads (`from-the-reader.md`) can take a new section.
- **Keep tool output small:** outline a record by its bold lines, read a change as a diff, print a drawn page with its tags stripped, never re-read a file whole to edit it.
- **A page handed over is checked by its bytes in one script:** its hash and size, the slot's tag once and empty, no line of any example file in it, no path, no address, no site name.
- **After a stop of every session at once,** read the clock, the tree, the process list and the stage lock before anything else; whatever was not running lost nothing.

## 7. To carry into the closing notes, for a writer

From the first orchestrator: set-aside paragraphs left behind a deleted note have no screen that lists them and still wear their tags (VX-1413); a damaged file's doubled field is read differently by the Mac and a browser; a published file cannot say its language, so a screen reader mispronounces a take in another language; "history" in a working copy still holds sentences and whole Versions she has deleted.

From the second: a line set aside as a take is published unless unticked, and the sheet's only sign is "no reading picks it"; two readings can be published under one name and nothing says so; an imported published piece does not keep the name of the reading it opened on; a note with no words cannot be published and the reason needs a sentence; opening a file by double-clicking it is not in this run.

From the third, with session A's builder: a working copy cut short by a download lands as a note full of its own code unless it is refused (ruled refused, provisionally); a note that arrives sealed, or with locked takes, is not said to be so in the receipt; an edition named `.json` inside a folder is passed over and nothing says so; the import's open panel now offers every file, so a file the door cannot read is only refused after the pick.

From the fourth, with the reader's lead: a callout's frame (its kind, colour and emoji) goes out in a published file and nothing on any list said so (Q13 is with her); a reader of a published piece sees a callout passage as plain words, because the reader checks the frame and does not draw it; the published page has not yet run in Safari's engine, so the publish sheet's preview will be its first run there.
