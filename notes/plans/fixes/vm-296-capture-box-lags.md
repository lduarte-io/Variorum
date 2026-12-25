# VM-296 — Run: the capture box's two lags on the phone, measured

**STATUS: READY, NOT MERGED (2026-12-25) — kickoff 2026-12-23. Built, reviewed and closed out short of the merge, which waits for her go on the gate's one red (VM-299); pull request #95.** `/architect-phase`; Fable orchestrates, Opus implements and cold-reviews.
Branch `vm-296-capture-box-lags`, worktree `~/dev/variorum-vm-296` (the Pro). Members by the sub-issue listing:
**VM-79** (the tap into the box) and **VM-77** (Open from the box into a note). 1.7 is released, so the hold on merging app code is over; this run builds to
ready-to-merge and asks for its merge by the wave's road.

---

## FOR A LATER READER

*(Written at the close, 2026-12-25, BEFORE THE MERGE: the fix is built, reviewed and NOT MERGED. Everything under this section is the run's working record, kept as written; a later session reads this section and no more unless it reopens the fix.)*

**Where it stands: READY BUT FOR HER GO.** The pull request is #95. The merge gate is red by one speed test on iOS 27.0 that fails on main's own products too (VM-299, not traced). By the gate rule (R-1233-24) the merge waits until VM-299 is traced or fixed, or until she says go; nobody's call stands in for hers (§10.30's last paragraph). **At her go** (the fix merges; VM-299 is then traced as its own work, before the next phone build)**:** `git fetch` and look at what moved on main since `03f9c121b`. If only notes moved: merge main in, then place the shared ledgers' entries from `notes/plans/fixes/vm-296-closeout-drafts.md` (the living record; QUESTIONS, taking the next number, which the contract line and her handoff then cite; the master plan's paragraph, with the outgoing one rolled into the archive and the in-flight row retired; the finals ledger) and her go, in her words, in §12, all in ONE notes-only commit, which a fresh reader checks. If code moved: merge it in, run the phone's Release compile again and ask the stage coordinator which gate runs repeat, before anything is called ready again. Then the merge commit on the stage coordinator's turn; the tickets (VM-296 Done; VM-77 back under VM-72 with its diagnosis; VM-79 under VM-72 in Needs Lillian with what was built); the cleanup (the worktree, the branch, both simulators, the build folders; the evidence stays as item 5 below says); `Tools/vx sync` on main. **Her other two choices, as put to her:** wait, and VM-299 is traced first, at her word since it is new work, the merge following the trace; or wait and decide after her phone's sitting. Either way this branch waits unchanged.

**What the run was.** Her report of 2026-12-23: "there's still awful lag on the phone when clicking into the quicknote box and going anywhere". Two tickets: VM-79 (the tap into the capture box) and VM-77 (Open from the box into a note), both behind her hold on the phone's wave 2. Her ruling R-296-1 made a narrow exception: measure both on her phone, fix the tap now if today's layout allows it without touching the editor, only trace Open.

**The mechanism, as settled.**
- *How the tap looked.* At the caret the shelf went from one line to its open split, sized against the whole page and animated; the keyboard's rise then shrank the page and the split landed on it unanimated. The box moved twice on two clocks, its frame drawn at a height below zero for half the motion (§10.9's rulings; the trace is §10.10's "The design, proposed").
- *How long the tap waits.* Not the box's layout. On a simulator the box takes the same time as a plain field in the app (565 against 561 ms from the touch to the keyboard up, §3.12); as a launch's first keyboard both wait about 220 ms longer (§3.13). Beside a field outside the app (Contacts' search) it is level within 3 ms to the keyboard standing, on today's code and on the fix; for the keyboard's start there is no result (§10.21's rulings 14 to 19). No sentence of this run says the wait is the system's: her report of 2026-12-24 (§12) is unsettled until her phone's video. Seen in one clip and measured by nothing: other apps' fields lighten within 15 to 33 ms of the touch, the app's own show nothing until the caret, 110 to 128 ms after it (§10.18, ruling 15).
- *Open.* The note asks for the keyboard while the box's keyboard is still leaving, and the main thread is held about 700 ms; an Open made with the keyboard already away shows her words 0.7 s sooner (§3.12; `notes/plans/fixes/vm-296-open-trace.md`). Written on VM-77. Not fixed.

**The fix, as built (her ruling R-296-2: the box and the shelf under it only).**
- The rule: `MobileShelfLayout` — `split(…, openIn:)`, `openingBeat` (30 ms), `openingBackstop` (500 ms), `wait(region:atCaret:)`.
- The shelf: `MobileShelfView` keeps the room the box is open in and opens the box once, when the room under it has stood still; it hears no keyboard notice.
- The box's face: `MobileQuickNote`, one value, `isOpen`; the model untouched.
- The pin: `MobileCaptureBoxRiseUITests`, a real tap on a real keyboard. The rule in every ordinary phone run: `MobileShelfOpeningRuleTests` and `MobileShelfOpeningTests`.
- The instruments that stay: `MobileTapProbe` (it counts in Debug builds only; in Release each counted site is one empty call), its five sites in the shell's three files, and the measuring suites `MobileCaptureBoxTapUITests`, `MobileCaptureBoxOpenUITests` and `MobileLaunchFirstKeyboardUITests`.
- The contract line: `notes/SurfaceContracts.md`, The app, "The phone's bottom bar".

**Her rulings (§12, her words).** R-296-1, the exception · R-296-2, fix it now, box only, reaching her phone with the next phone build · R-296-3, nothing is built for a hardware keyboard · R-296-4, the branch's earlier commits stay. PROVISIONAL, for the VM-296 entry in `notes/QUESTIONS.md` (numbered at the merge; drafted in the working file): P-296-F1 (the box rides and does not jump), P-296-F2 (half a second with no software keyboard), P-296-F3 (30 ms and 500 ms; a tap whose keyboard takes longer than half a second opens as today).

**The evidence that matters.**
- The pin red on today's tree and green on the fix in three turns (§10.10, §10.13, §10.16). The recorded tap walked picture by picture on a simulator: the frame drawn in every picture, one motion (§10.10, "The turn's readings").
- A tap made right after a note's keyboard: tested, run twice on 2026-12-25 (the short turn of 05:22 to 05:32, and the gate's second turn), both green, each on a simulator, "NOT SEEN: the system gave the page the keyboard's whole room"; never walked (§10.21's ruling 20).
- The ladder (§14): the measuring code two rounds; the fix one round with no blocker and no major, then a sanity pass and a line-by-line check over every later commit.
- The merge gate. the whole phone target on a simulator of the run's own (iOS 26.2), on `985ac1175`: "Test run with 1359 tests in 245 suites passed after 958.197 seconds with 6 known issues." (1346 passed, 0 failed, 13 skipped, the gated speed suite, by the log; the tool's verdict as run was "VERDICT: ZERO EXECUTED (2) - 1344 test(s) executed over 1 run(s)" and is not called green: the run hung after its verdict (VX-1313), its result bundle was never finished, and the console count takes two tests of one name as one (VX-1473); the stage coordinator read the log itself and let the turn stand) · this run's seven UI tests (iOS 27.0), on `9af7a9692`, four runs, each "VERDICT: GREEN (0)": "Executed 3 tests, with 0 failures (0 unexpected) in 191.866 (191.881) seconds", "Executed 2 tests, with 0 failures (0 unexpected) in 519.490 (519.500) seconds", "Executed 1 test, with 0 failures (0 unexpected) in 380.903 (380.911) seconds", "Executed 1 test, with 0 failures (0 unexpected) in 323.644 (323.650) seconds" · **the speed leg is RED, by one test, in three runs of three on iOS 27.0:** in the gate's second turn, on `9af7a9692`, "Test run with 13 tests in 1 suite failed after 135.534 seconds with 1 issue.", "VERDICT: RED (1)", the one test `aLibraryRowOpensItsNoteThroughTheShellsPush()`, "VM-69 (100k): a Library row's open reads the note ONCE — read [1.0, 2.0, 2.0, 2.0, 2.0]"; run again on the same products, on `3b593f17e`, "Test run with 13 tests in 1 suite failed after 133.677 seconds with 1 issue."; and on main's own products at `909921d0f`, on the same device and boot, "Test run with 13 tests in 1 suite failed after 133.282 seconds with 1 issue.", the same test with the same reads, so main reads the note twice there without this fix (VM-299, not traced); on iOS 26.2 the leg passed, once, on `3b593f17e`: "Test run with 13 tests in 1 suite passed after 129.305 seconds.", "VERDICT: GREEN (0) - 13 test(s) executed over 1 run(s)". The test is on no flake list. **By the gate rule (R-1233-24) this is a red gate: the merge waits until VM-299 is traced or fixed, or until she says go.** Every leg ran on one code: the products built on `f7224be80`, comments only from there to `985ac1175` ("comment-only: YES — 5 changed Swift file(s), each identical with comments stripped"), and no file outside `notes/` changed after that.
- The phone app's Release compile on `9af7a9692`: "** BUILD SUCCEEDED **".

**Open, in order.** Before all of it, the merge itself, which waits for her go (above).
1. Nothing of this run is measured on her phone. Both lags are read at the one sitting with her phone: the first tap after an unlock and a later tap apart, Open, the same taps on video beside another field, her verdict after each (VM-308).
2. The fix reaches her phone with the next phone build; the half-second backstop is read there beside her slowest taps (VM-309).
3. Hers to answer, holding nothing: the band in the bar's colour that the shell still shows (Q-8); Open as a proposal (Q-6); whether VM-79 closes on what is built (VM-79; Needs Lillian from the merge).
4. Tickets born: VM-299 · VM-300 · VM-301 · VM-302 · VM-303 · VM-304 · VM-305 · VM-306 · VM-307 · VM-308 · VM-309 · VX-1473.
5. Kept in the main checkout's ignored `App/Variorum/DerivedData/vm-296-evidence/`: `gate-phone` (the gate's first turn's log and the hang's sample) until VX-1473 closes; `gate-speed`, `settle-27-ours`, `settle-27-main` and `settle-26-ours` until VM-299 closes.

---

## 1. Her words and her ruling

- **Her report, 2026-12-23:** "there's still awful lag on the phone when clicking into the quicknote box and going
  anywhere".
- **Her earlier words on the same two roads** (the VM-44 audit's source, `notes/plans/vm-44/her-words.md`): "There's
  significant lag when going to the quick entry box, when going from the quick entry box into a note."
- **The hold this run is an exception to.** Her words of 2026-11-22 (`notes/plans/vx-1033-nov-22-sitting.md`):
  "i'll probably just wait and only run wave2 once this is done. I'd rather the core of the app be stable before
  making more changes." The master plan's in-flight row for VM-271 records the wait as her word of 2026-11-24: the
  phone's wave 2 waits on VM-271. Both tickets are wave 2's (umbrella VM-72).
- **R-296-1 — her ruling of 2026-12-23, the narrow exception.** The choice was put to her as: (a) a narrow
  exception: measure both at the phone sitting, fix the tap lag now if today's layout allows it without touching the
  editor, and only trace the Open lag; (b) keep the hold. Her answer: "let's go with a for both." (the same message
  answered one other question, not this run's).
  **For VM-79 and VM-77 only.** The rest of the hold stands: no other wave 2 ticket moves, and today's phone editor
  is not patched (VM-250 and VM-252 stay as they are).
- **What her answer did not grant:** installing a build on her phone. The "before" readings come from the build she
  already has. A fix reaches her phone by a way she chooses (§6).

## 2. Scope and the edge

**In scope.**
1. Both lags measured on her phone as it is: the first tap after unlock and a later tap, apart; Open to the note
   visible; Open to a keyboard she can type on with the caret where it belongs; her own verdict beside each number.
2. The tap fix, if today's layout allows one: shown not to need the box's rebuild, proven against a baseline taken
   under the same conditions.
3. The Open lag traced to its causes with their sizes, written onto VM-77. No fix.

**The edge ("without touching the editor").** Nothing under `App/Variorum/VariorumMobile/Features/Write/` and
nothing in the shared editor code (`App/Variorum/Shared/EditorBrain/`). This run's files are the capture box's own
(`Features/Shell/MobileQuickNote.swift`) and the shelf it sits on (`MobileShelfView.swift`,
`MobileShelfLayout.swift`), with the timing catalog where a count is needed (`Shared/AppTiming.swift`,
`Features/Perf/`). **A fix that would change how the shell hosts an open note or its keyboard is the editor's edge:
stop and ask her.** In `MobileShellView.swift` that means the note's push, the liveness hand-off and the keyboard
floor's rule as it meets a note (`MobileKeyboardFloor`, `noteShowing`).

**A third road, by her kickoff answer (§12): leaving the box another way** (a tab, a book, Today, New Note while the
box holds the keyboard). No ticket names it and her exception names two. The call made for her, told to her the same
hour: it is measured at the sitting and traced with Open, since both run the box's one filing road
(`MobileQuickNoteModel.file`), and it is not fixed here. If the trace finds a cause of its own, it gets a ticket at
close.

**Not this run's.** VM-73 (the box rebuilt: several paragraphs, File and Open buttons, putting the keyboard away) and
VM-74 (the Bookcase gets the home screen). The umbrella's plan (`notes/plans/vm-44/plans/minted/umbrella-05.md`)
puts VM-79 behind VM-74 behind VM-73, and VM-77 behind VM-73. So the tap fix must be shown to stand without them, or
the run stops at the measurement and records that the fix waits for the rebuild.

**Stops.** If the fix needs the rebuild. If the fix crosses the edge above. If VM-79's re-layout is not the main
cause of what she feels: she is told before anything is fixed.

## 3. What is known at kickoff (each checked this session, with its pointer)

**3.1 The code on both paths is the code on her phone.** Her phone carries the build of commit `a8c0a49ad`.
`Tools/comment-only --base a8c0a49ad --tip 2d1cc8957` says: `MobileQuickNote.swift` and `MobileShelfView.swift`
changed in comments only; `MobileShelfLayout.swift`, `MobileKeyboardFloor.swift` and `MobileShellBand.swift` did not
change; everything changed under `Features/Write/` is comment-only; `Features/Perf/` and `Shared/AppTiming.swift` did
not change. One code change in `MobileShellView.swift` (a book's page leaving when its book is gone), off both
paths. So the 1.7 build changes neither lag, and what is measured on her phone is what today's tree does.

**3.2 The 2026-11-24 baseline cannot stand as today's number.** It is the comment on VM-176: build "1.0 (1) Release
· 10EE37CF", collecting since Nov 22. Tap the box → keyboard up: n 14, median 440 ms, 424–1674 ms. Open → note on
screen: n 7, median 659 ms, 641–706 ms. Open → keyboard up in the note: n 7, median 1151 ms. An ordinary note open
from a list: median 32 ms. Two things about it:
- It was taken on a build from before `dae368b4e` (2026-11-25), which added the keyboard floor: a probe that writes
  the shell's state, inside an animation, every time a keyboard rises (`MobileShellView.swift`, the
  `MobileKeyboardFloorProbe` background; `MobileKeyboardFloor.swift`). Her phone's build has it; the baseline's
  build did not. The tap's road gained work on the shell after the baseline.
- The one series mixes every tap. Nothing in it separates the first tap after unlock from a later one.

**3.3 What the app's own timer sees.** "Tap the box → keyboard up" begins when the box's focus flips
(`MobileQuickNote.swift`, the face's `.onChange(of: focused)` → `AppTiming.boxFocused`) and ends at
`keyboardDidShow` (`MobileTiming.start`). So:
- A wait between her finger and the focus is outside it. If the main thread is busy when she taps (the shell being
  rebuilt after an unlock, a sync round's deliveries), the tap waits in the queue and the timer has not started.
- The keyboard's own rise is inside it. The baseline's spread is narrow (424 to 440 ms for most of 14 taps), which
  is what a fixed system animation looks like. How much of the 440 ms is the keyboard alone is not known: no
  reading exists for a plain field on her phone. A control is needed (§5, M3).
- Dropped frames are invisible to it. A rise that stutters and a rise that is smooth take the same time.

**3.4 The tap, as built today** (the audit's §1, `notes/plans/vm-44/audit/F-performance-trace.md`, read again
against today's tree; pointers by symbol):
1. The tap moves focus to the box's `TextField(axis: .vertical)` (`MobileQuickNoteBox.field`).
2. The focus is reported to the model (`setFocused(true)`), which the shelf reads inside its `GeometryReader`
   (`MobileShelfView.body`).
3. The shelf re-splits from collapsed to expanded (`MobileShelfLayout.split`), animated over 0.18 s; the box is
   re-made with a new height, its line limit goes from 1 to several and its field gains a minimum height while it
   is taking the keyboard.
4. The keyboard's rise shrinks the shell's root reader, which holds all three pages (Starred, Bookcase, Library);
   none opts out of the keyboard's safe area, so all three are laid out again at the smaller height, the two hidden
   ones included.
5. The shelf's own reader shrinks too, so the split and the line limit are computed a second time.
6. **Since 2026-11-25:** the keyboard floor's probe hands the shell a reading (`keyboardReading`, written inside
   `withAnimation`), and the shell then writes `avoidanceSawKeyboard` from `.onChange(of: sighting)`. Each is a
   change of the shell's own state, so the shell's body, which builds all three pages, runs again for each.
7. No store work runs on a tap.

This is traced by reading. **How much any of it costs on her phone is not known.** Whether it adds time, drops
frames, or neither is what the measuring is for.

**3.5 The speed suite cannot reach a keyboard.** `MobileHerPathsPerfTests` says so in its header: under
`xcodebuild test` the simulator stays in hardware-keyboard mode and the two "→ keyboard up" spans never fill. A real
software keyboard exists only on the UI-test road (`VariorumMobileUITests/MobileKeyboardRevealUITests.swift`, a
dedicated simulator, a held stage claim).

**3.6 Her phone.** An iPhone 17 Pro, paired to the Pro (`xcrun devicectl list devices`).

**3.7 Nearby, and not this run's.** VM-107 (after the library locks and opens again, the box keeps using the closed
library; High; the lock's umbrella): under Castle the box is on a stale session from the first app switch of each
launch, which is the state most of her taps are made in. It is named here because it is a condition of the
measurement, not as work. VM-233 (filing a quick note reads the Keychain; Medium; the second speed pass) sits on the
Open road: its share belongs in the Open trace.

**3.8 The phone's Release builds carry code-coverage counters** (found by Unit S's implementer; checked again by
the orchestrator with `otool -l`). The build her phone carries (kept at `~/dev/variorum-builds/vm-260-a8c0a49ad`)
and the 1.7 phone build kept beside it both hold the `__llvm_prf_cnts`, `__llvm_prf_data` and `__llvm_covmap`
sections: the app counts every function and branch it runs. What that costs on her phone is not measured, and it is
not named as the cause of either lag. It is a condition of every number taken on her phone, and a control taken in
another app does not share it. Why the builds are made that way is not established here (the implementer read
`CLANG_COVERAGE_MAPPING = YES` from the Release build settings and suspects the scheme's test plan). Not this run's
to change: it went to the wave coordinator for the 1.7 release run the hour it was confirmed. The 1.7 release run
then read the exported Mac app the same way and found no coverage sections in it or in its embedded helper: the
Mac's release road is not instrumented, the phone's plain builds are. Whether the phone's 1.7 build ships as built
is hers, asked in the release run's tab.

**3.9 Her phone's own table, copied 2026-12-24 before 1.7 reached the phone.** She copied the readout (Settings ▸
Diagnostics ▸ Timing… ▸ Copy) and it is kept word for word with the wave's private records
(in the business repo, not this one); the lines
this run leans on are quoted here exactly. It holds two builds: "1.0 (1) Release · 47E3D260, collecting since Nov
28" (the build her phone carries) and the build before it, "3C7BCCDB, collecting since Nov 25".

| Series | The build she carries (since Nov 28) | The build before it (since Nov 25) | The 2026-11-24 baseline (§3.2) |
|---|---|---|---|
| Tap the box → keyboard up | n 85 (last 64) · median 456 ms · 3.9–1613 ms · last 738 ms | n 11 · median 441 ms · 37–1477 ms | n 14 · median 440 ms · 424–1674 ms |
| File → box clear | n 63 · median 9.6 ms · 3.4–31061 ms | n 8 · median 9.9 ms · 1.7–24 ms | n 7 · median 7.8 ms |
| Open → note on screen | n 50 · median 682 ms · 69–4470 ms · last 691 ms | n 7 · median 669 ms · 86–993 ms | n 7 · median 659 ms · 641–706 ms |
| Open → keyboard up in the note | n 51 · median 1169 ms · 716–3144 ms | n 7 · median 1162 ms · 761–1205 ms | n 7 · median 1151 ms |
| Open a note → on screen (any road) | n 96 (last 64) · median 34 ms · 3.9–83 ms | n 12 · median 33 ms | n 20 · median 32 ms |
| Unlock → home on screen | n 76 (last 64) · median 66 ms · 33–249 ms | n 8 · median 112 ms | n 9 · median 65 ms |
| Unlock → Library ready | n 76 (last 64) · median 92 ms · 31–292 ms | n 8 · median 147 ms | n 9 · median 91 ms |

Also on the build she carries: "Notes opened 119", "Editors built 4577", "Restarted before they ended: 4445".

**Her phone took 1.7 on 2026-12-24** (at her go, as built, with the coverage counters). The capture box's code in
1.7 is the code this table was taken on (§3.1), and this run has fixed nothing. So a reading on 1.7 is a second
"before" on the same code, a check that the numbers hold across builds; it is not the "after" of any fix. The app's
table on the phone starts a new "This build" there. A fresh Copy is asked of her only after she has used it a while.

**Every number in this table was taken on a build that carries coverage counters (§3.8).** So is every reading on
her phone until a build without them is on it. A before and an after are comparable only when both builds are made
the same way.

**What the orchestrator reads in it (inference, to be settled by Unit S, Unit T and the sitting):**
1. **The tap's number did not move when the code did.** Three builds, 440, 441 and 456 ms, and the newest carries
   the keyboard floor's extra passes over the shell that the oldest did not (§3.2). If VM-79's re-layout added
   much time inside the timer's window, that change would show. So inside the window the time looks like mostly the
   keyboard's own rise. What VM-79's passes cost may be frames (H3), or a wait before the window opens (the finger
   to the focus), which no number here can see. Not settled: no plain-field control exists yet.
2. **Open is slow by about one keyboard down and one keyboard up, not by the filing.** The filing is about 10 ms.
   An ordinary open is 34 ms. Open from the box is 682 ms to the note and 1169 ms to a keyboard she can type on,
   and those two have held on three builds. Some Opens took 69 and 86 ms: something differs between a fast Open and
   a slow one, and Unit T is asked what (§10.4). SUSPECTED until traced: the slow ones are the ones made with the
   keyboard up, which is VM-77's own description.
3. **The rebuild after an unlock is short by these marks** (home on screen 66 ms, never over 249 ms in the last
   64). That weakens H1 as the audit ranked it; it does not cover work that goes on after the home screen shows.
4. **An editor is built about 38 times for each note opened** (4577 against 119), and the open span was restarted
   4445 times, which is nearly the difference. TRACED in code: `MobileWriteScreen.init` restarts the span
   (`AppTiming.noteRequested`) and builds a `MobileEditorViewModel` every time the screen's value is made, and the
   editor's init counts itself (`AppTiming.editorBuilt`). This is the audit's suspect 2D, with her phone's number on
   it. It lives under `Features/Write/`: the editor's, not this run's. Sent to the phone editor's study.
5. **Two spans above twenty seconds** (one filing at 31 s, one leaving at 23 s) are read as marks that stayed open
   across the app's suspension until shown otherwise; Unit T is asked.

**3.10 The road out of the box, traced (Unit T, reading only).** The trace is its own file,
`notes/plans/fixes/vm-296-open-trace.md` (spot-checked: one file, no code touched). What it settles and what it
leaves, in its own labels:
- TRACED: the box drops the caret and asks for the note in the same turn (`reset()`, then `pendingOpen`), so on this
  road the keyboard is always sent away first and called back later, by the note's `arrive(focus:)` after its words
  are read and drawn. The caret lands at the start because nothing carries over that she was typing at the end. No
  sleep, debounce or awaited animation of the app's own lies between the press and her words.
- By arithmetic on her table: the filing is about 10 ms; about 600 ms pass between the filing's end and the last
  time the note's screen is built; her words follow within 83 ms; the keyboard is up about 490 ms after that, which
  is about one rise.
- SUSPECTED, ranked: (1) her words wait on the box's keyboard leaving, or on the page's slide; (2) the main thread
  is held in the one turn that drops the caret and pushes; (3) the rebuilds of the note's screen while the keyboard
  leaves keep the main thread busy. The same road with no keyboard reads about 60 ms on the simulator, and her
  fastest Opens (69 and 86 ms) look like it.
- Where a cure would live: the first half in the box's own files (when the caret is dropped, against when the note
  is asked for); the second half, the arriving note taking the keyboard over, in the shell and `Features/Write/`,
  which is the editor's edge.
- Leaving the box another way has no cause of its own; three points are its own (the box's keyboard stays up over
  the next page until the filing ends; a swipe rebuilds all three pages as the finger moves; Today and New Note wait
  for a store write before anything moves).
- The readings that would settle it are that file's §7.2: seven small groups at her phone, the deciding one an Open
  made with the keyboard already put away, and one video of a slow Open.

**3.11 The first simulator readings, as the architect reads them (2026-12-24).** The readings are §10.2's "The
first readings" (a simulator of her phone's model, a Debug build; no time is her phone's). The orchestrator looked
at the recorded tap's frames itself; they show what the frame table says.

*The tap.*
- **The wait for the keyboard is the keyboard's.** *(This sentence read two fields of this app beside each other and was never a finding about other apps: ledger row 20 and §10.19's "The control's readings" stand in its place. The rest of the bullet is left as the reading it was.)* From the caret to the keyboard up: 468 ms on the simulator (the
  app's own span 456.5 ms; her phone's median is 456 ms). Of it 396 ms is the system's rise, from the keyboard
  announced to up. Everything the tap sets off in the app is over 187 ms after the finger comes down, and nothing
  counted runs in the last 380 ms of the rise. So the system's rise is most of the number, and what the app is
  counted doing ends before most of it: that much is measured. **Not measured: the box against a plain field.** All
  seven readings of the Library's search fell in a spoiled stretch (they were of the same order, 483 ms from the
  caret to up, and prove nothing). Until a clean control is read, "the box is no slower than a plain field" is not
  established, and H2 is unlikely, not refuted. The clean control is owed in the next turn.
- **What the app adds is on screen.** In the first 300 ms the box's dashed frame vanishes, an empty band jumps in
  where the bar will end, the bar is drawn over the box's hint, the hint and the caret are gone for a frame, and a
  flat frame appears and grows up over the book rows. H3, as "it looks wrong while it rises", is shown.
- **The first keyboard of a launch is slower:** about 80 ms more from the finger to the caret and 75 ms more from
  the caret to the keyboard announced, with a 300 ms hold of the main thread (the turn's one clean reading; it holds
  two more, laid out in §3.12). A tap right after a re-lock is not measured.
- **Three builds of all three pages for one rise are the shell's, not the box's:** the Library's search sets off
  the same three. The box adds one more split and two more runs of its own body.

*So, for the tap fix:* one exists in today's layout and needs neither VM-73 nor VM-74: make the rise one motion.
**It would make the tap look right; it would not make the keyboard come sooner** (shown for a later tap only; the
launch's first keyboard is §3.12's). Its pieces: (i) in the box and the
shelf, the frame must not vanish and regrow, and the split must not be made against the whole screen and then again;
(ii) the page's foot jumps while the bar rides the keyboard, which is the shell's band for every root keyboard, and a
change there is asked of her first. Her word is asked before anything is built (Q-5). **Asking is not her word:** no fix is briefed or built until she
has answered in her own words, and the orchestrator's recommendation is not her answer. If she chooses the box and
the shelf only, the shell's band and its keyboard floor are outside it and are asked of her again.

*Open.* On the simulator her words are on screen 755 ms after the press and the note's keyboard is up at 1267 ms
(her phone: 682 and 1169). The main thread is held, not idle, from about 67 ms to about 770 ms; the rebuilds of the
note's screen do not fill the hold; the box's keyboard is reported gone just before it ends. By inference the note's
caret call (`becomeFirstResponder` in `arrive(focus:)`), made while the box's keyboard is still leaving, is where
the thread waits, and her words, in the page at about 80 ms, cannot be drawn until it returns. One Debug line where
the note says its words are in the page would show it. If it is so, the cure is the one VM-77 names: the keyboard
is not sent away before the note takes it. Half of that is in the box's files and half is the note's taking over,
the editor's edge. It is outside her ruling (trace only): brought to her as a question (Q-6), not built.

**3.12 The second simulator readings, as the architect reads them (2026-12-24).** The readings are §10.2's "The
second readings" (the same simulator, a Debug build, one boot; the stage holder declared no window spoiled; no time
is her phone's). The orchestrator checked the tables against the printed lines.

*The tap.*
- **The box is no slower than a plain field in this app: H2 is refuted on the simulator.** From the finger's touch
  to the keyboard up the box takes 565 ms and the Library's search 561, read in one stretch on one library. That
  is the comparison to lean on. The rows measured from "the caret" (469 against 481) are not like for like: the
  probe's caret mark is one control's notice for the box and another's for the search, and the two need not be
  posted at the same point of taking the caret (the ladder's round 2, finding 3). From the first counted body that
  answers the caret to the keyboard up the two read 460 and 457.
- **Where the time is, on a later tap.** Of the 565 ms, 67 are the test's finger held down, about 28 the wait for
  the caret, about 70 the wait for the keyboard to be announced, and 400 the system's rise. Everything the app is
  counted doing is over about 185 ms after the touch, for the box and for the search alike. So on a later tap the
  only part of the wait a change to the app could reach is the 100 ms or so before the rise begins, and it is alike
  for the two fields measured. One of the three builds of the pages falls inside it (about 3 ms of counted bodies);
  the other two come after the keyboard is announced, set off by its notices. What fills the rest of that stretch
  is not known, and how much of it a field outside this shell would also spend is not measured (the control in a
  system app is the sitting's, §5 M3).
- **The launch's first keyboard is another matter, and it is not attributed** (the ladder's finding 1, §14). Four
  readings, in ms:

  | The launch's first keyboard | Touch to announced | Announced to up | Touch to up | The main thread's longest hold |
  |---|---|---|---|---|
  | First turn, 04:30 (a spoiled window) | 654 | 437 | 1091 | 715 |
  | First turn, 04:35 (the clip's run, not timed) | 412 | 422 | 834 | 402 |
  | First turn, 04:38 (clean) | 321 | 402 | 723 | 300 |
  | Second turn, 07:57 | 478 | 409 | 887 | 462 |
  | A later box tap, second turn (median of 7) | 165 | 400 | 565 | 119 |

  The rise is about the same. Nearly all of the extra, about 155 to 490 ms, falls before the keyboard is announced,
  with the main thread held: the very stretch a change to the app could reach. Whose time it is is not known. Every
  launch so far spent its first keyboard on the box, so no plain field has been read as a launch's first keyboard;
  it may be the box, the shell, or the system loading its keyboard for the first time. It fits her "Always slow,
  worse at first". A tap right after a re-lock is still not measured. That reading was owed before the tap fix could be briefed or
  declined, and the third turn took it: §3.13.
- So §3.11's reading stands for a later tap, now on a measured control: **on a later tap a fix in the box and the
  shelf would make the rise look right and would not make the keyboard come sooner.** For a launch's first tap the
  third turn shows the same (§3.13).

*Open.*
- **The cause of the even wait is shown on the simulator.** With the box's keyboard up at the press, her words are
  in the note's page 97 ms after the press; the note has the caret 676 ms after that, the main thread held all the
  while; her words are on screen at 777 ms and the keyboard is up at 1294. With the keyboard put away before the
  press the same stretch is 15 ms: her words are on screen at 60 ms and the keyboard is up at 704. The two legs
  were made turn about in one launch, five each, and their ranges are hundreds of milliseconds apart.
- **So the wait is the note's call for the caret, made while the box's keyboard is leaving.** That keyboard is
  reported gone about 678 ms after it is told to leave, and the caret comes about 50 ms after that. The trace's
  deciding reading (its group F) is made, on the simulator. Its candidate 1 names the condition (the box's keyboard
  on its way out); its candidate 4, which it had nearly ruled out, names the place (the caret call holding back the
  note's own words). Candidates 2 and 3 do not fit. Why the system holds the call that long is not seen.
- **On the glass** (the recorded Open): the note's page slides a third of the way in without her words and stops;
  nothing moves for about 625 ms; then the page is in place with her words whole, and the new keyboard comes in
  from the right edge.
- **What a cure could gain, by these readings:** her words about 0.7 s sooner. If the keyboard were also kept up
  for the note to take over, which is what VM-77 asks, the second rise of about half a second would go as well;
  that is not measured, since nothing here keeps a keyboard up across the push.
- The app's own mark for her words on screen falls inside a hold of the main thread, 7 to 21 ms before that hold
  ends, so the words may reach the glass that much later than the mark says. It is at most about 13 ms of the 716
  and moves no conclusion (the ladder's finding 9).
- Her ruling for Open is trace only. The cure is not designed here and nothing is built. Q-6 stands, its facts
  brought up to date on her page. The diagnosis is written onto VM-77, which stays open. Her phone's own reading of
  an Open with the keyboard already away is still the sitting's.

*What the turn corrected.* After the first turn's first Open the library was not empty of books (the app makes a
journal and its sample book at a library's first write), so the two turns' box times are not one series, and row
K's premise is wrong (§10.2, "The second readings").

*What the readings do not change.* Her word is asked before anything is fixed (Q-5, Q-6), and no fix is briefed or
built until she has answered in her own words.

**3.13 The third simulator readings, as the architect reads them (2026-12-24).** The readings are §10.2's "The
third readings" (the same simulator and build; eight fresh launches in one quiet stretch, 10:51 to 10:57, with the
stage holder's load record every fifteen seconds; no time is her phone's). The orchestrator read the printed lines
itself before the write-up came, and they agree.

- **As a launch's first keyboard a plain field waits about as long as the box.** From the touch to the keyboard up
  the box takes 820 ms (769 to 832) and the Library's search 801 (770 to 809), three launches each, turn about; to
  the keyboard's announcement, 391 and 379. The medians are 11 to 18 ms apart and the ranges overlap. A later tap
  reads 565 and 561 (from another boot; it shows the size of the extra and no more).
- **So as a launch's first keyboard the box is no slower than a plain field. That none of the extra is the box's
  own is not shown** (the ladder's round 2, finding 1). The control would show it only if the search had no
  first-use cost of its own, and it has one: in all four launches where the box had already spent the launch's
  first keyboard, the search's own first tap was still slow to the announcement (193 to 245 ms, against 150 to 184
  for its later taps). So some 48 to 80 ms of the search's extra looks like a field's own first use, and a like
  share of the box's, at most about 90 of its 820 ms, is SUSPECTED. The leg that would read it, the search first
  and then the box, was not run. Three launches a side cannot show a difference of a few tens of milliseconds
  either way.
- **Most of the extra falls before the app runs anything the probe counts.** On a launch's first tap no counted
  body runs until 150 to 185 ms after the finger lifts; on a later tap it is about 37. The review's fuller split
  (`notes/plans/fixes/vm-296-review-round-2.md`, finding 2) puts nearly all of the hold before the announcement
  outside the counted work; an earlier line here said 89 to 112 ms, which was about a third of it. Whether that
  stretch is the shell's or the system's (a process's first keyboard) cannot be told here: no field outside the
  shell was read. **The app's own span begins at the box's first body, after most of this, so her phone's timing
  table will read a first tap as better than it was** (§5, Unit M).
- **A boot's first keyboard is slower again:** 1040 ms from the touch, one reading, beside the stretch's highest
  load. Of the earlier first readings the 07:57 one (887) was a boot's first. The 04:30 one (1091) was not (the
  hosted test had already raised keyboards in that boot) and fell in a spoiled window.
- **There is a fall across the stretch,** on both fields alike since they alternate: to the announcement the box
  reads 410, 391, 351 and the search 379, 381, 347. The system's own processes were busiest beside the first
  launches. The box is the earlier of each pair, so the fall counts slightly against it.
- **For the tap fix (Q-5):** on a later tap nothing measured gives the box a wait of its own. As a launch's first
  keyboard it is no slower than a plain field, and a small share of its own first use is suspected and unread. The
  fix on offer, one motion for the rise in the box and the shelf, is aimed at neither: it would make the rise look
  right, and nothing measured says it would shorten the wait. A change that
  could reach a launch's extra, if any can, would lie in the shell or beyond it, outside this run's edge; none is
  proposed. This reading answers the ladder's finding 1, and her page says so.
- Still not measured: a tap right after a re-lock; a Release build; her phone.

## 4. Which lag is it? (the question the measuring answers)

Her words are "clicking into the quicknote box and going anywhere". Candidates, and what would tell them apart:

| # | What she may be feeling | Where it comes from | What separates it |
|---|---|---|---|
| H1 | A wait right after opening or unlocking the app, before the box answers at all | The shell rebuilt on a reopened library; the tap queued behind it (audit §10, lag 1 rank 1) | The first tap after unlock is slower than a later one; the wait is before anything moves; the app's timer does not show it |
| H2 | The keyboard takes long to come up, every time | The focus choreography of §3.4 (VM-79; audit rank 2) | A later tap is as slow as the first; the box's rise is slower than a plain field's on the same phone |
| H3 | The rise stutters or jumps, every time | The same choreography, costing frames and not time | Times match a plain field's; dropped frames or a visible jump on video |
| H4 | The keyboard itself is that slow on this phone | iOS | The box matches a plain field in another app |
| H5 | "Going anywhere" is Open into the note | VM-77's road: the filing before any move, the keyboard down then up, the caret at the start | Her own answer; the Open readings |
| H6 | "Going anywhere" is leaving the box another way (a tab, a book, Today) | The filing on leaving, the page's return to its root | Her own answer; a reading per road |

**If VM-79 is not the main cause (H1 or H4), she is told before anything is fixed.**

**After her kickoff answers (§12):** she feels the tap, Open and leaving another way, so H5 and H6 are both hers;
"always slow, worse at first" keeps H1 beside H2 and H3. Nothing is ruled out yet. The harness's first tap after a
launch is kept apart for H1; a tap right after a re-lock is not reproduced yet.

## 5. Acceptance units, and the evidence each closes on

Planned by `notes/PhaseSizingGuidance.md`: one unit per implementer session, the evidence named first. Four small
units; none is phase-sized.

**Unit M — the measurement on her phone (hers and the pooled sitting's; no code).** Evidence: readings from her
phone as it is, with her verdict.
- **M1, the readout, in groups.** Settings ▸ Diagnostics ▸ Timing…, Reset before each group and Copy after it, so
  the groups do not mix: (A) later taps, the app open and settled for ten seconds, five taps; (B) the first tap
  after an unlock, five times (leave the app, come back, Face ID, tap at once); (C) the first tap after a cold
  launch, twice; (D) Open with a long capture in the box, three times, by the open door and by Return.
- **For groups B and C the readout is not enough.** Its clock for the tap starts at the box's first body, and on a
  first tap most of the extra wait falls before that (§3.13). M3's video of the screen is the reading that counts
  for a first tap; the readout's number is laid beside it, never in its place.
- **M2, her verdict** for each group in her own words: instant, slight or awful, and where the wait is (before
  anything moves, while the keyboard rises, a stutter).
- **M3, what the timer cannot see.** Her finger to the first movement, and the rise itself, frame by frame: a
  slow-motion video of the phone from a second camera, or a trace of the installed app taken over the cable if she
  allows it at the sitting. With a control on the same phone: the same tap in the Library's search field, and in a
  plain field of a system app.
- **M4, Open:** the note visible; a keyboard she can type on; the caret's place; whether the keyboard goes down and
  comes back.
- A cost to tell her: measuring Open makes real notes in her library, three or so; they go to the Trash after.

**Unit S — the tap reproduced and counted where it can be run (one implementer session; measuring code only, no
behaviour change).** A dedicated simulator of her phone's model with a real software keyboard, on the UI-test road.
Evidence: per tap, how many times the shell's body, each page's body and the shelf's split run, and the two spans
the readout names, as medians over runs; the same harness is the "before" a fix is proven against. Simulator
durations are never quoted as her phone's.

**Unit F — the tap fix (one implementer session; only after Unit S, and after her word if the cause is not
VM-79's).** Evidence: a count red on today's tree and green on the fix; the box's text and the caret's place
unchanged; the shelf's ruled shapes unchanged (one line at rest, the ruled room on focus, the bar riding the
keyboard); a walk on the simulator; then the "after" on her phone by the way she chooses (§6). If no fix exists in
today's layout without the rebuild or without crossing the edge, this unit is not built and the dependency is
recorded on VM-79.

**Unit T — the Open lag traced (reading, and the sitting's numbers; no code).** Evidence: the road from the press to
a keyboard she can type on, step by step against today's tree, each step with its measured share where the readout
or Unit M gives one; written onto VM-77, which stays open.

## 6. What goes on her phone

- The "before" readings come from the build she has, at the pooled sitting, with nothing installed.
- The phone's Debug and Release builds share one bundle identifier and her library is off limits. So a fix reaches
  her phone one of two ways, and which is hers to choose: with the next released phone build that carries it, or in
  a second short sitting she grants.
- For the second: shown first on a disposable target that the build cannot open her normal data and that her
  released app works afterward; agreed with the 1.7 release run and the phone editor's study; at her explicit go;
  nothing uninstalled.
- She is asked which she wants once it is known whether a fix exists. **Answered 2026-12-24 (§12, R-296-2):** the
  option she chose says the fix reaches her phone with the next phone build. The second way is not asked for.

## 7. The cast, the stage, the wave

- **Cast:** the standing one. Fable orchestrates and never implements; one Opus implementer per unit; one fresh Opus
  cold reviewer per ladder round (`notes/REVIEW_PROMPT.md` verbatim); strictly one at a time.
- **The stage** is `dec23-stage`'s: every `xcodebuild test`, any simulator boot, launching the Debug app and walks
  need its GO; `swift build`, `swift test`, `xcodebuild build` and `build-for-testing` do not. Claim name
  `vm-296-capture`. This run touches no `Sync/`, custody, keychain or schema line and does not touch the editor
  seam.
- **The stage holder's terms for this run** (its message of 2026-12-23): this run's own simulator may be created
  at any time and is booted only under a claim; a turn is planned as boot, `intelligencetasksd` disabled inside the
  device, the five-minute settle, the run, and room for one fresh boot if the first launch executes 0 tests (a
  retry, never a verdict); the device is addressed by id and shut down before release. **A run that measures how
  long something takes says so in its REQUEST**, because it needs a quiet window the stage holder arranges with
  every session first (about ten sessions are building); a run that only counts or checks needs none. **The merge
  gate:** a change under `Shared/` compiles into both apps and would need the whole Mac run as well as the phone
  suites, so this run's counts live outside `Shared/` unless that proves impossible, and the stage holder is told
  which way it went.
- **No debugger and no tool that makes macOS ask for a password or a permission** (the wave's rule of 2026-12-24,
  after a debugger's prompt covered another session's turn on the screen): no `lldb`, no Instruments or `xctrace`
  from any session. If such a prompt appears, nobody types a password and `dec23-stage` is told at once. A trace of
  her installed app over the cable stays a request for her to allow at the sitting, never something a session
  starts.
- **Builds while the wave runs** (the stage holder, 2026-12-24): one app build at a time, as
  `taskpolicy -b xcodebuild … -jobs 4`; none while the stage holder has announced a release build; nothing is pushed
  to `main`. Before the merge request the tip is compiled once in Release for the phone only (the simulator SDK,
  unsigned, nothing booted) and the result line quoted. Never a Release build of the Mac app. Main moved to
  `6955d643c` (the 1.7 notes, no compiled code): merged in before the merge request.
- **The stage holder's terms at the takeover** (2026-12-24): no build of any kind while the phone turns are timed,
  from 07:45 until it writes "builds free"; otherwise at most three builds on the machine at once, counted first.
  The Release compile of the phone app that part three ran stands with the stage holder after the fact (it was
  started without asking) and counts for the merge only while no phone or shared code changes after it. **Any
  further Release compile is asked of the stage holder first.**
- **The stage holder's terms at the third lead's takeover (2026-12-24 15:18), which replace the build lines above
  where they differ.** Nothing of this run builds or tests, the headless core runs included, and no simulator
  boots, without a place from the stage holder; a builder starts none until the orchestrator has passed it its
  place. At most three builds at once on the machine, so a build place is asked for; Debug only, as
  `nice -n 10 xcodebuild … -jobs 4` (no longer `taskpolicy -b`, whatever an older brief in §10 says); the run's own
  check of the core tests at `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=8`, width 24 only for a gate run the
  stage holder places; no new build folder while less than 40 GB is free. Every simulator boot and every
  `xcodebuild test` is a turn: REQUEST with its minutes, READY when built, GO only from the stage holder with the
  exact claim line, RELEASE with the run's own result line. On the phone simulator: `intelligencetasksd` off, five
  minutes to settle after the boot, no timed run with the load in double figures. A quiet stretch the stage holder
  announces binds this run until it is lifted in writing.
- **The stage holder's terms at the fourth lead's takeover (2026-12-24 20:10), which replace the lines above where
  they differ.** Builds need no claim: before each start the builds on the machine are counted
  (`ps -axo command | grep -cE '^/Applications/Xcode.*/usr/bin/(xcodebuild|swift-build|swift-test)'`) and one starts
  only at two or fewer; one of this run's at a time, Debug only, `nice -n 10`, `-jobs 4`, into the worktree's own
  `DerivedData/vm-296-s`; below 40 GB free no new build folder, below 25 GB everything stops; never a Release build
  of the app but the phone's one compile before a merge, asked first; a quiet order pauses the builds and is
  confirmed. One line to the stage holder at the builds' start and end. The simulator turn is 25 minutes under the
  claim `vm-296-capture`: READY when the four products stand, with the device's id, the tip, the tests by count, the
  source of the recorded tap and what counts as a halt; the GO comes only from the stage holder with the claim
  line, and a free stage is no invitation. **No command line spells out the installed app's folder path while a walk
  may run** (a walk's guard reads any match as the real app running): one letter of it is bracketed.
- **The stage holder's terms at the fifth lead's takeover (2026-12-24 21:41), which replace the lines above where
  they differ.** Good for the four `build-for-testing` runs without asking again: Debug only, `nice -n 10`,
  `-jobs 4`, one after the other, never two of this run's at once, never a Release build of the app. At most three
  builds at once on the machine, everyone together: count before each start with
  `ps -axo command | grep -cE '^/Applications/Xcode.*/usr/bin/(xcodebuild|swift-build|swift-test)'` (a hosted test
  run counts too) and start only at two or fewer. Into `DerivedData/vm-296-s`; below 40 GB free nobody opens a new
  build folder, below 25 GB everyone stops. **A whole DerivedData folder is never cloned** (a clone carries the
  build database, and a later build in it can delete outputs in its source). **The copy of `Build/Products` alone,
  as `Products-reverted` inside this run's own folder, is allowed on four conditions:** (1) nothing ever builds
  into it; it is only run from, by `test-without-building -xctestrun` with the run file inside it; (2) that run
  file names its products by `__TESTROOT__` and holds no absolute path back into `Build/Products`, shown by one
  `grep` before its first use, so the reverted tree's run cannot pick up the mended app; (3) after the last build
  the hashes of the app's executable and of the test bundle are taken in both folders and go into the READY, and
  the app must differ between the two trees, or the red proves nothing; (4) only the old `Products-reverted` is
  removed, and only once no log or record points into it for evidence; the red runs' logs stay until the ticket
  closes. No simulator boot, no `xcodebuild test` and no screen without the stage holder's GO. A quiet stretch is
  announced by message and then binds a builder inside this run too. A REQUEST for a turn names its minutes (the
  boot and the five-minute settle included), the tests by count for both trees and what is expected of each test.
- **The stage holder's terms at the sixth lead's takeover (2026-12-24 23:35).** Those of the fifth lead's takeover
  hold for the four `build-for-testing` runs, good without asking again: Debug only, `nice -n 10`, `-jobs 4`, one at
  a time, at most three builds on the machine in all (start at two or fewer), into `DerivedData/vm-296-s`,
  `Products-reverted` under the four conditions. The red runs' logs in the evidence folder stay until the ticket
  closes. 43 GB were free: this run's folder exists, so it may build, and nobody opens a new folder below 40. **A
  quiet stretch comes at about 3:15 on 2026-12-25 for some thirty minutes,** announced twenty minutes ahead: during
  it no build of this run or of its builder runs. The second pass's turn: 20 minutes, claim `vm-296-capture`,
  `MobileCaptureBoxRiseUITests` alone, two tests on each tree, nothing timed. Its READY carries the tip and a clean
  tree, the hashes of both folders (the app's code library must differ between the trees, the UI test bundle must
  be the same in both), the `grep` on the run files, the device shut down, and a runner able to start within two
  minutes.
- **The stage holder's terms at the seventh lead's takeover (2026-12-25 00:20).** Those of the sixth lead's
  takeover hold word for word for the builds (Debug only, `nice -n 10`, `-jobs 4`, one of this run's at a time, at
  most three builds on the machine in all and a start only at two or fewer, into `DerivedData/vm-296-s`,
  `Products-reverted` under the four conditions), with one addition: **no build from 2:55 on 2026-12-25 until the
  stage holder lifts the quiet part.** 43 GB were free. **A short untimed turn** before the timed one, to see the
  control's measuring code run at all: REQUEST with its minutes once the proposal is ruled; READY by about 1:15
  gets a place at about 1:25 or 2:30, about 12 minutes with the boot; the device shut down after it. **The timed
  turn** stands inside the quiet part at about 3:15, after another run's four runs: this run's device is booted
  during the last of those on a line from the stage holder, which is a go for the boot only, and the claim comes
  after that run's release. Its REQUEST by 2:30 names the minutes without the boot, the repeats on each tree and
  their order (alternating), the load it needs, what counts as a difference and what would show the control field
  unfair, both written before the run. READY by 3:00.
- **The stage holder's later word (2026-12-25, about 00:43), for the control's two turns.** The untimed turn, 12
  minutes: at about 1:35 if READY is with it by 1:30, else at 2:30. The timed turn, 20 minutes without the boot:
  behind another run's four runs, inside the same quiet part; the stage holder sends a line to boot during the
  last of those, which is a go for the boot only, and the claim comes after that run's release with a GO, given
  only at three load readings under 3. The reader may run, niced, right after this run's release. A fresh runner,
  if one is needed, is started before 2:55 and reads in before 3:10 or after the sixteenth minute of the quiet
  part, never in its first sixteen minutes, even if it only reads. Contacts on this run's device holds only the
  simulator's sample people and no account; if a turn shows otherwise it stops and the stage holder is told.
- **The stage holder's terms at the eighth lead's takeover (2026-12-25 03:37).** Every simulator boot, every test
  run in an app and every Debug launch needs its GO with the exact claim line; a free stage is never one. No build
  and no core run starts from 3:54 until its line "go on" (about 4:20). Before 3:54, and after that line until
  about 5:45, another run's merge gate holds the machine, and beside it ONE small build of the others in all is
  allowed: a start only when
  `ps -axo command | grep -cE '^/Applications/Xcode.*/usr/bin/(xcodebuild|swift-build|swift-test)'` shows 1 or 0;
  Debug only, `nice -n 10`, `-jobs 4`, into `DerivedData/vm-296-s`, no line to the stage holder needed. 38 GB were
  free: no new build folder. A short untimed turn of this run counts 15 minutes, the boot and the five-minute
  settle inside the claim, and can come at about 5:45, after that run's whole Mac target and never beside it:
  REQUEST with its minutes, READY when the build stands (the command, the number of tests expected, the device).
  The gate, the whole phone target, is 35 minutes and stands in its queue; main is merged in before it, after the
  other run has merged (about 6:20), and the stage holder sends the commit.
- **The stage holder's word at the ninth lead's takeover (2026-12-25, about 04:12).** The terms of 03:37 hold. The
  short untimed turn is taken as READY from the message of 04:12 (`MobileCaptureBoxRiseUITests`, three tests, on the
  fix only, the app's code library `58764783b3277c27`, the UI test bundle `ee80fe2aacca6377`, this run's device, 15
  minutes with the boot) and comes at about 5:25, after another run's whole Mac target, not at 5:45. The runner is
  briefed and read in by 5:20; the GO with its claim line goes to the lead, who takes the claim. Until then nothing
  of this run in a simulator, and at most one small build when the count command shows 1 or 0. A record-only commit
  that moves the tip before the GO is told to the stage holder in one line.
- **The stage holder's word for the tenth lead (2026-12-25, 05:36), after the short turn.** (1) The other run
  (VX-1334) merges soon if its Release compile is clean; the stage holder's broadcast "main moved: <SHA>" is the word
  to merge main in. (2) Builds after that by the count (a start at two or fewer), `nice -n 10`, 4 jobs, **and none
  between about 6:50 and 7:40** (another run's quiet block; its exact start is announced an hour ahead). (3) READY
  for the gate names the tip, the device and the expected numbers: main's baseline is 1346 tests in 243 suites with
  6 known issues, 1333 executed and 13 skipped, plus this run's own by name. The gate is 35 minutes and goes in at
  the first gap between two walks after its READY. (4) The phone app's Release compile: one line to the stage
  holder before it starts.
- **The stage holder's terms at the tenth lead's takeover (2026-12-25, 05:38 to 05:46).** The terms of 05:36 hold,
  with these. (1) Main first: its line "main moved: `03f9c121b`" came at 05:39 (VX-1334: `Sync/`, `Persistence/`,
  one file under `Shared/`, the local migration `v1_41`); it is merged in (`9d17c8760`) before any build, so one
  compile serves the comment pass and the gate; a later board snapshot on main needs no second merge. (2) **The
  quiet block runs from 6:41 to about 7:30: no build is started after 6:25, whatever of this run still runs at 6:38
  is stopped by this run itself, and no subagent works on the machine during the block, reading included;** "quiet
  over" comes from the stage holder. (3) Until 6:25 builds may start: only at two or fewer by the count command,
  one of this run's at a time, Debug only, `nice -n 10`, `-jobs 4`, into `DerivedData/vm-296-s`; a walk holds the
  screen from about 5:45, so nothing of this run opens a window. (4) 43 GB were free: no new build folder, and
  everything of this run stops at 36. (5) The gate (35 minutes) runs on the final tree, after the sanity pass and
  the comment pass, with no code after it, at this run's READY, in the first gap between two walks; a READY with
  the tip final by 6:20 may go right behind the quiet block; if the comment pass is comment-only by
  `Tools/comment-only`, the READY says so. (6) This branch is the next but one to merge, with the drags run,
  whichever has its green gate first.
- **The stage holder's terms at the eleventh lead's takeover (2026-12-25, 06:58).** A subagent may read in at
  once; nothing of this run opens a window or boots a device before its GO. Headless builds by the count (a start
  at two or fewer), one at a time, `nice -n 10`, `-jobs 4`, existing folders only, none new under 40 GB free; by the
  takeover's check no build is needed. **The gate's turn 1,** at about 7:40, a claim of 35 minutes: the whole phone
  target on this run's own iPhone 17 Pro with iOS 26.2 (23C54), named `vm-296-gate-ios26`, created 06:55 and never
  booted outside the turn, deleted after the gate (its id is kept untracked in
  `App/Variorum/DerivedData/vm-296-s-evidence/simulator-udid-ios26.txt`); expected 1359 tests in 245 suites, 1346
  executed (the number for `--expect-at-least`), 13 skipped, 6 known issues. **The speed leg is allowed at its end on
  the same booted device, in a host of its own, when 6 minutes or more of the claim are left;** if not, it comes
  with turn 2; expected 13 of 13. One renewal of up to 6 minutes is approved in advance for the run's own end. Zero
  executed: one fresh boot and one retry, inside the same claim if it fits. **Turn 2:** 35 minutes on this run's
  iOS 27.0 device, 7 tests in 5 classes, in a later gap of the morning; its READY by itself, after turn 1 is read.
  A READY names the brief's path, the device and a runner read in; no GO before it.
- **The stage holder's terms at the twelfth lead's takeover (2026-12-25, 09:07 to 09:11).** The speed leg's red is
  settled in one turn of 30 minutes under the claim `vm-296-capture`, behind another run's walk: on the iOS 27.0
  device the suite from this run's products and from main's own, one boot; on the iOS 26.2 device the planned leg.
  One build was allowed for it beside the walk: main's own hosted phone products, in the main checkout, into
  `DerivedData/vm-296-main-check`, stopped under 37 GB free, the folder removed as soon as its runs are recorded.
  Expectations are written before the first run; every run is read, none is repeated until it passes. A READY
  names the exact calls and their order, and no GO comes before it; nothing of this run opens a window or boots a
  device before its GO.
- **This run's device is written `<simulator-udid>` in this record** (the public repo's placeholder vocabulary,
  `notes/plans/fixes/vx-988-oss-fix-pass.md`; §14.3, stage 2, finding 9). Its id is kept in the untracked file
  `App/Variorum/DerivedData/vm-296-s-evidence/simulator-udid.txt`, and a command reads it from there:
  `UDID=$(cat DerivedData/vm-296-s-evidence/simulator-udid.txt)`, from `App/Variorum/`. Earlier commits keep the id
  as they were written.
- **The sitting with her phone** is asked for once, by the phone editor's study (the session P-phone), with the
  requests pooled. This run's request is §5's Unit M, sent through the wave coordinator.
- **A product read** of this run's choices by a fresh reader comes before it is called complete.
- **Environment traps** for every brief: instance checks by `pgrep -fl 'Variorum.app/Contents/MacOS'` and by path;
  never quit or kill a real-store instance; `xcodebuild build-for-testing` compiles without the runner; suite-level
  `-only-testing` only, and confirm the "Test run with N tests" line; never a custom build configuration; a UI test
  runs on a dedicated simulator, never the shared suite device; the iOS 27 simulator needs its settle (disable
  `intelligencetasksd` in the device, wait five minutes; "0 executed" means one fresh boot and a retry);
  screenshots and logs in gitignored folders; never `git checkout` over uncommitted work; commit per piece and push
  after each; no commit trailer.

## 8. Open with her

| # | Since | The question | State |
|---|---|---|---|
| Q-1 | 2026-12-23 | What "going anywhere" means: which moves out of the box feel slow | ANSWERED 2026-12-24 (§12) |
| Q-2 | 2026-12-23 | Whether the lag is worst right after opening or unlocking the app, or the same every time | ANSWERED 2026-12-24 (§12) |
| Q-3 | 2026-12-23 | Riders: none offered as work (the nearby tickets sit behind her hold); hers to add | ANSWERED 2026-12-24: none (§12) |
| A-1 | 2026-12-23 | Hers to do, not a question: copy the phone's timing table (Settings, Diagnostics, Timing…, Copy; no Reset) before a new build reaches the phone | DONE 2026-12-24: she copied it before 1.7 reached the phone (§3.9) |
| Q-4 | later | Which way a fix reaches her phone (§6) | ANSWERED 2026-12-24 by the wording of the option she chose for Q-5 (§12, R-296-2): with the next phone build |
| Q-5 | 2026-12-24 | The tap: on a later tap the wait is the keyboard's own and a fix would make the rise look right, not shorter (§3.11, §3.12); a launch's first tap waits about 220 ms longer, and there the box is no slower than a plain field; that none of that extra is the box's own first use is not shown (§3.13). Make it now, in the box and the shelf, or leave it for the box's rebuild | ANSWERED 2026-12-24 at about 19:14 (§12, R-296-2), an option she chose: fix it now, in the box and the shelf under it only. The shell's band is not in it. **The question's sentence that the wait is the keyboard's own is replaced by ledger row 20:** it read two fields of this app beside each other and was never a finding about other apps |
| Q-6 | 2026-12-24 | Open: the likely cause is the keyboard sent away before the note takes it (§3.11). Her ruling is trace only. Does she want the cure brought to her as a proposal now, or left with VM-77 for wave 2 | ASKED 2026-12-24, the same way; its facts brought up to date after the second turn (§3.12: the cause shown on the simulator); UNANSWERED |
| Q-7 | 2026-12-24 | The fix's cost with a hardware keyboard (P-296-F2): with no keyboard on screen the box opens half a second after the tap, where today it opens at once, against the option she chose, which said the wait is unchanged. Keep it, or open at once by hearing one keyboard notice as a signal | ANSWERED 2026-12-24 at about 23:31 (§12, R-296-3): nothing is built for a hardware keyboard now, so the fix stays as built. Asked that day at 20:11, in plain chat and on her questions page. Told to her the same minute, as calls that are hers to reverse: P-296-F1 (the box rides and does not jump) and P-296-F3 (the two timings are not numbers she ruled; a keyboard slower than half a second looks as it does today) |
| Q-8 | 2026-12-24 | What is still on screen after the fix is the shell's: a band in the bar's colour stands across the page for about a quarter of a second before the bar reaches it, and the box passes behind it for about 0.08 s, the hint wholly hidden in one picture (§10.10, "The turn's readings"). Leave it, have the bar's part traced and brought to her before any line of it is written, or make the box jump | ASKED 2026-12-24 at 21:33, in plain chat and on her questions page, with the clip's and the contact sheets' paths; UNANSWERED. It holds nothing: the fix goes on as built |
| Q-9 | 2026-12-25 | Whether VM-79 closes on what the fix does: its title says the three pages are no longer laid out again, and the fix does not do that; what is built is the look of the rise, as she chose | ASKED 2026-12-25 on her questions page; UNANSWERED. It holds nothing before the merge; unanswered, VM-79 stays open with what was found |
| Q-10 | 2026-12-25 | The merge: go over the gate's one red (VM-299: on iOS 27.0 the phone app reads a very long note twice from a Library row, on main without this fix too), or have VM-299 traced first | WITH HER since 2026-12-25, first in her handoff. **THE MERGE WAITS ON IT, and on nothing else** |

## 9. LIVE STATUS

| Piece | State |
|---|---|
| Preflight (the wave's accepted lineup, CLAUDE.md and its canon, the master plan and in-flight table, the board snapshot, QUESTIONS #280 and its addenda, SurfaceContracts "The app", the resiliency protocol, umbrella 5's plan, audit F whole, the VM-64 record's first section, the tickets and their comments, the capture box's and the shelf's code) | DONE. `notes/QUESTIONS.md` was searched for this run's surfaces and read at #280, not read whole (it is over a megabyte). |
| Run ticket VM-296 minted; VM-79 and VM-77 seated as its sub-issues, In Progress | DONE |
| Worktree, branch pushed, in-flight row on main (`33eb0eb17`) | DONE |
| This record | DONE at kickoff; kept current |
| Announced to `dec23-stage` (received; no overlap seen); the kickoff line and the sitting request sent to the wave coordinator for P-phone | DONE 2026-12-23 |
| Her kickoff answers (§8) | DONE 2026-12-24 (§12) |
| Her phone's timing table, copied before any new build (A-1) | DONE 2026-12-24 (§3.9): it is this run's "before" on the build she carries |
| Unit M (her phone, the pooled sitting) | NOT STARTED: waits on the sitting |
| Unit S (the simulator harness and the "before" counts) | BOTH TURNS RUN AND RECORDED 2026-12-24 (§10.2 "The first readings" and "The second readings"; every printed line in `notes/plans/fixes/vm-296-first-readings.txt` and `vm-296-second-readings.txt`; the architect's readings §3.11 and §3.12). The second turn ran 07:51 to 08:12, three runs green, released early; no window was declared spoiled. What stands: the box's counts and times; the box against the plain field; an Open with the keyboard up against one with it put away; both recorded clips' frame tables. Not standing or not done: the hosted counts (the stand-in is mended when it becomes a fix's pin, §10.5); a tap right after a re-lock; a Release build; her phone |
| The ladder, stage 1 (the measuring code and its records) | CLOSED 2026-12-24 after two rounds (§14). Round 1: no blocker, one major, five minor, four nits. Round 2, a fresh reviewer on the tree with the fixes and the third turn: no blocker, no major, four minor, three nits, so no further round is earned. Every finding has its disposition; the findings are kept whole in `notes/plans/fixes/vm-296-review-round-1.md` and `-round-2.md`. Open from it: ledger row 14 (two nits in the test code) |
| Unit S, part four (the review's fixes in the measuring code, and the launch's first keyboard read for a plain field) | DONE 2026-12-24: written and built (`9ef3f4c30`; both test schemes `** TEST BUILD SUCCEEDED **`; the app's own code comment-only against `804a3673c`), the third turn run 10:45 to 10:57, green, released early, and recorded (`412a20ee7`; §10.2 "The third readings", every printed line in `notes/plans/fixes/vm-296-third-readings.txt`; the architect's reading §3.13) |
| Unit F (the fix) | BUILT 2026-12-24 (`8451651a9`); its stage turn has run since, and the table's last Unit F row has what is tested and walked. As this row stood at the build: not yet tested or walked. On her answer (§12, R-296-2): the box and the shelf under it only. The design proposed (§10.10, `be3f04fc7`), ruled (§10.9's rulings, `a9c949e9b`) and built by a fresh builder (`bf9438f34` the fix; `03a737a2e` the pin and ledger row 14; `592c9b905` the closeout): the box stays one line until the room under it has stood still, then opens once; nothing in the shell's files, `Features/Write/`, `Shared/` or `Sources/`; no existing pin touched; both phone test schemes `** TEST BUILD SUCCEEDED **` (the builder's lines, 19:59 to 20:00; the orchestrator checked the commits, the edge and the fix's diff against the rulings, and ran nothing). Owed at the build, and done since but for the whole tap suite, the ladder and the gate: the simulator turn (the pin and the hosted shelf suite red on the reverted tree and green on the fix, the tap suite, one recorded tap; §10.10, "The stage turn, in order"), the orchestrator's own look at the recorded tap. The phone's Release compile on file no longer stands, since app code moved: one is owed before a merge, asked of the stage holder first |
| The orchestrator's seat | A SUCCESSOR TAB TOOK OVER 2026-12-24 06:45, before the second simulator turn (her word of 2026-12-24 allows successor tabs for a lead at its context limit). The state table of `vm-296-orchestrator-handoff.md` was checked against git: the worktree clean and level with origin at `48e3bd62e`; no Swift moved since the 05:18 build; no claim open; the device shut down. Messages go to `L-capture-2`; the queue place and the claim name `vm-296-capture` are unchanged. The second turn was run by a fresh builder briefed from §10.7. The successor's own preflight, finished after the turn: the resiliency protocol whole; the master plan's in-flight table and latest closeout (no overlap with this run's surfaces); the board snapshot's head and this run's rows, and the run's sub-issue listing read from the board itself (VM-77 and VM-79); `notes/QUESTIONS.md` at #280 and its addenda; SurfaceContracts "The app", the phone's bullets. Owed before any fix is briefed, and read by the orchestrator itself: umbrella 5's plan, audit F §1 and §10, the first section of the VM-64 record, and the box's and the shelf's code. **2026-12-24 14:55: resumed after a stop of every session on the machine (about 12:10 to 14:50).** Nothing of this run's was running at the stop and nothing was lost: the worktree clean and level with origin at `0f0c591ca`, no claim, no build, the device shut down, her three questions still unanswered. This seat is at its context guideline (about 515 thousand tokens by its own log) at a clean seam, the first stage closed, so a successor is asked of the wave coordinator; `vm-296-orchestrator-handoff.md` names what it reads. **2026-12-24 15:08: a third lead took over,** at the same clean seam, having checked for itself: the worktree clean and level with origin at `24158aed3`, no build or test of this run running, the device shut down, no claim open; the second lead's seat was closed at 15:17. It read in by the sections the handoff names, FOR A LATER READER first (her ruling of 2026-12-24), about 233 thousand tokens by its own log, and left the contract files and the code for the piece her answers call for. Her three questions are unanswered and nothing is briefed or built. The stage holder's terms as sent at this takeover are §7's last bullet |
| Unit T (the road out of the box, traced: Open, and leaving another way) | TRACED by reading 2026-12-24 (§3.10; `notes/plans/fixes/vm-296-open-trace.md`, `19cf2f968`), and the cause of the even wait SHOWN ON THE SIMULATOR the same day (§3.12): the note's call for the caret while the box's keyboard leaves. The diagnosis is written onto VM-77 (its comment of 2026-12-24), which stays open. Owed: her phone's own reading of an Open with the keyboard already away (Unit M) |
| The orchestrator's seat, the fourth lead | TOOK OVER 2026-12-24 20:09, at the seam "Unit F built", having checked for itself: the worktree clean and level with origin at `b263678fa`, no build or test of this run running, the device shut down, no claim open; the third lead's seat was closed at 20:09. It read in by the sections the handoff names (about 300 thousand tokens by its own log). The stage holder's terms as sent at this takeover are §7's last bullet. The three PROVISIONAL calls were told to her at 20:11 and P-296-F2 is asked of her (§8, Q-7). The simulator turn's runner is briefed in §10.11; the build's two sections, which had been written into the middle of §10.9's brief, are moved unchanged to the end of §10.10 |
| Unit F, after its stage turn | RUN 2026-12-24, 21:12:39 to 21:26:12, by a fresh runner (§10.11), five runs, none repeated; recorded in §10.10's "The turn's readings" (`069e493df`) and ruled on under them. TESTED: the pin red on today's tree and green on the fix; the settled height 248 on both; the three existing suites green on the fix, 66 of 66. WALKED: the recorded tap, by the runner's frame table and the orchestrator's own look at the contact sheets. NOT GREEN AS A WHOLE: two of the unit's own new tests are red on both trees (the words test, the text-size test); their mend is briefed in §10.12, test code only, with a short stage turn after it. NOT RUN: the whole tap suite, which rides the gate's turn. Owed after the mend: the ladder for stage 2, the final comment pass, main merged in, the phone's gate, the phone's Release compile, the close |
| The orchestrator's seat, the fifth lead | TOOK OVER 2026-12-24 21:41, at the seam "the stage turn run and read", having checked for itself: the worktree clean and level with origin at `00cb76322`, no build or test of this run running (none on the machine), the device shut down, no stage claim of this run open; the fourth lead's seat was closed at 21:41. It read in by the sections the handoff names, FOR A LATER READER first (about 247 thousand tokens by its own log at the takeover, about 316 thousand after the app's own preflight). The stage holder's terms as sent at this takeover are §7's bullet of that name. Her four questions are unanswered (§8: Q-6, Q-7, Q-8, and ledger row 13). Next: the mend of the two tests (§10.12), a fresh implementer, its proposal first |
| The mend of Unit F's two tests | PROPOSED (`cd70ece13`), RULED (§10.12's closing block, `60f39c470`), WRITTEN in test code only and BUILT on both trees (`3c616b219`), RUN 2026-12-24, 22:56:06 to 23:10, by a fresh runner (§10.14): eleven tests on each tree, each as predicted (§10.13, "The mend's readings" and the rulings under them). TESTED: the pin red on today's tree and green on the fix again; both mended tests green on both trees. READ: the caret before her words was the test's own tap, not the app's (ledger row 17 closed, no ticket). Nothing here is walked. Owed, in order: the second small pass in test code (the words test taps by a finger's coordinate on a word; the reading's class off the branch); `notes/MobileSoul.md`'s principle sections; the ladder for stage 2; the final comment pass; main merged in; the phone's gate with the whole tap suite; the phone's Release compile; her answers to Q-7 and ledger row 13 before any ready line; the close |
| The orchestrator's seat, the sixth lead | TOOK OVER 2026-12-24 23:32, at the seam "the mend's turn run and read", having checked for itself: the worktree clean and level with origin at `fdb7b9d55`, no build or test of this run running (none on the machine), the device shut down, no stage claim of this run open; the fifth lead's seat was closed at 23:32. It read in by the sections the handoff names, FOR A LATER READER first, and the app's own preflight (about 332 thousand tokens by its own log at the takeover). Her answers to Q-7 and ledger row 13 came the same minute (§12, R-296-3 and R-296-4), so neither holds a ready-to-merge line. Q-6 and Q-8 are unanswered and hold nothing. The second small pass: briefed (§10.15), proposed, ruled, written and built (`8338601eb`), its turn RUN 2026-12-25, 00:02:37 to 00:13:16, and READ (§10.16, "The second pass's readings" and the rulings under them): two tests on each tree, each as predicted. TESTED; nothing walked. Her report of 2026-12-24 on the keyboard's lag is ledger row 20. This seat stood past its context guideline and hands over here. Owed, in order: the control of row 20 before the ladder closes; the ladder for stage 2; the final comment pass; main merged in; the phone's gate with the tap, Open and launch suites; the phone's Release compile; the close |
| The orchestrator's seat, the seventh lead | TOOK OVER 2026-12-25 00:18, at the seam "the second pass's turn run and read", having checked for itself: the worktree clean and level with origin at `7edd1d7f7`, no build or test of this run running (none on the machine), the device shut down, no stage claim of this run open; the sixth lead's seat was closed at 00:18. It read in by the sections the handoff names, FOR A LATER READER first, and the app's own preflight with the master plan and the board in part (her ruling of 2026-12-24), about 235 thousand tokens by its own log. The two contract sections are read before the ladder, the first piece that touches those surfaces. The stage holder's terms as sent at this takeover are §7's bullet of that name. The phone study confirmed the same hour that the sitting's list holds the field in another app, on video. Q-6 and Q-8 are unanswered and hold nothing. Next: the control of ledger row 20, briefed in §10.18, a fresh implementer, its proposal first |
| The control of ledger row 20 | AS THIS ROW STOOD AT THE BUILD; both turns have run since, and the row "The control of ledger row 20, run" below has the current state. BRIEFED (§10.18), PROPOSED (§10.19, `d13939cd5`), RULED (§10.18's closing block, thirteen rulings), WRITTEN (`e781300f1`) and BUILT on both trees 2026-12-25 (`756bbb4a9`; the UI test scheme, 00:45:58 to 00:46:46, two times `** TEST BUILD SUCCEEDED **`). The orchestrator checked the tip, the clean tree and the hashes itself: the app's code library `58764783b3277c27` on the fix and `f0469acfd85e4169` on today's tree, the UI test bundle `537d7fbe1e05c90b` in both. Built; not tested, not walked; no test has run and nothing was booted. A field outside the app (Contacts' search), the box, the Library's search and a bare field of our own, read from the simulator's own log and laid against the probe in the turn. Owed, in order: the untimed turn (READY sent 00:50); round 1 of the ladder for stage 2, reading in the gap between the two turns (§14.3); the timed turn inside the stage holder's quiet part; its readings ruled on and told to her |
| The control of ledger row 20, run | The untimed turn RUN 2026-12-25 (01:01:19 to 01:11:46; nothing in it is a measurement); the timed turn RUN the same night, the claim from 02:57:46, released 03:26:46, four runs, none repeated (§10.19, "The control's readings"; `0792b119a`). MEASURED, by the reader's own lines: within one picture on both trees at both moments; the method held against the probe on 72 taps; 0 of 112 taps spoiled. Ruled on under the readings. Told to her on her questions page the same hour. Not tested as a pass and not walked: it is a measurement. **The ladder for stage 2:** round 1 ended at 01:30 on `b47e36a98` (§14.3), no blocker and no major by its own count; its findings are on the branch and NOT RULED ON. Owed, in order: the rulings on round 1 and any fix round; the final comment pass; main merged in; the phone's gate; the phone's Release compile; the close |
| The orchestrator's seat, the eighth lead | TOOK OVER 2026-12-25 03:34, at the seam "the control read, recorded and told to her; round 1's findings on file, not yet ruled on", having checked for itself: the worktree clean and level with origin at `a0de8857d`; no slot of the handoff's first block open; the control's readings and their rulings in §10.19, and told on her page in plain words; round 1's findings on file with the round's base written; no build, test, agent or simulator of this run alive and no stage claim of this run open; the seventh lead's seat was closed at 03:34. The run ticket's sub-issues, listed from the board itself the same minute: VM-77 and VM-79, both In Progress. It read in by the sections the handoff names, FOR A LATER READER first, with the two contract sections in full, the review prompt, the flakes list and the phone's principle sections (about 302 thousand tokens by its own log after the read-in, about 368 thousand at the takeover). The stage holder's terms as sent at this takeover are §7's bullet of that name. **Round 1's ten findings are ruled on (§14.3).** Next: one fix round, briefed in §10.21 |
| The orchestrator's seat, the ninth lead | TOOK OVER 2026-12-25 04:14, at the seam "round 1 ruled on; the fix round built; its test's turn placed", having checked for itself: the worktree clean and level with origin at `3c09d266b`; no open slot in the handoff's first block; the fix round's three pieces each with its result there and in §10.22, its builder closed; no build, test, agent or simulator of this run alive, the device shut down, no stage claim of this run open; the eighth lead's seat was closed at 04:14. It read in by the sections the handoff names, FOR A LATER READER first, with the two contract sections in full and the app's own preflight, the master plan and the board in part (about 299 thousand tokens by its own log after the read-in, about 335 thousand at the takeover). The stage holder's word at this takeover is §7's bullet of that name. The fix round (§10.21, §10.22): the third test of the rise class WRITTEN and BUILT, not run; the log reader MENDED and RUN AGAIN on the kept logs; the control's code still on the branch. **The comparison with Contacts is ruled on (§10.21's closing rulings, 14 to 19).** Next: the short turn for that test, at about 5:25, its runner briefed in §10.23 |
| The short turn (finding 1's test) | RUN 2026-12-25, the claim from 05:22:31, released 05:32:23, by a fresh runner (§10.23): one run on the fix, none repeated (§10.22, "The short turn's readings"; `e5dca04c5`). TESTED: the rise class's three tests green, "Executed 3 tests, with 0 failures (0 unexpected) in 195.261 (195.285) seconds". READ (§10.21's closing rulings, 20 to 23): on the first keyboard after a note's the system gave the page the keyboard's whole room at once, and the box opened once; ledger row 21 closed as read. Nothing walked. **The ninth lead hands over at this seam** (it stood near its context's line); the handoff's first block is the tenth lead's. Owed, in order: the final comment pass with the control's code off the branch (row 24); the sanity pass and the lead's own line-by-line check; main merged in; the phone's gate; the phone's Release compile; the close |
| The orchestrator's seat, the tenth lead | TOOK OVER 2026-12-25 05:36, at the seam "the short turn read and recorded", having checked for itself: the worktree clean and level with origin at `a91ddfea0`; no open slot in the handoff's first block, the short turn's slots filled with the run's own line, each test and what it closes; no simulator booted and this run's device shut down; no process of this run alive; no stage claim of this run open (the stage was another run's); the ninth lead's seat was closed at 05:36:44. It read in by the sections the handoff names, FOR A LATER READER first, with the two contract sections in full and the master plan and the board in part (about 277 thousand tokens by its own log after the read-in, about 292 thousand at the takeover). **Main is merged in** (`9d17c8760`, main at `03f9c121b`, at 05:40, no builder live, no conflict; nothing under the phone's folders came with it, and one shared file, `Shared/SyncSession.swift`): every product built before it is stale and none of them runs on this run's device again. The order it chose: the final comment pass with the control's code off the branch first (§10.24), then ONE fresh implementer's sanity pass over every commit after `b47e36a98` that no round read, those commits among it, and its own line-by-line check; then the gate, the Release compile, the close. The stage holder's terms: §7's bullet for this takeover |
| The comparison's code off, the final comment pass, the sanity pass | DONE 2026-12-25, 05:44 to 06:14. The control's code is off (`9560634e4`). The comment pass is in (`07a56b365`, `5bc13c95a`, `ff0475b7d`; §10.24, §10.25), with `db9d4a107`, `c2a2fbb0f` and `f7224be80` from the rulings at §10.24's end. The sanity pass read every commit no round had read (§10.26, §10.27): no blocker, no major, one minor, eight nits, each with its disposition (§14.4); `29e37270f` and `5ebc7728b` correct seven comments. **The ladder for stage 2 is closed.** BUILT, not tested: both phone test schemes on `f7224be80` (the hashes in §10.25); nothing but comments changed under `App/` since. **The tenth lead hands over at this seam** (it stood past its context's line); the handoff's first block is the eleventh lead's. Owed, in order: the gate in two turns and the speed leg; the phone's Release compile; the close; the ready line |
| The orchestrator's seat, the eleventh lead | TOOK OVER 2026-12-25 06:53, at the seam "the ladder closed", having checked for itself: the worktree clean and level with origin at `1765c8070`; no open slot in the handoff's first block; every finding of the sanity pass with its disposition (§14.4); `Tools/comment-only --base f7224be80 -- App/Variorum`: "comment-only: YES — 5 changed Swift file(s), each identical with comments stripped", and the three products' hashes as §10.25 has them, so the products built on `f7224be80` are the final code's; main since `03f9c121b` moved by the board snapshot alone; no build, test, agent or simulator of this run alive and no stage claim of this run open; the tenth lead's seat was closed at 06:53. It read in by the sections the handoff names, FOR A LATER READER first, with the master plan and the board in part (about 223 thousand tokens by its own log); the two contract sections are read before the close, the first piece that rules on a surface. Its own enumeration against main: this run adds 13 hosted tests in 2 suites and removes none, so 1359 tests in 245 suites, 1346 executed, 13 skipped. The stage holder's terms as sent at this takeover are §7's bullet of that name. Next: the gate's first turn, its runner briefed in §10.28 |
| The gate, turn 1 (the whole phone target) | RUN 2026-12-25, the claim from 07:30:51, released 07:56:16, by a fresh runner (§10.28): one run on this run's own iOS 26.2 device (`b1938e74f`, "Turn 1's readings"). TESTED: passed by the run's own line, "Test run with 1359 tests in 245 suites passed after 958.197 seconds with 6 known issues."; 1346 passed, none failed, 13 skipped, by the log's lines. **The tool's verdict as run was "ZERO EXECUTED (2)" at 1344, a count of names after a hang lost the result bundle, and is not called green** (§10.28, "The architect's reading of turn 1"). NOT RUN: the speed leg, which rides turn 2. Owed, in order: turn 2 (§10.29), placed at about 9:10; the Release compile; the close |
| The gate, turn 2 (the UI classes, the speed leg), and the Release compile | RUN 2026-12-25, the claim from 08:31:14, released by 09:03:41, by a fresh runner (§10.29; `0b1d96096`, "Turn 2's readings"): five runs on this run's iOS 27.0 device, nothing building beside them. TESTED: the seven UI tests green, each run "VERDICT: GREEN (0)". **THE SPEED LEG IS RED:** "Test run with 13 tests in 1 suite failed after 135.534 seconds with 1 issue.", one test, a Library row's open reading the 100k note twice in four of five opens (§10.29, "The architect's reading of turn 2"; ledger row 27). **The gate is not green and no ready line is sent.** BUILT: the phone's Release compile, "** BUILD SUCCEEDED **" on `9af7a9692` (the same reading, item 8). **The eleventh lead hands over at this seam,** "the gate's lines recorded" (it stood at its context's line); the handoff's first block is the twelfth lead's. Owed, in order: the speed leg's red traced (two short runs, put to the stage holder); then the close; the ready line |
| The orchestrator's seat, the twelfth lead | TOOK OVER 2026-12-25 09:10, at the seam "the gate's lines recorded", having checked for itself: the worktree clean and level with origin at `7f8bbcfbb`; no open slot in the handoff's first block; the gate's three legs recorded, each with its run's own line; the phone's Release compile done; no build, test or simulator of this run alive and no stage claim of this run open. **The gate is not green** (the speed leg, §10.29). Read in by the sections the handoff names, the two contract sections in full (about 372 thousand tokens by its own log at the takeover) |
| The settling turn (the speed leg's red) | RUN 2026-12-25, the claim from 09:22:48, released 09:40:53, by a fresh runner (§10.30; `6ba91b4a9`), three runs, each once. TESTED: the speed leg green on iOS 26.2 on this run's products, "Test run with 13 tests in 1 suite passed after 129.305 seconds."; red on iOS 27.0 on this run's products and on main's own at `909921d0f` alike, by the same one test with the same reads. Read as outcome (a) of the ruling written before the runs (§10.30, "The architect's reading of the settling turn"): the gate as planned stands by its own lines (**WITHDRAWN 2026-12-25, the same morning: by the gate rule the gate is RED, and the merge waits for her go; §10.30's last paragraph**), and the iOS 27.0 double read is main's own, ticketed as VM-299 and named wherever the gate is. Owed, in order: the close (its records drafted with slots in `notes/plans/fixes/vm-296-closeout-drafts.md`), the pull request, and a ready line that says the merge waits for her own word on the gate's one red (the reading's item 4, as corrected); no merge GO comes before her words |
| The orchestrator's seat, the thirteenth lead | TOOK OVER 2026-12-25 10:06, at the seam "the settling turn read and ruled; the close's records drafted with slots", having checked for itself: the worktree clean and level with origin at `26ce14975`; no open slot in the handoff's first block; the drafts file on the branch; the five evidence folders in the main checkout; no build, test or simulator of this run alive and no stage claim of this run open. Read in by the sections the handoff names, the two contract sections in full (about 332 thousand tokens by its own log at the takeover) |
| The close, short of the merge | DONE 2026-12-25 (10:16), records only, nothing built or run: the tickets owed FILED and triaged (§11, row 28); the pull request OPENED, #95; this record's banner and first section, §8, §10.30's last paragraph, §11 and §12 brought level; her handoff (`notes/handoffs/vm-296-handoff.md`); the contract line in `notes/SurfaceContracts.md`, The app, "The phone's bottom bar", **one clause other than drafted: the drafted "never at a height it will not keep" is not true of a keyboard slower than the half-second backstop (P-296-F3), so the line says the fallback instead**. NOT PLACED, by rule: the shared ledgers' entries (the living record, QUESTIONS, the master plan, the finals ledger), which stay drafted in `notes/plans/fixes/vm-296-closeout-drafts.md` until the merge moment. `Tools/canon-size`: "133204  total (harness limit 150000, headroom 16796)". **READY BUT FOR HER GO:** the gate is red by the gate rule and the merge waits for her own word. Owed, in order: the ready line; the product read by a fresh reader and at most one notes-only commit of corrections; then nothing until her go |
| The product read, and its corrections | READ 2026-12-25 by a fresh reader on `114853050`: "holds in part"; it found nothing that calls the gate green or lets the merge go without her, and checked the four speed logs itself. Eight objections, each with its owner and retest; three were about what she is asked and are the wave's coordinator's. CORRECTED (10:24) in one notes-only commit, for the reader to check again: her handoff's first paragraph says what the fix is and is not (one motion; no wait made shorter, 0.565 s to the keyboard standing with it and without it on a simulator; her report of 2026-12-24 not answered) and gives her the same three choices she is asked elsewhere; this table's settling-turn row marks its reading withdrawn; "the measuring showed that work costs no wait" is taken back wherever it stood, since the field the box was compared with sets off the same page work (what was measured: the box no slower than that field, on a simulator with a small library); the sitting step says a screen recording cannot show the wait from her touch; the two changes she did not ask for are told to her (the box folds without its jump when left; one step under Reduce Motion); the contract line says the half second exactly (it runs only while the room has not changed) |

## 10. Briefs

*(Each implementer is briefed only from this file's named sections. Written before the spawn.)*

### 10.1 Unit S — the tap reproduced and counted (measuring code only)

**You are the implementer of Unit S of the run VM-296.** One session, one unit. Work only in
`~/dev/variorum-vm-296` on the branch `vm-296-capture-box-lags`.

**Read first, yourself, in this order:** `CLAUDE.md`; this file's §1 to §7 and this brief;
`notes/SessionResiliencyProtocol.md` (the checkpoint protocol binds you from the first commit);
`notes/SurfaceContracts.md`, "The app" (the bullets on the phone's bottom bar, its sizes, and the phone's timing
readout); `notes/plans/vm-44/audit/F-performance-trace.md` §1 and §10; the first section (FOR A LATER READER) of
`notes/plans/fixes/vm-64-timing-and-lags.md`; then the code: `App/Variorum/VariorumMobile/Features/Shell/`
`MobileQuickNote.swift` (the face, `MobileQuickNoteBox`, and `setFocused`), `MobileShelfView.swift`,
`MobileShelfLayout.swift`, `MobileShellView.swift` (the body and the band), `MobileKeyboardFloor.swift`,
`Features/Perf/MobileTiming.swift`, `Shared/AppTiming.swift` (read only), and the headers of
`VariorumMobileTests/MobileHerPathsPerfTests.swift` and `VariorumMobileUITests/MobileKeyboardRevealUITests.swift`
(how a test mounts the real shell; how a UI test gets a real software keyboard).

**The goal.** Nobody has measured what one tap into the phone's capture box sets off. §3.4 lists it as traced by
reading: the shelf's split run twice, the box re-made while it takes the keyboard, all three pages laid out again,
and the shell's body run again for each of the keyboard floor's two state writes. Build the instrument that counts
and times this on today's tree, and take the "before" readings. **You change no behaviour and you fix nothing.**
What you find decides whether a fix exists in today's layout; the fix is a later unit.

**What to build.**
1. **Counts of what a tap sets off**, readable by a test: how many times, between the box taking focus and the
   layout coming to rest with the keyboard up, the shell's body runs, each root page's body runs (Starred, the
   Bookcase's `MobileShelfView`, the Library), the shelf's split is computed, and the box's body runs. Debug builds
   only, a no-op in Release. Their home is `App/Variorum/VariorumMobile/Features/Perf/`. One line at each counted
   site and nothing else there.
2. **A hosted test** (`VariorumMobileTests`) that mounts the real shell, gives the box focus through the road the
   face uses, stands a keyboard in (the shell's `heldKeyboard` seam is one half; the layout's own shrink under a
   keyboard is the other, and how to stand it in is yours to propose), and RECORDS the counts per tap as greppable
   lines. It asserts only that the probe is alive (every count gathered its runs). The fix's unit will turn a
   recorded count into an assertion that is red on today's tree; you do not assert a count now.
3. **A UI test** (`VariorumMobileUITests`, the `TK2SpikeUITests` scheme's road, as `MobileKeyboardRevealUITests`
   does it) on a real software keyboard that taps the capture box with the app settled, several times, and the
   Library's search field as the control, and reports for each: the counts of item 1 as the real sequence produces
   them, and the time from the tap to the focus and from the focus to the keyboard's arrival. How the test reads
   the app's counts and spans from outside the app is yours to propose (the app's signposts, a Debug readout the
   test reads as text, the simulator's log). The UI test writes nothing but what a tap and an emptied field write.
4. **One frame-by-frame look at a tap** on the simulator: a screen recording across one tap, its frames kept in a
   gitignored folder, and a short table in your closeout of what the box, the books and the bar do in each stretch
   (for example: whether the box first grows against the whole screen and then shrinks when the keyboard arrives).
   Say what you see; do not explain it away.

**The fork reserved for the architect.** Before you build items 2 and 3, write your proposal for how the keyboard is
stood in (item 2) and how the UI test reads the app (item 3) into your closeout section, commit it, and go on with
the choice you can best defend; mark it PROVISIONAL. If either choice would need a line under `Shared/`, under
`Features/Write/`, or any change to what the app does in Release, stop and report before writing it.

**The edge. Not one line** under `App/Variorum/VariorumMobile/Features/Write/` or `App/Variorum/Shared/EditorBrain/`.
Nothing under `Shared/` (a change there puts the whole Mac run on this run's merge gate). No behaviour change
anywhere: every counted site gains one Debug-only line. No `Sync/`, custody, keychain or schema line.

**The stage. You do not hold it.** `xcodebuild build` and `build-for-testing` are free. **Every `xcodebuild test`
or `test-without-building`, every simulator boot and every launch of the app waits for a GO that the orchestrator
relays to you.** You may create this run's own simulator now and must not boot it: an iPhone 17 Pro on the newest
installed iOS runtime, named `vm-296-capture`; record its id. Never use the shared suite device and never
`p-phone-baseline`.

**This session ends at "built".** Your part one is done when: the counts, the hosted test and the UI test are
written; `xcodebuild build-for-testing` is green for the schemes that carry them (from `App/Variorum/`, your own
`-derivedDataPath DerivedData/vm-296-<tag>`, the configuration named exactly Debug); the device exists and is not
booted; and your closeout section in this file gives the exact commands for the run, in order, with the settle
steps. Then stop and report. The orchestrator gets the stage turn and resumes you to run, read and record.

**The checkpoint rules, restated.** Commit per coherent piece and push after every commit (`git push`; the pre-push
guard runs and is never bypassed). No commit trailer. Open your closeout section under §10.2 with a LIVE STATUS
table at your first commit and flip it in the same commit as each piece; every unverified claim is marked PENDING.
Wait in the foreground only: never end your turn waiting on a background build. Never `git add -A`; add by path.
Never `git checkout` over uncommitted work. You may run at most one Sonnet subagent, read-only, for external facts
only (an Apple API's documented behaviour); never for repo reading.

**Comments in code** follow CLAUDE.md's rule: what is true now and why, one pointer at most
(`notes/plans/fixes/vm-296-capture-box-lags.md`); no dates, no quotes of her, no round or batch ids.

**Report back with:** what you built (one pointer per piece), your two proposals and what you chose, the build
result line quoted, the device id, the run commands, and anything you saw in the code that §3.4 has wrong.

### 10.3 Unit S, part two — the run (a fresh session; briefed from §10.1 and §10.2)

**You are the implementer of part two of Unit S.** Part one built the instrument and ran nothing; its author's
closeout is §10.2. You run it under the stage claim the orchestrator hands you, make it tell the truth, and record
what it reads. Work only in `~/dev/variorum-vm-296` on `vm-296-capture-box-lags`.

**Read first, yourself:** `CLAUDE.md`; this file's §1 to §7; §10.1 and §10.2 whole; the three files part one wrote
(`Features/Perf/MobileTapProbe.swift`, `VariorumMobileTests/MobileCaptureBoxTapTests.swift`,
`VariorumMobileUITests/MobileCaptureBoxTapUITests.swift`) and the seven counted sites; `Tools/hosted-run --help`.

**Before the claim (no stage needed): the Open arm.** Read `notes/plans/fixes/vm-296-open-trace.md` §3, §6 and §7
first. Its ranked candidates turn on things this instrument can see without her phone: how many times an Open
rebuilds the shell's pages and the note's screen and when those rebuilds fall, when the box's keyboard is told to
leave and has left, when the page's words are drawn, and when the note's keyboard is announced and up. Add that,
measuring code only, under the same edge as §10.1:
- the moments the probe lacks (the keyboard's will-hide and did-hide; the note's words on screen, read from the
  app's own recorder as the probe already reads the tap's span, never by a line under `Features/Write/`); a counted
  site where the shell turns a route into the note's screen, if `shellPages` does not already say it
  (`MobileShellView`, the shell's own file);
- one UI test class of its own that types a sentence into the box, waits two seconds, presses the open door with
  the keyboard up, waits for the note's keyboard, and reads the record; and, if the app offers a way that needs no
  new app code, the same with the keyboard put away first (the trace's group F), each printed as greppable lines;
- one recorded Open for the frame table: when the keyboard starts down, when the page starts to slide, whether the
  page comes in with her words or empty, when the keyboard starts up.
It writes one note per Open into the simulator's throwaway library and nothing else. Build with
`taskpolicy -b xcodebuild build-for-testing … -jobs 4`, one build at a time, and commit per piece. **Then stop and
report "built":** you do not hold the stage yet, and the orchestrator resumes you with the claim line.

**The order under the claim:** the tap comes first and whole (steps 1 to 4 of §10.2's run); the Open arm runs after
it, and is dropped for this turn, not hurried, if the time is short.

**The claim.** The orchestrator gives you the stage holder's exact claim line and the time it allows. Take the claim
with that line before the first boot, and release it at the end however the run ends, the device shut down first.
If the time runs short, stop at a whole step, shut the device down, release, and report; never run past the claim.

**The run** is §10.2's "The run, in order", steps 1 to 6. A launch that executes 0 tests is one fresh boot, its
settle and one retry: a retry, never a verdict.

**Before any number is believed,** settle §10.2's five checks and say for each what you saw. Where the instrument is
wrong, fix the instrument (measuring code only; the edge of §10.1 binds you unchanged) with a commit per fix, and
run again while the claim lasts. A rebuild is `taskpolicy -b xcodebuild build-for-testing … -jobs 4`, one at a time.

**Record in §10.2,** under a new heading "The first readings": the machine's load beside every time (`uptime` before
and after step 3); per tap site the counts as median and range over the taps, the box beside the control; the spans
(finger to caret, caret to the keyboard announced, announced to up), the box beside the control, the launch's first
tap apart; the hosted counts beside the UI counts; the frame table of the one recorded tap, saying what the box, the
books and the bar do in each stretch; and the lines themselves, verbatim, in a fenced block. Simulator times are
never written as her phone's.

**A fresh library shows its twelve words once, at the first launch.** It is a throwaway library, but that screen
stays out of the recorded clip and out of anything committed: the recording starts only after it is past (step 4
after step 3), and no screenshot or attachment of it is kept. Screens and clips live only in the gitignored
`notes/plans/vm-296-screens/`.

**The quiet minutes.** The stage holder holds the other sessions' builds for this turn. Tell the orchestrator when
the five-minute settle begins and again just before step 3 starts, in one line each, and go on without waiting for
an answer.

**Not yours:** a fix, an opinion on what to fix, or any change to what the app does.

**No debugger and nothing that makes macOS ask for a password or a permission** (no `lldb`, no Instruments, no
`xctrace`). If such a prompt appears, type nothing and report at once.

**The checkpoint rules of §10.1 bind you:** commit per piece and push after each, add by path, no trailer, foreground
waits only (poll a log with a loop; never end your turn on a background run), flip §10.2's LIVE STATUS in the same
commit as each piece.

**Report back with:** the claim released (the stage's result line, quoting the run's own), the five checks, the
readings as recorded, every fix to the instrument with its commit, and what you could not settle.

### 10.4 Unit T — the road out of the box, traced (reading only; its own file)

**You are the tracer of Unit T of the run VM-296.** One session. You read and you write one file:
`notes/plans/fixes/vm-296-open-trace.md`. You change no code, run no build, no test, no simulator and no debugger.
Work only in `~/dev/variorum-vm-296` on `vm-296-capture-box-lags`; another session may commit to this branch while
you work, so add and commit by path only and never touch this record file.

**Read first, yourself:** `CLAUDE.md`; this file's §1 to §5 and §12; `notes/plans/vm-44/audit/F-performance-trace.md`
§2, §4, §6, §7, §10 and §12 (a trace of the same road at an older tree: your starting map, to be checked line by
line, never copied); the first section of `notes/plans/fixes/vm-64-timing-and-lags.md` (what its fixes changed on
this road); `App/Variorum/Shared/AppTiming.swift` and `VariorumMobile/Features/Perf/MobileTiming.swift` (what each
timing series begins and ends on).

**Her words and her picks.** "there's still awful lag on the phone when clicking into the quicknote box and going
anywhere". Of the waits offered she picked the tap, Open into the note, and leaving the box another way (§12). The
tap is another unit's. Yours are the other two.

**What to trace, against today's tree, step by step with file and symbol:**
1. **Open** (Return in the box, and the open door): from the press to the note's text on screen, and on to a
   keyboard she can type on with the caret placed. For every step: what runs and where (the main thread, the store's
   runner, a reader), what it waits on, how many store trips, what moves on screen. Where the keyboard goes down and
   what brings it back. Where the caret is put, and why it lands at the start of her text.
2. **Leaving the box another way**, while it holds the keyboard: a tab or a swipe to another page, a tap on a book,
   Today, New Note. For each: what runs before the page moves, and what the box does to the keyboard and the shelf's
   layout on the way.

**The numbers to place.** The readout's series for this road are `boxFile`, `boxOpenToNote`, `boxOpenToKeyboard`
and `noteOpenToScreen`. One reading exists, from an older build (§3.2): a filing's median 7.8 ms; Open → note on
screen median 659 ms in a narrow band (641 to 706 ms); an ordinary open from a list 32 ms; Open → keyboard up in
the note 1151 ms. So the filing is not where the time goes, and something between the press and the note's first
paint costs about six tenths of a second nearly the same every time. **Find what in the code could wait that long
and that evenly** (an animation that must finish, a keyboard that must leave, a sleep, a debounce, a task that
yields to a transition), and say for each candidate what reading at the phone sitting would confirm or refute it.
Say exactly which steps each series covers, so the sitting's numbers can be laid against the steps.

**Label every claim** TRACED (the work is shown in code, with its pointer) or SUSPECTED (plausible from the code;
its size or its runtime behaviour needs a measurement). No claim about how long anything takes is TRACED.

**For each cause you name,** say where a cure would live (the box's own files, the shell, or under
`Features/Write/` and `Shared/EditorBrain/`, which is the editor's and is not this run's to change). Name the place;
do not design the cure.

**The file's shape:** her words; the method (reading only, at which commit); the Open road as a numbered sequence
with a table of steps; the leaving roads the same way; the series laid against the steps; the candidates for the
even wait, ranked, each with its confirming reading; what the older trace says that is no longer true; side
findings for other readers. Plain words, short sentences. It is public copy.

**Checkpoint rules:** commit the file early with a status line at its top and again as each section lands; push
after each commit; add by path; no trailer; never `git add -A`.

**Report back with:** the ranked candidates in three lines each, what you could not settle by reading, and the
commit of the finished file.

### 10.6 Unit S, part three — the owed turn (a fresh session; measuring code only)

**You are the implementer of part three of Unit S.** The first stage turn left three things not standing (§10.2,
"What stands and what does not"): the plain-field control's times, an Open with the keyboard down, and the Open's
recording. You add two small pieces of measuring code, build, and stop at "built"; later, resumed with the stage's
claim line, you run one turn and record it. **You build no fix and change no behaviour.** Work only in
`~/dev/variorum-vm-296` on `vm-296-capture-box-lags`.

**Read first, yourself:** `CLAUDE.md`; this file's §1 to §7, §3.11, §10.1, §10.3, §10.5 and all of §10.2;
`notes/plans/fixes/vm-296-open-trace.md` §3 and §7; the probe and the two UI test files.

**Before the claim (builds are free: one at a time, `taskpolicy -b xcodebuild … -jobs 4`, the iPhone schemes only,
never the Mac scheme, your `-derivedDataPath DerivedData/vm-296-s`):**
1. **One mark where the note's words are in the page:** one Debug-only line in `MobileTiming.noteRendered()`
   (`Features/Perf/MobileTiming.swift`) that tells the probe; the probe prints it with the Open's other moments. It
   is called just before the note asks for the caret, so it cuts the Open's long hold in two.
2. **A way to put the keyboard away with text still in the box,** for an Open with the keyboard down: a Debug-only
   act in the probe, present only under the UI test's launch environment, that the test can press; it asks the
   field to give up the caret and nothing else (it files nothing and navigates nowhere). The Open suite gains that
   leg: text in the box, the keyboard put away and seen gone, the box seen folded with its words and its open door,
   then the open door. If the box does not behave so, the leg prints what it saw and is left out, not failed.
3. Build the UI scheme (and the hosted scheme last, only if you touch it). **Then compile the phone app once in
   Release, headless** (the simulator SDK, unsigned, nothing booted) and quote its result line: no gate builds
   Release, and a name defined under `#if DEBUG` and used outside it stops a release.
4. Write the turn's commands into §10.2 under "The second turn, in order": the boot and settle; the control alone
   (`MobileLibrarySearchTapUITests`, timed); the Open suite (timed); one recorded Open (after the Open suite, so no
   first-launch card is in it); shutdown; release. **Then stop and report "built".**

**Under the claim (later):** the same rules as §10.3: the orchestrator takes the claim and hands you its end time;
no timed stretch starts without a go file (`quiet-1.ask` / `quiet-1.go` for the control, `quiet-2.ask` /
`quiet-2.go` for the Open suite, in `DerivedData/vm-296-s-evidence/`); only this run's device, by its id; a launch
that executes 0 tests is one fresh boot and one retry; the device shut down before the release; never past the
claim's end. Record under "The second readings" in §10.2: the control beside the box's four clean taps on the same
rows; the Open's moments with the new mark; the keyboard-down Open beside the keyboard-up one; the Open's frame
table (when the keyboard starts down, when the page starts to slide, whether the page comes in with her words or
empty, when the keyboard starts up); every time laid against the stage holder's clean and spoiled windows.

**The edge, unchanged:** not one line under `Features/Write/` or `Shared/`; nothing that changes what the app does
in Release; no `Sync/`, custody, keychain or schema line. No debugger, nothing that makes macOS ask for a password.
Commit per piece, push after each, add by path, no trailer, foreground waits only. The fresh library's twelve words
stay out of every clip and every committed file.

**Report back (the first half) with:** the two additions (one pointer each), whether the keyboard-down leg is
expected to work and why, the build result lines and the Release line quoted, and the turn's commands.

### 10.7 Unit S — the second turn's runner (a fresh session; it runs and records, and builds nothing)

**You are the runner of Unit S's second simulator turn.** Part three's builder built everything the turn needs
(§10.2's part-three LIVE STATUS, rows F to I) and cannot be resumed. You run its turn and record it. **You build
nothing, change no code, and fix nothing.** Work only in `~/dev/variorum-vm-296` on `vm-296-capture-box-lags`.

**Read first, yourself:** `CLAUDE.md`; this file's §1 to §7, §3.11, §10.1, §10.3, §10.5, §10.6, this brief, and all
of §10.2; `Features/Perf/MobileTapProbe.swift` and the two UI test files (so you can read what they print);
`Tools/hosted-run --help`. **Then stop and report "read in, ready for the claim line".** Until you are resumed you
boot nothing, launch nothing and run nothing.

**Which text wins.** Where §10.6 and §10.5 differ, §10.5 and §10.2's "The second turn, in order" win: the first
timed stretch (`quiet-1`) is the whole tap suite, `MobileCaptureBoxTapUITests`, not the control alone.

**No build of any kind.** The stage holder allows none on this machine while the phone turns are timed, and the
turn has no room for one. The products are the 05:18 build (`DerivedData/vm-296-s`) and the quiet run file made
from it; no Swift has moved since. If a product is missing or will not launch, write what you saw in the note file,
shut the device down, release and report. A launch that executes 0 tests is still one fresh boot, its settle and
one retry into a new evidence folder, but only if the claim has the time for it.

**Under the claim (when you are resumed).** The orchestrator takes the claim itself and you never claim. The
claim's end is the clock time in `DerivedData/vm-296-s-evidence/claim-end.txt`; read it again before each step,
since the orchestrator rewrites it if the stage holder gives more time. Run §10.2's "The second turn, in order":
step 1 at once, then steps 2 to 5, then step 6 (the release) with the device shut down first, however the turn ends
and never past the end.

- **Before each step, lay `date` against the end.** Start step 3 only with nine minutes or more left, and step 4
  only with three or more. Otherwise leave the step out, say so in the note file, shut down and release. Step 4 is
  never run without step 3 before it. Step 2 is never left out.
- **The go files.** `ask quiet-1`, then `wait_go quiet-1`; the same with `quiet-2`. The orchestrator writes the go
  after the ask appears. "no go yet" means call `wait_go` again; nothing timed starts without its go.
- **One shell call must never be cut off with a suite inside it:** that kills the suite. Wait for the go in one
  call and run the suite in the next with the shell's timeout at its ten-minute most; or start the suite in the
  background with a `.done` file touched at its end and poll for that file in the foreground. Never end your turn
  while a step runs.
- **The note file.** Append to `note-to-orchestrator.txt` in the evidence folder, under a line that says the second
  turn begins (the lines above it are the first turn's): one line with its clock time when the boot is clean and the
  settle begins; at each step's start and end, the end with the run's own result line; at anything odd; at the
  shutdown; at the release. You never end your turn to tell the orchestrator something.
- **The device.** Only this run's device, by its id. It still holds the first turn's library (the notes its Opens
  made): say in the readings how many notes it held when the tap suite began. No debugger, no Instruments, no
  `xctrace`, nothing that makes macOS ask for a password. Nothing of a once-shown words card is kept: if one is in
  the clip, delete the clip and say so. Screens and clips stay in the gitignored `notes/plans/vm-296-screens/`.

**After the release (no stage needed).** Step 7's lines and frames. Then record under "The second readings" in
§10.2, as §10.6 lists: the control beside the box on the same rows; the Open's moments with the new mark; the
keyboard-down Open beside the keyboard-up one; the Open's frame table; and the four checks of "What this turn has
to settle", each with what you saw. Give every reading its own clock time, so it can be laid against the stage
holder's clean and spoiled windows; the orchestrator brings you those windows afterwards and you then give every
time twice (all readings; the clean ones). The printed lines go whole into
`notes/plans/fixes/vm-296-second-readings.txt`. Flip row J of the part-three LIVE STATUS in the same commit.
Simulator times are never written as her phone's. Commit by path, push after each commit, no trailer.

**Not yours:** a fix, or an opinion on what to fix; row K's comment; any build; anything on a device that is not
this run's.

**Report back with:** the release (the stage's line), each run's own result line, the four checks, the readings as
recorded, and what you could not settle.

**The architect's rulings on the runner's asks (2026-12-24, before the turn).** The runner read in and asked
fourteen things; each is answered here and binds the turn.
1. `claim-end.txt` is written by the orchestrator when it takes the claim; nothing boots before it exists.
2. Step 2 starts only with seven minutes or more left. With less: shut down, release, and say so.
3. A step 2 that executes 0 tests: say so in the note file at once and wait up to two minutes for
   `claim-end.txt` to move (the orchestrator asks the stage holder for the time a fresh boot needs). If it has
   not moved to give thirteen minutes or more, shut down and release; the turn is then asked for again.
4. A RED tap suite or a RED Open suite: write its own result line in the note file and go on to the next step if
   the time allows. Its printed lines up to the failure still stand.
5. The load: the orchestrator writes a go only on the stage holder's answer with a load below ten. The runner
   writes the load down before and after each timed step and starts on the go alone.
6. A suite that hangs after its verdict: when "Executed 1 test" is in the log and no `result.txt` follows within
   two minutes, send TERM to your own `hosted-run` and nothing else.
7. The recorder: wait at most fifteen seconds for it to stop, then shut the device down.
8. The library's note count is taken from the record (seven, by the first turn's `placed` lines) and is said as
   taken from the record, not counted.
9. The first turn's box taps were made on a library with no notes and this turn's on one with seven. Say so
   beside any line that sets the two turns' box times side by side. The box against the control inside this turn
   is on one library and one boot, which is the comparison that counts.
10. The brief's shell-call plan wins over §10.2's one-command form: the wait for the go and the suite are apart.
11. Only `turn2-*.done` files are polled; the first turn's `.done` files are left where they are.
12. The runner releases the claim, the device shut down first.
13. `FROM` in step 7 is set by hand from the stretch list.
14. The orchestrator holds no uncommitted edit in this file from the claim until the runner has committed "The
    second readings".

**Row K, after the turn (the same runner, one small commit; ruled 2026-12-24).** The comment on `keyboardAway` in
`Features/Perf/MobileTapProbe.swift` ("no door of the app's is under it") is false, and so is row K's own premise
that the turn's library has no books (§10.2, "The second readings"). Correct the comment in place, to what is true
now and why it matters to a test: where the element sits, that it is in the window only under the UI test's launch,
and that a row of the page lying at its height has its first points under it. Correct row K's text in the same
commit and flip it. A comment and the record only: not one token of code, nothing built, nothing run. Then prove it:
`Tools/comment-only --base 804a3673c -- App/Variorum` from the repo's root must answer that the change is
comment-only, and its answer is quoted in row K. (`804a3673c` is the tree the 05:18 products and the Release
compile were built from, so a comment-only answer means both still stand for today's code.)

### 10.8 Unit S, part four — the review's fixes in the measuring code, and the launch's first keyboard (a fresh session)

**You are the implementer of part four of Unit S.** One session. You change measuring and test code only: **no
behaviour of the app changes and you fix nothing in the app.** Work only in `~/dev/variorum-vm-296` on
`vm-296-capture-box-lags`.

**Read first, yourself:** `CLAUDE.md`; this file's §1 to §7, §3.11, §3.12, §10.1, §10.5, §10.7 (its two rulings
blocks) and all of §10.2; `notes/plans/fixes/vm-296-review-round-1.md`, findings 1, 3, 7 and 8; §14.1;
`Features/Perf/MobileTapProbe.swift`, `VariorumMobileTests/MobileCaptureBoxTapTests.swift` and the two UI test files;
`Tools/hosted-run --help`.

**Why.** Her answer was "Always slow, worse at first". Every launch read so far spent its first keyboard on the
capture box, and that first keyboard waits 155 to 490 ms longer than a later one before its rise begins, with the
main thread held (§3.12's table). Nobody can say whose time that is, because no plain field has been a launch's
first keyboard. That reading is owed before the tap fix is briefed or declined.

**What to build.**
1. **The launch's first keyboard, for the box and for the plain field, turn about** (the review's finding 1). One
   UI test class of its own that makes six launches of the app in one run, each a fresh process: the first keyboard
   of launches 1, 3 and 5 is the capture box's, and of launches 2, 4 and 6 the Library's search. Each launch
   settles untouched as the tap suite's first tap does, then makes that one tap, waits for the keyboard and reads
   the probe. It prints each launch's line and the two series (touch to caret, caret to announced, announced to up,
   touch to up, the main thread's longest hold, the counts), the box beside the search, under names of their own.
   It writes nothing into the library. How the launch reaches the Library's search without raising a keyboard on
   the way, and how long "settled" is, are yours to propose: **write the proposal into your closeout section and
   commit it before you build this piece**, then build the choice you can best defend and mark it PROVISIONAL.
2. **The hosted test's comments** (finding 3): the header and `attachTheHardwareKeyboard()` say this host raises no
   software keyboard. The run showed one rising beside the stand-in in every tap. Correct them in place to what is
   true now: a real keyboard rises beside the stand-in here, the test stops itself on it, and its counts are not to
   be used. Change no code of that test for this.
3. **The checks that cannot fail** (finding 7): the three "gathered its runs" checks compare a loop's count with
   itself. Make each check what it claims, the sample count of the series it prints, so that a series that runs
   short fails its run and says which.
4. **The probe's header** (finding 8): say what of the file is compiled in Release, drop "costs nothing" for what
   is true (a counted site is one empty call in Release, and a build made with coverage counters still counts it),
   and remove the list of readers. CLAUDE.md's comment rule binds: what is true now and why, one pointer at most.

**The edge, unchanged:** not one line under `Features/Write/` or `Shared/`; nothing that changes what the app does
in Release or in Debug without the UI test's launch; no `Sync/`, custody, keychain or schema line. No debugger,
nothing that makes macOS ask for a password. After item 4, `Tools/comment-only --base 804a3673c --
App/Variorum/VariorumMobile` from the repo's root must still answer YES (the app's own code is unchanged since the
tree its Release compile was built from); quote its answer. If your design for item 1 needs a line in the app
itself, stop and report before writing it.

**Builds. Ask first.** The stage holder has paused every build on this machine; start none until the orchestrator
tells you "builds free". Then one build at a time, `taskpolicy -b xcodebuild build-for-testing … -jobs 4`,
configuration Debug, your `-derivedDataPath DerivedData/vm-296-s`, the UI scheme first and the hosted scheme last
(§10.2 says why), and make the quiet run file again after the UI scheme's build (§10.2, the second turn's step 0).
No Release compile. Until then write, commit and push; a piece that is written and not compiled says so.

**The stage. You do not hold it.** No `xcodebuild test`, no `test-without-building`, no simulator boot, no app
launch before the orchestrator resumes you with a claim's end time. **This half ends at "built":** write the turn's
commands into §10.2 under "The third turn, in order" (boot and settle as the second turn's step 1; one timed
stretch, `quiet-3`, for the new class alone; shutdown; release), with its size in minutes, then stop and report.

**Under the claim (later, when resumed):** as §10.7 rules it: the orchestrator takes the claim and writes its end
into `claim-end.txt`; you never claim; `ask quiet-3`, then `wait_go quiet-3` in a call of its own; no shell call is
cut off with a suite inside it; lines to `note-to-orchestrator.txt` under a divider for the third turn; only this
run's device; the device shut down, then the release, never past the end. Record under "The third readings" in
§10.2: the six launches' lines, the two series side by side, each reading's own clock time, and what cannot be
concluded from three launches a side. Simulator times are never written as her phone's.

**The checkpoint rules:** open a LIVE STATUS table for part four in §10.2 at your first commit and flip it in the
same commit as each piece; commit per piece, push after each, add by path, no trailer; foreground waits only.

**Report back (this half) with:** your proposal for item 1 and what you chose; one pointer per piece; the build
result lines quoted; the comment-only answer; the third turn's commands and its size in minutes.

**The architect's rulings on part four's proposal (2026-12-24, before its build).** The proposal is §10.2's "Part
four: the launch's first keyboard, proposed".
- **Reaching the search by one press on the bar's Library door, then the settle; the box's launches pressing the
  Bookcase door:** ACCEPTED, PROVISIONAL until the third turn shows that no keyboard rose on the way and that each
  launch was a fresh process.
- **The two launches beside the six:** ACCEPTED, both outside the series. The one before the six takes the boot's
  first keyboard, so that cost does not fall on the box's first launch; it also says, as one reading, what a
  boot's first keyboard costs, which the earlier turns' first readings may have carried (the 07:57 launch was a
  boot's first keyboard; the 04:30 one was not, since the hosted test had raised keyboards in that boot before it). The one after the six reads the box by way of the Library and back,
  so a difference between the two series can be laid against the page change the search's launches make.
- **The checks of item 3 going beyond the brief** (a missing count read as 0; the box's own span line vanishing
  when no tap had it): ACCEPTED as part of making the checks able to fail.
- **What the turn cannot tell, said before it runs:** both fields sit inside the app's shell. If the search is as
  slow as the box as a launch's first keyboard, the extra wait is not the box's own, and the shell and the system
  stay unseparated; if the box is slower, the difference is the box's. Three launches a side bound how small a
  difference can be seen.
- **The turn's size:** 15 minutes are granted by the stage holder; the suite starts only with nine or more left.

### 10.9 Unit F — the tap's rise made one motion (a fresh session; the box and the shelf only)

**You are the implementer of Unit F of the run VM-296.** One session, one unit. Work only in
`~/dev/variorum-vm-296` on the branch `vm-296-capture-box-lags`.

**What this unit is built on.** Her answer of 2026-12-24 (§12, R-296-2), an option she chose: "Fix it now, box only
(Recommended)": "In the box and the shelf under it only. The tap becomes one clean motion; the wait is unchanged. It
reaches your phone with the next phone build. If the wait itself is what bothers you, this will not cure it." The
choice that added the shell's bar and the page's foot was offered and not chosen.

**Read first, yourself, in this order:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2, §3.4, §3.11 to §3.13,
§5 (Unit F), §7 (its last bullet is the build terms), §10.1 (the edge and the checkpoint rules), §10.5, §12, ledger
rows 11 and 14, and in §10.2 "What was built", "What the code says that §3.4 does not" and the first readings' frame
table of the recorded tap; `notes/SessionResiliencyProtocol.md`; `notes/SurfaceContracts.md`, "The app" (the bullets
on the phone's bottom bar, the phone's sizes and the timing readout); `notes/MobileSoul.md` §1 to §5; audit F §1
(`notes/plans/vm-44/audit/F-performance-trace.md`). Then the code under `App/Variorum/VariorumMobile/`:
`Features/Shell/MobileShelfLayout.swift` whole; `MobileShelfView.swift`, its body; `MobileQuickNote.swift`, the face
(`MobileQuickNoteBox`) and the model's `isFocused` and `setFocused`; **read and never changed:**
`MobileShellView.swift`'s body (the band) and `MobileKeyboardFloor.swift`; `Features/Perf/MobileTapProbe.swift`. Then
the tests that pin the shelf's shapes (`MobileShelfLayoutTests`, `MobileShelfRenderedLayoutTests`,
`MobileQuickNoteTests`), the measuring tests (`VariorumMobileTests/MobileCaptureBoxTapTests.swift`,
`VariorumMobileUITests/MobileCaptureBoxTapUITests.swift`), and findings 5 and 6 of
`notes/plans/fixes/vm-296-review-round-2.md`.

**What is wrong today (§3.11; the frames are in §10.2).** In the first third of a second after a tap the box's
dashed frame vanishes, the hint and the caret are gone for a frame, and a flat frame appears and grows up over the
book rows. By reading (§3.4, and §10.2's "What the code says"): the shelf goes from one line to the expanded split
at the caret, sized against the whole page and animated over 0.18 s, and the split is made again a moment later
when the keyboard's rise shrinks the page; the field's line limit and minimum height change while it is taking the
caret. So the box moves twice, on two clocks. That reading is not yet a trace of each visible fault: the trace is
your first piece.

**The goal.** One motion. From the one-line box at rest to the settled box above the keyboard, the box only ever
grows toward its settled shape: its frame is drawn in every frame, it is never taller than it will settle, and the
hint and the caret never drop out. The same holds in reverse when the keyboard leaves. **The wait is not the goal:**
nothing measured says this changes how long the keyboard takes (§3.12, §3.13), and nothing you write may claim it.

**What must stay exactly as it is** (each is ruled or pinned):
1. At rest the box is one line and the books have everything else (her ruling, `MobileShelfLayout`'s header).
2. Settled with the keyboard up, the split, the line cap and the field's height are today's, to the point: R27's
   proportions, her six-line floor guarantee, the books bounded and scrolling inside themselves,
   `books + writing == region`. What changes is the road between the two shapes and nothing else.
3. With no software keyboard (a hardware keyboard attached) a tap still opens the box into its ruled room.
4. The caret's rules: no autofocus; only her tap raises a keyboard; the model can only let the caret go; on blur
   the box collapses with its text in it.
5. Her words, the caret's place, Return, the filing roads, the mint clock, the saved line, the open door, the
   hint's fit rule and Terminal's block cursor. Nothing in `MobileQuickNoteModel` beyond `isFocused` and
   `setFocused` is yours, and those only if your design needs them.
6. The timing marks: `AppTiming.boxFocused` stays where it is, so her phone's table stays comparable.
7. Reduce Motion: the change of shape happens without animated travel. Say how in the proposal.
8. The accessibility text sizes: at the largest the box takes the room as it does today (PROVISIONAL P-47-32, hers).
9. The existing pins pass UNMODIFIED: `MobileShelfLayoutTests`, `MobileShelfRenderedLayoutTests` and
   `MobileQuickNoteTests`, every test of them. If your design needs one to move, stop and say which and why before
   touching it.
10. P1 and P3: no store work on a tap, and nothing here wakes a text layer.

**The edge.** You may change `Features/Shell/MobileQuickNote.swift` (the face, and the two members named in item 5),
`MobileShelfView.swift` and `MobileShelfLayout.swift`; `Features/Perf/` for the probe; and tests. **Not one line**
in `MobileShellView.swift`, `MobileKeyboardFloor.swift`, the bar's files, anything under `Features/Write/`,
`App/Variorum/Shared/` or `Sources/`. The shell's are: the band's foot, the one bar riding on the keyboard's top,
the floor's lift and its ease, the grounds at the screen's edges. **If the rise still looks wrong after your fix
because of the shell's part** (the bar crossing the box, the page's foot jumping), you do not mend it: you show it,
frame by frame, and it is asked of her. If your design needs a signal the shelf cannot have without a line in the
shell's files, stop and report before writing anything. A keyboard's notifications may tell the shelf that
something happened; they never decide a height (the constitution's P-4, §13).

**The fork reserved for the architect: propose before you build.** Open your closeout section as "### 10.10 Unit F
— the implementer's closeout", directly above "## 11. Ledger", with a LIVE STATUS table, and write under it "The
design, proposed". Commit it, push it, then **stop and report; build nothing.** The proposal says:
1. **The mechanism of each visible fault, traced to lines:** why the dashed frame vanishes; why a flat frame
   appears and grows (the split made against the whole page and then against the keyboard's); why the hint and the
   caret drop out. Mark SUSPECTED whatever reading cannot settle, and say what reading would settle it.
2. **The design:** what puts the box into its expanded shape and when; how that meets the keyboard's own motion so
   the two are one; the case with no software keyboard; Reduce Motion; the road back when the keyboard leaves or the
   caret is dropped by the model.
3. **The alternatives you weighed** and why not.
4. **The pin** (below): what is red on today's tree and green on the fix, where it runs, and why it is honest.
5. **What of the mess is the shell's** and will still be on screen.
6. **Risks**, and what would make you stop.

**The pin (binding).** One reading of a real tap that is red on today's tree and green on the fix, for example that
the writing region is never handed a height above the one it settles at, read from the probe's split series. It is
verified by behavioural revert: commit the fix first, name the revert in LIVE STATUS before it starts, take the fix's
hunk out of the tree, see red, restore from the commit, see green (the resiliency protocol's addenda 2 and 11). The
box's text and the caret's place are asserted unchanged beside it. The hosted stand-in (ledger row 11) fails itself
today: either mend it so that it is honest and can be the pin, or take that suite off the branch and pin on the UI
test's real keyboard. Propose which.

**Riding this session, ledger row 14** (the review's round 2, findings 5 and 6): the tap suite's comment that a
wrapping field reads as a text view is wrong, since every run found the box as a text field, so use one look-up for
both fields or correct the comment; and give each reading of the main thread's holds one assertion that its series
is not empty, with launch 7's Library press brought under the no-keyboard check. Test code only.

**Builds, tests and the screen. You start none on your own.** Nothing of this run builds or tests, the headless
core runs included, and no simulator boots, without a place the orchestrator passes you. The terms are §7's last
bullet: Debug only, `nice -n 10 xcodebuild build-for-testing … -jobs 4`, one build at a time, from `App/Variorum/`,
`-derivedDataPath DerivedData/vm-296-s` (this run's existing folder: the machine is near the free-space line under
which no new build folder may be made, so make none), the phone's schemes only, the UI scheme first and the hosted
scheme last, with the quiet run file made again after the UI scheme's build (§10.2 says why). No Release compile. No `xcodebuild
test`, no `test-without-building`, no simulator boot and no app launch before the orchestrator resumes you with a
claim's end time; you never claim. No debugger and nothing that makes macOS ask for a password.

**The session's three stops.** (1) "Design proposed": the proposal committed and pushed, nothing built. (2) After
the architect's rulings land in this file and you are resumed with a build place: the fix, the pin and row 14
written, `** TEST BUILD SUCCEEDED **` quoted for each scheme, the stage turn's commands written into your closeout
in order with its size in minutes; stop at "built". (3) Under the claim, when resumed with its end time: the pin
red on the reverted tree and green on the fix, each with its run's own result line; the whole tap suite; one
recorded tap, its frames laid in a table beside the "before" table of §10.2; the device shut down, then the
release. "Built", "tested" and "walked" are three different words in your report.

**The checkpoint rules, restated.** Commit per coherent piece and push after every commit (the pre-push guard runs
and is never bypassed). No commit trailer. The LIVE STATUS table opens at your first commit and flips in the same
commit as each piece; every unverified claim is marked PENDING. Wait in the foreground only: never end your turn
waiting on a background build. Never `git add -A`; add by path. Never `git checkout` over uncommitted work. At most
one Sonnet subagent, read-only, for an external fact only (an Apple API's documented behaviour); never for repo
reading. The repo is public: nothing you commit names a session, and her words go in only as this file already
quotes them.

**Comments in code** follow CLAUDE.md's rule: what is true now and why, one pointer at most
(`notes/plans/fixes/vm-296-capture-box-lags.md`); no dates, no quotes of her, no round or batch ids. Where your
change makes an existing comment in a touched file false, correct it in place.

**Report back (stop 1) with:** the proposal's six parts in short, its commit, and every place where you would
rather have a ruling than choose.

**The architect's rulings on Unit F's proposal (2026-12-24, before its build).** The proposal is §10.10's "The
design, proposed" (`be3f04fc7`), read whole against the shelf's rule, the box's face and the shell's band. Its
trace is accepted as the mechanism: the caret's split against the whole page, animated, and the keyboard's split
landing on it unanimated, which draws the frame at a height below zero for half the motion; the worked-out tops
agree with the measured ones to a fifth of a point. Each ruling below binds the build.

1. **The design: ACCEPTED.** The box stays one line until the room under it has changed and stood still, then opens
   once in that room, about a foot that does not move; the shelf listens to no keyboard notice; no line of the
   shell's; the model untouched; the settled numbers today's. It keeps her one-line-at-rest ruling and R27 as they
   are, and it is the one design weighed that never hands the box a height it will not keep.
2. **Ride, not cut: RULED, PROVISIONAL (P-296-F1).** Her answer's words are "one clean motion". The cut moves a
   one-line box 294 pt between two pictures to dodge a strip that is the shell's, and the shell is outside her
   answer. So the box rides. What is then still wrong on screen because of the shell (the strip standing early,
   the hint behind it for a picture or two, the bar's words rising without their ground) is not mended and not
   hidden: the recorded tap's frames show it, and it is put to her with them. **Stop and show** if the recorded tap
   has the frame, the hint and the caret parting while they ride.
3. **With no software keyboard: the backstop alone, PROVISIONAL (P-296-F2).** One rule and no listener. Its cost is
   said plainly wherever the fix is described: with a hardware keyboard attached the box opens half a second after
   the tap, where today it opens at once. The other arm, one keyboard notice as a signal, stays written down as the
   alternative; it is hers to ask for.
4. **The two numbers, 30 ms and 500 ms: PROVISIONAL (P-296-F3).** They live in `MobileShelfLayout` as named
   constants with what each was read from (the caret comes before the room is taken by 55 ms on a later tap, 116 to
   199 as a launch's or a boot's first), and the pure rule that picks between them is tested by itself. A tap whose
   room is taken later than the backstop opens as today does: that fallback is said in the closeout, not hidden.
5. **How the shelf takes its time.** The wait is a side effect on a clock, so it goes the way the box's own mint
   clock already takes its time in `MobileQuickNoteModel` (an injected clock if that is its road, so the new
   hosted suite does not sleep on the wall clock). Name the road you found in the closeout. No new dependency.
6. **The pin's home: ACCEPTED as proposed.** `MobileCaptureBoxRiseUITests`, a class of its own on the real
   keyboard, is the pin: after the caret no height above the one it settles at and none below the one before it;
   red on today's tree by the lines on file. Beside it, on both trees, her words and the caret's place unchanged.
   The self-failing hosted suite `MobileCaptureBoxTapTests` comes off the branch (ledger row 11), and a small hosted
   suite over the shelf alone takes its place, not gated, holding the same rule in ordinary runs. **That hosted
   suite is to be red on today's tree too** (the caret taken by the model, the window made shorter by hand: today's
   split hands the whole page's height first), and its revert is run headless before the stage turn if a build
   place allows, otherwise in the turn.
7. **Every input that can move the box, enumerated** (the constitution's sweep rule, §13): a table in the closeout,
   one row an input, saying what the box does and whether the hosted suite holds it or why it is safe: the caret
   taken and dropped (by her, by the model, by a page change); the room shrinking and growing while the box is open
   (a taller or shorter keyboard, the floor's mend after a note's keyboard); the text size changing; the number of
   books changing; Reduce Motion on; a sheet over the shelf; the app leaving the foreground with the box open.
8. **The existing pins by the clock.** They are not touched. If one goes red or passes only sometimes, stop and say
   which; the margin under the backstop is the first suspect and the remedy is a ruling, not an edit.
9. **For QUESTIONS at the merge:** P-296-F1 to F3 above, each with its other arm, in the record's own words.

**The build is a fresh session.** The proposing session ended its turn near its context's limit, so stops 2 and 3
are a fresh implementer's, briefed by this section, §10.10 and nothing else. It reads this brief's list first.
**Builds:** the stage holder's word of 2026-12-24 evening: no place is needed for the two `build-for-testing`
runs; count the builds running on the machine before each start (`pgrep -fl xcodebuild`) and start only when two
or fewer are running, waiting in the foreground otherwise; Debug only, `nice -n 10`, `-jobs 4`, one at a time, into
`DerivedData/vm-296-s`, no new folder; below 25 GB free nothing builds. The orchestrator tells the stage holder
when the builds start and end. **The simulator turn** (stop 3) is 25 minutes under the claim `vm-296-capture`, this
run's device by its id only; the recorded tap comes from the simulator's own recording, never from the Mac's
screen; a run that shows 0 executed gets one fresh boot and one retry, then stops. Write the turn's commands for a
runner who has read only this section and yours.

### 10.5 The architect's rulings on Unit S's forks (2026-12-24)

- **How the hosted test stands a keyboard in** (part one's proposal 1: a bottom safe-area inset on the hosting
  controller with the keyboard's own notifications posted): ACCEPTED as built, PROVISIONAL until the first reading
  shows the stand-in reached the layout and its counts agree with the UI test's, site by site (§10.2's checks 4 and
  5). No count from it is asserted before that.
- **How the UI test reads the app** (part one's proposal 2: one accessibility element, present only under the launch
  environment, whose value is written when asked for): ACCEPTED as built, PROVISIONAL on the same reading.
- **Part two's two additions beyond its brief:** the main-thread watch (a run-loop observer, on only under the UI
  test's launch) is KEPT, because without it "no rebuild for 600 ms" cannot tell an idle main thread from a held
  one, which is the difference between the trace's first two candidates; its own cost is part of every time it
  stands beside, and that is said with the times. Turning off XCTest's own screen recording for the UI runs is
  KEPT: it would run beside what is timed, and a failed run would keep the fresh library's once-shown words.
- **One counted site added under the shell** (`noteScreen`, where a route becomes the note's screen): within the
  edge, since `MobileShellView` is the shell's own file and the line is Debug-only.
- **After the first readings, the builder's three asks:** (1) one Debug line in `MobileTiming.noteRendered()`
  (`Features/Perf`), to cut the Open's hold in two just before the note's caret call: APPROVED for the next turn.
  (2) Putting the keyboard away with text in the box, for an Open with the keyboard down (neither a drag on the
  books nor Settings does it): a Debug-only act in the probe, there only under the UI test's launch, APPROVED; the
  hardware-keyboard road is refused, since the note's keyboard would not rise either. (3) Mending the hosted
  stand-in: DEFERRED until the fix is decided, when it becomes the fix's pin.
- **The next stage turn, when one is asked for:** the control alone in a clean stretch, the Open suite with the new
  mark and the keyboard-down Open, and the Open's recording. About twenty minutes with the boot and the settle.
- **The second turn's step 2 is the whole tap suite, not the control alone** (ruled 2026-12-24 at the builder's
  ask): `MobileCaptureBoxTapUITests` reads the box and the plain field in one stretch, on one boot and one build,
  which is the only comparison that can stand; the control alone would be laid against box taps from another boot
  and an earlier build. It costs about two more quiet minutes. If the turn runs short, the recorded Open is dropped
  first, then the Open suite; never this.
- **Owed at the next build of the measuring code:** `TapKeyboardAway`'s comment says no door of the app's lies
  under it; on a shelf with books it would cover the first points of a row. The comment is corrected then (the
  turn's library has no books, so the run is not affected).
- **Who runs the stage turn:** part two's builder is resumed for the compile and again for the run. If it stops
  short, a fresh builder finishes from §10.2 alone.

### 10.2 Unit S — the implementer's closeout

*(The implementer's: LIVE STATUS first.)*

**Not done in part one, by the brief:** no test was run, no simulator booted, no app launched. Every count and every
time below is PENDING until the stage turn; so is every claim that a stand-in or a readout behaves as designed.

#### LIVE STATUS (Unit S, implementer; opened 2026-12-23)

| Piece | State |
|---|---|
| The two proposals (the fork reserved for the architect) | WRITTEN and committed before either piece was built (`83afc4352`); built as chosen, both PROVISIONAL |
| The run's own simulator: `vm-296-capture`, an iPhone 17 Pro on iOS 27.0 | CREATED, not booted. Its id is not written here (this repo writes no simulator id); `xcrun simctl list devices \| grep vm-296-capture` gives it |
| 1 · The counts (`Features/Perf/MobileTapProbe.swift`, one line at each counted site) | DONE (`61304086a`): seven sites — the shell's body, the shell's page-building closure, the three root pages' bodies, the shelf's split, the box's body — the finger, the caret and the keyboard on the same clock. The Debug app builds; that the counts are right is PENDING (the stage turn). In the Release build the probe is gone: no string of it, and only the empty `ran` left |
| 2 · The hosted test (`VariorumMobileTests/MobileCaptureBoxTapTests.swift`, gated: `TEST_RUNNER_VM296_TAP=1`) | BUILT (`9f2088606`): one test, two arms (the stand-in at once, and animated), five taps an arm, an untouched second as the control; it asserts no count. Never run: whether the stand-in reaches the shell's probe and the layout as designed is PENDING |
| 3 · The UI test (`VariorumMobileUITests/MobileCaptureBoxTapUITests.swift`) | BUILT (`155a8e3eb`, and this commit: the recording's tap in a class of its own): `MobileCaptureBoxTapUITests` (an untouched stretch, the launch's first keyboard apart, seven taps on the box, seven on the Library's search) and `MobileCaptureBoxTapClipUITests` (one clean tap). It writes nothing. Never run: that the readout is reachable, and that the finger's times are believable, is PENDING |
| 4 · The frame-by-frame look | The one-tap test and the recording commands are ready; the frames and the table are the stage turn's |
| `build-for-testing`, both schemes; a Release build of the phone app | GREEN on this commit's code: `** TEST BUILD SUCCEEDED **` for `TK2SpikeUITests` and for `VariorumMobile` (Debug), `** BUILD SUCCEEDED **` for the Release app; no warning in the new files |
| The run commands, in order | WRITTEN below; the frame extractor tried on a made-up clip, nothing else run |
| Next | The stage turn: steps 1 to 6 below, then the counts, the times and the frame table recorded here |

#### LIVE STATUS (part two, implementer; opened 2026-12-24)

**Not done:** the Open's recording (4b, dropped this turn); an Open with the keyboard away (no way to it was found); a clean
reading of the control; hosted counts that can be believed; the Release compile owed before the merge request.

| Piece | State |
|---|---|
| A · The probe hears an Open: the keyboard told to leave and gone, every keyboard notice in order, the app's own Open spans, the note's screen each time the shell makes it | BUILT (`5feb24bda`; compiled in C) and it reads right: the two clocks agree to 0.1 ms, and its count of the note's screens is the app's own |
| B · The Open's UI test, and one recorded Open | BUILT (`d97348ea8`; compiled in C) and RUN in E; the keyboard-away leg was NOT REACHED. A class of its own in a file of its own; the keyboard up at the press and put away before it, turn about in one launch, the launch's first Open apart |
| C · `build-for-testing`, both schemes, Debug | **BUILT** 2026-12-24, on that code with nothing to fix: `VariorumMobile` answered `** TEST BUILD SUCCEEDED **` and `TK2SpikeUITests` answered `** TEST BUILD SUCCEEDED **`, each exit 0, no warning in this run's files. The four UI classes are in the test product and the new probe is in the Debug app. Not compiled in Release since these edits: owed before the merge request |
| D · The Open arm's run commands | WRITTEN below, after part one's; the run-file edit tried on part one's products, nothing else run |
| E · The stage turn, 2026-12-24, 04:22 to 04:47:55 | RUN: steps 1 to 4 and 4a; the device shut down, the claim released with nine minutes of it left. The five checks, the readings, the frame table and what does not stand are under "The first readings" |

#### LIVE STATUS (part three, implementer; opened 2026-12-24)

**Not done by the builder:** nothing was run in this half, and rows F, G and I say so as it stood then. Row J is the run, by a
later session: the mark reads right and the keyboard goes away as built (checks 1 to 3).

| Piece | State |
|---|---|
| F · The mark where the note's words are in the page (`MobileTiming.noteRendered()`, one Debug-only line), printed with the Open's other moments | BUILT (`096cc94ab`; compiled in H). That it reads right is PENDING |
| G · The keyboard put away with the words still in the box (`TapKeyboardAway` in `Features/Perf/MobileTapProbe.swift`), and the Open suite's leg that uses it | BUILT (`804a3673c`; compiled in H). Expected to work, and why, is under "Part three" below; that it does is PENDING |
| H · `build-for-testing` of the UI scheme (Debug), then the phone app once in Release | The UI scheme BUILT 2026-12-24, 05:18:55, on that code with nothing to fix: `** TEST BUILD SUCCEEDED **`, exit 0, no warning in this run's files; the five UI classes are in the test product and both additions are in the Debug app. The phone app in Release BUILT 06:30:38 on the same code (the simulator SDK, unsigned, nothing booted): `** BUILD SUCCEEDED **`, exit 0; no string of the probe or of either addition is in it |
| I · The second turn's commands | WRITTEN below, "The second turn, in order". Tried without the stage: the run file with no screen recording, made from the new product; the wait for a go file; the two frame commands, on the first turn's clip |
| J · The second turn (the whole tap suite, the Open suite, one recorded Open) | RUN 2026-12-24, 07:51 to 08:12:00, whole: both suites and the recorded Open GREEN, each on its first run; the device shut down, the claim released seven minutes before its end. The four checks, the readings, the frame table and what stands are under "The second readings"; every printed line in `notes/plans/fixes/vm-296-second-readings.txt` |
| K · The comment on the element that puts the keyboard away (`keyboardAway` in the probe) | DONE 2026-12-24, the comment corrected in place. It said no door of the app's is under the element, which is false: the element covers 2 to 18 points from the left edge, 300 to 316 down, and the pages' rows start 8 points in, so a row at that height has its first points under it. This row's own premise was false too: the turn's library had two books, and the run was not affected only because their rows end higher on the page. A comment and nothing else (`94b572816`); nothing built, nothing run. `Tools/comment-only --base 804a3673c -- App/Variorum` answers `comment-only: YES — 1 changed Swift file(s), each identical with comments stripped`, so the 05:18 products and the Release compile still stand for today's code |

#### LIVE STATUS (part four, implementer; opened 2026-12-24)

**Not done:** no field outside the app's shell was read, so the shell and the system stay unseparated. The phone app was not compiled in
Release again: its own code has not moved (row P).

| Piece | State |
|---|---|
| L · The proposal for the launch's first keyboard | WRITTEN and committed before the piece was built ("Part four: the launch's first keyboard, proposed", below); ACCEPTED with both launches beside the six (§10.8's rulings), PROVISIONAL until the third turn, which showed both of its conditions: no keyboard rose on the way, and every launch was a fresh process |
| M · The launch's first keyboard, for the box and for the Library's search (a UI test class of its own) | BUILT as proposed (`9cd3f471a`; compiled in Q): `MobileLaunchFirstKeyboardUITests`, in a file of its own beside the other two. The shared case gained the doors a launch presses, the record read just before a tap, and the holds between two moments, which the Open's test had for itself. No line in the app. RUN in S, and it reads right |
| N · The hosted test's comments, true to what the run showed | DONE, comments only: the header says first that a real keyboard rises beside the stand-in in every tap, that the test fails itself on it each time it is run and that its counts are not to be used; `attachTheHardwareKeyboard()` says it does not keep that keyboard down. Its mend stays with ledger row 11 |
| O · The three "gathered its runs" checks | BUILT (`67dbd4fd6`, and one word in this row's commit: the hosted test's helper needed its actor named; compiled in Q). Each compared a loop's count with itself. Now `line(…, of:)` (the UI tests) and `series` (the hosted test) hold each printed series against the taps or Opens it stands for, and the run fails at its end on the short ones, by name, when every line is out. Two more could have hidden behind the old check: a record without a counted site read as 0, and the app's own span for the box, whose line was dropped when no tap had one. By the lines on file, one series of the first turn would have failed its run (the app's own span for the box, 6 of 7) and none of the second turn's would |
| P · The probe's header | DONE (`349563b8e`), a comment and nothing else: it says that a Release build compiles the sites' names and an empty `ran`, that a counted site is one empty call there and that coverage counters still count it; the list of readers is gone. `Tools/comment-only --base 804a3673c -- App/Variorum/VariorumMobile` answers `comment-only: YES — 1 changed Swift file(s), each identical with comments stripped`, so the Release compile made from `804a3673c` still stands for the app's code |
| Q · `build-for-testing`, the UI scheme and then the hosted one, Debug | BUILT 2026-12-24. `TK2SpikeUITests`, 10:05:11 to 10:07:58, with nothing to fix: `** TEST BUILD SUCCEEDED **`, exit 0. `VariorumMobile`, first at 10:08:09: `** TEST BUILD FAILED **`, exit 65 (`MobileCaptureBoxTapTests.swift:144`, "main actor-isolated static property 'runs' can not be referenced from a nonisolated context"); mended, then 10:08:56 to 10:09:45: `** TEST BUILD SUCCEEDED **`, exit 0. No warning in this run's files. The UI product holds this run's six test classes, the new one among them; the probe is in the Debug app and the hosted tests are back in it. The quiet run file was made again from the new UI product. The device is still shut down |
| R · The third turn's commands | WRITTEN below, "The third turn, in order". Its builds are done (Q); its sorting of the lines was tried on made-up ones; it was run as written, once |
| S · The third turn | RUN 2026-12-24, 10:45 to 10:56:57: the suite GREEN on its first run; the device shut down, the claim released sixteen minutes before its end. The five checks, the readings and what they cannot show are under "The third readings"; every printed line in `notes/plans/fixes/vm-296-third-readings.txt` |

#### The two proposals (PROVISIONAL)

**Proposal 1 — how the hosted test stands a keyboard in.** Three roads were weighed:

- **(a) The shell's `heldKeyboard` seam, with the window made shorter.** `heldKeyboard` is a value the shell is built
  with. Changing it mid-test means building a second shell value from outside: the change arrives as a new parent
  value (and builds the shell's models again in `init`), not as the shell's own state written inside `withAnimation`,
  which is one of the two writes this unit exists to count. A shorter window also moves the resting foot the floor
  compares against. It suits a still picture of the band, which is what its own suite uses it for.
- **(b) A bottom safe-area inset on the hosting controller, with the keyboard's own notifications posted.** The inset
  shrinks the room the shell's reader sees. The notifications make the shell's real probe
  (`MobileKeyboardFloorProbe`) wake, read its own keyboard guide and hand its reading to the shell through the closure
  the app uses, so `keyboardReading` and then `avoidanceSawKeyboard` are written exactly where the app writes them.
  `heldKeyboard` is not used.
- **(c) A real software keyboard in the test host.** The unit-test host raises none reliably
  (`MobileKeyboardRevealUITests`' header), so a count from it could not become an assertion.

**Chosen: (b).** What it does not reproduce, said beside every number it gives: the inset is the container's and not
the keyboard's region (the same thing to the three roots, none of which opts out of the keyboard region; not the same
to Write, so this stand-in is for the roots only), and the moment and the length of the rise are the test's
constants. So the test runs two arms: the inset arriving **at once** (the count a later unit can assert) and arriving
**animated** over the keyboard's length (to show whether bodies run once per change or once per frame). The test
prints where the bar's foot came to rest, so a stand-in that did not reach the layout cannot pass as one that did.
It attaches the simulator's hardware keyboard first, so no real keyboard can rise beside the stand-in, and it says so
if one does. The real order and gaps come from the UI test; if they differ, the constants move to match.

**The suite is gated** (`TEST_RUNNER_VM296_TAP=1`), as the her-paths speed suite is: it posts keyboard notifications
to the whole process and sets the simulator's keyboard attachment, so it should not sit in another run's company
until the fix's unit decides which of its counts to assert.

**Proposal 2 — how the UI test reads the app.** Four roads were weighed:

- **(a) The app's signposts or the simulator's log.** A UI test on iOS cannot read another process's log; reading it
  from the Mac afterwards leaves the taps to be matched to the lines by hand, and the counts are not in it.
- **(b) The app's own timing readout** (Settings ▸ Diagnostics ▸ Timing…). It begins at focus, mixes every tap into
  one table, holds no counts, and a new count in it would be a line under `Shared/`.
- **(c) One accessibility element the probe adds to the app's window, only when the UI test's launch environment asks
  for it (`VARIORUM_TAP_PROBE=1`).** Its value is written when it is asked for, never when something happens, so it
  causes no view update during a tap. The test taps, waits, and reads it once.
- **(d) A file the app writes and the test reads.** It works only because the simulator does not hold the two apps
  apart, and it writes to disk during the thing being timed or needs a second signal to write after it.

**Chosen: (c).** The probe keeps one record per touch: the finger's down and up by the touch's own timestamps (so a
tap that waited behind a busy main thread shows its wait, which the app's timer cannot), the moment a field took the
caret and the keyboard's will-show and did-show by UIKit's own notifications, and every counted body with its time.
The finger is seen by a recognizer that recognizes nothing, blocks nothing and is there only under the same launch
environment. The control (the Library's search) is read by the same marks, so box and control are compared on one
clock. **Neither proposal needs a line under `Shared/`, `Features/Write/` or any Release behaviour.**

#### What was built

- **The counts** — `App/Variorum/VariorumMobile/Features/Perf/MobileTapProbe.swift`. `MobileTapProbe.ran(_:_:)` is the
  one line at a counted site; `snapshot()` is what a test reads. Seven sites: the shell's body and the closure that
  builds its three pages (`MobileShellView`), the three root pages' bodies (`MobileStarredView`, `MobileShelfView`,
  `MobileLibraryView`), the shelf's split (`MobileShelfView`, with the writing height it gave) and the box's body
  (`MobileQuickNoteBox`). Each run is filed by where in the tap it fell: before the caret · caret (→ the keyboard
  announced) · rise (→ up) · settle. The only other line in the app is the launch hook in `MobileTiming.start()`,
  inside `#if DEBUG`, and it does nothing without `VARIORUM_TAP_PROBE` in the environment.
- **The hosted test** — `VariorumMobileTests/MobileCaptureBoxTapTests.swift` (proposal 1).
- **The UI tests** — `VariorumMobileUITests/MobileCaptureBoxTapUITests.swift` (proposal 2):
  `MobileCaptureBoxTapUITests` (the counts and the times) and `MobileCaptureBoxTapClipUITests` (one clean tap for the
  recording), each a class of its own so a run names a class and never a method.
- **Nothing under `Shared/`, `Features/Write/` or `Sources/`**, so this unit adds no Mac run to the merge gate.

#### What the code says that §3.4 does not (by reading; the counts settle it)

1. **Step 4 is a rebuild, not only a layout.** The three pages are built inside the shell's `GeometryReader` closure.
   A change of its size runs that closure again without the shell's body, so the keyboard's shrink builds all three
   pages again before the floor's two state writes do. The two writes are read only inside the same closure. So the
   pages may be built up to three times for one rise (the shrink, the reading, the memory), fewer if SwiftUI joins
   them. The probe counts the closure (`shellPages`) apart from the body (`shellBody`) for this reason.
2. **Step 6's second write is one, not one per sighting.** `.onChange(of: sighting)` runs for every change of the
   band's foot, but it changes `avoidanceSawKeyboard` only when the answer flips: once on the way up, once on the way
   down.
3. **Step 3 leaves out the box's own reads.** The box reads the caret twice: its own `@FocusState` flips first, then
   the model's `isFocused` (its height, its line limit, its `onChange`), which it writes itself from the first. So its
   body may run before the shelf hears anything. It is evaluated again with a new height, not re-made: its state
   stands.
4. **Two roads take the caret.** A tap on the words goes to the field itself; a tap on the dashed box's margin goes
   through the box's own tap gesture (`focused = true`). The UI test taps the field's centre, the first road.
5. **One more listener.** The message line's overlay window hears the keyboard's frame and writes its own model
   (`MobileMessageLineController.adoptKeyboard`), so its small view runs again too. It is not counted.

#### Seen on the way, not this unit's

**The phone's Release builds carry code-coverage counters.** For a device, `xcodebuild … -scheme VariorumMobile
-configuration Release -showBuildSettings` answers `CLANG_COVERAGE_MAPPING = YES`; this unit's own Release build for
the simulator was compiled with `-profile-generate`. The build kept for her phone (`~/dev/variorum-builds/vm-260-a8c0a49ad`) has the counters in it (18,266 of them, a
`__llvm_prf_cnts` section), and so has the phone build kept under `1.7-157caa289`. Every Swift function in such a
build adds to a counter each time it runs. What that costs is not measured, and it is not a cause named for either
lag; it is a condition of every number taken on her phone, the 2026-11-24 baseline perhaps included (its build was
not looked at). Likely cause, not proven: the scheme makes its own test plan, whose coverage is on. The Mac's archive
was not checked. Nothing was changed.

#### The run, in order (for the stage turn)

From `App/Variorum/` in this worktree. The products are built (`DerivedData/vm-296-s`); no build is needed unless the
tree moves. Suites are named by type.

```sh
UDID=$(xcrun simctl list devices | sed -n 's/.*vm-296-capture (\([0-9A-F-]*\)).*/\1/p'); echo "$UDID"
P=DerivedData/vm-296-s/Build/Products
XM=$P/VariorumMobile_VariorumMobile_iphonesimulator27.1-arm64.xctestrun
XU=$P/TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64.xctestrun
E=DerivedData/vm-296-s-evidence;  SCREENS=../../notes/plans/vm-296-screens;  DEST="platform=iOS Simulator,id=$UDID"

# 1 — boot, quiet the crash-looping daemon, arm accessibility, settle five minutes (under the claim)
xcrun simctl boot "$UDID" && xcrun simctl bootstatus "$UDID" -b
xcrun simctl spawn "$UDID" launchctl disable system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" launchctl bootout system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" defaults write com.apple.Accessibility ApplicationAccessibilityEnabled -bool true
sleep 300; uptime          # a load in double figures: wait, do not start step 3

# 2 — the hosted counts (counts only: no quiet window needed)
TEST_RUNNER_VM296_TAP=1 ../../Tools/hosted-run --targeted --evidence $E/hosted --expect-at-least 1 \
  -- xcodebuild test-without-building -xctestrun "$XM" -destination "$DEST" \
     -only-testing:VariorumMobileTests/MobileCaptureBoxTapTests

# 3 — the real keyboard: counts AND TIMES (THIS ONE NEEDS THE QUIET WINDOW)
../../Tools/hosted-run --targeted --evidence $E/ui --expect-at-least 1 \
  -- xcodebuild test-without-building -xctestrun "$XU" -destination "$DEST" \
     -only-testing:VariorumMobileUITests/MobileCaptureBoxTapUITests

# 4 — one tap, recorded (after step 3, whose launch has passed the fresh library's once-shown cards)
mkdir -p $SCREENS/tap
xcrun simctl io "$UDID" recordVideo --codec=h264 --force $SCREENS/tap.mp4 & REC=$!
sleep 2
../../Tools/hosted-run --targeted --evidence $E/clip --expect-at-least 1 \
  -- xcodebuild test-without-building -xctestrun "$XU" -destination "$DEST" \
     -only-testing:VariorumMobileUITests/MobileCaptureBoxTapClipUITests
kill -INT $REC; wait $REC

# 5 — down, before the release
xcrun simctl shutdown "$UDID"

# 6 — no stage needed: the lines, and the frames that changed, each with its time in the recording
grep -h 'VM296-TAP|' $E/hosted/console.log $E/ui/console.log $E/clip/console.log
ffmpeg -v info -y -i $SCREENS/tap.mp4 -vf "mpdecimate=hi=256:lo=128:frac=0.001,showinfo" -fps_mode vfr \
  $SCREENS/tap/%04d.png 2> $SCREENS/tap/frames.log
```

- **Order matters twice.** The hosted test attaches the simulator's hardware keyboard and the UI tests detach it, so
  2 comes before 3. A fresh library shows its once-only words card at the first launch, so 4 never goes first: the
  recording would hold it.
- **For the size of the claim:** the five-minute settle, then the tests' own fixed waits (about half a minute in step
  2, about two minutes in step 3, about half a minute in step 4) plus each launch; and room for one fresh boot, its
  settle and one retry if a launch executes 0 tests.
- If a UI run's lines are not in its `console.log`, each tap's line is an attachment in its bundle:
  `xcrun xcresulttool export attachments --path $E/ui/result.xcresult --output-path $E/ui/attachments`.
- **The library is a fresh, empty one** (no books, no notes), because the UI test writes nothing. The counts should
  not depend on it; the times may. For a shelf with a book on it, run
  `VariorumMobileUITests/MobileKeyboardRevealUITests` first on this device (it makes the pocket guide).

**What the first reading has to settle before any number is believed** (each PENDING):

1. The probe's element is found and decodes (else step 3 stops at its first reading and says so).
2. The finger's clock is the app's: `touchDownHandled` is a small positive number of milliseconds.
3. The untouched lines are 0. If something counts by itself, it is in every tap's count too.
4. The stand-in reached the layout, and the bar's foot stands at its keyboard's top.
5. The hosted counts and the UI counts agree, site by site. Where they differ the UI test is right, and the
   stand-in's two constants (`announcedAfter`, `length`) move to the gaps the UI test reads before anything is
   asserted on it.

**The frame table** (item 4) is written here in the stage turn, from the last rise in the recording.

#### The Open arm: what was added

- **The probe** (`Features/Perf/MobileTapProbe.swift`). A record now also holds the keyboard told to leave and gone;
  every keyboard notice in order (one sent away and called back posts each more than once); the app's own spans for
  the box, the filing, Open to the words, Open to the keyboard, and last build to the words, read from its recorder;
  and the editors the app counted built.
- **One counted site, `noteScreen`,** one line in `MobileShellView.destination(_:in:)`. `shellPages` does not say it:
  the navigation stack asks for a note's screen when it chooses, so the shell's closure running is not the screen being
  made. The editors the app counts itself are the check: the two numbers should be the same.
- **The main thread's holds,** for the UI tests only. This is not in the brief's list; it is added because two of the
  trace's candidates look the same without it. "No rebuild until about 600 ms" fits a main thread that is held
  (candidate 2) and one that is idle while the system animates (candidate 1), and a keyboard can go on moving on screen
  in both. A run-loop observer notes each stretch of a frame or more in which the main thread did not come to rest. It
  wakes nothing.
- **The UI tests** (`VariorumMobileUITests/MobileCaptureBoxOpenUITests.swift`): `MobileCaptureBoxOpenUITests` (eleven
  Opens: the launch's first apart, then five with the keyboard up and five with it put away, turn about) and
  `MobileCaptureBoxOpenClipUITests` (two Opens; the last one in the recording is the one to read). One note an Open,
  nothing else written.
- **The press and the words are the app's own marks, placed by arithmetic.** The app's "Open → keyboard up" ends at the
  same notice the probe hears, so the press is that long before it, and the words are "Open → note on screen" after the
  press. A line per leg checks this against a third span and should read near 0.
- **Shared with the tap's tests:** `CaptureBoxTapCase` opened to the second file; the tap's `appSpanMS` became one entry
  of `appSpans`; an empty series now prints `none`, never a 0; a tap's timeline line also carries the notices, the holds
  and the app's spans. What the tap test does to the app is unchanged.

**The keyboard put away first (the trace's group F) needs no new app code, by reading.** Nothing in the app sets how a
scroll treats the keyboard, so the book list has the system's default, and on losing the caret the box folds to one line
with its words and its open door still there. The test drags on the book list; if the keyboard stays it opens and closes
Settings; if it still stays, the leg prints `NOT REACHED` and is left out. Which one works is PENDING the run.

#### The Open arm's run, in order (after part one's step 4, before its step 5)

The build, when builds are free (one at a time, from `App/Variorum/`):

```sh
for scheme in TK2SpikeUITests VariorumMobile; do   # the hosted scheme last: the other takes its tests out of the app
  taskpolicy -b xcodebuild build-for-testing -project Variorum.xcodeproj -scheme $scheme -configuration Debug \
    -destination "generic/platform=iOS Simulator" -derivedDataPath DerivedData/vm-296-s ARCHS=arm64 -jobs 4 \
    > DerivedData/vm-296-s/bft-$scheme.log 2>&1
  grep -E "error:|\*\* TEST BUILD" DerivedData/vm-296-s/bft-$scheme.log
done
```

Then, under the claim, with part one's variables:

```sh
# 0 — once, before step 3: XCTest's own screen recording off for every UI run. It is on by default, so it would run
#     beside what is timed, and a run that fails would keep the launch, words card included.
XQ=${XU%.xctestrun}-quiet.xctestrun; cp "$XU" "$XQ"
plutil -replace TestConfigurations.0.TestTargets.0.SystemAttachmentLifetime -string keepNever "$XQ"; XU=$XQ

# 4a — the Open: counts AND TIMES (THE QUIET WINDOW)
uptime
../../Tools/hosted-run --targeted --evidence $E/open --expect-at-least 1 \
  -- xcodebuild test-without-building -xctestrun "$XU" -destination "$DEST" \
     -only-testing:VariorumMobileUITests/MobileCaptureBoxOpenUITests
uptime

# 4b — one Open, recorded
mkdir -p $SCREENS/open
xcrun simctl io "$UDID" recordVideo --codec=h264 --force $SCREENS/open.mp4 & REC=$!
sleep 2
../../Tools/hosted-run --targeted --evidence $E/open-clip --expect-at-least 1 \
  -- xcodebuild test-without-building -xctestrun "$XU" -destination "$DEST" \
     -only-testing:VariorumMobileUITests/MobileCaptureBoxOpenClipUITests
kill -INT $REC; wait $REC

# then part one's step 5: down, before the release

# 6a — no stage needed: the lines, and the frames that changed (the last Open in the recording is the one to read)
grep -h 'VM296-TAP|' $E/open/console.log $E/open-clip/console.log
ffmpeg -v info -y -i $SCREENS/open.mp4 -vf "mpdecimate=hi=256:lo=128:frac=0.001,showinfo" -fps_mode vfr \
  $SCREENS/open/%04d.png 2> $SCREENS/open/frames.log
```

- **For the size of the claim:** step 4a is eleven Opens with about 13 s of fixed waits each, so four to six minutes with
  its launch; step 4b about a minute and a half. If the time is short the Open arm is dropped whole.
- **What the first Open reading has to settle before its numbers are believed** (each PENDING): the check line reads near
  0; `noteScreen` and the editors the app counted agree; the box's keyboard is told to leave once and the note's is up
  after it; which way put the keyboard away, or that none did.

#### The first readings (2026-12-24)

**Not done, or not settled, first.** The hosted counts are not believed (check 5). The box has no clean control to stand
beside. No Open was made with the keyboard away. The Open was not recorded (dropped this turn at the orchestrator's word),
so there is no Open frame table. What the main thread does in the Open's long hold is not seen by this instrument.

**The conditions.** A simulator of an iPhone 17 Pro on iOS 27.0, a Debug build, a fresh library that gained seven notes. One
boot, clean. **No time below is her phone's.** The instrument's own cost (the counts, and the run-loop watch) is in every
time.

| Run | From, to | Load, one minute, before and after | Its own result |
|---|---|---|---|
| Step 2, hosted | 04:29:05, 04:29:46 | not timed | `Test run with 1 test in 1 suite failed after 25.715 seconds with 2 issues.` RED by its own check |
| Step 3, first time | 04:30:35, 04:34:20 | 5.39 (6.31 by the stage holder at 04:30:01), 12.25 | `Executed 1 test, with 1 failure (0 unexpected) in 215.761 (215.808) seconds` RED at the control's first tap |
| Step 4, the recorded tap | 04:35:10, 04:36:23 | not timed | `Executed 1 test, with 0 failures (0 unexpected) in 64.966 (64.972) seconds` GREEN |
| Step 3, whole | 04:37:49, 04:43:32 | 4.79 (7.38 by the orchestrator at 04:37:14), 7.86 | `Executed 1 test, with 0 failures (0 unexpected) in 337.609 (337.615) seconds` GREEN |
| Step 4a, the Open | 04:43:32, 04:47:47 | 7.86, 2.59 | `Executed 1 test, with 0 failures (0 unexpected) in 248.007 (248.012) seconds` GREEN |

**Which times are spoiled** (the stage holder's samples, every five seconds; another session's tests ran in the stretch).
Spoiled: 04:30:27 to about 04:34; 04:40:08 to about 04:44; 04:45:23 to 04:46:33. Clean: 04:38 to 04:40:08; about 04:44 to
04:45:23; 04:46:33 to 04:47:45. Each reading's own clock time, taken from the test's step times:

- First keyboard 04:38:26 clean. Box taps 04:38:46, 04:39:06, 04:39:26, 04:39:47 clean; 04:40:07 on the edge, counted
  spoiled; 04:40:27, 04:40:47 spoiled. Control taps 04:41:09 to 04:43:12, **all seven spoiled**.
- First Open 04:44:15 clean. Opens with the keyboard up: 04:44:46 clean, 04:45:58 and 04:46:29 spoiled, 04:47:00 and
  04:47:31 clean. The one where the keyboard would not go: 04:45:27 spoiled.

Counts and behaviour stand in every window. Every time is given twice: over all readings, then over the clean ones.

**The five checks**

| # | Asked | Seen |
|---|---|---|
| 1 | The probe is found and decodes | YES, in every reading |
| 2 | The finger's clock is the app's | YES: down to handled 1.8 to 6.1 ms in all 22 records |
| 3 | The untouched lines are 0 | YES: 0 at all eight sites in 3 s; 0 in 1 s in both hosted arms |
| 4 | The stand-in reached the layout, the bar's foot at its top | YES (538 and 538), **but not alone**: a real keyboard rose with it in all ten taps, and the test failed itself on that |
| 5 | The hosted counts and the UI counts agree | **NO.** Shell body, page building, each page, split, box: UI 2, 3, 3, 4, 5; hosted 3, 4, 4, 6, 6 at once and 2, 4, 4, 6, 6 animated. The extra pass is the second keyboard's (the pages are built first at 484, the real one's, then at 476, the stand-in's). **The hosted counts are not used.** Attaching the hardware keyboard from inside the test's app did not keep the real one down. When that is mended the stand-in's constants move too: 20 ms to about 70, and 250 ms to about 396 |

**The tap: what it sets off.** The same in every one of 18 taps on the box (both runs' first and seven, and the clip's
two), and in all eight on the control, from the caret to rest:

| | Shell body | Page building | Starred, Bookcase, Library bodies | Shelf's split | Box body | Runs over by (after the finger's down) |
|---|---|---|---|---|---|---|
| The box | 2 | 3 | 3, 3, 3 | 4 | 5 | 187 ms, 178 to 194 (clean 187, 178 to 193) |
| The control (Library's search) | 2 | 3 | 3, 3, 4 | 3 | 3 | 168 ms, 163 to 217 (none clean) |

All three pages are built three times for one tap: once when the keyboard's room is taken away, twice for the floor's two
state writes, as §10.2 read it in the code. The control sets off the same three. The box adds one split and two runs of
its own body. All of it falls before the keyboard has begun to show much: nothing counted runs during the last 380 ms of
the rise.

**The tap: the times** (ms, median and range; simulator)

| | Box, all 7 | Box, the 4 clean | Control, all 7 | Control, clean | The launch's first (1, clean) |
|---|---|---|---|---|---|
| Finger down to caret | 101.0 (94.3 to 104.4) | 97.4 (94.3 to 101.1) | 79.7 (75.1 to 96.4) | none | 177.1 |
| Finger up to caret | 34.3 (27.6 to 37.7) | 30.7 (27.6 to 34.4) | 13.0 (8.4 to 29.7) | none | 110.4 |
| Caret to keyboard announced | 70.0 (63.1 to 72.6) | 70.8 (68.1 to 72.6) | 79.7 (75.4 to 96.2) | none | 144.1 |
| Announced to up | 396.3 (0.3 to 403.7) | 396.2 (395.3 to 400.3) | 400.3 (392.8 to 410.1) | none | 401.5 |
| Caret to keyboard up | 468.4 (63.4 to 471.3) | 468.0 (465.3 to 468.9) | 483.1 (468.2 to 496.5) | none | 545.6 |
| The app's own span for it | 457.4 (455.1 to 461.3), n 6 | 456.5 (455.1 to 458.0) | it has none | none | 520.0 |
| The main thread's longest hold in the tap | 113.5 (106.9 to 124.5) | 113.2 (109.7 to 124.5) | 109.2 (72.7 to 142.9) | none | 300.4 |

- XCTest's finger is down for 66.7 ms in every tap; that is inside the first row.
- **Tap 5 is odd:** its keyboard was announced and up in the same moment, twice over, and the app's own span took nothing.
  The app starts no span when it believes a keyboard is already up. Not looked into. It is in the "all 7" columns.

**The Open, the keyboard up at the press** (ms from the press; simulator)

| | All 5 | The 3 clean | The launch's first (1, clean) |
|---|---|---|---|
| The box's keyboard told to leave | 41.0 (38.0 to 43.9) | 42.1 (41.0 to 43.9) | 52.6 |
| The note's screen first built | 44.9 (42.0 to 48.3) | 45.8 (44.9 to 48.3) | 71.9 |
| …built the second time | 75.6 (65.6 to 81.1) | 66.1 (65.6 to 75.6) | 226.6 |
| **Nothing counted runs, for** | 606.7 (592.8 to 610.3) | 607.1 (606.7 to 610.3) | 636.1 |
| …built the third time | 693.3 (680.4 to 702.4) | 697.8 (693.3 to 702.4) | 947.1 |
| The box's keyboard gone | 701.9 (685.4 to 708.8) | 706.2 (701.9 to 708.8) | 956.2 |
| …built the fourth time, the last | 710.6 (691.4 to 716.8) | 714.7 (710.6 to 716.8) | 964.4 |
| The note's caret; its keyboard announced with it | 746.4 (717.7 to 750.9) | 750.6 (746.4 to 750.9) | 1074.6 |
| Her words on screen (the app's own mark) | 750.2 (733.5 to 757.5) | 754.9 (750.2 to 757.5) | 1078.0 |
| The note's keyboard up (the app's own mark) | 1266.2 (1225.4 to 1270.2) | 1267.4 (1266.2 to 1270.2) | 1592.0 |
| **The main thread's long hold: it begins** | 77.0 (66.7 to 87.3) | 67.4 (66.7 to 77.0) | 207.2 |
| **…and lasts** | 699.7 (646.5 to 706.2) | 705.1 (699.7 to 706.2) | 886.9 |
| The filing (the app's own) | 3.0 (2.5 to 3.8) | 3.4 (3.0 to 3.8) | 7.4 |

The two clocks' check read 0.0 in all five and 0.1 in the first. `noteScreen` and the editors the app counted agree: **four
an Open, every time.** From the press to rest: shell body 3, page building 6, split 8, box 9.

**What these readings say about the trace's candidates** (`vm-296-open-trace.md` §7.1; the simulator only)
- **The main thread is not idle in the wait.** It comes to rest for a moment once or twice soon after the press, then not
  again until after her words show. So the wait is not an idle main thread that an animation will wake.
- **The hold does not begin in the turn that drops the caret and asks for the note** (candidate 2 as written): that turn is
  over, and the note's screen has been built, before it starts. It ends 16 to 25 ms after her words (the clean three), and
  the box's keyboard is reported gone inside it, about 50 ms before the words.
- **The rebuilds do not fill it** (candidate 3): the second is made just before it begins, the third and fourth in its last 80 ms, none in the 600 between.
- **Candidate 4 is open again.** The trace set the note's caret call aside because the app's short span, last build to
  words, is at most 83 ms on her phone. Here the third and fourth builds come at the hold's end, and the fourth is at a
  height (432) that only the note's own keyboard makes, the one with the 52 pt bar. The note asks for that keyboard only
  after its words are in the page. So, by inference, the caret call had begun before the last build, and the short span
  starts inside that call and cannot bound it. When the call began is not seen.
- **The shell is resized once for each movement of a keyboard here, not once a frame:** four editors an Open. Her phone's
  38 a note are not explained by this reading.

**What stands and what does not**
- *The box alone:* stands, four clean taps within 4 ms of each other from the caret on.
- *The box against the control:* **does not stand as times.** The control has no clean reading. (Over all readings the box
  is no slower from the caret to the keyboard, and about 21 ms slower from the finger's lift to the caret.) As counts it
  stands. The repeat that would settle it is the whole tap suite, `MobileCaptureBoxTapUITests`, 5 min 43 s as run, so that
  both are read in one stretch.
- *An Open with the keyboard up:* stands alone, three clean Opens within 8 ms of each other at the words.
- *An Open with the keyboard up against one with it away:* **does not exist, and a repeat of this suite would not make it.**
  A drag on the book list left the keyboard up; so did Settings, opened and closed. The trace's group F needs another way,
  on the simulator, and her phone's sitting should not count on the gear.

**The recorded tap, frame by frame** (04:36; times from the first frame that shows the caret; 29 frames changed in 457 ms)

| Stretch | The box | The books | The bar |
|---|---|---|---|
| Before | One line in its dashed frame, just over the bar | The two lines of the empty shelf, + New Book, today's entry | At the screen's foot |
| 0 ms | The caret appears in the one line | Unchanged | Unchanged |
| 68 ms | **The dashed frame is gone at once.** The hint and the caret stay where they were, with nothing round them | A band of the bar's colour, empty, jumps in across the middle of the page, where the bar will end | Starts up, the keyboard under it |
| 73 to 93 ms | The hint stands still | Unchanged, the empty band with them | Rising toward the hint |
| 112 to 132 ms | **The bar runs over the hint:** its words and the hint's are drawn on top of each other; the hint moves up in steps and is caught again | Unchanged | Rising with the keyboard |
| 153 ms | The hint is above the bar, in the white below the band | Unchanged | Rising |
| 167 ms | **The hint and the caret are nowhere** | Unchanged | Rising |
| 185 ms | A flat dashed frame, less than a line high, appears above the band with the hint falling out of its foot | Unchanged | Nearly at the band |
| 202 to 285 ms | The frame grows upward, the hint at its top | **Covered as it grows:** today's entry first, then + New Book, cut through as it passes | Meets the band |
| 303 ms | Full size | Only the two lines are left | Closing on its place |
| 318 to 457 ms | Still | Still | The bar and the keyboard settle the last few points |

After that only the caret blinks. The frames are local (`notes/plans/vm-296-screens/tap-rise/`). Step 6's first command
wrote fewer pictures than it logged, so a picture's number was not its frame's; the rise was taken again with
`-fps_mode passthrough`.

**Seen on the way, not this unit's.** In the first run the Library's search, left by the Bookcase door with its keyboard up
and come back to by the Library door, had the keyboard up again and kept it for the four seconds the test waited. The
search's own code gives its caret up when its page is hidden. Whether the keyboard stood over the Bookcase in between was
not read.

**Mended in the turn:** the hosted scheme is built last (the UI scheme's build takes the hosted tests out of the app; found
as "missing test product", relinked in 38 s, nothing recompiled); the control's taps end with the search's own return key
(`9cc0922b7`), and the control can be run alone as `MobileLibrarySearchTapUITests`.

**What would settle the hold, on the simulator.** One Debug line in `MobileTiming.noteRendered()` (`Features/Perf`, inside
the edge): the note calls it when its words are in the page, just before it asks for the caret, so it would cut the hold
in two. Not added: it is not in the brief.

**The lines, verbatim.** The times, the caret-to-rest and press-to-rest counts, one tap and one Open whole; every other
line, all five runs, is in `notes/plans/fixes/vm-296-first-readings.txt`.

```
VM296-TAP|ui|first|finger down to handled|n=1|median=6.1|min=6.1|max=6.1|ms
VM296-TAP|ui|first|finger down to caret|n=1|median=177.1|min=177.1|max=177.1|ms
VM296-TAP|ui|first|finger up to caret|n=1|median=110.4|min=110.4|max=110.4|ms
VM296-TAP|ui|first|caret to keyboard announced|n=1|median=144.1|min=144.1|max=144.1|ms
VM296-TAP|ui|first|caret to keyboard up|n=1|median=545.6|min=545.6|max=545.6|ms
VM296-TAP|ui|first|keyboard up to the last run|n=1|median=0.0|min=0.0|max=0.0|ms
VM296-TAP|ui|first|the app's own box-to-keyboard span|n=1|median=520.0|min=520.0|max=520.0|ms
VM296-TAP|ui|first|boxBody caret-to-rest|n=1|median=5|min=5|max=5|count
VM296-TAP|ui|first|libraryBody caret-to-rest|n=1|median=3|min=3|max=3|count
VM296-TAP|ui|first|noteScreen caret-to-rest|n=1|median=0|min=0|max=0|count
VM296-TAP|ui|first|shelfBody caret-to-rest|n=1|median=3|min=3|max=3|count
VM296-TAP|ui|first|shelfSplit caret-to-rest|n=1|median=4|min=4|max=4|count
VM296-TAP|ui|first|shellBody caret-to-rest|n=1|median=2|min=2|max=2|count
VM296-TAP|ui|first|shellPages caret-to-rest|n=1|median=3|min=3|max=3|count
VM296-TAP|ui|first|starredBody caret-to-rest|n=1|median=3|min=3|max=3|count
VM296-TAP|ui|box|finger down to handled|n=7|median=2.1|min=1.9|max=3.8|ms
VM296-TAP|ui|box|finger down to caret|n=7|median=101.0|min=94.3|max=104.4|ms
VM296-TAP|ui|box|finger up to caret|n=7|median=34.3|min=27.7|max=37.7|ms
VM296-TAP|ui|box|caret to keyboard announced|n=7|median=70.0|min=63.2|max=72.6|ms
VM296-TAP|ui|box|caret to keyboard up|n=7|median=468.3|min=63.5|max=471.3|ms
VM296-TAP|ui|box|keyboard up to the last run|n=7|median=0.0|min=0.0|max=19.2|ms
VM296-TAP|ui|box|the app's own box-to-keyboard span|n=6|median=457.4|min=455.1|max=461.3|ms
VM296-TAP|ui|box|boxBody caret-to-rest|n=7|median=5|min=5|max=5|count
VM296-TAP|ui|box|libraryBody caret-to-rest|n=7|median=3|min=3|max=3|count
VM296-TAP|ui|box|noteScreen caret-to-rest|n=7|median=0|min=0|max=0|count
VM296-TAP|ui|box|shelfBody caret-to-rest|n=7|median=3|min=3|max=3|count
VM296-TAP|ui|box|shelfSplit caret-to-rest|n=7|median=4|min=4|max=4|count
VM296-TAP|ui|box|shellBody caret-to-rest|n=7|median=2|min=2|max=2|count
VM296-TAP|ui|box|shellPages caret-to-rest|n=7|median=3|min=3|max=3|count
VM296-TAP|ui|box|starredBody caret-to-rest|n=7|median=3|min=3|max=3|count
VM296-TAP|ui|search|finger down to handled|n=7|median=2.0|min=1.9|max=2.3|ms
VM296-TAP|ui|search|finger down to caret|n=7|median=79.7|min=75.1|max=96.4|ms
VM296-TAP|ui|search|finger up to caret|n=7|median=13.0|min=8.4|max=29.7|ms
VM296-TAP|ui|search|caret to keyboard announced|n=7|median=79.7|min=75.4|max=96.2|ms
VM296-TAP|ui|search|caret to keyboard up|n=7|median=483.0|min=468.2|max=496.5|ms
VM296-TAP|ui|search|keyboard up to the last run|n=7|median=0.0|min=0.0|max=0.0|ms
VM296-TAP|ui|search|boxBody caret-to-rest|n=7|median=3|min=3|max=3|count
VM296-TAP|ui|search|libraryBody caret-to-rest|n=7|median=4|min=4|max=4|count
VM296-TAP|ui|search|noteScreen caret-to-rest|n=7|median=0|min=0|max=0|count
VM296-TAP|ui|search|shelfBody caret-to-rest|n=7|median=3|min=3|max=3|count
VM296-TAP|ui|search|shelfSplit caret-to-rest|n=7|median=3|min=3|max=3|count
VM296-TAP|ui|search|shellBody caret-to-rest|n=7|median=2|min=2|max=2|count
VM296-TAP|ui|search|shellPages caret-to-rest|n=7|median=3|min=3|max=3|count
VM296-TAP|ui|search|starredBody caret-to-rest|n=7|median=3|min=3|max=3|count
VM296-TAP|ui|box|timeline|tap=1|touchDown 0.0, touchDownHandled 2.2, touchUp 66.7, caret 101.1, keyboardWillShow 171.1, keyboardDidShow 566.4|111.1 boxBody, 111.4 shelfSplit(586), 111.5 boxBody, 158.7 shellPages(484), 159.2 libraryBody, 160.1 shelfBody, 160.4 shelfSplit(292), 160.5 boxBody, 161.6 starredBody, 180.8 shellBody, 181.1 shellPages(484), 181.5 libraryBody, 182.4 shelfBody, 182.8 shelfSplit(292), 182.8 boxBody, 183.3 starredBody, 186.1 shellBody, 186.3 shellPages(484), 186.7 libraryBody, 187.4 shelfBody, 187.7 shelfSplit(292), 187.7 boxBody, 188.3 starredBody|keyboard: 171.1 keyboardWillShow(top 546), 566.4 keyboardDidShow(top 546)|held, start+length: 83.8+111.9, 560.8+21.7, 4146.9+17.7|the app's own: boxTapToKeyboard 455.1|editors built 0
VM296-TAP|ui|open-first|placed|open=1|ms from the press|the box's keyboard told to leave 52.6|gone 956.2|words 1078.0|the note's caret 1074.6|its keyboard announced 1074.4|up 1592.0|the note's screen built at 71.9 226.6 947.1 964.4
VM296-TAP|ui|open-keyboard-up|placed|open=1|ms from the press|the box's keyboard told to leave 44.0|gone 708.8|words 757.5|the note's caret 750.7|its keyboard announced 750.5|up 1267.4|the note's screen built at 48.3 75.6 702.4 716.8
VM296-TAP|ui|open-keyboard-away|put away|open=1|NOT REACHED: the keyboard stayed up
VM296-TAP|ui|open-keyboard-away-NOT-REACHED|placed|open=1|ms from the press|the box's keyboard told to leave 42.2|gone 702.7|words 744.3|the note's caret 740.6|its keyboard announced 740.4|up 1257.5|the note's screen built at 46.5 68.6 697.1 709.9
VM296-TAP|ui|open-keyboard-up|placed|open=2|ms from the press|the box's keyboard told to leave 39.7|gone 692.9|words 733.5|the note's caret 730.4|its keyboard announced 730.2|up 1248.1|the note's screen built at 44.1 80.5 687.9 699.3
VM296-TAP|ui|open-keyboard-up|placed|open=3|ms from the press|the box's keyboard told to leave 38.0|gone 685.4|words 734.6|the note's caret 717.7|its keyboard announced 717.5|up 1225.4|the note's screen built at 42.0 81.0 680.4 691.3
VM296-TAP|ui|open-keyboard-up|placed|open=4|ms from the press|the box's keyboard told to leave 41.0|gone 706.3|words 754.9|the note's caret 751.0|its keyboard announced 750.8|up 1270.2|the note's screen built at 45.0 66.1 697.9 714.7
VM296-TAP|ui|open-keyboard-up|placed|open=5|ms from the press|the box's keyboard told to leave 42.2|gone 701.9|words 750.2|the note's caret 746.5|its keyboard announced 746.3|up 1266.2|the note's screen built at 45.9 65.7 693.4 710.7
VM296-TAP|ui|open-keyboard-up|finger up to the press taken|n=5|median=8.4|min=5.6|max=17.2|ms
VM296-TAP|ui|open-keyboard-up|press to the box's keyboard told to leave|n=5|median=41.0|min=38.0|max=44.0|ms
VM296-TAP|ui|open-keyboard-up|press to the box's keyboard gone|n=5|median=701.9|min=685.4|max=708.8|ms
VM296-TAP|ui|open-keyboard-up|press to the note's screen first built|n=5|median=45.0|min=42.0|max=48.3|ms
VM296-TAP|ui|open-keyboard-up|press to the note's screen last built before the words|n=5|median=710.7|min=691.3|max=716.8|ms
VM296-TAP|ui|open-keyboard-up|press to the words|n=5|median=750.2|min=733.5|max=757.5|ms
VM296-TAP|ui|open-keyboard-up|press to the note's caret|n=5|median=746.5|min=717.7|max=751.0|ms
VM296-TAP|ui|open-keyboard-up|press to the note's keyboard announced|n=5|median=746.3|min=717.5|max=750.8|ms
VM296-TAP|ui|open-keyboard-up|press to the note's keyboard up|n=5|median=1266.2|min=1225.4|max=1270.2|ms
VM296-TAP|ui|open-keyboard-up|the app's own filing|n=5|median=3.0|min=2.5|max=3.8|ms
VM296-TAP|ui|open-keyboard-up|the app's own last build to the words|n=5|median=40.1|min=34.1|max=43.3|ms
VM296-TAP|ui|open-keyboard-up|CHECK that span less the probe's|n=5|median=-0.0|min=-0.0|max=-0.0|ms
VM296-TAP|ui|open-keyboard-up|the main thread's longest hold, press to words|n=5|median=680.5|min=646.5|max=687.5|ms
VM296-TAP|ui|open-keyboard-up|the main thread's holds together, press to words|n=5|median=731.8|min=726.1|max=753.9|ms
VM296-TAP|ui|open-keyboard-up|the main thread's longest hold, words to keyboard up|n=5|median=16.5|min=5.1|max=24.6|ms
VM296-TAP|ui|open-keyboard-up|editors the app counted built|n=5|median=4|min=4|max=4|count
VM296-TAP|ui|open-keyboard-up|boxBody press-to-rest|n=5|median=9|min=9|max=9|count
VM296-TAP|ui|open-keyboard-up|libraryBody press-to-rest|n=5|median=6|min=6|max=6|count
VM296-TAP|ui|open-keyboard-up|noteScreen press-to-rest|n=5|median=4|min=4|max=4|count
VM296-TAP|ui|open-keyboard-up|noteScreen press-to-words|n=5|median=4|min=4|max=4|count
VM296-TAP|ui|open-keyboard-up|noteScreen words-to-keyboard-up|n=5|median=0|min=0|max=0|count
VM296-TAP|ui|open-keyboard-up|noteScreen after|n=5|median=0|min=0|max=0|count
VM296-TAP|ui|open-keyboard-up|noteScreen while the box's keyboard leaves|n=5|median=3|min=3|max=3|count
VM296-TAP|ui|open-keyboard-up|noteScreen while the note's keyboard rises|n=5|median=0|min=0|max=0|count
VM296-TAP|ui|open-keyboard-up|shelfBody press-to-rest|n=5|median=6|min=6|max=6|count
VM296-TAP|ui|open-keyboard-up|shelfSplit press-to-rest|n=5|median=8|min=8|max=8|count
VM296-TAP|ui|open-keyboard-up|shellBody press-to-rest|n=5|median=3|min=3|max=3|count
VM296-TAP|ui|open-keyboard-up|shellPages press-to-rest|n=5|median=6|min=6|max=6|count
VM296-TAP|ui|open-keyboard-up|starredBody press-to-rest|n=5|median=6|min=6|max=6|count
VM296-TAP|ui|open-keyboard-up|timeline|tap=1|touchDown 0.0, touchDownHandled 2.1, touchUp 66.7, keyboardWillHide 119.0, keyboardDidHide 783.9, keyboardWillShow 824.3, caret 825.7, keyboardDidShow 1342.5|78.8 shelfSplit(84), 79.0 boxBody, 88.4 boxBody, 88.8 shellBody, 89.1 shellPages(484), 89.4 libraryBody, 90.2 shelfBody, 90.5 shelfSplit(84), 90.6 boxBody, 91.3 starredBody, 108.8 shellPages(778), 109.2 libraryBody, 110.0 shelfBody, 110.3 shelfSplit(84), 110.4 boxBody, 110.9 starredBody, 123.4 noteScreen, 136.8 shellBody, 137.0 shellPages(778), 137.4 libraryBody, 138.2 shelfBody, 138.6 shelfSplit(84), 138.6 boxBody, 139.4 starredBody, 143.8 shellBody, 144.0 shellPages(778), 144.3 libraryBody, 145.2 shelfBody, 145.5 shelfSplit(84), 145.6 boxBody, 146.3 starredBody, 150.7 noteScreen, 163.2 boxBody, 770.3 shellPages(484), 771.0 libraryBody, 771.9 shelfBody, 772.2 shelfSplit(84), 772.2 boxBody, 772.9 starredBody, 777.5 noteScreen, 786.1 shellPages(432), 786.5 libraryBody, 787.3 shelfBody, 787.6 shelfSplit(84), 787.6 boxBody, 788.1 starredBody, 791.9 noteScreen, 865.1 shelfSplit(84)|keyboard: 119.0 keyboardWillHide(top 874), 783.9 keyboardDidHide(top 546), 824.3 keyboardWillShow(top 494), 825.5 keyboardWillShow(top 494), 1342.5 keyboardDidShow(top 494), 1356.3 keyboardDidShow(top 494)|held, start+length: 78.6+54.4, 133.1+19.0, 152.1+705.1, 1328.5+28.8|the app's own: boxFile 3.0, boxOpenToKeyboard 1267.4, boxOpenToNote 757.5, noteOpenToScreen 40.7|editors built 4
```

#### Part three: the two additions

- **The mark** (`MobileTiming.noteRendered()`, `Features/Perf/MobileTiming.swift`; `Moment.noteWordsInPage` in the probe).
  The note calls it when its words are in its text view. By the code nothing waits between that call and
  `becomeFirstResponder()`: both are in the one turn of `loadLive` and `arrive`. So "the words in the page to the note's
  caret" is the caret call, as near as this instrument sees it. The test prints it in each Open's `placed` line and as three
  more series: press to the words in the page; the words in the page to the note's caret; the main thread's holds on
  either side of the mark.
- **The keyboard put away** (`TapKeyboardAway`, `Features/Perf/MobileTapProbe.swift`). An element that draws nothing, at the
  page's left edge above any keyboard, in the app's window only when the launch has `VARIORUM_TAP_PROBE`. Pressed, it calls
  the window's `endEditing(false)`. It does not touch the box, its model or the shell. The press is a touch, so it begins a
  record of its own; the Open's record begins at the open door's press, as before.
- **The leg** (`open-keyboard-away` in `MobileCaptureBoxOpenUITests`). The drag on the books and the visit to Settings are
  gone: the first turn showed that neither puts the keyboard away. The box is looked at before the press and after it. The leg
  goes on only when the keyboard is gone, the room the shelf gives the box is smaller than it was (the app's own split), the
  words are the same and the open door can be pressed. Otherwise it prints `NOT REACHED, left out` with what it saw, a page
  change files the box, and the leg is not tried again. The first one keeps a picture of the folded box in the result bundle.

**Is the leg expected to work? Yes, on two grounds.** (1) `MobileShelfLayoutTests` mounts the real shelf, gives the box's
field the caret, takes it away with `resignFirstResponder()`, and asserts that the model lets go and the box is back at its
resting height, within a point. Ending the window's editing asks the same of the same field. (2) By the code losing the caret
files nothing: the filing is called by a page change, a push off the shelf, a wing change, the app leaving, and the open press
itself. **What could still differ** (the leg would print it): that test has no words in the box and no keyboard on screen, and
it was not run again here. Settings most likely failed in the first turn because the system gives the caret back when a sheet
closes; there is no sheet here.

**Not built again:** the hosted scheme, which was not touched. The UI scheme's build takes the hosted tests out of the app, so
a hosted run needs `VariorumMobile` built last before it.

#### The second turn, in order

From `App/Variorum/` in this worktree. No build is needed unless the tree moves. The orchestrator holds the claim
(`vm-296-capture`) and gives its end time. The first turn's handshake files are out of the way, in `first-turn-handshake/` in
the evidence folder. As a second guard a go counts only when it is newer than its ask: write the go after the ask appears.

```sh
# Each step's shell begins with these.
UDID=$(xcrun simctl list devices | sed -n 's/.*vm-296-capture (\([0-9A-F-]*\)).*/\1/p')
XU=DerivedData/vm-296-s/Build/Products/TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64.xctestrun
XQ=${XU%.xctestrun}-quiet.xctestrun
E=DerivedData/vm-296-s-evidence;  SCREENS=../../notes/plans/vm-296-screens;  DEST="platform=iOS Simulator,id=$UDID"
ask()  { : > $E/$1.ask; }
wait_go() {   # up to two and a half minutes. "no go yet": call wait_go again, start nothing, and do not ask again
  for i in $(seq 75); do [ $E/$1.go -nt $E/$1.ask ] && { cat $E/$1.go; return 0; }; sleep 2; done; echo "no go yet"; return 1; }

# 0 — no stage needed, already done for this product; again after any build: XCTest's own screen recording off
cp "$XU" "$XQ"; plutil -replace TestConfigurations.0.TestTargets.0.SystemAttachmentLifetime -string keepNever "$XQ"

# 1 — under the claim: boot, quiet the crash-looping daemon, arm accessibility, settle five minutes
xcrun simctl boot "$UDID" && xcrun simctl bootstatus "$UDID" -b
xcrun simctl spawn "$UDID" launchctl disable system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" launchctl bootout system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" defaults write com.apple.Accessibility ApplicationAccessibilityEnabled -bool true
sleep 150                  # twice, each in a call of its own if the shell cuts long ones short
sleep 150; uptime

# 2 — the whole tap suite: the box and the control in one stretch (TIMED: quiet-1; ruled, §10.5)
ask quiet-1
wait_go quiet-1 && { date; uptime; } | tee $E/turn2-tap-load.txt && \
../../Tools/hosted-run --targeted --evidence $E/turn2-tap --expect-at-least 1 \
  -- xcodebuild test-without-building -xctestrun "$XQ" -destination "$DEST" \
     -only-testing:VariorumMobileUITests/MobileCaptureBoxTapUITests
{ date; uptime; } | tee -a $E/turn2-tap-load.txt

# 3 — the Open suite, the keyboard up and put away, turn about (TIMED: quiet-2)
ask quiet-2
wait_go quiet-2 && { date; uptime; } | tee $E/turn2-open-load.txt && \
../../Tools/hosted-run --targeted --evidence $E/turn2-open --expect-at-least 1 \
  -- xcodebuild test-without-building -xctestrun "$XQ" -destination "$DEST" \
     -only-testing:VariorumMobileUITests/MobileCaptureBoxOpenUITests
{ date; uptime; } | tee -a $E/turn2-open-load.txt

# 4 — one Open, recorded (after step 3, so no first-launch card is in the clip)
xcrun simctl io "$UDID" recordVideo --codec=h264 --force $SCREENS/open.mp4 & REC=$!
sleep 2
../../Tools/hosted-run --targeted --evidence $E/turn2-clip --expect-at-least 1 \
  -- xcodebuild test-without-building -xctestrun "$XQ" -destination "$DEST" \
     -only-testing:VariorumMobileUITests/MobileCaptureBoxOpenClipUITests
kill -INT $REC; wait $REC

# 5 — down
xcrun simctl shutdown "$UDID"

# 6 — the claim released, by whoever the orchestrator says releases it
../../Tools/stage release --who vm-296-capture

# 7 — no stage needed: the lines, the folded box's picture, and the frames of the last Open in the clip
grep -h 'VM296-TAP|' $E/turn2-tap/console.log $E/turn2-open/console.log $E/turn2-clip/console.log
xcrun xcresulttool export attachments --path $E/turn2-open/result.xcresult --output-path $E/turn2-open/attachments
F="mpdecimate=hi=256:lo=128:frac=0.001,showinfo"
ffmpeg -v info -y -i $SCREENS/open.mp4 -vf "$F" -f null - 2> $SCREENS/open-frames.log
grep -o 'pts_time:[0-9.]*' $SCREENS/open-frames.log | cut -d: -f2 | \
  awk 'NR==1{s=p=$1;n=1;next}{if($1-p>1){printf "%.2f to %.2f, %d frames\n",s,p,n;s=$1;n=0}p=$1;n++}END{printf "%.2f to %.2f, %d frames\n",s,p,n}'
FROM=0; LONG=3      # FROM: just before the last Open's stretch in that list
mkdir -p $SCREENS/open
ffmpeg -v info -y -ss $FROM -t $LONG -copyts -i $SCREENS/open.mp4 -vf "$F" -fps_mode passthrough \
  $SCREENS/open/%04d.png 2> $SCREENS/open/frames.log      # one picture a line, times on the recording's own clock
```

- **The size of the claim.** Boot and settle about six and a half minutes. Step 2 about six (5 min 43 s as the first turn ran
  it). Step 3 about seven (six Opens at 31 s, as the first turn ran; five more at about 40 with the keyboard put away; and the
  launch). Step 4 about two. **About twenty-two minutes in all, with no room in it** for the waits for a go or for a retry; a
  fresh boot, its settle and one run again is twelve to fourteen more.
- **If the time runs short:** step 4 goes first, then step 3 whole; never step 2. Shut down and release at a whole step, never past the end.
- **A launch that executes 0 tests** is one fresh boot, its settle and one retry, into a new evidence folder (`turn2-tap-b`,
  `turn2-open-b`): `hosted-run` refuses a folder that already holds a run.
- **If the Open suite is RED,** its `VM296-TAP|` lines up to that point still stand; read them before running it again.

**What this turn has to settle before its numbers are believed** (each answered under "The second readings"):

1. Every Open has the mark, and the mark falls before the note's caret.
2. The leg's `put away` line: the keyboard gone, the box's room smaller (292 to 84 by the first turn's splits), its words
   kept, its open door there; and the picture agrees.
3. In that leg's `placed` lines the box's keyboard is told to leave `none` times, since it had already gone.
4. The two clocks' check reads near 0 in both legs, as it did in the first turn.

#### The second readings (2026-12-24)

**Not done, or not settled, first.** What the system waits on inside the note's call for the caret is not seen by this
instrument. No tap right after a re-lock, no Release build and no phone was measured. The two turns' libraries differ (below),
so their box times are not one series. Every step of the turn ran, each once.

**The conditions.** The same simulator (an iPhone 17 Pro, iOS 27.0), a Debug build, one boot, clean at 07:51:37, settled to
07:56:37. **No time below is her phone's.** The instrument's own cost is in every time.

| Run | From, to | Load, one minute, before and after | Its own result |
|---|---|---|---|
| Step 2, the whole tap suite | 07:57:02, 08:02:57 | 3.53, 2.41 | `Executed 1 test, with 0 failures (0 unexpected) in 342.242 (342.251) seconds` GREEN |
| Step 3, the Open suite | 08:03:24, 08:10:12 | 1.88, 3.04 | `Executed 1 test, with 0 failures (0 unexpected) in 401.792 (401.797) seconds` GREEN |
| Step 4, the recorded Open | 08:10:17, 08:11:53 | not timed | `Executed 1 test, with 0 failures (0 unexpected) in 86.197 (86.202) seconds` GREEN |

The device was shut down and the claim released at 08:12:00, seven minutes before its end. Four crash reports are newer than
the boot: three of the simulator's own `AppIntentsLiveEntityService` (07:51:52, 07:52:04, 07:57:10) and one of a macOS text
helper another session called (08:00:05). None is the app's.

**What ran beside it.** No window is declared spoiled, and no load sample was at 10 or over. No compile and no test ran in
either stretch. Light work by another session (file edits, a polling wait, small git pushes) ran from about 08:02 to 08:12, so
the Open stretch and the tap stretch's last minute were quiet by the load and not empty. The moments that can be named are
07:58:29 and 08:06:26 (the stage holder's own git calls), 08:00:02 to 08:00:06 (another session's text conversion) and about
08:05 (another session's checker, hashing small files). A reading within five seconds of one of them, or ten of 08:05, is
**marked**. Every time is given twice, over all readings and over the unmarked ones, and none is thrown out.

Each reading's own clock time (its press, from the test's step times):

- First keyboard 07:57:46. Box taps 07:58:07, **07:58:27 marked**, 07:58:48, 07:59:08, 07:59:29, 07:59:49, **08:00:09 marked**.
  Control taps 08:00:31, 08:00:52, 08:01:13, 08:01:34, 08:01:55, 08:02:15, 08:02:36.
- First Open 08:04:06. The keyboard up: 08:04:37, 08:05:47, 08:06:57, 08:08:07, 08:09:17. The keyboard put away: 08:05:16,
  **08:06:26 marked**, 08:07:36, 08:08:47, 08:09:57. None was pressed within ten seconds of 08:05. The recorded Open 08:11:38.

**Do the marked ones stand out?**

- Box tap 2: a little, before the caret only. Finger to caret 104.2 ms, the slowest of the seven (the others 89.9 to 97.5).
  From the caret on it is among its neighbours.
- Box tap 7: no, in any row.
- The second Open with the keyboard away: yes, the slowest of its five at every moment (words at 71.5 ms, the others 57.1 to
  61.6; keyboard up at 742.5, the others 695.7 to 719.2).
- Two unmarked ones stand out as well, with no named thing beside them: the control's first tap (finger to caret 111.2, caret
  to up 504.6), and the second Open with the keyboard up (words at 826.7, the others 767.9 to 792.3). The control's two taps
  in the last minute, when the light work had begun, are among its fastest.

**The library is not what this record says of it.** It was taken to hold seven notes and no book. The recording and the kept
picture show two books on the shelf: a journal with one entry, and the app's own sample book with 28 notes. The app makes both
at a library's first write (`MobileFirstWriteFurniture`), which was the first turn's first Open. So the first turn's tap suites
ran on an empty shelf, and everything since that Open has not. The seven notes are still taken from the record, not counted.
Two things follow:

- The box's room is 44 points less in this turn (248 with the keyboard up, 542 before it; it was 292 and 586).
- Row K's "the turn's library, which has no books" is wrong. The element that puts the keyboard away lay clear of the rows all
  the same: it is 300 points down the page and the last row ends above 240.

**The four checks**

| # | Asked | Seen |
|---|---|---|
| 1 | Every Open has the mark, before the note's caret | YES, in all thirteen (the suite's eleven, the clip's two) |
| 2 | The keyboard put away, the box folded | YES, five of five: the keyboard gone, the box's room 248 to 84, its words kept, its open door there. The picture agrees: one line of the words in the dashed frame, "saved" and "open" under it, no keyboard |
| 3 | In that leg the box's keyboard is told to leave `none` times | YES, five of five |
| 4 | The two clocks' check reads near 0 | YES: between -0.0 and 0.1 ms in both legs |

The untouched lines are 0 at all eight sites, and `noteScreen` and the editors the app counted agree in every Open.

**The tap: the box beside the control** (ms, median and range; one library, one boot, one build)

| | Box, all 7 | Box, the 5 unmarked | Control, all 7 (none marked) | The launch's first (1) |
|---|---|---|---|---|
| Finger down to caret | 94.6 (89.9 to 104.2) | 92.7 (89.9 to 97.5) | 79.5 (72.4 to 111.2) | 284.3 |
| Finger up to caret | 27.9 (23.5 to 37.5) | 26.3 (23.5 to 30.8) | 12.8 (6.6 to 44.5) | 217.6 |
| Caret to keyboard announced | 70.1 (69.2 to 71.9) | 69.6 (69.2 to 71.9) | 85.6 (83.4 to 101.4) | 193.4 |
| Announced to up | 399.5 (397.3 to 400.1) | 399.6 (397.3 to 400.1) | 394.6 (394.3 to 403.2) | 409.4 |
| **Caret to keyboard up** | 468.8 (467.6 to 472.0) | 469.1 (467.6 to 472.0) | 480.6 (477.7 to 504.6) | 602.8 |
| **Finger down to keyboard up** | 565.1 (559.0 to 572.4) | 562.0 (559.0 to 566.6) | 561.0 (550.1 to 615.8) | 887.1 |
| The app's own span for it | 459.5 (458.2 to 462.2) | 459.9 (458.2 to 462.2) | it has none | 557.6 |
| The main thread's longest hold in the tap | 118.6 (117.7 to 122.5) | 118.0 (117.7 to 122.5) | 116.8 (114.7 to 179.0) | 461.8 |
| Runs over by (after the finger's down) | 187.1 (179.4 to 194.4) | 181.9 (179.4 to 189.2) | 184.1 (174.8 to 240.6) | 529.3 |

- **From the caret to the keyboard up the box is no slower than the plain field:** 469 ms against 481, and the two ranges do
  not meet. The box takes about 15 ms longer from the finger to the caret. From the finger to the keyboard up the two medians
  are 4 ms apart.
- **The counts are the first turn's,** the same in every tap. The box: shell body 2, page building 3, each page 3, split 4, box
  body 5. The control: 2, 3, then Starred 3, Bookcase 3, Library 4, split 3, box body 3.
- **The launch's first keyboard** was slower than in the first turn (caret to up 602.8 against 545.6; its hold 461.8 against
  300.4). One clean, timed reading each, on different libraries; the first turn holds two more (a spoiled window and
  the clip's untimed run), laid out in §3.12.
- The first turn's box taps read 468.0 from the caret to up (its four clean), on an empty shelf; these read 468.8 on a shelf with
  two books. They are not one series.
- The first turn's odd tap 5, whose keyboard was announced and up in one moment, did not come back.

**The Open: the keyboard up at the press, beside the keyboard put away first** (ms from the press, median and range)

| | Keyboard up, all 5 (none marked) | Keyboard away, all 5 | Keyboard away, the 4 unmarked | The launch's first, keyboard up (1) |
|---|---|---|---|---|
| The box's keyboard told to leave | 49.4 (47.4 to 65.8) | none | none | 62.2 |
| The note's screen first built | 53.7 (51.8 to 71.8) | 19.6 (18.6 to 21.6) | 19.2 (18.6 to 19.8) | 89.7 |
| …the second time | 79.9 (77.1 to 101.0) | 159.8 (148.1 to 188.5) | 156.1 (148.1 to 162.0) | 229.3 |
| **Her words in the page (the new mark)** | 96.9 (93.8 to 119.2) | 44.1 (41.6 to 48.2) | 43.6 (41.6 to 44.2) | 359.9 |
| The note's screen built the third time | 717.9 (709.0 to 753.3) | 172.1 (160.9 to 202.2) | 168.8 (160.9 to 175.6) | 983.1 |
| The box's keyboard gone | 725.5 (716.8 to 762.6) | none | none | 991.5 |
| The note's screen built the fourth time | 737.0 (728.6 to 777.6) | not built | not built | 1003.0 |
| The note's caret | 772.6 (764.0 to 821.9) | 59.1 (55.9 to 69.9) | 58.4 (55.9 to 59.3) | 1101.3 |
| **From her words in the page to the caret** | **675.7 (670.2 to 702.7)** | **15.0 (14.3 to 21.7)** | **14.8 (14.3 to 15.1)** | 741.4 |
| **Her words on screen (the app's own mark)** | **776.7 (767.9 to 826.7)** | **60.5 (57.1 to 71.5)** | **59.8 (57.1 to 61.6)** | 1105.0 |
| The note's keyboard announced | 772.4 (763.8 to 821.7) | 198.4 (186.0 to 227.8) | 194.1 (186.0 to 203.6) | 1101.1 |
| **The note's keyboard up (the app's own mark)** | **1294.0 (1280.8 to 1342.6)** | **704.5 (695.7 to 742.5)** | **701.5 (695.7 to 719.2)** | 1612.9 |
| The main thread's longest hold, press to words | 695.6 (689.6 to 746.5) | 30.1 (22.3 to 39.4) | 29.8 (22.3 to 31.1) | 901.5 |
| Its next hold, after the caret | none before the keyboard is nearly up | 137.6 (127.2 to 155.6) | 132.7 (127.2 to 141.5) | the same |
| The filing (the app's own) | 3.2 (2.7 to 4.1) | 3.6 (3.5 to 4.6) | 3.5 (3.5 to 4.0) | 10.4 |

Counts, the same in every Open of a leg, from the press to rest. The keyboard up: shell body 3, page building 6, split 8, box
body 9, the note's screen 4. The keyboard away: 1, 3, 4, 5 and 3.

**What these readings say** (the simulator only)

- **With the keyboard put away first, her words are on screen 716 ms sooner and the note's keyboard is up 590 ms sooner.** The
  two legs were made turn about in one launch, and their ranges are hundreds of milliseconds apart.
- **The hold is the caret call, as near as this instrument sees it.** Her words are in the page 97 ms after the press. The note
  has the caret 676 ms after that, and the main thread does not come to rest in between. By the code (`arrive(focus:)`) the
  note goes from the one to the other in one turn. With no keyboard to send away the same stretch is 15 ms.
- **The box's keyboard leaves inside that call.** It is told to leave about 49 ms before the mark. It is reported gone 678 ms
  after it was told (669 to 697), and the caret comes 45 to 59 ms after that.
- **The third and fourth builds of the note's screen fall between the mark and the caret,** in every Open with the keyboard up.
  The first turn could only infer that the call had begun before them.
- **What is left with the keyboard away:** about 140 ms from the caret to the keyboard announced, in which the main thread is
  held once, and then the system's rise, about 510 ms (521 with the keyboard up at the press).
- **The trace's candidates** (`vm-296-open-trace.md` §7.1). Its deciding reading, group F, was made here on the simulator: an
  Open with the keyboard already down is fast, which it says confirms candidate 1's condition, the box's keyboard on its way
  out. The wait itself is candidate 4's, the note's caret call holding back its own words, which the trace had nearly ruled
  out: the call is long only when that keyboard is leaving. Candidates 2 and 3 do not fit, as in the first turn.

**The recorded Open, frame by frame** (08:11:38, the keyboard up at the press; 49 frames changed. Times are the recorder's own,
from the first frame that shows the box emptied. They are not laid on the probe's clock, by which this Open's words came 807 ms
after the press and its keyboard was up at 1324)

| Stretch | The old page | The note's page | The keyboard |
|---|---|---|---|
| 205 ms before | "open" dims under the finger. Then nothing changes until 0 | Not there | Up |
| 0 ms | **The box is empty at once,** its frame still full size. The bar's three doors are gone and its band stays | Not there | Up |
| 7 ms | Starts to slide left. The empty frame starts down | **Starts to slide in,** 15% of the way | **Starts down** |
| 25 to 47 ms | Goes on | 30%, then 44% in. **It comes in without her words:** the first icons and the start of the date are drawn, and the place where her words will be is blank | About 140 points down |
| 53 to 58 ms | **Steps back** to where it was at 25 ms | Back to 30% in, one icon in view, no words | Steps back too, about 100 points down |
| 58 to 683 ms | **Still** | **Still, and blank but for the icon** | **Still, partly down** |
| 683 ms | Still there | Still 30% in, still blank | **Gone, in one frame** |
| 690 ms | Gone but for a hairline | **In its place, all at once, with her words whole** and its own bar | Not there |
| 695 ms | | Its bar is gone for some frames, then comes in with the keyboard | **Starts in from the right edge,** not from below |
| 705 ms | | The caret shows, before the first letter | Coming in from the right |
| 717 ms | | The Back button appears | Coming in from the right |
| 1167 ms | | Still | In its place |
| 1223 ms | | Still | Its three suggestions appear; nothing after that but the caret's blink |

- **For about 625 ms nothing on the screen moves,** with the old page about a third covered, the new one blank and the keyboard
  partly down. (Two more pictures were kept in it, each differing by about twenty dots.)
- The step back at 53 ms is in the recording. Whether it was on the glass or is the recorder's doing is not known.
- No once-shown words card is in the clip. The clip, its frames and the picture of the folded box are local.

**What stands and what does not**

- *The box against the plain field:* **stands,** as times and as counts, on one library, one boot and one build.
- *An Open with the keyboard up against one with it away:* **stands.** The marked reading changes no conclusion.
- *That the caret call is where the thread is held:* stands on the simulator, by the mark, the hold and the code read together.
- *Why the call takes that long:* **not settled.** It lasts about as long as the box's keyboard takes to leave.
- *Her phone:* nothing here is its number. The Open made there with the keyboard already away is still the sitting's to read.

Every printed line, all three runs, is in `notes/plans/fixes/vm-296-second-readings.txt`.

#### Part four: the launch's first keyboard, proposed (PROVISIONAL)

*(Written before the piece was built. It needs no line in the app.)*

**How a launch reaches the Library's search.** Three roads were weighed.

- **(a) The bar's Library door, pressed once, then the settle.** A page change gives the caret to nothing, and the search takes it
  only from a tap on it or from its glyph. The test shows this and does not assume it: the probe begins a record at each touch,
  so the record begun by that press holds every keyboard notice since, and it must hold none.
- **(b) A swipe to the page.** The same page change by a longer touch, which a test repeats less evenly.
- **(c) The app launched on the Library.** The app always opens on the Bookcase and remembers no page, so this needs a line in
  the app.

**Chosen: (a).** The box's launches press the Bookcase door, as the tap suite's launch does. On the Bookcase that press does nothing
(`tabSelected`: the page's stack is already at its root). So both launches have one press on the bar behind them, and one difference is left besides the field:
the search's launch has changed its page.

**How long "settled" is.** The tap suite's own waits for its first tap, for both fields: one second after the door, ten more, three
more, the field found, the record read, two more, the tap. That is sixteen seconds in which the test does nothing, about twenty with its
look-ups. What is left of the launch by then is not assumed either: each launch prints for how long nothing counted had run when the
record was read, two seconds before the tap, and says NOT SETTLED when that is under a second.

**The same look-up for both.** A test's look-up walks the app's tree on its main thread. The tap suite looks for the box three times
over about three seconds, by a kind it is not, and finds the search at once. Here one look-up finds either: the one text field a finger could
reach on the page. Its name is read before the tap, so a launch that found the other field fails.

**Two launches beside the six, each one row of a list and easy to take out.**

- **One before them, apart.** In the first turn the first such launch was the slowest (654 ms from the touch to the announcement, then 412 and
  321). Its window was spoiled and its library new, so nobody can say it was the boot; but the order box, search, box would lay any such cost on the
  box alone. So a launch before the six spends the boot's first keyboard on each field, the box's and then the search's. It is printed
  under a name of its own and is in neither series. Its box reading is reached as the second turn's first reading was.
- **One after them, apart.** The box again, reached by way of the Library and back. If the search's launches read quicker than the box's,
  this is the reading that says whether the page change was the reason. One reading, in neither series.

**Between two launches** the keyboard is put down by the probe's own element, the same act for both fields; the app is ended and seen
not running; two seconds; then the next launch. So every box launch follows a search's keyboard, and every search launch a box's.

**That each launch is a fresh process** is checked, not taken from the launch call: the probe numbers its records from the process's
start, so before the tap there has been the start's record and one for each door pressed, and no more.

**A launch that goes wrong does not cost the others.** What failed is recorded, the run goes on to the next launch, and it ends red
with its short series named.

**What it prints.** For each launch one line (its number, its field, its clock time, the six times of the series, how long it had been
still) and the same whole timeline the tap suite prints. Then, series by series, the box's three launches and under them the
search's: touch to caret, caret to announced, touch to announced, announced to up, touch to up, the main thread's longest hold from the
touch to up, its holds together from the touch to the announcement, and the counts.

**Its size:** about forty seconds a launch, eight launches: five to six minutes.

#### The third turn, in order

From `App/Variorum/` in this worktree. The orchestrator holds the claim (`vm-296-capture`) and writes its end into `claim-end.txt`.
One timed stretch, `quiet-3`, for one class. The rules of §10.7 stand: the ask, the go and the suite are three calls; a go counts only
when it is newer than its ask; no shell call is cut off with the suite inside it.

```sh
# Before the claim (done for this product, row Q), one at a time: the UI scheme, its quiet run file, then the hosted scheme.
bft() { nice -n 10 xcodebuild build-for-testing -project Variorum.xcodeproj -scheme $1 -configuration Debug \
  -destination "generic/platform=iOS Simulator" -derivedDataPath DerivedData/vm-296-s ARCHS=arm64 -jobs 4 \
  > DerivedData/vm-296-s/bft-$1.log 2>&1; echo "exit $?"; grep -E "error:|\*\* TEST BUILD" DerivedData/vm-296-s/bft-$1.log; }
bft TK2SpikeUITests
XU=DerivedData/vm-296-s/Build/Products/TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64.xctestrun
cp "$XU" "${XU%.xctestrun}-quiet.xctestrun"      # XCTest's own screen recording off
plutil -replace TestConfigurations.0.TestTargets.0.SystemAttachmentLifetime -string keepNever "${XU%.xctestrun}-quiet.xctestrun"
bft VariorumMobile

# Each step's shell begins with these.
UDID=$(xcrun simctl list devices | sed -n 's/.*vm-296-capture (\([0-9A-F-]*\)).*/\1/p')
XQ=DerivedData/vm-296-s/Build/Products/TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64-quiet.xctestrun
E=DerivedData/vm-296-s-evidence;  DEST="platform=iOS Simulator,id=$UDID"
ask()  { : > $E/$1.ask; }
wait_go() {   # up to two and a half minutes. "no go yet": call wait_go again, start nothing, and do not ask again
  for i in $(seq 75); do [ $E/$1.go -nt $E/$1.ask ] && { cat $E/$1.go; return 0; }; sleep 2; done; echo "no go yet"; return 1; }

# 1 — under the claim: boot, quiet the crash-looping daemon, arm accessibility, settle five minutes
xcrun simctl boot "$UDID" && xcrun simctl bootstatus "$UDID" -b
xcrun simctl spawn "$UDID" launchctl disable system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" launchctl bootout system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" defaults write com.apple.Accessibility ApplicationAccessibilityEnabled -bool true
sleep 150                  # twice, each in a call of its own if the shell cuts long ones short
sleep 150; uptime

# 2a — the ask; then, in a call of its own, the go
ask quiet-3
wait_go quiet-3

# 2b — a launch's first keyboard, the box and the search turn about (TIMED: quiet-3). A call of its own, with the shell's
#      timeout at its ten-minute most
{ date; uptime; } | tee $E/turn3-launch-load.txt
../../Tools/hosted-run --targeted --evidence $E/turn3-launch --expect-at-least 1 \
  -- xcodebuild test-without-building -xctestrun "$XQ" -destination "$DEST" \
     -only-testing:VariorumMobileUITests/MobileLaunchFirstKeyboardUITests
{ date; uptime; } | tee -a $E/turn3-launch-load.txt

# 3 — down, then the claim released by the runner
xcrun simctl shutdown "$UDID"
../../Tools/stage release --who vm-296-capture

# 4 — no stage needed: each launch in one line, then the two series, the search's under the box's
grep -h 'VM296-TAP|ui|launch.*|launch=' $E/turn3-launch/console.log
grep -hE 'VM296-TAP\|ui\|launch-(box|search)\|.*\|n=' $E/turn3-launch/console.log
grep -hE 'INCONCLUSIVE|PREMISE|NOT SETTLED|NOT AT REST|no reading' $E/turn3-launch/console.log
grep -h 'VM296-TAP|' $E/turn3-launch/console.log > ../../notes/plans/fixes/vm-296-third-readings.txt
```

- **The size of the claim.** Boot and settle about six and a half minutes; the wait for the go about one; the suite about six (eight
  launches at about forty seconds by the second turn's step times, the first a quarter of a minute longer, and the runner's own
  launch); shutdown and release under one. **About fifteen minutes in all, with no room in it for a retry;** a fresh boot, its settle
  and one run again is about thirteen more.
- **The suite is run whole or not at all.** Start 2b only with nine minutes or more of the claim left. With less: shut down, release and say so.
- **A launch that executes 0 tests** is one fresh boot, its settle and one retry, into `turn3-launch-b`, if the claim has the time.
- **If the suite is RED** it has still gone through every launch it could (only a failure in the launch before the series ends it at
  once). Its failure names the launches and the short series; the lines of the other launches stand.

**What this turn has to settle before its numbers are believed** (each answered under "The third readings"):

1. Every launch was a fresh process with its doors pressed and nothing else, its field its own, and no keyboard before its tap. GREEN says so.
2. The box's launches carry the app's own box span in their timelines and the search's do not.
3. No launch says NOT SETTLED, and the box and the search had been still for about as long.
4. Launches 1 to 6 in their order show no steady climb or fall that would stand in for a difference between the fields.
5. The box's reading by way of the Library lies among the box's three. If it does not, the page change moves the reading, and the
   search's three cannot be laid against the box's without saying so.

#### The third readings (2026-12-24)

**Not done, or not settled, first.** What fills the extra wait is not seen by this instrument. Whether it is the shell's or the system's is
not separated: both fields sit in the app's shell. No tap right after a re-lock, no Release build and no phone was measured.

**The conditions.** The same simulator (an iPhone 17 Pro, iOS 27.0), a Debug build, one boot, clean at 10:45:37, settled to 10:50:37. Other
sessions' builds and tests ran beside the first three minutes of the settle (a load of up to 163) and were over before the suite. **No time
below is her phone's.** The instrument's own cost is in every time. The library is the one the first two turns left: twenty notes from their
Opens, taken from the record and not counted, and the app's two books.

| Run | From, to | Load, one minute, before and after | Its own result |
|---|---|---|---|
| The launch suite | 10:51:14, 10:56:47 | 6.40, 2.39 | `Executed 1 test, with 0 failures (0 unexpected) in 319.033 (319.041) seconds` GREEN |

The device was shut down and the claim released at 10:56:57. Two crash reports are newer than the boot, both of the simulator's own
`AppIntentsLiveEntityService` (10:51:23, 10:51:32), both before the first tap. None is the app's.

**What ran beside it,** by the stage holder's record, one line every 15 seconds: no build and no test. The load was highest at 10:52:05 (8.76)
and under 6 from 10:53:20. The busiest thing each time was one of the system's own processes, named below beside each launch; the record
names only the busiest, so something smaller may have run too. No reading is thrown out.

**Each launch, in its order** (ms from the finger's touch, at the tap's own clock time)

| Launch | At | Its first keyboard | Touch to caret | Caret to announced | Touch to announced | Announced to up | Touch to up | The main thread's longest hold | Load, and the busiest beside it |
|---|---|---|---|---|---|---|---|---|---|
| 0, apart | 10:51:57 | The box, the boot's first | 378.5 | 239.7 | 618.2 | 421.6 | 1039.8 | 631.0 | 8.2 to 8.8, `mediaanalysisd` |
| 0, its second keyboard | 10:52:13 | The search | 119.6 | 125.1 | 244.7 | 405.2 | 649.9 | 209.4 | 8.8 to 7.6, `mediaanalysisd` |
| 1 | 10:52:50 | **The box** | 225.4 | 184.4 | 409.9 | 422.0 | 831.9 | 420.5 | 7.0, `mediaanalysisd` |
| 2 | 10:53:27 | **The search** | 123.6 | 255.5 | 379.1 | 429.5 | 808.7 | 380.6 | 5.3 to 4.6, `SourceKitService` |
| 3 | 10:54:04 | **The box** | 224.6 | 166.1 | 390.6 | 428.9 | 819.5 | 393.3 | 3.9, `corespotlightd` |
| 4 | 10:54:41 | **The search** | 139.6 | 241.1 | 380.6 | 420.5 | 801.2 | 372.7 | 3.1 to 3.7, `corespotlightd` |
| 5 | 10:55:18 | **The box** | 193.4 | 157.6 | 351.0 | 418.1 | 769.1 | 351.8 | 3.0, `corespotlightd` |
| 6 | 10:55:55 | **The search** | 123.4 | 223.8 | 347.2 | 422.7 | 769.9 | 334.0 | 2.9, `mobileassetd` |
| 7, apart | 10:56:36 | The box, by way of the Library | 206.5 | 147.8 | 354.3 | 421.5 | 775.9 | 335.0 | 2.7, nothing of note |

**The two series side by side** (ms, median and range of three. The last two columns are the second turn's seven later taps. They were made on
another boot, with thirteen notes fewer, and stand here to show the size of the extra, not as one series with the rest)

| | The box as the first keyboard | The search as the first keyboard | A later tap on the box | A later tap on the search |
|---|---|---|---|---|
| Touch to caret | 224.6 (193.4 to 225.4) | 123.6 (123.4 to 139.6) | 94.6 | 79.5 |
| Caret to announced | 166.1 (157.6 to 184.4) | 241.1 (223.8 to 255.5) | 70.1 | 85.6 |
| **Touch to announced** | **390.6 (351.0 to 409.9)** | **379.1 (347.2 to 380.6)** | 166.5 | 165.1 |
| Announced to up | 422.0 (418.1 to 428.9) | 422.7 (420.5 to 429.5) | 399.5 | 394.6 |
| **Touch to up** | **819.5 (769.1 to 831.9)** | **801.2 (769.9 to 808.7)** | 565.1 | 561.0 |
| The main thread's longest hold, touch to up | 393.3 (351.8 to 420.5) | 372.7 (334.0 to 380.6) | 118.6 | 116.8 |
| The main thread's holds together, touch to announced | 312.9 (271.4 to 354.1) | 303.7 (268.4 to 310.7) | 89.0 | 89.0 |
| Runs over by (after the touch) | 448.3 (400.7 to 471.2) | 430.4 (396.4 to 433.6) | 187.1 | 184.1 |

The counts are a later tap's, the same in every launch. The box: shell body 2, page building 3, each page 3, split 4, box body 5. The search: 2,
3, then Starred 3, Bookcase 3, Library 4, split 3, box body 3.

**The five checks**

| # | Asked | Seen |
|---|---|---|
| 1 | Each launch a fresh process, its doors pressed and nothing else, its own field, no keyboard before the tap | YES: the test holds launches 1 to 7 to it and is GREEN. The eight launches also have eight process numbers in the log |
| 2 | The app's own box span in the box's launches and not in the search's | YES: 578.9, 567.9 and 551.1 ms in launches 1, 3 and 5, 620.4 in launch 0, 547.7 in launch 7; none in a search |
| 3 | Every launch settled, both fields alike | YES: nothing counted had run for 17.5 to 17.7 s in every launch, and none says NOT SETTLED |
| 4 | No steady climb or fall across launches 1 to 6 | **NO, there is a fall** (below) |
| 5 | The box by way of the Library among the box's three | YES in the times from the touch and in the rise. From the caret to the announcement it is 10 ms under the box's quickest, and its hold 17 ms under. It is also the last launch of a falling row. One reading: it shows no large effect of the page change and cannot rule out a small one |

**The fall.** From the touch to the announcement the box reads 410, 391, 351 and the search 379, 381, 347.

- *The launches up to about 10:53* are launch 0 and launch 1, and both stood beside the most load. Launch 1 is the slowest of the box's three, by 19 and 59 ms.
  The load is the first thing to name for that, before the app.
- *Launch 2,* a search at 10:53:27 with the load already falling, is no slower than launch 4.
- *The load does not account for all of it by this record:* from launches 3 and 4 to launches 5 and 6 it moved by less than one, and both fields still came
  down by 33 to 40 ms.
- *It falls on both series alike,* since they alternate. The box is the earlier of each pair, so what it does to the comparison is count
  against the box: pair by pair the box is 31, 10 and 4 ms slower to the announcement, the largest beside the most load.

**What these readings say** (the simulator only)

- **As a launch's first keyboard the plain field is about as slow as the box.** From the touch to the announcement the medians are 11 ms apart, and
  from the touch to up 18. The ranges overlap. Laid against the box launch before it and the box launch after it, a search launch is anywhere from 31 ms
  quicker to 30 slower.
- **The extra is there for both, and is much larger than what lies between them.** Against the second turn's later taps, from the touch to
  the announcement: about 224 ms more for the box and 214 for the search. To the keyboard up: about 254 and 240. So the launch's extra wait is
  not the box's own.
- **The two spend it in different places.** The box takes the caret about 100 ms later than the search does, and its keyboard is then announced
  about 75 ms sooner. Only the sum is alike.
- **The main thread is held in one stretch,** from about 70 to 85 ms after the touch until after the last counted run, for both fields. What the
  app is counted doing does not fill it. Before the announcement the counted runs come in two short groups, one after the caret and one for the
  three pages, and between them lie 89 to 112 ms with nothing counted in launches 1 to 7 (158 in launch 0). The first building of the pages takes 11 to
  19 ms from its first mark to its last, against 2 to 3 on a later tap.
- **The boot's first keyboard was this turn's slowest:** 618 ms to the announcement and 1040 to up. It is one reading, and it also stood beside the highest load,
  so the two reasons cannot be parted. The second keyboard of that same launch, on the search, was announced at 245 and up at 650.
- **The first keyboards already on file, by the same measure** (touch to announced): the second turn's 478 was its boot's first. The first
  turn's 654 was its suites' first launch, in a spoiled window, and not its boot's first keyboard: the hosted test had raised some a minute before. Its next two were
  412 and 321. The box's launches here are 351 to 410.

**What three launches a side cannot show**

- **A difference of a few tens of milliseconds, either way.** Each side's own spread is that large (59 ms for the box and 33 for the search, to the
  announcement), and so is the fall.
- **Whose the shared extra is.** The box and the search share the shell, its three pages and the system's keyboard. A field outside the
  shell was not read.
- **Why the two split it differently.** That the box reaches its caret later and has its keyboard announced sooner holds in all three
  launches a side; the reason is not seen.
- **Her phone,** a tap right after a re-lock, or a Release build.

Every printed line is in `notes/plans/fixes/vm-296-third-readings.txt`.

### 10.10 Unit F — the implementer's closeout

*(The implementer's: LIVE STATUS first.)*

**Not done:** no finger and no eye of hers has been on it, and the whole tap suite has not run on the fix. The stage turn has run
("The turn's readings", at the end): the pin's rise test is red on today's tree and green on the fix, and two of this unit's new tests are
red on both trees. What the proposal and the build say below was written before it. The proposal under this table is the proposing session's, accepted by §10.9's rulings; a
second session took the unit over on 2026-12-24 at 19:39 for the build, and its part is under "The build", below.

#### LIVE STATUS (Unit F, implementer; opened 2026-12-24)

| Piece | State |
|---|---|
| F1 · The design, proposed (the fork reserved for the architect) | DONE (`be3f04fc7`), and ruled: §10.9, nine rulings (`a9c949e9b`) |
| F2 · The fix, in the shelf's layout rule, the shelf and the box's face | BUILT (`bf9438f34`; compiled in F5), as ruled. READ in the turn: the settled height is today's (248 on both trees), and the recorded tap shows one motion, behind the shell's band for a moment |
| F3 · The pin (`MobileCaptureBoxRiseUITests`), and the small hosted shelf suite in the place of `MobileCaptureBoxTapTests` | BUILT (`03a737a2e`, `32a58d4e1` and this row's commit; compiled in F5), RUN in the turn. The pin is `VariorumMobileUITests/MobileCaptureBoxRiseUITests.swift`; the hosted suites are `MobileShelfOpeningRuleTests` and `MobileShelfOpeningTests` (`VariorumMobileTests/MobileShelfOpeningTests.swift`); the self-failing suite is off the branch. **The pin's rise test is RED on today's tree (542 then 248, four taps of four) and GREEN on the fix; the hosted rule the same (434 then 247).** Two tests are red on BOTH trees and hold nothing yet: `testHerWordsAndTheCaretStandThroughARise` and `theOpenBoxFollowsHerBooksAndHerTextSize`. Their mend is briefed (§10.12), proposed (§10.13) and ruled on (§10.12's rulings) |
| F4 · Ledger row 14 (test code only) | BUILT (`03a737a2e`; compiled in F5). The look-up and the holds' check ran in the turn, in the pin and in the recorded tap; launch 7's check has not run. One look-up for both fields (`fieldOnThePage`, in the shared case, for all four UI suites); the holds' own check (`theHoldsWereHeard`) at every reading of them; the no-keyboard check asked at each door a launch presses, launch 7's Library press among them |
| F5 · `build-for-testing`, the UI scheme and then the hosted one | BUILT 2026-12-24 on this row's commit, one at a time, no other build running on the machine at either start, 43 GB free. `TK2SpikeUITests`, 19:59:24 to 20:00:03: `** TEST BUILD SUCCEEDED **`, exit 0; the quiet run file made again from it. `VariorumMobile`, last, 20:00:03 to 20:00:23: `** TEST BUILD SUCCEEDED **`, exit 0, the hosted tests in the app. No warning in this unit's files. Earlier the same evening both had been green once, after one failure of the hosted scheme (exit 65, `MobileShelfOpeningTests.swift:40`, "cannot convert value of type 'Any' to expected argument type 'CGFloat'"), mended. The device is still shut down |
| F6 · The stage turn (the pin on both trees, the tap suite, one recorded tap) | RUN AND RECORDED 2026-12-24 ("The turn's readings"): five runs, 21:18:13 to 21:26:03, the device shut down and the claim released at 21:26:12. The pin's rise test red on today's tree and green on the fix; the three existing suites green on it (66 of 66); one tap recorded and measured. **Step 5, the whole tap suite, NOT RUN:** the pin's class came back red on the fix by its words test, red on today's tree too, and halt 2 was kept. *Part A, before it:* the four builds, one at a time, no other build running on the machine at any start, 48 GB free. *The reverted tree* (named in this table and pushed first, `5a5d7e724`): `TK2SpikeUITests` 20:16:35 to 20:16:53, `VariorumMobile` 20:16:53 to 20:17:01, each `** TEST BUILD SUCCEEDED **`, exit 0; cloned to `Products-reverted`, the clone equal to its source by `diff -rq`. *The fix, restored from its commit:* `TK2SpikeUITests` 20:17:19 to 20:17:33, `VariorumMobile` 20:17:33 to 20:17:40, each `** TEST BUILD SUCCEEDED **`, exit 0. The quiet run file was made again after each UI build. The `cmp` line: "two different apps". Two binaries can differ for reasons other than the code, so which is which was read too: the shelf's file was compiled again each time, and the app in `Build/Products` calls the fix's `boxMotion` once where the clone's never does |
| F7 · Every input enumerated, the shelf's clock, the three PROVISIONAL calls (rulings 5, 7, 9) | WRITTEN under "The build" |

No revert is in flight.

#### The design, proposed

**How this was traced.** By reading the code, the printed lines on file and the first turn's recorded tap
(`tap-rise/`, the frames of §10.2's table), whose pixels were measured with a small script. Points below are the
screen's, 402 × 874. "Frame n" is that clip's picture n. TRACED means the code's own numbers give what the pixels
show. SUSPECTED means reading cannot settle it.

**1. The mechanism of each visible fault**

*The two changes behind all of it.* In the recorded tap the shelf's split gave the box 84 pt at rest, 586 when the
caret came (110.5 ms after the touch, against the whole page), then 292 when the page shrank (160.9 ms). The first
change is animated: `MobileShelfView.swift` 142, `.animation(.easeOut(duration: 0.18), value: quickNote.isFocused)`,
whose value changes only with the caret. The second is not: the caret has not changed again. The main thread is held
from 75 to 200 ms, so both land before the first animated frame is drawn.

- **Why the dashed frame vanishes: TRACED.** An unanimated change that lands on a running animation moves the target
  at once and leaves the rest of the first animation to run. The frame's height was on its way from 44 to 546, that is
  502 pt, when its target became 252. So it is drawn at 252 less what is left of the 502, which is below zero until
  half the motion is done, and a shape of negative height draws nothing. Its top is on the same 502 pt road (700 to
  198), so its foot stands still at 450. With the code's own 0.18 s curve, one step a frame:

  | Frame | Top, worked out | Top, measured | Height, worked out | Height, measured |
  |---|---|---|---|---|
  | 10, 12, 13 | 625, 556, 491 | none | −175, −106, −41 | **nothing drawn** |
  | 14 | 431.3 | 431.5 | 18.5 | 18 |
  | 15 | 376.5 | 376.7 | 73.3 | 72 |
  | 16 | 327.2 | 327.3 | 122.6 | 122 |
  | 17 to 20 | 284.0, 247.9, 220.1, 202.6 | 284.2, 248.0, 220.3, 202.8 | 165.8 to 247.2 | 165.5 to 247.0 |

- **Why a flat frame appears and grows: TRACED,** the same sum: past the halfway point the height turns positive, and
  the frame grows from nothing about a foot that is already in its final place. The split made against the whole page
  (`MobileShelfView.swift` 110 to 119, the state read from `isFocused` alone) is what puts the 502 there; made against
  the keyboard's room it would be 208.
- **Why the hint and the caret drop out: TRACED. They are covered, not gone.** Their road is the same curve: the
  caret's top is worked out at 635, 566, **501**, 442 and 387 for frames 10, 12, 13, 14 and 15, and measured at 635.3,
  566.0, **none**, 442.0 and 386.7. In frame 13 that puts the caret at 501 to 523. An opaque strip of the bar's colour
  stands at 490 to 546 from frame 3 on, drawn over the page. The only thing the shell draws over a page there is its
  one bar (`MobileShellView.swift` 347 to 349), and the strip is as tall as the bar's cell (56, `MobileTabBar.swift`
  60). So the strip is the bar's own ground (`MobileTabBar.swift` 133), standing in its last place while the bar's
  words, chip and hairline are still on their way. That is worked out from what is drawn over what; the strip is not
  seen by itself. So half of this fault is the shell's: the box's road through that place is the shelf's, the cover is
  not.
- **Why the bar runs over the hint: TRACED.** The bar moves with the keyboard from frame 4 on. The box's animation
  shows its first step only in frame 10, and until then the hint stands at its old place while the bar's top goes from
  784 to 698. The bar's words cross it with no ground of their own, which is why both can be read.
- **SUSPECTED, and what would settle each.** *Whose hand moves the bar and the page's foot:* the white paper's lower
  edge keeps to the bar's hairline in every frame though the shelf hands it its new height at once, so it looks as
  though the keyboard's own pass lets the system animate the views it moves. OpenSwiftUI, an open re-implementation of
  SwiftUI, has both behaviours leaned on here (the leftover animation, and a hosting view that lets the system's
  animations through); it is not Apple's word. *Why the bar's ground does not ride with its words:* not found. The
  next recorded tap settles the first for the box. The second is the shell's and is not needed here.

**2. The design: the box opens once, in the room the keyboard has left it**

*In one sentence:* the box stays one line on the page's foot until the room under it has stood still, then opens once,
about a foot that does not move.

- **What opens it, and when.** The shelf holds one new fact, the room the box is open in (`openIn`, a height; none at
  rest). The caret alone no longer opens the box. The page's own size does: when it has changed since the caret came
  and then stood still for a **beat of 30 ms**, the box opens in that size, over the same 0.18 s ease-out. The shelf
  listens to no keyboard notice (P-4 is not touched), and no line of the shell's is needed.
- **How that meets the keyboard's motion.** The place and the shape are parted. *The place* is the keyboard's: in the
  pass that shrinks the page the box is still one line, so it moves as one rigid piece with the page's foot, which is
  what the bar's words do in that pass and what they are seen to ride on. *The shape* is the shelf's: only the box's
  top moves, by 208 pt here instead of 502. By the clip's own bar positions the box's foot then stays 40 pt above the
  bar's hairline all the way, so the bar never crosses it. If the system does not carry the box in that pass
  (SUSPECTED that it does), the box stands on the new foot at once and grows from there; the frame is still drawn in
  every frame and never too tall.
- **What the box is handed:** 84, 84, then its settled height, once. Books and writing add up to the region in every
  pass.
- **Settled, nothing changes.** Opened in the region as it is, the split is today's `.expanded` call with the same
  arguments: the proportions, the six-line floor, the line cap and the field's height are the same numbers, at every
  text size, the largest included. The line limit and the minimum height now change at the opening, not while the
  field is taking the caret.
- **No software keyboard.** The page never changes size, so after a **backstop of 500 ms** the box opens in the page
  as it stands. On the simulator the caret comes before the room is taken by about 55 ms on a later tap, 116 to 140 as
  a launch's first, and 199 as a boot's first.
- **Reduce Motion.** The same rule with no animation: the box takes its settled shape in one step after the beat. Its
  place still goes with the page's foot, as the bar and the page do; that is the system's keyboard moving, and the
  shelf adds no travel of its own.
- **The road back.** When the caret goes, by the model or by the system, the shape closes in the same pass, as today,
  over the same 0.18 s about its standing foot; the page then grows and the one-line box goes down with it. On the
  roads where the model lets go first (Open, Return, a page change) today's order is already this one (an Open's
  record: 84 at 78.8 ms, the page back at 108.8). If the system ever gives the page back *before* the caret is
  reported gone (not read yet), today's split would hand the box the whole page for a pass. The held room prevents it:
  a box open in 380 pt keeps that height when the region grows, until the room has stood still again.
- **Where it goes.** `MobileShelfLayout`: one more `split` that takes the room, over today's, and the pure rule for
  how long to wait. `MobileShelfView`: two pieces of state, the split call, the animation's value, one `.onChange` and
  one `.task(id:)`. `MobileQuickNoteBox`: one optional value, `isOpen`, left out by every other host, so its own
  suite's box follows its caret as now. `MobileQuickNoteModel` is untouched, and so are `AppTiming.boxFocused` and the
  probe's lines. The comments in these three files that say the caret opens the box are corrected in place.

```swift
// MobileShelfLayout — the pure half. `room` is the region the box was opened in; nil is at rest.
static func split(region: CGFloat, bookRows: Int, extraRows: Int, openIn room: CGFloat?, lineHeight: CGFloat) -> Split {
    guard let room else { return split(region: region, …, writing: .collapsed, …) }
    let ruled = split(region: min(room, region), …, writing: .expanded, …)
    return Split(booksHeight: region - ruled.writingHeight, writingHeight: ruled.writingHeight)
}

// MobileShelfView — inside the reader
let openIn = quickNote.isFocused ? openedIn : nil
…
.animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: openIn)
.onChange(of: quickNote.isFocused) { _, held in openedIn = nil; roomAtCaret = held ? region : nil }
.task(id: Standing(held: quickNote.isFocused, region: region)) {
    guard quickNote.isFocused, openedIn != region else { return }
    try? await Task.sleep(for: MobileShelfLayout.wait(region: region, atCaret: roomAtCaret))   // the beat, or the backstop
    if !Task.isCancelled { openedIn = region }
}
```

**3. The alternatives weighed**

- **Open in the pass that shrinks the page,** place and shape on one 0.18 s animation. Least code, and the frame would
  never vanish. But the shelf's animation starts later than the bar's, so the bar would cross the box's foot for about
  five frames, as it crosses the hint today; and under Reduce Motion the full-size box could be carried up through the
  bar.
- **Cut to the new foot, then grow** (the shelf goes on drawing the old room for one turn, then takes the new one in a
  pass of its own). Nothing of the box would ever pass under the shell's strip. But a one-line box would change place
  by 294 pt between two frames, which is not one motion, and it needs one more held fact. **This is the real rival:
  ruling 1.**
- **Open at the caret to a height that cannot be too tall** (the six-line floor, or the last keyboard's room
  remembered). The box would answer sooner, but in two steps, or one way on the first tap and another on later ones.
- **Take the height from the keyboard's notice.** Refused by P-4.
- **Only animate the second change too.** Two animations on two clocks over 502 and 294 pt: the box would still be
  sent the whole page's height first, which is the fault itself.
- **No animation at all.** Honest and smallest. It loses the opening as a motion; it is kept as Reduce Motion's face.

**4. The pin**

- **The pin: the UI test's real keyboard, in a class of its own** (`MobileCaptureBoxRiseUITests`, on the shared case),
  so the counting suite still judges no number. For each tap, from the probe's split series after the caret: *no
  height is above the one it settles at, and no height is below the one before it.* **Red on today's tree by the lines
  on file:** 542 then 248 and 586 then 292, in every tap on the box. Green on the fix: 84, 84, the settled height. It
  is honest because the finger, the keyboard and the shell are all real, and the series is the height the shelf really
  gave the box.
- **Beside it, green on both trees:** with words in the box and the keyboard put away and called back, the words are
  the same, and one typed letter lands at the end where the tap put the caret. This leg writes one short note into the
  simulator's throwaway library.
- **The way back, recorded and asserted on the fix:** no height above the settled one, none rising, 84 last. Whether
  today's tree is red on it is not known, so it is not claimed as red-on-old.
- **What the series cannot see** is the glass. The recorded tap covers that, measured the same way as the table above:
  the frame drawn in every picture, its height never over 252, its foot against the bar's hairline.
- **The hosted stand-in (ledger row 11): take the suite off the branch.** It fails itself because the field's caret
  raises a real keyboard, and its counts have a better source. In its place, a small hosted suite over the shelf
  alone, not gated: the model takes the caret, so no keyboard is asked for, and the window is made shorter and taller
  by hand. It holds the same rule in ordinary runs, which never run the UI tests. It covers a tap with no keyboard at
  all, the way back in both orders, and a caret set in the middle of a text left where it was. For that last one the
  field itself must take the caret; the suites beside it do so in a window without a scene and see no keyboard, and
  the new one listens for a keyboard and fails if one rises. The pure rule gets its own tests there. The three
  existing suites are not touched.
- **The revert:** the fix is committed first; then the hunk in `MobileShelfView.swift` alone is taken out (the split
  reads `isFocused` again), named in LIVE STATUS before it starts, seen red, restored from the commit, seen green.

**5. What of the mess is the shell's, and will still be on screen**

- **The strip.** The bar's ground stands at 490 to 546 as soon as the page shrinks, about 0.4 s before the bar's words
  reach it. The box rides up behind it. Worked out on the clip's own bar positions, at 60 pictures a second: the hint
  is behind the strip for **one picture** in the empty library and **two** (partly) on a shelf of many books, and some
  part of the box is behind it for about five. **So "the hint never drops out" cannot be promised whole from the shelf
  if the box rides** (ruling 1).
- **The bar's words, chip and hairline** rise with no ground of their own over the page's. With this design they no
  longer cross the box.
- **The page's foot** goes to its last place at once. All three pages are still built three times for a rise.

**6. Risks, and what would make me stop**

- **The system carries the box's parts differently** (the frame, the hint, the caret in the system's own text view).
  They ride together in today's clip only under the shelf's animation. If the recorded tap shows them parting, I stop
  and show it: the way out is ruling 1's other arm.
- **A keyboard slower than the backstop.** If the room is taken more than 500 ms after the caret with the main thread
  free, that one tap opens against the whole page first, as today. The slowest on file is 386 ms, to the announcement,
  in a spoiled window; her phone's is not read from the caret to the room, but her phone's own table bounds it (§3.9: from the caret to the keyboard up its slowest tap read 1613, 1477 and 1674 ms on its three builds, against medians of 456, 441 and 440), so on such a tap the room may be taken after the backstop (§14.3, stage 2, finding 4; ledger row 22).
- **The first keyboard after a note's.** There the shell mends the page's foot a moment after the keyboard's pass
  (`MobileKeyboardFloor`, 52 pt). The beat waits for the room to stand still, so the box should open once, a little
  later. By reading only.
- **The existing pins read by the clock.** They wait at least 0.8 s after the caret (40 turns of 20 ms); the box is
  open by 0.68 s when no keyboard comes. They should pass unmodified. If one goes red I stop and say which, and I do
  not touch it.
- **One more run of the split and of the box's body a tap,** by reading. No store work, and no text layer is woken.
- **I stop** if an existing pin has to move, if any line is needed in the shell's files, if the heights in the
  recorded tap ever fall while rising, or if the settled numbers differ from today's by a point.

Nothing here says the keyboard comes sooner. The box starts to open a beat after the room is taken instead of with the
caret; the wait for the keyboard is the same.

#### Where a ruling was wanted (each ruled, §10.9)

1. **Ride, or cut.** *Ride* (recommended): the box goes up on the bar and opens as it goes, one motion, and passes
   behind the shell's strip for a few pictures; the strip is then shown to her as the shell's. *Cut:* the box never
   meets the strip, and it changes place in one picture.
2. **A hardware keyboard's half second.** With none on screen the box opens 0.5 s after the tap instead of at once.
   *The backstop alone* (recommended: one rule, no listener). *Or* one keyboard notice as a signal ("announced, and
   nothing was taken: open now"), which P-4 allows and which costs a listener.
3. **The pin's home:** the UI class as the pin, the hosted tap suite off the branch, the small hosted shelf suite in
   its place.
4. **The two numbers,** 30 ms and 500 ms, PROVISIONAL. Neither is a product number she has ruled.

#### The build (stop 2: built, not tested, not walked)

**Not done at this stop, by the brief:** no test has run on either tree, no simulator was booted, no app launched and no
revert made. The phone app was not compiled in Release, and its code has moved since `804a3673c`, so the Release compile on
file no longer stands for it: one is owed before a merge is asked for, and it is asked of the stage holder first (§7).

**What was built**

- **The rule** (`Features/Shell/MobileShelfLayout.swift`, `bf9438f34`): `split(…, openIn:)`, which gives the split by the room
  the box is open in, over today's; the two waits as named constants, `openingBeat` (30 ms) and `openingBackstop` (500 ms),
  each with what it was read from; and `wait(region:atCaret:)`, which picks between them.
- **The shelf** (`Features/Shell/MobileShelfView.swift`, the same commit): the room the box is open in (`openedIn`) and the room
  the caret came in (`roomAtCaret`), one `.onChange`, one `.task(id:)`, and the animation on the opening instead of on the caret.
  It hears no keyboard notice.
- **The box's face** (`Features/Shell/MobileQuickNote.swift`, the same commit): one optional value, `isOpen`. The model is
  untouched, `AppTiming.boxFocused` stays where it was, and the probe has not changed by a line.
- **The pin** (`VariorumMobileUITests/MobileCaptureBoxRiseUITests.swift`, `03a737a2e`), two tests on the real keyboard:
  `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` (four taps, the launch's first among them, and the way back after each) and
  `testHerWordsAndTheCaretStandThroughARise`.
- **The hosted suites in the place of `MobileCaptureBoxTapTests`** (`VariorumMobileTests/MobileShelfOpeningTests.swift`,
  `03a737a2e`, `32a58d4e1` and this commit): `MobileShelfOpeningRuleTests`, the rule by itself, five tests; and
  `MobileShelfOpeningTests`, the real shelf with no keyboard, eight. Neither is gated: they run in every ordinary phone run.
- **Ledger row 14** (`03a737a2e`). One look-up finds either field (`fieldOnThePage`, moved into the shared case and used by all
  the UI suites of this run); the wrong comment went with the look-up it stood on. Every record a hold is read from is first held to
  having one (`theHoldsWereHeard`). Each door a launch presses is asked whether a keyboard rose, at that press, which takes in
  launch 7's Library press.
- **Two instruments for the turn:** `notes/plans/fixes/vm-296-unit-f-revert.patch`, the revert; and
  `notes/plans/fixes/vm-296-rise-frames.py`, which measures the box in a recorded tap picture by picture. Tried on the first
  turn's pictures, it gives the tops, heights and carets of the table above.

**The road the shelf takes its time by** (ruling 5). The box's mint clock waits on `MobileQuickNoteModel.sleep`, a stored closure
whose default is `Task.sleep` and which a test replaces. The shelf has one of its own, the same shape under the same name
(`MobileShelfView.sleep`). The app hands nothing, so the shell's file needs no line; the hosted suite hands a clock it holds and
ends each wait when it says so. Not the model's own closure: a test that ended the box's opening would file its words too. No
dependency was added.

**What differs from the proposal, and why**

1. **The room is remembered as it was before the caret's pass,** not in it. The caret and the room are watched as one value, so a
   keyboard that took its room in the caret's own pass would still read as a change and get the beat, not the backstop. No
   reading on file has the two in one pass; it costs nothing.
2. **The animation is a small function** (`MobileShelfView.boxMotion(reduceMotion:)`), so that "none under Reduce Motion" can be
   tested.
3. **The revert is two lines, not the whole hunk.** With the whole hunk out, the hosted suite would not compile (it hands the shelf
   a clock). The two lines put back what decides the shape today, the split read from the caret and the animation on the caret; by
   reading, nothing else the hunk added then reaches the screen.
4. **The pin puts the keyboard away with the probe's own element** after each tap, not by a page change, so every tap gives its way
   back too. It names the rise and the way back in two separate failures. Whether today's tree is red on the way back is still not
   known and not claimed.

**Its costs and its fallback, said plainly**

- **With a hardware keyboard attached the box opens half a second after the tap, where today it opens at once** (P-296-F2).
- **A keyboard that takes its room more than half a second after the caret** meets a box already open in the whole page, and that
  one tap looks as it does today. On file the caret comes 53 to 69 ms before the room on a later tap, 116 to 140 as a launch's
  first, and 158 and 199 as a boot's first; one launch's first in a spoiled window read 327.
- The keyboard comes no sooner. Nothing here was made to shorten the wait and nothing measured says it does.

**Every input that can move the box** (ruling 7). "Hosted" is `MobileShelfOpeningTests`, "rule" `MobileShelfOpeningRuleTests`,
"pin" `MobileCaptureBoxRiseUITests`. They have run ("The turn's readings"): every row a test holds is held, but for "Her text size" and the caret's half of "Her words" on the real keyboard,
which stay PENDING; the rows marked "by reading" stay so.

| Input | What the box does | Held by, or why it is safe |
|---|---|---|
| Her tap, a keyboard coming | Stays one line; moves with the page's foot in the pass that takes the room; 30 ms after the room last changed it opens once, to its settled height | Pin (four taps); hosted `aKeyboardsRiseGivesTheBoxItsSettledHeightOnce`. A tap on the dashed margin sets the same focus as a tap on the words (by reading) |
| Her tap, no software keyboard | Stays one line for 500 ms, then opens in the page as it stands | Hosted `withNoKeyboardTheBoxOpensInThePageAsItStands`; the existing pins, unmodified, which open it this way |
| Her tap with a keyboard already up or on its way out | If the room does not change after the caret, the backstop: it opens in that room half a second later | Rule (`theWaitIsTheBeatOnceTheRoomHasChanged`). No road to it on the shelf is known |
| The caret dropped by the system or by the model (Open, Return, a filing refused) | Folds to one line in that same pass, over 0.18 s, then goes down with the page's foot | Hosted `theBoxOnlyFoldsAsTheKeyboardLeaves`, the caret first; pin, the way back |
| The page given back before the caret is reported gone | Keeps the height it has; never the whole page's | The same hosted test, the room first |
| A page change: a tab, a swipe, another wing, a push | The filing lets go of the caret, and it folds | The same hosted test, by the filing itself. A push takes the shelf off the screen too, which gives up any wait |
| The caret gone before the box has opened | Stays one line; the wait is given up | Hosted `withoutTheCaretTheBoxStaysOneLine` |
| Another page's keyboard (the Library's search) | One line, moved with the page's foot; no wait begins | The same hosted test |
| A taller keyboard under an open box | Loses the height in the pass that takes the room, as today | Hosted `aKeyboardThatChangesUnderAnOpenBoxNeverOvershoots` |
| A shorter keyboard under an open box | Keeps its height, the books taking the rest; grows 30 ms after the room last changed | The same hosted test |
| The page's foot mended after a note's keyboard (`MobileKeyboardFloor`) | A second change before the beat is out starts the wait again, so it opens once, in the last room. A mend that came after the box had opened is the taller keyboard's row | Hosted `aRoomStillChangingIsWaitedOut`, the two heights by hand. The shell's real mend: READ on the real keyboard on 2026-12-25, one run on the fix (§10.21's closing rulings, 20): the system gave the page the keyboard's whole room at once, no second change arose, and the box opened once (`testTheBoxOpensOnceAfterANotesKeyboard`). As the row stood before that turn: NOT KNOWN on the real keyboard. The hosted test rings its own clock after both changes, so it cannot say which comes first in the app, and by the lines on file the box opens before the shell's eased change is likely to arrive (§14.3, stage 2, finding 1; ledger row 21). A third test of the pin's class reads it |
| Her text size | The split and its six-line floor follow at once, as today | Hosted `theOpenBoxFollowsHerBooksAndHerTextSize`, at the largest |
| The number of books | The split follows at once, as today | The same hosted test |
| Her words, typed or pasted before the box has opened | None: the split reads no text, and the one line already holds the status row's room | By reading. That they and the caret's place stand through the opening: hosted `aCaretInTheMiddleOfHerWordsStaysWhereItWasPut`; pin, the words test |
| Reduce Motion | The same heights in the same order; the shape changes in one step, with no travel of the shelf's | Rule `underReduceMotionTheShapeChangesWithoutTravel`; that the shelf hands it the system's setting: by reading |
| A sheet over the shelf with the box open | If the system takes the keyboard down and keeps the caret, the box keeps its height for 500 ms, then opens in the whole page behind the sheet (today: at once); as the keyboard returns it loses that height in the same pass | Not held: it needs the shell's sheets and a real keyboard. By reading it is safe, since the shelf is told only heights, and those are the rows above |
| The app leaving the foreground with the box open | Into the background the box files as on a page change and folds. Only inactive (the app switcher, a call), nothing is filed, and a keyboard that goes and returns is the rows above | The filing road is the page change's row; that the background reaches it: `MobileQuickNoteTests.theScenePhaseHandlerRoutesBackgroundToTheFlush`, there today |

**For QUESTIONS at the merge** (ruling 9), three PROVISIONAL calls:

- **P-296-F1 · The box rides up on the bar and opens as it goes.** Her answer asks for one motion. On the way it passes behind a
  strip of the bar's colour that the shell puts in place early, so the hint is out of sight for a picture or two. *The other arm:*
  the box cuts to its new foot and grows there. It never meets the strip, and it changes place by 294 points between two pictures.
- **P-296-F2 · With no software keyboard the box opens half a second after the tap.** One rule and no listener; today it opens at
  once. *The other arm:* the shelf hears one keyboard notice as a signal ("announced, and no room was taken: open now"), which
  costs a listener. The notice would decide no height.
- **P-296-F3 · The two numbers, 30 ms and 500 ms.** They live in `MobileShelfLayout` with what each was read from, a simulator's
  recorded rises; neither is a number she has ruled. *The other arm of the first:* longer, and the box starts to open later on
  every tap; shorter, and a room changed twice opens it twice. *Of the second:* shorter, and a slow first keyboard meets a box
  already open; longer, and a hardware keyboard waits longer.

**For the closeout's implementer or the orchestrator.** `notes/SurfaceContracts.md` has no line that says when the box opens, so
none is made false by this; whether one is owed is the closeout's.

#### The stage turn, in order (stop 3)

For a runner who has read §10.9 and this section. From `App/Variorum/` in this worktree. The claim is `vm-296-capture`,
**25 minutes**, held by whoever the orchestrator says; the runner never claims. Suites are named by type. Nothing here is timed, so
no quiet window is asked for.

**A, before the claim (no stage needed): the two trees' products.** Four short builds, one at a time, each started with two or fewer
builds running on the machine and 25 GB or more free. First name the revert in LIVE STATUS ("a revert is in flight: two lines of
`MobileShelfView.swift`, by the patch"), commit and push. The tree must be clean.

```sh
P=DerivedData/vm-296-s/Build/Products;  FIX=../../notes/plans/fixes
SHELF=VariorumMobile/Features/Shell/MobileShelfView.swift
bft() { pgrep -fl xcodebuild; df -g /; nice -n 10 xcodebuild build-for-testing -project Variorum.xcodeproj -scheme $1 -configuration Debug \
  -destination "generic/platform=iOS Simulator" -derivedDataPath DerivedData/vm-296-s ARCHS=arm64 -jobs 4 \
  > DerivedData/vm-296-s/bft-$1.log 2>&1; echo "exit $?"; grep -E "error:|\*\* TEST BUILD" DerivedData/vm-296-s/bft-$1.log
  grep -q "TEST BUILD SUCCEEDED" DerivedData/vm-296-s/bft-$1.log; }
both() {   # the UI scheme, its quiet run file (XCTest's own screen recording off), then the hosted scheme, always last
  XU=$P/TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64.xctestrun
  bft TK2SpikeUITests && cp "$XU" "${XU%.xctestrun}-quiet.xctestrun" && \
  plutil -replace TestConfigurations.0.TestTargets.0.SystemAttachmentLifetime -string keepNever "${XU%.xctestrun}-quiet.xctestrun" && \
  bft VariorumMobile; }

git status --short                                      # nothing under App/
(cd ../.. && git apply notes/plans/fixes/vm-296-unit-f-revert.patch) && git diff --stat -- $SHELF     # one file, two lines
both                                                    # two "** TEST BUILD SUCCEEDED **"
cp -Rc $P DerivedData/vm-296-s/Products-reverted        # a clone inside this run's own folder; it takes no space

git checkout -- $SHELF && git diff --quiet && echo "the fix is back"      # safe: the fix is committed
both
cmp -s $P/Debug-iphonesimulator/VariorumMobile.app/VariorumMobile.debug.dylib \
  DerivedData/vm-296-s/Products-reverted/Debug-iphonesimulator/VariorumMobile.app/VariorumMobile.debug.dylib \
  && echo "STOP: the two products are the same app" || echo "two different apps"
```

Then "no revert is in flight" in LIVE STATUS, commit, push. From here the tree is not touched.

**B, under the claim.** Each step's shell begins with the first block.

```sh
UDID=$(xcrun simctl list devices | sed -n 's/.*vm-296-capture (\([0-9A-F-]*\)).*/\1/p');  DEST="platform=iOS Simulator,id=$UDID"
NEW=DerivedData/vm-296-s/Build/Products;  OLD=DerivedData/vm-296-s/Products-reverted
XM=VariorumMobile_VariorumMobile_iphonesimulator27.1-arm64.xctestrun
XQ=TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64-quiet.xctestrun
E=DerivedData/vm-296-s-evidence;  SCREENS=../../notes/plans/vm-296-screens
run() {   # <evidence> <at least> <run file> <suite…>
  local out=$1 least=$2 file=$3; shift 3; local only=(); for s in "$@"; do only+=(-only-testing:$s); done
  ../../Tools/hosted-run --targeted --evidence $E/$out --expect-at-least $least \
    -- xcodebuild test-without-building -xctestrun "$file" -destination "$DEST" "${only[@]}"; }

# 1 — boot, quiet the crash-looping daemon, arm accessibility, settle five minutes (6.5 min)
xcrun simctl boot "$UDID" && xcrun simctl bootstatus "$UDID" -b
xcrun simctl spawn "$UDID" launchctl disable system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" launchctl bootout system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" defaults write com.apple.Accessibility ApplicationAccessibilityEnabled -bool true
sleep 150                  # twice, each in a call of its own if the shell cuts long ones short
sleep 150; uptime

# 2 — TODAY'S TREE, both suites: RED is the wanted answer (1 min, then 3)
run f-old-hosted 13 $OLD/$XM VariorumMobileTests/MobileShelfOpeningRuleTests VariorumMobileTests/MobileShelfOpeningTests
run f-old-rise 2 $OLD/$XQ VariorumMobileUITests/MobileCaptureBoxRiseUITests

# 3 — THE FIX: the same two and the three existing suites, unmodified: GREEN (2 min, then 3)
run f-new-hosted 79 $NEW/$XM VariorumMobileTests/MobileShelfOpeningRuleTests VariorumMobileTests/MobileShelfOpeningTests \
  VariorumMobileTests/MobileShelfLayoutBrainTests VariorumMobileTests/MobileShelfRenderedLayoutTests VariorumMobileTests/MobileQuickNoteTests
run f-new-rise 2 $NEW/$XQ VariorumMobileUITests/MobileCaptureBoxRiseUITests

# 4 — one tap on the fix, recorded by the simulator itself (1.5 min)
xcrun simctl io "$UDID" recordVideo --codec=h264 --force $SCREENS/rise-after.mp4 & REC=$!
sleep 2
run f-new-clip 1 $NEW/$XQ VariorumMobileUITests/MobileCaptureBoxTapClipUITests
kill -INT $REC; wait $REC

# 5 — the whole tap suite on the fix (6 min). Start it only with eight minutes or more of the claim left
uptime; run f-new-tap 1 $NEW/$XQ VariorumMobileUITests/MobileCaptureBoxTapUITests; uptime

# 6 — down, then the claim released by whoever the orchestrator says
xcrun simctl shutdown "$UDID"
```

- **The size of the claim: about 24 minutes of the 25,** with no room for a retry. **If the time runs short, step 5 goes, whole.** It
  judges nothing. Never steps 2 to 4. Shut down at a whole step, never past the end.
- **A run that executes 0 tests** is one fresh boot with its settle and one retry, into a new evidence folder (`f-new-rise-b`), if
  the claim has the time (about ten minutes more); then stop. `hosted-run` refuses a folder that already holds a run.
- **If the fix's pin is RED,** take step 4 all the same, leave step 5, and stop. No line of the code is changed in the turn.

**C, after the release (no stage needed).**

```sh
grep -hE 'Test run with|Executed [0-9]+ test' $E/f-*/result.txt
grep -h '|heights|' $E/f-old-rise/console.log;  echo ---;  grep -h '|heights|' $E/f-new-rise/console.log
grep -hE 'THE RISE|THE WAY BACK|INCONCLUSIVE|PREMISE' $E/f-old-rise/console.log $E/f-new-rise/console.log
grep -hE 'recorded an issue|failed after' $E/f-old-hosted/console.log $E/f-new-hosted/console.log
grep -h 'VM296-TAP|' $E/f-old-rise/console.log $E/f-new-rise/console.log $E/f-new-clip/console.log $E/f-new-tap/console.log \
  > $FIX/vm-296-unit-f-readings.txt                     # FIX as in A
# the stretches of the clip that move. The rise OPENS the last long one: several seconds of it, since the caret blinks on after
# the rise. After it come only two under a second, the page changes. (On the first turn's clip: "57.56 to 66.86, 144 frames".)
F="mpdecimate=hi=256:lo=128:frac=0.001,showinfo"
ffmpeg -v info -y -i $SCREENS/rise-after.mp4 -vf "$F" -f null - 2> $SCREENS/rise-after-frames.log
grep -o 'pts_time:[0-9.]*' $SCREENS/rise-after-frames.log | cut -d: -f2 | \
  awk 'NR==1{s=p=$1;n=1;next}{if($1-p>1){printf "%.2f to %.2f, %d frames\n",s,p,n;s=$1;n=0}p=$1;n++}END{printf "%.2f to %.2f, %d frames\n",s,p,n}'
FROM=0; LONG=1.5      # FROM: a tenth of a second before that stretch begins (57.46 on the first turn's clip)
mkdir -p $SCREENS/rise-after
ffmpeg -v info -y -ss $FROM -t $LONG -copyts -i $SCREENS/rise-after.mp4 -vf "$F" -fps_mode passthrough \
  $SCREENS/rise-after/%04d.png 2> $SCREENS/rise-after/frames.log
python3 $FIX/vm-296-rise-frames.py $SCREENS/rise-after
python3 $FIX/vm-296-rise-frames.py $SCREENS/tap-rise    # today's, to lay beside it
```

**What the turn has to show**

1. **Today's tree RED for the right reason.** In the pin, `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` fails with "THE RISE", each
   tap "handed 542, above the 248 it settles at" (586 and 292 on a library with no books). In the hosted suite,
   `aKeyboardsRiseGivesTheBoxItsSettledHeightOnce` fails first on "a height above the one it settles at". An "INCONCLUSIVE" or a
   "PREMISE" is not that red.
2. **And green on it where it should be:** `testHerWordsAndTheCaretStandThroughARise`, all of `MobileShelfOpeningRuleTests`,
   `aCaretInTheMiddleOfHerWordsStaysWhereItWasPut` and `theOpenBoxFollowsHerBooksAndHerTextSize`. If one is red there, say so: it
   is not then a check the fix kept.
3. **The fix GREEN in both, and the three existing suites with it.** If one of those goes red or passes only sometimes, stop and
   name it; the margin under the backstop is the first suspect and the remedy is a ruling (ruling 8).
4. **The settled height the same number on both trees** (the `settles at` lines): R27's room is today's to the point.
5. **The rise's series on the fix:** 84 in every pass until the box opens, then the settled height and nothing else.
6. **The glass, from the clip, in a table beside §10.2's:** the frame drawn in every picture in which it is not behind the strip
   (490 to 546); its height never over the settled one (the settled split less 40); its foot 40 to 42 points above the bar's line all
   the way; the caret 10 points under the frame's top in every picture that shows both.
7. **Stop and show, mending nothing,** if the frame, the hint and the caret part while they ride (ruling 2), if the heights fall while
   rising, or if the bar still crosses the box. What is left of the mess and is the shell's is shown in pictures and put to her with
   them: the strip standing early, the hint behind it, the bar's words rising without their ground.

#### The turn's readings (2026-12-24)

**Not done, first:** step 5, the whole tap suite, was not run. The run of the pin's class on the fix came back RED, so the brief's halt 2
was kept as written, with sixteen minutes of the claim unused. The red is not the rise's test, which is green: it is the words test beside
it, and that is red on today's tree too. No line of code was changed. Two of this unit's own new tests are red on **both** trees; what
each was to hold is not shown by this turn.

**The turn.** The claim from 21:12:39; the device booted by 21:13:08, `intelligencetasksd` off, accessibility armed, five minutes settled (load 12.6
and falling); the runs from 21:18:13 to 21:26:03; the device shut down, then the claim released at 21:26:12. No run was repeated, none
executed 0 tests, no prompt appeared. (`f-old-hosted`'s meta names one new crash report, a system service's stamped 06:15 this morning, not the app's.) Each run's folder is under `App/Variorum/DerivedData/vm-296-s-evidence/`.

| Run | Tree | Executed of named | The run's own result line | `hosted-run`'s verdict |
|---|---|---|---|---|
| `f-old-hosted` | today's | 13 of 13 | "✘ Test run with 13 tests in 2 suites failed after 16.805 seconds with 11 issues." | RED (1): 6 passed, 7 failed |
| `f-old-rise` | today's | 2 of 2 | "Executed 2 tests, with 3 failures (0 unexpected) in 126.527 (126.535) seconds" | RED (1): 0 passed, 2 failed |
| `f-new-hosted` | the fix | 79 of 79 | "✘ Test run with 79 tests in 5 suites failed after 55.891 seconds with 1 issue." | RED (1): 78 passed, 1 failed |
| `f-new-rise` | the fix | 2 of 2 | "Executed 2 tests, with 1 failure (0 unexpected) in 125.958 (125.966) seconds" | RED (1): 1 passed, 1 failed |
| `f-new-clip` | the fix | 1 of 1 | "Executed 1 test, with 0 failures (0 unexpected) in 61.970 (61.976) seconds" | GREEN (0) |

**Test by test**

| Test | Today's tree | The fix |
|---|---|---|
| **The pin,** `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` | **RED:** "THE RISE", all four taps "handed 542, above the 248 it settles at", "it fell from 542 to 248 while it rose"; and "THE WAY BACK", all four "it grew from 248 to 542 while it folded" | **GREEN** |
| `testHerWordsAndTheCaretStandThroughARise` | RED: "xKept." is not "Kept.x" | RED, the same words |
| `aKeyboardsRiseGivesTheBoxItsSettledHeightOnce` | RED, first on "a height above the one it settles at (247.0): [434.0, 247.0]" | GREEN |
| `withNoKeyboardTheBoxOpensInThePageAsItStands` · `aRoomStillChangingIsWaitedOut` · `withoutTheCaretTheBoxStaysOneLine` · `aKeyboardThatChangesUnderAnOpenBoxNeverOvershoots` | RED, each because the box opened at the caret, or followed the room at once | GREEN |
| `theBoxOnlyFoldsAsTheKeyboardLeaves` | RED in one of its three ways, the room first: "[434.0, 84.0]" | GREEN, all three |
| `theOpenBoxFollowsHerBooksAndHerTextSize` | RED: ends at 434, "settled 464.57" | RED, the same numbers |
| `aCaretInTheMiddleOfHerWordsStaysWhereItWasPut`, and the five of `MobileShelfOpeningRuleTests` | GREEN | GREEN |
| The three existing suites, unmodified (66 tests) | not run there | GREEN, all 66 |

No "INCONCLUSIVE" and no "PREMISE" line in any run.

**The two reds that are on both trees.** Neither is the fix's doing. Both were expected green on today's tree, so neither is yet a check the
fix kept. By reading only; nothing was edited.
1. **The words test.** With "Kept." in the folded box, the second tap (in the field's middle, past the end of the word) gave the caret, and the
   letter typed next stood **before** the word. The words themselves were unchanged by the opening on both trees. So on this simulator a tap
   into a box that has words in it leaves the caret at their start, before this fix and after it. SUSPECTED as the app's own
   behaviour, not the test's: the box's face takes a tap on its whole area by setting the focus (`MobileQuickNoteBox.field`,
   `.onTapGesture`), beside the field's own tap. What would settle it: the caret in a picture right after such a tap, or the same act by
   a finger. If it is the app's, it is outside this unit and it is hers to hear about.
2. **The text-size test.** The first half holds on both trees (the split follows her books: 698 down to 434). After the text size was
   changed on the test's window the shelf did not split again at all: by count there is one height for each of the 13 books and none after. So
   the new size never reached the shelf, and the test says nothing about the split at the largest size. SUSPECTED: the test's way of setting
   it. `theWritingRoomHoldsAtTheLargestTextSize`, in an existing suite, sets it the same way and asks only for the default size's floor, so
   it would stay green either way. The table's "Her text size" row stays PENDING.

**The heights, both trees** (the shelf's own, in order, from the caret on a rise and from the press on the way back)

| Leg | Today's tree | The fix |
|---|---|---|
| The launch's first tap | 542, 248, 248, 248 | 84, 84, 84, 248, 248 |
| Taps 2, 3 and 4, each | 542, 248, 248, 248 | 84, 84, 84, 84, 248 |
| The words test's second tap | 542, 248, 248, 248 | 84, 84, 84, 84, 248 |
| The way back, four taps, each | 542, 84, 84, 84 | 248, 84, 84, 84, 84 |

- **The settled height is the same number on both trees: 248,** in every tap.
- **Read for the first time: the system gives the page back before the caret is reported gone,** by 16 to 20 ms in all ten put-aways. So today's
  tree does hand the box the whole page for a pass on the way back, which the proposal had left as "not read yet", and the held room
  prevents it. The keyboard was put away by the probe's own element; her roads out of the box were not run.

**The glass, picture by picture** (`rise-after.mp4`, the rise from 54.53 s; times from the first picture that shows the caret, number 2; 43
pictures changed in 502 ms). The library had two books here and none in §10.2's clip, so the box settles 208 tall and not 252.

| Pictures | Time | The box | The books | The bar |
|---|---|---|---|---|
| 1 to 4 | to 45 ms | One line in its dashed frame, 42 tall; the caret comes in it | Two books and + New Book | At the screen's foot |
| 5 | 113 ms | Unchanged, the frame drawn | A band of the bar's colour jumps in at 490 to 546, where the bar will end | Not yet moved |
| 6 to 9 | 117 to 133 ms | **Rides up on the bar as one piece,** frame, hint and caret, still one line | Unchanged | Rising, 42 under the box's foot |
| 10 to 13 | 147 to 165 ms | Opening: 82 tall, and still 82 for these four pictures while the whole of it goes up | Unchanged | Rising, 42 under it |
| 14 | 178 ms | Its top is behind the band; a sliver of the hint and the caret shows under it | Unchanged | Rising |
| 15 | 183 ms | **The hint and the caret are wholly behind the band;** the frame's sides and foot are drawn | Unchanged | Rising |
| 16 | 195 ms | Out over the band, 104 tall; the hint and the caret cut by the band's upper edge | Unchanged | Rising |
| 17 to 23 | 198 to 250 ms | The hint and the caret whole; the band lies across the box; from 18 on its foot is behind it | Unchanged | Reaches the band |
| 24 to 30 | 262 to 313 ms | Whole again, 175 to 205 tall | Unchanged | Closing on its place |
| 31 to 44 | 318 to 502 ms | Full size, 208; rides the last few points | Unchanged; the box stops under + New Book | Settles at 490 |

After that only the caret blinks. The rise beside today's (§10.2): there the frame was gone in eleven pictures (3 to 13) and the bar ran over the
hint; here the frame is drawn in all 52 and the bar never meets the box.

**What the turn had to show, answered**

1. **Today's tree red for the right reason: YES,** in the pin (542 above 248, four of four) and in the hosted suite (434 above 247).
2. **Green on it where it should be: NOT WHOLLY.** The rule's five and the caret in the middle of her words are; the words test and the text-size
   test are red there.
3. **The fix green in both, and the three existing suites with it: the pin's rise test YES, the three existing suites YES, the two tests above
   NO.**
4. **The settled height the same on both trees: YES,** 248.
5. **The rise's series on the fix: YES,** 84 until the box opens, then 248 and nothing else.
6. **The glass: YES.** The frame is drawn in every picture, but for what the band hides (14 to 23). Its height is never over 208. Its foot is
   40.0 to 42.5 points above the bar's line wherever both can be seen. The caret is 9.8 to 10.5 points under the frame's top in all 44
   pictures that show both.
7. **No stop on the glass.** The frame, the hint and the caret do not part while they ride; no height falls while rising; the bar does not cross
   the box.

**Still on screen, and the shell's** (shown, not mended; ruling 2):
- **The band** in the bar's colour stands at 490 to 546 from picture 5 until the bar reaches it, about 0.27 s, empty, with the page's white
  above and below it.
- **The box passes behind it:** some part is hidden in ten pictures (14 to 23, about 0.08 s), the hint and the caret wholly in one (15) and
  partly in two (14, 16). The proposal had worked out one picture, and about five for some part of the box: the hint's is as worked out,
  the box's is twice that.
- **The bar's words** rise over a ground of the bar's colour in these pictures; since nothing passes under them here, whether that ground is
  their own cannot be told from this clip.
- **Seen on the way:** in pictures 10 to 13 the box's height waits for 18 ms at 82 while it goes on rising. Whether that is felt is the eye's to
  say, from the clip.

Every line the instrument printed is in `notes/plans/fixes/vm-296-unit-f-readings.txt`. The clip, its 52 pictures and five contact sheets are
local: `notes/plans/vm-296-screens/rise-after.mp4`, `rise-after/` and `rise-after-sheets/`.

**The architect's reading of the turn, and its rulings (2026-12-24, after the release).** Checked by the orchestrator
itself: the claim released and the device down; each run's own result line and `hosted-run`'s verdict read from the
evidence folders, agreeing with the table above; the recorded tap looked at in its contact sheets (`sheet-whole.png`,
`sheet-strip.png`), which show what the frame table says: the frame drawn in every picture, the box riding up as one
piece and opening once, the band in the bar's colour standing empty across the page and the box passing behind it.

1. **The pin is proven.** `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` is red on today's tree for the reason named
   (542 above 248, four taps of four) and green on the fix; the hosted rule is red and green the same way; the settled
   height is 248 on both trees; the three existing suites pass unmodified on the fix (66 of 66). Unit F is TESTED as
   to its rise and WALKED as to the recorded tap. It is not green as a whole: rulings 2 and 3.
2. **The words test is not accepted as it stands.** It is red on both trees, so it shows that the fix did not change
   what it reads, and nothing more. Whether a tap into a folded box that holds words leaves the caret before them is
   NOT KNOWN: it may be the app's own behaviour or the test's way of tapping. A fresh implementer settles it first
   (§10.12), by a picture and the probe on today's tree, changing no app line. If it is the app's: it is outside this
   unit and outside her answer; it gets a ticket and is told to her, and the test then holds what is true on both
   trees (her words unchanged, the caret's place the same before and after the fix). If it is the test's: the test is
   mended to tap as a finger does.
3. **The text-size test is not accepted as it stands.** The size never reached the shelf, so "Her text size" in the
   table of inputs stays PENDING. The same implementer makes the size reach the shelf in this unit's own test. The
   existing `theWritingRoomHoldsAtTheLargestTextSize` is not edited (ruling 8 of §10.9): if it does not test the
   largest size either, that is a ticket at close.
4. **Halt 2 was kept as written, rightly.** Step 5, the whole tap suite, judges nothing and rides the gate's turn,
   where the UI classes run by name.
5. **What is still on screen and the shell's is put to her with the clip (§8, Q-8), and nothing of it is mended.**
   The band standing early; the box behind it for ten pictures, the hint wholly hidden in one. The 18 ms at 82 points
   in pictures 10 to 13 is recorded and is no stop: no height falls, and whether it is felt is the eye's to say.
6. **Read for the first time and kept:** on the way back the page is given back before the caret is reported gone, so
   today's tree hands the box the whole page for a pass there too, and the held room prevents it.

### 10.11 Unit F — the stage turn's runner (a fresh session; it makes the two trees' products, runs and records; it changes no line of code)

**You are the runner of Unit F's stage turn in the run VM-296.** One session. Work only in `~/dev/variorum-vm-296` on
the branch `vm-296-capture-box-lags`. You write no app code and no test code: if a run seems to need a code change,
you stop and report.

**What you are running.** The tap fix of §10.9 is built (`bf9438f34` the fix; `03a737a2e`, `32a58d4e1`, `592c9b905`
and `8451651a9` the pin, the hosted suites and the closeout) and has never been run. Your turn shows whether its pin
is red on today's tree and green on the fix, and records one tap on the fix, picture by picture.

**Read first, yourself, in this order:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2, §7 (its last bullets
are the build terms and the environment traps); §10.9 whole, with "The architect's rulings on Unit F's proposal";
§10.10 whole ("The build" for what exists, "The stage turn, in order" for your commands, "What the turn has to
show" for your checklist); in §10.2, "The recorded tap, frame by frame"; `notes/SessionResiliencyProtocol.md`;
`Tools/hosted-run --help` and `Tools/assert-tests-ran --help`. Not the app's code, beyond what a failing line sends
you to: the design is ruled.

**Two stops.**

*Stop 1, "ready for the claim line": part A of "The stage turn, in order", and nothing more.* The revert is named
in §10.10's LIVE STATUS, committed and pushed, before it is applied. Then both schemes on the reverted tree, the
products cloned to `Products-reverted`; the fix restored from its commit; both schemes again; the `cmp` line saying
"two different apps"; then "No revert is in flight" in LIVE STATUS, committed and pushed. The tree is clean and on
the fix when you stop. Report each build's own `** TEST BUILD SUCCEEDED **` line with its start and end from `date`,
the `cmp` line, `git status --short` and the tip. Boot nothing, run no test, launch nothing.

*Stop 2, under the claim: parts B and C.* You are resumed with the claim's end time. The claim `vm-296-capture` is
then already held: you never claim. Run part B's steps 1 to 6 in order, each run through `Tools/hosted-run` as
written. When the device is shut down, release with `cd ~/dev/variorum && Tools/stage release --who vm-296-capture`
and note the time. Then part C: each run's own result line, the heights of both trees, the readings file, the clip's
moving stretch and its frame table laid beside §10.2's. Write it under "#### The turn's readings (2026-12-24)" at
the end of §10.10, flip LIVE STATUS row F6 in the same commit, commit by path, push.

**The terms for builds, as the stage holder sent them on the evening of 2026-12-24** (where the `bft` function's
first line differs, these hold). Before each start, count the builds on the machine with
`ps -axo command | grep -cE '^/Applications/Xcode.*/usr/bin/(xcodebuild|swift-build|swift-test)'` and start only at
two or fewer, waiting in the foreground otherwise. One of yours at a time, Debug only, `nice -n 10`, `-jobs 4`, into
`DerivedData/vm-296-s` and nowhere else. `df -g /` before each: below 40 GB free, no new build folder (the
`Products-reverted` clone inside this run's own folder is not one); below 25 GB, stop everything and report. Never a
Release build. If you are told of a quiet order while building, stop the build, say so in LIVE STATUS, and wait for
the word to go on.

**One rule for every command line you type, in both stops:** never spell out the installed app's folder path.
Another session's walk guard reads any process whose command line matches it as the real app running. Where a check
needs that name, bracket one letter of it (`pgrep -fl '[V]ariorum.app/Contents/MacOS'`). You never open, quit or
touch that app.

**The turn's terms.** This run's device only, by its id (`<simulator-udid>`), found by its name
as the commands do. In the device: `intelligencetasksd` disabled and booted out, the five-minute settle, then
`uptime`; nothing in this turn is timed, so the load is recorded and judges nothing. The recorded tap is the
simulator's own recording (`simctl io … recordVideo`), never the Mac's screen. No debugger, no Instruments, nothing
that makes macOS ask for a password or a permission; if any prompt appears on the Mac, type nothing, write it into
LIVE STATUS and stop.

**Halts.**
1. A run that executes 0 tests: one fresh boot with its settle and one retry into a new evidence folder, if the
   claim has ten minutes left; otherwise stop. Never a verdict.
2. The fix's pin red: take step 4's recorded tap all the same, leave step 5, shut down, release, report.
3. One of the three existing suites red on the fix, or passing only sometimes: stop after that step, shut down,
   release, and name it. No line is edited.
4. Today's tree not red for the reason §10.10 names ("THE RISE", the heights on file), or an "INCONCLUSIVE" or a
   "PREMISE" line: record it as it is, go on to step 3, and say it first in your report. It is not the wanted red.
5. Short of time: step 5 goes, whole; never steps 2 to 4. Shut down at a whole step and never past the claim's end.

**What you report, and in which words.** "Built", "tested" and "walked" are three different things. For each run:
its evidence folder, the run's own result line copied from its `result.txt` or console log, and `hosted-run`'s
verdict line. For the two trees: which tests failed on today's tree and with which message, and that the same tests
pass on the fix. The settled height on both trees. The rise's series on the fix. The glass, from the clip: the seven
points of "What the turn has to show", each answered with its picture numbers, and **what is still on screen that
is the shell's** (the strip standing early, the hint behind it, the bar's words rising without their ground),
described and not mended. If the frame, the hint and the caret part while they ride, or a height falls while
rising, or the bar still crosses the box: show it and stop. That is ruling 2's stop.

**The checkpoint rules, restated.** Commit per coherent piece and push after every commit (the pre-push guard runs
and is never bypassed). No commit trailer. Add by path, never `git add -A`. Never `git checkout` over uncommitted
work (part A's one checkout restores a committed file, and LIVE STATUS names the revert first). Every unverified
claim is PENDING. Wait in the foreground only, polling a log with `grep -q … && break; sleep 5`; never end your turn
waiting on a background run. No subagents, but at most one Sonnet lookup for an external fact. Screens, clips and
logs stay in the gitignored folders the commands name. The repo is public: nothing you commit names a session, and
her words go in only as this file already quotes them. Every time you write comes from `date`.

### 10.12 Unit F — the two tests red on both trees (a fresh session; test code only)

**You are the implementer of the mend of two tests in the run VM-296.** One session. Work only in
`~/dev/variorum-vm-296` on the branch `vm-296-capture-box-lags`. **You change no line of the app:** nothing under
`App/Variorum/VariorumMobile/` but the tests' own targets (`VariorumMobileTests/`, `VariorumMobileUITests/`), and no
existing suite (`MobileShelfLayoutBrainTests`, `MobileShelfRenderedLayoutTests`, `MobileQuickNoteTests`).

**Read first, yourself:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2, §7 whole (the bullet for the fifth lead's takeover is the build terms, and it replaces §10.11's where they differ; the last bullet is the environment traps), §10.9's rulings
block, §10.10 whole with "The turn's readings" and the rulings under it, §10.11 (the build terms, the rule for
command lines, the checkpoint rules: they bind you as written); `notes/SessionResiliencyProtocol.md`; then
`VariorumMobileUITests/MobileCaptureBoxRiseUITests.swift`, `VariorumMobileTests/MobileShelfOpeningTests.swift`,
`MobileQuickNoteBox`'s `field` in `Features/Shell/MobileQuickNote.swift` (read, never changed), and how
`MobileShelfRenderedLayoutTests` sets a text size.

**Piece 1, the words test (`testHerWordsAndTheCaretStandThroughARise`).** It typed "x" after a second tap into a
folded box holding "Kept." and read "xKept." on both trees. Propose, before building, how the turn will tell the app
from the test: where the test's tap lands against the word's end, what the probe or the field's own value can say of
the caret's place right after the tap, and one picture taken by the simulator at that moment. Then write the test so
that it holds what is true and the same on both trees: her words unchanged by the opening, and the caret where the
same tap puts it on today's tree. If the caret's place turns out to be the app's own and wrong for a writer, say so
in your closeout with the evidence; you do not mend the app.

**Piece 2, the text-size test (`theOpenBoxFollowsHerBooksAndHerTextSize`).** After the size was changed the shelf
split no more. Find why by reading, make the size reach the shelf in this test, and keep its first half (the books)
as it is. Say in your closeout, with the lines, whether `theWritingRoomHoldsAtTheLargestTextSize` tests the largest
size; do not edit it.

**Stops.** (1) "Proposed": piece 1's way of telling and piece 2's cause, committed under "### 10.13" with a LIVE
STATUS table, pushed; build nothing. (2) After the architect's word: written and built, both phone test schemes
`** TEST BUILD SUCCEEDED **` on both trees (part A's four builds again, the revert named first), the turn's commands
written with its size in minutes; stop at "built". (3) Under a claim, when resumed with its end time: the two mended
tests and the pin's rise test on both trees, each run's own result line; the device down, then the release.

**Added by the architect on 2026-12-24, before the session started.** (a) The proposal also says what the stage
turn will be: its minutes, the boot and the five-minute settle included; the tests it runs, by count, on each
tree; and what you expect of each test on each tree. The stage holder asks for these with the turn's REQUEST, and
the turn is asked for on your estimate. (b) At stop 2 the second tree's products are kept as §7's bullet for the
fifth lead's takeover says, its four conditions included: the old `Products-reverted` is removed first (say in
LIVE STATUS that no log or record reads from it: the red runs' evidence folders stay), nothing ever builds into
the new one, one `grep` shows its run file holds no absolute path back into `Build/Products`, and the hashes of
the app's executable and of the test bundle in both folders are in your report. (c) You start no build before the
architect's word on the proposal, and no run, boot or launch before you are resumed with a claim's end time.

**The architect's rulings on the mend's proposal (2026-12-24, before its build).** The proposal is §10.13
(`cd70ece13`), read whole. Its reading of where the test's tap lands (131 points past the word's end, on its line,
inside the field) and its cause for the text size (the size put on a window's traits, which the shelf never reads)
are accepted as traced; which of its four candidates moves the caret stays SUSPECTED until the turn. Each ruling
below binds the build.

1. **The reading: ACCEPTED.** One test in a class of its own, `MobileCaptureBoxCaretUITests`, six taps, judging no
   place, on both trees, with the simulator's own recording beside that class alone. One condition: **the two
   pictures after each tap must outlive a run that passes.** The build's closeout says how they are kept and with
   which command they are taken out of the run's own bundle, shown by reading before the turn. If that cannot be
   shown, the recording is the reading's picture, and the rest after each tap stays a second or more so that the
   clip shows the caret before the letter.
2. **The words test holds her words and "xKept.": ACCEPTED,** as the brief asks (the caret where the same tap puts
   it on today's tree). The test names it as today's place and not the place a writer would want, with this record
   as its one pointer, and its comment says its limit: on the real keyboard it cannot see an opening that throws the
   caret to the start; the hosted caret at 7 holds that. **After the turn, a second small edit, on the architect's
   word first:** if the reading says the tap was the test's (c or d), the tap and the expectation change as
   proposed; if it says a folded box does place the caret by the finger on a word (tap 5), the test's tap moves onto
   a word, so that the real keyboard's test can see a caret thrown. The gate's turn reads either.
3. **The reading's class comes off the branch once its readings are recorded.** It judges nothing, so it is an
   instrument and not a pin. Its commit is cited here, and by the ticket if the reading makes one. The same hand
   that makes the second edit takes it off, before the ladder.
4. **The size by SwiftUI's environment: ACCEPTED,** with the PREMISE as proposed, and the test's comment saying
   what it does not show (that the phone's own setting reaches that environment). The existing
   `theWritingRoomHoldsAtTheLargestTextSize` and its comment are not edited (ruling 8 of §10.9): ledger row 18 is
   shown by the lines on file and is a ticket at close, which carries the comment's two claims and the one-line
   check of the hosting controller's own traits.
5. **The reading runs on the fix too: ACCEPTED.**
6. **The turn: 25 minutes are asked for, eleven tests on each tree, nothing timed, the halts as proposed.** It is
   run by a FRESH runner: the proposing session stood near 385 thousand tokens at its report, so it ends at
   "built". It writes the turn's commands, under "#### The stage turn, in order" in §10.13, for a runner who has
   read §10.11's terms and halts, §7's bullet for the fifth lead's takeover, and §10.13, and nothing else.
7. **The hashes are three a folder:** the app's executable, `VariorumMobile.debug.dylib` and each test bundle. In a
   Debug build the executable is a stub, so the library's hash is the one that must differ between the two trees;
   the READY says so to the stage holder in those words.
8. **Small things, accepted:** the header's sentence in `MobileCaptureBoxRiseUITests.swift` is corrected with the
   mend; `vm-296-rise-frames.py` gains the caret's x. **Not this session's:** `MobileQuickNote.swift`'s comment
   that a tap anywhere lands the caret is an app file's. If the reading shows the box's own tap gives a caret
   without a place, it is corrected in the closeout's final comment pass, the fix having touched that file.
9. **The order at stop 2.** The test code is committed and pushed before the first build. The revert is named in
   LIVE STATUS, committed and pushed, before it is applied; "no revert is in flight" after the fix is back. The
   report at "built" has the four `** TEST BUILD SUCCEEDED **` lines with their times, the `grep` on the new run
   file, the hashes of ruling 7, the tests counted from the built bundles, and the exact minutes of the turn.

### 10.13 Unit F — the two tests' mend: the implementer's closeout

*(The implementer's: LIVE STATUS first.)*

**Not done at stop 2, by the brief:** the two tests are mended and the reading is written, and all of it is built on both trees; **no
test has run, no simulator was booted and nothing was launched.** So every "GREEN" and every place of the caret below is what is
expected, not what was read. The proposal is by reading: the code, and the evidence folders and pictures of the turns already
run. SUSPECTED means reading cannot settle it.

#### LIVE STATUS (the mend, implementer; opened 2026-12-24)

| Piece | State |
|---|---|
| N1 · Both pieces, proposed | DONE (`cd70ece13`), and ruled: §10.12, nine rulings (`60f39c470`) |
| N2 · Piece 1: the words test mended, and the reading that tells the app from the test's tap | BUILT (`5eff48290`; compiled in N4), not run. The reading is `VariorumMobileUITests/MobileCaptureBoxCaretUITests.swift` |
| N3 · Piece 2: her text size made to reach the shelf in `theOpenBoxFollowsHerBooksAndHerTextSize` | BUILT (`5eff48290`; compiled in N4), not run |
| N4 · The four builds (both test schemes on both trees), the old `Products-reverted` replaced | BUILT 2026-12-24 on `5eff48290`'s test code, one at a time, one other build on the machine at each start, 48 GB free. *Today's tree* (the revert named in this table and pushed first, `c91ad12e9`): `TK2SpikeUITests` 21:58:15 to 21:58:33, `VariorumMobile` 21:58:33 to 21:58:47. *The fix, restored from its commit:* `TK2SpikeUITests` 21:58:52 to 21:59:06, `VariorumMobile` 21:59:06 to 21:59:13. Each `** TEST BUILD SUCCEEDED **`, exit 0, no warning in the three test files. The quiet run file was made again after each UI build. **`Products-reverted` now holds a different product under the old name:** the old one was removed first; the last turn's logs name its path as the command they ran, nothing reads from it, and the red runs' evidence folders stay (`f-old-hosted`, `f-old-rise`). The hashes, the run files' paths and the tests by count are under "The build" |
| N5 · The stage turn, by a fresh runner | RUN 2026-12-24, 23:01:41 to 23:10:28, six runs, 22 of 22 tests executed, none repeated; the device shut down, then the claim released at 23:10:30. The pin red on today's tree and green on the fix; both mended tests green on both trees. The caret reading answered (c), the test's, where (a) was expected. Under "The mend's readings". TESTED; nothing walked |

No revert is in flight. (One was, 21:58:15 to 21:58:52 on 2026-12-24, for the first two builds.)

#### Piece 1, the words test: the app or the test's tap

**Where the test's tap lands, by the evidence on file.** The folded box's field stands at x 32 to 370, y 710 to 732 (the tree
XCTest printed in the first turn, evidence folder `ui`), so its middle is **(201, 721)**. In the box's own type (Iowan at 16 points; the
width checked on the second turn's picture of a folded box, whose line is 330.4 worked out and 329.7 measured) "Kept." is 37.6 points wide and ends
at **x 69.6**. The tap is **131 points past the word's end, on the word's own line and inside the field.**

**What follows from that.**
- A field that puts the caret by the finger says "the end" there. The first letter's middle is at x 38: only a tap left of that
  reads as "the start", and it would have to miss the middle by 163 points.
- A field that keeps its last caret says "the end" too: the word had just been typed and the keyboard put away.
- Both trees said "the start" ("xKept."). So **something puts the caret at 0 while the box takes it, or the tap was not where the
  frame's middle is.** Four candidates:

| | Candidate | Whose | What speaks for or against it now |
|---|---|---|---|
| a | The box's own tap sets the focus and no place (`MobileQuickNote.swift` 1224 to 1225, `.contentShape`, `.onTapGesture { focused = true }`), and the field takes the caret at its start | the app's | The only road in the app's code that gives a caret without a place. The comment at 1206 to 1208 says the field is meant to take a tap anywhere itself |
| b | The tap puts it at the end and the opening then throws it to the start: on both trees the line limit and the least height change after the caret has come | the app's | Against: in `aCaretInTheMiddleOfHerWordsStaysWhereItWasPut` a caret at 7 stays at 7 through the opening, on both trees. That was without a finger or a real keyboard |
| c | `XCUIElement.tap()` does not press the frame's middle | the test's | Not known: the runs keep no record of where XCTest pressed |
| d | `typeText` moves the caret before it types | the test's | Not known. The field's value was only ever read after the letter |

**What the probe and the field can say of the place.** The probe says **when** a field took the caret (the `caret` moment) and the heights the
box was handed, never where the caret stands; to make it say so would be an app line, so it is not proposed. The field's value
says her words and no caret. A typed letter says where the caret was, but only after typing, which leaves (d) open. So the place is read
in three ways that do not lean on each other: a picture before the letter, the letter, and the simulator's own recording.

**The reading: one test in a class of its own,** `MobileCaptureBoxCaretUITests` in `MobileCaptureBoxRiseUITests.swift`, about seventy
lines, on the shared case as it is. It judges no place. It fails only when the instrument did (no keyboard, or the words not back as
they were between two taps). The words are "one two three." (103 points, x 32 to 135). Every finger but the first is a **coordinate**, and
its point is printed beside the field's frame and the words' end.

| Tap | Box | Where | What it tells |
|---|---|---|---|
| 1 | open, keyboard up | on "two" | The control: a pressed point reaches the field and puts the caret at the finger |
| 2 | the same | the first line, past the end | The control for "past the end" |
| 3 | folded | `box.tap()`, the words test's own | Ties this run to the two on file |
| 4 | folded | the coordinate (201, 721) | (c): the same place pressed without XCTest choosing it |
| 5 | folded | on "two" | Whether the finger's place counts at all when the box is folded |
| 6 | folded | (201, 705): inside the dashed frame, above the field | Only the box's own tap can take it, so this is what (a) leaves by itself |

After each tap a second's rest, then two pictures half a second apart (`XCUIScreen.main.screenshot()`, kept in the run's bundle; two,
since the caret blinks), then the letter, the value, and the letter taken out again. Before each fold a tap past the end of the open box
puts the caret back at the end, so "it kept its last place" would still say "the end". One line a tap:
`VM296-TAP|ui|caret|<tap>|finger (x, y)|field (frame)|words end at x|"<value>"|the letter landed at <n> of 14`.

**The moment right after the tap** comes from the simulator's own recording (`simctl io … recordVideo`), run beside this class only, on
both trees. The first picture that shows a caret says where it came. On the fix it answers (b) by itself: there the box stands one
line high with the caret in it for about eight pictures before it opens (the last clip's 2 to 9). The start is x 32 and the end
x 135, so the eye tells them. `vm-296-rise-frames.py` looks for the caret at x 28 to 40 only; it gains the caret's x.

**How the answer is read**

| The reading | The verdict |
|---|---|
| 1 and 2 at the finger; 3 to 6 all at the start; the first picture already at x 32 | **The app's, (a).** A ticket, and hers to hear |
| The same, but the first picture shows the caret at the end and a later one at x 32 | **The app's, (b):** the opening moves it, on both trees |
| 3 at the start, 4 and 5 at the finger | **The test's, (c)** |
| The picture before the letter at the end, the letter at the start | **The test's, (d)** |
| 4 at the start, 5 on the word | The finger counts on her words and not past them: said as read, and the ticket's to place |
| 1 or 2 not at the finger | Nothing is known of the app: this simulator's taps place no caret. A real finger has to say |

**Expected: the app's, by (a). SUSPECTED,** on the two inferences above and on the box's tap being the only road in the code that
gives a caret without a place. *Why* the field then stands at 0 and not at its last place is not traced here; that is the ticket's.

**The words test itself, mended so that it can be built before the answer is known.** It keeps the very tap whose outcome is on file
on both trees (`tapAndRead`, `box.tap()`), so it is green on both whichever way the reading falls:
- *held as now:* the words are "Kept." when the box folds and when it has opened again;
- *held anew:* the next letter gives **"xKept."**, named in the test as the place today's tree gives that tap, not the place a writer
  would want, with this record as its one pointer;
- *said in its comment and in the file's header:* on the real keyboard it cannot see an opening that throws the caret to the start,
  because it stands there already. That is held by the hosted caret at 7. The header's sentence "Her words and the caret stand through
  it" is corrected with it.

If the reading says (c) or (d), the asserted tap changes to the finger's coordinate and the expectation to "Kept.x". That is a second
edit after the turn, and the gate's turn, where the UI classes run by name, reads it.

#### Piece 2, the text-size test: why the size never reached the shelf

**The cause.** The test puts the size on the **window's** trait overrides (`MobileShelfOpeningTests.swift` 298). That window is made
without a scene (`UIWindow(frame:)`, `MobileSurfaceDriver.swift` 218). The shelf does not read traits: it reads SwiftUI's own
text size (`@Environment(\.dynamicTypeSize)`, `MobileShelfView.swift` 93) and hands it to the split as one line of the box
(`quickEntryLineHeight(voice:typeSize:)`, 134 to 135). The split runs again only when a value it reads changes, and it did not run
again: 13 heights for 13 books and none after, on both trees. **So the override never became the environment's size.**

**Shown twice, not only here.** `theWritingRoomHoldsAtTheLargestTextSize` sets the size the same way *before* the box opens, so it is not a
matter of when. On the last turn (`f-new-hosted/console.log` 186 and 191):

| 320 × 693, 40 books | Books | Writing |
|---|---|---|
| The default size | 295.67 | 295.33 |
| "AX5" by the window's override | 295.67 | 295.33 |
| What the rule gives at AX5 there | 126.4 | **464.57** (six lines of 67.4, and the box's chrome of 60) |

A cold review of 2026-08-30 measured the same nothing on that test (`mobile-batch-5-cold-review.md`, the finding on the largest-Dynamic-Type
pin) and put it down to Terminal's type, which did not scale then. It scales now, and the override still changes nothing, so the
voice was not the cause.

*Why* UIKit does not carry it from this window to SwiftUI is SUSPECTED to be the missing scene. One line would settle it (the hosting
controller's own `traitCollection` after the override); the mend does not need it, and it goes with the ticket.

**The mend.** The size is set where the shelf reads it. The shelf in hand is hosted inside a small view of the test's own, holding one
observable size:

```swift
/// The shelf at a text size the test can change while it stands; the device's own until the test names one.
private struct SizedShelf: View {
    let shelf: MobileShelfView<EmptyView>
    let size: SizeInHand                     // @Observable: var now: DynamicTypeSize?
    var body: some View {
        let named = size.now
        shelf.transformEnvironment(\.dynamicTypeSize) { if let named { $0 = named } }
    }
}
```

The shelf keeps its place in the tree, so the box stays open across the change, and until a test names a size nothing differs for the
seven other tests of the suite. The road is the one this target's other suites use to stand at a size (`.dynamicTypeSize(_:)`), on this very view in
`MobileShelfMarkerColumnTests` 82, where the size does arrive: that pin measured a column 28 points wider at AX5.

**The test, after:** its first half is not touched. Its second begins a fresh list of heights, names `.accessibility5`, lets the shelf
settle and rings the clock as now, and holds: *PREMISE* the largest size settles higher than the books left it (464.57 against 434), so
that a shelf deaf to the size is red here and not green by chance; the last height given is that one; and it is drawn there. That
the check can fail is on file: with the size not arriving it read 434 against 464.57 and was red.

**What it will not show:** that the phone's own setting reaches SwiftUI's environment. That is the system's part, and no test in this target
shows it.

**`theWritingRoomHoldsAtTheLargestTextSize` does NOT test the largest size** (`MobileShelfLayoutTests.swift` 755 to 774; not edited). It
sets the size at 762 to 763 on the same window without a scene, renders the default size's split (the table above), and asks at 770 to 772 only for
the default size's floor (204, less a point), which any size gives. Its comment (748 to 754) says the override travels as on a device and that
Terminal's type is fixed; neither holds now. Ledger row 18 can be written as shown. Whether her room holds at the largest size on that
smallest screen is, by the rule, yes (464.57 of 591); on glass it has not been read.

#### The stage turn proposed (nothing in it is timed; no quiet window)

**Ask for 25 minutes; about 16 are expected.** The rest is one fresh boot with its settle and one retry of the longest run (5.6 and
2.2 minutes), for a run that executes 0 tests.

| Step | Minutes | From |
|---|---|---|
| Boot, `intelligencetasksd` off, accessibility armed, the five-minute settle | 5.6 | the last turn, claim to first run |
| Today's tree: `MobileShelfOpeningTests`, 8 tests | 0.8 | 47 s for 13 |
| Today's tree: `MobileCaptureBoxRiseUITests`, 2 tests | 2.2 | 133 s |
| Today's tree: `MobileCaptureBoxCaretUITests`, 1 test, recorded | 1.8 | an estimate: a launch and six taps |
| The fix: the same three | 4.8 | |
| Down, then the release | 0.3 | |

**Eleven tests on each tree, twenty-two in all.** The three this unit is about are among them; suites are named by type, so their
neighbours run too. The hosted eight are all wanted, since the hand that hosts the shelf changes under every one of them.
`MobileShelfOpeningRuleTests` (5, pure) and the three existing suites are left out: nothing under them changes, and the gate runs them.

| Test | Today's tree | The fix |
|---|---|---|
| **The pin,** `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` | **RED:** "THE RISE", four taps "handed 542, above the 248 it settles at", and "THE WAY BACK" | **GREEN** |
| **Mended:** `testHerWordsAndTheCaretStandThroughARise` | GREEN | GREEN |
| **Mended:** `theOpenBoxFollowsHerBooksAndHerTextSize` | GREEN, ending at 464.57 | GREEN, the same number |
| `aCaretInTheMiddleOfHerWordsStaysWhereItWasPut` | GREEN | GREEN |
| The six other tests of `MobileShelfOpeningTests` | RED, each with the message on file | GREEN |
| `testWhereATapLeavesTheCaret` (the reading; it judges no place) | Passes. SUSPECTED: taps 1 and 2 at the finger, 3 to 6 at the start | Passes, the same six places |

So `hosted-run` answers RED for two of today's tree's three runs, which is wanted, and GREEN for the third and for all three on the fix. The heights: 542 then 248
on today's tree, 84 until it opens and then 248 on the fix.

**Halts.** 0 executed: one fresh boot and one retry, then stop. The pin not red on today's tree for that reason, or red on the fix; a
mended test red on either tree; an INCONCLUSIVE line: finish the step, shut down, release, report; no line changes in the turn.
Short of time: the reading on the fix, which runs last, is dropped, and nothing else is.

**The builds before it (stop 2),** by §7's terms: the old `Products-reverted` is removed first. The last turn's logs name that path as the command they ran;
none reads anything from it, and the readings are in the evidence folders. Its successor holds a different product under the same
name, which LIVE STATUS will say. Today's run files hold no absolute path (`__TESTROOT__` only); the new ones are shown the same. The
hashes given will be three a folder: in a Debug build the app's executable is a 40 KB stub and its code is in
`VariorumMobile.debug.dylib`, so **the library's hash is the one that shows two different apps.** The two test bundles should be the same in both
folders, as they are today.

#### Where a ruling is wanted

1. **The words test holds "xKept.".** §10.10's ruling 2 asks for the same place on both trees if the cause is the app's; this holds it
   before the cause is shown. *The other arm:* hold her words only, and say nothing of the caret on the real keyboard. Recommended:
   hold it, named as what is so and not as what is right.
2. **The reading's class after the turn.** Recommended: it comes off the branch once it is read (its commit is cited by the ticket, whose
   first pin would be tap 4 with "the end"). *The other arm:* it stays, ungated, as the ticket's instrument.
3. **The size by SwiftUI's environment** and not by a trait on a window with a scene. Recommended: the environment, the road the
   shelf reads and this target already uses. *The other arm* is closer to a device and may raise a real keyboard, which this suite must not.
4. **The reading on the fix too** (1.8 minutes, in the 16). Recommended: yes, since only there does the box stand one line high with
   the caret in it, which is what parts (a) from (b).

#### The build (stop 2: built, not tested, not walked)

**What was written** (`5eff48290`, test code only; no line of the app and no existing suite):

- **The words test** (`testHerWordsAndTheCaretStandThroughARise`): the same tap as on file; her words as before; the next letter gives
  "xKept.", named as where today's box leaves the caret and not where a writer would want it, with its limit said in the comment. The
  file's header is corrected.
- **The reading** (`VariorumMobileUITests/MobileCaptureBoxCaretUITests.swift`, one test, `testWhereATapLeavesTheCaret`): the six taps.
- **The text-size test** (`theOpenBoxFollowsHerBooksAndHerTextSize`): the size set in the environment (`SizedShelf`), a fresh list of
  heights after it, the PREMISE, and the drawn height. Its comment says what it does not show.
- **`vm-296-rise-frames.py`** gives the caret's x. On the last clip's 52 pictures its tops are what they were, each at x 32.0.

**What differs from the proposal, and why**

1. The reading's class has a file of its own, not the pin's, so that taking it off the branch is one deleted file.
2. The tap that puts the caret back at the end before a fold is made only when the caret is not there already: a tap on a standing caret
   opens the edit menu, which could take the next touch.
3. Each tap's line carries its time instead of the words' end, which is the same number each time (x 135) and is in the file's comment.

**How the pictures outlive a run that passes** (ruling 1). Each is an attachment with `lifetime = .keepAlways`. The run file's
`keepNever` is for the system's own attachments only. **Shown on file:** `turn2-open` ran from the same quiet run file, passed, and its bundle
gives back the one picture that test had kept the same way; so do the timelines of `f-new-clip`, which passed too. The command is
`xcrun xcresulttool export attachments --path <evidence>/result.xcresult --output-path <folder>`, tried on that bundle with the renaming below.

**The products**

| First 16 of the SHA-256 | The fix (`Build/Products`) | Today's tree (`Products-reverted`) |
|---|---|---|
| `VariorumMobile.debug.dylib` (**the app's code**) | `9501451cef914b9c` | `6325aeb37d7a81d0` |
| `VariorumMobile` (the 40 KB stub) | `fcb5e6268cd5f0ed` | `2f92ff2fc59dc0f9` |
| `VariorumMobileTests` | `f8256ae8a7eca146` | `c5da7ae075769b8d` |
| `VariorumMobileUITests` | `3adb6232ab312585` | `3adb6232ab312585` |

- **Which is which:** the fix's library calls `boxMotion` once, today's never. Both libraries are, to the byte, the ones the last turn ran.
- **The two hosted bundles differ in 332 bytes and hold the same tests:** their code, strings and constants (`__text`, `__cstring`, `__const`)
  are identical; the link's own id is not. They were built from one commit.
- **The run files:** in all three of `Products-reverted`, `Build/Products` 0 times and `/Users/` 0 times; every product by `__TESTROOT__`.
- **The tests, counted from the built bundles, the same in both folders:** `MobileShelfOpeningTests` 8, `MobileCaptureBoxRiseUITests` 2,
  `MobileCaptureBoxCaretUITests` 1. Eleven a tree.

#### The stage turn, in order

For a runner who has read §10.11's terms and halts, §7's bullet for the fifth lead's takeover, and this section. From `App/Variorum/` in
this worktree. The claim is `vm-296-capture`, **25 minutes**, held already when you are resumed: you never claim. Nothing is timed, so no
quiet window. **Everything is built; you build nothing, and no line of code changes in the turn.**

**A, before the claim (reading only).** The tree clean; the products as built:

```sh
D=Debug-iphonesimulator/VariorumMobile.app/VariorumMobile.debug.dylib
shasum -a 256 DerivedData/vm-296-s/{Build/Products,Products-reverted}/$D | cut -c1-16      # 9501451cef914b9c, then 6325aeb37d7a81d0
ls -d DerivedData/vm-296-s-evidence/n-* 2>/dev/null     # "no matches found": hosted-run refuses a used folder
```

**B, under the claim.** Each step's shell begins with this block.

```sh
UDID=<simulator-udid>;  DEST="platform=iOS Simulator,id=$UDID"
NEW=DerivedData/vm-296-s/Build/Products;  OLD=DerivedData/vm-296-s/Products-reverted
XM=VariorumMobile_VariorumMobile_iphonesimulator27.1-arm64.xctestrun
XQ=TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64-quiet.xctestrun
E=DerivedData/vm-296-s-evidence;  SCREENS=../../notes/plans/vm-296-screens
run() {   # <evidence> <at least> <run file> <suite>
  ../../Tools/hosted-run --targeted --evidence $E/$1 --expect-at-least $2 \
    -- xcodebuild test-without-building -xctestrun "$3" -destination "$DEST" -only-testing:$4; }
caret() {   # <old|new> <products>: the reading, with the simulator's own recording beside it
  xcrun simctl io "$UDID" recordVideo --codec=h264 --force $SCREENS/caret-$1.mp4 & REC=$!
  sleep 2;  run n-$1-caret 1 $2/$XQ VariorumMobileUITests/MobileCaptureBoxCaretUITests
  kill -INT $REC; wait $REC; }

# 1 — boot, quiet the crash-looping daemon, arm accessibility, settle five minutes (5.6 min)
xcrun simctl boot "$UDID" && xcrun simctl bootstatus "$UDID" -b
xcrun simctl spawn "$UDID" launchctl disable system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" launchctl bootout system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" defaults write com.apple.Accessibility ApplicationAccessibilityEnabled -bool true
sleep 150                  # twice, each in a call of its own if the shell cuts long ones short
sleep 150; uptime

# 2 — TODAY'S TREE (4.8 min): RED, RED, GREEN are the wanted answers
run n-old-hosted 8 $OLD/$XM VariorumMobileTests/MobileShelfOpeningTests
run n-old-rise 2 $OLD/$XQ VariorumMobileUITests/MobileCaptureBoxRiseUITests
caret old $OLD

# 3 — THE FIX (4.8 min): GREEN three times. Start the last line only with four minutes or more of the claim left
run n-new-hosted 8 $NEW/$XM VariorumMobileTests/MobileShelfOpeningTests
run n-new-rise 2 $NEW/$XQ VariorumMobileUITests/MobileCaptureBoxRiseUITests
caret new $NEW

# 4 — down (0.3 min), then the release, and its time noted
xcrun simctl shutdown "$UDID"
(cd ~/dev/variorum && Tools/stage release --who vm-296-capture); date
```

**The minutes:** 5.6 + 4.8 + 4.8 + 0.3 = 15.5, about 16 with the gaps, of 25. The rest is for halt 1.

**What each test should say:** the table under "The stage turn proposed". In short, `n-old-hosted` 2 of 8 green (the mended text-size test and the
caret at 7), `n-old-rise` 1 of 2 (the mended words test), everything else on the six runs green but the pin on today's tree, which is red.

**Halts** (§10.11's 1 stands as written; its 2 to 5 are replaced by these):
1. 0 tests executed: one fresh boot with its settle and one retry into a new folder (`…-b`), if ten minutes of the claim are left; else stop.
2. The pin green on today's tree, or red there with another message than "THE RISE … handed 542, above the 248"; or red on the fix.
3. One of the two mended tests red on either tree.
4. An "INCONCLUSIVE" or a "PREMISE" line in any run.
   For 2, 3 and 4: finish the run you are in, go on with the steps that are left if the time allows, change nothing, and say it first in the
   report. For the pin red on the fix: finish the run, shut down, release, report.
5. Short of time: the last line of step 3 is dropped, and nothing else.

**C, after the release (no stage needed).** The first block of B again, then:

```sh
FIX=../../notes/plans/fixes
grep -hE 'Test run with|Executed [0-9]+ test|VERDICT' $E/n-*/result.txt
grep -h '|heights|' $E/n-old-rise/console.log;  echo ---;  grep -h '|heights|' $E/n-new-rise/console.log
grep -hE 'THE RISE|THE WAY BACK|INCONCLUSIVE|PREMISE|xKept' $E/n-*-rise/console.log $E/n-*-caret/console.log
grep -hE 'recorded an issue|failed after|passed after' $E/n-old-hosted/console.log $E/n-new-hosted/console.log
grep -h '|ui|caret|' $E/n-old-caret/console.log;  echo ---;  grep -h '|ui|caret|' $E/n-new-caret/console.log
grep -h 'VM296-TAP|' $E/n-*/console.log > $FIX/vm-296-mend-readings.txt

for t in old new; do
  # the twelve pictures of a run, by name, and each caret's place (a blink leaves "none" in one of a pair)
  xcrun xcresulttool export attachments --path $E/n-$t-caret/result.xcresult --output-path $SCREENS/caret-$t-kept
  python3 - $SCREENS/caret-$t-kept <<'PY'
import json, os, re, sys
out = sys.argv[1]
for test in json.load(open(out + '/manifest.json')):
    for a in test['attachments']:
        if a['exportedFileName'].endswith('.png'):
            name = re.sub(r'_\d+_[0-9A-F-]{36}', '', a['suggestedHumanReadableName'])
            os.rename(f"{out}/{a['exportedFileName']}", f"{out}/{name}")
PY
  python3 $FIX/vm-296-rise-frames.py $SCREENS/caret-$t-kept
  # the recording: every picture that differs from the one before it; then the first six of each time a caret comes
  mkdir -p $SCREENS/caret-$t
  ffmpeg -v info -y -i $SCREENS/caret-$t.mp4 -vf "mpdecimate=hi=256:lo=128:frac=0.001,showinfo" -fps_mode passthrough \
    $SCREENS/caret-$t/%04d.png 2> $SCREENS/caret-$t/frames.log
  python3 $FIX/vm-296-rise-frames.py $SCREENS/caret-$t > $SCREENS/caret-$t/measured.txt
  echo "== $t"; awk -F'|' '{c=($3 ~ /none/)?0:1} c && gone>=15 {n=6; print "---"} {gone=c?0:gone+1} n-->0 {print}' $SCREENS/caret-$t/measured.txt
done
```

- **In the last list** the first group is the launch's first tap, on an empty box; the four after it are taps 3 to 6. (Tried on the first turn's clip,
  which has two taps: two groups.) If the groups do not come out as five, take the taps by the clock in their lines.
- **What to write,** under "#### The mend's readings" at the end of this section, LIVE STATUS row N5 flipped in the same commit: each run's own
  result line and `hosted-run`'s verdict; test by test on both trees; the heights; the two size numbers (434 and 464.57 are expected); then
  the six taps in one table a tree: the finger, the caret's x in the kept picture **before the letter**, where the letter landed, and for taps 3 to 6 the
  caret's x in the recording's **first** picture that shows it and whether it moves after. x 32 is the start, x 62 to 89 is "two", x 135 is the end.
- **Then the verdict,** by the table "How the answer is read", in its words. It is a reading and not a judgment of the app: whose it is, and what
  follows, is the architect's (§10.12's rulings 2 and 3).

#### The mend's readings (2026-12-24)

**Other than predicted, first: the caret reading, on both trees alike.** Taps 3 to 6 were expected at the start (SUSPECTED). Only tap 3, the
element's own tap, left the caret there; 4, 5 and 6 did not. Every other test went as predicted, on both trees. No halt was met, nothing was
dropped, no run was repeated, no line was changed. Nothing here is walked. (The "Not done at stop 2" line at this section's head is the build's; this is the
turn it waited for.)

**The turn.** The claim from 22:56:06; the device up by 22:56:33, `intelligencetasksd` off (it was not running: the last turn's `disable` still
stood), accessibility armed, five minutes settled (load at 23:01:35: 5.86, 14.71, 10.53, falling); the runs from 23:01:41 to 23:10:28; the
device shut down, then the claim released at **23:10:30**. No "INCONCLUSIVE" and no "PREMISE" line in any run. The recorder stopped about a second
after its INT, both times. (`n-old-hosted`'s meta names two new crash reports, both `AppIntentsLiveEntityService`, a system service's and not the
app's.) Each run's folder is under `App/Variorum/DerivedData/vm-296-s-evidence/`. The four UI runs' own lines are from `console.log`.

| Run | Tree | Executed of named | The run's own result line | `hosted-run`'s verdict |
|---|---|---|---|---|
| `n-old-hosted` | today's | 8 of 8 | "✘ Test run with 8 tests in 1 suite failed after 16.909 seconds with 10 issues." | RED (1), 2 passed, 6 failed |
| `n-old-rise` | today's | 2 of 2 | "Executed 2 tests, with 2 failures (0 unexpected) in 133.844 (133.853) seconds" | RED (1), 1 passed, 1 failed |
| `n-old-caret` | today's | 1 of 1 | "Executed 1 test, with 0 failures (0 unexpected) in 79.898 (79.903) seconds" | GREEN (0) |
| `n-new-hosted` | the fix | 8 of 8 | "✔ Test run with 8 tests in 1 suite passed after 18.955 seconds." | GREEN (0) |
| `n-new-rise` | the fix | 2 of 2 | "Executed 2 tests, with 0 failures (0 unexpected) in 132.595 (132.601) seconds" | GREEN (0) |
| `n-new-caret` | the fix | 1 of 1 | "Executed 1 test, with 0 failures (0 unexpected) in 80.014 (80.019) seconds" | GREEN (0) |

**Test by test, beside its prediction**

| Test | Today's tree: predicted, read | The fix: predicted, read |
|---|---|---|
| **The pin,** `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` | RED, **RED** for the reason named: "THE RISE", all four taps "handed 542, above the 248 it settles at" and "it fell from 542 to 248 while it rose"; "THE WAY BACK", all four "it grew from 248 to 542 while it folded" | GREEN, **GREEN** |
| **Mended:** `testHerWordsAndTheCaretStandThroughARise` | GREEN, **GREEN** | GREEN, **GREEN** |
| **Mended:** `theOpenBoxFollowsHerBooksAndHerTextSize` | GREEN, **GREEN** | GREEN, **GREEN** |
| `aCaretInTheMiddleOfHerWordsStaysWhereItWasPut` | GREEN, **GREEN** | GREEN, **GREEN** |
| `aKeyboardsRiseGivesTheBoxItsSettledHeightOnce` · `withNoKeyboardTheBoxOpensInThePageAsItStands` · `aRoomStillChangingIsWaitedOut` · `withoutTheCaretTheBoxStaysOneLine` · `theBoxOnlyFoldsAsTheKeyboardLeaves` (the room first, one of its three ways) · `aKeyboardThatChangesUnderAnOpenBoxNeverOvershoots` | RED, **RED,** all six, each with the messages of the last turn and no other | GREEN, **GREEN,** all six |
| `testWhereATapLeavesTheCaret` (it judges no place) | Passes, **passes;** the places are not the ones suspected | Passes, **passes;** the same six places as today's tree |

**The text size: what green proves.** The last height the shelf gave is within half a point of the height the test works out at the largest
size, that height is more than a point over the one with 13 books, and the box is drawn there. A passing run prints neither number: 434 and 464.57 are
the rule's, not read in this turn. So the size now reaches the shelf, on both trees.

**The heights.** *Today's tree:* 542, 248, 248, 248 on every rise, the words test's second tap included, and 542, 84, 84, 84 on every way back: the last turn's
lines, to the number. *The fix:* 84, 84, 84, 84, 248 on every rise (on the last turn a launch's first opened one pass sooner), and 248, 84, 84, 84, 84 on every way back. **The settled height is 248 on both.**

**The six taps.** The words are "one two three."; x 32 is the start, 62 to 89 is "two", 135 is the end. "Before the letter" is the first kept
picture of each pair; in every second one the caret is blinked off. The recording begins to tell at tap 3.

*Today's tree*

| Tap | Finger | Caret before the letter | The letter landed at | Recording: first picture with a caret | Does it move before the letter |
|---|---|---|---|---|---|
| 1 open, on "two" | (76, 263) | x 88.7 | 7 of 14 | | |
| 2 open, past the end | (201, 263) | x 134.7 | 14 of 14 | | |
| 3 folded, the element's own tap | XCTest's own | **x 32.0** | **0 of 14** | 0384, x 32.0 | No |
| 4 folded, past the end | (201, 721) | x 134.7 | 14 of 14 | 0547, x 134.7 | No |
| 5 folded, on "two" | (76, 721) | x 88.7 | 7 of 14 | 0666, x 88.7 | No |
| 6 folded, on the margin | (201, 705) | x 134.7 | 14 of 14 | 0784, x 134.7 | No |

*The fix*

| Tap | Finger | Caret before the letter | The letter landed at | Recording: first picture with a caret | Does it move before the letter |
|---|---|---|---|---|---|
| 1 open, on "two" | (76, 263) | x 88.7 | 7 of 14 | | |
| 2 open, past the end | (201, 263) | x 134.7 | 14 of 14 | | |
| 3 folded, the element's own tap | XCTest's own | **x 32.0** | **0 of 14** | 0377, x 32.0 | No |
| 4 folded, past the end | (201, 721) | x 134.7 | 14 of 14 | 0566, x 134.7 | No |
| 5 folded, on "two" | (76, 721) | x 88.7 | 7 of 14 | 0692, x 88.7 | No |
| 6 folded, on the margin | (201, 705) | x 134.7 | 14 of 14 | 0823, x 134.7 | No |

(The recordings gave five groups each, as foreseen: the launch's first tap on the empty box, then taps 3 to 6. "No" is every picture from the first with
a caret to the letter, about 2.2 s, the opening included. One picture of tap 4 on today's tree, 0581, reads x 136.0 as the caret fades in, and 134.7 in the next.)

**The verdict, by the table "How the answer is read": "3 at the start, 4 and 5 at the finger": "The test's, (c)".** The controls hold: 1 and 2 are at
the finger. What the reading adds to that row, as read:
- **(b) and (d) are ruled out for tap 3:** the caret is at the start in the first picture that shows it, on the fix with the box still one line high, and it is there
  before the letter.
- **(a) is not what was seen:** tap 6, which by the proposal only the box's own tap can take, left the caret at the end and not at the start. Whether by the field's
  last place or by the finger's nearest cannot be told: both are the end there.
- **Nothing before the tap parts 3 from the others.** Before every fold the caret stood after the last word. Before 4 and 6 a tap had put it back there; before 3 and 5
  it stood there already, and 5 went to the finger.
- **Not shown: where XCTest pressed.** Its log says "Tap "shelf.writingRegion" TextField" and no point, so (c)'s own wording, that `tap()` does not press the
  frame's middle, is SUSPECTED as the mechanism. What is shown is that the element's own tap and a press on the coordinate of the field's middle leave the caret in two places.
- **By a pressed point, a tap into the folded box puts the caret by the finger,** on a word and past the end, on both trees. A real finger on a phone was not read.

So the words test's "xKept." is what the element's own tap gives, on both trees. What follows for that test and for the reading's class is the architect's
(§10.12, rulings 2 and 3); nothing was edited.

**Where the pictures are** (local, never committed), in `notes/plans/vm-296-screens/`: the recordings `caret-old.mp4` and `caret-new.mp4`; their changed pictures
with `measured.txt` and `frames.log` in `caret-old/` (1,015) and `caret-new/` (1,060), about 390 MB each and made again by part C's commands; the twelve
kept pictures of each run in `caret-old-kept/` and `caret-new-kept/`. Every line the instrument printed is in
`notes/plans/fixes/vm-296-mend-readings.txt`.

**The architect's reading of the mend's turn, and its rulings (2026-12-24, after the release).** Checked by the
orchestrator itself, from the six evidence folders before the runner's write-up came: each run's own result line
and `hosted-run`'s verdict, each test's outcome, and the reading's twelve printed lines. The claim was held from
22:56:06 and released at about 23:10:30, the device shut down first; no run was repeated and none executed 0.

1. **Every test went as predicted, eleven executed of eleven named on each tree.** Today's tree: the hosted suite
   "✘ Test run with 8 tests in 1 suite failed after 16.909 seconds with 10 issues." (2 passed, the mended text-size
   test and the caret at 7; 6 failed, as wanted); the pin's class "Executed 2 tests, with 2 failures (0 unexpected)
   in 133.844 (133.855) seconds" (the pin red, the mended words test green); the reading passed. The fix: "✔ Test
   run with 8 tests in 1 suite passed after 18.955 seconds."; "Executed 2 tests, with 0 failures (0 unexpected) in
   132.595 (132.605) seconds"; the reading passed. So the pin is proven again from the mended file, and **both
   mended tests are TESTED green on both trees.** Not run in this turn: the three existing suites, the rule's own
   five tests and the whole tap suite; they ride the gate's turn (ledger row 19).
2. **The caret before her words was the test's own way of tapping, not the app's (the proposal's candidate c).**
   The proposal had SUSPECTED the app (its candidate a, all folded taps at the start); the reading says otherwise.
   The same six places on both trees. With the box open, a tap on a word put the letter at the finger (7 of 14) and
   a tap past the end at the end (14). With the box folded: a finger's coordinate past the end, at the very point
   that is the field's middle, gave the end (14); on a word, the finger's place (7); on the dashed margin, the end
   (14). Only XCTest's own tap on the element left the caret at the start (0). Where that call presses is not
   known and is not this run's. **Ledger row 17 closes: no bug of the app's, no ticket.** The app's own comment
   that a tap anywhere lands the caret stands as it is.
3. **The second small pass, by a fresh implementer, test code only, its proposal in one paragraph first** (ruling
   2 of the rulings on the proposal). The words test taps the folded box by a finger's coordinate on a word of her
   text and holds the letter at the finger, on both trees, so that the real keyboard's test can see a caret thrown
   by the opening. Its constant "xKept." and the comment that names it today's place go: that comment is false
   now. The reading's class (`MobileCaptureBoxCaretUITests.swift`, one file, `5eff48290`) comes off the branch
   (ruling 3). Both phone test schemes are built again on both trees, and the words test is seen green on both in a
   short turn, or in the gate's turn if the stage holder places them together: the next lead's call with it.
4. **The text-size test** is green on both trees. A passing run prints no number: green means the last height
   given was within half a point of the height the test works out at the largest size, that this is more than a
   point over the height with 13 books, and that the box is drawn there. 434 and 464.57 are the rule's numbers and
   were not read in this turn. Ledger row 18 stands as a ticket at close.
5. **Unit F's own tests are now green on the fix** (hosted 8 of 8, the pin's class 2 of 2). What is owed is in §9's
   last row.

### 10.14 Unit F — the mend's stage turn's runner (a fresh session; it runs and records; it builds nothing and changes no line of code)

**You are the runner of the mend's stage turn in the run VM-296.** One session. Work only in `~/dev/variorum-vm-296` on
the branch `vm-296-capture-box-lags`. You write no app code and no test code and you build nothing: both trees'
products stand. If a run seems to need a code change or a build, you stop and report.

**What you are running.** Two of Unit F's own new tests were red on both trees (§10.10, "The turn's readings"). They
are mended in test code and both trees' products are built with the mended tests (§10.13, "The build"). Your turn
shows three things: that the pin is still red on today's tree and green on the fix; that the two mended tests are
green on both trees; and, as a reading that judges nothing, where a tap leaves the caret (§10.13, Piece 1).

**Read first, yourself, in this order:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2, §7 whole (the bullet for
the fifth lead's takeover is the stage holder's terms; the last bullet is the environment traps); in §10.10, "The
turn's readings" down to the rulings under them (the messages on file that today's tree is expected to repeat); §10.11
from "The terms for builds" to its end (the rule for every command line, the turn's terms and the checkpoint rules
bind you as written; its two stops and its halts 2 to 5 are replaced by this section's and §10.13's); §10.12 with the
architect's rulings under it; §10.13 whole ("The stage turn, in order" is your commands, "The stage turn proposed" is
what each test should say); `notes/SessionResiliencyProtocol.md`; `Tools/hosted-run --help` and
`Tools/assert-tests-ran --help`. Not the app's code, beyond what a failing line sends you to.

**Two stops.**

*Stop 1, "ready for the claim line": read in, then part A of "The stage turn, in order", and nothing more.* The tree
clean and on the tip the orchestrator names; the two libraries' hashes as §10.13 has them, different from each
other; no evidence folder `n-*` standing; the device shut down. Boot nothing, run no test, launch nothing, build
nothing. Report those four facts and that you can start within two minutes.

*Stop 2, under the claim: parts B and C.* You are resumed with the claim's end time. The claim `vm-296-capture` is
then already held: you never claim. Run part B's steps 1 to 4 in order, each run through `Tools/hosted-run` as
written. When the device is shut down, release with `cd ~/dev/variorum && Tools/stage release --who vm-296-capture`
and note the time from `date`. Then part C, and write the readings under "#### The mend's readings" at the end of
§10.13 as that section says, LIVE STATUS row N5 flipped in the same commit, committed by path and pushed.

**Halts:** §10.13's five, as written there. **A test that goes other than predicted is the result, not a reason for a
second run** (the stage holder's word): the one retry is only for a launch that executed 0 tests after one fresh
boot. Never past the claim's end. No line is edited in the turn.

**What you report, and in which words.** "Built", "tested" and "walked" are three different things; nothing in this
turn is walked. For each of the six runs: its evidence folder, the run's own result line copied from its
`result.txt` or console log, the tests executed against the tests named (8, 2 and 1 on each tree: eleven of eleven),
and `hosted-run`'s verdict line. Then **each test's outcome beside its prediction, on both trees,** and first of all
any that went other than predicted. The text-size test's two numbers. The caret reading's six lines for each tree,
as printed, and its verdict in the words of §10.13's table "How the answer is read", marked SUSPECTED where the table
does not decide it; where the kept pictures and the clips are (they stay local, in the gitignored folders the
commands name). The time the claim was released.

**The architect's rulings on the runner's four notes (2026-12-24, before the turn).** The runner read in and stopped
at "ready for the claim line"; it found nothing that blocks the turn.
1. **The text-size test's two numbers.** A passing run prints neither. The readings say what green proves (the
   last height given is within half a point of the height the test works out at the largest size, which is more
   than a point over the height with 13 books, and the box is drawn there) and give 434 and 464.57 as the rule's
   numbers, not as read in the turn. No line changes and nothing is built for it.
2. **The four UI runs' own result lines** are taken from each run's `console.log`.
3. **The recorder's stop** is waited for 20 seconds at most; if it is still running then, the turn goes on, the
   readings say so, and the device's shutdown ends it. The test command does not change.
4. **The halts are those of "The stage turn, in order".**

### 10.15 Unit F — the words test's second pass (a fresh session; test code only)

**You are the implementer of the second small pass in test code of the run VM-296.** One session. Work only in
`~/dev/variorum-vm-296` on the branch `vm-296-capture-box-lags`. **You change no line of the app.** Your files are
`App/Variorum/VariorumMobileUITests/MobileCaptureBoxRiseUITests.swift` (the words test, its constant, its comments,
the header's sentence), `App/Variorum/VariorumMobileUITests/MobileCaptureBoxCaretUITests.swift` (deleted whole), and,
only if a press by a point needs one helper there, the shared case in `MobileCaptureBoxTapUITests.swift` (say so in
the proposal). No other test, no existing suite, nothing under `VariorumMobile/`, `Shared/` or `Sources/`.

**Read first, yourself:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2, §7 whole (its last bullet of the
stage holder's terms is the one in force; its last bullet of all is the environment traps); §10.12's rulings 2, 3
and 8; in §10.13, "The build", "The stage turn, in order", "The mend's readings" and the architect's rulings under
them; §10.11 for the rule on command lines and the checkpoint rules, which bind you as written;
`notes/SessionResiliencyProtocol.md`; then the two test files named above and `CaptureBoxTapCase`.

**What the reading settled** (§10.13, on both trees alike). A press at a point in the folded box puts the caret by
the finger: on a word (the point 44 pt into the field on its first line, the words "one two three.") the next
letter landed at 7 of 14; past the end and on the dashed margin, at the end. Only `XCUIElement.tap()` on the element
left the caret at the start. So the words test's "xKept." is what the element's own tap gives, and its comment,
which calls that the place today's box leaves the caret, is false now.

**The pass, three things.**
1. **The words test presses the folded box at a point on a word of her text and holds the next letter at the
   finger, the same on both trees.** The opening that follows the press must be able to fail it: a caret thrown to
   the start or to the end by the opening has to read differently from the place the finger gave. The reading's own
   words and point have their outcome on file on both trees; use them, or say why another point is better. The
   rise's heights are still read on that press as they are on the element's tap today (`tapAndRead`'s record, the
   `heights` check), and her words are still held unchanged through the fold and the opening.
2. **The constant "xKept." and the comment over it go.** The header's sentence about the caret says what the test
   now holds. Comments follow `CLAUDE.md`'s rule: what is true now and why, one pointer at most, no dates, no
   history of the mend.
3. **`MobileCaptureBoxCaretUITests.swift` comes off the branch** (it is an instrument whose readings are recorded;
   its commit `5eff48290` is cited in §10.12 and §10.13). The test files are not listed in the Xcode project, so
   this is one deleted file. `notes/plans/fixes/vm-296-rise-frames.py` stays.

**Stops.**
1. **"Proposed":** one paragraph under "#### The second pass, proposed" in a closeout section you open as
   "### 10.16 Unit F — the words test's second pass: the implementer's closeout", a LIVE STATUS table first:
   the words, the point, the expected value, why a thrown caret would fail it, whether the shared case gains a
   helper. Committed and pushed. Build nothing.
2. **After the architect's word: written, then built.** The test code is committed and pushed before the first
   build. Then the phone's UI test scheme and the phone's own scheme, each `build-for-testing` on both trees, as
   §10.13's "The build" has it: the revert (`notes/plans/fixes/vm-296-unit-f-revert.patch`, two lines of the shelf)
   named in LIVE STATUS, committed and pushed before it is applied, and "no revert is in flight" after the fix is
   back; the old `Products-reverted` removed first and its successor kept under §7's four conditions. **You start
   no build until the orchestrator has passed you your place and the terms in force.** Your report at "built" has
   the four `** TEST BUILD SUCCEEDED **` lines with their times, the `grep` on the new run files (no absolute path
   back into `Build/Products`), the hashes three a folder (the app's library must differ between the trees and be
   the two on file, `9501451cef914b9c` and `6325aeb37d7a81d0`, since no app line changed: say so if either differs),
   and the tests counted from the built bundles. Stop at "built". You run no test, boot nothing and launch nothing.
3. **The turn's commands,** written under "#### The stage turn, in order" in your section for a fresh runner who has
   read §7, §10.11's halts and your section: `MobileCaptureBoxRiseUITests` alone, two tests on each tree, with
   §10.13's shell block as the form. Expected: on today's tree the pin RED for the reason on file ("THE RISE",
   "handed 542, above the 248 it settles at") and the words test GREEN; on the fix both GREEN. Say its minutes, the
   boot and the five-minute settle included.

**The checkpoint rules, restated.** Commit per coherent piece and push after every commit (the pre-push guard runs
on each; a refusal is fixed in the commit, never bypassed); a LIVE STATUS table from your first commit, flipped in
the same commit as each piece, every unverified claim marked PENDING; waits in the foreground only; no subagent
but one Sonnet lookup for an external fact; no commit trailer; never `git add -A`; the repo is public, so no
commit, comment or record names a session, a tab or a private folder.

**Report back** at each stop with the commit, and at stop 1 with the paragraph itself.

**The architect's rulings on the second pass's proposal (2026-12-24, before its build).** The proposal is §10.16's
"The second pass, proposed" (`92b99c0ec`). Each ruling binds the build.

1. **The point: 52 points into the field, ACCEPTED.** The reading's 44 stands a tenth of a point from the word's
   middle, where a hair in the type could decide which end of the word the caret takes; a check that close to a
   boundary would go red for no fault of the box. The expected value stays the reading's, "one twox three.". It is
   expected and not yet read at 52: if the turn reads another place there, on both trees alike, that is where a
   finger at that point lands and not a fault of the box. It is recorded as read, no line changes in the turn, and
   the point is ruled again.
2. **The PREMISE that the box opened after the press: ACCEPTED,** worded as a PREMISE, so that a run in which it
   fails halts as one.
3. **The heights on that press are printed and not judged, as the proposal says.** The brief's "the `heights`
   check" was loose: the words test has never judged them, and it must be green on today's tree.
4. **`tapAndRead` gains its one optional argument: ACCEPTED.** No other test's call changes, and no other line of
   the shared case.
5. **The build's place and terms** are §7's bullet for the sixth lead's takeover; the builder starts when it is
   resumed with this block's commit. Its report at "built" is sent on as the turn's READY, so it has, in this
   order: the tip and `git status --short`; the hashes three a folder, with one line that the app's code library
   differs between the trees and one that the UI test bundle is the same in both; the `grep` on the run files; the
   tests counted from the built bundles (two a tree).
6. **The turn's commands** are written under "#### The stage turn, in order" in §10.16 for the runner of §10.17,
   with the evidence folders `p-old-rise` and `p-new-rise`.

### 10.16 Unit F — the words test's second pass: the implementer's closeout

*(The implementer's: LIVE STATUS first.)*

**Not done, by the brief:** the test is written and built on both trees; **no test has run, no simulator was booted and nothing was
launched.** So the caret at 52 points in, and every "GREEN" and "RED" below, is what is expected and not what was read. The proposal is by
reading: the test code, the probe's, the mend's printed lines and one of its kept pictures.

#### LIVE STATUS (the second pass, implementer; opened 2026-12-24)

| Piece | State |
|---|---|
| W1 · The pass, proposed | DONE (`92b99c0ec`), and ruled: §10.15's closing block, six rulings (`340a1cf61`), both of the proposal's questions accepted |
| W2 · The words test: the press by a point, the letter at the finger, "xKept." and its comment gone, the header's sentence | BUILT on both trees (`bef4d775b`); TESTED green on both 2026-12-25 (W6); not walked |
| W3 · `MobileCaptureBoxCaretUITests.swift` off the branch | DONE (`8ad5fc1c4`, whose message is wrong: it says it names the revert; it holds this deletion and these rows, and no revert was applied then): one deleted file. Nothing but this record and the handoff names it, by a search of the test targets, the app, `Tools/` and the Xcode project |
| W4 · The four builds (both test schemes on both trees), the old `Products-reverted` replaced | BUILT 2026-12-24, 23:43:07 to 23:43:58, by §7's bullet for the sixth lead's takeover: four times `** TEST BUILD SUCCEEDED **`. The app's library differs between the trees and is the two on file; the UI test bundle is the same in both; two tests a tree. Under "The build" |
| W5 · The turn's commands, "#### The stage turn, in order" | WRITTEN: about 11 minutes of a 20-minute claim, `p-old-rise` and `p-new-rise` |
| W6 · The stage turn, by a fresh runner (§10.17) | RUN 2026-12-25, the claim from 00:02:37 and released at 00:13:16: two tests executed of two on each tree, each as predicted. The pin red on today's tree and green on the fix; the words test green on both, the letter at the finger. No run repeated. Under "The second pass's readings" |

No revert is in flight. (One was, until 23:43:38 on 2026-12-24, for the first two builds.)

#### The second pass, proposed

**The words are the reading's, "one two three.", and the expected value is the reading's, "one twox three."; the point moves 8 points to
the right along the same word.** The test types the words into the open box, puts the keyboard away, and presses the folded box on "two" at
**52 points into the field and 11 down, (84, 721) on the screen**; the next letter must land after "two", at 7 of 14. *Why not the reading's
own 44:* in the box's type "two" runs from 30.4 to 57.4 points in (its ink stands there in the kept picture of tap 5), so its middle is at
43.9 and that finger was **a tenth of a point past it**. A press on a word gave an end of the word and not the nearest letter (which would have been
6), and which end a finger near the middle gets is not known; if it is the nearer one, a hair in the type or in the field's edge gives 4, and the test
would be red for no fault of the box. 52 is about 8 points clear on both sides: of the word's middle, and of the middle of the space after it. 44
gave the word's far end in all four readings (open and folded, on both trees), so a finger further right on the same word should give it too: **expected, not
yet read.** *Why a thrown caret fails it:* thrown to the start it reads "xone two three.", thrown to the end "one two three.x"; and the end is
also the caret's last place, since the words have just been typed, so a box that forgot the finger and kept its last place is red too. The
letter is typed 2.5 seconds after the press, when the opening is over. A red says where the caret went, not whether the press or the opening
sent it there; the hosted caret at 7 is without a finger and parts the two. **The heights** are read on this press as they are on the element's tap today:
printed, and not judged. The words test has never judged them, and it cannot: today's tree hands 542 on the way to 248, and this test must be green
there. I would add one line that does judge: a PREMISE that the box opened after the press (it settles more than `anOpening`, 100 points, over the
height it had folded to; 84 to 248 on file, on both trees), since without an opening the caret at the finger would show nothing. **Her words**
are held as now, after the fold and after the opening. **The shared case gains one optional argument and no new helper:** `tapAndRead` takes a point in
the field (`at finger: CGVector? = nil`), because the press has to come between its two readings of the probe; with none given it taps the element as today, so no
other test changes. The point is pressed from the field's own corner (`coordinate(withNormalizedOffset: .zero).withOffset(finger)`), so the field is looked up
once, at the press, as for the element's tap. The probe hears a pressed point as it hears that tap (it listens for the window's touches and the field's
notice that it has the caret). The test's first tap, into the empty box, stays the element's own. **What goes:** the constant "xKept." with its comment, the
sentence about the box's middle, and the reading's file. The header's sentence becomes "Her words stand through it, and the caret stays where
the finger put it." **Two rulings are wanted.** (1) The point: 52, recommended, or the reading's 44, which has its outcome on file. (2) The
PREMISE that the box opened: recommended; without it the test is as the brief has it.

#### The build (stops 2 and 3: built, not tested, not walked)

**What was written** (`bef4d775b` and `8ad5fc1c4`, test code only; no line of the app, no existing suite). As proposed and ruled:

- **The words test** types "one two three.", folds the box, presses it 52 points in and 11 down, holds that the box opened (the PREMISE), that
  her words are as they were, and that the next letter gives "one twox three.". The heights on that press are printed and not judged; the
  folding's heights are printed too, since the PREMISE reads the last of them. That is one new line a tree, `words-back|heights|tap=1`.
- **The shared case:** `tapAndRead` takes `at finger: CGVector? = nil`, with one sentence in its comment. No other call changes.
- **The header** has the ruled sentence, and names this section beside §10.9 and §10.10.
- **The reading's file** is off the branch.

**One slip, in git and not in the tree:** a commit went up under the wrong message (`8ad5fc1c4`; row W3 says what it holds). History is not
rewritten, so the next commit's message and row W3 put it right. The revert was named in its own commit (`8201e9ef5`), pushed before it was applied.

**The four builds**, one at a time, one other build on the machine at each start, 44 GB free. Each `** TEST BUILD SUCCEEDED **`, exit 0, no warning
in the two test files. The logs are `DerivedData/vm-296-s/pass2-<scheme>-<reverted|fix>.log`.

| Tree | `TK2SpikeUITests` | `VariorumMobile` |
|---|---|---|
| Today's (the revert applied) | 23:43:07 to 23:43:25 | 23:43:25 to 23:43:33 |
| The fix (restored from its commit) | 23:43:38 to 23:43:51 | 23:43:51 to 23:43:58 |

**The products**

| First 16 of the SHA-256 | The fix (`Build/Products`) | Today's tree (`Products-reverted`) |
|---|---|---|
| `VariorumMobile.debug.dylib` (**the app's code**) | `9501451cef914b9c` | `6325aeb37d7a81d0` |
| `VariorumMobileUITests` | `ef1194e503c61aaa` | `ef1194e503c61aaa` |
| `VariorumMobileTests` | `c5da7ae075769b8d` | `f8256ae8a7eca146` |
| `VariorumMobile` (the 40 KB stub) | `f1d196c114420e93` | `27c114cdfd2f08f7` |

- **The app's code library differs between the trees,** and both are the two on file (§10.13). The fix's calls `boxMotion` once, today's never.
- **The UI test bundle is the same in both,** to the byte. It holds "one twox three." and neither "xKept." nor the reading's class.
- **The two hosted bundles have changed places** against §10.13's table: the same two hashes, 332 bytes apart, each now in the other folder. Why is
  not known; this turn does not run them.
- **The run files:** in all three of `Products-reverted`, and in the three of `Build/Products`, "Build/Products" 0 times and "/Users/" 0 times; every
  product by `__TESTROOT__`. The quiet one says `keepNever` in both folders.
- **The tests, from the built bundles:** `MobileCaptureBoxRiseUITests` has two in each folder, `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` and
  `testHerWordsAndTheCaretStandThroughARise`.
- **`Products-reverted`** was removed and made again at 23:43:38 (§7's four conditions). Earlier logs name its path as the command they ran and nothing reads from
  it; no evidence folder was touched, the red runs' among them.

**Not run since the shared case changed:** the tap, the Open and the launch suites, which are built on it. They make the element's tap as before; the whole tap suite is
the gate's (ledger row 19).

#### The stage turn, in order

For the runner of §10.17. From `App/Variorum/` in this worktree. The claim is `vm-296-capture`, **20 minutes**, held already when you are resumed: you
never claim. Nothing is timed, so no quiet window. **Everything is built; you build nothing, and no line of code changes in the turn.**

**A, before the claim (reading only).** The tree clean and at the tip you were given; then:

```sh
D=Debug-iphonesimulator/VariorumMobile.app/VariorumMobile.debug.dylib
U=Debug-iphonesimulator/VariorumMobileUITests-Runner.app/PlugIns/VariorumMobileUITests.xctest/VariorumMobileUITests
shasum -a 256 DerivedData/vm-296-s/{Build/Products,Products-reverted}/$D | cut -c1-16      # 9501451cef914b9c, then 6325aeb37d7a81d0
shasum -a 256 DerivedData/vm-296-s/{Build/Products,Products-reverted}/$U | cut -c1-16      # ef1194e503c61aaa twice
xcrun simctl list devices | grep "$UDID"               # (Shutdown)
ls DerivedData/vm-296-s-evidence | grep '^p-'           # nothing: hosted-run refuses a used folder
```

**B, under the claim.** Each step's shell begins with this block.

```sh
UDID=<simulator-udid>;  DEST="platform=iOS Simulator,id=$UDID"
NEW=DerivedData/vm-296-s/Build/Products;  OLD=DerivedData/vm-296-s/Products-reverted
XQ=TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64-quiet.xctestrun
E=DerivedData/vm-296-s-evidence
rise() {   # <evidence> <products>
  ../../Tools/hosted-run --targeted --evidence $E/$1 --expect-at-least 2 \
    -- xcodebuild test-without-building -xctestrun "$2/$XQ" -destination "$DEST" -only-testing:VariorumMobileUITests/MobileCaptureBoxRiseUITests; }

# 1 — boot, quiet the crash-looping daemon, arm accessibility, settle five minutes (5.6 min)
xcrun simctl boot "$UDID" && xcrun simctl bootstatus "$UDID" -b
xcrun simctl spawn "$UDID" launchctl disable system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" launchctl bootout system/com.apple.intelligencetasksd     # an error here means it was not running
xcrun simctl spawn "$UDID" defaults write com.apple.Accessibility ApplicationAccessibilityEnabled -bool true
sleep 150                  # twice, each in a call of its own if the shell cuts long ones short
sleep 150; uptime

# 2 — TODAY'S TREE (2.3 min): RED is the wanted answer, one of two
rise p-old-rise $OLD

# 3 — THE FIX (2.3 min): GREEN
rise p-new-rise $NEW

# 4 — down (0.3 min), then the release, and its time noted
xcrun simctl shutdown "$UDID"
(cd ~/dev/variorum && Tools/stage release --who vm-296-capture); date
```

**The minutes:** 5.6 + 2.3 + 2.3 + 0.3 = **10.5, about 11 with the gaps, of 20.** The rest is for one fresh boot with its settle and one retry (7.9).

**What each test should say**

| Test | Today's tree | The fix |
|---|---|---|
| **The pin,** `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` | **RED:** "THE RISE", four taps "handed 542, above the 248 it settles at"; and "THE WAY BACK" | **GREEN** |
| **The words test,** `testHerWordsAndTheCaretStandThroughARise` | GREEN: "one twox three." | GREEN: the same |
| Heights, the words test's press (`words`, tap 2) | 542, 248, 248, 248 | 84, 84, 84, 84, 248 |
| Heights, its folding (`words-back`, tap 1; new, by the timelines on file) | 542, 84, 84, 84 | 248, 84, 84, 84, 84 |

So `p-old-rise` is RED (1) with 1 of 2 passed, and `p-new-rise` GREEN (0). How many 84s come before the opening may differ by one; the settled numbers may not.

**Halts:** §10.17's. For the words test, its own line tells them apart:
- *"PREMISE: the box opened after the press"*: the box did not open, and the run says nothing of the caret.
- *Another place than "one twox three.", the same on both trees:* where a finger at that point lands, not a fault of the box (§10.15, ruling 1). As read; no line changes.
- *A place that differs between the trees,* or "xone two three." or "one two three.x" on one of them: what the test is for. First in the report.

**C, after the release (no stage needed).** The block of B again, then:

```sh
for t in old new; do echo "== $t"
  grep -hE 'Executed [0-9]+ test' $E/p-$t-rise/console.log | tail -1;  grep -h '^VERDICT' $E/p-$t-rise/result.txt
  grep -hE '^Test Case .*(passed|failed) \(' $E/p-$t-rise/console.log
  grep -hE 'THE RISE|THE WAY BACK|INCONCLUSIVE|PREMISE|is not equal to' $E/p-$t-rise/console.log
  grep -h '|heights|' $E/p-$t-rise/console.log
done
grep -h 'VM296-TAP|' $E/p-old-rise/console.log $E/p-new-rise/console.log > ../../notes/plans/fixes/vm-296-second-pass-readings.txt
```

- (Tried on the last turn's two folders: each command finds its lines.) **A passing words test does not print its value:** green is the reading "one twox three.". A red one
  prints what it read, in the "is not equal to" line.
- **What to write:** §10.17 says it. The printed lines go in with it, in the file the last command makes.

#### The second pass's readings (2026-12-25)

**Every test went as predicted, on both trees.** No halt was met: no "PREMISE" and no "INCONCLUSIVE" line in either run, none executed 0, none was
repeated, no line was changed. Nothing here is walked, and nothing was timed. (The "Not done" line at this section's head is the build's; this is
the turn it waited for.)

**The turn.** The claim from 00:02:37; the device up by 00:02:56, `intelligencetasksd` off (it was not running: `bootout` found no such process),
accessibility armed, five minutes settled (load at 00:08:03: 5.10, 13.35, 9.92); the runs from 00:08:03 to 00:13:04; the device shut down, then the
claim released at **00:13:16**. One other build was running on the machine at the start of each run, by the metas. (`p-old-rise`'s meta counts two new crash
reports and names `AppIntentsLiveEntityService`, a system service and not the app.) Both folders are under `App/Variorum/DerivedData/vm-296-s-evidence/`;
the runs' own lines are from `console.log`.

| Run | Tree | Executed of named | The run's own result line | `hosted-run`'s verdict |
|---|---|---|---|---|
| `p-old-rise` | today's | 2 of 2 | "Executed 2 tests, with 2 failures (0 unexpected) in 136.695 (136.717) seconds" | "VERDICT: RED (1) - 2 test(s) executed over 1 run(s)": 1 passed, 1 failed |
| `p-new-rise` | the fix | 2 of 2 | "Executed 2 tests, with 0 failures (0 unexpected) in 136.464 (136.487) seconds" | "VERDICT: GREEN (0) - 2 test(s) executed over 1 run(s)" |

(The two failures are the pin's two assertions, in one test.)

**Test by test, beside its prediction**

| Test | Today's tree: predicted, read | The fix: predicted, read |
|---|---|---|
| **The pin,** `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` | RED, **RED** for the reason named: "THE RISE", all four taps "handed 542, above the 248 it settles at" and "it fell from 542 to 248 while it rose"; "THE WAY BACK", all four "it grew from 248 to 542 while it folded" | GREEN, **GREEN** |
| **The words test,** `testHerWordsAndTheCaretStandThroughARise` | GREEN, **GREEN** | GREEN, **GREEN** |

**The words test's value after the letter: "one twox three." on both trees.** A passing run does not print it; it is what the test's equality held, so the
letter landed after "two", at 7 of 14, and neither at the start nor at the end. The press is in both logs as the point asked for ("TextField[0.00, 0.00] ->
(52.0, 11.0)"), into a box folded to 84 that opened to 248 after it, and the letter was typed about four seconds after the press (4.1 and 4.5 by the logs), the opening over. So
**52 points in gives the word's far end, as the reading's 44 did,** expected in §10.15's ruling 1 and now read, once on each tree. It is XCTest's press at a
point on a simulator; a real finger on a phone was not read.

**The heights** (each line "settles at" its last number)

| Leg | Today's tree | The fix |
|---|---|---|
| `words-back`, tap 1 (the folding) | 542, 84, 84, 84 | 248, 84, 84, 84, 84 |
| `words`, tap 2 (the press on the word) | 542, 248, 248, 248 | 84, 84, 84, 84, 248 |
| `rise-first`, tap 1 | 542, 248, 248, 248 | 84, 84, 84, 248, 248 |
| `rise`, taps 2, 3 and 4 | 542, 248, 248, 248, each | 84, 84, 84, 84, 248, each |
| `rise-first-back` and `rise-back`, taps 1 to 4 | 542, 84, 84, 84, each | 248, 84, 84, 84, 84, each |

**The settled height is 248 on both trees, and the folded one 84.** The words test's two lines are the predicted ones to the number. On the fix the launch's
first tap opened one pass sooner than the later ones, inside the difference the prediction allows; it did so on Unit F's first turn too (§10.13, "The mend's readings").

**Not run in this turn:** the hosted suites, the tap, the Open and the launch suites (ledger row 19). Every line the instrument printed is in
`notes/plans/fixes/vm-296-second-pass-readings.txt`.

**The architect's rulings on the second pass's readings (2026-12-25, after the release).** Checked by the
orchestrator itself in the two evidence folders: each run's own result line, `hosted-run`'s verdict and each
test's outcome. The claim was held from 00:02:37 and released at 00:13:16, the device shut down first; no run was
repeated, none executed 0, and no "PREMISE" or "INCONCLUSIVE" line was printed.

1. **Both runs went as predicted, two tests executed of two named on each tree.** Today's tree: "Executed 2 tests,
   with 2 failures (0 unexpected) in 136.695 (136.717) seconds", both failures the pin's (its rise and its way
   back), the words test passed. The fix: "Executed 2 tests, with 0 failures (0 unexpected) in 136.464 (136.487)
   seconds". So the pin is red on today's tree for the reason on file and green on the fix a third time, from the
   file as it now stands.
2. **The words test is TESTED green on both trees with a press at a point on a word.** The next letter landed
   after "two" on both, and the box was seen to open after the press. The point 52 is now read, once on each tree,
   so ruling 1 on the proposal stands and needs no second ruling. It is a simulator's press, not a finger on a
   phone.
3. **The second pass is closed** (ledger row 16). The constant and the comment that had become false are gone and
   the reading's class is off the branch (`8ad5fc1c4`, whose message is wrong; LIVE STATUS says what it holds).
4. **Not run since the shared case's tap changed:** the tap, Open and launch suites, which ride the gate's turn
   (ledger row 19). The hosted suites were not in this turn; nothing under them changed.
5. **Unit F's own tests are green on the fix as the branch stands.** Owed next: the control of ledger row 20, then
   the ladder (§9).

### 10.17 Unit F — the second pass's stage turn's runner (a fresh session; it runs and records; it builds nothing and changes no line of code)

**You are the runner of the second pass's stage turn in the run VM-296.** One session. Work only in
`~/dev/variorum-vm-296` on the branch `vm-296-capture-box-lags`. You write no app code and no test code and you
build nothing: if a run seems to need a change, you stop and report.

**What you are running.** The words test of `MobileCaptureBoxRiseUITests` now presses the folded box at a point on a
word (§10.15, §10.16). Its class, two tests, runs once on today's tree and once on the fix. Expected: on today's
tree the pin `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` RED for the reason on file ("THE RISE", "handed 542,
above the 248 it settles at") and the words test GREEN; on the fix both GREEN.

**Read first, yourself, in this order:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2, §7 (the bullet for the
sixth lead's takeover, and the last bullet, the environment traps); in §10.11, "One rule for every command line",
"The turn's terms", halt 1 and "The checkpoint rules, restated", which bind you as written; §10.15 with its
rulings; §10.16 whole ("The stage turn, in order" is your commands); `notes/SessionResiliencyProtocol.md`;
`Tools/hosted-run --help` and `Tools/assert-tests-ran --help`.

**Two stops.**

*Stop 1, "read in, ready for the claim line":* reading only. The tree clean and at the tip you were given; the
products' hashes as §10.16 gives them; the device shut down; the two evidence folders not yet used. Report those
four in four lines. Boot nothing, run nothing.

*Stop 2, under the claim.* You are resumed with the claim's end time. The claim `vm-296-capture` is then already
held: you never claim. Run §10.16's steps in order, each run through `Tools/hosted-run` as written. When the device
is shut down, release with `cd ~/dev/variorum && Tools/stage release --who vm-296-capture` and note the time from
`date`. Then write "#### The second pass's readings" at the end of §10.16: each run's evidence folder, the run's
own result line and `hosted-run`'s verdict; each test beside its prediction; the heights of both trees; the words
test's value after the letter on each tree. Flip §10.16's LIVE STATUS in the same commit, commit by path, push.

**Halts.** 0 tests executed: one fresh boot with its settle and one retry into a new evidence folder (`…-b`), if
ten minutes of the claim are left; otherwise stop. The pin red on the fix: finish the run, shut down, release,
report. A "PREMISE" or an "INCONCLUSIVE" line, the pin green on today's tree, or the words test red on either tree:
finish the steps that are left, change nothing, and say it first in your report. **An outcome other than the
predicted one is the result, never a reason for a second run.** Never past the claim's end: shut down at a whole
step.

**Report** "tested" only for what a run's own line shows; nothing here is walked.

### 10.18 Row 20 — the control outside the app's shell (a fresh session; measuring code only)

**You are the implementer of the control of ledger row 20 in the run VM-296.** One session. Work only in
`~/dev/variorum-vm-296` on the branch `vm-296-capture-box-lags`. **You write measuring and test code only: no
behaviour of the app changes, and you fix nothing in the app.**

**Why.** Her report of 2026-12-24, whole: "I also want to say that I don't get what the deal is with "the wait is
ios raising its keyboard". on other apps, when i click a field to enter, it moves up smoothly and constantly and the
keyboard is instantly up. on variorum, there's a distinct lag after pressing before the keyboard is raised". This run
had told her that the tap's wait was the system raising its keyboard. That was a reading of two fields of this app
beside each other, the box and the Library's search (§3.12, §3.13); no field outside the app's shell was ever read,
on any device. Her phone decides in the end, at her sitting, on video. What this turn can add is the same
comparison on this run's simulator, and no sentence of yours calls the wait the system's or the keyboard's own.

**The one question.** On this run's simulator, from a finger's touch to the keyboard starting to rise, and from
there to the keyboard standing: is the quick note box slower than a field outside this app's shell, by how much, and
is it the same on today's tree and on the fix?

**Two controls. Weigh both, and say what you would build and why.**
- **A, a field in a system app:** the comparison her words make. Opened from the UI test by the system app's own
  identifier. No probe hears another process, so it is read from the simulator's own recording, picture by picture,
  and the box and the Library's search are read the same way in the same recording.
- **B, a bare field inside this app's own process and outside the shell:** Debug only, in `Features/Perf/`, heard by
  the same probe as the box, so its numbers are like for like with the probe's on file. It cannot speak of other
  apps. It parts the shell's own share from what the process, its Debug build and the keyboard carry, so it is what
  would say where the time is if A shows the app slower. Say what B still shares with the shell (the shell's
  listeners still hear its keyboard).
- **The architect's lean, not a ruling:** A is what the turn exists for. B beside it only if it fits the limits
  below with no line outside `Features/Perf/` and the UI test target, and only if the turn's minutes carry it. If B
  cannot be shown without such a line, B is not built: say so in the proposal and look for no way round.

**What the proposal settles in writing, before anything is built.** This is the half of the work that cannot be
mended after the run.
1. **The field in the system app, and why it is a fair one.** It should bring the same keyboard as the box (its
   kind, the bar above it, its height), from a rest with no keyboard up, in an app that shows no first-run sheet and
   no alert on the way. Name it and the runner-up, and say how you know what this simulator's runtime carries
   without booting it.
2. **How the finger's touch is placed in the recording,** since no finger is in the picture. One road, offered and
   not ruled: the runner's log says when it made each tap; in this app the probe hears the touch arrive, so the gap
   between the two can be measured tap by tap here and its spread stated; and the recording's clock can be tied to
   the probe's by what both show in this app. Then every field, the box included, is read by ONE method, and the
   probe's own numbers for the box and the search are the check on it: if the method's reading of the box is
   further from the probe's than the error you state, the method has failed and the turn says nothing of the system
   app. If you know a better road, propose it.
3. **The method's error in milliseconds** (the pictures' spacing, dropped pictures, the gap's spread), and so the
   smallest difference it can show.
4. **The series.** Later taps first: how many taps a field on each tree, in what order (the fields turn about so
   that none is always first; the trees turn about), each from a rest of how long. A launch's first keyboard only if
   the minutes carry it: say whether, and what is lost if not. The minutes of the timed turn without the boot and
   its settle.
5. **What counts as a difference, in numbers, written before the run:** the gap between medians and what the ranges
   must do, for "the box is slower", for "no difference this turn can see" and for "not settled". Take the spreads
   from the series on file (§10.2, "The second readings" and "The third readings").
6. **What would show the control unfair,** each checked from the run's own output: at the least a keyboard of
   another kind or height; a keyboard up or on its way out at a tap; a cold process inside a warm series; a field
   found only after a miss (ledger row 14's three seconds); dropped pictures around a tap; the load above your
   limit. Say the load above which the timed run does not start.
7. **What each outcome may be said to show, and what it may not.** At the least: a field inside this app's own
   process cannot speak of other apps; for the system app's field, how a Debug build against a shipped app, a cold
   process and the keyboard's kind are each ruled out or left open; that it is a simulator and never her phone;
   that the fix was not built to shorten the wait. Write the sentence that would go to her for each of the three
   outcomes of item 5, in plain words.
8. **A short untimed turn before the timed one** (about 12 minutes with the boot; nothing in it is timed): what it
   runs to show that the system app opens, the field is found, the recording is made and can be read, and no sheet
   or prompt appears; and what you could still mend after it.
9. **Every file you would touch,** and what of it compiles in Release. The answer wanted: nothing beyond what the
   probe already has.

**The limits. If your design needs to cross one, stop and report before writing a line: it is neither yours nor
the architect's to cross.**
- Inside the existing UI test target (`App/Variorum/VariorumMobileUITests/`) and
  `App/Variorum/VariorumMobile/Features/Perf/`, under Debug only.
- No new target, scheme, build configuration, bundle identifier of ours, entitlement or project-file change.
  Opening a system app from the UI test by its own identifier is allowed.
- No line in the shell (`Features/Shell/`), in the app's entry, under `Features/Write/` or under `Shared/`; no
  `Sync/`, custody, keychain or schema line.
- No debugger, no `xctrace`, no Instruments, nothing that makes macOS ask for a password or a permission.
- This run's own simulator only (`<simulator-udid>`), and nothing installed on it but this
  run's products.
- No existing test's call or outcome changes: the tap, the Open, the launch and the rise suites read as they do
  now.

**Read first, yourself:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2, §7 whole (its bullet for the seventh
lead's takeover is the one in force; its last bullet is the environment traps), §3.12, §3.13, §5's Unit M (the M3
lines), ledger rows 14 and 20, §12's last entry; §10.8 with its rulings (the form of a control read turn about); in
§10.2, "Part four: the launch's first keyboard, proposed", "The third turn, in order", "The second readings" and
"The third readings"; §10.7 from "Under the claim" to the end of its rulings (the claim's end, the go files, the
note file, the shell-call rule); in §10.10, "The stage turn, in order" for how the recorded tap was made and read;
in §10.11, "One rule for every command line", "The turn's terms", its halts and "The checkpoint rules, restated",
which bind you as written; §10.16's "The build" and "The stage turn, in order" (the two trees' products, the run
files, `hosted-run`'s form); `notes/SessionResiliencyProtocol.md`; then `Features/Perf/MobileTapProbe.swift`,
`MobileCaptureBoxTapUITests.swift` with `CaptureBoxTapCase`, `MobileLaunchFirstKeyboardUITests.swift`,
`notes/plans/fixes/vm-296-rise-frames.py`, `Tools/hosted-run --help` and `Tools/assert-tests-ran --help`.

**Stops.**
1. **"Proposed".** Open "### 10.19 Row 20 — the control: the implementer's closeout", a LIVE STATUS table first,
   then "#### The control, proposed" with items 1 to 9 and, last, "Where a ruling is wanted". Committed and pushed.
   Build nothing and boot nothing. Report with the commit.
2. **After the architect's rulings: written, then built.** The code is committed and pushed before the first build.
   Then the phone's UI test scheme, `build-for-testing`, on both trees, as §10.16's "The build" has it: the revert
   (`notes/plans/fixes/vm-296-unit-f-revert.patch`) named in LIVE STATUS, committed and pushed before it is applied;
   "no revert is in flight" after the fix is back; the old `Products-reverted` replaced under §7's four conditions;
   the quiet run file made again. The phone's own scheme is not needed for this turn and is not built. **You start
   no build until the architect has passed you your place. The terms are §7's bullet for the seventh lead's
   takeover: no build starts from 2:55 on 2026-12-25 until the architect says the quiet part is lifted.** Your
   report at "built" is sent on as the turn's READY, so it has, in this order: the tip and `git status --short`; the
   `** TEST BUILD SUCCEEDED **` lines with their times; the hashes of the app's code library and of the UI test
   bundle in both folders (the UI test bundle is the same in both; the app's library differs between the trees);
   the `grep` on the run files; the tests counted from the built bundles. Then the two turns' commands, under
   "#### The untimed turn, in order" and "#### The timed turn, in order", each with its minutes.
3. **Under a claim, when you are resumed with the claim's end.** The architect takes the claim and you never claim.
   Boot, quiet `intelligencetasksd`, settle five minutes, run through `Tools/hosted-run` as written, shut the
   device down, release, note the time from `date`. In the timed turn nothing timed starts without its go file
   (§10.7). An outcome other than the expected one is the result, never a reason for a second run. Never past the
   claim's end. After the release, with no stage needed: the readings under "#### The control's readings" in your
   section, every printed line and the frame table in files beside this record, the clips in the gitignored
   `notes/plans/vm-296-screens/`. Simulator times are never written as her phone's.

**The checkpoint rules, restated.** Commit per coherent piece and push after every commit (the pre-push guard runs
on each; a refusal is fixed in the commit, never bypassed); a LIVE STATUS table from your first commit, flipped in
the same commit as each piece, every unverified claim marked PENDING; waits in the foreground only; no subagent
but one Sonnet lookup for an external fact; no commit trailer; never `git add -A`; the repo is public, so no
commit, comment or record names a session, a tab or a private folder. Comments in code follow `CLAUDE.md`'s rule:
what is true now and why, one pointer at most, no dates.

**Report back** at each stop with the commit; at stop 1 with the proposal's items 1, 2, 5 and 7 in full and your
own token count.

**The architect's rulings on the control's proposal (2026-12-25, before its build).** The proposal is §10.19's "The
control, proposed" (`d13939cd5`, with `d14c3e4e9` and `cc4c3ef12`). Each ruling binds the build and the turns. The
proposal crosses none of this brief's limits, by its own account and by the files it names.

1. **The simulator's own log in place of the recording: ACCEPTED, PROVISIONAL until the untimed turn shows the
   system app writing the five lines.** One clock holds every moment, the touch is the real one in every app, and
   the method is laid against the probe in the turn itself: more than two of our own taps off by over 2 ms
   (announced) or 3 ms (up), and the turn says nothing of the system app. Reading the log is a text reader over the
   device's own files (`/usr/bin/log show`); it is no debugger and it raised no prompt. If a prompt ever appears,
   nobody answers it and the architect is told at once. The log's copy for each turn is kept in the evidence folder
   (not in git) until the ticket closes, its size said; the lines the reader used go into a file beside this
   record. The reader runs niced, after the release, and never inside another run's quiet stretch without the
   architect's word.
2. **If neither system app writes the lines:** stop after the untimed turn's reading and report. Whether the timed
   turn then runs by the pictures (item 5's 34 ms) or waits for a window of its own is ruled then, not at the run.
3. **Control B: ACCEPTED** as proposed: a plain field laid on the app's window from the probe's file, inside its
   `#if DEBUG`, there only when the launch's environment asks for it by name, and nothing new in Release. It says
   where a gap lies and never whether there is one. **One sentence of item 7 is corrected.** A bare field as quick
   as the system app's does not put the time "in the box". The box and the Library's search read alike on file (564
   against 560 ms), and the search is in this turn: if both are slower than the bare field, the time lies in what
   those two share and the bare field lacks, a field hosted in the shell's pages (the caret's flip and what it sets
   off), and it is said that way. Only a box slower than the search as well would be the box's own.
4. **The optional argument on `launchSettled`: ACCEPTED.** No existing call changes, and no other line of the
   shared case. The suites built on that case ride the gate (ledger row 19).
5. **Item 5's numbers: ACCEPTED, with two changes.**
   - *A gap under 17 ms either way is the second outcome whatever the ranges do,* and it is named for what it is,
     "within one picture", with its number told. A small gap cleanly read is a reading and not an unsettled one.
     "Not settled" is: a gap of 17 ms or more without the quarters apart, or without both runs of that tree
     agreeing; fewer than 9 of 12 counted taps on either field (6 of 8 in the short form); the box's two runs on
     one tree more than 17 ms apart; or a check of item 6 that spoils the turn.
   - *The size is always told beside the whole:* the gap in milliseconds, and as a share of the box's own wait
     from the touch to the keyboard starting to move. Seventeen milliseconds is what this turn can see and not
     what a hand can feel, and no sentence to her says that the simulator shows the lag she feels because the
     first outcome was met. Her first sentence is reworded so: "... so ours starts about D ms later, about X in a
     hundred of that wait. That is the direction you described; whether it is the size you feel, your phone on
     video decides. What I told you about iOS raising its keyboard stays taken back. ..." Her second says "to
     within one sixtieth of a second (M and N ms)", and adds what item 1 names as not equal: Contacts' field opens
     its search on the tap, which is work the box does not do and could hide a small extra of ours.
   - With the pictures' road the 17 becomes 34 throughout.
6. **Contacts, and Settings in its place whole if the untimed turn shows Contacts unfit by check 1 or 7:
   ACCEPTED,** by the switch and with no further ruling. One system app is timed. If only one of the two writes
   the five lines and is fit, that one is timed. It is told to her as it is: she said other apps, and this is one.
7. **The series: ACCEPTED as written** (the fix, today's tree, today's tree, the fix; the first tap after an app
   comes back to the front set apart in both apps alike; five seconds of rest for every field). Twenty minutes and
   three rounds are asked of the stage holder; fifteen and two if it has no more; under fifteen, no turn. A
   launch's first keyboard is not a series here, and what that loses is told to her.
8. **The load: ACCEPTED.** No run starts above 6, and 8 or more spoils a run.
9. **The untimed turn: ACCEPTED as item 8 has it,** its times printed as UNTIMED and never used; its clip stays in
   the gitignored screens folder.
10. **Who runs what.** The builder writes and builds (stop 2) and runs the untimed turn, since only it can mend
    what that turn shows. Its token count at "built" decides whether it also runs the timed turn or a fresh runner
    does from "#### The timed turn, in order", which is therefore written for a reader who has only this record.
11. **The build's place and terms** are §7's bullet for the seventh lead's takeover: two `build-for-testing` runs of
    the UI test scheme, one a tree, none from 2:55 until the quiet part is lifted. The builder starts when it is
    resumed with this block's commit.
12. **What the log's moments are, and how that is said to her** (a condition set by the wave's coordinator before
    the run). The log gives the system's own moments: the keyboard asked for, announced, starting to move and
    standing. They are not what an eye sees. Whatever the turn shows, her page says which moments were read in
    both apps, that they are the system's, and that what her eye sees is measured on her phone's video at her
    sitting. Her report is about what she sees and feels: the control can show whether the system's moments differ
    between the box and a field outside the app, and it cannot by itself say that she is right or wrong.
13. **Who runs the timed turn** (ruling 10, decided at "built": the builder stood at about 474 thousand tokens). The
    builder runs the untimed turn and mends what it shows. The timed turn is a fresh runner's, from "#### The timed
    turn, in order", if one can be started while no other agent of this run is live and can read in before the
    stage holder's quiet part begins; if the clock does not allow that, the builder runs it, since the commands
    are written and the reader does the reckoning.
14. **The log and the glass** (ruled 2026-12-25 after the untimed turn, before the timed one; §10.19, "The untimed
    turn's readings"). The untimed clip shows that the log's "starts to move" does not stand at the same distance
    from the glass in the two apps: our keyboard has half its way behind it 66 ms after that line (64 to 67, seven
    rises; *corrected 2026-12-25, §14.3, stage 2, finding 3:* 66 is the median of the five later taps and returns the
    reader's number was taken from, the seven later rises read 65, and the clip is the fix's alone) and Contacts' 55 ms after it (51 to 56, three rises). So on the glass ours moves about 11 ms later
    beside Contacts' than the log says. That is read on few rises with the recorder on; that it holds without the
    recorder is SUSPECTED. The timed turn is not recorded. Therefore:
    - the outcome's first reading stays the log's, as ruled;
    - the reader prints beside each gap the same gap carried to the glass by those 11 ms;
    - **where the two fall on different sides of 17 ms, the outcome is a fourth one, "at the edge of one picture":**
      neither "within one picture" nor "the box is slower". It is a clean reading, told with both numbers and with
      where the 11 ms comes from. It is not "not settled": the turn was not spoiled, and another turn of the same
      kind would not move it. What would is pictures, and those are her phone's video;
    - "not settled" keeps its meaning from ruling 5.
15. **Seen in the untimed clip, measured by nothing, and told to her as seen** (ruling 12 binds it). In Contacts and
    in Settings the search field lightens within 15 to 33 ms of the touch. In our three fields nothing changes on
    the glass until the caret shows, 110 to 128 ms after the touch; Contacts' own caret comes later than ours (171
    to 193). It is one recorded run on a simulator and a few taps, and the two system fields are search fields of
    one kind: a thing seen, to be looked for on her phone's video, not a finding and not a cause. No sentence says
    it is what she feels.

### 10.19 Row 20 — the control: the implementer's closeout

*(The implementer's: LIVE STATUS first.)*

**Not done:** nothing here was read on her phone, and a launch's first keyboard was not carried as a series (item 4). Both turns have run; the outcome is under "The control's readings", with the one thing that did not go as planned in its second paragraph. The proposal was by reading: the code, the simulator's runtime
on disk, and what this run's own simulator had already written down in its earlier turns (its log, and two of the clips).

**For whoever reads this after the turn.** (1) The numbers are the system's own moments on a simulator, in a Debug build of ours beside a finished app of Apple's; not what an eye sees, and never her phone's. (2) Between our own fields the log can be read as it stands. Beside another app it is kind to us at the start of the move, by about
11 ms, read on eight rises (five of ours, three of Contacts') with the recorder on, on the fix's build alone (corrected 2026-12-25; §14.3, stage 2, finding 3). (3) With the recorder on, the wait between the announcement and the move is longer (8 to 45 ms for ours, against 6.5 without it), so a recorded turn's times are laid beside an unrecorded one's by nobody. (4) The reader can be run again on the kept logs at any time; the logs go when the ticket
closes, and with them the only way to check a tap.

#### LIVE STATUS (row 20's control, implementer; opened 2026-12-25)

| Piece | State |
|---|---|
| K1 · The control, proposed (items 1 to 9, and what needs a ruling) | DONE (`d13939cd5`), and ruled: §10.18's closing block, eleven rulings (`e5a6470dc`). Items 4, 5 and 7 below are as ruled |
| K2 · The measuring code: the UI test class, the bare field, the reader | BUILT on both trees (`e781300f1`), not tested. The reader is TRIED on what is on file. Under "The build" |
| K3 · The phone's UI test scheme built on both trees, the old `Products-reverted` replaced | BUILT 2026-12-25, 00:45:58 to 00:46:46: twice `** TEST BUILD SUCCEEDED **`. The app's library differs between the trees; the UI test bundle is the same in both |
| K4 · The untimed turn | RUN 2026-12-25, the claim from 01:01 and released at 01:11:46: one run, GREEN. **Contacts writes the five lines, each once a tap.** *(Corrected 2026-12-25, §10.21, ruling 8: each tap has them, but "asks" and "starts" come twice on every tap of Contacts.)* Under "The untimed turn's readings". Its one open point, the log and the glass, is ruled (§10.18, 14) and in the reader |
| K5 · The timed turn | RUN 2026-12-25, the claim from 02:57:46 and released at 03:26:46: the fix, today's tree, today's tree, the fix, each "Executed 1 test, with 0 failures" and GREEN; Contacts, three rounds; none repeated. The search index is on record in the last run alone, the fix's: under "The control's readings" |
| K6 · The readings | DONE 2026-12-25, under "The control's readings": 112 taps, none spoiled, the method holds against the probe; the reader's outcome is "NO DIFFERENCE THIS TURN CAN SEE: within one picture" on both trees, at both moments. Not ruled on yet. OPEN for the architect: the fix's outcome with the search index's stretches left out is "NOT SETTLED" for want of taps, its gap unchanged in kind |

No revert is in flight. (One was, until 00:46:31 on 2026-12-25, for the first build.)

#### The control, proposed

**In short.** The field is the search field of Apple's Contacts, on this run's simulator. Every field is read by one method: **the simulator's own log**, in
place of the recording. The system writes there, for whichever app is in front, when a finger touches the glass, when the keyboard is announced, when it
starts to move and when it stands. The method is already checked against the probe on the 24 taps of the second and third turns: it agrees to within 2 ms.
The turn is four short runs, the fix, today's tree, today's tree, the fix, in about 20 minutes. Control B, a bare field, is recommended beside A.

**1. The field in the system app, and why it is a fair one**

**Contacts' search field** (`com.apple.MobileAddressBook`). **The runner-up is Settings' search field** (`com.apple.Preferences`).

*How I know what this simulator carries.* The runtime is a folder on disk (iOS 27.0, 24A434); I read each app's `Info.plist` and searched its program for
the names of Apple's welcome sheet. The device's own data is on disk too.

| App | What the disk says | So |
|---|---|---|
| **Contacts** | A real app. No welcome sheet's name in it. This device's address book holds Apple's six sample people, so the page is a short, still list. Never opened here, by its empty folder | **Chosen** |
| **Settings** | A real app. It links the welcome-sheet kit; whether its first page ever shows one is not known. Its first page is longer and may go on loading | Runner-up |
| Messages | A real app, and its message field is the nearest in shape to the box. This device has no conversation in it, so there is no such field to tap | Out |
| Calendar, Reminders, Shortcuts, Maps, Health, Fitness, News | Each carries the welcome sheet | Out |
| Safari | Its address field brings another kind of keyboard | Out |
| Notes, Mail, Journal, Freeform, Clock | Folders with translations in them and no app | Not there |

*Why it is fair.* It is a field a person clicks to enter text, in an app Apple ships, reached from a page at rest with no keyboard up. Our Library's search is a
search field too, so there is one of the same kind on our side, and that one brings the same keyboard as the box, to the point (top 546, 328 tall, by the log). Contacts' is expected to.

*What is not equal, said now.* (a) A tap on it also opens the search: the page behind it changes. That is work the box does not do and it can only make
Contacts slower, so it cannot be the reason for a slower box; it could hide one. (b) It is one line with a Search key; the box is several lines with a
return key. The Library's search and the bare field are one line too, which bounds that.

*Not known until it is seen,* and what the untimed turn is for: where the field stands, whether at rest it is a field or a button that opens into one, what
its close button is called, that its keyboard is the box's in height and bar, and that no sheet comes (one name in the program is about sharing one's own
name and photo; SUSPECTED to need an account, and this device has none).

**2. How the finger's touch is placed**

**By the simulator's own log, not in the recording.** While any app runs, the system writes lines with the machine's clock on them. Five are used, the same
five for every field; for a tap the last four must all come from one process, the app the finger was in:

| Moment | The line | Who writes it |
|---|---|---|
| **The finger touches** | `[com.apple.BackBoard:TouchEvents] … presence: touching` | The simulator's touch service, before any app has the touch |
| The field asks for its keyboard | `KeyboardSignposts`, `reload` | UIKit, in the app that was touched |
| The keyboard is announced | `KeyboardSignposts`, `notificationWill.show` | the same |
| **The keyboard starts to move** | `KeyboardSignposts`, `animationStarted` | the same |
| **The keyboard stands** | `KeyboardSignposts`, `notificationDid.show` | the same |

A sixth line (`TX signalKeyboardChanged`) names the app and gives the keyboard's place on the screen, tap by tap.

*Why I believe it.* The device keeps this log on disk, and every turn of this run is still in it. I read it tonight and laid it beside what the probe had printed:

- **24 taps** (the second turn's 15, the third turn's 9; the box and the search, later taps and first ones). The probe's time less the log's, for the announcement:
  0.28 ms (0.20 to 1.01). For the keyboard up: 1.04 ms (0.67 to 1.88). The probe hears both a moment after they are written.
- **193 rises after a touch** are in the log from all this run's turns. Not one lacks a line.
- **Apple's own processes write these lines on this simulator:** Calendar, Spotlight and the home screen are in the log with the same category. None of them raised a
  keyboard of its own there, so that Contacts writes all five is expected and not seen. The untimed turn shows it or not.
- **"Starts to move" is what the glass shows, inside our own app** (beside another app there is a lean of 11 ms: "The untimed turn's readings"). The probe has no such moment, so I laid the log on two recorded clips. In eight moves the first picture in which the
  foot of the screen changes keeps the same distance from the log's line to within 23 ms, about one picture and a half; the four ends keep it to within 15.

*Against the brief's road* (the runner's clock, the gap to the touch, the recording's clock tied on): that needs three clocks laid on each other, and each picture is
17 ms wide. Here one clock, the machine's, has every moment, and the touch is the real one in Contacts as in our app. It adds no line to the app and is not
Instruments or a debugger: `/usr/bin/log show -D <the device's log folder>`, a text reader, which asked for no password tonight.

*The check in the turn itself.* The probe is on, as in every turn. For each tap on the box and on the Library's search its two numbers, announced and up, are laid beside the
log's. **If more than two of those taps differ by over 2 ms (announced) or 3 ms (up), the method has failed and the turn says nothing of Contacts.**

*If Contacts does not write the lines* (seen in the untimed turn, so before anything is timed): the touch still comes from the log, and the start and the end of the
rise from the recording, for every field alike, the clip's clock tied to the log by our own app's rises in the same clip. That is the road just checked on two clips, good to
23 ms, and item 5's 17 ms becomes 34.

**3. The method's error, and the smallest difference it can show**

- *A tap's own error:* 2 ms at most, by the 24 taps. The announcement and the first movement are not one moment: on later taps the keyboard moves 7 ms after it is announced (median of 88; 6 to 48). No picture is involved, so no spacing and no dropped picture. A move seen on the glass comes up to about one picture later than
  its line, for every field alike.
- *The taps' own spread is larger, and it is what limits the turn.* The later taps on file, by this method (ms, median and range, seven each):

| | The box | The Library's search |
|---|---|---|
| Touch to the field asking | 79.5 (73.1 to 86.3) | 79.6 (72.4 to 111.2) |
| Touch to announced | 166.2 (159.3 to 174.5) | 164.9 (155.5 to 212.3) |
| **Touch to the keyboard starting to move** | **173.5 (165.8 to 181.1)** | **171.2 (161.9 to 227.1)** |
| Start to standing | 392.0 (390.1 to 392.5) | 387.6 (387.5 to 388.9) |
| **Touch to standing** | **564.2 (557.8 to 571.4)** | **560.1 (549.4 to 615.1)** |

- One tap strays by about 5 ms on the box and 10 on the search (its first tap left out, which was a field's first use). With twelve taps a side the gap between two medians is then uncertain by
  about 4 ms, so about 8 is the smallest gap that could be told from chance. The rule of item 5 asks for twice that.

**4. The series**

*Four fields:* the box · the Library's search · the bare field (control B) · Contacts' search. The box and Contacts are the comparison and have the most taps.

*A tap:* the finger; a second and a half untouched; the probe read (our app only; the others wait as long); the keyboard put away; **five seconds of rest,** the same for
every field. The series on file rested ten seconds and more. Whether five is as good is not known: the few field taps on file after 3.4 seconds read about 13 ms later, but in a box that held words. It favours no field, and check 9 of
item 6 shows it if it moves the box. Every field's place is found once, before the rounds, and the finger goes to that point, so nothing is looked up between a rest and its tap.

*A run* (one tree, 28 taps, 5.4 minutes by the untimed turn's clock): our app launched, ten seconds, then one tap on each of its three fields; Contacts launched, ten seconds, one tap; then three rounds. A field's first tap in a process is slower
(the search's was, on file), so all four are **set apart**.

| A round | Taps |
|---|---|
| Our app comes back to the front, from the Home screen | One tap on the box, **set apart** |
| Then | Box, bare, box, and one on the Library's search, in an order that changes each round |
| Contacts comes back to the front, from the Home screen | One tap, **set apart** |
| Then | Two taps |

Which app opens the rounds changes with each run. Both come back by way of the Home screen, so a return is the same act for either.

*The turn:* **the fix, today's tree, today's tree, the fix.** Later taps on each tree: **the box 12, Contacts 12, the bare field 6, the Library's search 6.** The taps set apart are printed beside them: the first after an
app comes back (six a tree) and a launch's first keyboard (two a tree).

*A launch's first keyboard is not carried as a series.* Two readings a tree show its size and settle nothing. What is lost: her "worse at first" is not laid against another app here. The third turn
showed that a launch adds about 250 ms to the keyboard standing, on both our fields, so the question is worth its own turn of about eight launches a field, or her phone, where the first tap after a launch and after an unlock is already on the sitting's list.

*The minutes, without the boot and its settle:* **about 22.5** (four runs of 5.4 and the gaps). With two rounds in place of three, by a switch at the run and no new build: **about 18**, with 8, 8, 4 and 4 taps a tree. Under that it is not run.

**5. What counts as a difference, written before the run**

Read on later taps, for each tree by itself, **the box against Contacts**, twice: on *touch to the keyboard starting to move* (the headline: it is what she describes) and on *touch to standing*. "Gap" is the box's median less Contacts'.

| Outcome | The gap | The ranges |
|---|---|---|
| **The box is slower** | 17 ms or more | The box's lower quarter lies above Contacts' upper quarter, and the box's median is above Contacts' in both runs of that tree |
| **No difference this turn can see: within one picture** | Under 17 ms either way, its number told, and under 17 carried to the glass too | Whatever they do |
| **At the edge of one picture** (§10.18's rulings, 14) | The log's gap and the same gap carried to the glass, 11 ms more, fall on different sides of 17: by the log the box is 6 to 17 ms slower, or 17 to 28 quicker | As their row asks: none under 17; at 17 and over, the quarters apart and both runs agreeing. A clean reading, told with both numbers. It is not "not settled" |
| **Not settled** | 17 ms or more, and the quarters are not apart or that tree's two runs do not agree | And always: fewer than 9 of the 12 taps left on either field (6 of 8 in the short form); the box's two runs on one tree more than 17 ms apart; or a check of item 6 that spoils the turn |

- *Only the start of the move is carried to the glass.* At the standing the untimed clip shows no steady lean between the two apps (the box's own three rises lie 21 ms apart there, Contacts' four within 8), so that second reading stays the log's alone, its fourth outcome does not exist, and it is told as such.
- *The size is always told beside the whole* (§10.18's rulings, 5): the gap in ms, and as a share of the box's own wait from the touch to the keyboard starting to move.
- *Why 17.* It is one picture at sixty a second, so less than that cannot show on the glass at that rate, and it is four times the uncertainty of item 3.
- *The box quicker by the first row turned about* is told as such, with the second outcome's sentence and its own numbers.
- *Today's tree and the fix* are "the same" when their two gaps are within 17 ms of each other. If Contacts' own medians on the two trees are further apart than that, the stretch itself moved, and only the gaps are compared.
- *The bare field and the Library's search* are laid beside the box and beside Contacts by the same rule, with six taps, and say where a gap lies, never whether there is one.
- *These are numbers for what this turn can see.* They are not a claim about what a hand can feel. By the pictures' road every 17 here is 34, and nothing is carried: the pictures are the glass.

**6. What would show the control unfair, or the turn spoiled**

Each is printed by the reader from the run's own output, whatever the outcome.

| # | What | How it is seen | What follows |
|---|---|---|---|
| 1 | A keyboard of another kind or height | The keyboard's place in the log on every tap (the box's: top 546, 328 tall); its picture once a field, in the untimed turn | Contacts is unfit: Settings, or no turn |
| 2 | A keyboard up, or on its way out | The last "gone" line less than 4 seconds before the touch, or any keyboard line between | That tap is spoiled |
| 3 | A cold process inside a warm series | The process's number the same through the run, and at least two rises of its own before its first counted tap | That run's series is spoiled |
| 4 | A field found after a miss, or the wrong field | All places found before the rounds; the app named in the log is the one tapped | That tap is spoiled |
| 5 | A line missing, doubled or out of order; the finger down for other than 60 to 80 ms | All moments in order, from one process (on file 66 to 74 ms) | That tap is spoiled |
| 6 | The load | **No run starts above 6.** At 8 or more at a run's end, or in the stage holder's record during it, that run is spoiled | Wait up to three minutes, then report and start nothing |
| 7 | A sheet or an alert in Contacts | Counted at each launch, and a picture kept | In the untimed turn: Settings. In the timed one: Contacts' taps after it are spoiled |
| 8 | The method | Item 2's check against the probe | The turn says nothing of Contacts |
| 9 | The bare field moving the box | The box here on the fix against today's tree on file (173.5): more than 17 ms off is said beside every number | Said, not spoiled: the trees and the boot differ too |

A spoiled tap is printed and named. It is never dropped in silence and never made again.

**7. What each outcome may be said to show, and what it may not**

*Always:* it is this simulator, on this Mac, never her phone. A field inside our own process (the search, the bare field) cannot speak of other apps; only Contacts can, and only for itself. The fix was not
built to shorten the wait, so the two trees reading alike is what is expected.

| The doubt | Ruled out or left open |
|---|---|
| **Our Debug build against a shipped app** | **LEFT OPEN.** Our own code is slower in Debug and Contacts is Apple's finished build. The bare field, which has almost none of our code before the keyboard is announced, shows how much there is to argue about. Her phone runs a Release build |
| A cold process | Ruled out for later taps (item 6, 3). First taps are set apart |
| The keyboard's kind | Its height and place ruled out tap by tap. The Search key, and correction being off in a search field, are left open. The Library's search has correction off too, which bounds that half; no field of ours has the Search key |
| Contacts opening its search on the tap | Left open. It can only make Contacts slower: it cannot explain a slower box, and it can hide a small one |
| The finger | The same on every field: the test's, held down about 67 ms. A real finger is hers |
| One app standing for "other apps" | Left open. She said other apps; this is one |

*If the box is slower,* the turn may say by how much, on which tree, and in which stretch: before the field asks for its keyboard, from there to the announcement, from there to the move, or in the rise. With the bare field it may say
more. A bare field as slow as the box puts the time in what the two share: the process, its Debug build, the probe, and the shell's listeners. A bare field as quick as Contacts, with the
box and the Library's search both slower than it, puts it in what those two share and the bare field lacks: a field hosted in the shell's pages, the caret's flip and what it sets off. Only a box slower than the search as well has
time of its own (§10.18's rulings, 3). It may not say what a cure would gain on her phone.

*If there is no difference,* it may say that this simulator does not show the lag she feels. It may not say that the lag is not there, nor whose the wait is.

*What would go to her,* the letters filled in from the run, and with any of them that the moments are the system's and not what an eye sees (§10.18's rulings, 12):

- **The box is slower.** "On the simulator the quick note box is slower than another app. In Contacts the keyboard starts to come up N ms after the tap, and in the quick note box M ms after it, so ours starts about D ms later, about X in a
  hundred of that wait, on today's app and on the fix [alike / but not alike: …]. That is the direction you described; whether it is the size you feel, your phone on video decides. What I told you about iOS raising its keyboard stays taken back.
  The time goes [where]. This is a test build on a simulator, so your phone's number will be another one. The fix I built makes the rise one motion and was never meant to make it start sooner. Nothing more is built without your word."
- **No difference this turn can see.** "On the simulator I can't reproduce the lag you feel: after a tap the keyboard starts to come up as soon in the quick note box as in Contacts' search field, to within one sixtieth of a second (M and N ms).
  Contacts opens its search on that same tap, which is work our box doesn't do, so a small extra of ours could be hidden behind it. That does not mean you are wrong. Your phone is not this Mac, holds your whole library and runs the released
  app, and none of that was tested. The video at your sitting, the same tap in another app beside it, is what will show it."
- **At the edge of one picture.** "On the simulator the quick note box and Contacts' search field are very close, and I can't tell you which side of the line they fall on. By the system's own moments our keyboard starts to come up D ms later than Contacts' (M and N ms after
  the tap). In a recording made just before, ours also moved about 11 ms later on the screen than those moments say, which would make it about G ms: a little more than one sixtieth of a second, where the first number is a little less. The turn was clean; another one like it would say the same. What
  settles it is pictures of the real thing, so your phone's video decides, the same tap in another app beside it. What I told you about iOS raising its keyboard stays taken back."
- **Not settled.** "I made the same tap in the quick note box and in Contacts' search field on the simulator, and the readings don't settle it: [why, in one line]. So I still can't tell you whether the box is slower than other apps, and I take back
  what I told you about iOS raising its keyboard. The video at your sitting is what will show it."

**8. The untimed turn, about 10 of 12 minutes**

Boot, `intelligencetasksd` off, accessibility armed, the five-minute settle (5.6); one run on the fix, one round, with Contacts and Settings both, recorded by the simulator itself (about 3.5); down and released (0.3). After the release the log is copied
and read; that needs no stage.

*It shows:* (a) each app opens, with no sheet and no alert; (b) its search field is found, and what it and its close button are called (the page's elements are printed once, with the keyboard down and up); (c) a picture of each keyboard; (d) **that Contacts writes the five lines**, each once a tap;
(e) the probe and the log agreeing on our own taps; (f) in the clip, the keyboard's first moving picture beside the log's line, for Contacts as for the box; (g) that the reader prints its tables. Its times are printed as UNTIMED and are never used.

*What can still be mended after it.* Without a build, by switches given at the run: which system app, its close button's name, the number of rounds. The reader is outside the build and can be mended at any time, after the timed turn too, since the raw log is kept. In the test's
code: only until 2:55, and it takes both trees' builds again (13 to 18 seconds each on file).

*What stops the timed turn:* neither app's field is fit by checks 1 and 7; or the probe and the log do not agree.

**9. Every file, and what of it is in Release**

| File | What | In Release |
|---|---|---|
| `App/Variorum/VariorumMobileUITests/MobileOtherAppKeyboardUITests.swift` (new) | One class on the shared case: the runs above, and one printed line a tap (its number, its field, its clock time, the probe's two numbers) | Nothing: test code |
| `App/Variorum/VariorumMobileUITests/MobileCaptureBoxTapUITests.swift` | One optional argument on `launchSettled`, `probe: String = "1"`, so a launch can ask for the bare field. No existing call changes | Nothing: test code |
| `App/Variorum/VariorumMobile/Features/Perf/MobileTapProbe.swift` | Control B: a plain `UITextField` laid on the app's window as the probe's two elements are, there only when the launch's environment asks for it by name. About fifteen lines inside the file's `#if DEBUG`, and its header's sentence | Nothing beyond what the probe has: the site names and one empty function |
| `notes/plans/fixes/vm-296-keyboard-log.py` (new) | The reader: the log and the run's lines in, the tables, checks and outcome out. Written and tried on file before the turn, against the 24 taps | Not compiled |

No limit of the brief is crossed: no line outside `Features/Perf/` and the UI test target; no target, scheme, configuration, identifier, entitlement or project change (the project lists neither folder's files); nothing installed on the simulator but our own products.

**Control B: what it is, and what it still shares.** A bare field in our own window and outside the shell's views. It leaves out SwiftUI's text field, the box's focus, and the rebuilding of the box and the shelf when the caret comes. It still shares the process, its Debug build, the probe, the main
thread, and every listener of the shell: the shell hears its keyboard as it hears the box's and builds its pages again. So a quick bare field clears the process, and a slow one does not say which of those is slow. It costs six taps a tree, a minute and a half of the twenty. A window of its
own was weighed and left: a second window takes the key from the app's, and the box's next tap would pay for taking it back.

**The time.** From the rulings, my share is the two test files, the reader, two builds and the commands, about half an hour. So the untimed turn's place at about 2:30 can be met if the rulings come by about 1:30, and the timed one at 3:15 if the untimed turn shows Contacts or Settings fit. The code is small and the
reading is already tried. **What would make 3:15 wrong:** neither field fit, or a change to the test's code that is not built by 2:55. Then the timed turn waits for a quiet window of its own, and nothing is lost but the hour.

**Where a ruling is wanted**

1. **The log in place of the recording** (item 2). Recommended. The recording stays in the untimed turn, and as the road if Contacts does not write the lines.
2. **Control B, built** (items 4 and 9). Recommended: if the box is slower, it is the difference between "slower" and "slower, and here". Without it nothing under `Features/Perf/` changes, the app's library stays the one on file, and the turn is about a minute and a half shorter.
3. **The optional argument on the shared `launchSettled`** (item 9). Recommended over a second copy of the launch in the new class. It goes with 2.
4. **The numbers of item 5:** 17 ms, the quarters, both runs, 9 of 12; and 34 ms if the pictures have to be read. Recommended as written.
5. **Contacts, with Settings taking its place whole if the untimed turn shows Contacts unfit** by checks 1 or 7, by the switch and with no further ruling. Recommended. One system app is timed, not two: a second would cost about five minutes.
6. **Twenty minutes and three rounds, or fifteen and two** if the stage holder has no more; under fifteen, no turn. Recommended.
7. **The load:** no run starts above 6; 8 or more spoils a run. Recommended; it is stricter than the stage's own rule (single figures).

#### The build (stop 2: built, not tested, not walked)

**What was written** (`e781300f1`; the reader's `clip` road came with the commit of this section):

- **`MobileOtherAppKeyboardUITests`** (new, one test): a run as item 4 has it, one printed line a tap (`VM296-KEY|…`). It judges no time. It is red when one of our own taps has no keyboard by the probe, a field is not found, or the other app could not be read; in
  that last case it goes on with the rest. Its switches are named in its header, and its first line says which arrived; a run whose lines say "unnamed" got none.
- **`TapBareField`**, in `Features/Perf/MobileTapProbe.swift`, inside `#if DEBUG`: a plain `UITextField` on the app's window, only for a launch whose probe is asked for as `bare-field`.
- **`launchSettled(pressing:probe:)`**, one optional argument. No existing call changes and no other line of the shared case.
- **`notes/plans/fixes/vm-296-keyboard-log.py`**, the reader. `turn` reads a turn; `on-file` lays an older turn's log beside the probe's lines; `clip` lays a recording beside the log. `--help` has the rest.

**The reader, tried on what is on file** (nothing was run for it):

- *The 24 taps.* The second turn: 15 rises in the log and 15 taps in the readings, the probe later by 0.24 ms (0.20 to 0.42) at the announcement and 0.86 (0.67 to 1.22) at the keyboard up. The third: 9 and 9, 0.35 (0.26 to 1.01) and 1.36 (0.86 to 1.88). Every tap whole.
- *The whole of `turn`,* on four made-up runs whose lines point at the second turn's taps, the search standing in for the other app: 59 taps of 59 found, the keyboard's place read on each, "it holds" from the check against the probe, and
  "within one picture" with its number. The rule by itself gives each of item 5's outcomes on made-up numbers: slower, quicker, within one picture with ranges that do not meet, and not settled for each of its reasons.
- *The clips.* In both recordings on file the foot of the screen starts to move from 13 ms before to 6 ms after the log's line, about the middle of the clip's own ties.
- *The turns' command blocks* were run with a stand-in in place of `hosted-run`: the switches, the run files and the folders come out as written, the log's copy is 322 MB, and the reader reads from it.
- *Not tried, since nothing on file has it:* another app's lines, and the switches on a UI test's run.

**The two builds,** one at a time, one other build on the machine at each start, 43 GB free, exit 0, no warning in the three Swift files. The logs are `DerivedData/vm-296-s/control-TK2SpikeUITests-<reverted|fix>.log`.

| Tree | `TK2SpikeUITests` |
|---|---|
| Today's (the revert applied) | 00:45:58 to 00:46:20, `** TEST BUILD SUCCEEDED **` |
| The fix (restored from its commit) | 00:46:31 to 00:46:46, `** TEST BUILD SUCCEEDED **` |

| First 16 of the SHA-256 | The fix (`Build/Products`) | Today's tree (`Products-reverted`) |
|---|---|---|
| `VariorumMobile.debug.dylib` (**the app's code**) | `58764783b3277c27` | `f0469acfd85e4169` |
| `VariorumMobileUITests` | `537d7fbe1e05c90b` | `537d7fbe1e05c90b` |

- **The app's code library differs between the trees.** The fix's calls `boxMotion` once, today's never. Neither is the library on file any longer: both have the bare field.
- **The UI test bundle is the same in both,** to the byte. `MobileOtherAppKeyboardUITests` has one test in each.
- **The run files** of both folders have "Build/Products" 0 times and "/Users/" 0 times; the quiet one says `keepNever` in both.
- **`Products-reverted`** was removed and made again at 00:46:31 (§7's four conditions). No evidence folder was touched. The hosted scheme was not built, so the hosted test bundles in both folders are older than the app beside them: **no hosted test may be run from these folders.**

#### The untimed turn, in order

From `App/Variorum/` in this worktree. The claim is `vm-296-capture`, **12 minutes**, held already: the runner never claims. Nothing in it is timed. Each step's shell begins with this block.

```sh
UDID=<simulator-udid>;  DEST="platform=iOS Simulator,id=$UDID"
NEW=DerivedData/vm-296-s/Build/Products;  OLD=DerivedData/vm-296-s/Products-reverted
XQ=TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64-quiet.xctestrun
E=DerivedData/vm-296-s-evidence;  R=../../notes/plans/fixes;  SCREENS=../../notes/plans/vm-296-screens
DEVLOG=~/Library/Developer/CoreSimulator/Devices/$UDID/data/var/db
key() {   # <evidence> <products> <the run's name> <other: contacts|settings|both> <first: ours|other> <rounds> [look]
  env TEST_RUNNER_VM296_RUN=$3 TEST_RUNNER_VM296_OTHER=$4 TEST_RUNNER_VM296_FIRST=$5 TEST_RUNNER_VM296_ROUNDS=$6 ${7:+TEST_RUNNER_VM296_LOOK=1} \
    ../../Tools/hosted-run --targeted --evidence $E/$1 --expect-at-least 1 \
    -- xcodebuild test-without-building -xctestrun "$2/$XQ" -destination "$DEST" -only-testing:VariorumMobileUITests/MobileOtherAppKeyboardUITests; }
keep_log() { mkdir -p $E/$1 && cp -Rc $DEVLOG/diagnostics $DEVLOG/uuidtext $E/$1/ && du -sh $E/$1; }      # the device shut down first

# 1 — boot, quiet the crash-looping daemon, arm accessibility, settle five minutes (5.6 min)
xcrun simctl boot "$UDID" && xcrun simctl bootstatus "$UDID" -b
xcrun simctl spawn "$UDID" launchctl disable system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" launchctl bootout system/com.apple.intelligencetasksd     # an error here means it was not running
xcrun simctl spawn "$UDID" defaults write com.apple.Accessibility ApplicationAccessibilityEnabled -bool true
sleep 150                  # twice, each in a call of its own if the shell cuts long ones short
sleep 150; uptime

# 2 — one round on the fix with both apps, recorded (about 3.7 min). Start it only with five minutes or more of the claim left
xcrun simctl io "$UDID" recordVideo --codec=h264 --force $SCREENS/control-untimed.mp4 & REC=$!
sleep 2; date
key k-untimed $NEW fix-0 both ours 1 look
date; kill -INT $REC; wait $REC

# 3 — down (0.3 min), then the release, and its time noted
xcrun simctl shutdown "$UDID"
(cd ~/dev/variorum && Tools/stage release --who vm-296-capture); date

# 4 — no stage needed: the log kept, then read
keep_log k-untimed-log
nice -n 15 python3 $R/vm-296-keyboard-log.py turn --log $E/k-untimed-log/diagnostics --run $E/k-untimed/console.log=fix --untimed \
  --lines $R/vm-296-control-untimed-lines.txt | tee $R/vm-296-control-untimed-readings.txt
nice -n 15 python3 $R/vm-296-keyboard-log.py clip --log $E/k-untimed-log/diagnostics --clip $SCREENS/control-untimed.mp4 --from "<step 2's first date>" --to "<its last>"
grep -n 'VM296-KEY|fix-0|[a-z]*|elements' $E/k-untimed/console.log        # each app's elements, at rest and with the keyboard up
```

**The minutes:** 5.6 + 3.7 + 0.3 = **about 10 of 12.** No room for a retry: a run that executes 0 tests ends the turn, and it is asked for again.

**What it has to show**

| # | The question | Where the answer is |
|---|---|---|
| a | Each app opens with no sheet and no alert | `check 7`, and the picture |
| b | Its search field and close button are found | The "at rest" and "closed by" lines; else "not read", with the elements printed |
| c | The keyboard is the box's | `check 1` by the log; the pictures kept in the result bundle, one a field |
| d | **The app writes the five lines, each once a tap** | "the five lines", 4 of 4 taps for each app |
| e | The probe and the log agree on our own taps | `check 8`, eight taps |
| f | The glass: the foot moves with the log's line, for the app as for the box | The `clip` lines, then the pictures: an app whose field sits at the foot may light it up before its keyboard comes |
| g | The switches arrived | The first line: `fix-0`, rounds 1, both |
| h | The bare field is seen, clear of the books, and takes the caret | The clip |

**What follows.** Contacts fit by a, b, c and d: the timed turn runs with it. If not, Settings by the same four. Neither writing the lines: stop and report (§10.18's rulings, 2). A prompt on the Mac: type nothing, say so, stop. The run red for any other reason: record it as it is; it is not run again.

#### The untimed turn's readings (2026-12-25)

**Contacts writes the five lines, each once a tap, four taps of four. So does Settings. The timed turn can run by the log, with Contacts.** *(Corrected 2026-12-25, §14.3, stage 2, finding 5: the reader counted the announcement's and the standing's lines. That the asking and the start of the move come once a tap was not checked; it is read when the reader is mended and run again on the kept log.)* *(Read 2026-12-25, §10.21, ruling 8: "each once a tap" is FALSE for two of the five. "Starts" comes twice on every tap, in Contacts, in Settings and in our three fields alike; "asks" comes twice on every tap of Contacts and once elsewhere. The touch, the announcement and the standing come once. The numbers: §10.22.)* Nothing in this turn was timed: the simulator was being recorded, it had just booted, and there are one or two taps a field. **Every
time below is UNTIMED and is no reading of anything.**

**One thing is not as the proposal said, and is ruled on** (below, "The log and the glass"): beside another app's, our keyboard moves on the glass about 11 ms later than the log says.

**The turn.** The claim from 01:01, its end 01:13:19. One run, not repeated, no prompt, no sheet. The device was shut down and the claim released at **01:11:46**. Contacts showed only the simulator's six sample people, and no account.

| Run | Tree | The run's own result line | `hosted-run`'s verdict |
|---|---|---|---|
| `k-untimed` | the fix | "Executed 1 test, with 0 failures (0 unexpected) in 278.727 (278.744) seconds" | "VERDICT: GREEN (0) - 1 test(s) executed over 1 run(s)" |

(`k-untimed`'s meta counts two new crash reports, both of `AppIntentsLiveEntityService`, a system service.)

**What it had to show**

| # | The question | Seen |
|---|---|---|
| a | Each app opens with no sheet and no alert | YES, both: 0 alerts, 0 sheets, none of the system's |
| b | Its search field and close button are found | YES. Both are search fields at rest (not buttons), at the foot of the page: Contacts' at (28, 808), 286 wide. The button that closes the search is called **"close"**, at (351, 493), and was found by itself: no switch is needed |
| c | The keyboard is the box's | YES in place and height: top 546, 328 tall, on all sixteen taps, with the same three suggestions above it. Its return key is a greyed Search |
| d | **The app writes the five lines, each once a tap** | **YES: Contacts 4 of 4, Settings 4 of 4** *(corrected 2026-12-25, §10.21, ruling 8: that all five are there, yes; once a tap, no: "starts" twice in both, "asks" twice in Contacts)* |
| e | The probe and the log agree on our own taps | YES, eight of eight: the probe later by 0.30 ms (0.26 to 0.87) at the announcement and 0.82 (0.37 to 1.11) at the keyboard up |
| f | The glass moves with the log's line | WITHIN ONE PICTURE, WITH A LEAN between the apps: below |
| g | The switches arrived | YES: `fix-0`, one round, both apps |
| h | The bare field is seen, clear of the books, and takes the caret | YES: a thin frame alone in the page's middle; the opened box passes under it |

No tap of the sixteen was spoiled. The reader's check 9 says the box stood 27 ms off its times on file: that is the recording, as in the clips on file (from the announcement to the start 8 and 38 ms here, 35 in Unit F's clip, 6.5 in every tap that was not recorded).

**The log and the glass.** The reader's `clip` now follows the keyboard itself, by its keys, picture by picture, and tells when it has half its way behind it. The foot of the screen, which I had used before, misleads in another app, where the whole page changes at once.

| Half its way, after the log's "starts to move" | Later taps and returns | The process's first keyboard |
|---|---|---|
| Our three fields | 66 ms (64 to 67), the five later taps and returns from 01:09 on; all seven later rises read 65 (64 to 67). Corrected 2026-12-25 (§14.3, stage 2, finding 3) | 59 |
| Contacts | 55 (51 to 56), three | 36 |
| Settings | 52 (52 to 53), three | 34 |

- **So by the glass our keyboard moves about 11 ms later beside Contacts' than the log says** (14 beside Settings'), steadily, in all our fields alike, the bare one too. Why is not known. It is less than one picture, but it is most of the 17 ms the rule asks for, and it always leans the same way: the log is kind to us.
- It moves nothing *inside* our app: the box, the search and the bare field have the same lean.
- It is measured with the recorder on, in one clip. That it is the same without the recorder is SUSPECTED; it cannot be seen without one.
- *The proposal's item 2 said that "starts to move" is what the glass shows, by our own app's rises.* That holds inside our app and is not enough between two apps.

**Ruled, before the timed turn** (§10.18's rulings, 14): the outcome's first reading stays the log's; the reader prints beside each gap the same gap carried to the glass; and where the two fall on different sides of 17 ms the outcome is a fourth one, "at the edge of one picture". The reader does it, and was tried again
on the pretended turn and on made-up gaps: +3 and +5.9 ms, within one picture; +6, +12 and +16.9, at the edge; +17 and +40, the box is slower; -10, within; -20, at the edge; -30, quicker; and "not settled" for quarters not apart, runs that do not agree, too few taps, and the box's two runs apart.

**The minutes, by the clock**

| Step | Took |
|---|---|
| Boot, the daemon, accessibility | 01:01:29 to 01:01:39 |
| The settle | to 01:06:35, load 3.72 |
| The run, one round, both apps | 01:06:47 to 01:11:39, 4.9 minutes. **One of them was lost at the end:** after the last act in Settings the test tool waited sixty seconds for its animations to be reported finished |
| Down and released | 7 seconds |

*What that makes of the timed turn.* From the taps' own times: 42 seconds from a run's start to its first tap, 60 more to the first round, **71 a round,** about 12 at the end. **A run of three rounds is 5.4 minutes, not 4.7;** four with their gaps and the shutdown are **about 22.5 minutes of the 25.** The fourth starts at about 16.5, with 8.5 left:
the six-minute floor holds. With two rounds, 4.3 a run and 18 in all. If the tool's sixty seconds came at the end of every run (it did not come once in Contacts), the fourth run would start under the floor and be left out.

**Seen on the way, and measured by nothing here** (§10.18's rulings, 15: a thing seen, not a finding and not a cause; no sentence says it is what she feels). From the clip's pictures, eight taps: the first picture after the touch in which at least forty dots of the screen differ from the one before it by more than 6 in 255.
- **Contacts' and Settings' fields answer the finger at once:** the field lightens a shade within 15 to 33 ms of the touch, faintly. Nothing of ours changes until the caret shows, 110 to 128 ms after it, in the box, the search and the bare field alike. Contacts' own caret comes later than ours, at 171 to 193.
- In Contacts the page and the keyboard start together; in ours the band in the bar's colour comes first, at about 190 ms (§8, Q-8).

**Where it is kept.** The printed lines: `notes/plans/fixes/vm-296-control-untimed-readings.txt`; the clip's: `vm-296-control-untimed-clip.txt`; the 128 lines of the log that were used: `vm-296-control-untimed-lines.txt`. The log's copy: `App/Variorum/DerivedData/vm-296-s-evidence/k-untimed-log`, 342 MB. The clip: `notes/plans/vm-296-screens/control-untimed.mp4`,
local. Contacts' and Settings' printed elements are in `k-untimed/console.log`, local.

**What is mended:** the reader (its `clip`, and the line beside a gap). **What needs no mending:** the test. No build is asked for, and the two folders' hashes stand.

#### The timed turn, in order

For a reader who has only this record. **Read first:** §10.18's closing block (the rulings), this section's items 4 to 7, §10.7 from "Under the claim", §10.11's "One rule for every command line" and "The checkpoint rules, restated". Nothing is built and no line of code changes.

**Settled by the untimed turn:** the app is **Contacts**, its close button is found by itself, and the rounds are **three** (two only if the claim is under 25 minutes). The two folders' hashes are "The build"'s. The runner's rulings (§10.20) govern where a word here differs.

```sh
# Each step's shell begins with the untimed turn's first block (its definitions, to the line "# 1").

# 0 — once, any time: the run's own script. It is what each run is started by, in the background, and it leaves a .done file
cat > $E/k-timed.zsh <<'X'
# k-timed.zsh <number> <tree: fix|today> <first: ours|other> <rounds>
UDID=<simulator-udid>;  E=DerivedData/vm-296-s-evidence;  P=DerivedData/vm-296-s
out=k-$1-$2;  products=$P/Build/Products;  [ $2 = today ] && products=$P/Products-reverted
ready=no
for i in $(seq 18); do   # the one-minute load at 6 or under, waited for up to three minutes
  L=$(sysctl -n vm.loadavg | awk '{print $2}');  awk -v l=$L 'BEGIN{exit !(l<=6)}' && { ready=yes; break; };  sleep 10; done
if [ $ready = yes ]; then
  echo "load $L, started $(date)";  uptime > $E/$out-load.txt
  env TEST_RUNNER_VM296_RUN=$2-$1 TEST_RUNNER_VM296_OTHER=contacts TEST_RUNNER_VM296_FIRST=$3 TEST_RUNNER_VM296_ROUNDS=$4 \
    ../../Tools/hosted-run --targeted --evidence $E/$out --expect-at-least 1 \
    -- xcodebuild test-without-building -xctestrun "$products/TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64-quiet.xctestrun" \
       -destination "platform=iOS Simulator,id=$UDID" -only-testing:VariorumMobileUITests/MobileOtherAppKeyboardUITests
  uptime >> $E/$out-load.txt;  echo "ended $(date)"
else echo "LOAD $L: NOT STARTED"; fi
touch $E/$out.done
X

# 1 — on the line to boot, before the claim: the untimed turn's step 1, whole (5.3 min). At the settle's end:
: > $E/quiet-4.ask
# then wait for the claim: claim-end.txt AND quiet-4.go, both newer than quiet-4.ask (calls of under three minutes, again if they have not come)

# 2 — under the claim, the four runs in this order, one at a time (5.4 min each). First, before each: minutes left, by claim-end.txt's first line
left() { echo $(( ($(date -j -f %H:%M:%S "$(head -1 $E/claim-end.txt | cut -c1-8)" +%s) - $(date +%s)) / 60 )); }
left                                                                    # six or more (five with two rounds), or start nothing more
nohup zsh $E/k-timed.zsh 1 fix ours 3 > $E/k-1-fix.out 2>&1 &
#   poll, in calls of under three minutes:   until [ -f $E/k-1-fix.done ] || [ $SECONDS -gt 165 ]; do sleep 3; done; cat $E/k-1-fix.out | grep -E "load|LOAD|VERDICT|ended"
nohup zsh $E/k-timed.zsh 2 today other 3 > $E/k-2-today.out 2>&1 &      # and so on: poll, left, the next
nohup zsh $E/k-timed.zsh 3 today ours 3 > $E/k-3-today.out 2>&1 &
nohup zsh $E/k-timed.zsh 4 fix other 3 > $E/k-4-fix.out 2>&1 &

# 3 — down, then the release, and its time noted
xcrun simctl shutdown "$UDID"
(cd ~/dev/variorum && Tools/stage release --who vm-296-capture); date

# 4 — no stage needed, niced, and not inside another run's quiet stretch without the architect's word. Add --short when the rounds were two
keep_log k-timed-log
nice -n 15 python3 $R/vm-296-keyboard-log.py turn --log $E/k-timed-log/diagnostics \
  --run $E/k-1-fix/console.log=fix --run $E/k-2-today/console.log=today --run $E/k-3-today/console.log=today --run $E/k-4-fix/console.log=fix \
  --load $E/k-1-fix-load.txt=fix-1 --load $E/k-2-today-load.txt=today-2 --load $E/k-3-today-load.txt=today-3 --load $E/k-4-fix-load.txt=fix-4 \
  --lines $R/vm-296-control-lines.txt | tee $R/vm-296-control-readings.txt
```

**The minutes, without the boot and its settle, by the untimed turn's clock:** four runs of 5.4, the gaps and the shutdown, **about 22.5 of 25;** with two rounds **about 18** (4.3 a run). The boot and settle are 5.3 more, before the claim.

**The rules of the turn**
- **A run starts only with six minutes or more of the claim left** (five with two rounds). With less, shut down and release. A tree with one run of its two has too few taps left and is "not settled" by the rule; that is told, never filled in.
- **A load above 6 after three minutes of waiting** ("NOT STARTED"): start nothing more, shut down, release, report.
- **A run that executes 0 tests:** §10.20's halt. **No other run is made twice,** whatever it says: a red run's lines stand, and the reader says what they are worth. `--run` and `--load` are given only for the runs that were made.
- **The test tool may wait sixty seconds at a run's end** for an app's animations. It is not a hang: `hosted-run` ends by itself.
- **Nothing else** is opened on the simulator, no clip is recorded, and no command walks the disk while a run is under way.
- **The stage holder's own load record** for the stretch is asked for by the architect afterwards. A reading of 8 or more inside a run spoils that run (item 6, check 6): add it as a line to that run's load file (`load averages: 8.10`), say so, and read again.

**What to write,** under "#### The control's readings" at the end of this section: the runs' own result lines and `hosted-run`'s verdicts; the later taps' table for both trees; the outcome lines as the reader prints them, for the start and for the standing, and for the start the line "carried to the glass" beside each, whatever the outcome (at the edge of one picture, both numbers and where the 11 ms comes from, as the reader says it); where a gap lies; the checks, each with what it said; every spoiled tap with its
reason; the taps set apart, in a table of their own; the log copy's size and place. No time is ever written as her phone's, and no sentence calls the wait the system's or the keyboard's own.

#### The control's readings (2026-12-25)

**By the reader, on both trees and at both moments: "NO DIFFERENCE THIS TURN CAN SEE: within one picture".** From the touch to the keyboard starting to move, the box's median is 8.3 ms before Contacts' on the fix and 6.3 ms before it on today's tree; carried to the glass by the 11 ms of §10.18's ruling 14, 2.7 and
4.7 ms after it. So this simulator does not show the lag she feels. It does not say that the lag is not there, nor whose the wait is (item 7): one simulator, one system app, later taps, a Debug build of ours. No time here is her phone's.

**One thing did not go as planned, and it touches the fix alone.** macOS's search index was expected to work once in every run, on both trees alike. The stage holder's record names it in none of the first three runs, and twice in the last one, which is the fix's. Twelve of the fix's later taps are marked for it below. Without them the fix keeps 8 taps on the box and 8 on Contacts, under
the 9 the rule asks for, so its outcome by the letter would be "NOT SETTLED: 8 and 8 taps left, of at least 9"; the gap itself stays within one picture. Today's tree is untouched by it.

**The turn.** The claim from 02:57:46, its end 03:28:46. Four runs in the ruled order, none repeated, no prompt on the Mac, no sheet or alert in Contacts, three rounds each, no renewal. The device was shut down and the claim released at **03:26:46**.

| Run | Tree, and who opens a round | From, to | The load before it | The load after it | The run's own result line | `hosted-run`'s verdict |
|---|---|---|---|---|---|---|
| `k-1-fix` | the fix, ours | 03:06:21 to 03:11:31 | 2.55 | 2.38 | "Executed 1 test, with 0 failures (0 unexpected) in 298.391 (298.397) seconds" | "VERDICT: GREEN (0) - 1 test(s) executed over 1 run(s)" |
| `k-2-today` | today's, Contacts | 03:11:32 to 03:16:36 | 2.38 | 2.13 | "Executed 1 test, with 0 failures (0 unexpected) in 299.309 (299.313) seconds" | the same |
| `k-3-today` | today's, ours | 03:16:37 to 03:21:39 | 2.13 | 1.85 | "Executed 1 test, with 0 failures (0 unexpected) in 297.314 (297.319) seconds" | the same |
| `k-4-fix` | the fix, Contacts | 03:21:40 to 03:26:44 | 1.85 | 3.21 | "Executed 1 test, with 0 failures (0 unexpected) in 297.418 (297.422) seconds" | the same |

- *GREEN says that the taps were made and heard.* The test judges no time.
- *The boot* was at 02:58:15, the settle 02:58:23 to 03:03:23. *The load before the first run,* every reading: 3.22 (03:03:30), 3.36, 2.68, 3.09, 5.18, 4.46, 4.48, 3.78, 3.54, **2.84 (03:05:46), 2.65 (03:06:01), 2.55 (03:06:20)**. The last three are the three under 3; the third came 19 seconds after the second, not 15.
- *The stage holder's own record* of the stretch, every 15 seconds: 81 readings inside the four runs, the highest 4.19 (in the last run, 03:25:05), no build at any of them. No run is spoiled by the load.
- `k-1-fix`'s meta counts two new crash reports and names one, of `AppIntentsLiveEntityService`, a system service, as in the untimed turn. The other three runs have none.
- The products were hashed again during the settle and are "The build"'s.

**The later taps,** ms, median and range, all of them counted:

| | The box | Contacts' search | The bare field | The Library's search |
|---|---|---|---|---|
| **The fix,** taps counted | 12 of 12 | 12 of 12 | 6 of 6 | 6 of 6 |
| Touch to the field asking | 80.6 (73.2 to 89.8) | 82.8 (75.7 to 90.0) | 82.4 (73.9 to 89.4) | 82.0 (76.7 to 85.2) |
| Asking to announced | 85.4 (82.7 to 94.2) | 68.5 (66.7 to 71.6) | 83.4 (79.2 to 95.5) | 97.1 (93.8 to 142.8) |
| Announced to starting to move | 6.7 (6.6 to 34.9) | 29.5 (28.7 to 30.3) | 6.2 (5.7 to 6.3) | 10.5 (7.9 to 43.1) |
| **Touch to starting to move** | **172.8 (165.2 to 215.0)** | **181.2 (171.3 to 189.8)** | 175.4 (163.4 to 179.2) | 188.8 (181.1 to 270.0) |
| Starting to standing | 393.2 (386.5 to 395.1) | 381.5 (377.5 to 384.3) | 387.2 (385.0 to 388.9) | 387.1 (384.5 to 388.9) |
| **Touch to standing** | **565.1 (554.8 to 602.7)** | **562.3 (555.6 to 569.8)** | 562.6 (548.4 to 568.2) | 576.5 (568.5 to 654.5) |
| **Today's tree,** taps counted | 12 of 12 | 12 of 12 | 6 of 6 | 6 of 6 |
| Touch to the field asking | 80.6 (75.3 to 89.3) | 84.0 (77.0 to 90.8) | 79.0 (75.9 to 82.8) | 79.7 (75.7 to 91.3) |
| Asking to announced | 87.2 (84.3 to 90.4) | 67.9 (66.0 to 69.5) | 83.6 (82.3 to 93.0) | 96.7 (95.9 to 97.9) |
| Announced to starting to move | 6.7 (6.4 to 7.1) | 28.9 (28.3 to 29.3) | 6.3 (6.1 to 29.2) | 8.0 (7.7 to 13.0) |
| **Touch to starting to move** | **174.6 (167.2 to 186.4)** | **180.9 (172.0 to 189.3)** | 170.2 (165.1 to 205.1) | 186.0 (179.9 to 196.9) |
| Starting to standing | 390.9 (389.0 to 394.9) | 383.0 (368.8 to 384.4) | 385.7 (384.9 to 387.7) | 387.7 (386.0 to 388.2) |
| **Touch to standing** | **565.4 (558.2 to 575.4)** | **563.7 (550.9 to 570.6)** | 557.0 (549.9 to 590.3) | 573.0 (568.2 to 584.7) |

**The outcome, as the reader printed it.** The gap is the box's median less Contacts'.

| Moment | Tree | The gap by the log | Of the box's wait from the touch to the move | Carried to the glass | The reader's outcome |
|---|---|---|---|---|---|
| Touch to starting to move | The fix | -8.3 ms | -5 in a hundred of 172.8 | +2.7 ms | "NO DIFFERENCE THIS TURN CAN SEE: within one picture" |
| | Today's | -6.3 ms | -4 in a hundred of 174.6 | +4.7 ms | "NO DIFFERENCE THIS TURN CAN SEE: within one picture" |
| Touch to standing | The fix | +2.8 ms | +2 in a hundred of 172.8 | not carried (ruling 14 is for the start) | "NO DIFFERENCE THIS TURN CAN SEE: within one picture" |
| | Today's | +1.7 ms | +1 in a hundred of 174.6 | not carried | "NO DIFFERENCE THIS TURN CAN SEE: within one picture" |

- *The 11 ms,* as the reader says it beside each gap: "the log's gap and 11, by which the untimed turn's clip shows our keyboard later beside this app's (few rises, the recorder on; without it SUSPECTED)". Both numbers fall on the same side of 17 ms on both trees, so the fourth outcome does not apply.
- *The two trees* are "the same": their gaps are 2.0 ms apart at the start and 1.1 at the standing.
- *Each run by itself, touch to starting to move,* the box and Contacts: `fix-1` 175.3 and 177.0; `fix-4` 172.8 and 185.3; `today-2` 173.3 and 180.9; `today-3` 175.6 and 180.0. *Touch to standing:* 568.8 and 559.9; 564.7 and 565.3; 564.4 and 564.0; 566.4 and 560.9.

**Where the parts differ** (the reader's `where` lines; every whole gap it prints is "within one picture"):

| Stretch, the box less Contacts | The fix | Today's |
|---|---|---|
| Touch to the field asking | -2.2 ms | -3.4 ms |
| Asking to announced | **+16.9 ms** | **+19.3 ms** |
| Announced to starting to move | **-22.8 ms** | **-22.2 ms** |
| Starting to standing | +11.7 ms | +7.9 ms |

- The box takes longer to have its keyboard announced, and Contacts' keyboard then waits longer before it moves. The two nearly cancel. Why is not known, and nothing here says.
- *Among our own, touch to starting to move:* the box less the Library's search -16.0 ms on the fix and -11.5 on today's; the box less the bare field -2.6 and +4.3; the search less the bare field +13.4 and +15.8. *Beside Contacts:* the search +7.7 and +5.1, the bare field -5.8 and -10.7 (by the log; six taps each).
- *Four of our later taps* started to move 29 to 43 ms after their announcement, where the others took 6 to 13: `fix-1` 23 (the box), `today-3` 15 (the bare field), `fix-4` 11 (the box) and 17 (the search). They are counted. The last two lie in the search index's first stretch; the first two do not.

**The checks**

| # | What it said |
|---|---|
| 1 · The keyboard's place | Top 546, 328 tall, for every field; Contacts' is "the box's" |
| 2 to 5 · Each tap | "0 of 112 taps" spoiled |
| 6 · The load | 1.85 to 3.21 before and after the runs; nothing at 8 |
| 7 · Sheets and alerts | None |
| 8 · **The method against the probe** | "it holds": 72 taps, the probe later by 0.25 ms (0.22 to 0.48) at the announcement and 1.06 (0.36 to 1.78) at the standing; 0 beyond 2 and 3 ms, 0 not laid |
| 9 · The box beside its later taps on file (173.5) | The fix 172.8 (-0.7); today's 174.6 (+1.1) |

**The search index's stretches.** They are placed by the stage holder's record, which names only the busiest process every 15 seconds. From 02:25 to 03:02 the index (`corespotlightd`) is there about every five minutes; its last stretch before the runs ends at 03:02:08, inside the settle. It is then at none of the readings until **03:24:04 to 03:25:05** and
**03:25:35 to 03:26:05**, both in `k-4-fix`. A tap is marked "in" when any part of it, from the touch to the standing, lies between those readings, and "may be" when it lies in the gap to the next reading (03:23:49, 03:25:20, 03:26:20). Sixteen taps, all of `fix-4`:

| Tap | Field, kind | Touch | Touch to starting to move | Touch to standing | In the stretch |
|---|---|---|---|---|---|
| 10 | the bare field, later | 03:23:55.9 | 179.2 | 568.2 | may be |
| 11 | the box, later | 03:24:03.9 | 215.0 | 602.7 | in |
| 12 | the search, later | 03:24:12.9 | 199.1 | 587.9 | in |
| 13 | Contacts, back | 03:24:23.0 | 204.3 | 583.3 | in |
| 14 | Contacts, later | 03:24:31.6 | 189.8 | 567.6 | in |
| 15 | Contacts, later | 03:24:40.3 | 189.1 | 566.6 | in |
| 16 | the box, back | 03:24:52.2 | 219.3 | 610.0 | in |
| 17 | the search, later | 03:25:01.2 | 270.0 | 654.5 | in |
| 18 | the bare field, later | 03:25:10.3 | 177.8 | 564.7 | may be |
| 19 | the box, later | 03:25:18.2 | 173.6 | 567.1 | may be |
| 20 | the box, later | 03:25:26.1 | 172.1 | 563.4 | may be |
| 21 | Contacts, back | 03:25:36.2 | 180.6 | 557.0 | in |
| 22 | Contacts, later | 03:25:44.8 | 181.5 | 560.8 | in |
| 23 | Contacts, later | 03:25:53.5 | 185.6 | 564.0 | in |
| 24 | the box, back | 03:26:04.3 | 200.0 | 593.9 | in |
| 25 | the box, later | 03:26:12.3 | 170.0 | 564.1 | may be |

*The fix's later taps twice.* The second and third columns are the reader's own rule, run over the tap lines of its readings file with the marked taps left out; the reader's printed outcome is the first column's.

| The fix | All counted taps | Without "in" and "may be" | Without "in" alone |
|---|---|---|---|
| Taps left, the box and Contacts | 12 and 12 | 8 and 8 | 11 and 8 |
| Touch to starting to move, the box | 172.8 (165.2 to 215.0) | 174.0 (165.2 to 199.3) | 172.1 (165.2 to 199.3) |
| The same, Contacts | 181.2 (171.3 to 189.8) | 177.4 (171.3 to 188.6) | 177.4 (171.3 to 188.6) |
| The gap by the log, and carried to the glass | -8.3, +2.7 | -3.4, +7.6 | -5.3, +5.7 |
| Touch to standing, the box | 565.1 (554.8 to 602.7) | 565.2 (554.8 to 591.7) | 565.1 (554.8 to 591.7) |
| The same, Contacts | 562.3 (555.6 to 569.8) | 560.6 (555.6 to 569.8) | 560.6 (555.6 to 569.8) |
| The gap | +2.8 | +4.5 | +4.5 |
| By the rule's letter, both moments | "NO DIFFERENCE THIS TURN CAN SEE: within one picture" | "NOT SETTLED: 8 and 8 taps left, of at least 9" | "NOT SETTLED: 11 and 8 taps left, of at least 9" |
| The bare field and the search, touch to starting to move | 175.4 and 188.8 | 172.8 and 187.4 (4 and 4 taps) | 175.4 and 187.4 (6 and 4 taps) |

- *So leaving them out moves the fix's outcome in one way only:* too few taps are left for the rule to give one. Every gap stays under 17 ms, by the log and carried to the glass. Whether the fix's outcome is told as printed or as not settled is not the runner's to say.
- *Today's tree* has no tap in a stretch; its numbers and its outcome are the same either way.

**The taps set apart,** touch to starting to move and touch to standing, ms. They are no series and give no outcome.

| Kind | Tree | The box | Contacts | The bare field | The search |
|---|---|---|---|---|---|
| Back from the Home screen, 6 and 6 | The fix | 180.6 (173.7 to 219.3); 568.3 (562.7 to 610.0) | 186.4 (177.6 to 204.3); 563.5 (555.6 to 583.3) | | |
| | Today's | 180.1 (173.6 to 185.5); 573.9 (565.3 to 584.3) | 190.4 (180.6 to 193.7); 565.8 (557.9 to 571.3) | | |
| A process's first keyboard, 2 and 2, each reading | The fix | 553.3 and 346.3; 951.7 and 730.6 | 351.8 and 353.1; 711.7 and 720.6 | | |
| | Today's | 364.1 and 369.9; 759.3 and 763.3 | 347.2 and 308.7; 712.0 and 674.2 | | |
| A field's first in a process that has had one, 2 and 2, each reading | The fix | | | 211.2 and 195.8; 599.7 and 583.5 | 227.6 and 194.2; 616.4 and 582.7 |
| | Today's | | | 177.8 and 192.4; 566.1 and 580.5 | 209.8 and 203.0; 597.7 and 591.7 |

- The box's 553.3 is the first keyboard of the first process after the device's boot. Two readings a tree settle nothing about a launch (item 4), and none is claimed.
- Of the fix's twelve returns, two on the box and two on Contacts are in the search index's stretches (the table above).

**What it may be said to show, by item 7 as ruled:** the log's moments, which are the system's own and not what an eye sees (§10.18's rulings, 12), do not differ by a picture between the box and Contacts' search field on this simulator, on either tree, on a later tap. It cannot say that she is right or wrong. A small extra of ours could hide behind the search
Contacts opens on the same tap. What her eye sees is measured on her phone's video.

**Where it is kept.** Every line the reader printed: `notes/plans/fixes/vm-296-control-readings.txt`. The 896 lines of the log it used: `notes/plans/fixes/vm-296-control-lines.txt`. Local, in `App/Variorum/DerivedData/vm-296-s-evidence/`: the four runs' folders, their load files, the readings before the first run (`k-before-run-1-loads.txt`), and the log's copy,
`k-timed-log`, 383 MB, kept until the ticket closes.

**The architect's rulings on the control's readings (2026-12-25, after the release).** Checked by the orchestrator
itself against the reader's printed lines (`notes/plans/fixes/vm-296-control-readings.txt`: the four outcome
lines, check 8, "spoiled|0 of 112 taps"), and the device and the stage after the release. The claim was held from
02:57:46 and released at 03:26:46, the device shut down first; four runs, none repeated, each "Executed 1 test,
with 0 failures (0 unexpected)".

1. **The outcome, by the rule written before the run: within one picture, on both trees, at both moments.** From
   the touch to the keyboard starting to move the box reads 174.6 ms on today's tree and 172.8 on the fix, and
   Contacts' search field 180.9 and 181.2: the box is 6.3 and 8.3 ms earlier by the log, and 4.7 and 2.7 ms later
   when the gap is carried to the glass (ruling 14). To the keyboard standing: 565.4 and 565.1 against 563.7 and
   562.3. Twelve of twelve taps are counted on each field on each tree, the method held against the probe on 72
   taps, and no tap was spoiled by a check of item 6. So on this simulator the system's own moments do not put the
   box behind a field outside the app.
2. **The search index, and the fix's outcome: told as printed, with what leans on it.** No check written before
   the run spoils a tap for another process's work, and the load never reached 8 (4.19 at most). The stage holder
   named that process at the GO, so its taps are marked and the numbers given both ways; that is said, and it does
   not rewrite the rule after the run. It worked only in the last run, the fix's second; today's tree has no
   marked tap. With the fix's sixteen marked taps left out, eight are left a field, one under the nine the rule
   asks of a series, and its gaps are still under one picture (3.4 ms earlier by the log, 7.6 later on the glass,
   4.5 later at the standing). So the fix's outcome is the printed one, with this beside it. It is not "not
   settled".
3. **The two trees read alike** (their gaps 2.0 and 1.1 ms apart), as expected: the fix was not built to shorten
   the wait.
4. **Where the parts differ, read and not explained.** The box's keyboard is announced 17 to 19 ms later than
   Contacts', and Contacts' then waits 22 to 23 ms longer before it moves; why is not known. The Library's search
   reads 11 to 16 ms later than the box to the move (186.0 and 188.8), and the bare field reads with the box
   (170.2 and 175.4), each on six taps, which say where a gap may lie and never that there is one.
5. **What this may be said to show, and what it may not** (rulings 5, 12 and 15; item 7). On this run's simulator,
   in a Debug build, the system's own moments come no later for the box than for Contacts' search field, within
   one picture. It does not show what an eye sees. It is one other app, and a search field; that field opens its
   search on the tap, which could hide a small extra of ours; it is never her phone. It does not say her report is
   wrong. What was SEEN in the untimed clip (ruling 15) is the first thing in this run that speaks to her words,
   and it stands first on her page.
6. **Ledger row 20: the control is done on the simulator,** and told to her the same hour, the thing seen first.
   Her phone's video is the sitting's: its request now asks for the field itself in the picture and the first
   change on the glass after her touch. Her phone's own screen recording does not show her finger, so that moment
   needs a second camera, which stays optional and hers. Nothing is built from any of it without her word.
7. **Commits after round 1's base** (`b47e36a98`): §14.3's head, the runner's brief's ruling 6, these readings and
   rulings, and the state texts. No line under `App/` and no line of the reader. By §14.3's condition 1 they are
   read by round 2 or, if none is earned, by one implementer's sanity pass and the lead's own line-by-line check.

### 10.20 Row 20 — the timed turn's runner (a fresh session; it runs and records; it builds nothing and changes no line of code)

**You are the runner of the control's timed turn in the run VM-296.** One session. Work only in
`~/dev/variorum-vm-296` on the branch `vm-296-capture-box-lags`. You write no app code and no test code and you
build nothing: if a run seems to need a change, you stop and report.

**What you are running.** One UI test class, `MobileOtherAppKeyboardUITests`, four times: the fix, today's tree,
today's tree, the fix. It taps the quick note box, the Library's search, a bare field of our own and one system
app's search field, turn about; the times are read afterwards from the simulator's own log by
`notes/plans/fixes/vm-296-keyboard-log.py`. What counts as a difference and what spoils a tap, a run or the turn
were written before any run (§10.19, items 5 and 6; §10.18's rulings). **The outcome is the reader's, by that
rule; it is never your opinion, and no sentence of yours calls the wait the system's or the keyboard's own.**

**Read first, yourself, in this order:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2, §7 (its bullet for
the seventh lead's takeover and the stage holder's later word after it; its last bullet, the environment traps);
§10.7 from "Under the claim" to the end of its rulings (the claim's end, the go files, the note file, the
shell-call rule); in §10.11, "One rule for every command line", "The turn's terms", its halts and "The checkpoint
rules, restated", which bind you as written; §10.18 whole with its thirteen rulings; §10.19 whole ("#### The timed
turn, in order" is your commands); `notes/SessionResiliencyProtocol.md`; the reader's file, so that you can read
what it prints; `Tools/hosted-run --help` and `Tools/assert-tests-ran --help`.

**Three stops.**

*Stop 1, "read in, ready":* reading only, and you write nothing. Report in a few lines: the tree clean and its
tip; the products' hashes as §10.19 gives them; the device shut down; the timed turn's evidence folders not yet
used; and anything in "The timed turn, in order" that you could not run as written, with what you would need.
Boot nothing and run nothing. The untimed turn has not run when you read: it may change which system app is
timed, its close button's name and the number of rounds, all of them switches at the run. When you are resumed
you are told the commit to read again. The orchestrator commits to this file while you read; that is expected,
and a tree that moves for that reason is no cause to stop.

*Stop 2, the turn.* The stage holder places this turn behind another run's, inside a quiet part. You are resumed
first with **the line to boot**: boot this run's device, quiet `intelligencetasksd`, arm accessibility and settle,
as written. That line is no claim: nothing is run on it. The orchestrator takes the claim on the stage holder's
GO and writes its end into `claim-end.txt` in the evidence folder; wait for that file in the foreground, and
start the first run only when it holds an end that leaves the turn's minutes. You never claim. Then the four runs
in order, each through `Tools/hosted-run` as written; before each, the load as §10.19 has it (none starts above
6). When the last has ended: the device shut down, the claim released
(`cd ~/dev/variorum && Tools/stage release --who vm-296-capture`), the time noted from `date`.

*Stop 3, after the release (no stage needed).* The reader, niced. Then "#### The control's readings" at the end of
§10.19: each run's evidence folder, its own result line and `hosted-run`'s verdict; the load before and after
each run; the reader's checks, tables and outcome as it printed them, for each tree; every spoiled tap named; the
method's check against the probe; where the lines the reader used are kept beside this record, and the log's
copy in the evidence folder with its size. Flip §10.19's LIVE STATUS in the same commit, commit by path, push.
Simulator times are never written as her phone's.

**Halts.** A run that executes 0 tests: say so in the note file at once and start nothing further unless
`claim-end.txt` moves to give the minutes for a fresh boot with its settle. The load above 6 at a run's start:
wait up to three minutes, then report and start nothing. A sheet or an alert in the system app: as §10.19's check
7. A prompt of any kind on the Mac's screen: nobody answers it; write it in the note file and stop. **An outcome
other than an expected one is the result, never a reason for a second run.** Never past the claim's end: shut
down at a whole step.

**Report** what was measured by the run's own lines; nothing here is tested as a pass or walked.

**The architect's rulings on the runner's notes at "read in" (2026-12-25, before the turn).** The runner read in
and stopped with five notes; each is answered here and binds the turn.
1. **The minutes.** Four runs of 4.7 minutes do not fit a claim of twenty with the floor of six minutes before a
   run's start. The floor stays: no run is cut by the claim's end. The claim is asked of the stage holder at 25
   minutes for three rounds; if it has no more than twenty, the turn runs two rounds (about 17 minutes); the
   untimed turn's own step times are laid against both before the turn. The runner writes `quiet-4.ask` when the
   settle ends, before the claim, and the orchestrator writes `claim-end.txt` and `quiet-4.go` together on the
   stage holder's GO, which is given only with the load low and the quiet standing.
2. **`claim-end.txt`** holds a stale time from an earlier turn. The orchestrator overwrites it when it takes the
   claim, the end's clock time on its first line; a file not rewritten after the boot is no claim.
3. **A run that executes 0 tests:** this brief governs. Nothing further starts unless `claim-end.txt` moves.
4. **A hang:** each run is started in the background with a `.done` file and polled in the foreground, the form
   §10.7 allows, so that its ruling 6 can be applied.
5. **The result lines:** XCTest's own "Executed 1 test…" line from `console.log`, beside `hosted-run`'s verdict.
6. **The stage holder's later word (2026-12-25, about 01:32) replaces stop 2's line to boot and the go file.** The
   other run's last run judges times by the clock, so no simulator boots beside it. One GO comes after its
   release, for 31 minutes: the boot, the quieting and the five-minute settle are inside this run's own claim,
   then the four runs. The orchestrator takes the claim and writes `claim-end.txt`; the runner boots only when
   that file is newer than a marker it has just touched. No go file is asked or waited for: the stage holder's GO
   is the go for all four runs, and the two lines `ask quiet-4` and `wait_go quiet-4` are left out. The load is
   the runner's to read: the first run starts only at three readings fifteen seconds apart, each under 3, waiting
   up to three minutes and then reporting and starting nothing; the later runs start under 6; every reading is
   written down. The six-minute floor is counted against the claim's end.
At the resume the runner is given the commit to read again, the system app and its close button's name if one is
needed, and the number of rounds.

### 10.21 Stage 2's fix round — a tap after a note's keyboard read by a test, the log reader's checks, the control's code off (a fresh session)

**You are the implementer of the fix round of stage 2 of the run VM-296.** One session. Work only in
`~/dev/variorum-vm-296` on the branch `vm-296-capture-box-lags`.

**What this round is built on.** §14.3: the cold review's findings, kept whole in
`notes/plans/fixes/vm-296-review-round-3.md`, and the table under "Dispositions (2026-12-25, …)". Yours are finding 1
(a test, piece A), findings 2, 3 and 5 (the log reader, piece B) and finding 10 (the control's code off the branch,
piece C). Findings 7 and 8 belong to the final comment pass and are not yours. Findings 4, 6 and 9 are done in the
record. **Nothing in this round touches how the box answers a touch, how long it waits, or any line of the shelf, the
box or the shell.** Where this record still calls the tap's wait the system's or the keyboard's own, ledger row 20
and §10.19's "The control's readings" stand in its place: no line of yours repeats that sentence.

**Read first, yourself, in this order:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2, §7 whole (its last
bullets are the stage holder's terms of 2026-12-25 03:37 and where the device's id is read from), §12, §14.3 and the
findings file whole; in §10.9, "What must stay exactly as it is" and "The edge"; in §10.10, "The build" (its table of
inputs: the row for the page's foot mended after a note's keyboard is the one piece A reads) and "The turn's
readings"; in §10.16, "The build" and "The stage turn, in order" (the form a turn's commands and a READY take);
§10.18's rulings; in §10.19, "The untimed turn's readings", "The timed turn, in order" (its step 4 is the reader's
commands) and "The control's readings" with the rulings under them; `notes/SessionResiliencyProtocol.md`;
`notes/SurfaceContracts.md`, "The app", the bullet "The phone's bottom bar"; `notes/MobileSoul.md` §1 to §5. Then the
code under `App/Variorum/`: `VariorumMobileUITests/MobileCaptureBoxRiseUITests.swift` whole, the shared case it
stands on, and the Open suite's way into a note; `VariorumMobileUITests/MobileOtherAppKeyboardUITests.swift`;
`VariorumMobile/Features/Perf/MobileTapProbe.swift`; **read and never changed:**
`VariorumMobile/Features/Shell/MobileShelfLayout.swift` (its part "Opening once, in the room that stands"),
`MobileShelfView.swift`'s body, `MobileShellView.swift`'s band (the lift, and the probe's reading written inside an
ease) and `MobileKeyboardFloor.swift`. Then `notes/plans/fixes/vm-296-keyboard-log.py` whole.

**Piece A — finding 1's test (test code only).** One test added to `MobileCaptureBoxRiseUITests`. In one launch: an
ordinary tap into the box and its way back, for comparison; then a note opened for writing through the app's own
doors, so that the note's keyboard stands; Back; and a tap into the box, which is the first keyboard after a note's.
It holds the heights the shelf gave the box on that last rise to the class's own rule, `faults(ofTheRise:)`,
unchanged. Beside the judged rule it says, from what the probe already records, **whether the shell's mend happened
on that rise** (the page's room changed again after the keyboard had taken it), and prints it in one line
(`VM296-TAP|ui|after-note|…`), so that a green run in which no mend happened can be told from a green run in which
one did. Its PREMISES, worded as PREMISE so that a failing one halts as one: the note's keyboard stood before Back;
the box had the caret and a keyboard rose after the tap. It judges nothing else.
- **What red means is not yours to decide.** Red is a result. You change no line of the app to make it green.
- **No new probe site and no line under `VariorumMobile/` for this piece.** If what the probe records cannot show
  whether the mend happened, stop and report before writing anything in the app.
- **Its expected outcome is NOT KNOWN,** and your closeout says so. The class's two existing tests are expected
  green on the fix, as they were three times.

**Piece B — the log reader (findings 2, 3 and 5; no build, no stage).** In `notes/plans/fixes/vm-296-keyboard-log.py`:
1. a tap whose "asks" or "starts" line comes more than once is spoiled, as the announcement's and the standing's
   already are;
2. in a timed turn, Contacts' taps after a sheet or an alert are spoiled, as item 6's check 7 was written before the
   run;
3. a `--load` name that matches no run stops the reader with a message;
4. one more outcome line: the box on the fix less the box on today's tree, from the touch to the keyboard starting
   to move and to its standing, with its number;
5. the comment on `LEAN` says that the clip was the fix's alone and gives the counts as they are (five of ours,
   three of Contacts').

Try each change on made-up lines, as the reader was tried before, and say how in your closeout. Commit and push.
Then, **only in a place the orchestrator passes you** (reading the kept log copies is heavy work on a machine where
others are being timed): run the reader again, niced, on the untimed turn's kept log and on the timed turn's, with
the commands of §10.19 as they stand. Lay what it prints beside the lines on file: for each of the five lines,
whether Contacts wrote it once a tap; the number of taps spoiled; the outcome lines word for word; the new line.
**If any outcome line differs in a word from the one on file, or any tap is spoiled, stop and report at once.** The
outcome's record, ledger row 20 and her page are the orchestrator's to correct, never yours. For finding 3's second
half, run the reader's `clip` once, as it stands, on the clips of both trees that are on disk under
`notes/plans/vm-296-screens/` (`tap.mp4` and `caret-old.mp4` on today's tree; `rise-after.mp4` and `caret-new.mp4`
on the fix), with the kept log copy. If it reads them, record the lean it gives for each tree. If it cannot read
them as they are, record that in one line and write no code for it.

**Piece C — the control's code off the branch (finding 10).** Yours without a further word **only if** piece B's
second run printed the four outcome lines word for word as they are on file ("NO DIFFERENCE THIS TURN CAN SEE:
within one picture", both trees, both moments) with no tap spoiled. Otherwise it is not done in this session. One
commit of its own, naming `e781300f1` as the commit that wrote them: `MobileOtherAppKeyboardUITests.swift` removed;
the bare field in `MobileTapProbe.swift` and its launch key removed; and whatever only they use (the optional
argument on `launchSettled`, if nothing else passes it). The reader, its readings and its lines files stay beside
this record. A comment that the removal makes false in a file you touch is corrected in place.

**The one build, after pieces A and C (or after A alone, if C is not done).** `build-for-testing` of the phone's UI
test scheme on the tree as it stands, which is the fix; then that scheme's quiet run file made again, with its
`grep` for absolute paths, as §10.16's "The build" did it; then the hashes of the app's code library and of the UI
test bundle. `Products-reverted` is not built into, not copied again and not used: this round's test runs on the
fix only. Then write, under "#### The stage turn, in order" in your closeout, the commands of the turn for a runner
who has read only this section, §7 and yours: the boot, `intelligencetasksd` off, accessibility armed, the
five-minute settle, `MobileCaptureBoxRiseUITests` alone (the class, so its three tests), down, the release. The
claim is 15 minutes with the boot and the settle. Give the run's minutes from the class's own times on file, say
what each test is expected to do, and name the halts (0 tests executed: one fresh boot and one retry if the claim
has the minutes, else stop; an outcome other than predicted is the result, never a second run).

**Builds, tests and the screen. You start none on your own.** No `xcodebuild test`, no `test-without-building`, no
simulator boot and no app launch at all in this session: the turn is a later runner's. The build's terms are §7's
bullet for the eighth lead's takeover: Debug only, `nice -n 10 xcodebuild build-for-testing … -jobs 4`, from
`App/Variorum/`, `-derivedDataPath DerivedData/vm-296-s` and no other folder, started only when the count command of
that bullet shows 1 or 0, and never before the orchestrator has passed you the stage holder's line that builds may
start again. No Release build. No debugger and nothing that makes macOS ask for a password. Never the installed
app's folder path spelled out in a command line: bracket a letter of it.

**The session's two stops.** (1) "Written": piece A's test and piece B's changes written, tried, committed and
pushed; nothing built and nothing run on the kept logs. Report, in at most 25 lines: what the test reads the mend
from; anything you would rather have ruled than choose; the turn's minutes as you reckon them. (2) When you are
resumed with the two places (the reader's runs, the build): piece B's runs and their lines; piece C if its
condition holds; the build, its result line quoted (`** TEST BUILD SUCCEEDED **`), the hashes and the `grep`; the
turn's commands; your closeout. Stop at "built". Report in at most 25 lines; the detail belongs in the closeout.
"Written", "built", "tested" and "walked" are four different words in your report, and nothing here is tested or
walked by you.

**The checkpoint rules, restated.** Open your closeout as "### 10.22 Stage 2's fix round — the implementer's
closeout", directly above "## 11. Ledger", with a LIVE STATUS table at your first commit, flipped in the same commit
as each piece; every unverified claim is marked PENDING. Commit per coherent piece and push after every commit (the
pre-push guard runs and is never bypassed). Commit messages say `Part of VM-79`. No commit trailer. Wait in the
foreground only: never end your turn waiting on a background build. Never `git add -A`; add by path. Never
`git checkout` over uncommitted work. If a file changes under you that you did not change, write nothing, report and
stop. At most one Sonnet subagent, read-only, for an external fact only; never for repo reading. The repo is public:
nothing you commit names a session, the device is `<simulator-udid>` in everything committed (§7 says where its id
is read from), and her words go in only as this file already quotes them.

**Comments in code** follow CLAUDE.md's rule: what is true now and why, one pointer at most
(`notes/plans/fixes/vm-296-capture-box-lags.md`); no dates, no quotes of her, no round or batch ids.

**The architect's rulings at the fix round's first stop, "written" (2026-12-25, before any build or run).** The
builder's report and its closeout's LIVE STATUS were read; the two commits are `fab6166f1` (the test) and
`edea82d47` (the reader). Each ruling binds stop 2 and the turn.

1. **What the test's line about the shell's mend decides.** The finding is a mechanism: the room changed again,
   eased, after the box may already have opened. So the print is read with the verdict.
   - *Red:* the finding is confirmed; stop (§14.3, finding 1).
   - *Green, the mend SEEN:* the box opened once though the room changed again. Ledger row 21 closes as held.
   - *Green, "NOT SEEN", the system having given the page the keyboard's whole room:* on the contract's road, as
     the app stands, no second change of the room arises, so the mechanism has nothing to act on there. Row 21
     closes as read on a simulator, one run, with that line beside it; the row in §10.10's table says so and keeps
     "a late change under an open box is the taller keyboard's row" as what would happen on a road nobody knows
     today. No ticket.
   - *Green, "came out short, and was left so":* the box is not at fault, and the bar would stand under the
     keyboard's glass, which is the shell's fault VM-281 cured. Stop and tell the orchestrator: it is a ticket for
     the shell at once and no line of this run.
   - *"NOT TOLD":* not known; a ticket at close.
2. **INCONCLUSIVE stays** for the shared case's own two checks (the box took the caret; a keyboard rose). They halt
   as no verdict, which is what a PREMISE is for, and the shared case is not edited. The test's own premise, the
   note's keyboard standing before Back, is worded PREMISE.
3. **The new line's numbers are the reader's:** the box on the fix reads 1.7 and 0.2 ms earlier than on today's
   tree. §14.3 said 1.8 and 0.3, from the rounded medians; it is corrected in this commit.
4. **Stop 2's reader output** goes into the evidence folder first. The committed readings files are replaced only
   if nothing but the new lines differs; any other difference is a stop and a report, as the brief says.
5. **The extra `check 5` line a field** (on how many taps each of the five lines came once): ACCEPTED.
6. **The turn stays 15 minutes,** as the stage holder placed it. By the builder's reckoning the run takes about
   ten, so a second boot after "0 tests executed" does not fit: on that halt the runner shuts down, releases and
   reports, and another place is asked for. The READY says so.
7. **The places for stop 2,** as the stage holder gave them: nothing heavy starts before its line that the still
   stretch is over, which the orchestrator passes on. Then the reader on the two kept log copies, niced, one after
   the other and never both at once; no build of this run while the reader runs; then piece C if its condition
   holds; then the one build, started only when the count command shows 1 or 0.

**Ruled at the second stop's halt (2026-12-25, 04:06).** The mended reader, run on the untimed turn's kept log, spoils
16 taps of 16. The line read as "starts to move" comes twice on every rise, in Contacts, in Settings and in our
three fields alike, and Contacts' "asks" comes twice on its four taps. Each tap's times are as on file.

8. **§10.19's "each once a tap" is false for those two lines,** and the check written before the run cannot be
   applied by its letter: by it no tap of either turn would count. **Ledger row 20 is not done as to the moment
   "starting to move"** until the second lines are read and a rule is ruled. The moments that come once a tap, the
   announcement and the standing, are untouched: by the standing the box is within 3 ms of Contacts on both trees.
   Her page says so the same hour.
9. **The builder reads and records, and rules nothing:** both "starts" and both "asks" of every tap, by field, on
   both kept logs, with how far apart they lie in each field; and the mended reader's own print on the timed log,
   as the reader stands. No rule of the reader changes in this session. Which start is the move, and whether a
   doubled line that is every tap's shape spoils a tap, is ruled after those numbers are in this record, and is
   said there as a rule made after the run.
10. **The build goes ahead without piece C,** which waits for that ruling.

**The test for a plain answer, fixed at 04:07 on 2026-12-25, before the orchestrator or any report had shown a second
line's time** (sent then to the wave's coordinator, who accepted it as written the same minute and added that the
builder give both lines' numbers in one table, with no word on which passes). One of the two lines is taken as "the
keyboard starts to move" only if BOTH hold for it and not for the other: (A) on the timed log's later taps its gap
to the keyboard standing has medians in the box and in Contacts within 4 ms of each other on both trees, while the
other line's differ by more than 8 ms; (B) on the trial run's clip it stands at the same distance from the keyboard
having half its way behind it in our fields and in Contacts, within 4 ms. If both lines pass, or neither, or only
one of A and B holds, it is not plain: the two readings side by side, her page says so, and a timed window with
pictures is asked for, or her phone's video decides.

**Read against it at the builder's close (2026-12-25, 04:12); the table is §10.22's, as reported.**

11. **The two lines are one moment written twice.** On every tap of both logs, in every field and app, the two
    "starts" lines lie 0.00 to 0.03 ms apart. Each gives the same numbers: to the standing, the box less Contacts
    +11.71 ms on the fix and +7.93 on today's tree; to the keyboard's half-way on the clip, ours less Contacts'
    +10.49. Contacts' two "asks" lie 3.7 ms apart (3.1 to 38.1); our fields write one.
12. **By the test as written it is NOT PLAIN:** neither line passes (A) or (B), and the test cannot choose between
    two lines that are one moment. **What the comparison's standing then is, is NOT RULED by this seat** (it stood
    at its context's line). The facts for the ruling: "touch to starting to move" has the numbers on file by either
    line (174.6 against 180.9 ms on today's tree, 172.8 against 181.2 on the fix); the standing's numbers were never
    in question (565 against 563); what the logs do not explain is the keyboard's own rise reading 8 to 12 ms longer
    for the box than for Contacts, which is the 11 ms of §10.18's ruling 14 and is told to her as carried to the
    glass; the mended reader, by the letter of the check written before the run, spoils 16 taps of 16 and 112 of
    112, because a doubled line is every tap's shape. The next lead rules it, on three conditions agreed with the
    wave's coordinator: only on what is plain; said to her as a rule made after the run, with both readings'
    numbers shown; and if the logs cannot settle it, that is said and a timed window with pictures is asked for.
    Until one of those is on her page the comparison is not done and no ready line goes out. Piece C waits for it.
13. **The fix round's builder closed at "built"** (`449274d53` the readings, `f11cd54a1` the build and the turn's
    commands). Built; nothing tested, nothing walked. The READY for the short turn went to the stage holder at 04:12.

**The ninth lead's ruling on what the comparison with Contacts stands as (2026-12-25, 04:20). It is made after the run
and after the numbers were seen, and is said as that wherever it is told.** Read for it: rulings 8 to 13 above,
§10.22's "Piece B, the kept logs read again" with its one table, §10.19's "The control's readings" and the rulings
under them, §10.18's ruling 14 as §14.3 corrected it. Nothing was run for it.

14. **No line is chosen, and none can be.** The two "starts" lines are one moment written twice (128 taps of 128,
    0.00 to 0.03 ms apart), so the question the test of 04:07 was written for has no object. By its letter the test
    reads NOT PLAIN, and its consequence is taken as it was written before the numbers: both readings shown, and
    pictures decide. Neither rule written before the numbers is changed after them: not that test, and not the
    check that a doubled line spoils its tap.
15. **From the touch to the keyboard STANDING: it stands** (ruling 8). The touch and the standing are each written
    once a tap. The box 565.4 ms and Contacts' search field 563.7 on today's tree, 565.1 and 562.3 on the fix:
    level within 3 ms, on twelve later taps a field a tree.
16. **From the touch to the keyboard STARTING TO MOVE: no outcome.** The reader's line for that moment, "NO
    DIFFERENCE THIS TURN CAN SEE: within one picture", is withdrawn as an outcome of the rule written before the
    run: by that rule's letter no tap counts (§10.22), and the letter is not rewritten to bring the taps back. What
    is said in its place is a reading made after the run, with every number: by the system's one mark for the start
    the box reads 174.6 ms against Contacts' 180.9 on today's tree and 172.8 against 181.2 on the fix, 6.3 and 8.3
    ms earlier; from that mark to the standing the box then takes 7.9 and 11.7 ms longer than Contacts; and on the
    untimed turn's one clip, the fix's, the keyboard has half its way behind it 10.5 ms later after the mark in our
    fields than in Contacts (five rises against three, the recorder on).
17. **What the method cannot read.** The test's two arms were, in effect, a check that the mark sits at the same
    distance from the keyboard's later way in both apps. It does not: 8 to 12 ms lie between them. Whether the
    box's keyboard starts earlier and rises more slowly at first, or the system writes its mark earlier for us than
    for Contacts, the logs do not say, and a clip at sixty pictures a second, one picture every 17 ms, does not
    tell 8 ms on one tap. So when the keyboard first moves on the glass is not read by this method more finely
    than about a hundredth of a second. Every reading the logs allow for the start, from 8 ms earlier than
    Contacts to 5 ms later, is smaller than one picture, which is the smallest thing item 5 set out to tell; that
    is said as a bound read after the run, never as the reader's outcome.
18. **No further timed window on the simulator is asked for by this seat.** The stretch left open is smaller than
    one picture whichever way it falls, so a second window could not change a word of what is told to her; a timed
    window stops every other effort's builds while it runs; and what speaks to her report is her phone on video,
    which the sitting's request already has for the same taps, the field in the picture and the first change on
    the glass. This is a call made for her and is said to her as one; it is hers, or the wave's coordinator's, to
    reverse, and until piece C's commit the control's code is on the branch for it.
19. **What it leaves.** Ledger row 20: done on the simulator as to the standing; as to the start, told as not read
    by this method. With rulings 15 to 18 on her page in plain words the comparison is told, and it no longer
    holds the ladder's close or a ready line (the coordinator's third condition, ruling 12). It does not say her
    report is wrong, and nobody says the wait is the system's. **Piece C** (ledger row 24) comes off the branch
    after the short turn and never before it, since the turn's READY names the built products: in a commit of its
    own that names `e781300f1`, by the implementer of the final comment pass, unless a timed window has been asked
    for by then. **The reader stays as it is,** beside the record: as kept it spoils every tap of both logs, and
    whoever brings the control back rules first how a start written twice is counted. The committed readings
    files stay as written, with `vm-296-control-second-lines.txt` beside them. The sitting's request is unchanged.

**The ninth lead's reading of the short turn (2026-12-25, 05:35).** Checked by the orchestrator itself against the
run's printed lines (the result line, `hosted-run`'s verdict, the three test cases, the mend's line and the heights
in the run's `console.log`), and the device and the stage after the release. The runner's record is §10.22, "The
short turn's readings".

20. **Finding 1's test is GREEN, and its line is "NOT SEEN: the system gave the page the keyboard's whole room":**
    the third case of ruling 1. On the road the contract names, the first keyboard after a note's, the page was
    given 484 three times, as on the ordinary rise of the same launch; the keyboard's top was 546 on both; the box
    settled at 248 on both. The heights the shelf gave the box: 84, 84, 84, 84, 248 after the note, and 84, 84, 248,
    248, 248 on the ordinary rise: never above the height it settles at and never below the one before. No second
    change of the room arose, so the mechanism of §14.3's finding 1 had nothing to act on. **Ledger row 21 closes
    as read: one run, on the fix, on a simulator, a Debug build.** The finding is not confirmed and nothing is
    fixed for it. What the run does not show: that a late change of the room under an open box cannot arise on
    another road or another system; that stays the taller keyboard's row in §10.10's table of inputs. No ticket.
21. **The test stays in the class,** as the class's rule read on the road the contract names. It was not run on
    today's tree and is no pin of a fix; nothing here calls it red-on-old.
22. **What ran beside it, said with the reading.** The load was 12.27 when the settle ended and 9.97 right before
    the run, so the runner waited; another run's core tests ran during the settle. The turn is untimed and the test
    judges heights, not times. It is green, so the stage holder's offer of the same test once more with nothing
    beside it is not taken.
23. **TESTED, once, on the fix:** the rise class's three tests, "Executed 3 tests, with 0 failures (0 unexpected)
    in 195.261 (195.285) seconds", `hosted-run` GREEN with 3 executed; the claim from 05:22:31, released 05:32:23,
    none repeated. The pin (`testTheBoxOnlyGrowsTowardTheHeightItSettlesAt`) is green on the fix a fourth time.
    Nothing here is walked.

### 10.22 Stage 2's fix round — the implementer's closeout

*(The implementer's: LIVE STATUS first.)*

**Not done:** nothing of this round has been tested or walked. The control's code is still on the branch (§10.21, ruling 10). The mended reader's print on the timed log is an unsettled one, and what stands in its place is not ruled here (ruling 9).

#### LIVE STATUS (the fix round, implementer; opened 2026-12-25)

| Piece | State |
|---|---|
| A · The third test, `testTheBoxOpensOnceAfterANotesKeyboard` (finding 1; test code only) | BUILT (written in `fab6166f1`), not tested. **Its expected outcome is NOT KNOWN** |
| B · The log reader's checks and its new line (findings 2, 3 and 5) | WRITTEN and tried on made-up lines (`edea82d47`). Not changed since |
| B · The reader run again on both kept logs, and its `clip` on both trees' clips | RUN 2026-12-25, 04:05 to 04:08: it spoils every tap of both turns, 16 of 16 and 112 of 112. Both lines of every tap read and recorded; nothing ruled. `clip` read all four recordings (`449274d53`) |
| C · The control's code off the branch (finding 10) | NOT DONE in this session (§10.21, ruling 10): it waits for the ruling on the doubled lines |
| The one build, the run file's `grep`, the hashes | BUILT 2026-12-25, 04:09:39 to 04:09:51, on `449274d53`: `** TEST BUILD SUCCEEDED **`. Under "The build" |
| The stage turn's commands | WRITTEN, under "The stage turn, in order". The turn itself is a later runner's |

No revert is in flight, and none is made in this round.

#### Piece A, the test

In one launch: an ordinary tap into the box and its way back; the Bookcase's own New Note door, the note's keyboard up with the editor's bar on it; Back,
with that keyboard standing; a tap into the box. That last rise is held to the class's own rule, `faults(ofTheRise:)`, which has not changed by a letter. A red one begins
"THE RISE AFTER A NOTE'S KEYBOARD". No other test, no line of the shared case and no line of the app is changed.

**What it reads the shell's mend from.** The probe has no word for the mend, and needs none: it records two heights, one from before the mend and one from after it.

- *Before it:* `shellPages`, the height the system gave the shell's pages once the keyboard had its room. The shell takes its lift out inside that closure (`MobileShellView`'s band), so the lift is not in the number. On file: 484 on every ordinary rise.
- *After it:* `shelfSplit`, the height the shelf gave the box in the room it was left with. On file: 248 settled.
- So pages given more than on the ordinary rise of the same launch, over a keyboard with the same top, came out short by the difference. If the box then settles at the ordinary height, the shell mended it: only a second change of
  the room gives that. If it settles higher, nothing mended it. On this device the two are told apart whatever the number of books: a room 52 points longer settles the box 12 to 52 points higher (by the split's arithmetic; 300 for 248 with the two books on file).

It prints one line, `VM296-TAP|ui|after-note|the shell's mend|…`, that begins with one of these, and then the heights it was read from, those of the ordinary rise beside them:

| The line says | It means |
|---|---|
| SEEN: the page came out N short, and its room was changed again | The shell mended the foot on this rise |
| NOT SEEN: the system gave the page the keyboard's whole room | There was nothing to mend |
| NOT SEEN: the page came out N short, and was left so | A shortfall nobody mended: the bar stands under the keyboard's glass |
| NOT TOLD: … | The two keyboards do not stand alike, or a height is missing |

If the pages' own list has two heights under 778 (the page with no keyboard), the system itself changed the room twice. The line prints the list, and it is said first in the report.

**Its premises.** "PREMISE: the note's keyboard stood before Back, the editor's bar on it" and "PREMISE: Back took the note's keyboard down" are the test's own. That the box took the caret and that a keyboard rose are the shared case's checks (`tapAndRead`); they stop the test
there under their own word, INCONCLUSIVE, and I left that word alone, since every suite of this run stands on it. Either word is a halt and neither is a red of the rule.

**Why New Note and not Open.** Both are the app's own doors. New Note is the shorter road, and it is the one on which the shortfall was reproduced (from the Library: `notes/plans/fixes/vm-260-phone-look.md`, "THE REPRODUCTION"). It leaves one empty note in the simulator's library.

**What is on file about that shortfall, and it bears on what green will mean.** The page came out 52 short after a note's keyboard on iOS 26.2, and two things are recorded of it that §14.3's finding 1 does not have:
- UIKit's own keyboard guide carried the same stale 52, so the shell saw no shortfall and **mended nothing**: the bar stood under the glass (the same section, and `notes/TEXTKIT2_NOTES.md`, the entry on an `inputAccessoryView`).
- **It was cured where it begins, in the note's editor,** which lets go of its bar as it gives up the keyboard (VM-281, `MobileEditorTextView.resignFirstResponder`; red before and green after, by `MobileKeyboardRevealUITests` on the Library's search). The road on which the shell's mend has been seen to act is
  another one: the Library's search taking its keyboard back while a pushed page pops.

So by the record the likeliest line on this road is "NOT SEEN: the system gave the page the keyboard's whole room". That is reading, on an older system, and the outcome stays NOT KNOWN. **For a ruling before the turn:** §14.3 says that green with no mend seen leaves the
finding not known. Whether green with *that* line closes it for the road the contract names (no second change came, so none could be met by an open box), or not, is the architect's.

**The turn's minutes, reckoned** (nothing timed in it): boot and settle 5.6; the class about 3.5 (on file 79 and 58 seconds for its two tests, and about a minute for the third, by its own waits); the test tool's start about 0.5; down 0.3. **About 10 of 15.** The five left
do not hold a second boot with its settle and a run (9.6), so in 15 minutes a run that executes 0 tests ends the turn; 20 would hold the retry.

#### Piece B, the reader

What changed in `notes/plans/fixes/vm-296-keyboard-log.py`, by the brief's five numbers:

1. **A doubled "asks" or "starts" spoils its tap,** as the other two do. The lines are counted over the whole tap, so a start that came before the announcement counts too, and the reason says so ("started to move 2 times, 1 before the keyboard was announced"); it was passed over in silence before. One new line a
   field, `check 5|each line once a tap|…`, says for each of the five lines on how many of the field's taps it came once.
2. **In a timed turn, an app's taps after a sheet or an alert in it are spoiled.** The test counts sheets when it opens the app, so a sheet spoils all of that run's taps on Contacts; one that came later is still not seen, and cannot be from what the test prints. An untimed turn spoils none: there a sheet means Settings in its place (item 6's check 7).
3. **A `--load` name that is no run's stops the reader** before it reads the log, with the runs' names.
4. **The new outcome line:** `outcome|the box on the fix less the box on today's tree|…`, both moments, each with the two medians and the taps left. A number and no verdict: item 5's rule is for the box beside another app, and none was ruled for this.
5. **The comment on `LEAN`** says that the recording is of the fix alone, that the number is added on both trees, and the counts: five of ours, three of Contacts', three of Settings'.

**How it was tried.** The reader's own `events` was replaced by one that returns made-up lines (a script in the session's scratch folder, not kept); every other line of it ran as it is. A made-up turn of four runs and 112 taps, read by the reader before the change and after it:

| The made-up turn | The reader before | The reader now |
|---|---|---|
| Clean | 0 spoiled | 0 spoiled; its output is the same to the letter but for the four lines of `check 5` and the new outcome line |
| One tap on the box asks twice | 0 spoiled | That tap: "asked for 2 times"; 11 of the box's 12 left |
| One starts twice, the second after the announcement; or the first before it | 0 spoiled, both | That tap: "started to move 2 times"; "…, 1 before the keyboard was announced" |
| One of Contacts' starts twice | 0 spoiled | That tap |
| An alert as Contacts opens, in one run | 0 spoiled, the alert printed | All ten of Contacts' taps in that run; that tree "NOT SETTLED: 12 and 6 taps left, of at least 9" |
| Two sheets midway through one run | 0 spoiled, the sheets printed | Contacts' taps after them only |
| The same alert, untimed | | 0 spoiled, the alert printed |
| A load file under a name no run has | Printed and passed over | "no run has that name; the runs are …", and nothing read |

**And once on the turn's own committed lines** (`vm-296-control-lines.txt` and the tap lines of `vm-296-control-readings.txt`, 120 KB; no log copy was opened): all sixteen outcome lines come out word for word as on file. That shows that the change moves no outcome. It shows nothing of doubled lines, since that file holds only the first of each; the kept log does.
The new line reads **-1.7 ms and -0.2 ms** there. §14.3 (finding 2) says 1.8 and 0.3: those are the rounded medians taken from each other, and these the medians themselves.

#### Piece B, the kept logs read again (2026-12-25)

*(Read and recorded; nothing is ruled here, by §10.21's ruling 9. Every line is in `notes/plans/fixes/vm-296-control-second-lines.txt`; the scripts that read them are local, in the evidence folder's `reader-again/`.)*

**The mended reader spoils every tap of both turns,** each for one reason or for two: "started to move 2 times" on all of them, and "asked for 2 times" on Contacts' as well. No start came before its announcement.

| | The untimed turn | The timed turn |
|---|---|---|
| Taps spoiled | 16 of 16 | 112 of 112 |
| Each tap's times beside those on file | The same | The same |
| The file of the log's lines it used, beside the committed one | The same to the byte | The same to the byte (896 lines) |
| Checks 1, 7 and 8 | As on file | As on file ("0 beyond 2 and 3 ms", "0 not laid", "it holds") |
| Check 9, the tables, the outcome | No tap left for them | No tap left. The four outcome lines: "NOT SETTLED: 0 and 0 taps left, of at least 9" |
| The new line | Not printed in an untimed turn | "not told: no counted tap of it on one of them" |

So the committed readings files are **not** replaced (§10.21, ruling 4): more than the new lines differs.

**For each of the five lines, whether it came once a tap** (`check 5`, both turns together):

| Line | Contacts, 44 taps | Settings, 4 | Our three fields, 80 |
|---|---|---|---|
| The touch | once | once | once |
| Asks | **twice, all 44** | once | once |
| Announced | once | once | once |
| Starts | **twice, all 44** | **twice, all 4** | **twice, all 80** |
| Stands | once | once | once |

No tap has three of any.

**How far apart the two lie,** ms, median and range, every tap:

| | The box | The bare field | The search | Contacts | Settings |
|---|---|---|---|---|---|
| The two starts, the timed turn | 0.00 (0.00 to 0.03) | 0.01 (0.00 to 0.03) | 0.00 (0.00 to 0.03) | 0.00 (0.00 to 0.01) | |
| The two starts, the untimed turn | 0.00 (0.00 to 0.00) | 0.01 (0.00 to 0.03) | 0.01 (0.00 to 0.02) | 0.00 (0.00 to 0.00) | 0.00 (0.00 to 0.01) |
| The two asks, the timed turn | one line | one line | one line | 3.72 (3.12 to 38.08) | |
| The two asks, the untimed turn | one line | one line | one line | 4.07 (3.71 to 37.18) | one line |

- *Contacts' two asks on later taps alone:* 3.73 (3.32 to 4.22) in the timed turn, 3.71 and 3.81 in the untimed one. The long ones are its launches: 38.08, 18.50, 16.00 and 18.23; 37.18.
- *The two trees* do not differ in either: the starts within 0.03 on both, Contacts' asks on later taps 3.74 on the fix and 3.73 on today's.
- *In the log itself:* on all 128 taps the two starts carry two different ids, and Contacts' two asks carry one. Two taps are printed whole in the file, one on the box and one on Contacts: in both, each start's id has an "animating" line of its own before it; in Contacts' the first ask ends 1.0 ms after it begins and the second runs on past the announcement.

**One table asked for by the architect, numbers only.** It was asked for at 04:08, after the distances above had been read by me and before these had been worked out.

(A) The timed log's later taps: from the line to the keyboard standing, median, ms (12 taps a cell)

| Line | Tree | The box | Contacts | The box less Contacts |
|---|---|---|---|---|
| First "starts" | The fix | 393.18 | 381.47 | +11.71 |
| First "starts" | Today's | 390.90 | 382.97 | +7.93 |
| Second "starts" | The fix | 393.18 | 381.47 | +11.71 |
| Second "starts" | Today's | 390.89 | 382.96 | +7.93 |

(B) The untimed turn's clip, its later taps and returns: from the line to the keyboard having half its way behind it, median, ms

| Line | Our fields (5) | Contacts (3) | Ours less Contacts |
|---|---|---|---|
| First "starts" | 65.58 | 55.09 | +10.49 |
| Second "starts" | 65.58 | 55.08 | +10.49 |

**`clip` on both trees** (finding 3's second half). It reads all four recordings as they are, each tied on by every start in it. Half its way after the log's (first) start, ms:

| Recording | Tree | The launch's first rise | Its later rises |
|---|---|---|---|
| `tap.mp4` | today's | 53 | 61 |
| `caret-old.mp4` | today's | 52 | 64, 61, 61, 62 |
| `rise-after.mp4` | the fix | 55 | 65 |
| `caret-new.mp4` | the fix | 50 | 56, 56, 56, 57 |

- *Today's tree:* 61, the median of its five later rises (61 to 64). *The fix:* 56, of its five (56 to 65); 66 on file from the untimed turn's clip.
- The two recordings of the fix stand 9 ms from each other, and today's tree lies between them. A tie that is off moves every rise of a recording alike (the reader's header), so these do not tell the trees apart.
- None of the four has Contacts in it, so none gives today's tree a lean *beside another app*. That stays read on the fix alone. The reader's comment beside `LEAN` is left as it is, since the reader is not touched in this session.

#### The build (stop 2: built, not tested, not walked)

One build, of the phone's UI test scheme, on the tree as it stands at `449274d53`, which is the fix with the control's code still in it (§10.21, ruling 10). One other build was on the machine at the start, 44 GB free. No revert was made.

| Scheme | From, to | Its own result line | Log (local) |
|---|---|---|---|
| `TK2SpikeUITests`, Debug | 04:09:39 to 04:09:51 | `** TEST BUILD SUCCEEDED **`, exit 0; no warning in the class's file | `DerivedData/vm-296-s/round-TK2SpikeUITests-fix.log` |

| First 16 of the SHA-256 | `Build/Products` | Beside what is on file |
|---|---|---|
| `VariorumMobile.debug.dylib` (**the app's code**) | `58764783b3277c27` | The fix's library of the control's turns, to the byte: no line of the app has changed since |
| `VariorumMobileUITests` | `ee80fe2aacca6377` | New (it was `537d7fbe1e05c90b`): it has the third test |

- **The tests, from the built bundle:** `MobileCaptureBoxRiseUITests` has three, `testHerWordsAndTheCaretStandThroughARise`, `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` and `testTheBoxOpensOnceAfterANotesKeyboard`.
- **The quiet run file** was made again from the new one: "Build/Products" 0 times, "/Users/" 0 times, `__TESTROOT__` 15 times, `keepNever` once.
- **`Products-reverted`** was not built into, not copied and not used. It still has the control's products, and its UI test bundle is **not** this one: this round's test is not in it.
- **The hosted scheme was not built,** so the hosted test bundle in the folder is older than the app beside it: no hosted test may be run from it.

#### The stage turn, in order

For a runner who has read §10.21, §7 and this section. From `App/Variorum/` in this worktree. The claim is `vm-296-capture`, **15 minutes with the boot and the settle**, held already when you are resumed: you never claim. Nothing is timed, so no quiet window. Everything is
built; you build nothing, and no line of code changes in the turn. It runs on the fix alone.

**A, before the claim (reading only).** The tree clean and at the tip you were given; then:

```sh
UDID=$(cat DerivedData/vm-296-s-evidence/simulator-udid.txt)
D=Debug-iphonesimulator/VariorumMobile.app/VariorumMobile.debug.dylib
U=Debug-iphonesimulator/VariorumMobileUITests-Runner.app/PlugIns/VariorumMobileUITests.xctest/VariorumMobileUITests
shasum -a 256 DerivedData/vm-296-s/Build/Products/{$D,$U} | cut -c1-16      # 58764783b3277c27, then ee80fe2aacca6377
xcrun simctl list devices | grep "$UDID"                 # (Shutdown)
ls DerivedData/vm-296-s-evidence | grep '^r-'             # nothing: hosted-run refuses a used folder
```

**B, under the claim.** Each step's shell begins with this block.

```sh
UDID=$(cat DerivedData/vm-296-s-evidence/simulator-udid.txt);  DEST="platform=iOS Simulator,id=$UDID"
XQ=DerivedData/vm-296-s/Build/Products/TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64-quiet.xctestrun
E=DerivedData/vm-296-s-evidence

# 1 — boot, quiet the crash-looping daemon, arm accessibility, settle five minutes (5.6 min)
xcrun simctl boot "$UDID" && xcrun simctl bootstatus "$UDID" -b
xcrun simctl spawn "$UDID" launchctl disable system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" launchctl bootout system/com.apple.intelligencetasksd     # an error here means it was not running
xcrun simctl spawn "$UDID" defaults write com.apple.Accessibility ApplicationAccessibilityEnabled -bool true
sleep 150                  # twice, each in a call of its own if the shell cuts long ones short
sleep 150; uptime

# 2 — the class, three tests, on the fix (about 3.5 min). Start it only with five minutes or more of the claim left
../../Tools/hosted-run --targeted --evidence $E/r-new-rise --expect-at-least 3 \
  -- xcodebuild test-without-building -xctestrun "$XQ" -destination "$DEST" -only-testing:VariorumMobileUITests/MobileCaptureBoxRiseUITests

# 3 — down (0.3 min), then the release, and its time noted
xcrun simctl shutdown "$UDID"
(cd ~/dev/variorum && Tools/stage release --who vm-296-capture); date
```

**The minutes:** 5.6 + 3.5 + 0.3 = **9.4, about 10 with the gaps, of 15.** On file the first two tests take 57.5 and 78.9 seconds; the third is about a minute by its own waits and has never run.

**What each test should say**

| Test | Expected |
|---|---|
| `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` | GREEN, as three times before |
| `testHerWordsAndTheCaretStandThroughARise` | GREEN, as in its last turn |
| **`testTheBoxOpensOnceAfterANotesKeyboard`** | **NOT KNOWN.** Whichever way it goes is the reading. Its "ordinary" heights should be those on file for a launch's first tap: 84 until the box opens, then 248 |

So `hosted-run` says GREEN (0) with 3 executed, or RED (1) with 2 passed and 1 failed.

**What the third test's print decides** is ruled in §10.21, ruling 1: its verdict and its line `…|after-note|the shell's mend|…` are read together, by the orchestrator. The runner gives both word for word and concludes nothing. If the pages' own list in that line has two heights under 778, that is said first.

**Halts.** The outcome is never a reason for a second run.
- **0 tests executed:** no second boot fits in the 15 minutes (it would take 9.4 more). Shut down, release, report; another place is asked for (§10.21, ruling 6).
- **"PREMISE" or "INCONCLUSIVE" in a failure:** that test gave no verdict. As read; it is not run again. For the third test: the note's keyboard not standing before Back, a keyboard left standing after it, or a box tap that raised none.
- **"THE RISE AFTER A NOTE'S KEYBOARD":** red by the rule. Stop after the release and report it first.
- **One of the other two red:** first in the report, with its words. No line changes.
- **A prompt on the Mac:** nobody answers it; the turn ends and the orchestrator is told.
- **Fewer than five minutes left at step 2,** or a load in double figures there: do not start it; shut down, release, report.

**C, after the release (no stage needed).**

```sh
E=DerivedData/vm-296-s-evidence;  L=$E/r-new-rise/console.log
grep -hE 'Executed [0-9]+ test' $L | tail -1;  grep -h '^VERDICT' $E/r-new-rise/result.txt
grep -hE '^Test Case .*(passed|failed) \(' $L | sort -u
grep -hE "THE RISE|THE WAY BACK|INCONCLUSIVE|PREMISE|is not equal to" $L
grep -h "the shell's mend" $L
grep -h '|heights|' $L
grep -h 'VM296-TAP|' $L > ../../notes/plans/fixes/vm-296-after-a-note-readings.txt
```

*(Tried on the last turn's folder: each command finds its lines, but for the one that only the new test prints.)* **What to write,** under a heading of its own at the end of this section: the claim's times and the run's; the two result lines; test by test; the mend's line whole; the heights of "ordinary" and "after-note" beside each other; and, if the third test is red,
its timeline line for "after-note", which has every pass with its time.

**Found outside this round's pieces**
- *Green with "came out N short, and was left so"* would mean the bar stands under the keyboard's glass, the shell's old fault back again (§10.21, ruling 1).

#### The short turn's readings (2026-12-25)

*(The runner's, §10.23: run and recorded. Nothing here says what the outcome means.)*

| What | When, or what it said |
|---|---|
| The claim `vm-296-capture`, taken by the orchestrator | 05:22:31, to end 05:37:31 |
| The device booted, `intelligencetasksd` disabled (it was not running), accessibility armed | 05:22:46 to 05:23:03 |
| The settle, five minutes | To 05:28:05. The load was then 12.27, so the start waited |
| The load read right before step 2 | 05:28:55: **9.97**, 19.78, 13.80 (one, five and fifteen minutes) |
| The run, on the tree at `d676b37ce`, clean, the fix only | 05:28:55 to 05:32:22; the load at its end 9.39, 14.92, 12.99 |
| The device shut down, the claim released | 05:32:23, 5 minutes 8 seconds before the claim's end |

- **The run's own result line:** `Executed 3 tests, with 0 failures (0 unexpected) in 195.261 (195.285) seconds`
- **`hosted-run`'s verdict line:** `VERDICT: GREEN (0) - 3 test(s) executed over 1 run(s)`

| Test | Outcome | Seconds |
|---|---|---|
| `testHerWordsAndTheCaretStandThroughARise` | passed | 58.473 |
| `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` | passed | 78.471 |
| `testTheBoxOpensOnceAfterANotesKeyboard` | passed | 58.317 |

No failure, no PREMISE and no INCONCLUSIVE in the log, and no restart of the app. One run; no second.

**The mend's line, whole.** The pages' own list in it has one height under 778, 484, given three times:

```
VM296-TAP|ui|after-note|the shell's mend|NOT SEEN: the system gave the page the keyboard's whole room|the pages were given 484, 484, 484; on the ordinary rise 484, 484, 484|the keyboard's top 546; 546|the box settles at 248; 248
```

**The heights the shelf gave the box,** in order, in the one launch:

| Rise | Heights | Settles at |
|---|---|---|
| "ordinary", before any note's keyboard | 84, 84, 248, 248, 248 | 248 |
| "after-note", the first keyboard after a note's | 84, 84, 84, 84, 248 | 248 |

- *Beside the run:* another run's core tests (`swift-test`) were still on the machine at the start. Two crash reports of the system's own `AppIntentsLiveEntityService` were written during it (05:29:03 and 05:29:13); the same service is in the end notes of earlier turns' runs. None of the app's.
- Every line the three tests printed is in `notes/plans/fixes/vm-296-after-a-note-readings.txt`. The log and the result bundle are local, in the evidence folder's `r-new-rise/`.

### 10.23 Stage 2's fix round — the short turn's runner (a fresh session; it runs and records; it builds nothing and changes no line of code)

**You are the runner of the short stage turn of the run VM-296.** One session. Work only in
`~/dev/variorum-vm-296` on the branch `vm-296-capture-box-lags`. You run one test class of three tests on a
simulator, on the fix only, and record what it printed. You build nothing, you change no line of code or of a test,
and you judge nothing: what the outcome means is the orchestrator's (§10.21's closing rulings, ruling 1).

**Read first, yourself, in this order:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2; §7 from the bullet
for the fifth lead's takeover to its end (the stage holder's terms, where the device's id is read from, the
environment traps); §10.21 with its closing rulings; §10.22 whole, of which "The stage turn, in order" is your
turn, command by command; `notes/SessionResiliencyProtocol.md`. Then
`App/Variorum/VariorumMobileUITests/MobileCaptureBoxRiseUITests.swift` whole, so that you know each line the three
tests print.

**The session's two stops.**
1. **"Read in, ready for the claim line."** Do part A of the turn (reading only: the tree clean and at the tip you
   were given, the two hashes, the device shut down, no `r-` folder in the evidence folder). Boot nothing and run
   nothing. Report in at most 10 lines: the tip, the two hashes beside those §10.22 names, the device's state,
   anything in "The stage turn, in order" you could not carry out as written. Then end your turn.
2. **The turn.** You are resumed with one message that holds the claim's end time. The claim `vm-296-capture` is
   then already held, by the orchestrator: you never claim and never renew. Do part B as written, then part C. If
   at any point fewer minutes are left than the step needs, do not start it: shut the device down, release,
   report.

**What you write** (part C's "What to write"): `notes/plans/fixes/vm-296-after-a-note-readings.txt` as part C makes
it, and one section at the end of §10.22, directly above this brief's heading, "#### The short turn's readings
(2026-12-25)": the claim's times and the run's; the run's own result line and `hosted-run`'s verdict line, each
word for word; test by test, passed or failed, with a failure's words whole; the line
`…|after-note|the shell's mend|…` whole; the heights of "ordinary" and "after-note" beside each other; if the
pages' own list in that line has two heights under 778, that first; if the third test is red, its timeline line
for "after-note". No sentence on what any of it means. One commit by path (`Part of VM-79`), pushed.

**Halts** are §10.22's, and they bind: an outcome is never a reason for a second run; "0 tests executed" ends the
turn (no second boot fits); a prompt on the Mac is answered by nobody. Whatever happens, the device is shut down
and the claim released before you report, and the release's time is in the report.

**Builds, tests and the screen.** The one `test-without-building` of part B is the only thing you run on a
simulator, and only under the claim. No build of any kind, no `xcodebuild test`, no second simulator, no Debug
launch, no debugger, nothing that makes macOS ask for a password. Never the installed app's folder path spelled out
in a command line: bracket a letter of it.

**The checkpoint rules, restated.** Record before you report. Commit by path and push after the commit (the
pre-push guard runs and is never bypassed); never `git add -A`; no commit trailer; never `git checkout` over
uncommitted work. Wait in the foreground only: never end your turn waiting on a background run. If a file changes
under you that you did not change, write nothing, report and stop. No subagent. The repo is public: nothing you
commit names a session, and the device is `<simulator-udid>` in everything committed.

**Report back (stop 2), in at most 20 lines:** the claim's end as you were given it and the release's time; the
run's own result line and `hosted-run`'s verdict, word for word; each test passed or failed; the mend's line
whole; the two series of heights; your commit. "Run" and "recorded" are the words for what you did: nothing here
is built or walked by you, and "tested" is the orchestrator's word once it has read the lines.

### 10.24 The final comment pass, with the control's code off the branch (a fresh session; one removal, then comments only; nothing here changes what the app does)

**Who you are.** A fresh Opus implementer, one session, this unit only. You have none of the earlier sessions'
context: this section and what it names are your whole brief. You design nothing and you fix nothing beyond what is
written here. If a step would need more than this section grants, or anything in it is unclear, stop, record where
you are, and return to the orchestrator with the question.

**Read first, in this order, and no more of this record than this** (it is very long; do not read it whole, and do
not read the orchestrator's handoff):
1. `CLAUDE.md`, "Comments in code (VX-1141)" (it is loaded with you) and `notes/SessionResiliencyProtocol.md`, "For
   implementer sessions" with the addenda's rules for implementers.
2. In this record: FOR A LATER READER; §2; in §7 the bullet "No debugger…", the bullet for the fourth lead's
   takeover (its last sentence: never the installed app's folder path spelled out in a command line), the bullet
   for the fifth lead's takeover (a DerivedData folder is never cloned), the bullet for the tenth lead's takeover
   (the terms you build under) and "Environment traps".
3. In §10.9, "What must stay exactly as it is" and "The edge". In §14.3, rows 7, 8 and 10 of the dispositions'
   table. In §10.21, "Piece C" and closing ruling 19.
4. This section.

**The tree.** `~/dev/variorum-vm-296`, branch `vm-296-capture-box-lags`, at the commit that lands this section or
later. Main is merged in (`9d17c8760`, main at `03f9c121b`). Work only there. `git status` must be clean before you
start: a dirty tree is not yours to discard; stop and report.

**The clock binds you (the stage holder's terms, §7).** On 2026-12-25 a quiet block runs from 6:41 to about 7:30.
**No build is started after 6:25. At 6:35 at the latest you stop wherever you are, at a committed and pushed state
with LIVE STATUS true, and return to the orchestrator** saying what is done and what is left: no subagent may work
on this machine during the quiet block, reading included. The orchestrator resumes you when the stage holder has
lifted it. Read `date` before each piece and before each build.

#### Piece 1 — the control's code off the branch (ledger row 24; §14.3, finding 10; §10.21, ruling 19)

ONE commit of its own, whose message names `e781300f1` as the commit that wrote the code. `git show e781300f1 -- App`
is the map of what was written; later commits have touched the same files, so remove what stands now, never a blind
revert.

- `App/Variorum/VariorumMobileUITests/MobileOtherAppKeyboardUITests.swift`: removed whole.
- The bare field in `App/Variorum/VariorumMobile/Features/Perf/MobileTapProbe.swift`, and its launch key.
- Whatever only those two used: the optional argument on `launchSettled` in `MobileCaptureBoxTapUITests.swift` if
  nothing else passes it, and any helper, constant, mark or probe case that no other caller reads. Show by `grep`
  that each thing you remove has no other reader and that each thing you keep has one; the greps go into your
  closeout.
- Kept, untouched: `notes/plans/fixes/vm-296-keyboard-log.py`, its readings and lines files, and every record. No
  line under `notes/` changes in this piece but your own closeout.
- A comment that the removal makes false, in a file you touch, is corrected in place. Then the grep `CLAUDE.md` asks
  for when a mechanism is retired: the removed names (the class, the field's identifiers, the launch key) across
  `App/`, `Sources/` and `Tools/`, with no match left in code or comment; the list goes into your closeout.

Nothing else changes in this commit: no other test, no other line of the app, no project, scheme, target,
configuration or entitlement.

#### The builds, right after piece 1's commit

They are the removal's compile check, and their products are the gate's, so they are made once, on the tree with
main in it. Terms: §7's bullet for the tenth lead's takeover. From `App/Variorum/`, both phone test schemes, one
after the other, the UI scheme first and the hosted scheme last:

```sh
P=DerivedData/vm-296-s/Build/Products
bft() { date; ps -axo command | grep -cE '^/Applications/Xcode.*/usr/bin/(xcodebuild|swift-build|swift-test)'; df -g / | tail -1
  nice -n 10 xcodebuild build-for-testing -project Variorum.xcodeproj -scheme $1 -configuration Debug \
  -destination "generic/platform=iOS Simulator" -derivedDataPath DerivedData/vm-296-s ARCHS=arm64 -jobs 4 \
  > DerivedData/vm-296-s/bft-$1.log 2>&1; echo "exit $?"; grep -E "error:|\*\* TEST BUILD" DerivedData/vm-296-s/bft-$1.log
  grep -q "TEST BUILD SUCCEEDED" DerivedData/vm-296-s/bft-$1.log; }
```

- Before each `bft`: the count it prints must be 2 or fewer, the free space 36 GB or more, and the time 6:25 or
  earlier. Otherwise do not start it: record "written, build held" and go on with piece 2, or return if it is 6:35.
- `bft TK2SpikeUITests`, then the UI scheme's quiet run file made again from the fresh one (the copy named
  `…-quiet.xctestrun` with `SystemAttachmentLifetime` set to `keepNever`, and its `grep` for absolute paths, which
  must find none), as §10.16's "The build" did it; check the run file's name with `ls $P/*.xctestrun` first. Then
  `bft VariorumMobile`.
- Expect two `** TEST BUILD SUCCEEDED **`. Then the hashes §10.16's "The build" takes (the app's code library, the
  UI test bundle, the hosted test bundle), into your closeout with the commit they were built on.
- A build is waited for in the foreground, polled (`grep -q` in a loop), never backgrounded and never
  `tail -f | grep -m1`. If a build is still running at 6:38, stop it yourself and record that.
- `DerivedData/vm-296-s/Products-reverted` is not built into, not copied again and not used.
- **You run no test.** No `xcodebuild test`, no `test-without-building`, no simulator boot, no app launch, no
  Release build, no debugger, nothing that opens a window or makes macOS ask for a password. Never the installed
  app's folder path spelled out in a command line: bracket a letter of it.

#### Piece 2 — the final comment pass (comments only)

**The files** (all under `App/Variorum/`):

- `VariorumMobile/Features/Perf/MobileTapProbe.swift`
- `VariorumMobile/Features/Shell/MobileQuickNote.swift`, `MobileShelfLayout.swift`, `MobileShelfView.swift`
- `VariorumMobileTests/MobileShelfOpeningTests.swift`
- `VariorumMobileUITests/MobileCaptureBoxOpenUITests.swift`, `MobileCaptureBoxRiseUITests.swift`,
  `MobileCaptureBoxTapUITests.swift`, `MobileLaunchFirstKeyboardUITests.swift`
- `VariorumMobileTests/MobileQuickNoteTests.swift`: only the comments the fix made stale (§14.3, finding 7); this
  run changed no line of it, and its calls stay.

**Not in the pass (the architect's ruling, 2026-12-25):** `MobileShellView.swift`, `MobileLibraryView.swift`,
`MobileStarredView.swift` and `MobileTiming.swift`. This run added only calls to the probe there, with no comment
of its own, and they are other surfaces' files: her scope keeps this run out of the shell. If you find a comment in
one of them that this run made false, do not edit it: list it in your closeout.

**What the pass does, file by file, by `CLAUDE.md`'s comment rule:**

1. Every claim this run falsified is corrected IN PLACE, never by an amendment under the old sentence.
2. The comments are reduced to what is necessary: what is true now and why it must stay so, with at most one
   pointer (a ruling id such as R-296-2 or P-296-F1, a QUESTIONS number, or a `notes/` path). Out: dates; her
   verbatim words; ladder, round, stage, batch, finding and ledger-row ids and this record's section numbers;
   tombstones for removed code; status words ("PROVISIONAL", "DRAFT", "for now", "not yet"); counts and caller
   inventories no pin derives; line-number pointers; future tense about plans; a claim that the other platform
   lacks something, without a named pin.
3. **Never stripped:** a test's ORACLE explanation (why this assertion, why this number, what a red would mean) and
   a measured UIKit or TextKit mechanism note (what the system was seen to do, and on what evidence). Their wording
   is shortened only where it carries the things item 2 puts out.

**Known for the pass, each checked against the code before it is changed:**

- Finding 7: the comments the fix made stale: the three hosts with a writing height in `MobileQuickNoteTests`;
  `isFocused`'s comment and the face's in `MobileQuickNote.swift`.
- Finding 8: "PROVISIONAL" beside P-296-F2 and P-296-F3 in `MobileShelfLayout.swift`: the ids stay, the word goes.
- A comment in `MobileQuickNote.swift` that a tap anywhere lands the caret: what was read (§10.13, "The mend's
  readings") is that a finger's tap into a folded box that holds words puts the caret at the finger, on today's
  tree and on the fix alike. The comment stands if it says no more than that.
- **No comment may say that the tap's wait is the system's, iOS's or the keyboard's own.** What is shown, on a
  simulator (§10.21, closing rulings 14 to 19; ledger row 20): from the touch to the keyboard standing, the box and
  another app's search field are level within 3 ms, on today's tree and on the fix; for the moment the keyboard
  starts to move there is no result. A comment that needs the fact says that and no more, or drops the claim.
- The test for a tap made right after a note's keyboard (`testTheBoxOpensOnceAfterANotesKeyboard`) was read once,
  on the fix: the system gave the page the keyboard's whole room at once (§10.21, closing rulings 20 and 21). It
  is the class's rule read on that road; it is no pin of a fix, and no comment calls it red on the old tree.
- After piece 1, no comment names the removed class, the bare field or its launch key.
- Where you cannot tell whether a comment is an oracle or a mechanism note, or whether its claim is still true,
  leave it as it is and list it ("left for the orchestrator": the file and the comment's first words). Never guess.
  If a comment would be true only if code changed, that is a line for the closeout and not an edit.

**The proof.** From the worktree's root, `Tools/comment-only --base <piece 1's commit> -- App/Variorum` must say
that every file changed since that commit is comment-only (`Tools/comment-only --help` has its reading); quote its
output. If it names a file, a code line moved: undo that change, run it again, and say so. Commit per group of
files and push after each.

#### What must stay exactly as it is

§10.9's list, whole. No test's name, call, assertion, expectation or number changes, but for piece 1's removal. No
line of any file this section does not name. Nothing under `Features/Write/`, `App/Variorum/Shared/`, `Sources/`
or `Tools/`. No project, scheme, target, configuration or entitlement change.

#### Records and checkpoints

- Open your closeout as "### 10.25 The final comment pass and the control's code off — the implementer's
  closeout", directly above "## 11. Ledger", with a LIVE STATUS table in your FIRST commit: piece 1; the builds;
  the pass, one row per file; the proof. Every claim is PENDING until its own line is in. "No revert is in flight"
  is said there, and none is made in this unit.
- Commit per piece and push after each. The pre-push guard runs; a refusal is fixed in the commit, never bypassed.
  Commit messages begin `Part of VM-79:` and say what the commit does; no trailer of any kind. Never
  `git add -A`: add by path. Never `git checkout` over uncommitted work. No subagents.
- The closeout carries, beside LIVE STATUS: what piece 1 removed, with the greps; the two builds' own lines, the
  run file's `grep` and the hashes; for each file of the pass, what was corrected (the old claim in a few words,
  and why it was false) and what was only reduced; the list left for the orchestrator; the proof's output; and,
  for the gate, a table counted from the code as it stands after piece 1: the hosted tests this run adds (suite and
  count) and each UI test class this run adds with its tests by name.
- Say "written" and "built" as two different things. Nothing in this unit is "tested" or "walked", and nothing in
  your closeout says so.

**Return to the orchestrator** with the commits, the two build lines, the proof's line and the list left for it.

#### The architect's rulings on the closeout's list (2026-12-25, 05:55)

Checked first by the orchestrator against git and the build logs, since a finished session's claims are verified and
not trusted: the six commits stand as reported; `9560634e4` leaves the probe and the tap suite byte for byte as
they were before `e781300f1` (`git diff e781300f1^ 9560634e4` on the two files is empty, and no other commit touched
either between the two), the class's file is gone, and no removed name is left in a tracked file under `App/`,
`Sources/` or `Tools/`; both build logs end `** TEST BUILD SUCCEEDED **` (05:45:30 and 05:46:24);
`Tools/comment-only --base 9560634e4 -- App/Variorum` says "comment-only: YES — 10 changed Swift file(s), each
identical with comments stripped". **The comment pass's wording has been read by nobody but its writer:** that is
the sanity pass's and the orchestrator's own check, still owed.

1. `MobileShelfLayoutTests.swift`, the header and the doc comment that say the software keyboard never presents
   under `xcodebuild test`: **corrected in place, comments only.** This run's UI tests raise a software keyboard
   under `xcodebuild test`, so the sentence is false as worded. It is narrowed to where it holds, the hosted unit
   tests' host, and names the class that reads the real keyboard. No test of the file changes.
2. `MobileTapSnapshot.fromCaret(_:)`, `count(_:_:)` and `moment(_:)` in `MobileTapProbe.swift`: **removed, in a
   commit of their own.** No line under `App/` reads them (the orchestrator's own `grep`); this run wrote them, and
   code nobody reads does not merge. Both test schemes are built again on that commit, and those products are the
   gate's.
3. `MobileShelfView.swift`'s sentence on `shelveInDailyJournalBook`: **left.** This run neither wrote nor falsified
   it.
4. `MobileQuickNoteTests.swift`'s older comments with their ids: **left,** as the brief has it: this run changed no
   line of that file's code.
5. Comments that keep one ruling id for each rule they state: **left.** One pointer a rule is the comment rule's
   sense.

**Two more, at the implementer's second return (05:58).** Checked first: `db9d4a107` (ruling 1) changes two comments of
`MobileShelfLayoutTests.swift` and no code; `c2a2fbb0f` (ruling 2) removes the three helpers and nothing else, and
both build logs on it end `** TEST BUILD SUCCEEDED **` (05:56:13 and 05:56:38).

6. The same too-wide sentence in `MobileKeyboardBarGeometryTests.swift` (its header) and in
   `Features/Write/MobileKeyboardBar.swift`: **left.** Both are the phone editor's files, and this run changes not
   one line under `Features/Write/`, a comment included (§2). A ticket at the close carries the two sentences
   (ledger row 25).
7. **From the orchestrator's own line-by-line check of `fab6166f1`:** `sayWhetherTheShellMended` says "NOT SEEN: the
   system gave the page the keyboard's whole room" whenever the page was given no more than 2 points above the
   ordinary rise's, so a page given LESS than on the ordinary rise would be told with that same sentence, which
   would be false of it. The run that was read is untouched by this (484 and 484). **Fixed, test code only:** one
   branch before that one, for a page given more than `unmended` less than on the ordinary rise, saying
   "NOT TOLD: the page was given N less than on the ordinary rise". The judged rule (`faults(ofTheRise:)`), the
   premises and every other line of the test stay. The UI scheme is built again on that commit, and its products
   with the app's unchanged code library are the gate's.

### 10.25 The final comment pass and the control's code off — the implementer's closeout

*(The implementer's: LIVE STATUS first.)*

**Not done:** nothing of this unit has been tested or walked, by its brief: no test ran, no simulator was booted and no app was launched. The phone's Release compile is not
this unit's and was not made. Every point left for the orchestrator is ruled on (§10.24, its last block); rulings 1, 2 and 7 were built here.

**The gate's products** are the app and the hosted bundle of `c2a2fbb0f` with the UI bundle of `f7224be80` ("The last builds"). All three were built with `f7224be80` in the tree, the app and
the hosted bundle to the same hashes as on `c2a2fbb0f`. No line of code has changed since `f7224be80`.

#### LIVE STATUS (the final comment pass, implementer; opened 2026-12-25, 05:44)

| Piece | State |
|---|---|
| 1 · The control's code off the branch | WRITTEN in `9560634e4`, and BUILT (the two builds are its compile check) |
| The builds, `TK2SpikeUITests` then `VariorumMobile` | BUILT 2026-12-25, 05:45:00 to 05:46:24, on `9560634e4`: two `** TEST BUILD SUCCEEDED **`. Under "The builds". Replaced by the row under the proof |
| 2 · `MobileTapProbe.swift` | WRITTEN (`07a56b365`): reduced |
| 2 · `MobileQuickNote.swift` | WRITTEN (`5bc13c95a`): six claims corrected, the rest reduced |
| 2 · `MobileShelfLayout.swift` | WRITTEN (`5bc13c95a`, `ff0475b7d`): one claim corrected, the rest reduced |
| 2 · `MobileShelfView.swift` | WRITTEN (`ff0475b7d`): two claims corrected, the rest reduced |
| 2 · `MobileShelfOpeningTests.swift` | WRITTEN (`07a56b365`): one claim corrected, three lines reduced |
| 2 · `MobileCaptureBoxOpenUITests.swift` | WRITTEN (`07a56b365`): reduced |
| 2 · `MobileCaptureBoxRiseUITests.swift` | WRITTEN (`07a56b365`): reduced |
| 2 · `MobileCaptureBoxTapUITests.swift` | WRITTEN (`07a56b365`): reduced |
| 2 · `MobileLaunchFirstKeyboardUITests.swift` | WRITTEN (`07a56b365`): reduced |
| 2 · `MobileQuickNoteTests.swift` (the stale comments only) | WRITTEN (`07a56b365`): the one stale comment corrected |
| The proof, `Tools/comment-only` | RUN on `ff0475b7d` against `9560634e4`: "comment-only: YES", 10 files; and on `db9d4a107`: YES, 11 files. Under "The proof" |
| Ruling 1 · `MobileShelfLayoutTests.swift`, two sentences on the software keyboard (comments only) | WRITTEN (`db9d4a107`) |
| Ruling 2 · `fromCaret(_:)`, `count(_:_:)` and `moment(_:)` off the probe's snapshot | WRITTEN in `c2a2fbb0f`, and BUILT |
| The builds again, on `c2a2fbb0f` | BUILT 2026-12-25, 05:55:57 to 05:56:38: two `** TEST BUILD SUCCEEDED **`. Under "The builds again" |
| Ruling 7 · the mend's line says NOT TOLD for a page given less than on the ordinary rise (test code only) | WRITTEN in `f7224be80`, and BUILT |
| The last builds, on `f7224be80`: **the gate's products** | BUILT 2026-12-25, 05:58:50 to 05:59:23: two `** TEST BUILD SUCCEEDED **`. Under "The last builds" |
| After the cold read (§14.4, rows 1, 3, 4, 5, 6 and 9): six comments corrected in four files | WRITTEN (`29e37270f`), comments only; not built, by the brief. Under "After the cold read" |

No revert is in flight, and none is made in this unit.

#### Piece 1, what came off

- **`MobileOtherAppKeyboardUITests.swift`:** removed whole. The project file does not name it (`grep -c OtherApp` in `project.pbxproj`: 0; the folder is a synchronized one).
- **In `MobileTapProbe.swift`:** the class `TapBareField`; `bareFieldValue` (`bare-field`, the launch key's value that asked for the field) and `bareFieldID`; the
  argument `lendingABareField` on `start` and `bareField` on `TapEars`; the header's paragraph and the two comments that told of them.
- **In `MobileCaptureBoxTapUITests.swift`:** the optional argument `probe` on `launchSettled`, which only the removed class passed; the call sets "1" as before.
- **Both files are again, to the byte, what they were before `e781300f1`:** `git diff e781300f1~1 -- <the two files>` prints nothing.

**The greps.**

- *Removed names, no reader left:* `grep -rnE 'OtherAppKeyboard|TapBareField|bareField|BareField|bare-field|bare field'` over `App/`, `Sources/` and `Tools/`: no match in code or
  comment. `VM296_` (the class's switches) and `VM296-KEY` (its lines): no match. `VM296-TAP`, the tap suites' own line, stays.
- *Kept, each with a reader outside its own declaration:* `launchKey` (`startIfAsked`, called by `MobileTiming`; the UI tests set it by its text), `readoutID` and
  `keyboardAwayID` (the probe's two elements, found by their text in `CaptureBoxTapCase`), `pressKeyboardAway` (the Open, rise and launch suites), `beforeTheTap`, `tappedAt` and
  `aKeyboardRose` (the launch suite), `theHoldsWereHeard` (the Open suite), `passKeyboardCard`, `fieldOnThePage` and `onScreen` (the suites), `launchSettled(pressing:)` (the launch suite),
  `noteWordsInPage` (`MobileTiming` marks it, the Open suite reads it).
- *Three members with no reader that are not the control's:* `MobileTapSnapshot`'s `fromCaret(_:)`, `moment(_:)` and `count(_:_:)` (read by `fromCaret` alone). They were there
  before `e781300f1`, so this piece leaves them; they are in the list for the orchestrator.

#### The builds (built, not tested, not walked)

Both on `9560634e4`, the tree with main (`03f9c121b`) in it and the control's code off, one after the other, by the brief's command. The logs are
`DerivedData/vm-296-s/bft-<scheme>.log`; the two that had those names are kept beside them as `bft-<scheme>-before-pass.log`.

| Scheme | From, to | Builds on the machine at the start | Free | Its own line |
|---|---|---|---|---|
| `TK2SpikeUITests` | 05:45:00 to 05:45:30 | 0 | 48 GB | exit 0, `** TEST BUILD SUCCEEDED **` |
| `VariorumMobile` | 05:45:44 to 05:46:24 | 0 | 48 GB | exit 0, `** TEST BUILD SUCCEEDED **` |

| The product, in `Build/Products/Debug-iphonesimulator` | First 16 of the SHA-256 |
|---|---|
| `VariorumMobile.debug.dylib` (**the app's code**) | `ae56b1d426ce20b2` |
| `VariorumMobileUITests` | `dd35b6b0492f6e03` |
| `VariorumMobileTests` | `1c67bc42e8219cea` |
| `VariorumMobile` (the 40 KB stub) | `2f8a0e07b80455b4` |

- **The run files:** the quiet one was made again from the fresh one between the two builds. In all three "Build/Products" 0 times and "/Users/" 0 times; the quiet one says
  `keepNever` once and names its products by `__TESTROOT__` 15 times.
- `Products-reverted` was not built into, copied or used.
- **They were built before piece 2.** What piece 2 changes is comments, so the code they hold is the branch's; the line numbers in a failure's message are `9560634e4`'s.

#### The builds again, after ruling 2 (built, not tested, not walked)

Both on `c2a2fbb0f`, by the same command, one after the other. They replace the two above in `Build/Products`.

| Scheme | From, to | Builds on the machine at the start | Free | Its own line |
|---|---|---|---|---|
| `TK2SpikeUITests` | 05:55:57 to 05:56:13 | 0 | 48 GB | exit 0, `** TEST BUILD SUCCEEDED **` |
| `VariorumMobile` | 05:56:24 to 05:56:38 | 0 | 48 GB | exit 0, `** TEST BUILD SUCCEEDED **` |

| The product, in `Build/Products/Debug-iphonesimulator` | First 16 of the SHA-256 |
|---|---|
| `VariorumMobile.debug.dylib` (**the app's code**) | `24d507b82c0c6df6` |
| `VariorumMobileUITests` | `f1b9f1b003abafe0` |
| `VariorumMobileTests` | `3471700cce509494` |
| `VariorumMobile` (the 40 KB stub) | `9e87e08ef3940599` |

- **The run files:** the quiet one was made again from the fresh one at 05:56:24. In all three "Build/Products" 0 times and "/Users/" 0 times; the quiet one says `keepNever` once and
  names its products by `__TESTROOT__` 15 times.
- **All four hashes differ from the first builds'.** The app lost three functions; the comment pass moved the line numbers in the rest, and these now match the branch.
- **The logs:** these builds' are `bft-<scheme>-c2a2fbb0f.log`. The first `VariorumMobile` log is kept as `bft-VariorumMobile-9560634e4.log`; the first `TK2SpikeUITests` log was written over,
  so its line stands above as it was printed.

#### Ruling 7, and the last builds: the gate's products (built, not tested, not walked)

**What changed** (`f7224be80`, `MobileCaptureBoxRiseUITests.swift` alone): one branch in `sayWhetherTheShellMended`, after the check that the two keyboards stand alike and before the "whole room"
one. For `short < -Self.unmended` it says "NOT TOLD: the page was given N less than on the ordinary rise". What the test judges, its premises and its flow are as they were. The header already lists the
line's openings as SEEN, NOT SEEN or NOT TOLD, and the function's comment lists none, so no comment changed. No run has printed the new sentence.

| Scheme | From, to | Builds on the machine at the start | Free | Its own line |
|---|---|---|---|---|
| `TK2SpikeUITests` | 05:58:50 to 05:58:57 | 0 | 48 GB | exit 0, `** TEST BUILD SUCCEEDED **` |
| `VariorumMobile` | 05:59:15 to 05:59:23 | 0 | 48 GB | exit 0, `** TEST BUILD SUCCEEDED **` |

**The hosted scheme was built too, which the ruling did not ask for.** The UI scheme's build had taken the hosted tests out of the app ("Removed stale file …
`VariorumMobile.app/PlugIns`" in its log, the reason the hosted scheme is always built last), so the hosted bundle was no longer there to run. It was built again under the terms of §10.24's "The builds".

| The product, in `Build/Products/Debug-iphonesimulator` | First 16 of the SHA-256 | Against `c2a2fbb0f`'s |
|---|---|---|
| `VariorumMobile.debug.dylib` (**the app's code**) | `24d507b82c0c6df6` | The same |
| `VariorumMobileUITests` | `45d0ed1c6e1493a4` | New: it holds the new sentence |
| `VariorumMobileTests` | `3471700cce509494` | The same |
| `VariorumMobile` (the 40 KB stub) | `9e87e08ef3940599` | The same |

- **The run files:** the quiet one was made again from the fresh one at 05:58:57. In all three "Build/Products" 0 times and "/Users/" 0 times; the quiet one says `keepNever` once and
  names its products by `__TESTROOT__` 15 times.
- **The logs:** `bft-<scheme>.log` is these builds'.

#### Ruling 1, the layout tests' two sentences

"Under `xcodebuild test` the software keyboard never presents" is false as written, since the UI tests raise one there. Where it holds, as checked: `HostedSurface` makes its window from a
frame with no scene, this file saw no inset change when the field took focus, and `MobileShelfOpeningTests` listens for a keyboard in the same window and has heard none. Both sentences now say that window
and no more, and name `MobileCaptureBoxRiseUITests` for the shelf under a real keyboard. The header's "the device queue is where iOS's own inset gets confirmed" went with it: that class
reads it, on a simulator. No test, name, call or number of the file changed.

#### Ruling 2, the three helpers

`git grep` over `App/` for `fromCaret` and `.moment(` finds nothing, and every `count(` it finds is another type's own (`count` in `ProtectionWords`, the book panes, the tray, and local helpers in
tests). Nothing went with them: `Stage`, `Moment` and `counts` are read by `snapshot()` and by the UI tests through the JSON.

#### Piece 2, the comment pass, file by file

**Corrected in place** (the old claim, and why it was false):

- **`MobileQuickNote.swift`**
  - `isFocused`: "the SHELF sizes its two regions from it", with the box one line "until she clicks into it". The caret only asks: the shelf opens the box once the room under it has
    stood still, and closes it in the pass in which the caret goes (finding 7).
  - The same comment: "the software keyboard never presents under `xcodebuild test`". This run's UI tests raise one. The reason that stays is that a pin cannot set a `@FocusState`.
  - The face, where the caret is reported: "the two regions are sized from this" (finding 7).
  - `collapsed`: "nothing but the shelf asks for the two-state behaviour". Three hosts in `MobileQuickNoteTests` rule a region too; the comment now says whom the two shapes are for.
  - The field's frame: "a tap anywhere lands the caret rather than merely raising the keyboard". It says more than was read (§10.13); what stays is that the whole area is the field's
    own hit target, beside the measured note on why the height sits on the field.
  - Two claims about the Mac with no pin (that its bar keeps nothing until ⏎, and that it has no surface that mints as she types), and a plan for the day it would. Out.
- **`MobileShelfLayout.swift`:** the header's room "already carries … the status rows". The shelf has none; they speak on the shell's one line.
- **`MobileShelfView.swift`:** the same status rows, at the reader and at the paper's ground; and "the star refusal's message slot", which the shelf does not have, for the same reason.
- **`MobileShelfOpeningTests.swift`:** "After a note's keyboard the shell mends the page's foot a moment after the next one has taken its room". Read once on the fix, it did not (§10.21,
  ruling 20). It now says when the shell mends: where the system takes less of the page than a keyboard covers.
- **`MobileQuickNoteTests.swift`:** a host with a writing height is "the shelf's real shape". The shelf also hands `isOpen`; this host does not, so its box opens at the caret (finding 7). It
  is the only one of the three hosts that carried a comment, and no other line of the file was touched.

**Reduced only:**

- **The tap probe and the four UI test files:** the section numbers of this record, so each header has one path. The Open's header names the trace alone.
- **`MobileQuickNote.swift`:** quotes, finding ids (Q1 to Q3, A1-19), a batch item, a ladder round, status words; the ownership reasoning, told twice, is told once at
  `ownsTheWholeNote`. The measured note on the held restore, the boundary rule and every reason about the caret, the refusals and the filing stand.
- **`MobileShelfLayout.swift`:** R27's quote, dates, batch and sweep ids, and the note on the starred rows that left. "PROVISIONAL" is gone beside P-296-F2 and P-296-F3 and the ids stay (finding
  8); what each of the two numbers was read from stands.
- **`MobileShelfView.swift`:** the header's history told as what the surface is; two tombstones (the Trash room's second door, the starred section); quotes, batch and walk ids, status
  words. Where a call is still hers to make, the pointer is the QUESTIONS number (#194) or its id (C-4a-2).

**What no comment says, checked by `grep` over the nine files read whole:** that the tap's wait is the system's, iOS's or the keyboard's own; that the after-a-note test is red on the old tree;
the removed class, the bare field or its launch value.

#### The proof

`Tools/comment-only --base 9560634e4 -- App/Variorum`, from the worktree's root, on `ff0475b7d`:

```
comment-only: base 9560634e45b7 (9560634e4) · tip ff0475b7de8d (HEAD) · paths: App/Variorum
SAME        App/Variorum/VariorumMobile/Features/Perf/MobileTapProbe.swift (lines 499 → 499)
SAME        App/Variorum/VariorumMobile/Features/Shell/MobileQuickNote.swift (lines 1284 → 1245)
SAME        App/Variorum/VariorumMobile/Features/Shell/MobileShelfLayout.swift (lines 312 → 272)
SAME        App/Variorum/VariorumMobile/Features/Shell/MobileShelfView.swift (lines 532 → 463)
SAME        App/Variorum/VariorumMobileTests/MobileQuickNoteTests.swift (lines 1393 → 1395)
SAME        App/Variorum/VariorumMobileTests/MobileShelfOpeningTests.swift (lines 553 → 552)
SAME        App/Variorum/VariorumMobileUITests/MobileCaptureBoxOpenUITests.swift (lines 354 → 352)
SAME        App/Variorum/VariorumMobileUITests/MobileCaptureBoxRiseUITests.swift (lines 255 → 255)
SAME        App/Variorum/VariorumMobileUITests/MobileCaptureBoxTapUITests.swift (lines 426 → 425)
SAME        App/Variorum/VariorumMobileUITests/MobileLaunchFirstKeyboardUITests.swift (lines 170 → 170)
comment-only: YES — 10 changed Swift file(s), each identical with comments stripped
```

**Again on `db9d4a107`, after ruling 1,** the same command: the ten lines above, `SAME        App/Variorum/VariorumMobileTests/MobileShelfLayoutTests.swift (lines 821 → 821)`, and

```
comment-only: YES — 11 changed Swift file(s), each identical with comments stripped
```

It named no file at either run, so no change was undone. From `c2a2fbb0f` on it names `MobileTapProbe.swift` (ruling 2's removal), and from `f7224be80` on `MobileCaptureBoxRiseUITests.swift` too (ruling 7's branch): both are code. By the tool's own help, a suite that reads source text reads comments too: the phone's source scans run in the gate as they are.

#### After the cold read: §14.4's rows 1, 3, 4, 5, 6 and 9

One commit, `29e37270f`, comments only. The gate's products stay those of `f7224be80`. `Tools/comment-only --base f7224be80 -- App/Variorum`, from the worktree's root:

```
comment-only: base f7224be808c3 (f7224be80) · tip 29e37270f6e6 (HEAD) · paths: App/Variorum
SAME        App/Variorum/VariorumMobile/Features/Shell/MobileQuickNote.swift (lines 1245 → 1245)
SAME        App/Variorum/VariorumMobile/Features/Shell/MobileShelfView.swift (lines 463 → 464)
SAME        App/Variorum/VariorumMobileTests/MobileShelfOpeningTests.swift (lines 552 → 554)
SAME        App/Variorum/VariorumMobileUITests/MobileCaptureBoxRiseUITests.swift (lines 257 → 261)
comment-only: YES — 4 changed Swift file(s), each identical with comments stripped
```

Each was checked against the code beside it first:

- **Row 1, the mend's line:** `MobileShelfLayout.split` gives an open box the larger of what the books leave and the six-line floor, so at the floor two rooms give one height.
- **Row 3, the box's newlines:** `isTypedReturn` takes one inserted newline alone as ⏎, and `aBulkPasteKeepsItsNewlines` holds a paste whole.
- **Row 4, no Journal row:** `Queries.bookcaseReadings` lists one wing's live, unarchived books; `Queries.dailyJournalBookID` asks for no wing and finds an archived Journal. So all four cases are real.
- **Row 5, the two lists:** `pathLine` draws the New Note glyph before the gear, and the shelf hands `onOpenForWriting` to the box as its `onOpen`.
- **Row 6, the binding's reason:** it is **not** in `deleteBookPresented`'s own comment, which names that rule and says only that it "names a SYNTAX". It was taken from where it stands,
  `mobile-round-2.md` §15 and `MobileTrashTests`' header: SwiftUI does not observe such a getter, so the dialog never presents.
- **Row 9, when the shell mends:** `MobileKeyboardFloor.lift` is the page's foot less the keyboard guide's top, so a guide that is short by as much gives nothing to mend.

**Beside row 3, at the orchestrator's word** (`5ebc7728b`): `MobileShelfLayout.swift`, at `writingLineCap`, said the same of the line cap and is corrected in step; the same command then says "comment-only: YES — 5 changed Swift file(s), each identical with comments stripped".

#### For the gate: this run's own tests, counted from the code after piece 1

| Hosted (`VariorumMobileTests`, `MobileShelfOpeningTests.swift`) | Tests |
|---|---|
| `MobileShelfOpeningRuleTests` | 5 |
| `MobileShelfOpeningTests` | 8 (one of them, `theBoxOnlyFoldsAsTheKeyboardLeaves`, runs three cases) |
| **Together** | **13 in 2 suites** |

Counted by reading `@Test`, and not by a run. The run changes no other hosted file but the one comment.

| UI test class (`VariorumMobileUITests`) | Its tests |
|---|---|
| `MobileCaptureBoxTapUITests` | `testWhatATapSetsOff` |
| `MobileLibrarySearchTapUITests` | `testWhatATapOnTheSearchSetsOff` |
| `MobileCaptureBoxTapClipUITests` | `testOneTapForTheRecording` |
| `MobileCaptureBoxOpenUITests` | `testWhatAnOpenSetsOff` |
| `MobileCaptureBoxOpenClipUITests` | `testOneOpenForTheRecording` |
| `MobileCaptureBoxRiseUITests` | `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt`, `testHerWordsAndTheCaretStandThroughARise`, `testTheBoxOpensOnceAfterANotesKeyboard` |
| `MobileLaunchFirstKeyboardUITests` | `testALaunchsFirstKeyboard` |

Nine tests in seven classes. `CaptureBoxTapCase`, the case they share, holds none.

#### Left for the orchestrator

1. `MobileShelfLayoutTests.swift`, the two sentences on the software keyboard: **RULED and done** (`db9d4a107`).
2. The three unread helpers of `MobileTapSnapshot`: **RULED and done** (`c2a2fbb0f`).
3. `MobileShelfView.swift`, "`shelveInDailyJournalBook` creates and stars the Journal book when none is designated": **RULED, left.** Its truth is an operation's, not read here.
4. `MobileQuickNoteTests.swift`, its older comments with finding, batch and round ids: **RULED, left.**
5. `MobileQuickNote.swift` and `MobileShelfView.swift`, more than one ruling id where each belongs to its own sentence: **RULED, left.**
6. **RULED, left for a ticket at the close:** the same wide sentence, "under `xcodebuild test` the software keyboard never presents", stands in two files outside this unit: `MobileKeyboardBarGeometryTests.swift` (its
   header) and `Features/Write/MobileKeyboardBar.swift` (at `toolbarContentInset`), the second behind this run's edge. Neither was touched.

In `MobileShellView.swift`, `MobileLibraryView.swift`, `MobileStarredView.swift` and `MobileTiming.swift` this run's lines are calls alone, and a `grep` for the box and its caret found no comment there
that the run made false.

### 10.26 The sanity pass over the commits no review round read (a fresh session; it reads and reports; it changes no line of code)

**Who you are.** A fresh Opus implementer, one session, reading cold. Stage 2's review ladder ran one round at the
base `b47e36a98` (§14.3): no blocker and no major. By that round's condition 1, every commit after the base that no
later round read gets one implementer's sanity pass and the orchestrator's own line-by-line check before the ladder
is called closed. This is that pass. You have none of the earlier sessions' context, and that is the point: say
what you find, not what a record says is there.

**Read first, and no more of this record than this** (it is very long; never read it whole, and do not read the
orchestrator's handoff): `CLAUDE.md`, "Comments in code (VX-1141)" and "Phase execution"'s hallucination guard
(loaded with you). In this record: FOR A LATER READER; §2; in §10.9 "What must stay exactly as it is" and "The
edge"; in §14.3 its head and the dispositions' table; in §10.21 "Piece A", "Piece B", "Piece C" and closing rulings
1 to 5 and 19 to 21; in §10.22 "Piece A, the test" and "Piece B, the reader"; §10.24 whole, with the architect's
rulings at its end; §10.25 whole; this section.

**The commits, each read whole, every changed line** (`git show <sha> -- <path>`; the code beside a changed
comment is read in the file, never taken from the old comment):

| # | Commit | What it is |
|---|---|---|
| 1 | `fab6166f1`, under `App/` | The third test of the rise class |
| 2 | `edea82d47`, `notes/plans/fixes/vm-296-keyboard-log.py` | The log reader's checks |
| 3 | `9560634e4`, under `App/` | The comparison's code off the branch |
| 4 | `07a56b365`, `5bc13c95a`, `ff0475b7d`, under `App/` | The comment pass |
| 5 | `db9d4a107`, under `App/` | Two sentences of `MobileShelfLayoutTests.swift` |
| 6 | `c2a2fbb0f`, under `App/` | Three helpers of the probe removed |
| 7 | `f7224be80`, under `App/` | One branch in the rise test's line about the shell's mend |

The merge of main (`9d17c8760`) is not yours to review: main's code had its own review. Check one thing of it:
that it changed no file under `App/Variorum/VariorumMobile/`, `VariorumMobileTests/` or `VariorumMobileUITests/`.

**What each is held to.** Answer each question with yes or no and the line that shows it.

1. *The test.* Does it do what §10.21's Piece A asks and no more? Is the judged rule fed the heights of the right
   rise, and can it pass when it should fail? Are its premises worded PREMISE? For every combination of its inputs
   (each height present or missing, larger, equal or smaller), is the sentence it prints true of them (commit 7
   among it)?
2. *The reader.* Is each of Piece B's five changes made as asked, and is nothing else changed in what the reader
   counts? Can a tap that was counted before now be dropped, or a spoiled one counted, for a reason the brief does
   not give? Does what it parses match what the tests print (the print sites as they stood: `git show
   9560634e4^:App/Variorum/VariorumMobileUITests/MobileOtherAppKeyboardUITests.swift`)?
3. *The removal.* Is everything `e781300f1` added under `App/` either gone or still read by something that stands
   (name each survivor and its reader)? Did the removal change anything of what stays? Does any tracked file under
   `App/`, `Sources/` or `Tools/` still name what was removed?
4. *The comment pass.* Run `Tools/comment-only --base 9560634e4 -- App/Variorum` yourself from the worktree's root
   and quote it; it will name `MobileTapProbe.swift` (commit 6) and `MobileCaptureBoxRiseUITests.swift` (commit 7),
   which are code by ruling, and must name no other file. Then, comment by comment:
   - Is every changed or new sentence true of the code beside it, as that code stands now?
   - Is every pointer the pass put in or changed right: each ruling id, each `QUESTIONS #n`, each `notes/` path and
     section, each identifier in backticks? Open the thing pointed at; an id that cannot be found is a finding.
   - Was a test's ORACLE explanation or a measured UIKit mechanism note removed or weakened? List each removal of
     more than a line with what it had said and whether anything necessary went with it.
   - Does any comment in the ten files still say that the tap's wait is the system's, iOS's or the keyboard's own,
     or call `testTheBoxOpensOnceAfterANotesKeyboard` a pin or red on the old tree?
   - What does the comment rule still put out that the pass left in those files (dates, her verbatim words, round,
     batch, finding or section ids, status words, tombstones)? `MobileQuickNoteTests.swift` is exempt but for its
     one changed comment (§10.24, ruling 4).
5. *Commits 5 to 7.* Are the two sentences of commit 5 true (where does a software keyboard rise, and where not)?
   Does commit 6 remove only what nothing reads? Is commit 7 exactly ruling 7 of §10.24?
6. *The record's claims.* §10.25 against git and the disk: the commits exist and hold what it says; the build logs
   under `App/Variorum/DerivedData/vm-296-s/` end as it quotes; the hashes it gives match the files (`shasum -a
   256`), and no line under `App/` changed after the commit each product was built on.

**What you do with what you find.** You fix nothing and you edit no file but your closeout. Each finding: the file
and line, what is wrong, the concrete mechanism you traced yourself (these inputs, this wrong output or this false
sentence), and a severity in the review prompt's words (BLOCKER, MAJOR, MINOR, NIT). A suspicion you could not
trace is listed as SUSPECTED with what would settle it. "Nothing found" is said per commit, in words, with what
was checked. The orchestrator rules on each; a fix is another session's.

**You build nothing and run nothing:** no build, no test, no simulator, no app, no debugger. `git`, `grep`,
`shasum` and `Tools/comment-only` are all you need. Never the installed app's folder path spelled out in a command
line. **The clock:** on 2026-12-25 a quiet block runs from 6:41 to about 7:30 and no session works on this machine
during it, reading included: at 6:35 at the latest you stop at a committed and pushed state and return, saying
what is read and what is left.

**Records.** Your closeout is "### 10.27 The sanity pass — what the reader found", directly above "## 11. Ledger",
with a LIVE STATUS table (one row per commit above) in your first commit, and written as you go: the file on disk
is the deliverable. Commit by path, push after each commit, no trailer, no subagents. If a file changes under you
that you did not change, write nothing more, report and stop.

**Return to the orchestrator** with the findings by severity, one line each, and what was not read if you stopped
at the clock.

### 10.27 The sanity pass — what the reader found

*(The reader's: LIVE STATUS first. Read, and nothing built, run or fixed.)*

**Not done:** the log reader was read and not run, so its new lines are judged from its code and from the readings on file. Four things in §10.25 cannot be read back from the disk any more and rest on
its word: the first builds' four hashes, that build's `TK2SpikeUITests` log, each build's start time, and the counts of other builds and of free space. Everything else in §10.26 was read.

**In one line:** no blocker, no major, one minor and eight nits; nothing changes what a test judges, what the reader counts, or what the app does.

#### LIVE STATUS (the sanity pass, reader; opened 2026-12-25, 06:02)

| # | Commit | State |
|---|---|---|
| 1 | `fab6166f1`, the third rise test | READ: finding 1 (MINOR) and finding 2 (NIT), both in the printed line and not in the verdict; finding 9 (NIT), a sentence of its header |
| 2 | `edea82d47`, the log reader's checks | READ: the five changes are as asked; finding 7 (NIT) |
| 3 | `9560634e4`, the comparison's code off | READ: nothing found |
| 4 | `07a56b365`, `5bc13c95a`, `ff0475b7d`, the comment pass | READ: findings 3 to 6 and 9 (NIT) |
| 5 | `db9d4a107`, two sentences of the layout tests | READ: nothing found |
| 6 | `c2a2fbb0f`, three helpers removed | READ: nothing found |
| 7 | `f7224be80`, one branch in the mend's line | READ: it is ruling 7; nothing found in it. What its neighbours still say is findings 1 and 2 |
| | The merge of main (`9d17c8760`), its paths alone | CHECKED: no file under the three phone folders |
| | §10.25's claims | CHECKED against git and the disk: finding 8 (NIT); the rest hold |

#### The findings

| # | Severity | Where | What is wrong, and the mechanism as traced |
|---|---|---|---|
| 1 | MINOR | `MobileCaptureBoxRiseUITests.swift:232`, and its comment at 211 to 213 | **The line can say SEEN of a page that was left short.** It takes "the box settles at the ordinary height" as proof that the room was changed again. That holds only while the box's height follows the room. In `MobileShelfLayout.split` it does not when the six-line floor decides: with the room on file (380) and rows of 220 points or more (four books and one door, or three and two), the ordinary box is max(380 − 190, 204) = 204, and in a page left 20 short it is max(400 − 200, 204) = 204 as well. So any shortfall over 2 and up to 28 that nobody mended prints "SEEN: the page came out 20 short, and its room was changed again". By §10.21's ruling 1 that line closes the question as held, where the true one ("left so") is a stop and a ticket for the shell. **What it does not touch:** the verdict; the shortfall of 52 that is on file (204 against 216, told apart); the run that was read (484 and 484, another branch). It needs a library of three or four books, and the simulator's had two |
| 2 | NIT | The same function, `:230` and `:234` | **Two more sentences say more than their inputs.** (a) "NOT SEEN: … the keyboard's whole room" is chosen from the pages and the keyboard's top alone. It is relative to the ordinary rise, which nothing checks for having had the whole room, and it does not look at the box: with equal pages and a box that settles lower, the shell did take room away on this rise, and the line says NOT SEEN. (b) "came out N short, and was left so" is the last `else`, so it also covers a box that settles between the two heights, or below the ordinary one: a room changed in part, or by more than the shortfall, was not "left so". No road to either is known, and the heights stand beside the sentence in the line |
| 3 | NIT | `MobileQuickNote.swift:1036` to `1038` | "⏎ opens the note at any height, **so the box holds ONE wrapped paragraph**". The box can hold several: only a change of exactly one inserted newline is a Return (`isTypedReturn`, 381), a paste keeps every newline it carries, and `aBulkPasteKeepsItsNewlines` holds the box's text at "one\n\ntwo". The file says so itself at 43 to 47 and 369 to 380. The old sentence said it too; the pass wrote it again, as a consequence. True as: no typed newline, so the height is about wrapping |
| 4 | NIT | `MobileShelfView.swift:207` to `209` | "when that row does not exist — an account with no Journal, or one she deleted". Two reachable cases are missing, and the nearer one is this row's own door: the daily Journal's menu offers Archive in Delete's place (`rowActs`), and `Queries.bookshelf` leaves archived books out. The other is standing in a wing that is not the Journal's (`books` is the wing's, `dailyBookID` is not). The code is right in all of them: it asks whether the row is there |
| 5 | NIT | `MobileShelfView.swift:5` to `6`, and `56` to `57` | Two lists with one missing each. The header gives the top line as "the wing's name and the Settings gear"; it also carries the New Note glyph (260), as the comment at 248 to 250 says. And `onOpenForWriting` is "the Today button's landing AND the New Note door's"; it is the capture box's Open as well (121) |
| 6 | NIT | `MobileShelfView.swift:163` to `165` | "never a computed `Binding(get:set:)`" has lost its reason. The pointer that went (`§15's trap (a)`) led to it: a dialog bound through one never presents. The pointer that stays leads to a second rule, whose own comment says that this one "names a SYNTAX". The reason still stands in `notes/plans/mobile-round-2.md` §15 and in `MobileTrashTests`' header. This is the one necessary thing the pass took away |
| 7 | NIT | `vm-296-keyboard-log.py:120`, and `:17` | "A tap has one of each" is what the brief assumed, and §10.22's reading made it false: on all 128 taps the start is written twice, and Contacts' ask twice on all 44. The reader stays as it is by §10.21's ruling 19, so this is for whoever brings the control back. For the same reader, line 17 names a test class that is no longer in the tree and does not name `e781300f1`, which has it |
| 8 | NIT | §10.25, "For the gate", under the hosted table | "The run changes no other hosted file but the one comment." True when written, not since `db9d4a107`: against main the run now touches `MobileQuickNoteTests.swift` and `MobileShelfLayoutTests.swift` (comments in both) beside its own `MobileShelfOpeningTests.swift` |
| 9 | NIT | `MobileCaptureBoxRiseUITests.swift:22` to `24`, and `MobileShelfOpeningTests.swift:170` to `171` | "Where the system takes less of the page than the keyboard covers, the shell mends the page's foot". Only where UIKit's keyboard guide still has the keyboard's true top: `lift` is the page's foot less that guide's top. In the one shortfall on file after a note's keyboard (iOS 26.2) the guide was 52 short as well, so the shell mended nothing (`MobileEditorTextView.swift:1007` to `1012`; §10.22 says it too), and "left so" is in the test's line for that case. The second sentence is the pass's own rewording |

**SUSPECTED, and older than this run:** `MobileShelfLayoutTests.swift:30`, in the paragraph commit 5 edited, calls 430 × 932 "an iPhone 16 Pro Max". As far as I know that phone is 440 × 956, and 430 × 932 is the
16 Plus's. The device's own list would settle it. Nothing asserted there turns on the name.

#### 1 · The test (`fab6166f1`, with `f7224be80`)

- **What Piece A asks and no more: yes.** One launch; an ordinary tap and its way back (124 to 128); New Note, the keyboard standing, Back (130, 192 to 206); the tap (132). One file under `App/`, no line of the app, of the
  shared case or of the two older tests; `faults(ofTheRise:)` is not in the diff.
- **The right rise: yes.** `up` is read from `rise`, the record of the "after-note" tap, from its caret on (134), and only `up` is judged (137). `tapAndRead` holds the record to that one tap. The mend's line takes the two rises in the order it
  prints them.
- **Can it pass when it should fail?** Not that I could trace. A box that opens in the longer room and is then cut gives a height above the one it settles at, or a fall: both are faults. A box open at the caret gives the whole page's height first, a
  fault. One that never opens is a fault. The one green that is not a clean bill is a page left short and never mended, and ruling 1 reads the printed line for that: which is why finding 1 is a minor and not a nit.
- **The premises: yes.** The two it adds say PREMISE, as do the ones it inherits from the class; the shared case's two say INCONCLUSIVE, by ruling 2.
- **The line, input by input:**

| The inputs | It says | True of them? |
|---|---|---|
| Any of the six heights missing | NOT TOLD: the probe is missing a height | Yes |
| The two keyboards' tops differ | NOT TOLD: the two keyboards do not stand alike | Yes |
| The page given more than 2 less (`f7224be80`) | NOT TOLD: the page was given N less than on the ordinary rise | Yes |
| The page alike within 2, the box alike | NOT SEEN: … the keyboard's whole room | Yes if the ordinary rise had it. On the run read it did: 484 is what is left of the page above a top at 546 |
| The page alike within 2, the box not | The same | Not known to be: finding 2 (a) |
| The page more than 2 longer, the box alike | SEEN: … its room was changed again | Yes while the box follows the room; **no at the floor: finding 1** |
| The page longer, the box higher by all that the longer room gives | NOT SEEN: … was left so | Yes |
| The page longer, the box in between or lower | The same | No: finding 2 (b) |

#### 2 · The log reader (`edea82d47`)

1. A doubled "asks" or "starts" spoils its tap: made (119 to 136). They are counted over the whole tap, within its 1.4 s and before the next touch, so a start before the announcement counts. The announcement's and the standing's own check gives the
   same taps and the same words as before.
2. Contacts' taps after a sheet or an alert, in a timed turn: made (277 to 280), from the sheets line on and in that run alone. It does the same for Settings, which the brief did not name; Settings stands in Contacts' place, and §10.22 says so.
3. A `--load` name no run has: stops before the log is read (208 to 210).
4. The new line: made (356 to 364), with the numbers and no verdict. It is left out when check 8 has failed.
5. `LEAN`'s comment: right against the clip's lines on file (ours 67, 66, 66, 64, 65; Contacts' 51, 55, 56; Settings' 52, 52, 53). The number itself is unchanged.

- **Nothing else it counts has changed.** The one line more is `check 5`, which ruling 5 accepts. Its `on-file` reading now prints the doubled lines where it printed "whole"; that column decides nothing.
- **No tap is dropped or counted for another reason.** The only new reasons are 1 and 2, and no old reason went.
- **It parses what the tests print: yes,** against the class at `9560634e4^`: the tap's line (its lines 181 to 193: number, field, kind, `epoch`, `bundle`, and for our fields `announced` and `up`, "none" included) and the sheets line (256), whose third
  number, the system's alerts, the reader counts too, as it did.

#### 3 · The removal (`9560634e4`): nothing found

- **Nothing that `e781300f1` added under `App/` survives,** so there is no survivor to name: the class's file is gone, and `git diff e781300f1^ 9560634e4` on the probe and the tap suite is empty.
- **Nothing that stays was changed:** no other file under `App/` is in the commit.
- **No name is left** in a tracked file outside `notes/`: the class, `TapBareField`, `bareField…`, `bare-field`, `VM296_`, `VM296-KEY`, "bare field" and the test's own name, searched over the whole tree.

#### 4 · The comment pass (`07a56b365`, `5bc13c95a`, `ff0475b7d`)

**The proof, run by me at `34538fb1f`:** "comment-only: NO — 2 of 11 changed file(s) not comment-only: …/MobileTapProbe.swift, …/MobileCaptureBoxRiseUITests.swift", the two that are code by ruling, and no other. At `ff0475b7d` it says YES
for 10 files and at `db9d4a107` YES for 11, line for line as §10.25 has it.

- **True of the code beside it?** Every changed comment was read in its file. All are, but for findings 3, 4, 5 and 9.
- **Every pointer opened.** Right: QUESTIONS #191 and #194; P-47-6 (`notes/QUESTIONS.md`); C-4a-2 (the same); R-260-11; R-47-1; R-pre13u-1; SW-1 and SW-5; VM-225; VM-273; A5-1, A5-3, A5-7, A5-8, R26 and R27 (`notes/plans/mobile-round-2.md` §11, §40,
  §41); `vm-296-open-trace.md`, whose candidates are its §7; and every identifier in backticks, each found (`wait`, `file()`, `adopt`, `ownsTheWholeNote`, `MobileStarredView`, `deleteBookPresented`,
  `theWritingFloorIsAGuaranteeInEveryShelfState`, `MobileKeyboardFloor`). **P-296-F2 and P-296-F3 are found in this record only** (§10.9's rulings 3 and 4): `notes/QUESTIONS.md` gets them at the merge, which is still owed.
- **The wait:** no comment in the ten files says that it is the system's, iOS's or the keyboard's own. **The after-a-note test:** none calls it a pin, or red on the old tree. The nearest is the rise suite's header (11 to 13), "that first height is
  what this is red on", said of the class's rule and before that test is named.
- **What the comment rule still puts out, left in the nine files:** no date, no words of hers in quotes, no batch, round, finding or status word, no section number of this record, no tombstone, no claim about the Mac. More than one ruling id stands in some
  comments, by ruling 5.
- **Each removal of two lines or more, net,** and whether anything necessary went:

| File, at the line that stands now | What went | Necessary? |
|---|---|---|
| `MobileCaptureBoxOpenUITests` 9 | The section numbers of two records | No |
| `MobileQuickNote` 277 | The pattern's name, borrowed from the Mac's pad | No |
| 322 | Why a belt is kept, said a second time | No; the first reason stands |
| 332 | "Deliberately local, not hoisted": the Mac has no such surface, and where the function would move | No; a claim with no pin, and a plan |
| 662 | That the box is the likeliest first write | No |
| 895 | The ownership argument | No; it stands whole at `ownsTheWholeNote`, which is named |
| 1032 and 1040 | The Mac shelf's opposite rule; "collapse only when empty" as the other arm | No; the arm is QUESTIONS #194, now named |
| 1138 | Who asks for the two shapes | No; it was false |
| 1164 | "a tap anywhere lands the caret" | No; the measured note on the height stays |
| `MobileShelfLayout` 8 and 23 | Her R27 words; the earlier reading; the keyboard opt-out's history | No; why the shelf does not opt out stands at 15 to 21 |
| 54, 86, 116, 155 | Her words; what the metrics came from; an old provisional; the starred rows' parameter | No |
| `MobileShelfView` 5, 10, 16, 26, 38 | The header's history; who had the cursor before; the Library's field as a precedent; the star's message slot | No |
| 63 and 362 | Two tombstones: the Trash's second door, the starred section | No |
| **163** | **Why a computed `Binding` is out** | **Yes, in part: finding 6** |
| 207, 248, 255, 298, 321 | Her words, batch ids, the retired Pin door | No; for 207 see finding 4 |

No oracle explanation and no measured note was removed or weakened: the three in `MobileQuickNote` (the held restore, the caret after it, the field's height) and the one in `MobileShelfView` (the row's 17 points) stand as they were.

#### 5, 6 and 7 · The three small commits

- **`db9d4a107`: nothing found.** Both sentences are true. `HostedSurface` makes its window from a frame alone, and `MobileShelfOpeningTests` listens for a keyboard in the same window, with the real field holding the caret in one of its tests, and fails on
  one. A software keyboard does rise in the UI tests, whose readings are on file. The two files that still have the wide sentence are the two that ruling 6 names, and no third.
- **`c2a2fbb0f`: nothing found.** At its parent, `fromCaret` is read by nothing, `count(_:_:)` by `fromCaret` alone, `moment(_:)` by nothing; the only reader of a snapshot in a test takes `.runs`, and the UI tests read the JSON through a type of their
  own. `Stage`, `Moment` and `counts` are still read. Twelve lines, no other.
- **`f7224be80`: nothing found.** Two lines, the branch and its sentence, in the place and the words of ruling 7. The judged rule, the premises and the other branches are as they were.

#### The merge, and §10.25's claims

- **The merge:** `git diff` of `9d17c8760` against its first parent names no file under `VariorumMobile/`, `VariorumMobileTests/` or `VariorumMobileUITests/`. It does change `App/Variorum/Shared/SyncSession.swift`, which the phone compiles: main's.
- **The commits** exist, in the order and at the times given, and hold what §10.25 says; no trailer on any.
- **The logs** on disk end `** TEST BUILD SUCCEEDED **`, at 05:46:24, 05:56:13, 05:56:38, 05:58:57 and 05:59:23, as quoted; the UI build's last log has the "Removed stale file … PlugIns" line.
- **The four products' hashes,** taken again now, are the last table's: `24d507b82c0c6df6`, `45d0ed1c6e1493a4`, `3471700cce509494`, `9e87e08ef3940599`. The run files' counts are as given.
- **No line under `App/` changed after `f7224be80`,** and none of the app's, of `Shared/`, of the hosted tests or of `Sources/` after `c2a2fbb0f`. So the products are the branch's code.
- **The gate's counts:** 5 and 8 hosted tests, three cases in the one named, and nine UI tests in seven classes. All as given, but for finding 8's sentence.

### 10.28 The merge gate, turn 1 — the whole phone target and the speed leg: the runner (a fresh session; it runs and records; it builds nothing and changes no line of code)

**You are the runner of the first turn of the merge gate of the run VM-296.** One session. Work only in
`~/dev/variorum-vm-296` on the branch `vm-296-capture-box-lags`. You run the whole phone test target once on a
simulator, then one gated suite in a host of its own, and record what each printed. You build nothing, you change
no line of code or of a test, and you judge nothing: whether the gate is green is the orchestrator's reading.

**Read first, yourself, in this order:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2; in §7 the bullet
"The stage holder's terms at the eleventh lead's takeover", the bullet "This run's device is written" and
"Environment traps"; §10.25's "Ruling 7, and the last builds" and "For the gate"; this section whole;
`notes/SessionResiliencyProtocol.md`; the usage at the head of `Tools/hosted-run`. No more of this record than
that: it is very long, and nothing else in it is yours.

**The session's two stops.**
1. **"Read in, ready for the claim line."** Do part A (reading only). Boot nothing and run nothing. Report in at
   most 10 lines: the tip, the two hashes beside those part A names, the device's state, anything in this section
   you could not carry out as written. Then end your turn.
2. **The turn.** You are resumed with one message that holds the claim's end time. The claim `vm-296-capture` is
   then already held, by the orchestrator: you never claim and never renew (the orchestrator holds the one renewal
   the stage holder approved). Do part B as written, then part C.

**The device.** This run's own iPhone 17 Pro with iOS 26.2 (23C54), named `vm-296-gate-ios26`, created for this
turn and never booted before it: main's baseline was measured on that system. Its id is read from the untracked
file part A names and is written `<simulator-udid>` in everything committed. This run's other device (iOS 27.0)
is not touched in this turn.

**What is expected** (the orchestrator's enumeration against main, held beside main's last whole phone run, "Test
run with 1346 tests in 243 suites passed after 950.124 seconds with 6 known issues.", executed 1333, expected
failures 3, skipped 13):

| Run | Expected |
|---|---|
| The whole phone target | "Test run with **1359** tests in **245** suites passed … with **6** known issues"; executed **1346**, failed 0, skipped **13** (all of `MobileHerPathsPerfTests`, by its own mark); the six known issues two each in `anEmptyAccessibilityTreeIsDiagnosedRatherThanReadAsAnAbsentDoor`, `noFilterDoorIsShrunkToFitEvenAtDisplayZoom`, `theRealLibrarysRowFitsWithoutShrinkingAtDisplayZoom`; this run's two suites among those that passed ("Shelf layout — the box opens once: the rule", 5 tests; "Shelf layout — the box opens once: the rendered shelf", 8 tests). `hosted-run`: "VERDICT: GREEN (0)" |
| The speed leg | 13 tests in 1 suite passed, none skipped. `hosted-run`: "VERDICT: GREEN (0)" |

`--expect-at-least` takes the EXECUTED number, 1346, never the 1359.

#### A, before the claim (reading only)

From `App/Variorum/` in this worktree.

```sh
git -C ../.. status --porcelain; git -C ../.. rev-parse --short HEAD         # nothing; then the tip you were given
B=DerivedData/vm-296-s/Build/Products/Debug-iphonesimulator
shasum -a 256 $B/VariorumMobile.app/VariorumMobile.debug.dylib \
  $B/VariorumMobile.app/PlugIns/VariorumMobileTests.xctest/VariorumMobileTests | cut -c1-16   # 24d507b82c0c6df6, then 3471700cce509494
XH=DerivedData/vm-296-s/Build/Products/VariorumMobile_VariorumMobile_iphonesimulator27.1-arm64.xctestrun
grep -c '/Users/' "$XH"; grep -c '__TESTROOT__' "$XH"                          # 0; then more than 0
UDID=$(cat DerivedData/vm-296-s-evidence/simulator-udid-ios26.txt)
xcrun simctl list devices | grep -c "$UDID) (Shutdown)"                        # 1
xcrun simctl list devices | grep -c '(Booted)'                                 # how many are booted on the machine, as a fact for the report
ls DerivedData/vm-296-s-evidence | grep '^gate-'                               # nothing: hosted-run refuses a used folder
```

#### B, under the claim

Each step's shell begins with this block.

```sh
UDID=$(cat DerivedData/vm-296-s-evidence/simulator-udid-ios26.txt);  DEST="platform=iOS Simulator,id=$UDID"
XH=DerivedData/vm-296-s/Build/Products/VariorumMobile_VariorumMobile_iphonesimulator27.1-arm64.xctestrun
E=DerivedData/vm-296-s-evidence
left() { local e=$(sed -n 's/^EXPIRES_EPOCH=//p' ~/.variorum/stage.d/claim); grep -c 'WHO=vm-296-capture' ~/.variorum/stage.d/claim; echo "$(( (e - $(date +%s)) / 60 )) minutes left"; }
```

`left` prints 1 while the claim is this run's, then the minutes left. A 0 in its first line before any step: the
claim is not this run's; start nothing, shut down what you booted, report.

```sh
# 1 — first boot, the intelligence daemon off, settle six minutes (about 7 min)
date; left
xcrun simctl boot "$UDID" && xcrun simctl bootstatus "$UDID" -b
xcrun simctl spawn "$UDID" launchctl disable system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" launchctl bootout system/com.apple.intelligencetasksd     # an error here means it was not running
sleep 180                  # twice, each in a call of its own
sleep 180; uptime; left

# 2 — the whole phone target (950 s on file, about 16 min). Start it only with 19 minutes or more left.
#     It outlasts one shell call: started in the background into a file, then waited for in the foreground
date; left
( nohup ../../Tools/hosted-run --whole --evidence $E/gate-phone --expect-at-least 1346 \
    -- xcodebuild test-without-building -xctestrun "$XH" -destination "$DEST" > $E/gate-phone.out 2>&1 & )
#     the wait, in calls of under nine minutes, again until result.txt is there (it is written last):
until [ -f $E/gate-phone/result.txt ] || [ $SECONDS -gt 520 ]; do sleep 5; done; ls $E/gate-phone/result.txt; tail -2 $E/gate-phone.out; left

# 3 — the speed leg, in a host of its own (no time on file; reckoned at about 2 min). Start it only with 6 minutes
#     or more left. With fewer: do not start it, say so in the report, go to step 4; it then rides turn 2
date; left
( TEST_RUNNER_VM66_PERF=1 nohup ../../Tools/hosted-run --targeted --evidence $E/gate-speed --expect-at-least 13 \
    -- xcodebuild test-without-building -xctestrun "$XH" -destination "$DEST" \
       -only-testing:VariorumMobileTests/MobileHerPathsPerfTests > $E/gate-speed.out 2>&1 & )
until [ -f $E/gate-speed/result.txt ] || [ $SECONDS -gt 520 ]; do sleep 5; done; ls $E/gate-speed/result.txt; tail -2 $E/gate-speed.out; left

# 4 — down, then the release, and its time noted
xcrun simctl shutdown "$UDID"
(cd ~/dev/variorum && Tools/stage release --who vm-296-capture); date
```

**The minutes:** 7 + 16 + 2 + 1 = **about 26 of 35.** Neither run takes `--claim`: each is followed by another
stage act, so the release is step 4's.

**Halts.** An outcome is never a reason for a second run.
- **"ZERO EXECUTED (2)" at step 2:** the stage holder allows one fresh boot and one retry inside the same claim if
  it fits. It fits only if 26 minutes or more are left at that moment: then shut the device down, do step 1 again
  and step 2 once more into `$E/gate-phone-2`. Otherwise shut down, release, report.
- **"RED (1)" or "HOST CRASH (3)" at step 2:** as read; not run again. Step 3 still runs if its minutes are there.
- **Any refusal by `hosted-run` before a run starts (exit 70 to 73):** its words whole into the report; correct
  nothing yourself beyond a mistyped path; shut down, release, report.
- **The claim's end reached while step 2's run is still working:** a run that is working is never stopped. Let it
  finish, start nothing after it, shut down, release, and say so first in the report.
- **A prompt on the Mac:** nobody answers it; the turn ends and the orchestrator is told.
- **A file that changes under you that you did not change:** write nothing, report, stop.

#### C, after the release (no stage needed)

```sh
E=DerivedData/vm-296-s-evidence
for r in gate-phone gate-speed; do echo "== $r"; cat $E/$r/result.txt; grep -E '^(START|END|start|end)' $E/$r/meta.txt | head -6; done
L=$E/gate-phone/console.log;  S=$E/gate-speed/console.log
grep -hE 'Test run with [0-9]+ tests? in [0-9]+ suites?' $L | tail -1
grep -hE 'Suite "?Shelf layout — the box opens once' $L                        # this run's two suites, each started and each with its end
grep -hE 'known issue' $L | grep -oE '(Test|test) [A-Za-z0-9_]+\(\)' | sort | uniq -c   # the known issues, by test
grep -hE 'skipped' $L | grep -oE 'Suite "[^"]*"|Test [A-Za-z0-9_]+\(\)' | sort | uniq -c | head -20
grep -hE '✘|error:|failed after|Crash|crash' $L | grep -v 'known issue' | head -40       # anything red, its words whole
grep -hE 'Test run with [0-9]+ tests? in [0-9]+ suites?' $S | tail -1; grep -hcE 'skipped' $S
```

These `grep`s have not been tried on a whole run's log: where one finds nothing, say so and find the lines by
reading `result.txt` and the log's end; every line you give is word for word.

**What you write:** one section at the end of this one, directly above "## 11. Ledger", headed
"#### Turn 1's readings (2026-12-25)": the claim's end as you were given it, each run's start and end, the
release's time; the device (iPhone 17 Pro, iOS 26.2 (23C54), `<simulator-udid>`) and the tip; for each run its
own result line and `result.txt`'s verdict and counts, each word for word; this run's two suites, each with its
line; the known issues by test with their counts; what was skipped, by suite; any failure's words whole; whether
the speed leg ran, and if not, why. No sentence on what any of it means. One commit by path (`Part of VM-79`),
pushed.

**Builds, tests and the screen.** The two `test-without-building` runs of part B are the only things you run on a
simulator, and only under the claim. No build of any kind, no `xcodebuild test`, no second simulator, no Debug
launch, no debugger, nothing that makes macOS ask for a password. Never the installed app's folder path spelled out
in a command line: bracket a letter of it.

**The checkpoint rules, restated.** Record before you report. Commit by path and push after the commit (the
pre-push guard runs and is never bypassed); never `git add -A`; no commit trailer; never `git checkout` over
uncommitted work. Never end your turn while a run of yours is still going: wait for `result.txt` in the
foreground, call after call. No subagent. The repo is public: nothing you commit names a session, and the device
is `<simulator-udid>` in everything committed.

**Report back (stop 2), in at most 20 lines:** the claim's end as you were given it and the release's time; for
each run its own result line and `hosted-run`'s verdict, word for word; executed, failed and skipped; the known
issues by test; this run's two suites; any failure first; your commit. "Run" and "recorded" are the words for what
you did: "tested" is the orchestrator's word once it has read the lines.

#### Turn 1's readings (2026-12-25)

**The speed leg was not run.** Step 2's verdict was "ZERO EXECUTED (2)" with 9 minutes of the claim left. The halt for that verdict asks for 26 minutes or more for a retry and otherwise says shut
down, release, report; so there was no retry and no step 3.

- **The claim:** given as held since 07:30:51 and ending at 08:05:51. Released at 07:56:16 ("STAGE RELEASED (was 'vm-296-capture')"). No renewal was used.
- **The device:** iPhone 17 Pro, iOS 26.2 (23C54), `<simulator-udid>`, its first boot. **The tip:** `985ac1175`, the tree clean at the start and at the end.
- **The settle:** boot and "Finished" 07:31:04 to 07:31:28; the daemon's `disable` and `bootout` both exit 0; two sleeps of 180 s, ended 07:37:31.
- **The load:** before step 2 "load averages: 2.74 7.77 6.66"; after it "load averages: 6.91 4.80 4.72". `meta.txt`: "other builds at the start: none".

| Run | Start | End | Its own result line | `hosted-run`'s verdict |
|---|---|---|---|---|
| The whole phone target (`gate-phone`) | 07:37:36.653 | 07:55:58.942 (the result line stands at 07:53:43 in the log) | "Test run with 1359 tests in 245 suites passed after 958.197 seconds with 6 known issues." | "VERDICT: ZERO EXECUTED (2) - 1344 test(s) executed over 1 run(s)" |
| The speed leg (`gate-speed`) | not started | | | |

**`result.txt`, its lines word for word** (the folder's path left out):

```
the command's exit: 143 (STOPPED BY hosted-run AFTER ITS VERDICT)
HANG AFTER THE VERDICT (VX-1313): the run's verdict line had stood 129.5 s and for the last 121.2 s the run wrote nothing and used no CPU; xcodebuild (pid 23371) was sampled into hang-23371.sample, then stopped; the verdict below is read from the console log
suites: named 0 · the log's Swift Testing suite starts 243 · its XCTest suite starts 0
  executed 1344 (passed 1344, failed 0, expected failures 0) - skipped 0 - from the console log (distinct names; may undercount)
  note - the bundle's test tree could not be read (Error: Failed to create a new result bundle reader, underlying error: Info.plist at …/gate-phone/result.xcresult/Info.plist does not exist, the result bundle )
  note - the bundle's summary could not be read (the same error)
  ZERO EXECUTED - 1344 executed in all, under the expected 1346
VERDICT: ZERO EXECUTED (2) - 1344 test(s) executed over 1 run(s)
hosted-run exit: 2
```

**Counted from the console log by `grep`, beside the script's count:**

- 1346 lines of a test started and 1346 of a test passed; 1344 different names. Two names start twice, each in two suites, and all four passed: `nothingSeededIsJournalShaped()` (in
  `MobilePerfWalkTests.swift` and `MobileTutorialWalkTests.swift`) and `thePlanStaysCheapAtTwentyThousandBlocks()` (in `MobileCrossBlockEditTests.swift` and `MobileWholeBlockDeleteTests.swift`).
- 244 suites started, 244 passed, 1 skipped.
- Failures: none found. No line has the failure mark "✘" and none says "failed after". `meta.txt`: restarts 0, new crash reports 0, Problem Reporter none.
- The log's last line is "** BUILD INTERRUPTED **".

**This run's two suites:**

```
✔ Suite "Shelf layout — the box opens once: the rule" passed after 0.028 seconds.
✔ Suite "Shelf layout — the box opens once: the rendered shelf" passed after 16.266 seconds.
```

**The known issues, by test, six in all:** `noFilterDoorIsShrunkToFitEvenAtDisplayZoom()` 2, `theRealLibrarysRowFitsWithoutShrinkingAtDisplayZoom()` 2,
`anEmptyAccessibilityTreeIsDiagnosedRatherThanReadAsAnAbsentDoor()` 2. Each of the three "passed … with 2 known issues". (Part C's `grep` prints 3 for each, since it counts that line too.)

**Skipped, by suite:** 13 tests, all of the one suite "VM-66 — the speed tests run her paths (VM-65's timing layer, read; gated: TEST_RUNNER_VM66_PERF=1 — it runs alone)".

#### The architect's reading of turn 1 (2026-12-25, 07:58)

Checked first against the files, since a finished session's claims are verified and not trusted: `result.txt` and
the console log were read by the orchestrator itself, and its own count of the log agrees with the runner's.

1. **TESTED, once, on iOS 26.2: the whole phone target passed by the run's own line,** "Test run with 1359 tests in
   245 suites passed after 958.197 seconds with 6 known issues.", the line predicted from main's baseline and this
   run's 13 tests in 2 suites. By the log's own lines 1346 tests passed, none failed and 13 were skipped (the gated
   speed suite, each by its own mark): every enumerated test has its line. The six known issues are main's, two
   each in the three tests main's baseline names. This run's two suites passed.
2. **The tool's verdict as run was not green and is not called so:** "VERDICT: ZERO EXECUTED (2) - 1344 test(s)
   executed over 1 run(s)". Its mechanism, traced: xcodebuild hung after its verdict line and `hosted-run` stopped
   it by its rule, so the result bundle was never finished; `assert-tests-ran` then counted the console log by
   distinct test names; two names are each used in two suites (`nothingSeededIsJournalShaped()` in
   `MobilePerfWalkTests` and `MobileTutorialWalkTests`; `thePlanStaysCheapAtTwentyThousandBlocks()` in
   `MobileCrossBlockEditTests` and `MobileWholeBlockDeleteTests`), all four passed, so 1346 lines are 1344 names.
   None of the four is in a file this run changes. The same log read again by the tool at 1344, no test run again:
   "VERDICT: GREEN (0) - 1344 test(s) executed over 1 run(s)" (kept beside the run as
   `gate-phone-reread-1344.txt`).
3. **This run asks for no second whole run:** no test is without a line, and a second run could add nothing about
   the code. Whether the gate wants the tool's own green from a readable bundle was put to the stage holder with
   these lines at 07:58; its answer is recorded under this list when it comes.
4. **The speed leg did not run, by this brief's fault:** its halt for a ZERO EXECUTED verdict sent the runner to
   shut down with 9 minutes left, where the leg's own floor of 6 was met. It rides turn 2 (§10.29), whose halts
   are mended.
5. **A ticket at the close** (Tests & tooling): the console-log count takes two tests of one name in two suites
   for one, so a whole run whose bundle is lost reads ZERO EXECUTED though every test passed.
6. **The run's folder is kept:** `gate-phone`, with the hang's sample, goes to the main checkout's ignored
   `App/Variorum/DerivedData/vm-296-evidence/` at the close and stays until that ticket closes
   (`notes/KnownFlakes.md`, "Where a kept red log lives").

**The stage holder's word on it (2026-12-25, recorded 07:59).** The turn stands and no second whole run is asked
for. It read the console log itself: the run's own line; 1346 lines of single tests passed under 1344 distinct
names, the two doubled ones as named above; no test and no suite failed; 13 skipped, all of the gated speed
suite; no restart and no new crash report. **The gate line quotes both and hides neither:** the run's own line,
then the tool's verdict as run, ZERO EXECUTED (2) at 1344 of 1346, with its reason (the hang after the verdict,
the bundle never finished, two tests of one name counted as one) and the count from the log (1346 passed, 0
failed, 13 skipped). The second reading at 1344 is an explanation and never the gate's verdict. A sighting line
goes on VX-1313 the same day with the sample's path; the evidence folder is kept until that ticket closes; the
ticket for the count is filed now and not at the close, so that another run's gate can cite it. For turn 2: 40
minutes at about 9:10, the speed leg at its end on the same device, nothing building beside it; a red or a crash
ends the turn, a hang after a green line of the run's own does not.

### 10.29 The merge gate, turn 2 — this run's UI classes, then the speed leg: the runner (a fresh session; it runs and records; it builds nothing and changes no line of code)

**You are the runner of the second turn of the merge gate of the run VM-296.** One session. Work only in
`~/dev/variorum-vm-296` on the branch `vm-296-capture-box-lags`. You run seven UI tests in five classes on this
run's simulator, in four runs, then the gated speed suite in a host of its own (it did not run in turn 1), and record what each printed. You build nothing, you change no line of code or of a
test, and you judge nothing: whether the gate is green is the orchestrator's reading.

**Read first, yourself, in this order:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2; in §7 the bullet
"The stage holder's terms at the eleventh lead's takeover", the bullet "This run's device is written" and
"Environment traps"; §10.25's "Ruling 7, and the last builds" and "For the gate"; §14.4's row 1 (how the rise
class's line on the shell's mend is read); this section whole; `notes/SessionResiliencyProtocol.md`; the usage at
the head of `Tools/hosted-run`. No more of this record than that: it is very long, and nothing else in it is yours.

**The session's two stops.**
1. **"Read in, ready for the claim line."** Do part A (reading only). Boot nothing and run nothing. Report in at
   most 10 lines: the tip, the two hashes beside those part A names, the device's state, anything in this section
   you could not carry out as written. Then end your turn.
2. **The turn.** You are resumed with one message that holds the claim's end time. The claim `vm-296-capture` is
   then already held, by the orchestrator: you never claim and never renew. Do part B as written, then part C.

**The device** is this run's own iPhone with iOS 27.0, named `vm-296-capture`; its id is read from the untracked
file part A names and is written `<simulator-udid>` in everything committed. The device made for turn 1 is not
touched in this turn.

**What is expected.** Every test GREEN; `hosted-run` says "VERDICT: GREEN (0)" five times.

| Run | Classes | Tests | On file |
|---|---|---|---|
| `gate-ui-rise` | `MobileCaptureBoxRiseUITests` | 3 | about 3.5 min; green on the fix in every turn on file |
| `gate-ui-tap` | `MobileCaptureBoxTapUITests`, `MobileLibrarySearchTapUITests` | 2 | about 6 min for the first; no time on file for the second, reckoned at 1 |
| `gate-ui-open` | `MobileCaptureBoxOpenUITests` | 1 | about 7 min |
| `gate-ui-launch` | `MobileLaunchFirstKeyboardUITests` | 1 | about 5 min |
| `gate-speed` | `MobileHerPathsPerfTests` (hosted, `TEST_RUNNER_VM66_PERF=1`) | 13, none skipped | no time on file; reckoned at 2 min |

The tap, Open and launch classes were last run before the second pass changed the tap of the case they share
(§10.16; ledger row 19), so this is their first run on the final code. They judge premises and whether a reading
was taken, never a speed; the rise class judges the box's heights by its rule.

#### A, before the claim (reading only)

From `App/Variorum/` in this worktree.

```sh
git -C ../.. status --porcelain; git -C ../.. rev-parse --short HEAD         # nothing; then the tip you were given
B=DerivedData/vm-296-s/Build/Products/Debug-iphonesimulator
shasum -a 256 $B/VariorumMobile.app/VariorumMobile.debug.dylib \
  $B/VariorumMobileUITests-Runner.app/PlugIns/VariorumMobileUITests.xctest/VariorumMobileUITests \
  $B/VariorumMobile.app/PlugIns/VariorumMobileTests.xctest/VariorumMobileTests | cut -c1-16   # 24d507b82c0c6df6, 45d0ed1c6e1493a4, then 3471700cce509494
XQ=DerivedData/vm-296-s/Build/Products/TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64-quiet.xctestrun
grep -c '/Users/' "$XQ"; grep -c 'keepNever' "$XQ"                             # 0; then 1
UDID=$(cat DerivedData/vm-296-s-evidence/simulator-udid.txt)
xcrun simctl list devices | grep -c "$UDID) (Shutdown)"                        # 1
xcrun simctl list devices | grep -c '(Booted)'                                 # how many are booted on the machine, as a fact for the report
ls DerivedData/vm-296-s-evidence | grep -E '^gate-(ui-|speed)'                 # nothing: hosted-run refuses a used folder
```

#### B, under the claim

Each step's shell begins with this block.

```sh
UDID=$(cat DerivedData/vm-296-s-evidence/simulator-udid.txt);  DEST="platform=iOS Simulator,id=$UDID"
XQ=DerivedData/vm-296-s/Build/Products/TK2SpikeUITests_TK2SpikeUITests_iphonesimulator27.1-arm64-quiet.xctestrun
XH=DerivedData/vm-296-s/Build/Products/VariorumMobile_VariorumMobile_iphonesimulator27.1-arm64.xctestrun
E=DerivedData/vm-296-s-evidence
left() { local e=$(sed -n 's/^EXPIRES_EPOCH=//p' ~/.variorum/stage.d/claim); grep -c 'WHO=vm-296-capture' ~/.variorum/stage.d/claim; echo "$(( (e - $(date +%s)) / 60 )) minutes left"; }
run() {       # run <folder> <least> <class>…: one hosted-run, started in the background into a file
  local out=$1 least=$2; shift 2; local only=(); for s in "$@"; do only+=(-only-testing:VariorumMobileUITests/$s); done
  ( nohup ../../Tools/hosted-run --targeted --evidence $E/$out --expect-at-least $least \
      -- xcodebuild test-without-building -xctestrun "$XQ" -destination "$DEST" "${only[@]}" > $E/$out.out 2>&1 & ); }
waitfor() {   # in the foreground, a call of under nine minutes; again, in a call of its own, until result.txt is there
  until [ -f $E/$1/result.txt ] || [ $SECONDS -gt 520 ]; do sleep 5; done; ls $E/$1/result.txt; grep -h '^VERDICT' $E/$1/result.txt; left; }
```

`left` prints 1 while the claim is this run's, then the minutes left. A 0 in its first line before any step: the
claim is not this run's; start nothing, shut down what you booted, report.

```sh
# 1 — boot, quiet the crash-looping daemon, arm accessibility, settle five minutes (5.6 min)
date; left
xcrun simctl boot "$UDID" && xcrun simctl bootstatus "$UDID" -b
xcrun simctl spawn "$UDID" launchctl disable system/com.apple.intelligencetasksd
xcrun simctl spawn "$UDID" launchctl bootout system/com.apple.intelligencetasksd     # an error here means it was not running
xcrun simctl spawn "$UDID" defaults write com.apple.Accessibility ApplicationAccessibilityEnabled -bool true
sleep 150                  # twice, each in a call of its own
sleep 150; uptime; left

# 2 — the rise class, three tests (about 3.5 min). Start it only with 5 minutes or more left
date; uptime; left; run gate-ui-rise 3 MobileCaptureBoxRiseUITests
waitfor gate-ui-rise

# 3 — the tap class and the search's tap (about 7 min). Start it only with 9 minutes or more left
date; uptime; left; run gate-ui-tap 2 MobileCaptureBoxTapUITests MobileLibrarySearchTapUITests
waitfor gate-ui-tap

# 4 — the Open class (about 7 min). Start it only with 9 minutes or more left
date; uptime; left; run gate-ui-open 1 MobileCaptureBoxOpenUITests
waitfor gate-ui-open

# 5 — the launch's first keyboard (about 5 min). Start it only with 7 minutes or more left
date; uptime; left; run gate-ui-launch 1 MobileLaunchFirstKeyboardUITests
waitfor gate-ui-launch

# 6 — the speed leg, hosted, in a host of its own (reckoned at 2 min). Start it only with 6 minutes or more left
date; uptime; left
( TEST_RUNNER_VM66_PERF=1 nohup ../../Tools/hosted-run --targeted --evidence $E/gate-speed --expect-at-least 13 \
    -- xcodebuild test-without-building -xctestrun "$XH" -destination "$DEST" \
       -only-testing:VariorumMobileTests/MobileHerPathsPerfTests > $E/gate-speed.out 2>&1 & )
waitfor gate-speed

# 7 — down, then the release, and its time noted
xcrun simctl shutdown "$UDID"
(cd ~/dev/variorum && Tools/stage release --who vm-296-capture); date
```

**The minutes:** 5.6 + 3.5 + 7 + 7 + 5 + 2 + 0.3 = **about 31;** the claim's length is in the message that
resumes you. No run takes `--claim`: a stage act follows each, so the release is step 7's. A run is started only when the one before it has written its `result.txt`.

**Halts.** An outcome is never a reason for a second run.
- **"RED (1)" or "HOST CRASH (3)" ends the turn** (the stage holder's word of 2026-12-25): record it, start no
  further run, shut down, release, and report it first. A failure that says PREMISE or INCONCLUSIVE is still RED
  by the tool and ends the turn the same way.
- **A hang after a green line of the run's own does not end it** (turn 1's lesson). If a verdict is not GREEN,
  read that folder's `result.txt` first: where it quotes the run's own result line and that line says the run
  passed ("Executed N tests, with 0 failures", or for the speed leg "Test run with 13 tests in 1 suite passed"),
  and the verdict is short only by the tool's own count, record it and go on to the next step.
- **"ZERO EXECUTED (2)" with no test started at all:** one fresh boot (shut down, step 1 again) and that one run
  once more, into the same folder's name with `-2` added, only if the minutes left cover the settle and the run;
  otherwise go on. Once in the turn, not once a run.
- **A step whose minutes are not there:** do not start it; try the next shorter one, then step 7, and name every
  run that did not run. It
  then needs a short place of its own, which the orchestrator asks for.
- **"PREMISE" or "INCONCLUSIVE" in a failure:** that test gave no verdict. As read, word for word; not run again.
  The turn ends with it, as the first bullet says.
- **"THE RISE", "THE WAY BACK" or "THE RISE AFTER A NOTE'S KEYBOARD":** red by the rule. First in the report.
- **Any refusal by `hosted-run` before a run starts (exit 70 to 73):** its words whole; correct nothing beyond a
  mistyped path; shut down, release, report.
- **The claim's end reached while a run is still working:** a run that is working is never stopped. Let it
  finish, start nothing after it, shut down, release, and say so first in the report.
- **A prompt on the Mac:** nobody answers it; the turn ends and the orchestrator is told.
- **A file that changes under you that you did not change:** write nothing, report, stop.

#### C, after the release (no stage needed)

```sh
E=DerivedData/vm-296-s-evidence
for r in gate-ui-rise gate-ui-tap gate-ui-open gate-ui-launch; do L=$E/$r/console.log; echo "== $r"
  grep -hE 'Executed [0-9]+ test' $L | tail -1;  grep -h '^VERDICT' $E/$r/result.txt
  grep -hE '^Test Case .*(passed|failed) \(' $L | sort -u
  grep -hE "THE RISE|THE WAY BACK|INCONCLUSIVE|PREMISE|is not equal to|error:" $L | head -20
done
grep -h "the shell's mend" $E/gate-ui-rise/console.log;  grep -h '|heights|' $E/gate-ui-rise/console.log
S=$E/gate-speed/console.log;  cat $E/gate-speed/result.txt
grep -hE 'Test run with [0-9]+ tests? in [0-9]+ suites?' $S | tail -1;  grep -cE '^.{0,4}Test .* passed after [0-9]' $S;  grep -cE '^.{0,4}Test .* skipped' $S
```

**What you write:** one section at the end of this one, directly above "## 11. Ledger", headed
"#### Turn 2's readings (2026-12-25)": the claim's end as you were given it, each run's start and end with the
load printed before it, the release's time; the device (`<simulator-udid>`, iOS 27.0) and the tip; for each run
its own result line and `hosted-run`'s verdict, word for word; test by test, passed or failed, with a failure's
words whole; the speed leg's own line with its passed and skipped counts; the rise class's line `…|after-note|the shell's mend|…` whole, with the heights printed beside it;
every run that did not run, and why. No sentence on what any of it means. One commit by path (`Part of VM-79`),
pushed.

**Builds, tests and the screen.** The five `test-without-building` runs of part B are the only things you run on a
simulator, and only under the claim. No build of any kind, no `xcodebuild test`, no second simulator, no Debug
launch, no debugger, nothing that makes macOS ask for a password. Never the installed app's folder path spelled out
in a command line: bracket a letter of it.

**The checkpoint rules, restated.** Record before you report. Commit by path and push after the commit (the
pre-push guard runs and is never bypassed); never `git add -A`; no commit trailer; never `git checkout` over
uncommitted work. Never end your turn while a run of yours is still going: wait for `result.txt` in the
foreground, call after call. No subagent. The repo is public: nothing you commit names a session, and the device
is `<simulator-udid>` in everything committed.

**Report back (stop 2), in at most 20 lines:** the claim's end as you were given it and the release's time; for
each run its own result line and `hosted-run`'s verdict, word for word; each test passed or failed; the mend's
line whole; any failure first; any run not run; your commit. "Run" and "recorded" are the words for what you did:
"tested" is the orchestrator's word once it has read the lines.

#### Turn 2's readings (2026-12-25)

**The last run of the turn, the speed leg, is RED: one test of 13 failed.** It was the last run, so no run was left unstarted, and none was run a second time. The four UI runs before it are GREEN by the tool.

**The turn.** The claim `vm-296-capture` was given as held from 08:31:14 for 40 minutes, to end at 09:11:14. The device: `<simulator-udid>`, iOS 27.0. The tip: `9af7a9692`, the tree clean in all five
metas, with no other build and no Variorum instance at any run's start. The boot began at 08:31:29 and the settle ended at 08:36:38; the daemon was not running when it was booted out ("Boot-out failed: 3: No such process").
The device was shut down and the claim released by 09:03:41.

| Run | Start | End | Load before it (1, 5 and 15 minutes) | Minutes left at the start |
|---|---|---|---|---|
| `gate-ui-rise` | 08:36:41 | 08:40:03 | 3.26 11.40 11.07 | 34 |
| `gate-ui-tap` | 08:40:10 | 08:48:55 | 2.25 7.24 9.40 | 31 |
| `gate-ui-open` | 08:49:04 | 08:55:31 | 1.89 3.30 6.20 | 22 |
| `gate-ui-launch` | 08:55:38 | 09:01:09 | 2.73 2.70 4.83 | 15 |
| `gate-speed` | 09:01:14 | 09:03:34 | 2.84 2.41 3.97 | 10 |

**Each run's own result line and `hosted-run`'s verdict:**

| Run | Its own line | The verdict |
|---|---|---|
| `gate-ui-rise` | "Executed 3 tests, with 0 failures (0 unexpected) in 191.866 (191.881) seconds" | "VERDICT: GREEN (0) - 3 test(s) executed over 1 run(s)" |
| `gate-ui-tap` | "Executed 2 tests, with 0 failures (0 unexpected) in 519.490 (519.500) seconds" | "VERDICT: GREEN (0) - 2 test(s) executed over 1 run(s)" |
| `gate-ui-open` | "Executed 1 test, with 0 failures (0 unexpected) in 380.903 (380.911) seconds" | "VERDICT: GREEN (0) - 1 test(s) executed over 1 run(s)" |
| `gate-ui-launch` | "Executed 1 test, with 0 failures (0 unexpected) in 323.644 (323.650) seconds" | "VERDICT: GREEN (0) - 1 test(s) executed over 1 run(s)" |
| `gate-speed` | "Test run with 13 tests in 1 suite failed after 135.534 seconds with 1 issue." | "VERDICT: RED (1) - 13 test(s) executed over 1 run(s)" |

Every command ended by itself: exit 0 for the four UI runs, 65 for the speed leg. No restart in any. New crash reports: 2 since the first run's start, the one its meta names being `AppIntentsLiveEntityService` (08:36:48); 0 in the other four.

**The failure, whole** (`gate-speed`; the test's lines on the Library's row above it, then its own words):

```
VM64-PERF|shell-library-open-to-screen-short|n=5|median=48.25|min=31.73|max=59.87|ms
VM64-PERF|shell-library-editor-builds-per-open-short|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-note-reads-per-open-short|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-open-to-screen-100k|n=5|median=362.43|min=351.64|max=370.48|ms
VM64-PERF|shell-library-editor-builds-per-open-100k|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-note-reads-per-open-100k|n=5|median=2|min=1|max=2|count
✘ Test aLibraryRowOpensItsNoteThroughTheShellsPush() recorded an issue at MobileHerPathsPerfTests.swift:732:17: Expectation failed: reads.allSatisfy { $0 == 1 }
↳ VM-69 (100k): a Library row's open reads the note ONCE — read [1.0, 2.0, 2.0, 2.0, 2.0]
↳ reads.allSatisfy { $0 == 1 } → <not evaluated>
✘ Test aLibraryRowOpensItsNoteThroughTheShellsPush() failed after 21.587 seconds with 1 issue.
```

**Test by test, the UI runs** (`VariorumMobileUITests`):

| Class | Test | |
|---|---|---|
| `MobileCaptureBoxRiseUITests` | `testHerWordsAndTheCaretStandThroughARise` | passed (56.767 seconds) |
| `MobileCaptureBoxRiseUITests` | `testTheBoxOnlyGrowsTowardTheHeightItSettlesAt` | passed (78.087 seconds) |
| `MobileCaptureBoxRiseUITests` | `testTheBoxOpensOnceAfterANotesKeyboard` | passed (57.012 seconds) |
| `MobileCaptureBoxTapUITests` | `testWhatATapSetsOff` | passed (326.486 seconds) |
| `MobileLibrarySearchTapUITests` | `testWhatATapOnTheSearchSetsOff` | passed (193.004 seconds) |
| `MobileCaptureBoxOpenUITests` | `testWhatAnOpenSetsOff` | passed (380.903 seconds) |
| `MobileLaunchFirstKeyboardUITests` | `testALaunchsFirstKeyboard` | passed (323.644 seconds) |

No line of the four logs says THE RISE, THE WAY BACK, INCONCLUSIVE or PREMISE.

**Test by test, the speed leg** (`MobileHerPathsPerfTests`): 12 passed, 1 failed, 0 skipped.

| Test | |
|---|---|
| `aNoteOpensOnTheRealScreenWithItsLiveUpdatesStarted` | passed after 13.383 seconds |
| `theCaptureBoxOpensItsNoteThroughTheShellsPush` | passed after 20.133 seconds |
| `aLibraryRowOpensItsNoteThroughTheShellsPush` | **failed after 21.587 seconds with 1 issue** |
| `typingInTheBoxWakesTheOffScreenLibrary` | passed after 18.772 seconds |
| `typingInANoteOpenedFromTheLibraryLeavesTheLibraryAlone` | passed after 13.296 seconds |
| `ownerAdoptionWithNothingToAdoptIsMeasuredAtFixtureScale` | passed after 0.175 seconds |
| `leavingAnEditedNoteCountsItsSavepointAttempts` | passed after 4.490 seconds |
| `backgroundingWithAnEditedNoteOpenCountsItsSavepointAttempts` | passed after 8.161 seconds |
| `lockingWithAnEditedNoteOpenCountsItsSavepointAttempts` | passed after 2.911 seconds |
| `leavingTheHundredKNoteHoldsTheRunnerOnlyForWhatItOwes` | passed after 10.805 seconds |
| `theBoxsFirstSaveAfterLeavingTheHundredKNote` | passed after 5.795 seconds |
| `theAutosaveRegistryAcrossOpensAndCloses` | passed after 0.772 seconds |
| `oneTypingPauseInTheHundredKNoteIsMeasured` | passed after 15.243 seconds |

**The mend's line, whole, and the heights printed beside it** (`gate-ui-rise`):

```
VM296-TAP|ui|after-note|the shell's mend|NOT SEEN: the system gave the page the keyboard's whole room|the pages were given 484, 484, 484; on the ordinary rise 484, 484, 484|the keyboard's top 546; 546|the box settles at 248; 248
VM296-TAP|ui|ordinary|heights|tap=1|84, 84, 248, 248, 248|settles at 248
VM296-TAP|ui|ordinary-back|heights|tap=1|248, 84, 84, 84, 84|settles at 84
VM296-TAP|ui|after-note|heights|tap=1|84, 84, 84, 84, 248|settles at 248
```

**Done otherwise than part B's text:** the waits were calls of under three minutes, not nine, since the shell here moves a longer call to the background; the first run's wait was moved so, and its result was read from a new call. No run was touched by it.

**The folders,** untracked, under `App/Variorum/DerivedData/vm-296-s-evidence/`: `gate-ui-rise`, `gate-ui-tap`, `gate-ui-open`, `gate-ui-launch`, `gate-speed`, each with its `console.log`, `meta.txt`, `result.xcresult` and `result.txt`.

#### The architect's reading of turn 2 (2026-12-25, 09:06)

Checked first against the files: each run's `result.txt` and the speed leg's console log were read by the
orchestrator itself, and agree with the runner's lines.

1. **TESTED, once, on iOS 27.0: this run's seven UI tests are green,** four runs, each "VERDICT: GREEN (0)" by the
   tool, with nothing building beside them. The tap, Open and launch classes ran on the final code for the first
   time (ledger row 19). Finding 1's test is green a second time, its line again "NOT SEEN: the system gave the
   page the keyboard's whole room" with the pages level at 484: read as §10.21's ruling 20 reads it, a second run
   on a simulator, never walked.
2. **THE SPEED LEG IS RED, AND THE GATE IS NOT GREEN.** "Test run with 13 tests in 1 suite failed after 135.534
   seconds with 1 issue."; "VERDICT: RED (1) - 13 test(s) executed over 1 run(s)"; 12 passed, 1 failed, none
   skipped. The one is `aLibraryRowOpensItsNoteThroughTheShellsPush()`: "Expectation failed: reads.allSatisfy { $0 == 1 }", "VM-69 (100k): a Library row's open reads the
   note ONCE — read [1.0, 2.0, 2.0, 2.0, 2.0]". In
   the same test the short note read once every time and one editor was built per open for both notes. The test
   is on no flake list, so it is a red (the skill's "Reading a gate"), and no ready line goes out.
3. **What is not known.** Whether main reads the 100k note twice on this system: no run of this leg on main is on
   file since 2026-11-19, and the last merge's gate did not carry it. Whether this run's tree reads once on iOS
   26.2, where main's baseline stands and where the leg was placed: it ran on iOS 27.0 only because turn 1 lost
   it (§10.28, the reading's item 4).
4. **A trace by reading, which is not proof.** The count is of `noteProjectionLoad` and `noteProjectionFetch`,
   kept in `Shared/AppTiming.swift`, a file this run does not change. On the test's road this run's lines are
   the measuring probe's calls alone: three in `MobileShellView.swift`'s bodies, one in `MobileLibraryView.swift`,
   two in `MobileTiming.swift` inside `#if DEBUG`. Each returns at `guard isOn`; the probe is turned on only by a
   launch key the UI tests set, and the leg's log holds none of its lines. So by reading the red should not be
   this run's; the gate's rule asks for more than a reading where the run's own lines stand on the test's road.
5. **What settles it,** put to the stage holder at 09:06 with the lines: (a) the same suite alone on this run's
   iOS 26.2 device, about 12 minutes with the boot and the settle; (b) the same suite on MAIN's code on the iOS
   27.0 device, which needs main's hosted products built once. Red on main too: it is main's own, with a ticket
   and a named gate line, and whether a merge may pass it is the stage holder's word. Green on main: it is this
   run's, and nothing merges until it is traced; the cheapest cut is then a scratch build without the four probe
   lines of the shell's and the Library's bodies, and the wave's coordinator is told before a line of the shell's
   file is changed.
6. **The iOS 26.2 device is kept,** not deleted, for (a).
7. **Kept beside turn 1's folder** in the main checkout's ignored `App/Variorum/DerivedData/vm-296-evidence/`:
   `gate-speed`, the red's log, until its ticket closes or the red is shown not to be a failure.
8. **Done in this seat beside the gate.** VX-1473 was filed at about 08:05 at the stage holder's word and not at
   the close, with a sighting line on VX-1313 (Done) naming the hang's sample. **The phone's Release compile is
   done** (08:01:41 to 08:04:13, on `9af7a9692`, at the stage holder's yes; the command of 2026-12-24's log with
   `nice -n 10`): "** BUILD SUCCEEDED **", 0 errors, 21 warnings in the log and none in a file this run touches;
   the measuring probe is not in the Release binary (0 occurrences each of `VARIORUM_TAP_PROBE`, `VM296-TAP`,
   `MobileTapProbe` and `MobileTapSnapshot`). Its build folder was removed at 08:22 at the stage holder's word,
   its log kept as `vm-296-s-evidence/release-compile-2026-12-25.log`. If the red's trace changes a code line, the
   compile and every leg of the gate are owed again.

### 10.30 The merge gate, the settling turn — the speed leg read three ways: the runner (a fresh session; it runs and records; it builds nothing and changes no line of code)

**You are the runner of the settling turn of the merge gate of the run VM-296.** One session. Work only in
`~/dev/variorum-vm-296` (branch `vm-296-capture-box-lags`), from `App/Variorum/`. You make three test runs, record
them and stop. You build nothing, change no file under `App/`, `Sources/` or `Tools/`, and judge nothing: what each
outcome means is written below, before the runs, and the reading is the orchestrator's.

**Read first, yourself, in this order:** `CLAUDE.md`; this file's FOR A LATER READER, §1, §2; in §7 the bullets "No
debugger…", "The stage holder's terms at the twelfth lead's takeover", "This run's device is written…" and
"Environment traps"; `notes/SessionResiliencyProtocol.md`, its checkpoint protocol; in §10.29, "B, under the claim"
(its opening block and its Halts) and "The architect's reading of turn 2"; this section. No more of this record: it
is very long.

**Why this turn.** The gate's speed leg (`MobileHerPathsPerfTests`, 13 tests, behind `TEST_RUNNER_VM66_PERF=1`) has
run once, on iOS 27.0, and is red by one test, `aLibraryRowOpensItsNoteThroughTheShellsPush()`: "VM-69 (100k): a
Library row's open reads the note ONCE — read [1.0, 2.0, 2.0, 2.0, 2.0]". It is not known whether main's own code
does the same on that system, nor whether this run's code reads once on iOS 26.2, where the leg was planned. Three
runs say.

**Two sets of products. Say which one a run is of, every time it is named.**
- **This run's:** in this worktree, `DerivedData/vm-296-s/Build/Products/`, built on `f7224be80` (comments only
  since, by `Tools/comment-only`).
- **Main's own:** in the main checkout, `~/dev/variorum/App/Variorum/DerivedData/vm-296-main-check/Build/Products/`,
  built on 2026-12-25 from main at `909921d0f`, the tree clean before and after (no file outside `notes/` differs
  from `03f9c121b`, the main this branch has merged in), with this run's own build settings: `** TEST BUILD SUCCEEDED **` (09:11:02 to 09:12:45; `nice -n 10 xcodebuild build-for-testing -project Variorum.xcodeproj -scheme VariorumMobile -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath DerivedData/vm-296-main-check ARCHS=arm64 -jobs 4 -disableAutomaticPackageResolution`). Write
  "main's own products at `909921d0f`" wherever that run is named. You read that folder and write nothing in it.

**The devices,** both this run's own, never a shared one, each written `<simulator-udid>` in this record. A: the
iOS 27.0 device (`DerivedData/vm-296-s-evidence/simulator-udid.txt`). B: the iOS 26.2 gate device
(`DerivedData/vm-296-s-evidence/simulator-udid-ios26.txt`).

**What is expected, written before the first run** (the orchestrator, 2026-12-25, 09:13):
1. Run 1, device A, this run's products: red as in turn 2, by the same one test, the 100k note read twice on every
   open after the first; the other 12 pass.
2. Run 2, device A, main's own products at `909921d0f`: not known. By reading (§10.29, the reading's item 4) the
   same red is expected, since this run's lines on that road are the probe's calls and each returns at `guard isOn`.
3. Run 3, device B, this run's products: not known.

**What each outcome means was ruled before the runs** (the wave's coordinator, 2026-12-25, 09:10; adjudicating a
gate is the author's alone, and nothing here calls a red gate green). (a) Run 3 green, and the double read also
seen in run 2: the gate as planned is green by its own lines; the iOS 27.0 sighting becomes a ticket the same hour
and is named in the gate line, the ready line and her handoff. (b) Run 3 red as well, and the double read also seen
in run 2: a failure that is not this run's stands in the planned gate; the ticket is filed, and the merge waits for
her word. (c) The double read seen only with this run's products, on either device: it is this run's; nothing
merges until it is traced by a fresh builder under the usual rules. (d) Anything else, or runs that disagree with
themselves: what was read is said, and the turn stops for a word. **You rule none of these. You record lines.**

**The session's two stops.** Stop 1: when you have read in, answer "read in, ready for the claim line" with your
token count, and wait; you start nothing. You are resumed with the claim's line and its end. Stop 2: after the
release and the record, your report.

#### B, under the claim

Each step's shell begins with §10.29's opening block for `E`, `left` and `waitfor`, and with these:

```sh
A=$(cat DerivedData/vm-296-s-evidence/simulator-udid.txt);  B=$(cat DerivedData/vm-296-s-evidence/simulator-udid-ios26.txt)
XH=DerivedData/vm-296-s/Build/Products/VariorumMobile_VariorumMobile_iphonesimulator27.1-arm64.xctestrun
XM=$HOME/dev/variorum/App/Variorum/DerivedData/vm-296-main-check/Build/Products/VariorumMobile_VariorumMobile_iphonesimulator27.1-arm64.xctestrun
settle() {    # settle <udid>: boot, quiet the crash-looping daemon, then two sleeps of 150 s, each in a call of its own
  xcrun simctl boot "$1" && xcrun simctl bootstatus "$1" -b
  xcrun simctl spawn "$1" launchctl disable system/com.apple.intelligencetasksd
  xcrun simctl spawn "$1" launchctl bootout system/com.apple.intelligencetasksd; }   # an error here means it was not running
speed() {     # speed <folder> <xctestrun> <udid>: the speed suite alone, hosted, in a host of its own, into a file
  ( TEST_RUNNER_VM66_PERF=1 nohup ../../Tools/hosted-run --targeted --evidence $E/$1 --expect-at-least 13 \
      -- xcodebuild test-without-building -xctestrun "$2" -destination "platform=iOS Simulator,id=$3" \
         -only-testing:VariorumMobileTests/MobileHerPathsPerfTests > $E/$1.out 2>&1 & ); }
```

```sh
# 0 — both run files are there; no device of this run is booted; the claim is this run's
ls "$XH" "$XM"; xcrun simctl list devices booted | grep -c Booted; date; left
# 1 — device A up and settled (5.6 min)
settle "$A";  sleep 150;  sleep 150; uptime; left
# 2 — run 1: THIS RUN'S products on device A (about 2.5 min)
date; uptime; left; speed settle-27-ours "$XH" "$A";  waitfor settle-27-ours
# 3 — run 2: MAIN'S OWN products on device A (about 2.5 min)
date; uptime; left; speed settle-27-main "$XM" "$A";  waitfor settle-27-main
# 4 — device A down, device B up and settled (6 min)
xcrun simctl shutdown "$A";  settle "$B";  sleep 150;  sleep 150; uptime; left
# 5 — run 3: THIS RUN'S products on device B (about 2.5 min). Start it only with 4 minutes or more left
date; uptime; left; speed settle-26-ours "$XH" "$B";  waitfor settle-26-ours
# 6 — down, then the release, and its time noted
xcrun simctl shutdown "$B"
(cd ~/dev/variorum && Tools/stage release --who vm-296-capture); date
```

**The minutes:** 5.6 + 2.5 + 2.5 + 6 + 2.5 + 0.4 = **about 20 of 30.** No run takes `--claim`. A run is started
only when the one before it has written its `result.txt`.

**Halts.** §10.29's hold, with one change, since a red is one of the outcomes this turn is run to read.
- **"RED (1)" does NOT end this turn:** record it and go on to the next step. An outcome is never a reason for a
  second run of the same thing.
- **"HOST CRASH (3)" ends the turn:** record it, start nothing further, shut down, release, report it first.
- **"ZERO EXECUTED (2)" with no test started at all:** one fresh boot of that device and that one run once more,
  into the same folder's name with `-2` added, only if the minutes left cover the settle and the run; once in the
  turn, not once a run. Where `result.txt` quotes the run's own result line, the run ran: record it and go on.
- **A step whose minutes are not there:** do not start it; go to step 6 and name every run that did not run.
- **A refusal by `hosted-run` before a run starts (exit 70 to 73), a prompt on the Mac, the claim's end reached
  while a run works, a file that changes under you:** as §10.29 has each.

#### C, after the release (no stage needed)

Copy the three folders `settle-27-ours`, `settle-27-main` and `settle-26-ours` (and any `-2`) from
`DerivedData/vm-296-s-evidence/` into the main checkout's ignored `~/dev/variorum/App/Variorum/DerivedData/vm-296-evidence/`,
beside `gate-speed`. Delete nothing. Touch nothing else in the main checkout.

**What you write:** one section at the end of this one, directly above "## 11. Ledger", headed "#### The settling
turn's readings (2026-12-25)": the claim as given and its release; for each device its iOS version, the boot and
the settle's times and the load before each run; one table, a row a run: the products by the names above, the
device, start, end, the run's own result line word for word, `hosted-run`'s verdict word for word; under it, for
each run, the line of `aLibraryRowOpensItsNoteThroughTheShellsPush()` as the log has it, passed or failed, with the
reads it printed, and every other failure's own line; each `result.txt` word for word with the folder's path left
out; restarts, new crash reports, anything not run and why. No reading of what it means.

**The checkpoint rules, restated.** Record before you report. Commit by path
(`git add notes/plans/fixes/vm-296-capture-box-lags.md`, never `git add -A`) and push after the commit; the message
begins "VM-296:" and ends "Part of VM-79"; no trailer. Wait in the foreground, in calls of under nine minutes; never
end your turn while a run works. No debugger, no sampling tool, nothing that opens a window. Every time you write
comes from `date`.

**Report back (stop 2), in at most 15 lines:** the claim's end as you were given it and the release's time; for
each run the products, the device, its own result line, the tool's verdict and the one test's line with its reads;
anything not run and why; the record's commit; your token count.

#### The settling turn's readings (2026-12-25)

**All three runs ran, each once: run 1 RED, run 2 RED, run 3 GREEN by the tool.** Lines only; what they mean is the orchestrator's.

**The turn.** The claim `vm-296-capture` was given as held from 09:22:48 for 35 minutes, to end at 09:57:48. Both devices were down before the release (0 booted), and the claim was released at 09:40:53. The tip: `3b593f17e`, the tree clean in all
three metas, with no other build and no Variorum instance at any run's start. At step 0 (09:23:02) both run files were there and no device was booted. Every time is from `date` or the run's meta.

| Device | iOS | Boot began | Booted, the daemon's two commands done | The settle ended | Load at the settle's end (1, 5 and 15 minutes) | Shut down |
|---|---|---|---|---|---|---|
| A, `<simulator-udid>` | 27.0 | 09:23:05 | 09:23:11 | 09:28:15 | 4.07 7.84 6.70 | 09:33:13 |
| B, `<simulator-udid>` | 26.2 | 09:33:13 | 09:33:23 | 09:38:27 | 2.49 6.79 7.04 | 09:40:53 |

On both devices the daemon was not running when it was booted out ("Boot-out failed: 3: No such process"). In the middle of the settles the load read 9.96 10.98 7.43 (device A, 09:25:45) and 6.38 9.97 8.04 (device B, 09:35:57).

| Run | The products | The device | Start | End | Load before it | Minutes left at the start | Its own result line | `hosted-run`'s verdict |
|---|---|---|---|---|---|---|---|---|
| 1, `settle-27-ours` | this run's, built on `f7224be80` | A, iOS 27.0 | 09:28:17 | 09:30:45 | 4.87 7.95 6.74 | 29 | "Test run with 13 tests in 1 suite failed after 133.677 seconds with 1 issue." | "VERDICT: RED (1) - 13 test(s) executed over 1 run(s)" |
| 2, `settle-27-main` | main's own products at `909921d0f` | A, iOS 27.0 | 09:30:50 | 09:33:10 | 2.39 5.72 6.02 | 26 | "Test run with 13 tests in 1 suite failed after 133.282 seconds with 1 issue." | "VERDICT: RED (1) - 13 test(s) executed over 1 run(s)" |
| 3, `settle-26-ours` | this run's, built on `f7224be80` | B, iOS 26.2 | 09:38:27 | 09:40:47 | 2.49 6.79 7.04 | 19 | "Test run with 13 tests in 1 suite passed after 129.305 seconds." | "VERDICT: GREEN (0) - 13 test(s) executed over 1 run(s)" |

**The one test, `aLibraryRowOpensItsNoteThroughTheShellsPush()`, as each log has it.** Runs 1 and 2: 12 passed, this one failed, 0 skipped, and no other failure in either. Run 3: 13 passed, 0 skipped.

Run 1, this run's products, iOS 27.0:

```
VM64-PERF|shell-library-open-to-screen-short|n=5|median=51.79|min=48.55|max=59.41|ms
VM64-PERF|shell-library-editor-builds-per-open-short|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-note-reads-per-open-short|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-open-to-screen-100k|n=5|median=374.44|min=365.09|max=386.07|ms
VM64-PERF|shell-library-editor-builds-per-open-100k|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-note-reads-per-open-100k|n=5|median=2|min=1|max=2|count
✘ Test aLibraryRowOpensItsNoteThroughTheShellsPush() recorded an issue at MobileHerPathsPerfTests.swift:732:17: Expectation failed: reads.allSatisfy { $0 == 1 }
↳ VM-69 (100k): a Library row's open reads the note ONCE — read [1.0, 2.0, 2.0, 2.0, 2.0]
↳ reads.allSatisfy { $0 == 1 } → <not evaluated>
✘ Test aLibraryRowOpensItsNoteThroughTheShellsPush() failed after 21.453 seconds with 1 issue.
```

Run 2, main's own products at `909921d0f`, iOS 27.0:

```
VM64-PERF|shell-library-open-to-screen-short|n=5|median=52.84|min=46.98|max=59.33|ms
VM64-PERF|shell-library-editor-builds-per-open-short|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-note-reads-per-open-short|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-open-to-screen-100k|n=5|median=372.18|min=358.04|max=378.99|ms
VM64-PERF|shell-library-editor-builds-per-open-100k|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-note-reads-per-open-100k|n=5|median=2|min=1|max=2|count
✘ Test aLibraryRowOpensItsNoteThroughTheShellsPush() recorded an issue at MobileHerPathsPerfTests.swift:732:17: Expectation failed: reads.allSatisfy { $0 == 1 }
↳ VM-69 (100k): a Library row's open reads the note ONCE — read [1.0, 2.0, 2.0, 2.0, 2.0]
↳ reads.allSatisfy { $0 == 1 } → <not evaluated>
✘ Test aLibraryRowOpensItsNoteThroughTheShellsPush() failed after 21.400 seconds with 1 issue.
```

Run 3, this run's products, iOS 26.2 (the test prints its five reads one by one only when it fails; a pass has the count's line alone):

```
VM64-PERF|shell-library-open-to-screen-short|n=5|median=49.62|min=33.96|max=55.70|ms
VM64-PERF|shell-library-editor-builds-per-open-short|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-note-reads-per-open-short|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-open-to-screen-100k|n=5|median=310.46|min=301.54|max=311.39|ms
VM64-PERF|shell-library-editor-builds-per-open-100k|n=5|median=1|min=1|max=1|count
VM64-PERF|shell-library-note-reads-per-open-100k|n=5|median=1|min=1|max=1|count
✔ Test aLibraryRowOpensItsNoteThroughTheShellsPush() passed after 21.880 seconds.
```

**Each `result.txt`, word for word, the folder's path left out:**

```
hosted-run result — settle-27-ours
mode: targeted
the run's own line: ✘ Test run with 13 tests in 1 suite failed after 133.677 seconds with 1 issue.
the command's exit: 65 (by itself)
suites: named 1 · the log's Swift Testing suite starts 1 · its XCTest suite starts 0
Tools/assert-tests-ran result.xcresult console.log --expect-at-least 13 — exit 1:
  assert-tests-ran: result.xcresult
  executed 13 (passed 12, failed 1, expected failures 0) - skipped 0 - from the result bundle
  FAILURE - 1 test case(s) failed
  FAILURE - 1 test(s) failed in the log
  FAILURE - Swift Testing's run summary says failed
  FAILURE - xcodebuild said TEST FAILED
VERDICT: RED (1) - 13 test(s) executed over 1 run(s)
the claim: no claim was given: the stage was not touched
hosted-run exit: 1
```

```
hosted-run result — settle-27-main
mode: targeted
the run's own line: ✘ Test run with 13 tests in 1 suite failed after 133.282 seconds with 1 issue.
the command's exit: 65 (by itself)
suites: named 1 · the log's Swift Testing suite starts 1 · its XCTest suite starts 0
Tools/assert-tests-ran result.xcresult console.log --expect-at-least 13 — exit 1:
  assert-tests-ran: result.xcresult
  executed 13 (passed 12, failed 1, expected failures 0) - skipped 0 - from the result bundle
  FAILURE - 1 test case(s) failed
  FAILURE - 1 test(s) failed in the log
  FAILURE - Swift Testing's run summary says failed
  FAILURE - xcodebuild said TEST FAILED
VERDICT: RED (1) - 13 test(s) executed over 1 run(s)
the claim: no claim was given: the stage was not touched
hosted-run exit: 1
```

```
hosted-run result — settle-26-ours
mode: targeted
the run's own line: ✔ Test run with 13 tests in 1 suite passed after 129.305 seconds.
the command's exit: 0 (by itself)
suites: named 1 · the log's Swift Testing suite starts 1 · its XCTest suite starts 0
Tools/assert-tests-ran result.xcresult console.log --expect-at-least 13 — exit 0:
  assert-tests-ran: result.xcresult
  executed 13 (passed 13, failed 0, expected failures 0) - skipped 0 - from the result bundle
VERDICT: GREEN (0) - 13 test(s) executed over 1 run(s)
the claim: no claim was given: the stage was not touched
hosted-run exit: 0
```

**Restarts:** 0 in all three. **New crash reports** since each run's start: run 1, 2, the one its meta names being `AppIntentsLiveEntityService` (09:28:35); runs 2 and 3, 0. **Not run:** nothing; no run was made a second time.

**Done otherwise than part B's text:** the waits were calls of under three minutes, not nine, as in turn 2; the block's lines were read into each step's shell from one scratch file. **Added, reading only, after the release:** the probe's name `VARIORUM_TAP_PROBE` is in the
app of this run's products and not in the app of main's own, so runs 1 and 2 were of two different apps.

**The folders:** `settle-27-ours`, `settle-27-main` and `settle-26-ours`, untracked, under `App/Variorum/DerivedData/vm-296-s-evidence/`, each copied whole into the main checkout's ignored `App/Variorum/DerivedData/vm-296-evidence/` beside `gate-speed` (each compared with its copy: the same).

#### The architect's reading of the settling turn (2026-12-25, 09:44)

Checked first against the files: each run's `result.txt` and its console output were read by the orchestrator
itself and agree with the runner's lines; the stage was released at 09:40:53 with no device booted.

1. **TESTED, once each: the speed leg is green on iOS 26.2, the device the gate planned it for,** on this run's
   products: "Test run with 13 tests in 1 suite passed after 129.305 seconds.", "VERDICT: GREEN (0) - 13 test(s)
   executed over 1 run(s)".
2. **On iOS 27.0 it is red, and stays red in every line that names it:** on this run's products "Test run with 13
   tests in 1 suite failed after 133.677 seconds with 1 issue.", and on main's own products at `909921d0f`, on the
   same device and boot, "Test run with 13 tests in 1 suite failed after 133.282 seconds with 1 issue."; each
   "VERDICT: RED (1)", each by the one test `aLibraryRowOpensItsNoteThroughTheShellsPush()` with the same reads,
   "[1.0, 2.0, 2.0, 2.0, 2.0]". Turn 2's red (§10.29) is the same sighting a third time.
3. **So the double read is main's own on iOS 27.0 and not this run's:** it shows in a build without one line of
   this run's diff. "Main's own" is true of run 2 as built (main at `909921d0f`, the checkout clean before and
   after, no file outside `notes/` differing from `03f9c121b`); no further run on main is owed.
4. **This is outcome (a) of the ruling written before the runs** (§10.30's brief; the wave's coordinator and the
   stage holder read it so too): the gate as planned is green by its own lines; the iOS 27.0 sighting is ticketed
   and named in the gate line, the ready line and her handoff. Nothing here calls the iOS 27.0 runs green.
   **WITHDRAWN the same hour as a road to the merge** (the wave's coordinator and the stage holder, 2026-12-25,
   about 09:50): by the gate rule a failure that is on no flake list is a red gate, whoever's code it is, and only the author may let a merge pass it.
   The runs' lines stand as read. The merge waits for her own word; the run closes its records, opens its pull
   request and sends a ready line that says so, and stops there.
5. **The ticket, filed the same hour: VM-299** (Bug, Confirmed, Performance, High; not traced). Its logs are kept
   in the main checkout's ignored `App/Variorum/DerivedData/vm-296-evidence/` (`gate-speed`, `settle-27-ours`,
   `settle-27-main`, `settle-26-ours`) until it closes.
6. **New crash reports in the turn: two, both the simulator's own `AppIntentsLiveEntityService`** (09:28:26 and
   09:28:35, on the iOS 27.0 device), none the app's or the test host's. No restart.
7. **`vm-296-main-check` is removed** (09:42). Both of this run's simulators stay, shut down, until the cleanup.
8. **No code line changed for any of this,** so the Release compile and every earlier leg stand.

**2026-12-25, later the same morning: item 4's reading is withdrawn, and why.** Item 4 read the turn as outcome (a) of a ruling made
before the runs, on the premise that the gate planned the speed leg for iOS 26.2. That premise holds only for the first
turn's brief (§10.28), where the leg did not run; the second turn's brief (§10.29, "The merge gate, turn 2") put the leg
on the iOS 27.0 device as part of the merge gate, so the red was read in the gate and not beside it. By the gate rule
(R-1233-24) a failure is a known flake only if its test is on the written list with an open ticket and passes alone
right after, and anything else is a red gate; this test is on no list and has failed three runs of three on iOS 27.0.
Calling it a sighting and not the gate was adjudicating a gate, which is hers alone. **What stands of this section:**
the runs' lines as read, and whose the double read is (main's own, VM-299). **What does not:** "the gate as planned is
green" (items 1 and 4) as a road to the merge. The merge waits until VM-299 is traced or fixed, or until she says go.

## 11. Ledger

| # | Item | Status | Owner |
|---|---|---|---|
| 1 | The exception recorded as her ruling of 2026-12-23 (R-296-1) | DONE (§1) | orchestrator |
| 2 | The baseline's build and conditions checked | DONE (§3.2): not today's build; does not separate first and later taps. Superseded as the "before" by her phone's own table on today's build (§3.9) | orchestrator |
| 2a | "Editors built 4577" against "Notes opened 119" (§3.9, 4): the editor's, sent to the phone editor's study | SENT 2026-12-24 | orchestrator |
| 3 | The sitting request to P-phone through the coordinator (it leads with: Copy the readout before any Reset, since her phone has collected on today's build since 2026-11-28) | SENT 2026-12-23 and UPDATED 2026-12-24 after the three simulator turns. What the phone study's list keeps, by its answer of 2026-12-24: the video first (a later tap, the first tap after a launch and after an unlock, one Open by Return with the keyboard up), the Library's search field as the control, her verdict after each, three Opens and a Copy of the table. The Open with the keyboard put away first stays dropped for her phone. No trace over a cable is taken by either run. A second camera is a new thing to ask of her, and she may say no. **The sitting's order, as the phone study fixed it on 2026-12-24:** this run's readings are its first step, on her own app as 1.7 has it, before the phone study's one measuring build is installed; that build carries none of this run's code, and nothing is installed for this run. If she declines the video, what stands in its place from the same step: her verdict after each act and where the wait is, and the app's timing table copied apart by group (never a Reset before a Copy), said with its blind spot for a first tap (§5, Unit M) | orchestrator |
| 4 | Her meaning of "going anywhere" | ANSWERED (§12): the tap, Open, and leaving the box another way | her |
| 4a | Leaving the box another way: measured at the sitting, traced with Open, not fixed (§2); a ticket at close if it has a cause of its own | OPEN. **FILED 2026-12-25: VM-300** | orchestrator |
| 4b | The coverage counters in the phone's Release builds (§3.8) sent on for the 1.7 run | SENT 2026-12-24 | orchestrator |
| 5 | First tap after unlock and a later tap, measured apart on her phone | NOT STARTED (Unit M). **TICKETED 2026-12-25 as hers: VM-308 (with rows 3 and 20)** | the sitting |
| 6 | A like baseline where it can be run | DONE for the box (§10.2's first readings: the simulator's own span is 456.5 ms against her phone's 456) and for the plain field beside it (§10.2's second readings, §3.12) | implementer |
| 7 | A tap fix in today's layout that does not need VM-73 or VM-74, or the dependency recorded | SHOWN TO EXIST (§3.11): one motion for the rise, in the box and the shelf; it does not shorten the wait, now on a measured control (§3.12). Her answer of 2026-12-24 (§12, R-296-2): fix it now, in the box and the shelf under it only. Unit F is BUILT (`8451651a9`), its rise TESTED and its recorded tap WALKED on the simulator (§10.10, "The turn's readings"): the pin red on today's tree and green on the fix. Two of its own tests are red on both trees (row 16); the ladder and the gate are owed (§9) | architect, then implementer |
| 8 | The Open lag diagnosed, on VM-77, which stays open | TRACED BY READING (§3.10) and the cause SHOWN ON THE SIMULATOR (§3.12); the diagnosis written onto VM-77 on 2026-12-24, the finding onto VM-79 the same day; her phone's own reading is the sitting's | orchestrator |
| 8a | The trace's side findings (two presses in one slow filing open the note twice; each thrown-away editor leaves two listeners on the save coordinator until the note is left; an Open pressed twice leaves no reading) | to be ticketed at close, the editor's ones for the editor's study. **FILED 2026-12-25: VM-301 (two presses), VM-302 (the listeners, seated beside VM-271), VM-303 (the Open pressed twice, with row 8e)** | orchestrator |
| 8b | Seen in the first turn, SUSPECTED as an app bug (one sighting, the simulator): the Library's search, left by the bar's Bookcase door with its keyboard up and returned to by the Library door, had the keyboard again and kept it, against the rule that a page not on screen never holds the keyboard. Its pin would be `MobileHiddenPageKeyboardTests`' road without a pushed list. Outside this run's two tickets: no pin and no fix here | a ticket at close (Bug, Suspected). **FILED 2026-12-25: VM-304** | orchestrator |
| 8c | The trace's §9 item 3: a book's page makes its model inside the same rebuilt code as the note's | a ticket at close, or seated with the editor's study if it is the same cause. **FILED 2026-12-25: VM-305 (one ticket with row 8d)** | orchestrator |
| 8d | The trace's §9 item 4, stronger since the second turn: the shell is rebuilt under a note's own keyboard (`shellPages(432)`), which the comment on `MobileKeyboardFloorProbe` says does not happen. That comment speaks of the probe's own readings, for which it holds; the shell's change of size under the same keyboard is another road to the same rebuild (the trace's §9 item 4), and the ticket says it that way | a ticket at close (the shell's; the comment is not this run's to change). **FILED 2026-12-25: VM-305 (one ticket with row 8c)** | orchestrator |
| 8e | The trace's §9 item 5, stronger since the second turn: the readout's "Open a note → on screen" read about 43 ms on an Open whose words took 777, since every rebuild starts it over | a ticket at close (the timing readout's). **FILED 2026-12-25: VM-303** | orchestrator |
| 9 | Which way a fix reaches her phone | ANSWERED 2026-12-24 by the wording of the option she chose (§12, R-296-2): with the next phone build. No sitting and no install is asked for it | her |
| 10 | At close: VM-77 returned to its umbrella (VM-72), and VM-79 too if it is not fixed | owed at close. **WAITS FOR THE MERGE (2026-12-25): the run's tickets stay as they are until her go** | orchestrator |
| 11 | **The suite is off the branch (Unit F, `03a737a2e`), by the architect's ruling 6;** `MobileShelfOpeningTests` stands in its place; it ran in the stage turn (§10.10, "The turn's readings"), red on today's tree and green on the fix but for one test red on both (row 16). What the row said: the hosted test (`MobileCaptureBoxTapTests`) fails itself whenever it is run: a real keyboard rises beside its stand-in. Its comments are corrected now (part four). Its mend does not hang on Q-5: if a fix is built the stand-in is mended as the fix's pin; if none is, the suite is taken off the branch before a merge is asked for | DONE as to the suite; its successor has run | implementer |
| 12 | The launch's first keyboard read for a plain field beside the box (the ladder's finding 1) | DONE 2026-12-24 (the third turn; §3.13): as a launch's first keyboard the plain field waits about as long, so the box is no slower there. NOT READ: the search first and then the box, which would show whether part of the extra is the box's own first use; it rides a later turn if one runs, and no turn is asked for it alone | implementer |
| 14 | Round 2's two nits in the test code: the tap suite's comment that a wrapping field reads as a text view (every run found it as a text field, after a three-second miss), and hold series that would print 0 at full length if the run-loop watch died, with launch 7's Library press outside the no-keyboard check | BUILT in Unit F (`03a737a2e`, §10.10 "What was built"), CHECKED 2026-12-24 by the orchestrator against round 2's findings 5 and 6: one look-up (`fieldOnThePage`) with a true comment; `theHoldsWereHeard` at every reading of the holds, in the tap, the Open and the launch suites; each door a launch presses asked whether a keyboard rose. Done as the fixes ask; the Open and the launch suites have not run since | orchestrator |
| 13 | Earlier commits of this pushed branch name the business repo's planning folders in two records; the text is reworded going forward and history is not rewritten. Whether that matters at the merge is hers | ANSWERED 2026-12-24 at about 23:31 (§12, R-296-4): they stay, and history is not rewritten. Records still name no such folder going forward | her |
| 15 | The three PROVISIONAL calls of Unit F's design (P-296-F1 to F3) told to her before the simulator turn; P-296-F2 put as a question, since it goes against the wording of the option she chose | TOLD 2026-12-24 20:11 (plain chat and her questions page); Q-7 ANSWERED the same day at about 23:31 (§12, R-296-3): nothing is built for a hardware keyboard now, and P-296-F2 stands as built | her |
| 16 | Two of Unit F's own new tests are red on both trees: `testHerWordsAndTheCaretStandThroughARise` ("xKept." for "Kept.x") and `theOpenBoxFollowsHerBooksAndHerTextSize` (the size never reached the shelf) | MENDED in test code (`5eff48290`), built on both trees and RUN 2026-12-24 (§10.13, "The mend's readings"): both green on both trees. The small pass that was left is DONE and RUN 2026-12-25 (§10.16): the words test presses a point on a word and is green on both trees; the reading's class is off the branch | implementer |
| 17 | SUSPECTED, not known: a tap into a folded box that holds words leaves the caret before them, on today's tree and on the fix alike (one simulator run, the test's own tap). If §10.12 shows it is the app's: a ticket (Bug) and her to be told; no fix in this run | CLOSED 2026-12-24: NOT the app's. The reading (§10.13) shows that a finger's tap in a folded box puts the caret at the finger on a word and at the end past it or on the margin, on both trees; only XCTest's own tap on the element left it at the start. No ticket | orchestrator |
| 18 | SUSPECTED: the existing `theWritingRoomHoldsAtTheLargestTextSize` sets the text size the way that did not reach the shelf, so it may not test the largest size. Not edited here | SHOWN by lines on file (§10.13, Piece 2): it draws the default size's split and asks only for the default size's floor. A ticket at close (Debt, Test-only, Tests & tooling), carrying its comment's two claims. **FILED 2026-12-25: VM-306** | orchestrator |
| 19 | The whole tap suite on the fix (the stage turn's step 5) was not run | **RUN 2026-12-25 in the gate's turn 2, all green (§10.29).** As the row stood: rides the gate's turn, where the UI classes run by name. The second pass changed the shared case's tap (§10.16), so the Open and the launch suites built on it, not run since, are named there too | orchestrator |
| 20 | Her report of 2026-12-24, about 23:36 (§12): other apps raise the keyboard at once, and this one has a distinct lag before it rises. The run's only control is a field inside the app (the Library's search, §3.12 and §3.13); no field outside the app's shell was ever read, on the simulator or on her phone, so "the wait is the system's" is a reading and not a finding | **RULED 2026-12-25 04:20 (§10.21's closing rulings, 14 to 19): done on the simulator as to the keyboard STANDING (the box level with Contacts within 3 ms on both trees); as to its START, no outcome: told as not read by this method more finely than about a hundredth of a second, every reading the logs allow smaller than one picture; no further simulator window is asked for; her phone's video decides.** As the row stood from 04:06: NOT DONE AS TO "STARTING TO MOVE", and not ruled (§10.21's closing rulings, 8 to 12): the line read as that moment is written twice a tap in every app, the two 0.00 to 0.03 ms apart; the check written before the run spoils every tap by its letter; the standing's numbers stand. Her page says so. As the row stood before: DONE ON THE SIMULATOR 2026-12-25 (§10.19, "The control's readings" and the rulings under them): within one picture on both trees, by the system's own moments; told to her the same hour, with what was seen in the untimed clip first (§10.18, ruling 15). Her phone's video is the sitting's. As the row stood before: OPEN. Answered to her the same hour with what was measured and what was not, in plain chat and on her questions page; the sitting's request gained a field in another app, on video. OWED before the ladder for stage 2 closes: a control outside the shell on the same simulator, from the touch to the keyboard announced and to the keyboard up, beside the box on today's tree and on the fix (a builder proposes how first; a timed turn in a quiet window). If the app is slower, she is told by how much and what it would take; nothing more is built without her word | orchestrator, then implementer |
| 21 | SUSPECTED, not known (§14.3, stage 2, finding 1): on the first keyboard after a note's, the shell shortens the page a moment after the keyboard has taken its room, and eases it. The box may open before that change arrives and then lose height: about 52 points on a near-empty shelf and about 12 with four books or more, by the review's reckoning. It would be smaller than today's fault on the same road | CLOSED 2026-12-25 as read (§10.21's closing rulings, 20; §10.22, "The short turn's readings"): the test is green on the fix with the line "NOT SEEN: the system gave the page the keyboard's whole room"; on that road no second change of the room arose, so nothing could shorten an open box; one run, a simulator; no ticket. As the row stood: OPEN: the pin first (§10.21): a third test in `MobileCaptureBoxRiseUITests`, run on the fix in a short turn before the gate. Red: stop; no line of the shelf's wait changes without a ruling, and she is told what that road shows. Green with the shell's mend seen in the run: closed here. Green with no mend seen: not known, and a ticket at close | implementer, then orchestrator |
| 22 | The half-second backstop beside her phone's own table (§14.3, stage 2, finding 4): from the caret to the keyboard up her slowest taps read 1.5 to 1.7 s, so on such a tap the box may open in the whole page before the keyboard takes its room, and that tap would look as it does today | For `notes/QUESTIONS.md` at the merge, inside P-296-F3, with the table's numbers; on her page; read on the first phone build that carries the fix. **TICKETED 2026-12-25 as hers: VM-309** | orchestrator |
| 23 | The log reader (§14.3, stage 2, findings 2, 3 and 5): two checks written before the run are not made, the box on the fix is never laid beside the box on today's tree, and the lean to the glass was read on the fix alone | MENDED (`edea82d47`) and RUN AGAIN on both kept logs (`449274d53`; §10.22): 16 of 16 and 112 of 112 taps spoiled by the check's letter, every tap's times as on file; all four outcome lines "NOT SETTLED: 0 and 0 taps left, of at least 9"; the committed readings are not replaced. `clip` read the four clips on disk: later rises' half-way 61 ms after the first start on today's tree and 56 on the fix, the fix's own two clips 9 ms apart, none with Contacts in it, so today's tree still has no lean of its own. What the outcome is: §10.21, rulings 14 to 19. The reader stays as it is: as kept it spoils every tap, and whoever brings the control back rules first how a start written twice is counted | implementer, then orchestrator |
| 24 | The control's one-question code (§14.3, stage 2, finding 10): `MobileOtherAppKeyboardUITests`, the bare field in the probe and what only they use, written in `e781300f1` | **DONE 2026-12-25 (`9560634e4`; §10.25): the class, the bare field and its launch value are off, and the probe and the tap suite are byte for byte what they were before `e781300f1`.** As the row stood: NOT DONE; RULED 2026-12-25 (§10.21, ruling 19): off the branch after the short turn and never before it, in a commit of its own that names `e781300f1`, by the comment pass's implementer, unless a timed window has been asked for by then. As it stood: it waits for the ruling on the comparison (§10.21, rulings 10 and 12). As first ruled: comes off the branch once row 23's run has left the comparison done; the reader, its readings and its lines files stay beside this record | implementer |
| 25 | Two comments in the phone editor's files still say that the software keyboard never presents under `xcodebuild test` (`MobileKeyboardBarGeometryTests.swift`, its header; `Features/Write/MobileKeyboardBar.swift`); this run's UI tests raise one. With it: `MobileShelfLayoutTests.swift` names 430 × 932 as a phone it may not be (§14.4) | LEFT (§10.24's ruling 6): the editor's files are behind this run's edge. A ticket at the close. **FILED 2026-12-25: VM-307** | orchestrator |
| 26 | The tool's count of a whole run from the console log takes two tests of one name in two suites for one, so the gate's turn 1 read ZERO EXECUTED at 1344 where 1346 passed (§10.28) | FILED 2026-12-25 as VX-1473 (Bug, Confirmed, Tests & tooling, Medium), at the stage holder's word; a sighting line is on VX-1313. Its project or state is triaged at the close. The run's folder is kept in the main checkout's ignored `App/Variorum/DerivedData/vm-296-evidence/` until it closes. **TRIAGED 2026-12-25: VX-1473 is in the project "12 — Hardening & perf validation"** | orchestrator |
| 27 | The gate's speed leg is red on iOS 27.0: `aLibraryRowOpensItsNoteThroughTheShellsPush()` read the 100k note twice in four of five opens, where VM-69's count is one (§10.29, "The architect's reading of turn 2") | **SETTLED 2026-12-25 (§10.30, the architect's reading): green on iOS 26.2 as planned; on iOS 27.0 red on main's own products too, so main's own and not this run's; VM-299.** As the row stood: **OPEN. The gate is not green.** Not known whether it is main's own or this run's. Two runs settle it: the suite alone on this run's iOS 26.2 device, and the suite on main's code on the iOS 27.0 device. A ticket when it is known whose it is. **2026-12-25, later the same morning: "settled" says whose the red is, not that the gate passed. By the gate rule this is a red gate and the merge waits for her go (§10.30's last paragraph).** VM-299 is in the project "Mobile — the catch-up & launch" | orchestrator, then implementer |
| 28 | The close's tickets, by ledger row | FILED AND TRIAGED 2026-12-25, each with one kind, its evidence, one area, a priority and a project: 4a → VM-300 · 8a → VM-301, VM-302, VM-303 · 8b → VM-304 · 8c and 8d → VM-305 · 8e → VM-303 · 18 → VM-306 · 25 → VM-307 · 3, 5 and 20 → VM-308 (hers: the sitting with her phone) · 22 and 9 → VM-309 (hers: the first phone build with the fix) · 26 → VX-1473 · 27 → VM-299. Row 10 (VM-77 and VM-79 back under VM-72) waits for the merge | orchestrator |
| 29 | The merge | **WAITS FOR HER GO (2026-12-25).** The gate is red by one speed test on iOS 27.0, main's own (VM-299); nothing of VM-299 is traced or mended in this run. The shared ledgers are written at the merge moment, on latest main, from the working file | her, then the merging session |

## 12. Her answers and sittings (her words, as she said them)

**2026-12-24, the kickoff questions, answered in this run's tab.** These are her picks among the choices offered,
not sentences of her own.

- *Which of these waits do you mean? Pick every one that feels slow.* Offered: tapping into the box · Open, into the
  note · leaving the box another way · typing in the box. **She picked three: "Tapping into the box", "Open, into
  the note", "Leaving the box another way".** She did not pick typing in the box.
- *When is the tap into the quick note box at its worst?* Offered: right after opening or unlocking · every time ·
  always slow, worse at first · not sure. **She picked: "Always slow, worse at first".**
- *Riders: add any?* (VM-107 and VM-233 named as the nearest.) **She picked: "Add none (Recommended)".**

**2026-12-24, at about 19:14, Q-5 (the tap) answered: R-296-2.** This is an option she chose among the choices
offered, not a sentence of her own; she typed nothing. The question was put to her by the wave's coordinator, the
option's wording taken from this run's choice (a).

- *The tap into the phone's quick note box.* **She chose: "Fix it now, box only (Recommended)"**, whose text read:
  "In the box and the shelf under it only. The tap becomes one clean motion; the wait is unchanged. It reaches your
  phone with the next phone build. If the wait itself is what bothers you, this will not cure it."
- **What it grants:** the tap fix, built now, in the capture box and the shelf under it only (Unit F).
- **What it does not grant:** the shell. This run's choice (c), which added how the bar and the page's foot move
  with the keyboard, was offered and not chosen; the shell's band and the keyboard floor are not touched without
  asking her again. The editor's edge of §2 stands as it was.
- **What it settles beside:** by the option's own wording the fix reaches her phone with the next phone build
  (Q-4). No sitting is asked for it and nothing is installed for it.
- **Still unanswered, and waiting at her word** (she answers her questions a few at a time, the most pressing
  first): Q-6 (Open as a proposal) and the earlier commits of ledger row 13. Neither holds the fix. Row 13 is
  answered before any ready-to-merge line.

**2026-12-24, at about 23:31, Q-7 (the hardware keyboard) and ledger row 13 (the earlier commits) answered: R-296-3
and R-296-4.** These are her own sentences, typed to the wave's coordinator in one message that answered her open
questions by number; each question had been put to her earlier in this run's own words.

- **R-296-3, the hardware keyboard (Q-7, P-296-F2).** The question: with a hardware keyboard attached the box now
  opens half a second after the tap, where today it opens at once; keep that, or open at once. **Her words: "let's
  assume there's no hardware keyboard attached. I don't want to build for that eventuality at the moment."**
  What it settles: nothing is built for a hardware keyboard now. The fix stays as built, the other arm (the shelf
  hearing one keyboard notice as a signal) is not briefed, and P-296-F2 goes to `notes/QUESTIONS.md` at the merge as
  built, with this sentence beside it.
- **R-296-4, the earlier commits of this branch that name private planning folders (ledger row 13).** The question:
  leave them, or clean the branch's history before the merge. **Her words: "that's fine it's not a secret 2.0 is
  coming out."** What it settles: they stay, and history is not rewritten. Records go on naming no such folder.
- **What both lift:** neither question holds a ready-to-merge line any longer.
- **Still unanswered, and holding nothing:** Q-8 (the band in the bar's colour) and Q-6 (Open as a proposal).

**2026-12-24, at about 22:57, her word on the wave this run belongs to:** "we won't start any more new work in this
wave". For this run: it is finished as scoped, and nothing new is opened from it.

**2026-12-24, at about 23:36, her report on the tap, after she read this run's questions page.** Her own words,
typed to the wave's coordinator, whole: "I also want to say that I don't get what the deal is with "the wait is ios
raising its keyboard". on other apps, when i click a field to enter, it moves up smoothly and constantly and the
keyboard is instantly up. on variorum, there's a distinct lag after pressing before the keyboard is raised"

- **What it is:** her own hands against a sentence this run told her, that the tap's wait is the system raising its
  keyboard. It is a finding. What the readings show and do not show against it, and what is measured next, is
  ledger row 20.

**2026-12-25, at about 05:30, her word on the wave this run belongs to:** "So plan to just continue through until
the stopping point already decided for each one." For this run: it runs on to its stopping point for this wave, the
tap fix merged, and no further; nothing new is opened; nothing is asked of her on 2026-12-25, and what is hers stays
hers. Her open questions (the band, Open as a proposal, and whether VM-79 closes on what the fix does) hold nothing
before the merge; unanswered at the close, VM-79 stays open with what was found.

**2026-12-25, at about 09:50: this run's stopping point is one step short of the merge.** Not her words: the wave's
coordinator changed the stopping point the same morning, because the gate holds a red that only she may pass (§10.30's
last paragraph). The run closes its records, opens its pull request and stops there. The merge waits for her own go;
nothing of VM-299 is traced or mended without her word; her go, when it comes, is recorded here in her words.

## 13. Binding principles (the architect shape's constitution, carried verbatim)

P-1 to P-9 below are copied byte for byte from `.claude/skills/architect-phase/SKILL.md`; the names inside them are
the rules' provenance. This run adds one of its own, by her ruling: **the scope is exactly what she chose, and no
wider** (§2).

- **P-1 — One capability registry.** Every user-facing act is declared
  exactly once: verb, scope (block/take/post/book), per-mode availability
  rule, its doors (menu / context / bar / shortcut / palette), and its
  refusal copy. Surfaces render their doors FROM the registry; gating is
  data, never per-view if-statements. A registry-walk test asserts every
  declared door exists and every rendered door is declared. This kills the
  D3/D4 class structurally — the capability matrix stays green by
  construction instead of by audit.
- **P-2 — Fire-and-DO (R115).** A rendered door either performs the act —
  including any mode-switch choreography, done visibly for the user — or
  delivers the operations layer's real refusal. A door that can never act in
  its context isn't rendered. Lecture-and-redirect is retired.
- **P-3 — One text surface, one liveness authority.** ONE TK2 surface
  component (live + read modes; one measurement brain — the width-gated
  remeasure; the shared canary) that every pane composes; the live editor
  core's identity machinery (`BlockRangeIndex`, crystallization) becomes its
  live mode, not a sibling implementation. "What text does this pane show,
  and is it live" is answered by ONE pure, unit-tested authority
  (`PaneTextAuthority`); views never re-derive it. Its invariants stated as
  code: exactly one live pane; the live pane is buffer-authoritative; read
  panes are projection-authoritative once caught up.
- **P-4 — Broadcasts carry signals, never decisions.** NotificationCenter
  may announce that something happened (mode changed, post opened); no
  listener derives business state or availability from a broadcast, and no
  flow's correctness depends on broadcast ordering. Cross-feature flows
  route through composition. (Stage 0's survey enumerates today's
  notification bus; Stage 1 disciplines it.)
- **P-5 — The friction doctrine (R116).** Repeated pushback against a rule
  marks an under-architected feature. The response is never another patch:
  write the feature's DESIGN MEMO — intended behavior whole, edge cases
  enumerated on paper, refusal wordings, undo story — get the author's
  rulings on the product-flavored edges, then build to the memo. Happy path
  ships first, but the edges are *decided at design time*, not discovered by
  the author. First two memos owed: **merge** and **the W ceremony**.
- **P-6 — The tutorial is the executable spec (R113).** The guided tutorial
  flow is the contract for every happy path. It stays green — automated
  where the harness allows, screenshot-walked otherwise — and any change
  that breaks a tutorial step is a regression by definition.
- **P-7 — Find bugs before she does.** Every layer keeps a proactive
  harness: the ops-layer soaks (exist), the board/view-model invariant soak
  (Stage 1), the registry walk (P-1), the per-batch scripted screenshot
  walkthrough. Red-on-old stays absolute: no bug-class fix without a pin
  that fails on the pre-fix code.
- **P-8 — Standing law, consolidated.** P1–P3 performance invariants bind
  the rebuilt layer exactly as they bind the substrate (invalidation ∝
  realized rows; one live editor; virtualized long views). Overlays, never
  rendering attributes. Chrome `fixedSize` texts always carry a `lineLimit`
  (the b6dae25 class). `Theme/VoiceControls.swift` is THE chrome vocabulary.
  Complexity lives in the store; restraint lives in the UI.
- **P-9 — No god objects in the frontend either.** A view model mixing
  board layout, text authority, and gesture routing splits by concern
  (`TakesViewModel` at 890 lines is the standing counterexample). Same
  hygiene rule as the substrate, applied where it was being waived.

## 14. The review ladder

### 14.1 Stage 1 (the measuring code and its records), round 1 — 2026-12-24

A fresh Opus reviewer ran `notes/REVIEW_PROMPT.md` verbatim on the branch at `37f677848` against the merge base. It
built, ran and booted nothing. Its findings are kept whole in `notes/plans/fixes/vm-296-review-round-1.md`: no
blocker, one major, five minor, four nits, and a clean bill (no behaviour change; the Release product free of the
probe; both turns' tables recomputed from the raw lines and agreeing to rounding; the Open diagnosis holding on the
simulator; R-296-1 kept). The orchestrator checked findings 1, 2 and 10 against the raw lines and the two trees
before ruling. No finding is a product bug this diff causes, so none has a red-on-old product pin.

| # | Severity | The finding, in short | Disposition | Who fixes, and where |
|---|---|---|---|---|
| 1 | MAJOR | "The wait is the keyboard's own and a fix would not shorten it" is shown for a later tap and was told to her for every tap; the launch's first keyboard waits 155 to 490 ms longer before its rise, unattributed; "one reading a turn" is wrong | CONFIRMED against the raw lines | The orchestrator: §3.11, §3.12 (with the four readings), FOR A LATER READER, §8 Q-5 and §10.2's line limited to a later tap, in the commit that lands this table; her questions page corrected the same hour, with a dated correction line. The control (a launch whose first keyboard is the Library's search): part four, §10.8, and one short stage turn, before Unit F is briefed or declined. **Read 2026-12-24 in the third turn (§3.13):** as a launch's first keyboard the plain field waits about as long as the box, so the extra is not the box's own |
| 2 | MINOR | §3.12 gave the 100 ms before the rise to the shell's three page builds; two of the three come after it | CONFIRMED (box tap 1: announced at 166.5; the builds at 149.7, 176.8, 186.2) | The orchestrator: §3.12's sentence corrected in the same commit; a correcting comment on VM-79 |
| 3 | MINOR | The hosted test fails itself whenever it runs, and its comments say what the run disproved; its mend hung on Q-5 | CONFIRMED | Part four corrects the comments in place; ledger row 11 gives the mend an owner whatever she answers |
| 4 | MINOR | Things seen on the way had no ledger row: the Library's search keeping its keyboard over a page change (SUSPECTED as an app bug, one sighting), and the trace's §9 items 3, 4 and 5 | CONFIRMED as the record's gap; the app-bug half stays SUSPECTED and is outside this run's two tickets, so no pin and no fix here | The orchestrator: ledger rows 8b to 8e, each a ticket at close |
| 5 | MINOR | The trace file still says "SUSPECTED, not shown" | CONFIRMED | The orchestrator: one line under the trace's status, pointing to §3.12; its body left as the reading it was |
| 6 | MINOR | The handoff's paste-ready kickoff sends a successor to ask for a turn that has run | CONFIRMED | The orchestrator: the kickoff rewritten to the current state |
| 7 | NIT | The three "gathered its runs" checks cannot fail | CONFIRMED | Part four: each checks its series' sample count |
| 8 | NIT | The probe's header: what Release compiles, "costs nothing", a list of readers | CONFIRMED | Part four, comments only; `Tools/comment-only` must still say YES for the app's code |
| 9 | NIT, SPECULATIVE | The app's "words on screen" mark falls 7 to 21 ms before the end of the hold that contains it | RECORDED, no code changed: at most about 13 ms of the 716 and no conclusion moves; which of the two doc comments is right has no pin | The orchestrator: one sentence in §3.12 |
| 10 | NIT, hers | Two records named the business repo's planning folders | ACCEPTED going forward: the lines reworded; history is not rewritten; whether the earlier commits matter at the merge is asked of her (ledger row 13) | The orchestrator, in the same commit |

Round 2, a fresh reviewer, reads the fixes when part four's code and the third turn's readings are in.

### 14.2 Stage 1, round 2 — 2026-12-24

A fresh Opus reviewer ran `notes/REVIEW_PROMPT.md` verbatim on the branch at `3fc2bdee3`, with round 1's findings
and dispositions in the tree. It built, ran and booted nothing. Its findings are kept whole in
`notes/plans/fixes/vm-296-review-round-2.md`: no blocker, no major, four minor, three nits, and a clean bill (no
behaviour change; the Release compile still standing; all 112 printed lines of the third turn matching the console
log and its tables recomputing to rounding; the Open diagnosis standing on the simulator; R-296-1 kept). Round 1's
ten dispositions were each found done as written. The orchestrator checked findings 1 and 3 against the printed
lines and the probe, and finding 2's substance, before ruling.

| # | Severity | The finding, in short | Disposition | Who fixes, and where |
|---|---|---|---|---|
| 1 | MINOR | "Nothing measured gives the box a wait of its own as a launch's first" is more than the control can show: the search has a first-use cost of its own (slow in 4 of 4 launches where the box went first), so a like share of the box's extra is not excluded | CONFIRMED against the printed lines | The orchestrator: §3.13, FOR A LATER READER, §8 Q-5 and ledger row 12 reworded in the commit that lands this table; her questions page corrected first, with a dated second correction; a correcting comment on VM-79. The search-then-box leg is not run and no turn is asked for it alone |
| 2 | MINOR | "89 to 112 ms of the hold has nothing counted" is about a third of the true figure; most of a first tap's extra falls before any counted body, where the app's own span cannot see it | CONFIRMED in substance (no counted body until 150 to 185 ms after the lift on a first tap, about 37 on a later one); the review's own split is cited, not recomputed | The orchestrator: §3.13's sentence corrected; a line in §5's Unit M that for a first tap the video is the reading that counts; the same said on her page |
| 3 | MINOR | The "caret" mark is one control's notice for the box and another's for the search, so the rows measured from it are not like for like | CONFIRMED in the probe | The orchestrator: §3.12 and FOR A LATER READER lead with touch to up; "the two fields spend the wait differently" is dropped; her page quotes touch to up only |
| 4 | MINOR | The state texts went stale again with the third turn (the handoff's first block and kickoff; "two simulator turns"; "until 1.7 is released") | CONFIRMED | The orchestrator: all four places; the kickoff now points at §9 and names no unit |
| 5 | NIT | The tap suite's comment says a wrapping field reads as a text view; every run found it as a text field | CONFIRMED by the review's reading of the logs | Ledger row 14 |
| 6 | NIT | Some checks still read "nothing recorded" as 0; launch 7's Library press is outside the no-keyboard check | CONFIRMED by reading | Ledger row 14 |
| 7 | NIT | Ledger row 8d half-quoted the comment it called wrong | CONFIRMED | The orchestrator: the row carries the qualifier |

**The ladder for stage 1 closes here:** round 2 found no new blocker and no major. Its record fixes are this
commit's. Its two code nits are not yet made; whoever makes them, the orchestrator checks each line against its
finding, since no later round will read them.

### 14.3 Stage 2 (the fix, its tests, the control's measuring code and the records), round 1 — 2026-12-25

**The round's base commit is `b47e36a98`** (the commit that lands this head adds only these lines). A fresh Opus
reviewer runs `notes/REVIEW_PROMPT.md` verbatim on the branch at that commit against its merge base with main, the
run's whole diff. It builds, runs and boots nothing, by the stage holder's terms. Its findings are kept whole in
`notes/plans/fixes/vm-296-review-round-3.md`. The run ticket's sub-issues, listed from the board itself on
2026-12-25 before the round: VM-77 and VM-79, both In Progress.

**The round reads in the gap between the control's two turns,** by the wave's coordinator's word of 2026-12-25,
since the control's readings change no line of the fix. Three conditions stand:
1. Every commit after the base is read by round 2 or, if no round 2 is earned, by one implementer's sanity pass
   and the orchestrator's own line-by-line check, and this section says which. Known at the base: the control's
   timed turn has not run, so "#### The control's readings" in §10.19 and what is told to her from them come
   after it.
2. The ladder is not called closed, and no ready line is written, before the control's readings are in this
   record and on her page in plain words.
3. If the control shows the box slower than the field outside the app on the fix, that is told to her before
   anything else, and the round's findings wait for nothing of hers.

**The round ended 2026-12-25 at 01:30.** By the reviewer's own count: no blocker, no major, six minor (three of them
marked SUSPECTED) and four nits, so no round 2 is earned by a blocker or a major. It reached the whole code diff, the
tests, the log reader and the printed readings it relies on; by its file's head it left out the record's closed
briefs and turn commands (§10.1 to §10.8, §10.11, §10.12, §10.14, §10.15, §10.17) and her questions page. Its file
was committed as written, unread for any ruling.

**Dispositions (2026-12-25, by the orchestrator, before any fix is briefed).** The orchestrator read the findings
against the code and the record itself: finding 1 against `MobileShellView.swift` (the probe's reading written inside
an ease of 0.25 s, the lift taken out of the band's height), `MobileKeyboardFloor.lift`, the hosted test and the
contract's line for that rise; findings 3 and 5 against the reader's lines, and finding 3's count against the clip's
lines on file; finding 4 against §3.9's table; findings 7 and 8 against the comments; finding 9 by a search of the
tree. Finding 2's medians and finding 1's reckoning of the fifteen rises are the review's, cited and not recomputed.
A finding marked SUSPECTED is ruled on its trace and not on its label. Nothing in the fix round touches how the box
answers a touch (§10.18, ruling 15): that is hers.

| # | Severity | The finding, in short | Disposition | Who fixes, and where |
|---|---|---|---|---|
| 1 | MINOR, SUSPECTED | After a note's keyboard the box may open in a room the shell is about to shorten, and the table of inputs says it does not | **ACCEPTED AS NOT KNOWN; THE PIN FIRST.** The trace holds as far as reading goes. The only test of that row rings its own clock after both changes. The shell writes its reading inside an ease and takes the lift out of the band's height. In the fifteen rises on file the box opened 49 to 89 ms after the room was first taken: before the main thread's hold ended in nine, within 6 ms of its end in the other six. What reading cannot settle: whether that rise still comes out short on this system, and which comes first, the opening or the first eased step. It is no regression: on that road today's tree hands the box the whole page first. The contract names the rise (SurfaceContracts, "The phone's bottom bar": the first keyboard after a note's). So a test reads it before anything is changed. Red on the fix confirms the finding. Green with the shell's mend seen in the run closes it. Green with no mend seen leaves it not known | The orchestrator, in this commit: the row in §10.10's table of inputs says "not known on the real keyboard". The fix round (§10.21), test code only: a third test in `MobileCaptureBoxRiseUITests`, run on the fix in a short stage turn before the gate. **If it is red: stop.** No line of the shelf's wait changes without a ruling, since the two numbers are P-296-F3 and a change to how the box waits reopens the design; she is told in plain words what that one road shows. Ledger row 21 |
| 2 | MINOR, SUSPECTED | The lines on file lean toward a slightly longer wait on the fix, and nothing lays the box on the fix beside the box on today's tree | **CONFIRMED as a gap in what was laid side by side; the suspected slowdown is NOT BORNE OUT.** No mechanism was traced, by the review's own word. The timed turn ran after the review, in a quiet stretch, the trees turn about, and has the reading: the box, twelve later taps a tree, 172.8 ms on the fix against 174.6 on today's tree from the touch to the keyboard starting to move, and 565.1 against 565.4 to the keyboard standing (§10.19, "The control's readings"). The fix reads 1.7 and 0.2 ms earlier by the reader's own line (1.8 and 0.3 from the rounded medians), which is nothing. Recorded; nothing is fixed in the app. Her page gives both trees' numbers and says they read alike | The fix round, no stage: the reader prints the line (the box on the fix less the box on today's tree, at both moments), since it is run again for finding 5 |
| 3 | MINOR | The 11 ms carried to the glass was read on the fix alone and is added on today's tree too; "seven rises" and "ten" are five and eight | **CONFIRMED.** The clip is the fix's. The reader adds the same number on both trees. The clip's lines give our seven later rises a median of 65 and the five from 01:09 on a median of 66. In this turn the number decides nothing on either tree: today's gap is 6.3 ms the other way by the log and 4.7 ms carried, so a lean of 23 ms or more would be needed to reach one picture | The orchestrator, in this commit: the counts corrected in place (§10.18's ruling 14, §10.19), with the clip named as the fix's; the same clause on her page. The fix round, no stage: the reader's `clip` run once, as it stands, on the clips of both trees that are on disk. If it reads them, the lean of today's tree is said beside `LEAN`. If it cannot read them as they are, that is recorded and no code is written for it |
| 4 | MINOR, SUSPECTED | The half-second backstop was read from the simulator alone; her phone's own table bounds a slower keyboard | **ACCEPTED, in the record and for her; no code.** §3.9 has it: from the caret to the keyboard up her phone's slowest tap read 1613, 1477 and 1674 ms on its three builds (medians 456, 441 and 440). Whether the room is taken that late on such a tap, or the main thread is held and the wait has not begun, is not traced and cannot be on a simulator. The number is P-296-F3 and hers. R-296-3 takes away one reason for keeping it short and is no ruling to lengthen it, and a longer one would reach the existing pins, which wait 0.8 s of real time (§10.9's ruling 8) | The orchestrator: §10.10's cost line corrected in this commit; her page's line on the two timings says what her table bounds; P-296-F3's entry for `notes/QUESTIONS.md` at the merge carries the table's numbers and that a hardware keyboard no longer argues for 500. It is read on the first phone build that carries the fix, since nothing is installed for this run. Ledger row 22 |
| 5 | MINOR | Two checks written before the run are not made by the reader (a doubled "asks" or "starts"; Contacts' taps after a sheet), and an unknown load name is ignored | **CONFIRMED** by the reader's lines. The timed turn printed no sheet and no alert, so the sheet's arm puts no tap at risk. Whether a tap's "asks" or "starts" came twice is not known until the reader counts them | The fix round, no stage: the three checks made, and the reader run again on both kept logs. What it then prints is the control's outcome. If it differs from the outcome on file, the record, ledger row 20 and her page are corrected the same hour. If it is "not settled" by §10.18's ruling 5, the comparison is not done and another timed window is asked for. Until it has run, "each once a tap" stands for the announcement and the standing only (§10.19, corrected in this commit). Ledger row 23 |
| 6 | MINOR | The state texts are behind again: §9's row for the control, and §3.11 still opens with the sentence her report was made against | **CONFIRMED.** | The orchestrator, in this commit: the row marked as it stood at the build, with the row that has the current state named; one clause at §3.11's bullet pointing to ledger row 20 and the control's readings, the rest left as the reading it was |
| 7 | NIT | Comments the fix made stale (the three hosts with a writing height in `MobileQuickNoteTests`; `isFocused`'s comment and the face's) | **CONFIRMED** by reading | The final comment pass, comments only; the tests' calls stay |
| 8 | NIT | "PROVISIONAL" beside P-296-F2 and F3 in `MobileShelfLayout` is a status word in code | **CONFIRMED** (CLAUDE.md's comment rule) | The final comment pass: the ids stay, the word goes |
| 9 | NIT | The simulator's id is committed in seven places | **ACCEPTED.** | The orchestrator, in this commit: `<simulator-udid>` in the seven places, the id kept in an untracked file the commands read (§7). Earlier commits stay as written |
| 10 | NIT | Nothing says whether the control's code stays | **RULED: it comes off the branch once the reader's second run has left the comparison done,** by the rule this run already used for the caret reading's class (§10.12's ruling 3). It judges nothing and is in no gate, so it is an instrument and not a pin. Off: `MobileOtherAppKeyboardUITests`, the bare field in the probe, and what only they use. Kept beside the record: the reader, its readings and its lines files. Its commit (`e781300f1`) is cited in the ledger, so a later comparison can bring it back | The fix round, after finding 5's run. If that run cannot be placed before the round ends, the removal waits for it. Ledger row 24 |

**What follows.** No blocker and no major, so this round earns no second one. One fix round, by a fresh implementer,
briefed in §10.21. By condition 1 above, every commit after the round's base that no later round reads (the control's
readings and rulings, this commit, the fix round's commits, the comment pass) gets one implementer's sanity pass and
the orchestrator's own line-by-line check before the ladder is called closed. If finding 1's test is red, the finding
is confirmed as a fault on a road the contract names; what is then built, if anything, is ruled first and read by a
second round.

### 14.4 Stage 2, after round 1: the sanity pass and the orchestrator's own check (condition 1 of §14.3) — 2026-12-25

**Which commits were read by whom.** Round 1 read the run's whole diff at its base `b47e36a98`. After it, under
`App/` and in the log reader, came: `fab6166f1` (the third rise test), `edea82d47` (the reader's checks),
`9560634e4` (the comparison's code off), `07a56b365`, `5bc13c95a` and `ff0475b7d` (the comment pass), `db9d4a107`,
`c2a2fbb0f` and `f7224be80` (the rulings of §10.24's end). No round read these. Each was read line by line by the
orchestrator (its notes: §10.24's rulings, the second block) and, cold, by one fresh implementer (§10.26 the brief,
§10.27 what it found, last commit `3422e5687`). The merge of main (`9d17c8760`) brought no file under the phone's
three folders. Everything else after the base is records.

**The sanity pass's count, its own:** no blocker, no major, one minor, eight nits, one suspicion older than this
run. No finding changes what a test judges, what the log reader counts or what the app does. So no second round is
earned.

**Dispositions (06:10, by the orchestrator; the findings whole are §10.27).**

| # | Severity | The finding, in short | Disposition | Who, and where |
|---|---|---|---|---|
| 1 | MINOR | The mend's line can say "SEEN … its room was changed again" of a page that was left short: where the six-line floor decides the box's height, the box settles at the same height in two rooms, so the same height proves no mend | **CONFIRMED by its trace; no code.** The line has no other evidence to read, and the test's verdict does not turn on it. Its limit is said where it is read: the function's comment, in place, and §10.21's ruling 1, which is read from now with this: a SEEN line counts as a mend seen only where the heights printed beside it show the box's height not held by the floor; otherwise it is read as NOT TOLD. The run on file printed NOT SEEN with the pages level, and is untouched | Implementer, the comment; this row, the reading |
| 2 | NIT | "The keyboard's whole room" and "was left so" are chosen without every check they imply | **ACCEPTED, no change:** the line prints its heights, and it is read with them (row 1) | — |
| 3 | NIT | `MobileQuickNote.swift`: "so the box holds ONE wrapped paragraph" is false of a pasted capture, which keeps its newlines (pinned) | **CONFIRMED:** corrected in place | Implementer |
| 4 | NIT | `MobileShelfView.swift`: the cases with no Journal row leave out an archived Journal and a Journal in another wing | **CONFIRMED:** corrected in place | Implementer |
| 5 | NIT | `MobileShelfView.swift`: the header's top line leaves out the New Note glyph; `onOpenForWriting`'s comment leaves out the box's own Open | **CONFIRMED:** corrected in place | Implementer |
| 6 | NIT | `MobileShelfView.swift`: "never a computed `Binding(get:set:)`" lost its reason | **CONFIRMED:** the reason back in a clause, from the rule's home (`MobileShelfViewModel.deleteBookPresented`) | Implementer |
| 7 | NIT | The log reader: "a tap has one of each" is false of the start's line, and it names the removed class | **LEFT,** by §10.21's ruling 19: the reader stays as it is beside this record, and whoever brings the comparison back rules first how a start written twice is counted; ledger row 24 names `e781300f1` | — |
| 8 | NIT | §10.25, "For the gate": "no other hosted file but the one comment" is stale since `db9d4a107` | **CORRECTED here:** `db9d4a107` also changed two comments of `MobileShelfLayoutTests.swift`, and no code of it | This row |
| 9 | NIT | The rise test's header and `MobileShelfOpeningTests`: "the shell mends" holds only where the system's own keyboard guide shows the shortfall; in the shortfall on file it did not, and the shell mended nothing | **CONFIRMED:** corrected in place | Implementer |
| — | SUSPECTED, older | `MobileShelfLayoutTests.swift` names 430 × 932 as a phone it may not be | **LEFT:** older than this run, and no assertion turns on it; it rides ledger row 25's ticket | — |

**What follows.** One comment-only commit by the comment pass's implementer for rows 1, 3, 4, 5, 6 and 9, proven by
`Tools/comment-only --base f7224be80 -- App/Variorum`; no later round reads it, so the orchestrator checks it line
by line against each row. The gate's products stay those built on `f7224be80`.

**The fix round, checked (06:14).** `29e37270f` corrects the six comments of rows 1, 3, 4, 5, 6 and 9, and `5ebc7728b`
one more sentence of row 3's class that the implementer found in `MobileShelfLayout.swift` (at `writingLineCap`).
`Tools/comment-only --base f7224be80 -- App/Variorum`: "comment-only: YES — 5 changed Swift file(s), each identical with comments stripped". The orchestrator read both commits line by line
against each row: each sentence says what its row asks, and the identifiers they name stand in the code. Two of the
implementer's notes are kept: row 6's reason is taken from `notes/plans/mobile-round-2.md` and the Trash tests'
header, since the rule's own comment does not give it; row 9 says the shell mends nothing where the guide is short
"by as much", since a guide short by less still gives a partial mend.

**THE LADDER FOR STAGE 2 IS CLOSED (06:14):** one round, no blocker and no major; every finding of it and of the
sanity pass with its written disposition; every commit after the round's base read by the sanity pass and by the
orchestrator, the last two by the orchestrator. The comparison with another app's field is ruled and told (§10.21,
rulings 14 to 19). What is tested stays what the turns on file tested; the code as it stands now is BUILT
(`f7224be80`) and is tested by the gate.
