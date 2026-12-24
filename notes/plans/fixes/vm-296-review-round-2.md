# VM-296: cold review, round 2

**STATUS: DONE.** 0 BLOCKER, 0 MAJOR, 4 MINOR, 3 NIT. Read at `3fc2bdee3` against merge base `a5b970bd1`.
Reading only: nothing was built, run or booted, and no finding needs a build to settle it.

The diff touches no `Sync/`, custody, schema, protection or editor-seam line, and it changes no product behaviour. So no
finding is a product bug this diff causes, and none has a red-on-old product pin. Findings 1 to 3 are recomputed from the
timelines in the three readings files. "Record" is `notes/plans/fixes/vm-296-capture-box-lags.md`.

## Findings

### 1. [MINOR] record §3.13 (349-352, 361-364), FOR A LATER READER (30), Q-5 (487); VM-79's last comment: "nothing measured gives the box a wait of its own as a launch's first" is more than the control can show, and lines on file point the other way

**What is wrong.** The argument is that the search waits as long, so the extra is not the box's. That needs the search to have
no first-use cost of its own. It has one, in every launch on file where the search was tapped after the box had already spent
the launch's first keyboard:

| The search's first tap in a launch, the keyboard already spent | Touch to announced | Its later taps |
|---|---|---|
| First turn, first run (spoiled window) | 234.0 | none made |
| First turn, second run (spoiled window) | 192.6 | 150.5 to 173.0 |
| Second turn (quiet) | 212.6 | 155.8 to 184.0 |
| Third turn, launch 0 (highest load) | 244.7 | none made |

- Four of four. Where later taps exist it is the slowest of its seven. Record 1677 saw the second turn's as standing out "with
  no named thing beside" it. The repeat across launches is what names it.
- So about 48 to 80 ms of the search's 214 ms extra looks like the search's own first use, or the cost of changing fields.
  If the parts add up, the box's 224 holds 58 to 90 ms of the same kind.
- The box's counterpart was never read: no launch gave the search the first keyboard and then tapped the box.

What the turn does show stands: the box is no slower than the search as a launch's first keyboard. **SUSPECTED** as to the
box's own share (few readings, two of the four in spoiled windows). MINOR, not MAJOR: it is at most about 90 of 820 ms, and
one motion for the rise would not shorten a field's first use, so Q-5's two choices do not change.

**Fix.** Say "the box is no slower than a plain field of the same pages; each may have a first-use share of its own, and the
box's has not been read" in the three places, on VM-79 and on her page (I did not read her page; it is outside this
worktree). If another turn runs for any reason, add one leg: the search first, then the box.

### 2. [MINOR] record §3.13 (351): "89 to 112 ms of the hold has nothing counted in it" is about a third of the true figure; neither it nor §10.2 (2011-2014) names the larger empty stretch

**Evidence** (medians, ms; "first run" is the first counted body):

| Before the announcement | Box, launch's first | Box, later tap | Search, launch's first | Search, later tap |
|---|---|---|---|---|
| Hold begins to first run | 173 | 29 | 161 | 27 |
| First group to the pages' group (the one named) | 103 | 45 | 98 | 46 |
| Last run to the announcement | 25 | 13 | 24 | 14 |
| Counted runs themselves | 15 | 3 | 12 | 2 |

- Of the 304 to 313 ms held before the announcement, about 290 to 300 have nothing counted, not 89 to 112. Those 89 to 112 are not
  all extra either: a later tap has 45.
- About 145 of the box's 224 ms extra falls **before the app runs any counted body**, inside the taking of the caret.
  That is the most useful thing the turn says about whose time it is, and the record leaves it out.
- It bears on Unit M. The app's own span starts at the box's focus change, which is that first body. Launches 1, 3 and 5
  read 578.9, 567.9 and 551.1 on it against 459.5 for a later tap: 108 ms of a 254 ms extra. So §5's group (C), read from
  her phone's readout alone, would show under half of what she waits, if her phone behaves as the simulator does.

**Fix.** Correct the sentence, add the split, and say beside M1 (B) and (C) that the readout misses the larger part, so M3's
video is the reading that counts for "worse at first".

### 3. [MINOR] record FOR A LATER READER (30), §3.12 (276-279), §3.13 (353-354), §10.2 (1716-1718, 2009-2010); VM-79's first finding: the "caret" is not the same moment in the two fields, so every caret-based comparison of them is off

**Evidence.** The mark is `UITextView`'s notice for the box and `UITextField`'s for the search (`MobileTapProbe.swift:331-335`).
Measured from the first body that reacts to focus, which both fields have, the difference nearly goes away:

| | Box | Search |
|---|---|---|
| Later tap: caret to up, as the record quotes it | 469 | 481, "the two ranges do not meet" |
| Later tap: first body to up | 459.7 (458.5 to 462.4) | 457.2 (455.3 to 467.3) |
| Launch's first: touch to caret | 225 | 124 |
| Launch's first: touch to first body | 251 (218 to 253) | 237 (226 to 245) |

So "the box gets its caret about 100 ms later, and its keyboard is then announced about 75 ms sooner" is mostly where each
notice falls in the call, not a wait the box has. Why the two classes post at different points is UIKit's: **SPECULATIVE**. The
conclusion (the box is no slower) stands on touch to up, 565 against 561.

**Fix.** Lead with touch to up in the reader's section and §3.12. Say once that the caret marks are not like for like. Drop
"spend the wait differently" as a finding. One clause at the probe's observer keeps the next reader from repeating it.

### 4. [MINOR] `vm-296-orchestrator-handoff.md` 13-19, 207-209; record 5-6, 28: the state texts went stale again with the third turn

Round 1's finding 6, back in the same file. The handoff's first block, "kept current", says part four "is owed", and the
paste-ready kickoff lists it and its stage turn as open. Both ended at 10:57 (`412a20ee7`). The kickoff's reading list also
omits §3.13. A successor who follows it asks the stage holder for a turn that has run. In the record, the reader's section says
"two simulator turns" (there were three), and the status block says nothing merges "until 1.7 is released" (it was, at 05:19;
the handoff's "At close" says so).

**Fix.** Bring the four places to the third turn. The kickoff can point to the record's §9 and name no unit.

### 5. [NIT] `MobileCaptureBoxTapUITests.swift:342-347`: the comment in `captureBox()` says the opposite of what every run showed

It says "A wrapping SwiftUI field reads as a text view". In all three runs of the tap suite the `TextView` query fails for its full
three seconds and the box is found as a `TextField` (`turn2-tap/console.log`, t=26.05 to 33.44; the same in `ui` and `ui-2`). Record
1826 knows it ("by a kind it is not"). It also makes the box's look-up unlike the search's in the suite whose comparison stands.
Two seconds of rest follow before each tap, so no number is in doubt.

**Fix.** Use the launch suite's one look-up (`fieldOnThePage()`, the same body as `librarySearch()`) for both, or correct the comment.

### 6. [NIT] `MobileLaunchFirstKeyboardUITests.swift:74-79`; `MobileCaptureBoxOpenUITests.swift:326-335, 338-342`: some checks still read "nothing recorded" as 0

Row O says a missing count no longer reads as 0. That holds for `counts(_:of:)`. It does not hold for the main thread's holds
(`.max() ?? 0`, `.reduce(0, +)`) or the Open's site counts (`runs(_:from:to:)` answers 0 for a site the record lacks). If the
run-loop watch died, every hold series would print 0.0 at full length and the run would be GREEN, against the headers' "it fails
when the instrument did". The holds on file are real, so nothing recorded is wrong. In the same class: launch 7's Library press
is not covered by the "no keyboard before the tap" check, because the record begins again at its second door.

**Fix.** One assertion per reading that `held` is not empty.

### 7. [NIT] record ledger row 8d (2051): the comment it says is wrong is only half quoted

`MobileKeyboardFloorProbe`'s sentence is about the probe's own readings ("hands the shell no new reading, so a note's keyboard
never re-renders the shell"). The trace's §9 item 4 says so; the row drops it. A ticket written from the row would send
someone to a rule that works. **Fix.** Carry the trace's qualifier into the row.

## Round 1's dispositions, re-checked

| # | Result |
|---|---|
| 1 | FIXED as asked: later tap and launch are apart, the four readings are tabled, the control was read. The new conclusion overreaches in a smaller way (finding 1) |
| 2 | FIXED in §3.12 and by the correcting comment on VM-79 |
| 3 | FIXED: the header, the stand-in's list and `attachTheHardwareKeyboard()` say what the one run showed; row 11 owns the mend whatever she answers |
| 4 | FIXED: rows 8b to 8e (finding 7 on 8d's wording) |
| 5 | FIXED: the pointer is under the trace's status |
| 6 | FIXED, then stale again (finding 4) |
| 7 | FIXED: each series is held to the taps it stands for, after every line is out; what is left is finding 6 |
| 8 | FIXED; the header is true of the code, and the list of readers is gone |
| 9 | FIXED: one sentence in §3.12 |
| 10 | FIXED going forward: no business-repo folder path or planning name is left in this run's files at the tip |

Her questions page, named in dispositions 1 and 10, is outside this worktree and was not read.

## Clean bill

- **No behaviour change.** Eight counted sites and two `#if DEBUG` lines in `MobileTiming`; the rest is the probe, tests, records and
  one ignore line. Nothing under `Shared/`, `Features/Write/`, `Sources/` or `Server/`.
- **The Release compile still stands.** I ran `Tools/comment-only --base 804a3673c`: YES for `VariorumMobile`, and no file changed under
  `Shared/`. The 06:30 log ends in `** BUILD SUCCEEDED **`. No Swift moved after the 10:05 to 10:09 builds, whose logs both say
  `** TEST BUILD SUCCEEDED **`. `origin/main`, as last fetched here, has moved no code since the merge base.
- **The third turn's numbers.** All 112 printed lines match the console log. I recomputed the per-launch times, both series, the fall,
  the pairwise differences and the extras; they agree to rounding. The loads and named processes match the stage holder's record.
- **The earlier turns.** No printed line of the seven UI runs is missing from the committed files. The Open's medians recompute (676
  against 15 ms from the words in the page to the caret), so the diagnosis on VM-77 stands on the simulator.
- **The launch suite's design.** Each launch is a fresh process (record numbers, and a launch and a terminate per reading in the log);
  the Bookcase door does nothing at the root (`tabSelected`, `popToRoot`); a failed launch does not cost the others; short series
  fail by name.
- **The probe.** Off without the launch key; bounded; no stage can go negative; the element that puts the keyboard away touches no
  model and is in the window only under the UI test's launch.
- **Scope and hygiene.** R-296-1 is kept: no fix built or briefed, nothing of the editor touched, Q-5 and Q-6 still hers. The limits
  (no field outside the shell, no re-lock tap, no Release timing, no phone) stand beside the readings. No simulator id is committed.
- **Canon.** Nothing user-visible changed, so no contract line is owed in `SurfaceContracts`.
