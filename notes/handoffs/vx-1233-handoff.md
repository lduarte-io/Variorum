# VX-1233 handoff — the Dec 5 sitting: your handoffs, the test investigation, what comes next

## Your checklist

1. **Answered (2026-12-06, just after midnight):** the waves stand with one change — both harness umbrellas are wave 1, and the wave's coordinator starts the second when the first has merged; the `wave 1` · `wave 2` · `wave 3` labels are on the umbrellas; VX-1151's and VX-1168's remaining provisional calls stand.
   - **Wave 1:** the harness, part one (VX-1260) → part two, faster test runs (VX-1261) · beside them the docs and comment pass (VX-1202) and the tag-delete memo (VX-1278).
   - **Wave 2:** the tag fold (VX-1186), after its design sitting · Takes & Compare (VX-1170).
   - **Wave 3:** Wings (VX-1086) · lanes & tags polish, round 2 (VX-1232).
   - **Then:** your final look (VX-1286), the server deploy, the notes (VX-1259), 1.7.
   - **The harness runs' kickoff defaults below:** you said yes ("yes that's fine"), so both can run overnight.
2. **Wave 1 was started for you on 2026-12-06** (your word: "I want all three efforts to run overnight"), each in its own window of the Pro's `variorum` tmux session — `dec5`, `vx-1260`, `vx-1202`, and then `vx-1278` for the tag-delete memo. The messages pasted:
   - The wave's stage coordinator — the message is below; it starts harness part two itself when part one has merged.
   - The harness, part one — the kickoff message is at the top of `notes/plans/vx-1260-what-the-gate-sees.md`.
   - The docs and comment pass — the message is below. Start it after PR #62 is merged: it applies your rulings, it does not ask again.
3. **Done: PR #62 merged at your word** (`94bb68d66`; the other session's intake of the course's findings). The docs pass reads its record from main. It merges clean (one new file; branch tip `77f5abfd4`), and its title names only its own ticket.
4. **Yours, later:** the design sitting for the tag fold and the tag-delete memo together; your final look before 1.7 (VX-1286 — VX-687 and the glide are its first items); the Ambient sitting (VX-1213); the roadmap session, where VX-1289 (the unbuilt September memo for Lenses and Compare) and VX-1290 (word marks in Compare) wait for a seat.

### The harness runs overnight: the kickoff defaults you approved

1. **The test app's shape:** aim for the whole-Mac gate running with the test app brought forward from outside, so every test runs where the real app runs. The run first measures one whole activated run and reports what breaks; it adopts that shape only if the breakage is a small named set it can fix (tonight: two tests of one suite among the ten most at risk). Otherwise it stops at a helper for the focus-dependent tests and brings you the list.
2. **The Esc race's app-side fix:** not in the harness run. It goes to Takes & Compare (VX-1170, wave 2), which shares the machinery. The harness run does the test side and adds a test that deliberately hits the race, marked as a known issue against the fix's ticket, VX-1293 (seated under VX-1170).
3. **The gate's shape** follows from 1; nothing else about gates changes in this run.
4. **Faster test runs (VX-1261):** it may change tests and test helpers freely; any change to how the test targets are split or run in parallel comes back to you as a report first.

### Kickoff for the wave's stage coordinator (pasted 2026-12-06 into the `dec5` window; Opus 5.5 at your word)

> /stage-coordinator dec5
>
> Wave 1, an overnight window: the harness part one (VX-1260), then part two (VX-1261), beside the docs and comment pass (VX-1202). Read `notes/handoffs/vx-1233-handoff.md` first. Each effort runs in its own window of the Pro's `variorum` tmux session, named for the effort and started with `claude --name <effort>`: `vx-1260` and `vx-1202` start tonight and will announce themselves to you. I am away overnight: your calls are yours, and anything that needs me is held for the morning.
>
> One standing instruction from me, beyond the skill: **when VX-1260's PR has merged and its session has closed, start VX-1261 yourself — do not wait for me.** Open a window for it (`tmux new-window -d -t variorum: -n vx-1261 -c ~/dev/variorum`), start `claude --name vx-1261 --model fable` in it, and paste the VX-1261 kickoff message from that handoff (`tmux load-buffer`, then `tmux paste-buffer -p`, then Enter). It runs overnight too.
>
> The gate rule I ruled on 2026-12-05 binds every gate you read (VX-1235): a failure is a known flake only if it is on the written list with an open ticket and passes alone; never call such a gate green — quote the run's own result line; no pass when the run's own changes touch the code that test covers; twice in a row and the next merge waits.

### Kickoff for faster test runs (the coordinator pastes this when VX-1260 has merged)

> /architect-phase VX-1261
>
> The test harness, part two: faster test runs. Read first: `notes/plans/vx-1233-dec-5-sitting.md` — THE TEST HARNESS and THE WINDOW's readings (where the hosted hour goes; the 1,150 unreleased windows) — and VX-1260's record, which changed how the slow tests wait. The members are VX-1261's sub-issues. An overnight run under my defaults in `notes/handoffs/vx-1233-handoff.md`: tests and test helpers may change freely; a change to how the test targets are split or run in parallel comes back to me as a report first. Measure before and after with one whole-Mac run each and put both result lines in the handoff. The fence with the docs and comment pass (VX-1202), if it is still open: you own the hosted test targets' code, the scripts in `Tools/` and the schemes; it makes comment-only edits in test files, edits the Castle lifecycle fixture, and in `Tools/` touches only `WalkKit/README.md`. Where the two meet in one file, its edit yields.
>
> This is an overnight run and I am away: do not wait for me. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. The stage coordinator is dec5, a session on this Mac: announce yourself to it and take every stage act through it. What needs me is held and bundled for the morning while the rest continues.

### Kickoff for the docs and comment pass (pasted 2026-12-06 into the `vx-1202` window, after PR #62 merged)

> /architect-phase VX-1202
>
> The docs and comment pass. Read first: `notes/plans/vx-1236-course-findings-intake.md` — its FOR A LATER READER, then the SITTING RECORD (my rulings R-1236-1 to R-1236-33); then in `notes/plans/vx-1233-dec-5-sitting.md` the FOR A LATER READER and R-1233-33, R-1233-40 and R-1233-42 (its "THE DOCS RECONCILIATION ROUND" is a draft from before my rulings: background only); then CLAUDE.md's canon-hygiene and comment rules. The members are VX-1202's sub-issues: list them, and skip the Done and Canceled ones and VX-1236 itself.
>
> **Everything is ruled. Apply; never re-decide.** My rulings are on each ticket and in the VX-1236 sitting record. Where I worded a sentence, land it exactly as quoted: VX-1237 (five sentences, plus OverallModel §7's last sentence, which follows I4) and VX-1251 (four Castle sentences). VX-1241 to VX-1248: the build stands and the document changes (VX-1242 by S4-27e; its stale sentence stands twice in OperationContracts). VX-1256: a one-line dated correction in the three lanes-run records that say "round 5 clean"; the other ten records stay as they are. QUESTIONS #289 and #290 were ruled on 2026-12-03, as built: nothing lands for them. An item the record marks "as reported" is traced in the code before its line lands; if the trace disagrees, leave the line and list it for me.
>
> **What comes to me before it lands:** VX-1253 and VX-1254, as drafts in plain words. For VX-1253, offer me the places where the 90-day rule could be taught and do not assume one: I did not say the AI door's instructions should change.
>
> **Two PRs.** First: canon, specs, runbooks and skills. Second: code comments, the MCP comment pass VX-1184 included, with a build and the MCP tests. VX-1251 and VX-485 ride the second whole — the two rule lines, the fixture and the regenerated page together, CastleRules read in full first. Rule 8's old words stand in three more places that follow in the same change (the walk's roads table in `LifecycleProse.swift`, a comment in `LifecycleFixture.swift`, a comment in `Assess.swift`), and the Protection suite under `Tests/VariorumCoreTests` runs with it. Any of VX-1253's strings I approve ride the second PR too, with the tests that pin them. A hosted test run needs the stage: ask the wave's coordinator. When the first PR merges, Linear will mark VX-1202 Done: move it back. A PR's title names no member.
>
> **One sentence is edited once,** in one commit naming both tickets: VX-1192 with VX-1241 (the ⌥⌘Z lines); VX-1245 with VX-1238's A-10 and VX-1244's SurfaceContracts clause (the "every AI write" sentence); VX-1247 with VX-1239's A-19 (one SyncSpec §7 paragraph); VX-1184 takes the twin of VX-1240's A-22 in `MCPSession.swift`.
>
> **Out of this run:** the site's and the launch notes' copy (VX-1288); my letter stays as written. The site sentences that VX-1244, VX-1253 and VX-1254 settle are on VX-1201, so the site's page is edited once, later; nothing in the site's repo is touched here. A field-guide sentence about the 90 days goes onto VX-1284.
>
> **The fence with the harness run (VX-1260, then VX-1261), which runs beside you.** It owns the hosted test targets' code, the scripts in `Tools/` and the schemes. You own canon, specs, runbooks, the skills, CLAUDE.md and comments in non-test code. In test files you make comment-only edits (VX-1184's MCP suites, VX-1240's A-24) and you edit the Castle lifecycle fixture (VX-1251, VX-485). In `Tools/` you touch only `WalkKit/README.md` (VX-1193). Where one of your edits meets a file the harness run has changed, yours yields: drop it and list it. VX-1235 and VX-1268 are rules I have already worded: land them as written.
>
> This is an overnight run and I am away: do not wait for me. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. No kickoff sitting is needed: the shape is settled above. What needs me (the two drafts, anything you list) is held and bundled for the morning while the rest continues. The stage coordinator is dec5, a session on this Mac: announce yourself to it, and ask it before any hosted test run and before each merge.

### Kickoff for the tag-delete memo (pasted 2026-12-06 into the `vx-1278` window, at your word)

> /architect-phase VX-1278
>
> The tag-delete design memo: when a tag goes away, what happens to every lane, rule, gathering, book and note that names it. Read first: the ticket VX-1278 (my words, what is traced so far, and what is still to trace); `notes/plans/vx-1233-dec-5-sitting.md` — its FOR A LATER READER, and in THE LOOK step 10 with R-1233-17 and R-1233-39; the tag fold's memo `notes/plans/vx-1151/memo-tag-fold.md`, because the fold is the same question arriving by sync and I will rule on both at one sitting; `notes/OperationContracts.md` in full and SurfaceContracts' sections for tags, lanes, gatherings and books; SyncSpec in full before the memo says anything about two devices.
>
> This is writing only. Nothing in the app, the tests or canon changes, no stage is needed, and nothing is decided here: the memo is for my understanding first. Trace every case in the code before you state it (what happens today, and the file that does it); mark anything you could not trace as a reading. Then lay it out in plain words: each thing that can name a tag; what happens to it today under each of the three ways a tag goes away (I delete it, the unused sweep takes it, sync folds two same-named tags); and for each, the options, with what each would do to the phone, to sync, to undo and to an AI client. End with the questions I must answer, the most important first, each one answerable by itself. No build plan and no review ladder: those come after I have ruled.
>
> The memo is `notes/plans/vx-1278/memo-tag-delete.md`, on its own branch, in a PR that holds only the memo and its record. You write it yourself; an Opus reader may help with inventory only. This is an overnight run and I am away: do not wait for me. When the memo is written, write the handoff with the memo's path at its top and stop: the design sitting is mine to start. The stage coordinator is dec5, a session on this Mac: you need no stage, so announce yourself, and ask it before your merge.

## What the investigation found (your worry: "982 merged when it shouldn't have")

- **VX-982 did not cause either failure.** The find board's Esc test fails by a race that is in the tree from before VX-982 (forced there 5 times of 6; 6 of 6 on each later tree). The soak never presses the doors VX-982 changed, and its race runs the same before and with it.
- **The Esc failure's cause is named.** When ⌘F lands just after the Takes page's second scroll correction, SwiftUI hands the keyboard to a read-only paragraph instead of the find field. The test passes alone because its ⌘F comes first; a whole run slows its turns and it comes after. It may be reachable in the real app (⌘F the instant Takes opens); not yet shown in an active app.
- **The weak point was the gate reading:** three whole-Mac gates in a row were passed with that test failing, PR #60's among them. You gave the rule that ends that (VX-1235).
- **The test app can be brought to the front** — from outside, as you asked, and two other ways. An active test app broke two tests of one suite among the ten most at risk.
- **Tonight's whole-Mac run on main:** the Esc test passed; one other focus test failed once (VX-1287). The test process had piled up 1,150 unreleased windows by the Esc test — a lead for the faster-runs umbrella.
- **The tag field's match list (VX-1225) is not a regression — I was wrong about that.** It draws under the page only in Debug builds: a debug-only line in the note's header drops the header's place above the page. Your released 1.6 is fine, and 1.7 would have been too. It still hides tag suggestions in every Debug look of yours, so it stays in the polish round, back at Medium. Findings: `notes/plans/vx-1233/inv-vx-1225.md`.

## The double check against your Air session (2026-12-06)

You asked for it before launching the wave: "I want you to standby to make sure everything is correct once my other session and I are done handling things". The Air session saw every finding before anything changed, and agreed all of it.

- **The two sittings agree.** No ruling in R-1236-1 … R-1236-33 contradicts one in R-1233-1 … R-1233-42. PR #62 merges clean.
- **Your two answers:** VX-1289 and VX-1290 are out of Takes & Compare, Standalone, for your roadmap session (R-1233-41). VX-1256: one record corrected, ten left (R-1233-42).
- **Corrected on my side:** the docs kickoff above; the fence between the docs pass and the harness runs, now stated to both; the harness plan now says its three kickoff decisions are answered by your defaults; Takes & Compare's ticket no longer asks for a Fable review; the Esc race's app-side fix has its ticket under Takes & Compare (VX-1293).
- **Corrected by the Air session:** the docs umbrella's title and the pairing lines on its tickets; its record says the site is out of this pass.

The account: `notes/plans/vx-1233/standby-double-check.md`, RESULT.

## What changed on main tonight

- **PR #60 merged** (`5570e4c0e`) at your word, with its ledgers and QUESTIONS #294; your rulings from the look are #294's addendum.
- **The cast rule** (PRs #63, #64): Opus implements and cold-reviews every diff; Fable orchestrates; a Fable review at your word; every reviewer reads the area's spec in full. The phone editor keeps Fable; the tag fold lost its side-by-side round.
- **A `1.7` label** on everything that must be done before 1.7 goes out.

## Your rulings, against what was done

Each is in the record's SITTING RECORD in your words (R-1233-1 … R-1233-42). Nothing was built from them except the two things you asked for by name: the skills' cast rule and the board's organization. Every other ruling is a ticket.

`Tools/canon-size`: 126,529 / 150,000 after the cast-rule lines. MOBILE PARITY: nothing mobile-visible (the cast rule and the board; VX-1277 and the tag memo will owe the phone a line when they build).

The record (FOR A LATER READER at its top): `notes/plans/vx-1233-dec-5-sitting.md`.

## Where I got things wrong

- I repeated "two of three gates" and "PR #60's gate is green" from the handoffs before reading the gate's own log. It was three of three, and that gate had failed.
- I asked you to confirm VX-1151's targeted re-run before I knew the Esc test had failed in the same run.
- My brief told an investigator the soak presses the doors VX-982 changed. It does not; the investigator caught it.
- I relayed "no code inside the app can bring it to the front". A policy flip from inside does.
- I told you the tag field's match list was a regression since 1.6 that would have shipped in 1.7. It is a Debug-only bug; I inferred it from your Air's Release build against a Debug build.
- I offered you option (c) on unused tags "with today's warning"; the one-tag delete has no such warning today.
- Found by the double check: my docs kickoff still named VX-1249, #289 and #290 as waiting on you, from a stale memory line; #289 and #290 were ruled on 2026-12-03.
- Found by the double check: my fence gave the harness run every test file and all of `Tools/`, though four docs tickets edit test-side files, and the harness plan never stated the fence at all.
- Found by the double check: your default sent the Esc race's app-side fix to Takes & Compare, and I filed no ticket there to carry it. A run takes its members from the sub-issue list, so wave 2 would have missed it. It is VX-1293 now.

## Tickets filed

Tickets filed:
- [ ] VX-1216 (High, Umbrella, Todo): the test harness — promoted from the test-hygiene leftovers umbrella; holds VX-1260 and VX-1261.
- [ ] VX-1260 (High, Umbrella, Todo, 1.7): what the gate sees.
- [ ] VX-1261 (High, Umbrella, Todo): faster test runs.
- [ ] VX-1263 (High, Improvement, Todo, 1.7): the test app is never active; bring it forward.
- [ ] VX-1266 (High, Improvement, Todo): the slow tenth of the Mac tests.
- [ ] VX-1278 (High, Exploration, Todo, 1.7): the design memo — when a tag goes away.
- [x] VX-1283 (High, Improvement, Done): the cast rule relaxed.
- [ ] VX-1234 (Medium, Improvement, Todo): a handoff-handling skill.
- [ ] VX-1235 (Medium, Improvement, Todo, Docs): the coordinator skill's missing lessons and the gate rule.
- [ ] VX-1268 (Medium, Improvement, Todo, Docs): three run rules — keep a failing run's log, keep a recurring failure's ticket open, quote the run's own result line.
- [ ] VX-1258 (Medium, Bug, Todo, 1.7): a lane's "+" still flashes the notes below.
- [ ] VX-1259 (Medium, Improvement, Todo, 1.7): the 1.7 notes' inaccurate line, and the refreshed draft.
- [ ] VX-1262 (Medium, Bug, Todo, 1.7): the soak's seed 21.
- [ ] VX-1264 (Medium, Debt, Todo, 1.7): sweep the test waits that count turns.
- [ ] VX-1267 (Medium, Exploration, Todo): can the Mac tests run in more than one process.
- [ ] VX-1270 (Medium, Improvement, Todo, 1.7): a dragged note takes a second to slot into its lane.
- [ ] VX-1274 (Medium, Bug, Todo, 1.7): the lanes drag in Gathering Settings.
- [ ] VX-1275 (Medium, Improvement, Todo, 1.7): New Gathering's lane names run off the side and can't be ordered.
- [ ] VX-1276 (Medium, Improvement, Todo, 1.7): a sweep of every drag in the app.
- [ ] VX-1277 (Medium, Improvement, Todo, 1.7): Delete Unused Tags never offers a tag something depends on.
- [ ] VX-1282 (Medium, Improvement, Todo): undoing an AI's put back starts a fresh 30 days.
- [ ] VX-1286 (Medium, Task, Needs Lillian, 1.7): your final look before 1.7 — the checklist.
- [ ] VX-1287 (Medium, Bug, Todo, 1.7): a note minted from the Index did not arrive live with the caret in a whole run.
- [ ] VX-1293 (Medium, Bug, Todo, 1.7): the find bar can open with the keyboard in a read pane; the Esc race's app-side fix, under Takes & Compare.
- [ ] VX-1265 (Low, Debt, Todo, 1.7): sweep the known-issue checks a broken setup can satisfy.
- [ ] VX-1269 (Low, Improvement, Todo, 1.7): "as collected" renamed.
- [ ] VX-1271 (Low, Improvement, Todo, 1.7): a lane's menu opens from its title only.
- [ ] VX-1272 (Low, Improvement, Todo, 1.7): the first note in an empty book nudges the page.
- [ ] VX-1273 (Low, Improvement, Todo, 1.7): the gap above the first chapter heading.

Moved or changed at your word: VX-1225 confirmed by her look (Debug builds only, not a regression — corrected) · VX-1228 and VX-1230 ruled, Todo · VX-701 raised to High · VX-1206 and VX-1207 ruled, Todo · VX-1021 and VX-1133 ruled, under the Wings umbrella · VX-1184 into the docs pass · VX-1232 is now the polish round · VX-1221 closed · VX-1151 and its thirteen tickets Done · VX-1170 and VX-1086 tagged `1.7`.
