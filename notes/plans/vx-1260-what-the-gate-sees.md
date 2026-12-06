# VX-1260 — What the gate sees: the two failing Takes tests, an active test app, the waits and known-issue sweeps

**STATUS: NOT STARTED.** A starting plan, written at the close of the VX-1233 sitting from its evidence. The kickoff session confirms the units with her before anything is built.

## Kickoff message (pasted 2026-12-06 into the `vx-1260` window)

> /architect-phase VX-1260
>
> The test harness, part one: what the gate sees. Read first: `notes/plans/vx-1260-what-the-gate-sees.md`; `notes/plans/vx-1233-dec-5-sitting.md` — its FOR A LATER READER, THE TEST HARNESS, and "THE INVESTIGATION — the orchestrator's readings" with THE WINDOW's table; then the three findings files under `notes/plans/vx-1233/` (`inv-vx-701.md` §9 first, `inv-vx-746.md`, `inv-front.md`). The members are VX-1260's sub-issues (list them; the listing is the roster). The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews.
>
> This is an overnight run and I am away: do not wait for me. My answers are in already. The units: all five in the plan's table, in order, each closed on its own evidence, one PR (R-1233-43). The three decisions: my kickoff defaults in `notes/handoffs/vx-1233-handoff.md` (R-1233-38). Anything else that needs me is held and bundled for the morning while the rest continues.
>
> The stage coordinator is dec5, a session on this Mac: announce yourself to it and take every stage act through it. The docs and comment pass (VX-1202) runs beside you: the fence is in the plan file. The faster-test-runs umbrella VX-1261 runs after this one; the coordinator starts it when your PR has merged.

## Her words that bind this run

- "we should address the test app not bringing up issues that the real app is showing."
- "we should definitely try bringing it forward from outside." (Tried at VX-1233: it works.)
- "yeah ok we should definitely improve the testing process … fixing these test runs is very important. I'm happy to make this harness effort now."
- The gate rule she agreed to (four lines; VX-1235 lands them in the skills — this run reads them, it does not write them): a failure is a known flake only if the test is on a short written list with an open ticket and passes alone right after; it is never called green — the gate line quotes the run's own result; no pass when the run's own changes touch the code that test covers; twice in a row and it stops being a flake.

## What is settled going in (each with its evidence in the sitting's record)

- **The Esc pin (VX-701).** When the find bar's one focus request lands after the Takes article's second entry-landing correction has re-laid out the column, SwiftUI's focus bridge makes a read pane first responder in place of the field (25 of 25 starved forced cases; the same call picks the field in all 56 held ones). The pin presses ⌘F after a fixed number of turns while the corrections run on the wall clock; alone ⌘F comes first, in a whole run it comes after. The same on four trees from before VX-982 to main. A forcing that reproduces it exists (`notes/plans/vx-1233/probes/ZZVX701ProbeTests.swift.txt`, the `hop2` moment).
- **The soak's seed 21 (VX-1262).** A mint behind a dirty autosave is adopted late; a check that runs between the adoption and the next draw reads four cards for a fan of five. Forced on both trees, the same timeline (`ZZVX746SoakProbeTests.swift.txt`).
- **The test app can be brought forward (VX-1263):** from outside by System Events (the walk kit's own line), by LaunchServices, and from inside by an activation-policy flip; plain `activate` calls are refused. In an active host nine of the ten most at-risk suites pass; `LibraryWhenGridKeys…`' two premise-guarded tests fail. A SwiftUI focus request lands in the inactive host without a key window, so an inactive app is not the Esc pin's cause.
- **The host keeps its windows:** 21 at a solo leg's start, 146 after 35 suites, 1,150 by suite 992 of a whole run. Whether that is what slows each turn is a READING; it belongs to VX-1266 unless this run needs it.
- **A second focus-arrival red in a whole run:** VX-1287 (`BookMintLandingTests`, seen once).

## Units offered

**Her answer before the kickoff (R-1233-43, by the question tool): "All five, in order (Recommended)"** — one run, one PR, each unit closed on its own evidence. The sizing rule's two-unit ceiling was put to her in that question.

| # | Unit | Members | Evidence that closes it |
|---|---|---|---|
| 1 | The Esc pin tells the truth | VX-701 | A forced pin red on today's code; the pin's own wait made to wait for the landing; the oracle narrowed to the ring's take; a whole-target run |
| 2 | The soak waits for the thing | VX-1262 | The forced probe as a pin, red on old; the soak's settle waiting for the adoption and the draw |
| 3 | An active test app, as she chooses it | VX-1263 | The road as a tool; the suites that assume the inactive host named and handled; one whole-target run in the chosen shape |
| 4 | Waits that count turns, swept | VX-1264 · VX-1227 · VX-1287 | The inventory; each changed wait with its forcing or its reason |
| 5 | Known-issue checks a broken setup can satisfy, swept | VX-1265 | The inventory; each narrowed check red on a forced bad setup |

## Three decisions for her at the kickoff

**Answered before the kickoff (R-1233-38; the defaults in `notes/handoffs/vx-1233-handoff.md`, which govern):** 1 — aim for the whole-Mac gate with the test app brought forward from outside, adopted only if the breakage is a small named set this run can fix; 2 — with Takes & Compare: the fix's ticket is VX-1293, and this run adds the test that hits the race on purpose, a known issue against it; 3 — follows from 1.

1. **The active test app's shape:** the stage brings the host forward for named runs · a helper that focus-dependent pins call · an activated lane beside the normal gate · leave it and keep live walks.
2. **The Esc race's app-side fix** (the bar asks for focus once more, or is presented a turn later, or its field claims focus as it attaches; read panes refusing the keyboard is the least contained): here, or with Takes & Compare (VX-1170), which shares the machinery.
3. **Whether a whole-target gate changes shape in this run** (for example one activated run beside the normal one), or only its tests do.

## The fence with the docs and comment pass (VX-1202), which runs beside this run

This run owns the hosted test targets' code, the scripts in `Tools/` and the schemes. The docs pass owns canon, specs, runbooks, the skills, CLAUDE.md and comments in non-test code. In test files it makes comment-only edits (the MCP suites for VX-1184; `NoLiteralColourTests` for VX-1240's A-24) and edits the Castle lifecycle fixture under `Tests/VariorumCoreTests` (VX-1251, VX-485); in `Tools/` it touches only `WalkKit/README.md` (VX-1193). Where the two meet in one file, the docs pass's edit yields. This run changes no canon line: a rule it wants worded goes to the docs pass or to her.

## Kept for this run

- The probe sources: `notes/plans/vx-1233/probes/` (six files, as text).
- The window's logs and the one surviving red gate log: in the main checkout's ignored build folder, `App/Variorum/DerivedData/vx1233-evidence/` (local to the Pro; kept until VX-701 closes — VX-1268 carries the rule).
