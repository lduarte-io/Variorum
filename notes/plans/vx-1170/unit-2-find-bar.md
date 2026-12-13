# VX-1170 UNIT 2 — the find bar keeps the keyboard (VX-1293)

**NOT DONE (first line, kept current):** pieces 0–3 are this session's; NOTHING hosted has run yet (no window claimed); no product file changed; no fix built. Pieces 4–5 wait for the architect's ruling.

The brief is `notes/plans/vx-1170-takes-compare-follow-ups.md`, UNIT 2 BRIEF (pieces 0–5). S-1…S-5, A-1170-3, A-1170-10, ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code or history, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts or throwaway edits in flight:** none. **Probes in the tree:** none yet.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading: CLAUDE.md and its canon; the plan whole; unit 1's record (second session whole); `SessionResiliencyProtocol`; TEXTKIT2_NOTES in full; `inv-vx-701.md` whole; the forcing's probe text; VX-1260's FOR A LATER READER, A-1260-4/-7/-9, F-1260-2/-5; `vx-1260/unit-1-esc-pin.md`; unit 3's record (window 1 leg B, piece 4, window 2's starved reps, A-1260-9 as built); SurfaceContracts "The note"; `TakesFindBoardTests.swift` whole; `PaneFindFaceTests.swift` whole; `TakesFindBar`, `TakesFindController`, `TakesFindPlan`'s header, `TakesBoardView`'s find routing and modifier chain, `PaneSurface`'s keyboard claims (`noteLiveness`, the attach claim, the re-attach, `applyFindRequestIfAsked`, `makeNSView`/`updateNSView`); `Tools/active-host --help`; `Tools/assert-tests-ran --help` | DONE |
| 0 | The forcing today: products for (i) `68d8c1a51` (main's code) and (ii) the tip; `(TakesFindBoardTests)` ×3 on each and the slice once on (i) | IN PROGRESS — products below; the legs PENDING the window |
| 1 | The red, plainly: the two VX-1293 wraps removed in a throwaway edit, built (rides the tip's product) | IN PROGRESS — the edit named below before it starts |
| 2 | The roads measured (probe, active host) | IN PROGRESS — the probe being written |
| 3 | PROPOSAL | NOT STARTED |
| 4 | After the ruling: the fix, its pins, the window, the walk | NOT STARTED |
| 5 | The gate's sentence (known-issue counts before and after) | NOT STARTED |

## THE PRODUCTS (headless, one at a time; runner `probes/u2-build.zsh.txt`; the probe `probes/ZZVX1293ProbeTests.swift.txt` in each)

| Tag | Tree | Built from | Folder | Why |
|---|---|---|---|---|
| tip | the branch tip (code = `1a2366035`, unit 1's fix) + THE UNWRAP below (throwaway, uncommitted) + the probe | this worktree | `App/Variorum/DerivedData/vx1170-u2-tip` | piece 0 (ii), piece 1's red-on-old, piece 2 on the fix's own tree |
| main | `68d8c1a51` (main's code: `git diff --stat 68d8c1a51 origin/main -- App Sources Tests Package.swift Package.resolved` is empty) + the probe | the throwaway worktree `~/dev/variorum-vx-1170-bisect`, detached; kept until the window is read (the hold's source-order pins list the source folder at run time), then removed | `App/Variorum/DerivedData/vx1170-u2-main` | piece 0 (i) and its slice; piece 2's forced order where it is known to misroute |

**One deviation, said plainly:** piece 0 (ii) reads the tip through the product that carries piece 1's unwrap. The unwrap changes only how the two tests REPORT (a wrapped expectation becomes a plain one); nothing the app or the staging does moves, so the forced test's reading on the tip is the same reading — "passed" where the wrapped form said "Known issue was not recorded", a failure by name where it recorded the known issue. It saves one 3-GB build.

**THE UNWRAP — named before it starts (piece 1; a throwaway edit, committed nowhere until piece 4):** in `App/Variorum/VariorumTests/TakesFindBoardTests.swift`, the two `withKnownIssue` wrappers that name VX-1293 are removed and their one inner expectation kept as a plain line, nothing else changed (S-1):
1. `expectTheFieldTookTheKeyboardOrTheTracedMisroute` (the Esc boundary pin's misroute branch, A-1260-9): `withKnownIssue("VX-1293: …", sourceLocation:) { #expect(fieldTook, …) }` → `#expect(fieldTook, …)` — so the traced misroute fails the boundary pin plainly ("the find field took the keyboard after ⌘F — …") instead of recording an intermittent known issue; any other state still fails by name as "a third state".
2. `commandFRightAfterTheLandingsSecondCorrectionMisroutesTheFieldsFocus(_:)`: `withKnownIssue("VX-1293: …") { #expect(held, …) }` → `#expect(held, …)` — so the misroute fails the forced test plainly; the `held || misrouted` line and every premise unchanged.
Built into `vx1170-u2-tip`, then restored with `git restore --staged --worktree App/Variorum/VariorumTests/TakesFindBoardTests.swift` and `git diff` checked empty; its diff kept as `probes/u2-unwrap.diff.txt`.
