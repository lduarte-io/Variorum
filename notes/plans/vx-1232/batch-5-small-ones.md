# VX-1232 BATCH 5 — the small ones (VX-1271 · VX-1269 · VX-1272 · VX-1273 · VX-1185 · VX-1196 · VX-1231)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 5 BRIEF". Nothing in this record is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

**Not done (said first):** VX-1272 is STOPPED with its options, no code (the brief's stop — every fix is a new layout rule for the empty state). No hosted run, no stage claim and no walk by this session; every red/green below is PENDING the window. **Machinery:** the session died once at the Opus budget limit after VX-1269 (`6afc9df47`, nothing lost) and was resumed in place; the coordinator's QUIET from 15:10 held the last builds — VX-1185, VX-1196 and VX-1231 are committed UNBUILT, the old tree's source is made but not built (LIVE STATUS 9).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's KICKOFF, ROSTER rows, BINDING PRINCIPLES, ARCHITECT'S RULINGS A-1232-3/-5/-7/-8, FENCE, TRAPS, F-1232-1, this brief; SessionResiliencyProtocol; SurfaceContracts "The app" and "The Bookcase and books"; the dec-5 sitting's THE LOOK 4 and 5, R-1233-10 and R-1233-12; batch 1's record; batches 2's and 3's openings, WINDOW PLANs and FOR THE ORCHESTRATOR) | DONE |
| 1 | This record, LIVE STATUS first | DONE (this commit) |
| 2 | VX-1271 — a lane's menu from its title line only; the room keeps its drop | DONE (this commit) — compiled (`bft-fixed-1`, `** TEST BUILD SUCCEEDED **`); the pins PENDING the window — "VX-1271" below |
| 3 | VX-1269 — "as collected" named for what it is (PROVISIONAL `P-1232-B5-1`) | DONE (this commit) — compiled (`bft-fixed-2`, `** TEST BUILD SUCCEEDED **`); the pins PENDING the window — "VX-1269" below |
| 4 | VX-1272 — the first note in an empty book keeps the rows where they stood | **STOPPED WITH OPTIONS (the brief's stop: the only fix is a new layout rule for the empty state) — no code** — "VX-1272" below |
| 5 | VX-1273 — the first heading at the title block's own spacing (PROVISIONAL `P-1232-B5-2`) | DONE — part A the oracle and the pin (`c3c4646ba`, `bft-fixed-4`), part B the rule (this commit, `bft-fixed-5`, `** TEST BUILD SUCCEEDED **`); the pin and the measured gap PENDING the window — "VX-1273" below |
| 6 | VX-1185 — Settings rings in the voice's accent | WRITTEN (this member's commit) — NOT YET BUILT (the coordinator's QUIET from 15:10); the pin PENDING the window — "VX-1185" below |
| 7 | VX-1196 — no raw error on a face (`TagsViewModel`, `ReadingsViewModel`) | WRITTEN (this member's commit) — NOT YET BUILT (QUIET); the pin PENDING the window — "VX-1196" below |
| 8 | VX-1231 — `GatheringMint.swift`'s comments (comment-only) | WRITTEN (this member's commit) — every changed line a comment (`git diff` checked); `swift build` and the planner's suites NOT YET RUN (QUIET) — "VX-1231" below |
| 9 | Headless builds — fixed `DerivedData/vx1232-b5`, old `DerivedData/vx1232-b5-old` | IN-PROGRESS — fixed built through VX-1273 (`bft-fixed-5`); VX-1185, VX-1196, VX-1231 unbuilt (QUIET from 15:10); the old tree's source made and checked (`~/dev/variorum-vx-1232-b5-old`, every reversal clean), its DerivedData made (packages copied, repointed), NOT built |
| 10 | The WINDOW PLAN and the walk checklist, then READY | WRITTEN (below) — the build lines PENDING |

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

## VX-1273 — THE PAGE'S FIRST HEADING STANDS AT THE TITLE BLOCK'S OWN SPACING (PROVISIONAL `P-1232-B5-2`)

**The mechanism (traced by reading, `BookView.outlineBody` and the heading views):** every heading row on the Outline's page is its air plus its title line — `chapterHeader` `.padding(.top, 28)`, a lane's title line `.padding(.top, BookLanes.headingAir)` (28), "unfiled" and a tag path's `.padding(.top, 28)`. The air is the room between the notes above a heading and its title; the FIRST heading has no notes above it, so its 28 pt stacked on the title block's own `.padding(.bottom, 22)` and the column's 10-pt row gap: **60 pt from the controls row's foot to the first heading's title line**, where a mid-page heading stands 28 + 10 under the last note above it.

**Built:** part A (`c3c4646ba`, kept on the old tree) — the oracle `BookOutlineGeometry.controlsFeet` (the title block's foot before its bottom air, in the page's visible space, DEBUG only) and the pin. Part B (this commit) — `headingAir(first:)`: none on the page's first row, `BookLanes.headingAir` on every other; the column hands `first: row.id == rows.first?.id` to `smallRow`, which gives each heading kind its air (`chapterHeader`, `laneHeader`, `laneUnfiledHeader`, the plain "unfiled", the tag path); **a new manifest shape, `.leadHeading`** (`BookOutlineHeightModel` — modelled 23 = 51 − 28), asked through ONE rule, `BookViewModel.headingShape(_:first:)`, by the column's `OutlineRunRow` and by `outlineHeightManifest` alike, so the first heading never teaches the shape of the headings after it a height 28 pt short (heights are learned by shape). Mid-page headings, the rooms under empty lanes (a first heading never has an empty lane above it), the end room and the chapter end zone are unchanged. The first heading's drop reach is its line (it has no air to reach into; above it is the title block). The VX-1271 pin's source match follows the padding's new argument (`.padding(.top, air)`).

**The gap, before and after (computed from the layout's own numbers, the same in both voices — the three are fixed points; the pin's window lines are the measurement):** BEFORE 22 + 10 + 28 = **60 pt** from the controls row's foot to the first heading's title line; AFTER 22 + 10 = **32 pt**. Each voice's title line (the heading's own height after its air) comes from the pin's `VX-1273 GAP` line — PENDING the window, both voices, both kinds, on both trees.

**PROVISIONAL `P-1232-B5-2` (A-1232-5, for VX-1286 — the amount is hers to pass at her look):** built — (a) no air above the page's first heading (32 pt under the controls row). Alternatives: (b) half the air (14 pt: 46 pt under the controls row); (c) keep the heading's air and trim the title block's own 22-pt foot instead (the controls row would then sit 10 + 28 = 38 pt over a first heading, but also 10 pt over a book's first card in a flat book).

**The pin (`OutlineFirstHeadingGapTests.theFirstHeadingStandsAtTheTitleBlocksOwnSpacing(voice:kind:)`, hosted, `.serialized`; four cases — Terminal and Study × a chaptered book whose first chapter is "walk chapter" and a laned gathering):** the book mounted at 1200 × 900 under `withAdoptedTheme` with the voice set; settled until the controls foot and both headings' anchors are reported and unchanged for ten turns; the title line = the second heading's row height − 28; claims: the first heading's row starts 32 pt under the controls foot (± 1); its height is its title line's (± 1 — no air); its title line stands 32 pt under the controls foot (± 1.5); the second heading stands below the first's notes. Prints `VX-1273 GAP (<voice>, <kind>): … N pt (first row top +…, first h …, mid-page h …, title line …)`. **RED ON OLD (predicted, all four cases):** the first heading's height = the mid-page heading's (≈ 28 over its title line) and the gap ≈ 60 — two issues per case (`firstHeight − titleLine`, `gap − 32`); the row-start claim stays green (32 on both trees).

## VX-1185 — SETTINGS' SELECTION MARKS IN THE VOICE'S ACCENT

**The mechanism (traced by reading):** Settings sets `.tint(tokens.accent)` at its root (`AppSettingsView`), so the system controls inside it — toggles, checkboxes, pickers — take the voice's accent. `Color.accentColor` does not follow `.tint`: it is the app's accent colour, on macOS the system accent (blue), so a mark drawn with it is blue in both voices. **The sweep** (every Swift file of `Features/Settings/` and Settings ▸ MCP's `Features/MCP/MCPPane*.swift`; `git grep` for `accentColor` / `controlAccentColor` over the whole Mac app and `Shared/` besides): ONE Settings site — `PaletteSettingsRow`'s chosen-swatch ring (`.strokeBorder(chosen ? Color.accentColor : .clear …)`). The other system-accent reads in the app are not Settings faces (`ReferencePanel`'s selected row; `PaneSurface`'s fallback when no tokens are handed in — the editor seam, not touched). Settings ▸ Wings is not on this branch's tree (Wings' branch); the tag colour popover's files (`TagColorDoor.swift`, `TagColorSelector.swift`) read no system accent and are not edited.

**Built:** the ring is `theme.tokens(for: scheme).accent` — the pane's own voice accent, the one Settings' `.tint` names — with a one-line why. No literal colour; no allow-list widened.

**The pin (`SettingsAccentInkTests`, source walk — the dead-vocabulary pin's form):** `noSettingsFaceDrawsASelectionMarkInTheSystemAccent` — no code line of a Settings face (the files above; the walk's non-vacuity: more than 15 files, the palette row and `MCPPane.swift` among them) contains `accentColor` or `controlAccentColor`; `theMatcherFiresOnTheSystemAccentOnly` — the control. **RED ON OLD (predicted):** the first, naming `PaletteSettingsRow.swift:128`. **For the merge (FOR THE ORCHESTRATOR):** the walk covers every file of `Features/Settings/`, so a Settings face another effort adds with `Color.accentColor` (Wings' extracted popover, Settings ▸ Wings) would red it at the second merger — the rule working, said in advance.

## VX-1196 — NO RAW ERROR ON A FACE

**The mechanism (traced by reading):** `TagsViewModel.message(_:)` and `ReadingsViewModel.message(_:)` word every `OperationError` (their own arms, then `OpsRefusalCopy`), but `guard let op = error as? OperationError else { return "Operation failed: \(error)" }` put any other failure — a store read that failed, an error no table names — on the tag and book faces as its raw text.

**The one home (found, not invented):** `OpsRefusalCopy.sentence(for:roads:)` in `Shared/OpsRefusalTable.swift` — "THE ONE PLAIN FALLBACK … both platforms' words": the shared table's sentence where it words the error, else `OpsRefusalCopy.unexpectedFailure` ("That couldn't be done."), the raw detail to the unified log as private text. Until now only the phone's road spoke it; the Mac's `OpsRefusalCopy.message(for:)` still ends in `String(describing:)` for an unworded non-refusal (unchanged here — it is every Mac face's, not these two's).

**Built:** each raw branch returns `OpsRefusalCopy.macWords(for: error) ?? OpsRefusalCopy.sentence(for: error, roads: .mac)` — the Mac's own words for an error it words (e.g. an AI book move's undo refusal), else the plain fallback. The shared doc's "today only the phone's road speaks it" is corrected in place. **New user-facing words: none** — "That couldn't be done." is the shared sentence, now also on these two Mac faces; "Operation failed: …" is gone from the app (`git grep 'Operation failed'` over `App/` and `Shared/`: nothing).

**The pins (`RawErrorWordsTests`):** `theTagFacesSayThePlainFallback`, `theBookFacesSayThePlainFallback` — each message fed an error whose text reads like a store failure ("SQLite error 10: disk I/O error …") holds none of its text, no "Operation failed", and is exactly `OpsRefusalCopy.unexpectedFailure`. **RED ON OLD (predicted):** both, three issues each.

## VX-1231 — `GatheringMint.swift`'S COMMENTS (comment-only; A-1232-7, the tag fold's answer in)

Removed from `walk`'s and `outcome`'s docs and comments: every review-round id ("ladder round 2, R2-F1", "ladder round 3, R3-F1", "(R2-F1)", "R2-F1 piece 2b; round 3, R3-F1", "ladder rounds 2–3's decisions") and the batch-record pointer ("both recorded in the batch record"); each sentence keeps its substance and says what is true now — `readsAhead` false is now said as "the walk without its read-ahead decisions (the musts read first, the pick that meets later groups)". Ruling ids stay as pointers (R98, R-VX214-4, P-1085-R2-2, P-1085-R3-1). **Every changed line is a comment** (`git diff` filtered to non-comment lines: none). `Queries/GatheringMintQueries.swift` is untouched. Proof owed: `swift build` and the planner's suites (`swift test --filter GatheringMint`) — PENDING QUIET OFF.

## WINDOW PLAN (every leg `test-without-building` on prebuilt trees; nothing built and no source edited inside the window)

**1. The products (both headless, no stage):**
- **FIXED** — the code of `1003d1d6e` (every later commit is `notes/` only: from the repo root, `git diff --stat 1003d1d6e HEAD -- ':(exclude)notes'` must print nothing), built into `App/Variorum/DerivedData/vx1232-b5` (made fresh: `SourcePackages/` APFS-copied from `vx1232-b3`, `workspace-state.json` repointed at its own packages, no build database):
  `cd ~/dev/variorum-vx-1232/App/Variorum && xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1232-b5`
  Built per member: `bft-fixed-1` (VX-1271) · `bft-fixed-2` (VX-1269) · `bft-fixed-3` (VX-1273 A's oracle) · `bft-fixed-4` (A with its pin) · `bft-fixed-5` (VX-1273 B) — each `** TEST BUILD SUCCEEDED **`. **The final build at `1003d1d6e`: PENDING (QUIET).** Run description `DerivedData/vx1232-b5/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`.
- **OLD** — `~/dev/variorum-vx-1232-b5-old`, a throwaway worktree detached at `1003d1d6e`, the batch's product fixes reversed newest first — every one applied clean:
  ```zsh
  B=App/Variorum/Variorum
  git show 97e1a5b56 -- $B/Features/Tags/TagsViewModel.swift $B/Features/Readings/ReadingsViewModel.swift App/Variorum/Shared/OpsRefusalTable.swift | git apply -R   # VX-1196
  git show 53a5d71db -- $B/Features/Settings/PaletteSettingsRow.swift | git apply -R                                                                       # VX-1185
  git show 6121af25d -- $B/Features/BookView/BookView.swift $B/Features/BookView/BookViewModel.swift $B/Surface/BookHeightManifest.swift | git apply -R     # VX-1273 part B
  git show 6afc9df47 -- $B/Features/Readings/BookOrderAndConversion.swift $B/Features/BookView/BookMastheadModeRow.swift | git apply -R                     # VX-1269
  git show 612fac359 -- $B/Features/BookView/BookView.swift $B/Features/BookView/BookListView.swift | git apply -R                                          # VX-1271
  ```
  KEPT on it: every test file as the branch leaves them; VX-1273 part A (`c3c4646ba` — the `controlsFeet` oracle the gap pin reads); VX-1231 (`1003d1d6e`, comments only — no behaviour). **Checked after the reversal:** against the pre-batch tree `ce57b8e6a`, nine of the ten product files differ in 0 lines, and `BookView.swift` only in part A's oracle (the DEBUG read of the controls row's foot, its store, reader, recorder, release and reset). Its DerivedData `App/Variorum/DerivedData/vx1232-b5-old` (in THIS worktree) made with only `SourcePackages/` APFS-copied from `vx1232-b5`, `workspace-state.json` repointed (its own packages; the local package at the throwaway worktree); no build database. **Built: PENDING (QUIET).**
  `cd ~/dev/variorum-vx-1232-b5-old/App/Variorum && xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath ~/dev/variorum-vx-1232/App/Variorum/DerivedData/vx1232-b5-old`
- **Binary checks after both builds: PENDING.**
- **The core package (headless, no stage — VX-1231's proof): PENDING (QUIET)** — `swift build` and `swift test --filter GatheringMint` from the repo root.

**2. Preconditions at the GO and after EVERY leg** (the earlier batches' list): zero Variorum instances by path (`pgrep -lx Variorum`; `pgrep -lf "MacOS/Variorum$"`; the installed app's folder only ever bracketed, `/Applications/[V]ariorum.app/Contents/MacOS`); `git status --porcelain` in this worktree shows nothing of this batch's; `uptime` and other `xcodebuild`/`swift-build`/`swift-frontend`; the count of new `~/Library/Logs/DiagnosticReports/Variorum-*.ips`; `pgrep -fl "Problem Reporter"`; the frontmost app.

**3. The commands** (zsh, from `~/dev/variorum-vx-1232/App/Variorum`; `W` a fresh session-scratch folder; each leg in its own session — perl `POSIX::setsid` — polled in calls well under three minutes; a leg at 0 % CPU for three minutes is `sample`d into the scratchpad and only its own PID stopped):

```zsh
X=DerivedData/vx1232-b5/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
XO=DerivedData/vx1232-b5-old/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
pins=(EmptyLaneDropTests BookOrderDialSavesTests BookOrderConversionTests BookMastheadModeRowRuleTests
  BookOrderDialNamesTests OutlineFirstHeadingGapTests SettingsAccentInkTests RawErrorWordsTests)
pins=(${pins/#/-only-testing:VariorumTests/})
dead=(-only-testing:VariorumTests/DeadVocabularyTests)
words=(DeadVocabularyTests VocabularySweepTests CommitVocabularyTests StatusSeamVocabularyTests SnippetsVocabularyTests
  CopyRegisterPinTests Phase13pCopySweepTests)
words=(${words/#/-only-testing:VariorumTests/})
reg=(
  ArrivalArmsTests AscentDoorTests AscentRoutingTests BindDoorTests BookAnchorTests BookArchivedLineTests
  BookArrivalsReviewTests BookArrivalsTests BookAscentDeclarationTests BookCardHeightStabilityTests BookCardTagsTests
  BookCarryLiveBlockTests BookCarryTests BookChooserOrderTests BookDropTests BookEditHereRiderTests BookFilterBarTests
  BookFocusFoldTests BookFoldDisclosureTests BookHeightManifestTests BookIndexCarryAnchorTests BookIndexCarryBlockTests
  BookIndexColumnHeightsTests BookIndexEditingTests BookIndexLandingTests BookIndexTakesTests
  BookIndexToOutlineBlockLandingTests BookIndexToOutlineCarryTests BookLeavingRegistryTests BookLeavingSavepointTests
  BookListAIMarksFaceTests BookListAIMarksHoldTests BookListAIMarksHostTests BookListAIMarksMountedTests
  BookListModeRulesTests BookListMountedTests BookListPanelMountedTests BookListPanelRuleTests BookListPanelStateTests
  BookListPanelWidthTests BookListRowsTests BookListSelectionTests BookListTagsSwitchPlaceTests BookListTitleClickTests
  BookMastheadFitsItsColumnTests BookMastheadModeRowMountedTests BookMastheadMountedTests BookMastheadRowHeightTests
  BookMastheadSourceTests BookMastheadStableWidthsTests BookMintArrivalTests BookMintLandingTests
  BookNamePerWingDoorTests BookNavigatorFloorTests BookNavigatorFollowTests BookNavigatorViewedPairTests
  BookNoteBoxOpenDoorTests BookNoteStepTests BookOpenDoorMountTests BookOpenDoorRuleTests BookOpenDoorShellTests
  BookOutlineCostTests BookOutlineHeightsTests BookOutlineLandingTests BookOutlineRowsTests BookOutlineTravelTests
  BookOutlineViewedTests BookPanelActingTests BookPanelBrainTests BookPanelDeclarationTests BookPanelMCPMarksTests
  BookPinBoundaryTests BookPinRegistryTests BookPinStoreTests BookPlaceMemoryTests BookReadMintTests
  BookReadTitlesTests BookRedesignMountTests BookRenameRepaintTests BookSettingsSheetTests BookStateDoorsTests
  BookStructureModelTests BookTagChordTests BookTagsSwitchHostsTests BookTagsSwitchPlaceTests BookTagsSwitchTests
  BookViewDropGateTests BookViewTests BookWindowRoadTests BookcaseBoardBrainTests BookcaseCensusMenuTests
  BookcaseCensusOverlayTests BookcaseDragFaceTests BookcaseHintYieldsTests BookcaseMastheadPopoverTests
  BookcaseQuickEntryPlacementTests BookcaseRowFreezeTests BookcaseViewModelTests CalloutEmojiPickerTests
  CalloutSwatchTests CalmAsksTests ChapterDropLineTests ChromeLineLimitTests CompareLeavingSavepointTests
  ContextBarTests DataSafetySearchIndexSettingsSearchTests DataSafetySearchIndexTests DebugOracleOwnershipTests
  DebugOracleSingletonWindowTests DebugOracleTwoWindowTests DiagnosticsPaneTests DivergeDoorTests
  DocumentImportDoorTests DuplicateBookNameDoorTests FlowStoryHeightOneBrainTests FreeTypedTagTests
  GatheringRuleGateTests IndexClickCaretTests IndexLandingCaretTests IndexTierMetricsTests InlineEditorWidthReflowTests
  JournalBooksTests LandingAuthorityTests LandingFloorTests LandingSignpostTests LaneDropLineTests LaneEditFacesTests
  LaneMintFacesTests LaneMoveFacesTests LanePlusFlashTests LaneReorderTests LaneTagsSwitchTests
  LibraryControlsFlowRuleTests LibraryControlsGeometryTests LibraryControlsStableWidthsTests LibraryControlsU3cProbe
  LibraryInfiniteScrollTests LibraryListFaceRigTests LibraryListFaceTests LibraryPanelHostTests
  LibraryPreviewBrainTests LibraryReturnPlaceMountTests LibrarySortMenuTests ListLaneRowDropTests
  MCPAsksWaitCaptureTests MCPAsksWaitTests MCPPaneTabsCaptureTests MCPPaneTabsTests MCPPaneTests
  MCPShareFacesCaptureTests MCPSharedIconClickTests MCPSharedRowsTests MCPSharingFaceTests MCPShowOfferFacesTests
  MCPTrailDoorTests MCPTrailFoldTests MCPTrailHandDoorTests MCPTrailHandModelTests MCPTrailModelTests
  MembershipChoiceTests MintArrivalScrollTests ModesSherlockMeasureTests MoveToShelfGateTests
  MultiBookEditNoteRuleTests MultiBookEditNoteTriggerTests NavigatorReadRowsTests NewNoteInBookTests
  NoLiteralColourTests NoteBoxCompositionTests NoteBoxGeometryTests NoteBoxSlotTests OpenListStarredFilterTests
  OutlineCollapseFaceTests OutlineExpandPageTests OutlineLandingTeardownTests OutlineRoomTests
  OutlineWritingSurfaceTests OwnershipBadgeTests PageDomainTests PagePaginatorTests PagedAnchorReportTests
  PagedReadViewTests PaneBookBlurTests PaneFocusCatcherTests PaneHeldModeTests PaneLayoutTests
  PaneLineMetricsScopeTests PaneMountTests PaneSplitDoorTests PaneSplitModelTests PaneUnmountTests PoolTuckFaceTests
  ProseGutterTests ReadNoteLandingTests ScrubAndOutlineTests SearchBandQuoteBesideATagTests SearchChapterRowsTests
  SearchEmptyAnswerSentenceTests SettingsAccountSurfaceTests SettingsShapeTests SettingsTagsWingFollowTests
  SettingsTitleClearanceTests SharedMarkDoorTests SidebarNoteBoxDoorFacesTests SidebarNoteBoxTakesCellClickTests
  SpreadBookViewTests StatusToastCardsBandTests StatusToastEmptyBandRuleTests SyncLockedRowTests TagAndFolderTests
  TagColorDoorTests TagColorFacesTests TagMatchListOverPageTests TagPathHeadingIdentityTests TagSweepTests
  TagsRefusalWordsTests TestHostInertTests TimelineAndReadingsTests TourClosingCardTests TourEndCardAsideGateTests
  TourEndCardTests TourEngineTests TourEntryTests TourOfferCardTests TourPoolTuckTests TourScriptTests
  TourSpotlightTests TutorialBookShapeTests TutorialCurrencyTests TutorialDeletionActsTests TutorialDoorTests
  TutorialFannedMatrixTests TutorialLibraryActsTests TutorialLookingActsTests TutorialPrivacyChapterTests
  TutorialStructureActsTests TutorialTakesActsTests TutorialWherePlacesActsTests TutorialWritingActsTests
  VM62MacRefusalWordsPinTests VX1134TagNameInkTests VX1157UnusedTagLanesTests VX176LibraryTintTests
  VX349ListHeaderRestTests VX350NarrowLibraryTests VX350SearchToggleMountTests VX379PaneRowsTests
  VX384LibraryFollowsMintsTests VX385PoolQuietReceiptTests VX889GatheringMintWingTests VX895SearchFacetHeaderTests
  VX960CreateTagWingTests WingSwitcherTests
)
reg=(${reg/#/-only-testing:VariorumTests/})
# normal:  xcodebuild test-without-building -xctestrun "$X|$XO" -destination 'platform=macOS' \
#            -resultBundlePath "$W/<leg>.xcresult" "${sel[@]}" 2>&1 | tee "$W/<leg>.log"; print -r -- "xcodebuild exit: ${pipestatus[1]}"
# then:    ../../Tools/assert-tests-ran "$W/<leg>.xcresult" "$W/<leg>.log" --expect-at-least <N>
```

`pins` is the batch's eight pin suites: **48 `@Test` declarations** (`EmptyLaneDropTests` 7 · `BookOrderDialSavesTests` 10 · `BookOrderConversionTests` 13 · `BookMastheadModeRowRuleTests` 9 · `BookOrderDialNamesTests` 4 · `OutlineFirstHeadingGapTests` 1, of four cases — Terminal and Study × chapters and lanes · `SettingsAccentInkTests` 2 · `RawErrorWordsTests` 2). `dead` is VX-1269's phrase ban, run on the old tree beside the pins. `words` is the seven wording sweeps the traps list (owed: the batch changed user-facing words — "as collected" retired for "Created ↑", and "Operation failed: …" for the shared "That couldn't be done."): **37**. `reg` is every top-level suite type of the test files that read a type this batch changed (`BookView(`, `BookViewModel(`, `BookStructureModel`, `BookOutlineHeights`, `BookHeightManifest`, `BookOutlineHeightModel`, `BookOrderChoices`, `BookOrderDial`, `BookMastheadModeRow`, `BookMastheadStableWidths`, `BookListView`, `PaletteSettingsRow`, `AppSettingsView`, `TagsViewModel`, `ReadingsViewModel`, `BookOutlineGeometry`, `outlineHeightManifest`) ∪ `TutorialWalkTests.swift`'s types and `TutorialCurrencyTests` ∪ the brief's five (`MintArrivalScrollTests`, `LanePlusFlashTests`, `OutlineExpandPageTests`, `OutlineCollapseFaceTests`, `BookOutlineCostTests` — each is also a reader) ∪ `VM62MacRefusalWordsPinTests`, `NoLiteralColourTests`, `ChromeLineLimitTests` — **minus** the pins' eight types and the seven `words` (each runs in its own leg): **253 types, 1,386 `@Test` declarations** (derived mechanically over every file under `VariorumTests/` but the ignored scratchpad, extensions counted to their types; no indented `@Suite` in any file; every name a TOP-LEVEL type). Known issues: `IndexTierMetricsTests`' standing four.

**4. The legs, in order** (OLD first). No leg takes the screen's front: every one is the normal host.

| Leg | Products · selection · knobs · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **O1** — the pins and the phrase ban, RED ON OLD | `XO` · `pins` + `dead` · — · 52 | "✘ Test run with 52 tests in 9 suites failed after … with ≈ 30 issues"; `assert-tests-ran` exits 1 (RED). **Exactly these 11 tests fail:** `EmptyLaneDropTests.aLanesMenuOpensFromItsTitleLineOnly` (≈ 5 — the room's menu, the heading's own menu, the title-line count, the air's padding inside the menu, the missing `laneMenuLine`) · `EmptyLaneDropTests.theListsRoomUnderAnEmptyLaneOffersNoMenu` (1) · `BookOrderDialSavesTests.aGatheringsPickSavesAndItsOwnOrderIsTheCreatedDateOldestFirst` (≈ 6 — the list leads "As collected", the manual row in the browse menu) · `BookOrderDialSavesTests.aSavedOrderSaysSoInHerWords` (1 — "as collected.") · `BookOrderConversionTests.aSmartBooksStoredOrderIsNotCalledManual` (1 — "as collected") · `BookOrderDialNamesTests.theDialsNamesAreEveryNameItCanShow` (1 — 12 names) · `OutlineFirstHeadingGapTests.theFirstHeadingStandsAtTheTitleBlocksOwnSpacing(voice:kind:)` (2 per case, all four cases — the first heading's height is a mid-page heading's; four `VX-1273 GAP` lines reading ≈ 60 pt, the row start ≈ 32 green) · `SettingsAccentInkTests.noSettingsFaceDrawsASelectionMarkInTheSystemAccent` (1 — `PaletteSettingsRow.swift:128`) · `RawErrorWordsTests.theTagFacesSayThePlainFallback` and `.theBookFacesSayThePlainFallback` (3 each — the error's text, "Operation failed", not the fallback) · `DeadVocabularyTests.noShippedWordSpeaksTheRetiredVocabulary` (1 — `BookOrderAndConversion.swift`'s two constants). GREEN: every other test of the nine suites (`BookMastheadModeRowRuleTests` whole — its threshold check is arithmetic over the survey; `SettingsAccentInkTests.theMatcherFiresOnTheSystemAccentOnly`; `DeadVocabularyTests`' other three). **A pin GREEN here is HOLLOW: recorded, never "fixed"** | ≈ 2 |
| **F1** — the pins, GREEN ON FIXED | `X` · `pins` · — · 48 | "✔ Test run with 48 tests in 8 suites passed"; four `VX-1273 GAP` lines reading ≈ 32 pt (first row top +32, first h = the title line, mid-page h = title line + 28) — **the measured gap after, both voices** (O1's lines are the before) | ≈ 2 |
| **W** — the wording sweeps, FIXED | `X` · `words` · — · 37 | "✔ Test run with 37 tests in 7 suites passed" — "as collected" banned and gone, sentence case | ≈ 1 |
| **F2** — every suite that reads a file this batch changed, FIXED | `X` · `reg` · — · 1350 | "Test run with 1386 tests in 253 suites passed after ≈ 950 s with 4 known issues" (`IndexTierMetricsTests`' standing four); no failure; `skipped:` lines read (any env-gated capture rig among them is skipped by its own trait). **Watched in it (the first heading's air, F-1232-1's lesson):** `MintArrivalScrollTests`, `LanePlusFlashTests`, `LanePlusLandingTests`' types, `OutlineExpandPageTests`, `OutlineCollapseFaceTests`, `BookOutlineLandingTests`, `BookPageKeepHomeTests`, `OutlinePlaceKeepingTests`, `BookOutlineCostTests`, `BookHeightManifestTests`, `BookOutlineHeightsTests` — every row under the first heading now stands 28 pt higher on the page, so a fixture whose premise puts a row just past the page's foot is where a surprise would show; `BookMastheadStableWidthsTests` and the mounted mode-row suites (the gathering's face is now "Created ↑ ▾", one name fewer) | ≈ 17 |

**5. Order and length:** O1, F1, W, F2 — ≈ 22 minutes of legs, ≈ 27 with the checks. **QUIET preferred** for O1 and F1 (mounted pages read at rest, both voices) and for F2 (book suites post real pointer events); W needs none.

**6. After the window (no stage):** the throwaway worktree removed (`git worktree remove --force ~/dev/variorum-vx-1232-b5-old`; the OLD products in `DerivedData/vx1232-b5-old` KEPT for the walk's before rows); every leg's own line written into this record against its prediction.

## THE WALK CHECKLIST (for the look on the Debug app; written for a driver who has never seen this code)

**The rules are THE LOOK's** (the plan file, binding): the window's claim held under `vx-1232`; `Tools/WalkKit/README.md` read first; the grants checked (Accessibility and Screen Recording — either false ⇒ the look is HELD); zero instances by path before every launch and after every quit; the quit is the quit Apple Event to YOUR pid; `Tools/WalkKit/guard.sh --author` before every act; the app signed out, Resume Sync never pressed, no Castle or posture change; never an `mcp__variorum__*` call; every key through `Tools/WalkKit/keys.sh`; the pointer by `cliclick`; **`words-guard` before any capture that could include Settings** (row K4).

**The apps:** FIXED `App/Variorum/DerivedData/vx1232-b5/Build/Products/Debug/Variorum.app` (every row); OLD `App/Variorum/DerivedData/vx1232-b5-old/Build/Products/Debug/Variorum.app` (the `…o` rows only, one app at a time). **Captures** only under `App/Variorum/DerivedData/vx1232-b5-screens/`, each named for its row; stills by `walk-cap`. Every row in Study, then its `…t` twin in Terminal (⌘K, "Use Terminal Voice"; back with "Use Study Voice"). **Leave the voice as you found it** (the store was left in Terminal once this run).

**The dressing in the dev store** (the agents' to make, through the app's own doors; say in the report what was made): **"this week"** — the gathering with lanes by weekday (`week/<day>`); for K1 one lane must be EMPTY between two filled lanes (move its notes out with Move to Lane ▸, or add a lane for a day no note wears through its settings sheet's "+ add lane"). **"Shared name"** — a hand-ordered book whose first chapter is "walk chapter" with a note or two in it, and a second chapter after it (her scene; make it if missing: a new book, "+ new chapter" in its navigator, each chapter's "+").

| Row | Dressing / place | The gesture | What the captures must let the orchestrator read |
|---|---|---|---|
| **K1** — VX-1271, the lane's menu (page) | "this week" ▸ Outline, "collapse all"; an EMPTY lane between two filled lanes on screen | (a) right-click in the blank band directly UNDER the empty lane's heading (between it and the next heading's name); capture; Esc. (b) right-click in the blank 28-pt band ABOVE a filled lane's name (under the previous lane's last card, not on a card); capture; Esc. (c) right-click ON a lane's name line; capture; Esc | `K1a.png`, `K1b.png`: NO menu. `K1c.png`: the lane's menu — Rename Lane…, Edit Rule…, Move Up and/or Move Down, Remove Lane |
| **K1L** — VX-1271 in List | "this week" ▸ List | right-click the gap under the EMPTY lane's heading row; capture; Esc. Right-click the empty lane's heading row itself; capture; Esc | `K1L-gap.png`: no menu. `K1L-heading.png`: the lane's menu |
| **K1t** — Terminal | as K1 | K1 (a) and (c) in Terminal | the same |
| **K2** — VX-1269, a gathering's order | "this week" (any gathering whose stored order is its own) ▸ the order dial at the mode row's trailing end | capture the dial's face; click it; capture the open menu; choose "Created ↓"; capture the bottom bar's receipt within 2 s; open the dial again, choose "Created ↑"; capture the receipt | `K2-face.png`: "Created ↑ ▾" — no "as collected" anywhere. `K2-menu.png`: six rows — Entry date ↑ · Entry date ↓ · Created ↑ · Created ↓ · Last touched ↓ · Major revision ↓ — "Created ↑" ticked, no "Manual order", no "As collected". `K2-down.png`: 'Saved the order for "this week" — created ↓.'; `K2-up.png`: '… — created ↑.' |
| **K2t** — Terminal | as K2 | the face and the open menu in Terminal | `K2t-face.png`, `K2t-menu.png`: the same names in Terminal's chrome case |
| **K3** — VX-1273, the gap (book) | "Shared name" ▸ Outline, scrolled to the top | capture the page's top: the book's title, the controls row ("expand all · collapse all · tags"), "walk chapter" and its first card, and the SECOND chapter's heading further down | `K3.png`: "walk chapter" stands close under the controls row (about 32 pt from the row's foot to the chapter's name) — no tall band; the second chapter's heading keeps its air above it (the gap from the last card of walk chapter to its name unchanged) |
| **K3g** — the gap (gathering) | "this week" ▸ Outline, at the top | the same capture | `K3g.png`: the first lane's name close under the controls row; later lanes keep their air |
| **K3t / K3gt** — Terminal | as K3 / K3g | the same in Terminal | the same, Terminal's sizes |
| **K3o** — the before, OLD app | as K3 on the OLD app (Study) | the same capture | `K3o.png`: the tall band (≈ 60 pt) her words name |
| **K4** — VX-1185, the palette ring | Settings (⌘,) ▸ General ▸ the colour palette row (the swatches) — **`words-guard` first** | capture the swatch row (the chosen swatch wears a ring) | `K4.png`: the ring around the chosen swatch is the VOICE's accent (Study's accent hue), not macOS blue |
| **K4t** — Terminal | as K4, the voice in Terminal | the same | `K4t.png`: the ring in Terminal's accent (green), not blue |
| **K4o** — optional, OLD | as K4 on the OLD app | the same | `K4o.png`: the blue ring (the before) |
| **K5** — VX-1196 | — | NOT DRIVABLE: the face shows only on a store failure no door can cause; the hosted pins (`RawErrorWordsTests`) are its evidence — say so in the report | — |

**Every new user-facing string, word for word:** "Created ↑" now names a gathering's own order on the dial's face ("Created ↑ ▾"), in its menu, and in the saved-order receipt ('Saved the order for "‹name›" — created ↑.') — the dial's existing name, no new word; "That couldn't be done." (the shared plain fallback) now also on the Mac's tag and book faces where "Operation failed: ‹the error›" stood. **Retired:** "as collected", "As collected", "Operation failed: …".

## FOR THE ORCHESTRATOR

1. **VX-1272 stopped with three options and a recommendation** (its section) — no code, no pin; it goes to her with them. If she picks (a) or (b), the pin is the first heading's top before and after the first mint (`BookOutlineGeometry.anchorTops`), red on today's tree.
2. **Canon (the closeout's), SurfaceContracts "The Bookcase and books":** "Lanes in a gathering" — "the room under it … takes a drop into that empty lane and carries that lane's own menu (… P-1151-R1-1)" becomes: takes the drop and carries no menu; a lane's menu opens from its title line (the page) or its heading row (List, the navigator) (VX-1271, R-1233-12). "The book's mode row" — "a gathering reads "as collected ▾"" becomes "a gathering reads its own order by the dial's name for it, "Created ↑ ▾" (its manual is the created date, oldest first; PROVISIONAL P-1232-B5-1)" (VX-1269). "Inside a book" — the page's first heading stands at the title block's own spacing (PROVISIONAL P-1232-B5-2, VX-1273). Also `notes/copy-pass/all-user-facing-strings.md:1765` still lists "as collected".
3. **HER BUNDLE / VX-1286:** P-1232-B5-1 (the name; alternatives "Created date", "Oldest first"; the manual row gone from a gathering's menu as part of it) and P-1232-B5-2 (the amount; alternatives half the air, or the title block's foot trimmed instead); VX-1272's options.
4. **The VX-1185 pin walks every file of `Features/Settings/`** — a Settings face another effort adds with `Color.accentColor` (Wings' extracted colour popover, Settings ▸ Wings) would red it at the second merger: the rule working, said in advance. No blue ring was found in either colour-selector file on this tree.
5. **VX-1196's home** is the shared plain fallback (`OpsRefusalCopy.sentence(for:roads:)`, "That couldn't be done."), which the phone already speaks; the Mac's own `OpsRefusalCopy.message(for:)` still ends in `String(describing:)` for an unworded non-refusal error on every other Mac face — outside this ticket's two view models; a ticket if you want it closed app-wide.
6. **VX-1273's risk, said before the window:** every row under the first heading now stands 28 pt higher on the page; landing and keep-home fixtures whose premise puts a row just past the page's foot are where a red would show (F2's watched list).
7. **The phrase ban:** `DeadVocabularyTests` now bans "as collected" on code lines of the app, the shared code and the core.
