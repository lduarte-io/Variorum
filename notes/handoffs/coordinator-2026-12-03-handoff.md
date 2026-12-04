# Coordinator handoff — 2026-12-03 window (dec3)

The Pro's stage coordinator for the window that opened 2026-12-03 10:40 and ran overnight into 2026-12-04, under her word at ~01:10: *"i'm going to sleep overnight … continue provisionally overnight and I will address all handoffs and issues in the morning."* Every call made after that word is provisional and listed below for her review.

## Her checklist

1. **Six merges landed, all clean** (table below): VX-1162, VX-978, VX-1166, VX-982, VX-1168, VX-984. **VX-1151 (lanes & colour polish) is gated GREEN and its PR #60 is open and HELD for her look** (her R-1151-1): the merge waits for her word and needs no stage; at that moment it re-checks ancestry against the latest main (if main gained code, the tested-tree rule applies). Its post-gate diff includes **comment-only lines in `Server/supabase/19_vx1085_lanes.sql`** (the held marker-16 artifact, still never run) — I verified every changed SQL line is a comment.
2. **Calls I made overnight that are hers to confirm or overturn:**
   - **VX-982's gate read GREEN with one red** — `TakesBoardSoakTests.randomizedBoardSoakHoldsEveryInvariant(seed: 21)`, VX-746's exact signature, green solo twice. Precedent: the same test went red-then-green-solo at vm-260's whole-Mac on 2026-11-28 and was read green. **Caveat:** VX-982's diff does touch `TakesViewModel`, the soak's subject (noted on VX-746 by vx-982).
   - **VX-1168's gate: a targeted re-run instead of a second whole-Mac run** for one real red of its own (`DeadVocabularyTests`: the retired phrase "on the shelf" in a receipt). The fix was text only in three files — I verified every changed line is a string literal or a test expectation. Precedent: vx-1085's lint reds and vx-1110's stale pin were fixed and re-run targeted.
   - **The Sync/-custody slot's order after VX-1151 released it (16:40): VX-1186 (the tag fold, High, gates 1.7 and the marker-16 deploy) first, VX-1158 (Low, custody dead code) after.** The slot is empty now.
   - **VX-1151's batch window went before VX-1168's merge gate** (00:51): its gate needed a ~30-min phone build anyway, so the gate lost ~20 min and VX-1151 saved ~2.5 h. vx-1168 confirmed no merge urgency.
3. **The Takes find-board flake VX-701 fired for the first time** — at two of tonight's four whole-Mac gates (vx-1168 at 02:01, vx-984 at 04:05), both run **after VX-982 merged**; at vx-1166's (17:13) and VX-982's own (23:13) it recorded as the usual known issue. Two isn't a pattern, but VX-982 touched the Takes board's code. VX-701 now lives in **VX-1216** (vx-984's residual umbrella), and **a long quiet stage window is owed to it** for an instrumented whole-target trace (the probe's control case run last). Also filed tonight: **VX-1227** (OutlineLandingTeardownTests' 1-s hold under load, Test-only, related VX-701).
4. **Her R-984-6 ("Core only; back out the Mac half") is now in CLAUDE.md's Commands line**: a whole-package `swift test` runs under `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`; xcodebuild runs take nothing, because the Mac and phone schemes run tests **serially** (`parallelizable = "NO"`). Consequence worth keeping: a hosted Mac/phone flake is sequential state or load, never two suites at once.
5. **R-984-5's headline:** SQLite's memory statistics off at library load cut a whole-package core run's system CPU from ~1,100–1,850 s to ~20–34 s (core 522–549 s → 168–302 s wall). Every effort gets it from main now.
6. **VX-1152 (Ambient) is closed for her:** draft PRs, merges held, and the `/Applications/Ambient.app` install waiting for her **VX-1213** sitting — the install is a stage window (the show comes down). Its five live looks were green; look 2's `--stage-dir` arm ran her installed Ambient with her own config (as look 1 did): it opened and ended on tea-garden, so `last.json` reads as before.
7. **Dev-store dressing for her morning look** (VX-1151's walk): tag colours week = sea, monday #B1B500, garden #00A700, walk #E0A030; the five-lane "this week" gathering with two notes moved between lanes; a new gathering "outdoors" (#garden or #walk; lanes garden · walk). Also left from walks (agents' content): VX-982's walk notes and books, VX-1168's walk items in the Trash, a chapter "walk chapter" in the book "Shared name".
8. **Done at her word overnight:** the three stale remote branches were already gone (she'd deleted them); I deleted the six VX-1141 orphan DerivedData dirs and `vm46-device` (~13.8 GB).
9. **One expected crash report**, not a crash: `~/Library/Logs/DiagnosticReports/swiftpm-testing-helper-2026-12-03-204808.ips` — vx-984's deliberate R-S2 revert (signal 5, a named message), headless.
10. **Her real store and `/Applications`:** untouched all window. No install, no A1 taken (none owed), her app never launched by any session; every walk ran the dev-store Debug build with her app confirmed closed.

## Merges

| # | Effort | PR | Merge commit | Gate | Notes |
|---|---|---|---|---|---|
| 1 | VX-1162 doc residuals | #54 | e5d77d30f | scoped Mac (2 suites) green | Trial merge found the unnamed `RedoStackTests` overlap with vx-982 |
| 2 | VX-978 purge-teardown hang | #55 | 472e2bab5 | headless only (test-only) | Merged early at her ruling; fixes the core-suite hang |
| 3 | VX-1166 MCP structural acts | #56 | e3cec9c21 | whole Mac 6,748/1,182 + whole phone 1,335/239, QUIET | Carried her riders VX-1176 + VX-1177; vx-1168 inherited 4 conflicts |
| 4 | VX-982 editor & take panel | #57 | 12ab7cea2 | whole Mac 6,801/1,192, QUIET; 1 red = VX-746 flake | No phone (no Shared/, Sources/, VariorumMobile/) |
| 5 | VX-1168 MCP books/shelves/wings | #58 | b4fb8cafc | whole Mac + whole phone at 78c34aace, targeted at the text fix 1f19c0ebe | Resolved vx-1166's 4 conflicts; phone owed (18 VariorumCore files) |
| 6 | VX-984 test hygiene & flakes | #59 | 81406a289 | A′ + B′ + whole Mac 6,826 executed + whole phone, QUIET | Width cap convention; CSQLiteMemoryStatistics C target |
| — | VX-1151 lanes & colour polish | #60 (HELD for her look, R-1151-1) | — | whole Mac 6,939/1,213 + whole phone 1,335/239 at a97393a49, QUIET both legs; targeted 20/5 at the fix tip 3035393b1 | Held the Sync/-custody slot 10:45–16:40 (released when her ruling moved VX-1156 to VX-1186); one own red at the gate (a Mac tag door on the phone's refusal-words road) fixed by one call |

Also merged this window, before the queue began: **VX-1165** (PR #53, d6f6553fb) — this skill now takes the coordinator's name as its first argument, at her request.

## Stage timeline

GOs issued: 41. Every window released cleanly; no claim expired; no Problem Reporter and no unexpected Variorum crash report all window. QUIET was run for every merge gate (vx-1166, vx-982, vx-1168, vx-984, vx-1151).

Highlights (times MST; `~/.variorum/stage.log` is the full record):
- 10:40 hold · 11:18 vx-1152 look 1 (VX-531 did not reproduce) · 11:58–13:38 vx-982 batches 1, 2, 2b (the VX-968 pin pair closed) · 13:42 vx-1162 gate → merge 14:00
- ~14:30–15:55 my Fable budget ran out; queued messages handled at 15:55 on Opus
- 15:55–16:23 vx-1168, vx-982, vx-1166, vx-1151 pin windows · 16:00 VX-978 merge
- 16:31–17:05 vx-1166 wire walk · 17:13–18:42 vx-1166 gate (QUIET) → merge ~18:50
- 18:42–21:35 vx-982 batches 3b/4 + fixes, vx-1151 batch 4, vx-1168 merged-tree windows
- 21:53–22:52 vx-982 walk · 23:13–00:13 vx-982 gate (QUIET) → merge ~00:20
- 00:26–00:50 vx-1168 wire walk · 01:04–02:37 vx-1168 gate (QUIET) → merge ~02:50
- 03:05–04:29 vx-984 gate (QUIET, re-frozen for its phone leg) → merge ~04:45
- 04:33–06:51 vx-1151 re-runs, walk (two live reds W-1/W-3), the W-3 live trace, fix windows
- 06:38–06:51 vx-1151 W-3 fix window (the double page move now has a hosted pin) · 07:36–09:03 vx-1151 gate (QUIET through BOTH legs) green; PR #60 held for her

## Calls I made

- Granted the Sync/-custody slot to VX-1151 at 10:45; released it at 16:40 on its "nothing further owed" (her ruling moved VX-1156 into VX-1186); sequenced VX-1186 before VX-1158.
- Ruled VX-1124's comment-only `Shared/SyncSession.swift` sentence not slot traffic; conditionally waived vx-984's phone leg for it — later withdrawn when R-984-5 put a C target into VariorumCore.
- Starvation calls: vx-1168's short window before vx-1166's gate (asked vx-1166, which agreed); vx-1152's 25-min look before it (same); vx-1151's 50-min window before vx-1168's gate (my call; the gate needed a phone build anyway).
- Phone-leg reading: a change under `Sources/VariorumCore/` owes the phone leg exactly as `App/Variorum/Shared/` does; `Sources/VariorumMCP/` alone does not (applied to vx-1168).
- The gate reads above (VX-982 green with the VX-746 flake; VX-1168 targeted re-run; VX-701 dispositioned as the flake at vx-1168 and vx-984).
- Deleted VX-1162's orphan global DerivedData (closed under my watch) at 20:58.

## What went wrong, honestly

- **I lifted QUIET at the Mac SEAM when a phone leg followed.** vx-1166's phone leg (18:10) and vx-984's (04:06) then met load ~48 and ~33 from resumed builds; vx-984 caught it and asked for a second freeze. Fix (now my practice): QUIET holds until a gate's LAST timing-sensitive leg ends.
- **I misread vx-1168's xctestrun name** ("iphonesimulator27.1") as an iOS 27 runtime; it is the Xcode SDK. vx-1168 corrected me; its phone leg ran on iOS 26.2 as main's baseline.
- **A first merge-check diff of mine compared vx-982's merge commit itself to main**, which lists the branch's own files as "main's delta". I caught it and redid it from the merge's second parent before the GO.
- **A memory-repo script of mine ran its commit line even after the pull failed** (a heredoc split the `&&` chain). Harmless that time (the one edit committed once); every later script chained all steps.
- **QUIET reaches an orchestrator, not helpers it already spawned:** vx-1151's reviewer helper ran three tiny Swift probes at 03:08 inside a freeze; it disclosed this itself. Nothing in vx-984's gate pointed at it.
- **VX-1151 didn't answer the 23:05 QUIET NOW for an hour** (it confirmed at 00:10); I GO'd vx-982's gate on a silent machine with a watcher on vx-1151's worktree, which stayed quiet throughout.

## Process notes

- **A hosted pin can pass while the live app is far off.** VX-1151's MintArrivalScroll pin passed at 7 pt while the live app over-scrolled ~175 pt: the test host runs inactive with no key window and **cannot be activated**. Only a DEBUG-logged live trace on the Debug app reproduced it (two page moves from one arrival). The fix landed with a hosted pin that now reddens on revert.
- **`-only-testing` silently drops nested suites** (vx-982, 44 names → 42 suites). Name the parent; count names against suites executed in every release line. Every session did this after 16:05.
- **Trial merges at every merge found overlaps nobody had named** — `RedoStackTests` (vx-1162 × vx-982), `MembershipChoice.swift` + `BookStateDoors.swift` (vx-982 × vx-984) — and the second-merger duty was passed on each time.
- Disk ran 122 → 50 GiB by 20:58; pruning (mine of a closed effort's DerivedData, vx-982's of its own) brought it back to 66–77 GiB. Per-batch DerivedData is the driver; ask live sessions early.
- Debug defaults domain held ~1,383–1,386 keys all window (VX-695's line is ~2,700).
- Cleanup: every merged effort removed its own worktree and branch; I verified each. At close I removed 13 no-info global DerivedData dirs dated inside the window (~1.1 GB; each checked unused). One A1 copy exists (`A1-20261124-pre-1.5-install`) — nothing to prune, no install this window. Left in place: `~/dev/variorum-vx-1151` (PR #60 held) and `~/dev/variorum-vm-271` (hers). Disk 93 GiB free at close (122 at open).
