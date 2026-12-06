# INV-1225 — which merge put the tag field's match list under the page (a live walk across builds)

The brief: `notes/plans/vx-1233-dec-5-sitting.md` § INV-1225 BRIEF and § ENVIRONMENT TRAPS. A walk and findings only: nothing fixed, no tracked source or test file changed. Evidence classes: **MEASURED** (seen in a named build's capture) · **TRACED** (in code) · **READING** (an inference).

## LIVE STATUS

| # | Step | State |
|---|---|---|
| 1 | Brief, CLAUDE.md, `Tools/WalkKit/README.md` read; grants checked (AX true, Screen true); helpers built in the session scratchpad; captures folder `.build/inv-vx-1225-screens/` (ignored) | DONE |
| 2 | Walk the five prebuilt builds, oldest first | the oldest (pre-982, `ea1651659`) is already **BAD** (MEASURED) — the four newer ones not walked yet |
| 3 | Bisect earlier (headless builds) only if the oldest is already bad | VX-1085's merge `6637af34d` built (Debug, ~2 min) and walked: **BAD** (MEASURED). It is the oldest build the brief lets touch the dev store — no merge inside the bound is "last good" |
| 4 | The likely hunk, read-only | IN PROGRESS — no App code between 1.6 and `ea1651659` touches the Write masthead's z-order (TRACED); weighing a cause outside the merges |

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

The road, the same on every build: the launch lands on the Bookcase (Home); the sidebar's Open row "walk note one" opens the note (title `2026-11-08`, in no book, no tags) in **Write**; the masthead's "#" door (screen point 1210,275; window 1270×840 at 229,155) opens the inline field, cursor in it; one keystroke `h` (`keys.sh`); the window captured (`walk-cap`) and its masthead cropped. Appearance as found: dark (`appearanceChoice dark`, left as found). The voice as found (Study, by its serif page face — a READING).

| Build | Verdict | What the capture shows |
|---|---|---|
| pre-982 `ea1651659` | **BAD** (MEASURED) | The field opens at the masthead's row two; with the field EMPTY, and again with `h` typed, only the match list's top edge (its rounded top corners, about 4 pt) shows between the field and the masthead's divider; the divider line runs ACROSS the list, and below it the page is bare. Captures `pre-c-*` (field empty), `pre-d-*` (`h`). |
| VX-1085 merge `6637af34d` | **BAD** (MEASURED) | Byte-for-byte the same picture: the list's top edge only, the divider drawn over it. Capture `b1085-d-*`. |
