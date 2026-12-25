# VX-1361 — the ladder, round 3

**Why a third round.** The ladder had closed at two rounds. Then the run's first walk found a fault in the run's own work (on Snippets, the page's line stood after an undo), and its fix was written, built, run green and read red on old (`notes/plans/vx-1361/walk-1-snippets-line.md`). An Opus cold review is mandatory per fix, so a third round read the whole diff cold and the change since round 2.

**Reviewer:** a FRESH `opus-reviewer`, `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `VX-1361`, one environment line (the worktree, the branch, the record's and the two earlier rounds' paths, where the change since round 2 is recorded, CLAUDE.md's rule on reading the editor notes and the MCP spec in full, the machine's rules), zero framing. Spawned 2026-12-25 01:03. Tree reviewed: `413b3da61`, the code of the built `01b5c8ebc`, against `origin/main` (merge-base `6ad788f43`).

**Result: no BLOCKER, no MAJOR, 4 MINOR, 1 NIT.** A round with no new BLOCKER or MAJOR earns no further round, so **this is the ladder's FINAL round**: its fixes get the orchestrator's line-by-line check against each finding, recorded at the end of this file.

**Said plainly about this round.** The reviewer read the whole product diff, the round's test changes and `SnippetsDropTests` in full; it did not re-read the other test files line by line. It read `notes/TEXTKIT2_NOTES.md` and `notes/MCPSpec.md` in full. It ran only the four core suites that read the app's sources (11 tests, passed). Its findings 1 and 2 are traced by reading; it did not run their pins.

## THE FINDINGS, VERBATIM

(The reviewer's text as received. One change: the absolute path of the worktree is written `~/dev/variorum-vx-1361`, since this file is public.)

**Round 3: no BLOCKER, no MAJOR, 4 MINOR, 1 NIT.** The fix from walk 1 does what it says. Findings 1 and 2 are two gaps left on the same Snippets line.

**Reviewed:** worktree `~/dev/variorum-vx-1361`, tip `413b3da61`, against `origin/main` (merge-base `6ad788f43`). Its code is identical to the built `01b5c8ebc`.

**Specs:** the diff touches one file beside the editor seam (`Features/Editor/BlockDecor.swift`) and one under `Features/MCP/` (`MCPTrailSection.swift`). I read `notes/TEXTKIT2_NOTES.md` and `notes/MCPSpec.md` in full before judging either. Nothing is under `Sources/`, `Tests/`, `App/Variorum/Shared/`, sync, custody, protection or a schema.

**Limits:**
- I read the whole product diff, the round's test changes and `SnippetsDropTests` in full. I did not re-read the other test files line by line.
- I ran only the four core suites that read the app's sources: "✔ Test run with 6 tests in 2 suites passed after 14.901 seconds." and "✔ Test run with 5 tests in 2 suites passed after 1.552 seconds."
- Findings 1 and 2 are traced by reading. I did not run their pins.
- I wrote nothing in the repo, so these findings still need to go into the round's record file.

Paths are under `App/Variorum/Variorum/` unless they start with `notes/` or `App/`.

### Findings

**1. [MINOR] · `Features/Pool/SnippetsSurface.swift:522-526`, `Features/Pool/BlocksAreaView.swift:432-438` · A card's old words still come back after a drop, once the page does something silent.**
- **Mechanism:** `clear()` resets `dropSpokeLast`, and every page act calls `clear()`, including the two that say nothing when they succeed: `renameGroup` (`:377`) and the bulk `applyTag` (`:473`).
  1. Delete a snippet from its card. `PoolViewModel.receipt` becomes "Block deleted — ⌥⌘Z puts it back, then in the Trash." Only another card act clears it.
  2. Drop a file. The line says "Added to scraps.", then empties on the clock.
  3. Rename a group. `clear()` drops the flag, the page has no words of its own, and `messageLine` falls through to the delete's sentence.
- **Result:** the old sentence is back with no clock, and it is now untrue: ⌥⌘Z would take back the drop, not the delete. Leaving the page and returning does the same, because the cards' model lives as long as the window (`RootView.swift:197`) and the page's model is new.
- **Against its own words:** the flag's doc says "a card's older ones do not come back up under it", and `messageLine`'s says "unless a drop has spoken since". The two-slot fall-through is older than the run; the promise is this round's.
- **Fix:** turn the flag round. Use `cardSpokeLast`, false by default, set only by the two card-menu doors, and draw the cards' words only while it is true.
- **Pin:** extend `whatLandedPassesAsAReceiptDoes`. Once the line is empty, call `page.area.renameGroup(group, to: "loose")` and expect the line still nil. By reading, red on this tip.

**2. [MINOR] · `Features/Pool/BlocksAreaView.swift:626`, `:710-731`; `notes/plans/vx-1361/walk-1-snippets-line.md:34` · The "no group" refusal can become untrue and stay up.**
- **Mechanism:**
  1. With no group, a drop says "There is no group to add it to yet — make one first." This round makes a refusal stand until the next act.
  2. She types a snippet in the entry bar. `submit` finds no group, calls `model.createPool()` and mints the snippet.
  3. `submit` never touches the page's line, so it still says there is no group.
  4. A group arriving from another window or by sync does the same.
- **The record says otherwise:** line 34 says of a refusal that "nothing makes it untrue". That holds for "Skipped: …", not for this sentence. Batch 3's P-1361-B3-4 does say on purpose that typing a snippet leaves the line alone, but not that it can falsify this refusal.
- **Reach:** rare, since it needs a library with no snippets group. It is the same class as walk 1's finding: the page says something no longer so.
- **Canon:** `notes/SurfaceContracts.md:20` says a refusal stands "until the next act there". Typing a snippet is an act there and does not end it.
- **Fix:** take this one refusal down when a group exists (in `refreshRail`, or in the line's rule). Or have a non-blank `submit` call `area.clear()`, which changes P-1361-B3-4. Correct the record's sentence and make canon's match.
- **Pin:** `withPage(groups: [])`, drop words, then `page.cards.createPool()`. Wait for `area.pools.count == 1` and expect the line no longer says there is no group. By reading, red on this tip. If the fix goes in `submit`, the pin must drive `submit` instead.

**3. [MINOR] · `notes/plans/fixes/vx-1361-drags-and-doors.md:73`, `:220`, `:270`, `:767`; `Features/Library/OpenListDrag.swift:17-20` · The record still says only her hand can check the Open list's reorder. Walk 1 disproved that, and nothing plans to repeat the drag on the fixed app.**
- **Evidence:** row S9 (line 743) drove an Open row down one and up one, and it landed both ways. I looked at the kept still `S9-amber-past-birch-settled.png`, and the reordered list agrees.
- **Why it matters:** S9 ran on the copy built from `c73df1045`, before round 1 made those drop targets stand only while a row is in flight. The risky change is the one S9 did not cover. Line 767 names only "a file over an Open row" for walk 3.
- **Fix:**
  - Add S9 to walk 3 on `vx1361-w1f-walk-app`, with the slower drag form: down, up, and into the room under the last row. Add an AI section row if one shows.
  - Correct lines 73, 220 and 270, and the source comment "No synthetic road reaches a drop in the sidebar, on main either".
  - Her answer (her own check before a release, not gating the merge) stands. She gave it on the older premise, so tell her what the walk shows.
- **Pin:** none applies; this is walk evidence.

**4. [MINOR] · `notes/plans/fixes/vx-1361-drags-and-doors.md:210`, `:245`, `:262`, `:264`, `:266`, `:272`; `notes/plans/vx-1361/closeout-drafts/` · The closeout and its drafts were not brought level after walk 1 and its fix.**
- **Line 245:** the diff is now 36 product files (+1,310 −462) and 24 test files (+4,207 −97), not +1,256 −461 and +4,078.
- **Line 262:** says "Walked: batch 1 only" and "No batch but the first is closed". Row 187 closes batch 2, and walk 1 saw batch 3's file and Snippets rows.
- **Line 264:** omits P-1361-W1-1, stops at O-1361-13 (there are 14), and says none of her five questions is answered (the fifth is).
- **Line 266:** its canon list predates `0f2f86d24`.
- **Lines 210 and 272:** omit three tickets the record itself owes:
  - the page's other receipts standing through their own undo;
  - "Delete Scrap" and "Archive Scrap" on a card's menu;
  - the quick entry's undo possibly named "Import".
- **Drafts:**
  - Questions bundle item (g) still says the words stay "until the next act there", and P-1361-W1-1 is missing.
  - The bundle's question 5 and the VX-375 line repeat finding 3's old premise.
  - The record entry says two rounds and quotes `4eb75e436` as the final code.
- **Missing from her bundle (line 214):** a half-landed drop's "Skipped: …" now passes on the clock with the rest of the line. The fixer's record says so and gives the alternative; her entry does not.
- **Fix:** correct in place before the handoff. No pin applies.

**5. [NIT] · `Features/Pool/SnippetsSurface.swift:496-497` · One comment carries a status word and two pointers** ("PROVISIONAL P-1361-W1-1" and a `notes/` path). CLAUDE.md allows one pointer and no status words. Round 1's finding 10 was the same thing. Keep the id alone.

### Review foci

1. **Raw ids:** the only drags still carrying text are the Lenses and Compare grips (VX-1354), by the three roads the closeout names.
2. **Red on old:** clean for this round. The O1 log shows exactly the two predicted tests failing, one issue each, at `SnippetsDropTests.swift:238` and `:258`. Each is the last question, not a premise.
3. **Lights:** the round changes none, and I found no new false light. The known ones are listed in the closeout.
4. **What a drop does:** unchanged this round. The new life of the words is recorded as P-1361-W1-1.
5. **Raw errors:** nothing raw added. `message(for:)` and the phone are untouched.
6. **Editor seam:** clean. `BlockDecor.swift` adds no TextKit 1 call, forced layout or storage write.
7. **Types:** clean. `io.lduarte.variorum.note-item` matches in the token and the plist, and the round changes no type.
8. **Comments:** findings 1, 3 and 5.
9. **DEBUG-only names:** the round adds none. The Release build is still owed, as the record says.

### Clean bill

- **The undo half:** the entry's token is read on the runner in the turn that registered it, and a compound has one token. A later act's undo leaves the words up, and the drop's own undo takes them off. Both are pinned through the app's real undo door.
- **A quiet or failed undo:** a quiet one still tells listeners, and the words rightly go. A failed one tells nobody, and the clock ends them.
- **The clock:** setting or clearing the receipt cancels the clock and forgets the entry, and the cancel check and the clear run without a suspension. An older drop cannot take a newer act's words. This is by reading; no pin holds it.
- **The listener:** it is added when the page starts and removed when the page's task ends. It holds the model weakly and hears undos from any window.
- **Card acts after a drop:** both card-menu doors clear the page first, so their words show.
- **The sidebar's import:** it ignores the new field and is unchanged.
- **The mended import pins:** they compare the words and the flag, with the same expectations. The product code did not change for them.
- **Hosted claims:** all seven result files in `vx1361-w1-w` match the record: 8 green; 222 with 5 issues; then 17, 222, 702 (700 executed) and 36 green; then 17 red with 2 issues.
- **Earlier rounds' fixes:** I re-read the Open list and AI section drops, the gesture's own words, the hiding gathering and the Bookcase helper. All hold in the code.
- **Hygiene:** no home path in the added lines, and no attribution trailer in the commits.

## THE ORCHESTRATOR'S BOUNDS, GIVEN BEFORE THE TRACE (scope only)

- **1 (a card's old words come back after a drop):** in scope. It is a gap in this run's own fix and against that fix's own doc. Fix it with its pin.
- **2 (the "no group" refusal can become untrue and stay up):** in scope, by the smaller of the reviewer's two fixes: that one refusal comes down when a group exists. The other (a typed snippet clears the page's line) would change P-1361-B3-4 and is not taken. Correct the walk-1 record's sentence, and canon's only if the fix changes what it says.
- **3 (the Open list's reorder):** the implementer's part is the source comment in `Features/Library/OpenListDrag.swift` alone (it says no synthetic road reaches a drop in the sidebar; one did, on a walk): correct it in place, comment only. The record's lines and the walk are the orchestrator's (the third walk's kit already carries the Open list's reorder as its row O4, on the fixed app; "into the room under the last row" and an AI section row are added to it).
- **4 (the closeout and its drafts):** the plan file is the orchestrator's. The four drafts under `notes/plans/vx-1361/closeout-drafts/` are the implementer's to bring level with the run as it stands (three rounds; the final code; P-1361-W1-1 and item (g); her fifth question answered, in the plan's words; the Open list's reorder as walked; the three tickets more), and the copy list's line numbers for the files this run changed.
- **5 (a comment's status word and second pointer):** in scope, comment only.

## THE IMPLEMENTER'S TRACE AND ITS AGREE OR DISPUTE

### LIVE STATUS

**Not done (said first):** no hosted test has run on this build and nothing of the round is walked; every red and green below is an OFF-SCREEN reading and says so. The old state is not built. Three places outside this round's files still say, or show, what a finding named (FOR THE ORCHESTRATOR, 1 to 3).

| # | Piece | State |
|---|---|---|
| T | The trace, per finding | DONE, **by reading** (`f7bd1ce31`); finding 2's own addition read off screen since |
| P | The seam a pin needs (`cardActs`), then the pins, before the fixes | DONE (`cedae9d65`, `bdebca902`; one assertion taken out `a6f9a5166`) |
| F | The fixes (findings 1 and 2), the two comments (3, 5) | DONE (`74ff1f07a`, `1db4bad4a`; `17b7efb80`) |
| C | Canon: one sentence of `notes/SurfaceContracts.md`; the walk-1 record's sentence | DONE (`326403dd1`, `0d84201b1`) |
| R | Every other reader; the off-screen readings before and after | DONE (below) |
| B | The checks and the build into `App/Variorum/DerivedData/vx1361-b3` | **"\*\* TEST BUILD SUCCEEDED \*\*", ended 2026-12-25 01:24:38** (begun 01:23:44), from `a6f9a5166`, exit 0, no error line; log `bft-l3-fixed-2.log`. One earlier build of the same product code: 01:19:43 to 01:21:03, from `0d84201b1`, the same line. Both signatures verify |
| W | THE WINDOW PLAN | DONE (below) |
| D | The four closeout drafts; the copy list's line numbers | DONE (`ca615096b`, `f1f32e5df`; `83cb5db24`), and below |
| X | The window, red on old in place, the way back; the walk | PENDING the orchestrator |

### FINDING 1 — AGREE

**The mechanism, as the reviewer has it.** The line draws the page's words, then a card's (`BlocksAreaView.messageLine`). A card's words live in the window's one `PoolViewModel` (`RootView`), and only another card act clears them there. `dropSpokeLast` holds them down after a drop, and `clear()` lets it go; every act of the page begins with `clear()`, and two of them say nothing when they succeed: `renameGroup` and the bulk `applyTag`. So: a card's delete, a drop, the clock, a rename, and "Block deleted — ⌥⌘Z puts it back, then in the Trash." is on the line again, with no clock. It is untrue there: ⌥⌘Z takes back the drop, since neither a rename nor a tag registers an undo entry (`renameContainer`, `applyTag(_:toBlock:)`).

**Two more roads to the same words, not in the finding.** (a) Without a drop: a card's delete, then an act of the page's that speaks ("Snippet moved to ‹group›."), then a rename. The page's words go and the card's come back. Older than the run. (b) A drop refused, then a rename: the same.

**Leaving the page and returning.** `RootView` draws the page inside a `switch` over the pane's selection, so leaving takes the page and its `@State` model away and returning makes a new one; the cards' model is `RootView`'s own and stays. The new model has no words and `dropSpokeLast` is false, so the line shows the card's old words. **It does so with or without a drop**, and did before this run.

**The fix's shape: the reviewer's, the flag turned round** (`cardSpokeLast`, false in a new model, true only from a card's own door until the page's next act). The other shape weighed: `dropSpokeLast` kept, and let go by the cards' two doors only. It is as small and mends the finding's three steps, but it leaves (a) and the return, because what it names is a drop and what the line needs to know is whose act was last.

**What the turned flag changes beside the finding, said plainly:**
- A card's words now go at the page's next act even when that act is silent and no drop came between, and when she leaves the page. The page's own words ("Snippet moved to …", the bulk delete's) have always gone so. `clear()`'s own doc already says it ("The last act's words go: another act begins, here or on a card").
- `PoolViewModel` has two more ways to hold an error, neither a card's act: its own observation failing, and `createPool` failing under the entry bar. The line drew their raw text (`String(describing:)`); it no longer does. The entry bar says "No snippets group could be created." in its own place, as it did, and a store the page cannot read is said by the page's own observation, first on the line.

### FINDING 2 — AGREE, and the page's own list of groups is not enough to mend it

**The mechanism, as the reviewer has it.** With no group, `importDrop`'s door says "There is no group to add it to yet — make one first." through `area.say`; it stands in `lastError` until `clear()`. `submit` (the entry bar) makes a group and a snippet and never calls it, and neither does any road by which the page hears of a group.

**What the trace adds.** The page's list of groups (`SnippetsAreaModel.pools`) is read again only when its listing changes: `start()` observes every group's snippets, and the store's observations deliver only a value that differs from the last (`AppDatabase.observe`, `removeDuplicates`). A group made EMPTY elsewhere (another window's "new group", a sync) leaves that listing as it was, so the page's own list never hears of it. The window's other model does: `PoolViewModel.observePools`, which `RootView` runs for the window's whole life and which the drop's own door already asks (`area.activePool ?? model.activePool`). So the reviewer's pin as worded (`createPool()`, then wait for `area.pools.count == 1`) would wait for ever, on a fixed page too, and a fix in `refreshRail` alone would leave the refusal standing over a group that the next drop would use. (That the rail does not show such a group until something else changes is older than the run and not touched here: FOR THE ORCHESTRATOR, below.)

**The fix's shape:** the line's own rule. That there is no group is drawn only while there is none, by the same question the drop's door asks. One place, all three roads (a typed snippet, another window, sync), and nothing else on the line changes: no other refusal is asked anything, and `submit` stays as it is (P-1361-B3-4). **Its one edge, said:** should that new group be deleted again from another window before she does anything on the page, the sentence is on the line once more, and it is true then. Deleting it on the page is an act of the page's and clears the line.

### FINDING 3 (its one line for this session) — AGREE

`OpenListDrag.swift`'s head says "No synthetic road reaches a drop in the sidebar, on main either". Walk 1's row S9 drove an Open row down one and up one, with the slower drag form, and it landed both ways. Comment only.

### FINDING 4 — the drafts and the copy list are PART B, below; the plan file is the orchestrator's.

### FINDING 5 — AGREE

`say`'s doc carries a status word and a `notes/` path beside the id. The id stays alone.

## THE FIXES AS APPLIED

| # | The pin (`SnippetsDropTests`, 8 tests to 11) | On the code before the fix, off screen | The fix |
|---|---|---|---|
| **1** | `aCardsOlderWordsStayDown`: a card's delete is said; a drop speaks and passes on the clock; a group is renamed; the line must be empty; then another card's delete is said again | RED, 1 issue, `:286`: "after it the line says: Block deleted — ⌥⌘Z puts it back, then in the Trash." | `74ff1f07a`: `SnippetsAreaModel.cardSpokeLast` in the place of `dropSpokeLast`; `clear(onCard:)`; a card's words are drawn only while it is true |
| **1**, returning | `comingBackToThePageSaysNothing`: the line as a new page model draws it over the window's own cards | RED, 1 issue, `:304`: "back on the page the line says: Block deleted — …" | the same change; nothing more was needed |
| **2** | `thatThereIsNoGroupIsSaidOnlyWhileThereIsNone`, two cases: a typed snippet; an empty group made elsewhere. After each, another refusal is said, a snippet typed, and that refusal must stand | RED in both, 1 issue each, `:380`: "with a group there the line says: There is no group to add it to yet — make one first." | `1db4bad4a`: `BlocksAreaView.messageLine` draws that one refusal only while `groupToAddTo` answers none; the drop's own door asks the same function |
| **3**, one line | none (a comment) | | `17b7efb80`: `OpenListDrag.swift`'s head: "The drop stays on the API her hands have used (a slow driven drag lands there too)". The walk that showed it was on the app without round 1's fix; if the third walk's row says otherwise, this line is wrong again |
| **5** | none (a comment) | | `17b7efb80`: the id alone |

**How the pins act on a card.** A card's menu cannot be opened in a test, so its two rows now go through one function (`BlocksAreaView.cardActs`, `cedae9d65`, before the pins): it clears the page's words and runs the card's own act, as the two rows did, word for word. `whatLandedPassesAsAReceiptDoes` deletes its card through it too, where it called the cards' model directly: with the flag turned round, only the menu's door makes a card's words the line's.

**What does not change:** what any act does; every word; the clock and the undo of walk 1's fix; what lights; the sidebar's import; `submit`. No string, colour, alert, drag or drop spelling or DEBUG name is added.

### PROVISIONAL, hers to overrule (the orchestrator carries it to `notes/QUESTIONS.md`)

**P-1361-L3-1 — how long a card's own words stand on the Snippets page's line** ("Block deleted — ⌥⌘Z puts it back, then in the Trash.", the archive's words, a card's refusal). It is wider than the finding, and comes with the turned flag:
- **(a) BUILT:** until the page's next act, one that says nothing included (a group renamed, a tag applied in bulk), or until she leaves the page. It is the life the page's own words have had all along.
- **(b)** a drop alone takes them down, for as long as no card acts again: the finding's three steps are mended, and the words still come back over "Snippet moved to …" once that passes to a silent act, and on returning to the page.
- **(c)** as before the run: until the next card act, whatever is said over them between.
One true sentence is lost by (a): after a card's delete and then a rename, ⌥⌘Z would still put the snippet back, and the line no longer says so. The bulk bar's delete has always lost it so.

### FINDING 4, THE IMPLEMENTER'S PART — documents only

- **`closeout-drafts/appspec-record-entry.md` · `master-plan-lines.md`** (`ca615096b`): three rounds with their counts; the final code `a6f9a5166`, its four hosted lines left as named blanks beside the last run's quoted ones; walk 1, what it saw and found; the Snippets line as built; her one answer, quoted as the plan has it; the riders closed without an answer; the Open list's reorder as walk 1 drove it; the mobile check run again, still empty.
- **`closeout-drafts/questions-bundle.md`** (`f1f32e5df`): question 5 answered and its premise corrected; question 1 closed; (g) no longer says the words stay; two calls more, (h) P-1361-W1-1 with its options and the half-landed drop's "Skipped: …", (i) P-1361-L3-1. The letters after (g) move on by two, and the correction of #127 names (t) where it named (r).
- **`closeout-drafts/tickets-to-file.md`** (`f1f32e5df`): the three owed (12, 13, 14), a fourth this session met (15, FOR THE ORCHESTRATOR 2), the VX-375 line as walked, and two comments more on ticket 11. Eleven became fifteen; the plan's own line still says eleven.
- **The copy list** (`83cb5db24`): sixteen entries' line numbers, six of `BlocksAreaView.swift` and ten of `ImportModel.swift`; no word changed. The 82 entries that quote words no longer in their files are the ones round 2 counted.

## EVERY OTHER READER (the app, the phone, the whole test target, the core tests; read by type, by function, by file name and by every string a source pin asks for)

| What changed | Who reads it | Verdict |
|---|---|---|
| `dropSpokeLast` (gone), `cardSpokeLast` (new) | `messageLine` alone | the fix |
| `clear()` | the page's seven acts and `say`, none passing an argument; `cardActs`, the only one that does | right |
| `messageLine` | the page's own body; `SnippetsDropTests` | right |
| `SnippetsAreaModel`'s `receipt` and `lastError` | `SnippetsGroupDoorsTests` (four bodies, on the model); `SnippetsDropTests` | the properties and their writers did not change; read off screen, green |
| `PoolViewModel`'s `receipt` and `lastError` (not changed; what the page draws of them is) | `ScrapsPanel`, over a model of its own; `TrashSurfaceTests` and `PoolSelectionTests`, on the model with no page | unchanged |
| `importDrop` (asks `groupToAddTo`, the same two lists in the same order) | the two targets; `SidebarImportDropTests`' one body that mounts the page and counts snippets | the same answer; mounted, so F1 reads it |
| `BlocksAreaView`, `SnippetsSurface`, `OpenListDrag` read as text | `RawErrorSweepTests`, `DragPayloadTests`, `OpenListDragFaceTests` and the app-wide walks; `BlockTagSheetVoiceTests`; `VX1134TagNameInkTests` | none of what they ask for is on a changed line; the first three, the walks named in THE CHECKS and `BlockTagSheetVoiceTests` read headless, all as they ask; `VX1134TagNameInkTests` was not, and the one line it asks for stands |
| `BlocksAreaView.surfaceCapabilities` (not changed) | `CapabilityRegistryTests`, `BlockHistoryPaneTests` | unchanged |
| `SnippetsCopy` (not changed) | `TakeCardDoorTests`, `TutorialWalkTests`, `SnippetsVocabularyTests`, `SnippetsDoorsTests` | unchanged |
| `ImportModel.Outcome` (not changed) | walk 1's table | unchanged |
| The phone, `Shared/`, `Sources/`, `Tests/` | none | not met |

The one build compiled every one of them: the compiler took again `RootView`, `BlockHistoryPaneTests`, `CapabilityRegistryTests`, `SidebarImportDropTests`, `SnippetsDoorsTests`, `SnippetsRefreshTests` and `SnippetsDropTests`, with no error. **Suites in none of the legs that name one of the page's types:** `BlockHistoryPaneTests`, `TakeCardDoorTests`, `TrashSurfaceTests`, `TrashPoolHonestyTests` and the tutorial walk's; what each reads is on a line that did not change.

## THE OFF-SCREEN READINGS (print-only, no window; `probes/snippets-line-round-3-offscreen.txt`)

| What | Before the fixes (the library of `01b5c8ebc`, 01:16) | On the build from `a6f9a5166` (01:24) |
|---|---|---|
| `SnippetsDropTests`, nine of its eleven bodies | the three new pins RED three times of three, by the four issues above; the other six green | **all green ten times of ten**, 570 questions, 0 issues |
| `ImportFacesTests` whole · `RefusalFaceWordsTests` but for its two walks of another suite's table · `CRLFImportDoorTests` · `SnippetsRefreshTests.swift`'s three suites · `BlockTagSheetVoiceTests` · `SnippetOpenTargetTests` · `SnippetTagDoorTests` | 0 issues of 384 questions | 0 issues of 384 questions |
| The twenty standing source pins, over the tree with the fixes in it | | 557 questions, all as they ask |

**Not read off screen, and why:** `theTargetUnderTheDragLights` and `aSnippetsOwnDragLightsNothing`, and one question of `withNoGroupTheDropIsDarkAndSaysWhy`, read pictures of the mounted page; `SnippetsLandingTests`, `PoolDragTests`, `VX1134TagNameInkTests` and `SidebarImportDropTests` make windows or an editor. Nothing they read is on a changed line but `importDrop`'s one call. **What only the hosted leg shows:** that the mounted page's own task hears its listing, and that the real targets' drop goes the same way.

**Finding 2's own addition, watched:** with the window's list and the page's both listening, a group made empty elsewhere is heard by the window's and not by the page's; the line falls silent. That group deleted elsewhere again, the sentence is back, and is true.

## THE CHECKS

- **The left-windows scan**, its own code in a print-only program over this tree: 925 files, 346 make a window, **0 tests uncovered**, nothing unparsed. The three new tests are in the file's one suite, which carries the trait.
- **The standing source pins, headless, all as they ask** (557): `DeadVocabularyTests` (4), `StatusSeamVocabularyTests` (2), `RawErrorSweepTests` (2), `CopyRegisterPinTests`' source walk, `NoLiteralColourTests` (2), `ChromeLineLimitTests` (1), `AlertCancelSweepTests` (2), `DragPayloadTests`' three walks, `OpenListDragFaceTests`' three that read the sources.
- **The four core suites that read the app's sources**, by filter, ended 01:22:53: "✔ Test run with 6 tests in 2 suites passed after 15.794 seconds." and "✔ Test run with 5 tests in 2 suites passed after 1.673 seconds." (log `core-l3-pins.log`).
- **`Tools/comment-only`** over `17b7efb80`: YES, 2 files. **`Tools/canon-size`:** "132649  total (harness limit 150000, headroom 17351)".
- **Files:** three product files (`OpenListDrag.swift` by its comment alone), one test file, one sentence of `notes/SurfaceContracts.md`, this record, walk 1's, one probe. Nothing under `Features/MCP/`, `Features/Takes/`, `App/Variorum/Shared/` or `Sources/`; `DocumentImporter.swift` untouched.
- **Machinery.** Two builds of the app, never beside more than one other; small compiles of print-only programs at `nice -n 10`; one core run. No debugger, sampler or tracer; no stage claim; no app started; no preference file left.

## THE WINDOW PLAN (every leg `test-without-building` through `Tools/hosted-run --targeted`; normal host, no knobs)

**1. The product.** `App/Variorum/DerivedData/vx1361-b3`, built from `a6f9a5166` (2026-12-25 01:24:38); every commit after it is `notes/` only (`git diff --stat a6f9a5166 HEAD -- App Sources Tests Package.swift` prints nothing).

**2. The commands** are round 1's (`ladder-round-1.md`, THE WINDOW PLAN: `X`, `pins`, `reg`, as they stand), `snip` as `walk-1-snippets-line.md` has it, and one line for P0, from `~/dev/variorum-vx-1361/App/Variorum`:

```zsh
p0=(-only-testing:VariorumTests/SnippetsDropTests)
# ../../Tools/hosted-run --targeted --evidence DerivedData/vx1361-l3-w/<leg> --expect-at-least <N> \
#   -- xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' "${sel[@]}"
```

**How the counts moved from the last run's 17, 222, 700 and 36.** Counted from the declarations, a parameterized test once; the same count on `01b5c8ebc` gives the last run's totals exactly. **One suite has moved: `SnippetsDropTests`, 8 to 11.** It is in `pins`, not in `reg` or `snip`.
- P0: 17 to **11**. It is the suites this round changed, and that is one suite now; `ImportFacesTests` (9) did not change and runs in F1. The same two suites as last time would be 20.
- F1: 222 to **225**, by the three new tests; 35 suites as before.
- F2: **700 executing of 702**, as before. F3: **36**, as before.

**3. The legs, in this order. P0 first and alone: if it is not green, stop there.**

| Leg | Selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **P0** | `p0` · 11 | "✔ Test run with 11 tests in 1 suite passed", no issue, no restart, no warning of a missing random source | under 1 |
| **F1** | `pins` · 225 | "✔ Test run with 225 tests in 35 suites passed" | ≈ 5 |
| **F2** | `reg` · 700 | "✔ Test run with 702 tests in 115 suites passed", two of them skipped by their own knob, so 700 execute | ≈ 6 |
| **F3** | `snip` · 36 | "✔ Test run with 36 tests in 9 suites passed" | under 1 |

**4. RED ON OLD, in place (O-1361-6's road), at the orchestrator's word, after the green legs.** With everything committed, and named in the plan first. **Two** product files go back to the pins' commit `bdebca902`, uncommitted, and no test file:

```zsh
cd ~/dev/variorum-vx-1361; P=App/Variorum/Variorum/Features/Pool
for f in SnippetsSurface.swift BlocksAreaView.swift; do git show bdebca902:$P/$f > $P/$f; done
```

That content is the built state of `01b5c8ebc` but for the one function the pins call (`cedae9d65`): the two fixes go, and finding 5's comment, and nothing else. No test names a symbol the fixes added. It has not been compiled in that state. The way back: `git restore --worktree` of the two, an empty `git diff`, a clean `git status`, one more incremental build.

| Leg | Selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **O1** | `p0` · 11 | 11 tests in 1 suite. **Exactly these 3 fail, by 4 issues**; 8 pass | under 1 |

| The red | Issues | What it prints |
|---|---|---|
| `SnippetsDropTests.aCardsOlderWordsStayDown` | 1, `:286` | "after it the line says: Block deleted — ⌥⌘Z puts it back, then in the Trash." |
| `SnippetsDropTests.comingBackToThePageSaysNothing` | 1, `:304` | "back on the page the line says: Block deleted — ⌥⌘Z puts it back, then in the Trash." |
| `SnippetsDropTests.thatThereIsNoGroupIsSaidOnlyWhileThereIsNone` | 2, `:380`, one for "a typed snippet" and one for "an empty group" | "with a group there the line says: There is no group to add it to yet — make one first." |

Green on both sides, by design: the eight that stood before this round; walk 1's fix is not put back. A red that says "the card's own act is said", "the drop's words have passed", "the drop says why" or "the page hears of it" is the rig's and not red on old. Any of the three green in the leg is hollow: recorded, never "fixed".

**5. For the walk** (Snippets, beside walk 1's rows E1, E6, E9 and its row for a card's words after a drop; the seam's clock is 6 s):

| What to do | What must be seen |
|---|---|
| A snippet deleted from its card, a file dropped, 8 s, then the group renamed from its ⋯ | the delete's words, then "Added to ‹group›.", then an empty line, and still empty after the rename |
| A snippet deleted from its card, then the Library, then Snippets again | the line is empty |
| A snippet archived from its card | its words are on the line (a card's act still speaks) |

The "no group" sentence needs a library with no snippets group, so the dev store does not show it; its pin is its evidence.

## FOR THE ORCHESTRATOR (none built, none in this session's files)

1. **The same false claim stands in two more comments:** `Core/Views/SidebarLayout.swift:555` ("no synthetic road reaches a drop in the sidebar") and `VariorumTests/OpenListDragTests.swift:17` and `:45` ("No synthetic road reaches a drop in the sidebar, on main too"; "no synthetic road: her hand proves it"). A walk drove one. Comments only.
2. **The rail does not hear of an empty group made elsewhere.** A group made in another window or by a sync, with nothing in it, is not in the Snippets page's rail, nor a name changed there, until something in the listing changes or she comes back to the page: the page reads its groups again only when its snippets change. Read off screen for the group, by reading for the name. Older than the run. A ticket (Low, Bug, Confirmed, Library & sidebar).
3. **`notes/SurfaceContracts.md` says nothing of a card's own words on that line**, before this round or after it; P-1361-L3-1 is where it is written.
4. **The no-group sentence can come back**, true: a group made and deleted again elsewhere, while she does nothing on the page.

## THE ORCHESTRATOR'S LINE-BY-LINE CHECK OF THE FINAL ROUND'S FIXES (read from the diffs by the orchestrator, 2026-12-25 01:32; the hosted readings are added when the window has run)

**The hosted readings (added 2026-12-25 01:50):** on the build of `a6f9a5166`, four legs, all green, 2026-12-25 01:42:10–01:48:53: `SnippetsDropTests` alone "✔ Test run with 11 tests in 1 suite passed after 17.787 seconds."; the pins "✔ Test run with 225 tests in 35 suites passed after 144.699 seconds."; the regression list "✔ Test run with 702 tests in 115 suites passed after 208.844 seconds." (700 executed); the Snippets page's own suites "✔ Test run with 36 tests in 9 suites passed after 0.902 seconds.". The old-code leg is owed and recorded in the run's plan when it has run.

No later round reads these fixes, so each is read here against the finding it answers. Read: `git diff 01b5c8ebc HEAD` for `Features/Pool/SnippetsSurface.swift`, `Features/Pool/BlocksAreaView.swift` and `Features/Library/OpenListDrag.swift`, and the test-only commit `a6f9a5166`.

**Finding 1 (a card's older words come back after a drop) — the fix `74ff1f07a`, with `cedae9d65` before the pins.**
- *What the diff does:* the page model's flag is turned round, as the reviewer proposed. `dropSpokeLast` is gone; `cardSpokeLast` is false by default; `clear(onCard:)` sets it, true only when called with `onCard: true`; the view's `messageLine` draws a card's words only past `guard area.cardSpokeLast else { return nil }`. The two rows of a card's own menu (archive, delete) no longer call `area.clear()` and start a task themselves: both go through one new function, `cardActs`, which calls `area.clear(onCard: true)` and runs the act.
- *Does it answer the finding:* yes. After a drop's words have gone, a silent page act (a rename, a bulk tag) calls `clear()`, which leaves the flag false, so the card's older sentence is not drawn. A new page model starts with the flag false, so coming back to the page draws no older sentence either, which the finding also named.
- *What could be lost by it, checked:* nothing the page drew for an act of its own. Every page-level act that speaks (a group made, a group to the Trash, snippets moved, archived or deleted in bulk, a drop) writes the PAGE model's own receipt, which is drawn before the flag is asked. The cards' model writes its receipt in two acts only, and on this page both are reached only through `cardActs`. The same two acts are also called from the side panel beside a draft (`ScrapsPanel`); their words were drawn nowhere but on this page, as a leftover of another surface, and are now not drawn here: that is the finding's own complaint, not a loss.
- *Wider than the finding, and said:* a card's words now go at the page's next act of any kind and on leaving the page (PROVISIONAL P-1361-L3-1, in this file and in the questions bundle's draft).

**Finding 2 (the "no group" refusal can become untrue and stay up) — the fix `1db4bad4a`.**
- *What the diff does:* `messageLine` returns no line when the standing refusal is the one sentence that there is no group to add to AND a group now exists; whether one exists is asked by a new private function, `groupToAddTo`, which the drop's own door now also calls (the page's active group, else the window's). No other refusal is touched; `submit` is untouched, so P-1361-B3-4 stands.
- *Does it answer the finding:* yes, and by the same question the drop asks, so the line and the door cannot disagree. The reviewer's pin as worded would have waited for ever (the page's own list does not hear of an empty group made elsewhere); the implementer's pin asks through the window's list and has two cases.
- *An edge, noted:* the refusal is still held until the next act, so if the group is deleted again elsewhere before that, the sentence shows again. It is true then.
- *Canon:* one sentence of `notes/SurfaceContracts.md` changed in place (`326403dd1`): the page "says to make one first, until there is one". The walk-1 record's sentence that nothing makes a refusal untrue is corrected (`0d84201b1`).

**Findings 3 and 5 — `17b7efb80`, comments only.** `OpenListDrag.swift`'s head no longer says that no synthetic road reaches a drop in the sidebar; it says the drop stays on the API her hands have used and that a slow driven drag lands there too. That was seen on the app without round 1's fix; the third walk has to bear it out on the fixed app, and if it does not, this comment is the first thing corrected. `SnippetsSurface.swift`'s comment keeps the one id.

**The test-only commit `a6f9a5166`.** One expectation was taken out of `thatThereIsNoGroupIsSaidOnlyWhileThereIsNone`: what a refused drop answers to AppKit. Checked: that line was added by this round's own pin commit (`bdebca902`) and stood in no test before the round (`git show 01b5c8ebc:…SnippetsDropTests.swift` has no such line), so no older pin was loosened; the pin still asks what the finding names, the line's words with and without a group.

**The pins `bdebca902`** (`SnippetsDropTests`, 8 tests to 11): `aCardsOlderWordsStayDown`, `comingBackToThePageSaysNothing`, `thatThereIsNoGroupIsSaidOnlyWhileThereIsNone` (two cases). By the implementer's off-screen readings: red three times of three before the fixes, by four issues, each printing the stale sentence; green after, with nine of the suite's eleven bodies read ten times of ten.

**Left by the round, not built:** the same disproved "no synthetic drag" sentence stands in `Core/Views/SidebarLayout.swift` and twice in `VariorumTests/OpenListDragTests.swift`, outside the round's files (the comments ticket, with the nine files round 2 named); the Snippets page's list of groups does not show an empty group made in another window until something else changes, older than the run (a ticket).
