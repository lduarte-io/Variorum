# VX-1260 — the review ladder

Opus cold reviewers only (R-1260-2), a fresh one per round, each running `notes/REVIEW_PROMPT.md` verbatim with `{PHASE}` = `VX-1260`. The reviewed tree: branch `vx-1260-what-the-gate-sees`, the diff `origin/main...HEAD` (merge base with main after PR #70); the plan `notes/plans/vx-1260-what-the-gate-sees.md` (its "Review foci" 1–9 are mandatory). Findings land here repo-first, in the reviewer's own words, before any fix session sees them; every finding gets a written disposition. A round that finds a new BLOCKER or MAJOR earns the next; cap five.

## ROUND 1 (reviewer started 2026-12-06 ~15:27; reviewed code `bd385ecf9`)

*(The reviewer writes its findings below, incrementally.)*
