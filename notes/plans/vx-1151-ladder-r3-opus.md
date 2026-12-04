# VX-1151 — ladder round 3, the cold review (opus-reviewer, REVIEW_PROMPT verbatim)

*The reviewer's final report, committed by the orchestrator as delivered (the round is read-only for the reviewer). Tip reviewed: `3c0c34102` against main `920121086`. Dispositions are the plan's §9.*

---

VX-1151 ladder round 3: cold review by opus-reviewer, run on REVIEW_PROMPT verbatim. I edited nothing. Please land this as `notes/plans/vx-1151-ladder-r3-opus.md`.

**What I reviewed**
- The tip `3c0c34102` on `vx-1151-lanes-colour-polish` against main `920121086`. That is the whole run, with the round-2 fixes (`16801a4d9..3c0c34102`) read line by line.
- My anchor was the round-1 and round-2 findings files and the plan's §9 dispositions.
- The plan has no "Review foci" section, and there is no `phase-VX-1151-*` brief.

**Your QUIET window.** From your notice on, I ran no `swift test`, build, xcodebuild or probe. I ran nothing before it either. Everything below was found by reading. Where a run is needed, I say so.
- I used one Sonnet lookup for external facts. It was briefed to compile and run nothing, and it reports it ran nothing: it read SDK headers and fetched web pages only.

**Fable scope: clear.**
- No file under `Sources/VariorumCore/Sync/`.
- No custody or keychain code.
- No editor-seam file: no `EditorTextView`, `BlockRangeIndex`, `PaneSurface`, `PaneTextAuthority` or `Features/ReadTier/`. I grepped the full name list.
- No default's meaning moves.
- Nearest approach: `BookViewModel.outlineRowPreMounts` decides *when* an Outline row mounts its surfaces. That is a book view-model check, not seam code.
- `Shared/` changes (`TagColorInk`, `TagDeletionCopy`) keep the phone leg of the merge gate mandatory, as §3 says.

## Findings

**R3-F1 [MINOR; BLOCKER if its pin is red] · SPECULATIVE · `App/Variorum/Variorum/Features/Settings/TagColorDoor.swift:226–233` (`TagColorWell` under `.fixedSize()`), `:323–338` (`makeNSView`, `Well(frame: .zero)`) · the popover's colour well may draw at zero size, and no pin or walk has ever seen it**

*Mechanism.*
- `TagColorWell` is an `NSViewRepresentable` with no `sizeThatFits`, wrapped in `.fixedSize()`. Its size therefore comes from the `NSColorWell`'s own ideal (intrinsic) size.
- Since R2-F1, the well is built by `init(frame: .zero)`.
- If `NSColorWell` reports `noIntrinsicMetric`, `.fixedSize()` gives it 0×0. The well is then invisible, and R-1151-4's "a colour well that opens macOS's own picker" has no door for her.

*Evidence (external, all undocumented; the lookup's findings).*
- Neither `NSColorWell.h` nor Apple's pages say whether `NSColorWell` has an intrinsic size, in any style.
- `NSView`'s default is `noIntrinsicMetric`.
- A developer report (LCCAD PR #92) needed its own `sizeThatFits` to show an `NSColorWell(style:)` at "the well's own size (48×24)".
- UIKit-side reports say a representable with no intrinsic size collapses to 0 under `fixedSize()`.

*Evidence (in the repo).*
- No test reads the well's frame. `TagColorWellTests` finds the well in the view tree and calls `activate(true)` directly, which works on a 0×0 view.
- Round 1 noted the face has never been walked.

*Pin (hosted, one line).* In `TagColorWellTests.mount`, after `layoutSubtreeIfNeeded()`, add `#expect(well.frame.width >= 20 && well.frame.height >= 16, "the well draws: \(well.frame)")`. Add the same check in `theDoorLeavingWhileHeldSettlesTheDraftOnce` on the popover's well.
- Red: the face's well is unreachable. That is a BLOCKER, the next fix.
- Green: the finding is hollow. Keep the line as a guard.

*Fix if red.* Give the representable its size: `sizeThatFits` returning the style's size (or the well's `fittingSize` when non-zero), or an explicit `.frame(width:height:)` in place of the bare `fixedSize`. Then the H-5 line-policy question goes away too.

**R3-F2 [MINOR] · `notes/plans/vx-1151-execution-plan.md` §4, lines 88, 89 and 91 · the closeout checklist still owes canon for work that left the run**

*Mechanism.* R-1151-8…11 moved the tag fold to VX-1186, and R-1151-7/-11 moved the dual review there too. §4 still lists, as this run's closeout duties:
- line 88: "SyncSpec §12's HELD entry: the marker also fences the `tag.path` keeper rule";
- line 89: "SyncSpec §7 (`tag.path`)" and "OperationContracts (setTagColor; the dedupe sentence)";
- line 91: "The dual-review comparison … in §9 and in the handoff".

This run ships none of these. A closeout session working through §4 would write SyncSpec or OperationContracts lines for a keeper rule that is not built. That is a two-file-rule breach: canon says what is true now.

*Fix.* Amend §4 in place. Strike the keeper-rule fence, SyncSpec §7, the dedupe sentence and the dual-review comparison, and point each to VX-1186.

What stays here: the `tag.color` wording (AppSpec §7, SyncSpec §12's `tag.color (PLAIN: a theme-token name)`, artifact 19's comment, the deploy checklist), setTagColor's contract line, SurfaceContracts, MobileSoul, and R1-F2's E2EE re-pose.

**R3-F3 [MINOR] · this run's added code comments carry the status word and, in one place, two pointers (CLAUDE.md VX-1141: "Never in code: … status words (cite the number; status lives in QUESTIONS)", "at most one pointer") · owed to the final comment pass**

The round-2 record's "no status word" claim covers only its own session's lines. Across the whole run's added lines, "PROVISIONAL" stands at:
- `Sources/VariorumCore/Domain/TagColor.swift:8`. It also has two pointers: the P-id and the plan path.
- `App/Variorum/Shared/Theme/TagColorInk.swift:31`
- `TagManagerCopy.swift:15` and `:137`
- `BookLanes.swift:260`
- `TagColorSelector.swift:15` and `:170`
- `BookView.swift:3417`
- `Persistence/Migrations.swift:1304` (re-worded by this run)
- tests: `TagColorSelectorTests.swift:245`, `EmptyLaneDropTests.swift:387`, `VX1157UnusedTagLanesTests.swift:8`, `LanesTagColorSchemaEventTests.swift:10`

Also, `Registry/CapabilityRegistry.swift:2672` is a comment line reflowed past the file's width.

*Fix.* At the comment pass, keep the P-id and drop the word. Keep one pointer in `TagColor.swift`. Reflow `:2672`. No pin; it is comment-only.

**R3-F4 [NIT] · `App/Variorum/Variorum/Features/Tags/TagsViewModel.swift` `laneTagUses()` · its doc ("one read of the wing `startUnused` lists") is false in a wing-switch gap**

*Mechanism.*
- `laneTagUses()` reads `session.wing.currentID` when called.
- `startUnused()` read the wing when *it* started, and `unused` is not cleared on a switch.
- Sequence: switch wing, then press the sweep door before the new wing's unused listing lands. The sheet's boxes are the old wing's tags (`sweep = selection(for: tags.unused)`), while the lane read is the new wing's.
- So `laneLines` matches nothing, and VX-1157's warning is silently missing. The deletion itself stays correct, because the op re-checks.

This is VX-960's class, which this same run fixed for `createTag` with `listedWingID`. The window is probably shorter than a human press, so a timing pin may be hollow.

*Fix.* Read the snapshot's own wing: `UnusedTagSelection.Row.wingID`, already carried, passed into `laneTagUses(wingID:)`. Then the read and the boxes agree by construction, and the doc becomes true. A pin is possible at the view-model level: list wing A, switch the session to B, call `laneTagUses`, and expect A's lanes.

**R3-F5 [NIT] · SPECULATIVE · `TagColorDoor.swift:100` (`.onDisappear { close() }`, P-1151-R2-1) · the provisional's words name a pane switch, the row's delete and the window's close, but the Tags pane is a lazy `List` (`AppSettingsView.swift:1117`)**

*Mechanism.* A row scrolled out of view (with a trackpad scroll, while the popover is held) very likely gets `onDisappear` on macOS's table-backed `List`. That closes the popover and writes the drafted colour. The behaviour is consistent with "the door leaving settles", but her QUESTIONS entry should say it, because scrolling the list to look at another tag would commit the draft.

*Fix.* Add the case to P-1151-R2-1's words and one walk step: with a colour drafted and the popover held, scroll the row off screen.

## Observations (not findings)

- **R2-F4's verdict tests: external evidence is mixed, so keep the named fixes ready.** GNUstep (2009) and Apple cocoa-dev threads of the same era (search snippets only) say an active well's `setColor:` pushes to the panel, which sends `takeColorFrom:` and the action back. Those threads suggest `NSColorPanel`'s `beginDisableAllColorActions`/`endDisableAllColorActions` around the set. LCCAD (2020s) reports that a programmatic `well.color =` sends no action. The typing arm's road (`updateNSView` setting `well.color` while active) is exactly the contested case.
- **R2-F6's teardown claim** flushes the `rootView` change with `layoutSubtreeIfNeeded()` only. If it is red at the window, add a run-loop spin first (as the door test does with `spin(0.3)`) before calling it a product red.
- **Still owed before the ladder can close:** the round-2 hosted window (every R2 pin and its red, the 50-type array in the record); the R2-F1 revert's compile check; the core `swift test`; the walk steps (the well pressed by a real click with the popover standing; R2-F2's two steps; R2-F5's ⎋ in the panel; H-2b's below-the-fold "+"; VX-1132's live idle measurement). My verdicts on R2-F1, R2-F2 and H-2b are by reading until those run.

## Clean bill (checked and found solid)

- **R2-F1.** `Well(frame: .zero)` plus `colorWellStyle = .default`, with the why-comment at the line. The rig's `type(of: well) == TagColorWell.Well.self` runs in every rig test. The one-line revert is listed. `dismantleNSView` nils `onActive` before `deactivate()`, so a teardown never re-enters the closed selector. The `willClose` observer is added in `activate` and removed in `deactivate`.
- **R2-F2.** Exactly one write in either teardown order. Binding first: `close()` writes, then `onDisappear` finds `selector == nil`. `onDisappear` first: it writes, then the binding's `close()` is a no-op. The DEBUG probe is release-gated. The pin states its hollow branch honestly.
- **AR-H3 with R2-F3.** The net diff against main shows the Outline column is main's segmented column again, plus only VX-1146's rooms, VX-1134's tag-heading ink and the rows bound once (`let rows = outlineRows` feeds both `laneRooms(rows)` and `segments(rows:)`; `outlineSegments` is gone). `OutlineRunRow`'s doc is back to main's true text. `BookOutlineRows`' header and `Segment` doc state the re-key truthfully. `rowSpacing`'s "at both levels" is true again. The retired pin is restored. `aLanesPlusDrawsNoBlankFrame` is documented as a guard, matching the window's variant B.
- **R2-F6, R2-F7, R2-F8.** The teardown pin now reads `dismantleNSView`, with the premise placed between `dismiss()` and teardown. List's `sectionGap` room carries the empty lane's menu inside its drop target, so the page and List follow one rule. The exactly-one-menu count is bounded to `laneHeader`'s empty-above branch, so the old wiring re-added turns it red.
- **H-5.** `.lineLimit(1)` stands before the well's bare `.fixedSize()`.
- **H-2b and P-1151-R2-2.** The pin's claims agree with `BookPageKeepHome`: `onPageDistance` asks nothing once the row stands wholly on the page, so a row that shrinks after the move leaves exactly its shrink. `noteReport` prints `h=` only with a height, and the Outline always passes one. The parser is keyed by name, so `BookTagsSwitchPlaceTests` is unaffected. The trace correctly rules out the constant 26-pt air. Fix option (c) correctly sits in the read tier, which is the editor seam.
- **The arrival pre-mount (H-2).** It is reached only for `travel == RevealRequest(postID:, isArrival: true)`. `RevealRequest` is written whole by every road. `pendingReveal` and `travelingTo` are derived. P3 holds, because the arrival is the focused, live note. VX-91's width guard stands for every other row.
- **The core is unchanged since round 2.** `TagColorChoice`'s two forms are disjoint by `#`. Reading never rewrites. Canonical uppercase is stored through `ThemeTint`'s one rule. `setTagColor` refuses a non-colour before its transaction, and is no-op-guarded on the canonical string. `GatheringMint.outcome(accepts:)` reduces to the old belt under its default. `laneTagUses` costs ∝ the wing's gatherings (P1).
- **Costs.** The custom-ink memo is per value and appearance, with a bounded 202-step walk. The marquee wakes twice a cycle, never per frame, and the probe schedules only on a ≥0.5-pt edge move. Nothing tracks word-level change, copies text across entities, or scales with the corpus.
- **Not touched, as ruled.** `Sync/SyncSchema.swift`'s stale comment rides VX-1186 (R1-F2's disposition). No wire tool reads or writes `tag.color`, so MCPSpec does not move.
