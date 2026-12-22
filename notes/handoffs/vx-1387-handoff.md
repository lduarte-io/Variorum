# VX-1387 handoff — closing wave 2 for 1.7

*2026-12-22. PR #86, merge `6a45c780c`. The record is `notes/plans/fixes/vx-1387-closing-wave-2.md`; its first section is the short version.*

## Your checklist

- [ ] **Your one page for the whole wave is at the top of `notes/handoffs/coordinator-2026-12-13-handoff.md`.** Start there. This file is this run's part, for reference.
- [ ] **One test failed in the gate and I read it as a flake.** Keep its line on `notes/KnownFlakes.md` until VX-1388 fixes the check, or strike it. If you strike it, the three merges rest on a run whose one red was a timing check that passed alone three times of three.
- [ ] **VX-1363, the test app that filled its graph table:** close it on the split, or keep it open. The crash should no longer end a gate; what switches this Mac's state is still not known. Built to: open.
- [ ] **The phase skills' wording.** They do not yet say the whole Mac runs in parts, because you approved that block word for word. The offered lines are in QUESTIONS #303 (b).
- [ ] **The rest of what I decided without you** is in QUESTIONS #303, (d) to (h). Each stands unless you say otherwise.

## What shipped

- **Codex can use Variorum (VX-1385).** Codex sends one field in its opening request that the MCP library could not read, so the door refused it and Codex got no tools. Codex's status check does not send that field, which is why setup looked right. The door now leaves the field out before the library sees it; the library's version did not move. The installed Codex finished its handshake with the Debug app, was approved in Settings ▸ MCP, and called a tool. It was not tried against your real library, by your fence; the fix reaches your app with 1.7.
- **The board snapshot keeps the two Variorum boards (VX-1386).** `notes/TICKETS.md` had carried another team's ticket titles since 2026-12-03. The titles in earlier commits stay, as you ruled. The first snapshot after the merge takes them out of the file.
- **The whole Mac run goes in four processes and reads as one run (VX-1363).** Each part is a test app of its own; at this gate the fullest reached less than half of the limit that ended two gates in December. One summary line says how many tests there are, that each has exactly one result, and what failed. A part that cannot be read is no verdict, never a pass.

## The gate

One tree, one build, one run for Takes & Compare, PR #83 and this run (`notes/plans/vx-1387/shared-run.md`). **It passed with one named flake: `BookViewTests.realizationCostStaysFlatAsTheReadingGrows()`.** No crash.

- **The whole Mac in four parts, the app in front:** "IN 4 PARTS, tree 13220346c (clean): 7225 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7191 of at least 7191 (1806 + 1789 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 1, known issues 16; thin margin: none; VERDICT: RED (1) — part 1 RED"
  - "✘ Test run with 1808 tests in 326 suites failed after 593.375 seconds with 10 issues (including 9 known issues)." — graph table: 370.0 MiB in use and 102.5 MiB more held by the compressor, of 1,024
  - "━ Test run with 1811 tests in 294 suites passed after 809.539 seconds with 6 known issues." — 184.2 MiB
  - "✔ Test run with 1805 tests in 353 suites passed after 737.549 seconds." — 108.9 MiB
  - "━ Test run with 1816 tests in 300 suites passed after 716.196 seconds with 1 known issue." — 339.0 MiB
- **The flake:** it times one first layout of a book page and missed its limit by about 26 ms. It passed alone right after, three times of three, and in the whole run before this one. No file the three branches changed is on its road.
- **The test that cannot run in front:** "✔ Test run with 4 tests in 1 suite passed after 3.583 seconds."
- **The core package:** "✔ Test run with 956 tests in 166 suites passed after 44.199 seconds." and "━ Test run with 4814 tests in 675 suites passed after 191.527 seconds with 15 known issues."
- **The whole phone target:** "━ Test run with 1346 tests in 243 suites passed after 936.447 seconds with 6 known issues."
- **The Debug app's settings:** 1,408 keys, none added, removed or changed.

## Tickets filed

Tickets filed:
- [ ] VX-1387 (High, Umbrella, closes at the merge): the run ticket.
- [ ] VX-1388 (Medium, Bug · Test-only, Todo): the book page's timing check sits a few milliseconds from its limit in whole Mac runs, and has failed in two gates.
- [ ] VX-1391 (Medium, Bug, Todo): in Write, a dragged block lights a drop line at its own slot, where a drop changes nothing. *
- [ ] VX-1389 (Low, Debt, Todo): the editor pane writes its height during the view's own update, by design; whether to defer it. *
- [ ] VX-1390 (Low, Debt, Todo): four notes from the fifth review round of Takes & Compare. *
- [ ] VX-1392 (Low, Improvement, Needs Lillian): the Takes header's style menu sets every note's style, and nothing there says so. *
- [ ] VX-1393 (Low, Improvement · Confirmed, Parked): an AI client's malformed opening request is answered in the system's own sentence and leaves the connection open and unnamed.

\* Filed for Takes & Compare's closeout.

## Other lines

- **Mobile parity:** nothing mobile-visible: this run changes no file of the phone app, its tests, the shared code or the core.
- **`Tools/canon-size`:** "132649  total (harness limit 150000, headroom 17351)" (one sentence added to CLAUDE.md, the only loaded file this run changes).
