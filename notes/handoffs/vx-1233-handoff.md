# VX-1233 handoff — the Dec 5 sitting: your handoffs, the test investigation, what comes next

## Your checklist

1. **Answered (2026-12-06, just after midnight):** the waves stand with one change — both harness umbrellas are wave 1, and the wave's coordinator starts the second when the first has merged; the `wave 1` · `wave 2` · `wave 3` labels are on the umbrellas; VX-1151's and VX-1168's remaining provisional calls stand.
   - **Wave 1:** the harness, part one (VX-1260) → part two, faster test runs (VX-1261) · beside them the docs and comment pass (VX-1202) and the tag-delete memo (VX-1278).
   - **Wave 2:** the tag fold (VX-1186), after its design sitting · Takes & Compare (VX-1170).
   - **Wave 3:** Wings (VX-1086) · lanes & tags polish, round 2 (VX-1232).
   - **Then:** your final look (VX-1286), the server deploy, the notes (VX-1259), 1.7.
   - **The harness runs' kickoff defaults below:** you said yes ("yes that's fine"), so both can run overnight.
2. **Start wave 1, each from a paste:**
   - The wave's stage coordinator — the message is below; it starts harness part two itself when part one has merged.
   - The harness, part one — the kickoff message is at the top of `notes/plans/vx-1260-what-the-gate-sees.md`.
   - The docs and comment pass — the message is below, with my recommendation on each of its five decisions.
3. **Merge PR #62 first** (the other session's intake of the course's findings; held for you). The docs pass reads its record.
4. **Yours, later:** the design sitting for the tag fold and the tag-delete memo together; your final look before 1.7 (VX-1286 — VX-687 and the glide are its first items); the Ambient sitting (VX-1213); the roadmap session.

### The harness runs overnight: the kickoff defaults you approved

1. **The test app's shape:** aim for the whole-Mac gate running with the test app brought forward from outside, so every test runs where the real app runs. The run first measures one whole activated run and reports what breaks; it adopts that shape only if the breakage is a small named set it can fix (tonight: two tests of one suite among the ten most at risk). Otherwise it stops at a helper for the focus-dependent tests and brings you the list.
2. **The Esc race's app-side fix:** not in the harness run. It goes to Takes & Compare (VX-1170, wave 2), which shares the machinery. The harness run does the test side and adds a test that deliberately hits the race, marked as a known issue against that ticket.
3. **The gate's shape** follows from 1; nothing else about gates changes in this run.
4. **Faster test runs (VX-1261):** it may change tests and test helpers freely; any change to how the test targets are split or run in parallel comes back to you as a report first.

### Kickoff for the wave's stage coordinator (paste into a fresh session on the Pro)

> /stage-coordinator wave1
>
> Wave 1: the harness part one (VX-1260), then part two (VX-1261), beside the docs and comment pass (VX-1202) and the tag-delete memo (VX-1278). Read `notes/handoffs/vx-1233-handoff.md` first. One standing instruction from me, beyond the skill: **when VX-1260's PR has merged and its session has closed, open a new tmux session on the Pro and start VX-1261 in it** with the kickoff message in that handoff — do not wait for me. Both harness runs are overnight runs. The gate rule I ruled on 2026-12-05 binds every gate you read (VX-1235): a failure is a known flake only if it is on the written list with an open ticket and passes alone; never call such a gate green — quote the run's own result line; no pass when the run's own changes touch the code that test covers; twice in a row and the next merge waits.

### Kickoff for faster test runs (the coordinator pastes this when VX-1260 has merged)

> /architect-phase VX-1261
>
> The test harness, part two: faster test runs. Read first: `notes/plans/vx-1233-dec-5-sitting.md` — THE TEST HARNESS and THE WINDOW's readings (where the hosted hour goes; the 1,150 unreleased windows) — and VX-1260's record, which changed how the slow tests wait. The members are VX-1261's sub-issues. An overnight run under my defaults in `notes/handoffs/vx-1233-handoff.md`: tests and test helpers may change freely; a change to how the test targets are split or run in parallel comes back to me as a report first. Measure before and after with one whole-Mac run each and put both result lines in the handoff.

### Kickoff for the docs and comment pass (paste into a fresh session)

> /architect-phase VX-1202
>
> The docs and comment pass. Read first: `notes/plans/vx-1233-dec-5-sitting.md` — its FOR A LATER READER and "THE DOCS RECONCILIATION ROUND"; then `notes/plans/vx-1236-course-findings-intake.md` (the course's findings, re-checked on main and seated); CLAUDE.md's canon-hygiene and comment rules. The members are VX-1202's sub-issues (list them). The MCP comment pass VX-1184 is in, at my word, ahead of the next two MCP umbrellas. The fence with the harness run (VX-1260), which runs beside you: you own canon, specs, runbooks, the skills and CLAUDE.md, and comments in non-test code; it owns the test targets, `Tools/` and the schemes. VX-1235 and VX-1268 are rules I have already worded or ruled — land them as written. Bring me these five decisions before any edit, each with the recommendation the VX-1233 handoff recorded (two PRs — canon, specs, runbooks and skills first; code comments second with a build and the MCP tests — and the site's and the letter's copy left to my wording pass; the nine her-call tickets as one question batch, each with a one-line recommendation; the Castle wording left to my own hand; you draft each loaded-canon sentence and I say yes or edit; #289 and #290 in the same batch): one run or more (canon and specs · code comments · the site's and the letter's copy); the nine her-call tickets (VX-1241 … VX-1249) — ruled at your kickoff or left out; the Castle wording (VX-1251) in or out; who words the loaded-canon lines in OverallModel and CoreDescription (VX-1237); and QUESTIONS #289 and #290.

## What the investigation found (your worry: "982 merged when it shouldn't have")

- **VX-982 did not cause either failure.** The find board's Esc test fails by a race that is in the tree from before VX-982 (forced there 5 times of 6; 6 of 6 on each later tree). The soak never presses the doors VX-982 changed, and its race runs the same before and with it.
- **The Esc failure's cause is named.** When ⌘F lands just after the Takes page's second scroll correction, SwiftUI hands the keyboard to a read-only paragraph instead of the find field. The test passes alone because its ⌘F comes first; a whole run slows its turns and it comes after. It may be reachable in the real app (⌘F the instant Takes opens); not yet shown in an active app.
- **The weak point was the gate reading:** three whole-Mac gates in a row were passed with that test failing, PR #60's among them. You gave the rule that ends that (VX-1235).
- **The test app can be brought to the front** — from outside, as you asked, and two other ways. An active test app broke two tests of one suite among the ten most at risk.
- **Tonight's whole-Mac run on main:** the Esc test passed; one other focus test failed once (VX-1287). The test process had piled up 1,150 unreleased windows by the Esc test — a lead for the faster-runs umbrella.
- **The tag field's match list (VX-1225) is not a regression — I was wrong about that.** It draws under the page only in Debug builds: a debug-only line in the note's header drops the header's place above the page. Your released 1.6 is fine, and 1.7 would have been too. It still hides tag suggestions in every Debug look of yours, so it stays in the polish round, back at Medium. Findings: `notes/plans/vx-1233/inv-vx-1225.md`.

## What changed on main tonight

- **PR #60 merged** (`5570e4c0e`) at your word, with its ledgers and QUESTIONS #294; your rulings from the look are #294's addendum.
- **The cast rule** (PRs #63, #64): Opus implements and cold-reviews every diff; Fable orchestrates; a Fable review at your word; every reviewer reads the area's spec in full. The phone editor keeps Fable; the tag fold lost its side-by-side round.
- **A `1.7` label** on everything that must be done before 1.7 goes out.

## Your rulings, against what was done

Each is in the record's SITTING RECORD in your words (R-1233-1 … R-1233-34). Nothing was built from them except the two things you asked for by name: the skills' cast rule and the board's organization. Every other ruling is a ticket.

`Tools/canon-size`: 126,529 / 150,000 after the cast-rule lines. MOBILE PARITY: nothing mobile-visible (the cast rule and the board; VX-1277 and the tag memo will owe the phone a line when they build).

The record (FOR A LATER READER at its top): `notes/plans/vx-1233-dec-5-sitting.md`.

## Where I got things wrong

- I repeated "two of three gates" and "PR #60's gate is green" from the handoffs before reading the gate's own log. It was three of three, and that gate had failed.
- I asked you to confirm VX-1151's targeted re-run before I knew the Esc test had failed in the same run.
- My brief told an investigator the soak presses the doors VX-982 changed. It does not; the investigator caught it.
- I relayed "no code inside the app can bring it to the front". A policy flip from inside does.
- I told you the tag field's match list was a regression since 1.6 that would have shipped in 1.7. It is a Debug-only bug; I inferred it from your Air's Release build against a Debug build.
- I offered you option (c) on unused tags "with today's warning"; the one-tag delete has no such warning today.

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
- [ ] VX-1265 (Low, Debt, Todo, 1.7): sweep the known-issue checks a broken setup can satisfy.
- [ ] VX-1269 (Low, Improvement, Todo, 1.7): "as collected" renamed.
- [ ] VX-1271 (Low, Improvement, Todo, 1.7): a lane's menu opens from its title only.
- [ ] VX-1272 (Low, Improvement, Todo, 1.7): the first note in an empty book nudges the page.
- [ ] VX-1273 (Low, Improvement, Todo, 1.7): the gap above the first chapter heading.

Moved or changed at your word: VX-1225 confirmed by her look (Debug builds only, not a regression — corrected) · VX-1228 and VX-1230 ruled, Todo · VX-701 raised to High · VX-1206 and VX-1207 ruled, Todo · VX-1021 and VX-1133 ruled, under the Wings umbrella · VX-1184 into the docs pass · VX-1232 is now the polish round · VX-1221 closed · VX-1151 and its thirteen tickets Done · VX-1170 and VX-1086 tagged `1.7`.
