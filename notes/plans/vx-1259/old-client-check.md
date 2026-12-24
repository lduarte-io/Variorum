# VX-1259 — The old-client upgrade check (R-1259-7): the traces and the procedure of record

## FOR A LATER READER

**DONE, AND PASSED WHOLE.** Window A passed on its third run and Window B on its first, both on 2026-12-24, on test builds of 1.6 (14057) and of the 1.7 release commit (17175). 1.7 opens a 1.6 library that holds unsent edits, keeps every row and word, and says why it is not syncing. Once the server has moved, its first round sends those edits word for word, and a second library shows them.

**Not done here:** nobody looked at the second library's pages (B8: not read). A few of the driver's roads were never used live (THE PROCEDURE, State).

**The three runs and the two fixes.**
- Run 1 stopped at A8: the export's passphrase field has no name of its own. Fixed in `3a5e45589`; `6ed2bc3d0` gives What's New's last version back at the end.
- Run 2 failed at A13: A12's tag was typed into the note. Fixed in `1a94ec9e5`; `e91ff0986` is for Settings, slow to close in the rehearsal that followed.
- Run 3 passed from A0 to A17, and Window B followed it. No run stopped on a fault of the app.
- The cold review closed at round 4, before both fixes. They were pinned offline and read by the orchestrator, not by a cold reviewer.

**What it is.** Her ruling of 2026-12-23: before 1.7 is public, an upgrade from 1.6 that holds unsent changes is tried on a disposable old client. The client is the dev store on the Pro with the test account `del`, a Debug build of 1.6 (`1e2e7a2c4`, whose code is the published 1.6's), and a Debug build of 1.7.

**What the traces say.** The five steps put to her can be done as written. Launching 1.6 without the road's switch does hold sync off; the procedure uses a closer form of the same hold, the switch with a list that names nobody, because then the waiting changes can be counted. The first-run walk script cannot drive either leg, since it ends by resetting the account, so both are done with the walk kit's own functions. What is waiting is read in two places: Data Safety's count, and the unencrypted copy the app can export. 1.7 opening the library before the deploy shows a plain "Sync error" with the reason under it, by design.

**The procedure in ten lines.**
1. Window A, before the deploy: reset `del`, set the dev store's folder aside whole with an md5 of every file.
2. 1.6 makes a fresh library, signs in, turns sync on, sends two notes. Copy X0.
3. 1.6 again with sync held: a new note, a changed note, a new tag. Copy X1; the server has not moved.
4. 1.7 opens that library. Same count waiting, same rows, same words, the pause and its reason shown. Copy X2.
5. Sign out, quit, keep the library, give the dev store back, compare every md5.
6. Window B, once the server reads 16: the dev store aside again, the library back, 1.7 opens it, signs in.
7. The first round sends everything that waited. Copy X3.
8. A second, fresh library joins the account by its passphrase. Copy X4.
9. A tool compares the copies row by row: nothing lost, nothing changed, no second take, nothing deleted.
10. Sign out, give the dev store back, report; reset the account only after the verdict is read.

**What it does not prove.** The real apps and the installer; an upgrade made while signed in and offline; a large library; two devices changing the same thing. The whole list is below.

**What is shown headless.** The sync engine does carry waiting changes from a 1.6 library through the upgrade, through the refusal at 15, and out at 16, word for word: a cold reviewer wrote that test and ran it in a scratch clone (trace 5). It proves the engine, not the app or the real server, and its edits are SQL, not 1.6's own acts. It is NOT in the repo's suite. Its text is under `probes/`, and VX-1400 lands it after the release.

**If a step stops.** STOP is the instrument's word and the step can be taken up again; FAIL is about what is being tested. A STOP is never a pass. The rules and one way back for every step are under "When a step stops".

**What it meant for the release.** A FAIL in Window A would have held the release. A Window B that failed, or that ended on a STOP, would have held the publish (R-1259-11, A-1259-7, A-1259-8, and A-1259-9, which narrows A-1259-7). Neither happened, and 1.7 was published at 05:19:09 that day.

**What the next user of this driver should know.**
- **The run folder holds the account's id.** `walk.log` has its first eight characters; `session.env`, `reset-before.log` and `reset-after.log` have it whole; two of the third run's app logs have the first eight. The reset helper prints it whole, too. Mask it before quoting.
- **A line's leg name is the last `wk_leg` called**, and the table does not call it on every row. B5's set-aside is logged under B4.
- **Text that strayed into a note cannot be mended.** The mend A13 offers is for an edit that is missing. Undoing stray text leaves a deleted row, and `edits` fails on any.
- **The save panel writes keys of its own** into the app's preferences, and `oc_prefs_back` only names them (A17).
- **B10's list does not name every folder.** It leaves out what `first-run-walk.sh` sets aside, the walk's last library, and `rehB`.

**Open.** Nothing of the check. VX-1400 lands the headless test. The 1.6 checkout and its build folder are still on the Pro, and B10 says how they go.

## LIVE STATUS

| Piece | State |
|---|---|
| The branch brought level with main | DONE (`a47e6e212`) |
| The cold review, round 1 | 0 blocker, 5 major, 5 minor, 1 nit; all eleven agreed and fixed (THE LADDER) |
| The cold review, round 2 | 0 blocker, 2 major, 7 minor, 3 nit; all twelve agreed and fixed (THE LADDER) |
| The cold review, round 3 | 0 blocker, 1 major, 3 minor, 1 nit; all five agreed and fixed (THE LADDER). The major earned a fourth round |
| The cold review, round 4 | 0 blocker, 0 major, 6 minor, 3 nit; all nine agreed and fixed. THE LADDER IS CLOSED AT ROUND 4. No later round read these fixes; the orchestrator read them line by line. The driver's fixes after the two live runs had no cold reader either: pinned offline, and read by the orchestrator |
| The 1.6 checkout (`1e2e7a2c4`, detached, `~/dev/variorum-vx-1259-old16`) | DONE; clean after the build |
| The 1.6 Debug build | DONE — "** BUILD SUCCEEDED **"; 1.6 (14057), bundle `io.lduarte.Variorum.debug`, at `~/Library/Developer/Xcode/DerivedData/variorum-16-oldclient/Build/Products/Debug/Variorum.app`. The published 1.6 is build 14054 (`91812f834`); the three commits between it and `1e2e7a2c4` change files under `notes/` only. Signed by the same team as the 1.7 product, so both reach the same keychain items |
| The 1.7 Debug build her look ran on | SUPERSEDED (A-1259-3) — 1.7 (17125), `~/Library/Developer/Xcode/DerivedData/variorum-17-look-vx1259/Build/Products/Debug/Variorum.app`, no longer on the Pro. VX-1405 changed the code after it |
| The Debug build of the release's commit | DONE — 1.7 (17175) from `a5b970bd1`, `~/Library/Developer/Xcode/DerivedData/variorum-17-release-debug/Build/Products/Debug/Variorum.app`. VX-1405 merged before it (PR #89). Window A's third run and Window B ran on it |
| The server's access token | REPLACED by the author at 01:33 on 2026-12-24. It was dead at 01:15; the read-only marker probe answers `[{"marker":15}]` again. No longer a wait |
| Traces 1, 2, 6 and 8 | TRACED |
| Trace 3, the pause; trace 4, the migrations | TRACED, and their core tests run here: "✔ Test run with 16 tests in 3 suites passed after 0.127 seconds." |
| Trace 5, the first round | TRACED; no test in the repo covers the whole road. The reviewer's scratch test does, "✔ Test run with 17 tests in 4 suites passed after 0.196 seconds."; kept as text under `probes/`, not landed. The orchestrator ran it again at 02:50 on 2026-12-24: "✔ Test run with 1 test in 1 suite passed after 0.160 seconds." |
| Trace 7, which account | TRACED from the records. A0 then read the account: it existed, confirmed, with its entitlement |
| The procedure, Window A and Window B | WRITTEN — what can be tried without the screen is pinned: "PINS: 0 red" on this edition, "PINS: 20 red" on `545544a0c`, the edition the second run was driven by. What has met the screen, and what has not, stands under THE PROCEDURE, State |
| The run folders | On the Pro, under `~/dev/variorum/App/Variorum/DerivedData/vx1259-oldclient/`: `run-20261224T094831Z` for the first run, `run-20261224T103801Z` for the second and its rehearsal, `run-20261224T113300Z` for the third and Window B. The logs are kept; the readable copies are deleted |
| The author's decisions (FOR THE ORCHESTRATOR, 1 and 2) | BOTH ANSWERED on 2026-12-24, in the run's record: the check may reset its test account (R-1259-10); it goes as designed, and if Window B fails the publish waits until the cause is understood (R-1259-11). It runs on test builds only (R-1259-9) |
| Window A | PASSED WHOLE on its third run, 2026-12-24, 04:48 to 05:01. The first two closed down on the first live use of a driver step: at A8, on the lookup of the export's passphrase field; at A13, because A12's tag was typed into the note |
| Window B | PASSED WHOLE on its first run, 2026-12-24, 05:06 to 05:16. B8 was not read |
| B10 | DONE by the orchestrator: `del` at rest at 05:23:40, the copies and the set-aside folders removed |

## THE FIRST RUN OF WINDOW A (2026-12-24, 03:06 to 03:16)

A0 to A7 passed. A8 stopped before anything was typed into the export, and the window was closed down on the orchestrator's word. The stop was the instrument's. No unencrypted copy was taken and 1.7 was never opened, so this run says nothing about the upgrade. The lines below are the driver's, as printed, without their times. The account's id is left out, its first eight characters included: the driver prints those, and nothing published carries them.

- **A0.** "setup ok — helpers compiled, grants AX/SCREEN/System Events held, both typing helpers mode 700, the walk build present"; "main's code is the product's (a5b970bd1), and so is the release's (a5b970bd1)"; "the server's marker: [{"marker":15}]"; "account id read (‹left out here›…)"; "the preferences kept (window A)". The helper's dry run: "BEFORE: vault 1 (mode standard, rev 1) · kp 1 · cursors 1 · purged 0 · seq 1 · challenges 35 · budget 1 · data 3 (setting 3) · entitlement 1 · auth user 1".
- **A1.** "RESET — one atomic statement over 43 family row(s)"; "AT REST — the account exists, confirmed as it was, vaultless and rowless; its entitlement kept".
- **A2.** Read just before it: 259 files, inode 198725396, no instance running. "set aside whole -> Variorum-dev-oldclient-cmpA: 259 files, inode 198725396".
- **A3.** "the next launch opens 1.6 (14057)"; "PROD TEST ROAD ARMED"; "the main window (229 155 1270 840) lies whole inside a display's visible frame"; "pressed 'Continue'"; "road: created — library 1ad8b163"; "the row reads 'Signed out…'".
- **A4.** "typed del's email (never printed)"; "typed del's password (never printed)"; "the row reads 'Sync isn't on for this library yet…'".
- **A5.** "the words stashed (never printed)".
- **A6.** "the sheet: Synced. Your library is on your account now."; "the row reads 'Synced…'".
- **A7.** Both notes filed; "Data Safety: Everything written on this Mac has reached your account."; "Data Safety: Received everything your account had through change #11."
- **A8, the STOP.** "pressed 'Choose Where…'", then "STOP: no field labelled 'Passphrase' on screen - nothing was typed". `oc_where`'s picture was "WITHHELD — withheld (the pid stopped answering mid-scan — AXError -25200)", as it is known to be while the Bookcase's quick entry is on screen (VX-1333).
- **The look at the open pane,** read only, by `probes/ax-fields.swift.txt`:
  - "FIELD 1: role AXTextField · subrole none · title not offered · description not offered · placeholder 'search settings' · identifier no value · at 800,299 size 164x13 · enabled 1 · focused 1"
  - "FIELD 2: role AXTextField · subrole AXSecureTextField · title not offered · description not offered · placeholder error -25200 · identifier no value · at 1211,6246 size 240x24 · enabled 1 · focused 0"
  - under field 2, "its title element: role AXStaticText · text 'Passphrase' · at 1015,6250 size 70x16"
- **What that says.** The field stands in a grouped form, which draws the label as a text beside it and gives the field itself no name. `vis-ax` reads only a control's own title, description and placeholder. The sign-in's and the set-up's fields stand in plain stacks and answered to their labels.
- **The scroll, measured.** The Settings window: "window 760 250 748 552". Field 2's y was 6246, then 5646 after one `oc_scroll 6`, then 5046 after a second: 600 points a turn, 100 a unit. By those numbers the fourteen looks reach the field at the eleventh; both ends of that are pinned.
- **The close-down.** "pressed 'Cancel'"; "pressed 'Sign out…'"; "pressed 'Sign Out'"; "the row reads 'Signed out…'"; "quit requested — accepted"; "zero instances"; "set aside whole -> Variorum-dev-oldclient-stop-A8-20261224T101625Z: 10 files, inode 257784445"; "returned whole <- Variorum-dev-oldclient-cmpA: 259 files, every md5 the same"; "the Open list holds 20 note(s), as before"; "the main window frame is as before".
- **The other keys that differed:** `IdleCommitSweepMark.Variorum-dev`, `variorum.backup.log`, `variorum.calmAsks.passphrase.‹the library›.launches`, `variorum.calmAsks.words.‹the library›.recorded` and `variorum.whatsNew.lastVersion`. The last had gone from "1.7" to "1.6" at A3's sheet; the orchestrator put it back by hand, and `oc_prefs_back` does it now.
- **What is kept.** The stop folder named above; the backups 1.6 made of its library, `~/Documents/Variorum/Backups/1ad8b163`, 2 files; the run folder with its walk log.
- **What stands on the server.** The account `del` holds what 1.6 sent for library 1ad8b163: the vault A6 made, and the two notes by the app's own line in A7. The server itself was not read after them. The next run's A1 erases all of it.

## THE SECOND RUN OF WINDOW A (2026-12-24, 03:47 to 04:19)

A0 to A12 ran, and A13 ended in a FAIL of `edits`. The fault was the driver's typing at A12 and not the app's, and 1.7 had not been opened by then. So this run says nothing about the upgrade either. The library was spoiled for the check, and before the close-down it served as a rehearsal. The lines below are the driver's, as printed, without their times. The account's id is left out.

- **A0.** The five lines of the first run again, the tree and the marker included. The helper's dry run: "auth user 1", "entitlement 1".
- **A1.** "RESET — one atomic statement over 33 family row(s)"; "AT REST — the account exists, confirmed as it was, vaultless and rowless; its entitlement kept".
- **A2.** Read just before it, at zero instances: 261 files, inode 198725396, and the md5 of the list of md5s, all three as the stage holder had read them. "set aside whole -> Variorum-dev-oldclient-cmpA: 261 files, inode 198725396".
- **A3 to A6.** As in the first run; "road: created — library 42858158".
- **A7.** "Data Safety: Everything written on this Mac has reached your account."; "Data Safety: Received everything your account had through change #11."
- **A8.** "focused 'Passphrase' (found by its title element)"; "typed del's passphrase (never printed)"; "X0 written: 622592 bytes, 2 note(s)"; the server's `n_container` 2, `labelled_takes` 0; "zero instances".
- **A9.** "signed in, no sync chain composed"; "the row reads 'Sync off (dev store) — this account isn't a listed test account…'"; "Data Safety: Signed in, but this Mac isn't syncing right now.", and no line with a count.
- **A10 to A12.** "filed from the quick entry: …"; "opened 'OC one' from the palette"; "opened 'OC two' from the palette"; "zero instances". Nothing at A12 showed the miss.
- **A13.** "Data Safety: 13 changes would go up when it does."; "X1 written: 622592 bytes, 3 note(s)"; "PASS pending: the held edits are in the library and none was sent"; "OC two: '\nocheldThe second note keeps its words and gains a tag.'"; "notes wearing ocheld: []"; "FAIL edits: the three edits stand word for word, one take a block, nothing deleted". The other two edits stood word for word. `oc_same` and the quit were not reached.

**Why `edits` failed.** The tag's name and the Return went into the text of "OC two". Nothing of the note's own words was lost.

- **What the driver did.** It waited until the tag field was on screen, and typed.
- **What holds the keyboard after the chord.** With a note open and the caret in its text, ⌘⇧I puts the field on screen at once and leaves the keyboard in the text. Eleven readings over five seconds, on 1.6 and again on 1.7, all say the same: "460 296 1039 692 AXTextArea none", with the field standing at 956,265, 191 by 20, not focused.
- **What gives it to the field.** One click at its centre: "956 265 191 20 AXTextField none" on 1.6, and "956 265 191 49 AXTextField none" on 1.7, where a tag already existed; the taller frame fits the list of matches the code draws under the field. So the driver asks for the role and for the clicked point inside the frame, never for an equal frame.
- **What is not told.** The keys were synthetic. Both builds' code asks for the keyboard when the field appears (`TagInlineField.swift`). Whether a person's ⌘⇧I does the same was not tried, and this check does not settle it. That the chord leaves the keyboard in the note, on 1.6 and on 1.7, is ticket VX-1411.

**A spoiled edit cannot be mended for the comparison.** The empty block that the Return left has to be deleted, and `edits` fails on any deleted row.

### The rehearsal on the spoiled library

**Nothing here is evidence for the upgrade.** The library was not the one the check asks for, and its copies and server readings carry names of their own. What it shows is that the driver's steps work on the real screen.

- **Met the screen for the first time and held:** 1.7's launch on the road with its What's New sheet; the "Sync error" row, the refusal's sentence and "Retry"; the export on 1.7; `oc_compare upgrade`; the sign-in on 1.7; the join; the notice launch; the return of the check's own library. Before it, in A8 to A13: the export whole, both held launches, the palette, the paste, `oc_compare pending` and `edits`.
- **1.7 on the 1.6 library:** "the next launch opens 1.7 (17175)"; "PROD TEST ROAD ARMED"; the row "Sync error" and "(app 16, server 15)"; "15 changes are still waiting to go up." before and after "Retry", the same 15 that 1.6 had counted.
- **`oc_compare upgrade`:** "new columns: reading.lanes, tag.color, tag.folded_into"; "new rows: commit_point 1", the quiet savepoint of a note opened and closed there; "PASS upgrade: every row and every word is as 1.6 left it, the three new columns empty".
- **The join, by 1.6 with a second library** ("road: created — library 9ac7c3d8"): "pressed 'Sync this library…'"; "pressed 'OK'"; "the sheet: Synced. Your account's writing is in this library now."; "the row reads 'Synced…'". Its copy held the two synced notes. The words the driver looks for there are the same in both builds' code.
- **The notice, on 1.7, with the first library put back:** "PROD TEST ROAD ARMED; the different-library notice showed and was answered"; "16 changes would go up when it does.", the 15 and the savepoint. After the sign-in the row was "Sync error" again, and the server's answer had not changed.
- **Two STOPs, both in `oc_sign_out`:** "STOP: Settings did not close (is its window still there? true)", once on 1.7 and once on 1.6; a third sign-out went through. Each time the row already read "Signed out". The driver had clicked the close button once, right after it answered the confirm; the same click a little later closed the window. `oc_close_settings` tries again now.
- **Not met by then:** the tag step in its new form; the second try at closing Settings; `oc_compare sent` and `second`; `oc_copies_aside`; a "Synced" row and a join on 1.7; B8.

### What it left

- **The close-down.** "set aside whole -> Variorum-dev-oldclient-stop-A13-20261224T111921Z: 12 files, inode 258064758"; "returned whole <- Variorum-dev-oldclient-cmpA: 261 files, every md5 the same"; "the Open list holds 20 note(s), as before"; "the main window frame is as before"; "zero instances". The What's New version did not move.
- **The other keys that differed.** `IdleCommitSweepMark.Variorum-dev`, `variorum.backup.log`, `variorum.calmAsks.*` for the two new libraries, the save panel's `NSOSPLastRootDirectory` and `NSWindow Frame GoToSheet`, and `currentBlock.‹the note's id›` for the three test notes. The orchestrator's ruling: the save panel's two and the test notes' keys may stay.
- **Beside the slot.** `Variorum-dev-oldclient-stop-A13-20261224T111921Z` holds library 42858158 and `Variorum-dev-oldclient-rehB` holds 9ac7c3d8; the first run's folder is still there. B10's list does not name `rehB`; it goes with the others.
- **Backups the dev app made.** `~/Documents/Variorum/Backups/42858158` and `~/Documents/Variorum/Backups/9ac7c3d8`.
- **On the server.** `del` holds a vault, the two synced notes and two device cursors. The next A1 erases them.

## THE THIRD RUN OF WINDOW A (2026-12-24, 04:48 to 05:01): PASSED WHOLE

A0 to A17 passed, each on the first try, with no line that says STOP or FAIL. The lines are the driver's, as printed, without their times; the account's id is left out.

- **A0.** "setup ok", the tree and the release's commit the same code, `[{"marker":15}]`, "the preferences kept (window A)"; the helper's dry run: "entitlement 1", "auth user 1".
- **A1.** "RESET — one atomic statement over 21 family row(s)"; "AT REST".
- **A2.** Read just before it, at zero instances: 261 files, inode 198725396, md5 of the list 93da541e2f227a640bbf692a15f18867, all three as the stage holder had read them. "set aside whole -> Variorum-dev-oldclient-cmpA: 261 files, inode 198725396".
- **A3 to A6.** "the next launch opens 1.6 (14057)"; "PROD TEST ROAD ARMED"; "road: created — library ee0aef32"; "the row reads 'Signed out…'"; "the row reads 'Sync isn't on for this library yet…'"; "the words stashed (never printed)"; "the sheet: Synced. Your library is on your account now."
- **A7.** "Data Safety: Everything written on this Mac has reached your account."; "Data Safety: Received everything your account had through change #11."
- **A8.** "X0 written: 622592 bytes, 2 note(s)"; "zero instances".
- **A9.** "signed in, no sync chain composed"; "Data Safety: Signed in, but this Mac isn't syncing right now.", and no line with a count.
- **A10 to A12.** The new note filed; "opened 'OC one' from the palette"; "opened 'OC two' from the palette"; "the tag field was clicked and holds the keyboard"; "zero instances".
- **A13, N = 10.** "Data Safety: 10 changes would go up when it does."; "X1 written: 622592 bytes, 3 note(s)"; "new rows: block 1, commit_point 2, container 1, container_block 1, post_tag 1, tag 1, variant 1"; "changed rows: container 1, variant 1"; "PASS pending: the held edits are in the library and none was sent"; "notes wearing ocheld: ['OC two']"; "PASS edits: the three edits stand word for word, one take a block, nothing deleted"; "the server is as it was at A8".
- **A14, the upgrade.** "the next launch opens 1.7 (17175)"; "PROD TEST ROAD ARMED"; "road: opened — library ee0aef32"; "the row reads 'Sync error…'"; "the row reads 'Sync paused: the app and the server are on different schema versions (app 16, server 15).…'". Before "Retry" and after it, the same: "10 changes are still waiting to go up." and "Received everything your account had through change #11."
- **A15.** "X2 written: 626688 bytes, 3 note(s)"; "new columns: reading.lanes, tag.color, tag.folded_into"; "new rows: none"; "PASS upgrade: every row and every word is as 1.6 left it, the three new columns empty"; "PASS edits" again; "the server is as it was at A13".
- **The server at A8, A13 and A15,** one answer three times: `last_seq` 11, two notes, no tag, no savepoint, one device cursor, no labelled take, no deleted note.
- **A16.** "the row reads 'Signed out…'"; "zero instances".
- **A17.** "set aside whole -> Variorum-dev-oldclient-A: 10 files, inode 258332659"; "returned whole <- Variorum-dev-oldclient-cmpA: 261 files, every md5 the same"; "the Open list holds 20 note(s), as before"; "the main window frame is as before".
- **The other keys that differed,** all of kinds A17 allows: `IdleCommitSweepMark.Variorum-dev`, `NSOSPLastRootDirectory`, `variorum.backup.log`, `currentBlock.‹the note's id›` for "OC one" and "OC two", and `variorum.calmAsks.passphrase.‹the library›.launches` and `variorum.calmAsks.words.‹the library›.recorded` for the new library. What's New's version ended where it began.
- **Inferred, not seen.** That A14 showed no lobby and no notice: the ARMED line comes only once the library is open. Nobody saw the tag go on: X1 and X2 show it. No picture was taken.

## THE SERVER UPDATE, THE FIRST-RUN WALK AND WINDOW B (2026-12-24, 05:04 to 05:16): PASSED WHOLE

One set-aside of the dev library, between B0 and B9, served both the release's first-run walk and Window B.

**The server update,** run by the orchestrator:

- the probe, 05:02:55: `[{"marker":15}]`
- the deploy, 05:04:01: `[]`
- the verify line, 05:04:10: `[{"marker":16,"column_rows":3,"laned_readings":0,"coloured_tags":0,"folded_tags":0}]`
- the grant sweep: 70 rows, byte-identical to the baseline

**The first-run walk,** account `std`, the Debug build of 1.7 (17175), exit 0, after B0 and the set-aside:

- "PASSED — 'std', arm 'both'; signed out, quit, and the account at rest (exists, confirmed, vaultless, rowless)"
- "the set-up arm PASSED — the sheet confirmed, the row Synced, the server holds the vault, the proof, a cursor and rows"
- "the join arm PASSED — the sheet confirmed, the row Synced, one device cursor more, the account's lock unmoved"
- The words guard withheld all of its captures (VX-1333).

**Window B.** No line says STOP or FAIL.

- **B0.** `[{"marker":16}]`; "the server is as it was at A15"; "the preferences kept (window B)".
- **B1.** The same three numbers as at A2, then "set aside whole -> Variorum-dev-oldclient-cmpB: 261 files, inode 198725396". After the walk: "returned whole <- Variorum-dev-oldclient-A: 10 files, every md5 the same".
- **B2.** "PROD TEST ROAD ARMED; the different-library notice showed and was answered"; "the row reads 'Signed out…'"; "Data Safety: 10 changes would go up when it does."
- **B3.** "the row reads 'Synced…'", its text "Synced 5:10 AM" with nothing pending; "Data Safety: Everything written on this Mac has reached your account."; "Data Safety: Received everything your account had through change #21."
- **B4, the send.**
  - "X3 written: 626688 bytes, 3 note(s)"
  - "pending before: 10; accepted since: 10; new rows: none"
  - "PASS sent: every pending row was accepted by the server and no word moved"
  - "OC one: 'The kettle went on at six. This sentence was added while sync was held.'"
  - "OC two: 'The second note keeps its words and gains a tag.'"
  - "OC three: 'This whole note was written while sync was held.'"
  - "notes wearing ocheld: ['OC two']"
  - "PASS edits: the three edits stand word for word, one take a block, nothing deleted"
  - `[{"last_seq":21,"n_container":3,"n_block":3,"n_variant":3,"n_commit_point":2,"n_container_block":3,"n_tag":1,"n_post_tag":1,"n_setting":3,"n_device_cursor":2,"labelled_takes":0,"deleted_notes":0}]`
- **B5.** "set aside whole -> Variorum-dev-oldclient-A2: 12 files, inode 258332659"; "road: created — library 641a3da9"; "the row reads 'Sync isn't on for this library yet…'".
- **B6.** "the sheet: Synced. Your account's writing is in this library now."; "the row reads 'Synced…'"; "Data Safety: Everything written on this Mac has reached your account."; "Data Safety: Received everything your account had through change #21."
- **B7, the second library.**
  - "X4 written: 626688 bytes, 3 note(s)"
  - "rows in the first: 19; in the second: 19"
  - "PASS second: the second library holds the same rows, column for column"
  - the three notes and the tag as at B4, word for word
  - "PASS edits: the three edits stand word for word, one take a block, nothing deleted"
  - `[{"last_seq":21,"n_container":3,"n_block":3,"n_variant":3,"n_commit_point":2,"n_container_block":3,"n_tag":1,"n_post_tag":1,"n_setting":3,"n_device_cursor":3,"labelled_takes":0,"deleted_notes":0}]`
- **B8.** Not read.
- **B9.** "the row reads 'Signed out…'"; "zero instances"; "set aside whole -> Variorum-dev-oldclient-B: 10 files, inode 258414762"; "returned whole <- Variorum-dev-oldclient-cmpB: 261 files, every md5 the same"; "the Open list holds 20 note(s), as before"; "the main window frame is as before". The keys that differed were of the kinds A17 names, here for four libraries: A, the second one, and the walk's two.
- **B10, by the orchestrator.** `del` was reset, "AT REST", at 05:23:40. The readable copies and every set-aside folder beside the slot were removed, the two earlier runs' folders and `rehB` with them. The test libraries' backups folders stay in the dev app's picked folder, as the procedure says.

## THE TRACES

Line numbers are main's (`952e8b6a0`, whose code is `4906e40d7`'s). "Same at 1.6" means the file is byte-identical at `1e2e7a2c4`, or differs in comments only; where the code moved, both lines are given. Read, not run, unless a trace says it ran.

What makes most of these answers one answer for both builds: between the two commits, `AppServices.swift`, `AppBootstrap.swift`, `RestoreHoldModel.swift`, `RoadAccountModel.swift`, `RoadAccountFaces.swift`, `AuthViews.swift`, `ProtectionWalkSwitch.swift`, `ProjectConfig.swift`, `SyncSafetyFace.swift`, `SyncSafetyWords.swift`, `DataSafetyPane.swift`, `PlaintextExportModel.swift`, `StorePlaintextExport.swift` and `QuickEntryBar.swift` did not change at all, and `VariorumApp.swift`, `SyncSession.swift`, `AuthSession.swift`, `SyncStatusViews.swift`, `ProtectionWords.swift`, `ProtectionCopy.swift` and everything under `Sources/VariorumCore/Protection/` changed in comments only.

### 1. Holding sync off — TRACED: a launch without the switch is sound, and there is a better form

**What a launch without `VARIORUM_PROD_TEST_ROAD=1` does** (same at 1.6):

- It never syncs. With no switch the road is `.none` (`ProtectionWalkSwitch.swift:253`), so a dev store's `allowsSync` is false (`AppServices.swift:395`), `connectSyncIfAllowed` returns on its first line (`:519`), and `SyncSession.configure` refuses too (`SyncSession.swift:178`). No sync chain exists, so becoming active, the outbox and the network path trigger nothing. Pinned: `SyncWalkFenceTests.withNoWalkSwitchTheDevStoreNeverSyncs`.
- The stored session is kept and only read. `start()` reads the user id from the keychain (`AppServices.swift:320`, `AuthSession.swift:381`; 1.6 `:423`), shows the account as signed in, and stops at the fence. Nothing signs it out. Its token is refreshed only when a call asks for a session, and nothing in the launch does (opening the Account sheet or Settings ▸ Protection may).
- Edits are captured. The outbox triggers sit in the database and fire on every insert and update unless a remote apply is running (`Triggers.swift:161`; 1.6 `:132`). New rows carry the account's owner id, because it is read from the same stored session (`AppBootstrap.swift:496`).
- Nothing marks the library. The restore hold's file is written only by the copy doors, never by an ordinary launch; the cursor and the pull stage are written only by a round. Two things do run because no chain is configured: the owner adoption is skipped (the next road launch runs it, and it touches only rows with no owner), and the local purge sweep runs (`AppSession.swift:152`; 1.6 `:158`). The sweep takes only tombstones over 30 days old, live purge intents, and quiet savepoints over 90 days old (`PurgeJanitor.swift:527`), and it never takes a row the server has accepted (`:664`). A library made minutes earlier holds none of these.
- The launch's seeds write nothing: a signed-in store with no clean round answers `.awaitingFirstSync` after 20 seconds and records nothing (`SampleLibrarySeeder.swift:1150`), and the dev scope's seed marks stand in any case.

So "launch without the switch" is a sound way to make edits that stay unsent. Its weakness is what a runner can see: the row says "Sync off (dev store)", Data Safety says "Sync is off in this build (development store).", neither shows a count, and the typing helper refuses such a launch, so the library's passphrase cannot be typed and no unencrypted copy can be taken.

**The form the procedure uses:** the switch on, with a handed list that names nobody (`nobody-vxtest@example.invalid`). The road arms, the signed-in account is not on the list, and `connectSyncIfAllowed` returns before the owner adoption and before any chain is made (`AppServices.swift:523-528`). It is the same hold, one guard later, by the app's own refusal. Pinned: `ProdTestRoadTests.armedAndUnlistedComposesNothingAndTheRowSaysWhy`. What it adds: the app's log says so in a line a script can wait for, the row says so, Data Safety shows the count of waiting changes, and the typing helper works. No code changes and no secret is involved.

### 2. Reading "unsent" from outside — TRACED

**The sync row** (`SyncStatusViews.swift`, same at 1.6), in the main window's sidebar. The row's own line is reachable only through System Events, not through `vis-ax` (VX-621; `first-run-walk.sh`, `rowreads`).

| State | The row's words | Doors |
|---|---|---|
| No switch | "Sync off (dev store)" | none |
| The road armed, the account not on the list | "Sync off (dev store) — this account isn't a listed test account" | "Account…" |
| Signed out, on the road | "Signed out" | "Sign in…" |
| Signed in, the library not joined | "Sync isn't on for this library yet" | "Protection…" |
| A round running | "Syncing…" | "Sync now" (greyed), "Account…" |
| Clean | "Synced ‹time›", then "· ‹n› pending" while rows wait | "Sync now", "Account…" |
| Offline | "Waiting to sync (offline)", then "· ‹n› pending" while rows wait | "Sync now" |
| The app ahead of the server (1.7 today) | "Sync error", then the engine's sentence under it | "Retry", "Account…" |
| The server ahead of the app (1.6 after the deploy) | "Sync paused — Variorum needs an update", then "Your account syncs in a newer format than this version reads. Nothing is lost while sync is paused." | none in a Debug build |
| The keys missing | "Sync locked — this Mac hasn't unlocked your account's sync keys" | "Protection…" |

The engine's sentence, the same at both commits (`Sources/VariorumCore/Sync/SyncSchema.swift:644-647` at main `18ed1f540`; 1.6 `:762`), with 1.7's numbers. A14 reads its first sentence word for word, both numbers included, from the row itself (`OC_PAUSED`): "Sync paused: the app and the server are on different schema versions (app 16, server 15). Finish the schema update on the lagging side; nothing is lost while paused (SyncSpec §12)."

The "Sync error" face shows no count, so the row alone cannot prove the outbox is intact.

**Settings ▸ Data Safety ▸ "Your account"** reads the outbox's size and the pull cursor straight from the store (`SyncSafetyFace.swift:67`) and words them (`SyncSafetyWords.swift`), the same at both commits. It is read when the pane opens, so close and reopen Settings for a fresh number.

- On the road, signed in, rows waiting, a refused round included: "‹n› changes are still waiting to go up." (or "1 change is still waiting to go up."), "Nothing is lost while they wait — they are held on this Mac and sent when it can.", "No sync round has finished since Variorum opened.", "Received everything your account had through change #‹cursor›."
- On the road, nothing waiting: "Everything written on this Mac has reached your account."
- The held launch above: "Signed in, but this Mac isn't syncing right now." and, while rows wait, "‹n› changes would go up when it does."
- On the road, signed out: "Not syncing — this Mac keeps your library to itself." with the same second line.

**The unencrypted copy** (Settings ▸ Data Safety ▸ "Export an unencrypted copy of your library.") is the strongest reader. It is an ordinary SQLite file holding every synced row with its words, its `deleted_at` and its `sync_version` (`StorePlaintextExport.swift`, same at 1.6). It leaves out the outbox and the cursor (`:75`), but `sync_version` is 0 on a row the server has never accepted, so the copy says which new rows are unsent. This is how the procedure reads "word for word", "no conflict take" and "nothing in the Trash".

**The app's log** (stderr of a launch with `OS_ACTIVITY_DT_MODE=YES`): "PROD TEST ROAD (VX-510): ARMED for this launch …", "PROD TEST ROAD (VX-510): REFUSED — …", "PROD TEST ROAD (VX-510): the signed-in account is not a listed test account — no sync chain composed", "road: created — library ‹id› …", "road: opened — library ‹id› …", "road: turnOnSync — library ‹id› now names account …". No log line, DEBUG probe or tool prints the outbox count; the two readers above are the only ones. The road's line is written when the services are made, so it appears only after the library has opened: a launch that first shows a notice or a lobby says nothing about the road until that is answered.

### 3. The pause before the server moves — TRACED, and its core half ran green here

A round asks the server for its marker before anything else that touches rows: `makeRoundContext` checks the account, the keys and the device, then `verifySchemaLockstep` (`SyncEngine.swift:647`, `:1074`; 1.6 `:578`, `:1001`). A 16 against a 15 throws there. The scheduler records the sentence and re-reads the outbox's size (`SyncScheduler.swift:286`, `:392`); nothing is pulled, applied or pushed, and the cursor does not move. What shows is the "Sync error" row, not the calm "needs an update" one: that face is kept for the other direction (`SyncStatusViews.swift:254`), as designed.

- Core pins, run here on main's code: `LanesTagColorMarkerTests` — `bothHalvesRefuseTodaysMirrorWithTheOutboxAndCursorIntactThenHealAtTheWindow` and `theScheduledRoundRefusesAtItsOneSchemaCheck`.
- The face's pin, hosted, read and not run: `SyncOutOfDateFaceTests.theAppAheadKeepsTheGenericFace`.

**The road itself does not refuse earlier.** Arming reads only the launch's environment, so the log still says ARMED, and sign-in still works. The deploy checklist said until 2026-12-24 that "the prod test road … refuses too"; that is true of the round, not of the road. The walk script run with 1.7 today would go further than a refusal: no account act checks the marker, so its set-up arm would write the account's vault and only then stop, at the sheet's "Sync hasn't run yet: Sync error." For this check that means 1.7 does no account act before the deploy.

### 4. The migrations — TRACED, and the tests ran green here

`v1_39` is two `ALTER TABLE … ADD COLUMN` (`reading.lanes`, `tag.color`); `v1_40` is one more (`tag.folded_into`), an index, and the tag cascade trigger dropped and made again (`Migrations.swift:1326`, `:1349`). They are the only two migrations between the builds. Adding a column writes no row, so no outbox trigger fires. The outbox triggers are not touched, and neither is `sync_state`.

**After the upgrade the outbox holds exactly the rows it held before.** Two tests show it, one migration each, and what each asserts is this:

- `LanesTagColorMigrationTests.aMigratedStoreGainsBothColumnsNullAndNothingElseMoves` starts at `v1_38`, 1.6's last migration, with three tags and three readings, runs `v1_39` alone, and asserts that the outbox's list of rows, and every old column of every tag and reading, is the same before and after.
- `TagFoldPointerSchemaTests.aMigratedStoreGainsThePointerNullAndTheGuardedCascadeAndNothingElseMoves` starts at `v1_39`, with four tags and their applications, runs `v1_40`, and asserts the same of the outbox, the tags and the applications.

Neither asserts that the outbox had anything in it. It did, because the rows are put in by ordinary inserts and the outbox triggers fire on those, but that is read from the seeding and not from an assertion. No test in the repo runs both migrations over one waiting outbox. The reviewer's test in trace 5 does.

One thing may add rows on a later day. The quiet savepoint of a note left with uncommitted words is an ordinary write that queues one `commit_point` row, so the count can rise by the number of such notes. It changes no word, and the comparison tool allows it by name.

### 5. The first round after the server moves — TRACED; no single test covers it

- The queue holds table names and row ids, never contents (SyncSpec §3), so nothing in it is "in 1.6's format". Each row is read as it stands when it is sent (`SyncEngine.swift:248`; 1.6 `:249`), with every column the 1.7 schema has. The three new ones go up empty, and an empty value is sent as empty, not sealed.
- The pull comes first. It brings back rows this library itself sent before. For a row that also waits in the outbox, a server version no newer than the local one is not merged (`:946`; 1.6 `:874`), so the held change is kept and then accepted on top of the version it was made from. No conflict take can come of it unless another device changed the same take, and none exists.
- A half-finished download left by 1.6 is thrown away and fetched again, because the stage is keyed to the marker (`PullStage.swift:79`). Nothing queued is lost by that.
- 1.7 adds one step before a push, which re-files rows filed under a tag that sync retired (`TagFold.swift:316`). A store from 1.6 has no such tag, so it does nothing here.
- Nothing drops a queued row here. The protocol can: by the server's "purged" answer, which needs a permanent delete; by a merge that ends equal to the server's row (SyncSpec §5); and by a change to a row's metadata that the server rejects for a newer version (§6). The last two need another device to have written the same row, and no other device writes to the account while the edits wait.

**Tests in the repo.** None takes a store at the 1.6 schema with waiting rows through the upgrade and the send. What the suite has is the two halves: the migration tests of trace 4, and the marker tests of trace 3, whose client is born at the 1.7 schema, holds waiting rows, is refused at 15, and then sends them at 16. Run here on main's code, `swift test --filter "LanesTagColorMigrationTests|TagFoldPointerSchema|LanesTagColorMarkerTests"`, its own line: "✔ Test run with 16 tests in 3 suites passed after 0.127 seconds."

**The whole road, shown once, outside the repo.** The cold reviewer wrote the missing test in a scratch clone and ran it there. A library is made at 1.6's last schema with two notes already sent. This check's three edits are made on it, which leaves nine rows waiting. It is upgraded, and the nine are the same nine. Against a server at 15 both the pull and the push are refused, and the nine still wait. At 16 the outbox empties, a second fresh client pulls, and the two hold the same rows with the edited words exact, the tag in place, three takes for three blocks and no labelled take.

- Its result, with the three suites above in the same run: "✔ Test run with 17 tests in 4 suites passed after 0.196 seconds."
- It can fail: with one waiting row deliberately lost inside `v1_40`, "✘ Test run with 1 test in 1 suite failed after 0.234 seconds with 4 issues."
- The orchestrator ran it again at 02:50 on 2026-12-24: "✔ Test run with 1 test in 1 suite passed after 0.160 seconds."
- **Its limits.** It proves the sync engine, not the app and not the real server, which is a stand-in in memory. The three edits are SQL written through the store's own triggers, not 1.6's operations. The 1.6 library is made by copying rows into an empty store at 1.6's schema, not by running 1.6.
- **It is not in the repo's suite.** It needs two small changes outside itself, one of them in the app's own code, and no code lands before the release. The test and those two changes are kept as text: `probes/ReviewOldClientSendTests.swift.txt` and `probes/old-client-send-seams.diff.txt`. VX-1400 lands them after 1.7 is out.

### 6. The second device — TRACED: the script cannot be used for either leg, its steps by hand can

**The join arm** (`first-run-walk.sh`, J4 to J8): a fresh library in an empty slot, signed in; Settings ▸ Protection ▸ "Sync this library…"; the account's passphrase; "Sync this library"; the twelve-words notice's "OK" when it shows; "Synced. Your account's writing is in this library now."; "Done"; the row "Synced ‹time›". From the account it needs a Standard vault, which the 1.6 leg makes.

**Why `--arm join` cannot serve.** After J8 the same process signs out, quits and resets the account (E1 to E3). There is no pause and no option to leave the end out, and its PASS never looks at our edits. The reset would erase the server's rows before the second library had been read. A STOP does keep the account, but a check cannot be built on causing one.

**Why the set-up arm cannot serve as step one.** The labels are not the problem: every face the script presses is the same at both commits. Its end is. After P8 it resets the account, so the 1.6 library would name an account with no vault and no rows.

**The script as it stood at `1e2e7a2c4` is not the better driver.** It differs from main's in one function: `press` stops when `vis-ax` answers 2, an answer that a press that landed gives too (fixed by `eddc0fe09`). It ends in the same reset.

So both legs are done by hand with the walk kit's own functions. The driver below stands on `Tools/WalkKit/castle-walk-lib.zsh`, which has the same presses and captures and no end leg. Its launches are not the script's: they lack the window-frame guard (VX-622) that the script runs before and after each of its own. The driver clicks by coordinates, so it puts that guard on all three of its launches.

### 7. Which account — TRACED from the records

- `std` is the release's own: `Tools/Release/release.sh`'s step 0 runs `first-run-walk.sh std`, which resets it before and after. This check must never use it.
- `castle` is the other standing lifecycle account (R-510-23). It was last recorded holding a Castle vault and notes from earlier walks, which a reset would erase.
- `del` is "the fresh-account / deletion vehicle, re-minted per drill" (R-510-23). Its last recorded state is "`del` = standard rev 1 (fresh, synced once)" (`vx-510-first-run-sync.md:3136`, 2026-10-24), so it existed then with a Standard vault. Nothing standing is lost by resetting it. A0 reads what it is today.

**The check uses `del`.** `castle` is the stand-in if `del` turns out not to exist; the run folder's `products.env` holds the account (`OC_ACCOUNT`), and `castle` is written there before any window opens, never in a shell. The allowlist file exists, mode 600; its values were not read.

**No collision with step 0.** The walk's session is one keychain item, so the two may not run at once, but one after the other is safe: its set-up and join acts file the keys of the account they name and forget no other account's (`AccountActs.swift`; the steps that forget run only when a library leaves or moves account, or when a crashed act is finished). What WOULD take the check's sync keys away between the windows is a dev library entering Castle (`CommonSteps.swift:232`), or any act that leaves, moves or deletes the check's account.

### 8. The dev slot — TRACED; the rename and the comparison were tried over temporary folders

The slot is one folder, `~/Library/Containers/io.lduarte.Variorum.debug/Data/Library/Application Support/Variorum-dev/`. Today it holds 259 files: the store and its two sidecars, the key file, the "lived here" marker, the restore hold, two old key files, `Backups/` and `Previous Libraries/`. All of it moves in one `mv -n` to a sibling name on the same volume, which keeps the folder's inode. An empty slot opens a fresh library, because the marker that would say "a library lived here" went with the folder (`Assess.swift:87`).

**The proof that the other effort's notes came back** is the folder's own: an md5 of every file taken at zero instances before the rename, the same list taken after the rename back, byte for byte the same, and the folder's inode the same. The store is encrypted, so no title is read. The comparison is made BEFORE any launch, because any open and quit changes the store's sidecars.

**What the files do not hold.** This Mac remembers one library at a time (`ExecutorRepairs.swift:175`), so whichever library is opened after a swap greets its first launch once with "This is a different library than the one this Mac last had open" and an "OK". The next session to open the dev store meets it. The notice shows only if another library was opened in between, so a folder put back with nothing opened since brings none.

- **The device's identity goes with that memory.** Once another library has been opened, this Mac no longer remembers the first one, and the first reopens under a newly made device id (`DeviceSection.swift:191-197`). For the server it is then a device it has never seen.
- **The app's preferences** are one set, shared by every library, and are not in the folder. One of them matters to the other effort: the Open list (`openNotes.remembered.ids` and `openNotes.remembered.recency`, `WorkspaceModel.swift:830`). A library that does not hold those notes empties it, as the 1.6 release's walk found twice (`notes/plans/vx-1110/step0-walk.md`). It holds 20 notes today. The procedure keeps the preferences before each window and puts those two lists back after it. The main window's saved frame goes the same way: every launch here deletes it, so that the window comes up at its default size, and it is put back with the lists. A window run a second time keeps the preferences afresh.

## THE PROCEDURE

Two windows, one run folder, one runner. Every command runs from a terminal on the Pro that holds Accessibility, Screen Recording and Automation for System Events (the driver checks and refuses without them). Nothing here is run with `first-run-walk.sh`.

**State.** What can be tried without the screen is pinned: `zsh -f notes/plans/vx-1259/probes/oc-driver-pins.zsh.txt ‹this file›` takes the driver out of this document and runs it over a stand-in repo, screen, keyboard and helpers in a temporary folder. It covers the three launches with the window's place on the display, the export asked for twice, the export's field that has no name of its own and stands far down its pane, where the keyboard is before a secret or a test word is typed, a Settings window that is slow to close, the two words STOP and FAIL, the stage claim, the two apps and main's code against the product's, the renames with their md5 comparison, a second stop at one step, the preferences, the marker, the server query's words against `prod-read.sh`'s fence, and fifteen cases of the comparison tool. Its last line reads "PINS: 0 red".

**The check is done, and both windows passed.** What follows is the procedure as it was run; its present tense is that of the days before the release.

Run live: every row of both windows but B8. Not used live: `oc_copies_aside`; the launch of a returned library when no notice shows; and, by the log's times, a second try at closing Settings.

### Rules for both windows

- **The shell.** Every driver call runs inside `/bin/zsh -f`, and begins there with the `export … ; source …` line given under "Setting up the run folder". An agent's own tool shell may replace `find` and `grep` with functions that skip the apps' container folder unless it is named and that read files by rules of their own. Sourcing the driver does not take those functions away, and the driver's md5 lists, its log lines and its row all come through the two. The pins proved the driver in `zsh -f`.
- **The words look.** Between "Record your twelve words…" and "I've written them down" take no capture and read no text from the screen. (The picture a stop begins with is withheld there by the words guard.)
- **Secrets** are typed by `oc_into` only, never printed, never typed any other way. It scrolls the field into its window, clicks it, and then reads what holds the keyboard. Unless that is the very field it clicked, and a field that hides what is typed (for the address, a text field), it stops, and nothing has been typed.
- **Every launch** goes through `oc_launch_road`, `oc_launch_held` or `oc_launch_notice`. Each takes the main window's saved frame out of the preferences first and checks after that the window lies whole on a display, because the driver clicks by coordinates. The dev store's own frame comes back with `oc_prefs_back`.
- **The unencrypted copies** hold only this check's test sentences. They stay in the run folder, which git ignores, and are deleted at the end.
- **Her app.** The guard stops everything while `/Applications/Variorum.app` runs or while someone is at the machine. It is never quit by a session.
- **What's New.** Each build shows its sheet when the last version recorded differs. Press "Continue" before anything else on screen.
- **Backups.** The dev app may copy each library's backups into its picked folder, `~/Documents/Variorum/Backups/‹the library id's first eight characters›`. Leave them, and name them in the report.
- Captures (`wk_capture ‹name›`) are optional evidence. The words guard withholds them while a text box is on screen, so go to Archived first if one is wanted.

### When a step stops

**Two words, two meanings.** A line beginning **STOP** is the instrument's: the driver could not press, type or read, or a guard held it back. It says nothing about 1.7. A line beginning **FAIL** is about what is being tested: the app, the library, the copies or the server are not as the step requires. A lobby, a failure face, or a "Sync error", "Sync paused", "Sync locked" or "Sync incomplete" row where the table expects another is also a FAIL, whoever notices it. At A14 and at B3 so is a row that reads "Signed out" or "Sync isn't on for this library yet": 1.7 lost the session, or the library no longer names its account. At A4 the same row is a STOP, because a mistyped password looks the same. So is the app's own error on screen, which the driver prints with its line: an export that fails ("StorePlaintextExport …", "SQLite error …"), a sheet that says "Sync hasn't run yet: …" or "Variorum couldn't …". The app's answer that a typed secret does not open the library is a STOP that quotes it, because a dropped key looks the same; the same answer after a clean second try is a FAIL. **Neither word is ever read as a pass**, and a step that was not reached is reported as "not shown". False stops happen: the 1.6 release's own walk stopped at its join step because one key or trackpad event reached the Pro two seconds before a check, and it passed on the next run (`notes/plans/vx-1110/step0-walk.md`).

**After either, in this order:**

1. Press nothing and close nothing. Run `oc_where`, and keep the driver's line. Its first act is `wk_capture stop`, a picture of the app's own windows into the run folder: a lobby or a failure face is a FAIL, and the close-down removes it. It posts nothing. The words guard withholds it when it must, and always while the Bookcase's quick entry is on screen (VX-1333); then the log says WITHHELD, the report says so too, and the rest of `oc_where` runs all the same.
2. Tell the orchestrator both, and wait for its word. The runner never decides alone to go on. After "the author check failed" this matters most: someone may be at the Pro.
3. **On a STOP, and the orchestrator's word to go on:** `oc_stage` with the step's minutes, then the last column of the table, which says for that step whether it is run again as it stands or where to come back in. A sheet or a pane left open is closed by its own "Cancel" or "Close" first. An export whose "‹name› written" line stands above the STOP did take its copy: go on from the command after it.
4. **On a FAIL, or when the word is to end the window:** close down, in this order. The open sheet's "Cancel". `oc_sign_out`. `wk_quit`. `oc_aside stop-‹step›`, unless the slot is already empty (the driver puts the time after that name, so a second stop at one step has a folder of its own). `oc_return cmpA` in Window A, `oc_return cmpB` in Window B. `oc_prefs_back` for that window, which gives back the Open list, the main window's frame and the last version whose What's New was seen. Then the report, with the walk log's last lines. If the app cannot be signed out, quit it all the same and say so, because the next session's sign-in face will differ.

**A server that answered badly for a moment is not the upgrade**, so these are read twice before they count as the FAIL, though the driver prints the word at the first. Write the sentence down each time.

- The row's "Sync error" at B3 or B6: read the sentence under it (`oc_row`), press the row's own "Retry" once, read again.
- The sheet's "Sync hasn't run yet: …" at A6 or B6: press "Done", then the row's "Retry" once, and read the row.
- The sheet's "Variorum couldn't reach your account just now." at A6 or B6: press "Cancel", then the step once more from its last column.

If the second reading is clean, go on and put both in the report. A second error is the FAIL.

**Never, after a stop of either kind, until the orchestrator has read the evidence:** reset the account, run `first-run-walk.sh del`, or delete a library folder or an unencrypted copy. The server's rows, the libraries and the copies ARE the diagnosis. A library set aside is kept, not lost.

**In Window A, starting again is always open.** Nothing there touches anyone else, so when a step leaves a muddle (half a sentence typed, a note filed twice), the way back is the close-down as far as `oc_aside stop-‹step›`, then `oc_copies_aside ‹step›` so that the names are free, then A1 again and on from A3 with a new library. After a whole close-down, or after A17, it is A0 again: the preferences were given back, so they are kept afresh. In Window B the same holds from B5 on: another fresh library can always join.

### Setting up the run folder (once, before Window A)

```sh
export OC_RUN=$HOME/dev/variorum/App/Variorum/DerivedData/vx1259-oldclient/run-$(date -u +%Y%m%dT%H%M%SZ)
mkdir -p $OC_RUN && chmod 700 $OC_RUN && print -r -- $OC_RUN
DOC=‹the path of this file in the checkout you stand in›
for f in oc-driver.zsh oc-compare.py ax-read.swift products.env; do
  awk -v f="$f" '/^```/ { if (on) exit; on = ($2 == f); next } on' "$DOC" > $OC_RUN/$f; [[ -s $OC_RUN/$f ]] || print "MISSING $f"
done
```

**Which two apps.** `products.env` names them, the version and build number each must carry, and the commit the new one was built from. It also holds the commit the release is built from (`OC_RELEASE`, the orchestrator's line) and the test account (`OC_ACCOUNT`). Its three NEW lines (`OC_NEW`, `OC_NEW_IS`, `OC_TREE`) name the build her look ran on, which VX-1405 supersedes: change them here, before any window opens, as WINDOW A says. Every later shell reads it, so a value set in a shell changes nothing; a shell that names another account is stopped, and `oc_use` stops when an app carries another number.

**Whether main, and the release, are still that app's code.** A0 and B0 compare `OC_TREE` with two commits, leaving out `notes/` and `.claude/`: the one the release is built from (`OC_RELEASE`, what its own checkout `~/dev/variorum-release-17` stands at) and main's HEAD. If those two are not the same code themselves, the step stops and says so, and no allowance covers that. Every path that differs is printed, and the step stops, unless each one is a line of `tree-allow.txt` in the run folder. Only the orchestrator writes that file, for a difference that changes nothing this check exercises, such as the release notes' Markdown file. Any other difference is A-1259-3's case: a new build, and Window A again.

Every later shell begins with `export OC_RUN=‹that path› OC_CLAIM=‹the claim's name›; source $OC_RUN/oc-driver.zsh`. The claim's name has no default: it is the one in the claim line the stage holder gives at its GO. The same run folder serves both windows; write its path in this file's LIVE STATUS when Window A opens.

### WINDOW A — before the server moves

**What this window waits for: nothing.** VX-1405 is merged (PR #89), and it is app code, so A-1259-3 applied: both windows run on a Debug build of the release's commit, `a5b970bd1`, and that build is made. The `products.env` below still names the build her look ran on. So its three NEW lines are changed in each new run folder before the window opens, and the orchestrator sets `OC_RELEASE`; A0 stops when either was left alone. The runner starts at the orchestrator's word.

1. Read the tree in the checkout the product was built from. The first command prints nothing, the second prints the tree, the third the build number the product must carry.
   ```sh
   git -C ‹the checkout› status --porcelain
   git -C ‹the checkout› rev-parse --short=9 HEAD
   git -C ‹the checkout› rev-list --count HEAD
   ```
2. Read the product: its version, then its build number.
   ```sh
   /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' -c 'Print :CFBundleVersion' ‹the product›/Contents/Info.plist
   ```
3. The two build numbers must be the same, because the number is the count of commits at the tree (17125 at `4906e40d7`, 14057 at `1e2e7a2c4`). If they differ, the product is not that tree's: stop, and ask.
4. In `$OC_RUN/products.env` change exactly these three lines, and no other:
   ```sh
   OC_NEW=$HOME/Library/Developer/Xcode/DerivedData/variorum-17-release-debug/Build/Products/Debug/Variorum.app
   OC_NEW_IS='1.7 (17175)'
   OC_TREE=a5b970bd1
   ```
   `OC_RELEASE` is the orchestrator's: the commit `release.sh` built, `a5b970bd1`, read by `git -C ~/dev/variorum-release-17 rev-parse --short=9 HEAD`.
5. A0 then checks all of it: the bundle and both numbers (`oc_setup`), and the release's commit and the main checkout against the tree (`oc_tree`), so `~/dev/variorum` has to stand at the merge or later.

**What it no longer waits for: the server's access token.** Every server read and both resets use it, and it was dead at 01:15 on 2026-12-24. The author replaced it at 01:33, and the read-only marker probe answers `[{"marker":15}]` again.

**The reset is allowed.** A1 resets the test account on production, and B10 does it again. A-1259-6 held both until she was asked. Her answer is R-1259-10 in `notes/plans/fixes/vx-1259-release-17-ready.md`, 2026-12-24, and it is yes. It covers every reset of `del` this procedure makes: before Window A, after the verdict, and once more each time Window A is started again. The runner asks nobody for it.

**The stage:** the runner asks the stage holder and runs the exact claim line it gives, 90 minutes. (The whole first-run walk with its set-aside and restore fitted inside such a claim with time to spare: `notes/plans/fixes/vx-623-walk-self-reset.md`, UNIT 2.) The runner never renews or forces a claim. A9 and A14 stop when too few minutes are left, and the runner asks the holder for more. The numbers, 40 and 25, are meant to leave room for the rest of the window and the return of the dev store; they are estimates, not measurements. The window may not overlap another effort's use of the dev store.

| # | Do | Read | PASS | If the driver stops here |
|---|---|---|---|---|
| A0 | `wk_leg A0 && oc_stage && oc_setup && oc_tree && wk_zero && oc_marker 15 && oc_uid && oc_prefs_keep A` · `$OC_REPO/Tools/prod-reset-test-account.sh $OC_ACCOUNT --dry-run` | the setup line; main and the release against the product; zero instances; the marker; the helper's BEFORE line | "setup ok"; "main's code is the product's (‹`OC_TREE`›), and so is the release's (‹`OC_RELEASE`›)"; `[{"marker":15}]`; "the preferences kept"; BEFORE shows `auth user 1` and `entitlement 1` | Again as it is. The tree check's paths wait for the orchestrator |
| A1 | The reset, allowed by R-1259-10. `$OC_REPO/Tools/prod-reset-test-account.sh $OC_ACCOUNT --log $OC_RUN/reset-before.log` | its last line | "AT REST" | Again as it is: at rest already, it writes nothing |
| A2 | `oc_aside cmpA` | the log line | "set aside whole", the number of files, the inode | Again as it is while the slot still holds the dev store. After a line that says the rename failed or did not prove out, nothing moves until the orchestrator has looked |
| A3 | `wk_leg A3 && oc_use old && oc_launch_road && oc_whats_new && oc_row_is "Signed out"` | the driver's lines; `grep 'road: created' $WK_APPLOG` | "the next launch opens 1.6 (14057)"; "PROD TEST ROAD ARMED"; "the main window (…) lies whole inside a display's visible frame"; "road: created — library ‹id›"; the row "Signed out" | `wk_quit`, then again. The library is made by then, so the log says "road: opened" |
| A4 | `oc_sign_in && oc_row_is "Sync isn't on for this library yet"` (presses "Sign in…", types Email and Password, presses "Sign In", waits for the sheet's "Sign out", presses "Close"). The first live use of the two readings before a secret | the row | that row | "Close" on the sheet. If the row still says "Signed out", again as it is; if not, only the reading |
| A5 | `oc_words` (Settings ▸ Protection ▸ "Record your twelve words…" ▸ "Copy", stashed unread, "I've written them down", "Close") | the driver's line | "the words stashed (never printed)" | Before that line: again from the start; a new look gives new words, and the last ones stashed are the ones that count. After it: press what is left, "I've written them down", then "Close" |
| A6 | `oc_turn_on && oc_row_is Synced` ("Turn on sync…", "New passphrase", "Again", "Your twelve words", "Turn on sync", then "Done") | the sheet; the row | "Synced. Your library is on your account now."; "Synced ‹time›" | Before the "Turn on sync" button is pressed: "Cancel", then `oc_settings Protection && oc_turn_on`. After it: never press it again; read the sheet, press "Done", then only the reading |
| A7 | On the Bookcase: `oc_quick 'The kettle went on at six. {t:"OC one"}'` and `oc_quick 'The second note keeps its words and gains a tag. {t:"OC two"}'` (each files with ⌘⏎) · wait ten seconds · `wk_press "Sync now" AXButton && sleep 5 && oc_row_is Synced && oc_count` | Data Safety | "Everything written on this Mac has reached your account."; write down the number in "through change #‹n›" | A note filed twice cannot be told from here. `oc_export tryA7`, then `sqlite3 -readonly $OC_RUN/copies/tryA7/Variorum-unencrypted.sqlite 'select title from container'`, and file only what is missing |
| A8 | `oc_export X0 && oc_server A8 && wk_quit` | the copy; the server's counts | X0 holds 2 notes; `n_container` 2, `labelled_takes` 0; "zero instances" | Again from the part that stopped. A failed export can be asked for again under the same name |
| A9 | `wk_leg A9 && oc_stage 40 && oc_launch_held && oc_row_is "Sync off (dev store) — this account isn't a listed test account" && oc_count` | the driver's line; the row; Data Safety | "held launch …"; that row; "Signed in, but this Mac isn't syncing right now." with NO "would go up" line. Make no edit until all three are read | `wk_quit`, then again |
| A10 | `oc_edit_new` — edit 1, a new note from the quick entry | nothing here | A13 decides | See what landed before typing again: `oc_export tryA10 && oc_compare edits tryA10` prints the three notes and the tag as they stand (its verdict does not count here). Make only what is missing. Half a sentence, or a note twice: start Window A again |
| A11 | `oc_edit_change` — edit 2: ⌘K, "OC one", ⏎; the end of the note; the sentence pasted; ⌘S | nothing here | A13 decides | As A10, with `tryA11` |
| A12 | `oc_edit_tag` — edit 3: ⌘K, "OC two", ⏎; ⌘⇧I (Tag Note); one click on the tag field, which the chord leaves without the keyboard; "ocheld"; ⏎; ⎋ · then `oc_close_note` twice · `wk_quit` | the driver's line | "zero instances"; A13 decides the edit | As A10, with `tryA12` |
| A13 | A second held launch, which edits nothing: `wk_leg A13 && oc_launch_held && oc_count && oc_export X1 && oc_server A13 && oc_compare pending X0 X1 && oc_compare edits X1 && oc_same A8 A13 && wk_quit` | the count, N; the two verdicts; the server | "‹N› changes would go up when it does." Write N down; PASS pending; PASS edits, which is what says that A10 to A12 landed; "the server is as it was at A8" | `wk_quit`, then again; if X1 was written, from `oc_server` on. A FAIL of `edits` here is the driver's typing, not 1.7: mend an edit that is missing in a held launch and take the copy again as `X1b`, which then stands for X1 below. Text that strayed into a note cannot be mended: start Window A again |
| A14 | THE UPGRADE: `wk_leg A14 && oc_stage 25 && oc_use new && oc_launch_road && oc_whats_new && oc_row_is "Sync error" 30 "$OC_LOST" && oc_row_is "$OC_PAUSED" && oc_count` · then `wk_press Retry AXButton && sleep 5 && oc_count` | the row; the sentence; Data Safety, twice | "the next launch opens 1.7 (‹n›)", with the build number `products.env` names; the library opens with no lobby and no notice; "Sync error"; the sentence with "(app 16, server 15)"; "N changes are still waiting to go up." with A13's N; the same N and the same "through change #" after "Retry" | `wk_quit`, then again. The upgrade itself ran at the first opening, so write down what THAT opening showed: a lobby or a failure face then is a FAIL even if the second is clean |
| A15 | `oc_export X2 && oc_compare upgrade X1 X2 && oc_compare edits X2 && oc_server A15 && oc_same A13 A15` | the verdicts; the server | PASS upgrade; PASS edits; "the server is as it was at A13" | Again from the part that stopped |
| A16 | `oc_sign_out && wk_quit` (Settings ▸ Protection ▸ "Sign out…" ▸ "Sign Out") | the row | "Signed out"; "zero instances" | Again as it is; if the row already says "Signed out", only `wk_quit` |
| A17 | `oc_aside A && oc_return cmpA && oc_prefs_back A` · release the claim, telling the stage holder: "the next launch of the dev store shows 'This is a different library than the one this Mac last had open' once; press OK" | the md5 comparison; the preferences | "returned whole … every md5 the same"; "the Open list holds ‹n› note(s), as before"; "the main window frame is as before". When a What's New sheet moved the last version seen, "What's New's last version is given back: '‹1.6›' -> '‹1.7›'", and that key is not among the others. Of the other keys that differ, `appearanceChoice` may not be one; the Settings window's frame, the backup log, the idle mark, `variorum.calmAsks.*` for the new library, the save panel's `NSOSPLastRootDirectory` and `NSWindow Frame GoToSheet`, and `currentBlock.‹id›` for the test notes may | From the part that stopped. If the name A is taken by an earlier run of this window, `mv -n` that folder to `Variorum-dev-oldclient-A-‹the day›` first. A FAIL of the md5 comparison: launch nothing, and ask |

**Between the windows.** Library A waits in `Variorum-dev-oldclient-A`; the account waits with A's rows on the server. Until Window B ends nobody runs `first-run-walk.sh del` or the reset helper on `del`, signs that account in, deletes that folder, or puts a dev library into Castle.

**Window A alone already settles** that 1.7 opens a 1.6 library holding unsent changes, keeps every row and word, and says why it is not syncing. A FAIL in it holds the release, and the server is not moved. A STOP is not a pass: the window is finished or run again, and the server waits for that.

### WINDOW B — inside the release window, after the deploy's verify reads marker 16

**The stage:** its own claim of 60 minutes, or the release's claim if one session holds both; either way `OC_CLAIM` is the name in the claim line the stage holder gave. The release's own first-run walk (`std`) may run just before this or just after, never at the same time. While this window is open every 1.6 anywhere is paused, so nothing optional is added to it. B4 stops when fewer than 30 minutes are left.

| # | Do | Read | PASS | If the driver stops here |
|---|---|---|---|---|
| B0 | `wk_leg B0 && oc_stage && oc_setup && oc_tree && wk_zero && oc_marker 16 && oc_server B0 && oc_same A15 B0 && oc_prefs_keep B` | main and the release against the product; the marker; the server | "main's code is the product's (…), and so is the release's (…)", or "… only where it is allowed"; `[{"marker":16}]`; "the server is as it was at A15"; "the preferences kept" | Again as it is. The tree check's paths wait for the orchestrator |
| B1 | `oc_aside cmpB && oc_return A` | both lines | library A "returned whole … every md5 the same": nobody touched it | If the dev store is aside already, only `oc_return A`. Otherwise as A2 |
| B2 | `wk_leg B2 && oc_use new && oc_launch_notice && oc_whats_new && oc_row_is "Signed out" && oc_count` | the driver's line; the row; Data Safety | "the next launch opens 1.7 (‹n›)", the number A14 read; "PROD TEST ROAD ARMED". If another library was opened since A14, "This is a different library than the one this Mac last had open" showed once and was answered with "OK"; if none was, it did not show. Both are right, and the driver says which. "Signed out"; "‹N› changes would go up when it does." with A14's N. One or two more is the quiet savepoint of trace 4, and B4's tool says exactly which rows | `wk_quit`, then again; the notice will not show a second time |
| B3 | `oc_sign_in && oc_row_is Synced 120 "$OC_LOST" && oc_count` — no passphrase is asked, and the round starts by itself | the row; Data Safety | "Synced ‹time›" with no "pending"; "Everything written on this Mac has reached your account." | "Close" on the sheet. If the row still says "Signed out", again as it is; if not, only the reading |
| B4 | `wk_leg B4 && oc_stage 30 && oc_export X3 && oc_compare sent X0 X2 X3 && oc_compare edits X3 && oc_server B4 && wk_quit` | the verdicts; the server | PASS sent; PASS edits; `n_container` 3, `n_tag` 1, `n_post_tag` 1, `labelled_takes` 0, `deleted_notes` 0; `n_device_cursor` 1 if B2's notice did not show, 2 if it did (trace 8: A came back under a new device id) | Again from the part that stopped |
| B5 | `oc_aside A2 && wk_leg B5 && oc_launch_road && oc_whats_new && oc_row_is "Sync isn't on for this library yet"` — the sign-in outlives the library | `grep 'road: created' $WK_APPLOG`; the row | "road: created — library ‹another id›"; that row | If A is aside already: `wk_quit` if the app runs, then from `wk_leg B5` |
| B6 | `oc_join && oc_row_is Synced && oc_count` ("Sync this library…", "Your account's passphrase", "Sync this library", the notice's "OK", "Done") | the sheet; the row; Data Safety | "Synced. Your account's writing is in this library now."; "Synced ‹time›"; "Everything written on this Mac has reached your account." | Before the "Sync this library" button is pressed: "Cancel", then again as it is. After it: read the sheet, press "OK" or "Done", then only the reading. If neither is clear, `wk_quit`, `oc_aside stop-B6`, and B5 from `wk_leg B5`: a third library joins as well as a second |
| B7 | `oc_export X4 && oc_compare second X3 X4 && oc_compare edits X4 && oc_server B7` | the verdicts; the server | PASS second; PASS edits; `n_device_cursor` one more than in B4, or one more again for each extra library B6 used | Again from the part that stopped |
| B8 | A look at the second library, by a person: `oc_open "OC one"`, then "OC two", then "OC three"; in each, ⌘2 (Takes) and ⌘1 (Write). Then Library in the sidebar and the Trash door on its masthead | the pages; `oc_says 'The Trash is empty'` | the words of WHAT COUNTS AS SURVIVING; one take on every block; "The Trash is empty." B7's `edits` has already settled words, takes and Trash from the copy. The driver has no reader for a note's page: what nobody read is reported as "not read", never as a pass | Skip it and report "not read" |
| B9 | `oc_sign_out && wk_quit` · `oc_aside B && oc_return cmpB && oc_prefs_back B` · the sentence of A17 about the notice, to the stage holder | the md5 comparison; the preferences | "Signed out"; "zero instances"; "returned whole … every md5 the same"; the Open list and the main window frame "as before" | As A16 and A17 |
| B10 | Report the verdict. ONLY after the orchestrator has read it, the last reset (R-1259-10 allows it): `$OC_REPO/Tools/prod-reset-test-account.sh $OC_ACCOUNT --log $OC_RUN/reset-after.log`; then delete `$OC_RUN/copies`, every `$OC_RUN/copies-*`, and the folders `Variorum-dev-oldclient-A2`, `Variorum-dev-oldclient-B`, every `Variorum-dev-oldclient-A-*` and every `Variorum-dev-oldclient-stop-*`; release the claim. The 1.6 checkout and its build folder go when the release is done: `git worktree remove ~/dev/variorum-vx-1259-old16` and `variorum-16-oldclient` | the helper's last line | "AT REST" | Again as it is |

**If Window B ends in a FAIL, the publish waits until the cause is understood.** This is settled: R-1259-11, her words of 2026-12-24, "I agree that we can go ahead with it as planned, knowing that if the second half fails, the publish will wait until we understand." The server is at 16 by then and does not go back: the event has no rollback, and a mirror put back to 15 with the new columns still there would stop a 1.6 client at the first tag or book it pulled (the deploy checklist says the same of the in-between builds). So every 1.6 stays paused meanwhile, losing nothing. The runner closes down and reports; nobody in the window weighs publishing anyway.

**If it ends on a STOP and the send is not shown, the publish waits too** (the orchestrator's ruling A-1259-7: it is R-1259-11's case). The send is shown by B4's two verdicts, PASS sent and PASS edits, and by nothing else.

1. The runner runs `oc_where`, reports, and waits.
2. The orchestrator reads the stop, and may order ONE re-entry, at the point the step's last column names.
3. If the send is still not shown, the publish waits, and the author decides, with what was shown and what was not put to her.

**If it ends on a STOP after B4 passed,** the send is shown and the second library is not. The report says so in those words, and the publish waits for the author's word, with exactly that put to her (the orchestrator's ruling A-1259-8).

## WHAT COUNTS AS SURVIVING

| What must hold | How it is read |
|---|---|
| "OC three", the new note, reads "This whole note was written while sync was held." | `oc_compare edits` on X2 (after the upgrade), X3 (after the round) and X4 (the second library) |
| "OC one", the changed note, reads "The kettle went on at six. This sentence was added while sync was held." | the same |
| "OC two" wears the tag "ocheld", and no other note does | the same |
| The upgrade changed no row and no word, and only added the three empty columns | `oc_compare upgrade X1 X2` |
| Everything that was waiting was sent, and nothing else moved | `oc_compare sent X0 X2 X3`; Data Safety's "Everything written on this Mac has reached your account."; the server's counts |
| The second library holds the same rows, column for column | `oc_compare second X3 X4` |
| No conflict take | `edits` fails on any block with two takes or any labelled take, and a conflict take is labelled "conflict"; the server's `labelled_takes` is 0; Takes in B8, if a person read it |
| Nothing in the Trash that was not put there | `edits` fails on any `deleted_at` in any synced table and on any purge request; the server's `deleted_notes` is 0; "The Trash is empty." in B8 |
| No error face | the row, at B3 and B6, reads "Synced ‹time›" and never "Sync error", "Sync paused …", "Sync locked …" or "Sync incomplete …". The one expected "Sync error" is A14's |

## WHAT THE PROCEDURE DOES NOT PROVE

- **The real apps and the installer.** Both builds are Debug builds of the release commits, on the dev store. Sparkle's update, the DMG, the notarized app, the Release configuration and the real app's own keychain items and container are not exercised. On her user account on the Pro, any build with the real id opens her real library, so that path needs a second macOS user and her hands.
- **An upgrade done while signed in and offline.** Between the windows the app is signed out, because that is the Debug app's resting posture. A real person stays signed in. A14 does open 1.7 on the session 1.6 stored; the round that sends starts from a fresh sign-in.
- **The same device sending.** If another library was opened between the windows, A reopens under a new device id, so the changes are sent by a device the account has never seen (trace 8). A real person's Mac keeps its identity through the update. B2 says which of the two this run was.
- **A large library or a long backlog.** Two notes and three edits, one push. No second pull window, no resumed download.
- **Two devices changing the same thing.** Nothing else writes to the account while the edits wait, so no merge and no conflict is tried.
- **Every kind of row.** Notes, blocks, takes, placements, savepoints, a tag and its application. Books, gatherings, comments, references, wings and deletions are not among the unsent edits.
- **Castle.** The library and the account are in Standard.
- **The phone.** Its upgrade from marker 15 is not touched.
- **That sync is off because the network is.** The hold is the app's own refusal, not a lost connection.

**Of the run on 2026-12-24 in particular.** Nobody looked at the second library's pages: its words, takes and tag were read from its copy, not from the screen. And A sent its changes under a new device id, because the first-run walk had opened other libraries in between.

## FOR THE ORCHESTRATOR

Each entry is a place where the design needed a decision. The rulings are the orchestrator's, recorded in `notes/plans/fixes/vx-1259-release-17-ready.md`. Entries 1 and 2 were the author's, and she has answered both. Entry 9 is ruled too (A-1259-8). None is open.

1. **The half that matters most runs after the point of no return.** The design has the first three steps before the deploy "so a failure is found first". Whether the unsent changes are SENT by the app to the real server can only be seen once the server is at 16, and the server does not go back. What is known before then: the engine does send them, shown headless in the reviewer's scratch test, with its limits (trace 5). **Answered: (a), R-1259-11**, her words of 2026-12-24: "I agree that we can go ahead with it as planned, knowing that if the second half fails, the publish will wait until we understand." **And A-1259-7:** a window that ends on an instrument's STOP with the send not shown is the same case. The runner runs `oc_where`, reports and waits; the orchestrator may order one re-entry at the step's documented point; if the send is still not shown, the publish waits, and she decides with what was and was not shown put to her. The two choices as they stood:
   - **(a) As designed.** Window A before the deploy, Window B inside the release window. The engine's send is already shown; Window B adds the app and the real server. The procedure is written to this.
   - **(b), not chosen: the whole check rehearsed first on a throwaway project** taken from 15 to 16 with the same file. It would show the app and a real server before anything is irreversible. It is a piece of work of its own, not a change of launch line:
     - *The project.* The earlier throwaway is deleted, so she makes a new one. Its mirror has to be built up to marker 15 from the files under `Server/supabase/`; which of them a fresh project needs, and in what order with the `maintenance/` files, is not traced. A test account there needs its email confirmed and an entitlement, or every push is refused.
     - *Another way to hold sync off.* With a walk project the test road is refused (`ProtectionWalkSwitch.swift:254`), and every account is then admitted (`AppServices.swift:406-413`), so A9's held launch would send the edits instead of holding them. A launch with neither switch still holds sync, but shows no count and allows no copy. Signing out holds it too, shows the count and allows the copy, but the edits are then made with no owner and stamped at the next sign-in.
     - *Another server reader and reset.* `prod-read.sh:31`, `prod-reset-test-account.sh:50` and `prod-confirm-test-user.sh:72` are pinned to production, so `oc_marker`, `oc_uid`, `oc_server`, `oc_same` and both resets would read or write the wrong server. Each needs a counterpart pinned to the new project.
     - *Another typing road.* `type-prod-test-secret` refuses a launch that carries a walk project. The older helper for a throwaway is pinned to the deleted one.
2. **The reset of the test account.** The check resets `del` before it starts and after its verdict. Her standing ruling names the first-run walk; this is another walk on the same accounts. **Ruled A-1259-6: asked of her first. Answered: yes, R-1259-10**, 2026-12-24, for every reset the check may need: one before, one after, and one more each time Window A is started again.
3. **How sync is held off.** (a) A launch without the switch; (b) the switch with a list that names nobody; (c) signing out on the road. (a) is sound but shows no count and allows no unencrypted copy. (c) shows both, but the rows would be made with no owner and stamped later, which is less like a real 1.6. **Ruled A-1259-1: (b).** It can only ever admit nobody, it is the app's own pinned refusal, and it shows the count of what waits.
4. **Which account.** `del`, with `castle` as the stand-in. **Ruled A-1259-2: `del`.** If A0 finds no such account, it has to be signed up in the app and confirmed with `Tools/prod-confirm-test-user.sh`, or `castle` used and its standing Castle vault lost: a question for the orchestrator then.
5. **Which 1.7 opens the library in Window B.** The product on disk is 1.7 (17125), from `4906e40d7`. **Ruled A-1259-3: the product on disk, while main's code is identical to its tree.** Any app code that lands before the release means a Debug build of the release commit (the three NEW lines of `products.env`) and Window A again on it. **VX-1405 is that case:** both windows run on the Debug build of main's tip after its merge (WINDOW A). A0 and B0 check it ("Whether main, and the release, are still that app's code").
6. **Giving the dev store back.** (a) Files compared, no launch; (b) one launch to see the other effort's notes and press "OK" on the notice. (b) changes the store's sidecar files and spends the notice. **Ruled A-1259-4: (a)**, with the notice told to the stage holder at each window's release.
7. **The two launches of 1.6 with sync held** (A9 and A13). The second only settles the savepoints written on leaving a note, so that N is the same number before and after the upgrade. **Ruled A-1259-5: both stay.**
8. **What these batches noticed beside their own work.** (i) The deploy checklist said the prod test road "refuses too until the window". The road arms; the round refuses, and with 1.7 before the deploy the walk script would write the account's vault before it stopped. Corrected in the checklist on this branch, after the second review. (ii) `castle-walk-lib.zsh` builds its own older words guard when none is in its folder, and that one does not fail closed. The driver puts the current one there first. (iii) `vx-510-first-run-sync.md` and `vx-623-walk-self-reset.md` have no FOR A LATER READER section, though records are pointed at by that name.
9. **A window that ends on a STOP after the send is shown.** R-1259-11 is about a second half that fails, and A-1259-7 about a stop with the send not shown. Neither says what a stop in B5 to B8 means for the publish, once B4 has passed: the app has sent the three edits to the real server word for word, and no second library has read them back. (a) The publish waits, and the author decides with that put to her. (b) The publish goes on, and the report says the second library was not shown. (c) As (b), but only after one more fresh library was tried from B5. **Ruled A-1259-8: (a).** It is the only one that decides nothing in her place, and it does not hold Window A. A re-entry at B5 stays open to the orchestrator's word either way, since another fresh library can always join.

## THE LADDER

### Round 1 — Opus, cold, on tip `ec0ccc375`

0 blocker · 5 major · 5 minor · 1 nit. Arbitrated by the orchestrator against the code and her words: all eleven agreed. Each was read against the code here before it was changed. The pins are offline (`probes/oc-driver-pins.zsh.txt`): with the pins as they stood then, "PINS: 14 red" on the edition the review read and "PINS: 0 red" on the one that answered it. Of the fourteen, the two the findings asked for are named below; the others are red there because the thing they pin did not exist yet.

| # | Severity | Finding | Ruling | What changed | Commit |
|---|---|---|---|---|---|
| 1 | MAJOR | B2 waits 40 s for the "different library" notice and stops without it. The notice shows only if another library was opened since A14, so a healthy library could stop the window with the server already at 16. | Fix as proposed, with a pin. | `oc_launch_notice` waits in one loop for the notice (and answers it) or the ARMED line. B2 passes either way and the driver says which. Pin "launch: no notice, the log says ARMED": on the old edition "RED … the notice never showed", now "ok". | `cb4772b8b`, `8213a3410` |
| 2 | MAJOR | The throwaway rehearsal was described as a change of account and launch line. The held launch, the server reads, the resets and the typing helper would all break. | Rewrite it at its real cost, checked in the code. | Entry 1 (b) lists the project and its mirror, another hold, another server reader and reset, another typing road, each with its line in the code. What a fresh project needs from the SQL files is said to be untraced. | `bbe45eee6` |
| 3 | MAJOR | The cheapest proof was left out: the send can be shown headless before the deploy. The reviewer wrote and ran it in a scratch clone. | Agreed, and nothing lands in `Tests/` or `Sources/` before the release. Keep the texts; say what it shows and what it does not. | Trace 5, the reader section and entry 1 carry it with its own result lines and limits. The test and its two seams are kept as text under `probes/`. VX-1400 lands them after the release. | `bbe45eee6` |
| 4 | MAJOR | Every stop ended the window; a retried export was refused by its own empty folder; "press nothing" and "sign out, quit" contradicted each other. | Fix as proposed, with a pin. | "When a step stops": STOP and FAIL, one order of acts, nothing resumed without the orchestrator's word. A last column gives every step its way back. The driver prints the two words. A copy counts as taken only once the app said so. Pin "export: the same name again after that failure": on the old edition "RED … X1 was taken already", now "ok". | `cb4772b8b`, `8213a3410` |
| 5 | MAJOR | The reset was an unconditional step, though the record holds it for her. | Gate A1 and B10 on her recorded answer; write in the six rulings. | Window A does not open, and neither reset runs, until the record carries her words. A-1259-1 to -6 stand under the entries they answer. | `bbe45eee6`, `8213a3410` |
| 6 | MINOR | A10 to A12 and B8 passed on "the page", which nothing reads. | A13's `edits` decides A10 to A12; B8 is read by a person or reported as not read. | As ruled. No reader was added: reading a note's page can only be tried with an app on screen. | `8213a3410` |
| 7 | MINOR | B5 launched the app even when the folder move before it had failed. | `&&`, and a sweep. | B5, and the same shape at A0, A3, A9, A13, A14, B0, B2 and B4. No step's table entry joins two driver acts with `;` now. | `8213a3410` |
| 8 | MINOR | The claim was checked once, never for its minutes, and its name was fixed. | The name from `OC_CLAIM`, no default; a check of the minutes before A9, A14 and B4 that stops and asks. | `oc_stage ‹minutes›`; 40, 25 and 30 left, called estimates. It never claims, renews or forces. Pinned. | `cb4772b8b`, `8213a3410` |
| 9 | MINOR | If another library is opened between the windows, A reopens under a new device id. | Add the line and the conditional expectation. | Trace 8, "does not prove", and B4's `n_device_cursor`: 1, or 2 if B2's notice showed. | `bbe45eee6`, `8213a3410` |
| 10 | MINOR | Trace 4 said more than its tests assert. | Say what each asserts. | Trace 4 names each test's starting schema and assertions, and that neither asserts a waiting row. | `bbe45eee6` |
| 11 | NIT | `del`'s last recorded state is known. | Quote it. | Trace 7 quotes it; A0 still reads today's. | `bbe45eee6` |

**Found while applying, not the reviewer's.** The check would have emptied the other effort's Open list. That list is a preference shared by every library, not in the folder, and a library that does not hold its notes clears it; the 1.6 release's walk met this twice (`notes/plans/vx-1110/step0-walk.md`). `oc_prefs_keep` and `oc_prefs_back` keep the preferences before each window and put the two list keys back after it, and name every other key that differs. Pinned over a preferences domain of the pins' own (`cb4772b8b`; trace 8, A17 and B9).

### Round 2 — Opus, cold, a fresh reviewer, on tip `dcf59d347`

0 blocker · 2 major · 7 minor · 3 nit. All twelve agreed by the orchestrator. Each was traced here before it was changed. The pins were written first and run on the edition the review read: "PINS: 56 red"; on the edition that answers it, "PINS: 0 red". All fifty pins of round 1 are green on both. The old edition's own line is quoted below where a finding is about behaviour. Every one of those pins reads "ok" now.

| # | Severity | Finding | Ruling | What changed | Commit |
|---|---|---|---|---|---|
| 1 | MAJOR | The library's passphrase was typed without knowing where the keyboard is. A field out of view would send it, in the clear, into the quick entry behind Settings. | Two checks at every place a secret is typed: the field's centre inside its window, scrolled there; the keyboard in a field that hides what is typed. Otherwise STOP before the helper runs. | One way to type a secret, `oc_into`, used by the export, the sign-in, the set-up and the join. The keyboard must also be in the very field that was clicked. "PIN secret: the field lies below the Settings window and the pane will not scroll: RED (exit 0, …) - … S1 written", and "PIN secret: that field, and the typing helper was never called: RED"; the same pair for a click that did not take, in all four places. | `95cbb3352` |
| 2 | MAJOR | What Window B's end means for the publish was wrong for a FAIL and missing for a STOP. | Write in R-1259-11, and A-1259-7 for a stop with the send not shown. Nothing may read a STOP as a pass. | The end of WINDOW B, "When a step stops", the reader section and entry 1. What a stop AFTER the send means was found unruled: entry 9, PROVISIONAL then, ruled since (A-1259-8). | `189391c66` |
| 3 | MINOR | The app's own failures were printed as STOP. | FAIL when the app's own error line is on screen, in the export, the set-up and the join. | `oc_app_well` and `oc_round`. "PIN own words: the export fails: RED … STOP (PIN): the export never said 'Written: …' (SQLite error 1: disk I/O error)"; "PIN own words: the join's first round is refused: RED … STOP (PIN): the join never confirmed its first round". Because the word now comes at once, the rule that reads "Sync error" twice at B3 and B6 covers the sheet's own line too. | `95cbb3352`, `189391c66` |
| 4 | MINOR | A window run again put back the first run's Open list. | Mark the kept file as spent once it is put back. | `oc_prefs_back` renames it. "PIN preferences: the same window again keeps a fresh list: RED … the preferences of window A were kept already". | `95cbb3352` |
| 5 | MINOR | Nothing checked which 1.7 is opened. | A tree check at A0 and B0 with an allow list only the orchestrator writes; both apps' numbers asserted; the two paths kept in the run folder. | `oc_tree`, `products.env`, `oc_number`. "PIN product: a 1.7 with another build number: RED (exit 0, …) - … the next launch opens 1.7 (17126)"; "PIN product: a later shell opens the run folder's 1.7, whatever its own OC_NEW says: RED". Run once on the real files, read only: "main's code is the product's (4906e40d7)". | `95cbb3352` |
| 6 | MINOR | Text her answers have overtaken. | Bring it level, and name R-1259-10 and R-1259-11 where the runner looks. | The reader section, LIVE STATUS, WINDOW A, A1, B10, entries 1 and 2; in the run's record only the lines the review names. | `189391c66`, `3dbe7dfc9` |
| 7 | MINOR | The driver's launches lacked the walk script's window-frame guard. | Add it to all three, with the saved frame under the same keep and put-back as the Open list. | `oc_frame_reset` and `oc_frame_check`, their four pure parts letter for letter the script's (pinned). "PIN frame: the notice launch, the window partly off the display: RED (exit 0, …)", and the same for the held and the road launch. No launch runs while the preferences are not kept. | `95cbb3352`, `189391c66` |
| 8 | MINOR | The deploy checklist's sentence about the test road was known to be wrong. | Correct that one sentence now. | Corrected; it ends with when the first-run walk may start. | `3dbe7dfc9` |
| 9 | MINOR | A second stop at one step jammed, and some copies were never deleted. | The time in both names; B10 lists `copies-*`. | `oc_aside` puts the time after a stop's name, `oc_copies_aside` does the copies. "PIN stop: the slot aside at A8 a second time: RED … Variorum-dev-oldclient-stop-A8 already exists - never merge into a folder". | `95cbb3352` |
| 10 | NIT | B2 and B5 skipped `oc_whats_new`. | Add it. | Added. | `95cbb3352` |
| 11 | NIT | A missing copy gave a Python traceback. | Check that the file exists; print STOP. | A copy also needs the mark that the app said it was written. "PIN compare: a copy that was never taken: RED … sqlite3.OperationalError: unable to open database file". | `95cbb3352` |
| 12 | NIT | VX-1400 was "a ticket" here and missing from the run's record. | Name it. | Named in both places here, and listed in the record. | `189391c66`, `3dbe7dfc9` |

**What only a live run can show.** The pins stand on stand-ins for the screen. Three things about the real app are read here for the first time, all in Window A: that a sheet answers to System Events as `sheet 1` of its window, that a field which hides its text answers "AXSecureTextField" while it holds the keyboard, and that a wheel turn moves the Data Safety pane. If one is not so, the step stops with nothing typed: at A4 for the sign-in, at A6 for the set-up sheet (the join's sheet is the same view), at A8 for the pane.

### Round 3 — Opus, cold, a fresh reviewer, on tip `faf3bf3d2`

0 blocker · 1 major · 3 minor · 1 nit. All five agreed by the orchestrator. The pins, with the stand-ins mended first: "PINS: 15 red" on the edition the review read, "PINS: 0 red" on the one that answers it.

| # | Severity | Finding | Ruling | What changed | Commit |
|---|---|---|---|---|---|
| 1 | MAJOR | The sign-in stopped every time, at A4 and B3. A control with no subrole answers `missing value`; as text that is two words and no error, so the reading of the Email field had seven words where six were counted. The pins hid it, because their stand-in answered "none". | Numbers first, then role and subrole, read by position; an honest stand-in; a sweep for the same coercion elsewhere. | `oc_keyboard` puts the four numbers first and turns a missing subrole into "none" by name; `oc_secret` reads by position. The stand-in no longer guesses: AppleScript itself runs the driver's own reading over a record whose subrole is missing. "PIN secret: the sign-in, both fields found: RED (exit 1, …) - STOP (PIN): the keyboard is not in the field clicked for 'email' (it is in: AXTextField missing value 300 240 100 20) - nothing was typed". The sweep: every other AppleScript answer that is counted by words is a position or a size, which a window always has, and a row's texts are matched by their words, not counted. | `181e79983` |
| 2 | MINOR | The procedure said it could start, and the run's record said it could not. Entry 9 was open in three places and ruled in a fourth. | Name the waits as they stand; the lines the runner changes and how it reads them; entry 9 level. | The reader section, LIVE STATUS and WINDOW A name VX-1405 as the wait and the server's token as no longer one. Entry 9 is ruled in all four places. | `0e1e5b19c` |
| 3 | MINOR | `oc_whats_new` and `oc_words` ended in `; return 0`, so a press the author guard refused still counted as done and the chain went on. | Fix both; sweep the rest. | Both fixed. The sweep found the same thing wherever Settings is closed before a step: `oc_count`, `oc_export`, `oc_sign_out` and `oc_join` went on after a refused close, and the export ended well after a refused last press. All of them end there now. "PIN guard: What's New is on screen and its press is refused: RED (exit 0, …)"; "PIN guard: the export, closing Settings is refused: RED (exit 0, …) - … G1 written". | `181e79983` |
| 4 | MINOR | The deploy checklist went from the grant sweep to the publish with no word of the first-run walk or Window B. | One line before the publish in step 4. | Added. | `7035f1943` |
| 5 | NIT | B10 missed the folder an earlier Window A leaves. | List `Variorum-dev-oldclient-A-*`. | Listed, and A17 names the folder that way. | `0e1e5b19c` |

**Two other stand-ins were too kind, found while mending these.** After "Written:" the app shows "Close", and the pins' screen never did, so the export's swallowed STOP was green in every earlier run. And two pins that say a secret was not typed also passed when nothing had been typed at all; they now ask for the field before it as well.

### Round 4 — Opus, cold, a fresh reviewer, on tip `6609459de`

0 blocker · 0 major · 6 minor · 3 nit. All nine agreed by the orchestrator. The pins: "PINS: 21 red" on the edition the review read, "PINS: 0 red" on the one that answers it.

| # | Severity | Finding | Ruling | What changed | Commit |
|---|---|---|---|---|---|
| 1 | MINOR | A row that was read and shows 1.7 in the wrong state printed STOP. | "Signed out" and "Sync isn't on for this library yet" are a FAIL at A14 and B3, and not at A4. | `oc_row_is` takes the rows that are a FAIL at that step (`OC_LOST`); A14 and B3 pass them. In the FAIL list. "PIN lost: A14, 1.7 comes up signed out: RED … STOP (PIN): the row was not read as 'Sync error' (it reads: 'Signed out\|')". | `adf35a161` |
| 2 | MINOR | A failed close of Settings was swallowed, and the next count read the old pane. | STOP if the window still exists after the click. | `oc_close_settings` asks whether the window exists, and stops unless the answer is no. "PIN settings: the count, over a pane that would not close: RED (exit 0, …) - … Data Safety: 9 changes are still waiting to go up." | `adf35a161` |
| 3 | MINOR | A14 read the refusal's sentence by the accessibility walk, which may not reach that row. | The row's own reader, both numbers, the words from the code. | `OC_PAUSED`, word for word `Sources/VariorumCore/Sync/SyncSchema.swift:644-647` at main `18ed1f540` (pinned against that file). "PIN sentence: it stands in the row, and the accessibility walk does not reach it: RED … STOP (PIN): no text on screen matches 'schema versions'"; another app or server number passed before and is a FAIL now. | `adf35a161` |
| 4 | MINOR | After a stop nothing recorded what was on the window. | `wk_capture stop` as the first act of the stop rule. | `oc_where` begins with it, and tells the rest when it is withheld. "PIN picture: the stop's first act takes one: RED (exit 0, wanted 0 and 'captured 'stop'')". | `adf35a161` |
| 5 | MINOR | The product was compared with main's checkout, and the release is built from its own. | Name the release's commit; compare with both; a difference between the two is a STOP. | `OC_RELEASE`, empty until the orchestrator sets it; `oc_tree`. "PIN release: main's code moved on after the release's commit: RED (exit 0, …) - … main's code is the product's (HEAD)". | `adf35a161` |
| 6 | MINOR | The run's record called her look open and left out born tickets. | The status line and the tickets line, nothing else. | Done: VX-1404, VX-1405, VX-1406. | `07bb593bc` |
| 7 | NIT | "Nothing drops a queued row except the server's 'purged' answer" was too broad. | It holds here because no other device writes while the edits wait. | Trace 5 says so and names the other two ways. | `40e81bb71` |
| 8 | NIT | The account lived in each shell and defaulted to `del`. | In the run folder; a shell that differs stops. | `OC_ACCOUNT` in `products.env`. "PIN account: a shell that names another one: RED (exit 0, wanted 1 and 'STOP')". | `adf35a161` |
| 9 | NIT | "Its preflight refuses" followed the site's runbook in the checklist. | Name `release.sh`. | Named. | `07bb593bc` |

**THE LADDER IS CLOSED AT ROUND 4 (no blocker, no major).**

**The orchestrator's check of round 4's fixes, which no later round reads:** each of the nine read line by line against its finding in the diff `6609459de..e32e95a45`, and each stands as ruled: the two lost rows are a FAIL only where A14 and B3 pass them; Settings must be gone before a count is read; A14 reads the refusal's sentence from the row with both numbers; a stop begins with a picture; the product is compared with the release's commit and with main; the account lives in the run folder.

## THE DRIVER

Four files, taken out of this document by the loop under "Setting up the run folder". They live here, not in `Tools/`, because they serve one check. `probes/oc-driver-pins.zsh.txt` takes them out the same way and pins what can be tried without the screen; run it again after any change to them.

```sh products.env
# The two apps this run opens, their numbers, and the commit the new one was built from. Every shell of the run reads them here.
# The three NEW lines are the build her look ran on. VX-1405 supersedes it: WINDOW A says how to change them before the run.
OC_OLD=$HOME/Library/Developer/Xcode/DerivedData/variorum-16-oldclient/Build/Products/Debug/Variorum.app
OC_OLD_IS='1.6 (14057)'
OC_NEW=$HOME/Library/Developer/Xcode/DerivedData/variorum-17-look-vx1259/Build/Products/Debug/Variorum.app
OC_NEW_IS='1.7 (17125)'
OC_TREE=4906e40d7
# The commit the release is built from. Only the orchestrator sets it; while it is empty, A0 stops.
OC_RELEASE=
# The test account, the same in every shell of the run: del, or castle as its stand-in.
OC_ACCOUNT=del
```

```zsh oc-driver.zsh
# oc-driver.zsh - SOURCED by the runner in every shell of the check (`source $OC_RUN/oc-driver.zsh`), never executed.
# It stands on Tools/WalkKit/castle-walk-lib.zsh (launches, presses, keys, captures, the quit) and adds what this check
# needs. Two words end a step, and they mean different things (the rules are in the document):
#   "STOP: ..."  the driver could not act or could not read. It says nothing about the app under test.
#   "FAIL ..."   the app, the library or the server is not as the step requires.
export OC_RUN=${OC_RUN:?set OC_RUN to the run folder first}
export OC_CLAIM=${OC_CLAIM:?set OC_CLAIM to the name in the claim line the stage holder gave}
OC_REPO=${OC_REPO:-$HOME/dev/variorum}
# Which two apps, their numbers, the product's tree, the release's commit and the account: the run folder's file, never this shell's own
# values. A shell that names another account is stopped. app.env says which app is next.
OC_OWN=${OC_ACCOUNT:-}; unset OC_ACCOUNT           # std belongs to the release's own first-run walk - never used here (oc_setup)
[[ -s $OC_RUN/products.env ]] && source $OC_RUN/products.env || { print -u2 "STOP: no products.env in the run folder (see Setting up the run folder)"; return 1 }
[[ -n $OC_ACCOUNT && ${OC_OWN:-$OC_ACCOUNT} == $OC_ACCOUNT ]] || { print -u2 "STOP: this shell's account is '$OC_OWN' and the run folder's is '$OC_ACCOUNT' (products.env)"; return 1 }
OC_USE=old; [[ -f $OC_RUN/app.env ]] && source $OC_RUN/app.env
[[ $OC_USE == new ]] && OC_APP=$OC_NEW || OC_APP=$OC_OLD
WK_REPO=$OC_REPO WK_EV=$OC_RUN WK_APP=$OC_APP
source $OC_REPO/Tools/WalkKit/castle-walk-lib.zsh
OC_SUPPORT="$HOME/Library/Containers/$WK_DEBUG_ID/Data/Library/Application Support"
OC_SLOT="$OC_SUPPORT/Variorum-dev"
OC_DOMAIN=$WK_DEBUG_ID                             # the dev app's preferences: one domain, shared by every library
OC_NOBODY="nobody-vxtest@example.invalid"          # carries the marker, names no account: the held launch's whole list
OC_MAIN="Variorum Dev" OC_SETTINGS="Variorum Dev Settings"      # the two windows, by name

oc_fail() { wk_log "FAIL $*"; print -u2 -r -- "FAIL ($WK_LEG): $*"; return 1 }
oc_number() {  # <app> <the number the run folder names for it> - the app carries exactly that version and build, or a STOP
  local has; has="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' $1/Contents/Info.plist 2>/dev/null) ($(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' $1/Contents/Info.plist 2>/dev/null))"
  [[ -n $2 && $has == $2 ]] || { wk_stop "the app at $1 is '$has', and the run folder names '$2'"; return 1 }
}
oc_use() {  # old | new - which app the next launch opens
  local is; case $1 in old) OC_APP=$OC_OLD is=$OC_OLD_IS ;; new) OC_APP=$OC_NEW is=$OC_NEW_IS ;; *) wk_stop "oc_use old|new"; return 1 ;; esac
  oc_number $OC_APP "$is" || return 1
  OC_USE=$1 WK_APP=$OC_APP; print -r -- "OC_USE=$1" > $OC_RUN/app.env; wk_log "the next launch opens $is"
}
oc_code() { git -C $OC_REPO -c core.quotepath=off diff --no-renames --name-only $1 $2 -- . ':(exclude)notes' ':(exclude).claude' }   # <commit> <commit> - the code paths that differ
oc_tree() {  # outside notes/ and .claude/: the release's commit is main's code, and the product is the code of both - or every path that
  # differs from the product is one the orchestrator wrote into tree-allow.txt
  local at p all; local -a bad
  [[ -n $OC_RELEASE ]] || { wk_stop "products.env names no release commit (OC_RELEASE, the orchestrator's line)"; return 1 }
  all=$(oc_code $OC_RELEASE HEAD) || { wk_stop "$OC_REPO's HEAD could not be compared with the release's commit '$OC_RELEASE'"; return 1 }
  [[ -z $all ]] || { wk_stop "the release's commit ($OC_RELEASE) is not main's code: ${(j:, :)${(f)all}} differ"; return 1 }
  for at in $OC_RELEASE HEAD; do
    all=$(oc_code $OC_TREE $at) || { wk_stop "$OC_REPO's $at could not be compared with the product's tree '$OC_TREE'"; return 1 }
    for p in ${(f)all}; do
      if [[ -f $OC_RUN/tree-allow.txt ]] && grep -qxF -- "$p" $OC_RUN/tree-allow.txt; then wk_log "$at differs from the product, allowed: $p"
      else wk_log "$at differs from the product: $p"; bad+=("$p"); fi
    done
  done
  (( ${#bad} == 0 )) || { wk_stop "${#${(u)bad}} path(s) of the release and of main differ from the product and are not in tree-allow.txt: ${(j:, :)${(u)bad}}"; return 1 }
  [[ -z $all ]] && wk_log "main's code is the product's ($OC_TREE), and so is the release's ($OC_RELEASE)" \
    || wk_log "main's code and the release's ($OC_RELEASE) differ from the product ($OC_TREE) only where it is allowed"
}
oc_setup() {  # the fail-closed words guard first (the library keeps a guard already built), then its own setup, then the text reader
  [[ $OC_ACCOUNT == (castle|del) ]] || { wk_stop "the account is castle or del, never std"; return 1 }
  mkdir -p $WK_BIN || return 1
  swiftc -O -o $WK_BIN/words-guard $OC_REPO/Tools/WalkKit/words-guard.swift || { wk_stop "cannot compile the words guard"; return 1 }
  swiftc -O -o $WK_BIN/ax-read $OC_RUN/ax-read.swift || { wk_stop "cannot compile ax-read"; return 1 }
  local app; for app in $OC_OLD $OC_NEW; do
    [[ -d $app && $(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' $app/Contents/Info.plist) == $WK_DEBUG_ID ]] || { wk_stop "no Debug build at $app"; return 1 }
  done
  oc_number $OC_OLD "$OC_OLD_IS" && oc_number $OC_NEW "$OC_NEW_IS" || return 1
  [[ $(stat -f %Lp $WK_ALLOW) == 600 && ! -L $WK_ALLOW ]] || { wk_stop "the allowlist is not a regular mode-600 file"; return 1 }
  wk_setup
}
oc_stage() {  # [<minutes>] - the claim is OC_CLAIM's and has at least that many minutes left. It never claims, renews or forces.
  local s left; s=$($OC_REPO/Tools/stage status 2>/dev/null | head -1)
  [[ $s == "STAGE HELD by '$OC_CLAIM' "* ]] || { wk_stop "the stage is not held by '$OC_CLAIM' (${s:-no answer})"; return 1 }
  [[ $s =~ '~([0-9]+) min left' ]] && left=$match[1] || { wk_stop "the claim's remaining minutes could not be read ($s)"; return 1 }
  (( left >= ${1:-1} )) || { wk_stop "the claim has $left minutes left and this step needs $1 - ask the stage holder for more"; return 1 }
  wk_log "$s"
}
oc_where() {  # where the run stands - presses nothing: the first thing after any stop, and its own first act is a picture of the app's
  # windows, which the words guard may withhold; the rest is told either way
  wk_capture stop
  wk_log "where: leg $WK_LEG; the app ${OC_APP:h:h:h:h:t}; instances: $(wk_instances | awk '{print $1}' | tr '\n' ' ')"
  wk_log "where: the slot holds $( [[ -d $OC_SLOT ]] && wk_keyfile_id $OC_SLOT/variorum-library-keys.json || print -r -- nothing ); set aside: $(print -rl -- $OC_SUPPORT/Variorum-dev-oldclient-*(N:t) | tr '\n' ' ')"
  [[ -n $WK_PID ]] && kill -0 $WK_PID 2>/dev/null && wk_log "where: the row reads: $(oc_row | tr '\n' '|')"
  wk_log "where: $($OC_REPO/Tools/stage status 2>/dev/null | head -1)"
}

# --- the slot: one whole-folder rename each way, with the md5 log before and the comparison after -----------------------
oc_md5() {  # <folder> <log> - every regular file's md5 and path, relative and sorted
  ( cd "$1" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 md5 -r ) > "$2"
}
oc_aside() {  # <name> - the slot folder WHOLE -> Variorum-dev-oldclient-<name>, its md5 log and inode kept
  # A name that begins stop- gets the time after it, so that a second stop at one step has a folder of its own.
  [[ $1 != stop-* ]] || set -- "$1-$(date -u +%Y%m%dT%H%M%SZ)"
  local dest="$OC_SUPPORT/Variorum-dev-oldclient-$1" ino
  wk_zero || return 1
  [[ -d $OC_SLOT && ! -L $OC_SLOT ]] || { wk_stop "there is no slot folder to set aside"; return 1 }
  [[ ! -e $dest ]] || { wk_stop "${dest:t} already exists - never merge into a folder"; return 1 }
  oc_md5 $OC_SLOT $OC_RUN/md5-$1.txt || { wk_stop "the md5 log failed"; return 1 }
  ino=$(stat -f %i $OC_SLOT); print -r -- $ino > $OC_RUN/inode-$1.txt
  mv -n $OC_SLOT $dest || { wk_stop "the rename failed - look before anything moves again"; return 1 }
  [[ ! -e $OC_SLOT && $(stat -f %i $dest) == $ino ]] || { wk_stop "the rename did not prove out - look before anything moves again"; return 1 }
  wk_log "set aside whole -> ${dest:t}: $(wc -l < $OC_RUN/md5-$1.txt | tr -d ' ') files, inode $ino"
}
oc_return() {  # <name> - the folder set aside as <name> back into the slot, every file's md5 the same as before
  local src="$OC_SUPPORT/Variorum-dev-oldclient-$1"
  wk_zero || return 1
  [[ -d $src && -s $OC_RUN/md5-$1.txt && -s $OC_RUN/inode-$1.txt ]] || { wk_stop "nothing was set aside as '$1' by this run"; return 1 }
  [[ ! -e $OC_SLOT ]] || { wk_stop "the slot is not empty - set its occupant aside first"; return 1 }
  mv -n $src $OC_SLOT || { wk_stop "the rename back failed"; return 1 }
  [[ ! -e $src && $(stat -f %i $OC_SLOT) == $(<$OC_RUN/inode-$1.txt) ]] || { wk_stop "the rename back did not prove out"; return 1 }
  oc_md5 $OC_SLOT $OC_RUN/md5-$1-back.txt
  cmp -s $OC_RUN/md5-$1.txt $OC_RUN/md5-$1-back.txt || { oc_fail "a file differs from the log taken before (diff $OC_RUN/md5-$1.txt $OC_RUN/md5-$1-back.txt) - launch nothing"; return 1 }
  wk_log "returned whole <- ${src:t}: $(wc -l < $OC_RUN/md5-$1-back.txt | tr -d ' ') files, every md5 the same"
}

oc_copies_aside() {  # <step> - before a window starts again: the copies so far -> copies-<step>-<time>, so that X0 to X4 are free
  local dest="$OC_RUN/copies-$1-$(date -u +%Y%m%dT%H%M%SZ)"
  [[ -d $OC_RUN/copies ]] || { wk_log "no copies to set aside"; return 0 }
  [[ ! -e $dest ]] || { wk_stop "${dest:t} already exists - never merge into a folder"; return 1 }
  mv -n $OC_RUN/copies $dest && [[ ! -e $OC_RUN/copies && -d $dest ]] || { wk_stop "the copies could not be set aside"; return 1 }
  wk_log "the copies set aside -> ${dest:t}"
}

# --- the preferences: not in the folder, and shared by every library -----------------------------------------------------
# The main window's saved frame, the check of a window against the displays, and the displays: VX-622's guard, the four
# parts letter for letter as Tools/WalkKit/first-run-walk.sh has them (pinned).
FRAME_KEY='NSWindow Frame variorum-main-AppWindow-[0-9]+'
frame_keys() {  # <a plist on stdin> → the main window's frame-autosave keys, one per line (whole-key matches only)
  python3 -I -c 'import plistlib, re, sys
d = plistlib.loads(sys.stdin.buffer.read())
[print(k) for k in sorted(d) if re.fullmatch(sys.argv[1], k)]' "$FRAME_KEY"
}
rect_inside() {
  local -a r d; local line
  r=(${=1})
  (( ${#r} == 4 )) || { print -r -- "no window frame to check ('$1')"; return 1 }
  (( r[3] >= 640 && r[4] >= 400 )) || { print -r -- "the main window is ${r[3]}×${r[4]} — too small to hold the footer row"; return 1 }
  for line in ${(f)2}; do
    d=(${=line}); (( ${#d} == 4 )) || continue
    (( r[1] >= d[1] - 2 && r[2] >= d[2] - 2 && r[1] + r[3] <= d[1] + d[3] + 2 && r[2] + r[4] <= d[2] + d[4] + 2 )) && return 0
  done
  print -r -- "the main window (${r[*]}) lies outside every display's visible frame (${(j: · :)${(f)2}}) — its footer row may be off-screen"
  return 1
}
displays() {  # each display's VISIBLE frame, Quartz global points ("x y w h" per line) — NSScreen read by JXA, no events
  osascript -l JavaScript -e 'ObjC.import("AppKit"); var s = $.NSScreen.screens, H = s.objectAtIndex(0).frame.size.height, out = []; for (var i = 0; i < s.count; i++) { var v = s.objectAtIndex(i).visibleFrame; out.push([v.origin.x, H - (v.origin.y + v.size.height), v.size.width, v.size.height].map(Math.round).join(" ")); } out.join("\n")' 2>/dev/null
}
oc_frames_drop() {  # the main window's saved frame out of the preferences - only ever between oc_prefs_keep and oc_prefs_back
  local k
  for k in ${(f)"$(defaults export $OC_DOMAIN - 2>/dev/null | frame_keys)"}; do defaults delete $OC_DOMAIN "$k" 2>/dev/null || { wk_stop "the saved window frame '$k' could not be deleted"; return 1 }; done
  [[ -z $(defaults export $OC_DOMAIN - 2>/dev/null | frame_keys) ]] || { wk_stop "a saved window frame is still in the preferences"; return 1 }
}
oc_prefs_keep() {  # <A|B> - the whole domain as it was before this window's first launch; not taken again until it was put back
  wk_zero || return 1
  [[ ! -e $OC_RUN/prefs-before-$1.plist ]] || { wk_log "the preferences of window $1 were kept already"; return 0 }
  defaults export $OC_DOMAIN $OC_RUN/prefs-before-$1.plist && [[ -s $OC_RUN/prefs-before-$1.plist ]] || { wk_stop "the preferences could not be exported"; return 1 }
  wk_log "the preferences kept (window $1)"
}
oc_news_back() {  # <the kept preferences> - the last version whose What's New was seen: a sheet either build answers moves it, for every library
  local key=variorum.whatsNew.lastVersion was now
  was=$(plutil -extract "${key//./\\.}" raw -o - $1 2>/dev/null) || return 0      # none was kept: there is nothing to give back
  now=$(defaults read $OC_DOMAIN $key 2>/dev/null); [[ $now != $was ]] || return 0
  defaults write $OC_DOMAIN $key -string "$was" && wk_log "What's New's last version is given back: '$now' -> '$was'"
}
oc_prefs_back() {  # <A|B> - the dev store's Open list, its main window's frame and What's New's last version put back, then the names of every other key that differs
  # A library that does not hold the notes in the Open list empties it, every launch here deletes the frame, and a What's New sheet moves
  # the version; none of them is kept per library (notes/plans/vx-1110/step0-walk.md, step 6). Nothing else is written. The kept
  # file is then renamed: a window run again keeps the preferences as they are by then, never these.
  wk_zero || return 1
  local before=$OC_RUN/prefs-before-$1.plist after=$OC_RUN/prefs-after-$1.plist spent=$OC_RUN/prefs-spent-$1-$(date -u +%Y%m%dT%H%M%SZ).plist
  [[ -s $before ]] || { wk_stop "window $1's preferences are not kept: they never were, or they were put back already"; return 1 }
  python3 -I -c 'import plistlib, re, sys
d = plistlib.load(open(sys.argv[1], "rb"))
back = {k: d.get(k, []) for k in ("openNotes.remembered.ids", "openNotes.remembered.recency")}
back.update({k: v for k, v in d.items() if re.fullmatch(sys.argv[3], k)})
plistlib.dump(back, open(sys.argv[2], "wb"))' $before $OC_RUN/put-back-$1.plist "$FRAME_KEY" && oc_frames_drop \
    && defaults import $OC_DOMAIN $OC_RUN/put-back-$1.plist && oc_news_back $before && defaults export $OC_DOMAIN $after \
    || { wk_stop "the Open list, the window's frame or What's New's last version could not be put back"; return 1 }
  python3 -I -c 'import plistlib, re, sys
a, b = (plistlib.load(open(p, "rb")) for p in sys.argv[1:3])
lists = ("openNotes.remembered.ids", "openNotes.remembered.recency")
frames = [{k: v for k, v in d.items() if re.fullmatch(sys.argv[3], k)} for d in (a, b)]
same = all(a.get(k, []) == b.get(k, []) for k in lists), frames[0] == frames[1]
print("the Open list holds %d note(s), %s" % (len(b.get(lists[0], [])), "as before" if same[0] else "NOT as before"))
print("the main window frame is %s" % ("as before" if same[1] else "NOT as before"))
print("other keys that differ: " + (", ".join(sorted(k for k in a.keys() | b.keys() if k not in lists and not re.fullmatch(sys.argv[3], k) and a.get(k) != b.get(k))) or "none"))
sys.exit(0 if all(same) else 1)' $before $after "$FRAME_KEY" | tee -a $WK_EV/walk.log; (( ${pipestatus[1]} == 0 )) || { oc_fail "the dev store's Open list or window frame is not as it was"; return 1 }
  mv -n $before $spent && [[ ! -e $before && -s $spent ]] || { wk_stop "the kept preferences could not be marked as put back - before this window runs again, rename $before"; return 1 }
}

# --- launches -----------------------------------------------------------------------------------------------------------
oc_frame_reset() {  # before every launch: the saved frame of the main window goes, so that it comes up at its default size
  wk_zero || return 1
  local -a kept; kept=($OC_RUN/prefs-before-*.plist(N)); (( ${#kept} )) || { wk_stop "the preferences were never kept (oc_prefs_keep) - a launch now would lose the dev store's own window frame"; return 1 }
  oc_frames_drop
}
oc_frame_check() {  # after every launch and before any click: the main window lies whole inside a display's visible frame, or a STOP
  local i why; local -a w
  for i in {1..60}; do w=($($WK_BIN/vis-win $WK_PID 2>/dev/null)); (( ${#w} == 5 )) && break; sleep 1; done
  sleep 3; w=($($WK_BIN/vis-win $WK_PID 2>/dev/null))
  why=$(rect_inside "${w[2,5]}" "$(displays)") || { wk_stop "the window-frame guard: $why"; return 1 }
  wk_log "the main window (${w[2,5]}) lies whole inside a display's visible frame"
}
oc_launch_road() { oc_frame_reset && wk_launch_road && oc_frame_check }      # the walk kit's road launch, with the guard on both sides
oc_launch_held() {  # the road's switch with a list that names nobody: signed in, no sync chain, and the app says so
  oc_frame_reset || return 1
  $OC_REPO/Tools/WalkKit/guard.sh --author >/dev/null || { wk_stop "the author check failed before the launch"; return 1 }
  WK_APPLOG=$WK_EV/app-$WK_LEG-$(date -u +%H%M%S).log
  open -n --env VARIORUM_PROD_TEST_ROAD=1 --env VARIORUM_PRODTEST_EMAILS=$OC_NOBODY --env OS_ACTIVITY_DT_MODE=YES --stderr $WK_APPLOG $WK_APP
  wk_find_pid || { wk_stop "the app did not start"; return 1 }
  local envline i; envline=$(ps eww -p $WK_PID)
  [[ $envline == *"VARIORUM_PRODTEST_EMAILS=$OC_NOBODY"* && $envline != *"VARIORUM_WALK_PROJECT_URL="* ]] || { unset envline; wk_stop "the held launch's environment is wrong - quit it"; return 1 }
  unset envline
  for i in {1..60}; do grep -q "is not a listed test account" $WK_APPLOG 2>/dev/null && break; sleep 1; done
  grep -q "PROD TEST ROAD (VX-510): the signed-in account is not a listed test account" $WK_APPLOG \
    || { wk_stop "the app never said it composed no sync chain - quit it before any edit"; return 1 }
  wk_save; wk_log "held launch pid $WK_PID - signed in, no sync chain composed"; oc_frame_check
}
oc_launch_notice() {  # the road's launch of a library PUT BACK into the slot. "This is a different library than the one this Mac
  # last had open" shows only if another library was opened since; the app's ARMED line comes only once the library is open,
  # which waits for the notice's OK. So one loop waits for either: the notice is answered if it comes, and ARMED ends it.
  oc_frame_reset || return 1
  $OC_REPO/Tools/WalkKit/guard.sh --author >/dev/null || { wk_stop "the author check failed before the launch"; return 1 }
  local list e i seen; list=$(set -a; source $WK_ALLOW 2>/dev/null; set +a; print -r -- "${VARIORUM_PRODTEST_EMAILS:-}")
  [[ -n ${list// /} ]] || { wk_stop "the allowlist names no account"; return 1 }
  for e in ${=list}; do [[ $e == *vxtest* ]] || { unset list; wk_stop "an allowlist entry is unmarked"; return 1 }; done
  WK_APPLOG=$WK_EV/app-$WK_LEG-$(date -u +%H%M%S).log
  open -n --env VARIORUM_PROD_TEST_ROAD=1 --env VARIORUM_PRODTEST_EMAILS="$list" --env OS_ACTIVITY_DT_MODE=YES --stderr $WK_APPLOG $WK_APP
  unset list
  wk_find_pid || { wk_stop "the app did not start"; return 1 }; wk_save
  for i in {1..120}; do
    if grep -q "PROD TEST ROAD (VX-510): ARMED" $WK_APPLOG 2>/dev/null; then
      wk_log "road launch pid $WK_PID - PROD TEST ROAD ARMED; the different-library notice ${seen:-did not show}"; oc_frame_check; return
    fi
    if [[ -z $seen ]] && $WK_BIN/vis-ax $WK_PID "This is a different library than the one this Mac last had open" >/dev/null 2>&1; then
      wk_press OK AXButton || return 1; seen="showed and was answered"
    fi
    sleep 1
  done
  wk_stop "neither the notice nor the road's ARMED line came (the notice ${seen:-did not show}) - look at the window: a lobby or a failure face is a FAIL"
}

# --- typing a secret: only into the field that was clicked, seen inside its window, and hiding what it holds ---------------
oc_box() {  # <window> - "sheet <x> <y> <w> <h>" of the sheet that stands on it, else "window <x> <y> <w> <h>", in points
  osascript -e 'tell application "System Events"' -e "tell (first application process whose unix id is $WK_PID)" -e 'set theBox to "window"' \
    -e "set thePlace to position of window \"$1\"" -e "set theSize to size of window \"$1\"" -e "if exists sheet 1 of window \"$1\" then" -e 'set theBox to "sheet"' \
    -e "set thePlace to position of sheet 1 of window \"$1\"" -e "set theSize to size of sheet 1 of window \"$1\"" -e 'end if' \
    -e 'return theBox & " " & ((item 1 of thePlace) as integer) & " " & ((item 2 of thePlace) as integer) & " " & ((item 1 of theSize) as integer) & " " & ((item 2 of theSize) as integer)' \
    -e 'end tell' -e 'end tell' 2>/dev/null
}
oc_keyboard() {  # "<x> <y> <w> <h> <role> <subrole>" of the element that holds the app's keyboard - where it is and what, never what it holds
  # A control with no subrole answers `missing value` and no error, and as text that would be two words: it is turned into "none" by name.
  osascript -e 'tell application "System Events"' -e "tell (first application process whose unix id is $WK_PID)" -e 'set theField to value of attribute "AXFocusedUIElement"' \
    -e 'set thePlace to position of theField' -e 'set theSize to size of theField' -e 'set theSubrole to missing value' -e 'try' -e 'set theSubrole to subrole of theField' -e 'end try' \
    -e 'if theSubrole is missing value then set theSubrole to "none"' \
    -e 'return ((item 1 of thePlace) as integer) & " " & ((item 2 of thePlace) as integer) & " " & ((item 1 of theSize) as integer) & " " & ((item 2 of theSize) as integer) & " " & (role of theField) & " " & theSubrole as text' \
    -e 'end tell' -e 'end tell' 2>/dev/null
}
OC_AT=()                                           # the centre of the field last clicked for a secret; oc_secret types nowhere else
# The export's passphrase field stands in a grouped form, which gives the field no name of its own: "Passphrase" is a static text beside
# it, and the field names that text as its title element. vis-ax reads a control's own names only, so this one field is ax-read's to find.
oc_unnamed() { [[ $1 == Passphrase && $2 == $OC_SETTINGS ]] }      # <label> <window>
oc_in_view() {  # <label> <window> - the field's centre inside the sheet or the window that holds it; the Settings pane is scrolled until it is
  local i n x y top=60 foot=20; local -a f b
  for i in {1..14}; do
    if oc_unnamed "$1" "$2"; then
      f=($($WK_BIN/ax-read $WK_PID field "$2" "$1" 2>/dev/null)); (( ${#f} >= 4 )) || { wk_stop "'$2' does not hold exactly one hidden field titled '$1' - nothing was typed"; return 1 }
    else
      f=($($WK_BIN/vis-ax $WK_PID "$1" AXTextField 2>/dev/null)); (( ${#f} >= 4 )) || { wk_stop "no field labelled '$1' on screen - nothing was typed"; return 1 }
    fi
    b=($(oc_box "$2")); (( ${#b} == 5 )) || { wk_stop "the window '$2' could not be measured - nothing was typed"; return 1 }
    [[ $b[1] == sheet ]] && top=0 foot=0           # a window's own edges: its title bar above, a field cut off below
    x=$(( f[1] + f[3] / 2 )) y=$(( f[2] + f[4] / 2 ))
    (( x > b[2] && x < b[2] + b[4] && y > b[3] + top && y < b[3] + b[5] - foot )) && { OC_AT=($x $y); return 0 }
    [[ $b[1] == window && $2 == $OC_SETTINGS ]] || break
    n=$(( (y - b[3] - b[5] / 2) / 100 )); (( n > 6 )) && n=6; (( n < -6 )) && n=-6; (( n == 0 )) && n=$(( y > b[3] + b[5] / 2 ? 1 : -1 ))
    oc_scroll $n || return 1                       # a line is ten wheel events; each turn measures again, so its size need not be known
  done
  wk_stop "the field '$1' (its centre at $x,$y) is not inside the $b[1] at ${b[2,5]} - it was not clicked and nothing was typed"
}
oc_secret() {  # email | password | passphrase | words - typed by the helper, never printed, and only once the keyboard is known to be in the field clicked
  local -a k; (( ${#OC_AT} == 2 )) || { wk_stop "no field was clicked for '$1' (oc_into) - nothing was typed"; return 1 }
  wk_author || return 1; wk_activate
  k=($(oc_keyboard))
  [[ "${k[1,4]}" =~ '^-?[0-9]+ -?[0-9]+ [0-9]+ [0-9]+$' ]] && [[ $k[6] == AXSecureTextField || ( $1 == email && $k[5] == AXTextField ) ]] \
    && (( OC_AT[1] >= k[1] && OC_AT[1] <= k[1] + k[3] && OC_AT[2] >= k[2] && OC_AT[2] <= k[2] + k[4] )) \
    || { wk_stop "the keyboard is not in the field clicked for '$1' (it is in: ${k:-nothing that could be read}) - nothing was typed"; return 1 }
  OC_AT=()
  $WK_PRODHELP $OC_ACCOUNT "$1" >/dev/null || { wk_stop "the typing helper refused '$1'"; return 1 }
  wk_log "typed $OC_ACCOUNT's $1 (never printed)"; sleep $WK_GAP
}
oc_focus() {  # <label> <window> - the click: the walk kit's own, but for the field it cannot find, clicked where oc_in_view proved it, behind the same guards
  oc_unnamed "$1" "$2" || { wk_focus "$1"; return }
  wk_author || return 1; wk_activate
  $WK_BIN/vis-foreign $WK_PID $OC_AT >/dev/null || { wk_stop "a foreign window covers the field '$1' - the author's to answer; nothing was typed"; return 1 }
  cliclick c:$OC_AT[1],$OC_AT[2]; sleep $WK_GAP; wk_log "focused '$1' (found by its title element)"
}
oc_into() {  # <label> <secret> <window> - the one way a secret is typed
  OC_AT=(); oc_in_view "$1" "$3" && oc_focus "$1" "$3" && oc_secret "$2"
}

# --- reading the screen ---------------------------------------------------------------------------------------------------
oc_row() {  # the sync row's own texts, from the main window's sidebar (System Events: the one road that reaches it, VX-621)
  osascript -e 'set AppleScript'"'"'s text item delimiters to linefeed' \
    -e "tell application \"System Events\" to tell (first application process whose unix id is $WK_PID) to set v to value of every static text of group 1 of window \"Variorum Dev\"" \
    -e 'v as text' 2>/dev/null | grep -iE '^(sync|signed|waiting to sync|another change|not synced|· )' | tee -a $WK_EV/rows.log
}
# At A14 and B3 these two rows are the app's doing: 1.7 lost the session, or the library no longer names its account.
OC_LOST='Signed out|Sync isn.t on for this library yet'
# The refusal's own sentence, word for word SyncSchema.swift:644-647, with 1.7's marker and the server's before the deploy.
OC_PAUSED="Sync paused: the app and the server are on different schema versions (app 16, server 15)."
oc_row_is() {  # <the row's first words> <seconds> [<rows that are a FAIL at this step>] - an error face where another was due is a FAIL; a row not read is a STOP
  local i row; for i in $(seq 1 ${2:-30}); do row=$(oc_row); print -r -- "$row" | grep -qF -- "$1" && { wk_log "the row reads '$1…'"; return 0 }; sleep 1; done
  if print -r -- "$row" | grep -qE "^(Sync error|Sync paused|Sync locked|Sync incomplete${3:+|$3})"; then oc_fail "the row reads '$(print -r -- "$row" | tr '\n' '|')' where '$1' was due"; return 1; fi
  wk_stop "the row was not read as '$1' (it reads: '$(print -r -- "$row" | tr '\n' '|')')"
}
oc_says() { $WK_BIN/ax-read $WK_PID texts "$1" | tee -a $WK_EV/walk.log | grep . || { wk_stop "no text on screen matches '$1'"; return 1 } }
OC_APP_ERROR='^(Sync hasn.t run yet: |Variorum couldn.t |Couldn.t verify the passphrase)|StorePlaintextExport|SQLite error'
OC_APP_REFUSES='(doesn.t|don.t) (open|unlock) this|Not into Variorum|Enter your passphrase and your twelve words'
oc_app_well() {  # <what was asked> - the app's own error line on screen is a FAIL; its answer that what was typed does not fit is a STOP
  local all said; all=$($WK_BIN/ax-read $WK_PID texts "$OC_APP_ERROR|$OC_APP_REFUSES"); [[ -n $all ]] || return 0
  said=$(print -r -- "$all" | grep -iE -- "$OC_APP_ERROR" | head -1); [[ -z $said ]] || { oc_fail "$1: the app says '$said'"; return 1 }
  wk_stop "$1: the app says '${all%%$'\n'*}'"
}
oc_round() {  # <the sheet's line> - the first round as the sheet tells it: that line, the app's own error (a FAIL), or neither (a STOP).
  # The join's notice that the words are the account's now is answered on the way; the set-up has none.
  local i noticed; for i in {1..180}; do
    $WK_BIN/vis-ax $WK_PID "$1" >/dev/null 2>&1 && { wk_log "the sheet: $1"; return 0 }
    oc_app_well "the sheet" || return 1
    [[ -z $noticed ]] && VIS_AX_PREFIX=1 $WK_BIN/vis-ax $WK_PID "Your twelve words are" AXStaticText >/dev/null 2>&1 && { wk_press OK AXButton || return 1; noticed=1 }
    sleep 1
  done
  wk_stop "the sheet never said '$1'"
}
oc_settings() {  # <pane> - Settings through the app menu, then the pane by name
  wk_author || return 1; wk_activate
  osascript -e "tell application \"System Events\" to tell (first application process whose unix id is $WK_PID) to click menu item \"Settings…\" of menu 1 of menu bar item 2 of menu bar 1" >/dev/null || { wk_stop "Settings did not open"; return 1 }
  sleep $WK_GAP; wk_press "$1" AXButton
}
oc_close_settings() {  # proved by the window being gone: a pane that stayed open would show its old numbers
  # A click made right after a confirm or a sheet was answered can leave the window standing, so it is made again, each time behind the
  # author check: four tries, about ten seconds.
  local i still; for i in {1..4}; do
    wk_author || return 1
    osascript -e 'tell application "System Events"' -e "tell (first application process whose unix id is $WK_PID)" \
      -e 'if exists window "Variorum Dev Settings" then click (first button whose subrole is "AXCloseButton") of window "Variorum Dev Settings"' \
      -e 'end tell' -e 'end tell' >/dev/null 2>&1; sleep $WK_GAP
    still=$(osascript -e "tell application \"System Events\" to tell (first application process whose unix id is $WK_PID) to exists window \"$OC_SETTINGS\"" 2>/dev/null)
    [[ $still == false ]] && return 0
  done
  wk_stop "Settings did not close (is its window still there? ${still:-no answer})"
}
oc_scroll() {  # <lines, positive is down> - over the Settings window
  local b; b=($(osascript -e "tell application \"System Events\" to tell (first application process whose unix id is $WK_PID) to tell window \"Variorum Dev Settings\" to get (item 1 of (get position) as text) & \" \" & (item 2 of (get position) as text) & \" \" & (item 1 of (get size) as text) & \" \" & (item 2 of (get size) as text)" 2>/dev/null))
  (( ${#b} == 4 )) || { wk_stop "no Settings window to scroll"; return 1 }
  wk_author || return 1; wk_activate
  $WK_BIN/walk-scroll $(( b[1] + b[3] * 2 / 3 )) $(( b[2] + b[4] / 2 )) $1 >/dev/null; sleep $WK_GAP
}
OC_COUNT='(changes? (is|are) still waiting to go up|would go up when it does|has reached your account|through change #|isn.t syncing right now|keeps your library to itself|hasn.t received anything|No sync round has finished|Last completed round|Sync is off in this build)'
oc_count() {  # Settings > Data Safety > "Your account": how many changes wait, and the last change received
  oc_close_settings && oc_settings "Data Safety" || return 1
  local i; for i in {1..14}; do $WK_BIN/ax-read $WK_PID texts "$OC_COUNT" > $WK_EV/count.tmp && break; oc_scroll 6 || return 1; done
  [[ -s $WK_EV/count.tmp ]] || { wk_stop "Data Safety never showed its 'Your account' lines"; return 1 }
  while read -r i; do wk_log "Data Safety: $i"; done < $WK_EV/count.tmp; oc_close_settings
}

# --- typing test words (never a secret) -----------------------------------------------------------------------------------
# An element on screen need not hold the keyboard, and keys go to what does. So each road looks its element up, and types only once
# oc_ready has read that the keyboard is there.
# The save panel's path (oc_export) goes without: the panel is another process's, and oc_keyboard reads this app's.
OC_POINT=()                                        # the centre of the element the road looked up last
oc_field() {  # <the first words of its label> - looks a text field up
  local -a f; OC_POINT=(); f=($(VIS_AX_PREFIX=1 $WK_BIN/vis-ax $WK_PID "$1" AXTextField 2>/dev/null)); (( ${#f} >= 4 )) || { wk_stop "no text field labelled '$1…' on screen - nothing was typed"; return 1 }
  OC_POINT=($(( f[1] + f[3] / 2 )) $(( f[2] + f[4] / 2 )))
}
oc_ready() {  # <where> <role> - the keyboard is in an element of that role, and OC_POINT lies inside it, or a STOP
  # The frame is not compared with the one looked up: a field can grow once it has the keyboard, as the tag field did where there was a tag to match.
  local -a k; k=($(oc_keyboard))
  [[ ${#OC_POINT} == 2 && "${k[1,4]}" =~ '^-?[0-9]+ -?[0-9]+ [0-9]+ [0-9]+$' && $k[5] == $2 ]] \
    && (( OC_POINT[1] >= k[1] && OC_POINT[1] <= k[1] + k[3] && OC_POINT[2] >= k[2] && OC_POINT[2] <= k[2] + k[4] )) \
    || { wk_stop "the keyboard is not in $1 (it is in: ${k:-nothing that could be read}) - nothing was typed"; return 1 }
}
oc_type() { local t=${1//\\/\\\\}; t=${t//\"/\\\"}; wk_keys "keystroke \"$t\"" }
oc_editor() { local c; c=($($WK_BIN/ax-read $WK_PID editor)) && (( ${#c} == 2 )) || { wk_stop "no text area on screen"; return 1 }
  $OC_REPO/Tools/WalkKit/click.sh $WK_PID $c[1] $c[2] >/dev/null || { wk_stop "the guarded click refused"; return 1 }; OC_POINT=($c); sleep $WK_GAP }
oc_quick() { oc_editor && oc_ready "the quick entry" AXTextArea && oc_type "$1" && wk_keys 'key code 36 using command down' && wk_log "filed from the quick entry: $1" }   # Command-Return files
oc_open() { wk_keys 'keystroke "k" using command down' && wk_waitfor_prefix "Find anything" 10 && oc_field "Find anything" && oc_ready "the palette" AXTextField && oc_type "$1" && sleep 2 && wk_enter && wk_log "opened '$1' from the palette" }

# --- the unencrypted copy: the one reader that shows rows and words from outside ----------------------------------------
oc_export() {  # <X0..X4, or any new name> - Settings > Data Safety > "Export an unencrypted copy of your library." into its own folder
  # A copy counts as taken when the app said "Written:", which the mark beside it records. A failed attempt leaves no mark, so
  # the same name can be asked for again; a file such an attempt left is kept under another name, never written over.
  local dir=$OC_RUN/copies/$1 file i label; file=$dir/Variorum-unencrypted.sqlite
  [[ ! -e $dir/written ]] || { wk_stop "$1 was taken already"; return 1 }
  mkdir -p $dir && chmod 700 $dir || return 1
  [[ ! -e $file ]] || mv -n $file $dir/unfinished-$(date -u +%H%M%S).sqlite || return 1
  oc_close_settings && oc_settings "Data Safety" || return 1
  for i in {1..14}; do $WK_BIN/vis-ax $WK_PID "Choose Where…" AXButton >/dev/null && break; oc_scroll 6 || return 1; done
  for label in Cancel Cancel Close; do $WK_BIN/vis-ax $WK_PID $label AXButton >/dev/null && { wk_press $label AXButton || return 1 }; done   # what a failed attempt left open
  wk_press "Choose Where…" AXButton && wk_waitfor "Enter your passphrase." 10 || { wk_stop "the export did not ask for the passphrase"; return 1 }
  oc_into Passphrase passphrase "$OC_SETTINGS" && wk_press "Choose Where…" AXButton || return 1
  sleep 2; oc_app_well "the export" || return 1
  wk_keys 'keystroke "g" using {command down, shift down}' && oc_type "$dir" && wk_enter && sleep 1 && wk_enter || return 1
  for i in {1..30}; do [[ -s $file ]] && $WK_BIN/ax-read $WK_PID texts '^Written: ' >/dev/null && break; oc_app_well "the export" || return 1; sleep 1; done
  $WK_BIN/ax-read $WK_PID texts '^Written: ' >/dev/null && [[ -s $file ]] || { wk_stop "the export never said 'Written: …'"; return 1 }
  chmod 600 $file; print -r -- "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > $dir/written
  wk_log "$1 written: $(stat -f %z $file) bytes, $(sqlite3 -readonly $file 'select count(*) from container') note(s)"
  wk_press "Close" AXButton && oc_close_settings   # a STOP here comes after the copy was taken: go on from the command after the export
}
oc_compare() {  # pending X0 X1 | upgrade X1 X2 | sent X0 X1 X3 | second X3 X4 | edits X1
  local mode=$1 c args=(); shift
  for c in "$@"; do
    [[ -s $OC_RUN/copies/$c/Variorum-unencrypted.sqlite && -e $OC_RUN/copies/$c/written ]] || { wk_stop "there is no copy '$c' (the app never said it was written)"; return 1 }
    args+=($OC_RUN/copies/$c/Variorum-unencrypted.sqlite)
  done
  python3 -I $OC_RUN/oc-compare.py $mode $args | tee -a $WK_EV/walk.log; return ${pipestatus[1]}
}

# --- production, one SELECT at a time through Tools/prod-read.sh -----------------------------------------------------------
oc_marker() { local m; m=$(wk_prodread "select sync_schema_version() as marker"); wk_log "the server's marker: $m"; [[ $m == *"\"marker\":$1}"* ]] || { wk_stop "the marker is not $1"; return 1 } }
oc_uid() {  # the account's id by its checked address (never printed), kept for this run
  local upper=${(U)OC_ACCOUNT} email row
  email=$(set -a; source $WK_ALLOW 2>/dev/null; set +a; eval "print -r -- \"\${VARIORUM_PRODTEST_${upper}_EMAIL:-}\"")
  [[ $email =~ '^[a-z0-9._+-]+@[a-z0-9.-]+\.[a-z]+$' && $email == *vxtest* ]] || { unset email; wk_stop "the account's address is not plain and marked"; return 1 }
  row=$(wk_prodread "select id from auth.users where email = '$email'"); unset email
  WK_UID=$(print -r -- $row | grep -oE '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}' | head -1)
  [[ -n $WK_UID ]] || { wk_stop "no production account for $OC_ACCOUNT"; return 1 }; wk_save; wk_log "account id read (${WK_UID[1,8]}…)"
}
oc_server() {  # <label> - what the server holds for the account: counts and the feed's last number, no words
  local t q="select (select last_seq from sync_tenant_seq where owner_id = '$WK_UID') as last_seq"
  for t in container block variant commit_point container_block tag post_tag setting device_cursor; do q+=", (select count(*) from $t where owner_id = '$WK_UID') as n_$t"; done
  q+=", (select count(*) from variant where owner_id = '$WK_UID' and label is not null) as labelled_takes, (select count(*) from container where owner_id = '$WK_UID' and deleted_at is not null) as deleted_notes"
  local a; a=$(wk_prodread "$q"); [[ $a == '[{'* ]] || { wk_stop "the server read did not answer rows"; return 1 }
  print -r -- $a > $OC_RUN/server-$1.json; wk_log "server ($1): $a"
}

# --- the steps, each with the faces' exact words -------------------------------------------------------------------------
oc_whats_new() { wk_waitfor Continue 6 || return 0; wk_press Continue AXButton }      # the sheet "What’s new in Variorum ‹version›", if it shows
oc_sign_in() {  # the row's "Sign in…" -> the Account sheet: Email, Password, "Sign In"; its "Sign out" is the proof; "Close"
  wk_press "Sign in…" AXButton && wk_waitfor Email 20 && oc_into Email email "$OC_MAIN" && oc_into Password password "$OC_MAIN" \
    && wk_press "Sign In" AXButton && { wk_waitfor "Sign out" 60 || { wk_stop "the sign-in did not land"; return 1 } } && wk_press Close AXButton
}
oc_sign_out() {  # Settings > Protection > "Sign out…" -> "Sign Out"
  oc_close_settings && oc_settings Protection && wk_press "Sign out…" AXButton && wk_waitfor "Sign Out" 15 && wk_press "Sign Out" AXButton \
    && oc_close_settings && oc_row_is "Signed out" 30
}
oc_words() {  # Settings > Protection > "Record your twelve words…" -> "Copy" -> stashed unread -> "I've written them down" -> "Close"
  oc_settings Protection && wk_press "Record your twelve words…" AXButton && wk_waitfor Copy 20 && wk_press Copy AXButton || return 1
  $HOME/.variorum/bin/stash-prod-test-words $OC_ACCOUNT >/dev/null || { wk_stop "the stash refused the words"; return 1 }
  wk_log "the words stashed (never printed)"; wk_press "I've written them down" AXButton || return 1
  wk_waitfor Close 5 || return 0; wk_press Close AXButton
}
oc_turn_on() {  # "Turn on sync…" -> "New passphrase", "Again", "Your twelve words" -> "Turn on sync" -> the sheet's line -> "Done"
  wk_press "Turn on sync…" AXButton && wk_waitfor "New passphrase" 20 && oc_into "New passphrase" passphrase "$OC_SETTINGS" \
    && oc_into Again passphrase "$OC_SETTINGS" && oc_into "Your twelve words" words "$OC_SETTINGS" && wk_press "Turn on sync" AXButton \
    && oc_round "Synced. Your library is on your account now." && wk_press Done AXButton && oc_close_settings
}
oc_join() {  # "Sync this library…" -> "Your account's passphrase" -> "Sync this library" -> the notice's "OK" if it shows -> the sheet's line -> "Done"
  oc_close_settings && oc_settings Protection && wk_press "Sync this library…" AXButton && wk_waitfor "Your account's passphrase" 20 \
    && oc_into "Your account's passphrase" passphrase "$OC_SETTINGS" && wk_press "Sync this library" AXButton \
    && oc_round "Synced. Your account's writing is in this library now." && wk_press Done AXButton && oc_close_settings
}
oc_paste() { print -rn -- "$1" | pbcopy && wk_keys 'keystroke "v" using command down' }
oc_edit_new()    { oc_quick 'This whole note was written while sync was held. {t:"OC three"}' }
oc_edit_change() { oc_open "OC one" && oc_editor && wk_keys 'key code 125 using command down' && oc_ready "the note's editor" AXTextArea && oc_paste ' This sentence was added while sync was held.' && wk_keys 'keystroke "s" using command down' }   # to the end, paste, commit
oc_tag_field() {  # Tag Note's chord opens the field and leaves the keyboard in the note's text, on 1.6 and on 1.7: one click gives it to the field
  oc_field "tag —" && wk_author || return 1; wk_activate
  $WK_BIN/vis-foreign $WK_PID $OC_POINT >/dev/null || { wk_stop "a foreign window covers the tag field - the author's to answer; nothing was typed"; return 1 }
  cliclick c:$OC_POINT[1],$OC_POINT[2]; sleep $WK_GAP; oc_ready "the tag field" AXTextField && wk_log "the tag field was clicked and holds the keyboard"
}
oc_edit_tag()    { oc_open "OC two" && wk_keys 'keystroke "i" using {command down, shift down}' && wk_waitfor_prefix "tag —" 10 && oc_tag_field && oc_type ocheld && wk_enter && wk_keys 'key code 53' }   # Tag Note, the click, the path, Return, Escape
oc_close_note()  { wk_keys 'keystroke "w" using {command down, shift down}' }
oc_same() {  # <label> <label> - two of oc_server's readings; a reading that is missing is a STOP, a difference is a FAIL
  [[ -s $OC_RUN/server-$1.json && -s $OC_RUN/server-$2.json ]] || { wk_stop "there is no server reading '$1' or '$2'"; return 1 }
  cmp -s $OC_RUN/server-$1.json $OC_RUN/server-$2.json && wk_log "the server is as it was at $1" || { oc_fail "the server's answer differs between $1 and $2"; return 1 }
}
```

```python oc-compare.py
# oc-compare.py - reads the unencrypted copies the old-client check exports (read-only; nothing here writes a library).
#   python3 -I oc-compare.py pending X0 X1    the rows new or changed between two copies (what the held edits touched)
#   python3 -I oc-compare.py upgrade X1 X2    1.6's copy against 1.7's copy of the same library, before any round
#   python3 -I oc-compare.py sent X0 X1 X3    the first round: everything pending was accepted, nothing else moved
#   python3 -I oc-compare.py second X3 X4     the second library against the first
#   python3 -I oc-compare.py edits X          the three edits, word for word, with no conflict take and nothing deleted
# Prints what it found, then one line: "PASS <what>" (exit 0) or "FAIL <what>" (exit 1).
import re, sqlite3, sys
TABLES = ("container block variant commit_point edge container_block wing shelf reading reading_section reading_post tag "
          "post_tag block_tag reference canvas_layout lens lens_choice block_comment setting purge_intent").split()
NEW = {("reading", "lanes"), ("tag", "color"), ("tag", "folded_into")}          # v1_39 and v1_40, nothing else
ONE = "The kettle went on at six."
ADDED = " This sentence was added while sync was held."
TWO = "The second note keeps its words and gains a tag."
THREE = "This whole note was written while sync was held."
TAG = "ocheld"

def load(path):
    db = sqlite3.connect("file:%s?mode=ro&immutable=1" % path, uri=True)
    db.row_factory = sqlite3.Row
    out = {}
    for t in TABLES:
        cols = [r["name"] for r in db.execute("PRAGMA table_info(%s)" % t)]
        if not cols:
            sys.exit(print("FAIL %s has no table %s - not a Variorum copy" % (path, t)) or 1)
        pk = "key" if t == "setting" else "id"
        out[t] = (cols, {r[pk]: dict(r) for r in db.execute("SELECT * FROM %s" % t)})
    out["db"] = db
    return out

def auto_commit(t, row):
    return t == "commit_point" and row["kind"] == "auto"

def diff(a, b, ignore=()):
    """(only in a, only in b, changed {(table, id): [columns]}) over the columns both copies have."""
    gone, born, moved = [], [], {}
    for t in TABLES:
        (ca, ra), (cb, rb) = a[t], b[t]
        shared = [c for c in ca if c in cb and c not in ignore]
        gone += [(t, i) for i in ra if i not in rb]
        born += [(t, i) for i in rb if i not in ra]
        for i in ra.keys() & rb.keys():
            cols = [c for c in shared if ra[i][c] != rb[i][c]]
            if cols:
                moved[(t, i)] = cols
    return gone, born, moved

def tally(rows):
    n = {}
    for t, _ in rows:
        n[t] = n.get(t, 0) + 1
    return ", ".join("%s %d" % kv for kv in sorted(n.items())) or "none"

def verdict(what, faults):
    for f in faults:
        print("  - " + f)
    print(("FAIL " if faults else "PASS ") + what)
    sys.exit(1 if faults else 0)

def versions(x):
    return {(t, i): r["sync_version"] for t in TABLES for i, r in x[t][1].items()}

mode, paths = sys.argv[1], sys.argv[2:]
x = [load(p) for p in paths]
if mode == "pending":
    gone, born, moved = diff(x[0], x[1])
    print("new rows: " + tally(born)); print("changed rows: " + tally(moved)); print("missing rows: " + tally(gone))
    unsent = [k for k, v in versions(x[1]).items() if v == 0]
    print("rows the server has never accepted (sync_version 0): " + tally(unsent))
    faults = ["a row disappeared: %s %s" % k for k in gone]
    if any(versions(x[0])[k] == 0 for k in versions(x[0])): faults.append("the first copy was taken before everything in it was sent")
    if sorted(born) != sorted(unsent): faults.append("a new row already carries a server version - something was sent")
    if any("sync_version" in c for c in moved.values()): faults.append("a synced row's server version moved - something was sent")
    if not born or not moved: faults.append("the held edits left no new row or no changed row")
    verdict("pending: the held edits are in the library and none was sent", faults)
if mode == "upgrade":
    gone, born, moved = diff(x[0], x[1])
    extra = {(t, c) for t in TABLES for c in set(x[1][t][0]) ^ set(x[0][t][0])}
    print("new columns: " + ", ".join(sorted("%s.%s" % e for e in extra))); print("new rows: " + tally(born))
    faults = ["a row disappeared: %s %s" % k for k in gone] + ["a row changed: %s %s (%s)" % (t, i, ", ".join(c)) for (t, i), c in moved.items()]
    faults += ["a row nobody made: %s %s" % k for k in born if not auto_commit(k[0], x[1][k[0]][1][k[1]])]
    if extra != NEW: faults.append("the columns that differ are not exactly the three the upgrade adds")
    faults += ["%s.%s is not empty on %s" % (t, c, i) for t, c in extra & NEW for i, r in x[1][t][1].items() if r[c] is not None]
    verdict("upgrade: every row and every word is as 1.6 left it, the three new columns empty", faults)
if mode == "sent":
    _, born01, moved01 = diff(x[0], x[1])
    pending = set(born01) | set(moved01)
    gone, born, moved = diff(x[1], x[2], ignore=("sync_version",))
    was, now = versions(x[1]), versions(x[2])
    risen = {k for k in was if k in now and now[k] > was[k]}
    print("pending before: %d; accepted since: %d; new rows: %s" % (len(pending), len(risen), tally(born)))
    faults = ["a row disappeared: %s %s" % k for k in gone] + ["a row changed: %s %s (%s)" % (t, i, ", ".join(c)) for (t, i), c in moved.items()]
    faults += ["a row nobody made: %s %s" % k for k in born if not auto_commit(k[0], x[2][k[0]][1][k[1]])]
    faults += ["pending and not accepted: %s %s" % k for k in sorted(pending - risen)]
    faults += ["never accepted: %s %s" % k for k, v in now.items() if v == 0]
    also = risen - pending
    if also: print("accepted without a changed word (re-sent as they stood): " + tally(also))
    verdict("sent: every pending row was accepted by the server and no word moved", faults)
if mode == "second":
    gone, born, moved = diff(x[0], x[1])
    print("rows in the first: %d; in the second: %d" % (len(versions(x[0])), len(versions(x[1]))))
    faults = ["missing on the second library: %s %s" % k for k in gone] + ["different on the second library: %s %s (%s)" % (t, i, ", ".join(c)) for (t, i), c in moved.items()]
    faults += ["only on the second library: %s %s" % k for k in born]
    verdict("second: the second library holds the same rows, column for column", faults)
if mode == "edits":
    db = x[0]["db"]
    def text(title):
        ids = [r["id"] for r in db.execute("SELECT id FROM container WHERE title = ? AND kind = 'post' AND deleted_at IS NULL AND archived_at IS NULL", (title,))]
        if len(ids) != 1: return None
        rows = db.execute("""SELECT v.working_text AS w FROM container_block cb JOIN block b ON b.id = cb.block_id
            JOIN variant v ON v.id = COALESCE((SELECT c.id FROM variant c WHERE c.id = cb.chosen_variant_id AND c.deleted_at IS NULL AND c.status = 'active'), b.default_variant_id)
            WHERE cb.container_id = ? AND cb.deleted_at IS NULL ORDER BY cb.position, cb.id""", ids)
        return "\n".join(r["w"] for r in rows)
    faults = []
    for title, want in (("OC one", ONE + ADDED), ("OC two", TWO), ("OC three", THREE)):
        got = text(title)
        print("%s: %r" % (title, got))
        if got != want: faults.append("%s does not read %r" % (title, want))
    tagged = [r["title"] for r in db.execute("""SELECT c.title FROM post_tag p JOIN tag t ON t.id = p.tag_id JOIN container c ON c.id = p.post_id
        WHERE t.path = ? AND p.deleted_at IS NULL AND t.deleted_at IS NULL AND c.deleted_at IS NULL""", (TAG,))]
    print("notes wearing %s: %s" % (TAG, tagged))
    if tagged != ["OC two"]: faults.append("the tag %s is not on OC two alone" % TAG)
    for t in TABLES:
        if "deleted_at" in x[0][t][0]:
            dead = [i for i, r in x[0][t][1].items() if r["deleted_at"] is not None]
            if dead: faults.append("%d deleted row(s) in %s - nothing was deleted by hand" % (len(dead), t))
    fans = db.execute("SELECT block_id, COUNT(*) AS n FROM variant WHERE deleted_at IS NULL GROUP BY block_id HAVING n > 1").fetchall()
    if fans: faults.append("%d block(s) hold more than one take - no take was made by hand" % len(fans))
    marked = [r["label"] for r in db.execute("SELECT label FROM variant WHERE label IS NOT NULL")]
    if marked: faults.append("labelled take(s): %s" % marked)
    if x[0]["purge_intent"][1]: faults.append("a purge was asked for - nothing was deleted for good by hand")
    verdict("edits: the three edits stand word for word, one take a block, nothing deleted", faults)
sys.exit(print("usage: pending|upgrade|sent|second|edits <copies>") or 2)
```

```swift ax-read.swift
// ax-read <pid> texts <regex>   - the on-screen static texts of the pid that match, one a line (nothing else is printed)
// ax-read <pid> editor          - "<x> <y>": the centre of the pid's largest text area (the quick entry box, or a note's editor)
// ax-read <pid> field <window> <label>  - "<x> <y> <w> <h> AXTextField": where the field stands that hides its text, in the window of exactly
//                                 that name, and whose title element is a static text equal to the label. Only when the window was read whole
//                                 and holds exactly one; else nothing, and exit 1. What a field holds is never read.
import ApplicationServices
import Foundation
let args = CommandLine.arguments
guard args.count >= 3, let pid = pid_t(args[1]) else { exit(2) }
func attr(_ e: AXUIElement, _ n: String) -> AnyObject? { var v: AnyObject?; return AXUIElementCopyAttributeValue(e, n as CFString, &v) == .success ? v : nil }
var queue: [AXUIElement] = (attr(AXUIElementCreateApplication(pid), kAXWindowsAttribute) as? [AXUIElement]) ?? []
var seen = 0, hits = 0, best = CGRect.zero
if args[2] == "field" {
    guard args.count == 5 else { exit(2) }
    queue = queue.filter { attr($0, kAXTitleAttribute) as? String == args[3] }
    guard queue.count == 1 else { exit(1) }
    var found: [CGRect] = []
    while !queue.isEmpty {
        let e = queue.removeFirst(); seen += 1
        guard seen <= 30000 else { exit(1) }
        if attr(e, kAXSubroleAttribute) as? String == "AXSecureTextField", let t = attr(e, kAXTitleUIElementAttribute), CFGetTypeID(t) == AXUIElementGetTypeID() {
            let text = t as! AXUIElement
            if attr(text, kAXRoleAttribute) as? String == "AXStaticText", attr(text, kAXValueAttribute) as? String == args[4] {
                guard let pv = attr(e, kAXPositionAttribute), let sv = attr(e, kAXSizeAttribute) else { exit(1) }
                var p = CGPoint.zero, s = CGSize.zero
                AXValueGetValue(pv as! AXValue, .cgPoint, &p); AXValueGetValue(sv as! AXValue, .cgSize, &s)
                found.append(CGRect(origin: p, size: s))
            }
        }
        var children: AnyObject?
        switch AXUIElementCopyAttributeValue(e, kAXChildrenAttribute as CFString, &children) {
        case .success: queue += (children as? [AXUIElement]) ?? []
        case .noValue, .attributeUnsupported: break
        default: exit(1)
        }
    }
    guard found.count == 1, found[0].width > 0, found[0].height > 0 else { exit(1) }
    print("\(Int(found[0].minX)) \(Int(found[0].minY)) \(Int(found[0].width)) \(Int(found[0].height)) AXTextField"); exit(0)
}
let rule = args[2] == "texts" && args.count > 3 ? try! NSRegularExpression(pattern: args[3], options: [.caseInsensitive]) : nil
while !queue.isEmpty, seen < 30000 {
    let e = queue.removeFirst(); seen += 1
    let role = attr(e, kAXRoleAttribute) as? String ?? ""
    if let rule, role == "AXStaticText", let s = attr(e, kAXValueAttribute) as? String,
       rule.firstMatch(in: s, range: NSRange(s.startIndex..., in: s)) != nil {
        print(s.replacingOccurrences(of: "\n", with: " ")); hits += 1
    }
    if args[2] == "editor", role == "AXTextArea", let pv = attr(e, kAXPositionAttribute), let sv = attr(e, kAXSizeAttribute) {
        var p = CGPoint.zero, s = CGSize.zero
        AXValueGetValue(pv as! AXValue, .cgPoint, &p); AXValueGetValue(sv as! AXValue, .cgSize, &s)
        if s.width * s.height > best.width * best.height { best = CGRect(origin: p, size: s) }
    }
    queue += (attr(e, kAXChildrenAttribute) as? [AXUIElement]) ?? []
}
if args[2] == "editor", best.width > 0 { print("\(Int(best.midX)) \(Int(best.midY))"); exit(0) }
exit(hits > 0 ? 0 : 1)
```
