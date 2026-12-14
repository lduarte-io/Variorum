# VX-1086 — the merge-moment ledgers (DRAFT, applied on latest main by the merging session; nothing here lands until the PR merges)

## 1. Canon deltas (the two-file shape: the contract line in place + ONE pointer; the narrative to AppSpecRecord §s below)

### AppSpec
- **§7, the `wing` table's note** — "Wings isolate totally…" gains the crossings: "…the only crossings are the explicit move/copy doors AND the deliberate all-wings choices — the All Wings Library (its search and ⌘K's widening row) and all-wings Starred, each governed by her per-wing switches (`notes/plans/vx-1086-execution-plan.md`)."
- **§7, the `setting` seeds' comment** — the NOT-seeded list gains: `starred_scope`, `wings_out_of_all`, `wings_out_of_starred`, `wing_colors`, `wing_home_position` (ids, enums, hex and position keys only — the PLAIN promise holds; defaults at read).
- **§8, the wing cardinality line** — the same crossing clause as §7, one clause, pointer only.
- **§9, the Bookcase operations line** — grows: "…and the wing choices (`setStarredScope` · `setWingTakesPartInAll` · `setWingShownInAllStarred` · `setWingColor` · `placeWing` — synced `setting` keys, no-op guarded, undo-less; `createWing` mints past Home's stored place; `deleteWing` prunes the dead wing's id from the choice keys)". The dangling-wing sentence: "a book whose wing is gone reads as Home's EVERYWHERE (her ruling on VX-1021/VX-1133): the Bookcase, its counts, bulk tagging and the outflow, the shelf doors, the saved filter's association, the copies' tags, the name guard, the rule read and the living books".
- **§10** — one line: the Timeline's stamp lenses list the standing wing (VX-1188).
- **§12, The app** — the sidebar line's pane count (eleven → twelve, Settings ▸ Wings after Tags); the keyboard family's ⌘1–⌘9 line gains "in her order (Settings ▸ Wings)".
- **§12, The Library** — the stance line gains All wings: "picked from the wing dropdown's last entry, the Library (alone) lists every wing taking part, rows wearing their wing's colour; any deliberate switch ends it" with the pointer.

### SurfaceContracts
- **The app** — the sidebar bullet: Settings' pane count; a NEW Settings ▸ Wings bullet (the pane as built: her order = the switcher's, ⌘1–⌘9's, the cycling's and the phone's; the colour per wing through the tag colour door; the two per-wing switches; the Starred choice; the pane arranges without moving her — New Wing… does not switch, P-1086-R1-1; the reorder drag's line; what a card's message speaks and where). The Open list and Starred bullet: Starred across wings by colour (W-4′ as built; the store-wide star set behind every star door). The keyboard family: ⌘1–⌘9 in her order. The wing switcher line (Bookcase section): the ▾ list's dots and its "All wings" last entry; Delete Wing's confirm carries the Trash sentence (P-1086-A-11, hers to re-word before 1.7).
- **The Library** — the isolation sentence gains the crossings (m2-1); a new All Wings passage: W-2′/W-3′ as built (the scope per window, ended by any deliberate switch; rows' dots; "in: all wings" chip; `#tag` by path across the wings taking part; no line names a left-out wing; the bulk acts by path, P-1086-A-12; ⌘K's widening row, R-1036-27/P-1086-A-8).

### OperationContracts
- The Bookcase operations entry: the five wing-choice operations' contract (one line each: rows touched, refusals, no-op guards, no undo); `createWing`'s amendment; `deleteWing`'s prune; `moveWingContents`/rename acts bump the session-wide act generation.
- `tagAllMembers` / `applyAutoTag`: the effective-wing comparison (VX-1133).
- `timelinePage(wingID:)` and the Library reads' `wings:` forms; `Queries.sidebarStars` (the shown rows beside every live star).
- The dangling-wing sweep's sentence under deletion/restoration: a dangling wing reads as Home's at every door (the table's F/C/O rows by name, pointer to the batch 1 record).

### MCPSpec
- NOTHING MOVES (verified at review: no wire answer changed). `list_wings` stays Home-first — a ticket notes the divergence from her order (below).

### The design record (`notes/plans/vx-1036-organizing-inside-a-book.md`)
- W-5′ and W-9′ amended in place for the colour ruling of 2026-12-03 (twelve defaults + hex through the tag selector; the value `TagColorChoice.stored`), pointer to VX-1086's plan; the STATUS banner notes VX-1086 BUILT when the PR merges (VX-1085 already closed).

### AppSpecRecord
- The dated entry for VX-1086 (the narrative: her kickoff, the rulings as bound, the colour ruling's landing, the dangling-wing ruling finished, the ladder's two rounds, the provisionals' ids, the PR) under §7, §9, §12 and the operations/surfaces by name.

## 2. QUESTIONS — the one bundle (every PROVISIONAL, by id, with corrected premises)
P-1086-A-1…A-12 (A-1 with SyncSpec §6's outcome stated; A-11 = VX-1331's sentence, hers before 1.7; A-12 = the bulk acts by path) · P-1086-B1-1 (a gone wing's shelves) · P-1086-B2-1…B2-11 (B2-5 RESTATED: the per-appearance count scales with the store too — the reviewer's premise correction; alternatives unchanged) · P-1086-B3-1…B3-6 · P-1086-B4-1…B4-3 · P-1086-R1-1 (the pane arranges, as (a)) · P-1086-R1-2 (its words).

## 3. Tickets to file at the closeout (each triaged to the labeling rule; grouped for the handoff)
- **(walk observation, hers)** Standing in ALL WINGS, the wing menu's act rows — Rename Wing…, Move Everything to Another Wing ›, and above all **Delete Wing…** — still render and act on the PREVIOUSLY standing wing without naming it (the re-walk's `z19`: the submenu excluded the long-winded wing, proving the hidden target). Delete is where an unnamed target matters most (dec11's word, taken). Her call: hide the act rows in All wings, or name the wing in each row. Improvement · Confirmed · Library & sidebar · Medium · Needs Lillian.
1. The Open list's one-shot wing reads go stale after a note's wing moves outside the window's own model (the wire, sync, another window) — Bug · Confirmed · Library & sidebar · Low. (Batch 1's returned item; m-1 fixed the same-session half.)
2. The wire's `set_book_shelf` REDO goes quiet for a book whose wing is gone (its replay probes the shelf against the stored wing; the undo works) — Bug · Confirmed · MCP · Low.
3. The dangling-wing readers left deliberately unfixed: O4 (a legacy v1 DRAFT rule resolves paths in the stored wing) and the app-side `tagIsLive(…, wingID: stored-id)` callers — Debt · Suspected · Books · Low; after the tag fold merges.
4. The All Wings Library follows other wings' moves and tag changes only at her next question or row act (the held window is the standing wing's; the vocabularies refresh per span and row act — m2-2 closed the standing wing's half) — Improvement · Confirmed · Library & sidebar · Low.
5. AppSpec §7's `reading.lanes` line and two lanes comments say "the later edit wins whole"; SyncSpec §6 says the first change the server takes wins — Debt · Confirmed · Docs/App shell · Low · Wording (for the docs pass; m-5's canon sibling).
6. `list_wings` answers Home first while every in-app list follows her order — Improvement · Suspected · MCP · Low · Needs Lillian (whether the wire should follow `WingOrder`).
(FILED ALREADY: VX-1333, under VX-1324.)

## 4. VX-1286 — her hands-on list (added at the merge)
- Settings ▸ Wings: a reorder drag by hand (the line and the drop; synthetic drops were unreliable), and the pane's feel in both voices.
- The All Wings Library: pick it, search it, `#tag` across wings, open a row and come back.
- Starred on All wings: the colours, a switched-out wing, opening another wing's star.
- The Delete Wing confirm's Trash sentence (P-1086-A-11) — her wording review before 1.7 (her 2026-12-13 word).
- The pane's New Wing… staying put (P-1086-R1-1) — does it feel right?

## 5. MOBILE PARITY
`notes/MobileSoul.md` rows: (1) the phone's wing list follows her order NOW (shipped through the shared brain; pinned by `MobileWingOrderTests`); (2) the phone's Starred stays this wing's; all-wings Starred, wing colours and the All Wings Library are Mac-only until their VM tickets (VM-133 holds the search's phone arm).

## 6. The master plan, run-finals-ledger, canon-size, board
The in-flight row retired; the closeout paragraph; the run's final line into `notes/plans/run-finals-ledger.md`; `Tools/canon-size` run and its line into the handoff; members closed (VX-1041 · VX-1087 · VX-1088 · VX-1021 · VX-1133 · VX-1188 · VX-1222 · VX-1331 Done; VX-1086 Done at the merge); every filed ticket triaged; the handoff `notes/handoffs/vx-1086-handoff.md` with the filed-tickets checklist, repeated as the session's last message.
