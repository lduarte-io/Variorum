# VX-1233 handoff — the Dec 5 sitting: your handoffs, the test investigation, what comes next

## Your checklist

1. **Two answers I still need** (asked in chat near midnight):
   - **Are the waves right?** Wave 1: the harness, part one (VX-1260) · the docs and comment pass (VX-1202) · the tag-delete memo written (VX-1278). Wave 2: faster test runs (VX-1261) · the tag fold (VX-1186), after one design sitting with you · Takes & Compare (VX-1170). Wave 3: Wings (VX-1086) · lanes & tags polish, round 2 (VX-1232). Then your final look (VX-1286), the server deploy, the notes (VX-1259), 1.7. Say yes and three labels (`wave 1`, `wave 2`, `wave 3`) go on those umbrellas only.
   - **Accept the rest as built?** VX-1151's dozen small calls and VX-1168's eight smaller calls, with both wordings left for your wording pass. Nothing in either list touches behaviour you objected to. A yes closes both handoffs.
2. **Start two sessions, each from a paste:**
   - The harness, part one — the kickoff message is at the top of `notes/plans/vx-1260-what-the-gate-sees.md`.
   - The docs and comment pass — the message is below.
3. **Merge PR #62 first** (the other session's intake of the course's findings; held for you). The docs pass reads its record.
4. **Yours, later:** the design sitting for the tag fold and the tag-delete memo together; your final look before 1.7 (VX-1286 — VX-687 and the glide are its first items); the Ambient sitting (VX-1213); the roadmap session.

### Kickoff for the docs and comment pass (paste into a fresh session)

> /architect-phase VX-1202
>
> The docs and comment pass. Read first: `notes/plans/vx-1233-dec-5-sitting.md` — its FOR A LATER READER and "THE DOCS RECONCILIATION ROUND"; then `notes/plans/vx-1236-course-findings-intake.md` (the course's findings, re-checked on main and seated); CLAUDE.md's canon-hygiene and comment rules. The members are VX-1202's sub-issues (list them). The MCP comment pass VX-1184 is in, at my word, ahead of the next two MCP umbrellas. The fence with the harness run (VX-1260), which runs beside you: you own canon, specs, runbooks, the skills and CLAUDE.md, and comments in non-test code; it owns the test targets, `Tools/` and the schemes. VX-1235 and VX-1268 are rules I have already worded or ruled — land them as written. Bring me these five decisions before any edit: one run or more (canon and specs · code comments · the site's and the letter's copy); the nine her-call tickets (VX-1241 … VX-1249) — ruled at your kickoff or left out; the Castle wording (VX-1251) in or out; who words the loaded-canon lines in OverallModel and CoreDescription (VX-1237); and QUESTIONS #289 and #290.

## What the investigation found (your worry: "982 merged when it shouldn't have")

- **VX-982 did not cause either failure.** The find board's Esc test fails by a race that is in the tree from before VX-982 (forced there 5 times of 6; 6 of 6 on each later tree). The soak never presses the doors VX-982 changed, and its race runs the same before and with it.
- **The Esc failure's cause is named.** When ⌘F lands just after the Takes page's second scroll correction, SwiftUI hands the keyboard to a read-only paragraph instead of the find field. The test passes alone because its ⌘F comes first; a whole run slows its turns and it comes after. It may be reachable in the real app (⌘F the instant Takes opens); not yet shown in an active app.
- **The weak point was the gate reading:** three whole-Mac gates in a row were passed with that test failing, PR #60's among them. You gave the rule that ends that (VX-1235).
- **The test app can be brought to the front** — from outside, as you asked, and two other ways. An active test app broke two tests of one suite among the ten most at risk.
- **Tonight's whole-Mac run on main:** the Esc test passed; one other focus test failed once (VX-1287). The test process had piled up 1,150 unreleased windows by the Esc test — a lead for the faster-runs umbrella.
- **Which merge broke the tag field's match list (VX-1225, a regression since 1.6):** a live walk across builds was running at the time of writing; its answer is in `notes/plans/vx-1233/inv-vx-1225.md` and on the ticket.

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

Moved or changed at your word: VX-1225 raised to High (a regression since 1.6) · VX-1228 and VX-1230 ruled, Todo · VX-701 raised to High · VX-1206 and VX-1207 ruled, Todo · VX-1021 and VX-1133 ruled, under the Wings umbrella · VX-1184 into the docs pass · VX-1232 is now the polish round · VX-1221 closed · VX-1151 and its thirteen tickets Done · VX-1170 and VX-1086 tagged `1.7`.
