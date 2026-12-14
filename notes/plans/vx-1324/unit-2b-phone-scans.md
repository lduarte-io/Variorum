# VX-1324 UNIT 2 RIDER, SESSION 2b — the phone's five source scans compare as bytes (VX-1266; the phone profile's lever P4)

**NOT DONE (first line, kept current):** nothing is built yet — the trace is under way. Nothing of this session is COMPILED or RUN: a QUIET is on and no build happens in this worktree (A-1324-25); the one product set is the pinned checkout's, at the commit this record's WAITING names.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 2 RIDER, SESSION 2b; its BINDING PRINCIPLES (S-1…S-6, VX-1260's H-1…H-5), the rulings A-1324-1…26 (A-1324-25 above all: products are built in a pinned checkout), the review foci and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**THE QUIET RULE:** immediately before any `xcodebuild`, `swift build` or `swift test`, `[[ -e App/Variorum/DerivedData/vx1324-QUIET ]]` is checked in this worktree; if it exists nothing starts. This session starts no build at all (the brief).

**Runs I started that are still alive:** none. **Reverts in flight:** none (none is planned: both roads live side by side in the code, chosen by a knob). **Probes in the tree:** none yet. **Not mine, seen in the ignored scratchpad:** `App/Variorum/VariorumMobileTests/scratchpad/ZZU2AbsenceProbeTests.swift` (unit 2's probe, waiting for its window) — never touched.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; the phone profile `vx-1261/unit-4-phone.md` whole (its SCAN rows and P4); session 5c's ROW B, AS BUILT and the rest of `unit-5b-mac-fixed-waits.md` from PIECE 3 on; the Mac's `NoLiteralColourTests.swift` as 5c built it; the five scans' files — `MobileRawErrorPinTests.swift` whole, `MobileLookSourceTests.swift` whole, `MobileStructuralTests.swift` (the two sweep suites and the file's head), `MobileBookFixesTests.swift` (the gathering-word suite and the file's head); the strippers' own pin; unit 2's record (its window plan and driver); `Tools/hosted-run --help`) | DONE |
| F | The fence (A-1324-4), before the first edit and before the final commit | DONE before the first edit — below |
| 1 | The trace: what each scan reads, how it strips, where its seconds go | IN-PROGRESS |
| 2 | The build: each scan's faster road in front of its unchanged one; verdict and report the old ones | NOT-STARTED |
| 3 | The measuring knob (`VARIORUM_SCANS_ONE_BY_ONE=1`, the Mac's name) | NOT-STARTED |
| 4 | The probe (ignored scratchpad; kept as text): both roads over the real tree and a constructed root | NOT-STARTED |
| 5 | The window plan and its driver; the fence re-check; WAITING | NOT-STARTED |

## FENCE CHECK (A-1324-4)

- **Before the first edit (2026-12-14, after `git fetch origin`):** `git diff --name-only origin/main...origin/<branch>` for `vx-1170-takes-compare-follow-ups` (`188a8be9d`), `vx-1232-lanes-tags-polish-2` (`a5c62a8ac`), `vx-1323-tag-delete` (`70556d4d1`), and beyond the brief's three `vx-1232-comment-pass` (`06df7b617`) and `vm-271-phone-editor-design` (`b6e979eae`): **none changes a file under `App/Variorum/VariorumMobileTests/`** (`vx-1236-course-findings-intake` is merged into main). The four files this session may edit — `MobileRawErrorPinTests.swift`, `MobileLookSourceTests.swift`, `MobileStructuralTests.swift`, `MobileBookFixesTests.swift` — and the one it will not edit but whose shared stripper it changes (`MobileMembershipTests.swift`) are clean. `origin/main` (`41356184a`) is in this branch. **YIELDED: none.**
