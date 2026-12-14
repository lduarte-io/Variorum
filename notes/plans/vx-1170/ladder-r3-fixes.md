# VX-1170 — ladder round 3's fixes (the fresh implementer; the brief is `ladder.md`, ROUND 3)

**NOT DONE (first line, kept current):** NOTHING IS COMPILED YET — the machine QUIET (dec11, ~10:40 → its LIFT) began before the first source line, so every pin and fix below is written and committed UNCOMPILED; the FIX and REV products, the headless builds and the window are owed at the lift. Not mine (the ladder's own words): MINOR-2 (recorded for QUESTIONS), MINOR-4's walk rep, the QUESTIONS sub-edges, the TEXTKIT2 §5 rows (drafted below, FOR THE ORCHESTRATOR), round 4.

Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window or a build owes it).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading, myself: CLAUDE.md and its canon; `ladder.md` whole (ROUND 3 is the brief); `fw3-fix.md` whole; `fw3-trace.md` whole; the plan's A-1170-31/-32/-33, P-1170-6 (inside A-1170-31), ENVIRONMENT TRAPS; `notes/SessionResiliencyProtocol.md`; `notes/TEXTKIT2_NOTES.md` in full; the six diff files (`TakesFindKeyHold.swift`, `TakesFindController.swift`, `TakesFindBar.swift`, `TakesBoardView.swift`'s three lines, `TakesFindKeyHoldTests.swift` whole, `TakesFindBoardTests.swift`' harness and every hold pin) | DONE |
| P | The two probes (headless, before the quiet): the reviewer's `currentEvent` probe copied and re-run; a dead-key probe for NIT-6 | DONE — section 1 |
| 1 | PINS FIRST (committed before any fix; red on TODAY's tree, which is the pre-fix code) | IN-PROGRESS |
| 2 | THE FIXES, each its own commit | NOT-STARTED |
| 3 | Headless: targeted loops; FIX `vx1170-r3f-fix` and REV `vx1170-r3f-rev` fresh | PENDING — the quiet; at the lift |
| 4 | WINDOW PLAN; READY | NOT-STARTED |

## 1 — THE PROBES (MEASURED, 10:34, this Mac, headless; nothing on screen, no store)

**The reviewer's `currentEvent` probe** — the scratchpad copy still existed, so it is copied whole as `probes/currentevent-probe.swift.txt` (not reconstructed), and its compiled binary was run once more by me (an `.prohibited` app, its window never ordered on screen, every event posted to its own queue):

```
DEQUEUED a: currentEvent===dequeued true
MONITOR code=0 shift=false | currentEvent===event: true currentEvent code=0 shift=false
REPLAY ⇧⏎ via NSApp.sendEvent, last dequeued = 'a' (no shift)
MONITOR code=36 shift=true | currentEvent===event: false currentEvent code=0 shift=false
REPLAY ⇧⏎ from a later main-queue turn
MONITOR code=36 shift=true | currentEvent===event: false currentEvent code=0 shift=false
WINDOW.sendEvent ⇧⏎ (the hop from NSApp to the responder's keyDown)
KEYDOWN code=36 shift=true | currentEvent===event: false currentEvent code=0 type=10 shift=false
```

So `NSApp.currentEvent` is the last event DEQUEUED; neither `NSApp.sendEvent` nor `NSWindow.sendEvent` makes the event it sends current — a replayed ⇧⏎ reads the last dequeued event's flags (here 'a', no ⇧). MAJOR-1(b)'s measured fact, re-measured.

**The dead-key probe** (`probes/r3f-deadkeys-probe.swift.txt`, `UCKeyTranslate` on the U.S. layout's table, dead keys on): a dead key then a key that does not compose produces the accent FOLLOWED BY the key's own output — ⌥e then x `´x`, ⏎ `´\r`, Tab `´\t`, ← `´\u{1C}`, ⌦ `´\u{7F}`, ⌫ `´\u{8}`, Esc `´\u{1B}` (each key's own output from rest is the same suffix: `x`, `\r`, `\t`, `\u{1C}`, `\u{7F}`, `\u{8}`, `\u{1B}`); a dead key then a composing key produces the composition alone — ⌥e e `é`, ⌥u e `ë` (state 65536 / 262144 after, the A-1170-33 fact); a dead key then ANOTHER dead key produces the first accent alone and leaves the state the second one's own — ⌥e ⌥u `´` state 4 (⌥u from rest: `` state 4), ⌥e ⌥e `´` state 1, ⌥e ⌥n `´` state 5; ⌥e ⌥u a → `´` then `ä`. So NIT-6's two drops are measured: the old rule classified `´\r` as a whole (not text — the accent dropped), and cleared the state after ⌥e ⌥u's `´` (the second accent dropped).

## 2 — THE PINS (written before any fix; NOT COMPILED — the quiet; PENDING)

These are the rare pins that are red on the CURRENT tree, not on a revert: today's tree IS the pre-fix code, so each is predicted RED on it, and REV — the round-3 fixes taken out again — is that same code with the pins compiled in. The reviewer's own pin text is not in the repository (the ladder file summarizes it); each pin below is built to the ladder's words, and says so.

(filled in by the pins commit)
