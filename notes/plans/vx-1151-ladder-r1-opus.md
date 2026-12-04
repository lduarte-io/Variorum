# VX-1151 — ladder round 1, the cold review (opus-reviewer, REVIEW_PROMPT verbatim)

*The reviewer's final report, committed by the orchestrator as delivered (the round is read-only for the reviewer). Diff reviewed: `80755536e..c5a43e214`. Dispositions are the plan's §9.*

---

VX-1151 ladder round 1 cold review (opus-reviewer). This round ran REVIEW_PROMPT verbatim on the combined diff `80755536e..c5a43e214`. I made no edits.

**Fable scope.** The diff touches no `Sources/VariorumCore/Sync/` file, no custody or keychain code, and no editor-seam file. I checked every changed file by name: there is no `EditorTextView`, `BlockRangeIndex`, `PaneSurface`, `PaneTextAuthority` or read-tier file, and `RuleEditor.swift` is the gathering rule editor, not the text editor. No default's meaning changes. One caveat: the closeout owes a comment fix in `Sync/SyncSchema.swift`, and that line would pull this run into Fable's mandatory class (finding 2).

**Record file.** The brief names none and the round is read-only, so the orchestrator needs to land these findings repo-first (plan §9).

## Findings

**R1-F1 [MAJOR] · `App/Variorum/Variorum/Features/Settings/TagColorDoor.swift:75` (the `.popover`) and `:200` (`ColorPicker`), with `TagColorSelector.swift:93,139` · SPECULATIVE premise (backed externally, not yet shown on this tree)**

*What's wrong.* The colour well sits inside a SwiftUI popover. On macOS that popover is transient by default, so it closes when she interacts with anything outside it — and the system Colors panel is outside it.

*Mechanism, traced in the code:*
1. She presses the well and the shared NSColorPanel opens.
2. She clicks or drags in the panel. A transient popover closes on that interaction.
3. The binding's setter fires `close()` → `selector.dismiss()`. That sets `isOpen = false` and writes whatever draft exists.
4. From then on, `wellChanged` (`:93`) drops every panel change (`guard isOpen`).

Two outcomes, depending on whether the panel's first colour reaches the binding before the close:
- If the colour lands first, only the colour of her first click is written. Every adjustment after it is silently lost.
- If the close lands first, nothing is written at all.

Either way, the design's "the draft moves, the live preview follows, one write at the close" (R-1151-4's well) can't happen: she can't drag around the wheel and watch the preview.

*Evidence, external (one Sonnet lookup):*
- Apple's `interactiveDismissDisabled(_:)` doc says SwiftUI's macOS popover closes on a click outside it, and that "disabling interactive dismissal in a popover makes the popover nontransient".
- A real-world report (Crest PR #994) found exactly this: "A popover closes when the person clicks outside it, and the panel is outside it, so typing a hex value there put the popover and its color well away." Its fix switches the popover to `.semitransient` while the panel edits the well, and its validation says "the popover stayed open and took the color."

*Evidence, in the repo.* Nothing tests this. `TagColorSelectorTests` drive the brain against a stub; the face has never been walked. This is the only `ColorPicker` in the app, so there is no precedent here.

*Pin.* Hosted: mount `TagColorDoor`, open the popover, activate the well, then deliver a panel change (`NSColorPanel.shared.color = …` plus its action). Assert the popover is still presented and `selector.draft` follows. If that can't be driven, the acceptance walk is the honest evidence and should carry the explicit step "drag in the Colors panel; the popover stays and the custom swatch follows."

*Proposed fix.* Keep the popover open while the panel edits its well:
- either `.interactiveDismissDisabled()` on the popover content plus an explicit close door (✕ or ⏎), with the close still going through `dismiss()`;
- or Crest's road: semitransient while the panel is active.

Also record that ⎋ then needs its own handling (finding 5).

**R1-F2 [MINOR] · `Sources/VariorumCore/Sync/SyncSchema.swift:110–116` and the canon lines this run falsified · a process conflict plus a stale-text checklist**

*Stale text.* The `tag.color` comment still says "a theme-token NAME … which token … a tag.path duplicate's colour is lost with its row". The column can now hold `#RRGGBB`. Plan §4 and batch 3's finding 1 already owe the fix "at the comment pass".

*The conflict.* CLAUDE.md: "Any change inside `Sources/VariorumCore/Sync/` REQUIRES that Fable review." R-1151-7 says this run has no Fable reviewer. A comment-only `Sync/` edit is still a `Sync/` line. So the fix should either ride VX-1186 (Fable-reviewed, and it reworks this repair's sentence anyway), or this run carries the author's explicit waiver. The orchestrator should not type it here.

*The rest of the checklist owed at the merge moment, all now false by the diff:*
- AppSpec §7:337 (`-- a THEME-TOKEN name (v1_39): sea·clay·ochre·plum·slate·rose`)
- SyncSpec §12's VX-1085 entry ("`tag.color` (PLAIN: a theme-token name)")
- SurfaceContracts:50 ("the six-token swatch popover … `TagColor`: sea · clay · ochre · plum · slate · rose")
- `notes/MobileSoul.md` PL-87 (`TagColor` six)
- artifact `19_vx1085_lanes.sql:33`'s comment
- `vx-1085-deploy-checklist.md:11–12`

*E2EE classification.* QUESTIONS P-1085-B2-1's premise ("a token, never words") changes. A hex is still structure, not prose — the `ThemeTint` precedent for `setting.value` — but the PROVISIONAL's stated premise should be re-posed in the bundle rather than silently stretched. That is her classification, not ours.

**R1-F3 [MINOR] · plan §8 batch 4, the VX-1134 sweep table rows 13/14/17, 19, 20, 21 · remainders of a ruling's own words recorded only as "reported"**

*What's wrong.* Her R-1085-4 reads: "the colour shows wherever a tag pill or tag name renders." These LEFT cells are tag-name renderings:
- system menu rows (13/14/17);
- Read and Book tag-path section headings (19);
- the Library info panel's outline preview heading (20);
- the Index's one-tag lane headings (21).

*Why it matters.* CLAUDE.md's closeout says to reconcile "every/everywhere/all"-wording rulings and ticket any remainder. Her standing word is that a stopped cell inside her own words comes to her as a choice during the run, never filed Low for the handoff. Plan §7's "For her next sitting" bundle (items 1–4) does not carry them.

Row 21 is also an inconsistency this run makes visible. The same lane's heading wears its colour on the page and in List — `BookListRows.Heading.Kind.namedTag` reads `BookLanes.oneTagID` — but not in the Index: `BookIndexView.swift:354` sets `tagPath` nil whenever `laneIndex != nil`, so no lane heading there can carry a tag.

*Proposed fix.*
- Add rows 13–21 to her sitting bundle as a choice: build, or leave with her word.
- Row 21 is a one-line `TagRef.id(oneTagID)` on the Index's lane groups if she wants it.

**R1-F4 [MINOR] · `App/Variorum/Variorum/Features/BookView/BookView.swift:3296–3303` (`laneHeader`, the `emptyAbove` branch) · the room under an empty lane drops into that lane, but its right-click is the next lane's menu**

*Mechanism.*
- `VStack { laneRoom(emptyAbove, …); laneTitleLine(lane)… }.contextMenu { laneMenu(lane) }`.
- The room is hit-testable, because `LaneDropTarget` gives it `.contentShape(Rectangle())`. A right-click there therefore opens the menu (rename, remove, …) of the lane BELOW.
- A drop in the same 28 pt moves the note into the EMPTY lane above, with its line under that lane's name.

So one region acts for two lanes. That is the reading R-1151-12 exists to remove: what a region shows and does must be the lane it acts on. The end room has no menu at all.

On the old tree this was consistent, because the air's drop and its menu were both the next lane's. VX-1146's room split them.

*Pin.* A wiring read in the `everyLaneDropTargetTakesItsWholeRow` style: in `laneHeader`'s `emptyAbove` branch, the `.contextMenu` belongs to `laneTitleLine`, never the VStack holding `laneRoom`.

*Proposed fix.* Move `.contextMenu { laneMenu(lane) }` onto `laneTitleLine(lane)`. Optionally give `laneRoom` `laneMenu(emptyAbove)`, which is her call.

**R1-F5 [MINOR] · `TagColorDoor.swift:75–79`, `TagColorSelector.swift:139` · ⎋ commits a drafted colour (product silence → QUESTIONS)**

*Mechanism.* ⎋ closes a macOS popover through the same `isPresented` setter as a click-away → `close()` → `dismiss()` → `write(draft)` when the draft differs. The face cannot tell ⎋ from a click-away.

*Why it matters.* P-1151-B3-7's alternatives ("(c) the close never writes a typed-but-unsubmitted hex") don't name the ⎋ case. ⎋ is the platform's cancel. Note that fixing the MAJOR above with `.interactiveDismissDisabled()` changes this road too.

*Proposed fix.* Name ⎋ explicitly in P-1151-B3-7's QUESTIONS entry: does ⎋ abandon the draft or keep it? No code until she rules.

**R1-F6 [MINOR] · `App/Variorum/VariorumTests/TagColourSheetTests.swift:177` (`theCommittedSheetIsTheGeneratorsOutput`, always on) · a permanent pin binds a run's record artifact to the live token tables**

*Mechanism.* The pin regenerates the HTML from `TagColorInk`, `VoiceTokens.resolve` (both voices) and five palettes (sea-glass, Classic, three bold presets), then byte-compares it with `notes/plans/vx-1151/tag-colours.html`. Any later change goes red in the Mac suite until someone rewrites a closed run's record file:
- her look re-hues the twelve (P-1151-B3-2's alternatives);
- a palette or voice tweak lands;
- VX-219's custom palette changes the tokens.

That inverts records-are-frozen, and fails builds for no product reason.

*Proposed fix.* Gate the byte-identity check on the same environment variable as `writeTheSheet` (it proves "generated, never hand-edited" at the moment it matters), or retire it at closeout once she has ruled the twelve.

**R1-F7 [NIT] · `TagColorSelector.swift:112` (`submitHex`) · ⏎ on an EMPTY hex field says “” isn’t a colour**

*Mechanism.* `TagColorChoice(hex: "")` → nil → `line = hexRefusal("")` → "“” isn’t a colour — type six hex digits, like 3E8C77." `pickCustom` already speaks `customNeedsAColour` for an empty field.

*Pin.* A brain test: ⏎ on an empty field → `customNeedsAColour`, or no line.

*Fix.* Mirror `pickCustom`'s empty arm. The words are PROVISIONAL (P-1151-B3-6).

**R1-F8 [NIT] · `BookView.swift:2857–2858` with `:3604/:3610` · `outlineRows` built twice per Outline body**

`let rooms = laneRooms` builds `outlineRows` once (inside `laneRooms`), and `ForEach(outlineRows)` builds it a second time. Each build is ∝ entries; it was once with `outlineSegments`. No pin is possible (a cost NIT, hollow for red-on-old). Fix: bind `let rows = outlineRows` once and pass it to `emptyLaneRooms` and the `ForEach`.

**R1-F9 [NIT] · `BookViewModel.swift:261/270/1345/1406/1419/1434` · `pendingRevealIsArrival` is a parallel flag beside `pendingReveal`**

All four writers of the `private(set)` `pendingReveal` clear it correctly today. Still, any future writer must remember to, and a forgotten clear would land a navigation by the least move. Folding the kind into the pending value (e.g. `(postID, arrival)`) makes it unforgettable. Architectural only; no bug today.

**R1-F10 [NIT] · test comments carrying batch ids** (CLAUDE.md comment rule; the final comment pass is already owed)

- `LanePlusLandingTests.swift` header: "the record, batch 5".
- `VX960CreateTagWingTests.swift`: "the VX-1151 run, batch 3 — a rider".

Ruling and PROVISIONAL ids (R-1151-…, P-1151-…) are legal pointers and fine.

## Clean bill (checked and found solid)

**Batch 2 — the VX-1138 planner.** `GatheringMint.outcome(accepts:)` reduces line by line to the old belt under the default `accepts`, in every arm including `needsStar` (each `usable(x) != nil` ⇔ `case .plan`). The last resort runs only where both earlier asks failed to file, so other answers are untouched by construction. The query re-checks the filing after the belt, because a rejected `ahead` can be returned. The `ruleTags` superset claim holds; the wire's lane arm is reached only by tests (no wire tool passes `lane`), so MCPSpec is unmoved. I ran the touched core suites headless: 104 tests / 15 suites green with exactly the 10 fold known issues (GatheringLanes, TagColorChoice, the LanesOperations/Metadata suites, MintInLane, LaneMintSweep, LanesSoak incl. NOT-coupled, LaneTagUses, GatheringMint*, GatheringLaneMove, LaneCarriedContracts and the three TagPath* suites).

**Batch 3 — the stored colour value.** `TagColorChoice`: the two forms are disjoint by the `#`; reading never rewrites; the canonical form round-trips; there is one hex rule (`ThemeTint`, not copied); the op guards `isColour` before the transaction. `TagColor(stored:)` is fully retired, with no stragglers. Sync, adopt, furniture fold, MCP and the phone copy or ignore the raw string, as claimed (grepped `Sources/VariorumMCP`, `VariorumMobile` and `Shared`). `Migrations.swift`, `SyncSchemaTests` and `LanesTagColorSchemaEventTests` changes are comment-only. There is no DDL, no marker move, no `Sync/` code line.

**Batch 3 — the custom ink rule.** Pure, bounded (202 steps ending at black or white) and memoized per (value, appearance); its grounds cross-checked by an independent NSColor instrument pin; the six shipped inks byte-pinned.

**Batch 3 — the selector brain.** Read line by line: one write per settled pick; nothing written after close; the echo guard (AppKit does echo on activation, per the lookup); stored-follows-row; and the malformed-hex line.

**Batch 3 — VX-960 / VX-1149.** `listedWingID` falls back to the current wing only before any listing; `start()` always lists the current wing, so only the switch gap differs; the pane's switch reset also dismisses the New Tag ask. The VX-1149 `rowFace` trace is sound.

**Batch 4 — VX-1134 and VX-1136.** `TagNameInk`, `TagWordsText` and `VoicedMenuLabel`: a run's ink is attributed and the rest is the Text's own. `chromeLabel` is lowercase-only, so splitting the voiced label into label + term is byte-identical. `CollectingCopy` derives `ruleWords`, `gathersFrom` and `taggedHere` from the runs. `TagSuggestionText` is now the one view for both suggestion lists, at the real appearance. These hosted pins ran green in the batch 4 window (record row 6).

**Batch 4 — VX-1157 and VX-399.** `laneLines`' "empty" holds: unused is subtree-closed, so an unworn one-tag lane holds nothing before or after; a NOT or multi-term lane is said only to stay. `Queries.laneTagUses` is ∝ gatherings (P1). VX-399's line is built from `Operations.deleteTagUndoLabel` through the phone's own undo-row builder; the phone's tag delete registers on the same session stack.

**Batch 5 — VX-1148.** The flat `ForEach` keeps row identity, and the outer `VStack` spacing equals the old runs' (`rowSpacing`), so the layout is unchanged. Per-row `zIndex` replaces per-run. Retiring `segmentsSplitAtEveryExpandedNoteAndKeepRunsWhole` is legitimate.

**Batch 5 — VX-1147.** `onPageDistance` is pure and correct on all arms. The `.top` place is byte-identical for Read ▸ Scroll's flow. The arrival flag is set after `requestReveal` clears it, and cleared on every other writer and on consume. An unreported new row moves nothing until its first report, which moves it in the same update.

**Batch 5 — VX-1146.** `emptyLaneRooms` is pure and correct, including the "unfiled" and end cases. Room height equals heading air, so the layout is unchanged except the end room.

**Batch 5b.** R-1151-12: the `LineSeat` alignment math is right — `.bottom` with the guard puts the line's top at the target's foot — and the line takes no hits. R-1151-14: `quickPathTagIDs` accepts `.and`; `turnLanePerTag` switches the root combinator through the one edit; the mint reads `lanePerTagOn`; no other caller of `quickPathTagIDs` exists.

**Batch 6 — VX-1132.** The track is a CA animation on the rail's layer, with no per-frame view update. The probe reads and schedules only on a ≥0.5-pt move, one at a time. Reduce Motion and `still` plans mount no track; the loop's reset on a new key is handled by `TrackView.run(pass: 0)`. The phone doesn't compile the file.

**P-1, P-2, P-4, P-8.** No new capability is needed: the custom swatch, hex field and well live inside `.setTagColor`'s one door. Registry edits are comment-only, and the VX-982 second-merger hand-read is consistent. No broadcast carries a colour or lane decision. Every new chrome text states its line policy. No literal colour is drawn outside the token layer: the `.primary`/`.secondary` uses are semantic.

**The fold soak.** Deterministic enough on this tree: it reproduced its 3 known issues without `SWIFT_DETERMINISTIC_HASHING`, and alone it costs ≈5 s, not the ≈55 s it shows under parallel contention.

**Invariants.** Nothing tracks word-level change, copies text across entities, or scales with the corpus. The search, unused-tag and lane reads are all ∝ wing metadata or realized rows.

**Caveat on this round's verdict.** Batches 5, 5b and 6 are reviewed by reading only. None of their hosted pins has run, green or red-on-old: `EmptyLaneDropTests`, `LanePlusFlashTests`, `MintArrivalScrollTests`, `LaneDropLineTests`, the new `GatheringRuleGateTests` test and `WingMarqueeIdleCostTests` are all still OWED per §7 rows 7, 8 and 8b. Their soundness verdicts here are conditional until the stage window runs them. That should happen before the ladder's final round.
