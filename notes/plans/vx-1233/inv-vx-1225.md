# INV-1225 — which merge put the tag field's match list under the page (a live walk across builds)

The brief: `notes/plans/vx-1233-dec-5-sitting.md` § INV-1225 BRIEF and § ENVIRONMENT TRAPS. A walk and findings only: nothing fixed, no tracked source or test file changed. Evidence classes: **MEASURED** (seen in a named build's capture, or a probe's output) · **TRACED** (in code or git) · **READING** (an inference).

**Not done, first:** the three middle prebuilt builds (with VX-982, with VX-1168, main before VX-1151) were not walked — their masthead code is TRACED identical to the walked builds on either side. No Release build was made or run (the brief forbids it), so "the Release build draws the list over the page" rests on her 1.6 screenshot from the Air, which this unit did not see, plus the probe below. No fix was tried in the app.

## LIVE STATUS

| # | Step | State |
|---|---|---|
| 1 | Brief, CLAUDE.md, `Tools/WalkKit/README.md` read; grants checked (AX true, Screen true); helpers built in the session scratchpad; captures folder `.build/inv-vx-1225-screens/` (ignored) | DONE |
| 2 | Walk the prebuilt builds, oldest first | DONE — pre-982 (`ea1651659`) **BAD** and VX-1151's (`01b8be0fd`) **BAD** (MEASURED); the three between not walked (TRACED identical) |
| 3 | Bisect earlier (headless builds) | DONE — VX-1085's merge `6637af34d` built (Debug, about 2 min) and walked: **BAD** (MEASURED). It is the oldest build the brief lets open the dev store, so no merge inside the bound is "last good" |
| 4 | The cause | DONE — not a merge: a DEBUG-only modifier order, unchanged since the tag field was born (TRACED), whose effect a headless probe MEASURED. See § The answer |

## The answer

**No merge after 1.6 introduced it.** Every Debug build walked draws the list under the page, from VX-1085's merge (the first merge after 1.6) through VX-1151's — and the masthead's code is the same at 1.6's own release commit (`1e2e7a2c4`). What differs between her Air (good) and the Pro's Debug builds (bad) is the build configuration:

```swift
// App/Variorum/Variorum/Features/Takes/PostDetailView.swift — the masthead, unchanged from 1.6 to main
            .debugProbeScope(session)
            // The inline tag field's suggestion list hangs below the
            // masthead's bottom edge; the masthead draws above the page.
            .zIndex(1)
            #if DEBUG
            .onGeometryChange(for: CGFloat.self) { $0.size.width / 2 } action: {
                MastheadGeometry.recordContentMidX($0, in: session.debugProbeScope)
            }
            #endif
            Divider().overlay(tokens.line)
```

- **MEASURED (probe):** on this Mac's SwiftUI (macOS 27.0.1), an `.onGeometryChange` applied OUTSIDE `.zIndex(1)` drops the z-index: the next siblings in the `VStack` draw over the view's overflow. `.zIndex(1)` outermost works; `.padding`, `.background` and a plain custom modifier outside it keep it; a custom modifier wrapping `onGeometryChange` drops it too. (The probe below.)
- **So:** in a Release build (1.6 on her Air) `.zIndex(1)` is the masthead's outermost modifier and the match list hangs over the divider and the page, as the comment says. In every Debug build the DEBUG geometry read sits outside it, the z-index is lost, and the divider and the page draw over everything of the list but its top edge — exactly the walk's picture, in Write and in Takes alike (Takes has no AppKit editor under it, so this is not a text-view layering effect).
- **TRACED (git):** the order — `.zIndex(1)` two lines above the DEBUG `.onGeometryChange` — is the same at every commit that touched the file from the tag door's birth (`2f9035e82`, 2026-09-01) to main (`2e6d3c6a4`), 1.6's release commit included.
- **READING:** VX-1225 is a Debug-build-only drawing, not a regression since 1.6; a shipped build should not show it. Whether Debug builds drew it correctly on macOS 26 (before the Macs moved to 27) is not known — if 26 kept the trait, that would explain why no walk met it earlier; nothing here depends on it.
- **The fix's shape (not built):** make `.zIndex(1)` the outermost modifier — move it below the `#endif`, or move the DEBUG read above it. A pin that reds today: render the masthead with its field open and a match in a Debug test host and check a pixel of the list below the divider (the probe's ImageRenderer pattern, on the real view).
- **A second site of the same shape (READING, not verified):** `MastheadTagCluster.swift` applies the field's `.transition(.move(edge: .trailing).combined(with: .opacity))` and then the DEBUG `.mastheadGeometryProbe(.field, …)`, which wraps `onGeometryChange`. A transition is a trait like the z-index, so Debug builds likely lose the field's slide-in while Release keeps it. No other `.zIndex`/trait-then-geometry pair was found in `App/Variorum/Variorum` or `App/Variorum/Shared` (`SideColumn`'s and `ShellSplit`'s seams keep `.zIndex(1)` outermost).

## The builds (from the brief, plus the one this unit made)

| Build | Tree · DerivedData tag | Commit | What it carries |
|---|---|---|---|
| VX-1085 merge (made here) | `~/dev/variorum-vx-1233-1225` (detached) · `vx1233-1225-6637af34d` | `6637af34d` | 1.6's code + #46 VX-1085 |
| pre-982 | `~/dev/variorum-vx-1233-701pre` · `vx1233-701pre` | `ea1651659` | + #47–#56 (of these only #51, #54, #56 touch app code: #51 comments only — TRACED, every changed app file's code lines identical with comments stripped; #54 and #56 copy, operations and MCP files) |
| at-982 | `~/dev/variorum-vx-1233-701at982` · `vx1233-701at982` | `12ab7cea2` | + #57 VX-982 |
| at-1168 | `~/dev/variorum-vx-1233-701at1168` · `vx1233-701at1168` | `b4fb8cafc` | + #58 VX-1168 |
| main-pre-1151 | `~/dev/variorum-vx-1233` · `vx1233-701main` | `81406a289` | + #59 VX-984 |
| 1151 | `~/dev/variorum-vx-1151` · `vx1151walk` | `01b8be0fd` (PR #60's head; merged as `5570e4c0e`) | + #60 VX-1151 |

TRACED (git): no app or core code differs between 1.6's release commit `1e2e7a2c4` and `6637af34d^1`. `TagInlineField.swift` changed after 1.6 in exactly two merges — #46 VX-1085 (`752ac87a9`, the suggestion rows' tag colour, read from the environment) and #60 VX-1151 (`1c707add3`, the rows' words through one view); neither touches the list's placement or the masthead's z-order. No schema migration after v1_39 (VX-1085's) on main.

## Walk log

The road, the same on every build: the launch lands on the Bookcase (Home); the sidebar's Open row "walk note one" opens the note (title `2026-11-08`, in no book, no tags) in **Write**; the masthead's "#" door (screen point 1210,275; window 1270×840 at 229,155) opens the inline field, cursor in it; one keystroke `h` (`keys.sh`); the window captured (`walk-cap`) and its masthead cropped. Appearance as found: dark (`appearanceChoice dark`, left as found). The voice as found (Study, by its serif page face — a READING). Every launch: the stage held by `vx-1233`, zero Variorum instances by path before and after, the author guard before every act, the instance quit by its own pid (the quit Apple Event to that pid), gone confirmed.

| Build | Verdict | What the capture shows |
|---|---|---|
| pre-982 `ea1651659` | **BAD** (MEASURED) | The field opens at the masthead's row two; with the field EMPTY, and again with `h` typed, only the match list's top edge (its rounded top corners, about 4 pt) shows between the field and the masthead's divider; the divider line runs ACROSS the list, and below it the page is bare. Captures `pre-c-*` (field empty), `pre-d-*` (`h`). |
| VX-1085 merge `6637af34d` | **BAD** (MEASURED) | The same picture by eye: the list's top edge only, the divider drawn over it. Capture `b1085-d-*`. |
| pre-982, a TAGGED note (`2026-12-05`, tags week · thursday, in one gathering) | **BAD** (MEASURED) | The same, the field opening left of the two cards. A pixel read of the capture: every row below the divider across the list's width is ONE colour (the page's, 15,26,22) — nothing of the list is there, faintly or otherwise, so this is not a dark-mode contrast effect. Capture `pre2-tagged-h-*`. |
| pre-982, the same note in **Takes** | **BAD** (MEASURED) | The same, over the Takes board (SwiftUI only, no text view below). Capture `pre2-takes-h-*`. |
| 1151 `01b8be0fd` (the build of her look) | **BAD** (MEASURED) | The same picture as her look's. Capture `b1151-d-*`. |

Captures stay local (ignored): `.build/inv-vx-1225-screens/` in `~/dev/variorum-vx-1233`.

## The probe (MEASURED, headless; nothing hosted, no stage needed)

A throwaway SwiftUI program under an ignored path of the bisect tree (`~/dev/variorum-vx-1233-1225/.build/inv1225-probe/`, never committed): a `VStack` of a 50-pt gray "masthead" carrying a red overlay that hangs 30 pt below it, a `Divider`, and a blue "page"; rendered with `ImageRenderer` and the pixel at (25, 65) — inside the overhang, below the masthead — read. Its output on macOS 27.0.1:

```
A no zIndex                                                 BLUE (page over masthead)
B .zIndex(1) outermost (the Release shape)                  RED  (masthead above page)
C .zIndex(1) then .onGeometryChange (the DEBUG shape)       BLUE (page over masthead)
D .onGeometryChange then .zIndex(1)                         RED
E .zIndex(1) then .padding(0)                               RED
F .zIndex(1) then .background(Color.clear)                  RED
G .zIndex(1) then a custom modifier wrapping onGeometryChange  BLUE
H .zIndex(1) then a custom modifier wrapping .padding(0)    RED
I .zIndex(1) then .onGeometryChange then .zIndex(1) again   RED
```

## What this unit did not verify

- A Release build (forbidden by the brief) — the "good in Release" half is her Air's 1.6 screenshot (not seen here) and the probe's case B.
- The fix in the app (no tracked file changed): that moving `.zIndex(1)` outermost makes the Debug build draw the list over the page is a READING from the probe.
- Her Air's macOS version and window state; whether Debug builds on macOS 26 kept the trait.
- The field's slide-in transition in Debug vs Release (the second site above).
- The three middle prebuilt builds on screen (TRACED identical).
- Light appearance (the walk ran dark, as found; the probe shows the mechanism is not colour-related).
