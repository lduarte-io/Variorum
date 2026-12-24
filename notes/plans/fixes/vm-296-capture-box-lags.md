# VM-296 — Run: the capture box's two lags on the phone, measured

**STATUS: OPEN — kickoff 2026-12-23.** `/architect-phase`; Fable orchestrates, Opus implements and cold-reviews.
Branch `vm-296-capture-box-lags`, worktree `~/dev/variorum-vm-296` (the Pro). Members by the sub-issue listing:
**VM-79** (the tap into the box) and **VM-77** (Open from the box into a note). No app code merges into `main`
until 1.7 is released; this run builds to ready-to-merge and queues.

---

## FOR A LATER READER

*(Kept current; rewritten whole at closeout.)*

**What the run is.** Her report of 2026-12-23: "there's still awful lag on the phone when clicking into the
quicknote box and going anywhere". The board calls that box the capture box. Two tickets match: VM-79 (tapping into
the box re-lays out all three pages) and VM-77 (Open drops the keyboard and puts the caret at the start). Both sit in
the phone's wave 2, which her word of 2026-11-24 holds behind the editor's design (VM-271). She ruled a narrow
exception on 2026-12-23, for these two tickets only (§1).

**Scope, as she chose it.** Measure both lags on her phone as it is. Fix the tap lag now only if today's layout
allows it without touching the editor. Only trace the Open lag. The capture box's rebuild (VM-73, VM-74) is not this
run's.

**Where it stands.** §9 LIVE STATUS is the current state. Nothing is fixed yet and nothing has been measured on her
phone in this run. Her kickoff answers are in §12: the tap, Open and leaving the box another way all feel slow to
her, always, and worse right after opening the app. Her phone's own table on today's build is in §3.9, with what
it suggests: the tap's time is mostly the keyboard's own rise, and Open's is one keyboard down and one up. The instrument that counts what a tap sets off is built and not
yet run (§10.2). What is settled at kickoff is §3: the code on both paths is the same as the build her phone
carries, the timing baseline of 2026-11-24 was taken before the keyboard-floor change and cannot stand as today's
number, and the app's own timer starts at focus, so it cannot see a wait between her finger and the focus.

**Open with her.** §8.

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
(`~/dev/variorum-business/planning/variorum-2.0/waves/dec23-wave/phone-sitting/timing-before-1.7.md`); the lines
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
- She is asked which she wants once it is known whether a fix exists.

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
| Q-4 | later | Which way a fix reaches her phone (§6) | waits until a fix exists |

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
| Unit S (the simulator harness and the "before" counts) | PART ONE BUILT (§10.2; spot-checked by the orchestrator: five commits, no line under `Shared/`, `Features/Write/` or `Sources/`, one Debug-only line at each of seven counted sites). Nothing run yet: every count and time is PENDING. Part two (§10.3): the Open arm is BUILT (`d686ec854`; both phone schemes, `** TEST BUILD SUCCEEDED **`, checked by the orchestrator in the build logs; spot-checked: one Debug-only line outside `Features/Perf/`, nothing under `Shared/`, `Features/Write/` or `Sources/`). Nothing run. Main (`a5b970bd1`: one Mac-only fix and notes) merged in after the build; no phone source moved, so the products stand. Next: the run under the stage's GO, planned by the stage holder for about 05:45 on 2026-12-24 |
| Unit F (the fix) | NOT STARTED: waits on Unit S, and on her word if the cause is not VM-79's |
| Unit T (the road out of the box, traced: Open, and leaving another way) | DONE by reading 2026-12-24 (§3.10; `notes/plans/fixes/vm-296-open-trace.md`, `19cf2f968`): the cause of the even wait is SUSPECTED, ranked, with the readings that would settle it. Owed: those readings (Unit M, and the Open arm of Unit S), then the diagnosis written onto VM-77 |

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

**Not done in this half, by the brief:** no test run, no simulator booted, no app launched. The stage turn is the
second half's.

| Piece | State |
|---|---|
| A · The probe hears an Open: the keyboard told to leave and gone, every keyboard notice in order, the app's own Open spans, the note's screen each time the shell makes it | BUILT (`5feb24bda`; compiled in C). That it reads right is PENDING the run |
| B · The Open's UI test, and one recorded Open | BUILT (`d97348ea8`; compiled in C). Never run. A class of its own in a file of its own; the keyboard up at the press and put away before it, turn about in one launch, the launch's first Open apart |
| C · `build-for-testing`, both schemes, Debug | **BUILT** 2026-12-24, on that code with nothing to fix: `VariorumMobile` answered `** TEST BUILD SUCCEEDED **` and `TK2SpikeUITests` answered `** TEST BUILD SUCCEEDED **`, each exit 0, no warning in this run's files. The four UI classes are in the test product and the new probe is in the Debug app. Not compiled in Release since these edits: owed before the merge request |
| D · The Open arm's run commands | WRITTEN below, after part one's; the run-file edit tried on part one's products, nothing else run |
| E · The stage turn: the tap whole (steps 1 to 4), then the Open arm, the five checks, the readings | NOT STARTED: waits on the claim line |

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
for scheme in VariorumMobile TK2SpikeUITests; do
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

## 11. Ledger

| # | Item | Status | Owner |
|---|---|---|---|
| 1 | The exception recorded as her ruling of 2026-12-23 (R-296-1) | DONE (§1) | orchestrator |
| 2 | The baseline's build and conditions checked | DONE (§3.2): not today's build; does not separate first and later taps. Superseded as the "before" by her phone's own table on today's build (§3.9) | orchestrator |
| 2a | "Editors built 4577" against "Notes opened 119" (§3.9, 4): the editor's, sent to the phone editor's study | SENT 2026-12-24 | orchestrator |
| 3 | The sitting request to P-phone through the coordinator (it leads with: Copy the readout before any Reset, since her phone has collected on today's build since 2026-11-28) | SENT 2026-12-23; what P-phone keeps is owed back | orchestrator |
| 4 | Her meaning of "going anywhere" | ANSWERED (§12): the tap, Open, and leaving the box another way | her |
| 4a | Leaving the box another way: measured at the sitting, traced with Open, not fixed (§2); a ticket at close if it has a cause of its own | OPEN | orchestrator |
| 4b | The coverage counters in the phone's Release builds (§3.8) sent on for the 1.7 run | SENT 2026-12-24 | orchestrator |
| 5 | First tap after unlock and a later tap, measured apart on her phone | NOT STARTED (Unit M) | the sitting |
| 6 | A like baseline where it can be run | NOT STARTED (Unit S) | implementer |
| 7 | A tap fix in today's layout that does not need VM-73 or VM-74, or the dependency recorded | NOT STARTED (Unit F) | architect, then implementer |
| 8 | The Open lag diagnosed, on VM-77, which stays open | TRACED BY READING (§3.10), an interim note on VM-77; the cause SUSPECTED until the Open arm and the sitting read it | orchestrator |
| 8a | The trace's side findings (two presses in one slow filing open the note twice; each thrown-away editor leaves two listeners on the save coordinator until the note is left; an Open pressed twice leaves no reading) | to be ticketed at close, the editor's ones for the editor's study | orchestrator |
| 9 | Which way a fix reaches her phone | waits (Q-4) | her |
| 10 | At close: VM-77 returned to its umbrella (VM-72), and VM-79 too if it is not fixed | owed at close | orchestrator |

## 12. Her answers and sittings (her words, as she said them)

**2026-12-24, the kickoff questions, answered in this run's tab.** These are her picks among the choices offered,
not sentences of her own.

- *Which of these waits do you mean? Pick every one that feels slow.* Offered: tapping into the box · Open, into the
  note · leaving the box another way · typing in the box. **She picked three: "Tapping into the box", "Open, into
  the note", "Leaving the box another way".** She did not pick typing in the box.
- *When is the tap into the quick note box at its worst?* Offered: right after opening or unlocking · every time ·
  always slow, worse at first · not sure. **She picked: "Always slow, worse at first".**
- *Riders: add any?* (VM-107 and VM-233 named as the nearest.) **She picked: "Add none (Recommended)".**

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
