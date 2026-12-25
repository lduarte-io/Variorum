# VM-297 — the orchestrator's handoff (kept current by whoever holds the seat)

First written 2026-12-24 15:49 by the first orchestrator; rewritten by the second for a third; kept by the third since 2026-12-25 09:06, level at 2026-12-25 09:11. The effort is OPEN. This file changes nothing of the effort's scope, cast or limits.

## The role, as it stands

Build lead and architect for one measuring build of the phone's editor, under /architect-phase, with two departures that bind: **nothing merges** (no PR, no closeout into main, no canon change, no author handoff), and **the three conditions of the record's section 1.3**. The orchestrator never implements and runs no part of a batch: one Opus builder at a time, then one fresh Opus cold reviewer per ladder round. The stage coordinator gives every simulator turn and every device act. Nothing is installed on, launched on, read from or removed from her phone without her explicit go for that act, said to the orchestrator.

**Where this stretch of the work ends** (the record's D-26): the build ready to install for her sitting, then a pause until she takes it up. That is: unit B built and shown on a simulator; the review ladder over the whole diff; the signed device build read from its product and installed nowhere; the one word "prepared" to the sitting's owner; and a one-page plan of the sitting in plain words. Nothing of these is skipped to get there. If the road stops, the nearest clean seam before it, said plainly.

## Read, in this order

1. **The record `notes/plans/vm-297-phone-editor-measuring-build.md`, FOR A LATER READER first** (lines 7 to 14), then these ranges (line numbers as of this file's commit; the record is long and most of it is builders' working record):
   - section 1, the limits, 15–29 · line 86 (how the principles bind instrumentation)
   - D-3, 137–154 · D-4, 155–166 · D-5, 167–173 · D-6, 174–181
   - section 6, THE SPECIFICATION, 182–253, whole · section 7, the units, 254–274 · section 8, THE RULES every brief carries, 275–290
   - D-7, 425–439 · D-8, 440–444 · D-9, 446–457
   - "Unit B, the proposal", 458–719, whole (P1 to P12, the decisions B-1 to B-8, the compile stop at 716–717, the ruling at 718) · D-10, 720–733
   - line 747 (the cleanup owed) · 803–813 (unit B adds no `URLSessionConfiguration`; no link is pressed in a run)
   - D-11, 1717–1737 · "D-2, settled", 1738–1744 · D-12, 1745–1752 · D-13 to D-20, 1753–1850
   - **this seat's:** D-21 to D-23, 1851–1876 · in "Session B1a, the builder's record": its head and LIVE STATUS, 1925–1943; what was found, 1944–1952; the roads to a real stop, 1953–1976; what the suite does, 1977–1989; turn 1's results, 2167–2200; turn 2's results with the rigs' table and the closing notes, 2294–2358 · D-24, 2201–2213 · D-26 (where this stretch ends), 2214–2220 · D-27 (the seed and the mark), 2221–2228 · D-25 (the listener ruled; the record cut into sessions B1b and B1c), 2229–2238 · the brief of session B1b, 2239–2271 · D-28 (the card she follows, read against the record, with its owner's answers), 2272–2293
   - **the third seat's:** D-29 (the seat, the brief's correction, the stage coordinator's terms as they stand), 2359–2365 · "Session B1b, the builder's record", from 2268, once its builder has opened it (its head and LIVE STATUS first)
   - the Ledger, from 2366, and LIVE STATUS, from 2382.
   - **added since, found by their headings:** D-30 (the first builder's writing read; piece 9 moved), D-31 (that builder closed at "written"; the stage coordinator's word on the disk), "Unit B, session B1b, the closer — the brief" and "Session B1b, the closer's record", all just above the Ledger.
   - **These numbers are as of the commit of 2026-12-25 09:11.** Session B1b's builder writes its record at line 2268, so every number after 2270 moves from its first commit on: find those sections by their headings until this list is brought level again.
2. **What can be left unread, by name:** section 2 (the principles; they bind as in the skill); section 3 (the first seat's preflight record); D-1 (settled and shown); "Unit A, turn 1" (295–424); "Unit A, turn 2" (734–1716) but for the two short ranges above (its scripts and results are needed only if a first launch is scripted again: then "S1" from 938 and "What the two scripts are not certain of" from 1706); the brief of session B1a (1877–1924: done); in B1a's record, "The helper files of both turns" and the two turns' scripts (1990–2166: needed only if one of its turns is run again).
3. **The diff,** `git diff 6408d89d6 HEAD -- App/`, by its names first. Read whole: `VariorumMobileApp.swift`'s hunks, `Measuring/MeasuringStart.swift`, `Measuring/MeasuringStop.swift`. The rest (the fence, the log, the mark, the rehearsal, the listening candidates, the two hosted suites) by their head comments, and whole only where the next session touches them.
4. **Of the mandatory preflight,** what this effort has leaned on, so that a kickoff which shortens the reading can name it: the master plan's "In flight" section (this effort's row, and those of VM-271, VM-296 and VX-1334 for overlap); on the board, the lines of VM-297, VM-271, VM-250, VM-252, VM-223 and VM-298; `notes/TEXTKIT2_NOTES.md` sections 0, 3 (its iOS findings above all), 4 and 5; `notes/CastleRules.md` rules 1 to 3, 7, 8 and 21 (the words card, the first launch, what a first run writes); `notes/SurfaceContracts.md`, The app (the phone's Settings, its sizes and controls, the message line), The note (the phone's note top and keystroke fence) and, in Doors to the outside, library protection; `notes/OperationContracts.md` for the operations session B2's seed and Reset call (`newBlock`, `lockVariant`, `newPostInReading`, `deleteReadingWithNotes`, the import of blocks); `notes/SessionResiliencyProtocol.md`; `notes/QUESTIONS.md` by search (#280 and #282 with their addenda; no entry names this effort). `notes/SyncSpec.md` bears on this effort only through the review ladder, whose reviewer reads it. The kickoff says what must be read; this list is only what was used.

## Where every session stands (2026-12-25 09:11)

- **The third orchestrator holds the seat since 2026-12-25 09:06** (the record's D-29). The second's session is closed.
- **Session B1b's builder was started at 09:13 on 2026-12-25 and ended its writing turn at 09:35 (`270ea17f1`): pieces 1 to 8 and their hosted tests written, nothing compiled.** It is CLOSED there and not started again (the record's D-31: its context stood at 643,530 by the harness's figure). **The closer's build is green and its READY for the one hosted turn went to the stage coordinator at 09:50 (the record's D-32); the turn waits for its go.** **A fresh closer, started after the commit of 2026-12-25 09:39, compiles, mends, runs the one hosted turn and gives session B1b's closing report** (its brief: "Unit B, session B1b, the closer", under D-31; its record right under that brief). Piece 9 is session B1c's (D-30). If no builder is alive when this is read, its own record ("Session B1b, the builder's record", LIVE STATUS) and `git log` say how far it came. An unfinished builder is continued by message first (the resiliency protocol's recovery order); one that has given its closing report is not started again.
- No stage claim is held and nothing boots; `b-phone-measure` is shut down. No build has started: the stage coordinator's go-on for builds is expected about 10:15 on 2026-12-25.
- Session B1a's builder gave its closing report at 08:30 on 2026-12-25 and is not started again. No reviewer has been started.

## State at the cutover, to verify and not to trust

Written 2026-12-25 08:33 by the second orchestrator at its hand-over. Verified by the third at 09:04 the same day, from git, the claim file, the process list and the simulator's list: as written.

- **Unit A is BUILT and SHOWN on a simulator** (the first seat; D-14, D-16 to D-19).
- **Unit B is cut into fresh builder sessions** (D-21, D-25): B1a the two opening checks; B1b the text side of the record; B1c the editor's and the library's side; B2 the sitting's notes and the Measuring screen (two setup taps, D-22); B3 the probes, the hold and the cues; B4 every row once.
- **Session B1a is CLOSED.** Both opening checks RAN on the simulator: the Debug-only stop stands on the road that changes no shared file (D-24, R-B3), with a second layer and a count owed by session B1b (R-B3 to R-B5); the listening storage is way 1, the storage the view already has, both ways having passed both tests (D-25). The sitting's owner has no objection (2026-12-25). It asked for one more comparison before the sitting, typed by the simulator's software keyboard with and without the listener: the last piece of session B1b's brief (D-25).
- **Session B1b is BRIEFED and its brief corrected (D-29); its builder is started after the commit of 2026-12-25 09:11.** Its build-for-testing waits for the stage coordinator's go-on (expected about 10:15 on 2026-12-25), then goes by the count into the existing folder.
- **The simulator device `b-phone-measure`** (found by name; its id is not written in the repo) is shut down. It holds the measuring app with its hosted test bundle, one made-up library with one empty note, the rig file of the three-way run, and its log. The product: `App/Variorum/DerivedData/vm297-measure/Build/Products/Debug-iphonesimulator/VariorumMobile.app`, built from `bbe7ad293`. Turn files: `App/Variorum/DerivedData/vm-297-evidence/` (gitignored).
- **The stand-in's worktree** `~/dev/variorum-vm-297-standin` stands untouched; its one Release build is made and no other is ever asked for.
- **Two crash report files of this effort** lie under the Mac's `~/Library/Logs/DiagnosticReports`, both written 2026-12-24 20:02:32 (`VariorumMobile-2026-12-24-200232.ips` and `…200232.000.ips`): two test launches ended the app on purpose. No later turn does.
- **Owed to the sitting's owner before her steps are written:** the Measuring screen's exact labels (session B2); what the install needs of her bodily (a device listing is a device act: a turn and her go); what the app's name reads on the app switcher's card and in the Settings list (on the Home Screen: "Measuring"); the rows that cannot be measured as written (P3, D-10 B-5, D-11 and D-28 hold what is known); the record file's likely size once a run has made one. Given already: the stop's footing. Also owed with "prepared": the list of everything in this build that differs from today's app (the first seat's list in the record's "Unit A, turn 2", T5; plus the mark, the fence, the stop's handler, and the listener's change of the storage object's class, D-25).
- **Narrowed by the sitting's owner, 2026-12-24 late:** no pass with a hardware keyboard, and nothing built or probed for one. Dictation, swipe typing and a second keyboard language are unanswered: no probe for them.

## What is owed next, in order

1. **Announce the seat** to the stage coordinator (claim name `b-phone`) and to the sitting's owner. DONE by the third seat, 2026-12-25 09:07: the stage coordinator restated its terms (D-29) and asks for the hour of each READY, to name a fixed place; the sitting's owner gave the path of the typing driver and three cautions from its own run (type the keys slowly, one at a time, or no grey completion shows; put the simulator's hardware keyboard away; a fresh device's first launch is a run of its own). The path goes in session B1b's start message and never in the repo.
2. **Session B1b by a fresh builder,** from its brief in the record. It needs one `build-for-testing` and one hosted simulator turn (ask the turn early, with the minutes and the suites' expected lines; no launch of the app, no first launch, no scan), and for its last piece, the typed comparison, a UI-test build and a second turn. Its start message gives the builder the path of the study's own typing driver, to read only: the sitting's owner has it. Then, each briefed in the record before its builder starts and each closing on what a simulator showed and the orchestrator read: **B1c** (items 6 and 9 to 13 of 6.2, the recording's cost on the long note, one whole visit's file read against 6.2; it may need flagged lines in `Shared/AutosaveCoordinator.swift` and `Shared/EditorBrain/TailCrystallizer.swift`: tell the stage coordinator their names first, and the D-3 check then names them); **B2** (the notes and the Measuring screen: P6, P7, D-22, D-27, D-28; read the sitting's owner's card once more when it starts); **B3** (the probes, the hold, the cues, the word for a spoiled pass: P4, P5, D-11, D-12, D-27, D-28); **B4** (every row once on a simulator, the long note's cost and its far end, the phone's hosted suites once with every red named).
3. One review ladder over the whole diff, `notes/REVIEW_PROMPT.md` verbatim, zero framing; the reviewer reads `notes/TEXTKIT2_NOTES.md`, `notes/CastleRules.md` and `notes/SyncSpec.md` in full first.
4. The signed device build (`-configuration Debug`, rule 13; never `-allowProvisioningUpdates`), installed nowhere: its identifier, name and entitlements read from the built product; the profile it picked named; the rehearsal file's symbols absent.
5. The one word "prepared", with the record's path, to the sitting's owner; and the one-page plan of the sitting in plain words. The sitting's owner writes the card she follows and builds it from this page, so the page holds exactly what only the build's lead knows, with no reasons: what the install needs of her bodily (cable or network, which Mac, what she must tap on the phone to allow it); the order of the build's screens from the Home Screen icon to the book of notes, with every label as it reads on screen (the words card's button, the Measuring screen's two buttons, Ready, Reset, Export, the mark's words while recording); what each row's note is titled in the book; what the export hands her and how large it is; what she sees if the app closes itself and is opened again; how the build is removed. Its path goes to the sitting's owner when it exists. Nothing is arranged with her on less than "prepared", and the sitting itself waits until she says she is ready to use the build.
6. Then the pause: FOR A LATER READER brought level, a short page for her, and nothing more started.

## Machinery lessons

From the first seat:
- A builder's session on this ground reads 400,000 to 800,000 tokens. Give each a narrow brief.
- A count of runs of six recovery-list words stops nothing: a simulator's own system log makes hundreds (D-19). State a shown number only as what was counted.
- A halt must leave things standing: a scan's number is tested before anything else runs, and a shutdown never shares a command block with a scan.
- While a builder is live in the worktree the orchestrator writes nothing there; drafts wait in a scratch folder and land at the seam. Commits by pathspec.
- Every time written comes from `date` or a commit's own stamp, in the same call.
- The scheme's Run action names Release: an unqualified build of this branch would make the RELEASED identity (rule 13; the hazard is ticket VM-298, and nothing of it is fixed in this run).
- An expected red, Mac suite only: `OneSyncKeysLeafCompositionTests`.

From the second seat:
- **A simulator app that ends itself puts the system's crash window on the shared screen.** The orchestrator said beforehand that none was expected, and one came (D-24, R-B2). No turn ends the app on purpose; a check that could is first asked of the stage coordinator as something that puts a window on the screen.
- Builds need no place from the stage coordinator, only its count rule and one line at start and end, which the builder sends itself (D-23). **Amended 2026-12-25 (D-29): a build also waits for the stage coordinator's go-on and stops at its HOLD, both passed on by the orchestrator.** Simulator turns: asked early, then READY with the tip, the minutes and the halt list; the go carries the exact claim line, which the orchestrator runs; the device is shut down before the release line.
- A builder ends its turn at READY and is continued by a message with the claim's line; that is one session. After its closing report it is not started again (D-21).
- The stage coordinator checks the tip against the base before every go; a notes-only commit after READY is fine, but say the new tip.
- A turn the stage coordinator offers "at once" can only be taken if the builder has already built: ask for turns early, and let the builder say READY per turn.
- At READY, read the builder's entry code and the turn's script yourself before giving your word on them; verify its claims from git, the product's own `Info.plist` and the simulator's list.
- A turn that waits behind merges can slip for hours: one 25-minute turn was moved seven times in thirteen hours. Say plainly, to the stage coordinator and to the session that coordinates the efforts, what queues behind a turn; that is what got it placed.
- A notes commit after READY changes the tip the stage coordinator checks. Hold notes until the turn is over, or send the new tip at once.
- The stage coordinator asks for the product's hashes with READY. A Debug build keeps its code in `VariorumMobile.app/VariorumMobile.debug.dylib`: hash that, the launcher and the test bundle's binary.

## Token counts

Each by the session's own estimate unless it says otherwise (no meter is available to an orchestrator).

- The first orchestrator at its cutover: about 700,000.
- The second orchestrator after the read-in, 19:30: about 350,000. At 23:47: about 450,000. At its hand-over, 2026-12-25 08:33: about 520,000.
- The third orchestrator after the kickoff's reading (the handoff's ranges, the diff, the master plan and the board in part), 09:06 on 2026-12-25: about 195,000. After the specs owed whole (TEXTKIT2_NOTES, CastleRules, OperationContracts, three sections of SurfaceContracts) and the first notes commit, 09:11: about 275,000.
- Session B1b's builder, by the harness's own figure: 643,530 at the end of its writing turn (09:35 on 2026-12-25), before any compile; its own estimate then was about 380,000. So its last piece moved to session B1c (the record's D-30).
- Session B1b's closer, by the harness's own figure: 356,852 at its READY (09:48 on 2026-12-25); its own estimate then was about 210,000.
- The third orchestrator after reading the closer's READY, 09:49: about 345,000.
- The third orchestrator when the closer was started, 09:39: about 320,000.
- The third orchestrator after reading that turn's hooks, 09:37: about 305,000.
- Session B1a's builder, by the harness's own figure: 537,293 at its READY (19:55); 549,716 after its first turn (20:03); 527,034 at its closing report (08:30 on 2026-12-25). Its own estimate at its close was about 350,000: the harness's figure is the one to plan by.

## Paste-ready kickoff for a successor

> You take over as the orchestrator of VM-297, the measuring build of the phone's editor, in worktree `~/dev/variorum-vm-297` on branch `vm-297-phone-editor-measuring-build`. Nothing of it merges. Read `notes/plans/vm-297-orchestrator-handoff.md` first and follow its reading order; verify its state section against git, the stage tool and the simulator's list before relying on it; then carry on from "What is owed next". Announce yourself to the stage coordinator with the claim name `b-phone` before anything builds or boots.
