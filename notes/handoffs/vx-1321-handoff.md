# VX-1321 handoff — the Dec 11 sitting: wave 1's handoffs, the tag design sitting, wave 2

## Your checklist

*Current as of 2026-12-13, after the closeout's last check.*

1. **Wave 2 is running, as one wave** (your words: "one wave - yes"; "Start now, I'm away"). Started 2026-12-13 in the Pro's `variorum` tmux session, overnight:
   - **Running:** `dec11` the stage coordinator (Opus) · `vx-1186` the tag fold · `vx-1170` Takes & Compare · `vx-1086` Wings · `vx-1232` lanes and tags polish, round 2 (Fable orchestrators, Opus implementers and reviewers).
   - **Queued, started by the coordinator:** the tag-delete build (VX-1323) when the fold has merged; the harness, part three (VX-1324) after the wave's first merge. The harness run is not needed for 1.7.
2. **The tag design sitting is closed: twelve rulings**, in your words, in `notes/plans/vx-1186/design-sitting.md`. In short: deleting a tag removes the lanes and gatherings that can never match again and lists them in its confirm; a longer rule that still works is never edited and shows the deleted tag's name; a book keeps its rule and says it stopped; a re-made tag is a new tag; the phone does what the Mac does; deleting a tag is yours alone; after a fold everything that named the retired copy follows the survivor; past folds are healed once and not chased; a way back after the session comes later. 1.7 waits for the fold and for the tag-delete build.
3. **The bugs you meet in the app are in this wave:** the lane "+" flash (VX-1258, first in the polish round), the find bar's lost keyboard (VX-1293) and the Takes landing jump (VX-953, bisect first), both in Takes & Compare.
4. **Words waiting on your read** (nothing lands before it). The run that brings them to you and lands them is minted and not started: VX-1329.
   - VX-949, the restore runbook's lost-Mac advice: the draft is in `notes/plans/vx-1202-docs-and-comment-pass.md`, "VX-949 — held for her".
   - VX-1254, four places in the AI residuals note, and VX-1253's four tool descriptions: `notes/plans/vx-1202/drafts-for-her.md`.
   - Already agreed for VX-1253: the 90-day behaviour stays, and the two sentences take the draft's wording.
5. **Written or landed without your read:**
   - `notes/KnownFlakes.md`: the sentence on who adds a line to the list, and the place for a kept red log.
   - The umbrella for the harness's next run (VX-1324), minted from your agreement that the run trails the wave.
   - The fence lines between efforts in the kickoff messages below.
   - One OverallModel sentence the docs pass landed under your "Fix all three, OverallModel too": §3's structural-undo paragraph now names the three operations that rewrite takes' text. Before and after: `notes/plans/vx-1202-docs-and-comment-pass.md`, "THE FABLE 5.2 LADDER CLOSES".
6. **Minted after the closeout, at your word:** VX-1329 (the docs words' run) · VX-1330 (a Variorum wiki at stargazing.tech, with the field guide made smaller; your design sitting first) · VX-1331 (the wing-delete confirm says nothing about the wing's Trash; passed to the running Wings session at your word, which chooses the sentence provisionally — you review it before 1.7 is released, in the session that releases it) · VX-1332 (the skills take what wave 1 settled about gates; under the harness's next run).
7. **QUESTIONS #295 and #296 are answered in full.**
8. **Disk:** 128 GiB free. `vx1233-evidence` (368 MB) is still kept; say the word and it goes.

## Before 1.7 (read from the board, 2026-12-13)

- **Being built now:** the tag fold (VX-1186), Takes & Compare (VX-1170), Wings (VX-1086), lanes and tags polish (VX-1232).
- **Built next, started by the coordinator:** the tag-delete build (VX-1323), after the fold.
- **Not started, and no session owns them yet:** the docs words (VX-1329; needs your read first) and the 1.7 notes (VX-1259: one line claims a fix that was never needed, and the draft is refreshed).
- **No longer holding 1.7, at your word:** VX-687 (Write's take panel swallows ⌘K; seen once, never traced; still on your final-look list) and VX-1287 (a test that failed once in a whole run; on the flake list). Their `1.7` labels are removed.
- **Yours:** the final look on the Debug build (VX-1286, which gathers each run's look items and every PROVISIONAL sentence, with the glide speed VX-1219); the server deploy for the lanes, tag colour and fold columns; the word to release.
- **At the wave's end:** the coordinator's whole-Mac run on main with the test app in front, and its handoff.
- **The deploy and the release go together.** Once the server carries the new columns, the published 1.6 visibly refuses to sync until it is updated, on every Mac that runs it and on the phone. So the deploy, the 1.7 release and the phone's refreshed build belong in one window.
- **Not needed for 1.7:** the harness, part three (VX-1324); the wiki (VX-1330); the view of everything that references a tag (VX-1322); Put back for a deleted tag (VX-238).

## What changed on the board

- `wave 2` now labels VX-1186, VX-1170, VX-1086, VX-1232, VX-1323 and VX-1324.
- VX-953 is under Takes & Compare, retitled for what it is (a landing that fails every time alone), a confirmed bug, `1.7`.
- VX-1258 is High. VX-949 carries `1.7`.
- VX-1277, VX-1294 and VX-1295 moved from the polish round to the tag-delete umbrella (VX-1323).
- VX-1315 and VX-1316 are Todo with your calls on them; VX-1317 is Parked until the fold merges.
- Thirteen small test tickets moved under the harness's next run (VX-1324).

## Kickoff for the wave's stage coordinator (window `dec11`; Opus)

> /stage-coordinator dec11
>
> Wave 2, one wave. Four efforts start together: the tag fold (VX-1186), Takes & Compare (VX-1170), Wings (VX-1086) and the lanes and tags polish round (VX-1232). Two follow: the tag-delete build (VX-1323) and the harness, part three (VX-1324). Read `notes/handoffs/vx-1321-handoff.md` first. Each effort runs in its own window of the Pro's `variorum` tmux session, named for the effort and started with `claude --name <effort>`; the four will announce themselves to you. I am away overnight: your calls are yours, and anything that needs me is held for the morning.
>
> The `Sync/`-custody slot is the tag fold's for the whole wave; no other effort touches `Sync/`. Takes & Compare is the wave's one editor-seam effort.
>
> Two standing instructions from me, beyond the skill:
>
> 1. **When the tag fold's PR has merged and its session has closed, start the tag-delete build yourself.** Open a window (`tmux new-window -d -t variorum: -n vx-1323 -c ~/dev/variorum`), start `claude --name vx-1323 --model fable` in it, and paste the VX-1323 kickoff message from that handoff (`tmux load-buffer`, then `tmux paste-buffer -p`, then Enter).
> 2. **When the wave's first PR has merged, start the harness, part three (VX-1324) the same way**, in a window `vx-1324`, with its kickoff from the handoff. Its timing legs need a quiet machine: give them when the queue is short, never ahead of a feature effort's merge gate.
>
> Gates. My gate rule binds every gate you read, and the written list it names now exists: `notes/KnownFlakes.md`. A whole-Mac merge gate runs with the test app in front (`Tools/active-host`) while I am away from the Pro, and in the background while I am at it; when the wave's last effort has merged, one whole-Mac run on main with the test app in front. Kept evidence in the main checkout's ignored build folder: `vx1260-evidence` goes when VX-1258 and VX-1293 have closed, `vx1261-evidence` when VX-953 and VX-499 have; `vx1233-evidence` stays until I say.

## Kickoff for the tag fold (window `vx-1186`)

> /architect-phase VX-1186
>
> The tag fold: when sync merges two same-named tags, the retired copy never takes notes, rules or lanes with it. Read first: `notes/plans/vx-1186/design-sitting.md`, whole (my rulings; nothing in it is asked again); `notes/plans/vx-1151/memo-tag-fold.md`; in `notes/plans/vx-1151-execution-plan.md`, batch 1 and "THE DESIGN AS SETTLED" (the three earlier attempts and why each stopped), with the two saved sketches under `notes/plans/vx-1151/`; SyncSpec in full; `notes/plans/vx-1278/memo-tag-delete.md`, sections 3, 4 and 7 (everything that can name a tag). The members are VX-1186's sub-issues.
>
> What is ruled: a fold pointer on the retired tag, one new column on `tag`; the earlier-created tag keeps and the colour is carried; after a fold nothing that named the retired copy changes what it shows or does, built by reading a retired tag as its survivor everywhere (R-1186-2); the sample books' tags are stamped at install time (R-1186-10); past folds are healed once, the plain case only — what turns complex becomes a residual ticket and never holds this run (R-1186-9, VX-1325). The bar is the randomized test `TagPathFoldSoakTests` with no known issue left in it, and the convergence pins beside it.
>
> Order. Write the design first, as a file in `notes/plans/vx-1186/`, and have one Opus cold reader check it against SyncSpec and the randomized test before any `Sync/` line is written: every earlier attempt was stopped by a check, and a design read is the cheapest one. The schema change is its own commit, before the code that uses it. The column rides the undeployed marker-16 event: amend `Server/supabase/19_vx1085_lanes.sql` and its deploy checklist in place, and SyncSpec §12's held entry. **Never run a deploy: the server is mine alone.** The design must say how a retired tag's row is kept from the purge while anything still names it (SyncSpec §9). You hold the wave's `Sync/`-custody slot; every reviewer reads SyncSpec in full first. No side-by-side Fable review.
>
> The fence. You own `Sources/VariorumCore/Sync/`, the tag schema and its migration, `Domain/RuleGrammar` and the queries that read a rule's or a lane's tags. The polish round (VX-1232) owns the lanes' and gatherings' faces; Wings (VX-1086) owns the Library, the sidebar and Settings ▸ Wings; Takes & Compare (VX-1170) owns the Takes and Compare boards and the editor seam. What a deliberate delete does is not yours: it is the tag-delete build (VX-1323), which starts when you have merged, so leave `deleteTag`, the unused sweep and their words as they are, and write down for it, in your record's FOR A LATER READER, how to tell a tag that sync retired from one I deleted.
>
> This is an overnight run and I am away: do not wait for me. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. The stage coordinator is dec11, a session on this Mac: announce yourself to it and take every stage act and your merge through it. What needs me is held and bundled for the morning while the rest continues; anything I should try with my own hands goes onto VX-1286.

## Kickoff for Takes & Compare (window `vx-1170`)

> /architect-phase VX-1170
>
> Takes & Compare follow-ups. The members are VX-1170's sub-issues; skip the Done and Canceled ones. Read first: `notes/TEXTKIT2_NOTES.md` in full (VX-788 sits on the editor seam, and every reviewer of this run reads it in full too); `notes/plans/vx-1260-what-the-gate-sees.md`, its FOR A LATER READER and the find-bar race's trace; `notes/plans/vx-1261-faster-test-runs.md`, its FOR A LATER READER and the bisect brief for VX-953; SurfaceContracts' sections for Takes and Compare.
>
> First, the two bugs I meet in the app. **VX-953:** the margin-grid landing test fails every time it runs alone and passed on 2026-11-04. Bisect it first (eleven candidate commits), fix what the bisect finds, then look in the Debug app and say whether the quarter-second jump shows. **VX-1293:** the find bar can open with the keyboard in a read-only paragraph. Its tests are in place and marked as known issues against it; the fix removes those marks, and a gate line says so. Then the rest of the members, the flicker's root (VX-788) with its own design note before code.
>
> The fence. You own the Takes and Compare boards and the editor seam (`PaneSurface`, `EditorTextView`, `BlockRangeIndex`); you are the wave's only editor-seam effort. The tag fold (VX-1186) owns `Sync/`, `Domain/RuleGrammar` and the tag queries; the polish round (VX-1232) owns lanes, gatherings and book pages, and sweeps the app's drags — a bad drag it finds on your boards comes to you as a note, not as its edit; Wings (VX-1086) owns the Library, the sidebar and Settings ▸ Wings. The night's test logs for both bugs are kept in the main checkout's ignored `App/Variorum/DerivedData/vx1260-evidence/` and `vx1261-evidence/`: read them there, never move them.
>
> This is an overnight run and I am away: do not wait for me. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. The stage coordinator is dec11, a session on this Mac: announce yourself to it and take every stage act and your merge through it. What needs me is held and bundled for the morning while the rest continues; anything I should try with my own hands goes onto VX-1286.

## Kickoff for Wings (window `vx-1086`)

> /architect-phase VX-1086
>
> Wings: the All Wings Library, Starred by wing colour, and a Wings pane in Settings. The design is closed and the members are VX-1086's sub-issues. Read first: the ticket VX-1086 (my rulings, the colour ruling of 2026-12-03 included); `notes/plans/vx-1036-orchestrator-handoff.md`; the design record `notes/plans/vx-1036-organizing-inside-a-book.md`, §4f first, then §4d's wings; the mockups it names; SurfaceContracts' sections for the Library, the sidebar, search and Settings. The choices are synced settings: no schema change, and nothing under `Sync/`.
>
> VX-1021 and VX-1133 (a book whose wing was deleted) are ruled on their tickets; VX-1188 and VX-1222 are small fixes that ride. Every drag this run builds shows a line where the drop will land (my rule of 2026-12-05); the Wings pane's reorder is one.
>
> The fence. You own the Library, the sidebar, the toolbar's wing label, search across wings, ⌘K's row and Settings ▸ Wings. The tag fold (VX-1186) owns `Sync/`, `Domain/RuleGrammar` and the tag queries; the polish round (VX-1232) owns lanes, gatherings and book pages, and reuses the tag colour selector you also reuse — if either of you must change the selector itself, say so to dec11 first; Takes & Compare (VX-1170) owns the Takes and Compare boards and the editor seam.
>
> This is an overnight run and I am away: do not wait for me. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. No kickoff sitting is needed: the design is closed; where it is silent, build the most defensible reading, mark it PROVISIONAL and list it for me. The stage coordinator is dec11, a session on this Mac: announce yourself to it and take every stage act and your merge through it. What needs me is held and bundled for the morning while the rest continues; the features I should try with my own hands go onto VX-1286.

## Kickoff for the lanes and tags polish round (window `vx-1232`)

> /architect-phase VX-1232
>
> Lanes and tags polish, round 2: what my look found. The members are VX-1232's sub-issues; skip the Done and Canceled ones. Read first: `notes/plans/vx-1233-dec-5-sitting.md`, its FOR A LATER READER and THE LOOK (my words on each item); `notes/plans/vx-1260-what-the-gate-sees.md`, the lane "+" flash's trace; `notes/plans/vx-1151-execution-plan.md`, its FOR A LATER READER and "H-3 — the flash, re-traced"; SurfaceContracts' sections for the Bookcase and books.
>
> First, the bug I meet about two presses in five. **VX-1258:** a lane's "+" flashes the notes below the new note. It is traced: the insert rebuilds the rows under the new note and they draw blank for 50 to 110 ms. Its test fails reliably when pressed repeatedly and is marked as a known issue against it; the fix removes that mark, and a gate line says so. Then the rest, the Mediums before the Lows. VX-1276 is a sweep of every drag in the app: on another effort's surface (the Takes and Compare boards, the Library, the sidebar, Settings ▸ Wings) a bad drag is written down for that effort, not edited here.
>
> Not yours: VX-1277, VX-1294 and VX-1295 moved to the tag-delete build (VX-1323). Leave tag deletion, Delete Unused Tags and their words as they are.
>
> The fence. You own the lanes' and gatherings' faces, book pages, Gathering Settings, New Gathering and the inline tag field. The tag fold (VX-1186) owns `Sync/`, `Domain/RuleGrammar` and the queries that read a rule's or a lane's tags: where a fix of yours needs a change there, bring it to dec11 before touching it. Wings (VX-1086) owns the Library, the sidebar and Settings ▸ Wings; Takes & Compare (VX-1170) owns its boards and the editor seam.
>
> This is an overnight run and I am away: do not wait for me. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. No kickoff sitting is needed: each item carries my words. The stage coordinator is dec11, a session on this Mac: announce yourself to it and take every stage act and your merge through it. What needs me is held and bundled for the morning while the rest continues; what I should try with my own hands goes onto VX-1286.

## Kickoff for the tag-delete build (the coordinator pastes this when the tag fold has merged; window `vx-1323`)

> /architect-phase VX-1323
>
> The tag-delete build: a deleted tag takes what can never match again with it, and what is left says so. Read first: `notes/plans/vx-1186/design-sitting.md`, whole (my rulings; nothing in it is asked again); the tag fold's record, its FOR A LATER READER (how to tell a tag that sync retired from one I deleted); `notes/plans/vx-1278/memo-tag-delete.md`, whole, with the trace table in `notes/plans/vx-1278/record.md`; `notes/OperationContracts.md` in full; SurfaceContracts' sections for tags, lanes, gatherings and books; MCPSpec in full before any line about what an AI client is told. The members are VX-1323's sub-issues.
>
> What is ruled: R-1186-1, -4, -5, -6, -7 and -8, and my two confirmations after round 2. The rule under all of it: the app never edits the inside of a rule and never widens one; my own delete removes a whole lane or gathering whose rule can never match again, and only on the device that deletes. A leftover can still arrive by sync or from an older build, and it must read honestly. The exact sentences of the confirm and of each leftover are PROVISIONAL: build them plainly, and list every one for me with its place.
>
> Later, and not this run's: Put back after the session (VX-238) and the view of everything that references a tag (VX-1322). Build nothing that makes either impossible.
>
> This touches no `Sync/` line. The phone's delete changes through the shared code: say what the phone owes in the MOBILE PARITY line. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. The stage coordinator is dec11, a session on this Mac: announce yourself to it and take every stage act and your merge through it. If I am away, do not wait for me: what needs me is held and bundled while the rest continues; what I should try with my own hands goes onto VX-1286.

## Kickoff for the harness, part three (the coordinator pastes this when the wave's first PR has merged; window `vx-1324`)

> /architect-phase VX-1324
>
> The test harness, part three. The members are VX-1324's sub-issues. Read first: `notes/plans/vx-1261-faster-test-runs.md`, its FOR A LATER READER; `notes/plans/vx-1261/unit-4-phone.md`; `notes/plans/vx-1260-what-the-gate-sees.md`, its FOR A LATER READER; `notes/KnownFlakes.md`.
>
> Order: the phone's fixed waits first (VX-1266's phone part, with VX-1297, VX-1298 and VX-1313), since the phone's tests are no one else's this wave; then the seeded-store template; then the Mac's other fixed waits and the small debts. My calls: `-collect-test-diagnostics never` goes on targeted runs and never on a merge gate (VX-1315); the editor's settle signal (VX-1316) waits until Takes & Compare has merged; the Mac run is not split into two processes. Measure before and after with one whole run of each target you shorten, and put both result lines in the handoff.
>
> The fence. Feature efforts are open beside you and own their own tests: before you edit a test file, check it against every open wave branch (`git diff --name-only origin/main...origin/<branch>`), and where one has changed the file, yours yields — drop the edit and list it. You own the test helpers, the scripts in `Tools/` and the schemes. No app code, except what VX-1316 needs once it is unblocked.
>
> The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. The stage coordinator is dec11, a session on this Mac: announce yourself to it and take every stage act through it; your timing legs wait for a short queue. If I am away, do not wait for me: what needs me is held and bundled while the rest continues.

## Where it lives

The sitting's record: `notes/plans/vx-1321-dec-11-sitting.md`. The design sitting's record: `notes/plans/vx-1186/design-sitting.md`. `Tools/canon-size`: 129,366 / 150,000 (no canon line changed; the three skills gained one pointer line each). MOBILE PARITY: nothing mobile-visible from this sitting; the tag-delete build owes the phone a line when it builds (R-1186-7).

## Tickets filed

Tickets filed:
- [ ] VX-1323 (High, Umbrella, Todo, 1.7): tag delete — a deleted tag takes what can never match again with it, and what is left says so.
- [ ] VX-1326 (Medium, Improvement, Todo, 1.7): deleting a tag removes the lanes and gatherings that can never match again, on the Mac and the phone.
- [ ] VX-1327 (Medium, Improvement, Todo, 1.7): what a deleted tag leaves says so.
- [ ] VX-1325 (Medium, Improvement, Todo, 1.7): the fold heals past folds once.
- [ ] VX-1324 (Medium, Umbrella, Todo): the test harness, part three.
- [ ] VX-1322 (Low, Improvement, Todo): click one tag and see everything that references it, with an easy way to remove it from all of them.
- [ ] VX-1328 (Low, Improvement, Todo, 1.7, Docs): MCPSpec — no AI road deletes a tag.
- [ ] VX-1329 (Medium, Umbrella, Todo, 1.7, Docs): Run — the docs pass's held words.
- [ ] VX-1330 (Medium, Feature, Todo, Docs): a Variorum wiki at stargazing.tech, with the field guide made smaller.
- [ ] VX-1331 (Low, Improvement, Todo, Wording): Delete Wing's confirm says nothing about the wing's Trash.
- [ ] VX-1332 (Low, Improvement, Todo, Docs): the skills take what wave 1 settled about gates.
- [x] VX-1321 (High, Task): this sitting.
