# VM-296 — the closeout's records, drafted with slots (a working file; it is deleted in the closeout's commit)

Written by the twelfth lead on 2026-12-25 while the gate's last turn was placed and run; nothing here is in its
final place yet. Whoever closes fills the slots, puts each draft where its heading says, and writes none again.
Each draft was written from the record as it stood at `6ba91b4a9`; read a draft against its sources only where a
slot or a later ruling touches it.

## The slots

- `{{GATE}}`: the gate's line, made of each run's own line. Its text, final unless a leg is run again:

  the whole phone target on a simulator of the run's own (iOS 26.2), on `985ac1175`: "Test run with 1359 tests in 245 suites passed after 958.197 seconds with 6 known issues." (1346 passed, 0 failed, 13 skipped, the gated speed suite, by the log; the tool's verdict as run was "VERDICT: ZERO EXECUTED (2) - 1344 test(s) executed over 1 run(s)" and is not called green: the run hung after its verdict (VX-1313), its result bundle was never finished, and the console count takes two tests of one name as one (VX-1473); the stage coordinator read the log itself and let the turn stand) · this run's seven UI tests (iOS 27.0), on `9af7a9692`, four runs, each "VERDICT: GREEN (0)": "Executed 3 tests, with 0 failures (0 unexpected) in 191.866 (191.881) seconds", "Executed 2 tests, with 0 failures (0 unexpected) in 519.490 (519.500) seconds", "Executed 1 test, with 0 failures (0 unexpected) in 380.903 (380.911) seconds", "Executed 1 test, with 0 failures (0 unexpected) in 323.644 (323.650) seconds" · the speed leg, planned for iOS 26.2: there, "Test run with 13 tests in 1 suite passed after 129.305 seconds.", "VERDICT: GREEN (0) - 13 test(s) executed over 1 run(s)"; **on iOS 27.0 the same leg is red and is not called green**: "Test run with 13 tests in 1 suite failed after 135.534 seconds with 1 issue." and, run again, "Test run with 13 tests in 1 suite failed after 133.677 seconds with 1 issue.", by one test, `aLibraryRowOpensItsNoteThroughTheShellsPush()`, "VM-69 (100k): a Library row's open reads the note ONCE — read [1.0, 2.0, 2.0, 2.0, 2.0]"; main's own products at `909921d0f` are red there by the same test with the same reads ("Test run with 13 tests in 1 suite failed after 133.282 seconds with 1 issue."), so the double read is main's own on iOS 27.0 and not this run's (VM-299). A failure on no flake list is a red gate whoever's code it is: the merge waits for her own word. Every leg ran on one code: the products built on `f7224be80`, comments only since ("comment-only: YES — 5 changed Swift file(s), each identical with comments stripped").

- `{{F1RUNS}}`: "run twice on 2026-12-25 (the short turn of 05:22 to 05:32, and the gate's second turn), both green".
- `{{PR}}`: the pull request's number, known once it is opened. `{{QN}}`: the next QUESTIONS number on latest main
  (#306 if nothing was added since #305). `{{CANON}}`: `Tools/canon-size`'s own line, run at the close.
- `{{T_SIT}}`, `{{T_AFTER}}`, `{{T_LEAVE}}`, `{{TICKETS}}`, `{{TICKETS_SHORT}}`: from the tickets below.
  `{{TICKETS}}` is the checkbox list, ordered by priority; `{{TICKETS_SHORT}}` the ids in one line.

## What every draft must now also say (the settling turn, read after the drafts were written)

The iOS 27.0 double read is named wherever the gate is: in the gate line (above), the ready line and her handoff.
Her handoff's draft already says it, in its second paragraph and its State line; keep both. **No draft may call
the gate green without these sentences:** the iOS 27.0 run is red and is called red; main's own products at
`909921d0f` are red there by the same test; the leg is green on the planned iOS 26.2; VM-299; and the merge waits for her
own word on that red. **Corrected at about 09:50 on 2026-12-25: the run does not merge on anybody's call but hers.**
The drafts below were written for a merge the same day: wherever one says "merged", "CLOSED", "closing at the
merge" or "where this run stops, the tap fix merged", it is true only after her word; until then the close is
"everything done but her word on one red that is not this run's", the master plan's row stays in flight, and
the run's tickets stay open. No draft names a session or a planning folder.

## Tickets, each on the phone's board (team VM) unless said, triaged by the labeling rule; a project or a Parked state with its reason is still to be set on each

FILED: **VX-1473** (the count that takes two tests of one name for one; Bug, Confirmed, Tests & tooling, Medium;
its project or state not yet set) · **VM-299** (the iOS 27.0 double read; Bug, Confirmed, Performance, High, Todo;
no project yet) · a sighting line on VX-1313 (Done) with the hang's sample.

OWED, as the twelfth lead would file them (titles are public copy; the body a pointer and one line):

| Ledger row | Title, in short | Kind · Evidence · Area · Priority | Note |
|---|---|---|---|
| 4a | Leaving the capture box by a tab, a swipe, a book, Today or New Note: the keyboard stays up until the filing ends; a swipe rebuilds the three pages as the finger moves; Today and New Note wait for a write first | Bug · Suspected · App shell · Medium | The trace's §4 gives it causes of its own; under VM-72. This is `{{T_LEAVE}}` |
| 8a (first) | Two presses inside one slow filing open the note twice | Bug · Suspected · App shell · Low | Traced by reading, never seen; under VM-72 |
| 8a (second) | Each thrown-away phone editor leaves two listeners on the note's save coordinator until the note is left | Debt · Suspected · Editor · Low | The editor's; related to VM-271 |
| 8a (third) + 8e | The timing readout's Open series: "Open a note → on screen" starts over at every rebuild (it read about 43 ms on an Open whose words took 777), and an Open pressed twice leaves no reading | Bug · Confirmed · Performance · Low | The readout's (VM-65) |
| 8b | The Library's search gets the keyboard back when returned to after it was left by the bar with its keyboard up | Bug · Suspected · App shell · Medium | One sighting, a simulator; its test would be `MobileHiddenPageKeyboardTests`' road without a pushed list |
| 8c + 8d | The shell builds a pushed note's or book's screen and its model again each time its size changes, a note's own keyboard included; `MobileKeyboardFloorProbe`'s comment says it does not | Bug · Confirmed · Performance · Medium | One cause for both rows (the trace's §3.3 and §9, items 3 and 4); related to VM-271 |
| 18 | `theWritingRoomHoldsAtTheLargestTextSize` sets the text size in a way that never reaches the shelf, so it tests the default size | Debt · Test-only · Tests & tooling · Low | §10.13, piece 2 |
| 25 | Two comments in the phone editor's files say the software keyboard never presents under `xcodebuild test`; `MobileShelfLayoutTests` names 430 × 932 as a phone it may not be | Debt · Confirmed · Tests & tooling · Low | §10.24's ruling 6; §14.4 |
| 3, 5, 20 | At the one sitting with her phone: both lags read on her own app, the first tap after an unlock and a later tap apart, Open, the same taps on video beside the Library's search and another app's field, her verdict after each | Task · Performance · Medium | Hers, with the phone editor's study; this is `{{T_SIT}}` |
| 22, 9 | On the first phone build that carries the tap fix: the tap as she sees it, and whether a slow tap (1.5 to 1.7 s on her table) still opens the box before the keyboard has its room | Task · Performance · Medium | Hers; this is `{{T_AFTER}}` |

AT THE MERGE: VM-296 Done (it rides the pull request); VM-77 back under VM-72, Todo, its diagnosis already on it;
VM-79 under VM-72 in Needs Lillian, with a comment saying what shipped, the band (Q-8) and the question whether it
closes on that.

## Still to do at the close, beside placing these drafts

Her questions page read and made true (one correction owed: finding 1's test has run twice; the gate; VM-299) ·
the record's status banner flipped to CLOSED, §8, §9 and §11's rows brought level with the tickets' numbers · the
handoff file's own closing block · `git pull` in the main checkout and the board snapshot, owed since the twelfth
lead's takeover · main taken into the branch once, right before the closeout's commit (notes only since
`03f9c121b`) · the outgoing "Latest closeout" paragraph of the master plan rolled into
`notes/PhaseCloseoutArchive.md` and this run's in-flight row retired · `Tools/canon-size` · the pull request opened
before the closeout's last notes commit · the ready line: one whole commit, the commit of each gate leg and of the
Release compile, `f7224be80`, `git diff --stat <the gate's commit>..<the ready commit> -- . ':!notes'` (empty) and
`Tools/comment-only`'s line · what was noticed that would make the app better for a writer, to the coordinator.

---

## DRAFT 1 — `notes/handoffs/vm-296-handoff.md`, whole

# VM-296 handoff — the phone's quick note box: the tap opens in one motion; neither wait is measured on your phone yet (2026-12-25)

**State: ready but for your go (2026-12-25).** The tap fix you chose is built and reviewed, and its merge gate is read whole, with one failing speed test on iOS 27 beside it that is not this fix's (the third point below). **Nothing merges until you say so:** the pull request is #{{PR}}, and it waits for your word on that one failing test. The record is `notes/plans/fixes/vm-296-capture-box-lags.md`, FOR A LATER READER at its top.

**What is not done, first. Merged is not done.**

- **Neither lag has been measured on your phone in this run.** Not the tap into the box (the first tap after an unlock and a later tap, apart), not Open, and none with your verdict beside it. What exists from your phone is its own earlier timing table, which you copied on 2026-12-24 before 1.7 reached the phone (the record's section 3.9): tap to keyboard up, a median of 456 ms over 85 taps; Open to the note on screen, 682 ms; Open to a keyboard in the note, 1169 ms. Every other number in this run was read on a simulator.
- **The fix is not on your phone.** What you feel today is the released build. The fix reaches your phone with the next phone build, as the option you chose says. Nothing was installed on your phone for this run.
- **On iOS 27 the phone app reads a very long note twice when it is opened from a Library row, and this merge does not mend it.** One speed test fails for that reason on the iOS 27.0 simulator, on main's code without this fix exactly as with it, so it is not this fix's doing; on iOS 26.2, where the gate's speed runs were planned, all thirteen pass. It is ticketed (VM-299, High) and not traced. A failing test in the merge gate is yours alone to pass, whoever's code it is, so the merge waits for your word: merge beside it, or have it traced first.
- **Your report is not settled.** On 2026-12-24 you wrote: "I also want to say that I don't get what the deal is with "the wait is ios raising its keyboard". on other apps, when i click a field to enter, it moves up smoothly and constantly and the keyboard is instantly up. on variorum, there's a distinct lag after pressing before the keyboard is raised". Nothing here says the wait is iOS's. What was measured and what was seen is item 4; your phone, on video, decides.
- **Open is not fixed.** You ruled trace only. Its cause is found and written on VM-77, which stays open.
- **Where this run stops for now, the tap fix merged, was set for the whole window of work, not by anything your phone showed.** What is left waits for the one sitting with your phone and for the next phone build.

## Your checklist

1. **What changes for you, once a phone build carries it.** Tap into the quick note box. Today the box's dashed frame vanishes, the hint and the caret drop out for a moment, and a flat frame grows up over your books: the box is resized twice, on two clocks. With the fix the box stays one line while the keyboard takes its room, then opens once, to the same height it settles at today. **The wait is not shorter**, and the option you chose said so: "The tap becomes one clean motion; the wait is unchanged."
2. **Three questions wait for you; none held the merge.** Each is on your questions page.
   - **The band.** What is still not right on screen after the fix is the shell's, which your answer left out: a band in the bar's colour stands across the page for about a quarter of a second before the bar reaches it, and the box passes behind it for about 0.08 s, its hint hidden in one picture. Leave it; have the bar's part traced and brought to you before any line of it is written; or make the box jump to its place instead of riding.
   - **Open.** Its wait is the note's call for the keyboard while the box's keyboard is still leaving: on the simulator an Open made with the keyboard already put away shows your words 0.7 s sooner. Do you want the cure brought to you as a proposal now, or left on VM-77 for the phone's wave 2?
   - **VM-79.** Its title says tapping into the box no longer lays out all three pages again. The fix does not do that: the pages are the shell's, and the measuring showed that work costs no wait. What shipped is the look of the rise, as you chose. Does VM-79 close on that? Unanswered, it stays open in Needs Lillian with what was found.
3. **Three calls are built provisional (QUESTIONS #{{QN}}); each is yours to reverse.**
   - **The box rides up on the bar and opens as it goes** (P-296-F1), since your answer asks for one motion. The other arm: it jumps to its new foot and grows there, 294 points between two pictures, and never meets the band.
   - **With no software keyboard the box opens half a second after the tap,** where today it opens at once (P-296-F2). You answered this one on 2026-12-24: "let's assume there's no hardware keyboard attached. I don't want to build for that eventuality at the moment." It stays as built.
   - **Two timings that are not numbers you ruled** (P-296-F3): the box waits until the room under it has stood still for 30 ms, and opens after 500 ms whatever happened. Both were read from a simulator's recorded rises. **What that means on a slow tap:** your phone's own table has taps where the keyboard took 1.5 to 1.7 s, so on such a tap the box may open in the whole page before the keyboard takes its room, and that tap would look as it does today. It is read on the first phone build that carries the fix ({{T_AFTER}}).
4. **What your report met.**
   - **Measured, on a simulator** (its own log, a Debug build, one other app, the system's moments and not what an eye sees): from your touch to the keyboard standing, the quick note box and Contacts' search field are level within three thousandths of a second, on today's app and on the fix.
   - **For the moment the keyboard starts to move there is no result.** The check written before the run does not pass by its letter, the system's mark for the start does not sit the same way in the two apps, and every reading the saved logs allow is smaller than one picture on the screen.
   - **A call made for you, yours to reverse:** no further timed window on the simulator is asked for, because the stretch left open is under one picture whichever way it falls.
   - **Seen in one recorded clip, as seen and not as a finding:** other apps' search fields lighten within 15 to 33 ms of the touch; the app's own three fields show nothing on the glass until the caret, 110 to 128 ms after it. It is the first thing in this run that speaks to what you describe. Nothing is built from it without your word: how the box answers a touch is yours.
5. **One road is tested and not walked: a tap made right after a note's keyboard.** The review suspected the box might open too early there and lose height. The test written for it is green: {{F1RUNS}}, each on a simulator, its line "NOT SEEN: the system gave the page the keyboard's whole room". Nobody has walked that road by hand.
6. **At the sitting with your phone ({{T_SIT}}).** This run's readings are its first step, on your own app as 1.7 has it. On video: a later tap, the first tap after a launch and after an unlock, one Open by Return with the keyboard up, and the same tap in the Library's search field and in another app's field, so that the first change on the glass after your touch shows in each; your verdict after each; three Opens and a Copy of the timing table (never a Reset before a Copy). If you would rather not film: your verdict after each, where the wait is, and the table.
7. **The ticket that needs your call:** VM-79, in Needs Lillian (item 2).

## What the run did

- **Measured on a simulator what a tap sets off,** with a counter that exists in test builds only. On a later tap the box takes the same time as a plain field inside the app (565 against 561 ms from the touch to the keyboard up); as a launch's first keyboard both wait about 220 ms longer, and the box is no slower there. So the fix could mend how the rise looks and not how long it takes, which is what was put to you.
- **Traced Open** from the press to a keyboard you can type on (`notes/plans/fixes/vm-296-open-trace.md`) and showed its cause on the simulator. Not fixed, by your ruling.
- **Traced leaving the box another way** (a tab, a swipe, a book, Today, New Note), your third pick at the kickoff. Not fixed: {{T_LEAVE}}.
- **Built the fix in the box and the shelf under it only** (`MobileQuickNote.swift`, `MobileShelfView.swift`, `MobileShelfLayout.swift`). The shelf hears no keyboard notice; the box's model is untouched; the settled heights are today's.
- **What the merge touches in the shell: a measuring probe's counting sites and nothing else.** Five one-line sites (three in `MobileShellView.swift`, one each in `MobileLibraryView.swift` and `MobileStarredView.swift`). The probe counts in Debug builds only, and only when a test turns it on. In a Release build each site is one empty call; the app's behaviour never depends on it. No line under the phone's Write feature or the shared editor code changed, a comment included.
- **Tests.** One test of a real tap on a real keyboard (`MobileCaptureBoxRiseUITests`) fails on today's code and passes on the fix, three turns running; thirteen new tests of the shelf's rule run in every ordinary phone run. One recorded tap on the fix was looked at picture by picture: the box's frame is drawn in every picture and it moves once.
- **Reviews.** The measuring code: two rounds (one major in the first, taken; none in the second). The fix: one round, no blocker and no major, six minor and four nits, each with a written disposition; then a fresh reader over every later commit (no blocker, no major, one minor, eight nits) and the lead's own line-by-line check.
- **The merge gate, each run's own line.** {{GATE}}
- **The phone app compiles for release:** "** BUILD SUCCEEDED **" (2026-12-25, on `9af7a9692`; the simulator's SDK, unsigned).

## Your rulings, against what shipped

- **R-296-1 (2026-12-23, "let's go with a for both."): measure both at the phone sitting, fix the tap lag now if today's layout allows it without touching the editor, and only trace the Open lag.** Measured on your phone: not yet (first in this file). The tap: fixed in today's layout, with no line of the editor's. Open: traced only.
- **R-296-2 (2026-12-24, an option you chose): "In the box and the shelf under it only. The tap becomes one clean motion; the wait is unchanged. It reaches your phone with the next phone build. If the wait itself is what bothers you, this will not cure it."**
  - "In the box and the shelf under it only": so built, with the probe's counting sites in the shell as said above.
  - "One clean motion": so on the simulator's recorded tap. The band that still shows is the shell's (item 2).
  - "The wait is unchanged": so with a software keyboard, on a simulator. With a hardware keyboard the box now opens half a second after the tap (your answer of 2026-12-24 leaves it); on a tap whose keyboard takes longer than half a second the box opens as it does today (item 3).
  - "With the next phone build": nothing was installed.
- **R-296-3 (2026-12-24): nothing is built for a hardware keyboard.** As built.
- **R-296-4 (2026-12-24, "that's fine it's not a secret 2.0 is coming out."): the branch's earlier commits stay.** History was not rewritten.

## Tickets filed

{{TICKETS}}

## For a later session

The record's first section is the whole state. The first turn's test log, with the sample of the test tool's hang, is kept in the main checkout's ignored `App/Variorum/DerivedData/vm-296-evidence/` until VX-1313 and VX-1473 close. MOBILE PARITY: the phone's own change; the Mac's capture boxes are untouched and owe nothing. `Tools/canon-size`: "{{CANON}}".

---

## DRAFT 2 — the record's FOR A LATER READER, replacing that section whole

## FOR A LATER READER

*(Written at the closeout, 2026-12-25. Everything under this section is the run's working record, kept as written; a later session reads this section and no more unless it reopens the fix.)*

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

**Her rulings (§12, her words).** R-296-1, the exception · R-296-2, fix it now, box only, reaching her phone with the next phone build · R-296-3, nothing is built for a hardware keyboard · R-296-4, the branch's earlier commits stay. PROVISIONAL, QUESTIONS #{{QN}}: P-296-F1 (the box rides and does not jump), P-296-F2 (half a second with no software keyboard), P-296-F3 (30 ms and 500 ms; a tap whose keyboard takes longer than half a second opens as today).

**The evidence that matters.**
- The pin red on today's tree and green on the fix in three turns (§10.10, §10.13, §10.16). The recorded tap walked picture by picture on a simulator: the frame drawn in every picture, one motion (§10.10, "The turn's readings").
- A tap made right after a note's keyboard: tested, {{F1RUNS}}, each on a simulator, "NOT SEEN: the system gave the page the keyboard's whole room"; never walked (§10.21's ruling 20).
- The ladder (§14): the measuring code two rounds; the fix one round with no blocker and no major, then a sanity pass and a line-by-line check over every later commit.
- The merge gate. {{GATE}}
- The phone app's Release compile on `9af7a9692`: "** BUILD SUCCEEDED **".

**Open, in order.**
1. Nothing of this run is measured on her phone. Both lags are read at the one sitting with her phone: the first tap after an unlock and a later tap apart, Open, the same taps on video beside another field, her verdict after each ({{T_SIT}}).
2. The fix reaches her phone with the next phone build; the half-second backstop is read there beside her slowest taps ({{T_AFTER}}).
3. Hers to answer, holding nothing: the band in the bar's colour that the shell still shows (Q-8); Open as a proposal (Q-6); whether VM-79 closes on what shipped (VM-79, Needs Lillian).
4. Tickets born: {{TICKETS_SHORT}}.
5. Kept until VX-1313 and VX-1473 close: the gate's first turn's log and the hang's sample, in the main checkout's ignored `App/Variorum/DerivedData/vm-296-evidence/`.

---

## DRAFT 3 — `notes/QUESTIONS.md`, appended on latest main

#{{QN}} — **THE VM-296 BUNDLE (the phone's quick note box: the tap opens in one motion, and its two lags are traced; built 2026-12-23/25; the record `notes/plans/fixes/vm-296-capture-box-lags.md`, FOR A LATER READER at its top; her handoff `notes/handoffs/vm-296-handoff.md`).** Ruled: R-296-1 (2026-12-23, the narrow exception for VM-79 and VM-77: "let's go with a for both."), R-296-2 (2026-12-24, an option she chose: "Fix it now, box only (Recommended)"), R-296-3 (2026-12-24: "let's assume there's no hardware keyboard attached. I don't want to build for that eventuality at the moment."), R-296-4 (2026-12-24, the branch's earlier commits stay: "that's fine it's not a secret 2.0 is coming out."). Open, each PROVISIONAL as built or waiting for her word; none held the merge:
- **P-296-F1 — the box rides up on the bar and opens as it goes.** Her answer asks for one motion. On the way it passes behind a strip of the bar's colour that the shell puts in place early, so the hint is out of sight for a picture or two. The other arm: the box cuts to its new foot and grows there. It never meets the strip, and it changes place by 294 points between two pictures.
- **P-296-F2 — with no software keyboard the box opens half a second after the tap.** One rule and no listener; today it opens at once. The other arm: the shelf hears one keyboard notice as a signal ("announced, and no room was taken: open now"), which costs a listener; the notice would decide no height. R-296-3 leaves it as built.
- **P-296-F3 — the two numbers, 30 ms and 500 ms.** They live in `MobileShelfLayout` with what each was read from, a simulator's recorded rises; neither is a number she has ruled. The other arm of the first: longer, and the box starts to open later on every tap; shorter, and a room changed twice opens it twice. Of the second: shorter, and a slow first keyboard meets a box already open; longer, and a hardware keyboard waits longer. **Beside her phone's own table:** from the caret to the keyboard up her slowest taps read 1.5 to 1.7 s, so on such a tap the box may open in the whole page before the keyboard takes its room, and that tap would look as it does today; read on the first phone build that carries the fix ({{T_AFTER}}).
- **The band (Q-8).** What is still on screen after the fix is the shell's: a band in the bar's colour stands across the page for about a quarter of a second before the bar reaches it, and the box passes behind it for about 0.08 s, the hint wholly hidden in one picture. Leave it, have the bar's part traced and brought to her before any line of it is written, or make the box jump (P-296-F1's other arm). Asked 2026-12-24; unanswered.
- **Open as a proposal (Q-6).** Her ruling is trace only. The cause is shown on a simulator: the note asks for the keyboard while the box's keyboard is still leaving. Does she want the cure brought to her as a proposal now, or left on VM-77 for the phone's wave 2? Asked 2026-12-24; unanswered.
- **Whether VM-79 closes on what shipped.** Its title says the three pages are no longer laid out again; the fix does not do that, and the measuring showed that work costs no wait. What shipped is the look of the rise, as she chose. Asked 2026-12-25; unanswered, so VM-79 stays open in Needs Lillian with what was found.
- **Her report of 2026-12-24 is not settled** ("on other apps, when i click a field to enter, it moves up smoothly and constantly and the keyboard is instantly up. on variorum, there's a distinct lag after pressing before the keyboard is raised"). On a simulator, from the touch to the keyboard standing, the box and Contacts' search field are level within 3 ms on today's code and on the fix; for the keyboard's start there is no result, every reading the saved logs allow being under one picture. Her phone's video decides ({{T_SIT}}). **A call made for her, hers to reverse:** no further timed window on the simulator is asked for.
- **Seen in one recorded clip, as seen and not a finding:** other apps' search fields lighten within 15 to 33 ms of the touch; the app's own three fields show nothing on the glass until the caret, 110 to 128 ms after it. Nothing is built from it without her word: how the box answers a touch is hers.
- **How the rise test's line about the shell's mend is read** (`MobileCaptureBoxRiseUITests`, the record's section 14.4, row 1): a "SEEN" line counts as a mend seen only where the heights printed beside it show the box's height not held by the six-line floor; otherwise it is read as NOT TOLD. The run on file printed NOT SEEN.

---

## DRAFT 4 — the contract line, the living record's entry, the master plan's paragraph, the finals line (each under its `@@` mark)

@@SURFACE (appended to SurfaceContracts, The app, "The phone's bottom bar", after "(VM-260).")
 **The capture box opens once:** tapped, it stays one line while the keyboard takes its room and opens to its writing height when the room under it has stood still, never at a height it will not keep; with no software keyboard it opens half a second after the tap (`notes/plans/fixes/vm-296-capture-box-lags.md`; PROVISIONAL, QUESTIONS #{{QN}}).
@@RECORD (appended to AppSpecRecord)

## VM-296 — Run: the phone's quick note box opens in one motion, and its two lags are traced (2026-12-23/25, /architect-phase, an effort of the wave she accepted on 2026-12-23; branch `vm-296-capture-box-lags`; PR #{{PR}}; the record `notes/plans/fixes/vm-296-capture-box-lags.md`, FOR A LATER READER at its top)

Her report of 2026-12-23: "there's still awful lag on the phone when clicking into the quicknote box and going anywhere". Two tickets matched, VM-79 (the tap into the capture box) and VM-77 (Open from the box into a note), both behind her hold on the phone's wave 2. **Her ruling R-296-1 (2026-12-23), the narrow exception, for these two tickets only:** the choice was put as (a) measure both at the phone sitting, fix the tap lag now if today's layout allows it without touching the editor, and only trace the Open lag, or (b) keep the hold; her answer, "let's go with a for both." **R-296-2 (2026-12-24, by choosing an option; she typed nothing):** "Fix it now, box only (Recommended)", the option reading whole: "In the box and the shelf under it only. The tap becomes one clean motion; the wait is unchanged. It reaches your phone with the next phone build. If the wait itself is what bothers you, this will not cure it." **R-296-3 (2026-12-24), on the half second a hardware keyboard now waits:** "let's assume there's no hardware keyboard attached. I don't want to build for that eventuality at the moment." **R-296-4 (2026-12-24), on earlier commits of the branch that name private planning folders:** "that's fine it's not a secret 2.0 is coming out." **Her report of 2026-12-24, which this run has not settled:** "I also want to say that I don't get what the deal is with "the wait is ios raising its keyboard". on other apps, when i click a field to enter, it moves up smoothly and constantly and the keyboard is instantly up. on variorum, there's a distinct lag after pressing before the keyboard is raised". Three calls stay hers and PROVISIONAL as built, QUESTIONS #{{QN}}: P-296-F1 (the box rides and does not jump), P-296-F2 (half a second with no software keyboard; R-296-3 leaves it), P-296-F3 (30 ms and 500 ms).

**§12 The app (SurfaceContracts, "The phone's bottom bar") — when the phone's capture box opens.** No contract line said when the box opens; one does now. Before: at the caret the shelf went from one line to its open split, sized against the whole page and animated, and the keyboard's rise then shrank the page and the split landed on it unanimated, so the box moved twice on two clocks and its frame was drawn at a height below zero for half the motion. Built: the box stays one line until the room under it has changed and stood still for 30 ms, then opens once in that room; after 500 ms it opens whatever happened, which is the road with no software keyboard and the fallback for a keyboard slower than that. The shelf hears no keyboard notice, the box's model is untouched, and the settled heights are the same. In the shell's files the merge adds only the counting sites of a measuring probe (`MobileTapProbe`: it counts in Debug builds only, and each site is one empty call in Release); nothing under the phone's Write feature or `Shared/EditorBrain` changed. What still shows on screen is the shell's, a band in the bar's colour standing early, and is put to her.

**What was measured, and what was not.** On a simulator: on a later tap the box takes the same time as a plain field in the app (565 against 561 ms from the touch to the keyboard up), and as a launch's first keyboard both wait about 220 ms longer; beside Contacts' search field the box is level within 3 ms to the keyboard standing, on today's code and on the fix, and for the keyboard's start there is no result (the system's mark for the start does not sit alike in the two apps, and every reading the logs allow is under one picture). Seen in one clip and measured by nothing: other apps' fields lighten within 15 to 33 ms of the touch, the app's own show nothing until the caret, 110 to 128 ms after it. Open's cause, shown on a simulator and written on VM-77: the note asks for the keyboard while the box's keyboard is still leaving; an Open made with the keyboard already away shows her words 0.7 s sooner. **Not measured: anything on her phone in this run.** Her phone's own earlier table is the only reading from it (tap to keyboard up, median 456 ms); the two lags, the first tap after an unlock and a later tap apart, wait for the one sitting with her phone, and the fix reaches her phone with the next phone build.

**Cast, ladder, gates.** Fable orchestrated, twelve leads in sequence at written seams; a fresh opus-implementer per unit; a fresh opus-reviewer per round. The ladder for the measuring code: 0 BLOCKER · 1 MAJOR · 5 MINOR · 4 NIT, then 0 · 0 · 4 · 3. For the fix: one round, 0 · 0 · 6 · 4, one fix round, then a fresh implementer's sanity pass over every later commit (0 · 0 · 1 · 8) and the orchestrator's line-by-line check. The pin (`MobileCaptureBoxRiseUITests`) red on today's tree and green on the fix in three turns; the recorded tap walked picture by picture on a simulator. A tap made right after a note's keyboard: tested, {{F1RUNS}}, never walked. The merge gate: {{GATE}} The phone app's Release compile on `9af7a9692`: "** BUILD SUCCEEDED **". `Tools/canon-size`: "{{CANON}}".

**Tickets.** Closing at the merge: VM-296. Staying open: VM-77 (back under VM-72 with the diagnosis) and VM-79 (Needs Lillian: whether it closes on what shipped). Born: {{TICKETS_SHORT}}. MOBILE PARITY: the phone's own change; the Mac's capture boxes are untouched and owe nothing.
@@PLAN (the master plan's "Latest closeout", replacing the outgoing paragraph, which rolls into PhaseCloseoutArchive)
**→ VM-296 — CLOSED 2026-12-25 — THE PHONE'S QUICK NOTE BOX OPENS IN ONE MOTION; ITS TWO LAGS ARE TRACED AND NOT YET MEASURED ON HER PHONE (the record `notes/plans/fixes/vm-296-capture-box-lags.md`, FOR A LATER READER at its top; /architect-phase, an effort of the wave she accepted on 2026-12-23; PR #{{PR}}).** Her report: "there's still awful lag on the phone when clicking into the quicknote box and going anywhere". Her narrow exception to the hold on the phone's wave 2, for VM-79 and VM-77 only: measure both on her phone, fix the tap now if today's layout allows it without touching the editor, only trace Open. Her choice for the tap: fix it now, in the box and the shelf under it only. Built: tapped, the box stays one line while the keyboard takes its room and opens once when the room under it has stood still, where it used to move twice on two clocks; the wait is not shorter, as the option she chose said. Open's cause is traced and written on VM-77: the note asks for the keyboard while the box's keyboard is still leaving. **Not done:** nothing of this run is measured on her phone, and the fix is not on it; both wait for the one sitting with her phone and the next phone build. Her report that other apps raise the keyboard at once is not settled: on a simulator the box is level with another app's field to the keyboard standing, there is no result for its start, and her phone's video decides. Three calls are PROVISIONAL (QUESTIONS #{{QN}}) and three questions wait for her, holding nothing: the band the shell still shows, Open as a proposal, whether VM-79 closes on what shipped. One review round on the fix, no blocker and no major. The gate: {{GATE}} The phone app's Release compile on `9af7a9692`: "** BUILD SUCCEEDED **". Tickets born: {{TICKETS_SHORT}}. MOBILE PARITY: the phone's own change; the Mac owes nothing. Her handoff: `notes/handoffs/vm-296-handoff.md`.
@@FINALS (appended to run-finals-ledger)

- **2026-12-25 · VM-296 — Run: the phone's quick note box opens in one motion, and its two lags are traced** (PR #{{PR}}): /architect-phase, an effort of the wave she accepted on 2026-12-23, a stage coordinator holding the screen; Fable orchestrated, twelve leads in sequence; a fresh opus-implementer per unit, a fresh opus-reviewer per round. The ladder for the measuring code: R1 0B/1M/5m/4n → R2 0B/0M/4m/3n. For the fix: R1 0B/0M/6m/4n, one fix round, then a sanity pass over every later commit (0B/0M/1m/8n) and the orchestrator's line-by-line check; no second round earned. Red on today's tree and green on the fix, three turns: the pin `MobileCaptureBoxRiseUITests`. A tap made right after a note's keyboard: "Executed 3 tests, with 0 failures (0 unexpected) in 195.261 (195.285) seconds", its line "NOT SEEN: the system gave the page the keyboard's whole room"; tested, {{F1RUNS}}, never walked. The comparison with another app's field: level within 3 ms to the keyboard standing; no result for its start. The gate: {{GATE}} The phone app's Release compile on `9af7a9692`: "** BUILD SUCCEEDED **". Nothing measured on her phone in the run.
