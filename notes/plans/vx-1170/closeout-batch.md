# VX-1170 — the closeout's document batch (notes only; the brief is the plan's last section)

**NOT DONE (first line, kept current):** DONE — steps 1 to 6 are landed. Not done here, by the brief: the STATUS banner, every `[GATE PENDING]` / `[MINT AT CLOSE]` / `[PR]` / `[MERGE]` / `[Q]` marker, `Tools/canon-size`, anything on `main` or Linear. Nothing was built or run; every code claim below was read, not tested.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | The reading the brief names | DONE |
| 1 | The canon contract lines (SurfaceContracts, OperationContracts, MCPSpec, TEXTKIT2_NOTES §3 and §5) | DONE (`bbfd651c2`) |
| 2 | The two checks the closeout owes | DONE (`9759a0759`) — below; two proposals, nothing filed |
| 3 | MOBILE PARITY | DONE (`9759a0759`) — below; the expected line is NOT true, and a ledger row is owed |
| 4 | FOR A LATER READER (the plan's first section; one `[GATE PENDING]`) | DONE (`db493a0ff`) |
| 5 | The handoff (its gate lines `[GATE PENDING]`, two tickets `[MINT AT CLOSE]`) | DONE (`64b96175b`) |
| 6 | The merge-moment texts, as drafts (`closeout-drafts.md`, sections A to E) | DONE (`951520da4`) |
| 7 | The plan's STATUS banner | NOT THIS BATCH'S (the closing orchestrator's) |

## STEP 2 — THE TWO CHECKS

**The Takes header's style menu.** SurfaceContracts is SILENT: the Takes line says nothing of the header's `style:` menu, of "Takes open as", or of how far a choice reaches. AppSpec §7 lists `fan_style` among the synced settings, so the stored thing is one setting for the whole library. The code agrees with the walk: `TakesBoardView.styleOption` calls `TakesViewModel.setFanStyle`, which calls `Operations.setFanStyle`, which writes the `setting` row `fan_style` — the row Settings ▸ Takes' "Takes open as" picker reads and writes. So a style picked on one note's board changes how every note's takes open, on every synced device, and nothing on the board says so. The walk met it twice.

- **PROPOSED TICKET 1** (Improvement · Confirmed · Takes & Lenses · Low): "Takes: the header's style menu sets how every note's takes open, and neither the menu nor the contract says so". Body, one line: "The board header's `style:` menu writes the library-wide "Takes open as" setting (`fan_style`), so a choice made on one note reaches every note and every device: say it in SurfaceContracts and in the menu's help, or make the header's choice the note's own (hers to choose)."

**R15's reordered peer.** In Compare, with a column following the first note's order, a grip held over the next cell AS SHOWN lit a line and the release reordered: in the peer's own stored order that cell was not the next one, so the drop was a real move and the line stood where it landed. The line is honest about the store and can puzzle the eye, because the column does not show the order the drop changes.

- **PROPOSED NOTE, beside VX-1354:** "Compare, a column drawn in the first note's order: the grip's drop line and its no-op rule read the peer's STORED order, so a drop onto the next cell as shown can be a real move that the column does not show until 'follow this note's order' is off (walk row R15, Study). Read only; nothing is broken."

## STEP 3 — MOBILE PARITY

The command and its whole output:

```
$ git diff --name-only origin/main...HEAD -- App/Variorum/Shared
$
```

It is empty, and so is the same command over `App/Variorum/VariorumMobile`. The brief's line for an empty output is "nothing mobile-visible". **That line would be false, so it is not used.** Two core rules this run changed are called by phone code that did not change:

- The phone's takes browser calls `takeToBlockBelow` and `takesToBlocks` (`MobileTakesBrowser.swift`): a take of only spaces or line breaks is now refused, or skipped and counted, there too.
- The phone's Trash reads `Queries.trash` (`Shared/RecoveryActs.swift`): a block an undo un-made no longer lists there.

The true line: **"no phone or shared file changed; two core rules reach the phone's own doors at its next build"** — a `notes/MobileSoul.md` ledger row, drafted in `closeout-drafts.md`. The phone's suites are in no leg of the gate.

## FOR THE ORCHESTRATOR

### 1. Drafted lines not landed as drafted, and why

1. **The find hold's sentence (SurfaceContracts).** The draft's second half, "nothing typed after ⌘F is dropped silently or reaches a take", is contradicted. By the code: `TakesFindKeyHoldRule.verdict` passes every ⌘ or ⌃ chord but ⌘V, so ⌘⌫ or ⌃K in that moment acts on the take. By the re-walk: ⌥e then e typed 200 ms after ⌘F loses its accent, 3 of 3. The first half is landed, with the true limits said. The Takes line had no find-bar sentence to amend, so this one is new.
2. **The glide's sentence (SurfaceContracts).** "a note change on a mounted board" names a road that does not exist (both hosts key the board by its note; `unit-1-landing.md`), so it reads "changing notes". The draft's second half ("it glides exactly as ruled…") repeats the standing sentence and is left out; the new words sit inside that sentence.
3. **TEXTKIT2 §3, "never the 24-pt floor"** is landed as measured both ways, as you ruled.
4. **TEXTKIT2 §3, "a fresh pane is committed at its REAL height from its first frame"** (unit 4) is contradicted by F-1170-17 and F-W-1. Landed as "usually", with the exceptions measured. The tally "204 readings" is left out.
5. **Three §5 rows differ from their drafts.** The `currentEvent` row names `aKeptShiftReturnStepsBack` as pinning the consequence, because the code's tag does (the draft said "none"). The `UCKeyTranslate` row joins the two drafted facts in one. The monitor-order row also says what its pin does NOT hold, the accent, as A-1170-35 asked.
6. **The new §3 entry's heading carries no date and no unit id,** as the brief asks; its neighbours do.
7. **"nothing mobile-visible" is not used** (STEP 3). A `MobileSoul.md` row is drafted, and the phone's suites are in no leg of the gate: your call.
8. **VX-787 is written as CLOSING, against the brief,** which lists it in Needs Lillian. VX-1387's record carries the ruling: "VX-787 closes with the Takes & Compare merge." If you meant otherwise, five places change: FOR A LATER READER (rulings; what stays open), the handoff ("Nothing to do"), and drafts B, C and the list at the top of the written-out texts.
9. **"QUESTIONS #158 already carries it" is not so.** #158 (1) holds (A) as built and (B) never using the remembered page. "No reveal at all" is written out as a new item, (h).

OperationContracts' three changes and MCPSpec's two are unit 6's text; one dash was added after the refusal's parenthesis for the grammar.

### 2. Sentences I chose the words for

SurfaceContracts, Takes:
- "⌘F opens the board's find bar; until its field holds the keyboard, the keys typed after ⌘F, ⌘V included, are held and then typed into the field, and where the field never takes the keyboard — her click, a time limit, the bar or its window going — the held words land in the find query, never in a take; an accent typed as a dead key in that moment can be lost, and every other ⌘ or ⌃ chord acts where the keyboard is (P-1170-3, P-1170-6, PROVISIONAL — …)."
- "… and never at a note's first showing on the board — entering Takes, returning to it, changing notes —, where both are drawn at their place (P-1170-2, PROVISIONAL — …)."

TEXTKIT2_NOTES §3:
- "**The rule:** a pane publishes no height it did not measure at a real width — a re-made pane publishes its REMEMBERED real height instead (`PaneHeightMemory`), on the next main-queue turn, outside the view update; its first measured height is the width hook's."
- "In the app's own display cycle a fresh pane is usually committed at its REAL height from its first frame"
- "The exceptions measured are all Compare's: panes it RE-MAKES when its order toggle turns on over a re-ordered pair were read at the 24-pt seed for one committed pass, 4–5 ms before their real heights, in some of the probe's runs and not in the others; and in the app a first Compare mount, and peer columns opened after it, listed their panes at 24 pt about a millisecond before their real heights, where a later mount and two dozen toggles listed none. Not shown: why the runs differ, and whether such a frame reaches the display."
- "An EMPTY pane settles at the empty line's 29 / 34 pt; its first listed frame was that height in the probe and in Study in the app, and the 24-pt floor in Terminal in the app, with 29 in the same millisecond."

TEXTKIT2_NOTES §5, the monitor-order row: "(its order and hand-over; NOT that a dead key composes on this road — ⌥e then e typed 200 ms after ⌘F reached the field as "e", every time, and as "é" at 400 ms or with the field already holding the keyboard; which road delivered it is not traced, …)".

FOR A LATER READER, the handoff and drafts A to E are my wording throughout, from the records. Two sentences to read first, because they recommend: the handoff's "The run recommends keeping it" (VX-1293) and "that is the run's lean" (VX-789, the tracer's). Draft A (f)'s first pin for ⌘⌫ is my wording too; the ladder says the pin's shape was named, but no record spells it out.

### 3. The two proposals (STEP 2; nothing filed)

- **A ticket** (Improvement · Confirmed · Takes & Lenses · Low): "Takes: the header's style menu sets how every note's takes open, and neither the menu nor the contract says so". Body: "The board header's `style:` menu writes the library-wide "Takes open as" setting (`fan_style`), so a choice made on one note reaches every note and every device: say it in SurfaceContracts and in the menu's help, or make the header's choice the note's own (hers to choose)."
- **A note beside VX-1354:** "Compare, a column drawn in the first note's order: the grip's drop line and its no-op rule read the peer's STORED order, so a drop onto the next cell as shown can be a real move that the column does not show until 'follow this note's order' is off (walk row R15, Study). Read only; nothing is broken."

### 4. Found on the way, with no owner that I could see

1. **Write's block grip lights a line at its own slot** (walk row R18, both voices, "for the closeout's triage"). It is VX-1351's class under her 2026-12-05 drag rule, and no closeout list or ticket carries it.
2. **`TakesFindKeyHold.swift`'s header says a dead key "composes in the field"** on the replay. The re-walk measured that false at +200 ms. The file is in the frozen tree; the correction belongs with VX-1293's next touch.
3. **VX-1376's two clips** (`bm-m2-close.mov`, `bc-c2-close.mov`) are only in this worktree's ignored `.walkshots-vx1170-screens/`, and go with the worktree unless copied to `vx1170-evidence/`. VX-787's (`a1-toggle20.mov`) is there too.
4. **Contract lines section 1 never drafted, so none landed:** the bare page before a note is read (P-1170-1), and P-1170-5's silent second press, which stands against AppSpec §12's "a door that did nothing speaks a refusal".
5. **A-1170-29 says "3 of 13 runs"; its own evidence gives 2** (round 1's window and NAT4; three case readings). The drafts say 2. No A-1170-34 exists.
6. **Left out of the handoff to keep it short,** still in the plan's HER BUNDLE or `closeout-drafts.md` section 5: the rider offer, the archive clone question (A-1170-11, hers to answer), the older comment markers, the regex trap in the suite counter, and the whitespace edge in Copy All Takes (draft A (g), no ticket).
7. **Not checked, because Linear was not mine:** that VX-1354 carries the second-window drop (F-U7-1), that VX-1360 carries the two-window road, and what state each ticket is in.
