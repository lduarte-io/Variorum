# VX-1170 — ladder round 3's fixes (the fresh implementer; the brief is `ladder.md`, ROUND 3)

**NOT DONE (first line, kept current):** NOTHING IS COMPILED YET — the machine QUIET (dec11, ~10:40 → its LIFT) began before the first source line, so every pin and fix below is written and committed UNCOMPILED; the FIX and REV products, the headless builds and the window are owed at the lift. Not mine (the ladder's own words): MINOR-2 (recorded for QUESTIONS), MINOR-4's walk rep, the QUESTIONS sub-edges, the TEXTKIT2 §5 rows (drafted below, FOR THE ORCHESTRATOR), round 4.

Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window or a build owes it).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading, myself: CLAUDE.md and its canon; `ladder.md` whole (ROUND 3 is the brief); `fw3-fix.md` whole; `fw3-trace.md` whole; the plan's A-1170-31/-32/-33, P-1170-6 (inside A-1170-31), ENVIRONMENT TRAPS; `notes/SessionResiliencyProtocol.md`; `notes/TEXTKIT2_NOTES.md` in full; the six diff files (`TakesFindKeyHold.swift`, `TakesFindController.swift`, `TakesFindBar.swift`, `TakesBoardView.swift`'s three lines, `TakesFindKeyHoldTests.swift` whole, `TakesFindBoardTests.swift`' harness and every hold pin) | DONE |
| P | The two probes (headless, before the quiet): the reviewer's `currentEvent` probe copied and re-run; a dead-key probe for NIT-6 | DONE — section 1 |
| 1 | PINS FIRST (committed before any fix; red on TODAY's tree, which is the pre-fix code) | DONE (the pins commit) — written, NOT COMPILED (the quiet); section 2 |
| 2 | THE FIXES, each its own commit | IN-PROGRESS — section 3: (a), (b), (c) written |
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

**The inert seams the pins compile against (in the pins commit, so REV keeps them):** `TakesFindKeyHoldRule.KeyStroke.isPaste` (defaulted false, read by nothing on this tree) and `TakesFindKeyHold.boundsRanOut` (counts the bound's runs while holding; behaviour unchanged).

| Pin | Suite | What it holds | On today's tree (= REV), predicted |
|---|---|---|---|
| **MAJOR-1(a)** `aKeptReturnStepsTheWordsTypedBeforeItNeverTheRememberedQuery()` | `TakesFindBoardTests` | remembered "lantern"; block 1 live, caret at 0; ⌘F, then "prose" + ⏎ right behind it (kept). Oracle: query "prose", 12 matches, the current match 0 (the ⏎ stepped "prose"); her take untouched; the hold over; no monitor | RED by "the current match": the burst's ⏎ steps "lantern" (no match — current nil), then the bar's `onChange` sets "prose", which clears the current match |
| **MAJOR-1(b)** `aKeptShiftReturnStepsBack()` | same | remembered "prose" (so (a)'s sync is a no-op here — the pin isolates (b)); ⌘F, then ⇧⏎ with ⇧ let go before ⏎ comes up (the last DEQUEUED event carries no ⇧). Oracle: the current match is the last (the step went BACK from her caret, wrapping) | RED: `onSubmit` reads ⇧ off `NSApp.currentEvent` — the key-up, no ⇧ — and steps forward onto match 0 |
| **MAJOR-1(c)** `lettersKeptBehindAKeptEscLandInTheQueryNeverInTheClosingBar()` | same | ⌘F, then "x", Esc, "m", "e" (kept). Oracle: the bar closed; the field got 2 (x, Esc) and the query 2 (m, e); the query `hasSuffix("me")` ("not a letter vanished"); the query == "me" (P-1170-6's default: typed as the field types on taking the keyboard, replacing the "x" it held); her take untouched | RED by the counts (handed 4, landed 0 — "m" and "e" sent into the closing bar's field) and by `== "me"` (the query reads "" if they vanished, "xme" if the bar's last update still carried its field's words). **The `hasSuffix("me")` line may read GREEN on REV** — exactly when the closing bar's last update carries "xme" into the query; if it does, that line is recorded HOLLOW and the sub-edge (where keys after her own Esc belong) stands alone, as the ladder says |
| **MINOR-3** `aStallPastTheBoundBeforeTheBarAppearsLosesNoLetter()` | same | ⌘F, "ro" (kept), then the main thread STALLED (`Thread.sleep`, bound + 0.3 s — no run loop, no update); the bound's turn runs before any update (premise: `boundsRanOut > 0` and the bar not yet on the board); then the field takes the keyboard; she types "se" at her pace. Oracle: the query "rose"; her take untouched | RED "se": at the bound "ro" lands in the query, the bar appears showing it, the field selects its words on taking the keyboard, her "se" replaces them |
| NIT-10 | same, `aCommandVInsideTheHoldPastesIntoTheFindNeverTheTake()` | the general pasteboard snapshotted WHOLE (every item, every type's data) and written back after, never only its string | — (a staging upgrade; the pin's verdicts unchanged) |
| NIT-6 | `TakesFindKeyHoldTests.aDeadKeyComposesWithTheKeyAfterItOffTheField()` | five new rows: ⌥e ⏎ → [´, other]; ⌥e ⌦ → [´, deleteForward]; ⌥e x → [´, x]; ⌥e ⌥u a → [´, ä]; ⌥e ⌥u → [´, ¨] | RED by every new row (the accent dropped with ⏎/⌦; "´x" as one; the second accent dropped) |
| NIT-7 (rule) | `TakesFindKeyHoldTests.aKeptCommandVTypesThePasteboardsWords()` | one new row: a stroke kept as ⌘V (`isPaste: true`) whose characters are "." (Dvorak–QWERTY ⌘) types the pasteboard's words | RED: the rule re-reads the paste off the characters, "." is not "v" → `.text(".")` |
| NIT-7 (door) | NEW `aKeyKeptAsCommandVLandsThePasteboardsWordsWhateverItsCharacters()` | a ⌘ key-down whose characters are "." and characters-ignoring-modifiers "v" is kept as ⌘V; ended, it lands "meadow" | RED: lands "." |
| NIT-5 | NEW `theWindowReaderIsNeverAClickTarget()` | a reader 300×200, `hitTest` at its middle → nil | RED: an `NSView` answers itself |
| NIT-9 | NEW `theBoardLeavingItsWindowLandsTheKeptKeysOnTheNextTurn()` | the reader moved out of its window mid-hold with "ab" kept: nothing lands inside the move; after a turn "ab" landed, the hold over, no monitor | RED by "nothing landed inside the move" (the landing runs inside `viewDidMoveToWindow`) |
| NIT-9 (its guard) | NEW `aBoardBackInItsWindowBeforeTheTurnKeepsTheHold()` | the reader moved out and back in the same turn: the hold still holds, nothing landed; ended, "ab" is all there | RED: the move out ended the hold at once |

**Every board pin keeps the siblings' normal-host shape** (A-1170-18): full strength wherever a key reached the field or the app is active; in an inactive host where nothing reached the field, the hold's own facts. The MAJOR-1 pins and the stall pin are therefore claimed red-on-old in the ACTIVE host (where the gate runs).

## 3 — THE FIXES (TRACED; each its own commit; NOT COMPILED — the quiet; PENDING)

- **MAJOR-1(a) — the bar makes its field's words the query before acting** (`TakesFindBar.swift`): `onSubmit` and `onExitCommand` call `find.setQuery(text)` first (`setQuery` is no-op-guarded). Mechanism: the hand-over sends the kept keys to the field in one burst inside one main-actor turn; the field editor types them and SwiftUI's binding writes `text`, but the bar's `.onChange(of: text)` — the only road from the field to the query — runs at the bar's next update, after the burst; a ⏎ in the burst therefore stepped the query as it stood. It cures a real queued burst with no hold the same way. **The one READING it rests on:** that SwiftUI's `TextField` writes its binding synchronously as the field editor's text changes, so `text` already holds the burst's letters when ⏎ arrives — pin (a) decides (if `text` lags too, (a) stays red on FIX and comes back before anything else is changed).
- **MAJOR-1(b) — the hold publishes the event it is sending; the bar reads ⇧ there first** (`TakesFindKeyHold.replaying`, set around each `NSApp.sendEvent` of a kept event and cleared after; `TakesFindBar`'s submit reads `find.keyHold.replaying?.modifierFlags` before `NSApp.currentEvent`, live state last). Mechanism (MEASURED, section 1): a re-sent event is never `NSApp.currentEvent`, so the submit read the flags of the last event DEQUEUED — after a kept ⇧⏎ whose ⇧ was let go first, no ⇧ — and stepped forward. The `TK(…)` tag sits on the bar's submit (`pin: none — the probe`, re-run by hand at a point release); its §5 row is drafted under FOR THE ORCHESTRATOR.
- **MAJOR-1(c) — the hand-over sends one kept event at a time and stops at the first after which the field no longer holds the keyboard; the rest land in the query** (`TakesFindKeyHold.handToTheField`, a `land(_:)` shared with `end()`). Mechanism: the whole burst was sent in one loop; a kept Esc closes the bar (`close()` sets the controller's report false at once) but the bar leaves the hierarchy only at the next update, so the field editor was still first responder and the letters after Esc were typed into a field on its way out — gone with it. **One reading of the ladder's predicate, said plainly:** "the field holds the keyboard" here is the same two-part test the hand-over has always started on — the bar's focus report (`fieldHoldsKeyboard()`, the ladder's name) AND AppKit's first responder being a field editor. The report alone turns false synchronously only on Esc (`close()`); a replayed Tab would move AppKit's first responder at once while the report waits for the bar's next update, so with the report alone the letters after a kept Tab would go to the next key view. The two-part test stops there too and lands them in the query. No pin drives Tab (not in the fix list); the Esc pin covers the ruled road. The landing is P-1170-6's ruled default (typed as the field types on taking the keyboard — its words selected, so the first key replaces them); the sub-edge — where keys after HER OWN Esc belong — is the orchestrator's QUESTIONS line.
