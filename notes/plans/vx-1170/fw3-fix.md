# VX-1170 — the F-W-3 fix: the find bar holds the keys typed after ⌘F and hands them to its field (VX-1293)

**NOT DONE (first line, kept current):** the READING link verified (MEASURED, below); nothing else built yet — no pin, no fix, no product. Nothing hosted, nothing launched in the app, no stage claimed.

The brief is the orchestrator's F-W-3 FIX IMPLEMENTER message; the design is `notes/plans/vx-1170-takes-compare-follow-ups.md` A-1170-31 WHOLE (round 3's four checks bind the build), with A-1170-17/-18/-19, P-1170-6, S-1…S-5 and ENVIRONMENT TRAPS; the trace is `notes/plans/vx-1170/fw3-trace.md`. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading: CLAUDE.md and its canon; the plan's A-1170-31 whole, A-1170-17/-18/-19, P-1170-6 (inside A-1170-31 and the bundle), S-1…S-5, ENVIRONMENT TRAPS; `fw3-trace.md` whole; `unit-2-find-bar.md` whole; `PageTurnKeys.swift`, `BrowserNavKeys.swift`, `CommentPanelKeyMonitor` (`CommentsPanel.swift`); `TakesFindBar.swift`, `TakesFindController.swift` whole; TEXTKIT2_NOTES' responder entries (§3, the detach/re-attach finding); `TakesFindBoardTests.swift` (the harness, the forced order, the click/key/second-⌘F pins); the board's find routing (`TakesBoardView.swift`), the menu item (`EditorCommands.swift`), `ShellActions.dispatch`, `CommandRouter.dispatch` | DONE |
| 1 | The READING link: does a `.commands` action run inside the key event's own dispatch? | DONE — HOLDS (MEASURED + TRACED, below). Arming goes in `open()` (which ⌘F with the bar up also calls) |
| 2 | Pins first (P-queued, P-prompt, the click and chord guards, the rule's table, the hold's own paths), committed before the fix | NEXT |
| 3 | The fix | — |
| 4 | Headless builds; FIX and REV products | — |
| 5 | The WINDOW PLAN; READY | — |

## 1 — THE READING LINK (A-1170-31's first act)

**The question.** The hold is armed inside ⌘F's own handling. That reaches the QUEUED face only if SwiftUI runs the Find menu item's action inside the ⌘F key event's own dispatch — before the app dequeues the letters already queued behind ⌘F. If SwiftUI deferred the action, the letters would be dispatched first and the arm would come too late.

**The probe (MEASURED, 2026-12-14 08:38, macOS 27.0.1, this Mac; source `probes/fw3-commands-dispatch-probe.swift.txt`).** A bare SwiftUI `App` executable, built with `swiftc -parse-as-library` in the session scratchpad: one `Settings` scene (no window opens), activation policy `.prohibited` (never shown, never active, `NSApp.isActive=false` throughout), and every event posted only to its own queue with `NSApp.postEvent`. Its `.commands` carry a `Menu("Find")` whose `Button("Find in Note…")` has `.keyboardShortcut("f", modifiers: .command)` — the app's own shape (`EditorCommands.swift`, the Find menu). The action logs `NSApp.currentEvent`, its AppKit frames, and arms a stand-in hold (a local key-down monitor that keeps every key). A logging monitor installed first records each event's dispatch. No stage was needed: nothing on screen, no shared store, no event outside the probe's own process.

- **Road N — the app's own loop (the real road).** ⌘F posted, then `v`, `i`, `l` (down + up each) posted right behind it, then the probe returns to the run loop: "DEQUEUE down(⌘f)" → "ACTION road=N currentEvent=down(⌘f)… frames=[-[NSMenu _performKeyEquivalentForItemAtIndex:], -[NSMenu performKeyEquivalent:] ×3, -[NSApplication(NSEventRouting) sendEvent:]]" → "HOLD keeps down(v)" → "HOLD keeps down(i)" → "HOLD keeps down(l)". The action ran INSIDE ⌘F's `sendEvent:`, with ⌘F as the current event, and the monitor it armed kept all three letters that were already queued behind ⌘F (the key-ups passed).
- **Road D — P-queued's construction** (post, then drain with `nextEvent(…until: .distantPast…)` + `NSApp.sendEvent` in one synchronous block): "SEND BEGIN down(⌘f)" → the action, its frames under `-[NSApplication sendEvent:]` → "SEND END down(⌘f)" → "SEND BEGIN down(v)" → "HOLD keeps down(v)" → … every letter kept. So the pin's construction reproduces the app loop's order exactly.
- **Road M — the menu's key-equivalent door called directly:** the action ran inside `-[NSMenu performKeyEquivalent:]` ("MENU END handled=true" after it); the letters dequeued afterwards were all kept.

**The app's chain from the action to `open()` is synchronous (TRACED):** the Find item's closure `actions?.dispatch(.find(.show))` (`EditorCommands.swift`, the Find menu) → `ShellActions.dispatch` → `CommandRouter.dispatch` (a plain loop over the handlers, `Registry/CommandRouter.swift`) → `TakesBoardView.handleRouted` `.find(.show)` → `model.find.open()`. No task, no queue hop.

**Verdict: the link HOLDS.** The hold is armed in `TakesFindController.open()` — which is both ⌘F opening the bar and ⌘F with the bar up — and nothing is installed until then (round 3's check 3). The fallback (arming on a find key-down matched to the registry's shortcut) is not taken; it would need a monitor installed at rest.

**A second measured fact, from the same probe (it shapes the replay):** on this macOS the local monitors ran INSIDE `NSApp.sendEvent` — in Road D the logging monitor's line comes after "SEND BEGIN", inside the bracket — with the most recently added monitor first and a consumed event never reaching the earlier ones ("HOLD keeps down(v)" and no "DEQUEUE down(v)"). So (i) the hold, added at ⌘F, sees a key before every longer-lived monitor of the app and keeps it before they act; (ii) a kept event REPLAYED through `NSApp.sendEvent` takes the whole ordinary road again — the other monitors see it once, then key equivalents, then the window's first responder (`keyDown` → `interpretKeyEvents` → its input context). `PaneSplitTests.aClickInThePaneFiresTheDoorWithoutConsumingTheEvent`'s note says a synthesized event pushed through `NSApp.sendEvent` never reached a local monitor; that pin pushed an event that never came through the queue, the probe's events did — recorded, not chased.
