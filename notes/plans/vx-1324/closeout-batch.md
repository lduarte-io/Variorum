# VX-1324 — the closeout's document batch (notes only; the brief is the last section of `notes/plans/fixes/vx-1387-closing-wave-2.md`, PART A)

**NOT DONE (first line, kept current):** the four pieces are landed. Not done here, by the brief: the STATUS banner, every marker below, `Tools/canon-size`, anything on `main`, anything in Linear. Nothing was built or run; every code claim was read, not tested.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | The reading the brief names | DONE |
| 1 | The plan: FOR A LATER READER, THE READ BEFORE A WHOLE MAC RUN's opening sentence, LIVE STATUS row 8 | DONE (`7167dbce3`) |
| 2 | The handoff | DONE (`740caeb0f`) |
| 3 | The merge-moment texts (`closeout-drafts.md`, A to E) | DONE (`c65b029d2`) |
| 4 | The members' tickets, below | DONE (this commit) |

## THE MEMBERS' TICKETS (for the orchestrator to do in Linear at the merge; nothing was filed or changed here)

From the roster's closing table (re-listed 2026-12-14), with what has changed since said beside it. What state each ticket is in today was not read.

| Ticket | At the merge | Said beside it |
|---|---|---|
| VX-1324 (the umbrella) | **Done** | VX-1387's roster says it closes at PR #83's merge |
| VX-1315 | **Done** | |
| VX-1332 | **Done** | the five rules approved 2026-12-14; their text has not moved since |
| VX-1314 | **Done** | the one header sentence it leaves wrong is VX-1366 |
| VX-1299 | **Done** | the stricter app line is offered in QUESTIONS #[Q] (d) |
| VX-1312 | **Done** | |
| VX-1320 | **Done** | its last condition is met: the Debug app's settings across the whole gate, 1,408 keys, 0 added, removed or changed (`notes/plans/vx-1387/shared-run.md`) |
| VX-1313 | **stays open**, re-owned under VX-1216 | its condition is "until a phone run has gone through the driver". If the shared gate's phone leg goes through `Tools/hosted-run`, that condition is met and it can close: yours to read from the leg |
| VX-1310 | **stays open**, re-owned under VX-1216 | its condition is "until a walk has used it". VX-1387's use leg of 2026-12-22 sourced `castle-walk-lib.zsh` with this PR's change in it, and its record says one press "answered an error (`vis-ax` exit 2) and landed … judged by the row", which is the new handling's own case. Not said there: that the press went through the helper. The kept walk log shows it, if it holds the line "the press call answered an error (vis-ax exit 2); judged by what it did". `first-run-walk.sh`'s half has still not been used |
| VX-1316 | **Todo**, re-owned under VX-1216, her yes on it | what it waited for (Takes & Compare on main) is done by the time this PR merges |
| VX-1296 | **Todo**, re-owned under VX-1216 | the fence on its file is gone (the polish round merged 2026-12-14) |
| VX-1266 | **Parked**, pointing at VX-1365 | |
| VX-1297, VX-1298 | **Parked**, pointing at VX-1365 and at QUESTIONS #[Q] (d) | six of their checks wait on app lines |
| VX-964 | **Parked**, the trace and her choice on it | QUESTIONS #[Q] (c) |
| VX-1333 | **Needs Lillian** | QUESTIONS #[Q] (b) |
| VX-1363 | nothing here: it is VX-1387's member | the table's "stays OPEN" and A-1324-41's seat under VX-1216 are overtaken; if she keeps it open, it needs a parent once VX-1387 has closed |

Born here and already seated: VX-1350, VX-1365 and VX-1366 under VX-1216.

## WHERE THE RECORDS DISAGREE OR ARE SILENT

1. **VX-1363's seat.** The roster's table, A-1324-41 (v) and A-1324-43 (4) seat it under VX-1216, open; VX-1387's roster has it as its own member since 2026-12-22. Written here as VX-1387's.
2. **The parent of what stays behind.** The table says "re-owned under VX-1216" for VX-1313, VX-1310, VX-1316 and VX-1296 only. For VX-1266, VX-1297, VX-1298, VX-964 and VX-1333 it names a state and no parent, and their parent closes. VX-1216 is where VX-1365 sits.
3. **VX-1364 has no home on record:** Todo, "related to VX-1363", no umbrella and no Parked reason.
4. **The tested tree holds more than A-1324-42 foresaw.** It ruled Takes & Compare plus this PR; the tree that ran also holds VX-1387's branch. So right after this PR's merge, main's code differs from the tested tree by exactly VX-1387's own diff; the file-for-file equality can only be read after the third merge.
5. **The approved gate rule and the tool.** "The gate's shape" in the three skills still sends a whole Mac run to the background while she is at the Mac; `Tools/hosted-run-parts` always runs in front. The text is hers and was not touched; VX-1387's HER BUNDLE carries the offered lines.
6. **THE READ BEFORE A WHOLE MAC RUN still says, further down, "Do not start a whole Mac run in this state."** Its new first sentence overtakes that; the December text was left as it stood.
7. **HER BUNDLE's item on the Mac run in two processes** is not marked answered in place; FOR A LATER READER says so.
8. **Not said anywhere:** in which part each of this PR's two guard pins recorded its known issue. The count is the prediction (16, two of them these).

## SENTENCES I CHOSE THE WORDS FOR

The plan:
- "So the wait for a "freed" read, and the offer of two halves (HER BUNDLE, F-1324-6), are history: a kept read holds nothing any more."
- "A KEPT read no longer holds a whole Mac run: since her ruling of 2026-12-21 the run goes in parts, each in a test host of its own (`Tools/hosted-run-parts`), and the read is only a data point beside the gate line — it did not even carry to the next host on 2026-12-22, when the rig read FREED at 06:45:10 and the host started forty seconds later, in front, ended with 370.0 MiB of the table in use".
- "It passed with one named flake" and "read so under her gate rule, never called green".
- "Two of the sixteen known issues are this PR's guard pins; neither guard failed a test."

I also shortened that section's paragraph of evidence to the last reading of each pin and leg; the earlier ones are in `unit-9-what-ran-green.md`.

The handoff, which is my wording from the records down to "Where I got things wrong":
- "The wave is no longer held."
- "Nothing waits on these; each is built to the default named".
- On VX-1363: "It should no longer end a gate: each test app now runs about a quarter of the tests, and the fullest table at this gate reached 473 MiB of 1,024."
- "It is only in the agents' memory and this run's record." (her rule for harness work)
- "One more line for the skills is offered on VX-1387's list, not here."
- Two items moved out of the checklist because they ask nothing of her: who reads the alarm's line, and VX-1364.

The drafts are my wording throughout. To read first, because they recommend or judge: the QUESTIONS entry's (c), "**Recommended:** A when the branches are quiet, and D once at her word" (the December recommendation, kept), and (a)'s "only the small leg is in question"; the record entry's "The green PR's review found the one that would have cost most later"; the closeout paragraph's "made it stop mattering to a gate".

## THE MARKERS LEFT

| Marker | File and line |
|---|---|
| `[MERGE]` | `notes/plans/vx-1324-test-harness-part-three.md`: 26, 258 · `notes/handoffs/vx-1324-handoff.md`: 3, 110 · `notes/plans/vx-1324/closeout-drafts.md`: 5, 27, 49, 53 |
| `[Q]` | `notes/plans/vx-1324-test-harness-part-three.md`: 34 · `notes/handoffs/vx-1324-handoff.md`: 9, 110 · `notes/plans/vx-1324/closeout-drafts.md`: 5, 11, 43, 49, 53 |
| `[PHONE PENDING]` | `notes/plans/vx-1324-test-harness-part-three.md`: 26, 258 · `notes/handoffs/vx-1324-handoff.md`: 50 · `notes/plans/vx-1324/closeout-drafts.md`: 5, 39, 49, 53 |
| `[CANON-SIZE]` | `notes/handoffs/vx-1324-handoff.md`: 109 · `notes/plans/vx-1324/closeout-drafts.md`: 5 |

`[PR]` is written as #83 everywhere. `[Q]` stands also in this file's table.
