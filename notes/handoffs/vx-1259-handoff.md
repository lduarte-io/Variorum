# VX-1259 handoff — the 1.7 release notes and the gate block

*2026-12-24. PR #88, merge `c16adaaa2`. The record is `notes/plans/fixes/vx-1259-release-17-ready.md`; its first section is the short version. The session that ran this stays open as the release session: nothing below needs a fresh session to pick it up.*

## Your checklist

*Brought level on 2026-12-24 at 02:32, while the release was under way. The release session's tab has the live state; this is where it stood.*

- [x] **The 1.7 release notes, whole:** "yes on release notes".
- [x] **The line for people with more than one device:** not added, at your word.
- [x] **The Delete Wing confirm's sentence:** kept as built ("9. good").
- [x] **The old-client check you added:** on test builds only, its test account may be reset, and it goes as planned; if its second half fails, the publish waits until the cause is understood.
- [x] **Your look (VX-1286):** done, all twelve items answered. From it: VX-1404 filed, VX-1270 made Low, VX-216 added to, VX-1219 and VX-789 closed.
- [x] **Your go for the release,** and your yes to the four steps that cannot be undone (the server update, the publish, the Pro's install, the phone's).
- [ ] **The phone build tonight:** install 1.7 as built, with the test-coverage instrumentation every phone build has carried, or rebuild without it first. Recommended: as built, and the uninstrumented build as its own piece of work.
- [ ] **One press, when you next have a take panel open in Write:** the panel's own history button, with the palette closed. VX-687 stays open until you have seen it open History & Lineage.
- [ ] **After 1.7 is installed:** Codex with your own setup, and the two phone checks still on VX-1286 (the tag-delete confirm, and the gathering page after a tag delete).

**What you should know happened on the way.** The release's first build stopped: main did not compile in the Release configuration, because of two lines merged on Dec 14 that only test builds could compile. Nothing was notarized, published or installed. The fix is VX-1405 (four added lines, merged as PR #89), and VX-1406 is the gap behind it: no gate builds Release. You were told at the time that your yes had been given to a build thought ready.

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
