# VX-1232 BATCH 5 — the small ones (VX-1271 · VX-1269 · VX-1272 · VX-1273 · VX-1185 · VX-1196 · VX-1231)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 5 BRIEF". Nothing in this record is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

**Not done (said first):** no hosted run, no stage claim and no walk by this session; every red/green below is PENDING the window.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's KICKOFF, ROSTER rows, BINDING PRINCIPLES, ARCHITECT'S RULINGS A-1232-3/-5/-7/-8, FENCE, TRAPS, F-1232-1, this brief; SessionResiliencyProtocol; SurfaceContracts "The app" and "The Bookcase and books"; the dec-5 sitting's THE LOOK 4 and 5, R-1233-10 and R-1233-12; batch 1's record; batches 2's and 3's openings, WINDOW PLANs and FOR THE ORCHESTRATOR) | DONE |
| 1 | This record, LIVE STATUS first | DONE (this commit) |
| 2 | VX-1271 — a lane's menu from its title line only; the room keeps its drop | DONE (this commit) — compiled (`bft-fixed-1`, `** TEST BUILD SUCCEEDED **`); the pins PENDING the window — "VX-1271" below |
| 3 | VX-1269 — "as collected" named for what it is (PROVISIONAL `P-1232-B5-1`) | DONE (this commit) — compiled (`bft-fixed-2`, `** TEST BUILD SUCCEEDED **`); the pins PENDING the window — "VX-1269" below |
| 4 | VX-1272 — the first note in an empty book keeps the rows where they stood | **STOPPED WITH OPTIONS (the brief's stop: the only fix is a new layout rule for the empty state) — no code** — "VX-1272" below |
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

## VX-1269 — A GATHERING'S OWN ORDER IS NAMED FOR WHAT IT IS (R-1233-10; PROVISIONAL `P-1232-B5-1`)

**What it is (traced):** a gathering holds no positions, so `Queries.assembleReading` orders a gathering whose stored `sort_field` is `manual` by `c.created_at ASC, c.id ASC` — the created date, oldest first, WHATEVER the stored direction. The dial already names that order "Created ↑" (`BookOrderChoices.all`). "as collected" / "As collected" spoke it in three places: the dial's face (`storedLabel`), the gathering's menu row (`asCollectedLabel`), and the saved-order receipt (`savedReceipt`).

**Built (one name for one order, no new word):** `BookOrderChoices.effective(_:gathering:)` — on a gathering `manual` IS created ↑ — is the one rule; `storedLabel` and `savedReceipt` name the effective order (`"Created ↑"`, receipt `"… — created ↑."`); `choices(gathering:)` lists the orders without the manual row on a gathering, so the dial lists every order ONCE: the gathering's menu (pick-saves grammar) is Entry date ↑ · Entry date ↓ · Created ↑ · Created ↓ · Last touched ↓ · Major revision ↓, its own order checked at "Created ↑" whether stored as `manual` or as `created_at ↑`, and that row lets a look go (no save — it already is the order); a finished gathering's browse menu loses its "Manual order" row the same way. `asCollectedName` and `asCollectedLabel` are deleted; `everyName` has 11 names (the 12th was "as collected"). Books are unchanged (a book's `manual` is its hand order).

**The width fallout, said:** the masthead counts the dial at the face it SHOWS, so a gathering's resting face "Created ↑ ▾" is narrower than "as collected ▾" (Study 65 vs 75 pt, Terminal 79 vs 100 by the survey): a gathering's masthead goes one line at a narrower navigator (Study 252 pt, Terminal 292). No other face moves.

**PROVISIONAL `P-1232-B5-1` (A-1232-5, for VX-1286):** built — the dial's own name, "Created ↑" (her words: "'created date' or whatever it actually is"). Alternatives: (b) "Created date" — a new word for this one place, without the arrow (her own phrase); (c) "Oldest first" — the direction in words. Within (a): the manual row is gone from a gathering's menu (two rows for one order otherwise) — that is part of the provisional too.

**The pins:** `BookOrderDialSavesTests.aGatheringsPickSavesAndItsOwnOrderIsTheCreatedDateOldestFirst` (was `aGatheringsPickSavesAndItsHandOrderReadsAsCollected`) — for a stored `manual` and a stored `created_at ↑`: the six rows, "Created ↑" checked and `.look(nil)`, "Created ↓" saves; the browse menu has no manual row. `aSavedOrderSaysSoInHerWords` — a gathering's manual receipt says "created ↑". `BookOrderConversionTests.aSmartBooksStoredOrderIsNotCalledManual` — `storedLabel` of a gathering is "Created ↑". `BookOrderDialNamesTests.theDialsNamesAreEveryNameItCanShow` — 11 names. `BookMastheadModeRowTests.atTheMeasuredWidthsTheThresholdsAreTheCountedLines` — the gathering's face at 65 pt (Study) one line at 252 (the survey array without the retired face). **`DeadVocabularyTests.noShippedWordSpeaksTheRetiredVocabulary` bans "as collected"** on every code line of the app, the shared code and the core — the phrase-gone pin. **RED ON OLD (predicted):** the dial test (labels lead with "As collected"), the receipt test, `aSmartBooksStoredOrderIsNotCalledManual`, `theDialsNamesAreEveryNameItCanShow` (12 names, "as collected" present — the count), `noShippedWordSpeaksTheRetiredVocabulary` (`BookOrderAndConversion.swift`'s two constants). GREEN on old: the threshold test (pure arithmetic over the survey numbers — a guard, not a pin).

**Where else the phrase lives (not code, not mine — FOR THE ORCHESTRATOR):** SurfaceContracts, "The book's mode row" ("a gathering reads "as collected ▾""); `notes/copy-pass/all-user-facing-strings.md:1765`. The guide's lessons and the tutorial never spoke it (`git grep -i 'as collected'` over `App`, `Sources`, `Shared`: only this batch's two test files, as the retired spelling).

## VX-1272 — THE FIRST NOTE IN AN EMPTY BOOK: STOPPED WITH THE OPTIONS (no code)

**The mechanism (traced by reading, `BookView.outlineBody`):** the Outline's column is one `VStack(spacing: 10)` — the title block (title, then the controls row "expand all · collapse all · tags", `.padding(.bottom, 22)`), then `if model.entries.isEmpty { Text(BookEmptyStateCopy.line(…)) }`, then the rows (`ForEach(rows)`). A book with chapters, or a gathering with lanes, draws its headings with no notes in it (her scene: "Shared name" with "walk chapter" and no note), so the empty-state line stands BETWEEN the title block and the first heading. The first mint makes `entries` non-empty: the line (one line of the body face) and one 10-pt row gap leave the column ABOVE every heading, in the same update that inserts the new note's row, so every heading moves up by about a line and a gap. An empty book's page is short and stands at scroll offset 0; a scroll cannot make up for content removed above the top, so no landing or keep-home code can hold the rows still. **List does the same** (`BookListView`: its empty line is a `LibraryListRow` above the groups). Read ▸ Pages and Book draw the line alone (no headings), so nothing moves there.

**Why this stops (the brief's rule):** every fix changes where or how the empty-state line stands — that is a new layout rule for the empty state, so the options go to the orchestrator and her; nothing is built.

**The options (each keeps every row above the new note where it stood):**
- **(a) The line stands after the book's headings** — at the column's end, above the foot's "+ new note" (List: after the last group). When the first note lands, only the line below it leaves. Cost: in a gathering of many empty lanes, or a book of many empty chapters, the line can stand below the page's fold, so an empty book may not say it is empty on its first screen.
- **(b) The line takes no room of its own** — drawn in the band under the controls row (the title block's 22-pt foot) as an overlay; the band is the same height with or without it, so its leaving moves nothing. Cost: the line sits close over the first heading (10 pt above it; closer in feel if VX-1273's first-heading rule lands, which takes that heading's own 28 pt of air away); a long line in a narrow column must stay one line (truncated) to fit the band.
- **(c) As is** — her word: "I don't think that's necessarily a huge issue though." The headings move up by about a line and a gap, once per book, on its first note.

**Recommendation (labelled as one):** (b) — the empty book still says so where she looks first, and the first note lands with nothing else moving; with (a) the sentence can fall off the first screen. The pin either way: the first heading's top before and after the first mint (an anchor the landing oracle already reports, `BookOutlineGeometry.anchorTops`), red on today's tree by the line's height plus 10 pt.
