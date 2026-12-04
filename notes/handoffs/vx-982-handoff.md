# VX-982 handoff — editor & take-panel fixes (2026-12-03)

## Handled with you (2026-12-04) — SETTLED

Everything below is ruled, by your words in chat (QUESTIONS #292's addendum). The four provisional calls: ⌃⌘↑/↓ stay grey for now, and a ticket makes them step the panel to the next or previous paragraph's takes once VX-1198 is fixed (VX-1217, Todo); the book doors keep the board's sentence for now, with a Low ticket for words of their own (VX-1218); the glide's speed waits for your look at the released build (VX-1219, Needs Lillian); and ⌘K over History or another sheet on the take panel will close that sheet and open the palette (VX-1220). VX-1198 moved to Todo. You saw where the take panel opens in a book's Index and how it stays open across two windows. Every open ticket from this run sits under the residual umbrella VX-1212, in Todo. VX-687 stays as it is until you say otherwise. Nothing in the checklist below waits on you any longer except VX-1219 and your eventual call on VX-687.

## Your checklist

1. **Decide the run's four provisional calls** — QUESTIONS #292 in `notes/QUESTIONS.md`, each built as described with the alternatives beside it:
   - **⌃⌘↑/↓ (previous and next block) are grey while a take panel is up in any window.** Before this run a take panel never greyed them; now they are grey with the panel open, so the caret can't move unseen beneath it. Because the app can't always tell which window you are in while a panel's sheet holds the keyboard, the grey covers every window. Keep it, make the keys step the panel to the neighbouring block, or grey them only in the panel's own window.
   - **A book's Seal or Own refuses when one of its notes holds typing that can't be saved,** in the board's existing sentence: "Unsaved changes couldn't be written — resolve that first, then retry." Keep the sentence, or give the book door words of its own.
   - **The margin rail's glide** takes 0.2 s, ease-in-out — the note side column's own motion. Keep it, or the Library info panel's 0.22 s, or a snappier settle. Watch it in Takes with the margin grid and follow-the-scroll on, when a note gets its first fan.
   - **⌘K pressed while History (or comments, a take label, the tray) is open over the take panel** opens the palette over the panel the moment that sheet closes; if you close the panel first, nothing appears. The other choice: nothing opens until you press ⌘K again.
2. **See the take panel's new history door.** Its header now reads: title · history · Open Takes mode · Close. Pressing it opens History & Lineage over the panel for that block; back returns to the panel. Say if the face needs anything.
3. **VX-1198 — the one real gap the walk confirmed, from before this run.** If a take panel is left open in one window and you click back into that window onto the panel, the app still thinks you are in the other window. In that state Export Block exports the other window's block, and ⌘K can raise the other window's palette. The block-changing verbs stay grey, so nothing gets cut or merged. It sits in the new umbrella VX-1212 at Low; say if it should be higher.
4. **VX-687** reported ⌘K and the history door dead under the take panel, seen once. Both now work and were walked. Close it, or keep it for a real-hands check?
5. **The new residual umbrella VX-1212** (Todo) holds what's left: VX-1198 above; VX-1204, three more copy doors that can miss your last half-second of typing (Duplicate Book with copies, binding a gathering with Copy In, Copy to Wing); VX-1205, Takes in Terminal at a mid-size window, whose header line wraps — that one predates this run.
6. **Things you may notice:** Lock, Archive or Delete on a take, and Seal on the Takes or Lenses board, now save your last keystrokes first. In the rare case a save is stuck (for example, the take was locked from another device while you typed), they refuse with the sentence above instead of freezing the take with your words unsaved. Unlock and Unseal always work.
7. **One test flickered at the gate:** the Takes board's randomized soak (seed 21) failed once under the full suite and passed alone twice — the same failure first seen on main on 2026-11-02 (VX-746). This run changed the Takes board's door code, so when VX-746 is traced, that trace should include this run's changes. Nothing for you to do now.
8. **The merged branch** `vx-982-editor-take-panel-fixes`: deleted on GitHub and locally at the closeout; nothing for you to do.

## What the run did

PR #57 (merge `12ab7cea2`). Your own doors now land your typing before they act: structural undo and redo (⌥⌘Z, ⇧⌥⌘Z), a take's Lock, Archive and Delete, Seal on the Takes and Lenses boards, a book's Seal, Own and delete-with-its-notes, Export Block, and Copy In from the membership choice and Arrivals. Before, words typed in the last half-second could be missed — saved as a "conflict" take after an undo, or left unsaved behind a lock, a seal or a deleted take. With Write's take panel open, ⌘K opens over it, History & Lineage opens over it from its own new history door, Export Block exports the panel's block, and ⌃⌘↑/↓ are grey instead of moving the caret beneath it. In Takes' margin grid, the column glides instead of jumping when a note's first fan appears. Two quieter fixes sit under the editor: a take the board hadn't drawn yet no longer turns an edit into a spurious conflict take, and a ring no longer ends mid-typing when your own save lands during an outside-write check.

The evidence: every fix pinned by a test that fails on the old code, run on the stage with each fix reverted and red exactly where predicted; a three-round review ladder by Opus (your waiver after the Fable limit) — rounds 1 and 2 each found one major, both fixed and proven, round 3 found none; the acceptance walk on the dev-store Debug app, 31 rows passing, the look rows in both voices; and the merge gate on the whole Mac target: 6,801 tests in 1,192 suites, the same 14 known issues main carries, and one test that failed under full load and passed alone twice (see item 7).

## Your rulings, against what shipped

- R-982-3 ⌘K over the panel: built, picked rows acting on the panel's block, leaving takes the panel away with Write; the nine cut/join/add verbs stay grey in the menu bar and, picked from the palette over the panel, say the panel's line.
- R-982-4 and R-982-6 History over the panel and its own door: built, and walked in Write and the book Index.
- R-982-7 the copy pair: both built; the review found two more Copy In doors of the same family, built too (VX-1203), and three more left for VX-1204.
- R-982-8 the glide: built for the rail engaging and letting go, as you worded it; a change in the rail's own width while it's up still moves at once.
- R-982-2 the riders: VX-324 confirmed and fixed on all three doors; VX-608 turned out already fixed (a test's timing, fixed in November), closed.

`Tools/canon-size`: 125,330 / 150,000, unchanged (the run's canon lines are in SurfaceContracts and OperationContracts, which are not loaded).

MOBILE PARITY: nothing mobile-visible — the phone's undo door already landed typing first, and no shared code changed.

The record (FOR A LATER READER at its top): `notes/plans/fixes/vx-982-editor-take-panel-fixes.md`.

## Tickets filed by this run

Tickets filed:
- [x] VX-1173 (Medium, Bug, Done): the Takes and Lenses boards' Seal now saves your last keystrokes first.
- [x] VX-1174 (Low, Bug, Done): a book's Seal now saves its notes' last keystrokes first.
- [x] VX-1175 (Low, Bug, Done): a book's Own now saves its notes' last keystrokes before copying them.
- [x] VX-1181 (Low, Bug, Done): Export Block now saves your last keystrokes before writing the file.
- [x] VX-1197 (Low, Bug, Done): an owned book's delete-with-its-notes now saves the last keystrokes first, so Put back returns them.
- [x] VX-1203 (Low, Bug, Done): Copy In from the membership choice and from Arrivals now saves the last keystrokes first.
- [ ] VX-1212 (Low, Umbrella, Todo): editor & take-panel residuals — holds the three below.
- [ ] VX-1198 (Low, Bug, Todo): after clicking back onto a take panel's sheet, the app still thinks you're in the other window.
- [ ] VX-1204 (Low, Bug, Backlog): three more copy doors can miss your last half-second of typing.
- [ ] VX-1205 (Low, Bug, Backlog): Takes in Terminal at a mid-size window — the header line wraps (predates this run).
- [ ] VX-1217 (Medium, Improvement, Todo): with the take panel open, ⌃⌘↑/↓ step it to the previous or next paragraph's takes (after VX-1198).
- [ ] VX-1220 (Medium, Improvement, Backlog): ⌘K over History (or another sheet on the take panel) closes that sheet and opens the palette.
- [ ] VX-1218 (Low, Improvement, Backlog): a book's Seal and Own get words of their own when an unsaved change stops them.
- [ ] VX-1219 (Low, Task, Needs Lillian): your look at the margin grid's glide speed in the released build.
