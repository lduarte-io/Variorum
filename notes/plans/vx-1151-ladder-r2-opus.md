# VX-1151 — ladder round 2, the cold review (opus-reviewer, REVIEW_PROMPT verbatim)

*The reviewer's final report, committed by the orchestrator as delivered (the round is read-only for the reviewer). Tip reviewed: `55967e251` against main `920121086`. Dispositions are the plan's §9.*

---

VX-1151 ladder round 2 — cold review (opus-reviewer, REVIEW_PROMPT verbatim)

**What I reviewed.** The branch against main `920121086`, at the tip `55967e251`. I read the round-1 fix commits `75d0725c8..9808629e6` line by line. The anchor is round 1's findings and dispositions (`notes/plans/vx-1151-ladder-r1-opus.md`, plan §9). I edited nothing. The brief names no record file, so this should land as `notes/plans/vx-1151-ladder-r2-opus.md`.

**Fable scope: clear.**
- The diff has no `Sources/VariorumCore/Sync/` line and no custody or keychain code.
- No editor-seam file is touched: no `EditorTextView`, `BlockRangeIndex`, `PaneSurface`, `PaneTextAuthority` or read-tier file.
- No default's meaning moves.
- Nearest approach: H-2's arrival arm in `BookViewModel.outlineRowPreMounts` decides *when* an Outline row mounts its surfaces. That is a book view-model check, not seam code. P3 still holds, because the arrival is the focused note.

**What ran, and what to disclose.**
- One targeted headless core run, before dec3's QUIET notice: `GatheringMintTests|LaneMintSweepTests|LanesOperationsTests|LaneTagUsesTests|MintInLaneTests|LanesTagColorSchemaEventTests|TagColorChoice`, 79 tests / 11 suites green. My session ran nothing after the notice.
- **The one Sonnet lookup also ran three small headless Swift probes in my scratchpad** (no window, no stage). It was spawned before the QUIET notice reached me and was briefed read-only, but its probes most likely ran inside the window. The probe sources are at `/private/tmp/claude-501/s/154222275876/scratchpad/wellprobe/main.swift` and `…/panelprobe/main.swift`.

**The window record `55967e251` landed during this review**, and I read the findings against it. It shows H-1 green, H-2's on-page arm green, H-2b red, H-4 ×2 red, H-5 red, and AR-H3 (revert the flattening). R2-F1 below is H-4's mechanism.

## Findings

**R2-F1 [BLOCKER] · `App/Variorum/Variorum/Features/Settings/TagColorDoor.swift:295` (`let well = Well(style: .default)`), with `:302`, `:317–318`, `:337–361` · the colour well is not a `Well`**

*What's wrong.* The well is created with AppKit's class factory, which builds a plain `NSColorWell` whatever class it is called on.
- None of the `Well` overrides run (`activate`, `deactivate`, the panel-close observer). So `onActive` never fires and `TagColorSelector.holdsOpen` never turns true.
- R1-F1's MAJOR is therefore not fixed in the app either: the popover still closes on her first click in the Colors panel.
- The code also writes `Well`'s stored properties (`onActive` at `:302` and `:317`, `panelClosing` at `:343–359`) into an object allocated at `NSColorWell`'s size. That is a write past the allocation, undefined behaviour in shipped Settings code.

*Evidence.*
- The local SDK's `NSColorWell.h:22` declares `+ (instancetype) colorWellWithStyle:(NSColorWellStyle)style`, a class factory. Swift imports it as `convenience init(style:)`, which `final class Well` inherits, and Swift does not check the class an `instancetype` factory returns.
- The lookup's probe on macOS 27.0.1 (a direct observation; no Apple document says this):
  - `Well(style: .default)`, `.minimal` and `.expanded` all return `type(of:) == NSColorWell`, `isKind(of: Well.self) == false`, and no subclass init runs.
  - Calling `+colorWellWithStyle:` on `Well` through the ObjC runtime also returns `NSColorWell`, so the hard-coded class is inside AppKit, not in Swift's import.
  - `Well(frame:)` returns a real `Well`, whose `colorWellStyle` reads `.default`.
- `colorWellStyle` is a settable property (`NSColorWell.h:35`).
- This matches the window's H-4 exactly: both reds fail at the first `holdsOpen` read after `rig.well.activate(true)`, while the brain's own pin (`theWellBeingEditedHoldsThePopoverOpen`) is green.

*Pin, red at the tip.* In `TagColorWellTests.mount`, add `#expect(type(of: well) == TagColorWell.Well.self)`. With the fix, it and the two H-4 tests should go green.

*Fix.* `let well = Well(frame: .zero)`, plus `well.colorWellStyle = .default` if it should be explicit.

*Still owed after the fix.* The hosted pin calls `activate(true)` directly, so it cannot prove that a real click on a `.default` well reaches the override. That is the walk's step: press the well, drag in the Colors panel, and the popover stays.

**R2-F2 [MINOR] · plan §9 P-1151-R1-3 and `TagColorDoor.swift:78`, `:81–90` · the sentence for her about the held popover is wrong ("a click outside the popover does nothing")**

*Mechanism.* `.interactiveDismissDisabled(true)` makes the popover non-transient. It stops closing on outside clicks, but those clicks still reach whatever they hit. While the popover is held:
- (a) a press on another row's swatch opens a second colour popover beside it, since each `TagColorDoor` owns its own `@State selector` and `.popover`;
- (b) a pane switch, or a row's delete, removes the door's view.

`close()`, which settles the draft, runs only from the `isPresented` binding's setter (`:78`). The lookup found no evidence that SwiftUI writes `false` through that setter when the presenting view is removed. Apple forum 775097's workaround is `.onDisappear { sheet = false }`, which implies it does not. A drafted custom colour would then be dropped silently, against the click-away-keeps rule. **SPECULATIVE on the teardown.**

*Pin (hosted).* Hold popover A by activating its well with R2-F1 fixed, remove A's host view, and assert exactly one write (or none, per the ruling).

*Fix.*
- Rewrite P-1151-R1-3 for QUESTIONS to say what really happens.
- Make the door's disappearance an explicit road: `.onDisappear { close() }` for one write (the click-away rule), or abandon. This is product-silent, so it goes to her.
- Add walk steps: while held, press another tag's swatch; while held, switch Settings panes.

**R2-F3 [MINOR] · `notes/plans/vx-1151/vx-1148-revert-flattening.patch` against AR-H3's own terms, plus `App/Variorum/VariorumTests/LanePlusLandingTests.swift:19–22`, `:228–233` · applying the committed revert patch as-is breaks the ruling and leaves false comments**
- (a) AR-H3 says to keep "R1-F8's single build of the rows". The patch's column hunk deletes `let rows = outlineRows; let rooms = laneRooms(rows)` and restores `let rooms = laneRooms(outlineRows)` beside `ForEach(outlineSegments)`, and `outlineSegments` calls `BookOutlineRows.segments(rows: outlineRows, …)` (patch `:155–165`, `:336–337`). That is two builds per body again, each ∝ entries: R1-F8 undone.
- (b) The patch restores the pre-run comment "ONE flat ForEach whose identities ARE the landing anchors … each one lazy item". That was false before this run (a `ForEach` over segments; runs are plain `VStack`s with no lazy container) and is false again after the revert.
- (c) These comments sit outside the patch and go false after the revert:
  - `LanePlusLandingTests.swift:20–21`: "the column is one flat `ForEach`, so a row keeps its identity";
  - `aLanesPlusDrawsNoBlankFrame`'s doc: "(green with the column's flattening reversed)". After the revert it is a guard pin that is green on both trees, and its doc should say so.

*Fix (mechanical, at the revert).* Bind `let rows = outlineRows` once and pass it to both `laneRooms(rows)` and `BookOutlineRows.segments(rows: rows, isExpanded: model.isExpanded)`. Re-word the restored column comment and the two test comments to the segmented column. No pin is possible for (a), a cost NIT by nature, or for the comments.

**R2-F4 [MINOR] · `TagColorDoor.swift:306–313`, `TagColorSelector.swift:107–109`, `App/Variorum/VariorumTests/TagColorWellTests.swift:80–90`, `:96–112` · the activation echo guard is unpinned on the new AppKit road. SPECULATIVE.**

*Mechanism.*
- The guard ("opening the panel never turns a default into a custom colour", P-1151-B3-9) compares exactly: `value & 0xFFFFFF == wellValue`.
- The colour's round trip is: `NSColor(Color(hex:))` → the panel → `Color(nsColor:)` → `TagColorInk.srgb`.
- The well suite's own helper allows ±1 per channel because "the panel may carry the colour through its own colour space".
- Apple documents that `activate(_:)` sets the panel's colour. Whether that set echoes to the well's action is undocumented, but the indirect evidence leans yes: Chromium's `_nonUserChange` guard and WebKit's "programmatically set" early return. GNUstep suppresses an identical colour.

*If it echoes off by one.* Pressing the well and then clicking away writes `custom(≈0x2C6354)` over `sea`, which loses the default's designed dark ink. The same applies to `updateNSView` re-setting an active well while she types in the hex field: an echo would rewrite `hexText` under her.

*Pin.* In `thePanelTakingTheWellHoldsThePopoverAndItsChangesDraft`, after `activate(true)` and one run-loop spin, add `#expect(rig.selector.draft == nil)`; then `dismiss()` with no panel move should give `writes.isEmpty`. This only works once R2-F1 is fixed. If the pin is green, the finding is hollow: record it and keep the pin as a guard.

**R2-F5 [NIT] · `TagColorDoor.swift:403–417` (`EscapeKeyReader`, `event.window === window`) · ⎋ abandons only while the popover's window is key**

The probe read `NSColorPanel.shared.becomesKeyOnlyIfNeeded == true`. Apple: such a panel becomes key only when a hit view needs it, as text fields do. So dragging the wheel leaves the popover key and ⎋ abandons the draft, as built.

After she types in the panel's own fields, though, the panel is key. Apple's panel guide: "If a panel is the key window and has a close button, it closes itself when the user presses the Escape key." So ⎋ closes the panel, not the popover; the hold ends, the draft stays, and her next click away writes it. That is the opposite of P-1151-R1-2 for that path.

*Fix.* Name the case in P-1151-R1-2's QUESTIONS entry and add a walk step (type in the panel's hex field, then ⎋). Optionally, treat ⎋ delivered to the Colors panel while this well is active as `cancel()`.

**R2-F6 [NIT] · `TagColorWellTests.swift:116–127` (`thePopoverClosingLetsGoOfThePanel`) · the claim holds by `cancel()` alone**

It calls `rig.selector.cancel()` before tearing the view down, so `writes.isEmpty && !holdsOpen` holds without any teardown. Only `!rig.well.isActive` reads `dismantleNSView`, and no one-line revert is listed for it.

*Fix.* Drop the `cancel()`, or use the face's order (`dismiss()`). Add the revert: delete `if well.isActive { well.deactivate() }` in `dismantleNSView` ⇒ RED.

**R2-F7 [NIT] · `App/Variorum/Variorum/Features/BookView/BookListView.swift` `sectionGap` against `BookView.laneRoom` · P-1151-R1-1 holds on the page only**

On the page, the room under an empty lane carries that lane's menu. In List, the room carries no menu. No menu is not a wrong menu, but the PROVISIONAL should say "the page's room", or List should match with `laneMenu?(lane)` on its room.

**R2-F8 [NIT] · `App/Variorum/VariorumTests/EmptyLaneDropTests.swift:388–399` · the wiring read checks only the first occurrence**

It takes the first `.contextMenu { laneMenu(lane) }` in the `emptyAbove` branch. A regression that adds the menu back on the `VStack`, which was the old bug, while keeping the title line's, would pass.

*Fix.* Assert exactly one occurrence inside the branch.

## Observations on the window's open items (not findings)
- **H-2b, a candidate mechanism.** `BookPageKeepHome.onPageDistance` only moves while the row is off the page: once the row stands wholly on it, the distance is 0. If the new row's reported height shrinks after the least move, for example the first height including air or a line the surfaces then settle under, the 7-pt over-move stays and nothing corrects it. The trace should compare the first report's height with the settled one (the `KEEP report` trace lines already print both). P-1151-B5-3, "the row including its 26-pt air", is the orchestrator's first suspect too.
- **AR-H3.** Reverting brings back batch 5's "every expansion mid-page re-mounted the rows below it", unpinned. Batch 5b's "a chapter heading's drop bar has the same shape" is also unfiled. Both need tickets at the closeout.
- **VX-1132's acceptance evidence.** The live idle measurement (the record's recipe, step 6) is still owed. The pins alone do not close that batch.

## Clean bill (checked and found solid)
- **H-1.** A zero-height, top-aligned frame inside `.overlay(alignment: .bottom)` puts the 2-pt line at [foot, foot+2], and `.roomTop` at [top, top+2]. The probe wraps the rectangle, so it reads where the line draws. Release builds (no probe) lay out the same.
- **H-2.** The arrival arm reads `travel`, which outlives the consume, and `takeArrivalIfDelivered` sets it inside the same `adopt` call before the row's first render. VX-91's width-matched guard is intact for every non-arrival. `RevealRequest` is written whole by all four writers. `pendingReveal` and `travelingTo` are computed, so a stray write would not compile. The extended `onlyAMintsArrivalAsksForTheLeastMove` claims are right.
- **`BookPageKeepHome`.** `onPageDistance` is pure and correct on every arm, and `.top(kept)` reproduces the old arithmetic byte for byte.
- **R1-F3 row 21.** `groups(lanes:headings:)` maps lane keys through `BookLanes.index(ofKey:)`. Unfiled and multi-term lanes name no tag. The changed assertions are type-only.
- **R1-F4** is wired on the page as described. **R1-F6** is gated on the writer's own switch, using the `TEST_RUNNER_` convention, and the always-on generator test keeps its teeth.
- **R1-F7** mirrors `pickCustom`'s empty arm. **R1-F9** is folded. **R1-F10:** no batch or round ids or dates appear in any added comment; the only match is the mockup file name used as a pointer.
- **The selector brain.** `holdsOpen = isOpen && wellActive`, cleared on settle, dismiss and cancel, and inert after close. `dismantleNSView` nils `onActive` before deactivating. The ⎋ reader takes only a bare ⎋ on its own window and removes its monitor when the view leaves the window or is dismantled.
- **Core.** `TagColorChoice`'s two forms are disjoint by the `#`, the stored form is canonical, and reading never rewrites the row. `setTagColor` refuses a non-colour before the transaction, and its no-op guard compares the canonical string. The `Migrations` and test comment edits only; `Sync/SyncSchema.swift`'s stale comment rides VX-1186, per R1-F2's disposition. `GatheringMint.outcome(accepts:)` reduces to the old belt under its default.
- **The fold soak.** Its 15 standing known issues were identical across six recorded full core runs, so its `withKnownIssue` map is stable in practice.
- **P1 and costs.** `laneTagUses` is ∝ the wing's gatherings, `emptyLaneRooms` ∝ rows, `laneLines` ∝ the snapshot. The flattening added no laziness cost: the runs were already plain `VStack`s of self-virtualizing rows. Nothing tracks word-level change or copies text across entities.
- **MCP.** No wire tool reads or writes `tag.color` (`Sources/VariorumMCP` mentions colour only in one comment), so MCPSpec does not move.
- **The rest of the diff.** No literal colour outside the token layer: the BlocksWorkbench background derives from the ink. No added debug `print`, `TODO` or merge debris in app or core sources. Round-1 dispositions honoured: R1-F3's other rows went to VX-1221 (R-1151-15), and the `Sync/` comment was not touched.
