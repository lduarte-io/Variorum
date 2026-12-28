# VM-296: cold review, round 3 (stage 2, round 1)

**STATUS: DONE.** 0 BLOCKER, 0 MAJOR, 6 MINOR, 4 NIT. Read at `b47e36a98` against merge base `a5b970bd1`.
Reading only: nothing was built, run or booted. The numbers below were worked out from the printed lines in the committed readings files.

**Seams:** the diff touches no `Sync/`, custody, schema, protection or editor-seam line, and no default's meaning. So SyncSpec, CastleRules
and TEXTKIT2_NOTES were not owed and were not read. The diff changes three app files that behave (`MobileShelfLayout`, `MobileShelfView`,
`MobileQuickNote`'s face). The rest is the Debug probe, tests, instruments and records.

**Read in part:** the record is over 460 KB. I read §1 to §6, §3.11 to §3.13, §7 to §9, §10.9, §10.10, the readings of §10.13 and §10.16, §10.18 to
§10.20 and §11 to §14. I did not read the closed briefs and turn commands of §10.1 to §10.8, §10.11, §10.12, §10.14, §10.15 and §10.17.
Of the canon that is not auto-loaded I read SurfaceContracts "The app", MobileSoul §1 to §5, the in-flight row and the QUESTIONS entries on the shelf; the rest I searched for
the box and the shelf. Her questions page is outside this worktree and was not read.

"Record" is `notes/plans/fixes/vm-296-capture-box-lags.md`. "Reader" is `notes/plans/fixes/vm-296-keyboard-log.py`.

## Findings

### 1. [MINOR, SUSPECTED] `MobileShelfLayout.swift:275-280`; record 2606 and 2507-2509: on the first keyboard after a note's, the box is likely to open in a room that is about to shrink, and the record says it does not

**What is wrong.** The record's table of inputs says that after a note's keyboard the box "opens once, in the last room". That row is held only by
`aRoomStillChangingIsWaitedOut`, where the clock is in the test's hand and both changes come before it is rung. So the test cannot say which comes
first in the app. The lines on file say the opening does.

**Evidence.**
- *The second change is late and eased.* The shell hears the shortfall by its probe and writes it inside `withAnimation(.easeOut(duration: 0.25))`
  (`MobileShellView.swift:394-396`). The lift then goes into the band's frame height (`:279-283`, `:338`). An eased height does not move in the pass
  that writes it; the first eased step needs a display frame after that pass is committed. VM-260's own log read such a change over about nine frames
  (`vm-260-phone-look.md`, A-260-19).
- *The box opens before that.* From the 15 rises on the fix in the three readings files, in ms after the room is first taken:

  | | The shell's reading pass | The box opens | The main thread's hold ends |
  |---|---|---|---|
  | The nine later taps | 26 to 34 | 52 to 74 | 48 to 82 |
  | The words test's three | 20 to 43 | 49 to 79 | 49 to 87 |
  | A launch's first, three | 44 to 76 | 86 to 89 | 103 to 128 |

  In 9 of the 15 the box opens before the hold is over. In the other 6 it opens within 6 ms of the end. An eased step can hardly come sooner.
- *What follows.* The box opens in the short room, then loses height as the ease runs. With the pin's library (two books) the split gives 300, then 248.
  That breaks the unit's own rule: never above the height it settles at.
- *How much.* 52 pt on a near-empty shelf. With four books or more it is about 12 pt (216, then 204), since the books' half and the six-line floor
  take over. It is smaller than today's fault, so this is no regression.
- *Not known:* whether iOS 27 still comes out 52 pt short. VM-260 saw it on 26.2, and no rise after a note's keyboard has been read in this run. The contract names that rise as a case of its own (SurfaceContracts, "The phone's bottom bar").
- The beat's comment says about two frames tell a standing room from one changed again. No rise on file has a room that changes twice.

**The pin that would prove it:** a third test in `MobileCaptureBoxRiseUITests`: open a note for writing, go Back, tap the box, and hold the heights to
`faults(ofTheRise:)`. Red on the fix means the finding is real, and the beat (P-296-F3) is then too short for this road. Green means it is hollow.

**Fix.** Write that test before the gate, whose turn runs the class anyway. Until it has run, the table's row should say "not known".

### 2. [MINOR, SUSPECTED] record 2588, §12 R-296-2, reader 388-392: the lines on file lean toward a slightly longer wait on the fix, and nothing says so

**What is wrong.** She chose an option that says "the wait is unchanged". The record says the keyboard comes "no sooner". It does not say that it may come later,
and its own lines point that way.

**Evidence.** The pin's nine later taps on each tree, three turns, same boots (medians):

| | Today's tree | The fix |
|---|---|---|
| Touch to keyboard up | 566 ms | 579 ms |
| The app's own span | 458 (454 to 478) | 469 (450 to 520) |
| The span, turn by turn | 458 · 456 · 473 | 476 · 457 · 471 |

- The first turn gives most of it: two of the fix's three taps rose about 17 ms, one picture, longer.
- **It may be nothing.** No window was quiet, today's tree always ran first, and the turns do not agree. I can trace no mechanism.
- The timed control can answer it (12 box taps a tree, the trees turn about, a quiet window). But the reader never lays the box on the fix beside the box
  on today's tree. Its "two trees" line compares only the gaps to Contacts, and prints "the same" for anything under 17 ms. A slowdown of 11 to 13 ms would
  be told to her as "alike".

**Fix.** Add one reader line, the box on the fix less the box on today's tree, for the start and for the standing, with its number. The reader is outside the build
and can be mended after the turn. This is a measurement, not a bug with a pin.

### 3. [MINOR] reader 50-54 and 376; record §10.18 ruling 14, 4165 and 4564: the 11 ms "lean" was read on the fix alone and is added to today's tree too

**What is wrong.** The one clip behind it (`k-untimed`) ran on the fix. `outcome()` adds the same 11 ms to both trees, and neither the ruling, the reader's comment nor the line it
prints says so. The lean is most of the 17 ms, so it can decide between "within one picture" and "at the edge" for a tree on which it was never read.

**Evidence.**
- Reader 372-377 loops over the trees with `LEAN[field]`. Record §10.19's table of the turn gives the tree as "the fix".
- The two trees do different work on the main thread as the keyboard starts, so an equal lean is an assumption.
- The count is also off. The committed clip lines give our seven rises as 65, 65, 67, 66, 66, 64, 65: median 65, not 66. 66 is the median of the **five** that
  are later taps and returns, which is what the reader's comment says it used. The record says "seven rises" (4165, 4564) and "ten" with Contacts' three (4191).

**Fix.** It can be settled with no stage. Clips of our app on both trees are on disk (`tap.mp4` and `caret-old.mp4` on today's; `rise-after.mp4` and
`caret-new.mp4` on the fix), and the kept log copy has files from those times. Run the reader's `clip` on them, niced. If the trees agree, say so beside `LEAN`.
If not, today's tree gets no carried number. Correct "seven" to "five" and "ten" to "eight".

### 4. [MINOR, SUSPECTED] `MobileShelfLayout.swift:282-288`; record 2504-2506 and 2586: the half-second backstop leaves out her phone's own table

**What is wrong.** The number is read from the simulator only, and the record says of a slower keyboard "her phone's is not known". §3.9 has a bound for it.

**Evidence.**
- On her phone the app's span from the caret to the keyboard up reached 1674, 1477 and 1613 ms on the three builds in the table. On the simulator the rise is about 400 ms, and the
  room is taken about 17 ms before the announcement. By that measure one tap on each build had some 1.1 to 1.3 seconds between the caret and the room: more than twice the backstop.
- On such a tap the box opens in the whole page and is then cut down. She says the tap is "worse at first", and that is the kind of tap this would be.
- **Not traced:** whether her main thread is held in that second. If it is, the wait has not begun and the beat is used instead, as on the simulator.
- The reason to keep the number short has gone. It was weighed against a hardware keyboard's wait, and R-296-3 says nothing is built for that now.
- A longer one is not free: the existing pins wait 0.8 s of real time for the box to open (`MobileShelfLayoutTests.swift:168`), so they would need the shelf's `sleep` handed in.

**Fix.** Put this in P-296-F3's QUESTIONS entry with her table's numbers, and say whether the reason for 500 still stands. Ask of the sitting one launch's first tap on
the build that has the fix. At the rule's level a pin exists already (a keyboard that takes room from an open box); what is missing is the reading.

### 5. [MINOR] reader 118-135 and 303-305; record 4351, 4353, 4201, 4532: two of the checks written before the run are not made, and "each once a tap" was not checked for two of the five lines

**Evidence.**
- *Item 6, check 5:* a line "missing, doubled or out of order" spoils the tap. `first()` returns the count, but only the announcement's and the standing's are used
  (128-134). The counts of "asks" (127) and "starts" (131) are dropped. "Starts" is the headline moment, so a doubled one is read as the first of the two in silence.
- So "Contacts writes the five lines, each once a tap" is not shown for those two. The committed lines file cannot show it either: it holds only the first line found.
- *Item 6, check 7:* in the timed turn Contacts' taps after a sheet are spoiled. The reader prints the sheets (303-305) and spoils nothing. The test counts sheets only when it opens the app,
  so one that comes later is not seen.
- A `--load` name that matches no run is printed and then ignored (257-263), so a mistyped name would let a spoiled run count.

**Fix.** Before the timed turn's outcome is read: spoil on a doubled "asks" or "starts", spoil on a sheet, and stop on an unknown load name. Then run the reader again on the untimed log
and let it say "each once".

### 6. [MINOR] record 604 and 236: the state texts are behind again

The third time for this class (round 1, finding 6; round 2, finding 4).
- §9's row for the control says "no test has run and nothing was booted" and lists the untimed turn as owed. It ran at 01:06 (§10.19), and the handoff has it right. FOR A LATER READER
  names §9 as "the current state".
- §3.11 still opens with "**The wait for the keyboard is the keyboard's.**" in bold, with nothing beside it. Ledger row 20 says that was never a finding. Her report of 23:36 was made against that
  very reading, and a reader sent to §3.11 meets it first.

**Fix.** Bring the row up to date. Put one clause at §3.11's bullet pointing to row 20, and leave the rest of it as the reading it was.

### 7. [NIT] `MobileQuickNoteTests.swift:1054-1055`; `MobileQuickNote.swift:224-228` and `1131-1132`: comments the fix made stale

- The test says a box hosted with a writing height is "the shelf's real shape, where the box's two states … are live". The shelf now also hands `isOpen`. These three tests (1056, 1103, 1151) take the
  `nil` arm, where the box opens at the caret. The app never takes that arm.
- `isFocused`'s comment, and the face's, say the shelf sizes its two regions from the caret. It now sizes them from the room it opened the box in; the caret only asks.

**Fix.** Correct the comments in the owed comment pass. The tests' calls can stay.

### 8. [NIT] `MobileShelfLayout.swift:280, 287`: "PROVISIONAL (P-296-F3)" is a status word in code

CLAUDE.md's comment rule: cite the number, since the status lives in QUESTIONS. The numbers are not in QUESTIONS yet either (owed at the merge, by the ledger). **Fix.** Keep the ids and drop the word.

### 9. [NIT] record 2945, 3330, 3793, 3800, 4046, 4476, 4609: the simulator's id is committed

Rounds 1 and 2 could say that no simulator id was in the committed files. Now it stands in seven places, in a public repo whose records use `<simulator-udid>` (`vx-988-oss-fix-pass.md`, F).
It is a throwaway device's id, so little hangs on it. **Fix.** The placeholder from here on, with the id read from an untracked file. History stays as it is.

### 10. [NIT] `MobileOtherAppKeyboardUITests.swift`, `TapBareField` in `MobileTapProbe.swift:478-493`: nothing says whether the control's code stays

The caret reading's class came off the branch once it had been read (§10.13, ruling 3). The control is the same kind of thing: 326 lines of test, a field in the app's window and a 542-line reader, for one question.
The handoff keeps it in the gate's build and names no end for it. **Fix.** A line in the ledger: it comes off after its readings, or it stays for a named reason.

## Clean bill

- **The fix does what it says on the road it was tested on.** I traced the three app files line by line. The caret alone hands the box no height. The pass that takes the room leaves it one line. Its opening is
  the old expanded split, called with the same arguments. A box opened in a larger room is cut in the same pass, and one opened in a smaller room keeps its height.
- **The rule is sound.** The expanded split never gives less height for more room, so opening in the smaller of the two rooms cannot pass the settled height *of that pass*. The rule's own tests cover this,
  0 to 900 pt, 0 to 200 books, two line heights.
- **The waits.** `.task(id:)` starts again on every change of the caret or the room; a wait given up opens nothing; a stale room cannot outlive the caret, since the split reads `isFocused` first. The remembered room is the
  one before the caret's pass, as the closeout says.
- **What had to stay:** the model, `AppTiming.boxFocused`, the shell's files (Unit F added no line there), `Features/Write/`, `Shared/` and `Sources/` are untouched by the fix. No existing pin was edited. No store work was added, and no keyboard
  notice is heard by the shelf.
- **The pin is honest.** Red on today's tree for the reason named (542, then 248) and green on the fix, in three separate turns; I read the printed lines and each run's own result line in the kept logs. The settled height is 248 on both.
  The revert puts back the four heights today's tree printed before the fix existed.
- **The hosted suites** go through the shelf's real body, not a copy of the rule, and fail on a real keyboard. The two mended tests are green on both trees, with premises that would name a dead stand-in.
- **The recorded tap.** I read the runner's 52 frame lines: the height never falls, the foot keeps 40 to 42.5 pt above the bar, and the gaps are the band's. The jump at picture 10 and the four pictures at 82 pt are told as they are.
- **The control's rule** was written before the run and is coded as ruled: 17 ms, the quarters, both runs, the fourth outcome. Findings 2, 3 and 5 are its gaps. The untimed table matches the lines the reader printed.
- **The probe** is off without its launch key and empty in Release by reading. The bare field exists only for a launch that asks for it by name.
- **Scope.** R-296-1 to R-296-4 are kept: the band is shown and not mended, Open is traced only, nothing more was built for a hardware keyboard.
- **Said as owed, and rightly still open:** the whole tap, Open and launch suites on the fix; the three existing suites and the rule's five tests, last run before the bare field went in; the phone's Release compile; main merged in (as last fetched, it has moved
  no phone file); P-296-F1 to F3 in QUESTIONS; a contract line for how the box opens; the `MobileSoul` row.
