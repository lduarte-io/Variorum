# VX-1259 handoff — the 1.7 release notes and the gate block

*2026-12-24. PR #88, merge `c16adaaa2`. The record is `notes/plans/fixes/vx-1259-release-17-ready.md`; its first section is the short version. The session that ran this stays open as the release session: nothing below needs a fresh session to pick it up.*

## Your checklist

Everything here was asked in the release session's tab. None of it held the notes merge; each holds the release.

- [ ] **The 1.7 release notes, whole: your yes, or your changes.** Ten lines differ from the draft you read on Dec 23, each because a review found it said something other than what the app does. The record's FOR HER table has every "was" and "now".
- [ ] **One line offered and not added:** "If you use Variorum on more than one device, update each one: a device on an older version pauses syncing until it is updated."
- [ ] **The Delete Wing confirm's sentence, which you placed in the session that releases 1.7** (R-1321-8). As built: "It's empty. Its shelves go with it. Anything deleted from it that is still in the Trash stays there, and comes back to Home if you put it back." Keep it, or change it; a change is app code and needs its own test and a short test run first.
- [ ] **The old-client check you added (R-1259-7):** is the test-library version what you meant by a disposable old client, or do you also want the real installer path on a second Mac user? The design is in the record, THE RELEASE.
- [ ] **Your look (VX-1286)** on the Debug build at `~/Library/Developer/Xcode/DerivedData/variorum-17-look-vx1259/Build/Products/Debug/Variorum.app`.
- [ ] **Your go for the release.** Before the phone install you copy the phone's timing table for the capture-lag effort (Settings ▸ Diagnostics ▸ Timing…, Copy).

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
