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

(Written by the round's implementer, per finding, before any fix.)

## THE FIXES AS APPLIED

(Per finding: the pin, its red on the old code, the fix, the commits.)

## THE ORCHESTRATOR'S LINE-BY-LINE CHECK OF THE FINAL ROUND'S FIXES

(Written after the fixes are built and run: each finding against the diff that answers it.)
