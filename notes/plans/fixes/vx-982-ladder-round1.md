# VX-982 — ladder round 1 (cold review, `opus-reviewer`, R-982-5)

The diff: `origin/main...HEAD` in `~/dev/variorum-vx-982` (branch `vx-982-editor-take-panel-fixes`, tip `b7bc73219`), read against the run record `notes/plans/fixes/vx-982-editor-take-panel-fixes.md`. Read-only review; nothing edited but this file, nothing committed.

**Scope note, said first.** The diff is editor-seam class by the record's own R-982-1 (`Surface/PaneTextAuthority.swift`, `Surface/OutsideWriteConfirmation.swift`, the autosave flush doors, the take panel). No `Sources/VariorumCore/Sync/`, no custody or keychain code, no schema, no `App/Variorum/Shared/` line, no core source (the one core file is a test, `Tests/VariorumCoreTests/RedoStackTests.swift`), no default's meaning. Opus reviews this round under the author's own waiver R-982-5 (KICKOFF), so it is not re-spawned as `fable-reviewer`.

**Not verifiable here, said second.** Batch 4's hosted pins (VX-1181, VX-1175, VX-967) have NOT run (LIVE STATUS row 5b: window 4 pending), and the acceptance walk (row 7) has not run. Those three pieces are reviewed by reading only; every red-on-old claim for them is the implementer's trace. `swift test --filter RedoStackTests` run here, headless: "Test run with 27 tests in 2 suites passed".

## Findings (severity-ranked)

### R1-M1 · MAJOR · `Core/Views/WriteTakesPanel.swift` (`handleRouted`, the `.exportBlock` and `.adjacentBlock` arms) · `Registry/ShellActions.swift` (`exportCaretBlock`, `jumpToAdjacentBlock`) · `Registry/CommandRouter.swift:839-847` (`dispatch`)

**What.** The routed-first doors built for VX-320 and VX-334 read a take panel that is not in the window she is working in. The book Index's take panel outlives its window losing key, its routed handler stays on the app-wide LIFO stack, and File ▸ Export Block pressed in ANOTHER window falls through Write's `return false` to that panel, which claims it and exports the panel's block — a block of a different note — instead of the caret block she is in. Before this diff the door read `editingOrActive` directly and exported her caret block.

**Mechanism (traced by reading; the precondition is the one the batch 3b record's Q-3b-1 raised "by reading only (not verified)" and A-982-9 answered for the palette offer alone).**
1. `RootView.swift:1493` mounts `BookView(…, paneFocused: live)` in live AND read-cheap panes alike (its doc: "a BOOK through its own focus authority"); a pane going read-cheap changes an input, never the view's identity. `BookView.swift:568-589` (`onChange(of: paneFocused)`) does not touch the Index's `@State takesSheet` (`BookIndexView.swift:515`, presented at `:745`). So with window A showing a book in Index with a block's take panel up, A resigning key leaves the panel presented: its `.onDisappear` (`WriteTakesPanel.swift:302-310`) does not run, its handler stays registered, its attachment stays.
2. She works in window B (a note-only window opened earlier, or a second full window) with Write live: B's `EditorView` registers its handler LATER, so it is above A's panel on the stack.
3. File ▸ Export Block as Markdown… is enabled in B (`.exportCaretBlock` is `writeEditor` only). `ShellActions.exportCaretBlock` → `router.dispatch(.exportBlock, speakingWhenUnhandled: false)` → `handlers.reversed()`: B's `EditorView` answers `false` by design (`EditorView.swift:427-431`) → the walk continues → A's Index panel answers `.exportBlock` → `ShellActions.exportBlock(session:, postID: <A's panel note>, blockID: <A's panel block>)` → the save panel defaults to A's block's handle and the file holds A's block. B's caret block is never exported.
4. Same fall-through for ⌃⌘↑/↓: `jumpToAdjacentBlock` dispatches `.adjacentBlock` first, and A's panel consumes it with its grey line; and in B the registry now greys the pair outright, because `outsideWritesTakesPanel` reads the app-wide `writeTakesPanelAttached` (`CapabilityRegistry.swift`, the two new wraps) — B's block jumps are dead while A's Index panel stands. Before this diff both worked in B.

The root (a lingering Index panel's handler and grey fact leaking across windows) predates this run (VX-154's machinery); this diff adds the first instances whose outcome is wrong DATA (the wrong block written to a file) rather than a misdirected refusal.

**Red-on-old pin.** Hosted, the `withPanel` harness: attach the panel with `router.activeWindowID = { panelWindow }`, then set `router.activeWindowID = { otherWindow }` (the panel's window no longer active) and call `ShellActions(…).exportCaretBlock()` (or `router.dispatch(.exportBlock, speakingWhenUnhandled: false)`) → expect the panel NOT to claim (`false`, no file at the `exportTo:` URL). Red today: the panel claims and writes its block. A twin for `.adjacentBlock`. The precondition (the Index's panel staying up and registered after its window resigns key) is also one walk row: a note window open beside the main window, the main window's book in Index with a block's panel up from its ⑂ badge, click into the note window's Write, File ▸ Export Block as Markdown… → the save panel's default name and the file say which block was taken.

**Proposed fix.** Narrow, in this run: the panel answers `.exportBlock` and `.adjacentBlock` only while its attachment's window is the active one (the window stamp A-982-9 already records at attach — compare it with `activeWindowID()` in the arm; otherwise `return false`), and the block-jump wrap reads the same scoping (or the pair keeps today's `writeEditor` rule and relies on the scoped dispatch). Ticket the class: every routed arm of a take panel left up in a non-key window, and the app-wide `writeTakesPanelAttached` grey, for the architect (closing the Index's sheet when its pane stops being live is the other road, and new behavior — hers).

### R1-m1 · MINOR · `Registry/PaletteOverPanel.swift` (`PaletteAdoption.adopt`, the `.alreadyUp` arm) · `RootView.swift` (the sidebar field's `inert:`) · `Registry/CommandRouter.swift` (`paletteOverWriteTakesPanel`)

**What.** `paletteOverWriteTakesPanel` is one app-wide fact, read as if it were the asking window's. With a ⌘K palette up over the book Index's panel in window A, ⌘K in window B does nothing (`adopt` returns `.alreadyUp` for B, whose own `paletteOpen` is false), and B's sidebar search field is `inert`. Before this diff B's ⌘K opened B's palette (the flag was per window). The batch 3b self-assessment's "unreachable in practice: clicking B's field makes B key, which unmounts A's live surface and with it the panel and its palette" holds for Write's host only — the Index host survives key loss (R1-M1, step 1).

**Mechanism.** A key, Index panel up, ⌘K → `.overPanel`, the fact set (`presentPaletteOverWriteTakesPanel`). She clicks window B (A's palette sheet stays up — sheets are per window), ⌘K → `RootView.adoptPaletteRequest()` → `adopt(router:, window: B, rootPaletteOpen: false)` → `router.paletteOverWriteTakesPanel == true` → `.alreadyUp` → nothing opens.

**Red-on-old pin.** Router-level, beside `onePresenterDecidedOnceAtTheRequestFromTheRoutersState`: attach a presenter stamped `here`, `adopt(here)` → `.overPanel`, then `adopt(elsewhere)` WHILE it is up → expect `.root`. Red today (`.alreadyUp`). (The existing pin asks `elsewhere` only after the dismissal, so it cannot see this.)

**Proposed fix.** Keep the presenting attachment's window with `paletteShownBy`; `adopt`'s `.alreadyUp` and the field's `inert` read "a palette is up over a panel in THIS window" (e.g. `paletteOverWriteTakesPanel(inWindow:)`).

### R1-m2 · MINOR · `RootView.swift` (`adoptPaletteRequest`) · `Core/Views/WriteTakesPanel.swift` (`takePalette`) · `App/Variorum/VariorumTests/WriteTakesPanelRoutedTests.swift:929-952` (pin 8) and `:664-678` (`offerPalette`)

**What.** A-982-10's decline has a follow-on the ruling's bundle line does not say and the pin cannot see. ⌘K pressed while History (or comments, the label, the tray) is over the panel → the panel declines → `.root` → `RootView` sets `paletteOpen = true` and the window's sheet queues behind the panel. When History closes, the panel is bare, but every later ⌘K reads `adopt(rootPaletteOpen: true)` → `.alreadyUp` → nothing: R-982-3 ("The palette shows on top of the take panel") fails for the rest of the panel's life, and the queued palette appears over Write when she closes the panel.

**Test fidelity.** Pin 8 (`aPanelPresentingItsOwnSheetDeclinesAndTheWindowOpensItsOwn`) asserts `.overPanel` after History closes, but its helper `offerPalette` always passes `rootPaletteOpen: false` — so its second half proves a state the app cannot be in after its first half (the root's flag would be true). The pin's "RED ON OLD … with its own sheet gone, the panel presents the palette" describes a sequence the app never runs.

**Disposition proposed.** Product consequence → HER BUNDLE beside A-982-10's line (options: (a) as built, said plainly — one ⌘K over a panel's own sheet holds ⌘K until the panel closes; (b) on decline the window opens nothing, so a later ⌘K over the bare panel opens over it; (c) the panel holds the offer and presents once its own sheet has gone). Whatever she picks, pin 8 carries the root's flag across its two halves (red today under (b)/(c): the second offer is `.alreadyUp`).

### R1-m3 · MINOR · `Features/Readings/BookStateDoors.swift` (`landMembersTyping`, the inline SQL and its doc)

**What.** The member read is not "the set both acts walk", as its doc says. The core's own reads for those acts — `Operations.liveMemberPostIDs` (`Sources/VariorumCore/Operations/Operations+Seal.swift:110-121`, what `sealReading` walks) and `deleteReadingWithNotes`' member read (`Operations+Reading.swift:492-501`) — join `container c ON c.id = rp.post_id AND c.deleted_at IS NULL AND c.kind = 'post'`; the app's copy drops the join. This is the drift A-982-7 named ("a second membership predicate drifts from the core's own"), kept by the escape.

**Mechanism (reachability SPECULATIVE).** A live `reading_post` row whose container is tombstoned is outside the core's set and inside the app's. Normal deletion cascades the membership, so the state needs an out-of-order apply; if it exists and that dead note's coordinator still holds a refused, kept write, the book's Seal or Own refuses with "Unsaved changes couldn't be written — resolve that first, then retry." over a note she cannot reach.

**Pin.** A membership live over a tombstoned container (written directly), a dirty refused coordinator for that post, `perform(.sealBook)` → expect landed; red today (refused). Hollow unless the state is reachable — say so if it is judged unreachable, and fix the doc either way.

**Proposed fix.** Copy the join (one line), so the doc's claim is true; or say in the doc that the set is the membership rows, not the acts' set.

### R1-m4 · MINOR · `Features/Readings/BookStateDoors.swift` (`perform`, `case .deleteBook where alternate:` → `deleteReadingWithNotes`) — an unswept cell, not a regression

**What.** The owned book's second delete choice tombstones every member note with no flush — the freeze-or-remove class this run swept (VX-324's Delete take: the guarded autosave refuses the dead take, the bytes are kept pending and stranded, and the restore returns the rows without them), one case below the guard this run added at the head of the same `do` block. `NoteDeletion` lands each note's typing first for exactly this reason (`Features/Library/NoteDeletion.swift:213-215`). Neither batch 2's sweep (the `lockPost`/`sealReading` roads) nor batch 4's (`setReadingOwned`) reached it, and the record does not list it.

**Mechanism.** A member note's typing pending in its coordinator (the note open in another window, or the confirm pressed inside the debounce) → "delete the book and its notes" → `tombstoneNoteFamily` → the cascade tombstones the takes → her autosave → `liveVariant` throws `variantNotFound` → keep-pending → `restoreReading` returns the note without her last words.

**Pin.** The `BookSealFlushFirstTests` harness: a member's typing pending, `perform(.deleteBook, readingID:, alternate: true)`, then `restoreReading` → the member's row holds her words. Red today by trace.

**Proposed disposition.** Ticket it for the orchestrator's triage (VX numbering is the orchestrator's), or fold `.deleteBook` with `alternate` into the flush-first guard with `NoteDeletion`'s posture (not consulted — a delete is reversible by Put back, but only of what landed).

### R1-n1 · NIT · comment rule (VX-1141: "at most one pointer")

`Registry/PaletteOverPanel.swift`'s header cites three ruling ids and a path; `RootView.adoptPaletteRequest`'s doc three ids; `CommandRouter.presentPaletteOverWriteTakesPanel`'s doc two; the panel's `// MARK: - ⌘K over the panel (A-982-8 · A-982-10)` two. One pointer each (the record path, or the one ruling the sentence states).

### R1-n2 · NIT · `Features/History/HistoryWords.swift` (`BlockHistoryPath.doorHelp`'s doc)

"on every face that draws it (both bars, the take panel's header)" is a caller inventory no pin derives (comment rule). Say what it is (the history door's hover), not who reads it.

### R1-n3 · NIT · `Features/Takes/TakesViewModel.swift:3711` (`flushPendingText`)

This run makes `flushPendingText` the refusal road of four more doors (Lock, Archive, Delete take, the boards' Seal) while it still speaks the sentence as a literal; `OpsRefusalCopy.unsavedChanges`'s own doc names the Mac's literal copies as owed "a one-line forward at its next touch", and `BookStateDoors` in this same run reads the home. One line: `refuse(OpsRefusalCopy.unsavedChanges)`.

## Clean bill (checked and found solid)

- **VX-966 (A-982-1):** `await session.flushEveryOpenPost()` sits inside each door's `Task`, after the press-time latch and its `defer`, before `pendingUndoWarning` (undo) and before `redoReporting` (redo); the receipt is still the last statement before the `defer` (VX-608's invariant). The cost walks every held coordinator incl. clean ones (recorded at BATCH 1 ADJUDICATION; ∝ the notes open, P1 holds; the dirty-only sibling is sync-named, a general one would be a `Shared/` line — the trade is reasonable). Phone parity read: `MobileUndoDoor` already flushes first.
- **VX-608:** the trace (the pin's latch race, fixed at `c5cd4d9bc`) is consistent with the door code; the new core pin is a characterization of the stack (green on both sides by design, not a bug pin) — run here, green.
- **VX-324 / VX-1173 (A-982-4):** one private helper over the board's existing contract; Lock and Seal gate only the freezing direction (Unlock/Unseal free — the guard pin exists); `run` stays flush-free; `archiveFocusedTake` routes through `archiveTake`.
- **VX-972:** both adoptions are Compare's worked shape; `old = shown ?? ""` keeps the churn cost byte-identical; a known snapshot is unchanged (`shownTextIfKnown` = `shownText` whenever anything knows the take).
- **VX-968 (A-982-5):** `liveEdits` is bumped only in `bufferEdited` for the live take; the five `bufferEdited` callers are the five owners' keystroke roads; the five `endRing` callers hand the suspicion over in the settle's turn (Takes read at `TakesViewModel.swift:569-572`); no owner re-creates its authority or compares authorities, so the never-reset count cannot alias; the nil default only skips the new condition.
- **VX-1174 / VX-1175:** the guard runs after her confirm and before the runner, consulted, the sentence from its one home; the escape from A-982-7 is sound (a dirty entry outlives its last holder — `AppSession.releaseAutosave`), proven by X-0a.
- **VX-1181:** one body for both roads, Export Note's posture (flush, not consulted) — by reading; its pins are PENDING window 4.
- **VX-320 / VX-334 within one window:** every registered handler (Write, the four boards, Canvas, the panel) answers `false` or falls to `default: false` for the two new cases, so with no panel the doors run today's caret road; `unhandledNote` maps both; the save panel is `runModal` and presents over a sheet.
- **VX-325 (A-982-8/-9/-10) within one window:** one composition (`paletteComposition`), one decision at the request from router state (no broadcast — P-4), the panel renders an `AnyView` and an opaque closure and never names `PaletteModel`; a pick runs from the panel's `onDismiss`; a panel leaving under its palette clears the fact at detach; ⌘K while up is a no-op; the root road byte-identical with no presenter.
- **VX-971 (R-982-4/-6):** `presentBlockHistory` keys on the panel's own scope fact, boards unchanged; the header door is drawn only while the block is live (P-2), in `VoicedButtonStyle` (the style's label carries its `lineLimit` — P-8), declared `.surface` (P-1); the one changed assertion in `BlockHistoryPaneTests` is the declaration's own consequence.
- **VX-967 (R-982-8) by reading:** layout takes the new measure at once (no pane re-wraps), only a render-time translation animates, keyed by `.transaction(value: engaged)`, the mark scoped so the column's contents drop only the glide's animation; the offset uses the board's own centring function and the effect's own size, zero at rest; a resize or a rail-width change never glides. The hosted glide pin and W10 are PENDING.
- **VX-403:** a synchronized-group move (no project-file edit), the two source-path currency nets follow it, the header rewritten to what is true now.
- **Owed at the closeout (canon, not findings):** SurfaceContracts "The note" — the take panel's line (⌘K over it, its history door, Export Block, the block jumps grey) and History & lineage's "COMMITS … in the full pane", which no longer holds over the panel (R-982-4); QUESTIONS entries for P-982-1/-2/-3; the record's FOR A LATER READER.
