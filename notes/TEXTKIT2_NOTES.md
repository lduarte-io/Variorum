# TextKit 2 — Known Issues & Cross-Version Flags

A build-companion reference for the native writing app. Organized around *this* app's
architecture (one text view per note, viewport perf invariant, variant/diff highlighting),
not as a generic bug dump. The goal: hit each of these already knowing it's coming.

**Dev context:** development and acceptance are one machine —
the author's M3 on macOS 27.0.1, building with Xcode 27.1 for a macOS 26 deployment target. The original
Sequoia-vs-Tahoe two-machine gap is gone; the gap that remains is **point releases** —
TK2 behavior shifts between macOS updates, so everything below about per-version
verification still stands, applied to macOS updates on this one machine.

---

## 0. The one mental model to internalize first

TextKit 2 is not a stable target you code against once. NSTextView **silently falls back
to TextKit 1** the instant it encounters something TextKit 2 can't do. When it does, you
lose TextKit 2 behaviors (e.g. view-based attachments) with no error. The set of triggers
is **undocumented and changes release to release** — this is the mechanism behind almost
every "worked last OS, broke this OS" report.

Two consequences:
- Regressions are normal. Things get fixed, then re-break. Example: an observer that was
  broken, then "fixed again in macOS 15.6." Assume nothing carries across versions untested.
- Your test matrix must be **per-OS-version**, not per-feature. Sequoia-correct ≠ Tahoe-correct.

Apple DTS is effectively unresponsive on TextKit 2. The real knowledge base is the
community: Marcin Krzyżanowski's STTextView repo (a TextKit 2 NSTextView reimplementation
with a maintained Apple-bug list), Christian Tietze, and Michael Tsai's blog roundups.

---

## 1. macOS 26 / Tahoe-specific deltas (the Sequoia → Tahoe diffs)

These are the changes that specifically differ on your *target* OS versus your *dev* OS.

- **`.layoutManager` access forces a TK2→TK1 downgrade on macOS 26 — and it's SDK-gated.**
  Accessing `.layoutManager` (a TextKit 1 API) triggers the downgrade on Tahoe, and this is
  *not* triggered for apps built with an older SDK. Because you build against the 26 SDK,
  you inherit the new behavior; you'll only observe it when running on Tahoe.
  - **Clean fix:** never call `.layoutManager` or any `NSLayoutManager` API. Route everything
    through `textLayoutManager` / `NSTextContentStorage` / the viewport controller.
  - **Reported (tentative) escape hatch:** private `NSTextViewAllowsDowngradeToLayoutManager = NO`.
    Private API — fine as a diagnostic or in a self-distributed notarized build; risky for
    App Store review. Don't rely on it as your primary strategy.

- **`includesTextListMarkers` added** to `NSTextList`, `NSTextContentStorage`, and
  `NSWritingToolsCoordinator`. TextKit 1 classes expect the list-marker string *inside* the
  attributed string; TextKit 2 classes do not. If you support lists and ever fall back to
  TK1, the marker string appearing/disappearing is a live inconsistency to guard against.

- **Writing Tools generates tables; TextKit 2 doesn't handle tables.** If you integrate
  Writing Tools (a natural fit for a writing app) and it rewrites a selection into a table,
  TK2 chokes — ironic, since Apple recommends TK2 for the rewrite animation. Decide early
  whether Writing Tools is in scope; if so, budget for the table gap.

- **Inline audio attachments** now play via AVPlayer in NSTextView on macOS 26. Not relevant
  to this app, noted only so it isn't mistaken for something you broke.

- **SwiftUI `TextEditor`** gained find-navigator controls (`findNavigator(isPresented:)`,
  `findDisabled`, `replaceDisabled`) on macOS 26. You're on NSTextView, not TextEditor, so
  this is context only — but relevant if you ever wrap a lightweight read-only view in
  SwiftUI's TextEditor for the "read-cheap" tier.

---

## 2. The viewport / height-estimation problem — CRITICAL for the perf invariant

Your §4 invariant ("cost ∝ viewport, never document/corpus size") rides entirely on TextKit
2's viewport-based layout. This is simultaneously the reason you chose TK2 **and** its least
reliable subsystem. Treat this as an architectural risk to de-risk early, not a late bug.

- Only the visible region is laid out; **total document height is estimated**, and the
  estimate shifts as you scroll and lay out more. `usageBoundsForTextContainer` updates as
  the estimate changes — expect it to move under you.
- Real-world symptoms reported (including in Apple's own TextEdit): unstable scrolling,
  wrong height estimates, scroll position "jumping."
- Accurate frames require `ensureLayout(for:)` over a range covering the whole document,
  which is **resource-intensive (seconds on large docs)** — directly defeating the invariant
  if you reach for it as a fix.
- **Scroll-to-arbitrary-location performantly is essentially unsolved** in TK2.
  `relocateViewport(to:)` is undocumented for this use and unreliable in practice.
- `enumerateTextLayoutFragments` has returned wrong heights on some long documents, breaking
  the ability to scroll to the end (window resize forces a relayout that temporarily corrects
  it). Reproduced on 15.6 / Xcode 16.4.
- FB19698121: undocumented/unexpected behavior in `textViewportLayoutControllerDidLayout`.

**Action:** before committing book-scrub / infinite-scroll to this architecture, build a
throwaway 50k-word single-post scroll-and-jump prototype and run it **on Tahoe/M3**. If
scroll-to-location and stable height can't be made to work there, your book-scrub "page = post"
model needs a different height source (e.g. store an estimated line/char count per block and
drive the scrubber off that, not off live TK2 geometry).

---

## 3. Category bugs to expect (paraphrased from the community bug lists)

Grouped by which of your features they threaten. These are recurring, version-sensitive, and
mostly documented in the STTextView Apple-bug list — reword/re-verify per OS version.

**Selection & navigation** (threatens: split/merge boundary UI, side-by-side)
- Selection resolves incorrectly at certain locations.
- Word-deletion range logic only behaves at end-of-word.
- Assertions have fired on selection when set up with TK2.

**Rendering attributes / live highlighting** (threatens: diff view, variant highlighting,
"badge on fanned blocks," any type-as-you-highlight feature)
- Per-range rendering attributes draw **unreliably** — often don't appear, or appear once
  then stop updating when the range changes. Especially fragile inside SwiftUI via
  `NSViewRepresentable`.
- A crash has been reported in the rendering-attributes draw path (NSRangeException in the
  line-fragment attribute lookup).
- **Implication:** if diff/side-by-side highlighting must be rock-solid, don't drive it purely
  through rendering attributes. Consider highlighting via the attributed string on the
  read-only render tier (where you're not fighting the live editor), and keep the live editor's
  decorations minimal.

**Lists** (threatens: outline view, any bulleted/numbered structure)
- `NSTextList` has been broken since macOS 14 (a regression). Combined with the Tahoe
  `includesTextListMarkers` change, treat lists as a known-rough area.

**Layout & wrapping** (threatens: the core editor feel)
- Long lines don't always lay out/display correctly, and the view "jumps" when text attributes
  update (nasty for anything that restyles on the fly — e.g. applying a highlight as you type).
- Text has been observed **cropped instead of soft-wrapped** on window resize until a relayout
  kicks in.
- An unexpected extra line fragment appears for the last line.

**Insertion point** (threatens: any custom caret)
- Custom `drawInsertionPoint(in:color:turnedOn:)` is **not supported / not called** under TK2 —
  and overriding TK1-era drawing can itself force the fallback to TK1. If you want a custom
  caret, that's a fallback trigger; design around it or accept the system caret.

**Content storage edge cases**
- `NSTextContentStorage.textElements(for:)` has returned no elements while `enumerateTextElements`
  returns them — don't assume the two agree.
- Only `NSTextParagraph`-derived elements work reliably; custom `NSTextElement` subclasses hit
  runtime assertions. Your block model must map cleanly onto paragraph elements.

**iOS 26 measured findings (mobile parity round Stage B, 2026-08-09 — the iPhone editor at a 100k-word fixture; both PINNED in `VariorumMobileTests`)**
- **Exclusion-path PRESENCE alone makes post-edit relayout document-scale.** With even one `exclusionPaths` rect installed — position-independent, content-untouched — each keystroke's relayout measured ~155–300 ms at 100k words vs ~0.5 ms with zero rects, and the height estimate inflated 1.4×. Gutter/margin reservations on iOS therefore ride first-paragraph paragraph styles (`tailIndent` / `firstLineHeadIndent`), and container exclusions are retired-and-pinned on the phone's Write surface. (The Mac editor never used `exclusionPaths`; treat any future use as a perf decision, not a layout convenience.)
- **NSTextStorage attribute FIXING re-propagates the paragraph's governing style across the whole paragraph, terminator included** (`fixParagraphStyleAttribute`'s documented behavior, and `processEditing` fixes automatically — probe-verified). A "write the clamped sub-range only" strategy for paragraph styles is impossible; heal the landing after the edit instead.

**iOS 26.2 measured finding (VM-2, the fence run, 2026-11-19 — the simulator; evidenced by an armed E1 trace in seven probe cases and by her device's own trace, recorded in `notes/plans/fixes/vm-64-timing-and-lags.md` §7 batch 2 ▸ "Iteration r1 → r2")**
- **A programmatic `UITextView.insertText(_:)` never consults `textView(_:shouldChangeTextIn:replacementText:)`** — in no window and as the foreground scene's key-window first responder alike (`consults=0 … gateless=1` in every case), the third API beside M25's `deleteBackward()` and `replace(_:withText:)`. Her KEYBOARD does consult, before it inserts (her device's E1 trace: `GATE … → armed`, then `EDIT … after 1 gate`, for every typed key and every autocorrection). So a hosted pin that types through a bare `insertText` drives a road no keyboard takes: the edit reaches the storage report un-armed and routes by the report alone — and **the report's width after a whole-storage replacement depends on process state** (the same insert at a block's start reported `{12, 1}` in one host and was widened through the paragraph's terminator, unroutable, in another, after 34 earlier suites). **The rule: a hosted pin that types drives the delegate consult first and inserts only on a yes — never a bare `insertText`** (`MobileStructuralFlightFenceTests.keyboardType`/`keyboardDelete` are the shape).

**macOS 26 measured finding (Phase 13l Act 3, 2026-08-24 — caught by the hoisted identity-projection audit's FIRST run; pinned in `IdentityProjectionAuditTests`)**
- **`NSTextStorage` attribute fixing on macOS 26 WIDENS the reported edited range to the whole paragraph including its terminator** — a one-character insertion at offset 2 reports `{2, 5}`. This is the macOS twin of the iOS fixing finding above, and it **falsifies, for macOS 26, mobile round 2's recorded "AppKit does not widen"** (that measurement was of the DELEGATE's report road; the fixing road widens on both platforms). Consequence class: any code stamping range-scoped attributes (block identity!) from the POST-FIXING report writes them past the edit — the Mac stamped block IDs onto the following separator on every keystroke for six weeks, latent only because nothing production-reads `blockID(at:)`. **The rule: clamp attribute stamps to the VERDICT's range, never the report's.**

**macOS 26.5.x measured finding (Phase 13e kickoff sweep, 2026-08-18 — pinned in `TakePaneMeasureTests`)**
- **The A47c render-surface cull became LOAD/TIMING-DEPENDENT on this point release.** The 13c-traced class (a full-range storage attribute write destroying a tail-scrolled pane's per-fragment rendering surfaces) no longer reproduces in STANDALONE test runs (all bands stay drawn after the kill; 8+ runs, both lock states) while FULL-SUITE runs still strand — fully in the 13g/13k era, partially (1-of-6 bands) by 13e. This load-dependence was the entire "environment-gated tripwire" mystery: the covariate was suite context, never lock state. The A47c guard machinery (the change-gate + occasion-gated render restore) stays byte-unchanged as regression insurance; the pin now asserts the outcome contract (restore runs + the page ends drawn) rather than any particular kill shape. Treat any future change in this behavior as a point-release delta to re-measure, per §5's matrix.

**macOS 26.5.2 measured findings (the QoL round's find & replace, 2026-07-29 — bare `NSTextView`s, recorded before any fix code; pinned in `FindReplaceMeasurementTests`; the measurement's one home in code is `EditorViewModel.gateFindReplace`'s doc)**
- **An approved Replace All reaches the text storage as ONE coalesced transaction, and its gate is BATCHED.** Three matches across three paragraphs produced exactly one `didProcessEditing` with `editedRange = {4, 48}` and `changeInLength = 0` — a single range spanning both seams (`m1b_howTheApprovedReplacementsReachTheStorage`); and Replace All asks `shouldChangeTextInRanges:` ONE question carrying every range, with zero single-range calls (`m1m2_appKitAsksOneBatchedQuestionAndOurDelegateAnswersIt`). The whole finder round-trip ran synchronously inside `performTextFinderAction` (M5 — printed by the m1b measurement, not asserted). Consequence class: a pipeline that routes a storage edit by which block owns the edited range reads the coalesced edit as a desync (wired into the real model, it killed the measurement's process), and one boolean cannot apply some ranges and refuse others. **The rule:** find-replace is pre-checked all-or-nothing and re-driven one range at a time, last match first, through the ordinary input path. The same class as UIKit's composed `deleteBackward` (`ArmedEdit`'s doc). Re-measure at the next point release.
- **`NSTextView` answers `NSTextFinderClient`'s `shouldReplaceCharactersInRanges:withStrings:` PRIVATELY** — it declares no `NSTextFinderClient` conformance, so Swift sees no method to override and no `super` to call; a subclass method with that selector SHADOWS the private one, and NSTextFinder consults it before any replace (a NO means the characters are not replaced — `NSTextFinder.h`). It implements neither half of the search-boundary pair (`stringAtIndex:effectiveRange:endsWithSearchBoundary:`, `stringLength`). **The rule:** the Mac editor answers that question NO, always, and re-drives the replacements itself (`EditorTextView.shouldReplaceCharactersForFinder`; why: the entry above). Pinned by `m2b_whichClientSelectorsTheTextViewAnswers`. Re-measure at the next point release.

**macOS 26.5.2 measured finding (13f W12, 2026-07-30 — pinned in `PoolDragTests.theWholeAppKitDropSequenceReachesThePoolBranch`)**
- **AppKit's drag destination sequence is `draggingEntered` → `draggingUpdated` → `prepareForDragOperation` → `performDragOperation`, a `false` from `prepare` ENDS it — and `NSTextView`'s own `prepareForDragOperation` answers `false` for a pasteboard that carries only a custom type** (measured: entered/updated `.copy`, prepare `false`). So a custom-type drop routed only in `performDragOperation` is unreachable through a real drag: the copy cursor all the way in, then nothing — and a pin that calls `performDragOperation` directly is green over the bug. **The rule:** a text view that accepts a custom pasteboard type overrides `prepareForDragOperation` too (`EditorTextView`), and its pins drive the whole four-step sequence. Re-measure at the next point release.

**macOS 26 measured finding (17o batch c, the use-report round, 2026-09-08 — pinned in `TakePaneMeasureTests.aPaneThatLosesMostOfItsTextShrinksWithinOneTurn`)**
- **`NSTextLayoutManager.usageBoundsForTextContainer` is a HIGH-WATER MARK for as long as the document HOLDS text** — it grows and never shrinks while any text remains; it resets to the empty-line height (22 pt measured) only when the document becomes EMPTY (the c/d/e ladder's deciding pin, `TakePaneMeasureTests.aPaneEmptiedCompletelyDoesNotJumpBackToItsTallestHeight` — green on both sides, so the empty-document fallback is honest). After a 30-line take lost 25 lines through the real edit path the property sat at 1189 pt for six main-queue turns while the last laid-out fragment's bottom read 198; typing ten lines back moved the fragments to 608 and the property not at all. Neither `ensureLayout(for: documentRange)` nor an explicit `invalidateLayout(for: documentRange)` ahead of it moved the number. Only a fresh text container (a remount — her "empty gap… until you switch modes") starts the mark over. **The rule:** anything sizing a surface from that property inherits the ratchet; the pane component's ONE measurement brain (`PaneMeasurement`) now reads the laid-out fragments' bottom, falling back to the property only for the empty document (the one shape where the two differ). Eight steady-state shapes measured identical between the two readings; the per-edit cost against the SHIPPED old body is 0.186 vs 0.191 ms at 200 blocks and 0.574 vs 0.591 at 800 (the batch record's first "0.58 vs 0.41" compared two new-road candidates, corrected at the ladder). Four call sites consume the brain — two panes and two whole-post surfaces (`ReadPostViewModel.remeasure`, `InlineEditorSurface.remeasure`, the latter per keystroke). The full-document editor was NOT examined (13u2 item 1's pane-stability trace starts there).

**macOS 27.0 measured findings (18k, the runtime-hygiene run, 2026-09-25 — pinned in `JumpViewportLayoutTests`, `RefontGapTopTests`, `InlineHeightReportTests`)**
- **`textViewportLayoutController.layoutViewport()` MOVES THE CLIP on 27** by the height change its own layout pass causes (+29 pt / −23.23 pt measured), while the target line stays put — so a jump that scrolls and then lays out lands one line off, and a correction loop that judges convergence against the offset it REQUESTED (not where the clip now sits) reports success anyway. A plain flipped view and a bare `setFrameSize` do not move the clip; only the viewport layout does. **The rule:** after any scroll that is followed by `layoutViewport()`, re-read the clip; `JumpPrimitive.scroll(to:)` re-asserts once (a clamp at a shrunken maximum is not a displacement). `PaneSurface`'s render restore — the other `layoutViewport()` caller — was EXAMINED at 18l-b U3 (2026-09-27): **PROVABLY SAFE on 27.0**. A pane is never vertically resizable nor a scroll view's document, so its pass cannot resize it and moves no clip even over unmeasured growth (adversarial arm: fragments 2055 → 2080 under a fixed frame and a fixed clip); and every production road re-measures before the restore. Pinned as a point-release tripwire: `PaneRenderRestoreClipTests` (the restore reads every enclosing clip on both sides of its call).
- **A layout fragment's frame INCLUDES its paragraph's trailing spacing** (the last paragraph's has none), and `glyphOrigin.y` is the BASELINE measured from the line's top (14 of 17 pt Terminal, 17 of 22 pt Study). Consequence: "the line whose box holds the viewport's top edge" names the PREVIOUS paragraph's last line whenever the edge sits in a paragraph gap. **The rule:** the line being read is the first line whose baseline is on screen, in a paragraph with text (`FragmentLines.readingLineIndex`).
- **After a whole-document re-font, TK2 re-estimates the document height LOW**, and a settle that runs before the next display pass reads the stale frame — so any scroll RANGE computed once from the frame clamps short while the document grows under it (2,368 pt measured). **The rule:** read the maximum scroll live at every use, never once per jump.
- **The first full measure after a view enters its window, after a width change, or after an edit can differ from the settled layout** (11,182 → 10,929; 18,713 vs 19,344; one 20-pt line) — layout-history dependent. Surfaces without a convergence re-report (the inline editor) can keep the unsettled number (KnownIssues: the ~85-pt restore residual, owner 12). **Measured further at 18l U0 (2026-09-26): on 27.0 the inline editor's first full `.ensuresLayout` measure after a reflow can be 1–5 % off the layout the next display pass settles to** (bare rig 631 / 229 / 126 pt at 420 / 700 / 520 pt wide; the app 198 pt on a 23k-pt story), in BOTH directions — **the inline editor now re-reports on the display pass (the settle net: the last fragment's bottom read in O(1), edge-triggered, budget 8 per occasion; `InlineHeightReportTests`), and the ~85-pt residual row is CLOSED by it. Re-measure at 27.1** (the settle net's trigger assumptions are this point release's). Its mechanism, measured at VX-246: out-of-order partial layout (the VX-246 finding below).
- **On 27.0 a layout-forcing read that lays out a NEW paragraph right after an edit — outside any viewport pass — can make TextKit re-estimate the estimated stretch ABOVE a viewport island that floats on estimates** (a full storage replacement, then one island laid out, then ⌘↓) **and re-base the laid-out island in document space (+80…+662 pt measured, 18l-b U-B5) without moving the clip**; the viewport pass compensates the same kind of shift by moving the clip (18k C6), an edit has no such pass. **The rule: a road that writes storage with no restore step keeps the reading line itself** (Write's differential structural rewrite: `keepUntouchedReadingLine`, 18l-b U-B5; pins `WriteFloatingViewportTests` + `UntouchedLineKeeperTests`).
- **TK2 lays out a TRAILING run of blank lines SHORT: the LAST trailing blank line of a paragraph run measures ~10–20 pt less than a full line** (18l-c U5's #154 rider, 2026-09-28 — bare TK2 rig: `"A\n\n"` lays out 50 pt where three full lines stand 66; measured −10 pt Terminal / −20 pt Study in the app). Consequence: a live editor whose block stores ≥2 trailing blank lines (or a newline-only block) stands SHORTER than a resting tier that draws every blank line full — the block below moves UP on going live. Deliberately NOT mirrored into the resting tier (mirroring a wrong height breaks the day TK2 fixes it); pinned LOUD as 4 named known-issue cases (`IndexTierMetricsTests`) that fail if TK2 stops drawing it short. Adjacent measured fact from the same rider: a SINGLE trailing blank line lays out full-height, and TK2's paragraph spacing applies ABOVE the following paragraph too — the pane's style pays `paragraphSpacing = gap − lineSpacing` to draw the read tier's 8-pt gap (`IndexProseColumnTests` measures it in both voices). Re-measure both at 27.1.
- **SwiftUI may DETACH and RE-ATTACH an `NSViewRepresentable`'s view within one layout pass (a lazy column's reveal), and AppKit drops a detached FIRST RESPONDER to the WINDOW** (18l-c U7, 2026-09-28 — traced live: `willMove(toWindow: nil)` while first responder, then re-attach in the same reveal pass). A surface that claims the keyboard once, at attach, loses it silently — the take sits live, selected, on screen, with no keyboard. `PaneTextView` re-takes what it held on re-attach, and only when the window itself holds the keyboard (never steals; read panes never reclaim) — pinned four ways (`PaneFindFaceTests`), found red-first by the ⌘G integration pin.
- **HARNESS fact (the walk/test families): a mounted SwiftUI `ScrollView` whose position is BOUND (`.scrollPosition`) re-applies its last `scrollTo` target on relayout, undoing a programmatic `NSClipView.scroll(to:)`; and a synthesized `CGEvent` scroll wheel sent to its `NSScrollView` does not move it in a test host** (18l-c U8, 2026-09-28). A pin that stages "her scroll" there must END the landing first (`clearArticleLanding()`) and cannot de-realize a row by scrolling — the scroll-away state is staged through its owning door instead (the U8 R-2 restage is the worked example).
- **AppKit's paragraph-style FIXING is decided by OBJECT identity, and content-equal attribute dictionaries are uniqued PROCESS-WIDE** (18k C8). A storage whose paragraph-style object is already the one the fixing would apply reports a 1-char insertion as `{2,1}`, not the widened `{2,5}` this file's macOS-26 finding records — so the 13l widening pin measures object identity, and any surviving text stack in the same process can change its answer. **Test consequence:** a dropped mounted editor can outlive its test, held by the runner's long-lived main-thread autorelease pool under async test bodies; tear down (detach delegates, empty the storage) explicitly.

**macOS 27.0 measured findings (VX-246 U4/U4b/U4c, 2026-10-14 — VX-230's badges; probes 5–13 on bare TK2 rigs; pinned in `FanBadgePlacementTests`' two characterizations, `textKitReportsAnUnlaidFragmentAsZeroAndAZeroRectIntersects` and `textKitPlacesAFragmentLaidOutAheadOfItsPredecessorsOffItsSettledPlace`; the record `notes/plans/fixes/vx-246-mcp-door-fixes-ai-docs.md`, U4b's and U4c's traces)**
- **An unlaid fragment is no position.** A layout fragment TK2 has not laid out reports `layoutFragmentFrame == .zero` in the `.none` state (an ESTIMATED one reports a guessed frame). A WIDTH change returns every fragment to `.none`, after which a display pass lays out only the viewport and estimates the rest (a guess about 350 pt off on 50 paragraphs). A `.zero` rect offset by the container origin `intersects` any rect holding that point (CGRect's degenerate-rect rule), so unlaid blocks' badges piled at the first block (VX-230's dark disc). **The rule:** a frame read with `options: []` is a position only in `.layoutAvailable`.
- **A layout that runs AHEAD of unlaid predecessors poisons the next whole walk.** A mid-document `.ensuresLayout` enumeration, or a viewport pass over a mid-document window, places those fragments at estimated offsets, and a following whole `.ensuresLayout` walk does NOT re-position them (996 pt off cold, 1,662 pt after a 700 → 420 width change, 1,600 pt after a scrolled-deep pass, on 120 paragraphs). The next viewport pass re-positions every fragment to the settled layout, and a whole walk with nothing laid out ahead of it is exact. This is the mechanism of the 18l first-measure finding above. **The rules:** never force layout from a mid-document location on a whole-post surface; read geometry after the whole walk, and again after the settle net's heal (the inline editor re-runs its badge pass at the end of every remeasure, the heal's included). Re-measure at 27.1.
- **HARNESS fact (the walk/test families): a run loop nested in a main-actor test runs no main-queue hop.** Swift Testing runs a `@MainActor` test's body as a main-actor job, inside a main dispatch queue callback, and a run loop nested there (`RunLoop.main.run(until:)`) services display passes and timers but runs NO `DispatchQueue.main.async` block; an `await` (one `Task.yield()`) does. A pin that pumps the run loop and expects a queued hop (a remeasure, an overlay settle, the settle net's heal) to have run is reading the transient before it (probe 11; the sweep of such pins is VX-333).

**macOS 27.0.1 measured finding (VX-601 batch A2, 2026-10-27 — 15 offscreen probes on bare rigs; pinned in `CaretPressTests`; the record `notes/plans/fixes/vx-601-run-takes-editor-quick-fixes.md`)**
- **On the classic mouse road (any `NSTextView` subclass that overrides `mouseDown`, which drops TK2's selection gesture recognizers), a SETTLED empty selection counts as covering the character after it for the drag-or-select decision** — a press held ~0.15–0.2 s on that character's glyph starts a text drag of the EMPTY selection (AppKit's `dragSelection` returns false at once: no image, no pasteboard, no session), so nothing selects and nothing is reported. A quick press-and-move still selects, which makes it read as intermittent. TK1 never does this; editable or not, key window or not, makes no difference. During a drag AppKit posts NO selection notification at all — exactly one arrives at mouse-up. **The rule:** a text view on the classic road moves a lone caret silently off the pressed character (`stillSelecting: true`) right before `super.mouseDown` (`Surface/CaretPress.swift` is the one shared rule; both `PaneTextView` and `EditorTextView` wire it). Re-measure at the next point release per §5.

**macOS 27.0.1 measured finding (VX-1076, the VX-1082 run's batch E, 2026-11-25 — offscreen probes on bare TK1 and TK2 `NSTextView`s; pinned in `WordDeleteKeyTests` and `WordDeleteRuleTests`; the record `notes/plans/fixes/vx-1082-nov-24-fixes.md`)**
- **`deleteWordBackward:` / `deleteWordForward:` delete EXACTLY to `NSAttributedString.nextWord(from:forward:)`** — equal at every legal caret over 558 caret × direction cases (URLs, apostrophes, emoji, CJK, markdown punctuation, CRLF; the only disagreements were carets inside a composed sequence or between a CRLF's halves, where no caret parks), TK1 and TK2 alike, and both call the ordinary gate once (`shouldChangeText(in:replacementString:)` → the plural form) before writing. **That walk crosses line breaks**: it passes over every non-word character, a newline included, before it takes a word, so from `organize.⏎- [ ] |` the system deletes `organize.⏎- [ ] ` and from `foo|⏎bar` forward it deletes `⏎bar`. This is §3's "word-deletion range logic only behaves at end-of-word" in its measured form. **The rule:** both writing surfaces override the two selectors and consult `Surface/WordDelete.swift` — the system's press wherever its range stays on the caret's line, else the line's own characters or the line break alone, never a block seam. Re-measure at the next point release: if the walk ever stops at a line break, the rule's `.system` arm takes every press and it becomes a pass-through.

**macOS 27.0.1 measured findings (VX-788 — a bare rig, mounted boards, and a natural-cycle probe that forces no layout; pinned in `PaneFirstWidthTests` and `TakesArticleScrollTests`; the records `notes/plans/vx-1170/design-vx-788.md` and `notes/plans/vx-1170/unit-4-pane-guard.md`)**
- **A text view built at a zero frame with `widthTracksTextView` lays every paragraph out as ONE UNWRAPPED LINE** (its container is −12 wide at a 6-pt inset): a pane's measure taken before SwiftUI gives it width is right only for text that never wraps (one paragraph 29 pt Terminal / 34 Study whatever its length; thirty short lines 725 / 904, which is also their real height). **And a `@State` write made inside `makeNSView` is not applied to the first layout:** the representable is first placed at the frame computed before the write (a 400 × 24 frame at the width hook even when the install wrote 257), and the write itself is SwiftUI's "Modifying state during view update". **The rule:** a pane publishes no height it did not measure at a real width — a re-made pane publishes its REMEMBERED real height instead (`PaneHeightMemory`), on the next main-queue turn, outside the view update; its first measured height is the width hook's. Re-measure both at the next point release.
- **In the app's own display cycle a fresh pane is usually committed at its REAL height from its first frame:** the width hook's state write, made inside the pane's `layout()`, is applied before Core Animation commits that pass. The exceptions measured are all Compare's: panes it RE-MAKES when its order toggle turns on over a re-ordered pair were read at the 24-pt seed for one committed pass, 4–5 ms before their real heights, in some of the probe's runs and not in the others; and in the app a first Compare mount, and peer columns opened after it, listed their panes at 24 pt about a millisecond before their real heights, where a later mount and two dozen toggles listed none. Not shown: why the runs differ, and whether such a frame reaches the display. An EMPTY pane settles at the empty line's 29 / 34 pt; its first listed frame was that height in the probe and in Study in the app, and the 24-pt floor in Terminal in the app, with 29 in the same millisecond. The instrument is the DEBUG commit trace (`VARIORUM_TRACE_PANE_COMMITS=1`, `PaneCommitTrace`).
- **A lazy column lays out a row it has made and not yet placed only when that row's pane changes state.** On the Takes article's remount, the scroll restore's first `scrollTo` at a row the column had not realized (her row, remembered 30 pt above the fold) landed the row 23 pt high — wholly above the fold — and SwiftUI had made its pane without placing it. With a height published before the pane had width, the row was laid out off-window and reported a frame, the restore re-aimed, and the row came into the fold; with nothing published it was never laid out, never reported, and the restore (which re-aims only at rows that report) left the page where the row could not be seen. **The rule:** a re-made pane publishes its remembered real height before width; a first-ever mount still publishes nothing before width. Pinned by its consequence, `TakesArticleScrollTests.aShortRowStraddlingTheFoldComesBackAboveIt` (a harness cannot build the unplaced row on demand). Re-measure at the next point release.

**iOS 26.2 measured findings (VM-78, the mobile catch-up's wave 1, 2026-11-19 — the phone suites' simulator, iPhone 17 Pro / iOS 26.2; read by test-side instruments that left the tree before the run's gate, so neither is pinned in the tree; the record `notes/plans/fixes/vm-78-fixes-to-whats-there.md`, whose commits carry the instruments)**
- **The iOS fixing finding above reaches the REPORT an unarmed replace is routed by, and whether it widens is not stable.** A replace through UIKit's text-input door (`UITextView.replace(_:withText:)` → `UITextInputController` → `NSTextStorage coordinateEditing:` → `processEditing`) consulted the delegate's `shouldChangeTextIn` in none of 24 acts (a hardware keyboard connected), so each edit arrived with no arming. Replacing the five-character word at offset 1 of a one-line block, the storage's `willProcessEditing` range was exactly the change while its `didProcessEditing` range ran past the line's terminator: "hi" `{1,2}` → `{1,5}`, "hello there" `{1,11}` → `{1,14}`; "Hello" stayed `{1,5}` → `{1,5}` on one iteration and widened to `{1,8}` on the next iteration of the same case. Widened in five of six replaces made in the same turn as `becomeFirstResponder`; exact in all six made after a waited turn and the keyboard bar's presentation. `willProcessEditingNotification` carried the exact range on the same replace. A router that reads the post-fixing report sees the widened one cross into the next block. Which device roads arrive unarmed, and how often their reports widen, was not measured; VM-24's own run measures that on a device and owns the routing it meets (`notes/plans/vm-24-unwarned-edit-routing.md`; the record's BATCH C, "WINDOW (3) — RESULTS" and "VM-24 — the mechanism, its reach, and the options").
- **A FORCED mid-document read is a frame TextKit later moves; inside the same layout pass, after the text view's own layout, an UNFORCED read is already placed — a measurement, not a recipe.** On a 150-block note with every 7th block fanned (22; 33,812 pt of live content; a 700-pt viewport), first-line frames read with `.ensuresLayout` from each block's own offset at load stood off an idealized whole layout by up to 9,276 pt (mean 4,716 pt, all 21 that were off screen); the load stepped 1,095.25 pt per fanned block where the settled layout steps about 1,551. TextKit moved those fragments as its viewport passes laid out the text above, so an overlay kept at such a frame stood 1,260 pt from its own block, beside another block's text, and overlays placed by forced reads before TextKit's viewport layout of that pass stood exactly 74 pt short of their own line in 11 of 11 such cases on screen. Read from a zero-size subview's `layoutSubviews` — the first subview laid out after the text view's own, inside the same pass, reached at 61 of 61 scroll stops — TextKit had already laid out the new viewport, and the unforced first-line read (`options: []`) equalled the after-settle read in 118 of 118 reads of the fanned blocks in the chrome's band, and the idealized layout in all 28 on screen. "Settled" held only on screen (below it, 28 of 90 reads were still estimates after the settle, 74 or 264 pt short), and laid out is not placed (a fragment read at 6,133 pt sat at 6,207 after the next viewport pass). A first fix built on that moment — every read scoped to TextKit's own viewport, a second read from such a subview — went clean on the stepped scroll and FAILED its stage window on the jump road (after `jumpToBlock`, fanned blocks stood on screen with no badge in 17 readings, and four far jumps did not land their target), so this records when a read is placed, not how to keep an overlay placed; VM-17's own run owns that (`notes/plans/vm-17-chrome-geometry.md`; the record's BATCH C "WINDOW (3) — RESULTS", BATCH D's trace, its settle measurement and "THE WINDOW AND HER RULING", and round 3's final calls, `notes/plans/fixes/vm-78-ladder-round3.md`).

**iOS 26.2 measured findings (VM-24, with VM-243 riding, 2026-11-20 — the phone suites' simulator, iPhone 17 Pro / iOS 26.2; pinned in `MobileUnarmedEditRoutingTests`, `MobileChangedCharactersCaptureTests`, `MobileMarkdownCaretTests` and `MobileTypedTextFaceTests`; the record `notes/plans/vm-24-unwarned-edit-routing.md`)**
- **The storage delegate's FIRST callback carries the characters that changed, on UIKit's own input roads too.** `textStorage(_:willProcessEditing:range:changeInLength:)` reported exactly the change on a `UITextView.replace(_:withText:)` (the gate-less road of the VM-78 finding above) and on a direct storage replace, while `didProcessEditing` of the same pass reported the range widened through the paragraph's terminator; on a dedicated simulator's software keyboard it fired for all 55 edits of a walk (keys, two autocorrections, a paste), none of them widened. **The rule: an edit no arming describes is routed from the first callback's range, never from the post-fixing report alone** (`MobileChangedCharactersCapture`: kept only for a pass that changed characters, taken and cleared at EVERY second callback before the model is called, accepted only when its delta equals the report's and its range lies inside the reported one; with none kept, the report routes as before). It cannot loosen a refusal: the pre-fixing range is the pass's union, so a change that truly spans a block still spans it. **For a pin of this road the deterministic construction is a font-only attributed insert inside a block that has a block after it** — the inserted run carries no paragraph style, so fixing must write one and the report is widened every time, whatever earlier suites left in the host. Whether every DEVICE road reports through the first callback is the edit trace's "no capture" count on her phone (expected 0). The Mac's `fallbackVerdict` still reads the post-fixing range (VX-1031).
- **A typed character takes the font and ink of the character before the caret, and never a custom attribute.** After a face-marked `"- "`, typed words read the marker's ink WITHOUT `MarkdownFace.faceAttribute`; after a heading line, the next line read the heading's font; the inheritance ran from character to character, through a Return, into the next paragraph and into the open tail, until a write with the base attributes landed. Consequence class: any face that marks its own runs with a custom key and clears only marked runs leaks its font and ink into text typed after a marked run — iOS drops the mark and keeps the look (AppKit keeps the mark, so the Mac's clear resets it). **The rule: on iOS the face is derived where the text lands** — reset exactly the changed characters to the base font and ink before re-deriving the line's face, equality-gated so plain prose typed in plain prose makes no attribute edit, never widened to the report, never the paragraph style or the block identity (`MobileTypedFace.reset`).

**iOS 26.2 measured findings (VM-260, with VM-281, 2026-11-25 — the keyboard the NEXT text input gets; the phone suites' simulator, iPhone 17 Pro / iOS 26.2; pinned by `MobileKeyboardRevealUITests`' four tests, re-run after every iOS point release; the trace is `notes/plans/fixes/vm-260-phone-look.md`, the F-1a-W1 block, A-260-15 and the merge gate's G-3)**
- **A keyboard taken down while its first responder wore an `inputAccessoryView` under-reports the NEXT keyboard by that accessory's height — in BOTH SwiftUI's keyboard avoidance AND UIKit's `keyboardLayoutGuide`.** The road: a note's editor up with its 52-pt keyboard bar, Back with the keyboard still up, then a SwiftUI `TextField` (the Library's search) takes a keyboard: the band and its bottom bar stood 52 pt low, under the keyboard's glass (measured from captures: the bar's foot at 591 vs the glass at 539). The same shape as FB20386257 (Apple Developer Forums 802159). Because the guide carries the stale height too, a guide-based floor cannot see it. **The cure is at the editor:** the text view takes its accessory out of UIKit's input views (`inputAccessoryView = nil` + `reloadInputViews()`) while it still holds the keyboard, inside `resignFirstResponder`, parks the same bar, and puts it back in `becomeFirstResponder` before super (`MobileEditorTextView`, VM-281). UIKit reads a responder's input views only as it becomes first responder and at `reloadInputViews()`.
- **A keyboard first raised DURING a navigation pop is invisible to SwiftUI's avoidance; UIKit's keyboard guide does see it.** The road: Back from a note to the Library, whose search field restores its own focus during the pop (the keyboard slides in with the incoming page): the band stayed at rest under the keys (G-3). The shell's keyboard floor (`MobileKeyboardFloor`) lifts the band by the guide when SwiftUI's avoidance never met that keyboard; its at-rest gate holds only for a keyboard SwiftUI had already avoided (a keyboard leaving).

**Spell check / completion**
- Continuous spell checking + the word-completion popover has crashed NSTextView (reproducible
  with the debugger attached). Have a toggle to disable continuous spell checking while
  diagnosing crashes in the editor.

---

- **macOS 27.0.1 — the text view's own display pass never runs after a frame-constant storage edit (VX-677/VX-668, measured).** A TK2 `NSTextView` renders its text in its own subviews (`_NSTextContentView` → one `_NSTextViewportElementView` per laid-out fragment, beside `_NSTextSelectionView` and `_NSTextRenderingSurfacesGroupView`); a storage edit that leaves the text view's frame unchanged — a programmatic replace or `insertText` — never runs the text view's own `viewWillDraw` and never sets its `needsDisplay` (probed: 0 calls over five display passes; a frame-growing edit: 2). Setting `needsDisplay = true` makes the next run-loop display cycle run it. **The rule: a consumer of the text view's own display pass must make that pass certain after an edit it waits on.** (The N14 settle hop's consumers are the class — VX-702; the probes are quoted in `notes/plans/fixes/vx-677-editor-panes-ai-door.md`.)

## 4. Defensive practices & flags — set these from the first editor commit

1. **Opt into TK2 explicitly at init**: use the `NSTextView(..., usingTextLayoutManager: true)`
   constructor. Don't rely on the default.
2. **Never touch TK1 APIs**: no `.layoutManager`, no `NSLayoutManager`, no TK1-era overrides.
   Each is a potential silent-downgrade trigger, and one of them (`.layoutManager`) is a
   *guaranteed* trigger on macOS 26.
3. **Install the fallback canary**: subscribe to `willSwitchToNSLayoutManager` /
   `didSwitchToNSLayoutManager` and log + assert. A fallback should never happen silently in
   your build; if it does, you want to know exactly which edit/attachment/API triggered it.
4. **Map blocks to paragraph elements**: keep block boundaries snapping to paragraph/sentence
   marks (already your plan) so you never need a custom `NSTextElement`.
5. **Keep decorations off the live editor** where you can: highlight/diff on the read-only
   render tier; the live `NSTextView` should carry as little custom rendering as possible.
6. **Deployment target is macOS 26** (author decision 2026-07-06, no older-OS support):
   build SDK, deployment target, and the machine you run on all match, so SDK-gated
   behaviors (like the `.layoutManager` downgrade) are always live in what you test —
   nothing hides until a customer's OS reveals it.

---

## 5. Per-version test matrix

Because behavior is version-gated, validate the editor core against, at minimum:

| OS | Where | What it proves |
|----|-------|----------------|
| The current macOS install (M3 — dev = acceptance) | build + iterate + run the real app | everything: logic, fallback behavior, viewport perf, Liquid Glass |
| After each macOS point-release update | same M3, re-run the milestone checks | catches TK2 regressions introduced mid-cycle — never trust a pre-update result |

For each editor milestone (and after each macOS update), re-run: (a) does it ever silently drop to
TK1 (canary), (b) does scroll-to-location + height stay stable on a 50k-word post, (c) do
live highlights draw and update, (d) do split/merge selections resolve correctly at boundaries.

**The re-check list — the `TK(…)` tags.** Every measured, version-keyed TextKit 2 / AppKit / UIKit / SwiftUI fact in the editor-seam code carries a greppable tag as the first line of its comment block — `TK(<OS> <version>; pin: <Suite>.<test or suite>)`; `grep -rn 'TK(' App/` lists them. After each point release, run each row's pin (a `pin: none` row is re-measured by hand, its tag says where), and move the tag's version forward when the fact still holds; a fact that changed is a §3 entry. The rows below are the editor-seam files' (VX-1141); tags added elsewhere join this table.

| Tag site | The fact | Version | Pin |
|---|---|---|---|
| `JumpPrimitive` header | `relocateViewport(to:)` moves the viewport, never the scroll view (banned) | macOS 27.0 | `Spikes/TK2Spike` check `4.scrub` |
| `JumpPrimitive.lineSpan` | enumerating fragments FROM the document's end location yields none | macOS 26 | `LandingOffsetTests.aBareArrivalAtTheNotesEndTheViewportAlreadyShowsDoesNotScrollThePage` |
| `JumpPrimitive.findBarInsets` | a shown find bar (32 pt) overlays the clip's top and reports it through the clip's `contentInsets` (top 32 · bottom 6) | macOS 27.0 | `LibrarySearchLandingTests.aMatchInTheNotesFirstLineIsNotHiddenUnderTheBar` |
| `JumpPrimitive.jump` (`maxScroll`) | after a whole-document re-font TK2 re-estimates the note LOW; a scroll range taken once goes stale | macOS 27.0 | `JumpViewportLayoutTests.aJumpWhoseOwnLayoutGrowsTheDocumentStillLandsItsLine` |
| `JumpPrimitive.jump` (`scroll(to:)`) | `layoutViewport()` moves the clip by its own pass's height change | macOS 27.0 | `JumpViewportLayoutTests.aJumpIntoEstimatedGeometryLandsItsLineAtTheViewportTop` |
| `LongBlockLayout` (planner doc) | one long block is one large height GUESS until laid out (367 pt phantom at 3,000 words) | macOS 26.4.1 | `LongBlockLayoutHostedTests.aPassCollapsesThePhantomOfALongBlock` |
| `LongBlockLayoutState.handled` | TK2 keeps a block's layout across scroll travel, but a width reflow returns it to ESTIMATED | macOS 26.4.1 | `LongBlockLayoutHostedTests.theSameBlockIsNeverLaidOutTwiceAtOneWidth` |
| `LongBlockLayoutState.handled` | a typed insertion leaves its block `layoutAvailable` | macOS 26.4.1 | none |
| `runLongBlockLayoutPass` (the nudge) | a display pass does not shrink the frame after `ensureLayout`; `needsLayout` re-frames from `usageBoundsForTextContainer` | macOS 26.4.1 | `LongBlockLayoutHostedTests.thePassAsksForTheRefreshItNeeds` |
| `EditorFind` (`performFind`) | the finder round-trip is synchronous inside `performTextFinderAction` (M5) | macOS 26.5.2 | none (printed by `FindReplaceMeasurementTests.m1b_…`) |
| `EditorFind` (`gateFindReplace`) | an approved Replace All is ONE coalesced storage transaction (M1b) | macOS 26.5.2 | `FindReplaceMeasurementTests.m1b_howTheApprovedReplacementsReachTheStorage` |
| `EditorFind` (`gateFindReplace`) | Replace All's gate is one batched multi-range question (M1) | macOS 26.5.2 | `FindReplaceMeasurementTests.m1m2_appKitAsksOneBatchedQuestionAndOurDelegateAnswersIt` |
| `EditorFind` (`gateFindReplace`) | the finder calls its client with an EMPTY range set rather than skipping the call | macOS 26.5.x | `TakesFindReplaceTests.theActSpeaksWhenThereIsNothingToReplace` |
| `EditorTextView.isSoftNewline` | ⇧⏎ has no binding of its own: both keys dispatch `insertNewline:` and type a plain LF | macOS 26 | `ReturnKeyTraceTests.shiftReturnDispatchesInsertNewlineExactlyAsReturnDoes` |
| `EditorTextView.shouldReplaceCharactersForFinder` | `NSTextView` answers the finder's client selector privately; a subclass shadows it | macOS 26.5.2 | `FindReplaceMeasurementTests.m2b_whichClientSelectorsTheTextViewAnswers` |
| `EditorTextView.onWindowChange` | SwiftUI realizes an Outline note's `InlineEditorSurface` twice and never dismantles the orphan (never in a window) | macOS 26 | `EditorRouterActiveTests.anOrphanViewNeverClaimsActive` (pins the consequence) |
| `EditorTextView.appliedHeight` | AppKit hands the current frame size back to `setFrameSize` on some passes | macOS 26.5.2 | `TypewriterRoomReachabilityTests.theRoomNeverSwallowsAShortPostsText` |
| `EditorTextView.lastLineBottomForRoom` | `usageBoundsForTextContainer` reads SHORT of drawn text on a tall note; `isVerticallyResizable` floors the frame at the viewport | macOS 26.5.2 | `TypewriterRoomReachabilityTests` |
| `EditorTextView.prepareForDragOperation` | the drag's four steps; `prepare` answers false for a custom-type-only pasteboard | macOS 26.5.2 | `PoolDragTests.theWholeAppKitDropSequenceReachesThePoolBranch` |
| `EditorTextView.mouseDown` | on the classic mouse road a settled caret covers the next character; a held press drags the empty selection | macOS 27.0.1 | `EditorCaretPressTests` |
| `TypewriterScrollView` (mechanism history) | `contentInsets.bottom` breaks hit-testing; `constrainBoundsRect` moves no document-rect limit | macOS 26.5.2 | `TypewriterRoomReachabilityTests.theRealScrollPathsMeasured` |
| `TypewriterScrollView.keepCaretClearance` | a minimal reveal leaves 30 pt below the last line (24 inset + AppKit's ~6 pt strip) | macOS 26.5.2 | `TypewriterRoomReachabilityTests.typingNearTheBottomKeepsAboutTwoLinesOfAirBelowTheCaret` |
| `TypewriterScrollView.keepCaretClearance` | at `didChangeText` the just-edited fragment's layout is invalid; an unforced read yields no geometry | macOS 26.5.2 | `TypewriterRoomReachabilityTests.typingNearTheBottomKeepsAboutTwoLinesOfAirBelowTheCaret` |
| `EditorSurfaceController.renderFull` | after a full storage replace the text view's frame is still the pre-fill height | macOS 26 | `LandingOffsetTests.aColdMountRestoresTheSessionScrollAnchorAtTheSettleHop` |
| `EditorViewModel` (after `adoptRewrite`'s audit) | a rewrite that keeps the text view's frame never runs the text view's own display pass | macOS 27.0.1 | `RestoreLandingRewriteHopTests.aLandingTakenBeforeAFrameConstantRewriteLandsWhenTheWordsArrive` |
| `EditorViewModel.storageDidEdit` (the markdown caret's note) | during `insertText`, `didProcessEditing` sees the PRE-edit selection; the selection change is posted only after `processEditing` completes | macOS 27 | none (a headless probe, not committed — `notes/plans/fixes/vx-282-editor-notes-fixes.md`, "A measured fact the design rests on"; dated 2026-10-13, no point release named) |
| `EditorViewModel.stampProjection` | storage fixing widens a paragraph-end insertion's report through the terminator (object-identity dependent — 18k C8) | macOS 26 | `MacIdentityAuditWiringTests.aKeystrokeNeverStampsItsSeparator` |
| `EditorViewModel.revealLanding` | a landing runs before TK2 has laid out the document below the viewport; a caret-reveal scroll steers by the height ESTIMATE and lands short (the hybrid jump forces the one target fragment and corrects) | macOS 26 | `LandingOffsetTests.aSeededCaretFarDownALongNoteArrivesInsideTheVisibleRect` (pins the consequence; its red measured an UNREVEALED caret — y 6930, 6,211 pt below the viewport) |
| `EditorViewModel.keepingReadingPosition` | AppKit keeps the scroll offset in points across a whole-document re-font; a SHRINKING re-font clamps the clip to the bottom (the typewriter room), and a clamp never self-heals (305.5 → 11.0 pt of drawn prose on a 212-block note) | macOS 26 | `RefontViewportTests.herFixtureGestureLeavesThePageDrawn` (its red is the measurement) |
| `EditorViewModel.updateCaretContext` | AppKit moves the caret and posts the selection change INSIDE a storage transaction | macOS 27.0.1 | `WriteWordCountFlipTests.flippingATakeTwiceKeepsTheNotesWordCountTrue` |
| `EditorViewModel.refreshBadges` | an unlaid fragment reports a `.zero` frame in `.none`; a `.zero` rect intersects | macOS 27.0 | `FanBadgePlacementTests.textKitReportsAnUnlaidFragmentAsZeroAndAZeroRectIntersects` |
| `EditorViewModel.refreshBadges` | a forced layout from mid-document places fragments off their settled place | macOS 27.0 | `FanBadgePlacementTests.textKitPlacesAFragmentLaidOutAheadOfItsPredecessorsOffItsSettledPlace` |
| `EditorViewModel.refreshBadges` | a take flip's replaced paragraph is unlaid at the executors' synchronous read | macOS 27.0.1 | `TakeChoiceBadgeTests.aTakeChosenInWritesPanelKeepsItsBadge` |
| `EditorViewModel.topVisibleOffset` | a layout fragment's box runs through its paragraph's trailing spacing; the baseline is `glyphOrigin.y` | macOS 27.0 | `RefontGapTopTests.theCaptureAtAGapTopNamesHerLine` |
| `EditorViewModel.placeBelowTheLastLine` | `textLayoutFragment(for:)` finds no fragment for a point below the last one, so `topVisibleOffset` answers nil with the viewport's top edge below the last line (at maximum scroll the last line is at the top and it answers) | macOS 26 | none (measured as the red recorded in `TypewriterRoomReachabilityTests.aWidthReflowKeepsHerInTheRoom`'s doc — nil at every depth, before the room moved inside the frame; `NoteOpenLandingTests.aReopenOfANoteLeftRestingBelowItsLastLineComesBackThere` leans on it) |
| `EditorViewModel.keepUntouchedReadingLine` | a layout-forcing read after an edit re-bases a floating viewport island under an unmoved clip | macOS 27.0 | `WriteFloatingViewportTests.aTailReturnOnAFloatingViewportLeavesTheLinesAboveItStill` |
| `TakesArticleScroll.ArticleLandingStep` | a lazy column's rows report placeholder frames first; a bound `ScrollPosition` is re-applied on relayout; `scrollTo` an unrealized row is a no-op | macOS 26 | `TakesArticleScrollTests.aLongNoteEnteredOnAFarBlockRevealsItWithoutHaulingItToTheTop` |
| `TakesArticleScroll.landingTargetJustMoved` | a growth SwiftUI lays out itself reports the ROW first and the column's height after (or not at all) | macOS 27.0.1 | `TakesLateRemeasureReaimTests.aLateGrowthHerRowReportsFirstIsReaimedAtHerRowsReport` |
| `TakesArticleScroll.reaimWhereTheColumnReEstimated` | a lazy column's estimate swings across open and closed fans (5190 → 2121 → 5190) | macOS 27.0.1 | `TakesSeededEntryLandingTests.openTakesEnteredOnAnotherBlockLandOnceAndStay` |
| `TakesArticleScroll.articleRowFramesMoved` | the scroll geometry hook runs BEFORE the rows report their new frames | macOS 26 | `TakesArticleScrollTests.theSessionsMemoryFollowsTheRowsFrameReports` |
| `TakesArticleScroll.articleRowFramesMoved` | SwiftUI de-realizes a row without a final frame report | macOS 26 | `TakesArticleScrollTests.theMemoryFollowsTheRowsWhenTheRememberedRowLeaves` |
| `TakesArticleScroll.ArticlePlace.anchorY` | `ScrollViewProxy.scrollTo` honours a unit point below 0 linearly; a row taller than the viewport aligns to its TOP | macOS 26 | `TakesArticleScrollTests.aShortRowStraddlingTheFoldComesBackAboveIt` |
| `TakesArticleScroll.ArticleRestore` | the first geometry event precedes `onAppear` | macOS 26 | `TakesArticleScrollTests.theRestoreReadsTheMemoryEvenWhenTheFirstGeometryPrecedesAppear` |
| `TakesArticleScroll.ArticleRestore` (`.holding`) | the lazy column's re-resolution lands a row at `into · (1 − rowHeight/viewport)` | macOS 26 | `TakesArticleScrollTests.aLongRowAtTheFoldComesBackWhereItSatNotAFractionOfIt` |
| `PaneSurfaceRepresentable.Coordinator.install` (`measure`) | a `PaneTextView` made at a zero frame measures every paragraph as one unwrapped line (its container is −12 wide) | macOS 27.0.1 | `PaneFirstWidthTests.aPaneMadeAtAZeroFrameMeasuresEveryParagraphAsOneUnwrappedLine` |
| `PaneSurfaceRepresentable.Coordinator.install` (`measure`) | a `@State` write made in `makeNSView` is not applied to the first layout — the view is first placed at the frame computed before the write | macOS 27.0.1 | `PaneFirstWidthTests.aStateWriteMadeInMakeNSViewIsNotAppliedToTheFirstLayout` |
| `PaneSurfaceRepresentable.Coordinator.publishRememberedHeight` | a lazy column lays out a row it has made and not yet placed only when that row's pane changes state | macOS 27.0.1 | `TakesArticleScrollTests.aShortRowStraddlingTheFoldComesBackAboveIt` (pins the consequence) |
| `TakesFindController.open` | SwiftUI runs a `.commands` Button's action inside the key event's own `NSApp.sendEvent` dispatch (`NSMenu performKeyEquivalent:` → `_performKeyEquivalentForItemAtIndex:`), `NSApp.currentEvent` the key-down; a local monitor armed in the action sees the events already queued behind the key | macOS 27.0.1 | none (the probe `notes/plans/vx-1170/probes/fw3-commands-dispatch-probe.swift.txt`, re-run by hand) |
| `TakesFindKeyHold.handToTheField` | local monitors run INSIDE `NSApp.sendEvent` for dequeued events, the most recently added first, and an event one consumes reaches none of the others | macOS 27.0.1 | `TakesFindKeyHoldTests.whenTheFieldTakesTheKeyboardTheKeptKeysAreTypedThereInOrder` (its order and hand-over; NOT that a dead key composes on this road — ⌥e then e typed 200 ms after ⌘F reached the field as "e", every time, and as "é" at 400 ms or with the field already holding the keyboard; which road delivered it is not traced, `notes/plans/vx-1170/acceptance-walk.md`, THE RE-WALK) |
| `TakesFindKeyHoldRule.typed(_:layout:)` | `UCKeyTranslate` with a dead key waiting: a key that does not compose produces the accent followed by the key's own output (⌥e ⏎ → `´\r`), a composing key the composition alone (é) with the dead-key state left NON-ZERO after it (65536), and another dead key the first accent alone with the state left at the second's own (⌥e ⌥u → `´`, state 4) | macOS 27.0.1 | `TakesFindKeyHoldTests.aDeadKeyComposesWithTheKeyAfterItOffTheField` (the probes `notes/plans/vx-1170/probes/r3f-deadkeys-probe.swift.txt` and `fw3-deadstate-probe.swift.txt`) |
| `TakesFindBar` (the field's submit) | `NSApp.sendEvent` — and `NSWindow.sendEvent` — never make the event they send `NSApp.currentEvent`, which stays the last event DEQUEUED; a re-sent key's flags must be carried beside it | macOS 27.0.1 | `TakesFindBoardTests.aKeptShiftReturnStepsBack` (pins the consequence; the fact is the probe `notes/plans/vx-1170/probes/currentevent-probe.swift.txt`, re-run by hand) |
| `EditorEditRouting` (`ArmedEdit`) | UIKit's `deleteBackward` composes a delete and a re-insert inside one coalesced transaction | iOS 26.6 | none (crash-stack evidence — `notes/plans/mobile-round-2-crash-trace.md`) |
| `EditorEditRouting` (`exactCost`) | storage fixing widens an insertion's reported range (`{2, 5}` for one character) | macOS 26 | `MacIdentityAuditWiringTests.appKitWidensAnInsertionsReportedRangeToTheParagraph` |
| `EditorEditRouting` (`exactCost`, `describes`) | the same widening on iOS, location fixed and length grown | iOS 26.2 | `MobileUnarmedEditRoutingTests.anUnarmedEditWhoseReportIsWidenedPastItsBlockRoutesToItsBlock` |

---

## 6. Strategic escape hatch

Several serious text-editor developers have concluded TK2 is not the right tool for a heavy
editor and either dropped to CoreText + a custom layout manager, adopted **STTextView** (which
has already worked around most of the bugs above), or left the native stack entirely. You have
good architectural reasons to stay on TK2 — viewport lazy layout is exactly what your perf
invariant needs — so this isn't a reason to switch. But keep STTextView bookmarked as both a
reference implementation and a drop-in fallback: if the viewport/scroll work in §2 proves
intractable on your timeline, adopting its layer is far cheaper than building a CoreText engine
from scratch.

---

*Sources: Marcin Krzyżanowski (STTextView repo + "TextKit 2 — the promised land"),
Michael Tsai's blog roundup, Christian Tietze, Apple's WWDC22 "What's new in TextKit and text
views," and Apple Developer Forums threads. Re-verify any specific FB item against the current
OS build before designing around it — status flips between releases.*
