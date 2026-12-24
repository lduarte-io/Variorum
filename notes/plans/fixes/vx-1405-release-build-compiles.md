# VX-1405 — the Release build compiles again: the Book Panel's drop-line marker named a Debug-only type

**STATUS: OPEN 2026-12-24.** `/run-phase`, inside the 1.7 release (the run VX-1259, whose record is `notes/plans/fixes/vx-1259-release-17-ready.md`). Branch `vx-1405-release-build-compiles`, worktree `~/dev/variorum-vx-1405`, the Pro. It is the one app-code change between the tree the wave's gate ran on and the 1.7 that ships.

## FOR A LATER READER

Written at closeout. Until then LIVE STATUS is the truth.

## LIVE STATUS

| Piece | State |
|---|---|
| The mechanism, traced | DONE (below) |
| The fix: the two call sites | DONE (its own commit, this row's) — compiled so far only as a standalone snippet of the shape; the app's Debug compile PENDING (the next row) |
| The proof that the Debug build's code is unchanged | NOT STARTED — the implementer |
| The sweep for the same shape elsewhere | NOT STARTED — the implementer |
| A Release compile of the phone app (headless) | NOT STARTED — the implementer |
| The full Release compile of the Mac app: the release script's own archive step | NOT STARTED — the orchestrator, under a stage claim (it needs zero Variorum instances) |
| `BookPanelDropLineTests` and the suites that read the changed file, hosted on the tip | NOT STARTED — the orchestrator, under a stage claim |
| The cold review (Opus, `notes/REVIEW_PROMPT.md` verbatim) | NOT STARTED |
| The PR and the merge | NOT STARTED — on the stage holder's GO |

## THE MECHANISM

Found by the 1.7 release build on 2026-12-24. `Tools/Release/release.sh --version 1.7` on main `952e8b6a0` stopped at its archive step. Its own lines:

- "** ARCHIVE FAILED **"
- "BookPanelView.swift:618:45: error: cannot find 'BookPanelDropProbe' in scope"
- "BookPanelView.swift:624:45: error: cannot find 'BookPanelDropProbe' in scope"

Read in `App/Variorum/Variorum/Features/BookView/BookPanelView.swift`: `panelDropLineProbe(_:)` is a private view modifier that applies a recorder under `#if DEBUG` and returns `self` otherwise. Its two call sites, in the row's two insertion-line overlays, build their argument with `BookPanelDropProbe.lineName(above:)` and `BookPanelDropProbe.lineName(below:)`. The enum `BookPanelDropProbe` is declared inside `#if DEBUG`. So the argument expression does not compile in a Release build, though the modifier it feeds does nothing there.

It came in with the Book Panel's drop lines (`28fab62e9`, VX-1232's batch 4). The Debug build compiles it, so every hosted test ran. No gate builds the Release configuration: the release script was the first Release compile of the Mac app since 1.6.

The pin is the release script's archive step: red on `952e8b6a0` as quoted, green on the fix.

## Review foci

Written before any fix existed.

1. **The Debug build's code is the same as before the fix.** The tests that ran on the wave's gate tree speak for 1.7 only if this holds. Check the proof, and check the diff for anything a Debug build would compile differently.
2. **The Release build compiles whole,** not only past these two lines: the archive stopped at its first errors.
3. **The same shape nowhere else:** a name declared only under `#if DEBUG` and used outside it, in the Mac app, the shared code, the phone app and the core package. Say what was searched and how, and what no compile covered.
4. **Nothing else changed.** No behaviour, no test, no pin, no comment that the fix does not make false.

## THE FIX

One file, `App/Variorum/Variorum/Features/BookView/BookPanelView.swift`, four added lines and no removed or altered one. Each of the two `.panelDropLineProbe(…)` calls in `PanelDropSite.body` now stands inside a conditional block of its own modifier chain (SE-0308):

```swift
Rectangle().fill(tokens.ring).frame(height: 2)
    #if DEBUG
    .panelDropLineProbe(BookPanelDropProbe.lineName(above: lineID))
    #endif
```

The lower line's chain keeps its two further members (`.frame(height: 0, alignment: .top)` and `.allowsHitTesting(false)`) after the `#endif`. In Release each line is drawn as before without the recorder, which is what the modifier's own `self` branch gave. The file already uses this form four lines at a time for its grip and mark probes (`chapterRow`).

The modifier `panelDropLineProbe` itself is untouched, its `#else` branch included; Release now has no caller for it, which Swift does not warn about. No comment became false: "The DEBUG recorder of where a panel row's LIT line draws." still says what it is.

The shape was first checked on a standalone snippet of the same two chains, `swiftc -typecheck` with and without `-D DEBUG`: the old form fails without DEBUG with the release script's own error ("cannot find 'Probe' in scope", twice) and compiles with it; the new form compiles both ways.

## THE PROOF THAT DEBUG IS UNCHANGED

(the implementer writes this)

## THE SWEEP

(the implementer writes this)

## EVIDENCE

- The red, on main `952e8b6a0`: quoted under THE MECHANISM; the console log is kept at `~/dev/variorum-builds/1.7-release-console.log` on the Pro until this ticket closes.
- The Release compile of the Mac app on the tip: PENDING.
- The hosted leg on the tip: PENDING.
