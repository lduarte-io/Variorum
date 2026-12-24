# VX-1361 BATCH 6, PHASE A — the other window under a drag: the trace (VX-1339)

*The implementer's record. The brief is `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 6 BRIEF, PHASE A". Nothing here is canon.*

**Not done (said first):** nothing is fixed and nothing under `App/` was edited. No build, no hosted test, no stage claim, no launch, no event posted. The app's side of the mechanism is READ in the code; the system's side (what makes a window key while a drag is held over it) is INFERRED from AppKit's own names, the system's setting and the kept stills, and is NOT yet seen. How long the empty page stands is not measured. The walk rows below settle both.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: the plan's named sections, the resiliency protocol, SurfaceContracts (The app, The note), the VX-1232 walk rows, VX-1397's record and diff | DONE |
| 1 | The kept stills found and read | DONE |
| 2 | The trace, the ranked candidates, what is ruled out | DONE |
| 3 | The walk rows | DONE |
| 4 | The trace and pin designs; where a fix would land | DONE — **TRACE READY** |
| 5 | The walk itself (six rows, about 12 minutes) | PENDING its driver, on `DerivedData/vx1361-b1` |
| 6 | Phase B, a fix | NOT STARTED; it waits for the walk, for the home of each piece (below) and for two calls that are hers |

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

## THE WALK ROWS (for `App/Variorum/DerivedData/vx1361-b1/Build/Products/Debug/Variorum.app`; captures under the ignored `App/Variorum/DerivedData/vx1361-b1-screens/`, named for the row)

**The build** is this branch at `4539799e3`. A card dragged out of a book carries its own type there, and no page of window 2 takes it, so nothing should be typed or minted by these rows. **A Lenses grip still carries plain text** (VX-1354): never release one over a sidebar or over text.

**Dressing.** Window 1 at 0,33 and window 2 at 864,33, each 864 × 1084, as leg E stood them. Window 1: a book with cards, Outline ("Shared name" served last time). Window 2: a throwaway note of two blocks (batch 1's "B1 sink"), put in Lenses with ⌘4. A second throwaway note for R3 (batch 1's "B1 loose one").

**What to watch, in every row.** Points are leg E's and are read again from the first still.

| Name | Where | What it says |
|---|---|---|
| LIGHTS | each window's three buttons: window 1 about 18–65,53; window 2 about 882–929,53 | coloured: that window is key |
| RAIL | window 2, x 876–1080: Write 440, Takes 470, Read 500, Lenses 530 | which mode is lit |
| HEAD | window 2, 1110–1720 by 95–170 | the note's date and "in no book · edited …", or "Untitled", or no masthead at all |
| PAGE | window 2, 1100–1720 by 175–1020 | the two blocks, or "Nothing here yet…" |
| FOOT | window 2, 1100–1720 by 1025–1075 | "6w note", or "0w note", or no bar |

**How to capture.** ONE screen recording per row, of both windows: `screencapture -v -x -k -V<seconds> -R0,33,1728,1084`. The moment that matters can be a few frames long, so **the recording is the evidence and a still is not**; frames are cut from it afterwards with `ffmpeg`. Beside it a region still before, at the end of the hold, and about 2 s after the release. Write the load average at each row: it decides how long the empty page stands.

**What the app can say about itself.** Launch with `open -n --env VARIORUM_VISUAL_WALK=1 --env VARIORUM_TRACE_DROPS=1 --env VARIORUM_TRACE_PANE_COMMITS=1 --env OS_ACTIVITY_DT_MODE=YES --stderr <the screens folder>/vx1339-run.log <the app>`.

| Switch | What it prints | Where | What it does not say |
|---|---|---|---|
| `VARIORUM_VISUAL_WALK=1` | An answer each time it is asked (`Tools/VisualWalk`'s `vis-probe <id>`): `mode=` the app's ONE active mode, or `none`; `post=` the note it belongs to; `win=` and `key=`, the front window's frame and whether it is key. **`mode=none` while window 2 shows a note is fault 1's step 7a, seen** | The helper's own output | It may not answer while a drag is held (an app in AppKit's drag loop left a quit event unanswered). A timeout is no reading. Ask before the press and after the release |
| `VARIORUM_TRACE_DROPS=1` | The mouse button down and up, a book's drag beginning, a book's targets lit and unlit, each with its time | category `drops` | Nothing about windows or notes |
| `VARIORUM_TRACE_PANE_COMMITS=1` | A line with `new=` when a Takes, Lenses or Compare pane appears: in R2, the moment window 2's Lenses has read its note again | category `panecommits` | Nothing for Write, for a page leaving, or for a key change |

The kit's README says the unified log shows none of the Debug app's lines and names the standard-error road used here; the two traces' own headers name `log show`. If the file stays empty, try `/usr/bin/log show` by its full path once, then go on without them: every row stands on its recording. **No switch today logs which window is key or which page is mounted.**

**The rows, by worth.**

| Row | Before | Gesture | Seen | Not seen |
|---|---|---|---|---|
| **R1 — no drag at all** (the control) | Window 2 key, Lenses. Record 12 s | (a) One click on window 1's empty toolbar band (about 740,55). Wait 3 s. (b) One click on window 2's empty toolbar band (about 1500,55). Wait 3 s | (a) LIGHTS move to window 1, and RAIL goes Lenses → **Takes**, HEAD and FOOT go. (b) LIGHTS move back, and for some frames HEAD says **Untitled**, PAGE **Nothing here yet**, FOOT **0w note**; then the note, RAIL Lenses. **Both faults are then the key window's and not a drag's** | (a) RAIL stays Lenses while window 1's lights are lit: candidate 1's account of the rail is wrong. (b) No frame says Untitled: the reads land too fast to see at this load; write the load, and R2 decides |
| **R2 — the ticket's own case, held long** | Window 2 key, Lenses (its last click there). Record 14 s | Press window 1's first card, cross in the usual steps to window 2's PAGE (about 1187,359), **hold still for 5 s**, release over PAGE's empty lower half | On arrival window 2's LIGHTS are grey and RAIL says Takes. About half a second later its lights come on, then Untitled and the rest, then the note, **still held**. That is candidate 1. **If the empty page stands until the release, that is candidate 2** | Lights come on and no frame is empty: write the load and the count of frames between the lights and the note. **Lights never come on in 5 s, or the empty page comes with no change of lights: the spring step is wrong**, and this record is to be re-read before any fix |
| **R3 — a note in the key window** | Window 1 shows "B1 loose one", in Read (⌘3). Window 2 in Lenses, not key | No drag. Look at window 2's RAIL. Then ⌘1 in window 1, and look again | RAIL says **Read**, then **Write**: window 2 is wearing window 1's mode. Fault 1 is then not only a word for "nothing" | RAIL says Lenses, or Takes both times: step 9a's second half is wrong |
| **R4 — which act makes window 1 key** | Window 2 key, Lenses. Window 1 back on its book. Record 8 s | Press window 1's first card, move 40 pt inside window 1, **hold still for 3 s** over the same card, release there (its own slot: nothing moves) | Read off the frames: how long after the press window 1's lights come on and RAIL flips. At once: the press does it. About half a second: the resting drag does it | Window 1's lights stay grey for the whole hold: only a crossing moves the key, and step 1 is to be written again |
| **R5 — the other way, and what "settles back" means** | Window 2 key, Lenses. Record 12 s | Press the ⠿ of window 2's first block (about 1110,305), hold 3 s over window 1's page, release on **the page's left gutter** (about 444,600: no target). Wait 3 s. Then click window 2's toolbar band | RAIL flips about half a second after the pointer enters window 1, **stays Takes after the release**, and comes back only with the click | RAIL comes back by itself after the release: something other than the key settles it |
| **R6 — across and straight back** | Window 2 key, Lenses. Record 8 s | Press window 1's card, go about 60 pt into window 2 and come straight back (under 0.3 s inside it), release over window 1's gutter | Window 2's lights never come on and no frame is empty; RAIL says Takes throughout. Passing over is harmless; resting is what does it | An empty page with no rest: the change comes on entering, not after a delay |

**Order of worth if the time is short:** R1, R2, R3, R4, R5, R6. R1 to R3 settle the two faults; R4 to R6 settle the system's half. About 12 minutes. If a minute is left, R2 once more with window 2 in Write (⌘1): "Untitled", a page with no words, and "open tail" in FOOT.

## THE DESIGN: A TRACE, AND THE PINS (nothing written)

**The pins do not need the drag, because the faults do not.** `WindowsTests.swift` already holds the machine: `TwoWindowMountTests.withTwoWindows` stands two real shells over one registry, and `becomeKey` posts AppKit's own notification for a hosted window. A new suite (suggested `OtherWindowFaceTests`) beside it, that harness made shared:

1. **The rail names the mode the window's own note is holding.** Window B shows a two-block note remembered in Lenses; window A shows the Bookcase; A becomes key; read what B's rail lights. Second arm: A shows a note in Read. The rail draws a word and mounts nothing, so it needs an oracle: the lit mode recorded per window in `SidebarGeometry`, by the key its neighbours use (`bodyKey(for: workspace)`). That is a commit of its own, kept on the old tree. PREDICTED red on old: "Takes" in the first arm, "Read" in the second.
2. **A page that has not read its note says nothing of it.** B's note has two blocks and is in Lenses. `TakesEmptyStateDoors.reset()`; A becomes key, then B; wait for B's page. PREDICTED red on old: `TakesEmptyStateDoors.rendered` holds both doors of the empty note's face; it should be empty. The precedent is `TakesPreProjectionFaceTests`, word for word, on the other board. A control keeps the honest case: a note with no blocks still gets its face once it has been read.
3. **The masthead likewise.** The title's words are recorded only when a read lands (`PostDetailOracle.recordTitleShown`), so the first drawing is not seen today; the oracle would record it. PREDICTED red on old: "Untitled" for a note that has a date.

What no pin here can cover is AppKit springing the window; that stays with the walk.

**The trace, only if the walk contradicts the account** (R2's or R4's "not seen" column). DEBUG only, behind `VARIORUM_TRACE_WINDOW_KEY=1`, category `windowkey`, content-free, in a file of its own under `Core/Views/`, one line each at four places: `WindowRegistry.noteKey` (`key window=<n>`, with the mouse button held or not), the fork in `RootView.paneHost` (`pane window=<n> live|read`), `CommandRouter.registerDetail` and `unregisterDetail` (`detail on|off post=<8> mode=<word>`), and the first value of the title's and the board's reads (`read title|slots post=<8> +<ms>` since the page appeared). Read in order they are candidate 1's table with times on it, and the last pair measures the empty page. The first two places are in VX-1397's files.

## WHERE A FIX WOULD LAND

| Fault | The change | File | Whose |
|---|---|---|---|
| 1. The rail | What a window's rail lights becomes a rule: the router's mode when the mounted page is this window's note and this window is key, else the mode that note is holding (`PostDetailView.rememberedMode`, what a split's name line already reads). A pure function, pinned | the rule: beside `PostMode` in `Registry/`, or in `Features/Library/SidebarView.swift` | this run could |
| | …and the one line that passes it | `RootView.swift` (the sidebar's `postMode:`) | **VX-1397's** |
| 2. The empty page, its words | Lenses' empty face waits for `model.loaded`, as Takes' does; the bar's count and Write's "open tail" wait too | `Features/Takes/LensesBoardView.swift`, `TakesBottomBar.swift`; `Features/Editor/CommitBar.swift` | no open effort has changed them; `Features/Takes/` is a STOP in this run's traps, so it needs the orchestrator's word, and VX-1397's proposal would touch these boards if she approves it |
| | The title and the membership chip draw nothing until they have read | `Features/Takes/PostDetailView.swift` (`PostTitleLabel`), `Features/BookView/MembershipChip.swift` with `Core/Views/NoteMembershipModel.swift` | the same |
| 2. The empty page, its cause | A window that is not key keeps its page mounted and only stops being live, so there is nothing to put back. This would also keep her undo, selection and Find | `Workspace/WorkspaceNavigation.swift`, `RootView.swift`, `Workspace/PaneHost.swift`, and every surface that registers | **VX-1397's**, whole |
| The spring | Nothing. It is the system's (INFERRED, step 3), and it is right: the window she rests over is the one she means. Freezing our idea of the key window during a drag would leave ⌘S acting on a window that is no longer in front | none | none |

**What VX-1397 is doing to this code** (its branch at `origin/vx-1397-split-holds-still`, read 2026-12-24): **no app code yet.** Its diff against main is three test files, its records and two ignore lines. Its proposal gives `PaneMount` a third answer, `.waiting`: another pane of the KEY window keeps its page mounted. It leaves windows out by name ("a window that is not key: exactly today's behaviour") and means to pin that, with a ticket for windows later. So as proposed **it fixes neither fault here**, and a later ticket for windows would remove fault 2's cause. Fault 1 needs its own fix under any shape, because the rail reads one app-wide mode; if that proposal ever reaches windows, the rail must still ask per window. Their pin of today's window behaviour (72 pt, no masthead) would not be broken by the changes above.

**Not proposed as fixes, and said so:** nothing here is built or decided. Fault 1's chain is READ from end to end once a window has stopped being key; fault 2's is READ once it is key again. Both still owe a red pin.

## FOR THE ORCHESTRATOR

1. **R1 needs no drag and settles most of the ticket.** If the walk is cut short, it is the row to keep.
2. **Two calls that are hers, if phase B goes ahead.** (a) What a window at rest shows in its mode row: the mode its note is holding (the split's own precedent, and my reading of "per-note mode memory"); or no mode lit. (b) What stands in the masthead for the few hundred milliseconds before it has read: nothing (Takes' precedent, P-1170-1, itself still provisional for her); or the last name shown.
3. **The larger complaint under this ticket is VX-1397's F-5:** clicking between two windows takes a note's page down each time, and her undo, selection and Find with it. If windows get their ticket, VX-1339 belongs beside it.
4. **A sibling, not traced further:** with the other window key, a press on window 2's rail asks the router for a mode while no page of window 2 is mounted. From `CommandRouter.requestMode` it could speak a refusal ("The open note changed — that request no longer applies.") if the press arrives before the page is back. READ in the code, never seen.
5. **VX-1339's title** could say what it takes: "A window that is not in front shows Takes in its mode row, and its note reads Untitled for a moment when it comes back".
6. `notes/plans/vx-1232/batch-4-look-b.md` reports the empty page in E4 only; `E2-held` shows it too. That file is another run's record and is left as it is.
