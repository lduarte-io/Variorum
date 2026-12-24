# VM-296: cold review, round 1

**STATUS: DONE.** 0 BLOCKER, 1 MAJOR, 5 MINOR, 4 NIT. Read at `37f677848` against merge base `a5b970bd1`.
Reading only: nothing was built, run or booted. No finding needs a build to settle it; finding 1 needs a run.

The diff touches no `Sync/`, custody, schema, protection or editor-seam line. It changes no product behaviour, so no
finding here is a product bug this diff causes, and none has a red-on-old product pin. Each says what would show it.

Line numbers in "record" are `notes/plans/fixes/vm-296-capture-box-lags.md`.

## Findings

### 1. [MAJOR] record §3.12 (lines 281, 286-291), §3.11 (254), §8 Q-5 (441): "the wait is the keyboard's own" is shown for a later tap only, and is told to her for every tap

**What is wrong.** Q-5 tells her the tap's wait is the keyboard's own and that a fix would not shorten it. Her own
answer (§12) is "Always slow, worse at first". For the launch's first keyboard the run's readings say otherwise.

**Evidence** (recomputed from the timelines in the two readings files, ms):

| Launch's first keyboard | touch to announced | announced to up (the rise) | touch to up | longest hold |
|---|---|---|---|---|
| 04:30 run (spoiled window) | 654 | 437 | 1091 | 715 |
| 04:35 clip run (not timed) | 412 | 422 | 834 | 402 |
| 04:38 run (clean) | 321 | 402 | 723 | 300 |
| 07:57 run | 478 | 409 | 887 | 462 |
| A later box tap, second turn (median of 7) | 165 | 400 | 565 | 119 |

- The rise is about the same. Nearly all the extra, about 155 to 490 ms, falls before the keyboard is announced, with
  the main thread held. That is the stretch §3.12 itself calls "the only part of the wait a change to the app could reach".
- §3.12 puts that part at "the 100 ms or so". On a first keyboard, less the 67 ms finger, it is about 255 to 590 ms.
- The record says of the hold "what the hold is has not been looked into", then states the conclusion without that limit.
- No plain-field control exists for it. Every launch spends its first keyboard on the box, `MobileLibrarySearchTapUITests`
  included (`MobileCaptureBoxTapUITests.swift:73`). So whether the box or any field costs this is unknown.
- "One reading a turn" (287) and "One reading each" (1572) are wrong: the first turn holds three.

**Fix.** Limit the sentence in §3.11, §3.12, FOR A LATER READER and Q-5 to a later tap, and say on her page that the first
tap after a launch has 155 to 490 ms more, before the rise, with its cause unknown. Give the first keyboard its row of
four readings. Before Unit F is briefed or declined, take one launch whose first keyboard is the Library's search.
I did not read her questions page (it is outside this worktree), so check its wording too.

### 2. [MINOR] record §3.12 (281-284): the 100 ms before the rise is given to the shell's three rebuilds, and two of the three come after it

**Evidence.** The instrument's own stages: `ui|box|shellPages caret|median=1` and `ui|box|shellPages rise|median=2`, the same
for `search`. In box tap 1 of the second turn the keyboard is announced at 166.5; the pages are built at 149.7, 176.8 and
186.2. By the code the two later passes cannot come earlier: they are the floor's two state writes, which the keyboard's
notices set off (`MobileShellView.swift`, the probe's closure and `.onChange(of: sighting)`). The one pass inside the
stretch spans about 3 ms of counted bodies. The next sentence of the record says the share of a field outside the shell
is not measured, so "it belongs to the shell" is an inference written as a finding. It would steer Unit F to the wrong place.

**Fix.** Say: the stretch is alike for the two fields measured; one of the three page builds falls in it; what fills the
rest is not known. Correct VM-79's comment if it repeats the sentence.

### 3. [MINOR] `VariorumMobileTests/MobileCaptureBoxTapTests.swift:21, 36-37, 253-254`: the hosted test fails every time it is run, and its comments say what the run disproved

**Evidence.** The header says "This host raises no software keyboard"; `attachTheHardwareKeyboard()` says a focused field then
"raises no software one". In the only run a real keyboard rose in all ten taps, and the test failed itself at line 125 in
both arms (`hosted-2/console.log`: "a real keyboard rose 5 times beside the stand-in", twice; record 1170-1171). The header
still offers the at-once arm as "the count a later test can hold". Mending is deferred "until the fix is decided" (record
825). If Q-5 is answered "leave it for the rebuild", no unit mends it, and no ledger row says so.

**Fix.** Either leave the suite out of the merge until it is mended, or correct the three comments (a real keyboard rises
beside the stand-in here, so the test stops itself and its counts are not to be used) and give the mend a ledger row with an
owner that does not depend on Q-5.

### 4. [MINOR] record 1269-1272 against ledger row 8a (1668): things seen on the way have no row, one of them against a rule the app pins

**Evidence.** In the first run the Library's search, left by the bar's Bookcase door and returned to by the Library door, had
its keyboard up and kept it for four seconds (`ui/console.log`, t=205.86 to 215.43). The rule in `MobileLibraryView.swift:330`
is that a page not on screen never holds the keyboard, and `.onChange(of: pageShowing)` gives the caret up. The pin,
`MobileHiddenPageKeyboardTests`, covers only the road with a list pushed over the Library, not the plain tab change. The test
then works round it (`returnKeyFirst`, `MobileCaptureBoxTapUITests.swift:114-117`) and states it as a fact. **SUSPECTED** as an
app bug: one sighting, on the simulator. The pin that would prove it: that suite's road without the Trash push, then back
to the Library, asserting no first responder.
Row 8a also leaves out the trace's §9 items 3, 4 and 5. Items 4 and 5 are now stronger: the shell is rebuilt under a note's
keyboard (`shellPages(432)`), against `MobileKeyboardFloor.swift:102`; and "Open a note → on screen" read about 43 ms on an
Open whose words took 777, against `AppTiming.noteRequested`'s "a few milliseconds short".

**Fix.** Add each to the ledger with an owner, so the closeout files it.

### 5. [MINOR] `vm-296-open-trace.md` 3-4, 324-330, 416-418: the trace still concludes against what the run then showed

**Evidence.** Its status says the cause is "SUSPECTED, not shown", candidate 4 is "Nearly ruled out", and §10 says "not (nearly
surely) the note's caret call". §3.12 shows candidate 4 is where the wait lies. The file has no pointer to that, and the
handoff tells a successor to read its summary and §7.

**Fix.** One line under its status: what the second turn showed, with a pointer to §3.12. Leave the body as the reading it was.

### 6. [MINOR] `vm-296-orchestrator-handoff.md` 191-206: the paste-ready kickoff sends a successor to ask for a turn that has run

**Evidence.** It says "what is next is the one owed simulator turn (correct the queued request…)". The turn ran 07:51 to 08:12.
The note at 25-26 marks the steps, the corrections and the state table as old text, and does not name the kickoff. Line 188
("The merge waits for 1.7's release") is overtaken by 179.

**Fix.** Rewrite the kickoff to the state in the file's first block, or delete it.

### 7. [NIT] `MobileCaptureBoxTapUITests.swift:17-19, 167`; `MobileCaptureBoxTapTests.swift:12-14, 129`; `MobileCaptureBoxOpenUITests.swift:67`: the "gathered its runs" checks cannot fail

Each compares the loop's own count with itself: every pass appends or throws. A series can still run short: the first turn
printed the app's own span at `n=6` of 7 in a GREEN run. Check the series' sample counts, or drop the claim and the checks.

### 8. [NIT] `MobileTapProbe.swift:24-25, 31-33`: two header lines

"Nothing else here is compiled" in Release: `MobileTapSite` and the enum are. "Costs nothing": the 06:30 Release product
has a coverage counter for `ran` (`nm`), as the phone's builds do today (record §3.8). And "Its readers: …" is a caller inventory no
pin derives, which CLAUDE.md's comment rule excludes.

### 9. [NIT, SPECULATIVE] record 1590, 1602: "her words on screen" is marked before the hold that contains it ends

In all ten Opens the app's mark falls inside a main-thread hold, 17 to 21 ms before its end with the keyboard up and 7 to 11 ms
with it away. The probe's text says the frame is committed just before the loop sleeps; `MobileTiming`'s says it is already
committed at the tick. One of them is wrong. At most about 13 ms of the 716, so no conclusion moves. One sentence is enough.

### 10. [NIT, the author's call] record 162; handoff 33, 93, 126, 201: public copy names the private planning folders

The repo is public. These lines give the business repo's folder path and the name of its planning effort; on `main` only the business
repo itself is named. *(One name was taken out of this sentence by the orchestrator, for the reason the finding gives.)* "Kept with the private records" would do. The branch is pushed, so this is about what merges.

## Clean bill

- **No behaviour change.** Eight counted sites, one line each, plus two `#if DEBUG` lines in `MobileTiming`. `ran` reads no
  observable state. The probe stays off without the launch key. Nothing under `Shared/`, `Features/Write/`, `Sources/`,
  `Server/`.
- **Release.** `vm-296-rel` (06:30) ends in `** BUILD SUCCEEDED **`; its binary has no launch key, readout id or moment name. App
  code since `804a3673c` differs by one comment (read in the diff). `origin/main`, as this clone last fetched it,
  has moved no code under `App/`, `Sources/` or `Server/` since the branch point.
- **The numbers.** I recomputed the tap and Open tables of both turns from the raw lines: medians, ranges, holds and counts agree
  to rounding. The quoted result lines match the console logs, the RED first run and RED hosted run included.
- **The Open diagnosis holds on the simulator.** `noteRendered()` to `becomeFirstResponder()` is one main-actor turn with no
  suspension (`applyProjection`, `ingest`, `loadLive`, `arrive`). That stretch is 676 ms with the box's keyboard leaving and 15 ms
  without, turn about in one launch. The page push is in both legs, so it is not the difference.
- **The box against the plain field, later taps:** 469 against 481 ms, ranges apart, one boot and one library. Stands.
- **The recordings.** I looked at 14 of the frames: the vanished dashed frame, the empty band, the blank third of a page and the
  whole words after the keyboard goes are as the tables say.
- **The instrument.** The finger's watch never recognizes or blocks; the readout is computed only when read and carries numbers
  only; stages cannot go negative; records are bounded; the two clocks agree within 0.1 ms.
- **Scope.** R-296-1 is kept: no fix is built, nothing of the editor is touched, and VM-77 is traced only. The limits (no re-lock
  tap, no Release timing, no phone reading) are stated beside the readings.
- **Hygiene.** No simulator id is in the committed files; the screens folder and the evidence are ignored.
