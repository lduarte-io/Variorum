# VM-297 — the orchestrator's handoff (kept current by whoever holds the seat)

First written 2026-12-24 15:49 by the first orchestrator; rewritten 2026-12-24 23:47 by the second, for a third. The effort is OPEN. This file changes nothing of the effort's scope, cast or limits. Lines marked PENDING are filled at the cutover.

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
   - **this seat's:** D-21 to D-23, 1851–1876 · in "Session B1a, the builder's record": its head and LIVE STATUS, 1925–1943; what was found, 1944–1952; the roads to a real stop, 1953–1976; what the suite does, 1977–1989; turn 1's results, 2167–2200 · D-24, 2201–2213 · D-26 (where this stretch ends), D-27 (the seed and the mark), D-25 and the brief of session B1b (both DRAFTS until the listener is ruled), then D-28 (the card she follows, read against the record: nine open points for sessions B2 to B4 and the one-page plan), which follow D-24 in that order; PENDING: turn 2's results, inside B1a's record
   - the Ledger and LIVE STATUS, at the record's end.
2. **What can be left unread, by name:** section 2 (the principles; they bind as in the skill); section 3 (the first seat's preflight record); D-1 (settled and shown); "Unit A, turn 1" (295–424); "Unit A, turn 2" (734–1716) but for the two short ranges above (its scripts and results are needed only if a first launch is scripted again: then "S1" from 938 and "What the two scripts are not certain of" from 1706); the brief of session B1a (1877–1924: done); in B1a's record, "The helper files of both turns" and the two turns' scripts (1990–2166: needed only if one of its turns is run again).
3. **The diff,** `git diff 6408d89d6 HEAD -- App/`, by its names first. Read whole: `VariorumMobileApp.swift`'s hunks, `Measuring/MeasuringStart.swift`, `Measuring/MeasuringStop.swift`. The rest (the fence, the log, the mark, the rehearsal, the listening candidates, the two hosted suites) by their head comments, and whole only where the next session touches them.
4. **Of the mandatory preflight,** what this effort has leaned on, so that a kickoff which shortens the reading can name it: the master plan's "In flight" section (this effort's row, and those of VM-271, VM-296 and VX-1334 for overlap); on the board, the lines of VM-297, VM-271, VM-250, VM-252, VM-223 and VM-298; `notes/TEXTKIT2_NOTES.md` sections 0, 3 (its iOS findings above all), 4 and 5; `notes/CastleRules.md` rules 1 to 3, 7, 8 and 21 (the words card, the first launch, what a first run writes); `notes/SurfaceContracts.md`, The app (the phone's Settings, its sizes and controls, the message line), The note (the phone's note top and keystroke fence) and, in Doors to the outside, library protection; `notes/OperationContracts.md` for the operations session B2's seed and Reset call (`newBlock`, `lockVariant`, `newPostInReading`, `deleteReadingWithNotes`, the import of blocks); `notes/SessionResiliencyProtocol.md`; `notes/QUESTIONS.md` by search (#280 and #282 with their addenda; no entry names this effort). `notes/SyncSpec.md` bears on this effort only through the review ladder, whose reviewer reads it. The kickoff says what must be read; this list is only what was used.

## Where every session stands (2026-12-25 04:19; written before the seat's account changes, which pauses every session)

- **The orchestrator (second seat):** waiting, nothing in flight. No stage claim held, no build, test or simulator of this effort running, `b-phone-measure` shut down. Its last commit is this one.
- **Session B1a's builder** (one Opus session, started 19:37): NOT running. It ended its turn at 20:03 after the first simulator turn; its last commit is `595302d32` ("Turn (c), results: turn 1"). It waits to be CONTINUED by a message carrying the stage claim's line for its second turn (the three-way run; the script is "Turn 2" in its record; the stage coordinator has given 30 minutes for it, the settle judged by the load, to be released rather than started late). After that turn it gives its closing report. If it cannot be continued, a fresh closer runs "Turn 2" from the record: the product is built and the suites are in the tree.
- **No other session of this effort exists.** No reviewer has been started.
- **In the record as DRAFTS, to be made final after that turn:** D-25 (the listener PENDING; the record cut into sessions B1b and B1c) and session B1b's brief.

## State at the cutover, to verify and not to trust

Written 2026-12-24 23:47; PENDING lines are filled when the seat is handed over.

- **Unit A is BUILT and SHOWN on a simulator** (the first seat; D-14, D-16 to D-19).
- **Unit B is cut into fresh builder sessions** (D-21, and D-25 when written): B1a the two opening checks; B1b the text side of the record; B1c the editor's and the library's side; B2 the sitting's notes and the Measuring screen (two setup taps, D-22); B3 the probes, the hold and the cues; B4 every row once.
- **Session B1a:** its first check RAN on the simulator: the Debug-only stop stands on the road that changes no shared file (D-24, R-B3). Its second, the three-way run for the listening storage, is built and has had its READY since 19:55. PENDING: its turn, its result, and the ruling on the listener.
- **The simulator device `b-phone-measure`** (found by name; its id is not written in the repo) is shut down. It holds the measuring app with its hosted test bundle, one made-up library with one empty note, and its log. The product: `App/Variorum/DerivedData/vm297-measure/Build/Products/Debug-iphonesimulator/VariorumMobile.app`, built from `bbe7ad293`. Turn files: `App/Variorum/DerivedData/vm-297-evidence/` (gitignored).
- **The stand-in's worktree** `~/dev/variorum-vm-297-standin` stands untouched; its one Release build is made and no other is ever asked for.
- **Two crash report files of this effort** lie under the Mac's `~/Library/Logs/DiagnosticReports`, both written 2026-12-24 20:02:32 (`VariorumMobile-2026-12-24-200232.ips` and `…200232.000.ips`): two test launches ended the app on purpose. No later turn does.
- **Owed to the sitting's owner before her steps are written:** the Measuring screen's exact labels (session B2); what the install needs of her bodily (a device listing is a device act: a turn and her go); what the app's name reads on the app switcher's card and in the Settings list (on the Home Screen: "Measuring"); the rows that cannot be measured as written (P3, D-10 B-5, D-11 hold what is known); the record file's likely size once a run has made one. Given already: the stop's footing.
- **Narrowed by the sitting's owner, 2026-12-24 late:** no pass with a hardware keyboard, and nothing built or probed for one. Dictation, swipe typing and a second keyboard language are unanswered: no probe for them.

## What is owed next, in order

1. PENDING at the cutover: session B1a's second turn, if it has not run (its builder is continued by a message with the claim's line; the script is in its record), then the ruling on the listener with the sitting's owner (the rule is D-11's and D-12's two tests; R-B6 weighs only between two observers).
2. **Session B1b by a fresh builder,** from its brief in the record (PENDING: written at the cutover). Then B1c, B2, B3, B4, each briefed in the record before its builder starts, each closing on what a simulator showed and the orchestrator read.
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
- Builds need no place from the stage coordinator, only its count rule and one line at start and end, which the builder sends itself (D-23). Simulator turns: asked early, then READY with the tip, the minutes and the halt list; the go carries the exact claim line, which the orchestrator runs; the device is shut down before the release line.
- A builder ends its turn at READY and is continued by a message with the claim's line; that is one session. After its closing report it is not started again (D-21).
- The stage coordinator checks the tip against the base before every go; a notes-only commit after READY is fine, but say the new tip.
- A turn the stage coordinator offers "at once" can only be taken if the builder has already built: ask for turns early, and let the builder say READY per turn.
- At READY, read the builder's entry code and the turn's script yourself before giving your word on them; verify its claims from git, the product's own `Info.plist` and the simulator's list.

## Token counts

Each by the session's own estimate unless it says otherwise (no meter is available to an orchestrator).

- The first orchestrator at its cutover: about 700,000.
- The second orchestrator after the read-in, 19:30: about 350,000. At 23:47: about 450,000. At 04:19 on 2026-12-25: about 465,000. PENDING: at its hand-over.
- Session B1a's builder, by the harness's own figure: 537,293 at its READY (19:55); 549,716 after its first turn (20:03). PENDING: at its closing report.

## Paste-ready kickoff for a successor

> You take over as the orchestrator of VM-297, the measuring build of the phone's editor, in worktree `~/dev/variorum-vm-297` on branch `vm-297-phone-editor-measuring-build`. Nothing of it merges. Read `notes/plans/vm-297-orchestrator-handoff.md` first and follow its reading order; verify its state section against git, the stage tool and the simulator's list before relying on it; then carry on from "What is owed next". Announce yourself to the stage coordinator with the claim name `b-phone` before anything builds or boots.
