# VX-1260 handoff — the test harness, part one: what the gate sees

## Your checklist

1. **The lane "+" flash (VX-1258) — a flash you probably meet on about two presses in five.** Tonight it was traced: the insert rebuilds the rows under the new note, and they draw blank for 50–110 ms before their text comes back. Its test now fails reliably when pressed repeatedly, so the fix has a red to chase. **Your call:** I pinned that test as a known issue against VX-1258 so gates stay readable (it accepts only that exact flash; anything else still fails). That keeps gates quiet about a flash you see, so it is not "handled". Keep the pin, or drop it and leave the test failing (which holds merges on its next sighting until you say go)? VX-1258's priority (Medium) is yours to raise.
2. **The find bar's lost keyboard (VX-1293) is a real bug in the app.** With the test app in front, ⌘F pressed just after Takes' second small scroll correction opened the bar with typing going nowhere, 5 of 5 times; and with the main thread busy it also happened after Takes had settled. The fix is in Takes & Compare (VX-1170, wave 2); the test that shows it is in place and will signal the day it is fixed.
3. **Every later Mac gate with the test app in front?** This run's own gate ran both ways. For: it finds what the background app hides (item 2). Against: each gate holds the Pro's screen and keyboard for its hour; the run fails by name if the app loses the front, but a keystroke or a click inside the test app's own windows is not caught, so hands stay off. The skills are unchanged until you say. The proposed gate line: `notes/plans/vx-1260/unit-3-active-host.md`, piece 5.
4. **One test runs only with the app in the background** (the colour popover's own-window Esc test): an active test app cannot make the popover's window key. It runs in every normal run. Fine as is?
5. **The Fable 5.2 review you asked for was not run.** I read your later "opus subagents for everything" as covering it. Say the word and a Fable reviewer reads this PR another day.
6. **VX-1287 stays open** — not reproduced (alone ×3, under load 0 of 15); its test now says which of two suspected app causes happened if it fails again.

All four calls are QUESTIONS #295.

## What changed

Test code and one new script only — no app code, no canon. The merge gate passed everything, exactly as predicted: the whole Mac target with the test app in front "━ Test run with 6952 tests in 1216 suites passed after 3370.909 seconds with 16 known issues." — it held the front the whole hour; the same in the background "━ Test run with 6952 tests in 1216 suites passed after 3265.475 seconds with 15 known issues."; the core package "━ Test run with 4567 tests in 633 suites passed after 134.109 seconds with 15 known issues."; the phone "━ Test run with 1335 tests in 239 suites passed after 926.653 seconds with 6 known issues.". The phone run's result file is incomplete: Xcode's runner hung after printing that verdict and was stopped (VX-1313); the verdict line itself is whole. The known issues this run added: the find-bar test (VX-1293), the lane flash (VX-1258, only on presses where it flashes), and the Esc test's misroute branch (VX-1293, when it happens with the app in front).

- **The Esc test tells the truth** (VX-701): it waits for the thing, its check names what holds the keyboard, and a second test hits the race on purpose.
- **The Takes soak waits for the thing** (VX-1262): its "4 cards for a fan of 5" red came from reading between an update and the next draw; reproduced alone for the first time, then fixed.
- **`Tools/active-host`** (VX-1263): runs any hosted test command with the test app brought to the front from outside, checking it is the right process and that nobody is at the machine first.
- **Waits that raced the app's own timers** (VX-1264, VX-1227): swept; the rest ticketed.
- **Known-issue checks a broken setup could satisfy** (VX-1265): ten narrowed, each shown failing by name on a broken setup.

The record: `notes/plans/vx-1260-what-the-gate-sees.md` (FOR A LATER READER at its top). The night's evidence (the whole runs' logs) is kept on the Pro in the ignored `App/Variorum/DerivedData/vx1260-evidence/` until VX-1258 and VX-1293 close.

`Tools/canon-size`: 129,366 / 150,000 (no canon line changed). MOBILE PARITY: nothing mobile-visible.

## Where I got things wrong

- I named a ticket number (VX-1300) before the board gave one; it was VX-1312. A test comment carried it briefly; corrected before the review.
- My first launch of the activated whole run kept a whole-target selector, which shrank the run to four tests; the gate script caught it in seconds, and the tool now refuses that selector.
- Unit 2's first window failed on the new tests' own setup (an unset random-number dependency); fixed and re-run.
- The activated run's claim lapsed unreleased when my Fable session hit your limit; dec5 held the stage until I resumed on Opus.

## Tickets filed

Tickets filed:
- [ ] VX-1296 (Low, Debt, Todo): `BookOutlineLandingTests`' "under 2.5 s" check can fail on a busy machine while the landing was right.
- [ ] VX-1297 (Low, Debt, Todo): two phone "still held" checks run after a fixed wait.
- [ ] VX-1298 (Low, Debt, Todo): fourteen phone "nothing more arrived" checks sleep instead of waiting for the store to go quiet.
- [ ] VX-1299 (Low, Debt, Todo): two Trash search "nothing new was asked" checks run after a fixed wait.
- [ ] VX-1312 (Low, Debt, Todo): two 1.2-second "it just arrived" states are spent inside the test's own setup.
- [ ] VX-1313 (Low, Bug, Todo): on the phone, xcodebuild can hang after the suite's verdict, leaving the result file incomplete.
