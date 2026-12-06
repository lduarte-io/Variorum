# VX-1151 — ladder round 4, the cold review (opus-reviewer, REVIEW_PROMPT verbatim)

*The reviewer's final report, committed by the orchestrator as delivered (the round is read-only for the reviewer). Tip reviewed: `2a7217896` against main `de9596b78`. Dispositions are the plan's §9.*

---

VX-1151, ladder round 4: cold review (opus-reviewer, REVIEW_PROMPT verbatim). I reviewed the whole branch against main at `de9596b78`, tip `2a7217896`. Most of my attention went to the work after round 3, which no earlier round has read: R3-F4, H-6/H-7/H-8, W-1 (the ⎋ routing), W-3 (the keep-home change), `PageMoveTrace` and their pins. My anchor was the round 1–3 findings files and the §9 dispositions. I edited nothing; land this as `notes/plans/vx-1151-ladder-r4-opus.md`.

**Fable scope: clear.**
- There is no file under `Sources/VariorumCore/Sync/` and no custody or keychain code.
- No editor-seam file is touched. I checked `Surface/` (`PaneSurface`, `PaneTextAuthority`, `LandingAuthority`), `Features/ReadTier/` and `EditorTextView`; none is in the diff.
- No default's meaning moves.
- `tag.color` widens to "a default's name or `#RRGGBB`" inside the still-undeployed marker-16 event. `Migrations.swift` changes in comments only, with no DDL.
- The nearest approach is `BookPageKeepHome` and `BookViewModel.outlineRowPreMounts`: book-page scroll and mount timing, not seam code.

**What I ran.** One headless core run: `swift test --filter 'LaneMintSweepTests|MintInLaneTests|GatheringLanesTests|TagColorChoice|LanesMetadataOperationsTests|LaneTagUsesTests'`, 38 tests in 6 suites, green in 9.9 s. I ran no hosted suite (that needs a stage claim).

## Findings

**[MINOR] · `App/Variorum/Variorum/Features/Settings/TagColorDoor.swift:68–70, 111–114` (with `:88`, `TagColorSelector.swift:46/50`, `TagColorDoor.swift:353–360`) · pressing the row's own swatch while its popover is held replaces the selector: the draft is dropped silently and the hold breaks while the Colors panel still edits the well**

What happens:
- While the panel edits the well, the popover is non-transient, so an outside click still lands where it falls (P-1151-R1-3's re-worded words).
- One of those clicks is the row's own swatch, the popover's anchor. Its `Button` calls `open()`, which assigns `selector = TagColorSelector(...)` without checking whether one is already open.
- The new brain starts with `draft == nil` and `wellActive == false` (`TagColorSelector.swift:46`). So `.interactiveDismissDisabled(selector.holdsOpen)` (`:88`) turns the popover transient again.
- The well's coordinator is re-pointed to the new closures (`updateNSView`, `:354`). `updateNSView` then resets the still-active well to the new `wellValue` (`:357–358`), likely snapping the panel back to the stored colour.
- The old brain is never dismissed, so its drafted colour is lost with no write. The well stays the panel's (`isActive` true) under a popover that no longer holds, so her next click in the panel closes it: R1-F1's class, re-opened on this one path.
- This is the opposite of the "door leaving settles the draft, as a click-away does" rule (P-1151-R2-1). R2-F2's walk row covered only another tag's swatch.

Pin (hosted; the door rig in `theDoorLeavingWhileHeldSettlesTheDraftOnce`):
- Steps: hold the well, `panelMoves(well, to: 0x3E8C77)`, call `TagColorDoorProbe.doors[id].open()` again, `spin(0.3)`.
- Assert that the press left no fresh, non-holding brain over an active well: `door.selector() === selector && selector.holdsOpen`, or else exactly one write and `!well.isActive`.
- RED today: a new selector, `holdsOpen == false`, `well.isActive == true`, `writes.isEmpty`.

Fix:
- `open()` should start with `guard selector == nil else { return }`, so a press on an open door changes nothing.
- If she would rather the press toggle the popover closed, use `guard selector == nil else { close(); return }`, which settles the draft as a click-away does. Which one is product-silent, so it goes in one line in P-1151-R2-1's QUESTIONS entry.

**[MINOR] · `TagColorDoor.swift:466–487` (`EscapeKeyReader.ReaderView`) · a closed popover's ⎋ monitor is never released, so each opening leaves one installed for the session**

What happens:
- The monitor is removed only when the reader leaves its window, or by `dismantleNSView`.
- A dismissed SwiftUI popover's content is never torn down, and each opening makes a new window. That is the repo's own measurement, stated in `CommentPanelKeys.delivers`' doc (`CommentsPanel.swift:715–728`).
- This run measured it too: `readerListeningAfter=Optional(true)` on every W-1 trace line, on both trees (plan §9, WINDOW 1).
- So every colour popover opened in a session adds a local key-down monitor that runs on every keystroke in the app, typing in the editor included. It also keeps a `TagColorSelector` and a `Well` alive in a hidden window.
- It is inert, because `delivers` answers no for a hidden window. But the cost and the retained objects grow with the number of openings, with no bound.
- The repo already has the road: `LibraryWhenDoor`'s reader releases its monitor on its host popover's `NSPopover.willCloseNotification` (`LibraryWhenDoor.swift:599–610`, "A dismissed popover's face is never torn down: its closing ends the listening"). `EscapeKeyReader` is new in this run and does not follow it.
- §9 records this as "a ticket for the orchestrator", but I found no ticket in the snapshot.

Pin (hosted): use `TagColorEscapeTests`' own `listening(reader)` helper. Open the popover, close it by ⎋ or by `dismiss`, spin, then expect `listening == false`. RED today, as measured.

Fix: copy `LibraryWhenDoor`'s `hostClosing` observer into `ReaderView` (`CommentPanelHostWatcher.isHost(closing, ofPanelIn: window)` → `stop()`), or ticket it explicitly now.

**[MINOR] · `App/Variorum/VariorumTests/LanePlusLandingTests.swift:875–877, 899–902` (and the doc at `:856–861`) · two tests that cannot pass in this host are still in the tree, and a neighbouring doc is now false**

What's wrong:
- `aPressBelowTheFoldInAKeyWindowLandsTheNotesFootAtThePagesFoot` and `traceABelowTheFoldPressInAKeyWindowAfterAnEarlierMint` fail their premise on every hosted run: the test host cannot be activated (W-3's instrument window, and the W-3 fix's window, step 1). At the tip they will turn the merge gate's whole-Mac run red.
- §9 ("Owed before the gate") says they are to be removed; they have not been yet.
- `aPressWhoseLaneRunsBelowTheFoldLandsTheNotesFootAtThePagesFoot`'s doc ends "the walk's over-move is the key-window arm's question". That was settled otherwise: the cause was the delivery order, now pinned by `aMintDeliveredBeforeItsArrivalLandsTheNotesFootAtThePagesFoot`, not the key window.

Fix: remove the two arms, or gate them on activation. Re-word that doc to name the delivered-first arm. Also drop the now-unused `activated:` parameter, or document why it stays.

**[MINOR] · `notes/plans/vx-1151-execution-plan.md` §7, rows 9–10 (`:185–186`) · LIVE STATUS is stale**

- Row 9 still reads "Hosted follow-ups H-6 · H-7 · H-8 IN PROGRESS"; they were run green at 05:03.
- Row 10 reads "The acceptance walk · the merge gate · the final comment pass · the dev-store dressing | NOT STARTED"; the walk ran, and W-1 and W-3 were fixed and re-walked.
- There is no row for the walk fixes or for this round.
- `notes/SessionResiliencyProtocol.md` requires LIVE STATUS to be flipped in the same commit as each piece, and a later reader reads §7 first.

Fix: flip rows 9 and 10, and add the walk-fixes and round-4 rows. This is record-only, so no pin.

**[MINOR] · plan §4, line 89 (the canon list) · R-1151-13's rule has no canon line named**

- R-1151-13 is "Yes, every new-note door": the minimal-move landing applies to every way of making a note inside a book.
- §4 names "The Bookcase and books — lanes, the colour sentence".
- SurfaceContracts' "Inside a book" bullet (line 49) still says only "Every mint door ends with the new note on the page, live, the caret in it", with no "the page moving only as far as it must, not at all where the note already stands on the page".
- CLAUDE.md's closeout says to reconcile every "every" ruling against what shipped.

Fix: add the "Inside a book" mint-door sentence to §4's canon list, with R-1151-13 as its pointer. Also add the lanes line's "(VX-1139 records the sheet chip's walked absence)", which R-1151-14 makes false.

**[NIT] · plan §9 P-1151-R2-2 (`:1583`) with WINDOW 1's after-a-mint trace (`:1890`) · the provisional's words name only one of the two ways air opens under a new note**

- The provisional names the new note settling (7 pt).
- The same run measured a second way: an earlier minted note, no longer live, collapses from 94 to 77 above the new one. The new note rises 17 pt and the on-page home, which moves only while the row is off the page, leaves it there. That gives a 24-pt gap in her own sequence (mint, then mint again).
- Both are products of the same rule, `onPageDistance`, which asks nothing once the row stands wholly on the page.

Fix: name the rows-above case in P-1151-R2-2's QUESTIONS words, so her ruling on (a) versus (b) covers both. No code.

**[NIT] · `App/Variorum/Variorum/Features/BookView/BookPageScroll.swift:31–35` (the file header's VX-1147 bullet) · the doc says more than the code does**

- The header says the arrival's one move is "made by the new row's report".
- By `act`'s own doc and the seam pin `anArrivalWhoseRowReportsNothingNewIsMovedOnceByTheBackstop`, a row that reports nothing new in the reveal's update is moved by the backstop (`putBack`) a turn later.

Fix: "made by the new row's report, or the backstop a turn later where it reports nothing new".

**[NIT] · `App/Variorum/VariorumTests/TagColorEscapeTests.swift:36, 278–286`; `LanePlusLandingTests.swift:892–897` and its `W-3 TRACE` prints · instruments left in the suite as tests**

- `traceEscapeAddressedToThePopoversOwnWindow` and `traceABelowTheFoldPressAfterAnEarlierMint` make no claim beyond their premises, so they are green by construction and add hosted runtime.
- The control's fact ("taken on both trees") is recorded but not asserted.
- The suite's display name ("W-1 — …") and the `W-1 TRACE` / `W-3 TRACE` print labels carry this run's walk-finding ids, which mean nothing to a later reader.

Fix, at the final comment pass:
- Turn the control into a guard (`writes.isEmpty && !selector.isOpen`), or drop it.
- Keep the after-a-mint arm only if P-1151-R2-2 needs its number.
- Rename the suite to its behaviour.

**[NIT] · `Tests/VariorumCoreTests/TagPathFoldSoakTests.swift:96, 136` (`TagFoldSoakRun.knownRed`) · an exact-red-map tripwire reaches main before its owner**

- The soak fails whenever any known red seed goes green or any other seed goes red. That is deliberate, so VX-1186 re-baselines it.
- But it merges to main ahead of VX-1186. Any intervening effort that touches the sync engine's ordering or repairs, even one that preserves behaviour, would then have to re-baseline a map it does not own.

This is an observation, not a fix: say so on VX-1186 and in the closeout, so the next `Sync/` effort expects it.

## Clean bill (checked and found solid)

**W-3 fix (`firstAimPending`).**
- `begin` sets it only for `.onPage`; `drop` and `forget` clear it. `LandingAuthority.land` aims synchronously at once (`LandingAuthority.swift:633–635`), so the consumed act is always the reveal's own first aim, inside its update.
- Kept-top re-stands and the flow never set it, and every landing with no keep home returns `false` before the new line, so those callers are unchanged by construction. `report` is untouched.
- `putBackQueued` dedupes the first aim's backstop against the report's. A row seeded as a card whose expanded report lands in the same update moves exactly once (my trace: 748/104 → 143, then the backstop finds 0).
- The seam pins drive this exact order against AppKit's own scroll view. The hosted red on revert, plus the live re-walk (one move of 143, 2 pt of air), match.

**W-1 fix.** It reuses the repo's one "whose key" rule (`CommentPanelKeys.delivers`). R2-F5 follows from it: the panel key, so the reader passes ⎋ on. No other local monitor ahead of the reader takes ⎋.

**H-7.** Every close road (`close`, `cancel`, `closeIfSettled`) closes the selector first, then calls `Handle.letGo()`. So the well's `onActive(false)` lands on an inert brain, and `dismantleNSView` is then a no-op.

**R3-F4 and H-8.** The lane read takes the listing's own wing, taken at the press. The deviation from the rows' `wingId`, made for dangling-wing tags, is correct.

**Core.**
- `TagColorChoice`: the two forms are disjoint by the `#`; it uses the one `ThemeTint` hex rule; reading never rewrites; the canonical stored form round-trips.
- `setTagColor` refuses before its transaction and is no-op guarded on the canonical string.
- `GatheringMint.outcome(accepts:)` reduces to the old belt under its default, and the lane door re-checks the filing after the last resort.
- `laneTagUses` costs ∝ the wing's gatherings.
- No MCP tool reads or writes `tag.color`, and nothing reads the retired `TagColor(stored:)`.

**Invariants and costs.** Nothing tracks word-level change, copies text across entities, or scales with the corpus. The custom-ink walk is bounded (202 steps) and memoized. The marquee wakes twice a cycle, never per frame. `PageMoveTrace` is DEBUG-only and runs only with `VARIORUM_TRACE_PAGE_MOVES=1`; it logs content-free lines, and its two hooks are cheap no-ops when it is off.

**Review foci.** The plan has no "Review foci" section, so none were mandatory.
