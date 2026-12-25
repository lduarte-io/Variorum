# VM-297 — the orchestrator's handoff (kept current by whoever holds the seat)

First written 2026-12-24 15:49 by the first orchestrator; rewritten by the second for a third; kept by the third from 2026-12-25 09:06 and rewritten by it for a fourth, level at 2026-12-25 12:35. The effort is OPEN. This file changes nothing of the effort's scope, cast or limits.

## The role, as it stands

Build lead and architect for one measuring build of the phone's editor, under /architect-phase, with two departures that bind: **nothing merges** (no PR, no closeout into main, no canon change, no author handoff), and **the three conditions of the record's section 1.3**. The orchestrator never implements and runs no part of a batch: one Opus builder at a time, then one fresh Opus cold reviewer per ladder round. The stage coordinator gives every simulator turn and every device act. Nothing is installed on, launched on, read from or removed from her phone without her explicit go for that act, said to the orchestrator.

**Where this stretch of the work ends** (the record's D-26): the build ready to install for her sitting, then a pause until she takes it up. That is: unit B built and shown on a simulator; the review ladder over the whole diff; the signed device build read from its product and installed nowhere; the one word "prepared" to the sitting's owner; and a one-page plan of the sitting in plain words. Nothing of these is skipped to get there. If the road stops, the nearest clean seam before it, said plainly.

## Read, in this order

Line numbers are as of this file's commit of 2026-12-25 12:35; no builder is alive, so they hold until the next one writes.

1. **The record `notes/plans/vm-297-phone-editor-measuring-build.md`, FOR A LATER READER first** (7–13).
2. **What a lead needs before it starts session B1c, the typed comparison:**
   - section 1, the limits, 15–28 · section 8, THE RULES every brief carries, 275–289
   - D-3, 137–153 · D-6, 174–180 · in D-9, R-A5 (line 454)
   - for its first launch: D-13, 1753–1761 · D-15, 1770–1779 · D-16, 1781–1787 · D-19, 1816–1840
   - D-20, 1842–1849 · D-23, 1870–1875 (amended by D-29 and D-31) · D-24, 2201–2212 · D-25, 2229–2237 · D-26, 2214–2219
   - the third seat's: D-29 (the seat; the stage coordinator's terms), 2384–2389 · D-30, 2391–2398 · D-31 (a writer and a closer; the disk), 2400–2404 · D-34 (the hosted turn, its red, the mend), 2751–2761 · D-33 (the sessions cut again; a builder reports before its first build), 2763–2768 · D-35 (session B1b closed; what it leaves unshown), 2825–2831
   - what session B1b built: "Session B1b, the closing report", 2638–2723 · "What the next sessions must know", 2725–2741
   - **the brief of session B1c, 2770–2791** (final)
   - to judge its turn's script at READY: session B1a's helper file and the scripts of its two turns, 1990–2166
   - the Ledger, 2833–2847, and LIVE STATUS, from 2849.
3. **Before session B1d's brief is made final and its builder started** (not needed for B1c): line 86 · D-4, 155–166 · D-5, 167–173 · section 6, THE SPECIFICATION, 182–253 · section 7, 254–274 · D-7, 425–439 · D-8, 440–444 · D-9, 446–457 · "Unit B, the proposal", 458–719 · D-10, 720–733 · line 747 · 803–813 · D-11, 1717–1737 · "D-2, settled", 1738–1744 · D-12, 1745–1752 · D-14, D-17, D-18, 1763–1814 · D-21, D-22, 1851–1869 · D-27, 2221–2227 · D-28, 2297–2317 · the draft brief of session B1d, 2797–2823.
4. **What can be left unread, by name:** section 2 (the principles; they bind as in the skill); section 3; D-1; "Unit A, turn 1" (295–424); "Unit A, turn 2" (734–1716) but for the short ranges above; the brief of session B1a (1877–1924); session B1a's record but for what item 2 names (its results are summed in D-24 and D-25); the brief of session B1b and its piece 9 as it stood (2239–2266); "Session B1b, the builder's record" (2268–2295); the closer's brief (2406–2429) and the closer's record above its closing report (its LIVE STATUS, mends, scripts and both turns' results: 2431 to the line before the closing report); D-32 (the first READY, overtaken by D-34); "Turn (c), results: turn 2" and "What the next session must know" of session B1a (2319–2373, 2375–2382).
5. **The diff,** `git diff 6408d89d6 HEAD -- App/`, by its names first. Read whole: `VariorumMobileApp.swift`'s hunks, `Measuring/MeasuringStart.swift`, `Measuring/MeasuringStop.swift`, and the flagged lines in the three editor files (`git diff 6408d89d6 HEAD -- App/Variorum/VariorumMobile/Features/Write/`: about 107 added lines, five `#else` arms). The rest by their head comments, and whole only where the next session touches them (`MeasuringRehearsal.swift` and `MeasuringRecord.swift` for session B1c).
6. **Of the mandatory preflight,** what this effort has leaned on, so that a kickoff which shortens the reading can name it: the master plan's "In flight" section (this effort's row and its neighbours') and its latest closeout; on the board, the lines of VM-297, VM-271, VM-250, VM-252, VM-223 and VM-298; `notes/SessionResiliencyProtocol.md`; `notes/plans/workflow-transition-2026-10-06.md`; `notes/TEXTKIT2_NOTES.md` (in full before briefing or ruling on a session in the phone's editor); `notes/CastleRules.md` (in full before any launch of the app, which session B1c's turn is); `notes/OperationContracts.md` (in full before a session whose notes are made through operations: B1c, B2); `notes/SurfaceContracts.md`, "The app", "The note" and, in "Doors to the outside", library protection; `notes/QUESTIONS.md` by search (no entry names this effort). `notes/SyncSpec.md` bears on this effort only through the review ladder, whose reviewer reads it. The kickoff says what must be read; this list is only what was used.

## Where every session stands (2026-12-25 12:35)

- **No session of this effort is alive.** The third orchestrator hands the seat over at this commit (the record's D-35). Session B1b is CLOSED: its writer ended at 09:35 and its closer gave the closing report at 12:32 on 2026-12-25; neither is started again. No reviewer has been started.
- No stage claim is held (the last was released at 12:30:52); nothing of this effort builds, tests or runs; `b-phone-measure` is shut down.

## State at the cutover, to verify and not to trust

Written 2026-12-25 12:35 by the third orchestrator at its hand-over.

- **Unit A is BUILT and SHOWN on a simulator** (the first seat; D-14, D-16 to D-19).
- **Unit B's sessions** (D-21, D-25, D-33): B1a the two opening checks, CLOSED; **B1b the text side of the record, CLOSED** (D-30 to D-35); **B1c the typed comparison, BRIEFED, its builder not started**; B1d the editor's and the library's side, a DRAFT brief; B2 the sitting's notes and the Measuring screen (two setup taps, D-22); B3 the probes, the hold and the cues; B4 every row once.
- **What session B1b showed:** the recorder, Record's switch and the table of seeded notes, the listener (way 1), items 1 to 5, 7 and 8 of 6.2, both layers of the stop and the canary's handler, the file and its header, each change's cost: all in hosted runs on the iOS 27.0 simulator. First turn, 11:40 to 11:52: 254 executed, 253 passed, 1 failed (a test that let the editor's model go; D-34). After the mend, in test code only, 12:24 to 12:30: "Test run with 23 tests in 4 suites passed after 5.217 seconds."; the other four runs of the first turn stand on the same app library. The three marked-text overrides and the hearing of attribute writes stay (all 48 rig verdicts identical to the stock rig).
- **What it did NOT show** (D-35): the app with this code has never been launched; nothing has been typed by a software keyboard; `export()`, Record's launch argument and the flush on leaving the screen are built and not run. Session B1c's first launch is the first look at all of that.
- **The product:** `App/Variorum/DerivedData/vm297-measure/Build/Products/Debug-iphonesimulator/VariorumMobile.app`, built from `b89792107` (the tip adds notes only). Its hashes (SHA-256): the app's library `VariorumMobile.debug.dylib` `bd6b0c09a6e5531b239c6ae2ebf4b1b8de57c9b3579114d52daa342c8197fde7`; the tests' binary `e9ba8b46e1ee0ab4078bed4e83fe3cdba72d282fef509ca99bcc86f5edb3d564`; the launcher `aad44c33be10016d22db7b714076b311b3b46bd86b54788576b089ad70875963` (the launcher's hash moves with every change to a test, by its signature alone; the library says whether the app's code moved).
- **The simulator device `b-phone-measure`** (found by name; its id is not written in the repo) is shut down. It holds that product with its hosted test bundle, one made-up library with one empty note, the rig files of both sessions (the earlier one renamed, not removed), and its log. Turn files: `App/Variorum/DerivedData/vm-297-evidence/` (gitignored): `b1b-turn-1`, `b1b-turn-2`, `b1b.zsh`.
- **The stand-in's worktree** `~/dev/variorum-vm-297-standin` stands untouched; its one Release build is made and no other is ever asked for.
- **Crash reports of this effort** under the Mac's `~/Library/Logs/DiagnosticReports`: the two of 2026-12-24 20:02:32 and none since. Every turn leaves two or three of iOS's own `AppIntentsLiveEntityService`, which are not this app's.
- **Owed to the sitting's owner before her steps are written:** the Measuring screen's exact labels (session B2); what the install needs of her bodily (a device listing is a device act: a turn and her go); what the app's name reads on the app switcher's card and in the Settings list (on the Home Screen: "Measuring"); the rows that cannot be measured as written (P3, D-10 B-5, D-11 and D-28 hold what is known); the record file's likely size (session B1c reads one visit's). Given already: the stop's footing. Also owed with "prepared": the list of everything in this build that differs from today's app (the first seat's list in "Unit A, turn 2", T5; plus the mark, the fence, the stop's handler round the app's run and round five editor callbacks, the three marked-text overrides, and the listener's change of the storage object's class with its overridden character and attribute calls, D-25).
- **Narrowed by the sitting's owner, 2026-12-24 late:** no pass with a hardware keyboard, and nothing built or probed for one. Dictation, swipe typing and a second keyboard language are unanswered: no probe for them.

## What is owed next, in order

1. **Announce the seat** to the stage coordinator (claim name `b-phone`) and to the sitting's owner, and ask the stage coordinator its terms as they stand (D-29 and D-31 have them as of 2026-12-25: a build only after its go-on, by the count, into the existing folder, stopping at its HOLD; a turn asked early, READY separately, the go only from it with the exact claim line, which the orchestrator runs; it also orders quiet stretches in which nothing builds, runs or searches the whole tree, to be passed on to a live builder at once).
2. **Session B1c, the typed comparison, by a fresh builder,** from its brief in the record: small and alone. Its start message carries the path of the study's own typing driver, to read only (the sitting's owner gave it on 2026-12-25 with three cautions: type the keys slowly, one at a time, or no grey completion shows; put the simulator's hardware keyboard away; a fresh device's first launch is a run of its own; ask it again for the path, which is never written in the repo). It needs a build of the UI-test scheme and ONE simulator turn of about 25 minutes that launches the app: first with no test runner, going on only at the build's own "root: shell". That launch is also the first launch of session B1b's code. The builder reports at the end of its writing turn, before its first build (D-33); the orchestrator reads its launch arguments and its turn's script before READY. If the two runs differ, the choice of listener is open again (D-25): stop, and take it to the sitting's owner.
3. **Then session B1d,** the editor's and the library's side: make its draft brief final from session B1c's verdict and D-35's two handed items, tell the stage coordinator the names of the two shared editor files it flags (`Shared/AutosaveCoordinator.swift`, `Shared/EditorBrain/TailCrystallizer.swift`) before its builder starts, and expect to close its writer at "written" and show the work with a closer (D-31, D-33). Then, each briefed in the record before its builder starts and each closing on what a simulator showed and the orchestrator read: **B2** (the notes and the Measuring screen: P6, P7, D-22, D-27, D-28; a door that clears the record file; the table filled at every launch; read the sitting's owner's card once more when it starts); **B3** (the probes, the hold, the cues, the word for a spoiled pass: P4, P5, D-11, D-12, D-27, D-28); **B4** (every row once on a simulator, the long note's cost and its far end, the phone's hosted suites once with every red named).
4. One review ladder over the whole diff, `notes/REVIEW_PROMPT.md` verbatim, zero framing; the reviewer reads `notes/TEXTKIT2_NOTES.md`, `notes/CastleRules.md` and `notes/SyncSpec.md` in full first.
5. The signed device build (`-configuration Debug`, rule 13; never `-allowProvisioningUpdates`), installed nowhere: its identifier, name and entitlements read from the built product; the profile it picked named; the rehearsal file's symbols absent.
6. The one word "prepared", with the record's path, to the sitting's owner; and the one-page plan of the sitting in plain words. The sitting's owner writes the card she follows and builds it from this page, so the page holds exactly what only the build's lead knows, with no reasons: what the install needs of her bodily (cable or network, which Mac, what she must tap on the phone to allow it); the order of the build's screens from the Home Screen icon to the book of notes, with every label as it reads on screen (the words card's button, the Measuring screen's two buttons, Ready, Reset, Export, the mark's words while recording); what each row's note is titled in the book; what the export hands her and how large it is; what she sees if the app closes itself and is opened again; how the build is removed. Its path goes to the sitting's owner when it exists. Nothing is arranged with her on less than "prepared", and the sitting itself waits until she says she is ready to use the build.
7. Then the pause: FOR A LATER READER brought level, a short page for her, and nothing more started.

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

From the third seat:
- **The harness's figure after a builder's turn is that builder's CONTEXT, not a running total** (it fell between two turns of one builder), and a builder's own estimate runs far under it (380,000 against 643,530; 350,000 against 484,089). Plan by the harness's figure. A session that writes eight pieces ends its writing turn past the line: have every builder report before its first build, and give the compile and the simulator turn to a fresh closer when it is past about 450,000 (D-31, D-33). The closer's read-in was quick and it built green on its second attempt.
- A closer's whole session (read-in, two mends, two turns, a traced red, the closing report) took it from about 357,000 to 484,000 by that figure.
- **A red in this effort's own new test is traced by reading before anything is mended,** and the orchestrator verifies the trace from the test, the code and the log itself. A test of a safety layer gets a control (the layer off, then on, under a handler of the test's own), not a build with the layer taken out: that build would end the test host and could put the crash window on the shared screen (D-34).
- The stage coordinator's quiet stretches forbid searches over the whole tree as well as builds and runs. Pass the order to a live builder at once; read single files meanwhile.
- A hosted turn that was placed hours ahead ran early when a gap opened: keep READY standing, the product untouched, and the closer idle but open.
- With READY the stage coordinator wants to know which earlier runs are NOT repeated after a mend and why: the app library's hash is the argument. It also asks whether any source-scan suite reads the tests folder (none does: each walks `VariorumMobile/`, some also `Shared/`).
- Every notes edit of this seat was made by a small script that refuses unless each old text matches exactly once and reads the clock itself; nothing was written in the worktree while a builder was live.

## Token counts

Each by the session's own estimate unless it says otherwise (no meter is available to an orchestrator).

- The first orchestrator at its cutover: about 700,000.
- The second orchestrator after the read-in, 19:30: about 350,000. At 23:47: about 450,000. At its hand-over, 2026-12-25 08:33: about 520,000.
- The third orchestrator after the kickoff's reading (the handoff's ranges, the diff, the master plan and the board in part), 09:06 on 2026-12-25: about 195,000. After the specs owed whole (TEXTKIT2_NOTES, CastleRules, OperationContracts, three sections of SurfaceContracts) and the first notes commit, 09:11: about 275,000.
- Session B1b's builder, by the harness's own figure: 643,530 at the end of its writing turn (09:35 on 2026-12-25), before any compile; its own estimate then was about 380,000. So its last piece moved to session B1c (the record's D-30).
- The third orchestrator at its hand-over, 12:35: about 455,000 (its own estimate).
- Session B1b's closer at its closing report (12:32): 484,089 by the harness's figure; its own estimate about 350,000.
- Session B1b's closer, by the harness's own figure: 356,852 at its READY (09:48 on 2026-12-25); 369,715 after the hosted turn; 415,288 after reading it (11:55); its own estimates were about 210,000, 235,000 and 275,000.
- The third orchestrator after reading the hosted turn and its red, 11:56: about 400,000.
- The third orchestrator after reading the closer's READY, 09:49: about 345,000.
- The third orchestrator when the closer was started, 09:39: about 320,000.
- The third orchestrator after reading that turn's hooks, 09:37: about 305,000.
- Session B1a's builder, by the harness's own figure: 537,293 at its READY (19:55); 549,716 after its first turn (20:03); 527,034 at its closing report (08:30 on 2026-12-25). Its own estimate at its close was about 350,000: the harness's figure is the one to plan by.

## Paste-ready kickoff for a successor

> You take over as the orchestrator of VM-297, the measuring build of the phone's editor, in worktree `~/dev/variorum-vm-297` on branch `vm-297-phone-editor-measuring-build`. Nothing of it merges. Read `notes/plans/vm-297-orchestrator-handoff.md` first and follow its reading order; verify its state section against git, the stage tool and the simulator's list before relying on it; then carry on from "What is owed next". Announce yourself to the stage coordinator with the claim name `b-phone` before anything builds or boots.
