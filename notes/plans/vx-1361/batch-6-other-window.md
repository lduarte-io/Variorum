# VX-1361 BATCH 6, PHASE A — the other window under a drag: the trace (VX-1339)

*The implementer's record. The brief is `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 6 BRIEF, PHASE A". Nothing here is canon.*

**Not done (said first):** nothing is fixed and nothing under `App/` was edited. No build, no hosted test, no stage claim, no launch, no event posted. The app's side of the mechanism is READ in the code; the system's side (what makes a window key while a drag is held over it) is INFERRED from AppKit's own names, the system's setting and the kept stills, and is NOT yet seen. How long the empty page stands is not measured. The walk rows below settle both.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: the plan's named sections, the resiliency protocol, SurfaceContracts (The app, The note), the VX-1232 walk rows, VX-1397's record and diff | DONE |
| 1 | The kept stills found and read | DONE |
| 2 | The trace, the ranked candidates, what is ruled out | DONE |
| 3 | The walk rows | NEXT |
| 4 | The trace and pin designs; where a fix would land | NEXT |
| 5 | The walk itself | PENDING its driver, on `DerivedData/vx1361-b1` |

## THE ANSWER, IN SHORT

**The drag is not what redraws the other window. The other window stops being the key window, or becomes it again, and the app takes its page down and puts it back each time.** A held drag does that without a click, because macOS brings a window forward when a drag rests over it (the system's delay is set to half a second on this Mac). Two faults of ours then show:

1. **The mode row says "Takes" for any window that is not the key one, when the key window shows no note.** The row reads one app-wide value and falls back to the word Takes.
2. **A note's page that has just been put back draws "Untitled · in no book · Nothing here yet · 0w note" until its reads land,** as if those were facts about the note.

Neither needs a drag. A plain click from one window to the other should show both (walk row R1).

## WHAT THE KEPT STILLS SHOW

The leg E stills are kept, in main's checkout, ignored: `App/Variorum/DerivedData/vx-1232-evidence/cited-stills/e-sidebar/`. **The RW8 stills are gone** (no copy under any checkout's `DerivedData`), and so is leg E's recording; the RW8 rows below rest on the walk's written report alone.

A window's three coloured buttons are lit when it is key and grey when it is not. Read that way, the stills sort themselves:

| Still | Window 1 | Window 2 (the note) |
|---|---|---|
| `E-windows-sink` | grey | **key**: Write lit, the note whole |
| `E1-held` (a card held over window 1's own sidebar) | **key** | grey: **Takes** lit; no masthead, no bottom bar, the words at the top of the page |
| `E2-before` | grey | **key**: Write, the note whole |
| `E2-held` (a card over window 2's Write text) | grey, its note box still drawn | **key: "Untitled", "in no book", no words at all, the foot reads "open tail"** |
| `E2-after` | grey, its note box gone | **key**: the note whole, the id dropped in mid-word |
| `E3-before-lenses` | | **key**: Lenses, the note whole |
| `E3-held` (a Lenses grip over window 1's card) | **key, its note box half faded in** | grey: **Takes** lit, the read page, its words drawn |
| `E3-settled-w0` (about 1 s after the release over window 1) | | grey: **still Takes**, still no masthead |
| `E4-held` (a card over window 2's Lenses) | grey, its note box still drawn | **key: "Untitled", "in no book", "Nothing here yet…", "0w note"**, Lenses lit |
| `E4-after` | grey, its note box gone | **key**: the note whole |

Four things follow.

- **"Takes" is only ever on a grey window, and the empty page only ever on a lit one.** They are two moments, not one: the window losing the keyboard, and the window getting it back.
- **The empty page was seen twice, not once.** The look's report names E4 alone; `E2-held` shows it too, in Write.
- **The flip does not settle at the drop.** `E3-settled-w0` still reads Takes. It settles when that window is key again, which in E4 is where the drop happened to be.
- **The empty page was caught within about a quarter of a second of the window becoming key.** Window 1's note box leaves with a 0.22 s fade (`SidebarLayout.railTransition`) when that window stops being key, and in both stills it is still drawn. (INFERRED: a busy main thread could hold a fade up; the load was 30 and 44.)

## THE CANDIDATES, RANKED

### 1. The key window moves, and the mount rule takes the page down and puts it back

*The trigger for both faults. The app's steps are READ; steps 1 and 3 are INFERRED.*

| # | Step | |
|---|---|---|
| 1 | Window 2 is key. A press on a card in window 1 makes window 1 key, or the drag resting over window 1 does | INFERRED: window 1's note box is absent in `E2-before` and drawn in `E2-held`, and it is drawn only while that window's book pane is live. Which of the two did it is row R4 |
| 2 | `NSWindow.didBecomeKeyNotification` → `WindowKeyReporter` → `WindowRegistry.noteKey` (`Workspace/WindowRegistry.swift`). It is the only writer of key-ness; there is no resign road | READ |
| 3 | The pointer rests over window 2 with the drag held. After the system's spring delay AppKit brings that window to the front, and it is key | INFERRED, on four things: AppKit 27.0.1 carries the names `!_springTargetWindowToFrontTimer` and `timer == _springTargetWindowToFrontTimer` among its drag code's constants, and a class `_NSWindowSpringLoadingController`; HIServices reads `com.apple.springing.enabled` and `com.apple.springing.delay`; on this Mac they are `1` and `0.5`; the stills were taken 0.6 s after the pointer arrived. One web search of Apple's documentation found nothing either way about windows |
| 4 | `RootView.windowIsKey` changes for both windows; `RootView.paneHost` asks `PaneMount.kind(of:focused:windowIsKey:)`: the key window's pane is `.live`, every other `.readCheap` (`Workspace/WorkspaceNavigation.swift`) | READ |
| 5 | `RootView.paneDetail`, for a note: live is a `PostDetailView`; not live is `readCheapNote`, a different view. So each move of the key destroys one page and builds the other | READ. VX-1397 measured the same fork: "The other WINDOW becoming key (one pane each): the same fork, a bigger move", 72 pt |

**The rail (fault 1), after step 5 in the window that lost the key:**

| # | Step | |
|---|---|---|
| 6a | The leaving `PostDetailView` calls `CommandRouter.unregisterDetail`, which sets `activeMode = nil`. The router is the APP's, one for all windows | READ |
| 7a | If the key window shows a note, that note registers and `activeMode` is ITS mode. If it shows a book, the Library or the Bookcase, nobody registers and it stays nil | READ |
| 8a | `RootView.body` hands every window's sidebar `postMode: (session.commandRouter.activeMode ?? .takes).rawValue`, and `SidebarView.railGroup` lights the row whose name matches | READ |
| 9a | So a window that is not key lights **Takes** beside a book, and **the other window's mode** beside a note | READ; the second half has never been looked for. Row R3 |

The note's own remembered mode is untouched: `postMode.<id>` is written only by the page's own mode change, and `E4-after` came back in Lenses. The right answer already exists for a split: `PaneHost.heldMode` reads `PostDetailView.rememberedMode` so that an unfocused pane "names the mode it is holding". The rail does not ask it.

**The empty page (fault 2), after step 5 in the window that got the key back:**

| # | Step | |
|---|---|---|
| 6b | A new `PostDetailView` is drawn before any of its reads has answered. Every read is an async observation begun in `.task` | READ |
| 7b | Its title: `PostTitleLabel.displayed` starts as `DisplayTitle.placeholder`, "Untitled". Its membership chip: no readings yet, so "in no book" | READ |
| 8b | Lenses: `LensesBoardView.content` draws the empty note's face whenever `model.projection.slots.isEmpty`, which is also what "not read yet" looks like; the bar says "0w note" from the same empty projection. Write: a blank page, and the bar says "open tail" | READ |
| 9b | The reads land, and the page is the note again | READ in the code, and in `E2-after` and `E4-after` |

**Takes already had this fault and was cured of it.** VX-1170 gave the board `model.loaded` and gated its empty face on it, so that before its first read the board draws a bare page (P-1170-1, QUESTIONS #301; it records the wait as "a few hundred milliseconds"). Lenses was not given the gate, and the masthead has no such state.

**Why it settles back:** because the reads land, not because of the drop. Why it was "not seen" on VX-1232's final tree: RW8b was one take, one still, 0.6 s after arriving, and what it could catch is a moment of a few hundred milliseconds that begins at about 0.5 s. INFERRED; it is a sample of one and proves neither the payload nor the timing. The flip outliving the payload fix is READ: no step above looks at the payload.

### 2. The same, but the drag holds the app's work up, so the empty page stands for as long as she holds

*A drag runs inside AppKit's own loop on the main thread. If that loop kept main-actor work from running, the reads in 9b could not land until the release, and "it settles back after the drop" would be literally true.*

**Weakened by two stills, not excluded.** In `E3-held` window 2's read page shows its words. That page was built DURING the drag (window 2 was key when the drag began), and its words come from an async observation delivered on the main actor, so such work ran while the drag was held. In E2 the id was dropped into the middle of a word that the still 0.3 s earlier did not show, so the note's text had been read by the time the drop was delivered. What stays open is whether the work is slowed. Row R2 answers it.

### 3. The pane answers the drag itself: a target lights, or takes the payload, and draws something else

**Ruled out for the empty page by reading; no fault found in it.** "Untitled", "in no book" and "0w note" are the masthead's and the bar's, and nothing in either reads a drop state. The Lenses targets' `isTargeted` closures light lines only. Two surfaces that take different payloads (Write's text view, Lenses' slots) showed the same empty page.

## RULED OUT, BY READING

- **The app's active state, a scene phase, a focused value.** `scenePhase`, `focusedValue`, `controlActiveState` and `appearsActive` are read nowhere in the Mac app or `Shared/`. The app becoming active is heard by the sync nudge, the lock screen and the protection bar; its resigning, by the menus and Takes' find keys. None draws a pane.
- **A window resigning key.** The registry has no resign road, on purpose (`TwoWindowMountTests.theStickyKeySurvivesAppDeactivation`). Switching to another app moves nothing.
- **The store answering empty for a moment.** `PostDetailView` sends a note with no blocks to Write; `E4-held` stands in Lenses. The next still holds the note.
- **A new identity for the page.** The page's id is the note and its landing generation; neither moves in a drag.
- **The payload being accepted.** RW8c's flip was over a card that took nothing.

## WHAT THIS CORRECTS IN THE TICKET

- "Nothing is lost" holds for the words, the mode and the place. **Not for her undo:** a page taken down and put back starts a new text undo stack, and loses its selection and an open Find. VX-1397 measured that for a split and read it for windows (its F-5). A drag that crosses into the other window and back does it without a click.
- "While a drag hovers over another window" is when it was seen, not what it takes.
- The flip and the empty page are two faults with one trigger. Either can be fixed without the other.

## THE PROBES

Print-only programs, kept as text under `notes/plans/vx-1361/probes/`: `springwin.swift.txt` (the members AppKit's window classes declare about springs and drags), `springstrings.swift.txt` (the frameworks' string constants about springs), `springcontext.swift.txt` (what stands beside the timer's name, the two settings, and who answers for a press on SwiftUI's host: `NSHostingView` answers both `acceptsFirstMouse:` and `shouldDelayWindowOrderingForEvent:` itself, so whether a press on a card makes its window key cannot be read from outside). Each opens no window, posts no event and touches no pasteboard. Compiled one at a time at background priority.

**Said plainly: the first draft of one of them aborted** (00:48:34, 2026-12-24). It walked every registered Objective-C class and one refused to be touched. macOS wrote a crash report for the probe, `draghover-….ips`; it has nothing to do with Variorum. The window list was read at once: no prompt, no dialog, nothing on screen. The kept versions list classes by name and cannot do that.
