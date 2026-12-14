# VX-1086 — Wings: her handoff (2026-12-13)

Wings is merged: the All Wings Library, Starred by wing colour, and Settings ▸ Wings, with the riders. PR #79, merge `f3cd1951a`. The record is `notes/plans/vx-1086-execution-plan.md` (its §3 holds every provisional in full); the bundle for your calls is `notes/QUESTIONS.md` #297. Everything below is self-contained.

## Your checklist

- [ ] **The wing menu in All wings acts on a wing it doesn't name — Delete first.** Standing in All wings, the masthead menu still shows Rename Wing…, Move Everything to Another Wing › and Delete Wing…, and they act on the wing you were standing in BEFORE you picked All wings, without saying which. The walk proved it: the Move Everything submenu offered every wing except the long-winded one — the hidden target. Delete is where this matters most: you could delete a wing the menu never named. Your call (ticket VX-1341, Needs Lillian): hide those rows in All wings, or make each row name its wing. The picture: `~/dev/variorum/notes/plans/vx-1086-screens/z19-move-submenu.png`.
- [ ] **VX-1331's Delete Wing sentence — your wording review before 1.7 ships** (your word: the releasing session). The confirm on an empty wing now says: **"It's empty. Its shelves go with it. Anything deleted from it that is still in the Trash stays there, and comes back to Home if you put it back."** The picture of the real confirm: `~/dev/variorum/notes/plans/vx-1086-screens/y10-delete-confirm-trash-sentence.png`.
- [ ] **Three things nobody has looked at with eyes** (hosted tests cover each; they're on VX-1286 for your hands): a true mixed-wing bulk pick live (the Tag menu offering every picked wing's paths, acting by path); the actual Move Everything move (the cross-window redraw is pinned, not walked); a multi-colour spread of wing dots in Cards and Timeline (List showed it live; in Cards/Timeline the walk only saw one wing's rows on screen).
- [ ] **QUESTIONS #297** — the run's provisionals, each built to the stated default. The ones with product flavour: P-1086-A-12 (a mixed-wing bulk act acts BY PATH, minting nothing), P-1086-R1-1 (New Wing… from the pane does NOT switch the main window — walked, it stays put), P-1086-B1-1 (a gone wing's shelves lie dormant; its books read as Home's unshelved).
- [ ] **Try with your hands (VX-1286, updated):** the Wings pane's reorder drag (the line shows where the drop lands — synthetic drags couldn't prove the feel), the pane in both voices, All wings end to end (pick it, search, `#harbour`, open a cross-wing row, come back), Starred across wings with a recolour, and the ⌘K widening row pressed with the mouse (walked and working — just worth your own press).

## What shipped

**The All Wings Library (VX-1041).** The wing dropdown's last entry (both hosts, shown while a second wing exists). The Library alone lists every wing taking part — List, Cards and Timeline rows each wearing their wing's colour dot; per window, in memory; any deliberate wing switch ends it; the masthead word returns to your standing wing. Search crosses with it ("in: all wings" chip, honest counts, `#tag` by PATH across wings, each note's pills its own wing's); ⌘K's last row widens the same question in place (R-1036-27). A row's acts run in the row's own wing. Opening a row follows to its wing; back lands in All wings with the question intact.

**Starred by wing colour (VX-1087).** The synced `starred_scope` choice (This wing · All wings). Under All wings the sidebar's Starred lists every taking-part wing's stars in your one order, another wing's rows wearing their wing's colour on the ★. Every star door reads the store-wide set — a left-out wing's star still unstars.

**Settings ▸ Wings (VX-1088).** The twelfth pane, after Tags. One card per wing in YOUR order — the one order the switcher, ⌘1–⌘9, the masthead cycle and the phone's list now all read (Home re-orderable like any wing). Per card: the ⌘-number, the colour (the tag selector's twelve defaults + custom hex — your 2026-12-03 ruling; "none" returns the wing's default), the census, Rename…/Move Everything…/Delete…, and two switches — "Take part in all-wings search" and "Show in all-wings Starred" (a switched-out wing leaves at once, nothing saying so). The pane arranges without moving you: New Wing… mints without switching; the reorder drag shows its landing line; refusals speak on the pane's own line, never in the main window.

**The riders.** VX-1021 · VX-1133: a book whose wing is gone reads as Home's EVERYWHERE (your ruling), one effective-wing rule through every door — Bookcase, counts, bulk tagging, outflow, shelf doors, saved filters, copies' tags, name guard, rule reads, living books. VX-1188: the Timeline scopes to the standing wing (or the wings taking part). VX-1222: the Open rows' wing labels re-ask across windows after any move. VX-1331: the Trash sentence above.

**Storage.** Five synced `setting` keys (`starred_scope` · `wings_out_of_all` · `wings_out_of_starred` · `wing_colors` · `wing_home_position`) — ids, enums, hex and positions only, the PLAIN promise holds; no schema change; nothing under `Sync/`.

## The gate (every line is the run's own)

- Core, whole, headless: "━ Test run with 4655 tests in 649 suites passed after 355.369 seconds with 15 known issues."
- The whole Mac under `Tools/active-host`: "━ Test run with 7024 tests in 1231 suites passed after 2813.390 seconds with 15 known issues." — executed 6990 (passed 6985, failed 0, expected failures 5), 34 skipped; HOLD ACTIVE at 788 ms, the CLOSE clean. Zero failures; no known issue added.
- The phone, whole target (settled simulator): "━ Test run with 1336 tests in 240 suites passed after 927.203 seconds with 6 known issues."
- Every bug-class pin proved red by behavioural revert — eleven single-revert products at the close alone; three pins that looked hollow were re-traced as PIN error, rewritten, and proved red honestly (H-1…H-3, the record §9).
- `Tools/canon-size`: 131,082 / 150,000 (headroom 18,918).

## Context from the wave

vx-1232's drag sweep found misbehaving drags on the Library and the sidebar — they are VX-1336…VX-1339, that run's tickets, not this one's. The tag fold (VX-1186) holds the wave's `Sync/` slot; this run's O1/O2 dangling-wing hunks landed on the fold's own terms through dec11.

## Tickets filed by this run

All seated as sub-issues of the residual umbrella VX-1340 ("Umbrella: VX-1086 residuals", Todo, Low).

Tickets filed:
- [ ] VX-1341 (Medium, Improvement, Needs Lillian): in All wings the wing menu's act rows (Delete first) act on the previously standing wing without naming it — hide them there, or name the wing.
- [ ] VX-1342 (Low, Bug): the Open list's one-shot wing reads go stale when a note's wing moves outside the window's own model (the wire, sync, another window) — the same-session half was fixed in-run.
- [ ] VX-1343 (Low, Bug): the wire's `set_book_shelf` REDO goes quiet for a book whose wing is gone (the undo works).
- [ ] VX-1344 (Low, Debt): the dangling-wing readers deliberately left: O4 (a legacy v1 DRAFT rule resolves paths in the stored wing) and the `tagIsLive(…, stored-id)` callers — after the tag fold merges.
- [ ] VX-1345 (Low, Improvement): the All Wings Library follows other wings' moves and tag changes only at the next question or row act.
- [ ] VX-1346 (Low, Debt, Wording): two AppSpec lanes comments still say "the later edit wins whole"; SyncSpec §6 says the first change the server takes wins — for the docs pass.
- [ ] VX-1347 (Low, Improvement, Needs Lillian): `list_wings` answers Home first while every in-app list follows your order — should the wire follow `WingOrder`?
- [x] VX-1333 (filed mid-run under VX-1324): the words-guard refuses every Settings capture while the Bookcase quick-entry is on screen (AXError -25200 on its text area).
