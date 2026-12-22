# VX-1170 — the closeout's document batch (notes only; the brief is the plan's last section)

**NOT DONE (first line, kept current):** steps 1 to 5 are landed; the merge-moment drafts are not.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | The reading the brief names | DONE |
| 1 | The canon contract lines (SurfaceContracts, OperationContracts, MCPSpec, TEXTKIT2_NOTES §3 and §5) | DONE (`bbfd651c2`) |
| 2 | The two checks the closeout owes | DONE — below; two proposals, nothing filed |
| 3 | MOBILE PARITY | DONE — below; the expected line is NOT true, and a ledger row is owed |
| 4 | FOR A LATER READER (the plan's first section; one `[GATE PENDING]`) | DONE |
| 5 | The handoff (`notes/handoffs/vx-1170-handoff.md`; its gate lines `[GATE PENDING]`, two tickets `[MINT AT CLOSE]`) | DONE |
| 6 | The merge-moment texts, as drafts | PENDING |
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
