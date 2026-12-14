# VX-1324 UNIT 5 — the Mac's other fixed waits and the test debts (session 5a: VX-1314, VX-1320, VX-964, VX-1299, VX-1312)

**NOT DONE (first line, kept current):** session 5a has only opened its record. Nothing is built, nothing has run on the stage, and every piece below is NOT STARTED. Session 5b's members (L5's turn counts, L9's scans, the search toggle's settle, VX-1296) are not this session's.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 5 BRIEF, SESSION 5a; its BINDING PRINCIPLES (S-1…S-6, VX-1260's H-1…H-5), A-1324-1…19 (A-1324-5: no app code; A-1324-4: the fence), the review foci and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; VX-1260's H-1…H-5; `LeftWindowsCoverage.swift`, `LeftWindowsCoverageTests.swift`, `LeftWindowsLetGo.swift`, `vx-1261/ladder.md` round 1's m1, FOR THE ORCHESTRATOR 1, round 2's r2-n2 and its fixes; `vx-1261/unit-5-processes.md` whole; `fixes/vx-926-test-flakes.md` U4 (F-U4-1, the fixed-name idiom); `vx-1260/unit-4-waits.md` R3, R5, C11, the second session's R3 and WINDOW 2, READ; `HostedEventWait.swift`; `TEXTKIT2_NOTES.md` §0, §3's macOS 27.0 findings, §4) | DONE |
| F | The fence (A-1324-4), before the first edit | DONE — below |
| 1 | VX-1314 — the left-windows scan sees three more shapes | DONE (this commit) — the scan reads the three shapes; three fixture pins, each RED on the base scan and GREEN on the new one (MEASURED headless, the scan's own pins in a scratch package); the real target and each open branch's tree read identically by old and new (0 uncovered); both headers corrected in place. The hosted run of `LeftWindowsCoverageTests` is the window's (PENDING) |
| 2 | VX-1320 — the reminder test suite and `OutlineRoomTests`' keys | NOT STARTED |
| 3 | VX-964 — the per-test defaults files: TRACE AND PROPOSE, then RETURN | NOT STARTED |
| 4 | VX-1299 — `TrashSearchModelTests`' two absences after the debounce | NOT STARTED |
| 5 | VX-1312 — the two 1.2-s arrival states spent inside the mount | NOT STARTED |
| W | One set of Mac products at the final tree, the WINDOW PLAN, READY | NOT STARTED |

## FENCE CHECK (A-1324-4)

- **Before the first edit (2026-12-13):** `git fetch origin`; `git diff --name-only origin/main...origin/<branch>` for `vx-1170-takes-compare-follow-ups`, `vx-1186-tag-fold`, `vx-1232-lanes-tags-polish-2` (and `vx-1236-course-findings-intake`, also on the remote: 0 files). No tag-delete branch on the remote. None of the three changes `LeftWindowsCoverage.swift`, `LeftWindowsCoverageTests.swift`, `LeftWindowsLetGo.swift`, `OutlineRoomTests.swift`, `TrashSearchModelTests.swift`, `TakesEntryBandTests.swift` or `HostedEventWait.swift`. Every further file is checked before its first edit and listed here. **YIELDED: none.**

## PIECE 1 — VX-1314: the left-windows scan sees three more ways of making a window

**The three shapes, as the base scan missed them (TRACED in `LeftWindowsCoverage.swift` at `f75189d76`; the ladder's measurements, `notes/plans/vx-1261/ladder.md`, round 1's FOR THE ORCHESTRATOR 1 and round 2's r2-n2):**
- **A generic window class, and every class below one.** `windowClasses(in:)` read a class as a window class only when `:` followed its name, so `class W<T>: NSWindow` was none, nor `class B: W<Int>` (its parent never found); and at a construction site `W<Int>(` is no name followed by `(`.
- **A top-level binding that makes a window** (`let makeOne = { _ = NSWindow(…) }`). The parser recorded declarations only for types, extensions and global functions, so the closure's brace opened with no declaration: its own file counted, but `makeOne` never became a helper and the files calling it were not counted.
- **An implicit initializer on an inferred type** (`let w: NSWindow = .init(…)`). `.init(` after a dot was skipped as a member access, and the type stands before `=`, not before `(`.

**The change (`LeftWindowsCoverage.swift`):**
- `windowClasses(in:)` steps over a balanced generic parameter list after the class's name (`pastGenericParameters`), so a generic window class is one; its subclasses follow by the existing fixed point (the parent's name stops at `<`).
- In `parse`, after a window type's name a balanced generic argument list is stepped over (`pastGenericArguments`, window types only), so `W<Int>(…)` and `W<Int>.init(…)` construct.
- A top-level `let` or `var` is a declaration like a global function: the brace its initializer opens carries it, and a window made outside every brace is credited to the binding or function being written (its initializer, its signature's default argument) — the only top-level code a test target has. So a binding that makes a window becomes a helper (private: its own file's), and every file naming it counts. Type headers are not credited: a conformance to a window-making protocol named in `struct X: Rig {` is left as it was (a first build credited it, which added two helpers on the real tree, `DebugOracleSingletonWindowTests` and `DebugOracleTwoWindowTests`, and changed no window file; taken out so the real tree reads exactly as before).
- An implicit `.init(` (nothing but an operator, a bracket or `return` / `in` / `try` / `await` before its dot — never `self.init`, `super.init` or `x.init`) makes a window when its first argument label is the window initializer's own (`contentRect:`, `contentViewController:`), or when a type annotation `: T =` stands just before it naming a window type (`T?`, `T!`, `T<…>` and a module prefix stepped over).
- **Both headers corrected in place:** the scan's header says what it reads as making a window, and what it still does not see — an implicit `.init(…)` whose type only a return type, a parameter or an assignment elsewhere names, called with the class's own labels; a window made through a metatype or a type alias (each MEASURED unseen on the new scan with a fixture: `func make() -> TestWindow { .init() }`, `cls.init(contentRect:…)` on an `NSWindow.Type`, `typealias W = NSWindow; W(…)`, beside a control `NSWindow(contentViewController:)` that is seen). The trait's header (`LeftWindowsLetGo.swift`) points at the scan's header instead of repeating the list.

**The pins (`LeftWindowsCoverageTests.swift`), one per shape, each with controls:**
- `aGenericWindowClassAndEveryClassBelowOneMakeAWindow` — `GenericWindow<T: Hashable>: NSWindow`, `BelowGeneric: GenericWindow<Int>` and a non-window `Box<T>`; users constructing `GenericWindow<Int>(…)`, `GenericWindow<[String: Int]>.init(…)` and `BelowGeneric(…)`, and `Box<Int>()`. Expects exactly the three window users, tests `b g i` uncovered.
- `aTopLevelBindingThatMakesAWindowReachesTheFilesThatNameIt` — a stored closure and its caller; a global `var` initialized with a window and a file naming it; a private closure with its own suite and a same-named private closure in another file that makes nothing; a closure that makes no window (`utc`). Expects the declaring and naming files, the namesake and the quiet closure out, tests `c n o` uncovered.
- `anInitializerOnAWindowTypeTheCodeBesideItNamesMakesAWindow` — `let w: NSWindow = .init(contentViewController:)`, `let w: AppKit.TestWindow? = .init()`, `return .init(contentRect:…)` in a global function returning `NSPanel` and its caller, `host(.init(contentRect:…))`; controls: the window class's own `self.init(contentRect:…)` (its file makes no window), `let r: CGRect = .init(x:…)` and `NSSize.init(width:…)`. Expects the five window files, tests `a g p r` uncovered.

**Evidence (MEASURED headless, 2026-12-13; no test host, no stage — the scan's own pins and the scan compiled in a scratch SwiftPM package outside the repo, symlinked to the tree's two files; the commands are `probes/u5-scan-headless.zsh.txt`, the real-tree runner `probes/u5-scan-real-main.swift.txt`):**
- **New scan + new pins:** "✔ Test run with 9 tests in 1 suite passed" (the real-tree test skipped: in the scratch package its `#filePath` names the symlink's folder).
- **RED ON OLD — the base scan + the new pins:** "✘ Test run with 9 tests in 1 suite failed after 0.004 seconds with 6 issues." — exactly the three new pins, two issues each; the six old pins green. What the base scan read: the generic fixture `windowFiles []`; the bindings `["Closure.swift", "Global.swift", "Own.swift"]` (the files that declare them, never their callers); the inferred initializers `[]`; and no test uncovered in any of the three.
- **The controls hold:** mutant A (the implicit-member rule dropped) — "failed … with 1 issue", the inferred-init pin's window files (the class's own `self.init` read as a window); mutant B (the annotation's type check dropped) — "failed … with 2 issues", the same pin (`CGRect` read as a window); a broad mutant C (every call a maker) reds every fixture.
- **The real target, old against new:** both "files 885 window 323 helpers 390 uncovered 0 unparsed []"; the window-file set and the helper set identical by `diff`.
- **Each open branch's test tree** (`git archive` of its `App/Variorum/VariorumTests`), old against new — `vx-1170-takes-compare-follow-ups` `07220dd9a`: "files 874 window 318 helpers 385 uncovered 0"; `vx-1186-tag-fold` `563340c60`: "files 885 window 323 helpers 390 uncovered 0"; `vx-1232-lanes-tags-polish-2` `903282345`: "files 899 window 333 helpers 402 uncovered 0" — identical sets on both scans for each. So no merge in either order brings a test the new scan reads as uncovered (as those tips stand).
- **PENDING (the window):** `LeftWindowsCoverageTests` in the hosted target on the final products — its real-tree line, 0 uncovered, and the nine pins green.
