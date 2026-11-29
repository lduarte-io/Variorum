# VX-1110 — Unit A, second half (A3): the drain bounded (batch record)

Implementer: Opus (a fresh session; one batch). Brief: `notes/plans/fixes/vx-1110-mac-always-syncing.md`, "A3 —
RULED" items 1–8 and "The brief — UNIT A, second half (A3)". Branch `vx-1110-mac-always-syncing`. Headless only
(`nice -n 10 swift build` / `swift test --filter`).

## LIVE STATUS

| Piece | State |
|---|---|
| Preflight reading (CLAUDE.md + canon, SyncSpec, the postmortem, the purge memo, the resiliency protocol, the fix file whole, `batch-a.md` whole, `PurgeJanitor.swift` + `PurgeFamily.swift` + `LocalPurge` whole, the five named suites) | DONE |
| Premise check: does the ORDER or the GROUPING of a purge pass change its end state? | IN-PROGRESS — reading says yes through two cross-family couplings (below); an evidence test on the current tree (`632f60ec7`, A1 + A2) is being written. PENDING |
| Build items 1–8 | NOT-STARTED — held until the premise check is settled |

**Revert state: no behavioural revert is in flight.**
