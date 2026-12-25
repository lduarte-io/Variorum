# VM-296, Unit T — the road out of the capture box, traced

**STATUS: DONE — 2026-12-24. The two roads are traced, her phone's new readings are laid against the code, and the
candidates are ranked with the reading that settles each. The cause of the even wait is SUSPECTED, not shown.**

**Since this was written (the run's second simulator turn, 2026-12-24):** the deciding reading, group F, was made on the
simulator. An Open with the keyboard already put away is fast, and the wait lies in the note's call for the caret while the
box's keyboard leaves: candidate 1's condition and candidate 4's place. The record's §3.12 has the reading. The body below is
kept as the reading it was, so where it calls the cause suspected or candidate 4 nearly ruled out, §3.12 wins.

**In short.**
- An Open that takes 682 ms spends about 10 in the filing, about 600 before the note's screen is built for the last time, and
  at most 83 from there to her words. The keyboard's rise is the 490 or so after that (§6.2).
- Nothing in the app's own code waits that long there. In that stretch the box sends its keyboard away and asks for the note
  in the same moment. The same code with no keyboard on screen takes about 60 ms on the simulator (§6.1).
- When a keyboard changes the shell's size, the whole note screen is built again (TRACED). That is the likeliest source of
  the 4577 editors for 119 opens; how many come from keyboards has not been counted (SUSPECTED, §6.3).
- The reading that decides: the same Open with the keyboard already down (§7.2, group F).

Reading only: no code was changed, nothing was built, run or measured. The run's record is
`vm-296-capture-box-lags.md` (this unit's brief is its §10.4; her phone's table is its §3.9).

---

## 1. Her words

"there's still awful lag on the phone when clicking into the quicknote box and going anywhere". Of the waits offered
at the kickoff she picked three. Two are traced here: **Open, into the note**, and **leaving the box another way**.

## 2. The method

- Read at commit `f28eff646` of this branch. The road's app code is what her phone carries (the record's §3.1), plus
  Unit S's one-line Debug probes, which are empty in Release.
- Paths are relative to `App/Variorum/VariorumMobile/Features/` unless they start with `Shared/` or `Sources/`.
- **TRACED** means the work, the order or the count is shown in code, or follows by arithmetic from a quoted number
  and the code that made it. **SUSPECTED** means plausible from the code, but its size or its behaviour when run needs
  a measurement. **No statement about how long a step takes is TRACED.**
- What SwiftUI and UIKit do inside themselves cannot be read. Where the road goes in there, this file says so.

## 3. Open: from the press to a keyboard she can type on

### 3.1 The road as a numbered sequence

"Main" is the main thread. "Runner" is the one serial line every store write waits in (`Shared/OperationsRunner.swift`);
each write also needs the store's one writer. "Reader" is a separate read connection, which waits for neither.

| # | What runs | Where | Store trips | On screen | Label |
|---|---|---|---|---|---|
| 1 | **The press.** Return arrives as a newline in the box's text; `handleTextChange` sees one inserted newline, writes the old text back and calls `open()`. The `open ↵` door calls `open()` itself. | Main; `Shell/MobileQuickNote.swift` | none | With Return the field can show one extra line until step 7: a write made in the same turn does not reach the field (`restore(_:)`'s own note) | TRACED |
| 2 | `open()` starts both Open spans (`AppTiming.boxOpenPressed`) and starts a task that waits for `file()`. | Main | none | nothing moves | TRACED |
| 3 | `file()` → `mintNow()`. **Only if the note does not exist yet** (Return within about a second of the first character): it is made (`importPost`), then read back (`adopt`). | Runner, then a reader | 1 write + 1 read, or none | nothing moves | TRACED |
| 4 | `flushEveryOpenPost()`: words typed in the last half second are written. | Runner | 1 write if there are such words, else none | nothing moves | TRACED |
| 5 | `savepointOnLeaving()`: one read asks which takes owe a quiet commit; one write makes it if any does. | A reader, then the runner | 1 read + 0 or 1 write | nothing moves | TRACED |
| 6 | `reset()`: the box lets go of the note, **drops the caret** (`setFocused(false)`), empties its text. Then `handOffCount += 1`. The filing is over. | Main | none | see step 8 | TRACED |
| 7 | **In the same turn, with no wait between,** `open()` sets `pendingOpen`. | Main | none | see step 8 | TRACED |
| 8 | **One update of the box's view does both things:** it takes the caret off the field (`focused = false`), and it asks for the note (`onOpen` → the shell's `leavingShelf` → `push(.note(id, focus: true))`, which appends to `shelfPath`). `leavingShelf` also starts a second `file()`, which finds an empty box and does nothing. | Main; the box's `.onChange`s, `Shell/MobileShellView.swift` | none | **The keyboard is told to go down and the page is told to slide in at the same moment.** The box folds to one line over 0.18 s (`MobileShelfView`), the bar leaves | TRACED (the order). What the system does with both at once: not readable |
| 9 | The shell builds the note's screen (`destination(_:in:)` → `MobileWriteScreen.init`): it starts the "Open a note" span and makes seven models, the editor among them. | Main | none | the page begins to arrive, its title and words empty | TRACED |
| 10 | **The keyboard's leaving resizes the shell, and each resize builds the note's screen again** (§3.3). | Main | none | the slide, the keyboard, the folding box | TRACED (that a resize rebuilds). How many times: SUSPECTED |
| 11 | The screen's `.task` begins: it registers with the liveness authority, which finds nothing to flush and reads the note's header (`confirmNoteStillLive`). | Main, waiting on a reader | 1 read | nothing | TRACED |
| 12 | `arrive(focus: true)` → `loadLive()`: the two live observations start, and their first values are the load: the note's words, then its header. Each first value comes from a reader and does not wait for a writer (GRDB's `ValueConcurrentObserver`, its own comment and `asyncStart`). | Main, waiting on readers | 2 reads | nothing | TRACED |
| 13 | `ingest` → `renderFull`: her words go into the text view. `MobileTiming.noteRendered()` asks for the next screen tick, which will end the two "note on screen" spans. | Main | none | nothing yet: the turn has not ended | TRACED |
| 14 | **Still in the same turn,** `arrive` calls `textView.becomeFirstResponder()`. **This is what brings the keyboard back.** | Main | none | nothing yet | TRACED |
| 15 | The turn ends, the frame is drawn, the tick fires: **the words are on screen.** | Main | none | her words, with the caret at their start | TRACED |
| 16 | The keyboard rises; `keyboardDidShow` ends "Open → keyboard up in the note". | the system, then main | none | the keyboard and its bar | TRACED (the mark). The rise's length: the system's |
| 17 | Beside all this: the book door, the tags door and the stack door each read their own few rows. | readers | 3 reads | their marks fill in | TRACED |

**Store trips before the page may move:** when the note already exists, up to three (a write in step 4; a read and a
write in step 5). When it had to be made first, two more (a write and a read in step 3). **After the push:** three reads
on the way to her words, and three beside them. Nothing after the push needs the writer to put her words on screen.

### 3.2 The two questions the brief asks of this road

**Where the keyboard goes down, and what brings it back.** Down: step 6 says the box no longer has the caret, and step 8
takes it. The box always drops the caret before the note asks for it, so on this road the keyboard is always sent away
first and called back later. Back: step 14, `becomeFirstResponder()` in `Write/MobileEditorViewModel.arrive(focus:)`,
which runs only after the note has been read and drawn. TRACED.

**Where the caret is put, and why it lands at the start of her words.** A new text view's selection is at 0.
`renderFull` keeps whatever the caret was before it filled the page (`min(caret.location, storage.length)`, so 0).
`arrive` then moves it only if this session remembers a place for the note (`placeMemory.place(for:)`), and a note just
made in the box has none. Nothing on the road carries over that she was typing at the end. So the keyboard comes back
with the caret before her first letter. TRACED.

### 3.3 The note's screen is built again every time the shell changes size

- The shell lays its three pages out inside a size reader (`MobileShellView.body`, `GeometryReader`). Each page's stack
  is built in there, and with it the rule that turns a route into a screen (`stack(path:owner:root:)` →
  `.navigationDestination` → `destination(_:in:)`). TRACED.
- Nothing above that reader ignores the keyboard, so a keyboard moving changes its size
  (`Shell/MobileKeyboardFloor.swift`'s header states it). TRACED.
- While a note is on the stack, running that code again makes `MobileWriteScreen(…)` again: seven new models, an editor
  counted, the "Open a note" span started again. The screen she sees keeps its first models (`State` keeps its first
  value) and the new ones are thrown away. TRACED for what one rebuild does.
- The keyboard floor adds two writes of its own as the keyboard leaves (`keyboardReading` to nil, inside a 0.25 s
  animation, then `avoidanceSawKeyboard`); its probe withholds new readings while a note shows but always hands on "the
  keyboard is gone". TRACED.
- Whether the system resizes the shell once per keyboard movement or once per frame of it is SUSPECTED to be per frame;
  the reason is in §6.3.

### 3.4 What waits, and what does not

- **Before the push,** the road waits for the store: steps 3 to 5, one after another. If another writer has the store,
  they wait for it with no time limit. While they wait nothing on screen moves, and the keyboard stays up. TRACED.
- **After the push,** the code waits only for three reads. **No sleep, no debounce, no delay and no animation's end is
  waited for by this app's code anywhere between the press and the words.** The road's own clocks are the box's
  one-second mint clock (cancelled in step 3), the half-second autosave (`flushNow` cancels it and writes at once) and
  the editor's two-second idle clock (it starts later). The animations are the box's fold (0.18 s) and the floor's
  (0.25 s); neither is awaited. TRACED by reading every step.
- So if something waits on the keyboard or on the slide, it is inside SwiftUI or UIKit, or it is the main thread being
  busy. That is as far as reading goes.

## 4. Leaving the box another way, while it holds the keyboard

**What every one of these shares:** the box files itself beside the move, never before it. The filing is the same
`file()` as Open's, so the caret is dropped at its end (step 6). TRACED.

| Way out | What runs before the page moves | What runs beside it | The keyboard, the box, the shelf | A timing series |
|---|---|---|---|---|
| **A tab** (`tabSelected` → `selectPage`) | Nothing. The page changes in the turn of the tap, with a 0.32 s spring | `file()`; then the liveness hand-off, which waits for the filing. The Library starts its first page's read as it comes on screen | **The keyboard stays up while the page starts to slide, and goes only when the filing is done.** Then the shell grows and all three pages are built again, in the middle of the slide; the box folds behind it | only "File → box clear" |
| **A swipe** (`bandGesture`) | The finger. Every movement of it runs the size reader's code again, so all three pages are rebuilt as the finger moves, with the keyboard still up and the pages at their short height | On landing, `selectPage` as above. A swipe that springs back files nothing and keeps the caret | The keyboard stays through the whole drag, and leaves after the landing and the filing | only "File → box clear" |
| **A book** (`leavingShelf { push(.book) }`) | Nothing. The push is in the turn of the tap | `file()`; the book's own read | The page slides in with the keyboard still up for as long as the filing takes; then the keyboard leaves under it. While it leaves, each resize builds the book's screen and its model again (`MobileBookView.init`), as §3.3 for a note. The bar stands on a book, so it rides down with the keyboard | only "File → box clear" |
| **Today** (`MobileTodayDoor.open`) | **One write**: the day's entry is found or made and shelved. It waits for the runner and the writer | then the push with `focus: true`, and `file()` beside it | Push first, caret dropped after: the other order from Open. Then §3.1's steps 9 to 16: the keyboard goes and comes back | "File → box clear", and "Open a note → on screen", which starts at the last rebuild (§5) |
| **New Note** (`MobileNewNoteDoor.mint`) | **One write**: the empty note is made | the same as Today | the same as Today | the same as Today |

All of the table is TRACED for order and for what is rebuilt. How any of it feels, and how long it takes, is SUSPECTED.

**What the box does to the shelf's layout on the way out.** `setFocused(false)` turns the shelf's split from "writing" to
"one line" over 0.18 s; the emptied text takes its status row away; the leaving keyboard gives the region its height back,
so the split is worked out again for each new height. On a tab, a swipe or a book this happens on a page that is already
sliding away or covered. TRACED.

**Three things that belong to these ways out and not to Open:**
1. **The keyboard waits for the filing.** The caret is dropped in `reset()`, or at one of the two refusals, never at the
   tap. If the store is busy, the box's keyboard stands over the page she has moved to until the filing ends. TRACED.
2. **A swipe rebuilds the three pages for each movement of the finger**: `bandDrag` is read inside the size reader. This is
   so with or without a keyboard. TRACED; its cost SUSPECTED.
3. **Today and New Note wait for a write before anything moves**, and then take Open's whole second half. If Open's wait
   comes from sending the keyboard away and calling it back, these two should show it too. SUSPECTED.

Nothing else on these roads waits: no sleep, no debounce, no animation's end. TRACED.

## 5. The four series, laid against the steps

Every mark's meaning is in `Shared/AppTiming.swift`; the step numbers are §3.1's. TRACED.

| Series (the readout's words) | Begins | Ends | Covers | Watch for |
|---|---|---|---|---|
| `boxFile` (File → box clear) | `file()` starts: the head of step 3 | `file()` returns, a note filed: the end of step 6 | Steps 3 to 6. Also every other way out that files something (§4), and leaving the app | It has **no time limit**: a filing cut in two by the app's sleep is recorded whole (§6.4). An empty box or a refusal records nothing |
| `boxOpenToNote` (Open → note on screen) | `open()`: step 2 | the screen tick after the first drawing: step 15 | Steps 2 to 15, the filing and the caret call of step 14 included | Dropped after 30 s. A second press starts it again and then, the box being empty, cancels it: **an Open pressed twice leaves no reading** |
| `boxOpenToKeyboard` (Open → keyboard up in the note) | step 2 | `keyboardDidShow`: step 16 | Steps 2 to 16 | The same |
| `noteOpenToScreen` (Open a note → on screen) | **the last time the note's screen was built** before the words showed: step 9, or the last of step 10's rebuilds | step 15 | Only the stretch from that last rebuild to the words | **It is not the whole of an open** whenever something rebuilt the screen on the way. It starts at no press, on any road |

**No series sees:** the time from the finger to step 1; the time from the end of the filing to the last rebuild, except as
what is left when the others are taken away; the keyboard's leaving; anything at all about a tab, a swipe or a book except
the filing; and, for Today and New Note, the press.

**So "682 against 34" does not compare two like things.** The first starts at her press. The second starts at the last
rebuild of the screen, which on a road with a moving keyboard may be long after the push.

## 6. Her phone's new readings, laid against the code

The lines, as given (her phone's own table, copied 2026-12-24 from the build her phone carries, a8c0a49ad, collecting
since Nov 28):

- File → box clear: n 63, median 9.6 ms, range 3.4–31061 ms.
- Open → note on screen: n 50, median 682 ms, range 69–4470 ms, last 691 ms.
- Open → keyboard up in the note: n 51, median 1169 ms, range 716–3144 ms.
- Open a note → on screen (any road): n 96, median 34 ms, range 3.9–83 ms.
- Leave a note → saved: n 78, median 16 ms, range 1.3–23398 ms.
- The build before it (since Nov 25): Open → note on screen n 7, median 669 ms, range 86–993 ms; Open → keyboard up n 7,
  median 1162 ms.
- Totals on today's build: Notes opened 119; Editors built 4577; "Restarted before they ended: 4445".

A range shows only the one fastest and the one slowest. So the table proves at least one fast Open on each build (69 ms
and 86 ms), and not how many there were. The readout keeps the last 64 of a series; its medians and ranges are over those.

### 6.1 A fast Open and a slow one: what can differ in the code

| What can differ | What it changes on the road | Could it be the 600 ms? |
|---|---|---|
| **Whether the keyboard is up when she presses** | With the keyboard down there is nothing to send away: step 8 only pushes, and step 10 has no leaving keyboard, so the screen is built once. With it up, step 8 asks for both at once, and the shell resizes under the arriving page | **The only difference found that touches the stretch where the time is** (§6.2). TRACED that the roads differ; SUSPECTED that this is the 600 ms |
| Return or the open door | Return needs the caret, so with the phone's own keyboard it is always the keyboard-up road. The door can be pressed in either state | Not by itself; it decides which states are possible. TRACED |
| Whether the note exists yet (step 3) | One more write and one more read | No: both are inside the filing, whose median is 9.6 ms |
| Whether words are still unwritten (step 4), or a quiet commit is owed (step 5) | One write each | No: the same |
| A second press during the wait | Restarts both Open spans, then cancels them | No: it removes readings, it does not shorten them. (It can shorten one only if the first filing was still running: §9, 1) |

**How the box can hold text with the keyboard down.** The box is built for it: on losing the caret it folds to one line,
keeps its text and keeps the `open ↵` door (`MobileQuickNoteBox`'s own comment). The ways in, by the code:
(1) a filing that was refused drops the caret and keeps the text (TRACED); (2) the Settings gear, the wing list and
"+ new book" open a sheet over the shelf without filing the box (TRACED), and a sheet can take the caret away (SUSPECTED);
(3) scrolling the book list, which SwiftUI by default lets put a keyboard away, and nothing in this app says otherwise
(SUSPECTED); (4) a hardware keyboard (no keyboard on screen at all).

**Evidence from the simulator, already on record.** The speed suite opens a note from the box through the real shell, with
**no caret in the box and no keyboard on screen**. It read 58.08 ms and, after that run's fixes, 61.57 and 64.90 ms (medians,
a Debug build, `vm-64-timing-and-lags.md` §5). That is the whole of steps 2 to 15, the caret call of step 14 included. So
the same code with the keyboard taken out has no 600 ms in it on the simulator, and her phone's fast Opens (69 and 86 ms)
look like that road. TRACED for what the test does; SUSPECTED for the likeness.

**The reading that tells the cases apart:** the same note opened by the open door twice, once with the keyboard up and once
with it down (§7.2, groups D to F). If the keyboard-down Open is under about 100 ms and the keyboard-up one near 680, the
keyboard is the difference.

### 6.2 The words at 682 ms, the keyboard at 1169 ms

| Stretch | Steps | How long, from the table | Label |
|---|---|---|---|
| Press → filing done | 2–6 | about 10 ms (median 9.6) | the series' own |
| Filing done → the note's screen built for the last time | 7–10 | **about 600 ms** | by subtraction, below |
| Last build → her words on screen | the end of 10–15 | at most 83 ms (median 34) | the series' own |
| Her words → the keyboard up | 16 | about 490 ms (1169 less 682) | the difference of two medians |

**Why the middle stretch is where the time is.** Every first drawing of a note ends both series it can end, so each of the
50 box Opens is also one of the 96 "any road" readings. That leaves 46 from other roads. The last 64 of the 96 therefore
hold at least 18 box Opens, and the newest box Open is one of them. The newest took 691 ms from the press. Its other
reading, last build to words, is somewhere in 3.9–83 ms. **So in that Open at least 608 ms had gone by before the screen
was built for the last time, and all of the reading, drawing and caret call fitted in the 83 ms after.** TRACED (arithmetic
on the quoted lines and the marks' code).

What this does **not** say: that nothing was built until then. The screen may have been built at once and then built again
and again for 600 ms, each time starting the shorter span over.

**The last stretch is about one keyboard rise.** The box's own "caret → keyboard up" has a median of 456 ms on this build
(the record's §3.9). From her words to the note's keyboard is about 490. So the second half of the wait is the rise itself,
begun at step 14. SUSPECTED, as a likeness of two numbers.

**One more clue, weak but worth its line.** No Open on this build had its keyboard up before 716 ms. If the 69 ms Open also
has its keyboard reading in the table, its keyboard came at least 647 ms after its words, longer than the 490 of the slow
ones. That would fit a system that will not raise a keyboard until the arriving page has finished sliding. And then, in the
slow Opens, the page had already finished sliding when her words were drawn: **the page would come in empty and the words
would follow.** SUSPECTED: it rests on pairing readings the table does not pair. A video settles it at a glance.

### 6.3 Editors built 4577, notes opened 119, spans restarted 4445

- **Where an editor's view model is built: one place.** `MobileWriteScreen.init` (`Write/MobileWriteView.swift`), and that
  screen is made in one place, the shell's `destination(_:in:)`. The model's own `init` counts "Editors built". TRACED.
- **Where the open span starts over: the same `init`,** one line above (`AppTiming.noteRequested()`). TRACED.
- **So one explains the other.** Each build starts the span again; it counts as a restart unless no span was open. A span
  closes when a note's words show (96 times here) or a launch starts fresh. 4577 less 4445 is 132, which is 96 and a few
  dozen. TRACED for the code; the fit is close, not exact, because the restart count also takes in the other spans.
- **How many per open:** 4577 over 119 is 38. "Notes opened" counts every time a note's screen starts its task, a return to
  it included, so for each first opening the number is higher: 4577 over 96 is 48.
- **What it is not.** On the simulator with no keyboard, one open builds one editor, by the box's road and by a Library
  row; the speed suite asserts it. So the extra builds need something that suite does not have. TRACED.
- **What rebuilds the screen, by the code:** a change of anything the shell reads while a note is on the stack. That is the
  shell's size (the keyboard), the two keyboard-floor writes, the page or a path, a Settings or wing sheet, the look, light
  or dark, and the app going active or inactive. None of these happens per letter typed. TRACED.
- **Does any of it fall on the Open road? Yes.** The box's keyboard leaves after the note is on the stack (step 8), and the
  note's keyboard rises while it is there (step 16). The first resizes the shell: the shell's size is what lifts the box
  and the bar over a keyboard. TRACED. The second follows from the same code, but is SUSPECTED until someone counts it.
  The count for one Open is SUSPECTED too. Dozens per open is what a resize for every frame gives: a movement of about
  0.45 s is about 27 frames at 60 a second, and an Open has two such movements, with a third when the keyboard goes. A
  resize once per movement would give fewer than ten.
- The older record closed the "twin editor" suspicion as hollow, on runs with no keyboard. Her phone says otherwise with
  one. The guard that asserts one build per open cannot see this.

**What a rebuild costs is not known, and is not claimed here as the cause of the wait.** Each one makes the shell's three
pages' values and the note's seven models again, on the main thread.

### 6.4 The two readings above twenty seconds

A filing of 31061 ms and a leaving of 23398 ms. **Neither is shown to be lag. Neither is shown not to be.** What in the code
could leave the span open so long:

1. **The app's sleep.** Both are "token" spans, which have no time limit (`TimingRecorder.finish` records whatever has gone
   by), and the clock keeps counting while the phone sleeps (`TimingClock.now`). The Open spans drop anything over 30 s;
   these do not. TRACED.
   - *The filing:* leaving the app files the box (`performBackgroundFlush`). If iOS stops the app before the filing ends,
     it ends when she comes back. SUSPECTED.
   - *The leaving:* under the lock, leaving the app takes the whole screen down (`AppBootstrap.lockOnNewRoad`), so an open
     note's leaving starts at the very end of the background time, as a plain task with no hold on that time of its own
     (`MobileWriteScreen.onDisappear`). It is likely to be cut by the sleep and finish at the next return. TRACED that this
     road exists; SUSPECTED that it made this reading.
2. **A real wait on the store.** Both spans wait for the serial runner and the one writer, with no limit. A sync round saves
   everything it pulled in one write (`SyncEngine`, "in one `applyingRemote` transaction"), so a filing that meets a long
   save waits for all of it. TRACED that the wait can happen; SUSPECTED that it did.

**What would tell them apart.** After a Reset: type in the box, leave the app for a minute, come back, Copy. If "File → box
clear" now reads about a minute, the mark crosses the sleep. The same with a note open for "Leave a note → saved". For the
second cause: the "Sync round" line's range in the same table. If no round ever took twenty seconds, a sync save did not
hold these. **If it was the second cause, she would have seen it as follows:** on Open, nothing moves until the filing ends;
on a tab or a book, the box's keyboard stands over the next page for all that time (§3.4, §4).

## 7. What could wait so long and so evenly: the candidates, ranked

What a candidate must explain: about 600 ms, nearly the same on three builds (659, 669 and 682 ms, the first of them older
than the keyboard floor); in the stretch after the filing and before the screen's last build; missing from her fastest Opens,
from the simulator with no keyboard, and from opens by a list. (For the list, as far as its series can see: with no keyboard
one open is one build, so that series runs from the push itself.)

### 7.1 The ranking

**1. The words wait for the box's keyboard to leave, or for the page's slide, because the box sends the keyboard away in the
same moment it asks for the note.** SUSPECTED as the cause; TRACED as the order (steps 6 to 8).
- *For it:* it is the only thing found that is present in the slow roads and absent from all three fast ones, and a system
  animation is what an even time looks like. The code itself waits for no animation (§3.4), so the waiting would be inside
  SwiftUI's push or its start of the arriving screen's task.
- *Two shapes:* (a) the page slides in at once, empty, and its task or its first drawing comes late; (b) the page itself does
  not start to come until the keyboard has gone. The 716 ms clue leans to (a).
- *Confirms:* an Open with the keyboard already down is fast (group F); on video, words arriving when the keyboard's leaving
  or the slide ends. *Refutes:* group F is as slow as D.
- *A cure would live in* the box's own files (when the caret is dropped, against when the note is asked for), and in the
  shell and `Write/` if the arriving screen must take the keyboard over. The second half is the editor's edge.

**2. The main thread is held in the turn that drops the caret and pushes.** SUSPECTED.
- *For it:* step 8 goes into UIKit twice in one turn, to end the field's typing and to start the push. One long call there,
  then everything else at its normal speed (34 ms), gives the same table. It would also be even if the hold is a fixed wait
  inside the system's keyboard code.
- *Against it:* if the page only began to slide after the hold, the note's keyboard should come as late after the words as it
  does in a fast Open; the table's 490 is shorter (the weak clue of §6.2).
- *Confirms:* on video, nothing of the app moves for half a second after the press, then all of it at once; under Unit S's
  probe, no rebuild (`shellPages`) between the press and about 600 ms. *Refutes:* rebuilds spread through the wait, or the page
  moving early.
- *A cure would live in* the box's own files, if the order or the moment of the drop is what makes it long; otherwise it is
  the system's.

**3. The rebuilds themselves keep the main thread busy** while the keyboard leaves, so each step of the arrival waits its turn
behind one. SUSPECTED.
- *For it:* her phone really does build the screen dozens of times per open; the phone's build carries coverage counters,
  which add to the cost of all code (the record's §3.8).
- *Against it as the whole answer:* the arrival comes back to the main thread only about four times between the push and the
  words (steps 11 to 13). To make 600 ms of that, each turn would have to wait about 150 ms, and rebuilds that slow would be
  few, not dozens. More likely it adds to 1 than stands alone.
- *Confirms:* dropped frames in the slide; many rebuilds inside the wait under the probe, each a long way after the last.
  *Refutes:* few rebuilds, or a smooth slide.
- *A cure would live in* the shell (the note's screen is made inside the size reader) and in `Write/` (seven models made in
  the screen's `init`). Both are the editor's edge.

**4. The note's caret call holds back its own words.** Nearly ruled out as the 600 ms.
- Step 14 runs in the same turn as step 13, so the words cannot show until `becomeFirstResponder()` returns, and both "note on
  screen" series include it. TRACED. Opens from a list never do this (`focus: false`), so it is a true difference between the
  two roads.
- But in the newest Open the whole stretch from the last build, this call included, was at most 83 ms (§6.2). It can be more
  only if the call itself made the shell resize near its end, which starts the span over. SUSPECTED, unlikely.
- *Confirms:* group C well above group A. *A cure would live in* `Write/` (`arrive`), the editor's.

**5. The filing, and the store reads on arrival.** Ruled out as the even wait: the filing's median is 9.6 ms, and the arrival's
last reads fit inside the last 83 ms. The filing is still the likeliest maker of the rare very long Opens (range to 4470 ms),
since it is the one part with an unlimited wait. SUSPECTED for those.

**6. A timer of the app's own.** Ruled out: there is none on the road (§3.4). TRACED.

### 7.2 The readings that would settle it

**At her phone,** Reset before each group and Copy after it, five of each, about ten seconds between. A video of the screen
over groups A, D and F is worth more than all the numbers.

| Group | What to do | Caret asked for in the note? | Keyboard up at the press? | What it answers |
|---|---|---|---|---|
| A | Open a note from a Library row | no | no | The plain open; its "Editors built" should be one a note |
| B | Search the Library, open a hit with the keyboard up | no | yes | Is it the keyboard's leaving, whoever sends it away? |
| C | New Note from the Bookcase, the box not touched | yes | no | Is it the caret call (candidate 4)? |
| D | The box, Return | yes | yes | The slow road |
| E | The box, the open door, keyboard up | yes | yes | Return against the door |
| F | The box with text, the keyboard put away first, then the open door | yes | no | **The deciding one for candidate 1** |
| G | New Note from the Bookcase while the box holds the keyboard | yes | yes | The other order: the push first, the caret dropped after |

- For D, E and F read "Open → note on screen". For A, B, C and G there is no press mark (§5): read the video from the tap,
  and "Editors built" against "Notes opened" for all seven.
- F needs a way to put the keyboard away with text still in the box. By the code the Settings gear, opened and closed, does
  not file the box; whether the keyboard is then down has to be seen.
- C, D, E, F and G make notes. They go to the Trash after.

**On video, frame by frame, for one slow Open:** when the keyboard starts down; when the page starts to slide; whether the
page comes in with her words or empty; when the keyboard starts up. Page early and empty is candidate 1(a). Keyboard first,
page after, words with it is 1(b). Nothing for half a second is candidate 2. A stuttering slide is candidate 3.

**Without her phone,** Unit S's instrument is built for most of this (not yet run when this was written). Its UI test is
made to raise a real software keyboard, and its probe times every run of the code that rebuilds the note's screen
(`shellPages`). One Open pressed under it would show how many rebuilds an Open sets off and when they fall. Its counts and
its order can be trusted; its times are never her phone's. The probe does not yet carry the Open spans.

## 8. What the older trace says that is no longer true

The older trace is `notes/plans/vm-44/audit/F-performance-trace.md`, read at an earlier tree. Its line numbers have all
moved. What changed on these roads:

| It says | Today | By |
|---|---|---|
| §2 B: leaving's quiet commit is one write that reads every take | A read first, and a write only for the takes that owe one | `Shared/AppSession.savepointOnLeaving` (VM-71) |
| §2 C: the note is appended to the shelf's path | Through the one push door, which opens nothing if she has moved to another page meanwhile, and says so | `Shell/MobileShellView.push(_:in:)` (VM-256) |
| §2 D and suspect 2C: the note is read twice, its chrome laid out more than once, the chips read every book and every tag | One read, the chrome once, each door reads its own note's rows | `Write/MobileEditorViewModel.loadLive`, `ingest`; `refreshChip` (VM-69) |
| §2: 8 to 11 store trips around one hand-off | Up to 3 before the push when the note exists (2 more when it does not), 3 to the words, 3 beside them | §3.1 |
| Suspect 2D: a thrown-away editor's hold on the note is never given back | It is, when the model is freed, and at the leaving | `isolated deinit`, `releaseAutosaveHold` (VM-70) |
| Suspect 2D: whether twins are built is open; the run after it closed it as hollow | On her phone about 38 are built per open; with no keyboard, one | §6.3 |
| §10, lag 2, first cause: the store work before the push | Its median is 9.6 ms. It is not the even wait. It is still the only part with no limit | §6.2, §6.4 |
| §10, lag 2, second cause: the keyboard down then up, four motions at once | Stands, and moves to first | §7 |
| §7 and suspect 1E: typing in the box wakes the hidden Library twice for each save | The Library holds its lists only while it is on screen | `libraryOnScreen(width:)` (VM-68) |
| §4: up to three editors open at once behind the pages | The page she leaves goes back to its root, which closes its note | `selectPage` (VM-256) |

**Still true, checked again:** the caret at the start of her words (2F); the caret dropped before the note is asked for; the
box staying with the first library session it was given, across a lock and an unlock (`bind(session:)` sets it only when it
is empty; that is VM-107's). **Not checked again:** the note's redraw about three seconds after a filing, set off by a sync
round (2E). It comes after the words and the keyboard, so it is not in either Open number.

## 9. Side findings, for other readers

1. **Two presses inside one filing would open the note twice.** `open()` and `file()` do not check for a filing already
   running. A second Return while the first filing waits on the store files the same note again and asks for it again, so it
   would be pushed twice. It needs a filing slow enough to press twice in, which her table shows can happen (31061 ms).
   TRACED by reading; never seen or run. The box's own files.
2. **Every thrown-away editor leaves two dead listeners behind.** `MobileEditorViewModel.init` registers with the note's save
   coordinator (`autosave.observe`). When a spare editor is freed it gives back its hold but not that registration. The
   coordinator keeps them until the note is left, and each save walks them all. With dozens built per open, the list grows by
   dozens. TRACED for the growth; its cost SUSPECTED small. The editor's files.
3. **A book's page has the same habit as the note's**: `MobileBookView.init` makes its model, inside the same rebuilt code.
   TRACED. The shell and the book's files.
4. **`MobileKeyboardFloorProbe`'s comment says a note's keyboard never re-renders the shell.** That holds for the probe's own
   readings. The shell's change of size under the same keyboard is another road to the same rebuild (§6.3).
5. **The readout's "Open a note → on screen" can look better than the open was**, since every rebuild starts it over. Its
   3.9 ms floor is a sign of that: three store reads are not likely to fit in it. SUSPECTED.
6. **An Open she presses twice, because nothing is moving, leaves no reading** (§5). So the Open series may leave out some of
   the worst ones. TRACED for the mechanism.
7. **The Keychain read on a filing (VM-233) sits in step 3.** Each new row made there is stamped with its owner, and the stamp
   reads the Keychain each time (`Operations.currentOwnerID` → the closure `AppBootstrap` installs), inside the write. So it
   falls on Open only when Return comes before the note exists; otherwise the box paid it a second after she began typing.
   Either way it is inside "File → box clear", or before it, and not in the 600 ms. TRACED; its cost SUSPECTED.

## 10. What reading could not settle

1. **What the 600 ms is.** Reading shows where it is not: not the filing, not the store reads, not a timer of the app's, not
   (nearly surely) the note's caret call. What is left happens inside SwiftUI and UIKit when one update both sends a keyboard
   away and pushes a page over it. Group F, one video, or Unit S's probe on one Open would settle it (§7.2).
2. **Whether the page comes in empty with the words after it,** or late with the words on it.
3. **How many rebuilds one Open sets off, and what one costs on her phone.**
4. **Whether her fast Opens were the keyboard-down ones.** The code says such a state exists and that it takes the short road.
   The table does not say which state each Open was in.
5. **Whether the two readings above twenty seconds were the phone asleep or a wait on the store** (§6.4 says how to tell).
6. **Which of the other ways out feels slow to her, and in what way.** Three of the five have no number but the filing's; the
   other two, Today and New Note, have none that starts at the press (§4).

**No separate cause was found for leaving another way.** Each shares Open's: a keyboard leaving under a moving page, on a
shell that rebuilds as it resizes. What is their own is in §4's three points: the keyboard stays until the filing ends, a
swipe rebuilds for each movement of the finger, and Today and New Note write before they move.
