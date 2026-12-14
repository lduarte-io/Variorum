# VX-1170 — the final comment pass (brief: the plan's "THE FINAL COMMENT PASS BRIEF (C)")

**NOT DONE (first line, kept current):** IN PROGRESS — the sweep is under way (the table below says which files are done); nothing hosted is run by this pass (the gate runs next, and carries the LRU pin's red leg below).

Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a build or the gate owes it).

**The pass's base:** `1e39235f5` (the branch tip when the pass began; main merged in, merge base `c6818f982` = `origin/main`). Every "byte-identical with comments stripped" below is against it (a script strips `//` and `/* */` comments outside string literals and blank lines, then compares; kept under the ignored scratchpad, not in the repo).

**How the comment rule is applied** (CLAUDE.md "Comments in code"; the form `notes/plans/vx-1202-docs-and-comment-pass.md` wrote down, THE COMMENT RULE, AS THIS PASS APPLIES IT): forbidden markers come out — dates, her verbatim words, run/unit/batch/ladder/round/walk/sighting ids, status words (PROVISIONAL, ratified — where a QUESTIONS number exists it is cited instead), counts and caller inventories no pin derives, line-number pointers, tombstones, future tense — and the substance stays. Test ORACLE explanations (why an assertion proves the rule, what red looks like, which revert shows it) and measured TK2/AppKit mechanism docs with their `TK(…)` tags are always kept. A comment that carries none of that and is true is left exactly as it is. No code line, no string literal (`@Suite`/`@Test` names, `#expect` messages) and no identifier is touched — the one code addition is the LRU pin.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading, myself: CLAUDE.md's comment rule and the canon it loads; the plan's ENVIRONMENT TRAPS, CLOSEOUT DELTA and brief (C); `ladder.md` whole (round 2's doc NIT and LRU-pin NIT, round 4's doc fixes, the line-by-line check's named residue); `vx-1141-execution-plan.md`'s comment-edit discipline; `vx-1202`'s applied rule; the `vx-1261` comment pass as precedent; the diff's file list | DONE |
| 0 | Branch verified: `vx-1170-takes-compare-follow-ups` at `1e39235f5`, clean, merge base = `origin/main` `c6818f982` | DONE |
| 1 | The carried items | DONE (`244641769`) — (a) `rememberLastLiveMeasure`'s doc now carries round 2's wording byte-exact ("an edit that changed the length after the last measure is not paired with it; a same-length change made at no width is, and that height lives for one layout at width 0 before the width hook replaces it."); (b) `TakesFindBar`'s submit block: the ladder-round ids and run numbers out, the `TK(…)` tag (first line, naming its pin as pinning the consequence) and the event mechanism kept, "(decision 1)" out; (c) round 4's accepted doc fixes VERIFIED in place, not redone: the `looks = 2` doc ("looks twice and asks again at the second look"), the `isPresented` guard's comment on `onChange(of: text)`, the submit's ⇧ sentence (the hold's `replaying` event first), `boundRanOut`'s doc ("before the update that carries the bar's request for its field out"), the reader's `hitTest` doc (no "zero-size view") |
| 2 | The LRU guard pin | DONE (`3560b1fe1`) — `PaneFirstWidthTests.aReWrittenIdentityOutlivesTheCapWhileTheOldestOtherLeaves()`; compiles headless (MEASURED: `build-for-testing` into `DerivedData/vx1170-cpass`, "** TEST BUILD SUCCEEDED **", no warning in the file). Its red leg is written for the gate below; NOT RUN by this pass |
| 3 | The retired-mechanism grep | DONE — no leftover (below) |
| 4 | The sweep, file by file | IN PROGRESS — the table below |
| 5 | Headless compile proof | PENDING — the first `build-for-testing` (`vx1170-cpass`) ran while the sweep began (green, pin included); a final `swift build` (core) and `build-for-testing` (app) over the finished tree are owed |

## THE GATE'S LEG FOR THE LRU PIN (for the gate's window plan — this pass does NOT run it)

- **The named revert** (a working-tree edit of `App/Variorum/Variorum/Surface/PaneSurface.swift`, `PaneHeightMemory.remember`, the refresh line):
  - before: `        entries[identity] = (entry, writes)`
  - after: `        entries[identity] = (entry, entries[identity]?.write ?? writes)` — a re-written identity keeps its FIRST write's place in the order (first-in eviction).
  - Commit everything first; make the edit; `build-for-testing` into a FRESH folder `DerivedData/vx1170-gate-lru-rev` (`-disableAutomaticPackageResolution`; `git status --porcelain` after — the lockfile trap); then `git restore --staged --worktree App/Variorum/Variorum/Surface/PaneSurface.swift` and `git diff` empty, before anything else.
- **The leg:** `test-without-building` on that product, `-only-testing` the TYPE array `(PaneFirstWidthTests)` (count 1; 6 test functions), the normal host, through `Tools/assert-tests-ran` with a fresh bundle. About 1 minute of stage beside a ~5–10 minute headless build before the window; no QUIET needed (the pin is pure: no window, no timing).
- **Predicted:** RED by exactly `aReWrittenIdentityOutlivesTheCapWhileTheOldestOtherLeaves()`, two issues — "A, re-written before the cap was crossed, survives the crossing" and "the oldest other — written longest ago once A was re-written — leaves"; its premise line, "non-vacuity: exactly one entry left — the second-oldest other stays" and "the write that crossed the cap is kept" stay green; every other test in the suite green (neither of the two existing memory pins crosses the cap with a re-written identity) — "✘ Test run with 6 tests in 1 suite failed after … with 2 issues." On the gate's own product (the whole-Mac run) the pin is green.
- Why the red is certain (TRACED): writes stamp A=1, the 511 others 2…512 (the memory at its cap, nothing evicted — eviction needs MORE than `capacity`), A's re-write 513 on the fix and 1 on the revert, "one more" 514; the eviction takes the smallest stamp — the oldest other (2) on the fix, A (1) on the revert.

## THE RETIRED-MECHANISM GREP (piece 3)

The retired vocabulary: the per-keystroke height-remember road and the old key shape (take + role + text digest + font, the width stored; `rememberMeasuredHeight`). Grepped over `App/Variorum/Variorum`, `App/Variorum/Shared`, `App/Variorum/VariorumTests`, `Sources`, `Tests` (the scratchpad excluded): `rememberMeasuredHeight` — no hit; "remembered height" / "height memory" / `PaneHeightMemory` — every hit is the current shape (one entry per pane identity, recall gated on the text, a live pane written once at uninstall) or an unrelated surface's own memory (`SurfaceSizeMemory`, the book outline's placeholders, `TakesBoardView`'s two-store note, `LandingAuthority`); "digest" near a key or width — no hit in the pane's code (the MCP wire's digests are unrelated); "keystroke"/"every edit" near "remember" — no hit. The two pins that describe the old shape (`PaneFirstWidthTests`' eviction pin, `TakesArticleScrollTests`' typing-elsewhere pin) say it as their RED condition ("a memory that wrote an entry for every text a pane measured") — oracle text, true, kept. The records under `notes/` that name the old key shape (`orchestrator-cutover.md`, unit 4's record) are the night's working record, not comments.

## THE FILE LIST

`git diff origin/main...HEAD --name-only` minus `notes/` — 37 files (the run's diff; main is merged in).

| File | Verdict |
|---|---|
| `Sources/VariorumCore/Domain/StoredText.swift` | CHANGED (`e1a2c4aa2`, whole file) — `isBlank`'s doc names its rule and VX-1194, not a caller inventory; the header's ruling date, her quote and unit id out, GRDB's line-number pointer replaced by the file name, the not-chosen roads said in the present; the spelling doc's run id and PROVISIONAL out, QUESTIONS #243 (MB-5) cited, a second pointer dropped |
| `Sources/VariorumCore/Operations/Operations+TakeStructure.swift` | CHANGED (`e1a2c4aa2`, whole file) — the header states the two doors and AR-1's record path (the batch id, her intake date and three verbatim quotes out; "the rejected road was" → the present why; "ratified" out); the MARKs and the two docs lose their intake item ids; "(13c 1B)" out; a wrap fixed |
| `Sources/VariorumCore/Operations/Operations+MCPEdits.swift` | CHANGED (`e1a2c4aa2`, hunk-level) — `wouldEmptyTake`'s doc points at `StoredText.isBlank` (the one home) with one ruling id. The file's other pre-existing markers were not swept (FOR THE ORCHESTRATOR) |
| `Sources/VariorumCore/Queries/Trash.swift` | CHANGED (`e1a2c4aa2`, the `trash(…)` doc block this effort extended) — her quoted rulings and their dates, round and ladder ids, the "it was the pair set" history out; the new bullet (the untouched-mint shape) kept as ruled. The file's other pre-existing markers were not swept (FOR THE ORCHESTRATOR) |
| `Sources/VariorumMCP/MCPWriteTools+Edit.swift` | CHANGED (`e1a2c4aa2`, hunk-level) — the blank-refusal block's two ruling pointers become one (QUESTIONS #211) |
| `Sources/VariorumMCP/MCPWriteTools+Passages.swift` | CLEAN — the effort's one comment points at `StoredText.isBlank` with its ruling id |
| `Tests/VariorumCoreTests/TakeStructureTests.swift` | CHANGED (`e1a2c4aa2`) — the header states the suites (batch id and her quotes out); three "ratified" out |
| `Tests/VariorumCoreTests/UnmadeBlockTrashTests.swift` | CLEAN — oracle text, one pointer |
| `Tests/VariorumMCPTests/MCPTakeToBlockServerTests.swift` | CLEAN |
| `App/Variorum/Variorum/Features/Takes/TakesFindBar.swift` | CHANGED (`244641769`, whole file) — the carried residue (above); the header states the bar (the unit id and the quoted brief out); "Decision 3 — her ruling's toggle" → the scope toggle; "her R-Q2" → R-Q2 (twice); "17p batch a" out |
| `App/Variorum/Variorum/Surface/PaneSurface.swift` | IN PROGRESS — the carried doc done (`244641769`); the effort's hunks next |
| `App/Variorum/Variorum/Features/Takes/TakesFindController.swift` | CHANGED (`c27f11a71`, whole file) — the header states the component and its design record (the unit id, the decision numbers and the ruling list out); "decision N", "PROVISIONAL", "R1-N1/R1-N3 (the U7 ladder's round 1)", "17q R3-1" and a quoted ruling out; QUESTIONS #157 named as such |
| `App/Variorum/Variorum/Features/Takes/TakesFindKeyHold.swift` | CHANGED (`c27f11a71`) — one doc paragraph rewrapped; otherwise CLEAN (single ruling pointers, the TK blocks kept) |
| `App/Variorum/Variorum/Features/Takes/ReorderDropRule.swift` | CLEAN |
| `App/Variorum/Variorum/Features/Takes/TakesOpenFanRule.swift` | CHANGED (`cdfcb249f`, whole file) — the header states the rule (her recording and the batch trace out); "her R-770-1 — the stay-open behaviour stays" → R-770-1; **a FALSIFIED status corrected:** "PROVISIONAL B3-P1 (a)" — B3-P1 was kept as built at her sitting (QUESTIONS #259), so the status word goes and #259 is cited |
| `App/Variorum/Variorum/Features/Takes/TakesRailGlide.swift` | CHANGED (`cdfcb249f`, whole file) — the first-showing bullet's why in the present; otherwise CLEAN |
| `App/Variorum/Variorum/Features/Takes/TakesCalloutFrame.swift` | CHANGED (`cdfcb249f`, whole file) — the header states the frame (the phase id, her dated quote and the sitting round out); "(VX-770 batch 2)" out; the pre-fix `.padding` tombstone becomes the present why; "now stands" → "stands"; one of two pointers dropped |
| `App/Variorum/VariorumTests/PaneFirstWidthTests.swift` | CHANGED — the LRU pin (`3560b1fe1`) and the header's pin list; "before road (e)" → the fixture's shape (`318de5edd`) |
| `App/Variorum/VariorumTests/TakesPreProjectionFaceTests.swift` | CHANGED (`318de5edd`) — the walk id and PROVISIONAL out of the header; the mechanism and red-on-old kept |
| `App/Variorum/VariorumTests/TakesScrollBloomCollapseTests.swift` | CHANGED (`318de5edd`) — "Suspected" and "VX-770's" out |
| `App/Variorum/VariorumTests/ReorderDropLineTests.swift` | CHANGED (`318de5edd`) — the run-seating history out of the header |
| `App/Variorum/VariorumTests/TakesFindKeyHoldTests.swift` | CHANGED (`318de5edd`) — "as it always did" out; otherwise CLEAN |
| `App/Variorum/VariorumTests/TakesEmptyStateTests.swift` | CHANGED (`318de5edd`) — the pre-existing header's batch/ledger ids, her verbatim punchlist item and a retired file's row out; the effort's VX-792 staging comment CLEAN |
| `App/Variorum/VariorumTests/CompareOutlineMintColumnTests.swift` | CHANGED (`318de5edd`) — the header's batch/ladder/round ids and PROVISIONAL out (P-770-1 kept as built, QUESTIONS #259 cited); "her J5 sighting" out; the effort's VX-789 section CLEAN |
| `App/Variorum/VariorumTests/TakesCalloutGlyphTests.swift` | CLEAN |
| `App/Variorum/VariorumTests/TakesRailGlideFirstShowingTests.swift` | CLEAN |
| `App/Variorum/VariorumTests/MoveTakeUndoCountTests.swift` | CLEAN — the sighting's shape is the fixture's why (oracle) |
| `App/Variorum/VariorumTests/LeftWindowsLetGo.swift` | CLEAN — the effort's reset comment is true |
| (the rest) | PENDING — PaneSurface's hunks, TakesBoardView, TakesViewModel, CompareBoardView, LensesBoardView, TakesBoardLayout, TakesShared, TakesStructureController, TakesFindBoardTests, TakesArticleScrollTests |

## FOR THE ORCHESTRATOR

1. **Scope said plainly.** The brief's whole-file reduction is done for every file the effort created and for the small and medium touched files; for the seven large board and seam files (`PaneSurface`, `TakesViewModel`, `TakesBoardView`, `CompareBoardView`, `TakesStructureController`, `TakesShared`, `TakesArticleScrollTests`) and three medium ones the effort touched in a few hunks (`Trash`, `Operations+MCPEdits`, `LensesBoardView`/`TakesBoardLayout` as recorded), the pass reduces every comment the effort ADDED or CHANGED and checks the files for claims the effort falsified; their pre-existing history markers elsewhere (about 830 marker lines by the pass's grep across those seven, from earlier phases) are left and counted here — a VX-1141 tier-2-sized strip of the editor seam and the boards, which one session cannot do at the care the A layer needs (the `vx-1261` pass bounded itself the same way). Final counts land at DONE.
