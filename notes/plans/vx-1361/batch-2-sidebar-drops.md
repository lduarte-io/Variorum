# VX-1361 BATCH 2 — the sidebar's drops light where they act and say what they did (VX-1337's import and Open-list halves · VX-1338)

*The implementer's record. The brief is `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 2 BRIEF". Nothing here is canon; what canon or another batch should take from it is under FOR THE ORCHESTRATOR.*

**Not done (said first):** no hosted run, no stage claim, no app launch by this session. Every hosted RED and GREEN is PENDING the window; nothing is walked.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: CLAUDE.md and its canon; the run's plan file; batch 1's record; `batch-4-look-b.md` leg E; `batch-4-look-d.md` leg G; the VX-283 record's U2b–U2d and its main-build control; the VX-439 record's VX-424; the resiliency protocol; SurfaceContracts (The app, The Library, Doors) | DONE |
| 1 | The traces (THE TRACES below) and the probe `probes/swiftui-drop-views.swift.txt` | IN PROGRESS |
| 2 | The seam kept on the old tree | NOT STARTED |
| 3 | The fix: the import's light; the import's words through the status seam | NOT STARTED |
| 4 | The pins | NOT STARTED |
| 5 | The Open list's trace and verdict | IN PROGRESS |
| 6 | Both trees built; the WINDOW PLAN exact; READY | NOT STARTED |

## INCIDENT I-1361-B2-1 — a system prompt on the Pro's screen, caused by this session

At 00:01:06 on 2026-12-24 this session ran `lldb` on a throwaway program of its own, to read how AppKit picks a drag's target, taking it for a headless read. Developer mode is off on this Mac, so macOS raised the "Developer Tools Access" password prompt (`authd` logs `system.privilege.taskport.debug` at that second). The stage was held by `p-compare` for a walk. The session stopped its own `debugserver`; the prompt stayed. It clicked and typed nothing, and did not stop the system process that draws the prompt, since that is not a program it started. The orchestrator was told at once and asked to decide who presses Cancel; `p-compare`'s captures from 00:01 on want a check for the prompt. **For the traps: `lldb`, `sample` on another process, and anything that asks for a task port put a prompt on the screen here. They are stage acts, never headless ones.**
