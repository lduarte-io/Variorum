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
phone in this run. What is settled at kickoff is §3: the code on both paths is the same as the build her phone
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
| Q-1 | 2026-12-23 | What "going anywhere" means: which moves out of the box feel slow | asked at kickoff |
| Q-2 | 2026-12-23 | Whether the lag is worst right after opening or unlocking the app, or the same every time | asked at kickoff |
| Q-3 | 2026-12-23 | Riders: none offered as work (the nearby tickets sit behind her hold); hers to add | asked at kickoff |
| Q-4 | later | Which way a fix reaches her phone (§6) | waits until a fix exists |

## 9. LIVE STATUS

| Piece | State |
|---|---|
| Preflight (the wave's accepted lineup, CLAUDE.md and its canon, the master plan and in-flight table, the board snapshot, QUESTIONS #280 and its addenda, SurfaceContracts "The app", the resiliency protocol, umbrella 5's plan, audit F whole, the VM-64 record's first section, the tickets and their comments, the capture box's and the shelf's code) | DONE. `notes/QUESTIONS.md` was searched for this run's surfaces and read at #280, not read whole (it is over a megabyte). |
| Run ticket VM-296 minted; VM-79 and VM-77 seated as its sub-issues, In Progress | DONE |
| Worktree, branch pushed, in-flight row on main (`33eb0eb17`) | DONE |
| This record | DONE at kickoff; kept current |
| Announced to `dec23-stage` (received; no overlap seen); the kickoff line and the sitting request sent to the wave coordinator for P-phone | DONE 2026-12-23 |
| Her kickoff answers (§8) | PENDING |
| Unit M (her phone, the pooled sitting) | NOT STARTED: waits on the sitting |
| Unit S (the simulator harness and the "before" counts) | BRIEFED (§10.1); part one is "built", then a stage turn |
| Unit F (the fix) | NOT STARTED: waits on Unit S, and on her word if the cause is not VM-79's |
| Unit T (the Open trace) | NOT STARTED: the reading can begin; its numbers wait on Unit M |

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

### 10.2 Unit S — the implementer's closeout

*(The implementer's: LIVE STATUS first.)*

**Not done in part one, by the brief:** no test was run, no simulator booted, no app launched. Every count and every
time below is PENDING until the stage turn; so is every claim that a stand-in or a readout behaves as designed.

#### LIVE STATUS (Unit S, implementer; opened 2026-12-23)

| Piece | State |
|---|---|
| The two proposals (the fork reserved for the architect) | WRITTEN below, both PROVISIONAL |
| The run's own simulator: `vm-296-capture`, an iPhone 17 Pro on iOS 27.0 | CREATED, not booted. Its id is not written here (this repo writes no simulator id); `xcrun simctl list devices \| grep vm-296-capture` gives it |
| 1 · The counts (`Features/Perf/MobileTapProbe.swift`, one line at each counted site) | DONE, this commit: seven sites — the shell's body, the shell's page-building closure, the three root pages' bodies, the shelf's split, the box's body — the finger, the caret and the keyboard on the same clock. The Debug app builds; that the counts are right is PENDING (the stage turn). A Release build is PENDING |
| 2 · The hosted test (`VariorumMobileTests/MobileCaptureBoxTapTests.swift`, gated: `TEST_RUNNER_VM296_TAP=1`) | BUILT, this commit: one test, two arms (the stand-in at once, and animated), five taps an arm, an untouched second as the control; it asserts no count. Never run: whether the stand-in reaches the shell's probe and the layout as designed is PENDING |
| 3 · The UI test (`VariorumMobileUITests/MobileCaptureBoxTapUITests.swift`) | BUILT, this commit: `testWhatATapSetsOff` (an untouched stretch, the launch's first keyboard apart, seven taps on the box, seven on the Library's search) and `testOneTapForTheRecording`. It writes nothing. Never run: that the readout is reachable, and that the finger's times are believable, is PENDING |
| 4 · The frame-by-frame look | NOT STARTED: a one-tap test and the recording commands in part one, the frames and the table in the stage turn |
| `build-for-testing`, both schemes; a Release build of the phone app | NOT STARTED |
| The run commands, in order | NOT STARTED |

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

## 11. Ledger

| # | Item | Status | Owner |
|---|---|---|---|
| 1 | The exception recorded as her ruling of 2026-12-23 (R-296-1) | DONE (§1) | orchestrator |
| 2 | The baseline's build and conditions checked | DONE (§3.2): not today's build; does not separate first and later taps | orchestrator |
| 3 | The sitting request to P-phone through the coordinator (it leads with: Copy the readout before any Reset, since her phone has collected on today's build since 2026-11-28) | SENT 2026-12-23; what P-phone keeps is owed back | orchestrator |
| 4 | Her meaning of "going anywhere" | ASKED (Q-1) | her |
| 5 | First tap after unlock and a later tap, measured apart on her phone | NOT STARTED (Unit M) | the sitting |
| 6 | A like baseline where it can be run | NOT STARTED (Unit S) | implementer |
| 7 | A tap fix in today's layout that does not need VM-73 or VM-74, or the dependency recorded | NOT STARTED (Unit F) | architect, then implementer |
| 8 | The Open lag diagnosed, on VM-77, which stays open | NOT STARTED (Unit T) | orchestrator |
| 9 | Which way a fix reaches her phone | waits (Q-4) | her |
| 10 | At close: VM-77 returned to its umbrella (VM-72), and VM-79 too if it is not fixed | owed at close | orchestrator |

## 12. Her answers and sittings (her words, as she said them)

*(None yet.)*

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
