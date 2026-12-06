# INV-1225 — which merge put the tag field's match list under the page (a live walk across builds)

The brief: `notes/plans/vx-1233-dec-5-sitting.md` § INV-1225 BRIEF and § ENVIRONMENT TRAPS. A walk and findings only: nothing fixed, no tracked source or test file changed. Evidence classes: **MEASURED** (seen in a named build's capture) · **TRACED** (in code) · **READING** (an inference).

## LIVE STATUS

| # | Step | State |
|---|---|---|
| 1 | Brief, CLAUDE.md, `Tools/WalkKit/README.md` read; grants checked (AX true, Screen true); helpers built in the session scratchpad; captures folder `.build/inv-vx-1225-screens/` (ignored) | DONE |
| 2 | Walk the five prebuilt builds, oldest first | PENDING |
| 3 | Bisect earlier (headless builds) only if the oldest is already bad | PENDING |
| 4 | The likely hunk, read-only | PENDING |

## The builds (from the brief)

| Build | Tree · DerivedData tag | Commit | What it carries |
|---|---|---|---|
| pre-982 | `~/dev/variorum-vx-1233-701pre` · `vx1233-701pre` | `ea1651659` | main after #56 (VX-1166) and its handoff commit |
| at-982 | `~/dev/variorum-vx-1233-701at982` · `vx1233-701at982` | `12ab7cea2` | + #57 VX-982 |
| at-1168 | `~/dev/variorum-vx-1233-701at1168` · `vx1233-701at1168` | `b4fb8cafc` | + #58 VX-1168 |
| main-pre-1151 | `~/dev/variorum-vx-1233` · `vx1233-701main` | `81406a289` | + #59 VX-984 |
| 1151 | `~/dev/variorum-vx-1151` · `vx1151walk` | `01b8be0fd` (PR #60's head; merged as `5570e4c0e`) | + #60 VX-1151 |

TRACED (git): `TagInlineField.swift` changed after 1.6 in exactly two merges — #46 VX-1085 (`752ac87a9`, the suggestion rows' tag colour) and #60 VX-1151 (`1c707add3`, the rows' words through one view). No schema migration after v1_39 (VX-1085's) on main.

## Walk log

*(per build: launch, the note, the "#" door, one letter, the capture, the verdict)*
