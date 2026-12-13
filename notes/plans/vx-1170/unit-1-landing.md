# VX-1170 UNIT 1 — the margin-grid landing: bisect, mechanism, fix (VX-953)

**NOT DONE (first line, kept current):** no hosted test run, no app launched, no stage claimed; no product or test file changed; the window (piece 3) not run, so no step of the bisect has a verdict; the mechanism (piece 4), the proposal (piece 5), the fix, its pin and the Debug-app look (piece 6) not started. FOR THE ORCHESTRATOR F-1 (below) asks a ruling the window's pre-B1 legs depend on.

The brief is `notes/plans/vx-1170-takes-compare-follow-ups.md`, UNIT 1 BRIEF (pieces 0–6); S-1…S-5, A-1170-2, A-1170-3 and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code or history, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none (no revert is planned before the ruling). **Probes in the tree:** none yet. **The bisect worktree:** not yet made.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; TEXTKIT2_NOTES in full; VX-1261's F-1261-4/-8/-10, A-1261-11/-13 and the VX-953 bisect brief; `vx-1261/unit-2-leftovers.md` both PIECE 3 sections and its window; `inv-vx-701.md` §9 whole; VX-770's FOR A LATER READER, BATCH 1 RECORD, THE W2 CYCLE and the W2 re-walk; SurfaceContracts' Takes line; `TakesExpansionMemoryTests.swift` whole; `TakesArticleScroll`'s landing, the in-storm re-aim and the row reports; `LandingAuthority`'s policy, decision and look; `TakesBoardView`'s landing spend and report roads; `TakesBoardLayout`'s margin-card arithmetic and measured-height sink; `PaneSurface`'s publish and deferred delivery; `Tools/assert-tests-ran --help`). `Tools/WalkKit/README.md` is piece 6's | DONE |
| 0 | Piece 0 — what a whole run has that a solo launch lacks, from the kept logs | DONE (this commit) — below |
| 1 | Piece 1 — the candidate set, re-derived and ordered | DONE (this commit) — below |
| 2 | Piece 2 — every candidate built headless, one at a time | NOT STARTED |
| 3 | Piece 3 — the WINDOW PLAN, then READY | NOT STARTED |
| 4 | Piece 4 — the mechanism | NOT STARTED |
| 5 | Piece 5 — PROPOSAL | NOT STARTED |
| 6 | Piece 6 — after the ruling: the fix, its pin, the window, the look | NOT STARTED |

## PIECE 0 — what a whole run has that a solo launch lacks (the kept logs, read in place)

Twelve kept runs carry the arm's lines (`~/dev/variorum/App/Variorum/DerivedData/vx1261-evidence/`, READ ONLY): three whole-Mac runs (`whole-u2/whole-u2.log` and `gate-normal/gate-normal.log` in the normal host, `gate-active/gate-active.log` under `Tools/active-host`) and nine solo or slice runs (`kept-vx1261-u2-window/V1a`–`V1c` alone; `S1`–`S3` and `kept-vx1261-u2-w2/SLICE-A`, `SLICE-R` the 35-suite slice; `kept-vx1261-u1-window/P2` the slice). Read with a script over each run's `W2-SUMMARY`, `W2-TRACE` and `W2-STORY` lines and the host's own landing story and signpost.

**The deciding state (MEASURED, all twelve runs, both margin-grid cases that ever red).** A landing can aim at most 26 times before a correction: the first decided step (1), the band's second aim (1 — the target starts unrealized on every arm, `derived=39`), and the in-storm re-aim's pocket (24 — `landingStormAimsLeft = articleRestoreAttempts`, `TakesArticleScroll.swift:162, 1293`; aims are counted only at the step, `:689`, and the band's second aim, `:758` — TRACED). Every red case reads `aims=27 hops=1`: the 26 spent with her row still off home, then the watch's one correction (the 27th aim). Every green case either stays under 26 or spends 26 with her row exactly home:

| Case | Runs | Aims · hops | Her row when the aims reached 26 | The watch's correction |
|---|---|---|---|---|
| `w2MarginGridP25toP35` | whole-u2 · gate-normal · gate-active (GREEN) | 21 · 0 · 24 · 0 · 10 · 0 | never reached | none |
| `w2MarginGridP25toP35` | V1a · V1b · V1c · S1 · S2 · S3 · SLICE-A · SLICE-R · P2 (RED, 9 of 9) | 27 · 1 every time | 7.0 · 5.2 · 9.7 · 17.0 · 18.0 · 18.0 · 16.3 · 17.5 · 17.0 pt (home is 20.0) | "HOP 1" at 600–622 ms, residual −1.9 … −20.4 pt |
| `w2MarginGridP23toP33` | V1b · V1c · S1 (RED) | 27 · 1 | 10.6 · 18.0 · 15.2 pt | at 596–612 ms |
| `w2MarginGridP23toP33` | V1a · SLICE-A (GREEN) | 26 · 0 | 20.1 · 20.0 (home) | none |
| `w2MarginGridP23toP33` | the other seven (GREEN) | 9–23 · 0 | never reached | none |
| `w2MarginGridP35toP23` · `w1StackP35toP25` | all twelve (GREEN) | 7–19 · 0 and 6–7 · 0 | never reached | none |

So the red is not "the last aim rests off home" as such: it is **the in-storm pocket spent while the rows around her are still re-laying out**. In V1a (`P25toP35`) the aims go 4 → 10 → 21 → 26 between 232 and 413 ms, her row at 20.2, 20.0, then 7.0 and 1.5 as the column re-estimates (content 4,855 → 4,928) with no aim left; the watch corrects at 616 ms ("top was −18.43"). In whole-u2 the same case reaches 21 aims at 611 ms with her row home (20.0), and the content's last growth (4,752 → 5,003) happens below her.

**The difference the logs show between a whole run and a solo launch (MEASURED).**
- **Both showings start identically.** Showing 1's landing story and signpost are byte-identical in whole-u2, gate-normal and V1a (`target=24 … content=3217 | 2785 | 3500 | 3525 … after 0 hops`); showing 2's first four content steps are the same in whole-u2 and V1a (4,007 · 4,049 · 4,141 · 4,593), its first trace sample identical (offset 2,414.5, content 4,141, her row 288.0, card 110, 4 aims).
- **Then the whole run hears fewer, larger steps and spends fewer aims.** whole-u2's story: 4,752 → 5,003, settled, 6 content steps, 21 aims. V1a's: 4,771 · 4,855 · 4,883 · 4,895 · 4,928 · HOP · 4,938 · 4,956, 11 steps, 27 aims. The margin cards' deliveries are the same count in every run of this case (`measuredWrites=25`), so the same deliveries reach the column in more, smaller re-layouts in the solo host.
- **The whole run's showing 2 starts later at the mount — the finer-grain pace F-1261-10 left open.** The first trace sample of showing 2 (the first turn with the article's scroll view): for `P25toP35`, every green run at 377 / 449 / 555 ms, every red run at 226–297 ms. The suite's total seconds match (F-1261-10: 35.5 s in the whole run against 35.4–35.6 alone), so the slower turns are local to the mount, not the suite.
- **The host logged the same lines in both** during the red case: 146 "Modifying state during view update", 8 "Geometry action is cycling between duplicate values", 2 "<OnScrollGeometryChange Modifier> tried to update multiple times per frame", the two landing stories and signposts (whole-u2 against V1a, the case's span).
- **The fixture fixes the window (1,100 × 700), the session (a fresh `AppSession` per world), the model's defaults (a fresh suite) and the metrics (`TerminalMetricsPin`).** What it does NOT fix (TRACED): the board's four standard-defaults keys (`takesBeneathCount`, `markChangingBlock`, `takesGridRows`, `takesGridCols` — `TakesBoardView.swift:29–42`) and each pane's two (`SpellcheckLevel.settingKey`, `ParagraphGap.settingKey` — `PaneSurface.swift:1251–1252`) are read from the host's own domain (no `.defaultAppStorage` on the board); and the host process itself. The kept logs do not record those keys' values during the arm.
- **READING (not shown):** what makes a whole run's mount slower. The host stood at 2.36 GB resident with about 26,700–28,400 free pages when the arm ran (whole-u2's `footprint.log`, 23:17–23:19), against a freshly launched solo host; VX-1261 measured idle window shells as nearly free, so the shells alone are not the lead.

**What piece 0 does and does not answer.** It names the red's state exactly (the pocket spent while her row is still moving) and the whole run's difference at the grain it acts on (a slower mount, fewer re-layout steps, fewer aims). It does not name the input that slows a whole run's mount, and it does not answer whether a commit moved the odds — so the bisect still runs (piece 1). The window carries one leg for the mechanism under the pocket (piece 3): the arm's second showing sampled at every run-loop pass, in the normal host (red) and under `Tools/active-host` (green in gate-active, 10 aims), so the record can say which reports spend the pocket — the column's re-estimates, or her row's own frame moving under the landing's own scrolls (`landingTargetJustMoved`, set by any moved frame of the target, `TakesArticleScroll.swift:1049–1053`; the `.scrollView` frames are viewport-relative, so every aim moves it — TRACED, the consequence PENDING).

## PIECE 1 — the candidate set (re-derived; ordered by history)

**How it was derived (TRACED, `git log`).** VX-770's fix tree is `68a0a8071` — "VX-770 W2 gate 2: the fix …" (the record's pre-flip `a5fbc6151`; this history's `9182d237b` names "vx770-w2 at 68a0a8071", the product its 9 of 9 ran on). The landing's files: `git log 68a0a8071..HEAD -- TakesArticleScroll.swift LandingAuthority.swift TakesBoardLayout.swift TakesBoardView.swift PaneSurface.swift` → eleven commits (unit 2's `--since=2026-11-04` adds the six of 2026-11-04 that are ancestors of the fix tree). The test and the helpers it waits with: `git log 68a0a8071..HEAD -- TakesExpansionMemoryTests.swift LeftWindowsLetGo.swift EditorTestSupport.swift (TerminalMetricsPin) PaneLifecycleTests.swift (HostLaunchSettle)` → eleven more. The tip is this branch's `05fae59aa` (its code byte-identical to main's `4c9de3cdb`: `git diff --stat main HEAD -- . ':!notes'` empty). Every BUILD candidate below nests in history (each an ancestor of the next) except VX-782's two (`6e24ac6af`, `51480a73b`, the vx-915 branch), which lack VX-926's two until the merge `4478a3647`.

| # | SHA | Date | Subject (first words) | Disposition |
|---|---|---|---|---|
| 1 | `68a0a8071` | 11-04 09:22 | VX-770 W2 gate 2: the fix — the entry landing's in-storm re-aim also hears her row's own moved frame | **BUILD** — the anchor (9 of 9 green on 2026-11-04); PRE-B1, see F-1 |
| — | `6f067ad43` | 11-05 01:18 | Part of VX-799: the clearing pass's launch occasion | PRUNED — its helper change is `withEditor`'s new `segmentation:` parameter, a function this test never calls (TRACED); PRE-B1 |
| 2 | `3c1b5ede2` | 11-08 06:19 | VX-912 B1: the test host boots inert — the production bootstrap opens nothing under a test runner | **BUILD** — product (`AppBootstrap`, `VariorumApp`) and `HostLaunchSettle`: from here every hosted test runs in a host with no store, no session and no shell |
| 3 | `0440e4a19` | 11-08 21:53 | VX-926 U4: the seam — NoteMemoryDefaults.store, the one defaults domain behind every per-note view memory | **BUILD** — product (the per-note memories, the current block among them) |
| — | `60031ee37` | 11-08 21:59 | VX-926 U4: the test migration + the pins | PRUNED — tests only; its one helper-file change is in `CanvasSwitcherRebindTests`, not `HostLaunchSettle`, and this test's file is untouched (TRACED) |
| 4 | `6e24ac6af` | 11-08 22:57 | VX-782 seam: the callout frame reports its visible rectangle to a DEBUG oracle | **BUILD** — product (the board; DEBUG reports) |
| 5 | `51480a73b` | 11-08 23:06 | VX-782 fix: the Takes callout frame's horizontal air is bleed, never layout | **BUILD** — product (the board's layout) |
| 6 | `4478a3647` | 11-09 07:50 | Merge remote-tracking branch 'origin/main' into vx-915-recents-sweep | **BUILD** — the first tree holding both VX-926 and VX-782 (the margin-grid red's first sighting is 2026-11-09) |
| 7 | `e644314d8` | 11-24 23:05 | VX-1082 batch E: the word-delete rule | **BUILD** — product (`PaneSurface`) |
| — | `c6ac63e2f` · `7047ff7f7` · `f53a48aca` | 12-02 | VX-1141 Unit H1: TakesArticleScroll — comments | PRUNED — comments only: the comment-stripped file is identical before and after each (TRACED, a script stripping `//` and `/* */` and blank lines, then `diff`) |
| 8 | `d613d3f39` | 12-03 14:15 | VX-982 batch 3, piece 2b: Export Block exports the take panel's block | **BUILD** — product |
| 9 | `6a04dc044` | 12-03 14:24 | VX-982 batch 3, piece 3b: the block-jump pair is grey while the take panel is up | **BUILD** — product |
| 10 | `966c366b9` | 12-03 17:37 | VX-982 batch 4, piece 3b: the rail's engagement glides the column | **BUILD** — product (`TakesBoardView`) |
| — | `0315cae0c` · `15d5074ff` · `5dce2d89b` · `4f3f9c772` · `a95e63a49` · `2e866a9a9` · `52e085d93` · `62a932d59` | 12-06 – 12-07 | VX-1261: the `.leftWindowsLetGo` teardown, its pins, its coverage, and comment passes | PRUNED — every one sits after two trees MEASURED red on this arm: `81406a289` (main, 12-04; VX-1233's leg 701-D, `inv-vx-701.md` §9.4) and `4edc1938d` (12-06; VX-1261's P2). Both contain `966c366b9` and lack all eight (TRACED, `git merge-base --is-ancestor`), so none can be the first bad commit. (`4f3f9c772`, `a95e63a49`, `52e085d93`, `62a932d59` are also comments only by the same script; `2e866a9a9` is code.) The tip carries them all |
| 11 | `05fae59aa` | 12-13 03:14 | (this branch's tip; code = main `4c9de3cdb`) | **BUILD** — today's tree; carries piece 0's probe (inert unless named, see piece 3) |

Eleven trees to build.

## FOR THE ORCHESTRATOR

**F-1 — the two pre-B1 trees cannot reproduce their own era's host (a decision the brief does not make).** Before `3c1b5ede2` (VX-912 B1, merged 2026-11-08 16:05) the test host booted the production road: it opened the dev store and built the whole ready shell in the background of every hosted test (the commit's own message, TRACED). The fix tree's 9 of 9 on 2026-11-04 ran in such a host, over that night's dev store. Today the dev store is at the schema the tip knows (v1_39; the fix tree knows v1_36 — TRACED, the migrations registered at each tree), so the fix tree's host will route the protection road (VX-329's design, already live at that tree: merged 2026-10-22), then `openStore`, whose classifier refuses a newer schema (`LibraryClassifier.newerSchema`, `Migrations.swift:1161` at that tree) — or stop at the lock screen if the dev store is in Castle. Either way its host opens nothing and builds no shell (READING from the code; PENDING the leg's own pre/post checks). So:
- the fix tree's leg today answers "is this arm red on the fix tree's CODE in a light host" — informative (a commit after it moved the code, or not) — but it is NOT a re-run of 2026-11-04's conditions, and a red there cannot by itself be called "the machine";
- B1's own effect (a heavy host → an inert one) is invisible to this bisect: every tree after B1 runs inert, and the two before it run on a refusing host.
- **What I would do by default (the window plan does it):** run the fix tree's leg as planned, with read-only pre/post checks that the dev store is untouched (the files' sizes, modification times and checksums under the Debug container's `Variorum-dev/`, the Debug defaults domain's key count), and STOP the window at the first change. **What I will NOT do without a ruling:** move or replace the dev store so the old host could open a library (that would recreate a heavy host, but it is a dev-store act with Castle posture at stake and a first-run on an old binary — the architect's and dec11's call).

## PIECE 2 — the builds (NOT STARTED)

## PIECE 3 — the WINDOW PLAN (NOT STARTED)
