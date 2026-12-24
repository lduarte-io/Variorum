# VX-1259 handoff — the 1.7 release notes and the gate block

*2026-12-24. PR #88, merge `c16adaaa2`. The record is `notes/plans/fixes/vx-1259-release-17-ready.md`; its first section is the short version. The session that ran this stays open as the release session: nothing below needs a fresh session to pick it up.*

## Your checklist

*Variorum 1.7 was released on 2026-12-24: the server updated at 05:04, the installer and the update feed published at 05:19, 1.7 installed on the Pro at 05:22. What is left is yours.*

- [x] **Open Variorum on the Pro.** *Done 2026-12-24: "I also opened my variorum on the pro, confirmed it synced to the air."* It is 1.7 (build 17175) and has not been opened: the first open migrates your library. A safety copy was taken first, `Backups/safety-copies/A1-20261224T122124Z-pre-1.7-install` inside the library's own folder, 129 MB, six files, each compared equal. It is the only road back to 1.6.
- [x] **Update your Air.** *Done 2026-12-24: "i updated my air's variorum already".* It offers 1.7 by itself; until then it shows "Sync paused: the app and the server are on different schema versions" and loses nothing.
- [ ] **One small edit on each Mac,** to see it arrive on the other. *From the Pro to the Air: seen (your words above). From the Air to the Pro: not said yet.*
- [ ] **Your phone:** the 1.7 build is on it since 2026-12-24 05:49, installed over the old one at your go, not opened by anyone but you. Open it and let it sync: its version still reads 1.0 (1), and what tells the new build is that it syncs where the old one would pause.
- [ ] **One press, when you next have a take panel open in Write:** the panel's own history button, with the palette closed. VX-687 stays open until you have seen it open History & Lineage.
- [ ] **At your leisure:** Codex with your own setup, and the two phone checks still on VX-1286 (the tag-delete confirm, and the gathering page after a tag delete).
- [ ] **VX-1411, if it bothers you:** on the test builds of 1.6 and 1.7 alike, Tag Note's shortcut (⌘⇧I) shows the tag box but leaves the keyboard in the note, so a tag's name typed at once goes into the note's text. You said it does not hold 1.7. It is a Medium ticket, seen only with a test driver's key presses so far.
- [ ] **An old Variorum 1.4 bundle is in your Trash** and macOS still lists it under the app's identity. Emptying the Trash clears it.

**What happened on the way, in four lines.** The release's first build stopped: main did not compile in the Release configuration (VX-1405, fixed and merged as PR #89; VX-1406 is the gap behind it: no gate builds Release). The upgrade check you were recommended, a 1.6 library holding unsent edits opened by 1.7, took three runs of its first half, the first two stopped by its own test driver and none by the app; it then passed whole, and after the server update its second half showed the unsent edits arriving. Every 1.6 was paused for fifteen minutes, 05:04 to 05:19. The whole account, with each run's own result line, is `notes/plans/fixes/vx-1259-release-17-ready.md`, THE RELEASE.

**Tickets filed by this run:**

- [ ] VX-1406 (High, Debt, Backlog): no gate builds the Release configuration, so a break there is found only by the release script.
- [ ] VX-1400 (Medium, Debt, Backlog): land the upgrade-and-send test as a standing test.
- [ ] VX-1404 (Medium, Bug, Backlog): dragging a note under the last note in a book's Outline does not work.
- [ ] VX-1411 (Medium, Bug, Backlog): Tag Note's shortcut opens the tag field but the keyboard stays in the note.
- [ ] VX-1398 (Low, Bug, Backlog): the find bar's dead-key accent after ⌘F in Takes.
- [ ] VX-1399 (Low, Debt, Backlog): AppSpec's line about where All wings sits in the wing menu.
- [ ] VX-1408 (Low, Debt, Backlog): the Book Panel marker's two Debug guards.
- [ ] VX-1415 (Low, Debt, Backlog): the walks leave a backups folder per test library.
- [x] VX-1405 (Urgent, Bug, Done): the Release build compiles again.

## What merged

Markdown only. No Swift, no schema, no script.

- **The 1.7 release notes** (`ReleaseNotes-1.7.md`), the draft of Dec 22 with ten lines corrected. The List-scroll line this ticket was opened for is gone.
- **The phase skills' gate block**, the same in all three: the whole Mac runs in four parts; a whole run always takes the screen and waits while you are using the Pro; a long run releases its own claim, and a refusal before it starts releases nothing.
- **The flake list:** the `BookViewTests` timing line stands unmarked, with its measured margin; the margin-grid test reads as fixed.
- **Your answers of Dec 23** in QUESTIONS #298, #301 and #303, each in your words.

## Your rulings, as built

- **R-1259-1** — a whole Mac run always takes the screen and waits while you are using the Pro. Built: the sentence you chose, its citation, and the rest of your option after it.
- **R-1259-2** — the timing line stays on the flake list until VX-1388. Built.
- **R-1259-3** — the skills say the run goes in parts. Built: the two offered additions, your approved sentences unchanged, and one sentence you had not seen ("A refusal before the run starts releases nothing.").
- **R-1259-4** — VX-1363 parked, its checkout removed. Done before this run; the tools can be made again from the repo.
- **R-1259-5** — the find bar's cure is kept. Recorded; VX-1293 was already closed on it.
- **R-1259-6** — the deploy as prepared, marker 16, 1.7 on every device right after. Not run: it waits for your go.
- **R-1259-7** — the old-client upgrade is tried before the public release. Not run: its design waits for your answer.

## The reviews

- **An independent read before the run:** no blocker, six findings, all fixed.
- **The ladder (Opus, cold, the review prompt verbatim), three rounds:** 1 major and 9 smaller; 1 major and 5 smaller; no major and 6 smaller. Both majors were release-note lines that claimed a fix the app does not have as written (the empty moment in Takes; ⌘K under All wings). Every finding was traced against the code before it was fixed. It closed at round 3.
- **The wave's product read of the final wording:** clear to merge; six points, all fixed.

## The gate

- **The two suites that read the notes and the version, on the final tip** (`Tools/hosted-run --targeted`): "✔ Test run with 15 tests in 2 suites passed after 0.048 seconds." Executed 15, skipped 0.
- **No whole Mac run:** outside `notes/`, only the three skills and this one bundled Markdown file differ from the tree the wave's gate ran on (`13220346c`).
- **Headless:** the release-notes guard reads clean; the version guard passes at 1.7.

## The lines the reviews did not read in code

Six of the Fixed lines were confirmed from their runs' records and commits only: the gathering count, the scrolling wing name's cost, the renamed wing in the Open list, the new-note jump, the deleted book's page, the find bar. Your look covers several of them.

## Housekeeping

- `Tools/canon-size`: "132649  total (harness limit 150000, headroom 17351)". No loaded canon file changed.
- MOBILE PARITY: nothing mobile-visible.
- The next step is the release itself, in the same session, at your go. No plan file is owed for it: the prepared checklist is `notes/plans/vx-1085-deploy-checklist.md`, and the record's THE RELEASE lists every wait and the order.

Tickets filed:

- [ ] VX-1398 (Low, Bug, Todo): in the Takes find bar, an accent typed as a dead key right after ⌘F arrives without its accent. The one known limit of the find-bar fix you kept; seated under the editor and take-panel residuals (VX-1212).
- [ ] VX-1399 (Low, Debt, Todo): AppSpec says All wings is the wing dropdown's last entry; it is the last of the list of wings and is drawn only with a second wing. Seated under the docs residuals (VX-1300).
