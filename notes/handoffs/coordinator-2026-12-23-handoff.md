# Coordinator handoff — the 2026-12-23 window

## FOR YOU — ONE PAGE

*Written Dec 27. The window ran from Dec 23, 18:24.*

**The state of the Pro**
- Your installed app is 1.7 (17175). It was installed on Dec 24 at your yes, after a safety copy of your library's files, and nothing was installed since. By the records no session started your app or opened your library; you opened it once yourself, that same morning.
- `main` holds code up to `568fdb669`; after it came only board snapshots. What was merged is in the table below.
- Every effort of the wave is at its stopping point, and nothing is running.
- The shared test library is back in its place, at version 1_40. The next start of a build from `main` raises it to 1_41; after that no older test build may open it (VX-1474).

**Waiting for your word.** The wave coordinator holds the same questions; one answer is enough.

1. **The capture box fix on the phone (VM-296, pull request #95)** is ready and not merged. It merges only when you say go. One speed test is red on iOS 27.0, and `main` is red in the same way without the fix; the lines are under "Reds".
2. **The split view that holds still (VX-1397)** isn't accepted and isn't merged. To see it, ask a session to open it for you. Please don't open that build by hand: it would open the shared test library. Beside it stands a question of its own: whether the freeze fix alone (VX-1435) goes to `main` for 1.8.
3. **The phone editor's measuring build (VM-297)** is made and signed, and installed nowhere. It goes on your phone only when you say so for that act. It never merges.
4. **Compare (VX-315):** say "ready for Compare" in its tab; everything for it is kept.
5. **Rich text (VX-293):** a yes or no; the question is on the study's page.
6. **The check that guards every test picture** refuses six panes of Settings, the Bookcase's quick entry and Write, because of a fault of its own (VX-1333, VX-706). It errs on the safe side: it withholds pictures that are harmless. A mend is designed. Shall it be built now?
7. **Test backups in your Documents folder (VX-1415).** Every new test library left a small folder in `Documents/Variorum/Backups`: 87 stood there on Dec 24, and four walks added one each on Dec 25. Since that evening the walks start the app with a setting that stops it. May a session delete the test ones? Nobody has opened or cleared the folder. By the records your real library's backups go elsewhere; a session would check that, folder by folder, before it deletes anything.
8. **A line in `notes/KnownFlakes.md` (VX-1210)** that I added provisionally: keep it or strike it. No merge has leaned on it.

**Good to know**
- Two safety copies of your real library lie beside it. The older one would normally go at a window's end. I left it: your library has been in use since the newer copy was taken, so the comparison that is meant to come first can no longer be made. The next release settles it.
- A message banner once stood over a test. Nobody read it, no picture of it was kept, and the test waited until it was gone. If you like, switch on Do Not Disturb on the Pro before a night of tests; no session does that for you.

What each effort found, and its own questions for you, are in the efforts' handoffs and in the wave coordinator's page.

## Merges

| When | What | PR | Main after | The gate, in the run's own words |
| --- | --- | --- | --- | --- |
| Dec 23 23:56 | VX-1259: the 1.7 release notes, the phase skills' gate block | #88 | `c16adaaa2` | notes only: "✔ Test run with 15 tests in 2 suites passed after 0.048 seconds." |
| Dec 24 02:29 | VX-1405: the Release build compiles again | #89 | `2b5fe4221` | the release archive's own check: "VERDICT: PASS — 57 of 57 checks" |
| Dec 24 02:31 | VX-1259: the upgrade check's procedure | #90 | `a5b970bd1` | notes only |
| Dec 24 05:30 | VX-1259: the release's records | #91 | `3e44c64a2` | notes only |
| Dec 24 05:55 | VX-1259: the installs recorded | #92 | `d499f6542` | notes only |
| Dec 24 18:53 | VX-1169: MCP parity, the reads | #93 | `6ad788f43` | whole Mac in four parts: "executed 7193 of at least 7193 … failed 0, known issues 16; thin margin: none; VERDICT: GREEN (0) — part 4 was run again: part-4.aside-1 lost the front"; beside it "✔ Test run with 4 tests in 1 suite passed after 3.627 seconds." |
| Dec 25 05:38 | VX-1334: a change made right after an upload whose reply was lost is kept | #94 | `03f9c121b` | core "Test run with 4885 tests in 685 suites passed after 199.523 seconds with 123 known issues."; MCP "Test run with 1020 tests in 175 suites passed after 35.982 seconds."; phone "Test run with 1346 tests in 243 suites passed after 950.124 seconds with 6 known issues."; whole Mac "executed 7193 of at least 7193 …, failed 0, known issues 16; thin margin: none; VERDICT: GREEN (0) — part 2 was run again: part-2.aside-1 lost the front"; beside it "✔ Test run with 4 tests in 1 suite passed after 3.616 seconds." |
| Dec 25 12:11 | VX-1361: the drags and doors the drag sweep wrote down | #96 | `2d434e3f5` | whole Mac "IN 4 PARTS, tree 232ce1087 (clean): 7309 tests enumerated, every one with a result, none twice …; executed 7275 of at least 7275 (1827 + 1810 + 1828 + 1825 - 15), skipped 34, expected failures 6, failed 0, known issues 16; thin margin: none; VERDICT: GREEN (0)", all four parts held the front, none run again; beside it "✔ Test run with 4 tests in 1 suite passed after 3.805 seconds."; core "━ Test run with 4885 tests in 685 suites passed after 145.466 seconds with 123 known issues."; MCP "✔ Test run with 1020 tests in 175 suites passed after 30.440 seconds." |
| Dec 25 17:07 | VX-1169: the second walk recorded (three files under `notes/`, no code) | #97 | `568fdb669` | none needed; read by me |

The Release compile before #93, #94 and #96 was the release script's archive step alone, unsigned: "** ARCHIVE SUCCEEDED **" all three times (Dec 24, 11:09 to 11:21, on `1b91b720c`; Dec 25, 05:29 to 05:36, on `0170f7166`; Dec 25, 11:40 to 11:47, on `232ce1087`; 0 error lines and 0 registrations left in the last two). The second one's lines stand nowhere else in the repo.

**Not merged, waiting for your go: the capture box (VM-296).** Its gate ran at `985ac1175` and `9af7a9692` (code `f7224be80`): the whole phone suite "Test run with 1359 tests in 245 suites passed after 958.197 seconds with 6 known issues."; the seven tap and open tests in four runs, all green; the speed suite on iOS 27.0 **red**, "✘ Test run with 13 tests in 1 suite failed after 135.534 seconds with 1 issue." See the first line under "Reds".

**Never merged, by your word of Dec 24: the phone editor's measuring build (VM-297).** Its last version (app library `70fbc39b`) ran whole on a simulator on Dec 26, 11:52 to 12:16: "Test run with 5 tests in 1 suite passed after 13.045 seconds.", "Test run with 4 tests in 1 suite passed after 40.597 seconds.", "Test run with 569 tests in 108 suites passed after 352.021 seconds with 4 known issues.", "Test run with 266 tests in 42 suites passed after 287.417 seconds.", "Test run with 506 tests in 92 suites passed after 311.478 seconds with 2 known issues." The scripts that type into it reached their cases, 31 of 31 (28 of them between 10:54 and 11:37, three between 09:51 and 10:02). The signed build was made in one try (10:04:20 to 10:05:08, "** BUILD SUCCEEDED **"), read, and started nowhere. One of its timings missed the bound its lead had written down beforehand; it is the last line under "Reds".

## Reds met on the way

- **Dec 25 09:01, VM-296's speed suite on iOS 27.0,** `aLibraryRowOpensItsNoteThroughTheShellsPush`: a Library row's open reads the 100k note twice in four of five opens, the short note once. A second turn (09:22 to 09:41) ran the same suite three times: this run's products on 27.0, "✘ Test run with 13 tests in 1 suite failed after 133.677 seconds with 1 issue."; main's own products at `909921d0f` on the same boot, "✘ Test run with 13 tests in 1 suite failed after 133.282 seconds with 1 issue.", the same test with the same numbers; this run's products on iOS 26.2, "Test run with 13 tests in 1 suite passed after 129.305 seconds." So the fault is main's too, and only on 27.0 (VM-299, untraced). It is on no flake list, so by your gate rule it is a red gate and the merge waits for your word.
- **Dec 25 07:56, the same run's whole phone suite read "ZERO EXECUTED (2)"** beside a green result line: the host hung after the run's verdict (VX-1313), and the count from the console took two tests of one name as one (VX-1473). Read by hand: 1346 passed, 0 failed, 13 skipped, no restart.
- **Dec 24 15:51, VX-1169's part 4.** One name, `ActiveHostCloseTests/aRunAskedToBeActiveWasActiveFromTheHoldToHere`: another app took the front for five seconds. The part was run again whole.
- **Dec 25 04:25, VX-1334's part 2.** The same check: a browser window came to the front during an account switch, which I had allowed during the run. The part was run again whole.
- **Dec 25 03:55, VX-1334's phone leg read "ZERO EXECUTED (2)".** My number was wrong: `--expect-at-least` takes the executed count (1333), and I had given the enumeration (1346). Read again at 1333 the verdict is green; nothing was run again.
- **Dec 24, one red in the MCP module on VX-24's branch,** `aDoorStopThatLetsGoOfItsHostEndsTheClientsUntilDisconnectGrants`, in its app-quits case, beside builds. On a quiet Mac the module passed whole at 08:32: "✔ Test run with 956 tests in 166 suites passed after 29.639 seconds." I added a provisional line for it and its twin to `notes/KnownFlakes.md` under VX-1210: **yours to keep or strike.** No merge gate has leaned on it.
- **Dec 26 12:16, one timing of VM-297's build, no test red.** Recording was to add at most 1.1 ms to a key at the 95th percentile; in one of three notes it added 1.911 (0.181 and 0.799 in the others; at the median 0.472, 0.684 and 0.786). Its lead's reading: the figure it is held against fell, because three of the six plays without a recorder began without the usual slow first keys. Nothing was run to test that reading, and the miss stands as a miss (its record, D-131).

## My own mistakes

- I asked five sessions for a plain Release build of the Mac app, and once more on Dec 25 (05:20). A plain Release build registers a copy under the real app's bundle id. Withdrawn both times before anybody ran one; the second time the lead refused it from its own record.
- I ordered builds at background priority (`taskpolicy -b`): one took 80 minutes without ending, and 5 min 17 s at `nice -n 10`.
- I said a clause of a product read was gone; my search had missed it. The lead stopped and asked, and lost time by it.
- I told a session no script of its removes anything; one line did (its own log). Read a search's hits one by one.
- I first reported that the account switch had not touched the running gate part. It had.
- I asked Lillian twice about the clipboard. The answer was already in the memory index.
- I moved one effort's 25-minute turn six times, though five builder sessions waited on its result. I had never asked what stood behind it; its lead told me when I did.
- I wrote clock times into messages from my head, up to ten minutes ahead of the clock. The deadlines inside the GO lines were computed and stayed right.
- I took "the red is main's own too" as a road to the merge for some minutes, though your gate rule says otherwise and stands in my own skill. A cold reader of the wave coordinator caught it.
- I told every session that an older build refuses a library that a newer one has migrated. It does not: at an ordinary launch it opens it without a word and writes to it (VX-1474, found by the publishing run). No library was harmed: the order of launches had been kept for the same reason.
- I called a tester to the screen before the library and the GO text stood ready; its one wait would have run out. The session that relays for it held the call back.
- I told a waiting session to watch the stage with `Tools/stage status`. That command can wipe a claim that is being written in the same moment (VX-1482), and on Dec 25 at 14:07 one of my own holds went that way; the next walk started two minutes late. My second hand-over line then named the lock's file wrongly from memory, and the driver's own reading put it right.
- I told only the drivers about that new way to read the holder, not the leads they report to; a lead noticed that its next tester's written steps still held the old command.

## Process notes, proposed for the skill

**Before a GO**
- The hand-over line must test that the bridge is held: `stage release` on a FREE stage exits 0, so "release && claim" can take a stage nobody handed over. Line used all window: deadline, then `grep -q "HELD by 'coord-for-X'"`, then release, then claim.
- Until VX-1482 is fixed, nobody polls with `Tools/stage status`. The holder is read from the lock's file (`grep '^WHO=' ~/.variorum/stage.d/claim`), the hand-over line tests the bridge with the same read, and every claim and renewal is read back two seconds later.
- Run a new hand-over line's check once yourself before you send it.
- Read the left mouse button at every GO and after every act (VX-1439): `cliclick c:` can leave it down, and the app then looks hung. The press, wait, release form is better and not a cure; the read after every act is what protects a walk.
- Read who is in front, not only which windows exist.
- A test host opens no library (since VX-604), so a "fresh slot" is for plain launches only.
- Export the Debug preferences before and after each walk and compare.
- Park the pointer in the menu bar (900, 8) before every run in front, read it back, and name the place in the GO. On Dec 25 a pointer left at 1000, 569 by a walk's last click drew a block's drag grip into a test's picture, and a 780-test run was red by it.

**The gate**
- `--expect-at-least` is the executed count of the last baseline.
- Accounts are switched only between two gate parts.
- An unexpected red outside a gate: the same tests alone on a quiet Mac before anybody traces.
- Every merge gate compiles Release once, by the archive step alone, unsigned (VX-1406). Unregister every nested `.app`, not only the outer one: Sparkle's `Updater.app` registers by itself.
- No whole core run at width 24 beside a hosted run.
- Four-minute legs go into gaps as claims of their own.

**Machine**
- Runs of `xcodebuild` without `-derivedDataPath` leave folders in the shared DerivedData: 193 without an `info.plist` stood there on Dec 25, 5.9 GB. The ones that hold only downloaded packages can go at any time; the others hold test results.
- `nice -n 10`, at most three builds, `-jobs 4`; never a clone of a whole DerivedData; floors in GB said in the order itself.
- Headless Chrome only with `--use-mock-keychain --password-store=basic`, never the installed Chrome: it woke the updater and once raised a keychain dialog.
- Record the top process with the load; most foreign load was macOS's own indexing.

**Sessions**
- A lead near its context limit gets a successor tab during a simulator or background turn; no GO while two tabs answer to one name; the old one's quiet order is repeated to the new one.
- A tab at a question dialog hears no message. A tab in a long `sleep` hears it late: ask for none while it waits for a GO.
- When the time promised to a waiting session moves, tell it the same minute.
- Ask each lead once for its whole remaining stage list with minutes, and for what waits behind each item. The queue is ordered by that, not by when a request came in.
- A quiet order names every tab that may start a helper, not only the leads.
- A new rule for drivers goes to their leads in the same minute: the leads write the next driver's steps.
- An effort whose last screen turn is all that stands before its stopping point goes ahead of longer work: moving one such turn up by two hours closed that effort's screen work at once.
- Reading needs no stage. A walker that may read its brief from the NEARLY UP on has its whole claim for the screen: one 25-minute turn ended after 8.
- When a session stops at a usage limit it leaves its claim to expire and its app open: check both before the next GO.
- Every GO sent to a driver directly goes to its parent as a copy.

**Test libraries**
- A study that spans days gets a library copy of its own (an APFS clone, swapped into the slot under a bridge claim, both compared file by file). A newer build then migrates the shared one without ending the study.
- After any turn that had another library in the slot, the GO names the app's one notice about a different library, and says that any other question stops the walk.
- A surface for first-time readers is walked on an empty library, not on the seeded one.
- The order of launches is the only thing that protects a shared test library from an older build (VX-1474). Say in the queue which builds may open which library, and close the library to older builds the moment the first build with a new migration may open it.
- An app that was stopped while it stood in another wing opens there again: quit from Home.
- A walk that needs no old notes goes on an empty place, not on a study's copy: it may then run the tour, end the app hard, and leave nothing to clean up.
- Every launch on an empty place carries `--args -variorum.backup.secondDestination off`. Without it the new library's first backup is also copied to the Debug app's second backup folder, which on this Mac is your Documents folder (VX-1415). Found by a study's investigator on Dec 25; the app's own backup log then said "noDestination".
- The words guard withholds every picture while a text area answers with -25200 (VX-1333). A look whose witness is a picture of a note's editor needs a second witness planned beforehand.

**Runs**
- `Tools/hosted-run` does not stop a host that prints no verdict: the lead watches the clock.
- A test that expects a freeze must end by itself.
- Any hosted run can leave a crash window up; look after each one.
- A suite that ends in under a second cannot run through `Tools/active-host`: the tool checks who is in front after its act, the host has ended by then, and it says REFUSED (Dec 25, nine cases in 0.569 s). A suite of pure calculation needs no front at all.
- A simulator's own services crash too (the wallpaper service at boot, the mail service at shutdown) and can put a crash window on the Mac's screen. The report's process path says whose it is; close the window before a timed run.
- A floor for a hosted run is counted from the sources without their fixture strings: a scan suite's fixtures hold `@Test` lines of their own, and a floor counted with them turned a run of 410 passed tests into "ZERO EXECUTED".
- A repeat that is allowed several tries until one is equal is a softer proof than one try. Say in the GO how a later equal one is to be labelled.
- A walk guard reads every command line on the machine: an archive or a search that names the installed app's path stops a walk.
- A red in a gate that might be main's own: run the same suite from main's own products on the same device and boot. For the phone that build took under two minutes and 1.7 GB, and it settled the question in one turn.
- A speed or count suite needs its baseline from main on the very iOS version the gate uses. This one had none on 27.0 since Nov 19.
- `Tools/stage renew` resets the clock to now plus N. An approval names the full N: "one renewal of 6" cut a claim to six minutes; it was put right ten seconds later.
- The runner reads the load after its own settle; the coordinator's reading before the GO is too early.

- A product is named by its own hash. The same code linked once more gave another library (Dec 26: compiled code and symbols the same, 650 bytes of the linker's own different), so a turn that has to run on the tested build checks the hash after every later build, and stops if it moved.
- A bound for a timing is written down before the run, and a miss is reported as a miss, with its cause named as a reading unless something was run to test it.
- One READY can carry several turns of one script and product; after the first, the tip and the hashes are enough. It saved a round of messages for each turn.
- A signed build that is to be installed nowhere names the platform as its destination (`generic/platform=iOS`), carries no provisioning flag, and stops itself when `SecurityAgent` appears.
- Before a turn on the screen, look whether Lillian is at the Pro: the keyboard's and pointer's idle time and tmux's clients. If they are, the turn waits for their word, also when the bridge stands already.
- WalkKit's guard counts the walker's own click as somebody at the machine. A walker waits three seconds after each act of its own before it asks the guard; a second refusal is a stop. The kit's `click.sh` should press, hold and release by itself instead of ending in a plain click.
- ⌘W with no note left open closes the test app's main window. A walk uses View ▸ Close All Notes, and File ▸ New Window if the window is gone.
- During a turn nobody asks for the app with `pgrep -f` and its path: that command's own line ends like the app's, and a kit that counts by command line sees a second app. It almost certainly stopped a tool trial (off the screen, 145 of 150 tries miscounted). Watchers read the claim file and the receipts; a kit counts by process name, writes down what it counted and counts once more before it stops.
- Two runs that are to be compared start from the same library and the same preferences: a copy of the library folder from before the first, compared file by file, and one export of the preferences, put back whole and read back key by key. The app remembers a mode and a place for every note, and that alone can show a fresh reader the way.
- A turn that writes where nobody should gets a throw-away copy of the library. The path can't prove which library is open, since the app opens every one under the same name; the database file's inode, read with `lsof` from the running app, can.
- macOS's System Events quits by itself when idle, and a check that reads "not running" is no answer about a permission. The coordinator starts it right before a GO that needs it.
- A banner of another app can cover the test app during a walk. Nothing is pressed; the walker waits until the window list is free of it, looks again five seconds later and goes on. No picture with a banner in it is kept, opened or described. Do Not Disturb is Lillian's own setting and may reach their other devices, so no session sets it; it is worth offering before a night of walks.
- Builds off the screen go into the gaps between two turns on it, and a short turn goes before a long one. On Dec 26, from 18:19 to 22:29, nineteen turns followed each other that way (one came back unused), with six build tries around them; the first three ran beside a ten-minute tool trial, the others in gaps.

## Test libraries kept

All in the Debug app's container, beside each other. A swap is a rename of whole folders, under a stage claim, with no Debug app running.

| Folder | Number on disk | What it is | Kept until |
| --- | --- | --- | --- |
| `Variorum-dev` | 198725396 | the shared test library, version 1_40, in its usual place | for good |
| `Variorum-dev-kept-1905` | 266678464 | the design studies' copy as of Dec 26, 19:05; no build from `main` may open it | you have answered Compare (VX-315) |
| `Variorum-dev-kept-0144` | 267085266 | the design studies' copy as of Dec 27, 01:44; no build from `main` may open it | you have answered the design study without a ticket |
| `Variorum-dev-split-walk` | 265908281 | the library of VX-1397's walk, five notes | you have seen the split view |

Left in the shared library: a few made-up notes of the design studies, all harmless. The steps and scripts for opening each kept library are in `~/.variorum/dec23-stage-kept/README.md`.

To open the split view for Lillian: a stage claim; no Variorum process; rename `Variorum-dev` to `Variorum-dev-shared-held` and `Variorum-dev-split-walk` to `Variorum-dev`; `open -n <clean-5's full path>/Variorum.app --args -variorum.backup.secondDestination off` (build 17508 in `~/dev/variorum-vx-1397`, CDHash `364f0f01…`); OK at the notice about a different library; after the quit by the menu, both names back.

## Kept for your answers

- Rich text (VX-293), until you have answered: the worktrees `~/dev/variorum-vx-293-f` and `~/dev/variorum-vx-293-a`, and two folders under `App/Variorum/DerivedData` in the first, 3.4 GB and 142 MB, named in the study's handoff. If the disk gets tight, the larger one goes first; it can be built again.

- Compare (VX-315), until you have answered: the study's test builds in `~/dev/variorum-vx-315-a` and `~/dev/variorum-vx-315-f`, today's app as a test build in `~/dev/variorum-vx-315-base` (shared with the other studies), and the library `Variorum-dev-kept-1905`. The way to open them, and the preference to clean in between, stand in the study's own handoff; the scripts for the library copies are in `~/.variorum/dec23-stage-kept/`.
- The capture box (VM-296): the worktree `~/dev/variorum-vm-296` and the simulators `vm-296-gate-ios26` and `vm-296-capture`, for the short run before its merge.
- The split view (VX-1397): the worktree `~/dev/variorum-vx-1397` with the build named above.
- The phone editor (VM-271, VM-297): the worktrees `~/dev/variorum-vm-271`, `-baseline`, `-obs-a`, `-obs-f`, `~/dev/variorum-vm-297` and `-standin`, and the simulators `p-phone-baseline`, `p-phone-obs-a`, `p-phone-obs-f` and `b-phone-measure`, until you have had the sitting with your phone. The three `p-phone-` simulators and the `-baseline` and `-obs-` worktrees then go.
- Publishing (VX-24): `~/dev/variorum-vx-24`. The put-back that loses words (VX-1407): `~/dev/variorum-vx-1407`.
- `~/Library/Developer/Xcode/DerivedData/variorum-17-device-157caa289` (1.4 GB): the 1.7 build that is on your phone, with the symbols that make a crash report from it readable. It can go when the phone has a newer version.

## The stage's numbers

From Dec 23, 18:24, to the last turn's end on Dec 27, 03:37: a span of 81 hours.

- **240 turns** by 26 claim names, 48.5 hours of use. My own idle holds took 27.6 hours of the rest: the nights, the usage limits, and the hours when nobody was ready.
- 253 short bridge claims of mine between two turns, 45 renewals, 6 claims that ran out by themselves.
- Most time: the split view 7.4 h in 26 turns, the phone's measuring build 7.3 h in 30, the drags 5.8 h in 32, the capture box 3.7 h in 12, the design studies on the Mac together 16.7 h in 99, the 1.7 release 2.1 h in 11.

## Cleaned up

| What | When | How much |
| --- | --- | --- |
| A simulator of another project, at your word | Dec 24 | 21.1 GB |
| 14 old test result bundles, their logs kept, at your word | Dec 24 | about 10 GB |
| Worktrees and branches of VX-1259, VX-1334, VX-1361 and VX-1169, by their own sessions | Dec 24 and 25 | — |
| 300 folders that test runs had left in Xcode's shared build folder: coverage files and test databases, no test result, none named in any record | Dec 27 | 6.8 GB |
| The throw-away copies of the test library, and one study's own | Dec 26 and 27 | small |
| Three finished copies of the test library, at the word of the study that used them | Dec 27 | small: copies share their space on the disk |
| One of a study's two build folders, by its session | Dec 27 | 3.7 GB |

Not mine and left alone, in case the disk gets tight: older runs' evidence in the main checkout (`App/Variorum/DerivedData/vx-1232-evidence` 1.7 GB, `vx1260-evidence` 0.6 GB, `vx1233-evidence` 0.4 GB); the package build folders of two resting worktrees, which any build makes again (`variorum-vx-24/.build` 2.4 GB, `variorum-vx-315-f/.build` 1.8 GB); the merged branch `vx-1236-course-findings-intake` on GitHub.

