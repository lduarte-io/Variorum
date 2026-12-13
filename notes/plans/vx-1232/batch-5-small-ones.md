# VX-1232 BATCH 5 — the small ones (VX-1271 · VX-1269 · VX-1272 · VX-1273 · VX-1185 · VX-1196 · VX-1231)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 5 BRIEF". Nothing in this record is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

**Not done (said first):** no hosted run, no stage claim and no walk by this session; every red/green below is PENDING the window.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's KICKOFF, ROSTER rows, BINDING PRINCIPLES, ARCHITECT'S RULINGS A-1232-3/-5/-7/-8, FENCE, TRAPS, F-1232-1, this brief; SessionResiliencyProtocol; SurfaceContracts "The app" and "The Bookcase and books"; the dec-5 sitting's THE LOOK 4 and 5, R-1233-10 and R-1233-12; batch 1's record; batches 2's and 3's openings, WINDOW PLANs and FOR THE ORCHESTRATOR) | DONE |
| 1 | This record, LIVE STATUS first | DONE (this commit) |
| 2 | VX-1271 — a lane's menu from its title line only; the room keeps its drop | DONE (this commit) — compiled (`bft-fixed-1`, `** TEST BUILD SUCCEEDED **`); the pins PENDING the window — "VX-1271" below |
| 3 | VX-1269 — "as collected" named for what it is (PROVISIONAL `P-1232-B5-1`) | NOT-STARTED |
| 4 | VX-1272 — the first note in an empty book keeps the rows where they stood | NOT-STARTED |
| 5 | VX-1273 — the first heading at the title block's own spacing (PROVISIONAL `P-1232-B5-2`) | NOT-STARTED |
| 6 | VX-1185 — Settings rings in the voice's accent | NOT-STARTED |
| 7 | VX-1196 — no raw error on a face (`TagsViewModel`, `ReadingsViewModel`) | NOT-STARTED |
| 8 | VX-1231 — `GatheringMint.swift`'s comments (comment-only) | NOT-STARTED |
| 9 | Headless builds — fixed `DerivedData/vx1232-b5`, old `DerivedData/vx1232-b5-old` | NOT-STARTED |
| 10 | The WINDOW PLAN and the walk checklist, then READY | NOT-STARTED |

No revert is in flight in this worktree; the old tree will be made in a throwaway detached worktree (`~/dev/variorum-vx-1232-b5-old`), never here.

## VX-1271 — A LANE'S MENU OPENS FROM ITS TITLE LINE ONLY (R-1233-12)

**The mechanism (traced by reading, `BookView.laneHeader` / `laneRoom`, `BookListView.sectionGap` before this commit):** the page's room under an EMPTY lane (`laneRoom` — the next heading's 28-pt air, or the end room) carried `.contextMenu { laneMenu(lane) }` for the empty lane; List's gap under an empty lane's heading did the same. **What the brief asked to check — the air above a title where no empty lane precedes it: it DID open the menu.** In `laneHeader`'s `else` arm the title line was `.padding(.top, BookLanes.headingAir)` THEN `.contentShape(Rectangle())` THEN `.contextMenu`, so the menu's hit area was the padded row: the 28 pt of blank page above every lane title (the gap under the previous lane's last note) opened that lane's menu — the "kind of close to walk" hit area of her words.

**Built:** `laneRoom` and List's room carry no menu (each keeps its drop, unchanged); the page's title line is one function, `laneMenuLine` — the title line across the page's width, `.contentShape` and `.contextMenu` on it — and both arms of `laneHeader` draw it, the `else` arm padding the air OUTSIDE it, so the air takes the heading's drop (the drop target is applied after the padding, as before) and no menu. The navigator's lane row and List's heading row keep their menus. Nothing else moves: the layout is the same views at the same sizes.

**The pins (`EmptyLaneDropTests`, source-read — the shape of the pins they replace):** `aLanesMenuOpensFromItsTitleLineOnly` (was `theRoomUnderAnEmptyLaneOffersThatLanesMenu`, which asserted the retired room menu) — the room keeps its drop and has no `.contextMenu`; `laneHeader` has no `.contextMenu` of its own and draws `laneMenuLine(lane)` in both arms; the `else` arm pads the air after the line, the drop target after the padding; `laneMenuLine` carries the menu and no padding; exactly two `.contextMenu { laneMenu(lane) }` in `BookView.swift` (the title line's, the navigator row's). `theListsRoomUnderAnEmptyLaneOffersNoMenu` (was `theListsRoomUnderAnEmptyLaneOffersThatLanesMenu`) — List's room keeps its drop, has no menu; the List heading keeps `laneMenu(lane)`. **RED ON OLD (predicted):** both, at the room's `!contains(".contextMenu")` claim (and the page pin again at the heading's, and its `laneMenuLine` `#require`).
