# VM-296, Unit T — the road out of the capture box, traced

**STATUS: OPEN — 2026-12-24. Landed: §1 to §4 (her words, the method, the Open road, the other ways out). Coming: the
series laid against the steps, the new readings, the ranked candidates, what the older trace has wrong, side
findings.**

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
