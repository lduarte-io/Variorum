# VX-984 handoff — test hygiene & flakes (2026-12-03/04, overnight at your word)

## Your checklist

1. **Glance at the canon lines your rulings put in place** (on main with PR #59's merge):
   - CLAUDE.md's Commands line and the three phase/stage skills: a whole-package `swift test` is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24` — core runs only (your #272 ruling, narrowed by R-984-6).
   - AppSpec §4's Storage bullet: SQLite's memory statistics are off in every process; nothing in the code base reads them (a source-walk pin keeps that), so a reader turns them back on first (R-984-5).
2. **Confirm or reverse the overnight PROVISIONAL calls** (each in the record, `notes/plans/fixes/vx-984-test-hygiene-flakes.md`, under its id):
   - **A-984-24 — VX-701 stays OPEN.** It recurred in VX-1168's gate an hour after I closed it record-only; I built no fix (no deterministic red, and the two live readings need different fixes). It now sits in VX-1216 with an instrumented whole-target trace as its next step; the probe's source is kept at `notes/plans/fixes/vx-984-probes/`.
   - **A-984-21 — VX-1210 was not taken into this run** (another session seated it here at 23:05 as a residual home). It is in VX-1216.
   - **A-984-14 — four extra DEBUG-oracle fixes kept:** probes that cleared "if the value still matches" were treated as owner-blind too (they cannot tell their own record from a twin's equal one); each has a pin red on the old code.
   - **A-984-22 — two no-op calls removed** from the rule editor's test probe rather than moving its rows onto the sheet's owner token (that token would have made one row's record erasable by its twin within one sheet).
   - **The new source-walk pin also refuses the two heap-limit pragmas** (they set the same limits the statistics govern).
3. **Know, not rule:** hosted Mac and phone test runs are SERIAL (both schemes are `parallelizable = "NO"`, since July). The VX-926 record's "331 tests in flight" read of a whole-Mac gate was a misread of the started-lines count. Hosted flakes are state an earlier suite left behind, or machine load — never two suites at once.
4. **The memory-statistics change ships in the next release.** It is a product change at the store's open (a load-time C constructor, checked once at the first `AppDatabase`; a DEBUG assertion, a log line in Release, never a refused open). The app is not measurably affected; the test suites are: whole-package system CPU ~1,100–1,850 s → ~20–30 s.
5. **Nothing needs your hands** (no store, no device, no account).

## What the run did

PR #59 closes the umbrella; VX-978 went first as PR #55 (`472e2bab5`) at your R-984-1. In one line each:
- **VX-978** — the purge teardown tests can no longer hang a whole run. Its trace found Swift Testing's unbounded width queueing the sweep's hops (170–179 s uncapped, ~1 s at 24), the recurrence your #272 ruling waited for.
- **VX-941** — SQLite's memory statistics off in every process (your R-984-5): whole-package runs ~2× faster, system CPU ~1,100–1,850 s → ~20–30 s; the app not measurably affected.
- **VX-1180** — the width cap prefixes whole-package `swift test` only (your R-984-6, after round 1 found the hosted Mac runs serial).
- **VX-942** — the P1 perf pins sample in interleaved pairs, deaf to load, the bounds unchanged.
- **VX-945 · VX-726** — eleven owner-blind DEBUG oracles made owner-aware, each pinned red on old.
- **VX-1124 · VX-1182** — test helpers folded into `Support/`.
- **VX-701** — traced and forced without a red, then it recurred twice in whole-Mac gates that night: open in VX-1216 (A-984-24).

The ladder: two Opus rounds, closed (round 1's one MAJOR became R-984-6; round 2: 0 BLOCKER, 0 MAJOR). The merge gate at `ddd7919cf`: core + MCP with the cap 4,551 / 627 and 925 / 159 green; the whole Mac 6,826 executed with one red, VX-701's, named in advance and green alone; the whole phone 1,335 in 239 at main's baseline.

## Rulings reconciled (re-read against what shipped)

- R-984-1 (VX-978 early, its own PR) — shipped as PR #55 (`472e2bab5`).
- R-984-2 (Opus builds, Opus reviews) — held throughout; nothing reached `Sync/`, custody or the editor seam.
- R-984-3 (rider VX-726) — built (hygiene, with a regression pin).
- R-984-4 (adopt the width cap if the trace said so) — the trace said so; adopted, then narrowed by R-984-6.
- R-984-5 ("Off in the store's init") — built as the option text said: a small C target VariorumCore links, turning the statistics off at library load, its return code checked.
- R-984-6 ("Core only; back out the Mac half") — the Mac scheme is byte-identical to main's; the convention lines say core runs only.
No remainder.

`Tools/canon-size`: **125,890 / 150,000 (headroom 24,110)** — the run's canon deltas are CLAUDE.md's Commands line and AppSpec §4's one sentence, both your rulings.

MOBILE PARITY: nothing mobile-visible (the phone inherits the memory-statistics change through VariorumCore; it is not user-visible, and the phone's suites ran green at the gate).

The record (FOR A LATER READER at its top): `notes/plans/fixes/vx-984-test-hygiene-flakes.md`; VX-978's: `notes/plans/fixes/vx-978-purge-teardown-hold.md`.

## Tickets filed by this run

Tickets filed:
- [ ] VX-1216 (Low, Umbrella, Todo): test hygiene & flakes, part 2 — the successor residual umbrella (VX-701, VX-1210, VX-1018, VX-1199, VX-1214, VX-1215, VX-953, VX-964).
- [ ] VX-1199 (Low, Bug, Backlog): a test process crashed once at exit in SQLCipher's shutdown while a keyed pool was still closing.
- [ ] VX-1214 (Low, Debt, Backlog): DEBUG oracle follow-ups from the sweep — hand-rolled probes, object-keyed slots, `.incrementing` Outline worlds, a tour card's teardown.
- [ ] VX-1215 (Low, Debt, Backlog): comments that still assume parallel hosted suites, and three older comment leftovers.
- [x] VX-1180 (Low, Improvement, Done at the merge): the width cap in the run convention, core only.
- [x] VX-1182 (Low, Debt, Done at the merge): the lane's bound and the forced backlogs folded into `Support/`.
